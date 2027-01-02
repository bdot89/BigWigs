-- From the addon folder:
--   wowtest --pre tools/tests/pre_rejoin.lua . Raids/AQ20 Raids/AQ40 Raids/BWL Raids/BlackMorass Raids/DireMaul Raids/EmeraldSanctum Raids/Karazhan Raids/KarazhanUpper Raids/MC Raids/Naxxramas Raids/Onyxia Raids/TMH Raids/UBRS Raids/ZG tools/tests/test_rejoin.lua
-- wowtest-timeout: 120
-- The bars of a fight after a disconnection, given by another raider (Rejoin.lua, issue #206). Their client is
-- another process (rejoin_first.lua), in another language with BWGIVER=deDE.

wow.advance(12)
local J = BigWigsReload.rejoin
local parts = BigWigsReload.parts
-- (the clocks of two computers have nothing to do with each other)
wow.setTime(GetTime() + 500000)

local chosenAt
local sent, told, sounds, shown, syncs = {}, {}, {}, 0, {}
SendAddonMessage = function(prefix, msg, channel)
	if prefix == "BWState" then table.insert(sent, msg) if string.sub(msg, 1, 1) == "G" then chosenAt = GetTime() end wow.eq(channel, "RAID") else table.insert(syncs, msg) end
	wow.ok(string.len(prefix) + string.len(msg) + 1 <= 254, "length " .. string.len(msg))
end
local listener = AceLibrary("AceAddon-2.0"):new("AceEvent-2.0")
listener:RegisterEvent("BigWigs_Message", function(text) table.insert(told, text) end)
listener:RegisterEvent("BigWigs_Sound", function(sound) table.insert(sounds, tostring(sound)) end)
local errors = {}
local handler = geterrorhandler
geterrorhandler = function() return function(e) table.insert(errors, tostring(e)) end end

local function near(a, b, what, by) wow.ok(a and b and math.abs(a - b) < (by or 0.06), (what or "") .. ": " .. tostring(a) .. " / " .. tostring(b)) end
local function hear(text, from) wow.fire("CHAT_MSG_ADDON", "BWState", text, "RAID", from or "Leader") end
local function fights(on)
	local c = on and true or nil
	wow.units.player.inCombat, wow.raid[1].inCombat, wow.raid[2].inCombat = nil, nil, c
end
local function raidOf(...)
	for i = 3, 10 do wow.raid[i] = nil end
	for i, name in ipairs(arg) do
		wow.raid[i + 2] = { name = name, rank = 0, class = "Mage", fileName = "MAGE", health = 100, healthMax = 100 }
	end
end

-- this player is back, in the middle of the fight of that record
local function login(as)
	raidOf()
	local g = GIVEN[as]
	raidZone = g and g.zone or raidZone
	local module
	for _, m in BigWigs:IterateModules() do if g and m.bossSync == g.name then module = m end end
	wow.units.raid2target = nil
	if module then fight(module) end
	sent, told, sounds, syncs, errors = {}, {}, {}, {}, {}
	J.entered, J.ask, J.kept, J.heardAt, J.refused = nil, nil, nil, nil, nil
	BigWigsReload.cameLate, BigWigsReload.last = nil, nil
	fights(true)
	J:EnterWorld()
	return module, g
end
local function number()
	local _, _, n = string.find(sent[table.getn(sent)] or "", "^Q 1 %d+ (%d+) %a%a%a%a$")
	return n
end
-- up to its question
local function asks()
	for _ = 1, 40 do
		wow.advance(0.1)
		if number() then return number() end
	end
end
local function forNumber(text, n) return (string.gsub(text, "^(%u) %d+", "%1 " .. n, 1)) end
local function records(as) local out = {} for i = 2, table.getn(MESSAGES[as]) do out[i - 1] = MESSAGES[as][i] end return out end
local WAY = 0.2 -- seconds, each way
-- the whole of it; how long after the record was made the bars are back
local function given(as, change)
	local module, g = login(as)
	local n = asks()
	hear(forNumber(MESSAGES[as][1], n))
	wow.advance(2.9)
	wow.eq(sent[2], "G " .. n .. " Leader", "chosen")
	wow.advance(2 * WAY)
	-- (made half way between the choice and the first part)
	local made = (chosenAt + GetTime()) / 2
	for i, part in ipairs(records(as)) do
		if i > 1 then wow.advance(0.1) end
		if change then change(i) end
		hear(forNumber(part, n))
	end
	return module, GetTime() - made, g
end
local function over(module)
	J.ask, J.kept = nil, nil
	J:StopRecorder()
	if module and BigWigs:IsModuleActive(module) then module:Disable() end
	wow.units.target = nil
end

local function same(module, as, gone)
	local bars, seen = barsUp(module), GIVEN[as]
	local n = 0
	for text, b in pairs(seen.bars) do
		if GetLocale() == (wow.os.getenv("BWGIVER") or GetLocale()) then
			local left = b.paused and b.left or b.left - gone
			if b.kind == "BigWigs_StartMonitorBar" or b.paused then
				wow.ok(bars[text], "bar " .. text)
			elseif left > 0.3 then
				n = n + 1
				wow.ok(bars[text], as .. ": bar " .. text)
				if bars[text] then near(bars[text].left, left, text) near(bars[text].time, b.time, text .. ", whole") end
			end
		end
	end
	return bars, n
end
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local function variable(module, name)
	local found
	for _, f in ipairs(module.keptOnReload) do f(function(key, value) if key == name then found = value end return value end) end
	return found
end

------------------------------

wow.test("a simple boss: the bars with the time the other raider sees, half the way counted", function()
	local garr, since = given("garr")
	wow.eq(BigWigsReload.last, "given", J.refused)
	wow.ok(garr.engaged and BigWigs:IsModuleActive(garr))
	local bars = same(garr, "garr", since)
	wow.eq(count(bars), 2)
	near(bars[GetLocale() == "enUS" and "Antimagic Pulse" or next(bars)].left, 15.8 - since, "pulse", GetLocale() == "enUS" and 0.05 or 99)
	wow.eq(table.getn(told), 2, table.concat(told, ", ")) -- (the module is on; the timers are back)
	wow.ok(string.find(told[2], "Leader"), told[2])
	wow.eq(table.getn(sounds), 0)
	wow.eq(table.getn(syncs), 0, "nothing told to the raid: " .. table.concat(syncs, ", "))
	near(GetTime() - garr.engagedAt, 7.2 + since, "since when")
	-- the third add dead is the third
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, BigWigs:MobName("Firesworn")))
	wow.ok(string.find(syncs[1] or "", " 3$"), tostring(syncs[1]))
	-- he has it from another: he does not pass it on
	wow.eq(garr.witness, nil)
	local n = table.getn(sent)
	hear("Q 1 " .. BigWigs.revision .. " 4242 enUS")
	wow.advance(3)
	wow.eq(table.getn(sent), n)
	-- the next pull is his own again
	fights(false)
	wow.advance(12)
	wow.ok(not garr.engaged, "the wipe check ends it")
	fights(true)
	garr:Engage()
	wow.eq(garr.witness, "pull")
	over(garr)
