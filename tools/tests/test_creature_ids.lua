-- From the addon folder:
--   wowtest --pre tools/tests/pre_superwow.lua . Raids/MC Raids/BWL Raids/Onyxia tools/tests/test_creature_ids.lua
-- Creatures told by their number (DucielPerf after 1.2, scanVersion 2) whatever the client calls
-- them, and their targets read in one call; with DucielPerf 1.2, by name as before; without it,
-- nothing and no error. Plugins/CreatureIds.lua, Areas.lua, Core.lua, WorldIcons.lua, Golemagg,
-- Alchemists. Also meant to run with --locale frFR (and the others).

wow.advance(6) -- the version query has run, as after a login

----------------------------------------------------------------- the simulated world
local ME = "0x0000000000000001"
local world, raid, tokens, zone = {}, {}, {}, "Molten Core"
local function guidFor(u)
	if type(u) ~= "string" then return nil end
	if string.sub(u, 1, 2) == "0x" then return u end
	u = string.lower(u)
	if u == "player" then return ME end
	if tokens[u] then return tokens[u] end
	local _, _, n = string.find(u, "^raid(%d+)$")
	return n and raid[tonumber(n)]
end
local function U(u) return world[guidFor(u) or ""] end
UnitName = function(u) local m = U(u); return m and m.name end
UnitExists = function(u) if U(u) then return 1, guidFor(u) end end
UnitIsDead = function(u) local m = U(u); return m and m.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitIsGhost = function() return nil end
UnitIsFriend = function(a, b) local m = U(b); return m and m.friend and 1 or nil end
UnitAffectingCombat = function(u) local m = U(u); return m and m.combat and 1 or nil end
UnitBuff = function(u, i) local m = U(u); local id = m and m.buffs and m.buffs[i]; if id then return "t" .. id, 1, id end end
UnitDebuff = function() return nil end
UnitHealth = function() return 100 end
UnitHealthMax = function() return 100 end
UnitGUID, GetUnitField = nil, nil
GetNumRaidMembers = function() return table.getn(raid) end
GetNumPartyMembers = function() return 0 end
IsRaidLeader = function() return 1 end
IsRaidOfficer = function() return nil end
GetRealZoneText = function() return zone end
local marks = {}
GetRaidTargetIndex = function(u) return marks[guidFor(u) or ""] end
SetRaidTarget = function(u, i)
	for g, m in pairs(marks) do if m == i then marks[g] = nil end end
	marks[guidFor(u)] = i > 0 and i or nil
end

----------------------------------------------------------------- the simulated DLLs
local models, nextId, calls, version = {}, 0, {}, 2
local function called(name) calls[name] = (calls[name] or 0) + 1 end
local DLL = {}
function DLL.DP_SpawnModel() nextId = nextId + 1; models[nextId] = {}; return nextId end
function DLL.DP_ShapeModelPath(spec) return spec end
function DLL.DP_AttachModel(id, unit) models[id].guid = guidFor(unit); return 1 end
function DLL.DP_AttachGroundShape(spec, unit)
	nextId = nextId + 1
	models[nextId] = { guid = guidFor(unit), shape = spec.shape, radius = spec.radius }
	return nextId
end
function DLL.DP_RemoveModel(id) models[id] = nil; return 1 end
function DLL.DP_ModelExists(id) return models[id] and 1 or nil end
function DLL.DP_AttachIcon(spec, unit)
	nextId = nextId + 1
	models[nextId] = { guid = guidFor(unit), icon = spec.spell or spec.texture }
	return nextId
end
function DLL.DP_UpdateIcon() return 1 end
function DLL.DP_GetModelStats() called("stats"); return { iconVersion = 1, groundShapesFreed = 0, scanVersion = version } end
function DLL.DP_UnitTarget(u) called("target"); local m = U(u); return m and m.target end
function DLL.DP_GetNearbyCreatures()
	local t = {}
	for g, m in pairs(world) do if m.entry then table.insert(t, g) end end
	return t
end
function DLL.DP_ScanCreatures(out, range, filter)
	called("scan")
	local n = 0
	for g, m in pairs(world) do
		if m.entry and (not filter or filter[m.name] or (version and filter[m.entry])) then
			n = n + 1
			out[n] = out[n] or {}
			local c = out[n]
			c.guid, c.name, c.dead = g, m.name, m.dead or false
			if version then c.entry, c.target, c.facing = m.entry, m.target, 0 end
		end
	end
	return n
