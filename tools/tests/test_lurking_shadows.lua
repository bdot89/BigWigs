-- From the addon folder: wowtest . tools/tests/test_lurking_shadows.lua
-- Dark Reaver of Karazhan (2.0.70): the bar and the message of a Lurking Shadow show the raid
-- mark of this shadow, on every client with SuperWoW, whoever puts the mark; a click targets it.
-- When there is no telling which shadow is whose, no mark is shown.

wow.advance(20)
local LS = "Lurking Shadow"
local units, marks, places, raid, leader = {}, {}, {}, { "Leader", "Alice", "Bob" }, false
local function idx(u)
	local _, _, n = string.find(string.lower(type(u) == "string" and u or ""), "^raid(%d+)$")
	return tonumber(n or "")
end
local function guidFor(u)
	if type(u) ~= "string" then return nil end
	if string.sub(u, 1, 2) == "0x" then return units[u] and u end
	local _, _, m = string.find(u, "^mark(%d)$")
	if m then for g, i in pairs(marks) do if i == tonumber(m) then return g end end end
	local _, _, n = string.find(string.lower(u), "^raid(%d+)target$")
	if n then return units["t" .. n] end
end
UnitName = function(u)
	if u == "player" then return raid[1] end
	local g = guidFor(u)
	return g and units[g].name or idx(u) and raid[idx(u)] or nil
end
UnitExists = function(u) if UnitName(u) then return 1, guidFor(u) end end
UnitIsDead = function(u) local g = guidFor(u); return g and units[g].dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitIsPlayer = function(u) return idx(u) and 1 or nil end
UnitClass = function() return "Warrior", "WARRIOR" end
UnitAffectingCombat = function() return 1 end
GetNumRaidMembers = function() return table.getn(raid) end
GetRaidRosterInfo = function(i) return raid[i], 0, 1, 60, "Warrior", "WARRIOR", "" end
GetRealZoneText = function() return "Deadwind Pass" end
IsRaidLeader = function() return leader and 1 or nil end
IsRaidOfficer = function() return nil end
GetRaidTargetIndex = function(u) local g = guidFor(u); return g and marks[g] end
local function putMark(g, i)
	for k, m in pairs(marks) do if m == i then marks[k] = nil end end
	marks[g] = i > 0 and i or nil
	wow.fire("RAID_TARGET_UPDATE")
end
local asked = 0
SetRaidTarget = function(u, i) asked = asked + 1; if guidFor(u) then putMark(guidFor(u), i) end end
local targeted
TargetUnit = function(u) targeted = u end
TargetByName = function(n) targeted = n end
local said = {}
SendChatMessage = function(msg, channel) table.insert(said, channel .. ": " .. msg) end
UnitGUID = function(u) return guidFor(u) end
-- as a client without DucielPerf, whose raid targets the shadows; places given on demand
DP_ScanCreatures, DP_GetNearbyCreatures = nil, nil
local function place(u)
	local at = places[guidFor(u) or UnitName(u) or ""]
	if at then return at, 0, 0 end
end

local savedSuperWoW = SUPERWOW_VERSION
BigWigsMobMarks.CanDrawInText = function() return true end
BigWigs:ToggleActive(true)
local m = BigWigs:GetModule("Dark Reaver of Karazhan")
local shown = {}
local realMessage = BigWigsMessages.BigWigs_Message
BigWigsMessages.BigWigs_Message = function(self, text, a, b, c, d)
	table.insert(shown, BigWigsMobMarks:MessageText(m, text))
	return realMessage(self, text, a, b, c, d)
end

local count = 0
local function shadow(at)
	count = count + 1
	local g = string.format("0xF130%06X%06X", 4096, count)
	units[g] = { name = LS }
	units["t" .. count] = g
	raid[count] = raid[count] or "P" .. count
	places[g] = at
	return g