end)

wow.test("one with phases: Onyxia in the air", function()
	local ony, since = given("onyxia")
	wow.eq(BigWigsReload.last, "given", J.refused)
	same(ony, "onyxia", since)
	wow.eq(variable(ony, "phase"), 2)
	wow.ok(not barsUp(ony)["Next Flame Breath"], "nothing of phase 1")
	local kept = BigWigsAreas:Of(ony)
	wow.ok(not (kept or {}).tailSweep, "nor its area")
	local wave = scheduled(ony).OnyxiaWhelps
	near(wave, GIVEN.onyxia.scheduled.OnyxiaWhelps - since, "the next wave")
	-- the engage sync, or her yell again: nothing starts again
	BigWigs:TriggerEvent("BigWigs_RecvSync", "BossEngaged", "Onyxia", "Leader")
	ony:Phase2()
	same(ony, "onyxia", since)
	wow.advance(wave + 0.1)
	local left = 0
	for _, b in pairs(barsUp(ony)) do if b.left > 0 then left = left + 1 end end
	wow.eq(left, 1, "the bar of the next wave")
	over(ony)
end)

wow.test("the player's own is not taken from the other raider", function()
	wow.eq(AM_INJECTED, true)
	local grob, since = given("grobbulus")
	wow.eq(BigWigsReload.last, "given", J.refused)
	wow.ok(not variable(grob, "amInjected"), "not injected")
	local bars = barsUp(grob)
	wow.ok(not bars.me, "a bar about them")
	wow.ok(bars["Tester 1"], "a bar about another")
	wow.eq(grob.toldOnYou, nil)
	wow.eq(count(grob.sayCountdowns or {}), 0)
	for id in pairs(scheduled(grob)) do wow.ok(not string.find(id, "SayCountdown"), id) end
	over(grob)
end)

wow.test("the options are this player's: a bar turned off, a color, a countdown", function()
	local garr
	for _, m in BigWigs:IterateModules() do if m.bossSync == "Garr" then garr = m end end
	garr.db.profile.pulse = false
	given("garr")
	wow.eq(BigWigsReload.last, "given", J.refused)
	wow.eq(count(barsUp(garr)), 1, "the option is off")
	garr.db.profile.pulse = true
	over(garr)
	BigWigs:SetAbilitySetting(garr, "pulse", "bar", false)
	given("garr")
	wow.eq(count(barsUp(garr)), 1, "its bar is off")
	BigWigs:ResetAbility(garr)
	over(garr)
	BigWigs:SetAbilitySetting(garr, "pulse", "countdown", true)
	given("garr")
	local found = 0
	for id in pairs(scheduled(garr)) do if string.find(id, "Countdown") then found = found + 1 end end
	wow.eq(found, 3, "counted here, though not for the other raider")
	local text, c = next(garr.countdowns)
	near(c.ends - GetTime(), barsUp(garr)[text].left, "the same end as its bar")
	BigWigs:ResetAbility(garr)
	over(garr)
end)

wow.test("every kind of bar", function()
	local m, since = given("kinds")
	wow.eq(BigWigsReload.last, "given", J.refused)
	local bars = barsUp(m)
	near(bars["(100)"].left, 65, "health")
	near(bars["3 / 7"].left, 7, "counter")
	near(bars["Tester 2"].left, -1.2 - since, "an interval past its first end")
	near(bars["[1]"].left, 43.8 - since, "a text of the code")
	wow.eq(m.mobTexts["[1]"], "0xF130000001", "the monster of a bar")
	wow.advance(13.9 - since)
	wow.ok(barsUp(m)["2"], "a delayed bar")
	wow.advance(2)
	wow.eq(told[table.getn(told)], "2 !", "a delayed message")
	over(m)
end)

