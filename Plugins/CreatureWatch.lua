assert(BigWigs, "BigWigs not found!")

-- Follows creatures: tells a boss module when one of them changes target, when its health percent
-- moves, when it dies and when it goes out of sight. With ClassicAPI the client says so itself
-- (events by GUID): nothing is looked at between two changes, and the module knows at once.
--
-- Module API (see Core.lua):
--   self:WatchCreature(id, names, spec)
--       names: an English name, or a list of them (the module's own names, translated or not)
--       spec: { target = handler, health = handler, died = handler, gone = handler,
--               many = true, every = seconds }
--       A handler is a function or the name of a method, called with (module, creature):
--         target: its target changed (at the start: only if it has one)
--         health: its whole percent changed (at the start: always), 0 when it dies
--         died:   once, unless it comes back to life in between
--         gone:   out of sight. Back in sight, target and health are told again.
--       creature = { guid, name, unit, target, targetName, targetUnit, hp, maxHp, percent, dead }
--         guid: nil when the client gives none; name: the one asked for; unit: reads it now
--         (UnitName, UnitDebuff...); target: GUID of its target, targetUnit: reads that one;
--         percent: not rounded
--       many: several creatures may have the same name (else the search ends with the first one).
--             Without any GUID each unit someone targets counts for one: the same twice at times
--       every: without the events, seconds between two looks (0.5)
--     The same id again starts over.
--   self:WatchedCreature(id [, name]): the first of them alive and in sight, read now, or nil
--   self:CancelWatchCreature(id)
--   self:IsWatchingCreature(id)
-- Every watch of a module stops when its fight ends (Disengage) or it is turned off. The events
-- are lost at a /reload like everything else: the module watches again when it engages.
--
-- They are found by Plugins/CreatureAppear.lua, then:
-- 1. ClassicAPI (RegisterGUIDEvent): UNIT_TARGET, UNIT_HEALTH and UNIT_VISIBILITY_CHANGED. Such a
--    registration replaces the frame's whole list of GUIDs, so this one frame registers those of
--    every watch together, and modules watching the same creature don't undo each other.
-- 2. Without it, a look every `every` seconds: at the creature by its GUID (SuperWoW), else at
--    whoever of the player, the raid or the party targets it.
-- A death is told by nampower's UNIT_DIED, else by its health or the combat log.

BigWigsCreatureWatch = {}
local W = BigWigsCreatureWatch
local Appear = BigWigsCreatureAppear

local watches = {} -- in the order they came: { owner, id, names, spec, list, waited }
local EVENTS = { "UNIT_TARGET", "UNIT_HEALTH", "UNIT_VISIBILITY_CHANGED" }
local frame = CreateFrame("Frame")
frame:Hide()

local function hasEvents()
	return type(frame.RegisterGUIDEvent) == "function" and type(UnitGUID) == "function"
end

-- the client knows this unit now: a creature in sight (out of sight UnitName says "Unknown"), and
-- a GUID only when it takes one as a unit
local function readable(unit)
	local ok, exists = pcall(UnitExists, unit)
	return ok and exists and true or false
end

local function call(w, c, what)
	local handler = w.spec[what]
	if not handler or w.cancelled then return end
	if type(handler) == "string" then handler = w.owner[handler] end
	if handler then handler(w.owner, c) end
end

----------------------------------------------------------------- the events

-- registers the GUIDs of every watch, for each event those that need it
local function subscribe()
	if not hasEvents() then return end
	for _, event in ipairs(EVENTS) do
		local guids, known = {}, {}
		for _, w in ipairs(watches) do
			local spec = w.spec
			local wanted = event == "UNIT_VISIBILITY_CHANGED"
				or event == "UNIT_TARGET" and spec.target
				or event == "UNIT_HEALTH" and (spec.health or spec.died)
			if wanted then
				for _, c in ipairs(w.list) do
					if c.byEvent and not known[c.guid] then
						known[c.guid] = true
						table.insert(guids, c.guid)
					end
				end
			end
		end
		if guids[1] then
			pcall(frame.RegisterGUIDEvent, frame, event, unpack(guids))
		else
			frame:UnregisterGUIDEvent(event)
		end
	end
end

----------------------------------------------------------------- reading a creature

local function setDead(w, c)
	if c.dead then return end
	c.dead = true
	c.hp = 0
	if c.percent ~= 0 then
		c.percent = 0
		call(w, c, "health")
	end
	call(w, c, "died")
end

local function readHealth(w, c)
	local hp, max = UnitHealth(c.unit), UnitHealthMax(c.unit)
	if not max or max <= 0 then return end
	if hp <= 0 or UnitIsDead(c.unit) then
		c.maxHp = max
		setDead(w, c)
		return
	end
	local before, percent = c.percent, hp / max * 100
	c.dead = nil
	c.hp, c.maxHp, c.percent = hp, max, percent
	if not before or math.floor(before) ~= math.floor(percent) or math.ceil(before) ~= math.ceil(percent) then
		call(w, c, "health")
	end
end

local function readTarget(w, c)
	local unit = c.unit .. "target"
	local name = readable(unit) and UnitName(unit) or nil
	local guid = name and Appear.GuidOf(unit) or nil
	c.targetUnit = name and unit or nil
	if guid ~= c.target or name ~= c.targetName then
		c.target, c.targetName = guid, name
		call(w, c, "target")
	end
end

local function read(w, c)
	if w.spec.health or w.spec.died then readHealth(w, c) end
	if w.spec.target and not w.cancelled and not c.dead then readTarget(w, c) end
end

local function setAway(w, c)
	if c.away then return end
	c.away = true
	c.percent, c.target, c.targetName, c.targetUnit = nil, nil, nil, nil
	if c.told then call(w, c, "gone") end -- (never read yet: the module doesn't know it)
	c.told = nil
end

-- without its GUID: a unit someone targets, rather one alive
local function unitOf(c)
	local tokens, n = Appear.Tokens()
	local dead
	for i = 1, n do
		local token = tokens[i]
		if BigWigs:IsMob(UnitName(token), c.name) and (not c.guid or (Appear.GuidOf(token) or c.guid) == c.guid) then
			if not UnitIsDead(token) then return token end
			dead = dead or token
		end
	end
	return dead
end

-- looks at it now
local function look(w, c)
	if c.guid and readable(c.guid) then
		c.unit = c.guid
	elseif c.byEvent or c.byGuid then
		c.unit = nil
	elseif c.token then
		c.unit = BigWigs:IsMob(UnitName(c.token), c.name) and c.token or nil
	else
		c.unit = unitOf(c)
	end
	if c.unit then
		c.away, c.told = nil, true
		read(w, c)
	else
		setAway(w, c)
	end
end

----------------------------------------------------------------- finding them

local function find(owner, id)
	for i = 1, table.getn(watches) do
		local w = watches[i]
		if w.owner == owner and w.id == id then return i, w end
	end
end

-- looks for the creatures while one of the names has none (many: all along)
local function search(w)
	if w.cancelled then return end
	local missing = {}
	for _, name in ipairs(w.names) do
		local found
		for _, c in ipairs(w.list) do
			if c.name == name and (c.dead or not c.away or not c.guid) then found = true end
		end
		if w.spec.many or not found then table.insert(missing, name) end
	end
	local key = table.concat(missing, ";")
	if w.searched == key then return end
	w.searched = key
	if missing[1] then
		Appear:Watch(w, "find", missing, w.found)
	else
		Appear:Cancel(w, "find")
	end
end

local function pollAll()
	for _, w in ipairs(watches) do
		for _, c in ipairs(w.list) do
			if not c.byEvent then
				frame:Show()
				return
			end
		end
	end
	frame:Hide()
end

-- several of one name and no GUID to tell them apart: whatever each unit is on
local function sweep(w)
	local tokens, n = Appear.Tokens()
	for i = 1, n do
		local token = tokens[i]
		local shown = UnitName(token)
		if shown then
			for _, name in ipairs(w.names) do
				local known = w.byToken[token .. name]
				if not known and not w.cancelled and BigWigs:IsMob(shown, name) and not UnitIsDead(token) then
					known = { name = name, token = token }
					w.byToken[token .. name] = known
					table.insert(w.list, known)
					look(w, known)
				end
			end
		end
	end
end

local function found(w, guid, name)
	if w.cancelled then return end
	guid = Appear.NormalGuid(guid)
	if not guid and w.spec.many then
		w.byToken = w.byToken or {}
		sweep(w)
		pollAll()
		return
	end
	local c
	for _, known in ipairs(w.list) do
		if known.guid == guid and known.name == name then c = known end
	end
	if not c then
		c = { guid = guid, name = name }
		if guid and readable(guid) then
			c.byGuid = true
			c.byEvent = hasEvents() or nil
		end
		table.insert(w.list, c)
		if c.byEvent then subscribe() end -- (before it is read: no change is missed)
		pollAll()
	end
	look(w, c)
	search(w)
end

frame:SetScript("OnUpdate", function()
	for i = table.getn(watches), 1, -1 do
		local w = watches[i]
		if w then
			w.waited = w.waited + arg1
			if w.waited >= (w.spec.every or 0.5) - 0.01 then
				w.waited = 0
				for _, c in ipairs(w.list) do
					if w.cancelled then break end
					if not c.byEvent then look(w, c) end
				end
				if w.byToken and not w.cancelled then sweep(w) end
				search(w)
			end
		end
	end
end)

-- f(watch, creature) for each living creature of this GUID (nil: of every GUID)
local function each(guid, f)
	for i = table.getn(watches), 1, -1 do
		local w = watches[i]
		if w then
			for _, c in ipairs(w.list) do
				if w.cancelled then break end
				if not guid or c.guid == guid then f(w, c) end
			end
			search(w)
		end
	end
end

local function onHealth(w, c)
	if c.byEvent and c.unit and (w.spec.health or w.spec.died) then readHealth(w, c) end
end
local function onTarget(w, c)
	if c.byEvent and c.unit and w.spec.target and not c.dead then readTarget(w, c) end
end
local function onGone(w, c)
	if c.byEvent then
		c.unit = nil
		setAway(w, c)
	end
end

frame:SetScript("OnEvent", function()
	local guid = Appear.NormalGuid(arg1)
	if event == "UNIT_HEALTH" then
		each(guid, onHealth)
	elseif event == "UNIT_TARGET" then
		each(guid, onTarget)
	elseif event == "UNIT_VISIBILITY_CHANGED" then
		each(guid, arg2 and look or onGone)
	elseif event == "UNIT_DIED" then
		if guid then each(guid, setDead) end
	elseif event == "PLAYER_ENTERING_WORLD" then
		each(nil, look) -- (a loading screen sends no visibility event)
	elseif event == "CHAT_MSG_COMBAT_HOSTILE_DEATH" then
		-- written after the events: only for a creature they don't tell
		local line = arg1
		each(nil, function(w, c)
			if c.dead or c.byEvent or not BigWigs:IsMobDeath(line, c.name) then return end
			if c.guid then look(w, c) elseif not w.spec.many then setDead(w, c) end
		end)
	end
end)

----------------------------------------------------------------- the API

local function listen(on)
	for _, event in ipairs({ "UNIT_DIED", "CHAT_MSG_COMBAT_HOSTILE_DEATH", "PLAYER_ENTERING_WORLD" }) do
		-- (UNIT_DIED: unknown to the client without nampower)
		pcall(on and frame.RegisterEvent or frame.UnregisterEvent, frame, event)
	end
end

local function remove(i)
	local w = watches[i]
	w.cancelled = true
	table.remove(watches, i)
	Appear:StopOwner(w)
	subscribe()
	pollAll()
	if not watches[1] then listen(false) end
end

function W:Watch(owner, id, names, spec)
	if type(names) == "string" then names = { names } end
	local old = find(owner, id)
	if old then remove(old) end
	local w = { owner = owner, id = id, names = names, spec = spec, list = {}, waited = 0, found = found }
	table.insert(watches, w)
	listen(true)
	search(w) -- (the ones already there: told from within this call)
end

function W:Cancel(owner, id)
	local i = find(owner, id)
	if i then remove(i) end
end

function W:IsWatching(owner, id)
	return find(owner, id) and true or false
end

function W:Get(owner, id, name)
	local _, w = find(owner, id)
	if not w then return nil end
	for _, c in ipairs(w.list) do
		if not name or c.name == name then
			if not c.byEvent then look(w, c) end
			if not c.away and not c.dead then return c end
		end
	end
	return nil
end

function W:StopOwner(owner)
	for i = table.getn(watches), 1, -1 do
		if watches[i] and watches[i].owner == owner then remove(i) end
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

-- (for the tests and /dump) the watches, the creatures followed, those followed by events
function W:Count()
	local creatures, byEvent = 0, 0
	for _, w in ipairs(watches) do
		for _, c in ipairs(w.list) do
			creatures = creatures + 1
			if c.byEvent then byEvent = byEvent + 1 end
		end
	end
	return table.getn(watches), creatures, byEvent
end
