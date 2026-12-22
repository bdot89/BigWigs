-- From the addon folder: wowtest . Raids/MC Raids/BWL tools/tests/test_player_marks.lua
-- The marks on players go through the Core's functions: Baron Geddon (Living Bomb, Skull) and
-- Lucifron (Dominate Mind, Triangle) since 2.0.30, Vaelastrasz (Burning Adrenaline, Skull or
-- Square) and Nefarian (Shadow Command, Triangle) since 2.0.33. The modules are driven by their
-- syncs, as in a raid. SetRaidTarget is queued and only applied by flush() (the server's answer).

local roster = { "Leader", "Assist", "Alice", "Bob", "Carol" }
local marks, queue, nsent = {}, {}, 0
local leader, officer = true, nil
local targets = {} -- "raid3target" / "raid3targettarget" -> name

local function idx(unit)
	local _, _, n = string.find(string.lower(unit or ""), "^raid(%d+)$")
	return tonumber(n or "")
end
UnitName = function(unit)
	if type(unit) ~= "string" then return nil end
	if string.lower(unit) == "player" then return "Leader" end
	if targets[string.lower(unit)] then return targets[string.lower(unit)] end
	return idx(unit) and roster[idx(unit)] or nil
end
UnitExists = function(unit) if UnitName(unit) then return 1 end end
UnitInRaid = function() return nil end
UnitClass = function() return "Warrior", "WARRIOR" end
GetNumRaidMembers = function() return table.getn(roster) end
GetNumPartyMembers = function() return 0 end
GetRaidRosterInfo = function(i) return roster[i], 0, 1, 60, "Warrior", "WARRIOR", "" end
IsRaidLeader = function() return leader end
IsRaidOfficer = function() return officer end
GetRaidTargetIndex = function(unit) return marks[UnitName(unit) or ""] end
SetRaidTarget = function(unit, m)
	nsent = nsent + 1
	if idx(unit) then table.insert(queue, { UnitName(unit), m }) end
end
SendChatMessage = function() end

local function flush()
	for _, q in ipairs(queue) do
		if q[2] ~= 0 then
			for name, m in pairs(marks) do if m == q[2] then marks[name] = nil end end
		end
		marks[q[1]] = q[2] ~= 0 and q[2] or nil
	end
	queue = {}
end
local function mark(name) return marks[name] or 0 end

local bosses = {
	{ name = "Baron Geddon", mark = 8, on = "GeddonBomb", off = "GeddonBombStop", alert = "icon", duration = 8 },
	{ name = "Lucifron", mark = 4, on = "LucifronMc", off = "LucifronMcFade", alert = "mc", duration = 15 },
	{ name = "Vaelastrasz the Corrupt", mark = 8, on = "VaelAdrenalinePlayer", off = "VaelAdrenalinePlayerFade", alert = "adrenaline", duration = 20 },
	{ name = "Nefarian", mark = 4, on = "NefarianMc", off = "NefarianMcFade", alert = "mc", duration = 15 },
}

-- a fight: the module engaged by the Core, the marks `m0` worn at the pull
local function engage(b, m0)
	marks, queue, nsent, leader, officer, targets = {}, {}, 0, true, nil, {}
	for k, v in pairs(m0 or {}) do marks[k] = v end
	roster = { "Leader", "Assist", "Alice", "Bob", "Carol" }
	local m = BigWigs:GetModule(b.name)
	for _, k in ipairs({ "Message", "Sound", "WarningSign", "CheckForWipe" }) do m[k] = function() end end
	if m.db.profile.icon ~= nil then m.db.profile.icon = true end
	m.db.profile[b.alert] = true
	BigWigs:ToggleModuleActive(m, true)
	m.engaged = nil
	m:Engage()
	wow.ok(m.engaged, b.name .. " engaged")
	return m
end
local function start(m, b, player) m:BigWigs_RecvSync(b.on .. m.revision, player, "Assist") end
local function fade(m, b, player) m:BigWigs_RecvSync(b.off .. m.revision, player, "Assist") end
local function finish(m)
	m:Disengage(); flush()
	BigWigs:ToggleModuleActive(m, false)
end

for _, boss in ipairs(bosses) do
	local b = boss
	local function test(what, fn) wow.test(b.name .. ": " .. what, fn) end

	test("an unmarked player is marked, then not", function()
		local m = engage(b)
		start(m, b, "Alice"); flush(); wow.eq(mark("Alice"), b.mark)
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 0)
		wow.eq(nsent, 2)
		finish(m)
	end)

	test("a player already marked gets their mark back", function()
		local m = engage(b, { Alice = 1 })
		start(m, b, "Alice"); flush(); wow.eq(mark("Alice"), b.mark)
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 1)
		finish(m); wow.eq(mark("Alice"), 1)
	end)

	test("a player already wearing the module's mark keeps it", function()
		local m = engage(b, { Alice = b.mark })
		start(m, b, "Alice"); flush()
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), b.mark)
		finish(m); wow.eq(mark("Alice"), b.mark)
	end)

	test("the raid member the mark was taken from gets it back", function()
		local m = engage(b, { Bob = b.mark, Alice = 2 })
		start(m, b, "Alice"); flush(); wow.eq(mark("Bob"), 0)
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 2); wow.eq(mark("Bob"), b.mark)
		finish(m)
	end)

	test("a mark changed by someone during the spell is kept, also when taken off", function()
		local m = engage(b, { Alice = 1 })
		start(m, b, "Alice"); flush()
		marks.Alice = 5
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 5)
		start(m, b, "Bob"); flush()
		marks.Bob = nil; nsent = 0
		fade(m, b, "Bob"); wow.eq(nsent, 0)
		finish(m)
	end)

	test("the previous mark given to someone else meanwhile is not taken back", function()
		local m = engage(b, { Alice = 1 })
		start(m, b, "Alice"); flush(); marks.Bob = 1
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 0); wow.eq(mark("Bob"), 1)
		finish(m)
	end)

	test("the end of the spell missed: the mark goes back on its own", function()
		local m = engage(b, { Alice = 1 })
		start(m, b, "Alice"); flush()
		wow.advance(b.duration - 0.5); flush(); wow.eq(mark("Alice"), b.mark, "kept while the spell lasts")
		wow.advance(2); flush(); wow.eq(mark("Alice"), 1)
		finish(m)
	end)

	test("a fade, then the same player again: the first timer does not cut the second", function()
		local m = engage(b, { Alice = 1 })
		start(m, b, "Alice"); flush()
		wow.advance(b.duration - 2); fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 1)
		start(m, b, "Alice"); flush()
		wow.advance(5); flush(); wow.eq(mark("Alice"), b.mark)
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 1)
		finish(m)
	end)

	test("one target after the other: both get their mark back", function()
		local m = engage(b, { Alice = 1, Bob = 2 })
		start(m, b, "Alice"); flush()
		fade(m, b, "Alice"); start(m, b, "Bob"); flush() -- same moment: Alice still shows the mark
		wow.eq(mark("Alice"), 1); wow.eq(mark("Bob"), b.mark)
		fade(m, b, "Bob"); flush(); wow.eq(mark("Bob"), 2); wow.eq(mark("Alice"), 1)
		finish(m)
	end)

	test("two targets at a time: the mark goes to the last one, both get theirs back", function()
		for _, first in ipairs({ "Alice", "Bob" }) do
			local second = first == "Alice" and "Bob" or "Alice"
			local m = engage(b, { Alice = 1, Bob = 2 })
			start(m, b, "Alice"); flush()
			start(m, b, "Bob"); flush()
			wow.eq(mark("Alice"), 0); wow.eq(mark("Bob"), b.mark)
			fade(m, b, first); flush(); fade(m, b, second); flush()
			wow.eq(mark("Alice"), 1, first .. " first"); wow.eq(mark("Bob"), 2, first .. " first")
			finish(m)
		end
	end)

	test("the player leaves the raid during the spell: nothing is sent, the next one is fine", function()
		local m = engage(b, { Alice = 1 })
		start(m, b, "Alice"); flush()
		table.remove(roster, 3); marks.Alice = nil; nsent = 0
		fade(m, b, "Alice"); wow.eq(nsent, 0)
		start(m, b, "Carol"); flush(); fade(m, b, "Carol"); flush(); wow.eq(mark("Carol"), 0)
		finish(m)
	end)

	test("the fight ends (kill or wipe) before the spell: the mark goes back, once", function()
		local m = engage(b, { Alice = 1 })
		start(m, b, "Alice"); flush()
		finish(m); wow.eq(mark("Alice"), 1)
		nsent = 0
		wow.advance(b.duration + 2); wow.eq(nsent, 0, "no timer left")
	end)

	test("the boss dies, or the raid wipes, through the Core: the mark goes back, once", function()
		for how, over in pairs({
			kill = function(m) BigWigs:BigWigs_RecvSync(m:GetBossDeathSync(), m.bossSync, "Assist") end,
			wipe = function(m) BigWigs:BigWigs_RebootModule(m:ToString()) end,
		}) do
			local m = engage(b, { Alice = 1 })
			start(m, b, "Alice"); flush(); wow.eq(mark("Alice"), b.mark)
			over(m); flush()
			wow.ok(not m.engaged, how .. ": the fight is over"); wow.eq(mark("Alice"), 1, how)
			nsent = 0
			wow.advance(b.duration + 2); wow.eq(nsent, 0, how .. ": no timer left")
			finish(m)
		end
	end)

	test("the fight ends after a mark changed by someone: theirs is kept", function()
		local m = engage(b, { Alice = 1 })
		start(m, b, "Alice"); flush(); marks.Alice = 5
		finish(m); wow.eq(mark("Alice"), 5)
	end)

	test("the alert turned off during the spell: the mark still goes back", function()
		local m = engage(b, { Alice = 1 })
		start(m, b, "Alice"); flush()
		m.db.profile[b.alert] = false
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 1)
		m.db.profile[b.alert] = true
		finish(m)
	end)

	test("the alert off: no mark", function()
		local m = engage(b)
		m.db.profile[b.alert] = false
		start(m, b, "Alice"); fade(m, b, "Alice"); wow.eq(nsent, 0)
		m.db.profile[b.alert] = true
		finish(m)
	end)

	test("an assistant marks, a plain raid member sends nothing", function()
		local m = engage(b, { Alice = 1 })
		leader, officer = nil, 1
		start(m, b, "Alice"); flush(); wow.eq(mark("Alice"), b.mark)
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 1)
		leader, officer, nsent = nil, nil, 0
		start(m, b, "Alice"); fade(m, b, "Alice"); wow.advance(b.duration + 2)
		finish(m); wow.eq(nsent, 0)
	end)
