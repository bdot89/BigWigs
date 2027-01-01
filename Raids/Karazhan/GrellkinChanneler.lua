local module, L = BigWigs:ModuleDeclaration("Grellkin Channeler", "Karazhan")

module.revision = 30242
module.enabletrigger = module.translatedName
module.toggleoptions = {"grellfire", "interrupt"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	grellfire = "bar message sound countdown me",
	interrupt = "sound sign for:interrupt",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Tower of Karazhan"],
	AceLibrary("Babble-Zone-2.2")["Tower of Karazhan"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "grellkinchanneler",

	grellfire_cmd = "grellfire",
	grellfire_name = "Grellfire Alert",
	grellfire_desc = "Warn for Grellfire (6 s cast, over 2000 Holy damage to one player) and tell who it is cast on. Out of the Channeler's line of sight when the cast ends, they are not hit. Needs SuperWoW to tell who.",

	interrupt_cmd = "interrupt",
	interrupt_name = "Grellfire Interrupt Alert",
	interrupt_desc = "Big icon and sound when a Channeler casts Grellfire, for those who can interrupt it",


	trigger_grellfire = "Grellkin Channeler begins to cast Grellfire.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_grellfire = "Grellfire: %s",
	bar_grellfireUnknown = "Grellfire",
	msg_grellfireYou = "Grellfire on YOU in %d s: HIDE!",
	msg_grellfireOther = "Grellfire on %s",
	msg_grellfireUnknown = "Casting Grellfire",
	sign_interrupt = "Interrupt!",
} end )

module.defaultDB = {
	bosskill = nil,
}

local timer = {
	grellfireCast = 6,
}
local icon = {
	grellfire = "Spell_Holy_SearingLight",
}
local color = {
	grellfire = "Yellow",
	grellfireYou = "Red",
}

local GRELLFIRE = 57089

-- Each Channeler by its GUID: several cast at the same time, at times on the same player. A cast landed (CAST)
-- or not (FAIL: interrupted, its caster dead, its target hidden) in all 245 of the logs but one.
-- [GUID] = { bar = text, large = its large text if it is on the player, ends = GetTime() }
-- not kept: casts, over in 6 s, before the client is back
local casts = {}

function module:OnEnable()
	casts = {}
	if SUPERWOW_VERSION then
		self:RegisterEvent("UNIT_CASTEVENT")
	else -- neither who casts nor on whom
		self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")--trigger_grellfire
	end
end

function module:OnEngage()
end

function module:OnDisengage()
	for guid in pairs(casts) do self:CastOver(guid) end
end

function module:UNIT_CASTEVENT(caster, target, action, spell, castTime)
	if spell ~= GRELLFIRE or type(caster) ~= "string" then return end
	if action == "START" then
		self:Grellfire(caster, target, castTime and castTime > 0 and castTime / 1000 or timer.grellfireCast) -- (longer with Curse of Tongues)
	elseif action == "CAST" or action == "FAIL" then
		self:CastOver(caster)
	end
end

function module:Event(msg)
	if msg == L["trigger_grellfire"] then
		self:Grellfire(nil, nil, timer.grellfireCast)
	end
end

-- its FAIL should have come already
function module:OnEnemyDeath(msg)
	if next(casts) and BigWigs:IsMobDeath(msg, "Grellkin Channeler") then
		self:ScheduleEvent("GrellkinChannelerDead", self.CheckDead, 0.2, self)
	end
end
function module:CheckDead()
	for guid in pairs(casts) do
		if UnitIsDead(guid) then self:CastOver(guid) end
	end
end

local function playerName(guid)
	local ok, name = pcall(UnitName, guid)
	if ok and name and name ~= "" and name ~= UNKNOWNOBJECT and name ~= UKNOWNBEING then return name end
end

-- the text of a bar that no other Channeler has now
local function freeBar(text)
	local n, now = 1, GetTime()
	while true do
		local try, taken = n > 1 and text .. " " .. n or text, false
		for _, cast in pairs(casts) do
			if cast.bar == try and cast.ends > now then taken = true end
		end
		if not taken then return try end
		n = n + 1
	end
end

function module:Grellfire(caster, target, seconds)
	local player = target and playerName(target)
	local mine = player and player == UnitName("player")
	local bar = player and string.format(L["bar_grellfire"], player) or L["bar_grellfireUnknown"]
	local you = string.format(L["msg_grellfireYou"], math.floor(seconds + 0.5))
	local other = player and string.format(L["msg_grellfireOther"], player) or L["msg_grellfireUnknown"]

	if caster then
		self:CastOver(caster) -- (one whose end was not seen)
		bar = freeBar(bar)
		casts[caster] = { bar = bar, ends = GetTime() + seconds }
		self:MobText(bar, caster)
		self:MobText(mine and you or other, caster) -- (its raid mark)
	end

	if self.db.profile.grellfire then
		self:Ability("grellfire", player):Bar(bar, seconds, icon.grellfire, true, mine and color.grellfireYou or color.grellfire)
		if mine then self:Ability("grellfire", player):Countdown(bar, seconds) end
		-- (not in the raid warnings: one every few seconds)
		if player then -- (without the large letters it still says to hide)
			self:Ability("grellfire", player):Say("runaway"):OnYou(you, not mine and other or nil, mine and "Important" or "Attention", true, mine and "Beware" or false)
			if mine and caster then casts[caster].large = self.shownOnYou end
		else -- (OnYou without a name would be about this player)
			self:Ability("grellfire"):Message(other, "Attention", true, false)
		end
	end
	if self.db.profile.interrupt then
		self:AbilityFor("interrupt", nil, "interrupt"):WarningSign(icon.grellfire, seconds, false, L["sign_interrupt"])
		if not (mine and self.db.profile.grellfire) then -- (they have just heard that they must hide)
			self:AbilityFor("interrupt", nil, "interrupt"):Say("interrupt"):Sound("Info")
		end
	end
end

-- landed or not: nothing of it stays, and nothing of the others goes
function module:CastOver(guid)
	local cast = casts[guid]
	if not cast then return end
	casts[guid] = nil
	self:RemoveBar(cast.bar)
	local now, another, large = GetTime(), false, cast.large
	for _, c in pairs(casts) do
		if c.ends > now then
			another = true
			if c.large == large then large = nil end -- (the same text, both without a raid mark)
		end
	end
	self:RemoveOnYou(large)
	if not another then self:RemoveWarningSign(icon.grellfire) end
end
