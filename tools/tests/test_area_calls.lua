-- From the addon folder:
--   wowtest . tools/tests/test_area_calls.lua
-- Ground areas told by the DLL as they come and go (DP_SetAreaCallback, DucielPerf after 1.2):
-- drawn and removed in the same frame, with a slower check scan behind. With DucielPerf 1.2 the
-- 4 scans a second as before; without the DLL nothing, and no error. Plugins/Areas.lua.

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

----------------------------------------------------------------- the simulated DLLs
local zone = "Blackwing Lair"
GetRealZoneText = function() return zone end
local here = {}    -- areas the client knows: guid -> { spell, caster, x, y, radius, ghost }
local shapes, nextId, spawned, scans, dist = {}, 0, 0, 0, 0
local subs, mute = {}, false -- callbacks: func -> { filter, told }; mute: the DLL tells nothing
local clockMs = 0  -- what the spawns cost, for the spawn budget
local spawnCost = 0
local friend = nil -- guid of a mob on our side
UnitExists = function(u) if u == friend or u == "player" then return 1, u end end
UnitIsFriend = function(a, b) return b == friend and 1 or nil end

local DLL = {}
function DLL.DP_SpawnModel() return nil end
function DLL.DP_ShapeModelPath() return nil end
function DLL.DP_AttachModel() return nil end
function DLL.DP_RemoveModel(id) shapes[id] = nil; return 1 end
function DLL.DP_SpawnGroundShape(spec, x, y, z)
	nextId, spawned = nextId + 1, spawned + 1
	shapes[nextId] = { shape = spec.shape, x = x, y = y, radius = spec.radius, length = spec.length }
	return nextId
end
function DLL.DP_UnitWorldPosition() return nil end
function DLL.DP_GetModelStats() return { scanVersion = 2, groundShapesFreed = 0 } end
function DLL.DP_GetAreaEffects() error("the older function") end
function DLL.DP_ScanAreaEffects(out, range, filter)
	scans = scans + 1
	local n = 0
	for guid, a in pairs(here) do
		if filter[a.spell] and (a.x or 0) - dist <= range then
			n = n + 1
			out[n] = out[n] or {}
			local o = out[n]
			o.guid, o.spellId, o.caster, o.radius, o.x, o.y, o.z = guid, a.spell, a.caster, a.radius, a.x, a.y, 0
		end
	end
	return n
end
function DLL.DP_SetAreaCallback(func, filter)
	if type(func) ~= "function" then error("Usage") end
	subs[func] = subs[func] or { told = {} }
	subs[func].filter = {}
	for k in pairs(filter) do subs[func].filter[k] = true end
	return 1
end
function DLL.DP_RemoveAreaCallback(func)
	if not subs[func] then return nil end
	subs[func] = nil
	return 1
end
-- the DLL's delivery: once a frame, before the addons' OnUpdate
local function deliver()
	if mute then return end
	for func, s in pairs(subs) do
		for guid, spell in pairs(s.told) do
			if not here[guid] or here[guid].ghost then s.told[guid] = nil; func("remove", guid, spell) end
		end
		for guid, a in pairs(here) do
			if not a.ghost and not s.told[guid] and s.filter[a.spell] then
				s.told[guid] = a.spell
				func("add", guid, a.spell, a.caster, a.radius, a.x, a.y, 0, 0)
			end
		end
	end
end
local FRAME = 0.02
local function frames(n) for i = 1, n do deliver(); wow.advance(FRAME, FRAME) end end
local function wait(s) frames(math.floor(s / FRAME + 0.5)) end

local NEW = { DP_SetAreaCallback = true, DP_RemoveAreaCallback = true }
local function install(which)
	for name, f in pairs(DLL) do
		setglobal(name, which ~= "none" and (which == "new" or not NEW[name]) and f or nil)
	end
end
local areas = BigWigsAreas
local function up(shape)
	local n = 0
	for _, s in pairs(shapes) do if not shape or s.shape == shape then n = n + 1 end end
	return n
end
local count = 0
local function area(spell, x, caster)
	count = count + 1
	local guid = string.format("0xF1000000000000%02X", count)
	here[guid] = { spell = spell or 19717, x = x or 0, y = 0, radius = 8, caster = caster or "0xF130003037000001" }
	return guid
end
local frame = CreateFrame("Frame") -- (the scanner listens to this event too)
local function reset(which, inZone)
	areas:ClearGround()
	here, mute, friend, zone, dist = {}, false, nil, "Elwynn Forest", 0
	install(which)
	wait(0.6)
	shapes, spawned = {}, 0
	zone = inZone or "Blackwing Lair"
	wait(1)
	scans = 0
end
local function missed() return string.find(areas:AreaCallState(), "since a miss", 1, true) and true or false end

----------------------------------------------------------------- new DLL
wow.test("drawn and removed in the frame it is told", function()
	reset("new")
	local g = area()
	frames(1)
	wow.eq(up(), 1)
	wow.eq(next(shapes) and shapes[next(shapes)].radius, 8)
	wait(5)
	wow.eq(up(), 1, "kept"); wow.eq(spawned, 1, "not drawn again by the checks")
	here[g] = nil
	frames(1)
	wow.eq(up(), 0)
	wait(3); wow.eq(up(), 0); wow.eq(missed(), false)
end)

wow.test("one check scan a second, not four", function()
	reset("new")
	area()
	wait(8)
	wow.ok(scans >= 7 and scans <= 9, scans .. " scans in 8 s")
end)

