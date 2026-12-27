
local module, L = BigWigs:ModuleDeclaration("Grizikil", "Karazhan")

module.revision = 30024
module.enabletrigger = module.translatedName
module.toggleoptions = {"rainoffire", "flamewave", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	rainoffire = "bar message sound sign countdown",
	flamewave = "bar message sound sign countdown",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Tower of Karazhan"],
	AceLibrary("Babble-Zone-2.2")["Tower of Karazhan"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Grizikil",
	
	rainoffire_cmd = "rainoffire",
	rainoffire_name = "Rain of Fire Alert",
	rainoffire_desc = "Warn for Rain of Fire",

	flamewave_cmd = "flamewave",
	flamewave_name = "Flamewave Alert",
	flamewave_desc = "Warn for Flamewave",
	
	
	
	trigger_rainOfFireYou = "You suffer (.+) Fire damage from Grizikil's Grellkin Rain of Fire.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	msg_rainOfFireYou = "Get out of Rain of Fire!",
	
	trigger_flamewave = "Grizikil is afflicted by Flamewave.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE
	trigger_flamewaveFade = "Flamewave fades from Grizikil.",--CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_flamewave = "Flamewave",
	msg_flamewave = "Flamewave, melee run out!",
	
	trigger_engage = "Whats this? You're here for the orb?! ITS MINE, Grellkin, get them!",--CHAT_MSG_MONSTER_YELL
	
	msg_pullAll = "Pull --ALL-- imp packs before engaging Grizikil!",

	bar_flamewaveCd = "Flamewave CD",
	trigger_rainOfFireCast = "Grizikil begins to cast Grellkin Rain of Fire.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_rainOfFireCast = "Rain of Fire cast",
	bar_rainOfFireCd = "Rain of Fire CD",
	msg_rainOfFireCast = "Rain of Fire incoming - watch your feet!",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Grizikil",

    rainoffire_cmd = "rainoffire",
    rainoffire_name = "火焰之雨警报",
    rainoffire_desc = "火焰之雨出现时进行警告",

    flamewave_cmd = "flamewave",
    flamewave_name = "烈焰波警报",
    flamewave_desc = "烈焰波出现时进行警告",
    

    
    trigger_rainOfFireYou = "You suffer (.+) Fire damage from Grizikil's Grellkin Rain of Fire.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    msg_rainOfFireYou = "离开火焰之雨区域！",
    
    trigger_flamewave = "Grizikil is afflicted by Flamewave.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE
    trigger_flamewaveFade = "Flamewave fades from Grizikil.",--CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_flamewave = "烈焰波",
    msg_flamewave = "烈焰波，近战快躲开！",
    
    trigger_engage = "Whats this? You're here for the orb?! ITS MINE, Grellkin, get them!",--CHAT_MSG_MONSTER_YELL
    
    msg_pullAll = "在与格里兹基尔交战前，拉清--所有--小鬼群！",
} end )
local timer = {
	flamewave = 9,
	--OctoWoW: first Flamewave 30-32.5 sec into the fight whatever his health,
		--the next one 27.3-30.4 after it started
	flamewaveFirstCd = {30, 32.5},
	flamewaveCd = {27, 30.5},
	--Rain of Fire: 3 sec cast; first cast starts 14.3-15 in, then 11-15.5 apart
	rainOfFireCast = 3,
	rainOfFireFirstCd = 14.3,
	rainOfFireCd = {11, 15.5},
}
local icon = {
	rainOfFire = "spell_shadow_rainoffire",
	flamewave = "spell_fire_incinerate",
}
local color = {
	flamewave = "Red",
	flamewaveCd = "Orange",
	rainOfFireCast = "Yellow",
	rainOfFireCd = "White",
}
local syncName = {
	rainOfFire = "GrizikilRainOfFire"..module.revision,
	flamewave = "GrizikilFlamewave"..module.revision,
	flamewaveFade = "GrizikilFlamewaveFade"..module.revision,
}

--module:RegisterYellEngage(L["trigger_engage"])

function module:OnEnable()
	self:Message(L["msg_pullAll"], "Urgent", false, nil, false) -- no ability: it has no option
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_rainOfFireYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "Event")--trigger_flamewave
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_flamewaveFade
	
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")--trigger_engage
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")--trigger_rainOfFireCast

	self:ThrottleSync(5, syncName.flamewave)
	self:ThrottleSync(5, syncName.flamewaveFade)
	self:ThrottleSync(5, syncName.rainOfFire)
end

function module:OnEngage()
	if self.db.profile.flamewave then
		self:Ability("flamewave"):IntervalBar(L["bar_flamewaveCd"], timer.flamewaveFirstCd[1], timer.flamewaveFirstCd[2], icon.flamewave, true, color.flamewaveCd)
	end
	if self.db.profile.rainoffire then
		self:Ability("rainoffire"):Bar(L["bar_rainOfFireCd"], timer.rainOfFireFirstCd, icon.rainOfFire, true, color.rainOfFireCd)
		self:Ability("rainoffire"):Countdown(L["bar_rainOfFireCd"], timer.rainOfFireFirstCd)
	end
end

function module:OnDisengage()
end

function module:CHAT_MSG_MONSTER_YELL(msg, sender)
	if msg == L["trigger_engage"] then
		module:SendEngageSync()
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_rainOfFireYou"]) then
		if self.db.profile.rainoffire then
			self:Ability("rainoffire"):WarningSign(icon.rainOfFire, 0.7)
			self:Ability("rainoffire"):Say("move"):Message(L["msg_rainOfFireYou"], "Important", false, nil, false)
			self:Ability("rainoffire"):Say("move"):Sound("Info")
		end
	
	elseif msg == L["trigger_rainOfFireCast"] then
		self:Sync(syncName.rainOfFire)
	elseif msg == L["trigger_flamewave"] then
		self:Sync(syncName.flamewave)
	
	elseif msg == L["trigger_flamewaveFade"] then
		self:Sync(syncName.flamewaveFade)
	
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.flamewave and self.db.profile.flamewave then
		self:Flamewave()
	elseif sync == syncName.flamewaveFade and self.db.profile.flamewave then
		self:FlamewaveFade()
	elseif sync == syncName.rainOfFire and self.db.profile.rainoffire then
		self:RainOfFireCast()
	end
end

function module:RainOfFireCast()
	self:Ability("rainoffire"):Bar(L["bar_rainOfFireCast"], timer.rainOfFireCast, icon.rainOfFire, true, color.rainOfFireCast)
	self:Ability("rainoffire"):IntervalBar(L["bar_rainOfFireCd"], timer.rainOfFireCd[1], timer.rainOfFireCd[2], icon.rainOfFire, true, color.rainOfFireCd)
	self:Ability("rainoffire"):Message(L["msg_rainOfFireCast"], "Attention", false, nil, false)
end

function module:Flamewave()
	self:Ability("flamewave"):IntervalBar(L["bar_flamewaveCd"], timer.flamewaveCd[1], timer.flamewaveCd[2], icon.flamewave, true, color.flamewaveCd)
	self:Ability("flamewave"):Bar(L["bar_flamewave"], timer.flamewave, icon.flamewave, true, color.flamewave)
	self:Ability("flamewave"):Countdown(L["bar_flamewave"], timer.flamewave)
	self:Ability("flamewave"):Message(L["msg_flamewave"], "Urgent", false, nil, false)
	self:Ability("flamewave"):WarningSign(icon.flamewave, 1)
	self:Ability("flamewave"):Sound("Beware")
end

function module:FlamewaveFade()
	self:RemoveBar(L["bar_flamewave"])
end
