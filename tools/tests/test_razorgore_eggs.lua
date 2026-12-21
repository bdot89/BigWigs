-- From the addon folder:
--   wowtest --pre tools/tests/pre_superwow.lua . Raids/BWL tools/tests/test_razorgore_eggs.lua
-- Razorgore's egg counter with several clients (issue #167). The mock runs one client: the
-- others are played by the syncs they send. The fights are the Destroy Egg casts of real logs.

wow.advance(6) -- the version query has run, as after a login

local m = BigWigs:GetModule("Razorgore the Untamed")
local L = AceLibrary("AceLocale-2.2"):new("BigWigsRazorgore the Untamed")
local EGG, CAST = "RazorgoreEgg230141", "RazorgoreEggCast30141"
local BOSS = "0xF1300030930149A4"

-- { start, end, landed }: the raid of 2026-12-20, seconds from the first cast. Two casts were
-- interrupted: one started again at once, one 6.3 s later (the orb changed hands).
local RAID_1220 = {
	{ 0, 2.96, true }, { 10.39, 13.35, true }, { 22.26, 25.20, true }, { 32.37, 35.31, true },
	{ 42.53, 45.50, true }, { 52.59, 55.56, true }, { 62.84, 63.75 }, { 65.21, 68.15, true },
	{ 75.21, 78.17, true }, { 85.35, 87.57 }, { 91.69, 94.67, true }, { 101.89, 104.92, true },
	{ 112.10, 115.09, true }, { 122.22, 125.16, true }, { 132.22, 135.21, true }, { 142.33, 145.32, true },
	{ 152.41, 155.39, true }, { 162.55, 165.48, true }, { 172.58, 175.62, true }, { 183.91, 186.90, true },
	{ 196.50, 199.48, true }, { 206.93, 209.88, true },
}

local held -- the raid member holding the orb
local realUnitName, realRaid = UnitName, GetNumRaidMembers
UnitName = function(u)
	if type(u) == "string" and string.find(string.lower(u), "^raidpet") then
		return held and string.lower(u) == "raidpet2" and "Razorgore the Untamed" or nil
	end
	if type(u) == "string" and string.find(string.lower(u), "^raid%d") then return "Raider" .. string.sub(u, 5) end
	return realUnitName(u)
end
GetNumRaidMembers = function() return 5 end
GetRealZoneText = function() return "Blackwing Lair" end

local messages, counter, sent, phase3 = {}, 0, {}, 0
m.Message = function(_, text)
	local _, _, n = string.find(text, "^(%d+)/20")
	if n then table.insert(messages, tonumber(n)) end
	if text == L["msg_phase3"] then phase3 = phase3 + 1 end
end
local trigger = m.TriggerEvent
m.TriggerEvent = function(self, event, ...)
	if event == "BigWigs_SetCounterBar" then counter = arg[3] end
	return trigger(self, event, unpack(arg))
end
local realSend = SendAddonMessage
SendAddonMessage = function(prefix, msg, ...)
	if prefix == "BigWigs" then table.insert(sent, msg) end
end

local function hear(msg, from) wow.fire("CHAT_MSG_ADDON", "BigWigs", msg, "RAID", from or "Raider3") end
local function yell() wow.fire("CHAT_MSG_MONSTER_YELL", L["trigger_engage"], "Grethok the Controller") end
local function chat() m:Event(L["trigger_destroyEggCast"]) end
local function ev(action) m:UNIT_CASTEVENT(BOSS, "", action, 19873, 3000) end
local function sentCount(name)
	local n = 0
	for _, s in ipairs(sent) do if string.find(s, "^" .. name .. " ") then n = n + 1 end end
	return n
end

local function pull(noYell)
	if m.engaged then m:Disengage() end
	wow.advance(30)
	if not BigWigs:IsModuleActive(m) then BigWigs:EnableModule(m:ToString()) end
	m.db.profile.eggs, m.db.profile.orb = true, true
	messages, sent, counter, phase3, held = {}, {}, 0, 0, true
	if noYell then m:Engage() else yell() end
	wow.ok(m.engaged, "engaged")
	wow.advance(20)
end

-- plays a list of { time, function } in order
local function play(steps)
	for i, s in ipairs(steps) do s.i = i end
	table.sort(steps, function(a, b) if a[1] == b[1] then return a.i < b.i end return a[1] < b[1] end)
	local now = 0
	for _, s in ipairs(steps) do
		if s[1] > now then wow.advance(s[1] - now); now = s[1] end
		s[2]()
	end
	wow.advance(4)
end