wow.test("Razuvious: when each exhausted Understudy is free again, and which one the next is", function()
	local raz, since = given("razuvious")
	wow.eq(BigWigsReload.last, "given", J.refused)
	local L = AceLibrary("AceLocale-2.2"):new("BigWigs" .. raz:ToString())
	local first, second = L["understudy"], L["understudy"] .. " 2"
	local passed = 10.2 + since -- since the first one was exhausted
	near(raz.locks[first] and raz.locks[first].ends - GetTime(), 60 - passed, "free again")
	near(raz.locks[second] and raz.locks[second].ends - GetTime(), 65 - passed, "the second")
	local bars = barsUp(raz)
	near((bars[L["mcLocked_bar"] .. first] or {}).left, 60 - passed, "its bar")
	near((bars[L["mcLocked_bar"] .. second] or {}).left, 65 - passed, "the second bar")
	near(scheduled(raz)["RazuviousReady" .. first], 55 - passed, "told 5 s before")
	near(scheduled(raz)["RazuviousReady" .. second], 60 - passed, "the second told 5 s before")
	-- the line of the raid that waited to know if it was a third one
	wow.advance(1.2)
	wow.ok(raz.locks[RAID_TARGET_8 or "Skull"], "the third, with a mark")
	wow.ok(barsUp(raz)[L["mcLocked_bar"] .. (RAID_TARGET_8 or "Skull")], "its bar")
	-- the same one told again is not another; a new one is
	raz:Exhausted("0xF130003F6300A001", "NoIcon")
	wow.ok(not raz.locks[L["understudy"] .. " 3"], "the same again")
	raz:Exhausted("0xF130003F6300A003", "NoIcon")
	wow.ok(raz.locks[L["understudy"] .. " 3"], "the next one")
	BigWigs:SetAbilitySetting(raz, "ready", "message", true)
	wow.advance(55 - passed - 1.2 - 0.3)
	local n = table.getn(told)
	wow.advance(0.6)
	local text = table.concat(told, "|", n + 1)
	wow.ok(string.find(text, string.format(L["msg_ready"], first), 1, true), "said: " .. text)
	wow.ok(barsUp(raz)[L["mcLocked_bar"] .. first], "its bar has 5 s left")
	wow.advance(5)
	raz:Exhausted("0xF130003F6300A004", "NoIcon")
	near(raz.locks[first].ends - GetTime(), 60, "free: its name is taken again")
	wow.eq(table.concat(errors, "\n"), "")
	BigWigs:ResetAbility(raz)
	over(raz)
end)

wow.test("Loatheb: the healers' locks, not the other player's own lock nor what was said to them", function()
	wow.ok(LOATHEB.own and LOATHEB.Leader and LOATHEB.Third and LOATHEB.cur, "the other one had them: " .. tostring(LOATHEB.own) .. " " .. tostring(LOATHEB.Leader) .. " " .. tostring(LOATHEB.Third) .. " " .. tostring(LOATHEB.cur))
	local loa, since = given("loatheb", function(i) if i == 1 then raidOf("Third") end end)
	wow.eq(BigWigsReload.last, "given", J.refused)
	local heal = variable(loa, "heal")
	near(heal.locks.Leader and heal.locks.Leader.ends - GetTime(), LOATHEB.Leader - LOATHEB.passed - since, "the one who was seen")
	near(heal.locks.Third and heal.locks.Third.ends - GetTime(), LOATHEB.Third - LOATHEB.passed - since, "the one told")
	wow.eq(heal.cur, LOATHEB.cur)
	wow.eq(tostring(heal.ownEnds) .. tostring(heal.told) .. tostring(heal.whispered) .. tostring(heal.noChannel), "nilnilnilnil")
	local L = AceLibrary("AceLocale-2.2"):new("BigWigs" .. loa:ToString())
	wow.ok(not barsUp(loa)[L["bar_corruptedMind"]], "Leader's own bar")
	loa:TakeOrder({ "Leader", "Tester", "Third" }, 1, "Leader")
	wow.advance(2)
	wow.ok(variable(loa, "heal").locks.Leader and variable(loa, "heal").locks.Third, "still locked")
	wow.eq(table.concat(errors, "\n"), "")
	over(loa)
end)

-- what comes to nothing: no bar, no error, and the module does not start its fight over the one going on
local function nothing(module, why)
	wow.eq(BigWigsReload.last, why)
	wow.ok(not module.engaged, "not engaged")
	wow.eq(count(barsUp(module)), 0, "no bar")
	wow.eq(table.concat(errors, "\n"), "")
end

