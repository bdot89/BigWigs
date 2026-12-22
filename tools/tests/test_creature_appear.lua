-- From the addon folder:
--   wowtest . Raids/AQ40 tools/tests/test_creature_appear.lua      (and with --vanilla)
-- self:OnCreatureAppear (Plugins/CreatureAppear.lua): each living creature of some names in sight
-- told once, those already there at once, with the DLL's filtered scan, an older DLL's list of
-- every creature, or the raid's targets without the DLL. It stops by itself and at the fight's end.
-- Then Viscidus, whose globs and coming back are found this way.

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

----------------------------------------------------------------- the simulated world
local GLOB1, GLOB2, VISC = "0xF130003D3300A001", "0xF130003D3300A002", "0xF130003BC300A000"
local OTHER = "0xF13000000100B000"
local world = {}
local targets = {} -- unit token -> GUID
local raidSize = 0
local function U(u) return world[targets[u] or u] end
UnitName = function(u) local c = U(u); return c and c.name end
UnitExists = function(u) if U(u) then return 1 end end
UnitGUID = function(u) if U(u) then return targets[u] or u end end
UnitIsDead = function(u) local c = U(u); return c and c.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
GetNumRaidMembers = function() return raidSize end
GetNumPartyMembers = function() return 0 end

----------------------------------------------------------------- the simulated DLL
local dll = "new" -- "new" (scanVersion 2), "old" (no numbers), "list" (DP_GetNearbyCreatures), nil
local scans, filters = 0, {}
local function scan(out, range, filter)
	scans = scans + 1
	table.insert(filters, filter or false)
	local n = 0
	for g, c in pairs(world) do
		if not filter or filter[c.name] or (dll == "new" and filter[c.entry]) then
			n = n + 1
			out[n] = { guid = g, name = c.name, dead = c.dead or false, entry = dll == "new" and c.entry or nil }
		end
	end
	return n
end
local function install(kind)
	dll = kind
	DP_ScanCreatures = (kind == "new" or kind == "old") and function(out, range, filter)
		return scan(out, range, kind == "new" and filter or nil)
	end or nil
	DP_GetNearbyCreatures = kind == "list" and function()
		scans = scans + 1
		local list = {}
		for g in pairs(world) do table.insert(list, g) end
		return list
	end or nil
	DP_GetModelStats = kind and function() return { scanVersion = kind == "new" and 2 or 1 } end or nil
end

local W = BigWigsCreatureAppear
local owner = { told = {} }
function owner:Seen(guid, name) table.insert(self.told, (guid or "?") .. " " .. name) end
local function told() return table.getn(owner.told) end

local function reset(kind)
	W:StopOwner(owner)
	install(kind)
	world, targets, raidSize, scans, filters, owner.told = {}, {}, 0, 0, {}, {}
	wow.advance(1, 0.1) -- (the shared list of the creatures around, kept 0.2 s, forgets the last test)
end
local function glob(g, dead) world[g] = { name = "Glob of Viscidus", entry = 15667, dead = dead } end

----------------------------------------------------------------- the utility
for _, kind in ipairs({ "new", "old", "list" }) do
	wow.test("DLL " .. kind .. ": those there at once, each one once, then each one that comes", function()
		reset(kind)
		glob(GLOB1); world[OTHER] = { name = "Anubisath Defender", entry = 15277 }
		W:Watch(owner, "t", "Glob of Viscidus", "Seen")
		wow.eq(told(), 1, "at once"); wow.eq(owner.told[1], GLOB1 .. " Glob of Viscidus")
		wow.advance(1, 0.05); wow.eq(told(), 1, "once")
		glob(GLOB2); wow.advance(0.25, 0.05); wow.eq(told(), 2); wow.eq(owner.told[2], GLOB2 .. " Glob of Viscidus")
		W:StopOwner(owner)
	end)
end

wow.test("with the numbers: one called Unknown, filtered by the DLL, every 0.1 s", function()
	reset("new")
	W:Watch(owner, "t", { "Viscidus", "Glob of Viscidus" }, "Seen")
	wow.eq(filters[1][15667], "Glob of Viscidus"); wow.eq(filters[1][15299], "Viscidus")
	world[GLOB1] = { name = "Unknown", entry = 15667 }
	wow.advance(0.1, 0.05); wow.eq(told(), 1); wow.eq(owner.told[1], GLOB1 .. " Glob of Viscidus")
	scans = 0; wow.advance(1, 0.05); wow.ok(scans >= 9 and scans <= 11, "about 10 a second, got " .. scans)
	W:StopOwner(owner)
end)

wow.test("the dead are not told; gone and back is told again", function()
	reset("new")
	glob(GLOB1, true); W:Watch(owner, "t", "Glob of Viscidus", "Seen")
	wow.eq(told(), 0)
	glob(GLOB1); wow.advance(0.1, 0.05); wow.eq(told(), 1)
	local c = world[GLOB1]; world[GLOB1] = nil; wow.advance(0.5, 0.05); wow.eq(told(), 1)
	world[GLOB1] = c; wow.advance(0.1, 0.05); wow.eq(told(), 2)
	W:StopOwner(owner)
end)

