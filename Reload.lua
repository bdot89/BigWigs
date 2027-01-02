assert(BigWigs, "BigWigs not found!")

-- The bars of the fight after a /reload (issue #206).
--
-- At PLAYER_LOGOUT, and only then, what each engaged boss module is doing goes to
-- BigWigsReloadDB: its bars, its scheduled alerts, its phase and counters. When the interface is
-- back it is restored, if the same fight is still going on. A wrong bar is worse than none: in
-- doubt nothing is restored, and BigWigs is as it was before this file.
--
-- What a module has to say: the variables of its file that a fight changes (phase, counters, times,
-- lists...), which nothing here can see. tools/tests/test_reload_state.lua refuses a module that
-- changes one without naming it.
--   module:KeepOnReload(function(keep)
--     phase = keep("phase", phase)
--     adds = keep("adds", adds)
--   end)
-- The same function saves (keep returns the value it is given) and restores (keep returns the saved
-- one; a table is filled again in place, so what else holds it still does). Its fields (self.phase)
-- are saved without a word. A variable that is not to be saved: a line "-- not kept: name, reason".
--
-- A scheduled event is restored if its function is a method (self.Phase2, not function() ... end)
-- and its arguments are plain values, the module or one of its abilities.
--
-- What OnEngage sets up besides (watched creatures, windows, areas, its own frames) is set up again by
-- calling it, without its bars, alerts, syncs and scheduled events (module.restoring is true).
-- module:OnReloaded(), if there is one, is called last: for what a later phase shows by its own means.
--
-- After a disconnection the same record comes from another raider (Rejoin.lua). A third argument tells
-- what a value is there: keep("lastFear", lastFear, "time") a GetTime(), or a table of them
-- ("time:expires": its fields of that name only); "text": a text of the client's language, or a table
-- with some; "mine": the player's own (a debuff on them, what they were told), never given to another.
-- For the fields and the scheduled events: module.raidMarks = { sparksNextAt = "time", previousCharge = "mine" }.

local AceEvent = AceLibrary("AceEvent-2.0")
local L = AceLibrary("AceLocale-2.2"):new("BigWigs")

local VERSION = 1
local MAX_AWAY = 20 -- seconds between the logout and this file: more is a login, not a /reload
local MAX_WAIT = 5 -- seconds to see the fight going on, once in the world
local MAX_START = 12 -- seconds for the world, the raid's list and the modules to be there
local CATCH_UP = .5 -- seconds after the loading, and 3 images at least: what is heard until then is late
local LATE_ALERT = 2 -- an alert due longer ago than this is not told any more
local REF = "@bw" -- the key of a table that stands for something else than itself

BigWigsReload = { loadedAt = GetTime() }
local R = BigWigsReload
local pending -- module name -> its saved fight, while it waits to be restored
local record -- the saved record they come from
local catchUp -- while what is heard is late: { ends =, images =, each module: { module =, putBack = }... }

------------------------------
--       Plain values       --
------------------------------

local function globalOf(object)
	for _, name in ipairs({ "BigWigs", "BigWigsBars", "BigWigsFrostBlast", "BigWigsProximity", "BigWigsThreat", "BigWigsAreas", "BigWigsWorldIcons" }) do
		if getglobal(name) == object then return name end
	end
end

local function functionOf(module, f)
	local function named(t)
		for name, value in pairs(t) do
			if value == f and type(name) == "string" and module[name] == f then return name end
		end
	end
	local name = named(module) or named(BigWigs.modulePrototype) or named(AceEvent)
	if name then return { [REF] = "method", f = name } end
	for _, owner in ipairs({ "BigWigs", "BigWigsFrostBlast", "BigWigsProximity", "BigWigsThreat", "BigWigsAreas" }) do
		local object = getglobal(owner)
		for key, value in pairs(type(object) == "table" and object or {}) do
			if value == f and type(key) == "string" then return { [REF] = "function", o = owner, f = key } end
		end
	end
end

-- the value as it can be written in a file; second result: false when it can't
local function pack(module, v, depth)
	local kind = type(v)
	if kind == "nil" or kind == "string" or kind == "boolean" then return v, true end
	if kind == "number" then
		if v ~= v or v > 1e300 or v < -1e300 then return nil, false end
		return v, true
	end
	if kind == "function" then
		local f = functionOf(module, v)
		return f, f ~= nil
	end
	if kind ~= "table" or (depth or 0) > 8 then return nil, false end
	if v == module then return { [REF] = "module" }, true end
	if rawget(v, "base") and rawget(v, "module") and rawget(v, "key") then
		if v.module ~= module then return nil, false end
		return { [REF] = "ability", key = v.key, need = v.need, own = v.own, me = v.me, word = v.word, wordNeed = v.wordNeed }, true
	end
	for _, cast in pairs(module.mobCastSpells or {}) do
		if cast == v then return { [REF] = "cast", key = v.key }, true end
	end
	local global = globalOf(v)
	if global then return { [REF] = "global", o = global }, true end
	if v.GetObjectType then return nil, false end -- a frame
	local out = {}
	for key, value in pairs(v) do
		if type(key) ~= "string" and type(key) ~= "number" then return nil, false end
		local packed, ok = pack(module, value, (depth or 0) + 1)
		if not ok then return nil, false end
		out[key] = packed
	end
	return out, true
end

local function castOf(module, key)
	for _, cast in pairs(module.mobCastSpells or {}) do
		if cast.key == key then return cast end
	end
end

-- second result: false when what it stands for is not there any more
local function unpackValue(module, v)
	if type(v) ~= "table" then return v, true end
	local ref = v[REF]
	local found
	if not ref then
		found = {}
		for key, value in pairs(v) do
			local x, ok = unpackValue(module, value)
			if not ok then return nil, false end
			found[key] = x
		end
		return found, true
	elseif ref == "module" then
		found = module
	elseif ref == "ability" then
		found = v.own and module:AbilityFor(v.key, nil, v.need) or not v.own and module:Ability(v.key, nil, v.need)
		if v.me ~= nil then found = v.me and found.mine or found.others end
		if v.word then found = found:Say(v.word, v.wordNeed) end
	elseif ref == "cast" then
		found = castOf(module, v.key)
	elseif ref == "global" then
		found = getglobal(v.o)
	elseif ref == "method" then
		found = module[v.f]
	elseif ref == "function" then
		local object = getglobal(v.o)
		found = object and object[v.f]
	end
	return found, found ~= nil
end

-- (the size of the list too: Lua 5.0 remembers the one table.insert left)
local function fill(t, from)
	for key in pairs(t) do t[key] = nil end
	local n = 0
	for key, value in pairs(from) do t[key] = value end
	while t[n + 1] ~= nil do n = n + 1 end
	table.setn(t, n)
	return t
end

------------------------------
--     What a module is     --
------------------------------

function BigWigs.modulePrototype:KeepOnReload(f)
	self.keptOnReload = self.keptOnReload or {}
	table.insert(self.keptOnReload, f)
end

-- second result: what each one is ("time", "text", "mine"), for Rejoin.lua
local function saveVariables(module, lost)
	local out, marks = {}, {}
	for _, f in ipairs(module.keptOnReload or {}) do
		f(function(name, value, mark)
			local packed, ok = pack(module, value)
			if ok then out[name] = packed else table.insert(lost, name) end
			marks[name] = mark or ""
			return value
		end)
	end
	return out, marks
end

local function restoreVariables(module, saved, lost)
	local skip = {}
	for _, name in ipairs(lost) do skip[name] = true end
	for _, f in ipairs(module.keptOnReload or {}) do
		f(function(name, value)
			if skip[name] then return value end
			local v, ok = unpackValue(module, saved[name])
			if not ok then return value end
			if type(v) == "table" then
				if type(value) == "table" then return fill(value, v) end
				return fill({}, v)
			end
			return v
		end)
	end
end

-- fields of the core on a module, which are not its state or are handled apart
local NOT_FIELDS = {}
for name in string.gfind("engaged started db defaultDB knownAbilities waitingEvents engageMobsCache core castEventUnits " ..
	"mobCastSpells targetMarks creatureMarks stoppedByHand eventMethods restoring keptOnReload fieldsAtLoad " ..
	"variablesAtLoad atEngage engagedAt witness raidMarks", "%S+") do NOT_FIELDS[name] = true end

local TABLE = {}
-- the fields a module has once its file is loaded, noted by RegisterModule: its settings and methods
function R:NoteFields(module)
	local at = {}
	for key, value in pairs(module) do at[key] = type(value) == "table" and TABLE or value end
	module.fieldsAtLoad = at
	-- (the same for every player with this version: Rejoin.lua sends only what is not so any more)
	module.variablesAtLoad = saveVariables(module, {})
end

-- a field a fight may have changed: made since, or with another plain value
local function isState(module, key, value)
	if type(key) ~= "string" or NOT_FIELDS[key] or type(value) == "function" then return false end
	if not module.fieldsAtLoad then return false end
	local at = module.fieldsAtLoad[key]
	return at ~= TABLE and at ~= value
end

local function saveFields(module)
	local out, lost = {}, {}
	for key, value in pairs(module) do
		if isState(module, key, value) then
			local packed, ok = pack(module, value)
			if ok then out[key] = packed else lost[key] = true end
		end
	end
	return out, lost
end

local function restoreFields(module, saved, lost)
	local gone = {}
	for key, value in pairs(module) do
		if isState(module, key, value) and saved[key] == nil and not lost[key] then
			local _, ok = pack(module, value)
			if ok then table.insert(gone, key) end
		end
	end
	for _, key in ipairs(gone) do module[key] = nil end
	for key, value in pairs(saved) do
		local v, ok = unpackValue(module, value)
		if ok then
			if type(v) == "table" then v = fill(type(module[key]) == "table" and module[key] or {}, v) end
			module[key] = v
		end
	end
end

-- the monsters of the same name told apart by their casts (MobCasts)
local function saveCasts(module)
	local out = {}
	for _, cast in pairs(module.mobCastSpells or {}) do
		out[cast.key] = pack(module, { slots = cast.slots, seen = cast.seen, told = cast.told })
	end
	return out
end
local function restoreCasts(module, saved)
	for key, state in pairs(saved or {}) do
		local cast = castOf(module, key)
		if cast then cast.slots, cast.seen, cast.told = unpackValue(module, state.slots), state.seen, state.told end
	end
end

------------------------------
--     Scheduled events     --
------------------------------

local function saveEvents(module)
	local out, lost = {}, {}
	for id, e in pairs(AceEvent.delayRegistry or {}) do
		if e.self == module and e.time then
			local event, ok = pack(module, e.event)
			local args, last = {}, 0
			for i = 1, 20 do
				if e[i] ~= nil then
					local value, fine = pack(module, e[i])
					args[i], last, ok = value, i, ok and fine
				end
			end
			if ok then
				table.insert(out, { id = type(id) == "string" and id or nil, event = event, time = e.time, again = e.repeatDelay or nil, args = args, n = last })
			else
				table.insert(lost, type(id) == "string" and id or "?")
			end
		end
	end
	return out, lost
end

local function schedule(module, e, now)
	local a, id = e.args, e.id
	local how = e.again and AceEvent.ScheduleRepeatingEvent or AceEvent.ScheduleEvent
	local delay = e.again or math.max(e.time - now, 0)
	if id then
		id = how(module, id, e.event, delay, a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12], a[13], a[14], a[15], a[16], a[17], a[18], a[19], a[20])
	else
		id = how(module, e.event, delay, a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12], a[13], a[14], a[15], a[16], a[17], a[18], a[19], a[20])
	end
	if e.again then
		AceEvent.delayRegistry[id].time = e.time
		-- (AceEvent looks at its list again now: it only knows of the full delay)
		AceEvent.ScheduleEvent(R, function() end, 0)
	end