wow.test("nobody answers: asked twice, then as before", function()
	local garr = login("garr")
	wow.advance(9)
	local questions = 0
	for _, m in ipairs(sent) do if string.find(m, "^Q") then questions = questions + 1 end end
	wow.eq(questions, 2)
	wow.eq(table.getn(sent), 2)
	nothing(garr, "nobody")
	wow.ok(not BigWigsReload:Holds(garr), "free")
	over(garr)
	-- a pull while it asks: told by another raider, started as far as it is
	garr = login("garr")
	wow.advance(4)
	wow.fire("CHAT_MSG_ADDON", "BigWigs", "BossEngaged Garr", "RAID", "Leader")
	wow.ok(not garr.engaged, "held")
	wow.advance(4)
	wow.ok(garr.engaged)
	local late = GetTime() - garr.engagedAt
	wow.ok(late > 1 and late < 4.1, "late " .. late)
	for text, b in pairs(barsUp(garr)) do near(b.left, b.time - late, text) end
	over(garr)
	-- or seen by this one: nobody has the version, and the pull came 3 s after the login
	fights(false)
	garr = login("garr")
	fights(false)
	wow.advance(3)
	fights(true)
	local at = GetTime()
	garr:Engage()
	wow.ok(not garr.engaged or garr.engagedAt == at)
	wow.advance(9)
	wow.ok(garr.engaged, BigWigsReload.last)
	near(garr.engagedAt, at, "since the pull")
	over(garr)
end)

wow.test("the one chosen does not answer: another one; none does: nothing", function()
	local garr = login("garr")
	raidOf("Third", "Fourth")
	local n = asks()
	local offer = forNumber(MESSAGES.garr[1], n)
	hear((string.gsub(offer, ":2$", ":9")), "Third")
	hear(offer, "Leader")
	hear(offer, "Fourth")
	wow.advance(2.9)
	wow.eq(sent[2], "G " .. n .. " Third", "the one with the most bars")
	wow.advance(3.1)
	wow.eq(table.getn(sent), 3)
	local _, _, second = string.find(sent[3], "^G %d+ (%a+)$")
	wow.ok(second == "Leader" or second == "Fourth", tostring(second))
	for _, part in ipairs(records("garr")) do hear(forNumber(part, n), "Third") end
	wow.ok(not garr.engaged, "an answer that comes too late is not taken")
	for _, part in ipairs(records("garr")) do hear(forNumber(part, n), second) end
	wow.eq(BigWigsReload.last, "given", J.refused)
	over(garr)

	garr = login("garr")
	raidOf("Third", "Fourth", "Fifth")
	n = asks()
	for _, name in ipairs({ "Leader", "Third", "Fourth", "Fifth" }) do hear(forNumber(MESSAGES.garr[1], n), name) end
	wow.advance(14)
	wow.eq(table.getn(sent), 4, "three asked, no more")
	nothing(garr, "no record")
	garr:Engage()
	wow.ok(not garr.engaged, "it does not start in the middle of the fight")
	fights(false)
	wow.advance(2)
	fights(true)
	garr:Engage()
	wow.ok(garr.engaged, "the next one is free")
	over(garr)
end)

wow.test("several offers, and records nobody asked for: one is asked, one is taken", function()
	local garr = login("garr")
	raidOf("Third", "Fourth")
	local n = asks()
	for _, name in ipairs({ "Leader", "Third", "Fourth" }) do hear(forNumber(MESSAGES.garr[1], n), name) end
	for _, part in ipairs(records("garr")) do hear(forNumber(part, n), "Fourth") end
	wow.ok(not garr.engaged, "nobody was chosen yet")
	wow.advance(2.9)
	wow.eq(table.getn(sent), 2)
	local _, _, chosen = string.find(sent[2], "^G %d+ (%a+)$")
	local other = chosen == "Third" and "Fourth" or "Third"
	local list = records("garr")
	for i, part in ipairs(list) do
		hear(forNumber(part, n), other)
		hear(forNumber(part, n), chosen)
	end
	wow.eq(BigWigsReload.last, "given", J.refused)
	local at = garr.engagedAt
	for _, part in ipairs(list) do hear(forNumber(part, n), chosen) end
	wow.eq(garr.engagedAt, at)
	wow.eq(count(barsUp(garr)), 2)
	over(garr)
end)

wow.test("two raiders tell of different fights: the most of them, else nothing", function()
	local garr = login("garr")
	raidOf("Third")
	local n = asks()
	hear(forNumber(MESSAGES.garr[1], n), "Leader")
	hear("O " .. n .. " Garr:300:4", "Third")
	wow.advance(2.9)
	wow.eq(table.getn(sent), 1, "nobody chosen")
	nothing(garr, "no agreement")
	garr:Engage()
	wow.ok(not garr.engaged)
	over(garr)
	garr = login("garr")
	raidOf("Third", "Fourth")
	n = asks()
	hear("O " .. n .. " Garr:300:4", "Third")
	hear(forNumber(MESSAGES.garr[1], n), "Leader")
	hear("O " .. n .. " Garr:8:1", "Fourth")
	wow.advance(2.9)
	wow.eq(sent[2], "G " .. n .. " Leader")
	-- and a record of another fight than the one offered is not taken
	J.ask.offers.Leader = { Garr = { age = 100, bars = 2 } }
	for _, part in ipairs(records("garr")) do hear(forNumber(part, n)) end
	wow.ok(not garr.engaged)
	over(garr)
end)

