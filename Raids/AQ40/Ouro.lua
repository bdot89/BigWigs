
local module, L = BigWigs:ModuleDeclaration("Ouro", "Ahn'Qiraj")

module.revision = 30084
module.enabletrigger = module.translatedName
module.toggleoptions = {"sweep", "sandblast", "popcorn", "emerge", "berserk", -1, "targeticon", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	sweep = "bar message sound sign countdown",
	sandblast = "bar message sound",
	popcorn = "bar sound sign countdown",
	emerge = "bar message sound sign countdown",
	berserk = "message sound sign",
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Ouro",

	sweep_cmd = "sweep",
	sweep_name = "Sweep Alert",
	sweep_desc = "Warn for Sweeps",

	sandblast_cmd = "sandblast",
	sandblast_name = "Sand Blast Alert",
	sandblast_desc = "Warn for Sand Blast",

	popcorn_cmd = "popcorn",
	popcorn_name = "Popcorn Alert",
	popcorn_desc = "Warns when you take damage from Popcorn",

	emerge_cmd = "emerge",
	emerge_name = "Emerge / Submerge Alert",
	emerge_desc = "Warn for Emerge / Submerge",

	berserk_cmd = "berserk",
	berserk_name = "Berserk Alert",
	berserk_desc = "Warn for when Ouro goes Berserk",

	targeticon_cmd = "targeticon",
	targeticon_name = "Skull Icon on Ouro's Target",
	targeticon_desc = "Put a Skull Raid Icon on Ouro's Target",


	trigger_engage = "Ouro begins to cast Birth.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF

	trigger_sweep = "Ouro begins to cast Sweep.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_sweepCd = "Sweep CD",
	bar_sweepCast = "Sweep!",
	msg_sweep = "Casting Sweep!",

	trigger_sandBlast = "Ouro begins to perform Sand Blast.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_sandBlastCd = "Sand Blast CD",
	bar_sandBlastCast = "Sand Blast!",
	msg_sandBlast = "Casting Sand Blast!",

	trigger_emerge = "Ground Rupture", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_submergePossible = "Possible Submerge",
	msg_emerge = "Ouro has Emerged!",

	--there is no trigger_submerge: see UNIT_CASTEVENT
	bar_submergeDuration = "Ouro Emerge",
	msg_submerge = "Ouro has Submerged!",
	msg_collapse = "Ouro Emerges in 10 seconds - Collapse towards the middle!",

	trigger_berserk = "Ouro gains Berserk.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	msg_berserk = "Ouro is Berserk - No Submerges",
	msg_berserkSoon = "Berserk Soon - Get Ready!",

	bar_berserkPopcorn = "New Popcorn Spawns", --10sec after enrage, should be 1 per 10sec afterwards

	trigger_popcornHitsYou = "Dirt Mound's Quake hits you for", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Ouro",

    sweep_cmd = "sweep",
    sweep_name = "横扫警报",
    sweep_desc = "奥罗横扫出现时进行警告",

    sandblast_cmd = "sandblast",
    sandblast_name = "沙尘爆裂警报",
    sandblast_desc = "沙尘爆裂出现时进行警告",

    popcorn_cmd = "popcorn",
    popcorn_name = "爆裂物警报",
    popcorn_desc = "受到爆裂物伤害时进行警告",

    emerge_cmd = "emerge",
    emerge_name = "浮现/下潜警报",
    emerge_desc = "奥罗浮现或下潜时进行警告",

    berserk_cmd = "berserk",
    berserk_name = "狂暴警报",
    berserk_desc = "奥罗进入狂暴状态时进行警告",

    targeticon_cmd = "targeticon",
    targeticon_name = "奥罗目标头上的骷髅标记",
    targeticon_desc = "在奥罗的目标头上标记骷髅团队标志",
	
	
    trigger_engage = "奥罗开始施放出生。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    
    trigger_sweep = "奥罗开始施放横扫。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_sweepCd = "横扫 CD",
    bar_sweepCast = "横扫！",
    msg_sweep = "正在施放横扫！",
    
    trigger_sandBlast = "奥罗开始施展沙尘爆裂。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_sandBlastCd = "沙尘爆裂 CD",
    bar_sandBlastCast = "沙尘爆裂！快跑！",
    msg_sandBlast = "正在施放沙尘爆裂！",

    trigger_emerge = "大地破裂", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_submergePossible = "可能下潜",
    msg_emerge = "奥罗已浮现！",
    
    --there is no trigger_submerge
    bar_submergeDuration = "奥罗浮现",
    msg_submerge = "奥罗已下潜！",
    msg_collapse = "10秒后奥罗浮现 - 向中部集合！",
    
    trigger_berserk = "奥罗获得了狂暴的效果。", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    msg_berserk = "奥罗进入狂暴状态 - 不再下潜",
    msg_berserkSoon = "即将狂暴 - 准备！",
    
    bar_berserkPopcorn = "新的爆裂物出现", --10sec after enrage, should be 1 per 10sec afterwards

    trigger_popcornHitsYou = "土堆的地震击中你", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
} end )
local timer = {
	firstSweep = {20.5,25},
	sweepCd = 20.5,
	sweepCast = 1.5,

	firstSandBlast = {20,25},
	sandBlastCd = {20,25},
	sandBlastCast = 2,

	berserkPopcorn = 10,

	nextSubmerge = 89,
	nextEmerge = 27, -- from the moment nobody targets him any more
	emergeAfterCast = 30, -- from the start of his submerge cast (server script; 28.8 s after its end in game)
}
local icon = {
	sweep = "Spell_Nature_Thorns",
	sandBlast = "Spell_Nature_Cyclone",
	popcorn = "Spell_Nature_Earthquake",

	submerge = "inv_misc_shovel_01",
	collapse = "Ability_Marksmanship",

	enrage = "spell_shadow_unholyfrenzy",
}
local color = {
	sweep = "Blue",
	sandBlast = "Red",
	popcorn = "Cyan",
	submerge = "White"
}
local syncName = {
	sweep = "OuroSweep"..module.revision,
	sandBlast = "OuroSandblast"..module.revision,
	emerge = "OuroEmerge"..module.revision,
	submerge = "OuroSubmerge"..module.revision,
	berserk = "OuroBerserk"..module.revision,
}