end

local lucifron, vael, nefarian = bosses[2], bosses[3], bosses[4]

for _, boss in ipairs({ bosses[1], vael, nefarian }) do
	local b = boss
	wow.test(b.name .. ": the icon option off: no mark; off during the spell: the mark goes back", function()
		local m = engage(b, { Alice = 1 })
		m.db.profile.icon = false
		start(m, b, "Alice"); fade(m, b, "Alice"); wow.eq(nsent, 0)
		m.db.profile.icon = true
		start(m, b, "Alice"); flush(); wow.eq(mark("Alice"), b.mark)
		m.db.profile.icon = false
		fade(m, b, "Alice"); flush(); wow.eq(mark("Alice"), 1)
		m.db.profile.icon = true
		finish(m)
	end)
end

wow.test("Lucifron: two mind controls at the same instant: both get their mark back", function()
	for _, first in ipairs({ "Alice", "Bob", "end of fight" }) do
		local m = engage(lucifron, { Alice = 1, Bob = 2 })
		start(m, lucifron, "Alice"); start(m, lucifron, "Bob"); flush() -- no answer between the two
		wow.eq(mark("Alice"), 0); wow.eq(mark("Bob"), 4)
		if first ~= "end of fight" then
			fade(m, lucifron, first); flush()
			fade(m, lucifron, first == "Alice" and "Bob" or "Alice"); flush()
			wow.eq(mark("Alice"), 1, first .. " first"); wow.eq(mark("Bob"), 2, first .. " first")
		end
		finish(m)
		wow.eq(mark("Alice"), 1, first); wow.eq(mark("Bob"), 2, first)
	end
end)

