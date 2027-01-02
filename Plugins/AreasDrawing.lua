assert(BigWigs, "BigWigs not found!")

-- Areas plugin: the areas on a unit or at a spot, drawn, kept, followed and removed (the module API).
-- See Areas.lua.

local shared = BigWigsAreas.shared
local hasDll, safe, removeModel, spawnBusy = shared.hasDll, shared.safe, shared.removeModel, shared.spawnBusy
local spawnCall, spawnSafe, makeSpec = shared.spawnCall, shared.spawnSafe, shared.makeSpec
local unitState, resolveTarget, SNAPSHOT_SLOW = shared.unitState, shared.resolveTarget, shared.SNAPSHOT_SLOW

------------------------------
--      Unit areas          --
------------------------------

-- owner -> key -> model id
local unitAreas = {}
-- owner -> key -> the unit (GUID or token) an area is attached to or was laid
-- under: the area is removed as soon as that unit dies or despawns
local areaUnits = {}
-- owner -> key -> { aura, name, ends, orphan }: areas on a player that show one of
-- their debuffs (spec.aura = the debuff's name, as in "X fades from Y."; or true when
-- it can't be told). The debuff outlives the mob that put it: these areas are not
-- removed with the rest of their module's areas when its fight ends (boss killed,
-- trash mob dead, wipe) but kept, `orphan`, until the debuff fades from the player
-- (combat log), the player dies or goes out of sight, or `ends` (their duration, at
-- most BigWigs.DEBUFF_KEPT_MAX after the fight).
local auraAreas = {}
-- the last areas kept after their fight and how they went, for /bwareasdebug
local orphanLog = {}
local ORPHAN_LOG_MAX = 12

local function timerId(owner, key)
	return "BigWigsArea" .. tostring(owner) .. key
end

function BigWigsAreas:CanDraw()
	return self.db.profile.draw and hasDll()
end

-- owner -> key -> { who, spec, expires (GetTime, or nil = no end) }: draws waiting for
-- their unit to be found (nobody targeting the boss yet), retried by the scanner
local pendingAreas = {}
local PENDING_NO_DURATION = 30 -- seconds to keep looking when the area has no end
-- owner -> key -> { who, spec }: areas kept drawn until removed (see Keep)
local keptAreas = {}
-- owner -> key -> { x, y, z, spec, unit, hasEnd, expires }: DrawAt calls put off by
-- the spawn budget, drawn by the scanner on a later frame
local pendingSpots = {}

local function spawnAttached(target, spec)
	local path = spawnSafe(DP_ShapeModelPath, makeSpec(spec))
	if not path then return nil end
	local id = safe(DP_SpawnModel, path, 0, 0, 0)
	if not id then return nil end
	local attached = pcall(DP_AttachModel, id, target, 0, spec.turn and true or false)
	if not attached then
		removeModel(id)
		return nil
	end
	return id
end

-- unit: the unit the area belongs to (removed when it dies or despawns), or nil
function BigWigsAreas:PlaceArea(owner, key, id, duration, unit)
	unitAreas[owner] = unitAreas[owner] or {}
	unitAreas[owner][key] = id
	if unit then
		areaUnits[owner] = areaUnits[owner] or {}
		areaUnits[owner][key] = unit
	end
	if type(duration) == "number" and duration > 0 then
		self:ScheduleEvent(timerId(owner, key), self.Remove, duration, self, owner, key)
	end
end

-- An area on a unit was just placed: note it if it shows a debuff on a player
-- (spec.aura). `who`: what the module passed (the player's name, for the combat
-- log, when the unit's name can't be read). `orphan`: its fight has already ended.
local function noteAura(owner, key, spec, target, duration, who, orphan)
	if not spec.aura or not target then return end
	local ok, name = pcall(UnitName, target)
	name = ok and name or nil
	if not name and type(who) == "string" and string.sub(who, 1, 2) ~= "0x" then name = who end
	auraAreas[owner] = auraAreas[owner] or {}
	auraAreas[owner][key] = { aura = spec.aura, name = name, orphan = orphan,
	                          ends = type(duration) == "number" and duration > 0 and GetTime() + duration or nil }
end

local function ownerName(owner)
	if type(owner) == "table" and type(owner.ToString) == "function" then
		local ok, s = pcall(owner.ToString, owner)
		if ok and s then return tostring(s) end
	end
	return tostring(owner)