local berserkAnnounced = nil
local ouroCurrentTarget = nil
local ouroMarked = nil -- player wearing the Skull of Ouro's target
local phase = nil
local submergeCastAt = nil -- when this client saw his submerge cast

local SUBMERGE = 26063 -- Ouro Submerge Visual, 1.5 s cast: no chat line goes with it
local castEvents = SUPERWOW_VERSION or SetAutoloot

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Event") --trigger_engage

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_sweep, trigger_sandBlast, trigger_emerge
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_berserk
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_popcornHitsYou

	self:RegisterEvent("UNIT_HEALTH") --warn for enrage soon
	if castEvents then
		self:RegisterEvent("UNIT_CASTEVENT") --submerge
	end

	self:ThrottleSync(10, syncName.sweep)
	self:ThrottleSync(10, syncName.sandBlast)
	self:ThrottleSync(10, syncName.emerge)
	self:ThrottleSync(10, syncName.submerge)
	self:ThrottleSync(10, syncName.berserk)
end

function module:OnEngage()
	berserkAnnounced = nil
	ouroCurrentTarget = nil
	ouroMarked = nil
	phase = "emerged"
	submergeCastAt = nil

	if self.db.profile.sweep then
		self:Ability("sweep"):IntervalBar(L["bar_sweepCd"], timer.firstSweep[1], timer.firstSweep[2], icon.sweep, true, color.sweep)
		self:Ability("sweep"):DelayedWarningSign(timer.firstSweep[1] - 3, icon.sweep, 0.7)
	end

	if self.db.profile.sandblast then
		self:Ability("sandblast"):IntervalBar(L["bar_sandBlastCd"], timer.firstSandBlast[1], timer.firstSandBlast[2], icon.sandBlast, true, color.sandBlast)
	end

	if self.db.profile.emerge then
		self:PossibleSubmerge()
	end

	self:ScheduleEvent("OuroSubmergeCheck", self.StartSubmergeCheck, 5, self)

	if self.db.profile.targeticon then
		self:WatchCreature("boss", module.translatedName, { target = "OuroTarget" })
	end
end

function module:OnDisengage()
	self:CancelScheduledEvent("OuroSubmergeCheck")
	self:CancelScheduledEvent("OuroBerserkPopcorn")
end

function module:IsOuroVisible()
	if BigWigs:IsMob(UnitName("PlayerTarget"), self.translatedName) then
		return true
	else
		for i = 1, GetNumRaidMembers(), 1 do
			if BigWigs:IsMob(UnitName("Raid"..i.."Target"), self.translatedName) then
				return true
			end
		end
	end

	return false
end

