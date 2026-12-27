-- wowtest --pre tools/tests/pre_superwow.lua
-- From the addon folder: wowtest . --pre tools/tests/pre_superwow.lua tools/tests/test_ostarius_zones.lua
-- Ostarius (2.0.85): the Frost Breath cones of the Defense Sentries, the Defensive Storm around him, the
-- Earthquakes told by his health, the Sonic Burst bar and warning, the circles of the Debilitating
-- Devices, the areas of the real Rain of Fire and Blizzard. Positions, times and healths: recording of
-- his kill of 26 Dec 2026, and the trials in game of the same day.

local BOSS, SENTRY = "0xF13000BOSS000001", "0xF13000SENT000001"
local MAX = 2376000
local class, role, present, health = "MAGE", "ranged", true, 100
local pos = {} -- unit -> { x, y, z }
local zone = "Tanaris"
local unitName, unitExists = UnitName, UnitExists
UnitClass = function() return class, class end
UnitName = function(u) if u == BOSS then return "Ostarius" elseif u == SENTRY then return "Defense Sentry" end return unitName(u) end
UnitExists = function(u) if u == BOSS then return present and 1 or nil, u elseif u == SENTRY then return 1, u end return unitExists(u) end
UnitHealth = function(u) if u == BOSS then return health / 100 * MAX end return 100 end -- (points, as in game)
UnitHealthMax = function(u) if u == BOSS then return MAX end return 100 end
UnitIsDeadOrGhost = function() return nil end
GetRealZoneText = function() return zone end
wow.advance(20)
BigWigs:ToggleActive(true)
BigWigs.PlayerRole = function() return role, "talents" end
BigWigs.SendChat = function() end
BigWigsAreas.FindNearbyCreature = function() return present and BOSS or nil end

local shapes, nextId, objects = {}, 0, {}
local DLL = {
	DP_SpawnModel = function() return nil end,
	DP_ShapeModelPath = function() return nil end,
	DP_AttachModel = function() return nil end,
	DP_RemoveModel = function(id) shapes[id] = nil return 1 end,
	DP_SpawnGroundShape = function(spec, x, y, z, facing)
		nextId = nextId + 1
		shapes[nextId] = { shape = spec.shape, radius = spec.radius, angle = spec.angle, x = x, y = y, facing = facing, merge = spec.merge }
		return nextId
	end,
	DP_AttachGroundShape = function(spec, unit)
		nextId = nextId + 1
		shapes[nextId] = { shape = spec.shape, radius = spec.radius, on = unit }
		return nextId
	end,
	DP_GetModelStats = function() return { scanVersion = 2, groundShapesFreed = 0 } end,
	DP_UnitWorldPosition = function(u) local p = pos[u] if p then return p[1], p[2], p[3], 0, 1, 1 end end,
	DP_ScanGameObjects = function(out, range, filter)
		local n = 0
		for _, o in ipairs(objects) do
			if filter[o.entry] then n = n + 1 out[n] = o end
		end
		return n
	end,
}
local function dll(on) for name, f in pairs(DLL) do setglobal(name, on and f or nil) end end
local function count(shape, radius)
	local n, last = 0, nil
	for _, s in pairs(shapes) do
		if s.shape == shape and (not radius or s.radius == radius) then n = n + 1 last = s end
	end
	return n, last
end

