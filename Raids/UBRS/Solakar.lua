
local module, L = BigWigs:ModuleDeclaration("Solakar Flamewreath", "Blackrock Spire")
local hatcher = AceLibrary("Babble-Boss-2.2")["Rookery Hatcher"]
local guardian = AceLibrary("Babble-Boss-2.2")["Rookery Guardian"]

module.revision = 30025
module.enabletrigger = {module.translatedName, hatcher, guardian}
module.toggleoptions = {"waves", "warstomp", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	waves = "bar message sound",
	warstomp = "bar countdown",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Blackrock Spire"],
	AceLibrary("Babble-Zone-2.2")["Blackrock Spire"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Solakar",
	
	waves_cmd = "waves",
	waves_name = "Waves",
	waves_desc = "Warn for Waves.",
	
	warstomp_cmd = "warstomp",
	warstomp_name = "Warstomp",
	warstomp_desc = "Warn for Warstomp.",
		
	trigger_warstomp = "Solakar Flamewreath's War Stomp",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	bar_warstomp = "Stun!",
	
	trigger_engage = "Intruders are destroying our eggs!  Stop!!",--CHAT_MSG_MONSTER_YELL
	
	msg_wave1 = "Wave 1/5 -- 2 Rookery Hatcher / Guardian",
	bar_timeToWave2 = "Wave 2/5 Spawns",
	
	msg_wave2 = "Wave 2/5 -- 2 Rookery Hatcher / Guardian",
	bar_timeToWave3 = "Wave 3/5 Spawns",
	
	msg_wave3 = "Wave 3/5 -- 2 Rookery Hatcher / Guardian",
	bar_timeToWave4 = "Wave 4/5 Spawns",
	
	msg_wave4 = "Wave 4/5 -- 2 Rookery Hatcher / Guardian",
	bar_timeToWave5 = "Wave 5/5 Spawns",
	
	msg_wave5 = "Wave 5/5 -- 2 Rookery Hatcher / Guardian",
	bar_timeToBoss = "Solakar spawns",
	
	trigger_bossSpawn = "I am here! Now, puny little worms, you will pay for your intrusion!",--CHAT_MSG_MONSTER_YELL
	msg_bossSpawn = "Solakar spawned!",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "Solakar",
	
	waves_cmd = "waves",
    waves_name = "波次",
    waves_desc = "波次警告。",
	
	warstomp_cmd = "warstomp",
    warstomp_name = "战争践踏",
    warstomp_desc = "战争践踏出现时进行警告",
		
	trigger_warstomp = "Solakar Flamewreath's War Stomp",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
    bar_warstomp = "眩晕！",
	
	trigger_engage = "Intruders are destroying our eggs!  Stop!!",--CHAT_MSG_MONSTER_YELL
	
    msg_wave1 = "波次 1/5 -- 2 孵化者 / 守护者",
    bar_timeToWave2 = "波次 2/5 出现",
	
    msg_wave2 = "波次 2/5 -- 2 孵化者 / 守护者",
    bar_timeToWave3 = "波次 3/5 出现",
	
    msg_wave3 = "波次 3/5 -- 2 孵化者 / 守护者",
    bar_timeToWave4 = "波次 4/5 出现",
	
    msg_wave4 = "波次 4/5 -- 2 孵化者 / 守护者",
    bar_timeToWave5 = "波次 5/5 出现",
	
    msg_wave5 = "波次 5/5 -- 2 孵化者 / 守护者",
    bar_timeToBoss = "索拉卡·火冠出现",
	
	trigger_bossSpawn = "I am here! Now, puny little worms, you will pay for your intrusion!",--CHAT_MSG_MONSTER_YELL
    msg_bossSpawn = "索拉卡·火冠出现了！",
} end )
local timer = {
	firstWave = 5,--after the Father Flame is used (server's script)
	nextWave = {30,40},--then between two waves, and before Solakar
	warstomp = 5,
}
local icon = {
	waves = "Inv_Misc_Pocketwatch_01",
	warstomp = "ability_bullrush",
}
local syncName = {
	bossSpawn = "solakarBossSpawn"..module.revision,
	warstomp = "solakarWarstomp"..module.revision,
}
local color = {
	waves = "White",
	warstomp = "Black",
}

local engagedAt = 0

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--debug

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_warstomp
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_warstomp
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_warstomp

	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")--trigger_engage, trigger_bossNext

	self:ThrottleSync(2, syncName.bossSpawn)
	self:ThrottleSync(6, syncName.warstomp)
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
end

function module:OnEngage()
	engagedAt = GetTime()
	if not self.db.profile.waves then
		return
	end
	self:Ability("waves"):Message(L["msg_wave1"])
	local earliest, latest = timer.nextWave[1], timer.nextWave[2]
	self:Ability("waves"):IntervalBar(L["bar_timeToWave2"], timer.firstWave + earliest, timer.firstWave + latest, icon.waves, true, color.waves)

	-- nothing tells that a wave comes: each one is counted in the middle of its interval
	local names = { "bar_timeToWave3", "bar_timeToWave4", "bar_timeToWave5", "bar_timeToBoss" }
	for i = 1, 4 do
		local at = timer.firstWave + i * (earliest + latest) / 2
		self:Ability("waves"):DelayedMessage(at, L["msg_wave"..(i + 1)])
		self:Ability("waves"):DelayedIntervalBar(at, L[names[i]], earliest, latest, icon.waves, true, color.waves)
	end
end

function module:OnDisengage()
end

-- Not at the end of the combat: the raid may be out of combat between two waves, which come on
-- their own. The yell that starts the event tells the next try (CHAT_MSG_MONSTER_YELL).
function module:CheckForWipe()
end

function module:OnRegister()
	self:RegisterEvent("MINIMAP_ZONE_CHANGED")
end
function module:MINIMAP_ZONE_CHANGED(msg)
	if not self.core:InZone("The Rookery", GetMinimapZoneText()) or self.core:IsModuleActive(module.translatedName) then
		return
	end

	self.core:EnableModule(module.translatedName)
end

function module:CHAT_MSG_MONSTER_YELL(msg, sender)
	if string.find(msg, L["trigger_engage"]) then
		-- still engaged from the last try
		if self.engaged and GetTime() - engagedAt > 5 then
			self:TriggerEvent("BigWigs_RebootModule", self:ToString())
		end
		module:SendEngageSync()
		
	elseif msg == L["trigger_bossSpawn"] then
		self:Sync(syncName.bossSpawn)
	end
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)
end

