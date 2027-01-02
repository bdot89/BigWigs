-- From the addon folder:
--   wowtest --pre tools/tests/pre_reload.lua . Raids/AQ20 Raids/AQ40 Raids/BWL Raids/BlackMorass Raids/DireMaul Raids/EmeraldSanctum Raids/Karazhan Raids/KarazhanUpper Raids/MC Raids/Naxxramas Raids/Onyxia Raids/TMH Raids/UBRS Raids/ZG tools/tests/test_reload.lua
-- wowtest-timeout: 120
-- The bars of a fight after a /reload (Reload.lua, issue #206), over a real one: pre_reload.lua has the
-- session before it run in another process (reload_first.lua), down to the file of saved variables.

-- all that goes to the raid, is told or played
local sent, told, sounds = {}, {}, {}
local sendAddon = SendAddonMessage
SendAddonMessage = function(prefix, msg, a, b)
	if prefix == "BigWigs" then table.insert(sent, msg) end
	return sendAddon(prefix, msg, a, b)
end
local listener = AceLibrary("AceAddon-2.0"):new("AceEvent-2.0")
listener:RegisterEvent("BigWigs_Message", function(text) table.insert(told, text) end)
listener:RegisterEvent("BigWigs_Sound", function(sound) table.insert(sounds, tostring(sound)) end)
local function quiet() sent, told, sounds = {}, {}, {} end
local function has(list, text)
	for _, t in ipairs(list) do if string.find(t, text, 1, true) then return true end end
	return false
end
local function near(a, b, what) wow.ok(a and b and math.abs(a - b) < 0.15, (what or "") .. ": " .. tostring(a) .. " / " .. tostring(b)) end
local function copy(t)
	if type(t) ~= "table" then return t end
	local out = {}
	for k, v in pairs(t) do out[k] = copy(v) end
	return out
end

-- a saved fight, as if the interface came back `away` seconds after it
local function back(as, away, change)
	local record = copy(RELOADS[as])
	if change then change(record) end
	raidZone = SEEN[as].zone
	wow.setTime(SEEN[as].clock + (away or 4))
	BigWigsReload.loadedAt = GetTime()
	BigWigsReload.last = nil
	local module = BigWigs:GetModule(record.fights[1].name)
	fight(module)
	quiet()
	BigWigsReload:Take(record)
	return module
end
local function over(module)
	if BigWigs:IsModuleActive(module) then module:Disable() end
	wow.units.target = nil
end

-- the bars and the scheduled events of now are those of before, `gone` seconds later
local function same(module, as, gone)
	local bars, seen = barsUp(module), SEEN[as]
	for text, b in pairs(seen.bars) do
		local left = b.paused and b.left or b.left - gone
		if b.kind == "BigWigs_StartMonitorBar" or b.paused then
			wow.ok(bars[text], "bar " .. text)
			if bars[text] and b.paused and b.kind ~= "BigWigs_StartMonitorBar" then near(bars[text].left, b.left, text) end
		elseif left > 0.3 then
			wow.ok(bars[text], "bar " .. text)
			if bars[text] then
				near(bars[text].left, left, text)
				near(bars[text].time, b.time, text .. ", whole")
			end
		end
	end
	local events = scheduled(module)
	for id, left in pairs(seen.scheduled) do
		if left - gone > 0.3 and id ~= "testClosure" then near(events[id], left - gone, id) end
	end
	return bars, events
end

-- the first one is the real sequence: the saved variables, the addon loading, the world
wow.test("a simple boss: restored on entering the world, before AceEvent has everything ready", function()
	wow.eq(BigWigsReload.last, "restored")
	wow.eq(BigWigsReloadDB, nil, "used once")
	wow.ok(not AceLibrary("AceEvent-2.0"):IsFullyInitialized(), "before AceEvent")
	local garr = BigWigs:GetModule("Garr")
	wow.ok(garr.engaged and BigWigs:IsModuleActive(garr))
	local _, n = barsUp(garr)
	wow.eq(n, 2)
	same(garr, "real", 5)
	-- (all this is given back in the same event that empties it after a loading screen)
	local _, tracked = BigWigsAreas:Of(garr)
	wow.ok(tracked and tracked.eruption, "the areas it follows are back too")
	local _, icons = BigWigsWorldIcons:Of(garr)
	wow.ok(icons and icons.test, "the world icons it follows")
	DP_AttachIcon, DP_UpdateIcon, DP_RemoveModel, DP_ModelExists, DP_GetModelStats = nil, nil, nil, nil, nil
	-- a debuff on a player: its bar outlives the boss, up to the end of the debuff
	local bar = "Leader: Test Curse"
	local debuff = BigWigsPlayerDebuffs:Of(garr)["bar " .. bar]
	wow.ok(debuff and debuff.player == "Leader" and debuff.aura == "Test Curse", "the debuff of a player")
	BigWigsPlayerDebuffs:OnFightEnd(garr)
	wow.ok(BigWigsPlayerDebuffs:KeepsBar(garr, bar), "its bar would stay after the fight")
	if debuff then debuff.orphan, debuff.since = nil, nil end
end)

-- (run last: see the end)
local function axelusShout()
	local m = back("axelus", 4)
	local bars, events = same(m, "axelus", 4)
	near(bars["Possible Shout"].left, 3, "the shout")
	near(events["AxelusShout"], 3, "its warning")
	-- the last shout is known: the Chains that end 15 s after it tell the next one
	wow.advance(1)
	m:ShoutAfterChains()
	bars = barsUp(m)
	wow.ok(bars["Shout after Chains"] and not bars["Possible Shout"], "exact bar")
	near(scheduled(m)["AxelusShout"], 2, "its warning, later")
	over(m)
	-- its circle, kept until the shout
	m = back("axelus circle", 4)
	wow.ok((BigWigsAreas:Of(m) or {}).shout, "the circle is back")
	near(scheduled(m)["AxelusShoutOver"], 24 - 13 - 4, "its end")
	m:WaitForShout()
	wow.ok(not BigWigsAreas:Of(m).shout, "gone with the shout")
	over(m)
end

wow.test("the counters go on: the third add dead is the third", function()
	wow.advance(0.7) -- (what is heard right after the loading is not told to the raid: see below)
	quiet()
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, "Firesworn"))
	wow.ok(has(sent, "GarrAddDead") or sent[1], "told to the raid")
	wow.ok(string.find(sent[1] or "", " 3$"), tostring(sent[1]))
