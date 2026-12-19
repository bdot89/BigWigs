-- From the addon folder:
--   wowtest . Raids/MC Raids/AQ40 Raids/Naxxramas Raids/KarazhanUpper Raids/BWL tools/tests/test_one_call_reads.lua
-- The raid read in one call with DucielPerf after 1.2: distances (DP_ScanPlayers, the
-- proximity window) and raid marks (DP_GetRaidTargets), on a simulated client with the new
-- DLL, with 1.2 (neither function) and without any; and readings that are wrong.

----------------------------------------------------------------- the simulated world
local world = {}  -- GUID -> { name, x, reach, dead, player, far, unnamed, power }
local raid = {}   -- GUIDs of raid1..n
local target = {} -- [raid index] = GUID of their target
local superwow, unitxp = true, true
local ME = "0x00000000000000AA"
local PET = "0xF13000ABCD000001"

local function guidOf(unit)
	if type(unit) ~= "string" then return nil end
	if string.sub(unit, 1, 2) == "0x" then return superwow and unit or nil end
	local u = string.lower(unit)
	if u == "player" then return ME end
	local _, _, n, t = string.find(u, "^raid(%d+)(%a*)$")
	if n and t == "" then return raid[tonumber(n)] end
	if n and t == "target" then return target[tonumber(n)] end
	local _, _, m = string.find(u, "^mark(%d)$")
	if m and superwow then return wow_marks[tonumber(m)] or nil end
	return nil
end
local function isRaid(unit) return string.find(string.lower(unit), "^raid%d+$") end
local function U(unit)
	local u = world[guidOf(unit) or ""]
	if u and (not u.far or isRaid(unit)) then return u end
	return nil
end
wow_marks = {} -- [1..8] = GUID: the client's own list

UnitExists = function(unit) if U(unit) then return 1, superwow and guidOf(unit) or nil end end
UnitName = function(unit) local u = U(unit); return u and u.name end
UnitClass = function() return "Mage", "MAGE" end
UnitIsDead = function(unit) local u = U(unit); return u and u.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitIsUnit = function(a, b) return guidOf(a) and guidOf(a) == guidOf(b) and 1 or nil end
UnitIsPlayer = function(unit) local u = U(unit); return u and u.player and 1 or nil end
UnitPowerType = function(unit) local u = U(unit); return u and u.power or 0 end
GetNumRaidMembers = function() return table.getn(raid) end
GetRaidRosterInfo = function(i) local u = world[raid[i] or ""]; if u then return u.name, 0, i, 60, "Mage", "MAGE", "" end end
IsRaidLeader = function() return 1 end
IsRaidOfficer = function() return nil end
GetRaidTargetIndex = function(unit)
	local guid = guidOf(unit)
	-- as the client does: a unit word with no unit behind is "worn by nobody", the first free mark
	local nobody = not guid and string.sub(unit, 1, 2) ~= "0x"
	for m = 1, 8 do
		if guid and wow_marks[m] == guid or nobody and not wow_marks[m] then return m end
	end
	return nil
end
local sent = {}
SetRaidTarget = function(unit, m) table.insert(sent, { guidOf(unit), m }) end

local xpCalls, brackets = 0, { 28, 11.11, 9.9, 28 }
UnitXP = function(what, a, b)
	if what ~= "distanceBetween" or not unitxp then error("not UnitXP_SP3") end
	xpCalls = xpCalls + 1
	local p, q = U(a), U(b)
	if not p or not q or p.far or q.far then return nil end
	return math.max(0, math.abs(p.x - q.x) - p.reach - q.reach)
end
CheckInteractDistance = function(unit, i)
	local u = U(unit)
	return u and not u.far and math.abs(u.x - world[ME].x) <= brackets[i] and 1 or nil
end

