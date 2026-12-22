-- From the addon folder:
--   wowtest . Raids/AQ40 Raids/BWL Raids/MC Raids/Naxxramas Raids/Onyxia Raids/TMH Raids/ZG Raids/KarazhanUpper tools/tests/test_watched_modules.lua
-- The modules that follow a creature's target or health (WatchCreature) or wait for one to come
-- (OnCreatureAppear, MarkCreatures): real modules, with the client's events (ClassicAPI and
-- nampower), with SuperWoW alone and without any DLL.

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

----------------------------------------------------------------- the simulated world
local world, targets, raid, marks, enemy = {}, {}, {}, {}, {}
local guidUnits = true -- the client takes a GUID as a unit, and gives one
local function guidFor(u)
	if type(u) ~= "string" then return nil end
	if string.sub(u, 1, 2) == "0x" then
		if not guidUnits then error("Unknown unit name: " .. u) end
		local guid, more = string.sub(u, 1, 18), string.sub(u, 19)
		if more == "" then return world[guid] and guid end
		return world[guid] and world[guid].target
	end
	u = string.lower(u)
	if u == "player" then return raid[1] end
	local _, _, n, more = string.find(u, "^raid(%d+)(.*)$")
	if n then
		if more == "" then return raid[tonumber(n)] end
		u, n = "raid" .. n .. "target", string.sub(more, 7)
		return n == "" and targets[u] or n == "target" and world[targets[u] or ""] and world[targets[u]].target or nil
	end
	local _, _, owner = string.find(u, "^(target)target$")
	if owner then return world[targets.target or ""] and world[targets.target].target end
	return targets[u]
end
local function C(u) return world[guidFor(u) or ""] end
UnitName = function(u)
	local c = C(u)
	-- (as in game: a GUID out of sight has a name)
	return c and c.name or guidUnits and type(u) == "string" and string.len(u) == 18 and string.sub(u, 1, 2) == "0x" and "Unknown" or nil
end
UnitExists = function(u) if C(u) then return 1, guidUnits and guidFor(u) or nil end end
UnitIsDead = function(u) local c = C(u); return c and c.hp <= 0 and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitHealth = function(u) local c = C(u); return c and c.hp or 0 end
UnitHealthMax = function(u) return C(u) and 1000 or 0 end
UnitClass = function() return "Warrior", "WARRIOR" end
UnitIsUnit = function(a, b) return guidFor(a) and guidFor(a) == guidFor(b) and 1 or nil end
UnitIsEnemy = function(_, u) local c = C(u); return c and not c.friend and 1 or nil end
UnitIsPlayer = function(u) local g = guidFor(u); return g and string.sub(g, 1, 6) == "0x0000" and 1 or nil end
UnitAffectingCombat = function(u) local c = C(u); return c and c.combat and 1 or nil end
GetNumRaidMembers = function() return table.getn(raid) end
GetNumPartyMembers = function() return 0 end
GetRaidRosterInfo = function(i) local c = world[raid[i] or ""]; if c then return c.name, 2, 1, 60, "Warrior", "WARRIOR", "" end end
IsRaidLeader = function() return 1 end
IsRaidOfficer = function() return nil end
GetPlayerMapPosition = function() return 0, 0 end
local asked = 0
GetRaidTargetIndex = function(u) return marks[guidFor(u) or ""] end
SetRaidTarget = function(u, i)
	asked = asked + 1
	local g = guidFor(u)
	for k, m in pairs(marks) do if m == i then marks[k] = nil end end
	if g then marks[g] = i > 0 and i or nil end
end
SetRaidTargetIcon = SetRaidTarget
local function unitGUID(u) return C(u) and guidFor(u) end

-- "events": ClassicAPI and nampower; "guid": SuperWoW alone; "none": no DLL
local kind
local KINDS = CLASSIC_API_VERSION == nil and { "guid", "none" } or { "events", "guid", "none" }
local function install(k)
	kind, guidUnits = k, k ~= "none"
	for _, f in ipairs(wow.frames) do
		if k == "events" then f.RegisterGUIDEvent = nil else f.RegisterGUIDEvent = false end
	end
	UnitGUID = k == "events" and unitGUID or nil
end
local function fires(what, guid, a2)
	if kind == "events" then wow.fireGUID(what, guid, a2) end
	wow.advance(1.1, 0.05) -- (the fallback looks every 0.5 or 1 s)