end
local function start(isLeader, superwow, positions)
	wow.advance(20)
	SUPERWOW_VERSION = superwow ~= false and "1.5" or nil
	DP_UnitWorldPosition = positions and place or nil
	units, marks, places, raid, said, shown = {}, {}, {}, { "Leader", "Alice", "Bob" }, {}, {}
	count, asked, leader, targeted = 0, 0, isLeader, nil
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(m:ToString()) end
	BigWigs:EnableModule(m:ToString())
	m:Engage()
end
local function sync(class) m:BigWigs_RecvSync("DrkLurkingShadowSpawn30051", class, "Bob") end
local function emote(class, player)
	wow.fire("CHAT_MSG_MONSTER_EMOTE", "A " .. class .. " shadow appears next to " .. player .. "...", LS)
end
local handlers = AceLibrary("CandyBar-2.2").var.handlers
local function bar(class) return handlers["BigWigsBar " .. class .. " Lurking Shadow >Click Me!<"] end
-- the mark on the bar of this class: its number, or nil
local function markOn(class)
	local h = bar(class)
	wow.ok(h, "bar of the " .. class)
	local _, _, x, y = string.find(h.text, ":64:64:(%d+):%d+:(%d+):%d+|t")
	if x then return x / 16 + y / 16 * 4 + 1 end
	local side = h.frame.bwRaidMark -- (a bar too short for both)
	return side and side:IsShown() and side.mark or nil
end

wow.test("not the leader: the mark put later, changed, taken off, follows on the bar", function()
	start(false)
	local g = shadow()
	emote("shaman", "Alice")
	wow.advance(0.5)
	wow.eq(markOn("shaman"), nil)
	putMark(g, 8); wow.eq(markOn("shaman"), 8)
	putMark(g, 3); wow.eq(markOn("shaman"), 3)
	putMark(g, 0); wow.eq(markOn("shaman"), nil)
	wow.eq(asked, 0, "marks nothing"); wow.eq(table.getn(said), 0, "announces nothing")
end)

wow.test("the shadow seen after the bar started, already marked by hand", function()
	start(false)
	sync("shaman")
	wow.advance(2)
	local g = shadow()
	putMark(g, 5)
	wow.advance(0.5)
	wow.eq(markOn("shaman"), 5)
end)

wow.test("the shadow known before its message: the mark is in it", function()
	start(false)
	putMark(shadow(), 8)
	m:LurkingShadowMark("shaman", "Alice")
	wow.advance(0.2)
	sync("shaman")
	local text = shown[table.getn(shown)]
	wow.ok(string.find(text, "|T.*Lurking Shadow"), text)
	wow.eq(markOn("shaman"), 8)
end)

wow.test("two shadows one after the other: each its own mark and its own click", function()
	start(false)
	local a = shadow()
	emote("shaman", "Alice"); wow.advance(1)
	local b = shadow()
	emote("druid", "Bob"); wow.advance(1)
	putMark(a, 8); putMark(b, 7)
	wow.eq(markOn("shaman"), 8); wow.eq(markOn("druid"), 7)
	m:LurkingShadowTarget("shaman"); wow.eq(targeted, a)
	m:LurkingShadowTarget("druid"); wow.eq(targeted, b)
	units[a].dead = true
	m:LurkingShadowTarget("shaman"); wow.eq(targeted, LS, "dead: by name")
end)

wow.test("a real click on the bar", function()
	start(false)
	local a = shadow()
	emote("shaman", "Alice"); wow.advance(1)
	local h = bar("shaman")
	h.onclick("BigWigsBar", "LeftButton", h.onclick1 or "shaman")
	wow.eq(targeted, a)
end)

