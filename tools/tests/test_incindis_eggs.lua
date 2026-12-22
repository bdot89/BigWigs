-- From the addon folder:
--   wowtest --pre tools/tests/pre_superwow.lua . Raids/MC tools/tests/test_incindis_eggs.lua
-- Incindis' eggs at 50%: one alert per wave, a second one 3 s before they hatch, and a 10-yard
-- circle on each of the 3 eggs until it dies or hatches, or the fight ends. Their cast start
-- does not always come: they are found in DucielPerf's list of the mobs around.
-- Also the icons with the time left: over each egg, and over Incindis during his Fire Nova.

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

----------------------------------------------------------------- the simulated world
local ME = "0x0000000000000001"
local BOSS = "0xF13000CBB1278AF3"
local SMALL1, SMALL2, LARGE = "0xF13000CBB28958D7", "0xF13000CBB28958D8", "0xF13000CBB38958D9"
local world, hp = {}, 100
local function U(u) return world[u == "player" and ME or u == "target" and BOSS or u or ""] end
UnitName = function(u) local m = U(u); return m and m.name end
UnitExists = function(u) if U(u) then return 1, u == "player" and ME or u == "target" and BOSS or u end end
UnitIsDead = function(u) local m = U(u); return m and m.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitIsFriend = function() return nil end
UnitAffectingCombat = function() return 1 end
UnitHealth = function() return hp end
UnitHealthMax = function() return 100 end
UnitBuff, UnitDebuff = function() end, function() end
GetNumRaidMembers = function() return 0 end
GetNumPartyMembers = function() return 0 end
GetRealZoneText = function() return "Molten Core" end

----------------------------------------------------------------- the simulated DLL
local models, nextId, scans = {}, 0, 0
local DLL = {}
function DLL.DP_SpawnModel() return nil end
function DLL.DP_ShapeModelPath() return nil end
function DLL.DP_AttachModel() return nil end
function DLL.DP_AttachGroundShape(spec, unit)
	nextId = nextId + 1
	models[nextId] = { guid = unit, radius = spec.radius, r = spec.r, g = spec.g, b = spec.b }
	return nextId
end
-- (the icons, apart from the circles; like the DLL, not on a unit dead or away)
local icons = {}
local function give(m, spec)
	for k, v in pairs(spec) do m[k] = v end
	if spec.countdown then m.endsAt = GetTime() + spec.countdown elseif spec.countdown == false then m.endsAt = nil end
end
function DLL.DP_AttachIcon(spec, unit)
	local u = world[unit]
	if not u or u.dead then return nil, "no unit" end
	nextId = nextId + 1
	icons[nextId] = { guid = unit }
	give(icons[nextId], spec)
	return nextId
end
function DLL.DP_UpdateIcon(id, spec)
	if not icons[id] then return nil end
	give(icons[id], spec)
	return 1
end
function DLL.DP_RemoveModel(id) models[id], icons[id] = nil, nil; return 1 end
function DLL.DP_ModelExists(id)
	local i = icons[id]
	if i and (not world[i.guid] or world[i.guid].dead) then icons[id] = nil end
	return (models[id] or icons[id]) and 1 or nil
