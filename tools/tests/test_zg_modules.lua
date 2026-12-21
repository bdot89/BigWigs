-- From the addon folder: wowtest . Raids/ZG tools/tests/test_zg_modules.lua
-- Gurubashi Bat Rider's explosion emotes (#61), Gri'lek's skull (#60), Mar'li's spider adds (#57)
-- and Jeklik's bat swarms (#50). Real modules, timers and events. The sentences and the times
-- come from recordings of raids (26 Nov, 4 and 5 Dec) and from their Chronicle logs; Jeklik's
-- swarm from the server's script (no recorded fight reaches it: she is under 50% before 40 s).

wow.advance(6) -- the version query has run, as after a login

local units = {} -- unit -> { name, dead, mark }
local function unit(u) return type(u) == "string" and units[string.lower(u)] or nil end
UnitName = function(u)
	if type(u) == "string" and string.lower(u) == "player" then return "Tester" end
	local m = unit(u)
	return m and m.name or nil
end
UnitExists = function(u) if UnitName(u) then return 1 end end
UnitIsDeadOrGhost = function(u) local m = unit(u); if m and m.dead then return 1 end end
UnitHealth = function(u) local m = unit(u); return m and m.hp or 100 end
UnitHealthMax = function() return 100 end
GetNumRaidMembers = function() return 3 end
GetRealZoneText = function() return "Zul'Gurub" end
local officer = true
IsRaidLeader = function() return nil end
IsRaidOfficer = function() if officer then return 1 end end
local sent = {} -- the marks asked to the server
GetRaidTargetIndex = function(u) local m = unit(u); return m and m.mark end
SetRaidTarget = function(u, i)
	table.insert(sent, { u, i })
	for _, m in pairs(units) do if m.mark == i then m.mark = nil end end
	unit(u).mark = i ~= 0 and i or nil
end
SetRaidTargetIcon = function(u, i) -- the client's own (FrameXML/TargetFrame.lua)
	if GetRaidTargetIndex(u) == i then SetRaidTarget(u, 0) else SetRaidTarget(u, i) end
end

local log
local function said(kind, text)
	local n = 0
	for _, e in ipairs(log) do if e[1] == kind and (not text or e[2] == text) then n = n + 1 end end
	return n
end
local function last(kind, text)
	local found
	for _, e in ipairs(log) do if e[1] == kind and e[2] == text then found = e end end
	return found
end

local current
local function start(name, engage)
	if current then
		current:OnDisengage()
		BigWigs:DisableModule(current:ToString())
		wow.advance(60) -- (past the sync throttles of the test before)
	end
	units, sent, log, officer = {}, {}, {}, true
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	for _, k in ipairs({ "Bar", "Message", "RemoveBar", "IntervalBar", "WarningSign", "Sound" }) do
		local kind = k
		m[k] = function(self, a, b) table.insert(log, { kind, a, b }) end
	end
	current = m
	if engage then m:Engage() end
	log = {}
	if engage then m:OnEngage() end -- (again, with its bars logged)
	return m
end

-- #61 --------------------------------------------------------------------------------

wow.test("Bat Rider: both emotes, as the server sends them and with %s", function()
	for _, e in ipairs({
		"Gurubashi Bat Rider gets a crazed look in his eye.",
		"Gurubashi Bat Rider becomes fully engulfed in flames.",
		"%s gets a crazed look in his eye.",
		"%s becomes fully engulfed in flames.",
	}) do
		start("Gurubashi Bat Rider")
		wow.fire("CHAT_MSG_MONSTER_EMOTE", e, "Gurubashi Bat Rider")
		wow.eq(said("Message", "Exploding!"), 1, e)
		wow.eq(last("Bar", "Exploding")[3], 3, "bar as long as the cast")
	end
end)

wow.test("Bat Rider: the zone's other emotes say nothing", function()
	start("Gurubashi Bat Rider")
	for _, e in ipairs({
		"%s attempts to run away in fear!", "%s goes into a frenzy!", "%s dies.",
		"Jeklik begins to cast a Great Heal!", "Jeklik emits a deafening shriek, calling for help.",
	}) do
		wow.fire("CHAT_MSG_MONSTER_EMOTE", e, "Zulian Tiger")
	end
	wow.eq(table.getn(log), 0)
end)

-- #60 --------------------------------------------------------------------------------

wow.test("Gri'lek: the skull is asked once per target, not every 0.5 s", function()
	start("Gri'lek", true)
	units.target = { name = "Gri'lek" }
	units.targettarget = { name = "Alice" }
	wow.advance(5)
	wow.eq(table.getn(sent), 1, "one request in 5 s")
	wow.eq(units.targettarget.mark, 8, "and the skull stays")
	units.targettarget = { name = "Bob" }
	wow.advance(5)
	wow.eq(table.getn(sent), 2, "a new target: one more")
	wow.eq(units.targettarget.mark, 8)
end)

wow.test("Gri'lek: no mark on another mob's target, nor without the rights, nor after the fight", function()
	local m = start("Gri'lek", true)
	units.target, units.targettarget = { name = "Hazza'rah" }, { name = "Alice" }
	wow.advance(2)
	wow.eq(table.getn(sent), 0, "another mob")
	units.target.name, officer = "Gri'lek", false
	wow.advance(2)
	wow.eq(table.getn(sent), 0, "neither leader nor assistant")
	officer = true
	m:OnDisengage()
	wow.advance(2)
	wow.eq(table.getn(sent), 0, "fight over")
end)

-- #57 --------------------------------------------------------------------------------