wow.test("two at once without places: no mark shown, the leader still marks both", function()
	start(false)
	shadow(); shadow()
	emote("shaman", "Alice"); emote("druid", "Bob")
	wow.advance(1)
	for g in pairs(units) do if string.sub(g, 1, 2) == "0x" then putMark(g, 9 - tonumber(string.sub(g, -1))) end end
	wow.eq(markOn("shaman"), nil); wow.eq(markOn("druid"), nil)
	m:LurkingShadowTarget("shaman"); wow.eq(targeted, LS)

	start(true)
	shadow(); shadow()
	emote("shaman", "Alice"); emote("druid", "Bob")
	wow.advance(1)
	wow.eq(asked, 2); wow.eq(table.getn(said), 2)
	wow.eq(markOn("shaman"), nil); wow.eq(markOn("druid"), nil)
end)

wow.test("two at once with their places: each next to its player", function()
	start(false, true, true)
	places.Alice, places.Bob = 0, 30
	local b, a = shadow(29), shadow(2)
	emote("shaman", "Alice"); emote("druid", "Bob")
	wow.advance(1)
	putMark(a, 8); putMark(b, 7)
	wow.eq(markOn("shaman"), 8); wow.eq(markOn("druid"), 7)
end)

wow.test("two at once, players side by side: no telling", function()
	start(false, true, true)
	places.Alice, places.Bob = 0, 1
	local a, b = shadow(0), shadow(1)
	emote("shaman", "Alice"); emote("druid", "Bob")
	wow.advance(1)
	putMark(a, 8); putMark(b, 7)
	wow.eq(markOn("shaman"), nil); wow.eq(markOn("druid"), nil)
end)

wow.test("the leader marks and announces, and his bar shows it", function()
	start(true)
	emote("shaman", "Alice"); wow.advance(1)
	wow.eq(table.getn(said), 0, "waits for it")
	local g = shadow(); wow.advance(0.5)
	wow.eq(marks[g], 8); wow.eq(table.getn(said), 1); wow.eq(markOn("shaman"), 8)
	wow.eq(said[1] and string.find(said[1], "SHAMAN Lurking Shadow!", 1, true) and true, true)
	-- his options off: the bar still follows
	m.db.profile.marklurking, m.db.profile.announcelurking = false, false
	emote("druid", "Bob"); local h = shadow(); wow.advance(0.5)
	wow.eq(asked, 1); wow.eq(table.getn(said), 1)
	putMark(h, 2); wow.eq(markOn("druid"), 2)
	m.db.profile.marklurking, m.db.profile.announcelurking = true, true
end)

wow.test("the same class again: the bar is about the new one", function()
	start(false)
	local a = shadow()
	emote("shaman", "Alice"); wow.advance(1); putMark(a, 8)
	wow.advance(20)
	emote("shaman", "Bob"); wow.advance(0.5)
	wow.eq(markOn("shaman"), nil, "not the old one's")
	local b = shadow(); putMark(b, 4); wow.advance(0.5)
	wow.eq(markOn("shaman"), 4)
end)

wow.test("a new pull forgets; the search stops as soon as it has found", function()
	start(false)
	local a = shadow()
	emote("shaman", "Alice"); wow.advance(0.5)
	wow.ok(not m:IsWatchingCreatures("shadows"), "found: no more search")
	emote("druid", "Bob")
	wow.ok(m:IsWatchingCreatures("shadows"), "searching")
	wow.advance(7)
	wow.ok(not m:IsWatchingCreatures("shadows"), "6 s at most")
	BigWigs:BigWigs_RebootModule(m:ToString())
	m:LurkingShadowTarget("shaman"); wow.eq(targeted, LS)
	wow.ok(units[a], "still there")
end)

wow.test("without SuperWoW: no search, the bar and the click by name as before", function()
	start(false, false)
	shadow()
	emote("shaman", "Alice")
	wow.ok(not m:IsWatchingCreatures("shadows"), "no search")
	wow.eq(markOn("shaman"), nil)
	m:LurkingShadowTarget("shaman"); wow.eq(targeted, LS)
	SUPERWOW_VERSION = savedSuperWoW
end)