end
local count = 0
-- a mob that raid member n targets
local function mob(name, n, hp, target)
	count = count + 1
	local g = string.format("0xF130%06X%06X", 4096 + count, count)
	world[g] = { name = name, hp = (hp or 100) * 10, target = target }
	if n then targets["raid" .. n .. "target"] = g end
	return g
end
local function setTarget(g, target) world[g].target = target; fires("UNIT_TARGET", g) end
local function setHealth(g, percent) world[g].hp = percent * 10; fires("UNIT_HEALTH", g) end
local function kill(g)
	world[g].hp = 0
	if kind == "events" then wow.fire("UNIT_DIED", g) end
	fires("UNIT_HEALTH", g)
end

----------------------------------------------------------------- the modules
local log, current = {}, nil
local SPIED = { "Message", "Bar", "RemoveBar", "WarningSign", "Sound", "Sync", "WorldMarker", "ClearWorldMarker", "SendBossDeathSync" }
local function hpBar(_, module, text, value) table.insert(log, { "hp", text, 100 - value }) end
local spy = {}
AceLibrary("AceEvent-2.0"):embed(spy)
spy:RegisterEvent("BigWigs_SetHPBar", function(module, text, value) hpBar(nil, module, text, value) end)
local function said(what, text)
	local n = 0
	for _, e in ipairs(log) do
		if e[1] == what and (not text or type(e[2]) == "string" and string.find(e[2], text, 1, true) or e[2] == text) then n = n + 1 end
	end
	return n
end
local function lastHp(text)
	local v
	for _, e in ipairs(log) do if e[1] == "hp" and e[2] == text then v = e[3] end end
	return v
end
local TANK, MAGE, ROGUE = "0x0000000000000A01", "0x0000000000000A02", "0x0000000000000A03"
local BB = AceLibrary("Babble-Boss-2.2")
local function start(k, name)
	if current then BigWigs:DisableModule(current:ToString()) end
	install(k)
	world, targets, marks, log = {}, {}, {}, {}
	raid = { "0x0000000000000A00", TANK, MAGE, ROGUE }
	for i, who in ipairs({ "Tester", "Tank", "Mage", "Rogue" }) do world[raid[i]] = { name = who, hp = 1000, combat = true } end
	wow.advance(60, 0.5) -- (past the sync throttles and the marks used lately)
	name = BB:HasTranslation(name) and BB[name] or name
	local m = BigWigs:GetModule(name)
	wow.ok(m, "module " .. name)
	for key, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[key] = true end end
	BigWigs:EnableModule(name)
	for _, what in ipairs(SPIED) do
		local what = what
		m[what] = function(_, a, b)
			table.insert(log, { what, a, b })
			if what == "WorldMarker" then return true end
		end
	end
	current, asked = m, 0
	return m, AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
end
local function watches() return (BigWigsCreatureWatch:Count()) + BigWigsCreatureAppear:Count() end
local function each(what, run)
	for _, k in ipairs(KINDS) do
		local k = k
		wow.test(what .. " (" .. k .. ")", function() run(k) end)
	end
end

----------------------------------------------------------------- the target
each("Ouro, Broodlord, Gri'lek: Skull on the boss's target, asked once per target", function(k)
	for _, boss in ipairs({ "Ouro", "Broodlord Lashlayer", "Gri'lek" }) do
		local m = start(k, boss)
		local g = mob(boss, 3, 100, TANK)
		m:Engage(); wow.advance(3)
		wow.eq(marks[TANK], 8, boss); wow.eq(asked, 1, boss)
		setTarget(g, MAGE); wow.advance(3)
		wow.eq(marks[MAGE], 8, boss)
		m:Disengage()
		asked = 0; setTarget(g, TANK); wow.eq(asked, 0, boss .. ": fight over")
		wow.eq(watches(), 0, boss)
	end
end)

each("Twins: a mark for each, whoever targets them", function(k)
	local m = start(k, "The Twin Emperors")
	local a, b = mob("Emperor Vek'lor", 2, 100, MAGE), mob("Emperor Vek'nilash", 3, 100, TANK)
	m:Engage(); wow.advance(1)
	wow.eq(marks[MAGE], 1); wow.eq(marks[TANK], 8)
	setTarget(b, ROGUE); wow.eq(marks[ROGUE], 8); wow.eq(marks[TANK], nil); wow.eq(marks[MAGE], 1)
	setTarget(a, TANK); wow.eq(marks[TANK], 1); wow.eq(marks[MAGE], nil)
end)

