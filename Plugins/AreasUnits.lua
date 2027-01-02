assert(BigWigs, "BigWigs not found!")

-- Areas plugin: what a unit token, a GUID or a name stands for, and the creatures around.
-- See Areas.lua.

local shared = BigWigsAreas.shared

-- Turn a unit token, GUID or name (player or mob) into something DP_AttachModel accepts.
-- GUIDs are preferred (SuperWoW): they stay valid when the raid roster changes.
local function unitExists(token)
	local ok, exists, guid = pcall(UnitExists, token)
	if ok and exists then return true, guid end
	return nil
end

-- guid (SuperWoW) of `token` if it is named `who`
-- unit tokens, made once: building "raid12target" on every lookup made garbage
-- several times a second while an area waited for its unit
local TARGET_TOKENS = { "target", "mouseover", "targettarget", "pettarget" }
local RAID_UNITS, RAID_TARGETS, PARTY_UNITS, PARTY_TARGETS = {}, {}, {}, {}
for i = 1, 40 do
	RAID_UNITS[i] = "raid" .. i
	RAID_TARGETS[i] = "raid" .. i .. "target"
end
for i = 1, 4 do
	PARTY_UNITS[i] = "party" .. i
	PARTY_TARGETS[i] = "party" .. i .. "target"
end

-- a hunter's Feign Death shows them dead to the other clients: not a death
local FEIGN_DEATH_ICON = "Interface\\Icons\\Ability_Rogue_FeignDeath"
local function feigning(unit)
	local ok, _, class = pcall(UnitClass, unit)
	if not ok or class ~= "HUNTER" then return false end
	for i = 1, 32 do
		local okBuff, icon = pcall(UnitBuff, unit, i)
		if not okBuff or not icon then return false end
		if icon == FEIGN_DEATH_ICON then return true end
	end
	return false
end

