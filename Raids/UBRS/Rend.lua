local module, L = BigWigs:ModuleDeclaration("Warchief Rend Blackhand", "Blackrock Spire")

local gyth = AceLibrary("Babble-Boss-2.2")["Gyth"]
local rend = AceLibrary("Babble-Boss-2.2")["Warchief Rend Blackhand"]

module.revision = 30041
module.enabletrigger = {gyth, rend}
module.toggleoptions = {"flamebreath", "freeze", "dismount", "whirlwind", "enrage", -1, "waves", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	flamebreath = "bar countdown",
	freeze = "message sound sign for:magic",
	dismount = "message sound",
	whirlwind = "bar countdown",
	enrage = "message sound sign",
	waves = "bar countdown",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Blackrock Spire"],
	AceLibrary("Babble-Zone-2.2")["Blackrock Spire"],
}
--module.zonename = {
--	AceLibrary("AceLocale-2.2"):new("BigWigs")["Outdoor Raid Bosses Zone"],
--	AceLibrary("Babble-Zone-2.2")["Blackrock Spire"],
--	AceLibrary("Babble-Zone-2.2")["Upper Blackrock Spire"],
--}

L:RegisterTranslations("enUS", function() return {
	cmd = "Gyth",
	
	flamebreath_cmd = "flamebreath",
	flamebreath_name = "Flamebreath",
	flamebreath_desc = "Warn for Flamebreath.",
	
	freeze_cmd = "freeze",
	freeze_name = "Freeze",
	freeze_desc = "Prompts group to dispel your Freeze.",
	
	dismount_cmd = "dismount",
	dismount_name = "Dismount",
	dismount_desc = "Warn when Rend dismounts Gyth.",
	
	whirlwind_cmd = "whirlwind",
	whirlwind_name = "Whirlwind",
	whirlwind_desc = "Timer for Rend Whirlwind.",
	
	enrage_cmd = "enrage",
	enrage_name = "Enrage",
	enrage_desc = "Prompts Enrage.",
	
	waves_cmd = "waves",
	waves_name = "Waves",
	waves_desc = "Warn for Waves.",
	
	
	
	trigger_flamebreath = "Gyth begins to cast Flame Breath.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_flamebreathCd = "Casting Flamebreath CD",
	bar_flamebreathCast = "Flamebreath",
	
	trigger_freezeYou = "You are afflicted by Freeze.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_freezeOther = "^(.+) is afflicted by Freeze.",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_freezeHitYou = "Gyth's Freeze hits you",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE (OctoWoW logs show Freeze damage but no aura)
	trigger_freezeCritYou = "Gyth's Freeze crits you",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_freeze = "Dispel freeze!",

	trigger_dismount = "Gyth casts Summon Rend Blackhand.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
	msg_dismount = "Rend has dismounted!",
	
	trigger_whirlwind = "Warchief Rend Blackhand gains Whirlwind.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	bar_whirlwindCd = "Whirlwind CD",
	bar_whirlwindCast = "Whirlwind!",
	
	trigger_enrage = "Warchief Rend Blackhand gains Enrage.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS",
	msg_enrage = "Rend Enraged!",
	
	trigger_engage = "Excellent... it would appear as if the meddlesome insects have arrived just in time to feed my legion. Welcome, mortals!",--CHAT_MSG_MONSTER_YELL
	trigger_bossNext = "THIS CANNOT BE!!! Rend, deal with these insects.",--CHAT_MSG_MONSTER_YELL
	
	bar_beforeWave1 = "Waves start",
	bar_beforeWave2 = "Wave 2/7 starts",
	bar_beforeWave3 = "Wave 3/7 starts",
	bar_beforeWave4 = "Wave 4/7 starts",
	bar_beforeWave5 = "Wave 5/7 starts",
	bar_beforeWave6 = "Wave 6/7 starts",
	bar_beforeWave7 = "Wave 7/7 starts",
	bar_beforeWaveBoss = "Gyth",
	
	bar_waves1 = "Wave 1/7",
	bar_waves2 = "Wave 2/7",
	bar_waves3 = "Wave 3/7",
	bar_waves4 = "Wave 4/7",
	bar_waves5 = "Wave 5/7",
	bar_waves6 = "Wave 6/7",
	bar_waves7 = "Wave 7/7 - Boss next!",
} end )

local bwRendWaves = 0
local bwEngagedAt = nil

