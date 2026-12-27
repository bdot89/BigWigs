local module, L = BigWigs:ModuleDeclaration("Majordomo Executus", "Molten Core")

module.revision = 30075
module.enabletrigger = module.translatedName
module.toggleoptions = { "magicreflect", "physicalreflect", "teleport", "adds", "firepit", "worldicons", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	magicreflect = "bar message sound sign countdown",
	physicalreflect = "bar message sound sign countdown",
	teleport = "bar message sound",
	adds = "message sound",
	firepit = "sound sign",
}
module.wipemobs = { "Flamewaker Elite", "Flamewaker Healer" }

L:RegisterTranslations("enUS", function()
	return {
		cmd = "Majordomo",

		magicreflect_cmd = "magicreflect",
		magicreflect_name = "Magic Reflection Alert",
		magicreflect_desc = "Warn for Magic Reflection",

		physicalreflect_cmd = "physicalreflect",
		physicalreflect_name = "Physical Reflection Alert",
		physicalreflect_desc = "Warn for Physical Reflection",

		teleport_cmd = "teleport",
		teleport_name = "Teleport Alert",
		teleport_desc = "Warn when Majordomo teleports players away and drops the threat on him, with a bar for each of his two Teleport timers. Exact with SuperWoW; without it, the raid members who have it tell.",

		adds_cmd = "adds",
		adds_name = "Add Dies Alert",
		adds_desc = "Warn for Adds Deaths",

		firepit_cmd = "firepit",
		firepit_name = "Fire Damage from Fire Pit Alert",
		firepit_desc = "Warn for Fire Damage from Fire Pit",

		worldicons_cmd = "worldicons",
		worldicons_name = "Reflection World Icons",
		worldicons_desc = "Show an icon over each add that has Magic Reflection or Damage Shield, for as long as it has it, with the time left (DucielPerf 1.4). Adds nobody targets need SuperWoW. Needs the DucielPerf DLL 1.2 or newer; does nothing without it.",


		trigger_engage = "Reckless mortals, none may challenge the sons of the living flame!", --CHAT_MSG_MONSTER_YELL

		--is MUCH longer than that
		trigger_bossDeath = "Impossible! Stay your attack, mortals... I submit! I submit!", --CHAT_MSG_MONSTER_YELL

		bar_reflectCd = "Reflection CD",

		trigger_magicReflect = "gains Magic Reflection.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS"
		trigger_magicReflectFade = "Magic Reflection fades", --CHAT_MSG_SPELL_AURA_GONE_OTHER
		bar_magicReflect = "Magic Reflection",
		msg_magicReflect = "Magic Reflection - Stop Casting!",

		trigger_physicalReflect = "gains Damage Shield.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
		trigger_physicalReflectFade = "Damage Shield fades", --CHAT_MSG_SPELL_AURA_GONE_OTHER
		bar_physicalReflect = "Physical Reflection",
		msg_physicalReflect = "Physical Reflection - Stop Attacking!",

		--no line of the combat log is known for it: the spell only moves the player
		trigger_teleport = "Majordomo Executus casts Teleport on ", --guessing CHAT_MSG_SPELL_CREATURE_VS_*_DAMAGE
		bar_teleport1 = "Teleport (1)",
		bar_teleport2 = "Teleport (2)",
		msg_teleport = "Teleport - threat dropped! Tanks, take him back!",

		msg_eliteDead = "/4 Flamewaker Elite Dead",
		msg_healerDead = "/4 Flamewaker Healer Dead",

		trigger_firePitYou = "You suffer (.+) points of fire damage.", --CHAT_MSG_COMBAT_SELF_HITS
	}
end)