end
-- "new": after 1.2; "1.2": no entry, target, facing nor number filter; "none": no DLL
local function install(which)
	version = which == "new" and 2 or nil
	for name, f in pairs(DLL) do setglobal(name, which ~= "none" and f or nil) end
	-- (a new DLL is a new set of functions: its version is read again)
	if which ~= "none" then DP_GetModelStats = function() return DLL.DP_GetModelStats() end end
end

-- a module from its English name, in any language
local function mod(name)
	local BB = AceLibrary("Babble-Boss-2.2")
	return BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
end

local count = 0
local function mob(entry, name, more)
	count = count + 1
	local g = string.format("0xF130%06X%06X", entry, count)
	world[g] = more or {}
	world[g].entry, world[g].name = entry, name
	return g
end
local function player(n, name)
	local g = string.format("0x00000000000000%02X", 16 + n)
	world[g] = { name = name }
	raid[n] = g
	return g
end
local function on(guid, what)
	local n = 0
	for _, m in pairs(models) do if m.guid == guid and (not what or m.radius == what or m.icon == what) then n = n + 1 end end
	return n
end
local areas = BigWigsAreas
local function reset(which, inZone)
	areas:RemoveAll()
	areas:CancelAllScheduledEvents()
	world, raid, tokens, marks = {}, {}, {}, {}
	wow.advance(2, 0.1) -- (the shared creature list is empty again)
	install(which)
	zone = inZone or "Molten Core"
	world[ME] = { name = "Tester" }
	areas.db.profile.cleaves = false
	wow.fire("PLAYER_ENTERING_WORLD")
	wow.advance(1, 0.1)
	models, calls = {}, {}
end
local function wait(s) wow.advance(s, 0.05) end
local function found(name, prefix) return table.getn(areas:FindNearbyCreatures(name, 100, prefix, 0)) end

----------------------------------------------------------------- the table
wow.test("the numbers: one name each, and the translations lead to them", function()
	local seen, n = {}, 0
	local BB = AceLibrary("Babble-Boss-2.2")
	for name, entries in pairs(BigWigs.creatureIds) do
		for _, e in ipairs(entries) do
			wow.eq(seen[e], nil, name .. " " .. e)
			seen[e] = name
			wow.eq(BigWigs.creatureNames[e], name)
			local asked = BB:HasTranslation(name) and BB[name] or name
			local ok = false
			for _, x in ipairs(BigWigs:GetCreatureIds(asked)) do if x == e then ok = true end end
			wow.ok(ok, asked)
			n = n + 1
		end
	end
	wow.ok(n > 50)
	wow.eq(BigWigs:GetCreatureIds("Hogger"), nil)
end)

----------------------------------------------------------------- the lookups
wow.test("new DLL: found under any name the client shows", function()
	reset("new")
	mob(12076, "Élémentaire de lave"); mob(12076, "Unknown"); mob(12076, "Lava Elemental")
	mob(12129, "Gardien onyxien"); mob(40068, "Gardien onyxien")
	mob(14662, "Totem Nova de feu corrompu"); mob(14663, "Totem de Peau de pierre corrompu")
	wow.eq(found("Lava Elemental"), 3, "each once")
	wow.eq(found("Onyxian Warder"), 2, "both kinds")
	wow.eq(found("Corrupted Fire Nova Totem", true), 1, "by the start of the name")
	wow.eq(found("Gardien onyxien"), 2, "and by what the client shows")
	wow.eq(found("Core Rager"), 0)
	local ragers = mod("Blackwing Alchemist").translatedName
	mob(51233, "Alchimiste")
	wow.eq(found(ragers), 1, "the module's own, translated name")
	wow.ok((calls.stats or 0) <= 1, "the version is read once, not at each scan")
end)

wow.test("a name without a number, or a number not known for it: by name, as before", function()
	reset("new")
	mob(99999, "Core Rager"); mob(3, "Some Trash")
	wow.eq(found("Core Rager"), 1); wow.eq(found("Some Trash"), 1)
end)

wow.test("DucielPerf 1.2: by name only, as before", function()
	reset("1.2")
	mob(12076, "Élémentaire de lave"); mob(12076, "Lava Elemental")
	wow.eq(found("Lava Elemental"), 1)
	wow.eq(areas:CreatureTargets("Lava Elemental"), nil)
end)

