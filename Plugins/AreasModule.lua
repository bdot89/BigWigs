assert(BigWigs, "BigWigs not found!")

-- Areas plugin, first file: the module and its options, the calls to the DucielPerf DLL and their
-- budget per frame. What the plugin does, its files and how they share: see Areas.lua.

local L = AceLibrary("AceLocale-2.2"):new("BigWigsAreas")

L:RegisterTranslations("enUS", function()
	return {
		["Areas"] = true,
		["areas"] = true,
		["Draw danger areas in the world (requires the DucielPerf DLL)."] = true,

		["draw"] = true,
		["Draw areas"] = true,
		["Let boss modules draw danger areas (bombs, novas...) around players and bosses."] = true,

		["ground"] = true,
		["Draw ground areas"] = true,
		["Draw spell areas on the ground (Rain of Fire...) with their exact size."] = true,

		["casts"] = true,
		["Draw cast areas"] = true,
		["Draw areas of spells while they are cast: breath cones (Shadow Flame, Wing Buffet, Flame Breath, Sand Breath), Blinding Sand, Temporal Dust's Whirlwind. Needs SuperWoW."] = true,

		["groundunits"] = true,
		["Lay unit areas on the ground"] = true,
		["Areas on players and mobs (bombs, cones, cleave range...) are laid over the ground and refitted as the unit moves, instead of lying flat at its feet where slopes and steps hide them. Needs a DucielPerf DLL with DP_AttachGroundShape; flat without it. Turn off if it costs frames; takes effect for areas drawn from then on."] = true,

		["cleaves"] = true,
		["Draw cleave range"] = true,
		["Draw a circle around the current target of mobs that cleave (Wyrmguards, Overseers, Onyxian Warders, Razorgore...): everyone inside it takes the cleave. Needs the DucielPerf DLL 0.9.28 or newer."] = true,

		["auto"] = true,
		["tank"] = true,
		["melee"] = true,
		["ranged"] = true,
		["healer"] = true,

		["test"] = true,
		["Test"] = true,
		["Draw a 10-yard circle around yourself for 5 seconds."] = true,

		["The DucielPerf DLL (with its models module) is not loaded: nothing will be drawn."] = true,
	}
end)

----------------------------------
--      Module Declaration      --
----------------------------------

BigWigsAreas = BigWigs:NewModule(L["Areas"])
BigWigsAreas.revision = 1
BigWigsAreas.defaultDB = {
	draw = true,
	ground = true,
	casts = true,
	cleaves = false,
	groundunits = true,
}
BigWigsAreas.consoleCmd = L["areas"]
BigWigsAreas.consoleOptions = {
	type = "group",
	name = L["Areas"],
	desc = L["Draw danger areas in the world (requires the DucielPerf DLL)."],
	args = {
		[L["draw"]] = {
			type = "toggle",
			name = L["Draw areas"],
			desc = L["Let boss modules draw danger areas (bombs, novas...) around players and bosses."],
			order = 1,
			get = function() return BigWigsAreas.db.profile.draw end,
			set = function(v)
				BigWigsAreas.db.profile.draw = v
				if not v then BigWigsAreas:RemoveAll() end
			end,
		},
		[L["ground"]] = {
			type = "toggle",
			name = L["Draw ground areas"],
			desc = L["Draw spell areas on the ground (Rain of Fire...) with their exact size."],
			order = 2,
			get = function() return BigWigsAreas.db.profile.ground end,
			set = function(v)
				BigWigsAreas.db.profile.ground = v
				if not v then BigWigsAreas:ClearGround() end
			end,
		},
		[L["casts"]] = {
			type = "toggle",
			name = L["Draw cast areas"],
			desc = L["Draw areas of spells while they are cast: breath cones (Shadow Flame, Wing Buffet, Flame Breath, Sand Breath), Blinding Sand, Temporal Dust's Whirlwind. Needs SuperWoW."],
			order = 3,
			get = function() return BigWigsAreas.db.profile.casts end,
			set = function(v)
					BigWigsAreas.db.profile.casts = v
					if not v then BigWigsAreas:ClearCasts() end
				end,
		},
		[L["cleaves"]] = {
			type = "toggle",
			name = L["Draw cleave range"],
			desc = L["Draw a circle around the current target of mobs that cleave (Wyrmguards, Overseers, Onyxian Warders, Razorgore...): everyone inside it takes the cleave. Needs the DucielPerf DLL 0.9.28 or newer."],
			order = 4,
			get = function() return BigWigsAreas.db.profile.cleaves end,
			set = function(v)
				BigWigsAreas.db.profile.cleaves = v
				if not v then BigWigsAreas:ClearCleaves() end
			end,
		},
		[L["groundunits"]] = {
			type = "toggle",
			name = L["Lay unit areas on the ground"],
			desc = L["Areas on players and mobs (bombs, cones, cleave range...) are laid over the ground and refitted as the unit moves, instead of lying flat at its feet where slopes and steps hide them. Needs a DucielPerf DLL with DP_AttachGroundShape; flat without it. Turn off if it costs frames; takes effect for areas drawn from then on."],
			order = 4.5,
			get = function() return BigWigsAreas.db.profile.groundunits end,
			set = function(v) BigWigsAreas.db.profile.groundunits = v end,
		},
		[L["test"]] = {
			type = "execute",
			name = L["Test"],
			desc = L["Draw a 10-yard circle around yourself for 5 seconds."],
			order = 6,
			func = function() BigWigsAreas:Test() end,
		},
	}
}