function module:Event(msg)
	if string.find(msg, L["trigger_warstomp"]) then
		self:Sync(syncName.warstomp)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.bossSpawn then
		self:BossSpawn()
	
	elseif sync == syncName.warstomp and self.db.profile.warstomp then
		self:Warstomp()
	end
end


function module:BossSpawn()
	self:CancelDelayedMessage(L["msg_wave2"])
	self:CancelDelayedMessage(L["msg_wave3"])
	self:CancelDelayedMessage(L["msg_wave4"])
	self:CancelDelayedMessage(L["msg_wave5"])
	
	self:CancelDelayedBar(L["bar_timeToWave3"])
	self:CancelDelayedBar(L["bar_timeToWave4"])
	self:CancelDelayedBar(L["bar_timeToWave5"])
	self:CancelDelayedBar(L["bar_timeToBoss"])
	
	self:RemoveBar(L["bar_timeToWave2"])
	self:RemoveBar(L["bar_timeToWave3"])
	self:RemoveBar(L["bar_timeToWave4"])
	self:RemoveBar(L["bar_timeToWave5"])
	self:RemoveBar(L["bar_timeToBoss"])
	
	self:Message(L["msg_bossSpawn"], "Urgent", false, nil, false) -- no ability: it has no option
end

function module:Warstomp()
	self:Ability("warstomp"):Bar(L["bar_warstomp"], timer.warstomp, icon.warstomp, true, color.warstomp)
	self:Ability("warstomp"):Countdown(L["bar_warstomp"], timer.warstomp)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	engagedAt = keep("engagedAt", engagedAt, "time")
end)