wow.test("no DLL, or one that answers badly: nothing and no error", function()
	reset("none")
	mob(12076, "Lava Elemental")
	wow.eq(found("Lava Elemental"), 0)
	wow.eq(areas:FindNearbyCreature("Lava Elemental"), nil)
	wow.eq(areas:CreatureTargets("Lava Elemental"), nil)
	areas.db.profile.cleaves = true
	wait(2)
	for _, bad in ipairs({
		function() DP_GetModelStats = nil end,
		function() DP_GetModelStats = function() error("no") end end,
		function() DP_GetModelStats = function() return nil end end,
		function() DP_GetModelStats = function() return {} end end,
	}) do
		reset("1.2"); bad()
		mob(12076, "Lava Elemental")
		wow.eq(found("Lava Elemental"), 1)
		wow.eq(areas:CreatureTargets("Lava Elemental"), nil)
	end
	reset("new")
	DP_ScanCreatures = function() error("no") end
	mob(12076, "Lava Elemental")
	wow.eq(found("Lava Elemental"), 1, "the older function instead")
	wow.eq(areas:CreatureTargets("Lava Elemental"), nil)
end)

wow.test("CreatureTargets: living ones only, false without a target, cleared", function()
	reset("new")
	local a = player(1, "Anna")
	local d1 = mob(11672, "Chien", { target = a })
	local d2, d3 = mob(11672, "Chien"), mob(11672, "Chien", { dead = true, target = a })
	local list, targets = areas:CreatureTargets("Core Rager")
	wow.eq(table.getn(list), 2)
	wow.eq(targets[d1], a); wow.eq(targets[d2], false); wow.eq(targets[d3], nil)
	world[d1], world[d2].target = nil, a
	list, targets = areas:CreatureTargets("Core Rager")
	wow.eq(table.getn(list), 1); wow.eq(targets[d1], nil); wow.eq(targets[d2], a)
end)

----------------------------------------------------------------- what uses them
wow.test("cleave range: on the target, follows it, gone with the mob", function()
	for _, c in ipairs({ { "new", "Garde-wyrm" }, { "new", "Death Talon Wyrmguard" }, { "1.2", "Death Talon Wyrmguard" } }) do
		reset(c[1], "Blackwing Lair")
		areas.db.profile.cleaves = true
		local a, b = player(1, "Anna"), player(2, "Bert")
		local m = mob(12460, c[2], { target = a })
		local trash = mob(5, "Trash", { target = b })
		wait(1.5)
		local label = c[1] .. " " .. c[2]
		wow.eq(on(a, 8), 1, label); wow.eq(on(b), 0, label)
		world[m].target = b
		wait(0.4); wow.eq(on(a), 0, label .. " taunt"); wow.eq(on(b, 8), 1, label)
		world[m].target = nil
		wait(0.4); wow.eq(on(b), 0, label .. " no target")
		world[m].target = a
		wait(0.4); wow.eq(on(a), 1, label)
		if c[1] == "new" then wow.eq(calls.target, nil, "no DP_UnitTarget") else wow.ok(calls.target > 0) end
		world[m].dead = true
		wait(1.5); wow.eq(on(a), 0, label .. " dead")
		world[m].dead = nil
		wait(1.5); wow.eq(on(a), 1, label)
		areas.db.profile.cleaves = false
		wait(0.5); wow.eq(on(a), 0, label .. " option off")
	end
	reset("1.2", "Blackwing Lair")
	areas.db.profile.cleaves = true
	local a = player(1, "Anna")
	mob(12460, "Garde-wyrm", { target = a })
	wait(1.5); wow.eq(on(a), 0, "1.2: unknown name, as before")
end)

wow.test("a spell several creatures cast: only the right caster's is drawn", function()
	for _, c in ipairs({ { "new", "Tranchetripe", 1 }, { "1.2", "Razorgore the Untamed", 1 }, { "1.2", "Tranchetripe", 0 } }) do
		reset(c[1], "Blackwing Lair")
		local razor, kin = mob(12435, c[2]), mob(12465, "Wyrmkin")
		wow.fire("UNIT_CASTEVENT", kin, "", "START", 22425, 2000)
		wow.fire("UNIT_CASTEVENT", razor, "", "START", 22425, 2000)
		wait(0.5)
		wow.eq(on(kin), 0); wow.eq(on(razor, 45), c[3], c[1] .. " " .. c[2])
	end
end)