-- the DLL's own rules (src/modules/scanplayers_lua.h, scan_lua.h)
local scans = 0
local function ScanPlayers(out, range, filter)
	scans = scans + 1
	local keep = {}
	for k in pairs(filter) do keep[string.upper(k)] = k end
	local n = 0
	for guid, u in pairs(world) do
		local dist = math.abs(u.x - world[ME].x)
		if u.player and not u.far and guid ~= ME and dist <= range then
			local name = u.unnamed and "Unknown" or u.name
			if keep[string.upper(guid)] or keep[string.upper(name)] == name then
				n = n + 1
				out[n] = out[n] or {}
				local p = out[n]
				p.guid, p.name, p.dist, p.reach, p.dead = guid, name, dist, world[ME].reach + u.reach, u.dead and true or false
			end
		end
	end
	return n
end
local function GetRaidTargets(out)
	local n = 0
	for m = 1, 8 do out[m] = wow_marks[m] or false; if out[m] then n = n + 1 end end
	return n
end

local function client(dll, xp, sw)
	DP_ScanPlayers = dll == "new" and ScanPlayers or nil
	DP_GetRaidTargets = dll == "new" and GetRaidTargets or nil
	DP_UnitTarget = dll and function() return nil end or nil
	unitxp, superwow = xp ~= false, sw ~= false
	SUPERWOW_VERSION = superwow and "1.5" or nil
end
local function newRaid(members) -- { name, x [, fields] }; the player is raid1
	world, raid, target, wow_marks, sent, xpCalls, scans = {}, { ME }, {}, {}, {}, 0, 0
	world[ME] = { name = "Tester", x = 0, reach = 1.5, player = true }
	for i, d in ipairs(members or {}) do
		local guid = string.format("0x%016X", 2570 + i) -- 0x...0A0B: letters in the GUID
		local u = { name = d[1], x = d[2], reach = 1.5, player = true }
		for k, v in pairs(d[3] or {}) do u[k] = v end
		world[guid] = u
		if not u.outsider then table.insert(raid, guid) end
		u.guid = guid
	end
	BigWigsProximity:RAID_ROSTER_UPDATE()
end

----------------------------------------------------------------- proximity
if not BigWigsProximity:IsEventRegistered("BigWigs_ShowProximity") then BigWigsProximity:OnEnable() end
local function shown(moduleName)
	if moduleName then
		local m = BigWigs:GetModule(moduleName)
		wow.ok(m, "module " .. moduleName)
		m.db.profile.proximity = true
	end
	BigWigsProximity:BigWigs_HideProximity()
	BigWigsProximity:BigWigs_ShowProximity(moduleName)
	BigWigsProximity:UpdateProximity()
	local f = BigWigsProximityAnchor
	return (f.text:GetText() or "") .. "\n" .. (f.text2:GetText() or "")
end
local function has(text, name) return string.find(text, name, 1, true) and true or false end

local BOSSES = {
	{ "C'Thun", 11.11 }, { "Kel'Thuzad", 11.11 }, { "Sapphiron", 11.11 }, { "The Four Horsemen", 11.11 },
	{ "Ley-Watcher Incantagos", 11.11 }, { "Kruul", 11.11 }, { "Ragnaros", 10 }, { nil, 11.11 },
}

wow.test("proximity: same yards with the DLL as with UnitXP_SP3, edge to edge", function()
	for _, b in ipairs(BOSSES) do
		local name, yards = b[1], b[2]
		for _, dll in ipairs({ "new", "1.2", "none" }) do
			client(dll ~= "none" and dll or nil)
			-- centres: 3 yards (both reaches) more than the edges
			newRaid({ { "Within", yards + 3 - 0.01 }, { "Beyond", yards + 3 + 0.01 }, { "Large", yards + 7.9, { reach = 6.5 } } })
			local text = shown(name)
			local what = tostring(name) .. " " .. dll
			wow.ok(has(text, "Within"), what .. ": warns at the limit")
			wow.ok(not has(text, "Beyond"), what .. ": not beyond")
			wow.ok(has(text, "Large"), what .. ": a longer reach counts")
			wow.ok(has(text, math.floor(yards + 0.5) .. "y G2"), what .. ": yards shown edge to edge: " .. text)
			wow.eq(xpCalls > 0, dll ~= "new", what .. ": UnitXP_SP3 calls")
			wow.eq(scans > 0, dll == "new", what .. ": DLL scans")
		end
	end
end)

