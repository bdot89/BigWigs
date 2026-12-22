-- From the addon folder: wowtest . Raids/AQ40 Raids/Naxxramas Raids/KarazhanUpper tools/tests/test_raid_marks.lua
-- Raid marks: the Core remembers and gives back the marks the modules put on players
-- (#13, #84, #89, #105, #106, #131, #132). A small raid is simulated: SetRaidTarget is
-- queued and only applied by flush() (the server's answer), so GetRaidTargetIndex can
-- be stale like in game; a mark is worn by one unit at a time.

local roster = { "Leader", "Assist", "Alice", "Bob", "Carol", "Dave" }
local marks, queue, sent = {}, {}, {}
local me = "Leader"
local leader, officer = true, false
local target, targettarget = nil, nil
local now = 1000

local function idx(unit)
	local _, _, n = string.find(string.lower(unit), "^raid(%d+)$")
	return tonumber(n or "")
end

local realUnitName = UnitName
UnitName = function(unit)
	if type(unit) ~= "string" then return realUnitName(unit) end
	local u = string.lower(unit)
	if u == "player" then return me end
	if u == "target" then return target end
	if u == "targettarget" then return targettarget end
	local n = idx(u)
	if n then return roster[n] end
	if string.find(u, "^raid%d+target") then return nil end
	return realUnitName(unit)
end
UnitExists = function(unit) if UnitName(unit) then return 1 end end
GetNumRaidMembers = function() return table.getn(roster) end
IsRaidLeader = function() return leader end
IsRaidOfficer = function() return officer end
GetTime = function() return now end
GetRaidTargetIndex = function(unit)
	local n = idx(unit)
	local m = n and marks[roster[n]]
	if m and m > 0 then return m end
	return nil
end
SetRaidTarget = function(unit, m)
	local n = idx(unit)
	if n then
		table.insert(queue, { roster[n], m })
		table.insert(sent, { roster[n], m })
	end
end
SetRaidTargetIcon = SetRaidTarget

local function flush()
	for _, q in ipairs(queue) do
		if leader or officer then
			if q[2] ~= 0 then
				for name, m in pairs(marks) do
					if m == q[2] then marks[name] = nil end
				end
			end
			marks[q[1]] = (q[2] ~= 0) and q[2] or nil
		end
	end
	queue = {}
end
local function setup(m0)
	marks, queue, sent = {}, {}, {}
	for k, v in pairs(m0 or {}) do marks[k] = v end
	me, leader, officer = "Leader", true, false
	now = now + 100
end
local function mark(name) return marks[name] or 0 end
local function nsent() return table.getn(sent) end

-- module with its side effects muted
local muted = { "Message", "Bar", "IntervalBar", "WarningSign", "RemoveWarningSign", "Sound", "RemoveBar",
	"DelayedMessage", "DelayedBar", "CancelDelayedBar", "DelayedIntervalBar", "Sync", "SetCandyBarOnClick",
	"KeepArea", "RemoveArea", "Area" }
local scheduled
local function mod(name)
	local m = BigWigs:GetModule(name)
	wow.ok(m, "module " .. name)
	for _, k in ipairs(muted) do
		m[k] = function() end
	end
	m.ScheduleEvent = function(self, id, fn, delay, a, b) table.insert(scheduled, { id, fn, delay, a, b }) end
	m.CancelScheduledEvent = function() end
	for k, v in pairs(m.db.profile) do
		if type(v) == "boolean" then m.db.profile[k] = true end
	end
	m.storedPlayerMarks, m.initialPlayerMarks = {}, {}
	scheduled = {}
	return m
end

-- Core -------------------------------------------------------------------------------

wow.test("leader: the mark goes back on fade", function()
	setup({ Alice = 1 })
	local m = mod("Kel'Thuzad")
	wow.ok(m:SetRaidTargetForPlayer("Alice", 8))
	flush(); wow.eq(mark("Alice"), 8)
	wow.ok(m:RestorePreviousRaidTargetForPlayer("Alice"))
	flush(); wow.eq(mark("Alice"), 1)
end)

wow.test("assistant: marks and gives back too", function()
	setup({ Alice = 1 })
	leader, officer, me = false, true, "Assist"
	local m = mod("Kel'Thuzad")
	wow.ok(m:SetRaidTargetForPlayer("Alice", "Skull"))
	flush(); wow.eq(mark("Alice"), 8)
	m:RestorePreviousRaidTargetForPlayer("Alice")
	flush(); wow.eq(mark("Alice"), 1)
end)

wow.test("plain raid member: sends nothing", function()
	setup({ Alice = 1 })
	leader, officer, me = false, false, "Bob"
	local m = mod("Kel'Thuzad")
	wow.ok(not m:SetRaidTargetForPlayer("Alice", 8))
	wow.ok(not m:RestorePreviousRaidTargetForPlayer("Alice"))
	wow.eq(nsent(), 0)
end)

wow.test("a mark put by a player during the effect is kept", function()
	setup({ Alice = 1 })
	local m = mod("Kel'Thuzad")
	m:SetRaidTargetForPlayer("Alice", 8); flush()
	marks.Alice = 5 -- someone puts the Moon on her meanwhile
	local before = nsent()
	wow.ok(not m:RestorePreviousRaidTargetForPlayer("Alice"))
	wow.eq(nsent(), before); flush(); wow.eq(mark("Alice"), 5)
end)

wow.test("a previous mark given to someone else is not taken back", function()
	setup({ Alice = 1 })
	local m = mod("Kel'Thuzad")
	m:SetRaidTargetForPlayer("Alice", 8); flush()
	marks.Bob = 1 -- the Star went to Bob meanwhile
	m:RestorePreviousRaidTargetForPlayer("Alice"); flush()
	wow.eq(mark("Alice"), 0); wow.eq(mark("Bob"), 1)
end)

wow.test("the raid member the mark was taken from gets it back", function()
	setup({ Bob = 8, Alice = 2 })
	local m = mod("Kel'Thuzad")
	m:SetRaidTargetForPlayer("Alice", 8); flush()
	wow.eq(mark("Bob"), 0)
	m:RestorePreviousRaidTargetForPlayer("Alice"); flush()
	wow.eq(mark("Alice"), 2); wow.eq(mark("Bob"), 8)
end)

wow.test("one mark moving between two targets: both get theirs back", function()
	setup({ Alice = 1 })
	local m = mod("Kel'Thuzad")
	m:SetRaidTargetForPlayer("Alice", 8); flush()
	m:SetRaidTargetForPlayer("Bob", 8); flush()
	wow.eq(mark("Alice"), 0); wow.eq(mark("Bob"), 8)
	m:RestorePreviousRaidTargetForPlayer("Alice"); flush()
	wow.eq(mark("Alice"), 1)
	m:RestorePreviousRaidTargetForPlayer("Bob"); flush()
	wow.eq(mark("Bob"), 0); wow.eq(mark("Alice"), 1)
end)

wow.test("give back then mark another at once (stale reads): no mark comes back wrongly", function()
	setup({ Alice = 1 })
	local m = mod("C'Thun")
	m:SetRaidTargetForPlayer("Alice", 8); flush()
	m:RestorePreviousRaidTargetForPlayer("Alice")
	m:SetRaidTargetForPlayer("Bob", 8) -- Alice still shows the Skull here
	flush(); wow.eq(mark("Alice"), 1); wow.eq(mark("Bob"), 8)
	m:RestorePreviousRaidTargetForPlayer("Bob"); flush()
	wow.eq(mark("Bob"), 0); wow.eq(mark("Alice"), 1)
end)

wow.test("mark then give back the previous one at once (stale reads)", function()
	setup({ Alice = 1 })
	local m = mod("C'Thun")
	m:SetRaidTargetForPlayer("Alice", 8); flush()
	m:SetRaidTargetForPlayer("Bob", 8)
	m:RestorePreviousRaidTargetForPlayer("Alice") -- Alice still shows the Skull here
	flush(); wow.eq(mark("Alice"), 1); wow.eq(mark("Bob"), 8)
end)

-- the same mark put on two players before the server answers the first
wow.test("same mark on two players at once: both get theirs back, in either order", function()
	for _, order in ipairs({ { "Alice", "Bob" }, { "Bob", "Alice" } }) do
		setup({ Alice = 1, Bob = 2 })
		local m = mod("Kel'Thuzad")
		m:SetRaidTargetForPlayer("Alice", 8); m:SetRaidTargetForPlayer("Bob", 8); flush()
		wow.eq(mark("Alice"), 0); wow.eq(mark("Bob"), 8)
		m:RestorePreviousRaidTargetForPlayer(order[1]); flush()
		m:RestorePreviousRaidTargetForPlayer(order[2]); flush()
		wow.eq(mark("Alice"), 1, order[1] .. " first"); wow.eq(mark("Bob"), 2, order[1] .. " first")
	end
end)

wow.test("same mark on two players at once: both marks go back together (end of fight)", function()
	setup({ Alice = 1, Bob = 2 })
	local m = mod("Kel'Thuzad")
	m:SetRaidTargetForPlayer("Alice", 8); m:SetRaidTargetForPlayer("Bob", 8); flush()
	m:RestoreAllRaidTargets(); flush()
	wow.eq(mark("Alice"), 1); wow.eq(mark("Bob"), 2)
end)

wow.test("same mark on three players at once, taken from a fourth: all get theirs back", function()
	setup({ Alice = 1, Bob = 2, Carol = 3, Dave = 8 })
	local m = mod("Kel'Thuzad")
	for _, p in ipairs({ "Alice", "Bob", "Carol" }) do m:SetRaidTargetForPlayer(p, 8) end
	flush(); wow.eq(mark("Carol"), 8); wow.eq(mark("Dave"), 0)
	for _, p in ipairs({ "Bob", "Alice", "Carol" }) do m:RestorePreviousRaidTargetForPlayer(p); flush() end
	wow.eq(mark("Alice"), 1); wow.eq(mark("Bob"), 2); wow.eq(mark("Carol"), 3); wow.eq(mark("Dave"), 8)
end)

wow.test("same mark on two players at once, then someone marks the first: theirs is kept", function()
	setup({ Alice = 1, Bob = 2 })
	local m = mod("Kel'Thuzad")
	m:SetRaidTargetForPlayer("Alice", 8); m:SetRaidTargetForPlayer("Bob", 8); flush()
	marks.Alice = 5
	m:RestorePreviousRaidTargetForPlayer("Alice"); flush(); wow.eq(mark("Alice"), 5)
	m:RestorePreviousRaidTargetForPlayer("Bob"); flush(); wow.eq(mark("Bob"), 2)
end)

wow.test("a recorded mark that is out of date: nothing given back, nothing taken off", function()
	-- the server refused it; later the same mark goes to Bob, and Alice's Star is taken off by hand
	setup({ Alice = 1, Bob = 2 })
	local m = mod("Kel'Thuzad")
	m:SetRaidTargetForPlayer("Alice", 8); queue = {}
	now = now + 3
	m:SetRaidTargetForPlayer("Bob", 8); flush()
	wow.eq(mark("Alice"), 1)
	marks.Alice = nil
	local before = nsent()
	m:RestorePreviousRaidTargetForPlayer("Alice"); wow.eq(nsent(), before)
	m:RestorePreviousRaidTargetForPlayer("Bob"); flush(); wow.eq(mark("Bob"), 2)
	-- taken off (nil) or changed (5) by hand just before the same mark goes to Bob
	for _, byHand in ipairs({ 0, 5 }) do
		setup({ Alice = 1, Bob = 2 })
		m = mod("Kel'Thuzad")
		m:SetRaidTargetForPlayer("Alice", 8); flush()
		marks.Alice = byHand ~= 0 and byHand or nil
		m:SetRaidTargetForPlayer("Bob", 8); flush()
		before = nsent()
		m:RestorePreviousRaidTargetForPlayer("Alice")
		wow.eq(nsent(), before); wow.eq(mark("Alice"), byHand)
		m:RestorePreviousRaidTargetForPlayer("Bob"); flush(); wow.eq(mark("Bob"), 2)
	end
end)

wow.test("same mark on two players at once, refused by the server: nobody loses theirs", function()
	setup({ Alice = 1, Bob = 2 })
	local m = mod("Kel'Thuzad")
	m:SetRaidTargetForPlayer("Alice", 8); m:SetRaidTargetForPlayer("Bob", 8); queue = {}
	m:RestoreAllRaidTargets(); flush()
	wow.eq(mark("Alice"), 1); wow.eq(mark("Bob"), 2)
end)

-- two clients (leader and assistant) run the same module
local function twoClients(order)
	setup({ Alice = 1 })
	local m = mod("Kel'Thuzad")
	local A, B = {}, {}
	local function as(client, f)
		if client == "A" then me, leader, officer = "Leader", true, false; m.storedPlayerMarks = A
		else me, leader, officer = "Assist", false, true; m.storedPlayerMarks = B end
		f()
	end
	return m, as, order
end

wow.test("leader and assistant both mark at once, then both give back", function()
	local m, as = twoClients()
	as("A", function() m:SetRaidTargetForPlayer("Alice", 8) end)
	as("B", function() m:SetRaidTargetForPlayer("Alice", 8) end) -- before the server answers
	leader = true; flush(); wow.eq(mark("Alice"), 8)
	as("A", function() m:RestorePreviousRaidTargetForPlayer("Alice") end)
	as("B", function() m:RestorePreviousRaidTargetForPlayer("Alice") end)
	leader = true; flush(); wow.eq(mark("Alice"), 1)
end)

wow.test("assistant marks after the leader's mark arrived: only the leader gives back", function()
	local m, as = twoClients()
	as("A", function() m:SetRaidTargetForPlayer("Alice", 8) end)
	leader = true; flush()
	as("B", function() m:SetRaidTargetForPlayer("Alice", 8) end)
	leader = true; flush()
	as("A", function() m:RestorePreviousRaidTargetForPlayer("Alice") end)
	as("B", function() m:RestorePreviousRaidTargetForPlayer("Alice") end) -- stale: still the Skull
	leader = true; flush(); wow.eq(mark("Alice"), 1)
end)

wow.test("assistant alone gives back what the leader's client did not see", function()
	local m, as = twoClients()
	as("B", function() m:SetRaidTargetForPlayer("Alice", 8) end)
	leader = true; flush()
	as("B", function() m:RestorePreviousRaidTargetForPlayer("Alice") end)
	leader = true; flush(); wow.eq(mark("Alice"), 1)
end)

wow.test("end of fight: placed marks go back, pull marks come back, player changes on marked players kept", function()
	setup({ Alice = 1, Carol = 5, Dave = 3 })
	local m = mod("Kel'Thuzad")
	m.bossSync = m.bossSync or "x"
	m.engaged = nil
	local enable = BigWigs.IsModuleActive
	BigWigs.IsModuleActive = function() return true end
	local engage = m.OnEngage; m.OnEngage = function() end
	local dis = m.OnDisengage; m.OnDisengage = function() end
	local start = BigWigsBossRecords.StartBossfight; BigWigsBossRecords.StartBossfight = function() end
	m:Engage()
	m:SetRaidTargetForPlayer("Alice", 8)
	m:SetRaidTargetForPlayer("Dave", 7)
	flush()
	marks.Carol = nil -- a module without the helpers took her Moon off
	marks.Dave = 6 -- someone put the Square on Dave during the effect
	m:Disengage()
	flush()
	BigWigs.IsModuleActive, m.OnEngage, m.OnDisengage, BigWigsBossRecords.StartBossfight = enable, engage, dis, start
	wow.eq(mark("Alice"), 1); wow.eq(mark("Carol"), 5); wow.eq(mark("Dave"), 6)
end)

wow.test("Icon/RemoveIcon (RaidIcon plugin) give the previous mark back", function()
	setup({ Alice = 1 })
	BigWigsRaidIcon.db.profile.place = true
	BigWigsRaidIcon:BigWigs_SetRaidIcon("Alice", 3); flush()
	wow.eq(mark("Alice"), 3)
	BigWigsRaidIcon:BigWigs_RemoveRaidIcon(); flush()
	wow.eq(mark("Alice"), 1)
end)

-- Modules ----------------------------------------------------------------------------

wow.test("#84/#105 Kel'Thuzad: a death does not clear an unrelated mark", function()
	setup({ Bob = 6 })
	local m = mod("Kel'Thuzad")
	m:McFade("Bob"); m:DetonateFade("Bob")
	wow.eq(nsent(), 0)
end)

wow.test("#84 Kel'Thuzad: Detonate Skull and MC slot marks go back", function()
	setup({ Alice = 2, Bob = 5 })
	local m = mod("Kel'Thuzad")
	m:Detonate("Alice"); flush(); wow.eq(mark("Alice"), 8)
	m:DetonateFade("Alice"); flush(); wow.eq(mark("Alice"), 2)
	m:Mc("Bob"); flush()
	local slot = mark("Bob")
	wow.ok(slot >= 1 and slot <= 4, "MC slot mark")
	m:McFade("Bob"); flush(); wow.eq(mark("Bob"), 5)
end)

wow.test("#84 Grobbulus: the Skull on the injected player goes back", function()
	setup({ Alice = 4 })
	local m = mod("Grobbulus")
	m:Inject("Alice"); flush(); wow.eq(mark("Alice"), 8)
	m:InjectFade("Alice"); flush(); wow.eq(mark("Alice"), 4)
end)

wow.test("#105/#106 Kazzak: unrelated death sends nothing, Mark and Twisted Reflection go back", function()
	setup({ Alice = 2, Bob = 3, Carol = 5 })
	local m = mod("Lord Kazzak")
	m:RandomDeath("Carol"); wow.eq(nsent(), 0)
	m:MarkOfKazzak("Alice"); m:TwistedReflection("Bob"); flush()
	wow.eq(mark("Alice"), 8); wow.eq(mark("Bob"), 6)
	m:RandomDeath("Alice"); m:TwistedReflectionFade("Bob"); flush()
	wow.eq(mark("Alice"), 2); wow.eq(mark("Bob"), 3)
end)

wow.test("#105/#106 Twilight Corrupter and Doctor Weavil: Triangle goes back", function()
	setup({ Alice = 2 })
	local m = mod("Twilight Corrupter")
	m:CreatureOfNightmare("Alice"); flush(); wow.eq(mark("Alice"), 4)
	m:CreatureOfNightmareFade("Carol"); wow.eq(nsent(), 1)
	m:CreatureOfNightmareFade("Alice"); flush(); wow.eq(mark("Alice"), 2)
	local w = mod("Doctor Weavil")
	w:Mc("Bob"); flush(); wow.eq(mark("Bob"), 4)
	w:McFade("Bob"); flush(); wow.eq(mark("Bob"), 0)
end)

wow.test("#131 AQ40 MCs: Skeram, Mindslayer, Brainwasher give the mark back", function()
	setup({ Alice = 1, Bob = 2, Carol = 3 })
	local s, ms, bw = mod("The Prophet Skeram"), mod("Qiraji Mindslayer"), mod("Qiraji Brainwasher")
	s:MC("Alice"); flush(); wow.eq(mark("Alice"), 4)
	s:McFade("Alice"); flush(); wow.eq(mark("Alice"), 1)
	ms:Mc("Bob"); flush(); wow.eq(mark("Bob"), 4)
	ms:McFade("Bob"); flush(); wow.eq(mark("Bob"), 2)
	bw:Mc("Carol"); flush(); wow.eq(mark("Carol"), 6)
	bw:McFade("Carol"); flush(); wow.eq(mark("Carol"), 3)
end)

wow.test("#131 Twins and Ouro: the target mark follows, the previous target gets theirs back", function()
	setup({ Alice = 2, Bob = 3 })
	-- (no events here: reading what is watched tells the change)
	local function look(m) for _, id in ipairs({ "emperors", "boss" }) do m:WatchedCreature(id) end end
	local t = mod("The Twin Emperors")
	target, targettarget = AceLibrary("Babble-Boss-2.2")["Emperor Vek'nilash"], "Alice"
	t:OnEngage(); flush(); wow.eq(mark("Alice"), 8)
	local n = nsent()
	look(t); wow.eq(nsent(), n, "no resend while the target stays")
	targettarget = "Bob"
	look(t); flush()
	wow.eq(mark("Bob"), 8); wow.eq(mark("Alice"), 2)
	t:RestoreAllRaidTargets(); flush(); wow.eq(mark("Bob"), 3)
	setup({ Carol = 5 })
	local o = mod("Ouro")
	target, targettarget = o.translatedName, "Carol"
	o:OnEngage(); flush(); wow.eq(mark("Carol"), 8)
	targettarget = "Dave"
	look(o); flush(); wow.eq(mark("Carol"), 5); wow.eq(mark("Dave"), 8)
	target, targettarget = nil, nil
	t:OnDisengage(); o:OnDisengage()
	BigWigsCreatureWatch:StopOwner(t); BigWigsCreatureWatch:StopOwner(o)
end)

wow.test("#131 Defenders: the Plague Skull goes back on fade or after its duration", function()
	setup({ Alice = 2, Bob = 3 })
	local m = mod("Anubisath Defender")
	m:Plague("Alice"); flush(); wow.eq(mark("Alice"), 8)
	wow.ok(scheduled[1] and scheduled[1][3] == 40, "restore scheduled after 40 s")
	m:PlagueFadeEvent("Plague fades from Alice."); flush(); wow.eq(mark("Alice"), 2)
	m:Plague("Bob"); flush()
	local s = scheduled[table.getn(scheduled)]
	s[2](s[4], s[5]); flush(); wow.eq(mark("Bob"), 3)
end)

wow.test("#132 C'Thun: the Eye Beam Skull goes back when phase 2 starts", function()
	setup({ Alice = 2 })
	local m = mod("C'Thun")
	m.WarningSign = function() end
	target, targettarget = "Eye of C'Thun", "Alice"
	m:DelayedEyeBeamCheck(); flush(); wow.eq(mark("Alice"), 8)
	target, targettarget = nil, nil
	m:Phase2(); flush(); wow.eq(mark("Alice"), 2)
end)

wow.test("#89 Horsemen: the Void Zone Diamond is removed and the mark given back", function()
	setup({ Alice = 6 })
	BigWigsRaidIcon.db.profile.place = true
	local m = mod("The Four Horsemen")
	m.CheckTarget = function() return "Alice" end
	m:DelayedVoidZoneEvent(); flush(); wow.eq(mark("Alice"), 3)
	local s = scheduled[1]
	wow.ok(s and s[3] == 5, "removal scheduled")
	s[2](s[4]); flush(); wow.eq(mark("Alice"), 6)
end)

wow.test("#13 Tower of Karazhan: fade lines give the name without the period", function()
	setup({ Alice = 2, Bob = 3 })
	local k = mod("Kruul")
	local got
	k.Sync = function(self, s) got = s end
	k:CHAT_MSG_SPELL_AURA_GONE_OTHER("Mark of the Highlord fades from Bob.")
	wow.ok(got and string.find(got, " Bob$"), tostring(got))

	local c = mod("King")
	c:SetRaidTargetForPlayer("Alice", 7); flush()
	c:FadesEvent("Charming Presence fades from Alice."); flush()
	wow.eq(mark("Alice"), 2)

	local e = mod("Echo of Medivh")
	e:SetRaidTargetForPlayer("Bob", 8); flush()
	e:CHAT_MSG_SPELL_AURA_GONE_OTHER("Corruption of Medivh fades from Bob."); flush()
	wow.eq(mark("Bob"), 3)
	me = "Alice"
	e:SetRaidTargetForPlayer("Alice", 8); flush()
	e:CHAT_MSG_SPELL_AURA_GONE_SELF("Corruption of Medivh fades from you."); flush()
	wow.eq(mark("Alice"), 2)

	local a = mod("Anomalus")
	a.Sync = function(self, s) got = s end
	got = nil
	a:CHAT_MSG_SPELL_AURA_GONE_SELF("Arcane Dampening fades from you.")
	wow.ok(got and string.find(got, " Alice$"), tostring(got))
	got = nil
	a:CHAT_MSG_SPELL_AURA_GONE_OTHER("Arcane Dampening fades from Bob.")
	wow.ok(got and string.find(got, " Bob$"), tostring(got))
end)

wow.done()
