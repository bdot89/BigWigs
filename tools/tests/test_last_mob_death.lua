-- From the addon folder:
--   wowtest . Raids/AQ20 Raids/AQ40 Raids/EmeraldSanctum Raids/Karazhan Raids/Naxxramas Raids/ZG tools/tests/test_last_mob_death.lua
-- The modules that had their own copy of the death check and use the Core's since 2.0.31 and
-- 2.0.34 (module.multipleMobs; Azuregos, who is alone, the plain check). Real modules, timers and syncs, from the pull to the end: the death
-- of one mob among several, of the last one, the wipe; then Skeram's yell and images, the two
-- names of Deathknight Cavalier, the Sentinels' packs, Azuregos, and the client's own sentence for the player's killing blow.

local MODULES = {
	"Hive'Zara Soldier", "Qiraji Brainwasher", "The Prophet Skeram", "Sanctum Dragonkin", "Sanctum Dreamer",
	"Sanctum Supressor", "Sanctum Wyrm", "Sanctum Wyrmkin", "Dark Rider Champion", "Phantom Servant",
	"Deathknight Cavalier", "Gurubashi Bat Rider", "Anubisath Sentinel", "Deathknight Captain",
}

wow.advance(6) -- the version query has run, as after a login
SUPERWOW_VERSION = nil

local mobs = {} -- unit -> { name, combat, dead }
local raidDead = false
local zone
local function mobOf(u) return type(u) == "string" and mobs[string.lower(u)] or nil end
local function player(u)
	if type(u) ~= "string" then return nil end
	u = string.lower(u)
	return u == "player" and "Tester" or (string.find(u, "^raid[1-5]$") and "Raider" .. string.sub(u, 5)) or nil
end
UnitName = function(u) local m = mobOf(u); return m and m.name or player(u) end
UnitExists = function(u) if UnitName(u) then return 1 end end
UnitAffectingCombat = function(u)
	local m = mobOf(u)
	if m then return m.combat and 1 or nil end
	return player(u) and 1 or nil
end
UnitIsDead = function(u) local m = mobOf(u); if m then return m.dead and 1 or nil end end
UnitIsDeadOrGhost = function(u) if player(u) and raidDead then return 1 end end
GetNumRaidMembers = function() return 5 end
GetRaidTargetIndex = function() return nil end
SetRaidTarget = function() end
GetRealZoneText = function() return zone end

local deaths, victories = 0, 0
local spy = {}
AceLibrary("AceEvent-2.0"):embed(spy)
spy:RegisterEvent("BigWigs_SendSync", function(s) if string.find(s, "^BossDeath ") then deaths = deaths + 1 end end)

local function pull(name)
	local m = BigWigs:GetModule(name)
	wow.ok(m, "module " .. name)
	mobs, raidDead = {}, false
	zone = type(m.zonename) == "table" and m.zonename[2] or m.zonename
	if BigWigs:IsModuleActive("Azuregos") then BigWigs:DisableModule("Azuregos") end
	for _, other in ipairs(MODULES) do -- (those left active by the test before)
		if BigWigs:IsModuleActive(other) then BigWigs:DisableModule(other) end
	end
	wow.advance(30) -- (past the sync throttles of the test before)
	BigWigs:EnableModule(name)
	if not m.realVictory then
		m.realVictory = m.Victory
		m.Victory = function(self) victories = victories + 1; self:realVictory() end
	end
	m:Engage()
	wow.ok(m.engaged, name .. " engaged")
	deaths, victories = 0, 0
	return m
end
-- the dead mob keeps its combat flag: that must not count
local function fighting(unit, name) mobs[unit] = { name = name, combat = true } end
local function dies(unit, line)
	if mobs[unit] then mobs[unit].dead = true end
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", line)
end
local function state(name) return BigWigs:IsModuleActive(name) and true or false end