local SPIDER, DIES, KILL = "Spawn of Mar'li", "Spawn of Mar'li dies.", "Kill the Spider add!"
local function die(n) for i = 1, n do wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", DIES) end end

wow.test("Mar'li: the second wave is announced after 4 deaths, no fifth needed", function()
	start("High Priestess Mar'li", true)
	units.raid2target = { name = SPIDER }
	wow.advance(5)
	die(3)
	wow.advance(3)
	wow.eq(said("Message", KILL), 0, "a spider of the first wave is alive: silent")
	die(1)
	units.raid2target.dead = 1
	wow.advance(11)
	wow.eq(said("Message", KILL), 0, "a dead spider still targeted: silent")
	wow.eq(table.getn(sent), 0)
	wow.advance(1) -- 20 s: the next ones
	units.raid3target = { name = SPIDER }
	wow.advance(1)
	wow.eq(said("Message", KILL), 1, "announced")
	wow.eq(units.raid3target.mark, 8, "skull on it")
	wow.eq(table.getn(sent), 1)
	wow.advance(10)
	wow.eq(said("Message", KILL), 1, "once")
end)

wow.test("Mar'li: the skull goes to the next spider when one dies", function()
	start("High Priestess Mar'li", true)
	die(4)
	wow.advance(20)
	units.raid1target = { name = SPIDER }
	wow.advance(1)
	units.raid1target = nil
	units.raid2target = { name = SPIDER }
	die(1)
	wow.advance(1)
	wow.eq(units.raid2target.mark, 8)
	wow.eq(said("Message", KILL), 1, "same wave: one message")
end)

wow.test("Mar'li: deaths not seen: the check starts with the second wave", function()
	start("High Priestess Mar'li", true)
	units.raid2target = { name = SPIDER }
	wow.advance(19)
	wow.eq(said("Message", KILL), 0)
	wow.advance(2)
	wow.eq(said("Message", KILL), 1)
end)

wow.test("Mar'li: other mobs, the option off, no rights, the end of the fight", function()
	local m = start("High Priestess Mar'li", true)
	die(4)
	units.target = { name = "High Priestess Mar'li" }
	units.raid1target = { name = "Witherbark Speaker" }
	wow.advance(25)
	wow.eq(said("Message", KILL), 0, "neither the boss nor another mob")
	wow.eq(table.getn(sent), 0)
	officer = false
	units.target = { name = SPIDER }
	wow.advance(1)
	wow.eq(said("Message", KILL), 1, "announced without the rights")
	wow.eq(table.getn(sent), 0, "but not marked")

	m = start("High Priestess Mar'li", true)
	m.db.profile.spider = false
	die(4)
	units.target = { name = SPIDER }
	wow.advance(25)
	wow.eq(said("Message", KILL), 0, "option off: no message")
	wow.eq(table.getn(sent), 0, "and no skull")
	m.db.profile.spider = true

	m = start("High Priestess Mar'li", true)
	die(4)
	m:OnDisengage()
	units.target = { name = SPIDER }
	wow.advance(25)
	wow.eq(said("Message", KILL), 0, "fight over")
	wow.eq(table.getn(sent), 0)
end)

-- #50 --------------------------------------------------------------------------------

local SHRIEK, SWARM = "Jeklik emits a deafening shriek, calling for help.", "Swarm of Bats! AoE!"

wow.test("Jeklik: the swarm emote gives the message and the next bar", function()
	start("High Priestess Jeklik", true)
	wow.eq(last("Bar", "Bat Swarm")[3], 40, "first swarm")
	wow.advance(40)
	wow.fire("CHAT_MSG_MONSTER_EMOTE", SHRIEK, "High Priestess Jeklik")
	wow.eq(said("Message", SWARM), 1)
	wow.eq(last("Bar", "Bat Swarm")[3], 65, "next swarm")
	wow.advance(65)
	wow.fire("CHAT_MSG_MONSTER_EMOTE", "%s emits a deafening shriek!", "High Priestess Jeklik")
	wow.eq(said("Message", SWARM), 2, "the other wording")
	wow.eq(said("Bar", "Bat Swarm"), 3)
end)

wow.test("Jeklik: her other sentences are not a swarm", function()
	start("High Priestess Jeklik", true)
	wow.fire("CHAT_MSG_MONSTER_EMOTE", "Jeklik begins to cast a Great Heal!", "High Priestess Jeklik")
	wow.fire("CHAT_MSG_MONSTER_YELL", "I command you to rain fire down upon these invaders!", "High Priestess Jeklik")
	wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Alice is afflicted by Terrifying Screech.")
	wow.eq(said("Message"), 0)
	wow.eq(said("Bar", "Bat Swarm"), 1, "only the bar of the pull")
end)

wow.test("Jeklik: no next swarm once in phase 2", function()
	start("High Priestess Jeklik", true)
	units.target = { name = "High Priestess Jeklik", hp = 49 }
	wow.fire("UNIT_HEALTH", "target")
	wow.eq(said("RemoveBar", "Bat Swarm"), 1)
	wow.fire("CHAT_MSG_MONSTER_EMOTE", SHRIEK, "High Priestess Jeklik") -- (called just before 50%)
	wow.eq(said("Message", SWARM), 1)
	wow.eq(said("Bar", "Bat Swarm"), 1, "no new bar")
end)

wow.test("Jeklik: option off", function()
	local m = start("High Priestess Jeklik", true)
	m.db.profile.swarm = false
	wow.fire("CHAT_MSG_MONSTER_EMOTE", SHRIEK, "High Priestess Jeklik")
	wow.eq(said("Message", SWARM), 0)
	m.db.profile.swarm = true
end)
