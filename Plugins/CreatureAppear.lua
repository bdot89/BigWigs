assert(BigWigs, "BigWigs not found!")

-- Creatures that appear: tells a boss module when a creature of some names comes in sight
-- (eggs, adds, a boss back from hiding). No event tells it for sure (a creature the client
-- has just met sends none), so the creatures around are looked at a few times a second, and
-- only while a module asks for it.
--
-- Module API (see Core.lua):
--   self:OnCreatureAppear(id, names, handler [, seconds])
--       names: an English name, or a list of them (the module's own names, translated or not)
--       handler(module, guid, name): a function or the name of a method; name is the one asked
--       for. Each living creature in sight is told once: those already there at the call (at
--       once, from within the call), then each one that comes. One that goes out of sight and
--       comes back is told again: the module decides what that means.
--       seconds: stops by itself after that long. The same id again starts over.
--   self:CancelCreatureAppear(id)
--   self:IsWatchingCreatures(id)
-- Every watch of a module stops when its fight ends (Disengage) or it is turned off.
--
-- How they are looked for, the first that works:
-- 1. DucielPerf after 1.2 (scanVersion 2): DP_ScanCreatures filtered by the creatures' numbers
--    (Plugins/CreatureIds.lua) and names, every 0.1 s: a few microseconds a scan.
-- 2. An older DucielPerf: the shared list of every creature around (BigWigsAreas
--    FindNearbyCreatures), every 0.2 s, as the modules did before.
-- 3. No DLL: the targets of the player and of the raid (or party) and the mouseover, every
--    0.2 s. A creature is told by its GUID when the client gives one (ClassicAPI, SuperWoW),
--    else by its name alone, guid nil.

BigWigsCreatureAppear = {}
local W = BigWigsCreatureAppear

local FAST, SLOW = 0.1, 0.2  -- between two looks: with the filtered scan, without
local RANGE = 100

local watches = {}  -- in the order they came: { owner, id, names, filter, handler, ends, seen, ... }
local scanOut = {}  -- filled by DP_ScanCreatures, entries reused scan after scan
local frame = CreateFrame("Frame")
frame:Hide()

local function hasNumbers()
	return BigWigsAreas and BigWigsAreas.ScanHasNumbers and BigWigsAreas.ScanHasNumbers()
end

local function hasCreatureList()
	return BigWigsAreas and (type(DP_ScanCreatures) == "function" or type(DP_GetNearbyCreatures) == "function")
end

-- the DLL's filter: every number and every name the client may show, -> the name asked for
local function filterOf(names)
	local filter = {}
	for _, name in ipairs(names) do
		for _, shown in ipairs(BigWigs:MobNames(name)) do filter[shown] = name end
		for _, entry in ipairs(BigWigs:GetCreatureIds(name) or {}) do filter[entry] = name end
	end
	return filter
end

-- the unit tokens looked at without the DLL (built once, the raid's or the party's per call)
local raidTokens, partyTokens = {}, {}
for i = 1, 40 do raidTokens[i] = "raid" .. i .. "target" end
for i = 1, 4 do partyTokens[i] = "party" .. i .. "target" end

local function guidOf(token)
	if type(UnitGUID) == "function" then
		local ok, guid = pcall(UnitGUID, token)
		if ok and type(guid) == "string" and guid ~= "" then return guid end
	end
	local ok, exists, guid = pcall(UnitExists, token) -- SuperWoW: the GUID comes second
	if ok and exists and type(guid) == "string" and string.sub(guid, 1, 2) == "0x" then return guid end
	return nil
end

local function tell(w, key, guid, name)
	if w.seen[key] == nil then
		w.seen[key] = w.look
		local handler = w.handler
		if type(handler) == "string" then handler = w.owner[handler] end
		if handler then handler(w.owner, guid, name) end
	else
		w.seen[key] = w.look
	end
end

local function lookToken(w, token)
	if w.cancelled then return end
	local shown = UnitName(token)
	if not shown or UnitIsDeadOrGhost(token) then return end
	for _, name in ipairs(w.names) do
		if BigWigs:IsMob(shown, name) then
			local guid = guidOf(token)
			tell(w, guid or ("name:" .. name), guid, name)
			return
		end
	end
end

-- one look: tells the new ones, forgets the ones gone
local function look(w)
	w.look = w.look + 1
	if hasNumbers() then
		w.fast = true
		local ok, n = pcall(DP_ScanCreatures, scanOut, RANGE, w.filter)
		if not ok or type(n) ~= "number" then return end -- (nothing forgotten)
		for i = 1, n do
			local c = scanOut[i]
			if w.cancelled then return end
			if c and c.guid and not c.dead then
				tell(w, c.guid, c.guid, w.filter[c.entry] or w.filter[c.name] or w.names[1])
			end
		end
	elseif hasCreatureList() then
		w.fast = false
		for _, name in ipairs(w.names) do
			for _, guid in ipairs(BigWigsAreas:FindNearbyCreatures(name, RANGE, nil, FAST)) do
				if w.cancelled then return end
				tell(w, guid, guid, name)
			end
		end
	else
		w.fast = false
		lookToken(w, "target")
		lookToken(w, "mouseover")
		local raid = GetNumRaidMembers()
		if raid > 0 then
			for i = 1, raid do lookToken(w, raidTokens[i]) end
		else
			for i = 1, GetNumPartyMembers() do lookToken(w, partyTokens[i]) end
		end
	end
	if w.cancelled then return end
	for key, at in pairs(w.seen) do
		if at ~= w.look then w.seen[key] = nil end
	end
end

local function find(owner, id)
	for i = 1, table.getn(watches) do
		local w = watches[i]
		if w.owner == owner and w.id == id and not w.cancelled then return i, w end
	end
end

local function remove(i)
	watches[i].cancelled = true
	table.remove(watches, i)
	if not watches[1] then frame:Hide() end
end

local elapsed = 0
frame:SetScript("OnUpdate", function()
	elapsed = elapsed + arg1
	if elapsed < FAST then return end
	local step = elapsed
	elapsed = 0
	local now = GetTime()
	local i = 1
	while watches[i] do
		local w = watches[i]
		if w.ends and now >= w.ends then
			remove(i)
		else
			w.waited = w.waited + step
			if w.waited >= (w.fast and FAST or SLOW) - 0.01 then
				w.waited = 0
				look(w)
			end
			if watches[i] == w then i = i + 1 end
		end
	end
end)

function W:Watch(owner, id, names, handler, seconds)
	if type(names) == "string" then names = { names } end
	local old = find(owner, id)
	if old then remove(old) end
	local w = {
		owner = owner, id = id, names = names, filter = filterOf(names), handler = handler,
		ends = seconds and GetTime() + seconds, seen = {}, look = 0, waited = 0,
	}
	table.insert(watches, w)
	frame:Show()
	look(w) -- the ones already there
end

function W:Cancel(owner, id)
	local i = find(owner, id)
	if i then remove(i) end
end

function W:IsWatching(owner, id)
	return find(owner, id) and true or false
end

function W:StopOwner(owner)
	for i = table.getn(watches), 1, -1 do
		if watches[i].owner == owner then remove(i) end
	end
end

-- (for the tests and /dump)
function W:Count()
	return table.getn(watches)
end
