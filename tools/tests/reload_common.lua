-- For test_reload.lua: the two sessions it is made of (before and after a /reload) see the same raid.
raidZone = "Molten Core"
GetRealZoneText = function() return raidZone end
GetZoneText = GetRealZoneText
time = function() return 1700000000 + math.floor(GetTime()) end
UnitIsPlayer = function(u) return u == "player" or string.find(u or "", "^raid%d+$") and 1 or nil end
wow.inRaid = true
wow.units.player.inCombat = true
wow.raid = {
	{ name = "Tester", rank = 0, class = "Warrior", fileName = "WARRIOR", health = 100, healthMax = 100, inCombat = true },
	{ name = "Leader", rank = 2, class = "Priest", fileName = "PRIEST", health = 100, healthMax = 100, inCombat = true },
}

-- the raid fights this boss (one of the names that enable its module)
function fight(module)
	local zone = module.zonename
	raidZone = type(zone) == "table" and (zone[2] or zone[1]) or zone
	local mob = module.enabletrigger
	if type(mob) == "table" then mob = mob[1] end
	wow.units.raid2target = { name = mob, npc = true, inCombat = true, health = 80, healthMax = 100, hostile = true }
end

function bossModules()
	local out = {}
	for name, module in BigWigs:IterateModules() do
		if module:IsBossModule() and module.bossSync then table.insert(out, name) end
	end
	table.sort(out)
	return out
end

-- the bars that are up: text -> { time left, total time, paused }
function barsUp(module)
	local out, n = {}, 0
	for _, b in ipairs(BigWigsBars:GetBars(module)) do
		local left = b.paused and b.time - b.elapsed or b.ends - GetTime()
		if b.kind == "BigWigs_StartMonitorBar" then left = 0 end
		out[b.text] = { left = left, time = b.time, paused = b.paused or false, kind = b.kind }
		n = n + 1
	end
	return out, n
end

-- what is scheduled for a module: id -> in how long
function scheduled(module)
	local out = {}
	for id, e in pairs(AceLibrary("AceEvent-2.0").delayRegistry) do
		if e.self == module and type(id) == "string" then out[id] = e.time - GetTime() end
	end
	return out
end