end
local iconVersion = 2
function DLL.DP_ScanCreatures(out, range, filter)
	if filter and filter[52146] then scans = scans + 1 end -- (the eggs' scans only)
	local n = 0
	for g, m in pairs(world) do
		if m.entry and (not filter or filter[m.name] or filter[m.entry]) then
			n = n + 1
			out[n] = { guid = g, name = m.name, dead = m.dead or false, entry = m.entry, facing = 0 }
		end
	end
	return n
end
local function install(on)
	for name, f in pairs(DLL) do setglobal(name, on and f or nil) end
	-- (a new function each time: the versions are read again)
	DP_GetModelStats = on and function() return { groundShapesFreed = 0, scanVersion = 2, iconVersion = iconVersion } end or nil
end

local m = BigWigs:GetModule("Incindis")
local log = {}
local function count(what)
	local n = 0
	for _, l in ipairs(log) do if l == what then n = n + 1 end end
	return n
end
local spy = {}
AceLibrary("AceEvent-2.0"):embed(spy)
spy:RegisterEvent("BigWigs_Message", function(text) table.insert(log, text) end)
spy:RegisterEvent("BigWigs_Sound", function(sound) table.insert(log, "sound " .. sound) end)
spy:RegisterEvent("BigWigs_StartBar", function(_, text) table.insert(log, "bar " .. text) end)
local EGGS, HATCH, BAR = "EGGS! Kill them or stay 10 yards away!", "Eggs hatch in 3 sec - GET AWAY!", "bar Eggs hatch"

local function circle(guid)
	local found
	for _, a in pairs(models) do
		if a.guid == guid then wow.ok(not found, "one circle only"); found = a end
	end
	return found
end
local function circles() return (circle(SMALL1) and 1 or 0) + (circle(SMALL2) and 1 or 0) + (circle(LARGE) and 1 or 0) end
local function icon(guid)
	local found
	for _, i in pairs(icons) do
		if i.guid == guid then wow.ok(not found, "one icon only"); found = i end
	end
	return found
end
local function iconCount() local n = 0; for _ in pairs(icons) do n = n + 1 end; return n end
local function shows(guid, seconds, total)
	local i = icon(guid)
	local left = i and i.endsAt and i.endsAt - GetTime()
	wow.ok(left and math.abs(left - seconds) < 0.11, "expected " .. seconds .. " s left, got " .. tostring(left))
	wow.eq(i and i.countdownTotal, total)
end
local function spawnEggs(name)
	world[SMALL1] = { name = name or "Small Incendic Egg", entry = 52146 }
	world[SMALL2] = { name = name or "Small Incendic Egg", entry = 52146 }
	world[LARGE] = { name = name or "Large Incendic Egg", entry = 52147 }
end
local function engage(dll)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(m:ToString()) end
	wow.advance(30, 0.1) -- (sync throttles)
	install(dll ~= false)
	world = { [ME] = { name = "Tester" }, [BOSS] = { name = "Incindis", entry = 52145 } }
	hp, models, icons, m.db.profile.eggs, m.db.profile.drawareas, m.db.profile.worldicons = 100, {}, {}, true, true, true
	wow.advance(0.3, 0.1) -- (the list of the mobs around, kept 0.1 s, forgets the last test's eggs)
	BigWigs:ToggleActive(true)
	BigWigs:EnableModule(m:ToString())
	m:Engage()
	log = {}
end
local function toHalf() hp = 50; wow.fire("UNIT_HEALTH", "target") end
local function cast(guid, action, spell, ms) wow.fire("UNIT_CASTEVENT", guid, "", action, spell, ms or 0) end

----------------------------------------------------------------- alerts
wow.test("one alert per wave, whoever tells it and how many times", function()
	engage(); spawnEggs(); toHalf()
	wow.advance(0.5, 0.1); toHalf()
	m:BigWigs_RecvSync("IncindisEggs30001", nil, "Other")
	wow.fire("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fireball hits Small Incendic Egg for 500.")
	wow.advance(12, 0.1)
	m:BigWigs_RecvSync("IncindisEggs30001", nil, "Late")
	wow.eq(count(EGGS), 1); wow.eq(count("sound Alarm"), 1); wow.eq(count(BAR), 1)
	wow.eq(count(HATCH), 1); wow.eq(count("sound RunAway"), 1)
end)

wow.test("the second alert comes 3 s before they hatch", function()
	engage(); spawnEggs(); toHalf()
	wow.advance(6.8, 0.1); wow.eq(count(HATCH), 0)
	wow.advance(0.4, 0.1); wow.eq(count(HATCH), 1); wow.eq(count("sound RunAway"), 1)
end)

wow.test("the fight ends before: no second alert, no circle", function()
	engage(); spawnEggs(); toHalf()
	wow.advance(1, 0.1); wow.eq(circles(), 3)
	m:Disengage()
	wow.eq(circles(), 0); wow.eq(iconCount(), 0)
	wow.advance(12, 0.1)
	wow.eq(iconCount(), 0)
	wow.eq(count(HATCH), 0); wow.eq(count("sound RunAway"), 0); wow.eq(circles(), 0)
end)

wow.test("the next pull has its own wave", function()
	engage(); spawnEggs(); toHalf(); wow.advance(1, 0.1)
	engage(); spawnEggs(); toHalf(); wow.advance(1, 0.1)
	wow.eq(count(EGGS), 1); wow.eq(circles(), 3)
end)

----------------------------------------------------------------- circles
wow.test("3 circles of 10 yards, the large egg in its own colour", function()
	engage(); spawnEggs(); toHalf()
	wow.advance(0.5, 0.1)
	local a, b, c = circle(SMALL1), circle(SMALL2), circle(LARGE)
	wow.ok(a and b and c, "3 circles")
	wow.eq(a.radius, 10); wow.eq(c.radius, 10)
	wow.ok(a.r == b.r and a.g == b.g and a.b == b.b, "small ones alike")
	wow.ok(a.r ~= c.r or a.g ~= c.g or a.b ~= c.b, "large one different")
	wow.advance(5, 0.1)
	wow.eq(circles(), 3)
	wow.advance(6, 0.1)
	wow.eq(circles(), 0, "gone after they hatched")
end)

wow.test("eggs that come after the alert, and still called Unknown", function()
	engage(); toHalf()
	wow.advance(0.6, 0.1); wow.eq(circles(), 0)
	spawnEggs("Unknown")
	wow.advance(0.5, 0.1); wow.eq(circles(), 3)
end)

wow.test("the search ends: 3 eggs found, or 3 s", function()
	engage(); spawnEggs(); toHalf()
	wow.ok(not m:IsWatchingCreatures("IncindisEggs"), "the 3 there at once: no search left")
	wow.eq(iconCount(), 3)
	scans = 0; wow.advance(3, 0.1); wow.eq(scans, 0, "all found")
	engage(); toHalf(); wow.advance(2.9, 0.1)
	wow.ok(scans > 20, "searched every 0.1 s"); wow.ok(m:IsWatchingCreatures("IncindisEggs"))
	wow.advance(0.3, 0.1); scans = 0
	wow.advance(5, 0.1); wow.eq(scans, 0, "given up"); wow.ok(not m:IsWatchingCreatures("IncindisEggs"))
end)

wow.test("the eggs are told 0.1 s after they come", function()
	engage(); toHalf(); wow.advance(1, 0.1)
	spawnEggs(); wow.eq(iconCount(), 0)
	wow.advance(0.1, 0.1); wow.eq(iconCount(), 3)
end)

wow.test("an egg killed loses its circle, the others keep theirs", function()
	engage(); spawnEggs(); toHalf(); wow.advance(1, 0.1)
	world[SMALL1].dead = true
	wow.advance(0.5, 0.1)
	wow.ok(not circle(SMALL1)); wow.ok(circle(SMALL2) and circle(LARGE))
	cast(SMALL2, "FAIL", 42042) -- the client tells it at once
	wow.ok(not circle(SMALL2)); wow.ok(circle(LARGE))
	world[LARGE] = nil
	wow.advance(0.5, 0.1); wow.eq(circles(), 0)
end)

wow.test("hatched: its circle goes at once", function()
	engage(); spawnEggs(); toHalf(); wow.advance(9, 0.1)
	cast(SMALL1, "CAST", 42042); wow.ok(not circle(SMALL1)); wow.eq(circles(), 2)
	cast(LARGE, "CAST", 42044); wow.ok(not circle(LARGE)); wow.eq(circles(), 1)
end)

----------------------------------------------------------------- options, no DLL, no SuperWoW
wow.test("eggs off: nothing", function()
	engage(); m.db.profile.eggs = false; spawnEggs(); toHalf(); wow.advance(12, 0.1)
	wow.eq(table.getn(log), 0); wow.eq(circles(), 0); wow.eq(iconCount(), 0)
end)

wow.test("drawareas off: the alerts, no circle", function()
	engage(); m.db.profile.drawareas = false; spawnEggs(); toHalf()
	wow.advance(1, 0.1); wow.eq(circles(), 0)
	wow.advance(8, 0.1); wow.eq(count(EGGS), 1); wow.eq(count(HATCH), 1)
end)

wow.test("no DLL: the alerts, no circle, no error", function()
	engage(false); spawnEggs(); toHalf()
	wow.advance(1, 0.1); wow.eq(next(models), nil); wow.eq(next(icons), nil)
	cast(SMALL1, "CAST", 42042)
	cast(BOSS, "START", 42037, 4500); wow.advance(1, 0.1); cast(BOSS, "CAST", 42037)
	wow.eq(next(icons), nil)
	wow.advance(8, 0.1); wow.eq(count(EGGS), 1); wow.eq(count(HATCH), 1)
end)

wow.test("no SuperWoW: no cast event, alerts and circles all the same", function()
	local superwow, autoloot = SUPERWOW_VERSION, SetAutoloot
	SUPERWOW_VERSION, SetAutoloot = nil, nil
	engage(); spawnEggs(); toHalf()
	wow.ok(not m:IsEventRegistered("UNIT_CASTEVENT"))
	wow.advance(1, 0.1); wow.eq(circles(), 3); shows(LARGE, 9, 10)
	wow.advance(10, 0.1); wow.eq(circles(), 0); wow.eq(iconCount(), 0)
	wow.eq(count(EGGS), 1); wow.eq(count(HATCH), 1)
	SUPERWOW_VERSION, SetAutoloot = superwow, autoloot
end)

----------------------------------------------------------------- icons
wow.test("an icon over each egg, with the time of the bar", function()
	engage(); spawnEggs(); toHalf()
	wow.advance(0.5, 0.1)
	wow.eq(iconCount(), 3)
	for _, g in ipairs({ SMALL1, SMALL2, LARGE }) do shows(g, 9.5, 10) end
	wow.eq(icon(LARGE).texture, "Interface\\Icons\\inv_egg_03")
	wow.ok(icon(LARGE).size > icon(SMALL1).size, "larger over the large one")
	wow.eq(icon(BOSS), nil)
	wow.advance(6.5, 0.1); shows(SMALL2, 3, 10)
	wow.advance(4, 0.1); wow.eq(iconCount(), 0, "gone after they hatched")
end)

wow.test("an egg found late shows the time really left", function()
	engage(); toHalf()
	wow.ok(m:IsWatchingCreatures("IncindisEggs"), "looked for")
	wow.advance(1, 0.1); spawnEggs(); world[LARGE] = nil
	wow.advance(0.4, 0.1); wow.eq(iconCount(), 2); shows(SMALL1, 8.6, 10)
	wow.advance(1, 0.1); world[LARGE] = { name = "Large Incendic Egg", entry = 52147 }
	wow.advance(0.4, 0.1); shows(LARGE, 7.2, 10); shows(SMALL1, 7.2, 10)
end)

wow.test("an egg out of sight and back: the time went on", function()
	engage(); spawnEggs(); toHalf(); wow.advance(1, 0.1)
	local egg = world[LARGE]
	world[LARGE] = nil; wow.advance(2, 0.1); wow.eq(icon(LARGE), nil)
	world[LARGE] = egg; wow.advance(1, 0.1); shows(LARGE, 6, 10)
end)

wow.test("hatched, killed or its cast cut: that icon goes, the others stay", function()
	engage(); spawnEggs(); toHalf(); wow.advance(1, 0.1)
	world[SMALL1].dead = true
	wow.advance(0.5, 0.1); wow.ok(not icon(SMALL1)); wow.eq(iconCount(), 2)
	cast(SMALL2, "FAIL", 42042); wow.ok(not icon(SMALL2)); wow.ok(icon(LARGE))
	wow.advance(1, 0.1); wow.eq(iconCount(), 1, "not put back")
	cast(LARGE, "CAST", 42044); wow.eq(iconCount(), 0)
end)

wow.test("Fire Nova: over Incindis for its cast, same end as the circle", function()
	engage()
	cast(BOSS, "CAST", 42036)
	wow.advance(1, 0.1); wow.ok(circle(BOSS)); wow.eq(iconCount(), 0, "not before the cast")
	cast(BOSS, "START", 42037, 4500)
	shows(BOSS, 4.5, 4.5); wow.eq(iconCount(), 1)
	wow.eq(icon(BOSS).texture, "Interface\\Icons\\spell_fire_selfdestruct")
	wow.advance(4.4, 0.1); shows(BOSS, 0.1, 4.5); wow.ok(circle(BOSS))
	cast(BOSS, "CAST", 42037); wow.eq(iconCount(), 0); wow.ok(not circle(BOSS))
end)

wow.test("Fire Nova cut, slowed, started again, or never told to end", function()
	engage()
	cast(BOSS, "START", 42037, 4500); wow.advance(1, 0.1)
	cast(BOSS, "FAIL", 42037); wow.eq(iconCount(), 0)
	cast(BOSS, "START", 42037, 6000); shows(BOSS, 6, 6)
	wow.advance(5, 0.1); wow.ok(circle(BOSS)); shows(BOSS, 1, 6)
	cast(BOSS, "START", 42037, 4500); shows(BOSS, 4.5, 4.5); wow.ok(circle(BOSS))
	wow.advance(4.8, 0.1); wow.ok(circle(BOSS) and icon(BOSS))
	wow.advance(0.6, 0.1); wow.eq(iconCount(), 0); wow.ok(not circle(BOSS))
	cast(BOSS, "START", 42037, 4500); m:Disengage(); wow.eq(iconCount(), 0)
end)

wow.test("worldicons off: the circles and alerts, no icon", function()
	engage(); m.db.profile.worldicons = false; spawnEggs(); toHalf()
	cast(BOSS, "START", 42037, 4500)
	wow.advance(1, 0.1); wow.eq(iconCount(), 0); wow.eq(circles(), 3); wow.ok(circle(BOSS))
	wow.eq(count(EGGS), 1)
end)

wow.test("drawareas off, or the areas switched off for all: the icons, no circle", function()
	engage(); m.db.profile.drawareas = false; spawnEggs(); toHalf()
	cast(BOSS, "START", 42037, 4500)
	wow.advance(1, 0.1); wow.eq(next(models), nil); wow.eq(iconCount(), 4)
	shows(SMALL1, 9, 10); shows(BOSS, 3.5, 4.5)
	engage(); BigWigsAreas.db.profile.draw = false; spawnEggs(); toHalf()
	wow.advance(1, 0.1); wow.eq(next(models), nil); wow.eq(iconCount(), 3)
	BigWigsAreas.db.profile.draw = true
end)

wow.test("both off: the eggs are not looked for", function()
	engage(); m.db.profile.drawareas, m.db.profile.worldicons = false, false; spawnEggs(); toHalf()
	wow.ok(not m:IsWatchingCreatures("IncindisEggs"))
	wow.advance(1, 0.1); wow.eq(circles(), 0); wow.eq(iconCount(), 0); wow.eq(count(EGGS), 1)
end)

wow.test("an older DLL: 1.2, icons without the time; before it, circles only", function()
	iconVersion = 1
	engage(); spawnEggs(); toHalf(); wow.advance(1, 0.1)
	wow.eq(iconCount(), 3); wow.eq(icon(LARGE).endsAt, nil); wow.eq(circles(), 3)
	iconVersion = nil
	engage(); spawnEggs(); toHalf(); cast(BOSS, "START", 42037, 4500); wow.advance(1, 0.1)
	wow.eq(iconCount(), 0); wow.eq(circles(), 3); wow.ok(circle(BOSS))
	iconVersion = 2
end)
wow.done()
