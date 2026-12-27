
local module, L = BigWigs:ModuleDeclaration("Deathknight Captain", "Naxxramas")

module.revision = 30071
module.enabletrigger = module.translatedName
module.toggleoptions = {"whirlwind"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	whirlwind = "bar sign",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.defaultDB = {
	bosskill = false,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "deathknightCaptain",
	
	whirlwind_cmd = "whirlwind",
	whirlwind_name = "Whirlwind Alert",
	whirlwind_desc = "Warn for Whirlwind",
	
	
	trigger_whirlwind = "Deathknight Captain gains Whirlwind.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_whirlwindFade = "Whirlwind fades from Deathknight Captain.", --CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_whirlwind1 = "Whirlwind 1",
	bar_whirlwind2 = "Whirlwind 2",
	bar_whirlwindCd1 = "Whirlwind CD 1",
	bar_whirlwindCd2 = "Whirlwind CD 2",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "deathknightCaptain",
	
	whirlwind_cmd = "whirlwind",
    whirlwind_name = "旋风斩警报",
    whirlwind_desc = "旋风斩出现时进行警告",
	
	
	trigger_whirlwind = "死亡骑士队长获得了旋风斩的效果。", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_whirlwindFade = "旋风斩效果从", --CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_whirlwind1 = "旋风斩 1",
    bar_whirlwind2 = "旋风斩 2",
    bar_whirlwindCd1 = "旋风斩 CD 1",
    bar_whirlwindCd2 = "旋风斩 CD 2",
} end )
local timer = {
	whirlwindDur = 6,
	whirlwindCd = 9,
}
local icon = {
	whirlwind = "ability_whirlwind"
}
local color = {
	whirlwindDur = "Red",
	whirlwindCd = "White",
}
local syncName = {
	whirlwind = "DkCapWW"..module.revision,
	whirlwindEnd = "DkCapWWEnd"..module.revision,
}

local wwStartTime = 0
local wwEndTime = 0

-- each monster by its casts (BigWigs.modulePrototype:MobCasts): its own bars, with its mark
local casts = {
	whirlwind = { spell = 28334, action = "CHANNEL", show = "Whirlwind", option = "whirlwind", seconds = timer.whirlwindDur + timer.whirlwindCd, window = 1 },
}

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_whirlwind
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_whirlwindFade
	
	
	self:ThrottleSync(1, syncName.whirlwind)
	self:ThrottleSync(1, syncName.whirlwindEnd)
	self:MobCasts(casts, "Deathknight Captain")
end

function module:OnEngage()
	wwStartTime = 0
	wwEndTime = 0
end

function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_whirlwind"] then
		self:Sync(syncName.whirlwind)
	elseif msg == L["trigger_whirlwindFade"] then
		self:Sync(syncName.whirlwindEnd)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.whirlwind then
		self:MobSync(casts.whirlwind)
	elseif sync == syncName.whirlwindEnd and self.db.profile.whirlwind then
		-- (a Captain seen casting: his cooldown bar is already planned)
		if not casts.whirlwind.seen or GetTime() - casts.whirlwind.seen > timer.whirlwindDur + 1.5 then self:WhirlwindEnd() end
	end
end


-- bar_whirlwind1, 2 and further
local function nthBar(name, n)
	if n <= 2 then return L[name .. n] end
	return string.gsub(L[name .. "2"], "2", n)
end

function module:Whirlwind(guid, n, fresh)
	if guid then
		self:Ability("whirlwind"):Bar(self:MobLine(nthBar("bar_whirlwind", n), guid), timer.whirlwindDur, icon.whirlwind, true, color.whirlwindDur)
		self:ScheduleEvent("DkCapWWCd" .. guid, self.CaptainCooldown, timer.whirlwindDur, self, guid, n)
	elseif (GetTime() - wwStartTime) > 8 then
		self:Ability("whirlwind"):Bar(self:MobLine(L["bar_whirlwind1"]), timer.whirlwindDur, icon.whirlwind, true, color.whirlwindDur)
	else
		self:Ability("whirlwind"):Bar(self:MobLine(L["bar_whirlwind2"]), timer.whirlwindDur, icon.whirlwind, true, color.whirlwindDur)
	end
	
	if fresh and BigWigs:IsMob(UnitName("Target"), "Deathknight Captain") and (UnitClass("Player") == "Warrior" or UnitClass("Player") == "Rogue" or UnitClass("Player") == "Druid" or UnitClass("Player") == "Paladin") then
		self:Ability("whirlwind"):WarningSign(icon.whirlwind, 0.7)
	end
	
	wwStartTime = GetTime()
end

function module:CaptainCooldown(guid, n)
	if UnitIsDead(guid) then return end
	self:Ability("whirlwind"):Bar(self:MobLine(nthBar("bar_whirlwindCd", n), guid), timer.whirlwindCd, icon.whirlwind, true, color.whirlwindCd)
end

function module:WhirlwindEnd()
	if (GetTime() - wwEndTime) > 8 then
		self:Ability("whirlwind"):Bar(self:MobLine(L["bar_whirlwindCd1"]), timer.whirlwindCd, icon.whirlwind, true, color.whirlwindCd)
	else
		self:Ability("whirlwind"):Bar(self:MobLine(L["bar_whirlwindCd2"]), timer.whirlwindCd, icon.whirlwind, true, color.whirlwindCd)
	end
	wwEndTime = GetTime()
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	wwStartTime = keep("wwStartTime", wwStartTime, "time")
	wwEndTime = keep("wwEndTime", wwEndTime, "time")
end)