wow.test("proximity: one scan an update, the raid's order kept", function()
	client("new")
	newRaid({ { "Alice", 9 }, { "Bob", 4 }, { "Carol", 2 } })
	local text = shown("C'Thun")
	scans = 0
	BigWigsProximity:UpdateProximity()
	wow.eq(scans, 1)
	local a, b, c = string.find(text, "Alice"), string.find(text, "Bob"), string.find(text, "Carol")
	wow.ok(a < b and b < c)
	wow.ok(has(text, "0y G4"), "never under 0 yards: " .. text)
end)

wow.test("proximity: outsiders, the dead and yourself are left out", function()
	for _, dll in ipairs({ "new", "1.2" }) do
		client(dll)
		newRaid({ { "Outsider", 2, { outsider = true } }, { "Deadman", 2, { dead = true } }, { "Faraway", 2, { far = true } } })
		local text = shown("C'Thun")
		for _, n in ipairs({ "Outsider", "Deadman", "Faraway", "Tester" }) do wow.ok(not has(text, n), dll .. " " .. n) end
	end
end)

wow.test("proximity: Ragnaros counts mana users only", function()
	for _, dll in ipairs({ "new", "1.2" }) do
		client(dll)
		newRaid({ { "Warrior", 5, { power = 1 } }, { "Priest", 5 } })
		local text = shown("Ragnaros")
		wow.ok(has(text, "Priest") and not has(text, "Warrior"), dll)
	end
end)

wow.test("proximity: a member whose name the client does not know yet", function()
	client("new")
	newRaid({ { "Latename", 5, { unnamed = true } } })
	wow.ok(has(shown("C'Thun"), "Latename"))
end)

wow.test("proximity: the roster follows the raid", function()
	client("new")
	newRaid({ { "Alice", 5 }, { "Bob", 5, { outsider = true } } })
	wow.ok(not has(shown("C'Thun"), "Bob"))
	local bob
	for guid, u in pairs(world) do if u.name == "Bob" then bob = guid end end
	raid[2] = bob -- Alice leaves, Bob takes her place
	wow.fire("RAID_ROSTER_UPDATE")
	BigWigsProximity:UpdateProximity()
	local text = BigWigsProximityAnchor.text:GetText()
	wow.ok(has(text, "Bob") and not has(text, "Alice"), text)
end)

wow.test("proximity: works without UnitXP_SP3, never later than its brackets", function()
	client("new", false)
	newRaid({ { "Within", 14.1 }, { "Beyond", 14.2 } })
	local text = shown("C'Thun")
	wow.ok(has(text, "Within") and not has(text, "Beyond"))
	client(nil, false) -- no DLL at all: the client's brackets, centre to centre
	newRaid({ { "Within", 11.1 }, { "Beyond", 11.2 } })
	text = shown("C'Thun")
	wow.ok(has(text, "Within") and not has(text, "Beyond"))
	newRaid({ { "Within", 9.8 }, { "Beyond", 10 } })
	text = shown("Ragnaros")
	wow.ok(has(text, "Within") and not has(text, "Beyond"))
end)

wow.test("proximity: a scan that fails falls back on UnitXP_SP3", function()
	for _, bad in ipairs({ function() error("broken") end, function() return nil end,
		function(out) out[1] = { name = "Alice", dist = 50 }; return 1 end }) do
		client("new")
		newRaid({ { "Alice", 5 } })
		DP_ScanPlayers = bad
		wow.ok(has(shown("C'Thun"), "Alice"))
	end
end)