local timer = {
	reflectFirstCd = 30, --saw 29.816
	reflectCd = 20, --saw 20
	reflectDur = 10, --saw 10

	-- He has two Teleport timers, each with its own 20-30 s. Chronicle logs, 16 fights: first casts
	-- 9.9-30.0 s after the pull, then every cast comes 19.8-30.1 s after the one before the last (62).
	teleportFirst = { 10, 30 },
	teleport = { 20, 30 },
	teleportGroup = 0.3, -- the lines of one cast come in the same moment
	teleportSame = 1.5, -- news of the same cast from several raid members
}
local icon = {
	noReflect = "Spell_Shadow_DetectLesserInvisibility",
	magicReflect = "Spell_Frost_FrostShock",
	physicalReflect = "Spell_Shadow_AntiShadow",
	teleport = "Spell_Arcane_Blink",
	firePit = "spell_fire_lavaspawn"
}
local color = {
	noReflect = "Black",
	magicReflect = "Blue",
	physicalReflect = "Red",
	teleport = "Cyan",
}
local syncName = {
	physicalReflect = "DomoAuraDamage" .. module.revision,
	physicalReflectFade = "DomoAuraDamageFade" .. module.revision,

	magicReflect = "DomoAuraMagic" .. module.revision,
	magicReflectFade = "DomoAuraMagicFade" .. module.revision,

	teleport = "DomoTeleport" .. module.revision,

	eliteDead = "DomoEliteDead" .. module.revision,
	healerDead = "DomoHealerDead" .. module.revision,
}

local eliteDead = 0
local healerDead = 0

local teleportAt = { 0, 0 } -- when each of the two timers last teleported someone (0: not yet)
local teleportLines = 0 -- players teleported in this moment
local lastTeleportSync = 0

local function HasCasts() return SUPERWOW_VERSION or SetAutoloot end

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug

	self:RegisterEvent("CHAT_MSG_MONSTER_YELL") --trigger_engage, trigger_bossDeath

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_magicReflect, trigger_physicalReflect

	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_magicReflectFade, trigger_physicalReflectFade

	self:RegisterEvent("CHAT_MSG_COMBAT_SELF_HITS", "Event") --trigger_firePitYou


	if HasCasts() then
		self:RegisterEvent("UNIT_CASTEVENT") --reflection world icons, Teleport
	end
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_teleport
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_teleport
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_teleport

	self:ThrottleSync(2, syncName.physicalReflect)
	self:ThrottleSync(2, syncName.physicalReflectFade)

	self:ThrottleSync(2, syncName.magicReflect)
	self:ThrottleSync(2, syncName.magicReflectFade)

	self:ThrottleSync(0.5, syncName.teleport)

	self:ThrottleSync(0.5, syncName.eliteDead)
	self:ThrottleSync(0.5, syncName.healerDead)
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH") --eliteDead, healerDead
end

function module:OnEngage()
	eliteDead = 0
	healerDead = 0
	teleportAt[1], teleportAt[2] = 0, 0
	teleportLines = 0
	lastTeleportSync = 0

	if self.db.profile.teleport then
		for i = 1, 2 do
			self:Ability("teleport"):IntervalBar(L["bar_teleport" .. i], timer.teleportFirst[1], timer.teleportFirst[2], icon.teleport, true, color.teleport)
		end
	end

	if self.db.profile.magicreflect or self.db.profile.physicalreflect then
		self:Ability("magicreflect+physicalreflect"):Bar(L["bar_reflectCd"], timer.reflectFirstCd, icon.noReflect, true, color.noReflect)
		self:Ability("magicreflect+physicalreflect"):Countdown(L["bar_reflectCd"], timer.reflectFirstCd)
	end
end

function module:OnDisengage()
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)

	if (BigWigs:IsMobDeath(msg, "Flamewaker Elite")) then
		eliteDead = eliteDead + 1
		if eliteDead <= 4 then
			self:Sync(syncName.eliteDead .. " " .. eliteDead)
		end

	elseif (BigWigs:IsMobDeath(msg, "Flamewaker Healer")) then
		healerDead = healerDead + 1
		if healerDead <= 4 then
			self:Sync(syncName.healerDead .. " " .. healerDead)
		end
	end
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L["trigger_engage"] then
		module:SendEngageSync()
	elseif string.find(msg, L["trigger_bossDeath"]) then
		self:SendBossDeathSync()
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_magicReflect"]) then
		self:ReflectLine("magic")
		self:Sync(syncName.magicReflect)
	elseif string.find(msg, L["trigger_magicReflectFade"]) then
		self:Sync(syncName.magicReflectFade)

	elseif string.find(msg, L["trigger_physicalReflect"]) then
		self:ReflectLine("physical")
		self:Sync(syncName.physicalReflect)
	elseif string.find(msg, L["trigger_physicalReflectFade"]) then
		self:Sync(syncName.physicalReflectFade)

	elseif string.find(msg, L["trigger_teleport"], 1, true) then
		if not HasCasts() then self:TeleportLine() end

	elseif string.find(msg, L["trigger_firePitYou"]) and self.db.profile.firepit then
		self:FirePit()
	end