local m = BigWigs:GetModule("Ostarius")
local L = AceLibrary("AceLocale-2.2"):new("BigWigsOstarius")
local told, said = {}, {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_OnYouText", function(text) table.insert(told, { text, GetTime() }) end)
watcher:RegisterEvent("BigWigs_Message", function(text) table.insert(said, text) end)
local function times(list, text)
	local n, at = 0, nil
	for _, e in ipairs(list) do
		if type(e) == "table" and e[1] == text then n = n + 1 at = e[2] elseif e == text then n = n + 1 end
	end
	return n, at
end
local function bar(text)
	for _, b in ipairs(BigWigsBars:GetBars(m)) do if b.text == text then return b end end
end

local X, Y, FACING = -9617.70, -2743.98, 5.265 -- one of the four
local function pull()
	if BigWigs:IsModuleActive(m) then m:Disable() end
	wow.advance(15)
	class, role, present, health, objects = "MAGE", "ranged", true, 100, {}
	pos = { [BOSS] = { -9637.7, -2787.4, 8 }, [SENTRY] = { X, Y, 11 }, player = { 0, 0, 0 } }
	BigWigs:EnableModule(m:ToString())
	wow.advance(1)
	m:Engage()
	told, said = {}, {}
end
local function cast(guid, spell) m:UNIT_CASTEVENT(guid, "", "CAST", spell, 0) end
local function hp(percent) health = percent m:UNIT_HEALTH(BOSS) end
local function stand(degrees, yards) -- off the way the sentry faces
	local a = FACING + math.rad(degrees)
	pos.player = { X + math.cos(a) * yards, Y + math.sin(a) * yards, 11 }
end

dll(true)

wow.test("the cone: at the sentry, the way it faced when it came, from its Blizzard to its breath", function()
	pull()
	cast(SENTRY, 21367)
	local n, s = count("cone")
	wow.eq(n, 1) wow.eq(s.radius, 20) wow.eq(s.angle, 120)
	wow.eq(s.x, X) wow.eq(s.y, Y) wow.eq(s.facing, FACING)
	wow.advance(3)
	wow.eq(count("cone"), 1)
	cast(SENTRY, 22479)
	wow.eq(count("cone"), 0, "gone with the breath")
	cast(SENTRY, 21367) wow.advance(4.6)
	wow.eq(count("cone"), 0, "gone too when the breath is not seen")
	cast(SENTRY, 21367)
	m:Phase3()
	wow.eq(count("cone"), 0, "gone with the sentries at 30%")
end)

wow.test("a sentry elsewhere than the four places: no cone, no warning", function()
	pull()
	pos[SENTRY] = { X + 10, Y, 11 } stand(0, 5)
	cast(SENTRY, 21367) wow.advance(1)
	wow.eq(count("cone"), 0)
	wow.eq(table.getn(told), 0)
end)

wow.test("the warning: only in the cone, once, also for who walks in; nothing for the raid", function()
	local text = L["msg_frostBreathSoon"]
	for _, c in ipairs({ { 0, 18.9, 1 }, { 55, 15, 1 }, { -55, 15, 1 }, { 65, 15, 0 }, { -68, 18, 0 }, { 180, 5, 0 }, { 0, 20.5, 0 } }) do
		pull() stand(c[1], c[2])
		cast(SENTRY, 21367) wow.advance(2)
		wow.eq(times(told, text), c[3], c[1] .. " degrees, " .. c[2] .. " yd")
		wow.eq(times(said, text), 0)
	end
	pull() stand(90, 10)
	cast(SENTRY, 21367) wow.advance(1)
	wow.eq(times(told, text), 0)
	stand(10, 10) wow.advance(0.5)
	wow.eq(times(told, text), 1)
	pull() stand(0, 10) m.db.profile.frostbreath = false
	cast(SENTRY, 21367) wow.advance(1)
	wow.eq(times(told, text), 0) wow.eq(count("cone"), 1, "the drawing has its own option")
	m.db.profile.frostbreath = true
end)

wow.test("the storm: 15 and 10 yd on him as long as the winds blow", function()
	pull()
	wow.eq(count("circle"), 0)
	for i = 1, 5 do cast(BOSS, 57001) wow.advance(1) end
	wow.eq(count("circle", 15), 1) wow.eq(count("circle", 10), 1)
	local _, s = count("circle", 15) wow.eq(s.on, BOSS)
	wow.advance(4)
	wow.eq(count("circle"), 0, "gone with the winds")
	cast(BOSS, 57001) wow.advance(0.5)
	m:BigWigs_RecvSync("OstariusPhase3" .. m.revision)
	wow.eq(count("circle", 15), 0, "gone at 30%")
	pull() cast(BOSS, 57001) wow.advance(0.5)
	m:Disengage()
	wow.eq(count("circle"), 0, "gone with the fight")
end)

wow.test("his health is in points: the phase at 70% and the traps at 50% are told", function()
	pull()
	hp(71) wow.advance(1) wow.eq(times(said, L["msg_phase2"]), 0)
	hp(69) wow.advance(1) wow.eq(times(said, L["msg_phase2"]), 1)
	hp(55) wow.advance(1) wow.eq(times(said, L["msg_traps"]), 0)
	hp(49) wow.advance(1) wow.eq(times(said, L["msg_traps"]), 1)
end)

wow.test("the earthquakes: at the yell, then 2% before he has lost 10 since the last one", function()
	local soon, done = L["msg_earthquakeSoon"], L["msg_earthquakeDone"]
	pull() hp(69) hp(49) hp(29.9)
	m:CHAT_MSG_MONSTER_YELL(L["trigger_p3"]) wow.advance(1)
	wow.eq(times(said, soon), 1) wow.eq(count("circle", 18), 1)
	wow.advance(4) hp(27.6) cast(BOSS, 19798) wow.advance(0.5)
	wow.eq(times(said, done), 1) wow.eq(count("circle", 18), 0)
	wow.advance(12) hp(19.2) wow.advance(1)
	wow.eq(times(said, soon), 1, "17% is next: not yet at 19.2")
	hp(19) wow.advance(1)
	wow.eq(times(said, soon), 2) wow.eq(count("circle", 18), 1)
	hp(18) wow.advance(1) wow.eq(times(said, soon), 2, "once")
	hp(17) cast(BOSS, 19798) wow.advance(12)
	wow.eq(count("circle", 18), 0)
	hp(9) wow.advance(1)
	wow.eq(times(said, soon), 3)
	wow.advance(31)
	wow.eq(count("circle", 18), 0, "the circle does not stay when none comes")
end)

wow.test("Sonic Burst: possible 10 s after the yell, then 25 to 53 s after each one", function()
	local text, warning = L["bar_sonicBurst"], L["msg_sonicBurstSoon"]
	pull() pos.player = { -9637.7 + 25, -2787.4, 8 }
	m:CHAT_MSG_MONSTER_YELL(L["trigger_p3"])
	local t0 = GetTime()
	wow.ok(bar(text) and math.abs(bar(text).ends - t0 - 10) < 0.2, "10 s")
	wow.advance(9)
	local n, at = times(told, warning)
	wow.eq(n, 1) wow.ok(math.abs(at - t0 - 8) < 0.2, "2 s before")
	wow.advance(1)
	cast(BOSS, 23918)
	t0 = GetTime()
	wow.eq(bar(text).kind, "BigWigs_StartIntervalBar")
	wow.advance(22.5) wow.eq(times(told, warning), 1)
	wow.advance(1) wow.eq(times(told, warning), 2)
	wow.eq(times(said, warning), 0, "nothing for the raid")
end)

wow.test("Sonic Burst: only a caster within 30 yards is warned", function()
	for _, c in ipairs({ { "MAGE", "ranged", 29, 1 }, { "MAGE", "ranged", 31, 0 }, { "WARRIOR", "melee", 5, 0 }, { "HUNTER", "ranged", 20, 0 },
		{ "DRUID", "tank", 5, 0 }, { "SHAMAN", "healer", 20, 1 } }) do
		pull() class, role = c[1], c[2]
		pos.player = { -9637.7 + c[3], -2787.4, 8 }
		m:CHAT_MSG_MONSTER_YELL(L["trigger_p3"]) wow.advance(9)
		wow.eq(times(told, L["msg_sonicBurstSoon"]), c[4], c[1] .. " " .. c[2] .. " " .. c[3])
	end
end)

wow.test("the devices: one circle each, all at once even over the budget, gone when disarmed", function()
	pull()
	for i = 1, 30 do objects[i] = { entry = 3000271, guid = "0xF110" .. i, x = -9600 + i, y = -2780, z = 8, state = 1 } end
	wow.advance(0.5, 0.02)
	local later = 0
	while count("circle", 10.8) < 30 and later < 60 do wow.advance(0.02, 0.02) later = later + 1 end
	local n, s = count("circle", 10.8)
	wow.eq(n, 30) wow.eq(s.merge, "ostarius")
	objects[7].state = 0
	wow.advance(1.5, 0.02)
	wow.eq(count("circle", 10.8), 29, "disarmed")
	objects = {}
	wow.advance(1.5, 0.02)
	wow.eq(count("circle", 10.8), 0)
	objects = { { entry = 3000271, guid = "0xF1", x = 0, y = 0, z = 0, state = 1 } }
	zone = "Blackwing Lair" wow.advance(1.5, 0.02)
	wow.eq(count("circle", 10.8), 0, "another zone")
	zone, objects = "Tanaris", {}
end)

wow.test("Draw Danger Areas off: nothing drawn, still warned; what was drawn goes", function()
	pull() stand(0, 10)
	cast(BOSS, 57001) cast(SENTRY, 21367)
	m.db.profile.drawareas = false m:OnOptionSet("drawareas")
	wow.eq(count("circle"), 0) wow.eq(count("cone"), 0)
	pull() stand(0, 10)
	cast(BOSS, 57001) cast(SENTRY, 21367) m:QuakeSoon() wow.advance(1)
	wow.eq(count("circle"), 0) wow.eq(count("cone"), 0)
	wow.eq(times(told, L["msg_frostBreathSoon"]), 1)
	m.db.profile.drawareas = true
end)

wow.test("without DucielPerf: no drawing, no error, the bars and messages stay", function()
	dll(false) shapes = {}
	pull()
	cast(BOSS, 57001) cast(SENTRY, 21367) wow.advance(2) cast(SENTRY, 22479)
	hp(69) hp(49) hp(29)
	m:CHAT_MSG_MONSTER_YELL(L["trigger_p3"]) wow.advance(9)
	wow.eq(times(said, L["msg_earthquakeSoon"]), 1)
	wow.ok(bar(L["bar_sonicBurst"]), "bar")
	wow.eq(next(shapes), nil) wow.eq(table.getn(told), 0)
	m:Disengage()
	dll(true)
end)