wow.test("proximity: a module's own check still works", function()
	client("new")
	newRaid({ { "Alice", 5 }, { "Bob", 5 } })
	local m = BigWigs:GetModule("C'Thun")
	local yards = m.proximityYards
	m.proximityYards, m.proximityCheck = nil, function(unit) return UnitName(unit) == "Bob" end
	local text = shown("C'Thun")
	m.proximityYards, m.proximityCheck = yards, nil
	wow.ok(has(text, "Bob") and not has(text, "Alice"))
	wow.eq(scans, 0)
end)
BigWigsProximity:BigWigs_HideProximity()

----------------------------------------------------------------- raid marks
local function free(exclude) -- the mark a module would put now
	local m = BigWigs:GetModule("Kruul")
	m.recentlyUsedMarks = nil
	return m:GetAvailableRaidMark(exclude)
end
local function mob(guid, fields)
	world[guid] = { name = "Mob", x = 10, reach = 3 }
	for k, v in pairs(fields or {}) do world[guid][k] = v end
	return guid
end

wow.test("marks: a mob nobody targets keeps its mark", function()
	client("new"); newRaid({ { "Alice", 5 } })
	wow_marks[8] = mob(PET)
	wow_marks[7] = raid[2]
	wow.eq(free(), 6)
	wow.eq(free({ 6 }), 5)
	for _, dll in ipairs({ "1.2", "none" }) do -- before: raid members only
		client(dll ~= "none" and dll or nil)
		wow.eq(free(), 8)
	end
	client("new", true, false) -- nothing to check the reading with, without SuperWoW
	wow.eq(free(), 8)
end)

wow.test("marks: a mark left on a dead or despawned mob is free", function()
	client("new"); newRaid({ { "Alice", 5 } })
	wow_marks[8] = mob(PET, { dead = true })
	wow_marks[7] = "0xF13000ABCD000002" -- gone
	wow_marks[6] = mob("0xF13000ABCD000003", { far = true })
	wow.eq(free(), 8); wow.eq(free({ 8 }), 7); wow.eq(free({ 8, 7 }), 6)
	for m = 1, 8 do wow_marks[m] = "0xF13000ABCD00001" .. m end
	wow.eq(free(), 8, "8 marks on mobs that are gone block nothing")
end)

wow.test("marks: a raid member keeps theirs dead or out of sight", function()
	client("new"); newRaid({ { "Alice", 5, { dead = true } }, { "Bob", 500, { far = true } } })
	wow_marks[8], wow_marks[7] = raid[2], raid[3]
	wow.eq(free(), 6)
end)

wow.test("marks: a wrong reading neither takes a mark nor holds one back", function()
	local readings = {
		{ "all free", function(out) for m = 1, 8 do out[m] = false end return 0 end },
		{ "all on a mob", function(out) for m = 1, 8 do out[m] = PET end return 8 end },
		{ "shifted by one", function(out) for m = 1, 8 do out[m] = wow_marks[m - 1] or false end return 2 end },
		{ "nothing written", function() return 2 end },
		{ "no count", function(out) for m = 1, 8 do out[m] = false end end },
		{ "not GUIDs", function(out) for m = 1, 8 do out[m] = m end return 8 end },
		{ "an error", function() error("broken") end },
	}
	for _, r in ipairs(readings) do
		client("new"); newRaid({ { "Alice", 5 } })
		mob(PET)
		wow_marks[8] = raid[2]
		DP_GetRaidTargets = r[2]
		wow.eq(free(), 7, r[1])
	end
end)

