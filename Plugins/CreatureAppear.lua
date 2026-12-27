assert(BigWigs, "BigWigs not found!")

-- Creatures that appear: tells a boss module when a creature of some names comes in sight
-- (eggs, adds, a boss back from hiding). No event tells it for sure (a creature the client
-- has just met sends none), so the creatures around are looked at a few times a second, and
-- only while a module asks for it.
--
-- Module API (see Core.lua):
--   self:OnCreatureAppear(id, names, handler [, seconds [, gone]])
--       names: an English name, or a list of them (the module's own names, translated or not)
--       handler(module, guid, name, unit): a function or the name of a method; name is the one
--       asked for, unit what to read or mark the creature with now (its GUID, or whoever's
--       target it is). Each living creature in sight is told once: those already there at the call (at
--       once, from within the call), then each one that comes. One that goes out of sight and
--       comes back is told again: the module decides what that means.
--       seconds: stops by itself after that long. The same id again starts over.
--       gone(module, guid, name): one told before is dead or out of sight
--   self:CancelCreatureAppear(id)
--   self:IsWatchingCreatures(id)
-- Every watch of a module stops when its fight ends (Disengage) or it is turned off.
--
-- How they are looked for, the first that works:
-- 1. DucielPerf after 1.2 (scanVersion 2): DP_ScanCreatures filtered by the creatures' numbers
--    (Plugins/CreatureIds.lua) and names, every 0.1 s: a few microseconds a scan.
-- 2. An older DucielPerf: the shared list of every creature around (BigWigsAreas
--    FindNearbyCreatures), every 0.2 s, as the modules did before.
-- 3. No DLL: the targets of the player and of the raid (or party), the mouseover and the
--    nameplates, every 0.2 s. A creature is told by its GUID when the client gives one
--    (ClassicAPI, SuperWoW), else by its name alone, guid nil.

BigWigsCreatureAppear = {}
local W = BigWigsCreatureAppear

local FAST, SLOW = 0.1, 0.2  -- between two looks: with the filtered scan, without
local RANGE = 100

local watches = {}  -- in the order they came: { owner, id, names, filter, handler, gone, ends, seen, ... }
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
local raidTokens, partyTokens = { "target", "mouseover" }, { "target", "mouseover" }
for i = 1, 40 do raidTokens[i + 2] = "raid" .. i .. "target" end
for i = 1, 4 do partyTokens[i + 2] = "party" .. i .. "target" end

-- the units a creature is looked for at: list, number of them
function W.Tokens()
	local raid = GetNumRaidMembers()
	if raid > 0 then return raidTokens, raid + 2 end
	return partyTokens, GetNumPartyMembers() + 2
end

-- the same way whatever wrote it: "0x" and 16 capital digits
local function normalGuid(guid)
	if type(guid) ~= "string" or string.lower(string.sub(guid, 1, 2)) ~= "0x" then return nil end
	local digits = string.upper(string.sub(guid, 3))
	return "0x" .. string.rep("0", 16 - string.len(digits)) .. digits
end
W.NormalGuid = normalGuid

local function guidOf(token)
	if type(UnitGUID) == "function" then
		local ok, guid = pcall(UnitGUID, token)
		guid = ok and normalGuid(guid)
		if guid then return guid end
	end
	local ok, exists, guid = pcall(UnitExists, token) -- SuperWoW: the GUID comes second
	return ok and exists and normalGuid(guid) or nil
end
W.GuidOf = guidOf

local function call(w, handler, guid, name, unit)
	if type(handler) == "string" then handler = w.owner[handler] end
	if handler then handler(w.owner, guid, name, unit) end
end

local function tell(w, key, guid, name, unit)
	w.nameOf[key] = name
	if w.seen[key] == nil then
		w.seen[key] = w.look
		call(w, w.handler, guid, name, unit)
	else
		w.seen[key] = w.look
	end
end

local function lookToken(w, token)
	if w.cancelled then return end
	local ok, shown = pcall(UnitName, token)
	if not ok or not shown or UnitIsDeadOrGhost(token) then return end
	for _, name in ipairs(w.names) do
		if BigWigs:IsMob(shown, name) then
			local guid = guidOf(token)
			tell(w, guid or ("name:" .. name), guid, name, token)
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
				tell(w, c.guid, c.guid, w.filter[c.entry] or w.filter[c.name] or w.names[1], c.guid)
			end
		end
	elseif hasCreatureList() then
		w.fast = false
		for _, name in ipairs(w.names) do
			for _, guid in ipairs(BigWigsAreas:FindNearbyCreatures(name, RANGE, nil, FAST)) do
				if w.cancelled then return end
				tell(w, guid, guid, name, guid)
			end
		end
	else
		w.fast = false
		local tokens, count = W.Tokens()
		for i = 1, count do lookToken(w, tokens[i]) end
		if BigWigs.GetNameplateGuids then
			local plates, n = BigWigs:GetNameplateGuids()
			for i = 1, n or 0 do lookToken(w, plates[i]) end
		end
	end
	if w.cancelled then return end
	for key, at in pairs(w.seen) do
		if at ~= w.look and not w.cancelled then
			w.seen[key] = nil
			call(w, w.gone, string.sub(key, 1, 5) ~= "name:" and key or nil, w.nameOf[key])
		end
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

function W:Watch(owner, id, names, handler, seconds, gone)
	if type(names) == "string" then names = { names } end
	local old = find(owner, id)
	if old then remove(old) end
	local w = {
		owner = owner, id = id, names = names, filter = filterOf(names), handler = handler, gone = gone,
		ends = seconds and GetTime() + seconds, seen = {}, nameOf = {}, look = 0, waited = 0,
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

-- those of a module (for Reload.lua)
function W:Of(owner)
	local out = {}
	for _, w in ipairs(watches) do
		if w.owner == owner then table.insert(out, w) end
	end
	return out
end

-- (for the tests and /dump)
function W:Count()
	return table.getn(watches)
end
