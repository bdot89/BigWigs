-- From the addon folder: wowtest . Raids/Onyxia tools/tests/test_axelus_shout.lua
-- Broodcommander Axelus, Commanding Shout (2.0.83): the bar from the pull and from each shout, the exact
-- one of a shout due at the end of the Chains cast, the warning for a caster within 10 yards only, the
-- circle on the ground for every caster, one sync for a shout however it is seen. The /reload is in test_reload.lua.

local class, role, at, hp = "MAGE", "ranged", 5, 100
UnitClass = function() return class, class end
local boss = "0xF13000BF7A000001"
local present = true
local unitName, unitExists = UnitName, UnitExists
UnitName = function(u) if u == boss then return "Broodcommander Axelus" end return unitName(u) end
UnitExists = function(u) if u == boss then return present and 1 or nil, boss end return unitExists(u) end
UnitIsDeadOrGhost = function(u) return u == "player" and hp == 0 and 1 or nil end
wow.advance(20)
BigWigs:ToggleActive(true)
BigWigs.PlayerRole = function() return role, "talents" end
BigWigs.SendChat = function() end
BigWigsAreas.FindNearbyCreature = function() return present and boss or nil end
local function dll()
	DP_UnitWorldPosition = function(u) if u == boss then return at, 0, 0, 0, 1, 3 end return 0, 0, 0, 0, 1, 2 end
end
dll()

local m = BigWigs:GetModule("Broodcommander Axelus")
local L = AceLibrary("AceLocale-2.2"):new("BigWigsBroodcommander Axelus")
local POSSIBLE, CHAINS = L["bar_shoutPossible"], L["bar_shoutChains"]