local rendDead = nil
local gythDead = nil
local bwPlayerIsAttacking = nil


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "Gyth",
	
	flamebreath_cmd = "flamebreath",
    flamebreath_name = "烈焰吐息",
    flamebreath_desc = "烈焰吐息出现时进行警告",
	
	freeze_cmd = "freeze",
    freeze_name = "冰冻",
    freeze_desc = "提示团队驱散你的冰冻效果。",
	
	dismount_cmd = "dismount",
    dismount_name = "下马",
    dismount_desc = "当雷德下马时进行警告",
	
	whirlwind_cmd = "whirlwind",
    whirlwind_name = "旋风斩",
    whirlwind_desc = "雷德旋风斩的计时器。",
	
	enrage_cmd = "enrage",
    enrage_name = "激怒",
    enrage_desc = "激怒提示。",
	
	waves_cmd = "waves",
    waves_name = "波次",
    waves_desc = "波次警告。",
	
	
	
	trigger_flamebreath = "Gyth begins to cast Flame Breath.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_flamebreathCd = "烈焰吐息冷却",
    bar_flamebreathCast = "烈焰吐息",
	
	trigger_freezeYou = "You are afflicted by Freeze.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_freezeOther = "^(.+) is afflicted by Freeze.",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
    msg_freeze = "驱散冰冻！",
	
	trigger_dismount = "Gyth casts Summon Rend Blackhand.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    msg_dismount = "雷德已经下马！",
	
	trigger_whirlwind = "Warchief Rend Blackhand gains Whirlwind.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    bar_whirlwindCd = "旋风斩冷却",
    bar_whirlwindCast = "旋风斩！",
	
	trigger_enrage = "Warchief Rend Blackhand gains Enrage.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS",
    msg_enrage = "雷德激怒了！",
	
	trigger_engage = "Excellent... it would appear as if the meddlesome insects have arrived just in time to feed my legion. Welcome, mortals!",--CHAT_MSG_MONSTER_YELL
	trigger_bossNext = "THIS CANNOT BE!!! Rend, deal with these insects.",--CHAT_MSG_MONSTER_YELL
	
    bar_beforeWave1 = "波次开始",
    bar_beforeWave2 = "波次 2/7 开始",
    bar_beforeWave3 = "波次 3/7 开始",
    bar_beforeWave4 = "波次 4/7 开始",
    bar_beforeWave5 = "波次 5/7 开始",
    bar_beforeWave6 = "波次 6/7 开始",
    bar_beforeWave7 = "波次 7/7 开始",
    bar_beforeWaveBoss = "Gyth",

    bar_waves1 = "波次 1/7",
    bar_waves2 = "波次 2/7",
    bar_waves3 = "波次 3/7",
    bar_waves4 = "波次 4/7",
    bar_waves5 = "波次 5/7",
    bar_waves6 = "波次 6/7",
    bar_waves7 = "波次 7/7 - 下一个是Boss！",
} end )
local timer = {
	beforeWave1 = 13.5,
	nextWave = 34.1,--logs: 33.4-34.8 s from a wave to the next one, whether it is dead or not
	beforeWaveBoss = 36.5,
	
	waves = 600,--need data
	
	firstFlamebreath = 8,
	flamebreathCd = {10,10.8},--after the 2 s cast; OctoWoW logs: Flame Breath every 12.0-12.6 s (n=10)
	flamebreathCast = 2,
	whirlwindCast = 1.9,
	firstWhirlwind = 24,--from dismount; logs: first Whirlwind 22.9-25.5 s after Rend's first ability (n=9)
	whirlwindCd = 21,--logs: never repeated within 21 s (one Whirlwind per kill)
}
local icon = {
	waves = "Inv_Misc_Pocketwatch_01",
	flamebreath = "Spell_fire_fire",
	freeze = "spell_frost_glacier",
	whirlwind = "ability_whirlwind",
	enrage = "spell_shadow_unholyfrenzy",
}
local color = {
	waves = "White",
	flameBreathCd = "Black",
	flameBreathCast = "Red",
	whirlwindCd = "White",
	whirlwindCast = "Blue",
}
local syncName = {
	flamebreath = "rendFlamebreath"..module.revision,
	freeze = "rendFreeze"..module.revision,
	dismount = "rendDismount"..module.revision,
	whirlwind = "rendWhirlwind"..module.revision,
	enrage = "rendEnrage"..module.revision,
	
	rendDead = "rendRendDead"..module.revision,
	gythDead = "rendGythDead"..module.revision,
	allDead = "rendAllDead"..module.revision,
	
	waves = "rendWaves"..module.revision,
}

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--debug
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_flamebreath
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_freezeYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_freezeOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_freezeOther
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_freezeHitYou, trigger_freezeCritYou

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Event") --trigger_dismount
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_whirlwind, trigger_enrage

	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")--trigger_engage, trigger_bossNext
	self:RegisterEvent("CHAT_MSG_MONSTER_SAY", "CHAT_MSG_MONSTER_YELL")--the same: some servers have Nefarius say them

	self:ThrottleSync(2, syncName.flamebreath)
	self:ThrottleSync(2, syncName.freeze)
	self:ThrottleSync(2, syncName.dismount)
	self:ThrottleSync(2, syncName.whirlwind)
	self:ThrottleSync(2, syncName.enrage)
	
	self:ThrottleSync(2, syncName.rendDead)
	self:ThrottleSync(2, syncName.gythDead)
	self:ThrottleSync(2, syncName.allDead)
	
	self:ThrottleSync(2, syncName.waves)
	-- the raid mark of the one each text is about (Plugins/MobMarks.lua)
	for _, key in ipairs({ "bar_flamebreathCd", "bar_flamebreathCast", "msg_freeze", "bar_beforeWaveBoss" }) do
		self:MobText(L[key], "Gyth")
	end
	for _, key in ipairs({ "bar_whirlwindCd", "bar_whirlwindCast", "msg_enrage", "msg_dismount" }) do
		self:MobText(L[key], "Warchief Rend Blackhand")
	end
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
	rendDead = nil
	gythDead = nil