end

-- Majordomo casts both on himself and the buff lands on the adds around him: neither the
-- cast nor the combat log ("Flamewaker Healer gains...", 4 of them) tells which ones, so
-- the adds' own buffs are read from the cast on.
local MAGIC_REFLECTION, DAMAGE_SHIELD = 20619, 21075

-- When the last cast of each was. One cast puts it on all the adds that get it, for 10 s, and the
-- next comes 30 s later. With SuperWoW only the cast tells; without, the first "gains" line of
-- this client. A sync alone may be late: the icon has no time then.
local castAt = {}
local function reflectTiming(aura, guid, unit, since, now)
	local at = castAt[aura.spell]
	if not at or now - at > timer.reflectDur + 1 then return nil end
	return at + timer.reflectDur, timer.reflectDur
end
function module:ReflectLine(kind)
	local spell = kind == "magic" and MAGIC_REFLECTION or DAMAGE_SHIELD
	local now = GetTime()
	if not (SUPERWOW_VERSION or SetAutoloot) and (not castAt[spell] or now - castAt[spell] > timer.reflectDur) then castAt[spell] = now end
end

-- Teleport (20618). In the logs each cast moves two players in the same moment, most often the tank
-- and someone else, so the player moved does not tell which of the two timers it was. The order does:
-- each timer waits 20-30 s, so the next cast always fits the timer that has waited the longest.
-- More than two players in the same moment: both timers at once.
local TELEPORT = 20618

function module:TeleportLine()
	teleportLines = teleportLines + 1
	if teleportLines == 1 then
		self:ScheduleEvent("DomoTeleportLines", self.TeleportCast, timer.teleportGroup, self)
	end
end

function module:TeleportCast()
	local casts = teleportLines > 2 and 2 or 1
	teleportLines = 0
	self:Teleport(casts, timer.teleportGroup)
	self:Sync(syncName.teleport .. " " .. casts)
end

-- ago: how long ago it was cast
function module:Teleport(casts, ago)
	for _ = 1, casts do
		local i = teleportAt[2] < teleportAt[1] and 2 or 1
		teleportAt[i] = GetTime()
		if self.db.profile.teleport then
			self:Ability("teleport"):IntervalBar(L["bar_teleport" .. i], timer.teleport[1] - ago, timer.teleport[2] - ago, icon.teleport, true, color.teleport)
		end
	end
	if self.db.profile.teleport then
		self:Ability("teleport"):Message(L["msg_teleport"], "Attention", false, nil, false)
	end
end

local reflectIcons = {
	timing = reflectTiming,
	names = { ["Flamewaker Elite"] = true, ["Flamewaker Healer"] = true },
	auras = {
		{ spell = MAGIC_REFLECTION, texture = "Interface\\Icons\\" .. icon.magicReflect, icon = { spell = MAGIC_REFLECTION } },
		{ spell = DAMAGE_SHIELD, texture = "Interface\\Icons\\" .. icon.physicalReflect, icon = { spell = DAMAGE_SHIELD } },
	},
}