wow.test("marks: the marks on the mobs' targets (StartTargetMarks)", function()
	local m = BigWigs:GetModule("Ebonroc")
	local areas = BigWigsAreas.FindNearbyCreatures
	BigWigsAreas.FindNearbyCreatures = function() return { "0xF13000ABCD0000F1" } end
	local function put()
		mob("0xF13000ABCD0000F1")
		DP_UnitTarget = function() return raid[2] end
		sent = {}
		m:StartTargetMarks("t", "Mob", { 6, 5, 4 }, 0.3)
		local s = sent[1]
		sent = {}
		m:StopTargetMarks("t")
		return s and s[1] == raid[2] and s[2]
	end
	client("new"); newRaid({ { "Alice", 5 } })
	wow_marks[6] = mob(PET) -- nobody targets it
	wow.eq(put(), 5)
	client("1.2")
	wow.eq(put(), 6)        -- as before: not seen
	target[1] = PET
	wow.eq(put(), 5)        -- as before: seen through raid1's target
	BigWigsAreas.FindNearbyCreatures = areas
end)

wow.test("marks: put and given back as before", function()
	client("new"); newRaid({ { "Alice", 5 } })
	wow_marks[3] = raid[2]
	local m = BigWigs:GetModule("Kruul")
	m.storedPlayerMarks, m.initialPlayerMarks = {}, {}
	m:SetRaidTargetForPlayer("Alice", free())
	wow.eq(sent[1][2], 8)
	wow_marks[3], wow_marks[8] = nil, raid[2]
	m:RestorePreviousRaidTargetForPlayer("Alice")
	wow.eq(sent[2][2], 3)
end)

----------------------------------------------------------------- no free mark left
-- the server's answer: what was sent is applied, a mark is worn by one unit at a time
local function flush()
	for _, s in ipairs(sent) do
		for m = 1, 8 do
			if wow_marks[m] == s[1] or m == s[2] then wow_marks[m] = nil end
		end
		if s[2] ~= 0 then wow_marks[s[2]] = s[1] end
	end
	sent = {}
end
local function guid(name)
	for g, u in pairs(world) do if u.name == name then return g end end
end
local function markOf(name)
	local g = guid(name)
	for m = 1, 8 do if wow_marks[m] == g then return m end end
	return 0
end
local function mobGuid(i) return "0xF13000ABCD00010" .. i end
local MODES = { { "new" }, { "1.2" }, { "none" }, { "1.2", false } } -- DLL, SuperWoW
local function eachMode(run)
	for _, mode in ipairs(MODES) do
		client(mode[1] ~= "none" and mode[1] or nil, true, mode[2])
		local what = mode[1] .. (mode[2] == false and ", no SuperWoW" or "")
		-- P1..P10 and, before the fight, Star to Triangle on W1..W4, Moon to Skull on living mobs
		local members = {}
		for i = 1, 10 do table.insert(members, { "P" .. i, 50 }) end
		for i = 1, 4 do table.insert(members, { "W" .. i, 50 }) end
		newRaid(members)
		for i = 1, 4 do wow_marks[i] = guid("W" .. i) end
		for i = 5, 8 do
			wow_marks[i] = mob(mobGuid(i), { name = "Mob" .. i })
			target[i] = mobGuid(i) -- seen by the raid without the DLL too
		end
		for _, n in ipairs({ "Kruul", "Anomalus", "Ebonroc", "Blackwing Alchemist" }) do
			local m = BigWigs:GetModule(n)
			m.storedPlayerMarks, m.initialPlayerMarks, m.recentlyUsedMarks, m.targetMarks = {}, {}, {}, {}
		end
		BigWigsRaidIcon:BigWigs_RemoveRaidIcon(true)
		sent = {}
		run(what, mode[1] == "new", mode)
	end
end
local kruul = BigWigs:GetModule("Kruul")
local function curse(name, m, exclude)
	m = m or kruul
	local mark = m:GetAvailableRaidMark(exclude, nil, name)
	if mark then m:SetRaidTargetForPlayer(name, mark) end
	return mark
end

wow.test("8 marks taken: the least important goes first, Skull last, ours never", function()
	eachMode(function(what)
		for i = 1, 8 do
			wow.eq(curse("P" .. i), i, what)
			if math.mod(i, 2) == 0 then flush() end -- the server's answer, sometimes late
		end
		wow.eq(curse("P9"), nil, what .. ": all 8 are ours")
		for i = 1, 8 do wow.eq(markOf("P" .. i), i, what) end
	end)
end)