each("Razuvious: the first shout is counted from his first target", function(k)
	local m, L = start(k, "Instructor Razuvious")
	local g = mob("Instructor Razuvious", 3)
	m:Engage(); wow.advance(1)
	wow.eq(said("Bar", L["bar_shout"]), 0, "no target yet")
	setTarget(g, TANK); setTarget(g, MAGE)
	wow.eq(said("Bar", L["bar_shout"]), 1); wow.eq(watches(), 0)
end)

each("Shazzrah: another target is a blink", function(k)
	local m = start(k, "Shazzrah")
	local g = mob("Shazzrah", 3, 100, TANK)
	m:Engage(); m:EnableCheckBlink(); wow.advance(2)
	wow.eq(said("Sync", "Blink"), 0)
	setTarget(g, nil); wow.eq(said("Sync", "Blink"), 0, "no target: not yet")
	setTarget(g, MAGE); wow.eq(said("Sync", "Blink"), 1)
end)

----------------------------------------------------------------- the health
each("health bars: Thaddius' and Concavius' adds, Thekal's three", function(k)
	for _, c in ipairs({ { "Thaddius", { "Feugen", "Stalagg" } }, { "Concavius", { "Liang", "Gozzo" } },
		{ "High Priest Thekal", { "Zealot Zath", "Zealot Lor'Khan", "High Priest Thekal" } } }) do
		local m = start(k, c[1])
		local adds = {}
		for i, name in ipairs(c[2]) do adds[i] = mob(name, i) end
		m:Engage()
		if c[1] == "Concavius" then m:LiangAlive() end
		wow.advance(1.1)
		for i, name in ipairs(c[2]) do
			setHealth(adds[i], 90 - i * 10); wow.eq(lastHp(name), 90 - i * 10, name)
		end
		kill(adds[1]); wow.eq(lastHp(c[2][1]), 0, "dead")
		setHealth(adds[1], 40); wow.eq(lastHp(c[2][1]), 40, "back to life")
		m:Disengage(); wow.eq(watches(), 0, c[1])
	end
end)

each("Thekal: a resurrection resets the bars, those alive keep their own health", function(k)
	local m = start(k, "High Priest Thekal")
	local zath, lor = mob("Zealot Zath", 2), mob("Zealot Lor'Khan", 3)
	m:Engage(); wow.advance(1.1)
	setHealth(zath, 40); kill(lor)
	wow.fire("CHAT_MSG_MONSTER_EMOTE", "%s is resurrected by a nearby ally!", "Zealot Lor'Khan")
	wow.eq(lastHp("Zealot Zath"), 40, "at once"); wow.eq(lastHp("Zealot Lor'Khan"), 100)
	setHealth(lor, 100); wow.eq(lastHp("Zealot Lor'Khan"), 100)
	setHealth(lor, 90); wow.eq(lastHp("Zealot Lor'Khan"), 90); wow.eq(lastHp("Zealot Zath"), 40)
end)

each("C'Thun: the tentacles of the stomach, the second one from its own health", function(k)
	local m, L = start(k, "C'Thun")
	local a, b = mob("Flesh Tentacle", 2), mob("Flesh Tentacle", 3)
	m:Engage(); m:Phase2(); wow.advance(1.1)
	setHealth(a, 60); setHealth(b, 80); setHealth(a, 30)
	wow.eq(lastHp(L["hpBar_firstTentacle"]), 30); wow.eq(lastHp(L["hpBar_secondTentacle"]), 80)
	kill(a); m:FleshTentacleDead(); wow.advance(0.6)
	wow.eq(lastHp(L["hpBar_secondTentacle"]), 80, "not 100 until it is hit again")
	setHealth(b, 20)
	wow.eq(lastHp(L["hpBar_secondTentacle"]), 20); wow.eq(said("Message", "Second Tentacle"), 1)
end)