-- without SuperWoW: he is under ground once nobody targets him any more
function module:StartSubmergeCheck()
	if castEvents then return end
	if self:IsOuroVisible() then
		self:ScheduleRepeatingEvent("OuroSubmergeCheck", self.SubmergeCheck, 0.5, self)
	elseif phase == "emerged" then
		-- nobody targets him yet: try again until he has been seen
		self:ScheduleEvent("OuroSubmergeCheck", self.StartSubmergeCheck, 1, self)
	end
end

function module:SubmergeCheck()
	if phase == "emerged" and not UnitIsDeadOrGhost("Player") and not self:IsOuroVisible() then
		self:Sync(syncName.submerge)
	end
end

function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell ~= SUBMERGE or phase ~= "emerged" or not BigWigs:IsMob(UnitName(caster), self.translatedName) then return end
	if action == "START" or action == "CAST" then
		submergeCastAt = GetTime()
		self:Sync(syncName.submerge)
	end
end

-- Ouro's target wears the Skull; the player it targeted before gets their own mark
-- back (Core helpers, which leave a mark someone changed in the meantime)
function module:OuroTarget(ouro)
	ouroMarked = self:MarkCreatureTarget(ouro, 8, ouroMarked)
end

function module:UNIT_HEALTH(msg)
	if BigWigs:IsMob(UnitName(msg), module.translatedName) then
		local healthPct = UnitHealth(msg) * 100 / UnitHealthMax(msg)
		if healthPct > 20 and healthPct <= 23 and not berserkAnnounced then
			if self.db.profile.berserk then
				self:Ability("berserk"):Message(L["msg_berserkSoon"], "Important", false, nil, false)
			end
			berserkAnnounced = true
		elseif healthPct > 30 and berserkAnnounced then
			berserkAnnounced = nil
		end
	end
end

function module:Event(msg)
	if msg == L["trigger_engage"] then
		module:SendEngageSync()

	elseif msg == L["trigger_sweep"] then
		self:Sync(syncName.sweep)

	elseif msg == L["trigger_sandBlast"] then
		self:Sync(syncName.sandBlast)

	elseif string.find(msg, L["trigger_popcornHitsYou"]) and self.db.profile.popcorn then
		self:Popcorn()

	elseif string.find(msg, L["trigger_emerge"]) then
		self:Sync(syncName.emerge)

	elseif msg == L["trigger_berserk"] then
		self:Sync(syncName.berserk)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.sweep and self.db.profile.sweep then
		self:Sweep()
	elseif sync == syncName.sandBlast and self.db.profile.sandblast then
		self:SandBlast()
	elseif sync == syncName.emerge and phase ~= "berserk" then
		self:Emerge()
	elseif sync == syncName.submerge then
		self:Submerge()
	elseif sync == syncName.berserk then
		self:Berserk()
	end
end


function module:Sweep()
	self:RemoveBar(L["bar_sweepCd"])

	self:Ability("sweep"):Bar(L["bar_sweepCast"], timer.sweepCast, icon.sweep, true, color.sweep)
	self:Ability("sweep"):Message(L["msg_sweep"], "Important", false, nil, false)
	self:Ability("sweep"):Sound("Alarm")

	self:Ability("sweep"):DelayedBar(timer.sweepCast, L["bar_sweepCd"], timer.sweepCd - timer.sweepCast, icon.sweep, true, color.sweep)
	self:Ability("sweep"):DelayedWarningSign(timer.sweepCast + timer.sweepCd - timer.sweepCast - 3, icon.sweep, 0.7)
end

function module:SandBlast()
	self:RemoveBar(L["bar_sandBlastCd"])

	self:Ability("sandblast"):Bar(L["bar_sandBlastCast"], timer.sandBlastCast, icon.sandBlast, true, color.sandBlast)
	self:Ability("sandblast"):Message(L["msg_sandBlast"], "Important", false, nil, false)
	self:Ability("sandblast"):Sound("Alert")

	self:Ability("sandblast"):DelayedIntervalBar(timer.sandBlastCast, L["bar_sandBlastCd"], timer.sandBlastCd[1] - timer.sandBlastCast, timer.sandBlastCd[2] - timer.sandBlastCast, icon.sandBlast, true, color.sandBlast)
end

function module:Popcorn()
	self:Ability("popcorn"):WarningSign(icon.popcorn, 0.7)
	self:Ability("popcorn"):Sound("Info")
end

