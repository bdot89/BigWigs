local module, L = BigWigs:ModuleDeclaration("Grellkin Channeler", "Karazhan")

module.revision = 30246
module.enabletrigger = module.translatedName
module.toggleoptions = {"grellfire", "interrupt", "heal"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	grellfire = "bar message sound countdown me",
	interrupt = "sound sign for:interrupt",
	heal = "sound sign for:interrupt",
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

	heal_cmd = "heal",
	heal_name = "Grellkin Heal Interrupt Alert",
	heal_desc = "Big icon and sound when a Channeler casts Grellkin Heal (2.5 s cast, about 6000 health to one of the monsters), for those who can interrupt it. Several heals in a row: one sound every 5 seconds at most. While Grellfire is cast on you, no sound and no icon for the heals. Off by default.",


	trigger_grellfire = "Grellkin Channeler begins to cast Grellfire.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	trigger_heal = "Grellkin Channeler begins to cast Grellkin Heal.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
	bar_grellfire = "Grellfire: %s",
	bar_grellfireUnknown = "Grellfire",
	msg_grellfireYou = "Grellfire on YOU in %d s: HIDE!",
	msg_grellfireOther = "Grellfire on %s",
	msg_grellfireUnknown = "Casting Grellfire",
	sign_interrupt = "Interrupt!",
	sign_heal = "Interrupt the heal!",
} end )

module.defaultDB = {
	bosskill = nil,
	heal = false, -- (about 27 heals a raid, often several at once)
}

local timer = {
	grellfireCast = 6,
	healCast = 2.5,
	healSound = 5, -- (without it: up to 6 in 10 s in the logs; with it, 2)
}
local icon = {
	grellfire = "Spell_Holy_SearingLight",
	heal = "Spell_Holy_Heal",
}
local color = {
	grellfire = "Yellow",
	grellfireYou = "Red",
}

local GRELLFIRE, HEAL = 57089, 57090

-- Each Channeler by its GUID: several cast at the same time, at times on the same player. A cast landed (CAST)
-- or not (FAIL: interrupted, its caster dead, its target hidden) in all 245 of the logs but one.
-- [GUID] = { bar = text, large = its large text if it is on the player, mine = on the player, ends = GetTime() }; a heal: ends only
-- not kept: casts, over in 6 s, before the client is back
local casts = {}

-- One big icon for all the casts to interrupt. The one that matters most: Grellfire on the player, else a
-- heal (2.5 s), else Grellfire on someone else, whose icon comes back after the heal.
-- [GUID, or the icon without SuperWoW] = { key = its option, icon, rank, ends }
-- not kept: signs, over in 6 s like the casts
-- not kept: signShown, over in 6 s like the casts
-- not kept: healSoundAt, 5 s
local signs, signShown, healSoundAt = {}, nil, nil

function module:OnEnable()
	casts, signs, signShown, healSoundAt = {}, {}, nil, nil
	if SUPERWOW_VERSION then
		self:RegisterEvent("UNIT_CASTEVENT")
	else -- neither who casts nor on whom
		self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")--trigger_grellfire
		self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Event")--trigger_heal
	end
end

function module:OnEngage()
end

function module:OnDisengage()
	for guid in pairs(casts) do self:CastOver(guid) end
	signs = {}
	self:UpdateSign()
end

function module:UNIT_CASTEVENT(caster, target, action, spell, castTime)
	if spell ~= GRELLFIRE and spell ~= HEAL or type(caster) ~= "string" then return end
	if action == "START" and spell == HEAL then
		self:Heal(caster, castTime and castTime > 0 and castTime / 1000 or timer.healCast)
	elseif action == "START" then
		self:Grellfire(caster, target, castTime and castTime > 0 and castTime / 1000 or timer.grellfireCast) -- (longer with Curse of Tongues)
	elseif action == "CAST" or action == "FAIL" then
		self:CastOver(caster)
	end
end

function module:Event(msg)
	if msg == L["trigger_grellfire"] then
		self:Grellfire(nil, nil, timer.grellfireCast)
	elseif msg == L["trigger_heal"] then
		self:Heal(nil, timer.healCast)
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
		casts[caster] = { bar = bar, mine = mine, ends = GetTime() + seconds }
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
		self:AddSign(caster, { key = "interrupt", icon = icon.grellfire, rank = mine and 3 or 1, ends = GetTime() + seconds })
		if not (mine and self.db.profile.grellfire) then -- (they have just heard that they must hide)
			self:AbilityFor("interrupt", nil, "interrupt"):Say("interrupt"):Sound("Info")
		end
	end
end

function module:Heal(caster, seconds)
	if not self.db.profile.heal then return end -- (off by default: as if there were no heals)
	local now = GetTime()
	if caster then
		self:CastOver(caster)
		casts[caster] = { ends = now + seconds }
	end
	self:AddSign(caster, { key = "heal", icon = icon.heal, rank = 2, ends = now + seconds })
	for _, cast in pairs(casts) do -- (they must hide, and have just heard it)
		if cast.mine and cast.ends > now and self.db.profile.grellfire then return end
	end
	if self:AbilityFor("heal", nil, "interrupt"):Wants("sound") and not (healSoundAt and now >= healSoundAt and now - healSoundAt < timer.healSound) then
		healSoundAt = now
		self:AbilityFor("heal", nil, "interrupt"):Say("interrupt"):Sound("Info")
	end
end

function module:AddSign(caster, sign)
	signs[caster or sign.icon] = sign
	self:UpdateSign()
end

-- the icon of the cast that matters most now, of those this player can interrupt and wants to be told about
function module:UpdateSign()
	local now, best = GetTime(), nil
	for id, sign in pairs(signs) do
		if sign.ends <= now then
			signs[id] = nil
		elseif self:AbilityFor(sign.key, nil, "interrupt"):Wants("sign")
			and (not best or sign.rank > best.rank or sign.rank == best.rank and sign.ends > best.ends) then
			best = sign
		end
	end
	if best == signShown then return end
	if signShown then self:RemoveWarningSign(signShown.icon) end
	signShown = best
	self:CancelScheduledEvent("GrellkinChannelerSign")
	if best then
		if best.key == "heal" then
			self:AbilityFor("heal", nil, "interrupt"):WarningSign(icon.heal, best.ends - now, false, L["sign_heal"])
		else
			self:AbilityFor("interrupt", nil, "interrupt"):WarningSign(icon.grellfire, best.ends - now, false, L["sign_interrupt"])
		end
		self:ScheduleEvent("GrellkinChannelerSign", self.UpdateSign, best.ends - now + 0.05, self) -- (its end not seen)
	end
end

-- landed or not: nothing of it stays, and nothing of the others goes
function module:CastOver(guid)
	local cast = casts[guid]
	if not cast then return end
	casts[guid], signs[guid] = nil, nil
	self:UpdateSign()
	if not cast.bar then return end -- (a heal)
	self:RemoveBar(cast.bar)
	local now, large = GetTime(), cast.large
	for _, c in pairs(casts) do
		if c.ends > now and c.large == large then large = nil end -- (the same text, both without a raid mark)
	end
	self:RemoveOnYou(large)
end