each("Incantagos, Gnarlmoon, Thaurissan: each warning once, at its health", function(k)
	local m, L = start(k, "Ley-Watcher Incantagos")
	local g = mob("Ley-Watcher Incantagos", 3); m:Engage(); wow.advance(1.1)
	setHealth(g, 39); wow.eq(said("Message", L["msg_curseWarning"]), 0)
	setHealth(g, 38); setHealth(g, 30); wow.eq(said("Message", L["msg_curseWarning"]), 1)

	m, L = start(k, "Keeper Gnarlmoon")
	g = mob("Keeper Gnarlmoon", 3); m:Engage(); wow.advance(1.1)
	setHealth(g, 72); wow.eq(said("Message", L["msg_midHp"]), 0)
	setHealth(g, 70); setHealth(g, 60); wow.eq(said("Message", L["msg_midHp"]), 1); wow.eq(said("Message", L["msg_lowHp"]), 0)
	setHealth(g, 37); setHealth(g, 36); wow.eq(said("Message", L["msg_lowHp"]), 1)

	m, L = start(k, "Sorcerer-Thane Thaurissan")
	g = mob("Sorcerer-Thane Thaurissan", 3); m:Engage(); wow.advance(1.1)
	setHealth(g, 79); wow.eq(said("Message", string.format(L["msg_floorwarn"], 75)), 0)
	setHealth(g, 78); setHealth(g, 76); wow.eq(said("Message", string.format(L["msg_floorwarn"], 75)), 1)
	setHealth(g, 53); wow.eq(said("Message", string.format(L["msg_floorwarn"], 50)), 1)
	setHealth(g, 28); wow.eq(said("Message", string.format(L["msg_floorwarn"], 25)), 1); wow.eq(watches(), 0)
end)

each("Four Horsemen: their health on the frame, 0 once dead", function(k)
	local m = start(k, "The Four Horsemen")
	local thane, zeliek = mob("Thane Korth'azz", 2), mob("Sir Zeliek", 3)
	m:Engage(); wow.advance(1.1)
	setHealth(thane, 50); setHealth(zeliek, 75)
	wow.eq(m.thaneHp, 50); wow.eq(m.zeliekHp, 75)
	kill(thane); wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Thane Korth'azz dies.")
	wow.eq(m.thaneHp, 0); setHealth(zeliek, 25); wow.eq(m.thaneHp, 0); wow.eq(m.zeliekHp, 25)
end)

each("Kronn: both health percents told, the fight ends when he is not hostile any more", function(k)
	local m = start(k, "Archdruid Kronn")
	local g, dream = mob("Archdruid Kronn", 2), mob("Dreamform of Kronn", 3)
	m:Engage(); wow.advance(1.1)
	setHealth(g, 42); setHealth(dream, 63)
	wow.eq(m.kronnHp, 42); wow.eq(m.dreamHp, 63)
	wow.eq(said("SendBossDeathSync"), 0)
	world[g].friend = true; wow.advance(3)
	wow.eq(said("SendBossDeathSync"), 1)
end)

----------------------------------------------------------------- those that come
each("Firelord, Axelus: each new spawn or warder gets the first free mark", function(k)
	if k == "none" then return end -- (a mark is asked by GUID)
	for _, c in ipairs({ { "Firelord", "Lava Spawn", 8 }, { "Broodcommander Axelus", "Onyxian Warder", 6 } }) do
		local m = start(k, c[1])
		if c[3] == 6 then m:Engage() end
		local a = mob(c[2], 2); wow.advance(0.5)
		wow.eq(marks[a], c[3], c[2])
		marks[TANK] = c[3] - 1 -- worn by a raid member
		local b = mob(c[2], 3); wow.advance(0.5)
		wow.eq(marks[b], c[3] - 2, c[2]); wow.eq(marks[a], c[3])
		marks[b] = nil; wow.advance(3.2); wow.eq(marks[b], c[3] - 2, c[2] .. ": taken off, put again")
		if c[3] == 6 then m:Disengage(); wow.eq(watches(), 0) end
	end
end)

each("Golemagg: the Core Ragers' targets, a mark each", function(k)
	if k == "none" then return end
	local m = start(k, "Golemagg the Incinerator")
	local a, b = mob("Core Rager", 2, 100, TANK), mob("Core Rager", 3, 100, MAGE)
	m:Engage(); m:StartRagerMarks(); wow.advance(0.5)
	wow.ok(marks[TANK] and marks[MAGE] and marks[TANK] ~= marks[MAGE], "both")
	local mark = marks[MAGE]
	setTarget(b, ROGUE); wow.eq(marks[ROGUE], mark); wow.eq(marks[MAGE], nil)
	kill(b); wow.eq(marks[ROGUE], nil, "dead: its mark goes")
	m:StopRagerMarks(); wow.eq(marks[TANK], nil); wow.eq(watches(), 0)
end)