for _, name in ipairs(MODULES) do
	local name = name

	wow.test(name .. ": marked, and no death check of its own", function()
		local m = BigWigs:GetModule(name)
		wow.ok(m.multipleMobs, "multipleMobs")
		wow.ok(m.CheckForBossDeath == BigWigs.modulePrototype.CheckForBossDeath, "the Core's CheckForBossDeath")
	end)

	wow.test(name .. ": one of several dies, the module stays", function()
		local m = pull(name)
		fighting("target", name); fighting("raid3target", name)
		dies("target", name .. " dies.")
		wow.advance(4)
		wow.ok(state(name) and m.engaged, "active and engaged")
		wow.eq(deaths, 0, "death syncs"); wow.eq(victories, 0, "victories")
	end)

	for how, line in pairs({ ["killed by the raid"] = name .. " dies.", ["killed by the player"] = "You have slain " .. name .. "!" }) do
		local line = line
		wow.test(name .. ": the last one dies (" .. how .. "), the module ends once", function()
			local m = pull(name)
			fighting("target", name); fighting("raid3target", name)
			dies("target", name .. " dies.")
			wow.advance(2)
			wow.ok(m.engaged, "still engaged after the first")
			dies("raid3target", line)
			wow.advance(0.3)
			wow.ok(m.engaged, "not before half a second")
			wow.advance(0.4)
			wow.ok(not state(name), "module off"); wow.ok(not m.engaged, "not engaged")
			wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", line)
			wow.advance(15)
			wow.eq(deaths, 1, "death syncs"); wow.eq(victories, 1, "victories")
		end)
	end

	wow.test(name .. ": two die at the same time, the module ends once", function()
		pull(name)
		fighting("target", name); fighting("raid3target", name)
		dies("target", name .. " dies."); dies("raid3target", name .. " dies.")
		wow.advance(15)
		wow.ok(not state(name), "module off")
		wow.eq(deaths, 1, "death syncs"); wow.eq(victories, 1, "victories")
	end)

	wow.test(name .. ": wipe after a first death", function()
		local m = pull(name)
		fighting("target", name); fighting("raid3target", name)
		dies("target", name .. " dies.")
		wow.advance(2)
		raidDead = true
		wow.fire("CHAT_MSG_COMBAT_FRIENDLY_DEATH", "Raider1 dies.")
		wow.advance(12)
		wow.eq(deaths, 0, "death syncs"); wow.eq(victories, 0, "victories")
		wow.ok(state(name), "active, ready for the next pull")
		if name == "The Prophet Skeram" then
			wow.ok(m.engaged, "he has no wipe check (CheckForWipe is empty), as before")
		else
			wow.ok(not m.engaged, "reset")
		end
	end)

	wow.test(name .. ": a reset cancels the pending check", function()
		pull(name)
		fighting("target", name)
		dies("target", name .. " dies.")
		BigWigs:BigWigs_RebootModule(name)
		wow.advance(5)
		wow.eq(deaths, 0, "death syncs"); wow.ok(state(name), "active")
	end)
end

wow.test("Skeram: his yell ends the module at once, images still there", function()
	local m = pull("The Prophet Skeram")
	fighting("target", "The Prophet Skeram"); fighting("raid3target", "The Prophet Skeram")
	dies("target", "The Prophet Skeram dies.")
	wow.fire("CHAT_MSG_MONSTER_YELL", "You only delay... the inevitable.", "The Prophet Skeram")
	wow.ok(not m.engaged, "ended by the yell"); wow.ok(not state("The Prophet Skeram"), "off")
	mobs = {}
	wow.advance(5)
	wow.eq(deaths, 1, "death syncs"); wow.eq(victories, 1, "victories")
end)

wow.test("Deathknight Cavalier: a Death Lord still fighting keeps the module, his death ends it", function()
	for _, line in ipairs({ "Death Lord dies.", "You have slain Death Lord!" }) do
		local m = pull("Deathknight Cavalier")
		fighting("target", "Deathknight Cavalier"); fighting("raid3target", "Death Lord")
		dies("target", "Deathknight Cavalier dies.")
		wow.advance(2)
		wow.ok(m.engaged, "Death Lord fighting")
		dies("raid3target", line)
		wow.advance(1)
		wow.ok(not state("Deathknight Cavalier"), line)
		wow.eq(deaths, 1, "death syncs"); wow.eq(victories, 1, "victories")
	end
end)

wow.test("Deathknight Cavalier: the last Death Lord dies, a Cavalier still fighting", function()
	local m = pull("Deathknight Cavalier")
	fighting("target", "Death Lord"); fighting("raid3target", "Deathknight Cavalier")
	dies("target", "Death Lord dies.")
	wow.advance(2)
	wow.ok(m.engaged); wow.eq(deaths, 0, "death syncs")
end)

-- Until 2.0.33 the fourth "dies" line ended the Sentinels' module, whatever was left alive, and
-- the player's own killing blows were not counted.
local SENTINEL = "Anubisath Sentinel"