wow.test("8 marks taken: a mark that gets free is used first", function()
	eachMode(function(what)
		wow_marks[4] = nil
		wow.eq(curse("P1"), 4, what)
		wow.eq(curse("P2"), 1, what)
	end)
end)

wow.test("8 marks taken: the marks a module refuses stay", function()
	eachMode(function(what)
		for i = 1, 7 do
			wow.eq(curse("P" .. i, nil, { 8 }), i, what)
			flush()
		end
		wow.eq(curse("P8", nil, { 8 }), nil, what)
		wow.eq(wow_marks[8], mobGuid(8), what)
	end)
end)

wow.test("8 marks taken: marks in use by another module, an icon or a mob's target stay", function()
	local active = BigWigs.IsModuleActive
	BigWigs.IsModuleActive = function(self, m) return m == BigWigs:GetModule("Anomalus") or m == BigWigs:GetModule("Ebonroc") or active(self, m) end
	eachMode(function(what)
		BigWigs:GetModule("Anomalus"):SetRaidTargetForPlayer("P1", 1)
		BigWigsRaidIcon.db.profile.place = true
		BigWigsRaidIcon:BigWigs_SetRaidIcon("P2", 2, "test")
		BigWigs:GetModule("Ebonroc").targetMarks = { t = { mark = { x = 3 }, target = { x = guid("W3") }, taken = {} } }
		flush()
		wow.eq(curse("P5"), 4, what)
		flush()
		-- one of them moved by hand: not ours any more
		wow_marks[1] = guid("W1")
		wow.advance(3)
		wow.eq(curse("P6"), 1, what)
	end)
	BigWigs.IsModuleActive = active
end)

wow.test("8 marks taken: the same player cursed again keeps their mark", function()
	eachMode(function(what)
		wow.eq(curse("P1"), 1, what); flush()
		wow.advance(3)
		wow.eq(curse("P1"), 1, what); flush()
		wow.eq(markOf("W2"), 2, what)
	end)
end)

wow.test("a mark taken from a raid member goes back to them", function()
	eachMode(function(what)
		curse("P1"); flush()
		wow.eq(markOf("W1"), 0, what)
		kruul:RestorePreviousRaidTargetForPlayer("P1"); flush()
		wow.eq(markOf("W1"), 1, what); wow.eq(markOf("P1"), 0, what)
	end)
end)

wow.test("a member whose mark was taken is marked too: theirs comes back, in any order", function()
	eachMode(function(what)
		for _, order in ipairs({ { "P1", "W1" }, { "W1", "P1" } }) do
			for _, late in ipairs({ false, true }) do
				curse("P1"); flush() -- Star off W1
				wow.eq(curse("W1"), 2, what); flush() -- Circle off W2
				for _, n in ipairs(order) do
					kruul:RestorePreviousRaidTargetForPlayer(n)
					if not late then flush() end
				end
				flush()
				local how = what .. ", " .. order[1] .. " first" .. (late and ", together" or "")
				wow.eq(markOf("W2"), 2, how)
				if late or order[1] == "P1" then wow.eq(markOf("W1"), 1, how) end
				wow_marks[1], wow_marks[2] = guid("W1"), guid("W2")
				wow.advance(3)
			end
		end
	end)
end)

wow.test("a free mark is free, also when raid members have no target", function()
	eachMode(function(what)
		for free = 1, 8 do
			for i = 1, 8 do wow_marks[i] = i ~= free and mob(mobGuid(i), { name = "Mob" .. i }) or nil end
			for i = 1, 8 do target[i] = i ~= free and mobGuid(i) or nil end
			kruul.recentlyUsedMarks = {}
			wow.eq(kruul:GetAvailableRaidMark(nil, nil, "P1"), free, what)
		end
	end)
end)