end)

wow.test("BigWigs starts as usual afterwards, and the bars stay", function()
	local garr = BigWigs:GetModule("Garr")
	quiet()
	wow.advance(4)
	wow.ok(garr.engaged)
	same(garr, "real", GetTime() - SEEN.real.clock)
	wow.ok(not has(sent, "BossEngaged"), "no engage sent")
end)

wow.test("the engage sync of another raider, or their pull, does not start the bars again", function()
	local garr = BigWigs:GetModule("Garr")
	local before = GetTime() - SEEN.real.clock
	BigWigs:TriggerEvent("BigWigs_RecvSync", "BossEngaged", "Garr", "Leader")
	wow.fire("PLAYER_REGEN_DISABLED")
	wow.advance(1)
	same(garr, "real", before + 1)
	wow.ok(not has(sent, "BossEngaged"))
end)

wow.test("the countdown of the bar is still counted", function()
	local garr = BigWigs:GetModule("Garr")
	quiet()
	BigWigs:SetAbilitySetting(garr, "pulse", "countdown", true) -- (a setting of the first session)
	local text = next(SEEN.real.bars)
	local bar = barsUp(garr)[text]
	near(garr.countdowns[text].ends - GetTime(), bar.left, "the same end as its bar")
	wow.advance(bar.left + 0.2)
	wow.ok(has(sounds, "Three") and has(sounds, "Two") and has(sounds, "One"), table.concat(sounds, " "))
end)

wow.test("the boss dies: the module ends as usual, with the length of the whole fight", function()
	local garr = BigWigs:GetModule("Garr")
	quiet()
	local saved
	local ended = BigWigsBossRecords.EndBossfight
	BigWigsBossRecords.EndBossfight = function(self, m) saved = self:GetFight(m) return ended(self, m) end
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, "Garr"))
	wow.advance(0.5)
	BigWigsBossRecords.EndBossfight = ended
	wow.ok(not garr.engaged)
	wow.ok(saved and saved.startTime < SEEN.real.clock, "started before the /reload")
	local _, n = barsUp(garr)
	wow.eq(n, 0)
end)