wow.test("cut, in disorder, changed, too long: not taken, and another one is asked", function()
	local list = records("onyxia")
	local function try(what, parts)
		local ony = login("onyxia")
		raidOf("Third")
		local n = asks()
		hear((string.gsub(forNumber(MESSAGES.onyxia[1], n), ":1$", ":9")), "Leader")
		hear(forNumber(MESSAGES.onyxia[1], n), "Third")
		wow.advance(2.9)
		wow.eq(sent[2], "G " .. n .. " Leader")
		for _, part in ipairs(parts) do hear(forNumber(part, n)) end
		wow.advance(3.1)
		wow.eq(sent[3], "G " .. n .. " Third", what)
		wow.ok(not ony.engaged, what)
		wow.eq(count(barsUp(ony)), 0, what)
		wow.eq(table.concat(errors, "\n"), "", what)
		over(ony)
	end
	try("the end is missing", { list[1] })
	try("a cut part", { list[1], string.sub(list[2], 1, -9) })
	try("in disorder", { list[2], list[1] })
	try("one letter", { (string.gsub(list[1], "phase#2", "phase#3")), list[2] })
	try("too many parts", { "D 1 1 999 #1;" })
	try("no number", { "D 1 x y" })
	try("nothing", { "D 1 1 1 " })
end)

-- a record with its checksum right, whatever is in it
local function sum(s)
	local a, b = 1, 0
	for i = 1, string.len(s) do a = math.mod(a + string.byte(s, i), 65521) b = math.mod(b + a, 65521) end
	return s .. string.format("%04x%04x", b, a)
end
local function whole(as)
	local out = ""
	for _, part in ipairs(records(as)) do out = out .. string.gsub(part, "^D %d+ %d+ %d+ ", "", 1) end
	return string.sub(out, 1, -9)
end
local function take(as, text)
	local module = login(as)
	local n = asks()
	hear(forNumber(MESSAGES[as][1], n))
	wow.advance(2.9)
	text = sum(text)
	local size = math.ceil(string.len(text) / 225)
	for i = 1, size do hear("D " .. n .. " " .. i .. " " .. size .. " " .. string.sub(text, (i - 1) * 225 + 1, i * 225)) end
	return module
end

wow.test("a record made up: another version, an unknown boss, variable or field, values out of bounds, a method that is not allowed", function()
	local good = whole("onyxia")
	local ony = take("onyxia", good)
	wow.eq(BigWigsReload.last, "given", J.refused)
	over(ony)
	local function refused(what, from, to)
		local text, n = string.gsub(good, from, to, 1)
		wow.eq(n, 1, what)
		ony = take("onyxia", text)
		wow.ok(not ony.engaged, what)
		wow.eq(count(barsUp(ony)), 0, what)
		wow.eq(table.concat(errors, "\n"), "", what)
		over(ony)
	end
	refused("version", "#" .. BigWigs.revision, "#" .. BigWigs.revision - 1)
	refused("format", "^#1", "#2")
	refused("boss", "\"6:Onyxia", "\"6:Onyxya")
	refused("variable", "\"5:phase", "\"5:phasf")
	refused("the kind of a variable", "\"5:phase#2;", "\"5:phaseT")
	refused("a state", "\"6:combat", "\"6:combaz")
	refused("since when", "@%-26%.20;", "@-26000;")
	refused("a field that is not one", "}{}", "}{\"4:core#1;}")
	refused("a method as a field", "}{}", "}{\"8:Victory2T\"7:EngageeT\"6:EngageT}")
	refused("a setting of the module", "}{}", "}{\"13:toggleoptions{}}")
	-- of what is only missing: that bar, or that event
	local function without(what, from, to, bars, events)
		local text, n = string.gsub(good, from, to, 1)
		wow.eq(n, 1, what)
		ony = take("onyxia", text)
		wow.eq(BigWigsReload.last, "given", what .. " " .. tostring(J.refused))
		wow.eq(count(barsUp(ony)), bars, what)
		wow.eq(scheduled(ony).OnyxiaWhelps and 1 or 0, events, what)
		wow.eq(table.concat(errors, "\n"), "", what)
		over(ony)
	end
	without("a text unknown here", "L12:whelps_first", "L12:whelps_worst", 0, 1)
	without("a time too long", "#17;@", "#17000;@", 0, 1)
	without("a method of the core", "M\"8:WhelpsIn", "M\"8:Announce", 1, 0)
	without("a method of the core", "M\"8:WhelpsIn", "M\"17:SendBossDeathSync", 1, 0)
	without("an event of the core", "M\"8:WhelpsIn", "\"20:BigWigs_RebootModule", 1, 0)
end)

wow.test("any letter changed anywhere: never an error, nor a sync", function()
	local good = whole("garr")
	local changes = { "#", "@", "{", "}", "[", "]", "9", ";", ":", "~", "N", "&", "f", "\"", "m", "z", "|" }
	local tried = 0
	for i = 1, string.len(good) do
		local c = changes[math.random(1, table.getn(changes))]
		local text = sum(string.sub(good, 1, i - 1) .. c .. string.sub(good, i + 1))
		local ok, a, b = pcall(J.Read, J, text, GetTime())
		wow.ok(ok, tostring(a))
		if ok and a then
			tried = tried + 1
			if math.mod(tried, 6) == 0 then
				local garr = take("garr", string.sub(text, 1, -9))
				wow.eq(table.concat(errors, "\n"), "", text)
				wow.eq(table.getn(syncs), 0, table.concat(syncs, ", "))
				over(garr)
			end
		end
	end
	wow.ok(tried > 20, "read all the same: " .. tried)
end)

wow.test("the other raider's client: when it answers, and when not", function()
	for why, n in pairs(OTHERS) do wow.eq(n, (why == "others differ" or why == "two questions") and 1 or 0, why) end
end)