end

function module:OnEngage()
	bwEngagedAt = GetTime()
	bwRendWaves = 0

	rendDead = nil
	gythDead = nil
	bwPlayerIsAttacking = nil

	if self.db.profile.waves then
		self:Ability("waves"):Bar(L["bar_beforeWave1"], timer.beforeWave1, icon.waves, true, color.waves)
		self:ScheduleEvent("RendNextWave", self.NextWave, timer.beforeWave1, self)
	end
end

function module:OnDisengage()
end

function module:CheckForWipe()
end

function module:OnRegister()
	self:RegisterEvent("MINIMAP_ZONE_CHANGED")
end

function module:MINIMAP_ZONE_CHANGED(msg)
	if not self.core:InZone("Blackrock Stadium", GetMinimapZoneText()) or self.core:IsModuleActive(module.translatedName) then
		return
	end

	self.core:EnableModule(module.translatedName)
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L["trigger_engage"] then
		-- nothing tells a wipe here: this yell during a fight means a new try
		if self.engaged and GetTime() - (bwEngagedAt or 0) > 10 then
			self:TriggerEvent("BigWigs_RebootModule", self:ToString())
		end
		module:SendEngageSync()
		
	elseif msg == L["trigger_bossNext"] then
		bwRendWaves = 8
		self:Sync(syncName.waves)
	end
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)

	if BigWigs:IsMobDeath(msg, gyth) then
		self:Sync(syncName.gythDead)
	elseif BigWigs:IsMobDeath(msg, rend) then
		self:Sync(syncName.rendDead)
	end
end

function module:Event(msg)
	if msg == L["trigger_flamebreath"] then
		self:Sync(syncName.flamebreath)
		
	elseif string.find(msg, L["trigger_freezeYou"]) or string.find(msg, L["trigger_freezeOther"])
		or string.find(msg, L["trigger_freezeHitYou"], 1, true) or string.find(msg, L["trigger_freezeCritYou"], 1, true) then
		self:Sync(syncName.freeze)
	
	elseif msg == L["trigger_dismount"] then
		self:Sync(syncName.dismount)
		
	elseif msg == L["trigger_whirlwind"] then
		self:Sync(syncName.whirlwind)
		
	elseif msg == L["trigger_enrage"] then
		self:Sync(syncName.enrage)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.flamebreath and self.db.profile.flamebreath then
		self:Flamebreath()
		
	elseif sync == syncName.freeze and self.db.profile.freeze then
		self:Freeze()
		
	elseif sync == syncName.dismount then
		if self.db.profile.dismount then
			self:Dismount()
		end
		if self.db.profile.whirlwind then
			self:Ability("whirlwind"):Bar(L["bar_whirlwindCd"], timer.firstWhirlwind, icon.whirlwind, true, color.whirlwindCd)
			self:Ability("whirlwind"):Countdown(L["bar_whirlwindCd"], timer.firstWhirlwind)
		end

	elseif sync == syncName.whirlwind and self.db.profile.whirlwind then
		self:Whirlwind()
		
	elseif sync == syncName.enrage and self.db.profile.enrage then
		self:Enrage()
		
	elseif sync == syncName.gythDead then
		self:GythDead()
	elseif sync == syncName.rendDead then
		self:RendDead()
	elseif sync == syncName.allDead then
		self:AllDead()
		
	elseif sync == syncName.waves then
		self:Waves()
	end
end

function module:Flamebreath()
	self:RemoveBar(L["bar_flamebreathCd"])
	self:Ability("flamebreath"):Bar(L["bar_flamebreathCast"], timer.flamebreathCast, icon.flamebreath, true, color.flameBreathCast)
	self:Ability("flamebreath"):DelayedIntervalBar(timer.flamebreathCast, L["bar_flamebreathCd"], timer.flamebreathCd[1], timer.flamebreathCd[2], icon.flamebreath, true, color.flameBreathCd)