wow.test("no DLL: the raid's targets, by GUID; else by name", function()
	reset(nil)
	glob(GLOB1); glob(GLOB2)
	W:Watch(owner, "t", "Glob of Viscidus", "Seen")
	wow.eq(told(), 0, "nobody targets them")
	raidSize = 2; targets["raid2target"] = GLOB2
	wow.advance(0.25, 0.05); wow.eq(told(), 1); wow.eq(owner.told[1], GLOB2 .. " Glob of Viscidus")
	targets["target"] = GLOB2; wow.advance(0.5, 0.05); wow.eq(told(), 1, "the same one")
	targets["mouseover"] = GLOB1; wow.advance(0.25, 0.05); wow.eq(told(), 2)
	local guid = UnitGUID; UnitGUID = nil
	W:Watch(owner, "t", "Glob of Viscidus", "Seen") -- (the same id: starts over)
	wow.eq(told(), 3); wow.eq(owner.told[3], "? Glob of Viscidus", "once for the name, guid nil")
	UnitGUID = guid
	W:StopOwner(owner)
end)

wow.test("stops: after its seconds, cancelled (from its handler too), and no scan left", function()
	reset("new")
	W:Watch(owner, "t", "Glob of Viscidus", "Seen", 1)
	wow.advance(0.95, 0.05); wow.ok(W:IsWatching(owner, "t"))
	wow.advance(0.1, 0.05); wow.ok(not W:IsWatching(owner, "t")); wow.eq(W:Count(), 0)
	scans = 0; wow.advance(1, 0.05); wow.eq(scans, 0)
	W:Watch(owner, "a", "Glob of Viscidus", function(self, guid) W:Cancel(self, "a") end)
	W:Watch(owner, "b", "Glob of Viscidus", "Seen")
	glob(GLOB1); wow.advance(0.1, 0.05)
	wow.ok(not W:IsWatching(owner, "a")); wow.eq(told(), 1, "the next one still told")
	W:Cancel(owner, "b"); wow.eq(W:Count(), 0)
end)

----------------------------------------------------------------- Viscidus
local m = BigWigs:GetModule("Viscidus")
local bars = {}
local spy = {}
AceLibrary("AceEvent-2.0"):embed(spy)
spy:RegisterEvent("BigWigs_StartCounterBar", function(_, text) table.insert(bars, "start " .. text) end)
spy:RegisterEvent("BigWigs_StopCounterBar", function(_, text) table.insert(bars, "stop " .. text) end)
local function has(what)
	for _, b in ipairs(bars) do if b == what then return true end end
	return false
end
local POKE, GLOBS, FROST = "Pokes remaining", "Globs remaining", "Frost hits remaining"

local function engage(kind)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(m:ToString()) end
	reset(kind)
	world[VISC] = { name = "Viscidus", entry = 15299 }
	targets["target"] = VISC
	BigWigs:ToggleActive(true)
	BigWigs:EnableModule(m:ToString())
	m:Engage()
	m:BigWigs_RecvSync("ViscidusFrozen" .. m.revision)
	m:BigWigs_RecvSync("ViscidusShatter" .. m.revision)
	bars = {}
end
-- the server: globs come, Viscidus hides 2.5 s later, then comes back
local function explode()
	glob(GLOB1); glob(GLOB2)
	targets["target"] = GLOB1
	wow.advance(2.5, 0.05)
	world[VISC] = nil
end
local function reform()
	world[VISC] = { name = "Viscidus", entry = 15299 }
	targets["target"] = VISC
end

for _, kind in ipairs({ "new", "old", "list", false }) do
	wow.test("Viscidus, DLL " .. tostring(kind) .. ": globs, then frost when he comes back", function()
		engage(kind or nil)
		wow.ok(m:IsWatchingCreatures("ViscidusShattered"))
		explode()
		wow.ok(has("stop " .. POKE) and has("start " .. GLOBS), "glob section")
		wow.ok(not has("start " .. FROST), "not while he is still there")
		wow.advance(10, 0.05); wow.ok(not has("start " .. FROST))
		reform(); wow.advance(0.25, 0.05)
		wow.ok(has("stop " .. GLOBS) and has("start " .. FROST), "frost section")
		wow.ok(not m:IsWatchingCreatures("ViscidusShattered"), "done looking")
		local n = table.getn(bars); wow.advance(2, 0.05); wow.eq(table.getn(bars), n, "nothing more")
	end)
end

wow.test("Viscidus: the shatter told twice, the fight ends, the module turned off", function()
	engage("new")
	glob(GLOB1); wow.advance(0.2, 0.05)
	m:BigWigs_RecvSync("ViscidusShatter" .. m.revision) -- (another raider, past the throttle)
	local starts = 0
	for _, b in ipairs(bars) do if b == "start " .. GLOBS then starts = starts + 1 end end
	wow.eq(starts, 1, "the glob section once")
	m:Disengage(); wow.ok(not m:IsWatchingCreatures("ViscidusShattered")); wow.eq(W:Count(), 0)
	engage("new")
	BigWigs:DisableModule(m:ToString()); wow.eq(W:Count(), 0)
end)
wow.done()