-- an old client (2.0.42 and before) in the raid, as a source of syncs. It keeps its own count,
-- takes the highest report, and hears the others through `net`.
local function oldClient(name, superwow)
	return { name = name, superwow = superwow, count = 0, at = -100 }
end

-- fight: the casts. me: "superwow" | "chat" | "both". others: old clients. lag: of their syncs.
local function fight(casts, me, others, lag)
	local steps, t0 = {}, 1
	local function add(t, f) table.insert(steps, { t0 + t, f }) end
	local function report(c, t)
		c.count, c.at = c.count + 1, t
		local n = c.count
		for _, o in ipairs(others) do if o.count < n then o.count, o.at = n, t end end
		add(t + (lag or 0.1), function() hear(EGG .. " " .. n, c.name) end)
	end
	-- the old clients first: what they send does not depend on us (they take the highest count)
	local events = {}
	for i, cast in ipairs(casts) do
		local c = cast -- (Lua 5.0: the loop variable is shared by the closures)
		local nextStart = casts[i + 1] and casts[i + 1][1] or 1e6
		if c[3] then table.insert(events, { c[2], "egg" }) end
		if nextStart > c[1] + 3 then table.insert(events, { c[1] + 3, "guess" }) end
		if me ~= "chat" then
			add(c[1], function() ev("START") end)
			add(c[2], function() ev(c[3] and "CAST" or "FAIL") end)
		end
		if me ~= "superwow" then add(c[1] + 0.02, chat) end
	end
	table.sort(events, function(a, b) return a[1] < b[1] end)
	for _, e in ipairs(events) do
		for _, o in ipairs(others) do
			if o.superwow and e[2] == "egg" and e[1] - o.at >= 5 then report(o, e[1])
			elseif not o.superwow and e[2] == "guess" and e[1] - o.at >= 9 then report(o, e[1]) end
		end
	end
	return steps, add
end

-- every egg was announced once, in order
local function exactly(n)
	local want = {}
	for i = 1, n do want[i] = i end
	wow.eq(table.concat(messages, " "), table.concat(want, " "))
	wow.eq(counter, n)
end

-- prodigeomix's BigWigs 2.0.7 (this fork's ancestor) has the same sync name but sends no count:
-- "one more egg", 3 s after the chat line, that is just after our cast event. It keeps quiet when
-- another client's report reached it first (throttled by name), so only some eggs were doubled.
-- Seen on the video of the raid: eggs 2 and 5 counted twice, 7/20 at the fifth one.
for _, client in ipairs({ "superwow", "both", "chat" }) do
	local me = client
	wow.test("raid of 2026-12-20: a report without a count after ours, " .. me .. " here", function()
		pull()
		local five = {}
		for i = 1, 5 do five[i] = RAID_1220[i] end
		local steps, add = fight(five, me, { oldClient("Raider4", true) }, 0.02)
		add(RAID_1220[2][1] + 3.1, function() hear(EGG) end)
		add(RAID_1220[5][1] + 3.1, function() hear(EGG) end)
		play(steps)
		exactly(5)
	end)
end

wow.test("reports without a count only (an old client alone sees the casts)", function()
	pull()
	for i = 1, 3 do hear(EGG); wow.advance(1); hear(EGG, "Raider4"); wow.advance(9.5) end
	exactly(3)
end)

wow.test("raid of 2026-12-20: SuperWoW here, an old client without it", function()
	pull(); play((fight(RAID_1220, "superwow", { oldClient("Raider3") })))
	exactly(20); wow.eq(phase3, 1)
end)

wow.test("raid of 2026-12-20: chat and cast events here, old clients with and without SuperWoW", function()
	pull(); play((fight(RAID_1220, "both", { oldClient("Raider3"), oldClient("Raider4", true) })))
	exactly(20)
end)

wow.test("raid of 2026-12-20: late syncs from the old clients", function()
	pull(); play((fight(RAID_1220, "superwow", { oldClient("Raider3"), oldClient("Raider4", true) }, 2.5)))
	exactly(20)
end)

wow.test("raid of 2026-12-20: no SuperWoW here, old clients with and without it", function()
	pull(); play((fight(RAID_1220, "chat", { oldClient("Raider3"), oldClient("Raider4", true) })))
	exactly(20)
end)

wow.test("raid of 2026-12-20: nobody has SuperWoW, the orb is lost during the cast", function()
	pull()
	local steps, add = fight(RAID_1220, "chat", {})
	add(87.57, function() held = nil end)
	add(89.13, function() held = true end)
	play(steps)
	exactly(20)
end)