-- What the files of this plugin (Plugins/Areas*.lua) share, and nobody else uses: the functions and
-- tables each file leaves for the next ones, and the values that change (a local copy would not follow).
local shared = {}
BigWigsAreas.shared = shared

-- The zones of the tables here are English names
local function realZone()
	return BigWigs:EnglishZone(GetRealZoneText())
end

-- realZone(), read once per scan by the scanner (nil before its first scan)
shared.scanZone = nil
local function currentZone()
	return shared.scanZone or realZone()
end

-- the 10-player Karazhan halls (Moroes, Grizikil, Araxxna...): the client calls
-- them "Tower of Karazhan" (Chronicle logs); the other names as in the module pack
local K10_ZONES = { "Tower of Karazhan", "Karazhan", "Lower Karazhan Halls" }

local POLL = 0.25          -- seconds between scans
local RANGE = 100          -- yards
local defaultFill, defaultEdge = 0.2, 0.9

------------------------------
--      DLL access          --
------------------------------

local function hasDll()
	return type(DP_SpawnModel) == "function"
		and type(DP_ShapeModelPath) == "function"
		and type(DP_AttachModel) == "function"
		and type(DP_RemoveModel) == "function"
end

local function hasGroundDll()
	return type(DP_GetAreaEffects) == "function" and type(DP_SpawnGroundShape) == "function"
		and type(DP_RemoveModel) == "function"
end

-- call a DLL function, swallowing any error; returns its first result or nil
local function safe(fn, a1, a2, a3, a4, a5)
	local ok, result = pcall(fn, a1, a2, a3, a4, a5)
	if ok then return result end
	return nil
end

local function removeModel(id)
	if id and type(DP_RemoveModel) == "function" then
		pcall(DP_RemoveModel, id)
	end
end

-- Spawn budget. A ground-fitted shape costs the DLL 4-15 ms to build, and a boss pull
-- asks for several at once (kept cones, cleave circles, first casts, ground areas):
-- 110 ms in one frame on Onyxia's pull. Each frame spends at most SPAWN_BUDGET_MS on
-- spawning (SPAWN_MAX spawns without a clock); what is left waits for the next frame
-- (Draw/DrawAt keep it pending, the scans just see it again). The first spawn of a
-- frame always goes, so everything still gets drawn, a frame or a few later.
local clock = type(debugprofilestop) == "function" and debugprofilestop or nil
local SPAWN_BUDGET_MS = 8 -- per scanner frame (another OnUpdate earlier in the same frame may get a window of its own)
local SPAWN_MAX = 2
shared.frameSpent, shared.frameSpawns = 0, 0 -- reset every frame by the scanner
shared.retrySoon = false -- something was put off: retry the pending draws next frame

local function spawnBusy()
	if shared.frameSpawns == 0 then return false end
	if clock then
		if shared.frameSpent < SPAWN_BUDGET_MS then return false end
	elseif shared.frameSpawns < SPAWN_MAX then
		return false
	end
	shared.retrySoon = true
	return true
end

-- pcall(fn, ...) for a spawning DLL call, counted against this frame's budget
local function spawnCall(fn, a1, a2, a3, a4, a5, a6)
	local start = clock and clock()
	local ok, r1, r2 = pcall(fn, a1, a2, a3, a4, a5, a6)
	if start then shared.frameSpent = shared.frameSpent + (clock() - start) end
	shared.frameSpawns = shared.frameSpawns + 1
	return ok, r1, r2
end

-- spawnCall's first result, or nil
local function spawnSafe(fn, a1, a2, a3, a4, a5, a6)
	local ok, r1 = spawnCall(fn, a1, a2, a3, a4, a5, a6)
	if ok then return r1 end
	return nil
end

local function makeSpec(spec)
	local s = {}
	for k, v in pairs(spec) do
		if k ~= "turn" and k ~= "roles" and k ~= "ground" and k ~= "aura" then s[k] = v end
	end
	s.shape = s.shape or "circle"
	if s.fill == nil then s.fill = defaultFill end
	if s.edge == nil then s.edge = defaultEdge end
	return s
end

-- for the next files of the plugin
shared.hasDll = hasDll
shared.safe = safe
shared.removeModel = removeModel
shared.spawnBusy = spawnBusy
shared.spawnCall = spawnCall
shared.spawnSafe = spawnSafe
shared.makeSpec = makeSpec
shared.currentZone = currentZone
shared.K10_ZONES = K10_ZONES
shared.RANGE = RANGE
shared.defaultFill = defaultFill
shared.defaultEdge = defaultEdge
shared.hasGroundDll = hasGroundDll
shared.realZone = realZone
shared.POLL = POLL