wow.test("Onyxia in the air: the phase, the whelps' bar and the wave after it", function()
	wow.advance(10)
	local ony = back("onyxia")
	wow.eq(BigWigsReload.last, "restored")
	same(ony, "onyxia", 4)
	wow.ok(not barsUp(ony)["Next Flame Breath"], "nothing of phase 1")
	wow.eq(table.getn(sent), 0, table.concat(sent, ", "))
	-- phase 2 again (her yell from another raider): she is in it already
	ony:Phase2()
	same(ony, "onyxia", 4)
	wow.advance(0.8)
	wow.eq(table.getn(told), 1, "only the line about the /reload: " .. table.concat(told, ", "))
	ony:Phase2()
	same(ony, "onyxia", 4.8)
	-- the next wave comes by itself, and the one after it
	local events = scheduled(ony)
	local wave = events.OnyxiaWhelps
	wow.ok(wave)
	wow.advance(wave + 0.1)
	local bars = barsUp(ony)
	local n = 0
	for _, b in pairs(bars) do if b.left > 0 then n = n + 1 end end
	wow.eq(n, 1, "the bar of the next wave")
	wow.ok(scheduled(ony).OnyxiaWhelps)
	over(ony)
end)

wow.test("every kind of bar, and what was scheduled", function()
	local m = BigWigs:GetModule("Gehennas")
	function m:TestPhase(n) self.testPhase = n self:Bar("late phase", 30, "Spell_Fire_Fire") end
	function m:TestOnYou(text) self:Ability("curse", UnitName("player")):Say("runaway"):OnYou(text, nil, "Urgent") end
	m = back("kinds")
	wow.eq(BigWigsReload.last, "restored")
	local bars = same(m, "kinds", 4)
	wow.ok(not bars["over"], "ended while the interface was loading")
	near(bars["counter"].left, 7, "counter")
	near(bars["health"].left, 65, "health")
	-- an interval bar past its first end is fading: it says that it may come
	wow.ok(bars["open"] and bars["open"].left < 0, "open interval")
	local h = AceLibrary("CandyBar-2.2").var.handlers
	wow.eq(h["BigWigsBar renamed"].text, "another text")
	wow.eq(h["BigWigsBar open"].frame.timertext:GetText(), "0.0", "its time does not go below zero (59:59)")
	wow.eq(BigWigsBars:GetBars(m)[1] ~= nil, true)
	-- due during the loading: as far as they would be
	near(bars["from the loading"] and bars["from the loading"].left, 28, "from the loading")
	wow.eq(m.testPhase, 3, "a late method has run")
	near(bars["late phase"] and bars["late phase"].left, 29, "late phase")
	wow.ok(not has(told, "too late"), "an old alert is not told")
	wow.eq(table.getn(sent), 0, "nothing sent: " .. table.concat(sent, ", "))
	-- still to come
	local events = scheduled(m)
	near(events["testAgain"], 2, "a repeated event keeps its step")
	wow.advance(2.5)
	wow.ok(has(told, "on time"))
	wow.advance(2)
	wow.ok(has(sounds, "Alarm"))
	wow.ok(has(sent, "TestSync"))
	wow.advance(6.2)
	wow.ok(barsUp(m)["later"], "later")
	-- the marks to give back, and lists filled again
	wow.eq(m.storedPlayerMarks.Leader and m.storedPlayerMarks.Leader.prev, 1)
	table.insert(m.testField, "c")
	wow.eq(m.testField[3], "c")
	wow.eq(table.getn(m.testField.list), 3)
	over(m)
end)