wow.test("the fight is over meanwhile", function()
	local garr = login("garr")
	local n = asks()
	hear(forNumber(MESSAGES.garr[1], n))
	wow.advance(2.9)
	fights(false)
	for _, part in ipairs(records("garr")) do hear(forNumber(part, n)) end
	wow.advance(6)
	nothing(garr, "over")
	over(garr)
	-- the boss is dead
	garr = login("garr")
	n = asks()
	hear(forNumber(MESSAGES.garr[1], n))
	wow.advance(2.9)
	wow.units.raid2target.dead, wow.units.raid2target.inCombat = true, nil
	for _, part in ipairs(records("garr")) do hear(forNumber(part, n)) end
	wow.advance(6)
	nothing(garr, "dead")
	over(garr)
	-- told by the raid, before the record comes; nobody targets him
	garr = login("garr")
	n = asks()
	hear(forNumber(MESSAGES.garr[1], n))
	wow.advance(2.9)
	wow.fire("CHAT_MSG_ADDON", "BigWigs", "BossDeath Garr", "RAID", "Leader")
	for _, part in ipairs(records("garr")) do hear(forNumber(part, n)) end
	wow.advance(1)
	nothing(garr, "dead")
	over(garr)
	-- nobody sees him in combat: waited for, then nothing
	garr = login("garr")
	n = asks()
	hear(forNumber(MESSAGES.garr[1], n))
	wow.advance(2.9)
	wow.units.raid2target = nil
	for _, part in ipairs(records("garr")) do hear(forNumber(part, n)) end
	wow.ok(J.ask, "waiting")
	wow.advance(110)
	wow.ok(J.ask and not garr.engaged, "still waiting")
	wow.advance(20)
	nothing(garr, "boss")
	wow.eq(table.getn(sent), 2, "the raid was asked once")
	over(garr)
	-- nobody fights: nothing is asked
	garr = login("garr")
	fights(false)
	wow.advance(10)
	wow.eq(table.getn(sent), 0)
	nothing(garr, "calm")
	over(garr)
end)

-- back with the boss far away: the record comes, nobody in sight targets him
local function far()
	local garr = login("garr")
	local n = asks()
	hear(forNumber(MESSAGES.garr[1], n))
	wow.advance(2.9)
	local boss = wow.units.raid2target
	wow.units.raid2target = nil
	for _, part in ipairs(records("garr")) do hear(forNumber(part, n)) end
	local start = GetTime() - 7.2 -- (since when he is fought, as the record tells)
	wow.advance(10)
	wow.eq(J.ask and J.ask.state, "far", "waited for (" .. tostring(BigWigsReload.last) .. ")")
	wow.eq(table.getn(sent), 2)
	wow.ok(not garr.engaged)
	return garr, boss, start
end
-- the raider answers once more
local function answers(text, age)
	local n = asks()
	wow.ok(n, "asked again")
	if not n then return end
	hear("O " .. n .. " Garr:" .. math.floor(age) .. ":2")
	wow.advance(2.9)
	wow.eq(sent[table.getn(sent)], "G " .. n .. " Leader")
	local size = math.ceil(string.len(text) / 225)
	for i = 1, size do hear("D " .. n .. " " .. i .. " " .. size .. " " .. string.sub(text, (i - 1) * 225 + 1, i * 225)) end
end

wow.test("the boss far away for a while: asked again once he is seen, with the bars of that moment", function()
	local _, _, age = string.find(MESSAGES.garrLater[1], "Garr:(%d+)")
	local garr, boss, start = far()
	-- (the module starts nothing of its own meanwhile)
	garr:Engage()
	wow.ok(not garr.engaged, "held")
	wow.advance(start + age - 1 - GetTime())
	wow.eq(J.ask and J.ask.state, "far")
	sent = {}
	wow.units.raid2target = boss
	answers(sum(whole("garrLater")), GetTime() - start)
	wow.eq(BigWigsReload.last, "given", J.refused)
	wow.ok(garr.engaged)
	near(garr.engagedAt, start, "the same fight", 5)
	local _, n = same(garr, "garrLater", (GetTime() - chosenAt) / 2)
	wow.ok(n > 0 or GetLocale() ~= (wow.os.getenv("BWGIVER") or GetLocale()), "a bar to compare")
	wow.eq(count(barsUp(garr)), count(GIVEN.garrLater.bars), "no bar of the first record")
	wow.eq(table.concat(errors, "\n"), "")
	over(garr)
end)

wow.test("the boss far away, then another try: nothing", function()
	-- the raid was seen out of combat
	local garr, boss = far()
	fights(false)
	wow.advance(3.5)
	nothing(garr, "over")
	fights(true)
	wow.units.raid2target = boss
	sent = {}
	wow.advance(6)
	wow.eq(table.getn(sent), 0, "nothing asked")
	nothing(garr, "over")
	over(garr)
	-- it was not seen (out of sight itself): the raid tells of a fight that began later
	local fresh = whole("garr")
	garr, boss = far()
	wow.advance(30)
	sent = {}
	wow.units.raid2target = boss
	answers(sum(fresh), 7)
	nothing(garr, "another fight")
	garr:Engage()
	wow.ok(not garr.engaged, "nor in the middle of it")
	fights(false)
	wow.advance(2)
	fights(true)
	garr:Engage()
	wow.ok(garr.engaged, "the next one is free")
	over(garr)
end)

