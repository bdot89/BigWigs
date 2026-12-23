assert(BigWigs, "BigWigs not found!")

-- Lines on the ground between two units: who is linked to whom, who a boss chases. Drawn by
-- DP_SpawnLine (DucielPerf newer than 1.4), which follows both units by itself. Without it, or
-- with Areas > Draw areas off, nothing is drawn and nothing fails.
--
-- Module API (see Core.lua):
--   self:DrawLine(key, a, b, spec [, duration])
--       a, b: a unit, a GUID or a name. One that is out of sight: the line waits for it
--       spec: DP_SpawnLine's fields (width, r, g, b, fill, edge, dash...), and
--         check: function(module): false when what the line shows is over (nil: can't tell).
--                Listened to once it has said true, or after CHECK_GRACE seconds
--       duration: seconds, then it goes
--     The same key again replaces the line; between the same two units it stays as it is.
--   self:RemoveLine(key)
-- A module with a "groundline" option draws none when it is off.
--
-- A wrong line is worse than none: it goes for good when one of its units dies, when its check
-- fails, at the end of its duration, when the fight ends (Disengage: victory, wipe, module off).

BigWigsGroundLines = {}
local G = BigWigsGroundLines

local POLL = 0.2
local CHECK_GRACE = 1

local lines = {} -- owner -> key -> { a, b, spec, dll, ends, since, id, unitA, unitB }
local frame = CreateFrame("Frame")
frame:Hide()

function G:CanDraw()
	return type(DP_SpawnLine) == "function" and type(DP_RemoveModel) == "function"
		and BigWigsAreas and BigWigsAreas.db and BigWigsAreas.db.profile.draw and true or false
end

local function wanted(owner)
	local profile = owner.db and owner.db.profile
	return G:CanDraw() and not (profile and profile.groundline == false)
end

local function erase(line)
	if line.id then pcall(DP_RemoveModel, line.id) end
	line.id = nil
end

local function exists(id)
	if type(DP_ModelExists) ~= "function" then return true end
	local ok, there = pcall(DP_ModelExists, id)
	return ok and there and true or false
end

-- draws it, moves it to other units, hides it; false: it is over
local function update(owner, line)
	local now = GetTime()
	if line.ends and now >= line.ends or not wanted(owner) then return false end
	local a, whyA = BigWigsAreas.ResolveTarget(line.a)
	local b, whyB = BigWigsAreas.ResolveTarget(line.b)
	if whyA == "dead" or whyB == "dead" then return false end
	if line.spec.check then
		local ok, answer = pcall(line.spec.check, owner)
		if ok and answer then
			line.checked = true
		elseif ok and answer == false and (line.checked or now - line.since >= CHECK_GRACE) then
			return false
		end
	end
	if not a or not b or a == b then
		erase(line)
		return true
	end
	if line.id and line.unitA == a and line.unitB == b and exists(line.id) then return true end
	erase(line)
	line.unitA, line.unitB = a, b
	local ok, id = pcall(DP_SpawnLine, a, b, line.dll)
	line.id = ok and id or nil
	return true
end

local function drop(owner, key)
	local list = lines[owner]
	if not list or not list[key] then return end
	erase(list[key])
	list[key] = nil
	if not next(list) then lines[owner] = nil end
	if not next(lines) then frame:Hide() end
end

function G:Draw(owner, key, a, b, spec, duration)
	if not a or not b or not wanted(owner) then
		drop(owner, key)
		return
	end
	local now = GetTime()
	local line = lines[owner] and lines[owner][key]
	if not line or line.a ~= a or line.b ~= b or line.spec ~= spec then
		drop(owner, key)
		-- (the DLL sees a death at once)
		local dll = { untilDeath = true }
		for field, value in pairs(spec) do
			if field ~= "check" then dll[field] = value end
		end
		line = { a = a, b = b, spec = spec, dll = dll, since = now }
		lines[owner] = lines[owner] or {}
		lines[owner][key] = line
		frame:Show()
	end
	line.ends = duration and now + duration or nil
	if not update(owner, line) then drop(owner, key) end
end

function G:Remove(owner, key)
	drop(owner, key)
end

function G:StopOwner(owner)
	for key in pairs(lines[owner] or {}) do drop(owner, key) end
end

-- the lines wanted, those given to the DLL (for the tests and /dump)
function G:Count()
	local all, drawn = 0, 0
	for _, list in pairs(lines) do
		for _, line in pairs(list) do
			all = all + 1
			if line.id then drawn = drawn + 1 end
		end
	end
	return all, drawn
end

frame.waited = 0
frame:SetScript("OnUpdate", function()
	frame.waited = frame.waited + arg1
	if frame.waited < POLL then return end
	frame.waited = 0
	for owner, list in pairs(lines) do
		for key, line in pairs(list) do
			if not update(owner, line) then drop(owner, key) end
		end
	end
end)