wow.test("Sentinels: a pack of four, some killed by the player, ends at the fourth", function()
	local m = pull(SENTINEL)
	for i = 1, 4 do fighting("raid" .. i .. "target", SENTINEL) end
	for i = 1, 3 do
		dies("raid" .. i .. "target", i == 2 and "You have slain Anubisath Sentinel!" or "Anubisath Sentinel dies.")
		wow.advance(5)
		wow.ok(m.engaged, "still engaged after death " .. i); wow.eq(deaths, 0, "death syncs")
	end
	dies("raid4target", "Anubisath Sentinel dies.")
	wow.advance(1)
	wow.ok(not state(SENTINEL), "off")
	wow.eq(deaths, 1, "death syncs"); wow.eq(victories, 1, "victories")
end)

wow.test("Sentinels: four dead and a fifth alive, the module stays", function()
	local m = pull(SENTINEL)
	for i = 1, 5 do fighting("raid" .. i .. "target", SENTINEL) end
	for i = 1, 4 do dies("raid" .. i .. "target", "Anubisath Sentinel dies."); wow.advance(4) end
	wow.ok(m.engaged, "engaged"); wow.eq(deaths, 0, "death syncs")
	dies("raid5target", "Anubisath Sentinel dies.")
	wow.advance(1)
	wow.ok(not state(SENTINEL), "off"); wow.eq(deaths, 1, "death syncs")
end)

wow.test("Sentinels: the next pack enables and engages the module again", function()
	local m = pull(SENTINEL)
	fighting("target", SENTINEL)
	dies("target", "Anubisath Sentinel dies.")
	wow.advance(5)
	wow.ok(not state(SENTINEL), "off after the pack")
	mobs = {}
	mobs.target = { name = SENTINEL }
	BigWigs:BigWigs_TargetSeen(SENTINEL, "target")
	wow.ok(state(SENTINEL), "on when one is seen"); wow.ok(not m.engaged, "not engaged yet")
	mobs.target.combat = true
	wow.fire("PLAYER_REGEN_DISABLED")
	wow.advance(1)
	wow.ok(m.engaged, "engaged")
	dies("target", "Anubisath Sentinel dies.")
	wow.advance(5)
	wow.eq(deaths, 2, "death syncs"); wow.eq(victories, 2, "victories")
end)

wow.test("Sentinels: the count sent by an older version is ignored, its end is not", function()
	local m = pull(SENTINEL)
	fighting("target", SENTINEL)
	BigWigs:TriggerEvent("BigWigs_RecvSync", "SentinelAddDead30082", "4", "Raider1")
	wow.advance(1)
	wow.ok(m.engaged, "engaged"); wow.eq(deaths, 0, "death syncs")
	BigWigs:TriggerEvent("BigWigs_RecvSync", "BossDeath", SENTINEL, "Raider1")
	wow.ok(not state(SENTINEL), "off"); wow.eq(victories, 1, "victories")
end)

wow.test("Azuregos: no death check of its own, and not marked as several", function()
	local m = BigWigs:GetModule("Azuregos")
	wow.ok(not m.multipleMobs, "multipleMobs")
	wow.ok(m.CheckForBossDeath == BigWigs.modulePrototype.CheckForBossDeath, "the Core's CheckForBossDeath")
end)

wow.test("Azuregos: his death ends the module at once, even if a target still shows him in combat", function()
	for _, line in ipairs({ "Azuregos dies.", "You have slain Azuregos!" }) do
		local m = pull("Azuregos")
		fighting("target", "Azuregos"); fighting("raid3target", "Azuregos") -- (the same one)
		wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", line)
		wow.ok(not m.engaged and not state("Azuregos"), line)
		wow.advance(15)
		wow.eq(deaths, 1, "death syncs"); wow.eq(victories, 1, "victories")
	end
end)

wow.test("Azuregos: still alive, the death of another mob does nothing", function()
	local m = pull("Azuregos")
	fighting("target", "Azuregos")
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Spirit of Azuregos dies.")
	wow.advance(4)
	wow.ok(m.engaged, "engaged"); wow.eq(deaths, 0, "death syncs")
end)

wow.test("the death of another mob does nothing", function()
	local m = pull("Phantom Servant")
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Death Lord dies.")
	wow.advance(2)
	wow.ok(m.engaged); wow.eq(deaths, 0, "death syncs")
end)

wow.test("the client's own sentence for the player's killing blow", function()
	local saved = SELFKILLOTHER
	SELFKILLOTHER = "你杀死了%s！"
	pull("Dark Rider Champion")
	fighting("target", "Dark Rider Champion")
	dies("target", "你杀死了Dark Rider Champion！")
	wow.advance(1)
	SELFKILLOTHER = saved
	wow.ok(not state("Dark Rider Champion"), "off"); wow.eq(deaths, 1, "death syncs")
end)