end

local function hearSync(sync)
	if BigWigsComm then BigWigsComm:CHAT_MSG_ADDON("BigWigs", sync, "RAID", UnitName("player")) end
end

local SHOWN = { BigWigs_Message = true, BigWigs_Sound = true, BigWigs_ShowWarningSign = true, BigWigs_OnYouText = true, BigWigs_OnYouFlash = true }
local BARS = { BigWigs_StartBar = 1, BigWigs_StartIntervalBar = 2 } -- which argument after the text ends it

-- What came due while the interface was loading, in its order, as if on time: a bar is as far as it
-- would be, what it schedules counts from when it was due. An alert is told only if it is not too late,
-- a sync is only heard here: the raid had it from the others.
-- quiet: no alert at all (Rejoin.lua: it was told when it happened)
local function runLate(module, late, now, quiet)
	local kept = {}
	local names = { "TriggerEvent", "ScheduleEvent", "ScheduleRepeatingEvent", "CancelScheduledEvent", "CancelAllScheduledEvents", "StartCountdown" }
	for _, name in ipairs(names) do kept[name] = rawget(module, name) end
	local by = 0

	local function drop(id)
		for i = table.getn(late), 1, -1 do
			if id == nil or late[i].id == id then table.remove(late, i) end
		end
	end
	function module:TriggerEvent(event, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
		if SHOWN[event] and (quiet or by > LATE_ALERT) then return end
		if event == "BigWigs_SendSync" then
			return hearSync(a1)
		end
		local lasts = BARS[event]
		lasts = lasts == 1 and a3 or lasts == 2 and a4
		if lasts and by >= lasts then
			AceEvent.TriggerEvent(self, "BigWigs_StopBar", a1, a2)
			return
		end
		AceEvent.TriggerEvent(self, event, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
		if lasts and BigWigsBars then BigWigsBars:AgeBar(a2, by) end
	end
	local function scheduler(again)
		return function(self, id, event, delay, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
			local args = { a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20 }
			if type(event) == "number" then
				args = { delay, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19 }
				id, event, delay = nil, id, event
			end
			if id then self:CancelScheduledEvent(id) end
			local e = { id = id, event = event, time = now - by + delay, again = again and delay or nil, args = args }
			if e.time > now then schedule(self, e, now) else table.insert(late, e) end
		end
	end
	module.ScheduleEvent = scheduler(false)
	module.ScheduleRepeatingEvent = scheduler(true)
	function module:StartCountdown(text, time, c)
		BigWigs.modulePrototype.StartCountdown(self, text, time, c)
		c.ends = c.ends - by
	end
	function module:CancelScheduledEvent(id)
		drop(id)
		return AceEvent.CancelScheduledEvent(self, id)
	end
	function module:CancelAllScheduledEvents()
		drop()
		return AceEvent.CancelAllScheduledEvents(self)
	end

	local ok, err = pcall(function()
		for _ = 1, 200 do
			local first
			for i, e in ipairs(late) do
				if not first or e.time < late[first].time then first = i end
			end
			if not first then return end
			local e = table.remove(late, first)
			if e.again then
				-- (once, for the last time it was due)
				e.time = e.time + math.floor((now - e.time) / e.again) * e.again
				local nextOne = { id = e.id, event = e.event, time = e.time + e.again, again = e.again, args = e.args }
				schedule(module, nextOne, now)
			end
			by = now - e.time
			local a = e.args
			if type(e.event) == "function" then
				e.event(a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12], a[13], a[14], a[15], a[16], a[17], a[18], a[19], a[20])
			else
				module:TriggerEvent(e.event, a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12], a[13], a[14], a[15], a[16], a[17], a[18], a[19], a[20])
			end
		end
	end)
	for _, name in ipairs(names) do module[name] = kept[name] end
	if not ok then error(err, 0) end
end

-- What the server sent during the loading is told all at once just after it, up to MAX_AWAY late, and
-- nothing says how late (seen in game: 6 s of casts within 20 ms). The module hears it, so that its
-- phase and counters follow, but what counts from it would be wrong: no bar (the one it had for this
-- ends: that cast is done), no alert told later, no sync that would shift the bars of the raid.
-- Returns what puts the module back as it was.
local function hearLate(module, later)
	local names, kept = { "TriggerEvent", "ScheduleEvent", "ScheduleRepeatingEvent", "StartCountdown" }, {}
	for _, name in ipairs(names) do kept[name] = rawget(module, name) end
	local late
	function module:TriggerEvent(event, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
		if BARS[event] then return AceEvent.TriggerEvent(self, "BigWigs_StopBar", a1, a2) end
		if SHOWN[event] and later then return end
		if event == "BigWigs_SendSync" then return hearSync(a1) end
		AceEvent.TriggerEvent(self, event, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
	end
	-- (what it schedules is as late, and so is what that schedules; but not what looks again every
	-- second or so: it sees things when they happen)
	local function scheduler(how, again)
		return function(self, id, event, delay, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
			if type(event) == "number" then
				if event <= LATE_ALERT and (again or later) then
					return how(self, id, event, delay, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19)
				end
				return how(self, late(id), event, delay, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19)
			end
			if event ~= self.CheckForWipe and (delay > LATE_ALERT or not (again or later)) then event = late(event) end
			return how(self, id, event, delay, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
		end
	end
	function late(event) -- (event: a function or a name)
		return function(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
			local release = hearLate(module, true)
			local ok, err
			if type(event) == "function" then
				ok, err = pcall(event, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
			else
				ok, err = pcall(module.TriggerEvent, module, event, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
			end
			release()
			if not ok then error(err, 0) end
		end
	end
	module.StartCountdown = function() end -- (no bar: nothing to count)
	module.ScheduleEvent = scheduler(AceEvent.ScheduleEvent, false)
	module.ScheduleRepeatingEvent = scheduler(AceEvent.ScheduleRepeatingEvent, true)
	return function()
		for _, name in ipairs(names) do module[name] = kept[name] end
	end
end

-- lost: the ids that could not be saved
local function restoreEvents(module, saved, lost, now)
	-- (what OnEnable scheduled and the fight had cancelled)
	local known, ids = {}, {}
	for _, id in ipairs(lost) do known[id] = true end
	for id, e in pairs(AceEvent.delayRegistry or {}) do
		if e.self == module and not known[id] then table.insert(ids, id) end
	end
	for _, id in ipairs(ids) do module:CancelScheduledEvent(id) end
	local late = {}
	for _, s in ipairs(saved) do
		local event, ok = unpackValue(module, s.event)
		local e = { id = s.id, event = event, time = s.time, again = s.again, args = {} }
		for i = 1, s.n do
			local value, fine = unpackValue(module, s.args[i])
			e.args[i], ok = value, ok and fine
		end
		if not ok then
			module:DebugMessage("/reload: not restored: " .. tostring(s.id))
		elseif e.time > now then
			schedule(module, e, now)
		else
			table.insert(late, e)
		end
	end
	if late[1] then runLate(module, late, now) end
end

------------------------------
--   What OnEngage set up   --
------------------------------

-- the events of the game a module hears, and the names of their handlers
local function eventsOf(module)
	local out = {}
	for event, objects in pairs(AceEvent.registry) do
		local handler = objects[module]
		if type(event) == "string" and handler then
			local name = module.eventMethods and module.eventMethods[event] or handler
			out[event] = type(name) == "string" and name or type(module[event]) == "function" and event or false
		end
	end
	return out
end

local function restoreHeard(module, saved)
	local now = eventsOf(module)
	for event in pairs(now) do
		if saved[event] == nil then module:UnregisterEvent(event) end
	end
	for event, handler in pairs(saved) do
		if not now[event] and type(handler) == "string" and type(module[handler]) == "function" then module:RegisterEvent(event, handler) end
	end
end

local function saveServices(module)
	local out = { proximity = BigWigsProximity and BigWigsProximity:IsOpenFor(module) or nil, watch = {}, appear = {}, areas = {}, mobAreas = {}, debuffs = {} }
	local function put(list, id, value)
		-- (false: running, but its handler can't be named)
		local packed, ok = pack(module, value)
		list[id] = ok and packed or false
	end
	for _, w in ipairs(BigWigsCreatureWatch and BigWigsCreatureWatch:Of(module) or {}) do
		put(out.watch, w.id, { names = w.names, spec = w.spec })
	end
	for _, w in ipairs(BigWigsCreatureAppear and BigWigsCreatureAppear:Of(module) or {}) do
		put(out.appear, w.id, { names = w.names, handler = w.handler, gone = w.gone, ends = w.ends })
	end
	if BigWigsAreas then
		local kept, tracked = BigWigsAreas:Of(module)
		for key, a in pairs(kept or {}) do put(out.areas, key, { who = a.who, spec = a.spec }) end
		for key, a in pairs(tracked or {}) do put(out.mobAreas, key, { name = a.name, spec = a.spec, belowHp = a.belowHp }) end
	end
	for key, d in pairs(BigWigsPlayerDebuffs and BigWigsPlayerDebuffs:Of(module) or {}) do
		if not d.orphan then put(out.debuffs, key, d) end
	end
	-- (the state of StartTargetMarks: who wears which mark, and who it was taken from)
	out.marks = {}
	for key, state in pairs(module.targetMarks or {}) do
		out.marks[key] = pack(module, { mark = state.mark, target = state.target, taken = state.taken })
	end
	return out
end

local function restoreServices(module, saved, now)
	local function each(list, running, start, stop)
		for id in pairs(running) do
			if list[id] == nil then stop(id) end
		end
		for id, s in pairs(list) do
			if s and not running[id] then
				local value, ok = unpackValue(module, s)
				if ok then start(id, value) end
			end
		end
	end
	local function ids(list)
		local out = {}
		for _, w in ipairs(list) do out[w.id] = true end
		return out
	end
	if BigWigsCreatureWatch then
		each(saved.watch, ids(BigWigsCreatureWatch:Of(module)), function(id, w) module:WatchCreature(id, w.names, w.spec) end,
			function(id) module:CancelWatchCreature(id) end)
	end
	if BigWigsCreatureAppear then
		each(saved.appear, ids(BigWigsCreatureAppear:Of(module)), function(id, w)
			if not w.ends or w.ends > now then module:OnCreatureAppear(id, w.names, w.handler, w.ends and w.ends - now, w.gone) end
		end, function(id) module:CancelCreatureAppear(id) end)
	end
	if BigWigsAreas then
		local kept, tracked = BigWigsAreas:Of(module)
		each(saved.areas, kept or {}, function(key, a) module:KeepArea(key, a.who, a.spec) end, function(key) module:RemoveArea(key) end)
		each(saved.mobAreas, tracked or {}, function(key, a) module:TrackMobAreas(key, a.name, a.spec, a.belowHp) end,
			function(key) BigWigsAreas:UntrackMobs(module, key) end)
	end
	for key, s in pairs(BigWigsPlayerDebuffs and saved.debuffs or {}) do
		local d, ok = unpackValue(module, s)
		if s and ok and (not d.ends or d.ends > now) then BigWigsPlayerDebuffs:Put(module, key, d) end
	end
	for key, s in pairs(saved.marks) do
		local state = module.targetMarks and module.targetMarks[key]
		if state then
			for field, values in pairs(s) do
				for k, v in pairs(values) do
					if state[field][k] == nil then state[field][k] = v end
				end
			end
		end
	end
	if BigWigsProximity and saved.proximity ~= BigWigsProximity:IsOpenFor(module) then
		if saved.proximity then module:Proximity() else module:RemoveProximity() end
	end
end

-- What a module hears and keeps running once it has started its fight: what differs later comes from the
-- fight, what does not from this player's options (Rejoin.lua)
local function noteEngage(module)
	local s = saveServices(module)
	module.atEngage = { heard = eventsOf(module), watch = s.watch, appear = s.appear, areas = s.areas, mobAreas = s.mobAreas, proximity = s.proximity }
end

-- the module has just started a fight (Core.lua). Its times are good for the others, unless this player
-- came in the middle of the fight.
function R:NoteEngage(module)
	module.engagedAt = GetTime()
	module.witness = not self.cameLate and "pull" or nil
	noteEngage(module)
end

-- OnEngage without what it tells: the bars and events are those saved, the raid knows
local QUIET = {}
for name in string.gfind("StartBar StartIntervalBar StartCounterBar StartMonitorBar StartHPBar SetCounterBar SetHPBar SetBar UpdateBar " ..
	"Message Sound SendSync ShowWarningSign OnYouText OnYouFlash SetRaidIcon RemoveRaidIcon", "%S+") do QUIET["BigWigs_" .. name] = true end

local function engageQuietly(module)
	local trigger, once, again = rawget(module, "TriggerEvent"), rawget(module, "ScheduleEvent"), rawget(module, "ScheduleRepeatingEvent")
	function module:TriggerEvent(event, a1, a2, a3, a4, a5, a6)
		if not QUIET[event] then AceEvent.TriggerEvent(self, event, a1, a2, a3, a4, a5, a6) end
	end
	module.ScheduleEvent = function() end
	module.ScheduleRepeatingEvent = module.ScheduleEvent
	module.restoring = true
	local ok, err = pcall(module.OnEngage, module)
	module.restoring = nil
	module.TriggerEvent, module.ScheduleEvent, module.ScheduleRepeatingEvent = trigger, once, again
	if not ok then error(err, 0) end
end

------------------------------
--    Is it still fought?   --
------------------------------

local UNITS = { "target", "mouseover", "pettarget" }
for i = 1, 4 do table.insert(UNITS, "party" .. i .. "target") end
for i = 1, 40 do table.insert(UNITS, "raid" .. i .. "target") end

-- What the raid sees of the boss and its adds: "combat", else "idle" (alive, out of combat), "dead", "none".
-- One seen in combat before the /reload has to be seen so after it. One that was not (under the ground,
-- in the air, mind controlled) only has not to be dead.
local function bossState(module)
	local names = BigWigs:EngageMobs(module) or {}
	local state = "none"
	for _, unit in ipairs(UNITS) do
		if names[UnitName(unit) or ""] then
			if UnitIsDead(unit) then
				if state == "none" then state = "dead" end
			elseif UnitAffectingCombat(unit) then
				return "combat"
			else
				state = "idle"
			end
		end
	end
	return BigWigs:IsMobInCombat(names) and "combat" or state
end

------------------------------
--           Save           --
------------------------------

local function character() return (UnitName("player") or "?") .. "-" .. (GetRealmName() or "?") end

local function saveFight(module)
	local lost = {}
	local fight = { name = module:ToString(), started = module.started, boss = bossState(module), lost = lost,
		engagedAt = module.engagedAt, witness = module.witness }
	fight.variables, fight.marks = saveVariables(module, lost)
	fight.fields, fight.lostFields = saveFields(module)
	fight.casts = saveCasts(module)
	fight.events, fight.lostEvents = saveEvents(module)
	fight.heard = eventsOf(module)
	fight.services = saveServices(module)
	fight.bars = {}
	for _, bar in ipairs(BigWigsBars:GetBars(module)) do
		local packed, ok = pack(module, bar)
		if ok then table.insert(fight.bars, packed) end
	end
	fight.records = BigWigsBossRecords and BigWigsBossRecords:GetFight(module)
	fight.icons = BigWigsRaidIcon and BigWigsRaidIcon:GetPlaced(module)
	return fight
end

function R:Save()
	BigWigsReloadDB = nil
	-- (BigWigs:IsActive() is not to be asked here: AceDB hears the logout first, and it fails once "Default"
	-- is out of the saved profiles. With BigWigs off no module is on, so there is nothing to save.)
	if not BigWigs:IsRaidFighting() then return end
	local fights = {}
	for _, module in BigWigs:IterateModules() do
		if module.engaged and module:IsBossModule() and BigWigs:IsModuleActive(module) then
			local ok, fight = pcall(saveFight, module)
			if ok then table.insert(fights, fight) else BigWigs:DebugMessage("/reload: " .. tostring(fight)) end
		end
	end
	if not fights[1] then return end
	BigWigsReloadDB = {
		version = VERSION, revision = BigWigs.revision, locale = GetLocale(), character = character(),
		clock = GetTime(), time = time(), zone = GetRealZoneText(), raid = GetNumRaidMembers() > 0,
		fights = fights, syncs = BigWigsComm and BigWigsComm:GetTimes(),
	}
end

------------------------------
--          Restore         --
------------------------------

-- why the record is of no use, nil: it may be
local function refused(saved)
	if type(saved) ~= "table" or saved.version ~= VERSION or type(saved.fights) ~= "table" then return "format" end
	if saved.revision ~= BigWigs.revision or saved.locale ~= GetLocale() then return "version" end
	if saved.character ~= character() then return "character" end
	-- GetTime counts from the start of the computer: the times saved are still good after a /reload,
	-- and even after a restart of the game, but not after one of the computer
	local away = R.loadedAt - (tonumber(saved.clock) or 0)
	if away < 0 or away > MAX_AWAY then return "age" end
	if math.abs((time() - (tonumber(saved.time) or 0)) - (GetTime() - saved.clock)) > 3 then return "clock" end
end

-- giver: the raider it comes from (Rejoin.lua), nil: this player, before a /reload
local function restore(module, fight, giver)
	local now = GetTime()
	if not BigWigs:IsModuleActive(module) then BigWigs:ToggleModuleActive(module, true) end
	module.engaged, module.started = true, fight.started
	module.storedPlayerMarks, module.initialPlayerMarks, module.recentlyUsedMarks = {}, {}, {}
	engageQuietly(module)
	module.engagedAt = fight.engagedAt
	-- (second hand after a disconnection: this player does not pass it on)
	module.witness = not giver and fight.witness and "reload" or nil
	noteEngage(module)
	if giver then fight = giver.complete(module, fight) end
	restoreFields(module, fight.fields, fight.lostFields)
	restoreVariables(module, fight.variables, fight.lost)
	restoreCasts(module, fight.casts)
	restoreHeard(module, fight.heard)
	restoreServices(module, fight.services, now)
	-- (what it may have started while it waited)
	for _, bar in ipairs(BigWigsBars:GetBars(module)) do module:RemoveBar(bar.text) end
	for _, bar in ipairs(fight.bars) do
		local b, ok = unpackValue(module, bar)
		if ok then BigWigsBars:PutBar(module, b, now) end
	end
	BigWigsBars:RescheduleEmphasis()
	if BigWigsBossRecords then BigWigsBossRecords:SetFight(module, fight.records) end
	if BigWigsRaidIcon then BigWigsRaidIcon:SetPlaced(module, fight.icons) end
	restoreEvents(module, fight.events, fight.lostEvents, now)
	if giver then giver.after(module, fight, now) end
	if type(module.OnReloaded) == "function" then module:OnReloaded() end
	-- nobody fighting any more, and the line that said so lost in the loading: seen by the usual check
	if not module:IsEventScheduled(module:ToString() .. "_CheckWipe") then module:CheckForWipe() end
	if catchUp and not giver then table.insert(catchUp, { module = module, putBack = hearLate(module) }) end
end

local function tellRestored(module)
	module:Message(string.format(L["%s: timers back after the /reload"], module.translatedName or module:ToString()), "Core", true, false)
end

local waiting = CreateFrame("Frame")
waiting:Hide()

local function forget(name, why)
	if not pending or not pending[name] then return end
	pending[name] = nil
	R.last = why
	BigWigs:DebugMessage("/reload: " .. name .. ": " .. why)
	if not next(pending) then
		pending, record = nil, nil
	end
end
local function forgetAll(why)
	for name in pairs(pending or {}) do forget(name, why) end
end

-- Is this module waiting for its fight? It does not engage meanwhile, nor tell the raid.
function R:Holds(module)
	if pending and pending[module:ToString()] then return true end
	return self.rejoin and self.rejoin:Holds(module) or false
end
-- a fight that would have started meanwhile
function R:NotePull(module)
	if self.rejoin then self.rejoin:NotePull(module) end
end
-- the boss died, or the module was reset
function R:Forget(module, why)
	forget(module:ToString(), why)
	if self.rejoin then self.rejoin:Forget(module, why) end
end

-- The lines of the chat that came during the loading are given to the addons right after it, long
-- before AceEvent says all is ready (a second at least): the plugins are turned on now. False: BigWigs is off.
local function wake(zone)
	if BigWigs.loading or not BigWigs:IsActive() then
		if not BigWigs.loading then return false end
		BigWigs:AceEvent_FullyInitialized()
		if not BigWigs:IsActive() then return false end
	end
	if BigWigsLoD then BigWigsLoD:LoadZone(zone) end
	return true
end

-- nil: not yet
local function ready(now)
	local zone = GetRealZoneText()
	if not zone or zone == "" then return end
	if zone ~= record.zone then return forgetAll("zone") end
	if record.raid and GetNumRaidMembers() == 0 then return end
	if not (record.raid or BigWigs:IsSoloZone() or BigWigs:InTestMode()) then return forgetAll("raid") end
	if not wake(zone) then return forgetAll("off") end
	return true
end

local isReady, readyAt, tookAt
local function try()
	local now = GetTime()
	if not isReady then
		isReady = ready(now)
		if not pending then return end
		if not isReady then
			if now - tookAt > MAX_START then forgetAll("start") end
			return
		end
		readyAt = now
		if BigWigsComm then BigWigsComm:SetTimes(record.syncs) end
	end
	local fighting = BigWigs:IsRaidFighting()
	for name, fight in pairs(pending) do
		local module = BigWigs:HasModule(name) and BigWigs:GetModule(name)
		local state = fighting and module and bossState(module)
		if not module then
			forget(name, "module")
		elseif fighting and (state == "combat" or state ~= "dead" and fight.boss ~= "combat" and fight.boss ~= "dead") then
			-- (still held: what it does here must not engage it again)
			local started = debugprofilestop and debugprofilestop()
			local ok, err = pcall(restore, module, fight)
			if ok then
				forget(name, "restored")
				if started then R.cost = debugprofilestop() - started end
				if not catchUp then tellRestored(module) end
			else
				-- as before this file: a module that waits for its next pull
				forget(name, "error")
				module:Disengage()
				BigWigs:SetupModule(name)
				geterrorhandler()(err)
			end
		elseif now - readyAt > MAX_WAIT then
			forget(name, not fighting and "over" or state == "dead" and "dead" or "boss")
		end
		if not pending then return end
	end
end

-- what is heard from now on is told when it happens
local function caughtUp()
	local late = catchUp or {}
	catchUp = nil
	for _, m in ipairs(late) do
		m.putBack()
		-- (the end of the fight may have been among what was late)
		if m.module.engaged then tellRestored(m.module) end
	end
end

-- a saved record, once in the world
function R:Take(saved)
	local why = refused(saved)
	if why then
		self.last = why
		return
	end
	record, pending, isReady, tookAt = saved, {}, nil, GetTime()
	for _, fight in ipairs(saved.fights) do pending[fight.name] = fight end
	caughtUp()
	catchUp = { ends = GetTime() + CATCH_UP, images = 3 }
	waiting:Show()
	try()
end

waiting:SetScript("OnUpdate", function()
	if catchUp then
		catchUp.images = catchUp.images - 1
		if catchUp.images <= 0 and GetTime() >= catchUp.ends then caughtUp() end
	end
	this.since = (this.since or 0) + arg1
	if this.since < .1 then return end
	this.since = 0
	if pending then try() elseif not catchUp then this:Hide() end
end)

-- for Rejoin.lua, where the record comes from another raider
R.parts = { REF = REF, pack = pack, unpackValue = unpackValue, saveFight = saveFight, restore = restore, bossState = bossState,
	wake = wake, runLate = runLate, eventsOf = eventsOf, isState = isState }
-- is a record of this player still being looked at?
function R:IsBusy()
	return (pending or catchUp) and true or false
end

local fromFile
waiting:RegisterEvent("ADDON_LOADED")
waiting:RegisterEvent("PLAYER_ENTERING_WORLD")
waiting:RegisterEvent("PLAYER_LOGOUT")
waiting:SetScript("OnEvent", function()
	if event == "PLAYER_LOGOUT" then
		local started = debugprofilestop and debugprofilestop()
		-- (the file is written after this event; a second /reload before the first one is over: the same)
		if pending then BigWigsReloadDB = record else R:Save() end
		if started and BigWigsReloadDB then BigWigsReloadDB.cost = debugprofilestop() - started end
	elseif event == "ADDON_LOADED" then
		-- (used once, whatever comes of it)
		if BigWigsReloadDB == nil then return end
		fromFile, BigWigsReloadDB = BigWigsReloadDB, nil
	elseif event == "PLAYER_ENTERING_WORLD" then
		local saved = fromFile
		fromFile = nil
		-- After a login the fight went on without this client: what it missed can't be known, and the raid
		-- is asked (Rejoin.lua). (ClassicAPI gives this event its first argument; without it, the age of the record tells.)
		local login = CLASSIC_API_VERSION and (arg1 == 1 or arg1 == true)
		if saved and login then
			R.last, saved = "login", nil
		end
		if saved then R:Take(saved) end
		if R.rejoin then R.rejoin:EnterWorld() end
	end
end)