wow.test("an alert about you and a spoken word, scheduled before the /reload", function()
	local m = BigWigs:GetModule("Gehennas")
	function m:TestPhase() end
	BigWigsSound.db.profile.words = true
	BigWigsOnYou:Hide()
	local shown, flashes = {}, 0
	local text, flash = BigWigsOnYou.ShowText, BigWigsOnYou.Flash
	local file, said = PlaySoundFile, 0
	PlaySoundFile = function(path) if string.find(path, "SayRunAway") then said = said + 1 end end
	BigWigsOnYou.ShowText = function(self, t, color) table.insert(shown, t) return text(self, t, color) end
	BigWigsOnYou.Flash = function(self, color) flashes = flashes + 1 return flash(self, color) end
	back("kinds")
	wow.eq(BigWigsReload.last, "restored")
	wow.eq(table.getn(shown) + flashes, 0, "3 s late: neither large text nor frame")
	wow.eq(said, 0, "nor word")
	-- (saved 6 s after it was scheduled, back 4 s later)
	wow.advance(5.2)
	wow.ok(has(told, "word for you"))
	wow.eq(said, 1, "the word is kept")
	wow.advance(1)
	wow.eq(table.concat(shown, ","), "on you on time")
	wow.eq(flashes, 1)
	said = 0
	wow.advance(2)
	wow.ok(has(told, "word for another"))
	wow.eq(said, 0, "and who it is for")
	-- a line of the loading, and what it schedules
	over(m)
	back("kinds")
	shown, flashes = {}, 0
	m:ScheduleEvent("testLateChain", m.TestOnYou, 3, m, "late chain on you")
	wow.advance(3.5)
	wow.eq(table.getn(shown) + flashes, 0, "what a late line schedules is as late: " .. table.concat(shown, ","))
	BigWigsOnYou.ShowText, BigWigsOnYou.Flash, PlaySoundFile = text, flash, file
	BigWigsSound.db.profile.words = false
	BigWigsOnYou:Hide()
	over(m)
end)

wow.test("a click on a bar >Click Me< still targets the player", function()
	local m = back("kinds")
	local targets = {}
	local byName = TargetByName
	TargetByName = function(name) table.insert(targets, name) end
	local h = AceLibrary("CandyBar-2.2").var.handlers
	for _, text in ipairs({ "Leader >Click Me<", "Leader mc >Click Me<" }) do
		local b = h["BigWigsBar " .. text]
		arg1 = "LeftButton"
		b.onclick("BigWigsBar " .. text, "LeftButton", b.onclick1)
	end
	TargetByName = byName
	wow.eq(table.concat(targets, " "), "Leader Leader")
	over(m)
end)

wow.test("the settings of the ability are read again: a bar turned off stays off, its color is the chosen one", function()
	local m = BigWigs:GetModule("Gehennas")
	BigWigs:SetAbilitySetting(m, "curse", "bar", false)
	back("kinds")
	wow.ok(not barsUp(m)["curse bar"] and not barsUp(m)["curse bar 2"])
	wow.ok(barsUp(m)["plain"], "the others stay")
	over(m)
	BigWigs:SetAbilitySetting(m, "curse", "bar", true)
	BigWigs:SetAbilitySetting(m, "curse", "color", "Blue")
	back("kinds")
	local c = AceLibrary("CandyBar-2.2").var.handlers["BigWigsBar curse bar"].color
	local _, r, g, b = AceLibrary("PaintChips-2.0"):GetRGBPercent("Blue")
	near(c[1], r) near(c[2], g) near(c[3], b)
	over(m)
	BigWigs:ResetAbility(m)
end)

wow.test("nothing is saved out of combat, nor without a boss engaged", function()
	wow.eq(RELOADS.nofight, false)
	wow.eq(RELOADS.nomodule, false)
end)

-- what must not come back
local function refused(why, as, away, change, before)
	local m = back(as, away, change)
	if before then before(m) end
	wow.advance(6)
	wow.eq(BigWigsReload.last, why)
	local _, n = barsUp(m)
	wow.eq(n, 0, "no bar")
	wow.ok(not m.engaged, "not engaged")
	wow.ok(not BigWigsReload:Holds(m))
	wow.eq(table.getn(sent), 0, table.concat(sent, ", "))
	over(m)
end
local function nobodyFights(on)
	local c = not on and true or nil
	wow.units.player.inCombat, wow.raid[1].inCombat, wow.raid[2].inCombat = c, c, c
end

wow.test("refused: too old", function() refused("age", "garr", 25) end)
wow.test("refused: the computer has restarted (its clock is behind)", function()
	refused("age", "garr", 4, function(r) r.clock = r.clock + 1000 end)
end)
wow.test("refused: the computer has restarted (its clock happens to be close)", function()
	refused("clock", "garr", 4, function(r) r.time = r.time - 3600 end)
end)
wow.test("refused: another character", function() refused("character", "garr", 4, function(r) r.character = "Other-Testrealm" end) end)
wow.test("refused: another version of BigWigs, another language", function()
	refused("version", "garr", 4, function(r) r.revision = r.revision - 1 end)
	refused("version", "garr", 4, function(r) r.locale = "frFR" end)
end)
wow.test("refused: another instance", function() refused("zone", "garr", 4, function(r) r.zone = "Naxxramas" end) end)
wow.test("refused: not a saved fight", function() refused("format", "garr", 4, function(r) r.version = 99 end) end)

