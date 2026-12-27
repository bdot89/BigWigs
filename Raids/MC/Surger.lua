
local module, L = BigWigs:ModuleDeclaration("Lava Surger", "Molten Core")

module.revision = 30074
module.enabletrigger = module.translatedName
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.toggleoptions = {"surge"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	surge = "message sound sign me",
}
module.trashMod = true
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Molten Core"],
	AceLibrary("Babble-Zone-2.2")["Molten Core"],
}
module.defaultDB = {
	bosskill = nil,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "LavaSurger",

	surge_cmd = "surge",
	surge_name = "Surge Alert",
	surge_desc = "Warn for Surge",
	
	
	trigger_surge = "Lava Surger's Surge hits (.+) for", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	trigger_surgeCrit = "Lava Surger's Surge crits (.+) for", --same events, critical hit
	msg_surge = " failed to stack on the Surger",
	msg_surgeYou = "S T A C K on the Surger",
	msg_surgeUnknown = "Someone failed to stack on the Surger",
} end )

local icon = {
	surge = "ability_warrior_charge",
}
-- "<Surger's GUID> <target>": a new name, so that the older versions' LavaSurgerSurge30073,
-- one for each player hit, is not listened to anymore
local syncName = {
	charge = "LavaSurgerCharge"..module.revision,
}

-- Surge charges the farthest player and also hits everyone around them. Only the cast tells who was
-- charged: in 522 charges (Molten Core logs), its target was hit or resisted it in 521 (the hits of the
-- other one are not in the log), but was the first one hit in only 11% of those that hit several.
local SURGE_SPELL = 19196
local HITS_WAIT = 1 -- from the first hit: the target's name, from another raider, has come by then
local HITS_LAST = 2 -- hits this long after an alert are the same charge (the last one 1.3 s after the cast)

local lastAlert = nil

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_surge
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_surge
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_surge
	
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT", "CastEvent")
	elseif GetUnitField then -- nampower (CVar NP_EnableSpellGoEvents)
		self:RegisterEvent("SPELL_GO_OTHER", "SpellGo")
	end
	
	lastAlert = nil
	self:ThrottleSync(3, syncName.charge) -- the same Surger charges again after 4.4 s at the soonest
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:CastEvent(casterGuid, targetGuid, action, spellId)
	if spellId == SURGE_SPELL and action == "CAST" then
		self:Charge(casterGuid, targetGuid)
	end
end

function module:SpellGo(itemId, spellId, casterGuid, targetGuid)
	if spellId == SURGE_SPELL then
		self:Charge(casterGuid, targetGuid)
	end
end

function module:Charge(casterGuid, targetGuid)
	if type(casterGuid) ~= "string" or type(targetGuid) ~= "string" then return end
	local ok, name = pcall(UnitName, targetGuid)
	-- too far to be known here: a raider closer to them tells
	if not ok or not name or name == "" or name == UNKNOWNOBJECT or name == UKNOWNBEING then return end
	self:Sync(syncName.charge .. " " .. string.upper(casterGuid) .. " " .. name)
end

-- The hits don't tell who was charged, only that there was a charge: one alert without a name,
-- unless someone in the raid saw the cast.
function module:Event(msg)
	if not string.find(msg, L["trigger_surge"]) and not string.find(msg, L["trigger_surgeCrit"]) then return end
	if lastAlert and GetTime() - lastAlert < HITS_LAST then return end
	if not self:IsEventScheduled("LavaSurgerHits") then
		self:ScheduleEvent("LavaSurgerHits", self.SurgeUnknown, HITS_WAIT, self)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.charge and rest then
		local _, _, surger, target = string.find(rest, "^(%S+) (.+)$")
		if target then
			self:Surge(target, surger)
		end
	end
end


function module:Surge(target, surger)
	self:CancelScheduledEvent("LavaSurgerHits")
	lastAlert = GetTime()
	if not self.db.profile.surge then return end
	if target == UnitName("Player") then
		self:MobText(L["msg_surgeYou"], surger, 1) -- (its raid mark)
		self:Ability("surge", target):Message(L["msg_surgeYou"], "Personal", false, nil, false)
		self:Ability("surge", target):Sound("Beware")
		self:Ability("surge", target):WarningSign(icon.surge, 0.7)
	else
		self:MobText(target..L["msg_surge"], surger, 1)
		self:Ability("surge", target):Message(target..L["msg_surge"], "Important", false, nil, false)
	end
end

function module:SurgeUnknown()
	lastAlert = GetTime()
	if self.db.profile.surge then
		self:Ability("surge"):Message(L["msg_surgeUnknown"], "Important", false, nil, false)
	end
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	lastAlert = keep("lastAlert", lastAlert, "mine")
end)