function module:Emerge()
	phase = "emerged"

	self:CancelScheduledEvent("OuroSubmergeCheck")
	self:ScheduleEvent("OuroSubmergeCheck", self.StartSubmergeCheck, 5, self)

	self:CancelDelayedMessage(L["msg_collapse"])
	self:CancelDelayedWarningSign(icon.collapse)
	self:RemoveBar(L["bar_submergeDuration"])

	if self.db.profile.sweep then
		self:Ability("sweep"):Bar(L["bar_sweepCd"], timer.sweepCd, icon.sweep, true, color.sweep)
		self:Ability("sweep"):Countdown(L["bar_sweepCd"], timer.sweepCd)
		self:Ability("sweep"):DelayedWarningSign(timer.sweepCd - 3, icon.sweep, 0.7)
	end

	if self.db.profile.sandblast then
		self:Ability("sandblast"):IntervalBar(L["bar_sandBlastCd"], timer.sandBlastCd[1], timer.sandBlastCd[2], icon.sandBlast, true, color.sandBlast)
	end

	if self.db.profile.emerge then
		self:Ability("emerge"):Message(L["msg_emerge"], "Important", false, nil, false)
		self:Ability("emerge"):Sound("Beware")
		self:PossibleSubmerge()
	end
end

function module:PossibleSubmerge()
	self:Ability("emerge"):Bar(L["bar_submergePossible"], timer.nextSubmerge, icon.submerge, true, color.submerge)
	self:Ability("emerge"):Countdown(L["bar_submergePossible"], timer.nextSubmerge)
	self:Ability("emerge"):DelayedWarningSign(timer.nextSubmerge - 3, icon.submerge, 0.7)
	self:Ability("emerge"):Say("runaway"):DelayedSound(timer.nextSubmerge - 3, "RunAway")
end

function module:Submerge()
	phase = "submerged"

	self:CancelDelayedWarningSign(icon.sweep)
	self:CancelDelayedWarningSign(icon.submerge)
	self:CancelDelayedSound("RunAway")
	self:CancelDelayedBar(L["bar_sweepCd"])
	self:CancelDelayedBar(L["bar_sandBlastCd"])

	self:RemoveBar(L["bar_sweepCd"])
	self:RemoveBar(L["bar_sandBlastCd"])
	self:RemoveBar(L["bar_submergePossible"])

	if self.db.profile.emerge then
		local nextEmerge = timer.nextEmerge
		if submergeCastAt and GetTime() - submergeCastAt < 5 then
			nextEmerge = timer.emergeAfterCast
		end
		self:Ability("emerge"):Bar(L["bar_submergeDuration"], nextEmerge, icon.submerge, true, color.submerge)
		self:Ability("emerge"):Countdown(L["bar_submergeDuration"], nextEmerge)
		self:Ability("emerge"):Say("runaway"):Message(L["msg_submerge"], "Important", false, nil, false)
		self:Ability("emerge"):Say("runaway"):Sound("RunAway")

		self:Ability("emerge"):DelayedWarningSign(nextEmerge - 10, icon.collapse, 0.7)
		self:Ability("emerge"):Say("runaway"):DelayedMessage(nextEmerge - 10, L["msg_collapse"], "Urgent", false, nil, false)
	end
end

function module:Berserk()
	phase = "berserk"

	self:CancelScheduledEvent("OuroSubmergeCheck")

	self:RemoveBar(L["bar_submergePossible"])
	self:CancelDelayedWarningSign(icon.submerge)
	self:CancelDelayedSound("RunAway")

	if self.db.profile.berserk then
		self:Ability("berserk"):Message(L["msg_berserk"], "Urgent", false, nil, false)
		self:Ability("berserk"):Sound("Beware")
		self:Ability("berserk"):WarningSign(icon.enrage, 0.7)
	end
	if self.db.profile.popcorn then
		self:BerserkPopcorn()
		self:ScheduleRepeatingEvent("OuroBerserkPopcorn", self.BerserkPopcorn, timer.berserkPopcorn, self)
	end
end

function module:BerserkPopcorn()
	self:Ability("popcorn"):Bar(L["bar_berserkPopcorn"], timer.berserkPopcorn, icon.popcorn, true, color.popcorn)
	self:Ability("popcorn"):Countdown(L["bar_berserkPopcorn"], timer.berserkPopcorn)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	berserkAnnounced = keep("berserkAnnounced", berserkAnnounced)
	ouroCurrentTarget = keep("ouroCurrentTarget", ouroCurrentTarget)
	ouroMarked = keep("ouroMarked", ouroMarked)
	phase = keep("phase", phase)
	submergeCastAt = keep("submergeCastAt", submergeCastAt, "time")
end)
