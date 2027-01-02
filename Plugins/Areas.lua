assert(BigWigs, "BigWigs not found!")

-- Areas plugin
--
-- Draws danger areas in the world through the DucielPerf DLL
-- (https://git.duciel.dev/duciel/DucielPerf/wiki/Area-drawings), replacing
-- the danger-zone decals of patch-O.mpq.
--
-- Three kinds of drawing:
--   * Ground areas: spell areas the server sends (Rain of Fire...). They are
--     listed by spell id (AreasGround.lua) and drawn with their exact position and
--     radius while you are in one of their zones. No boss module code needed.
--   * Unit areas: a flat shape attached to a player or a mob, drawn by a boss
--     module when it detects the mechanic (Living Bomb, Inferno...).
--   * Spot areas: a shape laid over the ground at a fixed spot where a cast will
--     land (Flamestrike, Technician bombs), like the ground areas (DrawAt).
--
-- Nothing is drawn, and nothing errors, when the DLL (or its models module)
-- is missing: every DLL call is checked and protected.
--
-- Module API (see Core.lua):
--   self:DrawArea(key, unitOrGuidOrName, spec [, duration])
--   self:RemoveArea(key)
--   self:RemoveAreas()            -- every area this module drew (also done on disengage)
--   self:CanDrawAreas()
-- spec: { shape = "circle"|"cone"|"rect", radius, inner, angle, length, back, width,
--         r, g, b, fill, edge, turn, aura }   (turn: cones/rects turn with the unit)
--   aura = "Debuff Name": the area is around a player who has that debuff. It is not
--   removed with the module's other areas when the fight ends (boss or trash mob
--   killed, wipe) but when the debuff fades from that player, they die or go out of
--   sight, or its duration ends (see RemoveOwner).
--
-- This plugin is several files, as Lua 5.0 refuses a file with more than 200 local variables at once.
-- In their order of loading (BigWigs.toc):
--   AreasModule.lua    the module, its options, the DLL's functions, the spawn budget
--   AreasUnits.lua     units and creatures by token, GUID or name
--   AreasDrawing.lua   unit and spot areas: the module API above
--   AreasCleaves.lua   the cleave circles
--   AreasGround.lua    ground areas: spells (groundSpells), Onyxia's breath, devices
--   AreasCasts.lua     areas of casts (castSpells), first casts after a pull
--   Areas.lua          the scanner that runs them all, loading screens, /bwareasdebug
-- They share BigWigsAreas.shared. A value that is given another one after loading (not a table that
-- is only filled) has to be read there each time, never kept in a local of another file.

-- In case the game goes on with the list of files it read at its start (an update, then a /reload
-- only; not seen on a client with ClassicAPI): this file is then there without the others. No area, as
-- without the DLL, until the game is restarted.
if not BigWigsAreas then
	BigWigs:Print("This update adds files: restart the game (a /reload is not enough). No area is drawn until then.")
	return
end

local L = AceLibrary("AceLocale-2.2"):new("BigWigsAreas")
local shared = BigWigsAreas.shared
local realZone, POLL, hasDll = shared.realZone, shared.POLL, shared.hasDll
local scanHasNumbers, forgetSnapshot = shared.scanHasNumbers, shared.forgetSnapshot
local auraAreas, orphanLog, pendingAreas, ownerName = shared.auraAreas, shared.orphanLog, shared.pendingAreas, shared.ownerName
local updateGroundFollowers, trackedMobs, areaIsUp, updateTrackedMobs = shared.updateGroundFollowers, shared.trackedMobs, shared.areaIsUp, shared.updateTrackedMobs
local removeAreasOfDeadUnits = shared.removeAreasOfDeadUnits
local findCleavers, updateCleaves = shared.findCleavers, shared.updateCleaves
local scanGameObjects, scanGround = shared.scanGameObjects, shared.scanGround
local castSpells, expected, checkPulledMobs, checkPulls = shared.castSpells, shared.expected, shared.checkPulledMobs, shared.checkPulls