wow.test("an area already there when entering the zone, after a loading screen, with the option back on", function()
	reset("new")
	zone = "Elwynn Forest"
	wait(0.5)
	wow.eq(next(subs), nil, "not asked in a zone without any")
	area(); area(19717, 30)
	zone = "Blackwing Lair"
	wait(0.3)
	wow.eq(up(), 2)
	wow.fire("PLAYER_ENTERING_WORLD")
	wow.eq(up(), 0)
	wait(0.3); wow.eq(up(), 2, "after a loading screen")
	areas.db.profile.ground = false
	wait(0.3)
	wow.eq(up(), 0); wow.eq(next(subs), nil)
	areas.db.profile.ground = true
	wait(0.3); wow.eq(up(), 2, "option back on")
	wow.eq(missed(), false)
end)

wow.test("out of range, then back", function()
	reset("new")
	local g = area()
	frames(1); wow.eq(up(), 1)
	local a = here[g]
	here[g] = nil
	frames(1); wow.eq(up(), 0)
	wait(2)
	here[g] = a
	frames(1); wow.eq(up(), 1)
	here[g] = nil
	frames(1)
	here[g] = a -- at once
	frames(1); wow.eq(up(), 1)
	wait(2); wow.eq(up(), 1); wow.eq(missed(), false)
end)

wow.test("an area farther than 100 yards: told, and the check agrees", function()
	reset("new")
	area(19717, 150)
	frames(1); wow.eq(up(), 1)
	wait(3); wow.eq(up(), 1); wow.eq(spawned, 1); wow.eq(missed(), false)
end)

wow.test("told gone but still listed by the scan: not drawn again", function()
	reset("new")
	local g = area()
	frames(1)
	here[g].ghost = true
	frames(1); wow.eq(up(), 0)
	wait(2); wow.eq(up(), 0); wow.eq(missed(), false)
	here[g].ghost = nil
	frames(1); wow.eq(up(), 1, "back")
end)

wow.test("spells not listed, areas of a mob on our side: nothing", function()
	reset("new")
	area(133)
	friend = "0xF130003ABC000001"
	local g = area(22275, 0, friend)
	wait(2)
	wow.eq(up(), 0); wow.eq(missed(), false)
	here[g] = nil
	wait(1); wow.eq(up(), 0)
end)

wow.test("many areas at once: all drawn, a few a frame", function()
	reset("new")
	for i = 1, 10 do area(19717, i) end
	frames(1)
	wow.ok(up() >= 1)
	wait(0.3); wow.eq(up(), 10); wow.eq(spawned, 10)
end)

wow.test("Onyxia's Deep Breath: one band along the whole line, gone with the fire", function()
	reset("new", "Onyxia's Lair")
	local line = {}
	for i = 0, 11 do
		if i == 6 then frames(1) end -- (told over two frames)
		table.insert(line, area(22191 + i, i * 6))
	end
	wait(0.5)
	wow.eq(up("circle"), 12); wow.eq(up("rect"), 1)
	for _, s in pairs(shapes) do if s.shape == "rect" then wow.eq(s.length, 96, "66 yards + 30") end end
	for _, g in ipairs(line) do here[g] = nil end
	frames(1); wow.eq(up("circle"), 0)
	wait(0.2); wow.eq(up(), 0)
end)

wow.test("the DLL refuses the call: 4 scans a second", function()
	for _, f in ipairs({ function() return nil, "unavailable" end, function() error("no") end }) do
		reset("none")
		install("new")
		DP_SetAreaCallback = f
		zone = "Blackwing Lair"
		area()
		wait(0.5); wow.eq(up(), 1)
		scans = 0
		wait(4); wow.ok(scans >= 14, scans .. " scans in 4 s")
		here = {}
		wait(0.3); wow.eq(up(), 0)
	end
end)

----------------------------------------------------------------- older, none
wow.test("DucielPerf 1.2: 4 scans a second, within 100 yards", function()
	reset("1.2")
	wow.eq(next(subs), nil)
	local g = area(); area(19717, 150)
	wait(0.3); wow.eq(up(), 1)
	scans = 0
	wait(4); wow.ok(scans >= 14 and scans <= 17, scans .. " scans in 4 s")
	here[g] = nil
	wait(0.3); wow.eq(up(), 0)
end)

wow.test("no DLL: nothing and no error", function()
	reset("none")
	area()
	wait(3)
	wow.eq(up(), 0)
	areas:ClearGround()
	areas:Debug()
end)

----------------------------------------------------------------- calls that do not come
-- (last: the miss is remembered until /reload)
wow.test("gone without a call: removed by the check", function()
	reset("new")
	local g = area()
	frames(1); wow.eq(up(), 1)
	mute = true
	here[g] = nil
	wait(1.1); wow.eq(up(), 0)
	wait(1.1) -- (two checks have to agree)
end)

wow.test("never told: drawn by the check, then 4 scans a second again", function()
	reset("new")
	wow.eq(missed(), true, "the one before was a miss")
	mute = true
	local g = area()
	wait(0.3); wow.eq(up(), 1, "found by the fast scans")
	scans = 0
	wait(4); wow.ok(scans >= 14, scans .. " scans in 4 s")
	here[g] = nil
	wait(0.3); wow.eq(up(), 0)
	mute = false
	area()
	frames(1); wow.eq(up(), 1, "the calls still help")
	areas:Debug()
end)

wow.done()