local sent, told, others = {}, {}, {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_OnYouText", function(text) table.insert(told, { text, GetTime() }) end)
watcher:RegisterEvent("BigWigs_Message", function(text) if string.find(text, "Commanding Shout", 1, true) then table.insert(others, text) end end)
watcher:RegisterEvent("BigWigs_SendSync", function(s) if string.find(s, "AxelusShout", 1, true) then table.insert(sent, s) end end)

local t0
local function pull(wait)
	if BigWigs:IsModuleActive(m) then m:Disable() wow.advance(10) end
	BigWigs:EnableModule(m:ToString())
	wow.advance(1)
	m:Engage()
	t0 = GetTime()
	sent, told, others = {}, {}, {}
end
local function to(t) wow.advance(t0 + t - GetTime()) end -- (seconds since the pull)
local function shout() m:UNIT_CASTEVENT(boss, "", "START", 47404, 50) m:UNIT_CASTEVENT(boss, "", "CAST", 47404, 0) end
local function chains() m:UNIT_CASTEVENT(boss, "", "START", 41537, 5000) end
local function bar(text)
	for _, b in ipairs(BigWigsBars:GetBars(m)) do if b.text == text then return b end end
end
local function near(a, b, what) wow.ok(a and math.abs(a - b) < 0.2, (what or "") .. " " .. tostring(a) .. " / " .. b) end
local function endsAt(text, t) local b = bar(text) wow.ok(b, "bar " .. text) if b then near(b.ends - t0, t, text) end end
local function reset() class, role, at, hp, present = "MAGE", "ranged", 5, 100, true m.db.profile.shout = true dll() end

wow.test("the first one: possible 12 s after the pull, a warning then, once", function()
	pull()
	endsAt(POSSIBLE, 12)
	wow.eq(bar(POSSIBLE).kind, "BigWigs_StartIntervalBar")
	to(11.7)
	wow.eq(table.getn(told), 0)
	to(17)
	wow.eq(table.getn(told), 1)
	wow.eq(told[1][1], L["msg_shoutPossible"])
	near(told[1][2] - t0, 12, "told at")
	wow.eq(table.getn(others), 0, "nothing for the raid warnings, no usual message")
end)

wow.test("the next ones: 12 s from each shout, nothing told at the shout", function()
	to(17.5) shout()
	endsAt(POSSIBLE, 29.5)
	to(29.2)
	wow.eq(table.getn(told), 1)
	to(31)
	wow.eq(table.getn(told), 2)
	to(31.5) shout()
	endsAt(POSSIBLE, 43.5)
end)

wow.test("a shout before the bar's end stops the warning of the one before", function()
	pull()
	to(11.9) shout()
	to(23)
	wow.eq(table.getn(told), 0)
	to(24.2)
	wow.eq(table.getn(told), 1)
end)

wow.test("one sync for a shout seen by its cast and by its hits, on others too, and one that hits nobody", function()
	pull()
	to(14) shout()
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Broodcommander Axelus's Commanding Shout hits Leader for 1500.")
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Broodcommander Axelus's Commanding Shout was resisted by Other.")
	wow.eq(table.getn(told), 1)
	endsAt(POSSIBLE, 26)
	to(14.5)
	wow.fire("CHAT_MSG_ADDON", "BigWigs", "AxelusShout30144", "RAID", "Leader")
	endsAt(POSSIBLE, 26)
end)

wow.test("without SuperWoW: by the combat log, or the sync of another raider", function()
	for _, how in ipairs({
		function() wow.fire("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Broodcommander Axelus's Commanding Shout hits you for 1500.") end,
		function() wow.fire("CHAT_MSG_ADDON", "BigWigs", "AxelusShout30144", "RAID", "Leader") end,
	}) do
		pull()
		to(15) how()
		endsAt(POSSIBLE, 27)
	end
end)

wow.test("too far, or not a caster: the bar, no warning", function()
	for _, case in ipairs({
		{ far = 10.5 }, { class = "WARRIOR", role = "melee" }, { class = "ROGUE", role = "melee" }, { class = "HUNTER", role = "ranged" },
		{ class = "PALADIN", role = "melee" }, { class = "SHAMAN", role = "melee" }, { class = "DRUID", role = "tank" }, { dead = true }, { gone = true },
	}) do
		reset()
		class, role, at = case.class or class, case.role or role, case.far or at
		if case.dead then hp = 0 end
		if case.gone then present = false end
		pull()
		endsAt(POSSIBLE, 12)
		to(17)
		wow.eq(table.getn(told), 0, (case.class or "") .. " " .. (case.role or "") .. tostring(case.far))
	end
	reset()
end)

wow.test("healers and casters near him, a role not known", function()
	for _, case in ipairs({ { "PRIEST", "healer" }, { "PALADIN", "healer" }, { "DRUID", "ranged" }, { "WARLOCK", "ranged" }, { "SHAMAN", nil } }) do
		class, role, at = case[1], case[2], 9.9
		pull()
		to(13)
		wow.eq(table.getn(told), 1, case[1])
	end
	reset()
end)

wow.test("without DucielPerf nor UnitXP_SP3: the client's check, on his unit", function()
	DP_UnitWorldPosition = nil
	local check, close = CheckInteractDistance, nil
	CheckInteractDistance = function(u, i) wow.eq(u, boss) wow.eq(i, 3) return close end
	pull() to(13)
	wow.eq(table.getn(told), 0)
	close = 1
	pull() to(13)
	wow.eq(table.getn(told), 1)
	CheckInteractDistance = check
	reset()
end)

wow.test("due during the Chains cast: the exact bar, and the warning 3 s before their end", function()
	pull()
	to(14) shout()
	to(24) chains() -- ends at 29, 15 s after the shout
	wow.ok(not bar(POSSIBLE), "no more possible")
	endsAt(CHAINS, 29)
	to(28.9)
	wow.eq(table.getn(told), 2) -- (the first one: 12 s after the pull)
	wow.eq(told[2][1], "Commanding Shout possible - stop casting")
	near(told[2][2] - t0, 26, "told at")
	to(29.1) shout()
	wow.ok(not bar(CHAINS))
	endsAt(POSSIBLE, 41.1)
end)

wow.test("already possible when the Chains cast starts: the exact bar, no second warning", function()
	pull()
	to(14) shout()
	to(27) chains()
	endsAt(CHAINS, 32)
	to(33)
	wow.eq(table.getn(told), 2)
	wow.eq(told[2][1], L["msg_shoutPossible"])
end)

wow.test("Chains that end too early for it: the bar goes on", function()
	pull()
	to(14) shout()
	to(21) chains() -- ends at 26, 12 s after
	wow.ok(not bar(CHAINS))
	endsAt(POSSIBLE, 26)
	to(27)
	wow.eq(table.getn(told), 2)
	-- and long after the last one seen: one was missed, nothing is known
	to(46) chains()
	wow.ok(not bar(CHAINS))
end)

wow.test("the option off: no bar, no warning, turned off in the fight too", function()
	m.db.profile.shout = false
	pull()
	wow.ok(not bar(POSSIBLE))
	to(11) shout()
	to(18) chains()
	wow.ok(not bar(POSSIBLE) and not bar(CHAINS))
	to(30)
	wow.eq(table.getn(told), 0)
	m.db.profile.shout = true
	pull()
	to(5)
	m.db.profile.shout = false
	to(13)
	wow.eq(table.getn(told), 0)
	reset()
end)

wow.test("the end of the fight takes all of it off", function()
	pull()
	to(14) shout()
	m:Disengage()
	wow.ok(not bar(POSSIBLE))
	wow.advance(15)
	wow.eq(table.getn(told), 1)
end)

----------------------------------------------------------------- the circle
local shapes, nextId = {}, 0
local function circle()
	local n, last = 0, nil
	for _, s in pairs(shapes) do n = n + 1 last = s end
	return n, last
end
local function drawing()
	dll()
	DP_SpawnModel = function() return nil end
	DP_ShapeModelPath = function() return nil end
	DP_AttachModel = function() return nil end
	DP_RemoveModel = function(id) shapes[id] = nil return 1 end
	DP_SpawnGroundShape = function(spec, x, y) nextId = nextId + 1 shapes[nextId] = { radius = spec.radius, shape = spec.shape, x = x } return nextId end
	DP_AttachGroundShape = function(spec) return DP_SpawnGroundShape(spec, at, 0) end
	DP_GetModelStats = function() return { scanVersion = 2, groundShapesFreed = 0 } end
end
wow.units.target = { name = "Broodcommander Axelus", npc = true, hostile = true, health = 100, healthMax = 100, inCombat = true }

wow.test("the circle: 10 yards, from the moment the shout is possible until it comes, near him or not", function()
	reset() drawing()
	for _, far in ipairs({ 5, 30 }) do
		at = far
		pull()
		to(11.7)
		wow.eq(circle(), 0, "not yet")
		to(12.5)
		local n, s = circle()
		wow.eq(n, 1) wow.eq(s.radius, 10) wow.eq(s.shape, "circle")
		wow.eq(table.getn(told), far == 5 and 1 or 0)
		to(15)
		wow.eq(circle(), 1, "still there")
		shout()
		wow.eq(circle(), 0, "gone with the shout")
		to(26.8)
		wow.eq(circle(), 0)
		to(27.5)
		wow.eq(circle(), 1, "the next one")
	end
end)

wow.test("the circle comes 3 s before the end of the Chains cast when the shout does", function()
	pull() to(14) shout() to(24) chains()
	to(25.8) wow.eq(circle(), 0)
	to(26.5) wow.eq(circle(), 1)
	to(29.1) shout() wow.eq(circle(), 0)
end)

wow.test("no circle for who does not cast; it stays without the bar and the warning", function()
	class, role = "ROGUE", "melee"
	pull() to(13)
	wow.eq(circle(), 0)
	reset() drawing()
	m.db.profile.shout = false
	pull() to(13)
	wow.eq(circle(), 1)
	wow.eq(table.getn(told), 0)
	m.db.profile.shout = true
end)

wow.test("its option: off at once, back at once if the shout is still possible, else at the next one", function()
	pull() to(13)
	wow.eq(circle(), 1)
	m:SetOption("drawareas", false)
	wow.eq(circle(), 0)
	wow.advance(1)
	wow.eq(circle(), 0)
	m:SetOption("drawareas", true)
	wow.eq(circle(), 1)
	to(16) shout()
	m:SetOption("drawareas", false)
	m:SetOption("drawareas", true)
	wow.eq(circle(), 0)
	m:SetOption("drawareas", false)
	to(29)
	wow.eq(circle(), 0)
	m:SetOption("drawareas", true)
	wow.eq(circle(), 1)
end)

wow.test("it goes at a wipe or his death, and after a shout nobody saw", function()
	pull() to(13)
	wow.eq(circle(), 1)
	m:Disengage()
	wow.eq(circle(), 0)
	wow.advance(2)
	wow.eq(circle(), 0)
	pull() to(13)
	BigWigs:TriggerEvent("BigWigs_RecvSync", m:GetBossDeathSync(), "Broodcommander Axelus", "Leader")
	wow.advance(0.5)
	wow.ok(not m.engaged)
	wow.eq(circle(), 0)
	pull() to(23.5)
	wow.eq(circle(), 1)
	to(24.5)
	wow.eq(circle(), 0)
end)

wow.test("without DucielPerf: no circle, no error, the warning as before", function()
	for _, f in ipairs({ "DP_SpawnModel", "DP_ShapeModelPath", "DP_AttachModel", "DP_RemoveModel", "DP_SpawnGroundShape", "DP_AttachGroundShape", "DP_GetModelStats", "DP_UnitWorldPosition" }) do setglobal(f, nil) end
	UnitXP = nil
	CheckInteractDistance = function() return 1 end
	shapes = {}
	pull() to(16) shout()
	to(29)
	wow.eq(circle(), 0)
	wow.eq(table.getn(told), 2)
end)