-- the death line itself, through the module's handlers and its sync
wow.test("Lucifron: a death gives the mark back; another player's death takes no mark off", function()
	local m = engage(lucifron, { Alice = 1, Bob = 6 })
	local realSync = m.Sync
	m.Sync = function(self, s)
		local _, _, name, rest = string.find(s, "^(%S+)%s*(.*)$")
		self:BigWigs_RecvSync(name, rest, "Leader")
	end
	start(m, lucifron, "Alice"); flush()
	nsent = 0
	m:OnFriendlyDeath("Bob dies."); wow.eq(nsent, 0); wow.eq(mark("Bob"), 6)
	m:CHAT_MSG_COMBAT_HOSTILE_DEATH("Alice dies."); flush(); wow.eq(mark("Alice"), 1)
	m.Sync = realSync
	finish(m)
end)

-- Vaelastrasz: Square on his tank, Skull on anyone else
local function tanks(i, name)
	targets["raid" .. i .. "target"], targets["raid" .. i .. "targettarget"] = "Vaelastrasz the Corrupt", name
end

wow.test("Vaelastrasz: Square on the tank, Skull on anyone else; both get their mark back", function()
	for _, first in ipairs({ "Alice", "Bob", "end of fight" }) do
		local m = engage(vael, { Alice = 1, Bob = 2 })
		tanks(3, "Alice"); tanks(4, "Alice") -- Bob hits Vaelastrasz, who hits Alice
		start(m, vael, "Alice"); start(m, vael, "Bob"); flush()
		wow.eq(mark("Alice"), 6); wow.eq(mark("Bob"), 8)
		if first ~= "end of fight" then
			local second = first == "Alice" and "Bob" or "Alice"
			fade(m, vael, first); flush(); wow.eq(mark(second), second == "Alice" and 6 or 8, "the other keeps theirs")
			fade(m, vael, second); flush()
		end
		finish(m)
		wow.eq(mark("Alice"), 1, first); wow.eq(mark("Bob"), 2, first)
	end
end)

