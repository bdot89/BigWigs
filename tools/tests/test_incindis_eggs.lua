-- From the addon folder:
--   wowtest --pre tools/tests/pre_superwow.lua . Raids/MC tools/tests/test_incindis_eggs.lua
-- Incindis' eggs at 50%: one alert per wave, a second one 3 s before they hatch, and a 10-yard
-- circle on each of the 3 eggs until it dies or hatches, or the fight ends. Their cast start
-- does not always come: they are found in DucielPerf's list of the mobs around.

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

----------------------------------------------------------------- the simulated world
local ME = "0x0000000000000001"
local BOSS = "0xF13000CBB1278AF3"
local SMALL1, SMALL2, LARGE = "0xF13000CBB28958D7", "0xF13000CBB28958D8", "0xF13000CBB38958D9"
local world, hp = {}, 100
local function U(u) return world[u == "player" and ME or u == "target" and BOSS or u or ""] end
UnitName = function(u) local m = U(u); return m and m.name end
UnitExists = function(u) if U(u) then return 1, u == "player" and ME or u == "target" and BOSS or u end end
UnitIsDead = function(u) local m = U(u); return m and m.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitIsFriend = function() return nil end
UnitAffectingCombat = function() return 1 end
UnitHealth = function() return hp end
UnitHealthMax = function() return 100 end
UnitBuff, UnitDebuff = function() end, function() end
GetNumRaidMembers = function() return 0 end
GetNumPartyMembers = function() return 0 end
GetRealZoneText = function() return "Molten Core" end

----------------------------------------------------------------- the simulated DLL
local models, nextId, scans = {}, 0, 0
local DLL = {}
function DLL.DP_SpawnModel() return nil end
function DLL.DP_ShapeModelPath() return nil end
function DLL.DP_AttachModel() return nil end
function DLL.DP_AttachGroundShape(spec, unit)
	nextId = nextId + 1
	models[nextId] = { guid = unit, radius = spec.radius, r = spec.r, g = spec.g, b = spec.b }
	return nextId
end
function DLL.DP_RemoveModel(id) models[id] = nil; return 1 end
function DLL.DP_ModelExists(id) return models[id] and 1 or nil end
function DLL.DP_GetModelStats() return { groundShapesFreed = 0, scanVersion = 2 } end
function DLL.DP_ScanCreatures(out, range, filter)
	scans = scans + 1
	local n = 0
	for g, m in pairs(world) do
		if m.entry and (not filter or filter[m.name] or filter[m.entry]) then
			n = n + 1
			out[n] = { guid = g, name = m.name, dead = m.dead or false, entry = m.entry, facing = 0 }
		end
	end
	return n
end
local function install(on) for name, f in pairs(DLL) do setglobal(name, on and f or nil) end end

local m = BigWigs:GetModule("Incindis")
local log = {}
local function count(what)
	local n = 0
	for _, l in ipairs(log) do if l == what then n = n + 1 end end
	return n
end
local spy = {}
AceLibrary("AceEvent-2.0"):embed(spy)
spy:RegisterEvent("BigWigs_Message", function(text) table.insert(log, text) end)
spy:RegisterEvent("BigWigs_Sound", function(sound) table.insert(log, "sound " .. sound) end)
spy:RegisterEvent("BigWigs_StartBar", function(_, text) table.insert(log, "bar " .. text) end)
local EGGS, HATCH, BAR = "EGGS! Kill them or stay 10 yards away!", "Eggs hatch in 3 sec - GET AWAY!", "bar Eggs hatch"

local function circle(guid)
	local found
	for _, a in pairs(models) do
		if a.guid == guid then wow.ok(not found, "one circle only"); found = a end
	end
	return found
end
local function circles() return (circle(SMALL1) and 1 or 0) + (circle(SMALL2) and 1 or 0) + (circle(LARGE) and 1 or 0) end
local function spawnEggs(name)
	world[SMALL1] = { name = name or "Small Incendic Egg", entry = 52146 }
	world[SMALL2] = { name = name or "Small Incendic Egg", entry = 52146 }
	world[LARGE] = { name = name or "Large Incendic Egg", entry = 52147 }
end
local function engage(dll)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(m:ToString()) end
	wow.advance(30, 0.1) -- (sync throttles)
	install(dll ~= false)
	world = { [ME] = { name = "Tester" }, [BOSS] = { name = "Incindis", entry = 52145 } }
	hp, models, m.db.profile.eggs, m.db.profile.drawareas = 100, {}, true, true
	BigWigs:ToggleActive(true)
	BigWigs:EnableModule(m:ToString())
	m:Engage()
	log = {}
end
local function toHalf() hp = 50; wow.fire("UNIT_HEALTH", "target") end
local function cast(guid, action, spell) wow.fire("UNIT_CASTEVENT", guid, "", action, spell, 0) end

----------------------------------------------------------------- alerts
wow.test("one alert per wave, whoever tells it and how many times", function()
	engage(); spawnEggs(); toHalf()
	wow.advance(0.5, 0.1); toHalf()
	m:BigWigs_RecvSync("IncindisEggs30001", nil, "Other")
	wow.fire("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fireball hits Small Incendic Egg for 500.")
	wow.advance(12, 0.1)
	m:BigWigs_RecvSync("IncindisEggs30001", nil, "Late")
	wow.eq(count(EGGS), 1); wow.eq(count("sound Alarm"), 1); wow.eq(count(BAR), 1)
	wow.eq(count(HATCH), 1); wow.eq(count("sound RunAway"), 1)
end)