wow.test("a mark taken from a mob goes back to it while it lives, with the new DLL", function()
	for _, case in ipairs({ "alive", "dead", "gone", "marked again", "given meanwhile" }) do
		eachMode(function(what, dll)
			for i = 1, 4 do wow_marks[i] = guid("P" .. (i + 4)) end
			what = what .. ", " .. case
			wow.eq(curse("P1", nil, { 1, 2, 3, 4 }), 5, what); flush()
			wow.advance(3)
			if case == "dead" then world[mobGuid(5)].dead = true end
			if case == "gone" then world[mobGuid(5)] = nil end
			if case == "marked again" then wow_marks[8] = nil; wow_marks[7] = mobGuid(5) end
			if case == "given meanwhile" then wow_marks[5] = mobGuid(6) end
			kruul:RestorePreviousRaidTargetForPlayer("P1"); flush()
			local expected = dll and case == "alive" and mobGuid(5) or case == "given meanwhile" and mobGuid(6) or nil
			wow.eq(wow_marks[5], expected, what)
			if case == "marked again" then wow.eq(wow_marks[7], mobGuid(5), what) end
		end)
	end
end)

wow.test("marks on the mobs' targets: the least important is taken, and given back", function()
	local ebonroc, areas, spark = BigWigs:GetModule("Ebonroc"), BigWigsAreas.FindNearbyCreatures, "0xF13000ABCD0000F1"
	local creatureTargets = BigWigsAreas.CreatureTargets
	BigWigsAreas.CreatureTargets = nil
	eachMode(function(what, dll, mode)
		if mode[2] == false then return end -- (a mob's target is a GUID: only a unit with SuperWoW)
		BigWigsAreas.FindNearbyCreatures = function() return { spark } end
		mob(spark, { name = "Spark" })
		DP_UnitTarget = function() return guid("P1") end
		ebonroc:StartTargetMarks("t", "Spark", { 6, 5, 4, 3, 2 }, 0.3); flush()
		wow.eq(markOf("P1"), 2, what)
		wow.eq(curse("P2"), 1, what); flush()
		ebonroc:StopTargetMarks("t"); flush()
		wow.eq(markOf("P1"), 0, what); wow.eq(markOf("W2"), 2, what)
		ebonroc:StartTargetMarks("t", "Spark", { 6, 5 }, 0.3); flush()
		wow.eq(markOf("P1"), 5, what)
		ebonroc:StopTargetMarks("t"); flush()
		wow.eq(wow_marks[5], dll and mobGuid(5) or nil, what)
	end)
	BigWigsAreas.FindNearbyCreatures, BigWigsAreas.CreatureTargets = areas, creatureTargets
end)

wow.test("Alchemist's Fire: Skull and Cross never, the mark follows the fire and goes back", function()
	local m = BigWigs:GetModule("Blackwing Alchemist")
	eachMode(function(what)
		m:OnDisengage()
		m:MarkFire("P1"); flush(); wow.eq(markOf("P1"), 1, what)
		for i = 2, 6 do m:MarkFire("P" .. i); flush(); wow.eq(markOf("P" .. i), i, what) end
		m:MarkFire("P7"); flush(); wow.eq(markOf("P7"), 0, what)
		wow.eq(wow_marks[7], mobGuid(7), what); wow.eq(wow_marks[8], mobGuid(8), what)
		for i = 2, 6 do m:UnmarkFire("P" .. i); flush() end
		wow.eq(markOf("W3"), 3, what)
		wow.advance(7.5) -- the fire of P1 (8 s) ends and jumps
		m:MarkFire("P8"); flush()
		wow.eq(markOf("P1"), 0, what); wow.eq(markOf("P8"), 1, what); wow.eq(markOf("W1"), 0, what)
		m:UnmarkFire("P8"); flush()
		wow.eq(markOf("P8"), 0, what); wow.eq(markOf("W1"), 1, what)
	end)
end)

wow.done()