-- the raid of 2026-12-19: the last cast but two is interrupted, the next one starts 36 s later
wow.test("nobody has SuperWoW, the orb is lost and taken back much later", function()
	pull()
	local steps, add = fight({ { 0, 3, true }, { 11, 14, true }, { 22, 23.2 }, { 58.4, 61.4, true } }, "chat", {})
	add(23.2, function() held = nil end)
	add(50, function() held = true end)
	play(steps)
	exactly(3)
end)

wow.test("Mind Exhaustion ending during a cast does not lose the egg", function()
	pull()
	chat(); wow.advance(1.5)
	m:Event("Mind Exhaustion fades from Raider2."); wow.advance(2)
	wow.eq(counter, 1)
end)

wow.test("no SuperWoW here: the clients that see the casts are believed over a guess", function()
	pull()
	chat(); hear(CAST .. " 0"); wow.advance(3); hear(CAST .. " 1"); wow.advance(7.5)
	chat(); hear(CAST .. " 1"); wow.advance(3.3)     -- interrupted, orb still held
	hear(EGG .. " 2", "Raider4"); wow.advance(20)    -- an old client's guess
	exactly(1); wow.eq(sentCount(EGG), 0)
	chat(); wow.advance(3.5)                         -- nobody watches this one: the guess counts
	exactly(2); wow.eq(sentCount(EGG), 1); wow.eq(sentCount(CAST), 0)
	wow.advance(10); hear(CAST .. " 1"); wow.eq(counter, 1) -- it was no egg: put right, no message
	wow.advance(3); hear(CAST .. " 2"); wow.eq(counter, 2)
end)

wow.test("one report cannot make the count jump; the same egg reported twice counts once", function()
	pull()
	hear(EGG .. " 1"); wow.advance(0.5)
	hear(EGG .. " 2", "Raider4"); hear(EGG, "Raider5"); wow.advance(10)
	exactly(1)
	hear(EGG .. " 7"); wow.eq(counter, 2)
	wow.advance(10); hear(EGG .. " 3"); wow.advance(4); hear(EGG .. " 3"); wow.eq(counter, 3)
	hear(EGG .. " 2"); wow.eq(counter, 3)
end)

wow.test("two casts of one egg count once, and a late START of another client takes nothing back", function()
	pull()
	ev("START"); wow.advance(3); ev("CAST"); ev("CAST")
	wow.advance(1); hear(CAST .. " 0")
	exactly(1); wow.eq(sentCount(EGG), 1); wow.eq(sentCount(CAST), 2)
end)

wow.test("after a reload in the fight: the raid's count is taken, from new and from old clients", function()
	pull(true)
	ev("START"); wow.eq(sentCount(CAST), 0)          -- does not know the count: does not vouch for it
	wow.advance(3); ev("CAST"); hear(CAST .. " 11"); wow.eq(counter, 11)
	wow.advance(7); ev("START"); wow.eq(sentCount(CAST), 1)
	pull(true)
	ev("START"); wow.advance(3); ev("CAST"); hear(EGG .. " 11"); wow.eq(counter, 11)
	wow.advance(7); ev("START"); wow.advance(3); ev("CAST"); wow.eq(counter, 12)
	hear(EGG .. " 15"); wow.eq(counter, 12)
	wow.eq(sentCount(CAST), 0)
end)

wow.test("a client that missed casts catches up on the others' casts", function()
	pull()
	ev("START"); wow.advance(3); ev("CAST"); wow.advance(60)
	hear(CAST .. " 5"); wow.eq(counter, 5); wow.advance(7)
	ev("START"); wow.advance(3); ev("CAST"); wow.eq(counter, 6)
end)

wow.test("option off: nothing shown, still counted for the raid", function()
	pull(); m.db.profile.eggs = false
	for i = 1, 3 do ev("START"); wow.advance(3); ev("CAST"); wow.advance(7) end
	wow.eq(table.getn(messages), 0); wow.eq(counter, 0)
	wow.eq(sent[table.getn(sent)], CAST .. " 3")
	m.db.profile.eggs = true
end)

wow.test("20 casts seen: phase 3 once; a new pull starts from 0", function()
	pull(); play((fight(RAID_1220, "superwow", {})))
	exactly(20); wow.eq(phase3, 1)
	pull(); wow.eq(counter, 0)
	hear(EGG .. " 1"); exactly(1)
end)

wow.test("/bwrazordebug", function()
	wow.slash("/bwrazordebug"); wow.slash("/bwrazordebug eggs")
	wow.ok(wow.chatHas("eggs 1"))
end)

UnitName, GetNumRaidMembers, SendAddonMessage = realUnitName, realRaid, realSend
wow.done()
