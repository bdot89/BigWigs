-- From the addon folder: wowtest . Raids/AQ40 Raids/MC Raids/BWL tools/tests/test_voice_countdown.lua
-- The spoken countdown (issue #211): its voice and where it starts (Plugins/Sound.lua), one heard at a
-- time (Core.lua), stopped with its bar, and those that were written by hand: /pull, the Twin Emperors.

wow.advance(20)
BigWigs:ToggleActive(true)
wow.advance(1)

local P = BigWigsPulltimer
local PL = AceLibrary("AceLocale-2.2"):new("BigWigsPulltimer")
local DIGIT = { One = 1, Two = 2, Three = 3, Four = 4, Five = 5, Six = 6, Seven = 7, Eight = 8, Nine = 9, Ten = 10 }

-- a module of its own, with two abilities
local m, L = BigWigs:ModuleDeclaration("Test Dummy", "Molten Core")
m.revision = 1
m.enabletrigger = "Test Dummy"
m.toggleoptions = { "bomb", "curse", "bosskill" }
m.abilities = { bomb = "bar countdown", curse = "bar countdown" }
m.countdownOn = { bomb = true, curse = true }
L:RegisterTranslations("enUS", function() return {
	cmd = "TestDummy",
	bomb_cmd = "bomb", bomb_name = "Bomb", bomb_desc = "Bomb",
	curse_cmd = "curse", curse_name = "Curse", curse_desc = "Curse",
} end)
if not m.db then BigWigs:RegisterModule("Test Dummy", m) end
BigWigs:EnableModule("Test Dummy")

local heard, files = {}, {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Sound", function(sound)
	if DIGIT[sound] then table.insert(heard, { DIGIT[sound], GetTime() }) end
end)
PlaySoundFile = function(file) table.insert(files, file) end
PlaySound = function(name) table.insert(files, name) end

local function said()
	local list = {}
	for _, h in ipairs(heard) do table.insert(list, h[1]) end
	heard, files = {}, {}
	return table.concat(list, " ")
end
local function reset(start, voice)
	m:CancelAllScheduledEvents()
	m.countdowns = nil
	P:BigWigs_StopPulltimer()
	BigWigsSound:CancelCountdown("sample")
	BigWigsSound.db.profile.countdown = start or 3
	BigWigsSound.db.profile.voice = voice or "Corsica"
	wow.advance(2)
	said()
end
local function count(text, time, early) m:Ability("bomb"):Countdown(text, time, early) end

wow.test("nothing chosen: the voice and the 3 of before", function()
	wow.eq(BigWigsSound.defaultDB.voice, "Corsica")
	wow.eq(BigWigsSound.defaultDB.countdown, 3)
	reset()
	count("a", 12)
	wow.advance(13)
	wow.eq(table.concat(files, " "), "Interface\\AddOns\\BigWigs\\Sounds\\3.ogg Interface\\AddOns\\BigWigs\\Sounds\\2.ogg Interface\\AddOns\\BigWigs\\Sounds\\1.ogg")
	wow.eq(said(), "3 2 1")
end)

wow.test("from 3, 5 or 10, each number on its second", function()
	for start, text in pairs({ [3] = "3 2 1", [5] = "5 4 3 2 1", [10] = "10 9 8 7 6 5 4 3 2 1" }) do
		reset(start)
		local ends = GetTime() + 12
		count("a", 12)
		wow.advance(13)
		for _, h in ipairs(heard) do wow.ok(math.abs(ends - h[2] - h[1]) < 0.15, start .. ": " .. h[1] .. " at " .. ends - h[2]) end
		wow.eq(said(), text)
	end
	reset(7)
	count("a", 12)
	wow.advance(13)
	wow.eq(said(), "3 2 1", "a start that does not exist")
end)

wow.test("a bar shorter than the start: what is left of it", function()
	reset(10)
	count("a", 4.5)
	wow.advance(5)
	wow.eq(said(), "4 3 2 1")
	count("a", 0.5)
	wow.advance(2)
	wow.eq(said(), "")
end)

wow.test("the voices: their own files, which exist", function()
	for _, voice in ipairs({ "David", "Jim" }) do
		reset(10, voice)
		count("a", 11)
		wow.advance(12)
		wow.eq(table.getn(files), 10)
		for i, file in ipairs(files) do
			wow.eq(file, "Interface\\AddOns\\BigWigs\\Sounds\\" .. voice .. "\\" .. 11 - i .. ".ogg")
			local f = wow.io.open("Sounds/" .. voice .. "/" .. 11 - i .. ".ogg", "rb")
			wow.ok(f, file)
			wow.eq(f:read(4), "OggS")
			f:close()
		end
	end
	-- a voice that is not there any more; the other sounds
	reset(3, "Nobody")
	BigWigsSound:BigWigs_Sound("Three")
	wow.eq(files[1], "Interface\\AddOns\\BigWigs\\Sounds\\3.ogg")
	reset(3, "Jim")
	BigWigsSound:BigWigs_Sound("Alarm")
	wow.eq(files[1], "Interface\\AddOns\\BigWigs\\Sounds\\Alarm.mp3")
	BigWigsSound.db.profile.defaultonly = true
	BigWigsSound:BigWigs_Sound("Three")
	wow.eq(files[2], "RaidWarning")
	BigWigsSound.db.profile.defaultonly = false
end)

wow.test("stopped with its bar: removed, delayed bar cancelled, end of the fight", function()
	for _, stop in ipairs({
		function() m:RemoveBar("a") end,
		function() m:CancelDelayedBar("a") end,
		function() m:CancelCountdown("a") end,
		function() m:Disengage() end,
	}) do
		reset(10)
		m:Ability("bomb"):Bar("a", 11, "icon")
		count("a", 11)
		wow.advance(3.5)
		stop()
		wow.advance(10)
		wow.eq(said(), "10 9 8")
	end
end)

wow.test("started again: the first one is gone", function()
	reset(5)
	count("a", 6)
	wow.advance(2.5)
	wow.eq(said(), "5 4")
	count("a", 6)
	wow.advance(7)
	wow.eq(said(), "5 4 3 2 1")
end)

wow.test("two that overlap: the one that ends first, the other if it has its 3, 2, 1 left", function()
	reset(3)
	count("a", 6)
	m:Ability("curse"):Countdown("b", 7.5)
	wow.advance(9)
	wow.eq(said(), "3 2 1", "not the 2, 1 that b had left")
	count("a", 6)
	m:Ability("curse"):Countdown("b", 9)
	wow.advance(10)
	wow.eq(said(), "3 2 1 3 2 1", "one after the other")
	-- the order in which they start does not matter
	m:Ability("curse"):Countdown("b", 7.5)
	count("a", 6)
	wow.advance(9)
	wow.eq(said(), "3 2 1")
	-- the same end
	count("a", 6)
	m:Ability("curse"):Countdown("b", 6)
	wow.advance(7)
	wow.eq(said(), "3 2 1")
	-- a long one, a short one comes in the middle
	reset(5)
	count("a", 12)
	wow.advance(8.3)
	wow.eq(said(), "5 4")
	m:Ability("curse"):Countdown("b", 1.5)
	wow.advance(5)
	wow.eq(said(), "1", "b, then a has only 2, 1 left")
	reset(10)
	count("a", 12)
	wow.advance(4.3)
	wow.eq(said(), "10 9 8")
	m:Ability("curse"):Countdown("b", 3.5)
	wow.advance(9)
	wow.eq(said(), "3 2 1 4 3 2 1")
end)

wow.test("never two numbers within the same word", function()
	for start = 3, 10 do
		reset(start)
		for i = 1, 60 do
			local time = math.random(5, 140) / 10
			m:Ability(math.mod(i, 2) == 0 and "bomb" or "curse"):Countdown("t" .. math.mod(i, 5), time)
			wow.advance(math.random(1, 25) / 10)
		end
		wow.advance(16)
		for i = 2, table.getn(heard) do wow.ok(heard[i][2] - heard[i - 1][2] > 0.7, "too close") end
	end
end)

wow.test("one that is stopped or turned off silences nobody", function()
	reset(3)
	count("a", 6)
	m:Ability("curse"):Countdown("b", 6.5)
	wow.advance(2)
	m:RemoveBar("a")
	wow.advance(6)
	wow.eq(said(), "3 2 1", "b alone")
	-- cut in the middle: b comes back with 3, 2, 1, not with less
	reset(5)
	count("a", 6)
	m:Ability("curse"):Countdown("b", 7.5)
	wow.advance(3.2)
	m:RemoveBar("a")
	wow.advance(6)
	wow.eq(said(), "5 4 3 3 2 1", "(its 4 came within the last word of a)")
	reset(3)
	count("a", 6)
	m:Ability("curse"):Countdown("b", 6.5)
	BigWigs:SetAbilitySetting(m, "bomb", "countdown", false)
	wow.advance(8)
	wow.eq(said(), "3 2 1")
	BigWigs:SetAbilitySetting(m, "bomb", "countdown", true)
	-- every event of the module cancelled by hand
	m:Ability("curse"):Countdown("b", 6)
	m:CancelAllScheduledEvents()
	P:StartCountdown("other", 6.5, {})
	wow.advance(8)
	wow.eq(said(), "3 2 1")
end)

wow.test("a number that comes due during a freeze is not said late", function()
	reset(5)
	count("a", 6)
	m.countdowns.a.ends = m.countdowns.a.ends - 2 -- (as if 2 s had gone by without a frame)
	wow.advance(8)
	wow.eq(said(), "")
end)

-- /pull: wowtest answers the addon messages as the raid would, or not: the handler is called directly
wow.test("/pull: from 5 at least, from 10 when chosen, in the chosen voice", function()
	reset(3)
	P:BigWigs_Pulltimer(12, "Leader")
	wow.advance(13)
	wow.eq(said(), "5 4 3 2 1")
	reset(5)
	P:BigWigs_Pulltimer(5, "Leader")
	wow.advance(6)
	wow.eq(said(), "4 3 2 1", "a pull of 5 begins with its message, as before")
	reset(10, "Jim")
	P:BigWigs_Pulltimer(12, "Leader")
	wow.advance(13)
	local voiced = 0
	for _, file in ipairs(files) do if string.find(file, "Jim", 1, true) then voiced = voiced + 1 end end
	wow.eq(voiced, 10)
	wow.eq(said(), "10 9 8 7 6 5 4 3 2 1")
	P:BigWigs_Pulltimer(12, "Leader")
	wow.advance(4.5)
	P:BigWigs_StopPulltimer()
	wow.advance(9)
	wow.eq(said(), "10 9 8")
	-- again while it runs; over a boss's
	reset(3)
	P:BigWigs_Pulltimer(6, "Leader")
	wow.advance(2.5)
	P:BigWigs_Pulltimer(7, "Leader")
	count("a", 8)
	wow.advance(10)
	wow.eq(said(), "5 4 5 4 3 2 1")
end)

wow.test("the Twin Emperors: 10, then 3, 2, 1, once, before the teleport may come", function()
	reset(3)
	local t = BigWigs:GetModule("The Twin Emperors")
	BigWigs:EnableModule("The Twin Emperors", true)
	said()
	local at = GetTime()
	t:TP()
	wow.advance(29.9)
	wow.ok(math.abs(heard[1][2] - at - 20) < 0.15)
	wow.ok(math.abs(heard[2][2] - at - 27) < 0.15)
	wow.eq(said(), "10 3 2 1")
	wow.advance(12)
	wow.eq(said(), "", "nothing at the latest time")
	reset(5)
	t:TP()
	wow.advance(41)
	wow.eq(said(), "10 5 4 3 2 1")
	reset(10)
	t:TP()
	wow.advance(41)
	wow.eq(said(), "10 9 8 7 6 5 4 3 2 1", "10 once")
	-- the next teleport, the end of the fight
	reset(3)
	t:TP()
	wow.advance(28.5)
	t:TP()
	wow.advance(25)
	wow.eq(said(), "10 3 2 10")
	t:Disengage()
	wow.advance(20)
	wow.eq(said(), "")
	BigWigs:SetAbilitySetting(t, "teleport", "countdown", false)
	t:TP()
	wow.advance(41)
	wow.eq(said(), "")
	BigWigs:ResetAbility(t)
	-- who had turned its sound off, which was this voice
	local function again()
		BigWigs:DisableModule("The Twin Emperors")
		BigWigs:EnableModule("The Twin Emperors", true)
	end
	t.db.profile.teleportVoice = nil
	BigWigs:SetAbilitySetting(t, "teleport", "sound", false)
	again()
	wow.eq(BigWigs:GetAbilitySetting(t, "teleport", "countdown"), false)
	BigWigs:SetAbilitySetting(t, "teleport", "countdown", true)
	again()
	wow.eq(BigWigs:GetAbilitySetting(t, "teleport", "countdown"), true, "once only")
	BigWigs:ResetAbility(t)
	BigWigs:DisableModule("The Twin Emperors")
end)

wow.test("no countdown is written by hand any more", function()
	local function walk(dir)
		for _, entry in ipairs(wow.sys.dir(dir)) do
			local path = dir .. "/" .. entry.name
			if entry.dir then
				walk(path)
			elseif string.find(path, "%.lua$") then
				local f = wow.io.open(path, "rb")
				local s = f:read("*a")
				f:close()
				for name in pairs(DIGIT) do wow.ok(not string.find(s, 'Sound%([^\n]*"' .. name .. '"'), path .. ": " .. name) end
			end
		end
	end
	walk("Raids")
	walk("Plugins")
end)

wow.test("the settings: voice heard when chosen, start, Listen", function()
	reset()
	local group = BigWigsSound.consoleOptions.args.countdown.args
	wow.eq(group.voice.get(), "Corsica")
	wow.eq(group.start.get(), "3")
	group.voice.set("David")
	wow.advance(4)
	wow.eq(table.getn(files), 3)
	wow.eq(files[1], "Interface\\AddOns\\BigWigs\\Sounds\\David\\3.ogg")
	group.start.set("10")
	wow.eq(BigWigsSound:GetCountdownStart(), 10)
	files = {}
	group.listen.func()
	wow.advance(11)
	wow.eq(table.getn(files), 10)
	wow.eq(files[10], "Interface\\AddOns\\BigWigs\\Sounds\\David\\1.ogg")
	-- a fight is heard in the place of the sample
	files = {}
	group.start.set("3")
	count("a", 6)
	wow.advance(2.5)
	group.listen.func()
	wow.advance(5)
	wow.eq(said(), "3 2 1")
	for value in pairs(group.voice.validate) do
		group.voice.set(value)
		wow.eq(group.voice.get(), value)
	end
	BigWigsSound.db.profile.sound = false
	wow.ok(group.listen.disabled())
	BigWigsSound.db.profile.sound = true
	reset()
end)
