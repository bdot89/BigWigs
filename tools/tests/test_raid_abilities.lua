-- From the addon folder: wowtest . Raids/* tools/tests/test_raid_abilities.lua
-- The settings of each ability (Abilities.lua, issue #209) in the modules that do more than name
-- it: a countdown of their own, a bar started by its event, a function shared by several abilities.
-- (test_mc_abilities.lua: Molten Core. test_ability_links.lua reads the source of all of them.)

UnitClass = function() return "Mage", "MAGE" end
local you = UnitName("player")
wow.advance(20)
BigWigs:ToggleActive(true)
local BB = AceLibrary("Babble-Boss-2.2")

local log = {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Message", function(t, _, _, _, others) table.insert(log, (others and "others " or "message ") .. t) end)
watcher:RegisterEvent("BigWigs_Sound", function(sound) table.insert(log, "sound " .. tostring(sound)) end)
for _, event in ipairs({ "StartBar", "StartCounterBar", "StartHPBar" }) do
	watcher:RegisterEvent("BigWigs_" .. event, function(_, t) table.insert(log, "bar " .. t) end)
end
watcher:RegisterEvent("BigWigs_ShowWarningSign", function() table.insert(log, "sign") end)
local function said()
	local s = table.concat(log, "; ")
	log = {}
	return s
end
local function has(s, what) return string.find(s, what, 1, true) and true or false end
local function boss(name)
	local m = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
	BigWigs:EnableModule(m:ToString())
	m.db.profile.abilitySettings = nil
	m:CancelAllScheduledEvents()
	log = {}
	return m
end
local function set(m, key, field, value) BigWigs:SetAbilitySetting(m, key, field, value) end

------------------------------
--      Blackwing Lair      --
------------------------------

wow.test("Chromaggus' breaths: counted unless it is turned off, once, and not after the breath came", function()
	local m = boss("Chromaggus")
	m:FirstBreathBar(6)
	wow.advance(2)
	m:FirstBreathBar(6) -- the time put right: the first countdown is gone
	wow.advance(6.5)
	local s = said()
	wow.ok(string.find(s, "sound Three.*sound Two.*sound One"), s)
	wow.ok(not string.find(s, "sound Three.*sound Three"), s)
	set(m, "breath", "countdown", false)
	m:FirstBreathBar(6)
	wow.advance(6.5)
	s = said()
	wow.ok(has(s, "bar ") and has(s, "message ") and not has(s, "sound Three") and not has(s, "sound One"), s)
end)

wow.test("Razorgore's eggs: the counter bar", function()
	local m = boss("Razorgore the Untamed")
	m:OnEngage()
	wow.ok(has(said(), "bar Eggs"))
	set(m, "eggs", "bar", false)
	m:OnEngage()
	local s = said()
	wow.ok(not has(s, "bar Eggs") and has(s, "bar "), s)
end)

wow.test("Nefarian's landing: each bar follows its own ability", function()
	local m = boss("Nefarian")
	local function land() m:LandingTimers({ 10, 20 }, { 25, 30 }, { 15, 15 }, { 30, 35 }) return said() end
	local bars = { shadowflame = "Shadow Flame CD", fear = "Fear CD", curse = "Veil of Shadow CD", classcall = "First Class Call" }
	local s = land()
	for _, bar in pairs(bars) do wow.ok(has(s, "bar " .. bar), bar .. ": " .. s) end
	for key in pairs(bars) do
		m.db.profile.abilitySettings = nil
		set(m, key, "bar", false)
		s = land()
		for other, bar in pairs(bars) do wow.eq(has(s, "bar " .. bar), other ~= key, key .. " off: " .. s) end
	end
end)

------------------------------
--       The other raids      --
------------------------------
-- (a raid not loaded is passed over: the line of its test says so)

local function ability(raid, name, text, fn)
	local known = BB:HasTranslation(name) and BB[name] or name
	if not BigWigs:HasModule(known) then return wow.test(name .. ": " .. raid .. " is not loaded", function() end) end
	wow.test(name .. ": " .. text, function() fn(boss(name)) end)
end

ability("ZG", "High Priest Thekal", "the health bars", function(m)
	m:OnEngage()
	local s = said()
	for _, name in ipairs({ "Zealot Zath", "Zealot Lor'Khan", "High Priest Thekal" }) do wow.ok(has(s, "bar " .. name), s) end
	set(m, "hpbars", "bar", false)
	m:OnEngage()
	s = said()
	wow.ok(not has(s, "bar Zealot") and not has(s, "bar High Priest Thekal"), s)
end)

ability("Other", "Concavius", "the health of the adds", function(m)
	m:GozzoAlive()
	wow.ok(has(said(), "bar Gozzo"))
	set(m, "addhp", "bar", false)
	m:GozzoAlive()
	m:LiangAlive()
	wow.eq(said(), "")
end)

ability("AQ40", "C'Thun", "the counter of the small tentacles", function(m)
	m:SmallEyeTentacles()
	wow.ok(has(said(), "bar "))
	set(m, "smalltentacle", "bar", false)
	m:SmallEyeTentacles()
	local s = said()
	wow.ok(not has(s, "bar Small"), s)
end)

ability("Naxxramas", "Loatheb", "the big icon of the spore debuff", function(m)
	GetPlayerBuff = function(i) return i == 0 and 0 or -1 end
	GetPlayerBuffTimeLeft = function() return 1 end
	local text = getglobal(LoathebDebuff:GetName() .. "TextLeft1")
	text.GetText = function() return "Fungal Bloom" end
	m:CheckDebuff()
	wow.ok(has(said(), "sign"))
	set(m, "debuff", "sign", false)
	m:CheckDebuff()
	wow.eq(said(), "")
end)

ability("AQ20", "Moam", "his bars go, and the messages of the other phase with them", function(m)
	m:Unparalyze()
	m:Paralyze()
	wow.advance(100)
	local s = said()
	wow.ok(has(s, "bar ") and has(s, "message "), s)
	m:Unparalyze()
	wow.ok(has(said(), "bar "))
end)

wow.test("every ability offered has its option, and each of its settings can be turned off", function()
	local n = 0
	for _, m in BigWigs:IterateModules() do
		if m.abilities then
			for key, fields in pairs(m.abilities) do
				wow.ok(m.db.profile[key] ~= nil, m:ToString() .. " " .. key)
				for field in string.gfind(fields, "%S+") do
					if field ~= "me" and field ~= "countdown" then
						set(m, key, field, false)
						wow.ok(not m:Ability(key):Wants(field), m:ToString() .. " " .. key .. " " .. field)
					end
				end
				n = n + 1
			end
			m.db.profile.abilitySettings = nil
		end
	end
	wow.ok(n > 10, n)
end)