wow.test("refused: the boss died during the loading", function()
	local m = BigWigs:GetModule("Garr")
	fight(m)
	local real = fight
	fight = function(module) real(module) wow.units.raid2target.dead = true wow.units.raid2target.inCombat = nil end
	refused("dead", "garr")
	fight = real
end)
wow.test("refused: the raid has wiped, or the boss is out of combat", function()
	nobodyFights(true)
	refused("over", "garr")
	nobodyFights(false)
	local real = fight
	fight = function(module) real(module) wow.units.raid2target.inCombat = nil end
	refused("boss", "garr")
	fight = function(module) real(module) wow.units.raid2target = nil end
	refused("boss", "garr")
	fight = real
end)
wow.test("refused: its death told by the raid while the fight is looked for", function()
	local real = fight
	fight = function(module) real(module) wow.units.raid2target = nil end
	refused("dead", "garr", 4, nil, function(m)
		wow.ok(BigWigsReload:Holds(m), "waiting")
		BigWigs:TriggerEvent("BigWigs_RecvSync", "BossDeath", "Garr", "Leader")
	end)
	fight = real
end)

wow.test("the player is dead, without a target: the raid still fights, the bars come back", function()
	wow.units.player.dead, wow.units.player.inCombat, wow.raid[1].dead, wow.raid[1].inCombat = true, nil, true, nil
	local m = back("garr")
	wow.eq(BigWigsReload.last, "restored")
	same(m, "garr", 4)
	over(m)
	wow.units.player.dead, wow.units.player.inCombat, wow.raid[1].dead, wow.raid[1].inCombat = nil, true, nil, true
end)

wow.test("a boss that nobody saw in combat before (under the ground) need not be seen", function()
	local real = fight
	fight = function(module) real(module) wow.units.raid2target = nil end
	local m = back("garr", 4, function(r) r.fights[1].boss = "none" end)
	wow.eq(BigWigsReload.last, "restored")
	over(m)
	fight = real
end)

wow.test("while the fight is looked for, an engage sync starts nothing; seen, it is restored", function()
	local real = fight
	fight = function(module) real(module) wow.units.raid2target = nil end
	local m = back("garr")
	fight = real
	wow.eq(BigWigsReload.last, nil, "waiting")
	BigWigs:TriggerEvent("BigWigs_RecvSync", "BossEngaged", "Garr", "Leader")
	wow.ok(not m.engaged)
	local _, n = barsUp(m)
	wow.eq(n, 0)
	wow.advance(1)
	fight(m)
	wow.advance(0.3)
	wow.eq(BigWigsReload.last, "restored")
	same(m, "garr", 5.3)
	over(m)
end)

-- the lines that came during the loading are given all at once right after it
wow.test("a line of the loading: heard for the counters, but no bar, no alert later, no sync", function()
	local m = back("garr")
	local bar = next(SEEN.garr.bars)
	quiet()
	wow.ok(barsUp(m)[bar], "its bar is back")
	m:Bar(bar, 15, "Spell_Shadow_BlackPlague")
	wow.eq(barsUp(m)[bar], nil, "that cast is done: its bar ends, and does not start from now")
	m:IntervalBar("Interval", 10, 15, "Spell_Shadow_BlackPlague")
	m:DelayedBar(3, "Later", 10, "Spell_Shadow_BlackPlague")
	m:DelayedMessage(3, "late message", "Attention", true)
	m:Message("message of now", "Attention", true)
	local function chain(self) self:Message("late chain", "Attention", true) self:Bar("Chain", 10, "Spell_Shadow_BlackPlague") self.testChain = true end
	m:ScheduleEvent("testChain", chain, 3, m)
	m:ScheduleRepeatingEvent("testPoll", function(self) self:Bar("Poll", 10, "Spell_Shadow_BlackPlague") end, 1, m)
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, "Firesworn"))
	wow.eq(sent[1], nil, "nothing for the raid")
	wow.ok(has(told, "message of now"))
	local _, n = barsUp(m)
	wow.eq(n, 0)
	wow.advance(2)
	wow.ok(barsUp(m).Poll, "what looks again every second is not late")
	m:CancelScheduledEvent("testPoll")
	wow.advance(2)
	wow.ok(m.testChain, "the state follows")
	local bars = barsUp(m)
	wow.ok(not bars.Later and not bars.Chain and not bars.Interval)
	wow.ok(not has(told, "late message") and not has(told, "late chain"))
	wow.ok(has(told, "timers back"))
	-- everything is as usual again
	m.testChain = nil
	m:Bar(bar, 15, "Spell_Shadow_BlackPlague")
	near(barsUp(m)[bar].left, 15, "a cast seen now")
	m:DelayedBar(1, "Later", 10, "Spell_Shadow_BlackPlague")
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, "Firesworn"))
	wow.ok(string.find(sent[1] or "", " 4$"), "the add of the loading was counted: " .. tostring(sent[1]))
	wow.advance(1.2)
	wow.ok(barsUp(m).Later)
	over(m)
