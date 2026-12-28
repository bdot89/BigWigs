-- The session before the /reload, run by pre_reload.lua in a process of its own: it writes what the
-- client would find in its saved variables, and what was on the screen.
wow.advance(12)

RELOADS, SEEN = {}, {}
local function logout(as, module)
	SEEN[as] = { bars = barsUp(module), scheduled = scheduled(module), clock = GetTime(), zone = raidZone }
	BigWigsReload:Save()
	RELOADS[as] = BigWigsReloadDB or false
end
local function over(module)
	module:Disable()
	wow.advance(30)
end
local function sync(name, rest) BigWigs:TriggerEvent("BigWigs_RecvSync", name, rest or "", "Leader") end
local function start(name)
	local module = BigWigs:GetModule(name)
	fight(module)
	BigWigs:EnableModule(name, true)
	module:Engage()
	return module
end

-- a simple boss: a bar, its countdown, a counter of the dead adds. Again at the end, with the real event
local function garrFight(as, debuff)
	local garr = start("Garr")
	BigWigs:SetAbilitySetting(garr, "pulse", "countdown", true)
	wow.advance(3)
	garr:AntimagicPulse()
	for _ = 1, 2 do wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, "Firesworn")) end
	wow.advance(2)
	if debuff then garr:DebuffBar("Test Curse", "Leader", "Leader: Test Curse", 40, "Spell_Shadow_CurseOfTounges") end
	logout(as, garr)
	return garr
end
over(garrFight("garr"))

-- one with phases, delayed bars and events: Onyxia in the air
local ony = start("Onyxia")
wow.advance(20)
ony:Phase2()
wow.advance(4)
logout("onyxia", ony)
over(ony)

-- Axelus, 5 s after his second Commanding Shout
local axelus = start("Broodcommander Axelus")
wow.advance(14)
axelus:WaitForShout()
wow.advance(5)
logout("axelus", axelus)
over(axelus)
-- and while the next one is possible: its circle is up
axelus = start("Broodcommander Axelus")
wow.advance(1)
axelus.PlaysCaster = function() return true end
wow.advance(12)
logout("axelus circle", axelus)
over(axelus)
axelus.PlaysCaster = nil

-- the kinds of bars and the scheduled events, on a boss of the raid
local m = start("Gehennas")
function m:TestPhase(n) m.testPhase = n self:Bar("late phase", 30, "Spell_Fire_Fire") end
m:Bar("plain", 40, "Spell_Fire_Fire", true, "Red")
m:Bar("over", 7, "Spell_Fire_Fire")
m:IntervalBar("interval", 20, 30, "Spell_Fire_Fire")
m:IntervalBar("open", 8, 60, "Spell_Fire_Fire")
m:ClickBar("Leader >Click Me<", 30, "Spell_Fire_Fire", "Leader")
m:Bar("Leader mc >Click Me<", 30, "Spell_Fire_Fire")
m:SetCandyBarOnClick("BigWigsBar Leader mc >Click Me<", function(_, _, who) TargetByName(who, true) end, "Leader")
m:CounterBar("counter", 12, "Spell_Fire_Fire")
m:TriggerEvent("BigWigs_SetCounterBar", m, "counter", 5)
m:TriggerEvent("BigWigs_StartHPBar", m, "health", 100, "Interface\\Icons\\Spell_Fire_Fire", true, "Green")
m:TriggerEvent("BigWigs_SetHPBar", m, "health", 35)
m:Bar("stretched", 20, "Spell_Fire_Fire")
m:SetBar("stretched", 50, 60)
m:Bar("renamed", 50, "Spell_Fire_Fire")
m:UpdateBar("renamed", nil, "another text")
m:DelayedBar(8, "from the loading", 30, "Spell_Fire_Fire")
m:DelayedBar(20, "later", 25, "Spell_Fire_Fire")
m:DelayedMessage(7, "too late", "Urgent")
m:DelayedMessage(12, "on time", "Urgent")
m:DelayedSound(13, "Alarm")
m:DelayedSync(7.5, "TestLateSync")
m:DelayedSync(14, "TestSync")
m:ScheduleEvent("testLatePhase", m.TestPhase, 9, m, 3)
function m:TestOnYou(text) self:Ability("curse", UnitName("player")):Say("runaway"):OnYou(text, nil, "Urgent") end
m:ScheduleEvent("testLateOnYou", m.TestOnYou, 7, m, "too late on you")
m:ScheduleEvent("testOnYou", m.TestOnYou, 16, m, "on you on time")
m:Ability("curse", UnitName("player")):Say("runaway"):DelayedMessage(15, "word for you", "Urgent")
m:Ability("curse", "Leader"):Say("runaway"):DelayedMessage(18, "word for another", "Urgent")
m:ScheduleRepeatingEvent("testAgain", m.CheckForWipe, 4, m)
m:ScheduleEvent("testClosure", function() end, 30)
m.storedPlayerMarks = { Leader = { mark = 8, prev = 1, time = GetTime() } }
m.testField = { "a", "b", list = { 1, 2, 3 } }
BigWigs:SetAbilitySetting(m, "curse", "bar", nil)
m:Ability("curse"):Bar("curse bar", 33, "Spell_Fire_Fire", true, "Red")
m:Ability("curse"):Bar("curse bar 2", 34, "Spell_Fire_Fire", true, "Red")
wow.advance(6)
logout("kinds", m)
over(m)

-- a pack of Wyrmguards told by another raider: one marked, with its bar, and one only remembered
local guard = start("Death Talon Wyrmguard")
sync("WyrmguardVuln20043" .. "0xF1300030AC000001", "Nature 8 Red")
sync("WyrmguardVuln20043" .. "0xF1300030AC000002", "Nature 0 Blue")
wow.advance(2)
logout("wyrmguards", guard)
over(guard)

-- fights that are not saved: nobody in combat; no module engaged
m = start("Magmadar")
wow.advance(3)
wow.units.player.inCombat, wow.raid[1].inCombat, wow.raid[2].inCombat = nil, nil, nil
logout("nofight", m)
wow.units.player.inCombat, wow.raid[1].inCombat, wow.raid[2].inCombat = true, true, true
over(m)
logout("nomodule", m)

-- every module, engaged for a moment
for _, name in ipairs(bossModules()) do
	local module = start(name)
	wow.advance(4.3)
	if module.engaged then logout("all " .. name, module) end
	if BigWigs:IsModuleActive(module) then module:Disable() end
	wow.advance(6)
end

-- PLAYER_LOGOUT, once and last: AceDB takes the defaults out of the settings then, before or after
garrFight("real", true)
BigWigsReloadDB = "stale"
wow.fire("PLAYER_LOGOUT")
RELOADS.real = BigWigsReloadDB

local out = wow.io.open(wow.os.getenv("BWRELOAD"), "wb")
out:write(wow.dumpVariables({ "RELOADS", "SEEN" }))
out:close()
