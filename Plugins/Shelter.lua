assert(BigWigs, "BigWigs not found!")

-- Shelter
--
-- While a mob casts something that hits everyone in its line of sight, tells the player
-- whether they are sheltered from it or exposed, live, with the warning sign. Information
-- only. First user: Chromaggus's breaths (Raids/BWL/Chromaggus.lua).
--
-- The line of sight comes from the DucielPerf DLL 1.1 (DP_UnitLineOfSight, DP_LineOfSight:
-- head to head through walls, doors and objects, as the server tests it). Checked against
-- the server's own hits in Chromaggus's room on 2026-12-19: same answer up to 0.1 yard from
-- the edge of a wall when the client has the mob where the server has it. While the mob
-- moves the two can be 0.1 to 0.35 yard apart, and near an edge the answer is then wrong.
--
-- "Sheltered" said wrongly is worse than nothing, so it is only said when the line of sight
-- is also blocked from MOB_MARGIN yards each side of the mob to PLAYER_MARGIN yards each
-- side of the player, twice in a row. Anything else is "exposed", and an unknown line of
-- sight (no DLL, an older one, mob out of range...) shows nothing.
--
--   BigWigsShelter:Watch(module, mob, duration, spec)  -- mob: name, unit or GUID
--   BigWigsShelter:Stop(module)                        -- call it from the module's OnDisengage
--   BigWigsShelter:IsSheltered(guid)                   -- true, false, or nil when unknown
-- spec: { exposedIcon = icon, exposedText = text, shelteredText = text }; without exposedText
--   nothing is shown to an exposed player.

BigWigsShelter = {}

local PLAYER_MARGIN = 1
local MOB_MARGIN = 0.5
local INTERVAL = 0.2
local SHELTERED_ICON = "INV_Shield_06"
local EVENT = "BigWigsShelterCheck"

function BigWigsShelter:IsAvailable()
	return type(DP_UnitLineOfSight) == "function" and type(DP_LineOfSight) == "function"
		and type(DP_UnitWorldPosition) == "function"
end

function BigWigsShelter:IsSheltered(guid)
	if not guid or not self:IsAvailable() then return nil end
	local ok, visible = pcall(DP_UnitLineOfSight, guid, "player")
	if not ok or visible == nil then return nil end
	if visible then return false end

	local okMob, mx, my, mz, _, _, mh = pcall(DP_UnitWorldPosition, guid)
	local okMe, px, py, pz, _, _, ph = pcall(DP_UnitWorldPosition, "player")
	if not (okMob and okMe and mx and my and mz and mh and px and py and pz and ph) then return nil end
	local dx, dy = px - mx, py - my
	local dist = math.sqrt(dx * dx + dy * dy)
	if dist < 1 then return false end
	local sideX, sideY = -dy / dist, dx / dist
	for m = -1, 1 do
		for p = -1, 1 do
			local mobSide, mySide = m * MOB_MARGIN, p * PLAYER_MARGIN
			ok, visible = pcall(DP_LineOfSight,
				mx + sideX * mobSide, my + sideY * mobSide, mz + mh,
				px + sideX * mySide, py + sideY * mySide, pz + ph)
			if not ok or visible == nil then return nil end
			if visible then return false end
		end
	end
	return true
end

local function hideSign(module, watch)
	if watch.sign then
		module:RemoveWarningSign(watch.sign)
		watch.sign = nil
	end
end

function BigWigsShelter:Stop(module)
	local watch = module.shelterWatch
	if not watch then return end
	module.shelterWatch = nil
	module:CancelScheduledEvent(EVENT)
	hideSign(module, watch)
end

local function check(module)
	local watch = module.shelterWatch
	if not watch then return end
	local left = watch.endTime - GetTime()
	if left <= 0 or UnitIsDeadOrGhost("player") then
		BigWigsShelter:Stop(module)
		return
	end

	local guid = string.find(watch.mob, "^0[xX]") and watch.mob
		or BigWigsAreas and BigWigsAreas:FindNearbyCreature(watch.mob)
	local sheltered = BigWigsShelter:IsSheltered(guid)
	local confirmed = sheltered and watch.wasSheltered
	watch.wasSheltered = sheltered

	local icon, text
	if confirmed then
		icon, text = SHELTERED_ICON, watch.spec.shelteredText
	elseif sheltered ~= nil and watch.spec.exposedText then
		icon, text = watch.spec.exposedIcon, watch.spec.exposedText
	end
	if icon ~= watch.sign then hideSign(module, watch) end
	if icon then
		-- not forced: a sign that asks for an action (a hunter's "TRANQ NOW!") stays on top
		module:WarningSign(icon, left, false, text)
		watch.sign = icon
	end
end

function BigWigsShelter:Watch(module, mob, duration, spec)
	self:Stop(module)
	if not self:IsAvailable() then return end
	module.shelterWatch = { mob = mob, endTime = GetTime() + duration, spec = spec }
	module:ScheduleRepeatingEvent(EVENT, check, INTERVAL, module)
	check(module)
end
