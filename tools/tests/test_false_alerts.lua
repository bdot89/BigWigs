-- From the addon folder: wowtest . Raids/Onyxia Raids/BWL Raids/AQ20 tools/tests/test_false_alerts.lua
-- Alerts that fired wrongly (2.0.54): Lord Kazzak healed by any friendly death (#107), Onyxia's
-- Fireball on an earlier target (#49), Chromaggus' vulnerability wiped by a late "???" (#39),
-- marks that ignored their option (#70).

local roster, marks, queue, units, leader = {}, {}, {}, {}, true
local function idx(unit)
	local _, _, n = string.find(string.lower(unit or ""), "^raid(%d+)$")
	return tonumber(n or "")
end
UnitName = function(unit)
	if type(unit) ~= "string" then return nil end
	unit = string.lower(unit)
	if unit == "player" then return "Leader" end
	return units[unit] or (idx(unit) and roster[idx(unit)]) or nil
end
UnitExists = function(unit) if UnitName(unit) then return 1 end end
UnitClass = function() return "Warrior", "WARRIOR" end
UnitHealth = function() return 50 end
UnitHealthMax = function() return 100 end
GetNumRaidMembers = function() return table.getn(roster) end
GetNumPartyMembers = function() return 0 end
GetRaidRosterInfo = function(i) return roster[i], 0, 1, 60, "Warrior", "WARRIOR", "" end
IsRaidLeader = function() return leader end
IsRaidOfficer = function() return nil end
GetRaidTargetIndex = function(unit) return marks[UnitName(unit) or ""] end
SetRaidTarget = function(unit, m) if idx(unit) then table.insert(queue, { UnitName(unit), m }) end end
SendChatMessage = function() end
local function flush() -- the server's answer
	for _, q in ipairs(queue) do
		if q[2] ~= 0 then
			for name, m in pairs(marks) do if m == q[2] then marks[name] = nil end end
		end
		marks[q[1]] = q[2] ~= 0 and q[2] or nil
	end
	queue = {}
end
local function mark(name) flush(); return marks[name] or 0 end

local iconDefault = BigWigs:GetModule("Buru the Gorger").db.profile.icon
local bars, messages, signs, sent = {}, {}, 0, {}
local function has(list, text)
	for _, v in ipairs(list) do if string.find(v, text, 1, true) then return true end end
	return false
end
local function count(list, text)
	local n = 0
	for _, v in ipairs(list) do if string.find(v, text, 1, true) then n = n + 1 end end
	return n
end
SendAddonMessage = function(_, msg) table.insert(sent, msg) end

local function engage(name)
	wow.advance(30) -- the syncs' throttles of the test before
	roster = { "Leader", "Alice", "Bob", "Carol" }
	marks, queue, units, leader = {}, {}, {}, true
	local m = BigWigs:GetModule(name)
	for _, k in ipairs({ "Sound", "CheckForWipe", "DelayedSound", "DelayedMessage", "KeepArea", "RemoveArea", "DrawArea" }) do
		m[k] = function() end
	end
	m.Message = function(_, text) table.insert(messages, text) end
	m.Bar = function(_, text) bars[text] = GetTime() end
	m.IntervalBar = m.Bar
	m.RemoveBar = function(_, text) bars[text] = nil end
	m.WarningSign = function() signs = signs + 1 end
	for _, k in ipairs(m.toggleoptions) do if k ~= -1 then m.db.profile[k] = true end end
	BigWigs:EnableModule(name)
	m.engaged = nil
	m:Engage()
	wow.ok(m.engaged, name .. " engaged")
	bars, messages, signs, sent = {}, {}, 0, {}
	return m
end
local function finish(m)
	m:Disengage(); flush()
	BigWigs:DisableModule(m:ToString())
end
-- a sync from another raider, through the real throttle
local function receive(sync) BigWigsComm:CHAT_MSG_ADDON("BigWigs", sync, "RAID", "Bob") end

----------------------------------------------------------------- Lord Kazzak
local HEALED = "Healed Lord Kazzak"
local function kazzakDeath(msg)
	local m = engage("Lord Kazzak")
	m:CHAT_MSG_COMBAT_FRIENDLY_DEATH(msg)
	return m
end

wow.test("#107 Kazzak: a raid member's death is announced and synced", function()
	local m = kazzakDeath("Alice dies.")
	wow.eq(count(messages, "Alice " .. HEALED), 1)
	wow.ok(has(sent, "LordKazzakRandomDeath30067 Alice"))
	finish(m)
end)

wow.test("#107 Kazzak: so is one's own", function()
	local m = kazzakDeath("You die.")
	wow.eq(count(messages, "Leader " .. HEALED), 1)
	wow.ok(has(sent, "LordKazzakRandomDeath30067 Leader"))
	finish(m)
end)

for _, who in ipairs({ "Fluffy", "Stranger" }) do -- a pet, a player outside the raid
	local name = who
	wow.test("#107 Kazzak: " .. name .. " (not in the raid) is neither announced nor synced, their bars go", function()
		local m = engage("Lord Kazzak")
		bars[name .. " Mark of Kazzak"] = 1
		bars[name .. " Twisted Reflect"] = 1
		m:CHAT_MSG_COMBAT_FRIENDLY_DEATH(name .. " dies.")
		wow.eq(count(messages, HEALED), 0)
		wow.ok(not has(sent, "RandomDeath"))
		wow.eq(bars[name .. " Mark of Kazzak"], nil)
		wow.eq(bars[name .. " Twisted Reflect"], nil)
		finish(m)
	end)
end

wow.test("#107 Kazzak: an older version's sync for a pet clears the bars only; for a raider it announces", function()
	local m = engage("Lord Kazzak")
	bars["Fluffy Mark of Kazzak"] = 1
	receive("LordKazzakRandomDeath30067 Fluffy")
	wow.eq(count(messages, HEALED), 0)
	wow.eq(bars["Fluffy Mark of Kazzak"], nil)
	receive("LordKazzakRandomDeath30067 Carol")
	wow.eq(count(messages, "Carol " .. HEALED), 1)
	finish(m)
end)

wow.test("#107 Kazzak: nothing out of combat", function()
	local m = engage("Lord Kazzak")
	m.engaged = false
	m:CHAT_MSG_COMBAT_FRIENDLY_DEATH("Alice dies.")
	wow.eq(count(messages, HEALED), 0)
	finish(m)
end)

----------------------------------------------------------------- Onyxia
local FIREBALL = "Onyxia begins to cast Fireball."
local function target(name) units["raid2target"] = "Onyxia"; units["raid2targettarget"] = name end
local function nobody() units = {} end
local function fireball(m) m:CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE(FIREBALL) end

wow.test("#49 Onyxia: the target when the cast starts, not the next one's 0.1 s later", function()
	local m = engage("Onyxia")
	target("Alice"); fireball(m)
	target("Bob"); wow.advance(0.2)
	wow.eq(mark("Alice"), 8); wow.eq(mark("Bob"), 0)
	wow.ok(bars["Fireball on Alice"]); wow.ok(not bars["Fireball on Bob"])
	finish(m)
end)

wow.test("#49 Onyxia: first of a series, her target comes just after the cast starts", function()
	local m = engage("Onyxia")
	target(nil); fireball(m)
	target("Leader"); wow.advance(0.1)
	wow.eq(mark("Leader"), 8); wow.eq(signs, 1); wow.ok(bars["Fireball on Leader"])
	wow.ok(not bars["Fireball on Unknown"])
	finish(m)
end)

wow.test("#49 Onyxia: unknown target after a known one: no mark, no sign, the old mark goes", function()
	local m = engage("Onyxia")
	marks["Leader"] = 3
	target("Leader"); fireball(m); wow.eq(mark("Leader"), 8); wow.eq(signs, 1)
	nobody(); bars = {}
	wow.advance(3); fireball(m); wow.advance(0.2)
	wow.eq(signs, 1); wow.eq(mark("Leader"), 3)
	wow.ok(bars["Fireball on Unknown"]); wow.ok(not bars["Fireball on Leader"])
	finish(m)
end)

wow.test("#49 Onyxia: marks alternate in a series and go back after the last Fireball", function()
	local m = engage("Onyxia")
	target("Alice"); fireball(m); wow.eq(mark("Alice"), 8)
	wow.advance(3); target("Bob"); fireball(m); wow.eq(mark("Bob"), 7); wow.eq(mark("Alice"), 8)
	wow.advance(3); target("Carol"); fireball(m); wow.eq(mark("Carol"), 8); wow.eq(mark("Alice"), 0)
	wow.advance(4); wow.eq(mark("Carol"), 8)
	wow.advance(2); wow.eq(mark("Carol"), 0); wow.eq(mark("Bob"), 0)
	finish(m)
end)

wow.test("#70 Onyxia: Fireball off: no mark, no sign, no bar", function()
	local m = engage("Onyxia")
	m.db.profile.fireball = false
	target("Leader"); fireball(m); wow.advance(0.2)
	wow.eq(mark("Leader"), 0); wow.eq(signs, 0); wow.ok(not bars["Fireball on Leader"])
	finish(m)
end)

----------------------------------------------------------------- Chromaggus
local GUID = "0xF1300036C4014F18"
local EMOTE = "%s flinches as its skin shimmers."
local VULN, SHIELD = "ChromaggusVulnerability230142 ", "ChromaggusShield30142 "
local aura
local function chromaggus(nampower)
	GetUnitField = nampower and function() return { aura } end or nil
	aura = nil
	return engage("Chromaggus")
end
local function done(m) finish(m); GetUnitField = nil end
local function bar(school) return bars[school .. " Vulnerability"] or bars[school .. AceLibrary("AceLocale-2.2"):new("BigWigsChromaggus")["bar_vulnerability"]] end

wow.test("#39 Chromaggus, nampower: \"???\" after the shield, even twice, keeps the school", function()
	local m = chromaggus(true)
	m:AURA_CAST(22277, GUID); wow.ok(bar("Fire"))
	wow.advance(0.1); receive(VULN .. "???"); wow.ok(bar("Fire"))
	wow.advance(0.9); receive(VULN .. "???"); wow.ok(bar("Fire"))
	wow.eq(count(messages, "Fire"), 1)
	done(m)
end)

wow.test("#39 Chromaggus, nampower: \"???\" before the shield, then the next emote", function()
	local m = chromaggus(true)
	receive(VULN .. "???")
	wow.advance(0.04); m:AURA_CAST(22277, GUID); wow.ok(bar("Fire"))
	wow.advance(19.9); receive(VULN .. "???"); wow.ok(not bar("Fire"), "the next emote still ends the old school")
	wow.advance(0.04); m:AURA_CAST(22278, GUID); wow.ok(bar("Frost"))
	done(m)
end)

wow.test("#39 Chromaggus, nampower: same school again without an event: read from the target", function()
	local m = chromaggus(true)
	m:AURA_CAST(22277, GUID); wow.advance(20)
	units["target"] = "Chromaggus"; aura = 22277
	receive(VULN .. "???"); wow.ok(not bar("Fire"))
	wow.advance(0.7); wow.ok(bar("Fire"))
	done(m)
end)

wow.test("#39 Chromaggus, no nampower: the school from a raider's shield sync holds, both orders", function()
	local m = chromaggus(false)
	m:CHAT_MSG_MONSTER_EMOTE(EMOTE); wow.ok(has(sent, VULN .. "???"))
	wow.advance(0.07); receive(SHIELD .. "Nature"); wow.ok(bar("Nature"))
	wow.advance(0.6); receive(VULN .. "???"); wow.ok(bar("Nature"), "late ??? from another raider")
	wow.advance(19.4); sent = {}
	m:CHAT_MSG_MONSTER_EMOTE(EMOTE); wow.ok(has(sent, VULN .. "???")); wow.ok(not bar("Nature"))
	wow.advance(0.07); receive(SHIELD .. "Arcane"); wow.ok(bar("Arcane"))
	done(m)
end)

wow.test("#39 Chromaggus, nobody with nampower (any more): emote and damage work as before", function()
	local m = chromaggus(false)
	receive(SHIELD .. "Nature"); wow.ok(bar("Nature")) -- the last shield sync of the fight
	wow.advance(20); m:CHAT_MSG_MONSTER_EMOTE(EMOTE); wow.ok(not bar("Nature"))
	wow.advance(3.5); receive(VULN .. "Fire"); wow.ok(bar("Fire"))
	wow.advance(16.5); m:CHAT_MSG_MONSTER_EMOTE(EMOTE); wow.ok(not bar("Fire"))
	done(m)
end)

----------------------------------------------------------------- Buru
wow.test("#70 Buru: skull on the watched player, moved, then their own mark back", function()
	local m = engage("Buru the Gorger")
	marks["Alice"] = 2
	m:Watch("Alice"); wow.eq(mark("Alice"), 8)
	m:Watch("Bob"); wow.eq(mark("Bob"), 8); wow.eq(mark("Alice"), 2)
	m:WatchEnd(); wow.eq(mark("Bob"), 0)
	finish(m)
end)

wow.test("#70 Buru: icon option off: no skull, a player's own mark stays, the alert remains", function()
	local m = engage("Buru the Gorger")
	m.db.profile.icon = false
	marks["Alice"] = 2
	m:Watch("Alice"); wow.eq(mark("Alice"), 2); wow.ok(has(messages, "Alice"))
	m:WatchEnd(); wow.eq(mark("Alice"), 2)
	finish(m)
end)

wow.test("#70 Buru: Watched Alert off, icon on: the skull alone", function()
	local m = engage("Buru the Gorger")
	m.db.profile.watch = false
	m:Watch("Alice"); wow.eq(mark("Alice"), 8); wow.ok(not has(messages, "Alice"))
	m:WatchEnd(); wow.eq(mark("Alice"), 0)
	finish(m)
end)

wow.test("#70 Buru: the icon option is on by default", function() wow.eq(iconDefault, true) end)
