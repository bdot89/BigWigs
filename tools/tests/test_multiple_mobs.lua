-- From the addon folder: wowtest . Raids/AQ40 tools/tests/test_multiple_mobs.lua
-- AQ40 trash that comes several at a time (#120): the death of one Mindslayer, Warder,
-- Champion or Defender ends the module only when no other one of the same name is still
-- alive and in combat (Core: CheckForBossDeath with module.multipleMobs).

local units = {}   -- unit or GUID -> { name, combat, dead }
local raidSize = 0
local function unitOf(u) return units[type(u) == "string" and string.lower(u) or u] end

local realUnitName, realCombat, realDead = UnitName, UnitAffectingCombat, UnitIsDead
UnitName = function(u)
	local t = unitOf(u)
	if t then return t.name end
	if type(u) == "string" and (string.find(u, "target$") or string.find(u, "^0x")) then return nil end
	return realUnitName(u)
end
UnitAffectingCombat = function(u)
	local t = unitOf(u)
	if t then return t.combat and 1 or nil end
	return realCombat(u)
end
UnitIsDead = function(u)
	local t = unitOf(u)
	if t then return t.dead and 1 or nil end
	return realDead(u)
end
GetNumRaidMembers = function() return raidSize end

local sent, scheduled = {}, {}
local function mod(name)
	local m = BigWigs:GetModule(name)
	wow.ok(m, "module " .. name)
	m.bossSync = m.bossSync or name
	m.Sync = function(self, s) table.insert(sent, s) end
	m.ScheduleEvent = function(self, id, fn, delay, a, b) scheduled[id] = { fn, a, b } end
	return m
end
local function reset()
	units, raidSize, sent, scheduled = {}, 0, {}, {}
end
local function runScheduled()
	local s = scheduled
	scheduled = {}
	for _, e in pairs(s) do e[1](e[2], e[3]) end
end
local function mob(unit, name, combat, dead)
	units[string.lower(unit)] = { name = name, combat = combat, dead = dead }
end

local realActive = BigWigs.IsModuleActive
BigWigs.IsModuleActive = function(self, m) return true end
local savedSuperWoW, savedAreas = SUPERWOW_VERSION, BigWigsAreas

wow.test("the four modules are marked multipleMobs", function()
	for _, name in ipairs({ "Qiraji Mindslayer", "Anubisath Warder", "Qiraji Champion", "Anubisath Defender" }) do
		wow.ok(BigWigs:GetModule(name).multipleMobs, name)
	end
end)

wow.test("first Mindslayer dies, another one in combat on a raid target: module stays", function()
	reset(); SUPERWOW_VERSION = nil
	local m = mod("Qiraji Mindslayer")
	raidSize = 5
	mob("target", "Qiraji Mindslayer", false, true)
	mob("raid3target", "Qiraji Mindslayer", true, false)
	m:CHAT_MSG_COMBAT_HOSTILE_DEATH("You have slain Qiraji Mindslayer!")
	m:CHAT_MSG_COMBAT_HOSTILE_DEATH("Qiraji Mindslayer dies.")
	wow.eq(table.getn(sent), 0, "nothing sent before the check")
	runScheduled()
	wow.eq(table.getn(sent), 0, "no death sync while one is in combat")
end)

wow.test("the last one dies: death sync", function()
	reset(); SUPERWOW_VERSION = nil
	local m = mod("Qiraji Mindslayer")
	raidSize = 5
	mob("target", "Qiraji Mindslayer", false, true)
	mob("raid3target", "Qiraji Mindslayer", false, true)
	m:CHAT_MSG_COMBAT_HOSTILE_DEATH("Qiraji Mindslayer dies.")
	runScheduled()
	wow.eq(sent[1], "BossDeath " .. m.bossSync)
end)

wow.test("another one alive but out of combat (next pack) does not keep the module", function()
	reset(); SUPERWOW_VERSION = nil
	local m = mod("Anubisath Warder")
	mob("target", "Anubisath Warder", false, true)
	mob("mouseover", "Anubisath Warder", false, false)
	m:CHAT_MSG_COMBAT_HOSTILE_DEATH("Anubisath Warder dies.")
	runScheduled()
	wow.eq(table.getn(sent), 1)
end)

wow.test("a mob of another name in combat does not keep the module", function()
	reset(); SUPERWOW_VERSION = nil
	local m = mod("Qiraji Champion")
	mob("party1target", "Qiraji Mindslayer", true, false)
	m:CHAT_MSG_COMBAT_HOSTILE_DEATH("Qiraji Champion dies.")
	runScheduled()
	wow.eq(table.getn(sent), 1)
end)

wow.test("SuperWoW + DucielPerf: an untargeted Defender in combat nearby keeps the module", function()
	reset(); SUPERWOW_VERSION = "test"
	BigWigsAreas = { FindNearbyCreatures = function(self, name) if name == "Anubisath Defender" then return { "0xF130006BBD000002" } end return {} end }
	local m = mod("Anubisath Defender")
	mob("0xF130006BBD000002", "Anubisath Defender", true, false)
	m:CHAT_MSG_COMBAT_HOSTILE_DEATH("Anubisath Defender dies.")
	runScheduled()
	wow.eq(table.getn(sent), 0)
	units["0xf130006bbd000002"].dead = true
	units["0xf130006bbd000002"].combat = false
	m:CHAT_MSG_COMBAT_HOSTILE_DEATH("Anubisath Defender dies.")
	runScheduled()
	wow.eq(table.getn(sent), 1)
	SUPERWOW_VERSION, BigWigsAreas = savedSuperWoW, savedAreas
end)

wow.test("a boss module without the flag still sends at once", function()
	reset(); SUPERWOW_VERSION = nil
	local m = mod("Qiraji Brainwasher")
	wow.ok(not m.multipleMobs)
	local s = BigWigs:GetModule("Battleguard Sartura")
	s.bossSync = s.bossSync or "Sartura"
	s.Sync = function(self, x) table.insert(sent, x) end
	BigWigs:CheckForBossDeath("Battleguard Sartura dies.", s)
	wow.eq(table.getn(sent), 1)
	wow.eq(next(scheduled), nil)
end)

BigWigs.IsModuleActive = realActive
