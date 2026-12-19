-- From the addon folder:
--   wowtest --pre tools/tests/pre_superwow.lua . tools/tests/test_first_casts.lua
-- The area of a mob's first spell after its pull (castSpells `mob` / `firsts`, Plugins/Areas.lua
-- checkPulls): drawn on each pulled mob at its time, gone when the spell is cast, when the mob
-- dies or leaves combat, with the options off and after a loading screen.

wow.advance(20)

----------------------------------------------------------------- the simulated client
local zone = "Molten Core"
GetRealZoneText = function() return zone end
local mobs = {}  -- guid -> { name, combat, dead }
local drawn = {} -- model id -> guid it is attached to (false: not attached yet)
local nextId = 0
UnitExists = function(u)
	if u == "player" then return 1, "0x0000000000000001" end
	if mobs[u] then return 1, u end
	return nil
end
local realUnitName = UnitName
UnitName = function(u)
	if mobs[u] then return mobs[u].name end
	return realUnitName(u)
end
UnitAffectingCombat = function(u) return mobs[u] and mobs[u].combat and 1 or nil end
UnitIsDeadOrGhost = function(u) return mobs[u] and mobs[u].dead and 1 or nil end
UnitIsDead = UnitIsDeadOrGhost
UnitIsFriend = function() return nil end

local DLL = {
	DP_ShapeModelPath = function() return "shape" end,
	DP_SpawnModel = function() nextId = nextId + 1; drawn[nextId] = false; return nextId end,
	DP_AttachModel = function(id, guid) drawn[id] = guid; return 1 end,
	DP_RemoveModel = function(id) drawn[id] = nil; return 1 end,
	DP_GetNearbyCreatures = function()
		local list = {}
		for guid in pairs(mobs) do table.insert(list, guid) end
		return list
	end,
}
local function install(on)
	for name, f in pairs(DLL) do setglobal(name, on and f or nil) end
end

local areas = BigWigsAreas
local function wait(s) wow.advance(s, 0.05) end
local function on(guid)
	local n = 0
	for _, g in pairs(drawn) do if g == guid then n = n + 1 end end
	return n
end
local count = 0
local function mob(name)
	count = count + 1
	local guid = string.format("0xF1300000000%05X", count)
	mobs[guid] = { name = name }
	return guid
end
local function pull(...) for i = 1, arg.n do mobs[arg[i]].combat = true end end
local function die(guid) mobs[guid].dead, mobs[guid].combat = true, false end
local function cast(guid, spell) wow.fire("UNIT_CASTEVENT", guid, "", "CAST", spell, 0) end
local function reset(inZone)
	mobs = {}
	zone = "Elwynn Forest"
	areas.db.profile.casts, areas.db.profile.draw = true, true
	areas:RemoveAll()
	install(true)
	wait(2)
	zone = inZone or "Molten Core"
end

local SMASH, GOUT = 18944, 47377

----------------------------------------------------------------- tests
wow.test("several mobs pulled together: each gets its own area at its time, then it ends", function()
	reset()
	local a, b, c, d = mob("Molten Giant"), mob("Molten Giant"), mob("Molten Destroyer"), mob("Ancient Core Hound")
	wait(1.5)
	pull(a, b, c, d)
	wait(2.5)
	wow.eq(on(a) + on(b) + on(c) + on(d), 0, "nothing yet")
	wait(2) -- 4.5 s: the Core Hound's (3.5)
	wow.eq(on(d), 1); wow.eq(on(a) + on(b) + on(c), 0)
	wait(2.7) -- 7.2 s: the Giants' (4.5)
	wow.eq(on(a), 1); wow.eq(on(b), 1); wow.eq(on(c), 0)
	wait(2.6) -- 9.8 s: the Destroyer's (9)
	wow.eq(on(c), 1); wow.eq(on(a), 0, "Smash window over")
	wait(6)
	wow.eq(on(a) + on(b) + on(c) + on(d), 0)
end)

wow.test("every watched mob gets one", function()
	for name, zoneName in pairs({ ["Death Talon Wyrmguard"] = "Blackwing Lair", ["Lava Elemental"] = "Molten Core",
		["Smoldaris"] = "Molten Core", ["Molten Giant"] = "Molten Core", ["Molten Destroyer"] = "Molten Core",
		["Majordomo Executus"] = "Molten Core", ["Ancient Core Hound"] = "Molten Core", ["Flameguard"] = "Molten Core" }) do
		reset(zoneName)
		local g = mob(name)
		wait(1.5)
		pull(g)
		local seen, t = 0, 0
		while seen == 0 and t < 16 do
			wait(0.5)
			t, seen = t + 0.5, on(g)
		end
		wow.eq(seen, 1, name)
	end
end)

