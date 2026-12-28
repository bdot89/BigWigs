-- For test_rejoin.lua: the client of the raider who gives the record ("Leader"), run by pre_rejoin.lua in a
-- process of its own, in another language if asked. It writes what it sends, and what was on its screen.
wow.units.player.name = "Leader"
wow.raid[1].name, wow.raid[2].name = "Leader", "Tester"
wow.advance(12)
-- (a clock no other number looks like: test_rejoin.lua looks for it in the records)
wow.setTime(3000000)
-- (the common part has the raid in combat from the start; this raider was there before the pulls)
BigWigsReload.cameLate = nil

local J = BigWigsReload.rejoin
MESSAGES, GIVEN = {}, {}
local sent = {}
SendAddonMessage = function(prefix, msg, channel)
	if prefix == "BWState" then table.insert(sent, { at = GetTime(), text = msg, channel = channel }) end
end
local LOCALE = wow.os.getenv("BWASKER") or GetLocale()

local function start(name)
	local module = BigWigs:HasModule(name) and BigWigs:GetModule(name)
	-- (their names are in the language of the client)
	for _, m in BigWigs:IterateModules() do if m.bossSync == name then module = module or m end end
	fight(module)
	BigWigs:EnableModule(module:ToString(), true)
	module:Engage()
	return module
end
local function over(module)
	if BigWigs:IsModuleActive(module) then module:Disable() end
	wow.advance(21)
end
local function ask(revision, number)
	sent = {}
	J:Hear("BWState", "Q 1 " .. (revision or BigWigs.revision) .. " " .. (number or 777) .. " " .. LOCALE, "RAID", "Tester")
end
-- the question, the offer, the choice, the record
local function give(as, module, lastMoment)
	ask()
	wow.advance(2.2)
	local offer = sent[1]
	sent = {}
	if lastMoment then lastMoment() end
	J:Hear("BWState", "G 777 Leader", "RAID", "Tester")
	GIVEN[as] = { bars = barsUp(module), scheduled = scheduled(module), clock = GetTime(), zone = raidZone, name = module.bossSync, offeredAt = offer and offer.at }
	wow.advance(3)
	local list = { offer and offer.text or false }
	for _, m in ipairs(sent) do table.insert(list, m.text) end
	MESSAGES[as] = list
end

-- a simple boss: a bar, its countdown (off here, on for the other one), a counter of the dead adds
local garr = start("Garr")
wow.advance(3)
garr:AntimagicPulse()
for _ = 1, 2 do wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, BigWigs:MobName("Firesworn"))) end
wow.advance(2)
garr:DebuffBar("Test Curse", "Leader", "Leader: 1", 40, "Spell_Shadow_CurseOfTounges")
give("garr", garr)
-- the same fight, later: for who saw the boss only then
wow.advance(22)
give("garrLater", garr)

-- who does not answer: another version; one who came in the middle of the fight; one who has it from another
OTHERS = {}
local function silent(why) wow.advance(3) OTHERS[why] = table.getn(sent) end
ask(BigWigs.revision - 1, 778)
silent("version")
local witness = garr.witness
garr.witness = nil
ask(nil, 779)
silent("second hand")
garr.witness = witness
wow.units.raid2target.inCombat = nil
ask(nil, 780)
silent("boss out of combat")
wow.units.raid2target.inCombat = true
-- two others have offered the same already
ask(nil, 781)
local age = math.floor(GetTime() - garr.engagedAt)
J:Hear("BWState", "O 781 Garr:" .. age .. ":2", "RAID", "Tester")
J:Hear("BWState", "O 781 Garr:" .. age + 1 .. ":2", "RAID", "Tester")
silent("others did")
-- or two who tell of another fight: then it speaks
ask(nil, 782)
J:Hear("BWState", "O 782 Garr:" .. age + 90 .. ":2", "RAID", "Tester")
J:Hear("BWState", "O 782 Garr:" .. age + 91 .. ":2", "RAID", "Tester")
silent("others differ")
-- another raider is chosen
ask(nil, 783)
wow.advance(2.2)
sent = {}
J:Hear("BWState", "G 783 Tester", "RAID", "Tester")
silent("not chosen")
-- two questions at once: the first is answered
ask(nil, 785)
J:Hear("BWState", "Q 1 " .. BigWigs.revision .. " 786 " .. LOCALE, "RAID", "Tester")
silent("two questions")
-- chosen without a question
sent = {}
J:Hear("BWState", "G 999 Leader", "RAID", "Tester")
silent("no question")
over(garr)
BigWigsReload.cameLate = true
garr = start("Garr")
wow.advance(3)
ask(nil, 784)
silent("came late")
over(garr)
BigWigsReload.cameLate = nil

