-- From the addon folder: wowtest . Raids/AQ20 tools/tests/test_aq20_resets.lua
-- Rajaxx's module ends after a real wipe, never between two waves (#65); Ayamiss' larva bar
-- goes when Paralyze fades (#63). The times and the sentences come from the server's scripts
-- (tortoise-wow): each wave has 180 s before the next one comes, and the whole zone is put in
-- combat with it; a mob of a wave that evades resets the event, Rajaxx then yells
-- "Run if you want cowards! ..." (broadcast text 11660); the larva only walks to a player who
-- has Paralyze (10 s stun).

wow.advance(10) -- the version query has run, as after a login, and the raid is no longer asked for a fight (Rejoin.lua)

local roster = { "Tester", "Alice", "Bob" }
local dead, fighting = {}, {}
local function nameOf(u)
	if type(u) ~= "string" then return nil end
	u = string.lower(u)
	if u == "player" then return "Tester" end
	local _, _, n = string.find(u, "^raid(%d+)$")
	return n and roster[tonumber(n)] or nil
end
UnitName = nameOf
UnitExists = function(u) if nameOf(u) then return 1 end end
UnitIsDeadOrGhost = function(u) if dead[nameOf(u) or ""] then return 1 end end
UnitAffectingCombat = function(u) if fighting[nameOf(u) or ""] then return 1 end end
UnitClass = function() return "Warrior", "WARRIOR" end
GetNumRaidMembers = function() return table.getn(roster) end
GetRealZoneText = function() return "Ruins of Ahn'Qiraj" end
IsRaidLeader = function() return nil end
IsRaidOfficer = function() return nil end
local function fight(on) for _, n in ipairs(roster) do fighting[n] = on end end

local log
local function said(kind, text)
	local n = 0
	for _, e in ipairs(log) do if e[1] == kind and (not text or e[2] == text) then n = n + 1 end end
	return n
end

local current
local function start(name)
	if current then
		BigWigs:DisableModule(current:ToString())
		wow.advance(60) -- (past the sync throttles of the test before)
	end
	dead, fighting, log = {}, {}, {}
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	for _, k in ipairs({ "Bar", "Message", "RemoveBar", "WarningSign", "Sound", "SetCandyBarOnClick", "DebuffBar" }) do
		local kind = k
		m[k] = function(self, a, b) table.insert(log, { kind, a, b }) end
	end
	current = m
	return m
end

local RL = AceLibrary("AceLocale-2.2"):new("BigWigsGeneral Rajaxx")
local AL = AceLibrary("AceLocale-2.2"):new("BigWigsAyamiss the Hunter")

local function rajaxx()
	local m = start("General Rajaxx")
	fight(true)
	m:Engage()
	wow.ok(m.engaged, "engaged")
	wow.ok(m:IsEventScheduled("RajaxxWipeCheck"), "wipe check running")
	return m
end
local function wiped(m) return not m.engaged and not m:IsEventScheduled("RajaxxWipeCheck") end

-- #65 Rajaxx --------------------------------------------------------------------------

wow.test("Rajaxx: out of combat between two waves, the module stays engaged", function()
	local m = rajaxx()
	wow.advance(40)
	fight(false) -- the wave is dead, the next one is coming
	wow.fire("PLAYER_REGEN_ENABLED")
	wow.fire("CHAT_MSG_COMBAT_FRIENDLY_DEATH", "Alice dies.")
	wow.advance(180) -- the server's time limit of a wave
	wow.ok(m.engaged, "still engaged after 180 s out of combat")
	fight(true) -- the next wave
	wow.advance(30)
	fight(false)
	wow.fire("PLAYER_REGEN_ENABLED")
	wow.advance(200)
	wow.ok(m.engaged, "still engaged: the time counts from the last combat")
end)

wow.test("Rajaxx: a wave's yell counts as combat", function()
	local m = rajaxx()
	fight(false)
	wow.advance(200)
	wow.fire("CHAT_MSG_MONSTER_YELL", RL["trigger_wave3"], "General Rajaxx")
	wow.ok(said("Message", RL["msg_wave3"]) == 1, "wave 3 announced")
	wow.advance(200)
	wow.ok(m.engaged, "still engaged 200 s after the yell")
	wow.advance(60)
	wow.ok(wiped(m), "reset 260 s after the yell, nobody in combat")
end)

wow.test("Rajaxx: nobody in combat for 4 minutes is a wipe", function()
	local m = rajaxx()
	fight(false)
	wow.fire("PLAYER_REGEN_ENABLED")
	wow.advance(230)
	wow.ok(m.engaged, "not yet at 230 s")
	wow.advance(20)
	wow.ok(wiped(m), "reset by 250 s")
end)

wow.test("Rajaxx: one raid member still in combat keeps it engaged", function()
	local m = rajaxx()
	fight(false)
	fighting["Bob"] = true
	wow.advance(400)
	wow.ok(m.engaged, "engaged")
end)

wow.test("Rajaxx: the whole raid dead is a wipe at once", function()
	local m = rajaxx()
	dead = { Tester = true, Alice = true }
	wow.fire("CHAT_MSG_COMBAT_FRIENDLY_DEATH", "Alice dies.")
	wow.ok(m.engaged, "Bob is alive")
	dead["Bob"] = true
	fight(false)
	wow.fire("CHAT_MSG_COMBAT_FRIENDLY_DEATH", "Bob dies.")
	wow.ok(wiped(m), "reset at the last death")
end)

wow.test("Rajaxx: his yell when the server resets the event ends the module", function()
	local m = rajaxx()
	wow.fire("CHAT_MSG_MONSTER_YELL", RL["trigger_wipe"], "Lieutenant General Andorov")
	wow.ok(m.engaged, "the same words from someone else do nothing")
	wow.fire("CHAT_MSG_MONSTER_YELL", RL["trigger_wipe"], "General Rajaxx")
	wow.ok(wiped(m), "reset")
	-- the next attempt starts again with Andorov's yell
	fight(true)
	m:Engage()
	wow.ok(m.engaged and m:IsEventScheduled("RajaxxWipeCheck"), "engaged again, wipe check again")
end)

wow.test("Rajaxx: a wipe check outside the zone does nothing", function()
	local m = rajaxx()
	GetRealZoneText = function() return "Silithus" end
	fight(false)
	dead = { Tester = true, Alice = true, Bob = true }
	wow.advance(300)
	wow.ok(m.engaged, "engaged")
	GetRealZoneText = function() return "Ruins of Ahn'Qiraj" end
	wow.advance(10)
	wow.ok(wiped(m), "reset back in the zone")
end)

-- #63 Ayamiss -------------------------------------------------------------------------

wow.test("Ayamiss: the aura-gone events are registered", function()
	local m = start("Ayamiss the Hunter")
	for _, e in ipairs({ "CHAT_MSG_SPELL_AURA_GONE_SELF", "CHAT_MSG_SPELL_AURA_GONE_PARTY", "CHAT_MSG_SPELL_AURA_GONE_OTHER" }) do
		wow.ok(m:IsEventRegistered(e), e)
	end
end)

local function sacrifice(m, who)
	log = {}
	wow.fire("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", who .. " is afflicted by Paralyze.")
	wow.ok(said("Bar", AL["larva_bar"]) == 1, "larva bar for " .. who)
end

wow.test("Ayamiss: the larva bar goes when Paralyze fades", function()
	local m = start("Ayamiss the Hunter")
	m:Engage()
	sacrifice(m, "Bob")
	wow.advance(4)
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Renew fades from Bob.")
	wow.ok(said("RemoveBar", AL["larva_bar"]) == 0, "another aura: bar stays")
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Paralyze fades from Bob.")
	wow.ok(said("RemoveBar", AL["larva_bar"]) == 1, "Paralyze faded: bar gone")

	wow.advance(15)
	sacrifice(m, "Tester")
	wow.advance(3)
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_SELF", "Paralyze fades from you.")
	wow.ok(said("RemoveBar", AL["larva_bar"]) == 1, "on the player: bar gone")

	wow.advance(15)
	sacrifice(m, "Alice")
	wow.advance(5)
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Paralyze fades from Alice.")
	wow.ok(said("RemoveBar", AL["larva_bar"]) == 1, "on a party member: bar gone")
end)

wow.test("Ayamiss: the larva's death still ends the bar", function()
	local m = start("Ayamiss the Hunter")
	m:Engage()
	sacrifice(m, "Bob")
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Hive'Zara Larva dies.")
	wow.ok(said("RemoveBar", AL["larva_bar"]) == 1, "bar gone")
end)