wow.test("the cast removes it, only for that mob; a cast before its time: never drawn", function()
	reset()
	local a, b, c = mob("Molten Giant"), mob("Molten Giant"), mob("Molten Giant")
	wait(1.5)
	pull(a, b, c)
	wait(3)
	cast(c, SMASH)
	wait(4) -- 7 s
	wow.eq(on(a), 1); wow.eq(on(b), 1); wow.eq(on(c), 0, "cast before its time")
	cast(a, SMASH)
	wow.eq(on(a), 0); wow.eq(on(b), 1)
end)

wow.test("a channel (Gout of Flame) removes it, shows while it lasts and announces the next", function()
	reset()
	local g = mob("Smoldaris")
	wait(1.5)
	pull(g)
	wait(10)
	wow.eq(on(g), 1, "first")
	wow.fire("UNIT_CASTEVENT", g, "", "CHANNEL", GOUT, 8000)
	wait(8)
	wow.eq(on(g), 1, "during the channel")
	wait(1)
	wow.eq(on(g), 0, "over")
	wait(2) -- 11 s after the cast: the next one (10 s after)
	wow.eq(on(g), 1, "next")
end)

wow.test("dead before its time or while drawn", function()
	reset()
	local a, b, c = mob("Molten Giant"), mob("Molten Giant"), mob("Molten Giant")
	wait(1.5)
	pull(a, b, c)
	wait(3)
	die(a)
	wait(4)
	wow.eq(on(a), 0); wow.eq(on(b), 1); wow.eq(on(c), 1)
	die(b)
	wait(0.3)
	wow.eq(on(b), 0); wow.eq(on(c), 1)
end)

wow.test("out of combat before its time or while drawn; drawn again on the next pull", function()
	reset()
	local a, b = mob("Molten Giant"), mob("Molten Giant")
	wait(1.5)
	pull(a, b)
	wait(3)
	mobs[a].combat = false
	wait(4)
	wow.eq(on(a), 0); wow.eq(on(b), 1)
	mobs[b].combat = false
	wait(0.3)
	wow.eq(on(b), 0)
	pull(a)
	wait(7)
	wow.eq(on(a), 1, "second pull")
end)

wow.test("out of combat after a cast: the next one is not drawn either", function()
	reset()
	local a = mob("Molten Giant")
	wait(1.5)
	pull(a)
	wait(7)
	cast(a, SMASH) -- the next one would be drawn 9 s from now
	wait(2)
	mobs[a].combat = false
	wait(10)
	wow.eq(on(a), 0)
end)

wow.test("first seen already fighting: its pull time is unknown, nothing", function()
	reset()
	local a = mob("Molten Giant")
	pull(a)
	wait(8)
	wow.eq(on(a), 0)
end)

wow.test("casts off, draw off and a loading screen: nothing scheduled is drawn", function()
	local set = areas.consoleOptions.args["casts"].set
	local draw = areas.consoleOptions.args["draw"].set
	local ways = {
		casts = { function() set(false) end, function() set(true) end },
		draw = { function() draw(false) end, function() draw(true) end },
		loading = { function() wow.fire("PLAYER_ENTERING_WORLD") end, function() end },
	}
	for name, way in pairs(ways) do
		reset()
		local a, b = mob("Molten Giant"), mob("Molten Giant")
		wait(1.5)
		pull(a, b)
		wait(3)
		way[1]()
		way[2]() -- back on before the time: the old schedule stays dropped
		wait(4)
		wow.eq(on(a) + on(b), 0, name)
		mobs[a].combat, mobs[b].combat = false, false
		wait(1.5)
		pull(a)
		wait(7)
		wow.eq(on(a), 1, name .. ": next pull")
		way[1]()
		wow.eq(on(a), 0, name .. ": drawn one removed")
	end
end)

wow.test("without DucielPerf, or with only part of it: no error, nothing", function()
	for _, keep in ipairs({ {}, { "DP_GetNearbyCreatures" },
		{ "DP_SpawnModel", "DP_ShapeModelPath", "DP_AttachModel", "DP_RemoveModel" } }) do
		reset()
		install(false)
		for _, f in ipairs(keep) do setglobal(f, DLL[f]) end
		local a = mob("Molten Giant")
		wait(1.5)
		pull(a)
		wait(7)
		cast(a, SMASH)
		wait(10)
		areas:RemoveAll()
		wow.eq(on(a), 0)
	end
end)