wow.test("Golemagg's dogs: marks follow their targets", function()
	local m = mod("Golemagg the Incinerator")
	m.db.profile.ragermarks = true
	for _, c in ipairs({ { "new", "Chien du Magma" }, { "1.2", "Core Rager" } }) do
		reset(c[1])
		local a, b = player(1, "Anna"), player(2, "Bert")
		local d = mob(11672, c[2], { target = a })
		m:StartRagerMarks()
		wow.eq(marks[a], 6, c[1])
		world[d].target = b
		wait(0.7)
		wow.eq(marks[a], nil); wow.eq(marks[b], 6, c[1])
		world[d].target = nil
		wait(0.7); wow.eq(marks[b], 6, "no target: the mark stays, as before")
		if c[1] == "new" then wow.eq(calls.target, nil, "no DP_UnitTarget") else wow.ok(calls.target > 0) end
		m:StopRagerMarks()
		wow.eq(marks[b], nil)
	end
end)

wow.test("marks on the targets of mobs (Core: Ebonroc's sparks)", function()
	local m = mod("Ebonroc")
	for _, c in ipairs({ { "new", "Étincelle" }, { "1.2", "Shadowflame Spark" } }) do
		reset(c[1], "Blackwing Lair")
		local a, b = player(1, "Anna"), player(2, "Bert")
		local s1 = mob(65151, c[2], { target = a })
		m:StartTargetMarks("sparks", "Shadowflame Spark", { 6, 5 }, 0.3)
		wow.eq(marks[a], 6, c[1])
		world[s1].target = b
		wait(0.7); wow.eq(marks[b], 6); wow.eq(marks[a], nil)
		if c[1] == "new" then wow.eq(calls.target, nil) else wow.ok(calls.target > 0) end
		world[s1] = nil
		wait(1.5); wow.eq(marks[b], nil, "mob gone: its mark too")
		m:StopTargetMarks("sparks")
	end
end)

wow.test("is one of these mobs still fighting? (Core)", function()
	for _, c in ipairs({ { "new", "Garde-wyrm", true }, { "1.2", "Garde-wyrm", false }, { "1.2", "Death Talon Wyrmguard", true }, { "none", "Death Talon Wyrmguard", false } }) do
		reset(c[1], "Blackwing Lair")
		local g = mob(12460, c[2])
		wow.eq(BigWigs:IsMobInCombat("Death Talon Wyrmguard"), false)
		world[g].combat = true
		wait(0.3)
		wow.eq(BigWigs:IsMobInCombat({ "Death Talon Wyrmguard" }), c[3], c[1] .. " " .. c[2])
		wow.eq(BigWigs:IsMobInCombat("Core Rager"), false)
		world[g].dead = true
		wait(0.3)
		wow.eq(BigWigs:IsMobInCombat("Death Talon Wyrmguard"), false)
	end
end)

wow.test("Blackwing Alchemists: the end is told at the last one's death only", function()
	local m = mod("Blackwing Alchemist")
	local sent = 0
	m.SendBossDeathSync = function() sent = sent + 1 end
	for _, c in ipairs({ { "new", "Alchimiste" }, { "new", m.translatedName }, { "1.2", m.translatedName } }) do
		reset(c[1], "Blackwing Lair")
		sent = 0
		local a1, a2 = mob(51233, c[2], { dead = true }), mob(51233, c[2])
		wait(0.3)
		m:CheckForBossDeath(string.format(UNITDIESOTHER, m:ToString()))
		wow.eq(sent, 0, c[1] .. ": one left")
		world[a2].dead = true
		wait(0.3)
		m:CheckForBossDeath(string.format(UNITDIESOTHER, m:ToString()))
		wow.eq(sent, 1, c[1])
	end
	m.SendBossDeathSync = nil
end)

wow.test("world icons: Majordomo's adds and the Corrupted Totems", function()
	local domo, nef = mod("Majordomo Executus"), mod("Nefarian")
	domo.db.profile.worldicons, nef.db.profile.worldicons = true, true
	local active = BigWigs.IsModuleActive
	BigWigs.IsModuleActive = function() return true end
	reset("new")
	local h = mob(11663, "Soigneur", { buffs = { 20619 } })
	domo:UNIT_CASTEVENT(h, h, "CAST", 20619, 0)
	wait(1.2); wow.eq(on(h), 1)
	domo:RemoveWorldIcons()
	reset("new", "Blackwing Lair")
	local t, boar = mob(14662, "Totem corrompu"), mob(5, "Sanglier")
	nef:TrackMobIcons("totems", { pattern = "^Corrupted .+ Totem", icons = { { "Fire Nova", { spell = 11315 } } } }, 5)
	wait(0.5); wow.eq(on(t, 11315), 1); wow.eq(on(boar), 0)
	nef:RemoveWorldIcons()
	BigWigs.IsModuleActive = active
end)

wow.done()