wow.test("Vaelastrasz: the target changes during the debuff: the mark still goes back", function()
	local m = engage(vael, { Alice = 1 })
	tanks(3, "Alice")
	start(m, vael, "Alice"); flush(); wow.eq(mark("Alice"), 6)
	tanks(3, "Bob")
	fade(m, vael, "Alice"); flush(); wow.eq(mark("Alice"), 1)
	start(m, vael, "Bob"); flush(); wow.eq(mark("Bob"), 8, "Bob does not target him")
	finish(m)
end)

wow.test("Vaelastrasz: a tank targeting something else, or nothing known of his target: Skull", function()
	local m = engage(vael)
	targets.raid3target, targets.raid3targettarget = "Bob", "Alice"
	start(m, vael, "Alice"); flush(); wow.eq(mark("Alice"), 8); fade(m, vael, "Alice"); flush()
	targets.raid3target, targets.raid3targettarget = "Vaelastrasz the Corrupt", nil
	start(m, vael, "Alice"); flush(); wow.eq(mark("Alice"), 8); fade(m, vael, "Alice"); flush()
	finish(m)
end)

wow.test("Vaelastrasz: nampower's aura events mark once and give the mark back, alert turned off or not", function()
	for _, on in ipairs({ true, false }) do
		local m = engage(vael, { Alice = 1 })
		targets["0xalice"] = "Alice"
		m:AdrenalineAuraCast(23620, "0xalice", "0xalice")
		m:AdrenalineAuraAdded("0xalice", 1, 23620, 1)
		start(m, vael, "Alice"); wow.eq(nsent, 1) -- the raid's sync comes after
		flush(); wow.eq(mark("Alice"), 8)
		m.db.profile.adrenaline = on
		m:AdrenalineAuraRemoved("0xalice", 1, 23620); flush(); wow.eq(mark("Alice"), 1)
		nsent = 0
		fade(m, vael, "Alice"); wow.eq(nsent, 0, "once")
		m.db.profile.adrenaline = true
		finish(m)
	end
end)

-- the deaths, as the client gives them
local function echoSync(m)
	m.Sync = function(self, s)
		local _, _, name, rest = string.find(s, "^(%S+)%s*(.*)$")
		self:BigWigs_RecvSync(name, rest, "Leader")
	end
end
for _, boss in ipairs({ vael, nefarian }) do
	local b = boss
	wow.test(b.name .. ": a death gives the mark back; another player's death takes no mark off", function()
		local m = engage(b, { Alice = 1, Bob = 6 })
		echoSync(m)
		start(m, b, "Alice"); flush()
		nsent = 0
		m:CHAT_MSG_COMBAT_FRIENDLY_DEATH("Bob dies."); wow.eq(nsent, 0); wow.eq(mark("Bob"), 6)
		m:CHAT_MSG_COMBAT_FRIENDLY_DEATH("Alice dies."); flush(); wow.eq(mark("Alice"), 1)
		m.Sync = nil
		finish(m)
	end)
end

wow.test("Nefarian: a totem is still marked directly, and keeps its mark at the end", function()
	local sent = {}
	local real = SetRaidTarget
	SetRaidTarget = function(unit, n) table.insert(sent, unit .. "=" .. n) end
	local m = engage(nefarian)
	m:StartTotemMarks() -- clears the totems of the last call
	m:MarkTotem("totemguid", "Corrupted Windfury Totem III", "totemguid")
	finish(m)
	SetRaidTarget = real
	wow.eq(table.concat(sent, " "), "totemguid=6")
end)

wow.done()
