assert(BigWigs, "BigWigs not found!")

-- Areas plugin: the areas on the ground: spells told by the server, Onyxia's breath, traps and
-- devices. A new ground spell is a line in groundSpells. See Areas.lua.

local shared = BigWigsAreas.shared
local currentZone, K10_ZONES, RANGE, defaultFill = shared.currentZone, shared.K10_ZONES, shared.RANGE, shared.defaultFill
local defaultEdge, hasGroundDll, safe, removeModel = shared.defaultEdge, shared.hasGroundDll, shared.safe, shared.removeModel
local spawnBusy, spawnSafe = shared.spawnBusy, shared.spawnSafe
local friendlyMob, resolveTarget = shared.friendlyMob, shared.resolveTarget

------------------------------
--   Ground areas (server)  --
------------------------------
-- spellId -> colour and the zones where it is watched.
-- Radius and position come from the server (DP_GetAreaEffects).
local groundSpells = {
	-- Blackwing Lair: Blackwing Warlock (patch-O "RoF Alert")
	-- and Onyxia's Lair: Onyxian Hatcher (patch-O "RoF Alert"; ~75 casts per run)
	[19717] = { name = "Rain of Fire", r = 1, g = 0.4, b = 0, zones = { "Blackwing Lair", "Onyxia's Lair" } },
	-- Molten Core: left where a Living Bomb went off (5 yd, 60 s)
	[44060] = { name = "Molten Ground", r = 1, g = 0.2, b = 0, zones = { "Molten Core" } },
	-- Black Morass: Echo of the Lich King during Time-Lord Epochronos (8 yd)
	[11433] = { name = "Death & Decay", r = 0.4, g = 1, b = 0.2, zones = { "The Black Morass" } },
	-- Blackwing Lair: Death Talon Hatcher and Blackwing Spellbinder; the fire left
	-- after the hit (5 yd, ticks every 2 s for 8 s)
	[22275] = { name = "Flamestrike", r = 1, g = 0.35, b = 0, zones = { "Blackwing Lair" } },
	-- Blackwing Lair: Ezzel Darkbrewer throws two at a time (10 yd, ticks every 1 s, ~5 s)
	[30195] = { name = "Acid Bomb", r = 0.4, g = 1, b = 0.1, zones = { "Blackwing Lair" } },
	-- Blackwing Lair: Ezzel Darkbrewer (10 yd)
	[37099] = { name = "Earthquake", r = 0.7, g = 0.5, b = 0.2, zones = { "Blackwing Lair" } },

	-- Zul'Gurub (8 yd unless noted; ids and casters from Chronicle logs)
	-- High Priest Venoxis
	[23861] = { name = "Poison Cloud", r = 0.4, g = 1, b = 0.1, zones = { "Zul'Gurub" } },
	-- Son of Hakkar, left where it dies
	[24320] = { name = "Poisonous Blood", r = 0.4, g = 1, b = 0.1, zones = { "Zul'Gurub" } },
	-- Hakkari Shadow Hunter trash (0.5 s cast, then 6 s)
	[22908] = { name = "Volley", r = 0.8, g = 0.8, b = 0.8, zones = { "Zul'Gurub" } },
	-- Voodoo Slave trash; also Ostarius' Defense Sentries (Tanaris): 8 yd, 10 s, seen in the
	-- recording of his kill of 26 Dec 2026
	[24669] = { name = "Rain of Fire", r = 1, g = 0.4, b = 0, zones = { "Zul'Gurub", "Tanaris" } },
	-- Mad Servant (Hazza'rah, Edge of Madness): the fire after the hit (5 yd)
	[24612] = { name = "Flamestrike (Mad Servant)", r = 1, g = 0.35, b = 0, zones = { "Zul'Gurub" } },

	-- Karazhan, 10-player halls
	-- Grizikil (3 s cast, 20 yd)
	[57093] = { name = "Grellkin Rain of Fire", r = 1, g = 0.4, b = 0, zones = K10_ZONES },
	-- Grellkin Primalist trash (3 s cast, then 16 s)
	[57088] = { name = "Lightning Storm", r = 0.3, g = 0.6, b = 1, zones = K10_ZONES },

	-- World bosses (Spell.dbc only, but Ostarius: no combat log of these fights yet)
	-- Azuregos (Azshara): Manastorm, 8 yd
	[21097] = { name = "Manastorm", r = 0.5, g = 0.4, b = 1, zones = { "Azshara" } },
	-- Ostarius' Defense Sentries (Tanaris): 10 yd, 10 s, same recording. Neither he nor they cast
	-- the Blizzards patch-O drew for him (51180, 57657).
	[21367] = { name = "Blizzard (Ostarius)", r = 0.4, g = 0.7, b = 1, zones = { "Tanaris" } },
	-- Taerar (Emerald Dragons' zones): Poison Cloud, 10 yd
	[24840] = { name = "Poison Cloud (Taerar)", r = 0.4, g = 1, b = 0.1,
	            zones = { "Ashenvale", "Duskwood", "The Hinterlands", "Feralas" } },

	-- Molten Core: Sorcerer-Thane Thaurissan's Rune of Power on the ground (8 yd)
	[52724] = { name = "Rune of Power (Thaurissan)", r = 0.6, g = 0.4, b = 1, zones = { "Molten Core" } },
	[52729] = { name = "Rune of Power (Thaurissan)", r = 0.6, g = 0.4, b = 1, zones = { "Molten Core" } },
}

-- Onyxia's Deep Breath: at the instant she starts flying, the server places 12 "Heated
-- Ground" areas (22191-22202). They are in the egg pits, at the same 12 places whatever her
-- line (19 breaths in 7 DucielReplay recordings, Dec 2026): drawn like the other ground
-- areas, and they tell that the fire is on (4.0-4.1 s), never where it goes. Where: the line
-- from the spot she hovers at (breathSpots). Width of the band: 16 breaths in the logs
-- hit players 15-35 yd either side of the line (none closer: they stand clear of it);
-- the Breath hits (18584-18595) of 4 more, measured against her own flight path with
-- positions interpolated, stay within 29 yd. So 36 yd either side (20 was too narrow
-- in game, 40 wider than any hit).
local breathPathSpells = {}
for id = 22191, 22202 do
	groundSpells[id] = { name = "Heated Ground", r = 1, g = 0.3, b = 0, zones = { "Onyxia's Lair" } }
	breathPathSpells[id] = true
end
local BREATH_HALF_WIDTH = 36
-- The fire carries on past both ends of her line. Behind where she starts: those 4 breaths
-- hit players up to 15.5 yd back, so 18. Past the far end: seen going much further in game,
-- not measurable (the logs follow her, not the fire), so 30. The DLL takes 100 at most.
local BREATH_BACK = 18
local BREATH_AHEAD = 30
-- From her "takes in a deep breath" emote (BigWigsAreas:DeepBreathCast, called by the
-- Onyxia module) the band is red: the fire comes 4.95-4.98 s later and its Heated Ground lasts
-- 4.0-4.1 s. Red until that is gone, or for BREATH_CAST + BREATH_FIRE if it is never seen;
-- the Heated Ground alone, without the emote, turns it red too.
local BREATH_CAST = 5
local BREATH_FIRE = 4.1
-- Diagonal warning stripes (DucielPerf 0.9.63; older DLLs ignore them and draw the
-- plain fill): 3 yd stripes every 10 yd, to pick the band out on the lair's floor.
local breathBand = { shape = "rect", r = 1, g = 0.15, b = 0, fill = 0.25, edge = 0.9,
                     stripes = 3, stripeGap = 7, stripeAngle = 45 }

-- Deep Breath prediction. In phase 2 Onyxia hovers at fixed spots, and from each
-- spot her breath always follows the same line (24 breaths in the Onyxia logs,
-- Oct 22 - Nov 19). While she hovers at a spot, a faint band shows where a breath
-- from there would go; it moves with her and turns red when she really breathes.
-- Coordinates as logged by Chronicle; the DLL's x/y may be swapped, so both orders
-- are tried (see breathSpotAt).
local breathSpots = {
	{ 22.9, -217.2, -53.0, -214.3 },
	{ -31.5, -250.1, -33.6, -182.7 },
	{ -33.6, -182.7, -31.5, -250.1 },
	{ 6.9, -180.2, -51.6, -230.0 },
	{ -63.5, -240.1, -4.1, -189.6 },
	{ 10.2, -247.9, -48.2, -197.6 },
	{ -58.3, -189.0, -0.1, -239.0 },
	-- seen from the Nov 4-Dec 3 logs (13 breaths, ~750 hover samples): she hovers at
	-- (-65.8, -213.8), not at the (-55.8, -214.2) first inferred from the end of the
	-- first spot's line, 10 yd off and outside SPOT_RANGE: no band from this spot.
	-- She flies on to the first spot (22.9, -217.2); the line end is 13 yd short of
	-- it, like the 7 other lines end 13-16 yd short of her next spot.
	{ -65.8, -213.8, 10.1, -217.1 },
}
local SPOT_RANGE = 5          -- yards from a spot to count as hovering there
local SPOT_MEMORY = 2         -- s: the spot she has just left is still the breath's when its fire is seen
local FLYING_ABOVE = -75      -- her height: ~-86 on the ground, ~-65 hovering
local BREATH_FLOOR_Z = -86
-- the same stripes, faint, and a dashed edge to tell it from the real breath
local breathPredict = { shape = "rect", r = 1, g = 0.55, b = 0.1, fill = 0.07, edge = 0.35,
                        stripes = 3, stripeGap = 7, stripeAngle = 45, dash = 3, dashGap = 2 }

------------------------------
--   Game object areas      --
------------------------------
-- Traps and devices with a fixed area while they are armed (DucielPerf 0.9.59+,
-- DP_ScanGameObjects). entry -> { zone, radius, armed state, colour }.
-- Blackwing Lair's Suppression Devices (server script go_engin_suppression):
-- armed = GO_STATE_READY (1); every 6 s an armed device slows every player within
-- 15 yd of it (the script's own distance, not the spell's 20 yd radius). A rogue's
-- disarm sets GO_STATE_ACTIVE (0); it re-arms with a 1 in 5 chance every 6 s, and
-- they all stay off once Broodlord Lashlayer is dead. A light circle while armed.
local goAreas = {
	[179784] = { zone = "Blackwing Lair", radius = 15, armed = 1,
	             spec = { shape = "circle", radius = 15, r = 0.6, g = 0.4, b = 1, fill = 0.07, edge = 0.5 } },
	-- Ostarius' Debilitating Devices (Tanaris, from 50% to 30% and from 15%, up to 30): every 2 s
	-- Piercing Cold (57003) on whoever is within 10 yd and not stealthed (server script
	-- go_uldum_suppression, recording of 26 Dec 2026). From edge to edge, so 10.8 yd between
	-- centers: hit at 10.4, not at 11.2 in game. Disarmed: state 0, gone 3 s later. One outline
	-- for all those that touch.
	[3000271] = { zone = "Tanaris", radius = 10.8, armed = 1,
	              spec = { shape = "circle", radius = 10.8, r = 0.3, g = 1, b = 0.5, fill = 0.06, edge = 0.6, merge = "ostarius" } },
}
local goFilter = {}
for entry in pairs(goAreas) do goFilter[entry] = true end
local goScanOut = {}   -- filled by DP_ScanGameObjects, entries reused
local goDrawn = {}     -- object guid -> model id
local goSeen = {}      -- scratch: armed objects this scan

local function clearGameObjectAreas()
	for guid, id in pairs(goDrawn) do
		removeModel(id)
		goDrawn[guid] = nil
	end
end

local function scanGameObjects()
	local self = BigWigsAreas
	self.objectsWait = nil
	if type(DP_ScanGameObjects) ~= "function" or type(DP_SpawnGroundShape) ~= "function" then return end
	local zone = currentZone()
	local wanted = self.db and self.db.profile.draw and self.db.profile.ground and self:CanDraw()
	if wanted then
		wanted = false
		for _, info in pairs(goAreas) do
			if info.zone == zone then wanted = true end
		end
	end
	if not wanted then
		if next(goDrawn) then clearGameObjectAreas() end
		return
	end
	local ok, n = pcall(DP_ScanGameObjects, goScanOut, 100, goFilter)
	if not ok or type(n) ~= "number" then return end
	for g in pairs(goSeen) do goSeen[g] = nil end
	for i = 1, n do
		local o = goScanOut[i]
		local info = o and goAreas[o.entry]
		if info and info.zone == zone and o.state == info.armed and o.guid then
			goSeen[o.guid] = true
			if not goDrawn[o.guid] and spawnBusy() then
				self.objectsWait = true -- next frame
			elseif not goDrawn[o.guid] then
				goDrawn[o.guid] = spawnSafe(DP_SpawnGroundShape, info.spec, o.x, o.y, o.z) or false
			end
		end
	end
	for guid, id in pairs(goDrawn) do
		if not goSeen[guid] then
			if id then removeModel(id) end
			goDrawn[guid] = nil
		end
	end
end

------------------------------
--      Ground scanner      --
------------------------------

local drawnGround = {} -- area guid -> model id (false: spawn failed, don't retry)
local watchedZones = {}
for _, info in pairs(groundSpells) do
	for _, zone in ipairs(info.zones) do watchedZones[zone] = true end
end

-- Deep Breath band, faint or red (one table: a file has 200 local variables at most)
local breath = {
	key = nil, id = nil,      -- the spot it is drawn for (see drawBreath) and its model
	castAt = nil,             -- GetTime() of the emote, until that breath is over
	fire = false,             -- is the breath's Heated Ground there (last scan)?
	burning = false,          -- was it there at the last updateBreath?
	spot = nil, swap = 0, spotAt = nil, -- the last spot she was seen hovering at, and when
	boss = nil,               -- her GUID, once found
}

local function clearBreath()
	if breath.id then removeModel(breath.id) end
	breath.key, breath.id = nil, nil
end

local stopAreaCalls -- (with the ground scanner, below)

function BigWigsAreas:ClearGround()
	stopAreaCalls() -- the next scan asks again, and is told of every area still there
	for guid, id in pairs(drawnGround) do
		if id then removeModel(id) end
		drawnGround[guid] = nil
	end
	clearBreath()
	breath.castAt, breath.fire, breath.burning, breath.spot = nil, false, false, nil
	clearGameObjectAreas()
end

-- one spot's line: x, y of her spot, then of the line's end (swap: the DLL's order)
local function breathLine(i, swap)
	local s = breathSpots[i]
	if swap == 1 then return s[2], s[1], s[4], s[3] end
	return s[1], s[2], s[3], s[4]
end

-- the spot at x, y: its number and swap, or nil
local function breathSpotAt(x, y)
	for i = 1, table.getn(breathSpots) do
		for swap = 0, 1 do
			local sx, sy = breathLine(i, swap)
			local dx, dy = x - sx, y - sy
			if dx * dx + dy * dy <= SPOT_RANGE * SPOT_RANGE then return i, swap end
		end
	end
	return nil
end

local function drawBreath(i, swap, red)
	local key = (i * 2 + swap) * 2 + (red and 1 or 0)
	if breath.key == key then return end
	clearBreath()
	local sx, sy, ex, ey = breathLine(i, swap)
	local spec = {}
	for k, v in pairs(red and breathBand or breathPredict) do spec[k] = v end
	spec.length = math.min(math.sqrt((ex - sx) * (ex - sx) + (ey - sy) * (ey - sy)) + BREATH_AHEAD, 100)
	spec.back = BREATH_BACK
	spec.width = BREATH_HALF_WIDTH * 2
	breath.id = spawnSafe(DP_SpawnGroundShape, spec, sx, sy, BREATH_FLOOR_Z, math.atan2(ey - sy, ex - sx))
	if breath.id then breath.key = key end -- (refused by the DLL: tried again at the next scan)
end

-- Called every scan in Onyxia's Lair. The band is faint while she hovers, and red from the
-- emote or the first Heated Ground to the end of the fire: then it stays on the line she
-- breathes along, whatever her place.
local function updateBreath()
	if type(DP_UnitWorldPosition) ~= "function" then return end
	local now = GetTime()
	if breath.fire then
		breath.burning = true
	elseif breath.burning or (breath.castAt and now - breath.castAt >= BREATH_CAST + BREATH_FIRE) then
		breath.burning, breath.castAt = false, nil -- the breath is over
		clearBreath()
	end
	local red = breath.burning or breath.castAt ~= nil
	if red and breath.key and math.mod(breath.key, 2) == 1 then return end

	-- (by her GUID once found: by name, the targets of the whole raid are read each time)
	local onyxia = breath.boss and resolveTarget(breath.boss) or resolveTarget("Onyxia")
	breath.boss = onyxia
	local ok, x, y, z
	if onyxia then ok, x, y, z = pcall(DP_UnitWorldPosition, onyxia) end
	if ok and x and y and z and z >= FLYING_ABOVE then
		local i, swap = breathSpotAt(x, y)
		if i then breath.spot, breath.swap, breath.spotAt = i, swap, now end
		if i and not red then drawBreath(i, swap, false) end
		if not i and not red then clearBreath() end -- flying between spots
	elseif onyxia then
		breath.spot = nil -- on the ground (phases 1 and 3)
		clearBreath()
	end
	-- (nobody targets her right now: what is drawn stays, and is the line of a breath)
	if red and breath.spot and (breath.key or now - breath.spotAt <= SPOT_MEMORY) then
		drawBreath(breath.spot, breath.swap, true)
	end
end

local scanSerial = 0
local seenGround = {}   -- area guid -> scanSerial of the last scan that saw it
local scanOut = {}      -- filled by DP_ScanAreaEffects, entries reused scan after scan
local groundFilter = nil -- spell id -> true, the ground spells watched (made at the first scan)

-- spell id -> radius -> spec: made once, not for every new area
local groundSpecs = {}
local function groundSpec(spellId, info, radius)
	local byRadius = groundSpecs[spellId]
	if not byRadius then
		byRadius = {}
		groundSpecs[spellId] = byRadius
	end
	local spec = byRadius[radius]
	if not spec then
		spec = { shape = "circle", radius = radius, r = info.r, g = info.g, b = info.b,
		         fill = info.fill or defaultFill, edge = info.edge or defaultEdge }
		byRadius[radius] = spec
	end
	return spec
end

local function makeGroundFilter()
	if groundFilter then return end
	groundFilter = {}
	for id in pairs(groundSpells) do groundFilter[id] = true end
end

-- Draws an area not drawn yet. Returns true when it has to wait (spawn budget spent).
local function drawGroundArea(guid, spellId, caster, radius, x, y, z)
	if drawnGround[guid] ~= nil then return false end
	if friendlyMob(caster) then
		-- left by an enslaved mob (a Mad Servant's Flamestrike): not drawn
		drawnGround[guid] = false
	elseif spawnBusy() then
		return true
	else
		drawnGround[guid] = spawnSafe(DP_SpawnGroundShape, groundSpec(spellId, groundSpells[spellId], radius or 5),
		                              x, y, z) or false
	end
	return false
end

-- Areas told by the DLL as they come and go (DP_SetAreaCallback, DucielPerf after 1.2): drawn
-- and removed in that same frame. The scans below go on as a check, once a second instead of
-- four times: an area not told is drawn all the same, one gone without a word is removed.
-- When the calls and the scan still disagree on an area AREA_DOUBT s later, the calls are
-- not enough (never seen so far, but not tried in a raid yet): the scans go back to four a
-- second until the next /reload, and the calls that do come still help.
-- /bwareasdebug shows it.
local AREA_DOUBT = 0.5
local AREA_CALL_RANGE = 500 -- yards: the calls have no range, the check has to see as far
local GONE_TRUST = 3        -- s
local areaCalls = { on = false, tried = false, missed = nil, told = 0, gone = 0 }
local toldAreas = {}  -- area guid -> true: told, not gone since
local goneAreas = {}  -- area guid -> GetTime() when told gone (see toldGone)
local doubtAreas = {} -- area guid -> GetTime() when calls and scan first disagreed on it
shared.groundScanAt = nil -- GetTime() of a scan wanted before the next check

-- The client may list an area a little after it was told gone: not drawn again from a scan.
-- Not for ever, in case it came back and nothing told it.
local function toldGone(guid, now)
	local at = goneAreas[guid]
	return at and now - at < GONE_TRUST
end

local function onAreaCall(what, guid, spellId, caster, radius, x, y, z)
	if not areaCalls.on or not guid or not groundSpells[spellId] then return end
	if what == "add" then
		areaCalls.told = areaCalls.told + 1
		toldAreas[guid], goneAreas[guid], doubtAreas[guid] = true, nil, nil
		if x and y and z and drawGroundArea(guid, spellId, caster, radius, x, y, z) then
			shared.groundScanAt = GetTime() -- drawn by the scan of the next frame with budget left
		end
	elseif what == "remove" then
		areaCalls.gone = areaCalls.gone + 1
		toldAreas[guid], goneAreas[guid], doubtAreas[guid] = nil, GetTime(), nil
		if drawnGround[guid] then removeModel(drawnGround[guid]) end
		drawnGround[guid] = nil
	end
	-- Onyxia's breath starts or ends: the scan of this frame turns the band red or removes it
	if breathPathSpells[spellId] then shared.groundScanAt = GetTime() end
end

local function areaCall(a1, a2, a3, a4, a5, a6, a7, a8)
	pcall(onAreaCall, a1, a2, a3, a4, a5, a6, a7, a8)
end

local function startAreaCalls()
	if areaCalls.tried then return end
	if type(DP_SetAreaCallback) ~= "function" or type(DP_RemoveAreaCallback) ~= "function"
	   or type(DP_ScanAreaEffects) ~= "function" then return end
	areaCalls.tried = true
	makeGroundFilter()
	local ok, done = pcall(DP_SetAreaCallback, areaCall, groundFilter)
	areaCalls.on = ok and done and true or false
end

stopAreaCalls = function()
	if areaCalls.on and type(DP_RemoveAreaCallback) == "function" then pcall(DP_RemoveAreaCallback, areaCall) end
	areaCalls.on, areaCalls.tried, shared.groundScanAt = false, false, nil
	for guid in pairs(toldAreas) do toldAreas[guid] = nil end
	for guid in pairs(goneAreas) do goneAreas[guid] = nil end
	for guid in pairs(doubtAreas) do doubtAreas[guid] = nil end
end

-- after a scan: do the calls and the scan know the same areas?
local function checkAreaCalls()
	local now = GetTime()
	for guid, serial in pairs(seenGround) do
		if serial == scanSerial and not toldAreas[guid] and not toldGone(guid, now) then
			doubtAreas[guid] = doubtAreas[guid] or now
		end
	end
	for guid in pairs(toldAreas) do
		if seenGround[guid] ~= scanSerial then doubtAreas[guid] = doubtAreas[guid] or now end
	end
	for guid, since in pairs(doubtAreas) do
		local seen = seenGround[guid] == scanSerial
		if seen == (toldAreas[guid] or false) then
			doubtAreas[guid] = nil -- they agree again
		elseif now - since >= AREA_DOUBT and not areaCalls.missed then
			areaCalls.missed = (seen and "area never told: " or "area gone without a call: ") .. guid
		end
	end
	for guid in pairs(goneAreas) do
		if seenGround[guid] ~= scanSerial then goneAreas[guid] = nil end
	end
end

-- Onyxia starts casting Deep Breath (her emote): the band turns red at the next frame
function BigWigsAreas:DeepBreathCast()
	breath.castAt = GetTime()
	shared.groundScanAt = breath.castAt
end

-- every POLL s; `check`: the one of them in four that is the check scan of areaCalls
local function scanGround(check)
	local self = BigWigsAreas
	local now = GetTime()
	local wanted = shared.groundScanAt and now >= shared.groundScanAt
	if wanted then shared.groundScanAt = nil end
	if not (self.db and self.db.profile.draw and self.db.profile.ground) or not hasGroundDll() then
		if next(drawnGround) or areaCalls.tried then self:ClearGround() end
		return
	end
	local zone = currentZone()
	if not watchedZones[zone] then
		if next(drawnGround) or areaCalls.tried then self:ClearGround() end
		return
	end
	startAreaCalls()
	local inLair = zone == "Onyxia's Lair"
	if not wanted and areaCalls.on and not areaCalls.missed and not check then
		if inLair then updateBreath() end
		return
	end

	-- DP_ScanAreaEffects (newer DucielPerf) fills our own table, reusing its
	-- entries, with only the spells we watch; DP_GetAreaEffects builds a new
	-- table for every spell area around, 4 times a second
	local list, n
	if type(DP_ScanAreaEffects) == "function" then
		makeGroundFilter()
		local ok, count = pcall(DP_ScanAreaEffects, scanOut, areaCalls.on and AREA_CALL_RANGE or RANGE, groundFilter)
		if not ok or type(count) ~= "number" then return end
		list, n = scanOut, count
	else
		list = safe(DP_GetAreaEffects, RANGE)
		if type(list) ~= "table" then return end
		n = table.getn(list)
	end

	scanSerial = scanSerial + 1
	local fire = false
	for i = 1, n do
		local a = list[i]
		local info = a and groundSpells[a.spellId]
		if info and a.guid then
			seenGround[a.guid] = scanSerial
			local gone = toldGone(a.guid, now)
			if not gone and breathPathSpells[a.spellId] then fire = true end
			if not gone and drawGroundArea(a.guid, a.spellId, a.caster, a.radius, a.x, a.y, a.z) and areaCalls.on then
				shared.groundScanAt = now -- (budget spent: next frame; without the calls, at the next scan)
			end
		end
	end
	for guid, id in pairs(drawnGround) do
		if seenGround[guid] ~= scanSerial then
			if id then removeModel(id) end
			drawnGround[guid] = nil
		end
	end
	if areaCalls.on then checkAreaCalls() end
	-- forget areas gone since (also those dropped by ClearGround)
	for guid, serial in pairs(seenGround) do
		if serial ~= scanSerial then seenGround[guid] = nil end
	end

	breath.fire = fire
	if inLair then updateBreath() end
end

-- for /bwareasdebug
function BigWigsAreas:AreaCallState()
	if type(DP_SetAreaCallback) ~= "function" then return "not in this DLL: scanned 4 times a second" end
	if not areaCalls.on then return areaCalls.tried and "refused by the DLL" or "not asked here (no ground area watched in this zone, or the option is off)" end
	return string.format("on, %d areas told, %d told gone; %s", areaCalls.told, areaCalls.gone,
		areaCalls.missed and "scanned 4 times a second since a miss, " .. areaCalls.missed or "checked once a second")
end

-- for the next files of the plugin
shared.scanGameObjects = scanGameObjects
shared.scanGround = scanGround