-- /bwareasdebug: what the mob tracking sees (names, guids, drawn or not), to find out
-- why a followed mob (Dream Fog) gets no shape. Stand near a cloud and run it.
local function debugPrint(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cff00ccffAreas:|r " .. msg)
end

function BigWigsAreas:Debug()
	local self = BigWigsAreas
	debugPrint("CanDraw " .. tostring(self.db and self:CanDraw()) .. ", draw " .. tostring(self.db and self.db.profile.draw)
		.. ", DP_ScanCreatures " .. type(DP_ScanCreatures) .. ", DP_GetNearbyCreatures " .. type(DP_GetNearbyCreatures)
		.. ", DP_AttachGroundShape " .. type(DP_AttachGroundShape) .. ", groundunits " .. tostring(self.db and self.db.profile.groundunits))
	debugPrint("ground areas told by the DLL: " .. self:AreaCallState())
	debugPrint("creatures told by " .. (scanHasNumbers() and "number and name" or "name only"))
	if type(DP_ScanCreatures) == "function" then
		local out = {}
		local ok, n = pcall(DP_ScanCreatures, out, 100)
		debugPrint("DP_ScanCreatures: ok " .. tostring(ok) .. ", n " .. tostring(n))
		if ok and type(n) == "number" and n > 0 and type(out[1]) == "table" then
			local fields = ""
			for k, v in pairs(out[1]) do fields = fields .. k .. "=" .. tostring(v) .. " " end
			debugPrint("first entry: " .. fields)
			local shown = 0
			for i = 1, n do
				local c = out[i]
				local name = c and (c.name or c.Name)
				if name and (string.find(string.lower(name), "fog") or string.find(string.lower(name), "dream") or string.find(string.lower(name), "cloud")) then
					debugPrint("  near: " .. tostring(name) .. " " .. tostring(c.guid))
					shown = shown + 1
				end
			end
			if shown == 0 then debugPrint("  no creature named like fog/dream/cloud in the " .. n .. " listed") end
		end
	end
	local now = GetTime()
	for spell, e in pairs(expected) do
		local name = castSpells[spell] and castSpells[spell].name or tostring(spell)
		debugPrint(string.format("expected %s on %s, asked %.1f s ago for %.1f s: %s%s", name, tostring(e.who),
			now - e.asked, e.untilT, tostring(e.state),
			e.castAt and string.format("; first cast %.1f s after the call", e.castAt - e.asked) or "; no cast seen since"))
	end
	-- areas showing a debuff on a player (spec.aura), and those kept after their fight
	local auraShown = false
	for owner, list in pairs(auraAreas) do
		for key, a in pairs(list) do
			auraShown = true
			debugPrint(string.format("debuff area %s on %s (%s, %s): %s, %s", tostring(a.aura), tostring(a.name), key,
				ownerName(owner), a.ends and string.format("ends in %.1f s", a.ends - now) or "no end",
				a.orphan and "kept after its fight" or "fight running"))
		end
	end
	for owner, list in pairs(pendingAreas) do
		for key, p in pairs(list) do
			if p.spec.aura then
				auraShown = true
				debugPrint(string.format("debuff area %s on %s (%s, %s): waiting for the player, gives up in %.1f s%s",
					tostring(p.spec.aura), tostring(p.who), key, ownerName(owner), p.expires - now,
					p.orphan and ", kept after its fight" or ""))
			end
		end
	end
	if not auraShown then debugPrint("no debuff area on a player") end
	for i = 1, table.getn(orphanLog) do
		debugPrint("  " .. orphanLog[i])
	end
	if not next(trackedMobs) then debugPrint("no mob tracked (no fight running, or the module's drawareas option is off)") end
	for owner, list in pairs(trackedMobs) do
		for key, t in pairs(list) do
			local found = self:FindNearbyCreatures(t.name, 100, nil, 0)
			debugPrint("tracking '" .. t.name .. "' (" .. key .. "): " .. table.getn(found) .. " found")
			for _, guid in ipairs(found) do
				local okE, exists = pcall(UnitExists, guid)
				local areaKey = t.guids[guid]
				debugPrint("  " .. guid .. " exists " .. tostring(okE and exists and true or false) .. ", area key " .. tostring(areaKey)
					.. ", up " .. tostring(areaKey and areaIsUp(owner, areaKey) and true or false))
			end
		end
	end
end

SLASH_BWAREASDEBUG1 = "/bwareasdebug"
SlashCmdList["BWAREASDEBUG"] = function() BigWigsAreas:Debug() end

-- Every POLL s, one scan. The once-a-second jobs take turns (scan phase 0-3) instead
-- of all landing on the same frame: phase 0 lists the mobs around (one shared
-- snapshot, see creatureSnapshot) for the tracked mobs and the cleavers, phase 1
-- re-lists the pull watches (same snapshot), phase 2 scans the game objects, phase 3
-- checks the ground areas when the DLL tells them (else they are scanned at every phase).
-- Every frame: the spawn budget starts again, and draws put off by it are retried.
local scanner = CreateFrame("Frame")
scanner.elapsed = 0
scanner.phase = 0
scanner:SetScript("OnUpdate", function()
	shared.frameSpent, shared.frameSpawns = 0, 0
	this.elapsed = this.elapsed + arg1
	if this.elapsed >= POLL then
		this.elapsed = 0
		this.phase = math.mod(this.phase + 1, 4)
		local phase = this.phase
		shared.scanZone = realZone()
		shared.retrySoon = false
		scanGround(phase == 3)
		if BigWigsAreas.db then
			removeAreasOfDeadUnits()
			updateGroundFollowers()
			BigWigsAreas:RetryPending()
			if phase == 0 then
				updateTrackedMobs()
				findCleavers()
			else
				updateTrackedMobs(true)
			end
			updateCleaves()
			checkPulledMobs()
			checkPulls(phase == 1)
			if phase == 2 then scanGameObjects() end
		end
	else
		if shared.groundScanAt and GetTime() >= shared.groundScanAt then scanGround() end
		if shared.retrySoon and BigWigsAreas.db then
			-- draws put off by the spawn budget: next frame, not next scan
			shared.retrySoon = false
			BigWigsAreas:RetryPending()
		end
		if BigWigsAreas.objectsWait then scanGameObjects() end
	end
end)

-- loading screen (zoning): drop everything. The first one of the session (login, /reload): there is
-- nothing from before, the DLL has already removed the models; what is there was just given back to
-- the fight that goes on, by Reload.lua in this same event.
local inWorld
scanner:RegisterEvent("PLAYER_ENTERING_WORLD")
scanner:SetScript("OnEvent", function()
	forgetSnapshot()
	shared.scanZone = nil
	if inWorld and BigWigsAreas.db then
		BigWigsAreas:RemoveAll()
	end
	inWorld = true
end)

------------------------------
--      Test                --
------------------------------

function BigWigsAreas:Test()
	if not hasDll() then
		BigWigs:Print(L["The DucielPerf DLL (with its models module) is not loaded: nothing will be drawn."])
		return
	end
	self:Draw(self, "test", "player", { shape = "circle", radius = 10, r = 1, g = 0.5, b = 0 }, 5)
end
