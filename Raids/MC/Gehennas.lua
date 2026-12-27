
local module, L = BigWigs:ModuleDeclaration("Gehennas", "Molten Core")

module.revision = 30208
module.enabletrigger = module.translatedName
module.toggleoptions = {"curse", "rain", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	curse = "bar message sound sign for:curse",
	rain = "sound sign",
}
module.wipemobs = {"Flamewaker"}

-- No log of him yet: everything here comes from the script of the test server (boss_gehennas.cpp)
-- and Spell.dbc. He yells nothing.
L:RegisterTranslations("enUS", function() return {
	cmd = "Gehennas",

	curse_cmd = "curse",
	curse_name = "Gehennas' Curse Alert",
	curse_desc = "Warn for Gehennas' Curse (healing taken cut for 5 minutes), with a bar for the next one",

	rain_cmd = "rain",
	rain_name = "Rain of Fire Alert",
	rain_desc = "Warn when you are standing in Rain of Fire",

	trigger_curse = "afflicted by Gehennas' Curse.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_curse2 = "Gehennas' Curse was resisted", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_curseCd = "Next Gehennas' Curse",
	msg_curse = "Gehennas' Curse - Decurse!",

	trigger_rain = "You are afflicted by Rain of Fire.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_rain2 = "You suffer (.+) Fire damage from Gehennas's Rain of Fire.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_rain3 = "You absorb Gehennas's Rain of Fire.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	warn_rain = "Move!",
} end)

local timer = {
	curseFirstCd = {5,10},
	curseCd = {25,30},
}
local icon = {
	curse = "Spell_Shadow_GatherShadows",
	rain = "Spell_Shadow_RainOfFire",
}
local color = {
	curse = "Blue",
}
local syncName = {
	curse = "GehennasCurse"..module.revision,
}

local CURSE = 19716

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_curse, trigger_rain, trigger_rain2, trigger_rain3
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_curse
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_curse

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_curse2
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_curse2
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_curse2

	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --Gehennas' Curse, in any language
	end

	-- one cast curses many players
	self:ThrottleSync(5, syncName.curse)
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
end

function module:OnEngage()
	if self.db.profile.curse then
		self:Ability("curse"):IntervalBar(L["bar_curseCd"], timer.curseFirstCd[1], timer.curseFirstCd[2], icon.curse, true, color.curse)
	end
end

function module:OnDisengage()
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)
end

function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell == CURSE and action == "CAST" then
		self:Sync(syncName.curse)
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_curse"], 1, true) or string.find(msg, L["trigger_curse2"], 1, true) then
		self:Sync(syncName.curse)

	elseif msg == L["trigger_rain"] or string.find(msg, L["trigger_rain2"]) or msg == L["trigger_rain3"] then
		self:Rain()
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.curse and self.db.profile.curse then
		self:Curse()
	end
end

function module:Curse()
	self:Ability("curse"):IntervalBar(L["bar_curseCd"], timer.curseCd[1], timer.curseCd[2], icon.curse, true, color.curse)
	self:AbilityFor("curse", nil, "curse"):Say("dispel"):Message(L["msg_curse"], "Urgent", false, nil, false)
	self:AbilityFor("curse", nil, "curse"):Say("dispel"):Sound("Info")
	self:AbilityFor("curse", nil, "curse"):WarningSign(icon.curse, 1)
end

function module:Rain()
	if not self.db.profile.rain then return end
	self:Ability("rain"):WarningSign(icon.rain, 2, true, L["warn_rain"])
	self:Ability("rain"):Sound("Info")
end