end)

wow.test("the death of the boss was among what came during the loading: no bar, no word of it", function()
	-- (not Garr: his death was told to the raid at a later time of this test, and is held back)
	local m = back("onyxia")
	wow.ok(m.engaged)
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, "Onyxia"))
	wow.advance(1)
	wow.ok(not m.engaged)
	local _, n = barsUp(m)
	wow.eq(n, 0)
	wow.ok(not has(told, "timers back"))
	over(m)
end)

wow.test("the raid stops fighting after it: the usual wipe check ends the module", function()
	local m = back("garr")
	nobodyFights(true)
	wow.advance(11)
	wow.ok(not m.engaged)
	local _, n = barsUp(m)
	wow.eq(n, 0)
	nobodyFights(false)
	over(m)
end)

wow.test("Wyrmguards: the bar of the marked one, and the one only remembered shows once it fights", function()
	local m = back("wyrmguards")
	wow.eq(BigWigsReload.last, "restored")
	local bars = same(m, "wyrmguards", 4)
	wow.ok(bars["Nature Vulnerability - Red"])
	-- (without any GUID the mob in combat is taken for it: it had its bar already)
	if not wow.vanilla then wow.ok(not bars["Nature Vulnerability 2 - Blue"], "no bar before, none after") end
	local target, guidOf = wow.units.raid2target, UnitGUID
	wow.units.raid2target = { name = "Death Talon Wyrmguard", npc = true, inCombat = true, health = 80, healthMax = 100, hostile = true }
	UnitGUID = function(unit) return unit == "raid2target" and "0xF1300030AC000002" or guidOf and guidOf(unit) end
	wow.advance(2)
	bars = barsUp(m)
	wow.ok(bars["Nature Vulnerability - Red"] and bars["Nature Vulnerability 2 - Blue"])
	wow.advance(31)
	bars = barsUp(m)
	wow.ok(not bars["Nature Vulnerability - Red"], "nobody targets it any more")
	wow.ok(bars["Nature Vulnerability 2 - Blue"])
	wow.units.raid2target, UnitGUID = target, guidOf
	over(m)
end)

wow.test("an error in a module: nothing half restored", function()
	local m = BigWigs:GetModule("Garr")
	local engage, handler = m.OnEngage, geterrorhandler
	local errors = 0
	m.OnEngage = function() error("broken") end
	geterrorhandler = function() return function() errors = errors + 1 end end
	back("garr")
	m.OnEngage, geterrorhandler = engage, handler
	wow.eq(BigWigsReload.last, "error")
	wow.eq(errors, 1)
	wow.ok(not m.engaged)
	local _, n = barsUp(m)
	wow.eq(n, 0)
	over(m)
end)

local count = 0
for as in pairs(RELOADS) do
	if string.sub(as, 1, 4) == "all " and RELOADS[as] then
		count = count + 1
		local scenario = as
		wow.test(scenario .. ": the bars and events of before, nothing sent", function()
			local m = back(scenario)
			wow.eq(BigWigsReload.last, "restored")
			same(m, scenario, 4)
			-- (syncs of its own a moment later are its business: not the engage)
			wow.ok(not has(sent, "BossEngaged") and not has(sent, "EnableModule"), table.concat(sent, ", "))
			wow.advance(1)
			over(m)
		end)
	end
end
wow.test("Axelus: the next Commanding Shout, its warning, and the one told by the Chains", axelusShout)
wow.test("every boss module was tried", function() wow.ok(count >= 140, tostring(count)) end)
wow.done()