function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell == TELEPORT then
		if action == "CAST" then self:TeleportLine() end
		return
	end
	if (spell == MAGIC_REFLECTION or spell == DAMAGE_SHIELD) and action == "CAST" then
		castAt[spell] = GetTime()
		self:TrackAuraIcons("reflect", reflectIcons, timer.reflectDur + 1)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.teleport then
		-- a client that sees the casts counts them itself: a late sync would count twice
		if HasCasts() or GetTime() - lastTeleportSync < timer.teleportSame then return end
		lastTeleportSync = GetTime()
		self:Teleport(rest == "2" and 2 or 1, timer.teleportGroup)
		return
	end

	-- the world icons have their own option
	if sync == syncName.magicReflect or sync == syncName.physicalReflect then
		self:TrackAuraIcons("reflect", reflectIcons, timer.reflectDur + 1)
	end

	if sync == syncName.magicReflect and self.db.profile.magicreflect then
		self:MagicReflect()
	elseif sync == syncName.magicReflectFade and (self.db.profile.magicreflect or self.db.profile.physicalreflect) then
		self:MagicReflectFade()

	elseif sync == syncName.physicalReflect and self.db.profile.physicalreflect then
		self:PhysicalReflect()
	elseif sync == syncName.physicalReflectFade and (self.db.profile.magicreflect or self.db.profile.physicalreflect) then
		self:PhysicalReflectFade()

	elseif sync == syncName.eliteDead and rest and self.db.profile.adds then
		self:EliteDead(rest)
	elseif sync == syncName.healerDead and rest and self.db.profile.adds then
		self:HealerDead(rest)
	end
end

function module:MagicReflect()
	self:RemoveBar(L["bar_reflectCd"])

	self:Ability("magicreflect"):Bar(L["bar_magicReflect"], timer.reflectDur, icon.magicReflect, true, color.magicReflect)
	self:Ability("magicreflect"):Countdown(L["bar_magicReflect"], timer.reflectDur)

	local casts = not (UnitClass("Player") == "Warrior" or UnitClass("Player") == "Rogue" or UnitClass("Player") == "Hunter")
	self:AbilityFor("magicreflect", nil, casts):Message(L["msg_magicReflect"], "Attention", false, nil, false)
	self:AbilityFor("magicreflect", nil, casts):Sound("Beware")
	self:AbilityFor("magicreflect", nil, casts):WarningSign(icon.magicReflect, 1)
end

function module:MagicReflectFade()
	self:RemoveBar(L["bar_magicReflect"])
	self:Ability("magicreflect+physicalreflect"):Bar(L["bar_reflectCd"], timer.reflectCd, icon.noReflect, true, color.noReflect)
	self:Ability("magicreflect+physicalreflect"):Countdown(L["bar_reflectCd"], timer.reflectCd)
end

function module:PhysicalReflect()
	self:RemoveBar(L["bar_reflectCd"])

	self:Ability("physicalreflect"):Bar(L["bar_physicalReflect"], timer.reflectDur, icon.physicalReflect, true, color.physicalReflect)
	self:Ability("physicalreflect"):Countdown(L["bar_physicalReflect"], timer.reflectDur)

	local hits = not (UnitClass("Player") == "Priest" or UnitClass("Player") == "Mage" or UnitClass("Player") == "Warlock")
	self:AbilityFor("physicalreflect", nil, hits):Say("stopattacking"):Message(L["msg_physicalReflect"], "Attention", false, nil, false)
	self:AbilityFor("physicalreflect", nil, hits):Say("stopattacking"):Sound("Beware")
	self:AbilityFor("physicalreflect", nil, hits):WarningSign(icon.physicalReflect, 1)
end

function module:PhysicalReflectFade()
	self:RemoveBar(L["bar_physicalReflect"])
	self:Ability("magicreflect+physicalreflect"):Bar(L["bar_reflectCd"], timer.reflectCd, icon.noReflect, true, color.noReflect)
	self:Ability("magicreflect+physicalreflect"):Countdown(L["bar_reflectCd"], timer.reflectCd)
end

function module:EliteDead(rest)
	self:Ability("adds"):Message(rest .. L["msg_eliteDead"], "Positive", false, nil, false)
end

function module:HealerDead(rest)
	self:Ability("adds"):Message(rest .. L["msg_healerDead"], "Positive", false, nil, false)
end

function module:FirePit()
	self:Ability("firepit"):WarningSign(icon.firePit, 0.7)
	self:Ability("firepit"):Sound("Info")
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	eliteDead = keep("eliteDead", eliteDead)
	healerDead = keep("healerDead", healerDead)
	teleportAt = keep("teleportAt", teleportAt, "time")
	teleportLines = keep("teleportLines", teleportLines)
	lastTeleportSync = keep("lastTeleportSync", lastTeleportSync, "time")
	castAt = keep("castAt", castAt, "time")
end)
