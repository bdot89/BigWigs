-- From the addon folder: wowtest . Raids/AQ40 Raids/AQ20 Raids/Karazhan Raids/UBRS tools/tests/test_marks_with_rights.lua
-- 2.0.70: Lord Blackwald II, General Rajaxx and the Anubisath Guardians mark through the Core (right to
-- mark, the player's own mark back); Skeram, the Sentinels, Rend and the Brood Queen's eggs mark only
-- what they should. SetRaidTarget is queued and only applied by flush() (the server's answer).

local roster = { "Leader", "Assist", "Alice", "Bob" }
local marks, queue, nsent = {}, {}, 0
local leader = true
local target, buff = nil, nil
local function idx(unit)
	local _, _, n = string.find(string.lower(unit or ""), "^raid(%d+)$")
	return tonumber(n or "")
end
UnitName = function(unit)
	unit = string.lower(unit or "")
	if unit == "player" then return "Leader" end
	if unit == "target" then return target end
	return idx(unit) and roster[idx(unit)] or nil
end
UnitExists = function(unit) if UnitName(unit) then return 1 end end
UnitClass = function() return "Warrior", "WARRIOR" end
UnitBuff = function(unit) if unit == "Target" then return buff end end
UnitHealth = function() return 90000 end
UnitHealthMax = function() return 90000 end
UnitAffectingCombat = function() return 1 end
UnitIsDeadOrGhost = function() end
GetNumRaidMembers = function() return table.getn(roster) end
GetRaidRosterInfo = function(i) return roster[i], 0, 1, 60, "Warrior", "WARRIOR", "" end
IsRaidLeader = function() return leader end
IsRaidOfficer = function() end
GetRaidTargetIndex = function(unit) return marks[UnitName(unit) or ""] end
SetRaidTarget = function(unit, m)
	nsent = nsent + 1
	table.insert(queue, { UnitName(unit), m })
end
local function flush()
	for _, q in ipairs(queue) do
		for name, m in pairs(marks) do if q[2] ~= 0 and m == q[2] then marks[name] = nil end end
		marks[q[1]] = q[2] ~= 0 and q[2] or nil
	end
	queue = {}
end
SendChatMessage = function() end
TargetLastTarget = function() end
BigWigs:ToggleActive(true)

local synced
local function start(name, isLeader)
	wow.advance(30)
	marks, queue, nsent, leader, synced = {}, {}, 0, isLeader, {}
	local m = BigWigs:GetModule(name)
	for _, k in ipairs({ "Message", "Sound", "WarningSign", "CheckForWipe" }) do m[k] = function() end end
	for _, k in ipairs(m.toggleoptions) do if type(k) == "string" then m.db.profile[k] = true end end
	BigWigs:ToggleModuleActive(m, true)
	m.engaged = nil
	m:Engage()
	m.Sync = function(_, s) table.insert(synced, s) end
	return m, AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
end

local players = {
	{ "Lord Blackwald II", function(m, p) m:EmpoweredSoul(p) end, 8 },
	{ "Anubisath Guardian", function(m, p) m:Plague(p) end, 8 },
	{ "General Rajaxx", function(m, p) m:AttackOrder(p) end, 4, function(m, p) m:AttackOrderFade(p) end },
}
for _, case in ipairs(players) do
	local name, on, mark, off = case[1], case[2], case[3], case[4]
	wow.test(name .. ": the player's own mark comes back", function()
		local m = start(name, true)
		marks.Alice = 2
		on(m, "Alice"); flush()
		wow.eq(marks.Alice, mark, "marked")
		if off then off(m, "Alice") else wow.advance(45) end
		flush()
		wow.eq(marks.Alice, 2, "own mark back")
	end)
	wow.test(name .. ": nothing asked without the right to mark", function()
		local m = start(name, nil)
		on(m, "Alice")
		if off then off(m, "Alice") end
		wow.eq(nsent, 0, "SetRaidTarget never called")
	end)
end

wow.test("Skeram: the same mark is asked once", function()
	local m = start("The Prophet Skeram", true)
	target = "The Prophet Skeram"
	m:CheckTrueSkeram(); flush()
	wow.eq(marks[target], 6, "marked")
	m:CheckTrueSkeram(); m:CheckTrueSkeram()
	wow.eq(nsent, 1, "once")
	target = nil
end)

wow.test("Sentinels: the leader tells the mark it has just put", function()
	local m, L = start("Anubisath Sentinel", true)
	target, buff = "Anubisath Sentinel", L["buffIcon_mending"]
	m:AbilitiesScan()
	wow.eq(queue[1] and queue[1][2], 8, "Skull asked")
	wow.eq(synced[1], "SentinelMend" .. m.revision .. " Skull", "and told")
end)

wow.test("Sentinels: the others leave the leader 1 s", function()
	local m, L = start("Anubisath Sentinel", nil)
	m:CancelScheduledEvent("AbilitiesScan")
	target, buff = "Anubisath Sentinel", L["buffIcon_mortalStrike"]
	m:AbilitiesScan()
	wow.eq(table.getn(synced), 0, "nothing yet")
	marks[target] = 6
	m:AbilitiesScan()
	wow.eq(synced[1], "SentinelMortalstrike" .. m.revision .. " Square", "the mark of the leader")
	m = start("Anubisath Sentinel", nil)
	m:CancelScheduledEvent("AbilitiesScan")
	m:AbilitiesScan(); wow.advance(1.2); m:AbilitiesScan()
	wow.eq(synced[1], "SentinelMortalstrike" .. m.revision .. " NoIcon", "no mark at all: told so")
	wow.eq(nsent, 0, "none asked without the right")
end)

wow.test("Sentinels: each ability is told once, a reflect by the mark of the target", function()
	local m, L = start("Anubisath Sentinel", nil)
	m:CancelScheduledEvent("AbilitiesScan")
	target, buff = "Anubisath Sentinel", L["buffIcon_thorns"]
	marks[target] = 7
	m:BigWigs_RecvSync("SentinelThorns" .. m.revision, "Cross", "Assist")
	m:AbilitiesScan()
	wow.eq(table.getn(synced), 0, "known already")
	m:Event(L["trigger_fireArcaneReflect2"])
	wow.eq(synced[1], "SentinelArcref2" .. m.revision .. " Cross", "fire and arcane")
	m:Event(L["trigger_shadowFrostReflect3"])
	wow.eq(synced[2], "SentinelSharef2" .. m.revision .. " Cross", "shadow and frost")
	target, buff = nil, nil
end)

wow.test("Rend and the eggs: another target is not marked", function()
	for _, case in ipairs({ { "Warchief Rend Blackhand", "Dismount", "Warchief Rend Blackhand" }, { "Brood Queen Araxxna", "EggSpawn", "Skitterweb Egg" } }) do
		local m = start(case[1], true)
		TargetByName = function() end -- (out of sight: the target stays)
		target = "Alice"
		m[case[2]](m)
		wow.eq(nsent, 0, case[1] .. ": the player keeps no mark")
		TargetByName = function(n) target = n end
		m[case[2]](m)
		wow.eq(nsent, 1, case[1] .. ": marked")
		target = nil
	end
end)
