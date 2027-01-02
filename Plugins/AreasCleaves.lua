assert(BigWigs, "BigWigs not found!")

-- Areas plugin: the circle on the target of the mobs that cleave. See Areas.lua.

local shared = BigWigsAreas.shared
local currentZone = shared.currentZone
local SNAPSHOT_SLOW, scanHasNumbers = shared.SNAPSHOT_SLOW, shared.scanHasNumbers

------------------------------
--      Cleave range        --
------------------------------
-- A mob's cleave (Spell.dbc effect 58 with chain targets, range "combat range") does
-- not hit a cone in front of it: the server (vmangos/Tortoise Spell.cpp, chain
-- targets of a melee spell) hits its target plus the nearest units within the
-- spell's range of that target. So a circle is drawn around each cleaving mob's
-- current target. Radius per mob from the hits in the raid logs (MC, BWL, Onyxia):
-- 8 yd for the 5 yd "combat range" cleaves (hits stop at ~8: body sizes add), 10 for
-- the cleaves with a 10 yd radius (Razorgore, Flamewaker Elite, Onyxian Flamespawn).
local cleaveMobs = {
	["Molten Core"] = {
		["Flamewaker Elite"] = 10, ["Flamewaker Protector"] = 8, ["Lava Reaver"] = 8,
	},
	["Blackwing Lair"] = {
		["Death Talon Wyrmguard"] = 8, ["Death Talon Overseer"] = 8, ["Blackwing Legionnaire"] = 8,
		["Death Talon Dragonspawn"] = 8, ["Death Talon Captain"] = 8, ["Blackwing Guardsman"] = 8,
		["Broodlord Lashlayer"] = 8, ["Razorgore the Untamed"] = 10, ["Vaelastrasz the Corrupt"] = 8,
		["Nefarian"] = 8,
	},
	["Onyxia's Lair"] = {
		["Onyxia"] = 10, ["Onyxian Warder"] = 8, ["Onyxian Flamespawn"] = 10,
	},
}
local cleaveSpecs = {}  -- radius -> spec
local cleaveFound = {}  -- mob guid -> radius (the cleaving mobs around, refreshed every second)
local cleaveDrawn = {}  -- mob guid -> guid of the target its circle is on
local cleaveKeys = {}   -- mob guid -> area key (made once per mob)
local cleaveTargets = {} -- mob guid -> its target or false, when the scan gives it
local cleaveFilters = {} -- zone -> DP_ScanCreatures filter: name or number -> radius
local cleaveScanOut = {}

local function cleaveSpec(radius)
	local spec = cleaveSpecs[radius]
	if not spec then
		spec = { shape = "circle", radius = radius, r = 1, g = 0.85, b = 0.2, fill = 0.1, edge = 0.8 }
		cleaveSpecs[radius] = spec
	end
	return spec
end

function BigWigsAreas:ClearCleaves()
	for mob in pairs(cleaveDrawn) do
		self:Remove(self, cleaveKeys[mob])
		cleaveDrawn[mob] = nil
	end
	for mob in pairs(cleaveFound) do cleaveFound[mob] = nil end
	for mob in pairs(cleaveKeys) do cleaveKeys[mob] = nil end
end

local function cleavesWanted()
	local self = BigWigsAreas
	return self.db and self.db.profile.cleaves and self:CanDraw()
		and (type(DP_UnitTarget) == "function" or scanHasNumbers()) and cleaveMobs[currentZone()]
end

-- DucielPerf after 1.2: the cleaving mobs around and their targets in one call, every
-- scan. false: not with this DLL (findCleavers and DP_UnitTarget do it instead).
local function scanCleavers(list)
	if not scanHasNumbers() then return false end
	local zone = currentZone()
	local filter = cleaveFilters[zone]
	if not filter then
		filter = {}
		for name, radius in pairs(list) do
			for _, shown in ipairs(BigWigs:MobNames(name)) do filter[shown] = radius end
			for _, entry in ipairs(BigWigs:GetCreatureIds(name) or {}) do filter[entry] = radius end
		end
		cleaveFilters[zone] = filter
	end
	local ok, n = pcall(DP_ScanCreatures, cleaveScanOut, 100, filter)
	if not ok or type(n) ~= "number" then return false end
	for mob in pairs(cleaveFound) do cleaveFound[mob] = nil end
	for mob in pairs(cleaveTargets) do cleaveTargets[mob] = nil end
	for i = 1, n do
		local c = cleaveScanOut[i]
		if c and c.guid and not c.dead then
			cleaveFound[c.guid] = filter[c.entry or 0] or filter[c.name or ""]
			cleaveTargets[c.guid] = c.target or false
		end
	end
	return true
end

-- every second: the cleaving mobs around (DucielPerf 1.2 and older: its mob list)
local function findCleavers()
	if scanHasNumbers() then return end -- (updateCleaves lists them itself)
	local self = BigWigsAreas
	local list = cleavesWanted()
	for mob in pairs(cleaveFound) do cleaveFound[mob] = nil end
	if not list then return end
	for name, radius in pairs(list) do
		local found = self:FindNearbyCreatures(name, 100, nil, SNAPSHOT_SLOW)
		for i = 1, table.getn(found) do cleaveFound[found[i]] = radius end
	end
end

-- every scan (0.25 s): a circle on each cleaving mob's current target, moved when the
-- target changes (taunt, tank swap), gone when it has none or the mob is gone
local function updateCleaves()
	local self = BigWigsAreas
	local list = cleavesWanted()
	if not list then
		if next(cleaveDrawn) then self:ClearCleaves() end
		return
	end
	local scanned = scanCleavers(list)
	for mob, radius in pairs(cleaveFound) do
		local ok, target
		if scanned then
			ok, target = true, cleaveTargets[mob]
		else
			ok, target = pcall(DP_UnitTarget, mob)
		end
		if not ok or type(target) ~= "string" or target == "" or target == "0x0000000000000000" then
			target = nil
		end
		if target ~= cleaveDrawn[mob] then
			if cleaveDrawn[mob] then self:Remove(self, cleaveKeys[mob]) end
			cleaveDrawn[mob] = target
			if target then
				if not cleaveKeys[mob] then cleaveKeys[mob] = "cleave" .. mob end
				self:Draw(self, cleaveKeys[mob], target, cleaveSpec(radius))
			end
		end
	end
	for mob in pairs(cleaveDrawn) do
		if not cleaveFound[mob] then
			self:Remove(self, cleaveKeys[mob])
			cleaveDrawn[mob] = nil
			cleaveKeys[mob] = nil
		end
	end
end

-- for the next files of the plugin
shared.findCleavers = findCleavers
shared.updateCleaves = updateCleaves