wow.test("the boss far away, then dead, or nobody knows of him any more: nothing", function()
	local garr, boss = far()
	wow.fire("CHAT_MSG_ADDON", "BigWigs", "BossDeath Garr", "RAID", "Leader")
	wow.advance(1)
	wow.units.raid2target = boss
	wow.advance(6)
	nothing(garr, "dead")
	over(garr)
	-- his corpse is all there is to see
	garr, boss = far()
	boss.dead, boss.inCombat = true, nil
	wow.units.raid2target = boss
	wow.advance(6)
	nothing(garr, "dead")
	over(garr)
	-- alive, out of combat: he went back home
	garr, boss = far()
	boss.inCombat = nil
	wow.units.raid2target = boss
	sent = {}
	wow.advance(130)
	wow.eq(table.getn(sent), 0)
	nothing(garr, "boss")
	over(garr)
	-- seen, and no answer: the fight they told of is over for them
	garr, boss = far()
	wow.units.raid2target = boss
	wow.advance(10)
	nothing(garr, "nobody")
	garr:Engage()
	wow.ok(not garr.engaged, "not started in the middle")
	over(garr)
	-- seen for a moment only, each time: three more questions at most
	garr, boss = far()
	sent = {}
	local text = whole("garr")
	for _ = 1, 3 do
		wow.units.raid2target = boss
		wow.advance(0.6)
		local n = asks()
		wow.ok(n, "asked")
		wow.units.raid2target = nil
		if n then
			local begun = 0
			for _, at in pairs(J.ask.starts) do begun = GetTime() - at end
			hear("O " .. n .. " Garr:" .. math.floor(begun) .. ":2")
			wow.advance(2.9)
			-- (a record of that moment, but for its bars)
			local now = string.gsub(text, "^(#1;#%d+;[^#]*#%d+;#1;[^@]*)@%-[%d%.]+;", "%1@-" .. string.format("%.2f", begun + 2.9) .. ";", 1)
			now = sum(now)
			for i = 1, math.ceil(string.len(now) / 225) do hear("D " .. n .. " " .. i .. " " .. math.ceil(string.len(now) / 225) .. " " .. string.sub(now, (i - 1) * 225 + 1, i * 225)) end
			wow.advance(6)
			sent = {}
		end
	end
	wow.units.raid2target = boss
	wow.advance(3)
	wow.eq(table.getn(sent), 0, "no more")
	nothing(garr, "boss")
	over(garr)
end)

wow.test("what happens while the record is on its way is not lost, nor told twice", function()
	local garr, since = given("garr", function(i)
		if i == 2 then
			wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, BigWigs:MobName("Firesworn")))
			table.insert(told, "--")
		end
	end)
	wow.eq(BigWigsReload.last, "given", J.refused)
	wow.eq(variable(garr, "addDead"), 3, "counted from the two of the record")
	wow.eq(told[table.getn(told) - 1], "--", "no alert again: " .. table.concat(told, ", "))
	over(garr)
	-- a cast: its bar is as far as it is
	garr = given("garr", function(i)
		if i == 2 then
			wow.fire("CHAT_MSG_ADDON", "BigWigs", "GarrAntimagicPulse" .. garr.revision, "RAID", "Leader")
		end
	end)
	wow.eq(BigWigsReload.last, "given", J.refused)
	over(garr)
end)

wow.test("several are back at once: one question, one choice, the same record for all", function()
	local garr = login("garr")
	raidOf("Third")
	-- another one asks first
	wow.advance(0.05)
	hear("Q 1 " .. BigWigs.revision .. " 555 enUS", "Third")
	-- (this one was still looking at the fight, or about to ask)
	if J.ask.state ~= "listen" then
		wow.advance(0.1)
		if J.ask.state == "wait" then hear("Q 1 " .. BigWigs.revision .. " 555 enUS", "Third") end
	end
	wow.eq(J.ask.state, "listen")
	hear(forNumber(MESSAGES.garr[1], 555))
	wow.advance(2.8)
	hear("G 555 Leader", "Third")
	wow.advance(0.4)
	for _, part in ipairs(records("garr")) do hear(forNumber(part, 555)) end
	wow.eq(BigWigsReload.last, "given", J.refused)
	wow.eq(table.getn(sent), 0, table.concat(sent, ", "))
	over(garr)
	-- the other one is gone before choosing: this one does
	garr = login("garr")
	raidOf("Third")
	wow.advance(0.1)
	hear("Q 1 " .. BigWigs.revision .. " 556 enUS", "Third")
	hear(forNumber(MESSAGES.garr[1], 556))
	wow.advance(5)
	wow.eq(sent[1], "G 556 Leader")
	over(garr)
	-- two ask at the same moment: the question the server passed on first is the one
	garr = login("garr")
	raidOf("Third")
	local n = asks()
	hear("Q 1 " .. BigWigs.revision .. " 100557 enUS", "Third")
	wow.eq(J.ask.number, "100557", "the other one was first")
	hear("Q 1 " .. BigWigs.revision .. " " .. n .. " enUS", "Tester")
	hear(forNumber(MESSAGES.garr[1], 100557))
	wow.advance(2.8)
	hear("G 100557 Leader", "Third")
	for _, part in ipairs(records("garr")) do hear(forNumber(part, 100557)) end
	wow.eq(BigWigsReload.last, "given", J.refused)
	wow.eq(table.getn(sent), 1)
	over(garr)
	garr = login("garr")
	raidOf("Third")
	n = asks()
	hear("Q 1 " .. BigWigs.revision .. " " .. n .. " enUS", "Tester")
	hear("Q 1 " .. BigWigs.revision .. " 100558 enUS", "Third")
	wow.eq(J.ask.number, n, "this one was first")
	over(garr)
	-- the record for all is cut: the one who only listens leaves the choice to the one who asked, then takes it
	garr = login("garr")
	raidOf("Third", "Fourth")
	wow.advance(0.1)
	hear("Q 1 " .. BigWigs.revision .. " 559 enUS", "Third")
	hear(forNumber(MESSAGES.garr[1], 559))
	hear(forNumber(MESSAGES.garr[1], 559), "Fourth")
	wow.advance(2.8)
	hear("G 559 Leader", "Third")
	hear("D 559 2 2 x")
	wow.advance(0.5)
	wow.eq(table.getn(sent), 0)
	wow.advance(2)
	wow.eq(sent[1], "G 559 Fourth")
	over(garr)
	-- a record is on its way: the question waits for its end
	garr = login("garr")
	raidOf("Third")
	for _ = 1, 12 do
		hear("D 600 1 9 x", "Third")
		wow.advance(0.3)
	end
	wow.eq(table.getn(sent), 0)
	wow.advance(2.2)
	wow.ok(number())
	over(garr)
end)