-- "dead" (dead or ghost), "gone" (despawned or out of sight), or nil (alive, or
-- the client can't tell: a GUID without SuperWoW)
local function unitState(unit)
	local ok, exists = pcall(UnitExists, unit)
	if not ok then return nil end
	if not exists then return "gone" end
	local okDead, dead = pcall(UnitIsDeadOrGhost, unit)
	if okDead and dead and not feigning(unit) then return "dead" end
	return nil
end

-- A mob on our side: enslaved by a warlock (ZG's Mad Servants, whose Flamestrike is
-- drawn) or mind-controlled. Its spells hit our enemies, so they are not drawn.
-- Creatures only (GUID 0xF13...): areas cast by players (the tank's Brood Power:
-- Bronze spin) still are. Friendly reaction, not "can't attack": hostile triggers
-- nobody can target (Shadowflame Jets) still count. Unknown (out of sight): false.
local function friendlyMob(guid)
	if type(guid) ~= "string" or string.sub(guid, 1, 5) ~= "0xF13" then return false end
	local okE, exists = pcall(UnitExists, guid)
	if not (okE and exists) then return false end
	local ok, friend = pcall(UnitIsFriend, "player", guid)
	return ok and friend and true or false
end

-- (a dead mob is skipped: another one of that name may be alive)
local function guidIfNamed(token, who)
	if not BigWigs:IsMob(UnitName(token), who) then return nil end
	local exists, guid = unitExists(token)
	if not exists or not guid or unitState(token) == "dead" then return nil end
	return guid
end

-- Turn a unit token, GUID or name (player or mob) into something DP_AttachModel accepts.
-- GUIDs are preferred (SuperWoW): they stay valid when the group changes.
-- Works in a raid or a 5-player party.
-- Returns nil, "dead" for a dead unit (nothing is drawn on it) and nil, "gone"
-- for a GUID out of sight (the draw waits for it).
local function groupUnit(unit)
	if unitState(unit) == "dead" then return nil, "dead" end
	local _, g = unitExists(unit)
	return g or unit
end

local function resolveTarget(who)
	if type(who) ~= "string" or who == "" then return nil end
	if string.sub(who, 1, 2) == "0x" then
		local state = unitState(who)
		if state then return nil, state end
		return who
	end

	-- a unit token ("player", "raid5", "target"...)
	local exists, guid = unitExists(who)
	if exists and UnitName(who) ~= who then
		if unitState(who) == "dead" then return nil, "dead" end
		return guid or who
	end

	-- a player name: find the group unit
	if UnitName("player") == who then
		return groupUnit("player")
	end
	for i = 1, GetNumRaidMembers() do
		local unit = RAID_UNITS[i]
		if UnitName(unit) == who then
			return groupUnit(unit)
		end
	end
	for i = 1, GetNumPartyMembers() do
		local unit = PARTY_UNITS[i]
		if UnitName(unit) == who then
			return groupUnit(unit)
		end
	end

	-- a mob name: someone in the group is targeting it. Only a GUID can follow a
	-- mob (a token like "party1target" changes with that player's target).
	for i = 1, table.getn(TARGET_TOKENS) do
		local g = guidIfNamed(TARGET_TOKENS[i], who)
		if g then return g end
	end
	for i = 1, GetNumPartyMembers() do
		local g = guidIfNamed(PARTY_TARGETS[i], who)
		if g then return g end
	end
	for i = 1, GetNumRaidMembers() do
		local g = guidIfNamed(RAID_TARGETS[i], who)
		if g then return g end
	end
	-- nobody targets it: DucielPerf lists the mobs around us
	return BigWigsAreas:FindNearbyCreature(who)
end

-- for the other plugins (WorldIcons): "dead", "gone" or nil; and the unit a token, GUID
-- or name stands for, or nil, "dead" | "gone"
BigWigsAreas.UnitState = unitState
BigWigsAreas.ResolveTarget = resolveTarget

-- GUIDs of living mobs named `name` within `range` yards (DucielPerf), in the
-- DLL's order, or an empty table (needs SuperWoW's GUIDs for UnitName).
-- `prefix`: match names starting with `name` (Corrupted Totems).
-- Every lookup used to fetch the DLL's list of all the
-- creatures around (a new table) and call UnitName on each: per name, several times
-- a second (10 cleaving mob names in BWL, pull watches, tracked mobs, and the boss
-- modules on pull). Now one snapshot, name -> guids, serves every lookup made within
-- SNAPSHOT_AGE s (the scanner's own once-a-second jobs accept SNAPSHOT_SLOW).
local SNAPSHOT_AGE = 0.1
local SNAPSHOT_SLOW = 0.9
local snapshotAt = nil
local snapshotNames = {} -- name -> { guid, ... } (tables reused)
local scanOutCreatures = {} -- filled by DP_ScanCreatures, entries reused

-- Does DP_ScanCreatures give each creature's number, target and facing, and filter by
-- number (DucielPerf after 1.2: scanVersion 2)? Looked at once per set of functions (the
-- statistics are a new table each call).
local checkedScan, checkedScanStats, scanNumbers = nil, nil, false
local function scanHasNumbers()
	if type(DP_ScanCreatures) ~= "function" or type(DP_GetModelStats) ~= "function" then return false end
	if checkedScan ~= DP_ScanCreatures or checkedScanStats ~= DP_GetModelStats then
		local ok, stats = pcall(DP_GetModelStats)
		if not ok or type(stats) ~= "table" then return false end -- (asked again next time)
		checkedScan, checkedScanStats = DP_ScanCreatures, DP_GetModelStats
		scanNumbers = (tonumber(stats.scanVersion) or 0) >= 2
	end
	return scanNumbers
end
BigWigsAreas.ScanHasNumbers = scanHasNumbers -- (Plugins/CreatureAppear.lua)

local function addToSnapshot(unitName, g)
	local list = snapshotNames[unitName]
	if not list then
		list = {}
		snapshotNames[unitName] = list
	end
	table.insert(list, g)
end

-- the creature lookups' DLL functions: DP_ScanCreatures (0.9.64), else DP_GetNearbyCreatures
local function hasCreatureList()
	return type(DP_ScanCreatures) == "function" or type(DP_GetNearbyCreatures) == "function"
end

local function creatureSnapshot(maxAge)
	local now = GetTime()
	if snapshotAt and now - snapshotAt < (maxAge or SNAPSHOT_AGE) then return snapshotNames end
	snapshotAt = now
	for _, list in pairs(snapshotNames) do
		for i = table.getn(list), 1, -1 do list[i] = nil end
		table.setn(list, 0)
	end
	-- DP_ScanCreatures (DucielPerf 0.9.64): guid and name of every creature in one
	-- call, into entries reused scan after scan: no new list, no UnitName per GUID.
	-- Unfiltered: the snapshot answers any name a boss module asks for.
	-- With the creatures' numbers, those of Plugins/CreatureIds.lua are also listed under
	-- the names the modules ask for (the English one, and its translation), whatever the
	-- client calls them: its language, or "Unknown" for one it has just met.
	if type(DP_ScanCreatures) == "function" then
		local numbers = scanHasNumbers()
		local ok, n = pcall(DP_ScanCreatures, scanOutCreatures, 100)
		if ok and type(n) == "number" then
			for i = 1, n do
				local c = scanOutCreatures[i]
				if c and c.guid then
					local shown = c.name
					if shown and shown ~= "" then addToSnapshot(shown, c.guid) end
					local name = numbers and c.entry and BigWigs.creatureNames[c.entry]
					if name then
						if name ~= shown then addToSnapshot(name, c.guid) end
						local translated = BigWigs.creatureLocalNames[c.entry]
						if translated and translated ~= shown then addToSnapshot(translated, c.guid) end
					end
				end
			end
			return snapshotNames
		end
	end
	if type(DP_GetNearbyCreatures) ~= "function" then return snapshotNames end
	local ok, result = pcall(DP_GetNearbyCreatures, 100)
	if ok and type(result) == "table" then
		for i = 1, table.getn(result) do
			local g = result[i]
			local okName, unitName = pcall(UnitName, g)
			if okName and unitName then addToSnapshot(unitName, g) end
		end
	end
	return snapshotNames
end

-- every creature within 100 yards, name -> list of GUIDs, dead ones included (shared
-- table, read it at once), at most `maxAge` s old. Needs DucielPerf, not SuperWoW.
-- One creature may be under several names (see above).
BigWigsAreas.NearbyCreatures = creatureSnapshot

-- Is this GUID one of these creatures (English name -> true)? By name, else by number.
local function isOneOf(guid, names)
	local ok, name = pcall(UnitName, guid)
	if ok and name then
		if names[name] then return true end
		for wanted in pairs(names) do
			if BigWigs:IsMob(name, wanted) then return true end
		end
	end
	if not scanHasNumbers() then return false end
	local around = creatureSnapshot()
	for wanted in pairs(names) do
		local list = around[wanted]
		for i = 1, list and table.getn(list) or 0 do
			if list[i] == guid then return true end
		end
	end
	return false
end

local function forgetSnapshot()
	snapshotAt = nil
	for name in pairs(snapshotNames) do snapshotNames[name] = nil end
end

-- `seen` (optional): GUIDs not to add again
local function addLiving(found, list, seen)
	if not list then return end
	for i = 1, table.getn(list) do
		local g = list[i]
		if not (seen and seen[g]) then
			local okDead, dead = pcall(UnitIsDead, g)
			if not (okDead and dead) then
				table.insert(found, g)
				if seen then seen[g] = true end
			end
		end
	end
end

-- `maxAge` (optional): how old the shared creature list may be (default 0.1 s)
function BigWigsAreas:FindNearbyCreatures(name, range, prefix, maxAge)
	local found = {}
	range = range or 100
	local list
	if range == 100 and hasCreatureList() then
		local names = creatureSnapshot(maxAge)
		if prefix then
			local len = string.len(name)
			for unitName, guids in pairs(names) do
				if string.sub(unitName, 1, len) == name then addLiving(found, guids) end
			end
		else
			-- under several names (see above), each creature once
			local seen
			for _, shown in ipairs(BigWigs:MobNames(name)) do
				local list = names[shown]
				if list and list[1] then
					if found[1] and not seen then
						seen = {}
						for i = 1, table.getn(found) do seen[found[i]] = true end
					end
					addLiving(found, list, seen)
				end
			end
		end
		return found
	end
	if type(DP_GetNearbyCreatures) ~= "function" then return found end
	local ok, result = pcall(DP_GetNearbyCreatures, range)
	if not ok or type(result) ~= "table" then return found end
	for _, g in ipairs(result) do
		local okName, unitName = pcall(UnitName, g)
		if okName and unitName then
			local match
			if prefix then
				match = string.sub(unitName, 1, string.len(name)) == name
			else
				match = BigWigs:IsMob(unitName, name)
			end
			if match then
				local okDead, dead = pcall(UnitIsDead, g)
				if not (okDead and dead) then table.insert(found, g) end
			end
		end
	end
	return found
end

-- The first of them, or nil. Areas waiting for a mob nobody targets ask for it
-- 4 times a second, and each search gets the list of every mob around from the
-- DLL: the answer is kept for a second per name.
local NEARBY_CACHE = 1
local nearbyAt, nearbyGuid = {}, {}
function BigWigsAreas:FindNearbyCreature(name)
	local now = GetTime()
	local at = nearbyAt[name]
	if at and now - at < NEARBY_CACHE then
		local g = nearbyGuid[name]
		if not g then return nil end
		local ok, dead = pcall(UnitIsDead, g)
		local okExists, exists = pcall(UnitExists, g)
		if okExists and exists and not (ok and dead) then return g end
	end
	local g = self:FindNearbyCreatures(name, 100)[1]
	nearbyAt[name] = now
	nearbyGuid[name] = g or false
	return g
end

-- for the next files of the plugin
shared.unitState = unitState
shared.resolveTarget = resolveTarget
shared.SNAPSHOT_SLOW = SNAPSHOT_SLOW
shared.scanHasNumbers = scanHasNumbers
shared.friendlyMob = friendlyMob
shared.TARGET_TOKENS = TARGET_TOKENS
shared.RAID_TARGETS = RAID_TARGETS
shared.PARTY_TARGETS = PARTY_TARGETS
shared.hasCreatureList = hasCreatureList
shared.isOneOf = isOneOf
shared.forgetSnapshot = forgetSnapshot