wow.test("the second alert comes 3 s before they hatch", function()
	engage(); spawnEggs(); toHalf()
	wow.advance(6.8, 0.1); wow.eq(count(HATCH), 0)
	wow.advance(0.4, 0.1); wow.eq(count(HATCH), 1); wow.eq(count("sound RunAway"), 1)
end)

wow.test("the fight ends before: no second alert, no circle", function()
	engage(); spawnEggs(); toHalf()
	wow.advance(1, 0.1); wow.eq(circles(), 3)
	m:Disengage()
	wow.eq(circles(), 0)
	wow.advance(12, 0.1)
	wow.eq(count(HATCH), 0); wow.eq(count("sound RunAway"), 0); wow.eq(circles(), 0)
end)

wow.test("the next pull has its own wave", function()
	engage(); spawnEggs(); toHalf(); wow.advance(1, 0.1)
	engage(); spawnEggs(); toHalf(); wow.advance(1, 0.1)
	wow.eq(count(EGGS), 1); wow.eq(circles(), 3)
end)

----------------------------------------------------------------- circles
wow.test("3 circles of 10 yards, the large egg in its own colour", function()
	engage(); spawnEggs(); toHalf()
	wow.advance(0.5, 0.1)
	local a, b, c = circle(SMALL1), circle(SMALL2), circle(LARGE)
	wow.ok(a and b and c, "3 circles")
	wow.eq(a.radius, 10); wow.eq(c.radius, 10)
	wow.ok(a.r == b.r and a.g == b.g and a.b == b.b, "small ones alike")
	wow.ok(a.r ~= c.r or a.g ~= c.g or a.b ~= c.b, "large one different")
	wow.advance(5, 0.1)
	wow.eq(circles(), 3)
	wow.advance(6, 0.1)
	wow.eq(circles(), 0, "gone after they hatched")
end)

wow.test("eggs that come after the alert, and still called Unknown", function()
	engage(); toHalf()
	wow.advance(0.6, 0.1); wow.eq(circles(), 0)
	spawnEggs("Unknown")
	wow.advance(0.5, 0.1); wow.eq(circles(), 3)
end)

wow.test("the search ends: 3 eggs found, or 3 s", function()
	local realFind, asked = BigWigsAreas.FindNearbyCreatures, 0
	BigWigsAreas.FindNearbyCreatures = function(self, name, range, prefix, age)
		if string.find(name, "Incendic") then asked = asked + 1 end
		return realFind(self, name, range, prefix, age)
	end
	engage(); spawnEggs(); toHalf(); wow.advance(0.5, 0.1)
	asked = 0; wow.advance(3, 0.1); wow.eq(asked, 0, "all found")
	engage(); toHalf(); wow.advance(3.5, 0.1)
	wow.ok(asked > 20, "searched"); asked = 0
	wow.advance(5, 0.1); wow.eq(asked, 0, "given up")
	BigWigsAreas.FindNearbyCreatures = realFind
end)

wow.test("an egg killed loses its circle, the others keep theirs", function()
	engage(); spawnEggs(); toHalf(); wow.advance(1, 0.1)
	world[SMALL1].dead = true
	wow.advance(0.5, 0.1)
	wow.ok(not circle(SMALL1)); wow.ok(circle(SMALL2) and circle(LARGE))
	cast(SMALL2, "FAIL", 42042) -- the client tells it at once
	wow.ok(not circle(SMALL2)); wow.ok(circle(LARGE))
	world[LARGE] = nil
	wow.advance(0.5, 0.1); wow.eq(circles(), 0)
end)

wow.test("hatched: its circle goes at once", function()
	engage(); spawnEggs(); toHalf(); wow.advance(9, 0.1)
	cast(SMALL1, "CAST", 42042); wow.ok(not circle(SMALL1)); wow.eq(circles(), 2)
	cast(LARGE, "CAST", 42044); wow.ok(not circle(LARGE)); wow.eq(circles(), 1)
end)

----------------------------------------------------------------- options, no DLL, no SuperWoW
wow.test("eggs off: nothing", function()
	engage(); m.db.profile.eggs = false; spawnEggs(); toHalf(); wow.advance(12, 0.1)
	wow.eq(table.getn(log), 0); wow.eq(circles(), 0)
end)

wow.test("drawareas off: the alerts, no circle", function()
	engage(); m.db.profile.drawareas = false; spawnEggs(); toHalf()
	wow.advance(1, 0.1); wow.eq(circles(), 0)
	wow.advance(8, 0.1); wow.eq(count(EGGS), 1); wow.eq(count(HATCH), 1)
end)

wow.test("no DLL: the alerts, no circle, no error", function()
	engage(false); spawnEggs(); toHalf()
	wow.advance(1, 0.1); wow.eq(next(models), nil)
	cast(SMALL1, "CAST", 42042)
	wow.advance(8, 0.1); wow.eq(count(EGGS), 1); wow.eq(count(HATCH), 1)
end)

wow.test("no SuperWoW: no cast event, alerts and circles all the same", function()
	local superwow, autoloot = SUPERWOW_VERSION, SetAutoloot
	SUPERWOW_VERSION, SetAutoloot = nil, nil
	engage(); spawnEggs(); toHalf()
	wow.ok(not m:IsEventRegistered("UNIT_CASTEVENT"))
	wow.advance(1, 0.1); wow.eq(circles(), 3)
	wow.advance(10, 0.1); wow.eq(circles(), 0)
	wow.eq(count(EGGS), 1); wow.eq(count(HATCH), 1)
	SUPERWOW_VERSION, SetAutoloot = superwow, autoloot
end)
wow.done()