wow.test("who is not in the raid, and what is not for this", function()
	local garr = login("garr")
	local n = asks()
	hear(forNumber(MESSAGES.garr[1], n), "Stranger")
	wow.fire("CHAT_MSG_ADDON", "BWState", forNumber(MESSAGES.garr[1], n), "GUILD", "Leader")
	wow.advance(2.9)
	wow.eq(count(J.ask and J.ask.offers or {}), 0)
	over(garr)
	-- the usual syncs of Big Wigs do not see it: that is all an older version knows
	local seen
	listener:RegisterEvent("BigWigs_RecvSync", function() seen = true end)
	hear("Q 1 " .. BigWigs.revision .. " 4243 enUS")
	hear("O 4243 Garr:7:2")
	listener:UnregisterEvent("BigWigs_RecvSync")
	wow.ok(not seen)
end)

wow.test("after a /reload whose record is good, nothing is asked; after a login, it is not used", function()
	local garr, since = given("garr")
	BigWigsReload:Save()
	local record = BigWigsReloadDB
	BigWigsReloadDB = nil
	wow.ok(record, "saved")
	over(garr)
	garr = login("garr")
	BigWigsReload.loadedAt = GetTime()
	BigWigsReload:Take(record)
	wow.advance(6)
	wow.eq(BigWigsReload.last, "restored")
	wow.ok(garr.engaged)
	wow.eq(table.getn(sent), 0, table.concat(sent, ", "))
	over(garr)
	-- too old: the raid is asked
	garr = login("garr")
	BigWigsReload.loadedAt = record.clock + 60
	BigWigsReload:Take(record)
	wow.eq(BigWigsReload.last, "age")
	wow.ok(asks())
	over(garr)
end)

-- every boss: the bars and the events of the other raider's screen
local tried = 0
for as in pairs(GIVEN) do
	if string.sub(as, 1, 4) == "all " then
		tried = tried + 1
		local scenario = as
		wow.test(scenario, function()
			local module, g = login(scenario)
			wow.ok(string.find(MESSAGES[scenario][2], "^#1"), MESSAGES[scenario][2])
			local text = MESSAGES[scenario][2]
			wow.ok(not string.find(text, "#30%d%d%d%d%d"), "a time of the other clock: " .. text)
			local f, why = J:Read(text, GetTime())
			wow.ok(f, tostring(why))
			if not f then return end
			for i, b in ipairs(f[1].bars) do wow.ok(b, "bar " .. i .. " is not read: " .. text) end
			for i, e in ipairs(f[1].events) do wow.ok(e, "event " .. i .. " is not read: " .. text) end
			J.ask = { state = "check", read = f, offers = {}, giver = "Leader", cut = GetTime(), since = GetTime(), start = GetTime() }
			if g.boss == "none" then wow.units.raid2target = nil end
			J:Check()
			wow.eq(BigWigsReload.last, "given", J.refused)
			local bars, n = same(module, scenario, 0)
			local events = scheduled(module)
			for id, left in pairs(g.scheduled) do
				local own = string.find(id, "_Check") or string.find(id, "ountdown") or string.find(id, "BigWigsCreatureMarks") or string.find(id, "ScheduledEventPrefix") and GetLocale() ~= (wow.os.getenv("BWGIVER") or GetLocale())
				for _, m in ipairs(g.missing or {}) do own = own or m == "event " .. id end
				if left > 0.3 and not own then near(events[id], left, id) end
			end
			-- (Razuvious asks who has him as a target when his module is turned on, fight or not)
			for _, sync in ipairs(syncs) do wow.ok(string.find(sync, "^RazuviousTarget"), "sent: " .. sync) end
			wow.advance(1)
			wow.eq(table.concat(errors, "\n"), "")
			over(module)
		end)
	end
end
wow.test("every boss module was tried", function() wow.ok(tried >= 140, tostring(tried)) end)
geterrorhandler = handler
wow.done()