-- one with phases, delayed bars and events: Onyxia in the air
local ony = start("Onyxia")
wow.advance(20)
ony:Phase2()
wow.advance(4)
give("onyxia", ony)
over(ony)

-- what is the player's own: a mutation on Leader, and one on another raider
local grob = start("Grobbulus")
wow.advance(3)
grob:Inject("Leader")
grob:Ability("inject", "Leader"):Bar("me", 30, "Spell_Shadow_CallofBone")
grob:Ability("inject", "Tester"):Bar("Tester 1", 30, "Spell_Shadow_CallofBone")
wow.advance(1)
AM_INJECTED = false
for _, f in ipairs(grob.keptOnReload) do f(function(name, value) if name == "amInjected" then AM_INJECTED = value end return value end) end
give("grobbulus", grob)
over(grob)

-- texts made of several, a mark, an interval that may be over, a counter, a health bar, a paused one
local m = start("Gehennas")
m:Bar("Leader", 40, "Spell_Fire_Fire", true, "Red")
m:IntervalBar(string.format("%s 2", "Tester"), 5, 60, "Spell_Fire_Fire")
m:CounterBar("3 / 7", 12, "Spell_Fire_Fire")
m:TriggerEvent("BigWigs_SetCounterBar", m, "3 / 7", 5)
m:TriggerEvent("BigWigs_StartHPBar", m, "(100)", 100, "Interface\\Icons\\Spell_Fire_Fire", true, "Green")
m:TriggerEvent("BigWigs_SetHPBar", m, "(100)", 35)
m:Bar("[1]", 50, "Spell_Fire_Fire")
m:MobText("[1]", "0xF130000001")
m:DelayedBar(20, "2", 25, "Spell_Fire_Fire")
m:DelayedMessage(22, "2 !", "Urgent")
wow.advance(4)
give("kinds", m)
over(m)

-- Razuvious: the Understudies he has no mark on, exhausted, with the time each one is free again
local raz = start("Instructor Razuvious")
wow.advance(2)
raz:Exhausted("0xF130003F6300A001", "NoIcon")
wow.advance(5)
raz:Exhausted("0xF130003F6300A002", "NoIcon")
wow.advance(3)
give("razuvious", raz, function() raz:McLockedSync("Skull") end)
over(raz)

-- Loatheb: the healers' locks, seen (Leader's own, with its bar) or told by the raid (Third's); what was said to Leader
local loa = start("Loatheb")
wow.raid[3] = { name = "Third", rank = 0, class = "Priest", fileName = "PRIEST", health = 100, healthMax = 100, inCombat = true }
loa:TakeOrder({ "Leader", "Tester", "Third" }, 1, "Leader")
wow.advance(7)
local realDebuff = UnitDebuff
UnitDebuff = function(unit, i) if i == 1 and (unit == "player" or unit == "raid1") then return "Interface\\Icons\\Spell_Shadow_AuraOfDarkness" end end
wow.advance(4)
loa:HeardLock("Third")
wow.advance(1)
for _, f in ipairs(loa.keptOnReload) do
	f(function(name, value)
		if name == "heal" then
			value.told, value.whispered, value.noChannel = "next", "Tester", true
			LOATHEB = { own = value.ownEnds and value.ownEnds - GetTime(), cur = value.cur }
			for who, lock in pairs(value.locks) do LOATHEB[who] = lock.ends - GetTime() end
		end
		return value
	end)
end
LOATHEB.at = GetTime()
give("loatheb", loa)
LOATHEB.passed = GIVEN.loatheb.clock - LOATHEB.at
UnitDebuff = realDebuff
over(loa)
wow.raid[3] = nil

-- every module, engaged for a moment
for _, name in ipairs(bossModules()) do
	local module = start(name)
	wow.advance(12.3)
	if module.engaged then
		local text, bars = J:Write({ module }, LOCALE ~= GetLocale())
		GIVEN["all " .. name] = { bars = barsUp(module), scheduled = scheduled(module), clock = GetTime(), zone = raidZone, name = module.bossSync, bossName = name, age = 12.3,
			boss = BigWigsReload.parts.bossState(module), missing = J.missing }
		MESSAGES["all " .. name] = { "O 777 " .. module.bossSync .. ":12:" .. (bars or 0), text or ("not written: " .. tostring(J.why)) }
	end
	if BigWigs:IsModuleActive(module) then module:Disable() end
	wow.advance(6)
end

local out = wow.io.open(wow.os.getenv("BWREJOIN"), "wb")
out:write(wow.dumpVariables({ "MESSAGES", "GIVEN", "OTHERS", "AM_INJECTED", "LOATHEB" }))
out:close()