each("Nefarian's totems, Taerar's shades: marked as they appear", function(k)
	if k == "none" then return end
	local m = start(k, "Nefarian")
	m:StartTotemMarks()
	local a, b = mob("Corrupted Healing Stream Totem V", 2), mob("Corrupted Stoneskin Totem VI", 3)
	wow.advance(0.5)
	wow.ok(marks[a] and marks[b] and marks[a] ~= marks[b], "both totems")
	wow.advance(60); wow.eq(BigWigsCreatureAppear:IsWatching(m, "totems"), false, "over with the call")

	m = start(k, "Taerar")
	m:StartShadeMarks()
	local s1, s2, s3 = mob("Shade of Taerar", 1), mob("Shade of Taerar", 2), mob("Shade of Taerar", 3)
	wow.advance(0.5)
	local got = {}
	for _, s in ipairs({ s1, s2, s3 }) do got[marks[s] or 0] = true end
	wow.ok(got[8] and got[7] and got[6], "Skull, Cross, Square"); wow.eq(watches(), 0, "all three: the search ends")
end)

each("Mar'li: the spider is marked and announced", function(k)
	local m = start(k, "High Priestess Mar'li")
	m:Engage(); m:EnableSpiderAddCheck(); wow.advance(1)
	wow.eq(said("Sync"), 0)
	local s = mob("Spawn of Mar'li", 4); wow.advance(0.5)
	wow.eq(marks[s], 8); wow.eq(said("Sync", "Spiders") + said("Sync", "spiders"), 1)
end)

each("Dark Reaver: the shadow of the emote gets a mark; none seen: announced without", function(k)
	if k == "none" then return end
	local m = start(k, "Dark Reaver of Karazhan")
	local told = {}
	m.LurkingShadowAnnounce = function(_, class, mark) table.insert(told, class .. " " .. tostring(mark)) end
	m:Engage()
	m:LurkingShadowMark("SHAMAN", "Tank"); wow.advance(1)
	wow.eq(told[1], nil, "waiting")
	local s = mob("Lurking Shadow", 3); wow.advance(0.5)
	wow.eq(marks[s], 8); wow.eq(told[1], "SHAMAN 8")
	m:LurkingShadowMark("DRUID", "Mage"); wow.advance(5)
	wow.eq(told[2], nil); wow.advance(2)
	wow.eq(told[2], "DRUID nil"); wow.eq(watches(), 0)
end)

----------------------------------------------------------------- those that need DucielPerf
each("Firemaw's jets and the Core Hounds: seen by DucielPerf", function(k)
	if k == "none" then return end
	local find = BigWigsAreas.FindNearbyCreatures
	BigWigsAreas.FindNearbyCreatures = function(_, name)
		local list = {}
		for g, c in pairs(world) do if c.name == name and c.hp > 0 then table.insert(list, g) end end
		return list
	end
	DP_GetNearbyCreatures = function() return {} end
	DP_UnitWorldPosition = function(g) if world[g] then return 10, 20, 30 end end

	local m = start(k, "Firemaw")
	m.CanPlaceWorldMarkers = function() return true end
	m:Engage(); wow.advance(1)
	local first = said("ClearWorldMarker")
	local jet = mob("Shadowflame Jet"); wow.advance(0.5)
	wow.eq(said("WorldMarker", 1), 1); wow.advance(3); wow.eq(said("WorldMarker"), 1, "once")
	local jet2 = mob("Shadowflame Jet"); wow.advance(0.5); wow.eq(said("WorldMarker", 2), 1)
	world[jet] = nil; wow.advance(0.5)
	wow.eq(said("ClearWorldMarker"), first + 1); wow.eq(said("ClearWorldMarker", 1) >= 1, true)

	m = start(k, "Ancient Core Hound")
	local a = mob("Ancient Core Hound"); local b = mob("Ancient Core Hound")
	wow.advance(1.1); wow.eq(said("Bar"), 0, "not in combat")
	world[a].combat = true; wow.advance(1.1); wow.eq(said("Bar"), 1)
	world[b].combat = true; marks[b] = 8; wow.advance(1.1); wow.eq(said("Bar"), 2); wow.eq(said("Bar", "Skull"), 1)
	wow.advance(3); wow.eq(said("Bar"), 2)
	BigWigs:DisableModule(m:ToString()); wow.eq(watches(), 0, "turned off"); current = nil
	BigWigsAreas.FindNearbyCreatures, DP_GetNearbyCreatures, DP_UnitWorldPosition = find, nil, nil
end)

wow.done()