end

local function logOrphan(msg)
	table.insert(orphanLog, string.format("%.1f %s", GetTime(), msg))
	if table.getn(orphanLog) > ORPHAN_LOG_MAX then table.remove(orphanLog, 1) end
end

------------------------------
--      Player role         --
------------------------------
-- spec.roles = { ranged = true, healer = true }: drawn only for players of those
-- roles (big ranges that only matter to some, e.g. Magmadar's fear), see Roles.lua.
-- false when the spec is limited to roles the player doesn't have (not known: drawn)
local function forThisRole(spec)
	if not spec.roles then return true end
	local role = BigWigs:PlayerRole()
	return not role or spec.roles[role] and true or false
end

-- Ground shapes (DrawAt, and spec.ground on a unit) are laid over the ground like the
-- server's areas, so they match the spell's own visual on slopes and steps. The DLL builds each
-- ground-fitted shape once per spot (4-7 ms). DucielPerf 0.9.31+ frees a shape 10 s
-- after it is removed, so only the shapes up at once count toward its limit of 1024.
-- Older builds keep every shape for the session, shared with the server areas: there,
-- past GROUND_BUDGET of ours (a BWL run throws 700-900 Technician bombs), a flat
-- shape is drawn instead. Flat too whenever the DLL refuses a ground shape.
local GROUND_BUDGET = 900
local groundDrawn = 0
local shapesFreed = nil -- does this DLL free unused ground shapes (0.9.31+)?

local function groundShapeAllowed()
	if type(DP_SpawnGroundShape) ~= "function" then return false end
	if shapesFreed == nil then
		local stats = type(DP_GetModelStats) == "function" and safe(DP_GetModelStats)
		shapesFreed = type(stats) == "table" and stats.groundShapesFreed ~= nil
	end
	return shapesFreed or groundDrawn < GROUND_BUDGET
end

-- spec.ground: laid over the ground under the unit instead of lying flat at its feet,
-- where uneven floors hide most of a big shape (Onyxia's Lair).
-- With DP_AttachGroundShape (DucielPerf, Nov 23+) the DLL does it all: the shape
-- follows the unit and is fitted to the ground again after a yard of movement or 8
-- degrees of turn, every 100 ms at most, from cached rays (a few % of a first fit).
-- Older DLLs: a ground shape fits one spot and cannot turn, so it is laid again from
-- here when the unit has moved FOLLOW_MOVE yards or turned FOLLOW_TURN
-- (updateGroundFollowers), at most every FOLLOW_GAP s: each new spot casts up to 1089
-- rays (~5-15 ms for a 30-45 yd cone). Without ground shapes at all, the usual flat
-- shape attached to the unit.
local groundFollowers = {} -- owner -> key -> { unit, shape, turn, id, x, y, f, at }
local FOLLOW_MOVE = 2
local FOLLOW_TURN = 8 * 3.14159265 / 180
local FOLLOW_GAP = 0.3
local TWO_PI = 2 * 3.14159265

-- the shape laid over the ground under `unit` now: id, x, y, facing; or nil
local function layUnder(unit, shape, turn)
	if type(DP_UnitWorldPosition) ~= "function" or not groundShapeAllowed() then return nil end
	local ok, x, y, z, facing = pcall(DP_UnitWorldPosition, unit)
	if not (ok and x and y and z) then return nil end
	facing = turn and facing or 0
	local id = spawnSafe(DP_SpawnGroundShape, shape, x, y, z, facing)
	if not id then return nil end
	groundDrawn = groundDrawn + 1
	return id, x, y, facing
end

-- the model for an area on a unit: laid over the ground (spec.ground) or attached flat
-- Every area on a unit is laid over the ground when the DLL can follow it there
-- itself (DP_AttachGroundShape) and the "groundunits" option is on; spec.ground =
-- false keeps one flat. Refits: after GROUND_MOVE yards or 8 degrees, every
-- GROUND_INTERVAL ms at most (the DLL's defaults; it also caps them per frame).
local GROUND_INTERVAL = 100
local GROUND_MOVE = 1

-- returns the model id; or nil, "busy" when this frame's spawn budget is spent
local function spawnOnUnit(owner, key, target, spec)
	if spawnBusy() then return nil, "busy" end
	local native = type(DP_AttachGroundShape) == "function"
	local byDefault = spec.ground == nil and BigWigsAreas.db.profile.groundunits
	if spec.ground or (byDefault and native) then
		local shape = makeSpec(spec)
		if native then
			-- one model id for its whole life: removed and timed like any other area,
			-- and freed by the DLL when the unit is gone
			local ok, id = spawnCall(DP_AttachGroundShape, shape, target, spec.turn and true or false,
			                         GROUND_INTERVAL, GROUND_MOVE)
			if ok and id then
				groundDrawn = groundDrawn + 1
				return id
			end
			-- refused (pool full, no unit...): the older ways below
		end
		-- laid again from Lua (older DLLs): only for areas that ask for it, far too
		-- costly for every area on every moving player
		if spec.ground then
			local id, x, y, f = layUnder(target, shape, spec.turn)
			if id then
				groundFollowers[owner] = groundFollowers[owner] or {}
				groundFollowers[owner][key] = { unit = target, shape = shape, turn = spec.turn, id = id,
				                                x = x, y = y, f = f, at = GetTime() }
				return id
			end
		end
	end
	return spawnAttached(target, spec)
end

local function angleBetween(a, b)
	local d = math.mod(math.abs(a - b), TWO_PI)
	if d > TWO_PI / 2 then d = TWO_PI - d end
	return d
end

-- Every scan: ground shapes on units that moved or turned are laid again there.
local function updateGroundFollowers()
	if not next(groundFollowers) then return end
	local now = GetTime()
	for owner, list in pairs(groundFollowers) do
		for key, g in pairs(list) do
			local areas = unitAreas[owner]
			if not areas or areas[key] ~= g.id then
				list[key] = nil -- removed meanwhile
			elseif now - g.at >= FOLLOW_GAP then
				local ok, x, y, z, facing = pcall(DP_UnitWorldPosition, g.unit)
				if ok and x and y and z then
					facing = g.turn and facing or 0
					local dx, dy = x - g.x, y - g.y
					if (dx * dx + dy * dy >= FOLLOW_MOVE * FOLLOW_MOVE or angleBetween(facing, g.f) >= FOLLOW_TURN)
					   and not spawnBusy() then -- (budget spent: laid again next scan)
						g.at = now
						local id = groundShapeAllowed() and spawnSafe(DP_SpawnGroundShape, g.shape, x, y, z, facing)
						if id then
							groundDrawn = groundDrawn + 1
							removeModel(g.id) -- once the new one is up: no gap
							areas[key] = id
							g.id, g.x, g.y, g.f = id, x, y, facing
						end
					end
				end
			end
		end
		if not next(list) then groundFollowers[owner] = nil end
	end
end

-- Returns the model id, or nil. When the unit can't be found yet, the draw is kept
-- and retried until it is found or its duration has passed.
-- `trust`: `who` is a GUID the DLL's own creature scan just listed: it is used as is,
-- without asking UnitExists (false for summoned creatures such as Dream Fog, GUIDs
-- 0xF140..., which kept their draw waiting for a unit that "did not exist"). The
-- caller removes the area when the mob leaves its scan, not the dead-unit check.
function BigWigsAreas:Draw(owner, key, who, spec, duration, trust)
	if not key or not spec or not self:CanDraw() then return nil end
	if not forThisRole(spec) then return nil end
	self:RemoveDrawn(owner, key)

	local target, state
	if trust and type(who) == "string" then
		target = who
	else
		trust = nil
		target, state = resolveTarget(who)
	end
	local id, why
	if target then
		id, why = spawnOnUnit(owner, key, target, spec)
		if not id and why ~= "busy" then return nil end
	elseif state == "dead" then
		return nil -- nothing on a dead unit
	end
	if not id then
		-- unit not found yet, or this frame's spawn budget is spent: retried by the scanner
		local hasEnd = type(duration) == "number" and duration > 0
		pendingAreas[owner] = pendingAreas[owner] or {}
		pendingAreas[owner][key] = { who = who, spec = spec, hasEnd = hasEnd, trust = trust,
		                             expires = GetTime() + (hasEnd and duration or PENDING_NO_DURATION) }
		return nil
	end
	self:PlaceArea(owner, key, id, duration, not trust and target or nil)
	if not trust then noteAura(owner, key, spec, target, duration, who) end
	return id
end

-- unit (optional): the unit this spot belongs to; the shape goes when it dies or despawns
-- facing (optional): radians, where a cone or a rectangle points
function BigWigsAreas:DrawAt(owner, key, x, y, z, spec, duration, unit, facing)
	if not key or not spec or not self:CanDraw() then return nil end
	if not forThisRole(spec) then return nil end
	self:RemoveDrawn(owner, key)
	if spawnBusy() then
		-- this frame's spawn budget is spent: drawn by the scanner next frame
		local hasEnd = type(duration) == "number" and duration > 0
		pendingSpots[owner] = pendingSpots[owner] or {}
		pendingSpots[owner][key] = { x = x, y = y, z = z, spec = spec, unit = unit, facing = facing, hasEnd = hasEnd,
		                             expires = GetTime() + (hasEnd and duration or PENDING_NO_DURATION) }
		return nil
	end
	local shapeSpec = makeSpec(spec)
	local id = nil
	if groundShapeAllowed() then
		id = spawnSafe(DP_SpawnGroundShape, shapeSpec, x, y, z, facing)
		if id then groundDrawn = groundDrawn + 1 end
	end
	if not id then
		local path = spawnSafe(DP_ShapeModelPath, shapeSpec)
		if not path then return nil end
		id = safe(DP_SpawnModel, path, x, y, z, facing)
		if not id then return nil end
	end
	self:PlaceArea(owner, key, id, duration, unit)
	return id
end

-- Like Draw, but laid over the ground at the unit's position now, for a unit that
-- does not move (Ragnaros): it matches the floor instead of floating flat. If the
-- unit can't be found yet, the usual flat shape attached to it is drawn instead
-- (and it waits for the unit like Draw).
function BigWigsAreas:DrawOnGround(owner, key, who, spec, duration)
	if not key or not spec or not self:CanDraw() then return nil end
	local target = resolveTarget(who)
	if target and type(DP_UnitWorldPosition) == "function" then
		local ok, x, y, z = pcall(DP_UnitWorldPosition, target)
		if ok and x and y and z then
			return self:DrawAt(owner, key, x, y, z, spec, duration, target)
		end
	end
	return self:Draw(owner, key, who, spec, duration)
end

-- Push back the end of an area that is already drawn. Returns true if there was one.
function BigWigsAreas:Extend(owner, key, duration)
	local areas = unitAreas[owner]
	if not areas or not areas[key] then return false end
	self:CancelScheduledEvent(timerId(owner, key))
	local hasEnd = type(duration) == "number" and duration > 0
	if hasEnd then
		self:ScheduleEvent(timerId(owner, key), self.Remove, duration, self, owner, key)
	end
	local a = auraAreas[owner] and auraAreas[owner][key]
	if a then a.ends = hasEnd and GetTime() + duration or nil end
	return true
end

-- Keep an area drawn until removed (Tail Sweep cones for a whole fight): it is
-- drawn again whenever it is missing, e.g. while nobody targets the boss.
function BigWigsAreas:Keep(owner, key, who, spec)
	if not key or not spec then return nil end
	keptAreas[owner] = keptAreas[owner] or {}
	keptAreas[owner][key] = { who = who, spec = spec }
	return self:Draw(owner, key, who, spec)
end

function BigWigsAreas:RetryPending()
	if not next(pendingAreas) and not next(keptAreas) and not next(pendingSpots) then return end
	local now = GetTime()
	if self:CanDraw() then
		for owner, list in pairs(keptAreas) do
			for key, k in pairs(list) do
				local drawn = unitAreas[owner] and unitAreas[owner][key]
				local waiting = pendingAreas[owner] and pendingAreas[owner][key]
				if not drawn and not waiting then
					self:Draw(owner, key, k.who, k.spec)
				end
			end
		end
	end
	for owner, list in pairs(pendingAreas) do
		for key, p in pairs(list) do
			if now >= p.expires or not self:CanDraw() then
				list[key] = nil
			elseif not spawnBusy() then -- (budget spent: the rest wait for the next frame)
				local target, state
				if p.trust then
					target = p.who
				else
					target, state = resolveTarget(p.who)
				end
				if target then
					local id, why = spawnOnUnit(owner, key, target, p.spec)
					if why ~= "busy" then -- (busy: stays pending for the next frame)
						list[key] = nil
						if id then
							local duration = p.hasEnd and (p.expires - now) or nil
							self:PlaceArea(owner, key, id, duration, not p.trust and target or nil)
							if not p.trust then noteAura(owner, key, p.spec, target, duration, p.who, p.orphan) end
						end
					end
				elseif state == "dead" then
					list[key] = nil -- died before it was found
				end
			end
		end
		if not next(list) then pendingAreas[owner] = nil end
	end
	for owner, list in pairs(pendingSpots) do
		for key, p in pairs(list) do
			if now >= p.expires or not self:CanDraw() then
				list[key] = nil
			elseif spawnBusy() then
				break
			else
				list[key] = nil
				-- (not busy, so DrawAt draws it now instead of putting it back here)
				self:DrawAt(owner, key, p.x, p.y, p.z, p.spec, p.hasEnd and (p.expires - now) or nil, p.unit, p.facing)
			end
		end
		if not next(list) then pendingSpots[owner] = nil end
	end
end

-- remove what is drawn (or waiting) for this key, but keep a Keep() request
function BigWigsAreas:RemoveDrawn(owner, key)
	if pendingAreas[owner] then pendingAreas[owner][key] = nil end
	if pendingSpots[owner] then pendingSpots[owner][key] = nil end
	if areaUnits[owner] then areaUnits[owner][key] = nil end
	if groundFollowers[owner] then groundFollowers[owner][key] = nil end
	local auras = auraAreas[owner]
	if auras then
		auras[key] = nil
		if not next(auras) then auraAreas[owner] = nil end -- (allowed while onAuraGone iterates)
	end
	local areas = unitAreas[owner]
	if not areas or not areas[key] then return end
	self:CancelScheduledEvent(timerId(owner, key))
	removeModel(areas[key])
	areas[key] = nil
end

function BigWigsAreas:Remove(owner, key)
	if keptAreas[owner] then keptAreas[owner][key] = nil end
	self:RemoveDrawn(owner, key)
end

-- Mobs followed by name (Dream Fog clouds): owner -> key -> { name, spec, guids }.
-- About once a second the mobs of that name around are listed (DucielPerf), each new
-- one gets the shape attached to it and the ones gone lose theirs. With `belowHp`
-- (Firesworn), only the mobs at or under that health % count, and the list is made
-- every scan (POLL) so the shape shows as soon as one gets there.
local trackedMobs = {}
local seenMobs = {} -- scratch: the mobs found this update

function BigWigsAreas:TrackMobs(owner, key, name, spec, belowHp)
	if not key or not name or not spec then return end
	trackedMobs[owner] = trackedMobs[owner] or {}
	self:UntrackMobs(owner, key)
	trackedMobs[owner][key] = { name = name, spec = spec, guids = {}, belowHp = belowHp }
end

-- what a module keeps drawn and the mobs it follows (for Reload.lua): key -> { who, spec }, key -> { name, spec, belowHp }
function BigWigsAreas:Of(owner)
	return keptAreas[owner], trackedMobs[owner]
end

-- the mob's health in %, or nil when it can't be read
local function healthPct(guid)
	local ok, hp = pcall(UnitHealth, guid)
	local okMax, maxHp = pcall(UnitHealthMax, guid)
	if not (ok and okMax and hp and maxHp and maxHp > 0) then return nil end
	return hp / maxHp * 100
end

function BigWigsAreas:UntrackMobs(owner, key)
	local list = trackedMobs[owner]
	local t = list and list[key]
	if not t then return end
	for guid in pairs(t.guids) do self:Remove(owner, t.guids[guid]) end
	list[key] = nil
end

-- is this area drawn, or waiting for its unit / for a frame with spawn budget left?
local function areaIsUp(owner, key)
	return (unitAreas[owner] and unitAreas[owner][key])
		or (pendingAreas[owner] and pendingAreas[owner][key])
end

-- A followed mob missing from this scan's list: does its shape go? Only when that
-- mob itself is dead or out of sight (UnitIsDeadOrGhost / UnitExists on its GUID),
-- or, with `belowHp`, healed back over it (or its health can't be read). One scan
-- can miss a mob that is still there (e.g. the creature list read while another of
-- them dies), and its shape then went along with the dead one's (reported on Garr:
-- every Firesworn's Eruption circle went when one was killed). A Dream Fog cloud,
-- whose UnitExists is false, still goes as soon as the scan misses it, as before.
local function trackedMobGone(guid, belowHp)
	if unitState(guid) then return true end
	if belowHp then
		local pct = healthPct(guid)
		if not pct or pct <= 0 or pct > belowHp then return true end
	end
	return false
end

-- `hpOnly`: the update of every scan, for the belowHp tracks only
local function updateTrackedMobs(hpOnly)
	local self = BigWigsAreas
	if not next(trackedMobs) or not self:CanDraw() then return end
	for owner, list in pairs(trackedMobs) do
		for key, t in pairs(list) do
			if t.belowHp or not hpOnly then
			local found = self:FindNearbyCreatures(t.name, 100, nil, SNAPSHOT_SLOW)
			for g in pairs(seenMobs) do seenMobs[g] = nil end
			local now = seenMobs
			for _, guid in ipairs(found) do
				local pct = t.belowHp and healthPct(guid)
				if not t.belowHp or (pct and pct <= t.belowHp and pct > 0) then
					now[guid] = true
				end
				if now[guid] then
					local areaKey = t.guids[guid]
					if not areaKey then
						areaKey = key .. guid -- the area's key, made once per mob
						t.guids[guid] = areaKey
					end
					-- Drawn when new, and again whenever its area is neither up nor
					-- waiting: the DLL refused the shape, the pending draw ran out, or
					-- removeAreasOfDeadUnits dropped it while the mob was out of sight for
					-- a moment. A moving cloud never got another shape once its first
					-- one was lost.
					if not areaIsUp(owner, areaKey) then
						self:Draw(owner, areaKey, guid, t.spec, nil, true)
					end
				end
			end
			-- each mob's own shape goes with that mob only (see trackedMobGone)
			for guid, areaKey in pairs(t.guids) do
				if not now[guid] and trackedMobGone(guid, t.belowHp) then
					self:Remove(owner, areaKey)
					t.guids[guid] = nil
				end
			end
			end
		end
	end
end

-- Every area of `owner` goes. With `keepAuras` (the end of its fight, from the
-- module's Disengage: boss killed, trash mob dead, wipe, module turned off), the
-- areas that show a debuff on a player (spec.aura) stay: the debuff, and the danger
-- around the player, outlive the mob that put it (Alchemist's Fire when the Blackwing
-- Alchemists die, Living Bomb when Geddon dies). They go when the debuff fades
-- (onAuraGone), the player dies or goes out of sight (removeAreasOfDeadUnits), or
-- their duration ends (DEBUFF_KEPT_MAX s after the fight at most). Everything else (shapes on
-- the boss, Keep, followed mobs, spots) goes at once, as before.
function BigWigsAreas:RemoveOwner(owner, keepAuras)
	keptAreas[owner] = nil
	pendingSpots[owner] = nil
	trackedMobs[owner] = nil
	-- debuff draws still waiting for their player (out of sight, or no spawn budget
	-- left this frame) keep waiting
	local pending = pendingAreas[owner]
	if pending then
		for key, p in pairs(pending) do
			if keepAuras and p.spec.aura and p.hasEnd and not p.trust then
				if not p.orphan then p.expires = math.min(p.expires, GetTime() + BigWigs.DEBUFF_KEPT_MAX) end
				p.orphan = true
			else
				pending[key] = nil
			end
		end
		if not next(pending) then pendingAreas[owner] = nil end
	end
	local areas = unitAreas[owner]
	if not areas then return end
	local auras = auraAreas[owner]
	local now = GetTime()
	for key in pairs(areas) do
		local a = keepAuras and auras and auras[key]
		if a then
			if not a.orphan then
				a.orphan = true
				local last = now + BigWigs.DEBUFF_KEPT_MAX
				if not a.ends or a.ends > last then
					a.ends = last -- (the same id: replaces the timer of its duration)
					self:ScheduleEvent(timerId(owner, key), self.Remove, BigWigs.DEBUFF_KEPT_MAX, self, owner, key)
				end
				logOrphan(string.format("kept %s (%s) of %s on %s at its fight's end, %.1f s left",
					tostring(a.aura), key, ownerName(owner), tostring(a.name), a.ends - now))
			end
		else
			self:Remove(owner, key) -- (clears areas[key]: allowed while iterating)
		end
	end
	if not next(areas) then
		unitAreas[owner] = nil
		areaUnits[owner] = nil
		groundFollowers[owner] = nil
		auraAreas[owner] = nil
	end
end

-- "X fades from Y." / "X fades from you.": the client's own strings when they are
-- plain "%s" ones, else the English ones
local function fadePattern(fmt, fallback)
	if type(fmt) ~= "string" or string.find(fmt, "%%%d") then fmt = fallback end
	fmt = string.gsub(fmt, "([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1")
	fmt = string.gsub(fmt, "%%s", "(.+)")
	return "^" .. fmt .. "$"
end
local FADE_SELF = fadePattern(AURAREMOVEDSELF, "%s fades from you.")
local FADE_OTHER = fadePattern(AURAREMOVEDOTHER, "%s fades from %s.")

-- the aura and the unit of such a line, or nil (also for PlayerDebuffs.lua)
local function parseAuraGone(msg)
	if type(msg) ~= "string" then return nil end
	local _, _, aura = string.find(msg, FADE_SELF)
	if aura then return aura, UnitName("player") end
	local _, _, otherAura, name = string.find(msg, FADE_OTHER)
	return otherAura, name
end
BigWigsAreas.ParseAuraGone = parseAuraGone

-- A debuff faded: the areas kept after their fight for it on that player go. (While
-- its fight runs, a module removes its own areas: only the kept ones are looked at.)
local function onAuraGone(msg)
	if not next(auraAreas) and not next(pendingAreas) then return end
	local aura, name = parseAuraGone(msg)
	if not aura then return end
	local self = BigWigsAreas
	for owner, list in pairs(auraAreas) do
		for key, a in pairs(list) do
			if a.orphan and a.aura == aura and a.name == name then
				logOrphan(string.format("removed %s (%s) of %s on %s: faded", aura, key, ownerName(owner), tostring(name)))
				self:Remove(owner, key) -- (clears list[key]: allowed while iterating)
			end
		end
	end
	for owner, list in pairs(pendingAreas) do
		for key, p in pairs(list) do
			if p.orphan and p.spec.aura == aura and p.who == name then
				list[key] = nil
			end
		end
	end
end

local fadeWatcher = CreateFrame("Frame")
fadeWatcher:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF")
fadeWatcher:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY")
fadeWatcher:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER")
fadeWatcher:SetScript("OnEvent", function() onAuraGone(arg1) end)

-- Every scan: an area whose unit died or despawned goes at once. A Keep() area
-- comes back when its unit is alive and in sight again.
local function removeAreasOfDeadUnits()
	if not next(areaUnits) then return end
	local self = BigWigsAreas
	for owner, list in pairs(areaUnits) do
		for key, unit in pairs(list) do
			local state = unitState(unit)
			if state then
				local a = auraAreas[owner] and auraAreas[owner][key]
				if a and a.orphan then
					logOrphan(string.format("removed %s (%s) of %s on %s: %s", tostring(a.aura), key,
						ownerName(owner), tostring(a.name), state))
				end
				self:RemoveDrawn(owner, key) -- clears list[key] (allowed while iterating)
			end
		end
		if not next(list) then areaUnits[owner] = nil end
	end
end

-- (the areas kept after their fight too: their timers stop with the plugin)
function BigWigsAreas:OnDisable()
	self:RemoveAll()
end

function BigWigsAreas:RemoveAll()
	for owner in pairs(keptAreas) do
		keptAreas[owner] = nil
	end
	for owner in pairs(pendingAreas) do
		pendingAreas[owner] = nil
	end
	for owner in pairs(pendingSpots) do
		pendingSpots[owner] = nil
	end
	for owner in pairs(trackedMobs) do
		trackedMobs[owner] = nil
	end
	self:ClearCleaves()
	self:ClearCasts()
	for owner in pairs(unitAreas) do
		self:RemoveOwner(owner) -- (no keepAuras: the areas kept after their fight go too)
	end
	for owner in pairs(auraAreas) do
		auraAreas[owner] = nil
	end
	self:ClearGround()
end

-- for the next files of the plugin
shared.unitAreas = unitAreas
shared.pendingAreas = pendingAreas
shared.pendingSpots = pendingSpots
shared.auraAreas = auraAreas
shared.orphanLog = orphanLog
shared.ownerName = ownerName
shared.updateGroundFollowers = updateGroundFollowers
shared.trackedMobs = trackedMobs
shared.areaIsUp = areaIsUp
shared.updateTrackedMobs = updateTrackedMobs
shared.removeAreasOfDeadUnits = removeAreasOfDeadUnits