end

function module:Freeze()
	self:Ability("freeze", nil, "magic"):Say("dispel"):Message(L["msg_freeze"], "Urgent", false, nil, false)
	
	self:Ability("freeze", nil, "magic"):WarningSign(icon.freeze, 1)
	self:Ability("freeze", nil, "magic"):Say("dispel"):Sound("Info")
end

function module:Dismount()
	self:Ability("dismount"):Message(L["msg_dismount"], "Important", false, nil, false)
	self:Ability("dismount"):Sound("Beware")
	
	bwPlayerIsAttacking = nil
	if IsRaidLeader() or IsRaidOfficer() then
		if UnitClass("Player") ~= "Rogue" and UnitClass("Player") ~= "Druid" then
			if PlayerFrame.inCombat then
				bwPlayerIsAttacking = true
			end
			
			TargetByName(BigWigs:MobName("Warchief Rend Blackhand"),true)
			if BigWigs:IsMob(UnitName("target"), "Warchief Rend Blackhand") then
				SetRaidTarget("target",6)
			end
			TargetLastTarget()
			if bwPlayerIsAttacking == true then
				AttackTarget()
			end
		end
	end
end

function module:Whirlwind()
	self:RemoveBar(L["bar_whirlwindCd"])
	self:Ability("whirlwind"):Bar(L["bar_whirlwindCast"], timer.whirlwindCast, icon.whirlwind, true, color.whirlwindCast)
	self:Ability("whirlwind"):DelayedBar(timer.whirlwindCast, L["bar_whirlwindCd"], timer.whirlwindCd, icon.whirlwind, true, color.whirlwindCd)
	self:Ability("whirlwind"):Countdown(L["bar_whirlwindCd"], timer.whirlwindCast + timer.whirlwindCd)
end

function module:Enrage()
	self:Ability("enrage"):Message(L["msg_enrage"], "Important", false, nil, false)
	self:Ability("enrage"):WarningSign(icon.enrage, 0.7)
end

function module:GythDead()
	self:RemoveBar(L["bar_flamebreathCd"])
	gythDead = true
	if gythDead and rendDead then
		self:Sync(syncName.allDead)
	end
end

function module:RendDead()
	rendDead = true
	if gythDead and rendDead then
		self:Sync(syncName.allDead)
	end
end

function module:AllDead()
	self:SendBossDeathSync()
end

-- The waves come on a fixed clock, dead or not. Each client counts them from the engage yell.
function module:NextWave()
	if bwRendWaves >= 7 then return end -- (Gyth's yell came)
	bwRendWaves = bwRendWaves + 1

	self:RemoveBar(L["bar_beforeWave"..bwRendWaves])
	if bwRendWaves > 1 then
		self:RemoveBar(L["bar_waves"..(bwRendWaves - 1)])
	end
	self:Ability("waves"):Bar(L["bar_waves"..bwRendWaves], timer.waves, icon.waves, true, color.waves)
	if bwRendWaves < 7 then
		self:Ability("waves"):Bar(L["bar_beforeWave"..(bwRendWaves + 1)], timer.nextWave, icon.waves, true, color.waves)
		self:Ability("waves"):Countdown(L["bar_beforeWave"..(bwRendWaves + 1)], timer.nextWave)
		self:ScheduleEvent("RendNextWave", self.NextWave, timer.nextWave, self)
	end
end

-- Gyth's yell, after the last wave. Older versions send this sync for each wave too: only the one
-- that comes with the yell counts.
function module:Waves()
	if bwRendWaves ~= 8 then return end

	for i = 1, 7 do
		self:RemoveBar(L["bar_beforeWave"..i])
		self:RemoveBar(L["bar_waves"..i])
	end
	self:CancelScheduledEvent("RendNextWave")
	if self.db.profile.waves then
		self:Ability("waves"):Bar(L["bar_beforeWaveBoss"], timer.beforeWaveBoss, icon.waves, true, color.waves)
	end
	if self.db.profile.flamebreath then
		self:Ability("flamebreath"):DelayedBar(timer.beforeWaveBoss, L["bar_flamebreathCd"], timer.firstFlamebreath, icon.flamebreath, true, color.flameBreathCd)
		self:Ability("flamebreath"):Countdown(L["bar_flamebreathCd"], timer.beforeWaveBoss + timer.firstFlamebreath)
	end
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	bwRendWaves = keep("bwRendWaves", bwRendWaves)
	bwEngagedAt = keep("bwEngagedAt", bwEngagedAt, "time")
	rendDead = keep("rendDead", rendDead)
	gythDead = keep("gythDead", gythDead)
	bwPlayerIsAttacking = keep("bwPlayerIsAttacking", bwPlayerIsAttacking, "mine")
end)
