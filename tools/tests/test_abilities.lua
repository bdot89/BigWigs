-- From the addon folder: wowtest . Raids/MC tools/tests/test_abilities.lua
-- What the player wants of each ability (Abilities.lua, issue #209): every setting alone, the
-- alerts not linked to an ability, delayed alerts, who it is on, profiles, saved settings.

local you = UnitName("player")
wow.advance(20)
BigWigs:ToggleActive(true)

-- a boss module of its own, so that nothing of a real one is in the way
local m, L = BigWigs:ModuleDeclaration("Test Dummy", "Molten Core")
m.revision = 1
m.enabletrigger = "Test Dummy"
m.toggleoptions = { "bomb", "curse", "wound", "bosskill" }
m.defaultDB = { curse = false }
m.abilities = { bomb = "bar message sound sign countdown me", curse = "bar", wound = "bar message sound" }
L:RegisterTranslations("enUS", function() return {
	cmd = "TestDummy",
	bomb_cmd = "bomb", bomb_name = "Bomb", bomb_desc = "Bomb",
	curse_cmd = "curse", curse_name = "Curse", curse_desc = "Curse",
	wound_cmd = "wound", wound_name = "Wound", wound_desc = "Wound",
} end)
if not m.db then BigWigs:RegisterModule("Test Dummy", m) end
BigWigs:EnableModule("Test Dummy")

-- what comes out: the events the displays and the raid warnings listen to
local log = {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
local function text(v) return v == nil and "-" or tostring(v) end
watcher:RegisterEvent("BigWigs_Message", function(t, color, noRaid, sound, broadcastOnly)
	table.insert(log, "message " .. t .. " " .. text(color) .. " " .. text(sound) .. (broadcastOnly and " others" or ""))
end)
watcher:RegisterEvent("BigWigs_Sound", function(sound) table.insert(log, "sound " .. text(sound)) end)
watcher:RegisterEvent("BigWigs_StartBar", function(_, t, time, _, other, c1) table.insert(log, "bar " .. t .. " " .. time .. " " .. text(other) .. " " .. text(c1)) end)
watcher:RegisterEvent("BigWigs_ShowWarningSign", function(icon, time, force, t) table.insert(log, "sign " .. time .. " " .. text(force) .. " " .. text(t)) end)

local function said()
	local s = table.concat(log, "; ")
	log = {}
	return s
end
local function reset()
	m.db.profile.abilitySettings = nil
	m:CancelAllScheduledEvents()
	wow.advance(1)
	log = {}
end
local function set(field, value, key) BigWigs:SetAbilitySetting(m, key or "bomb", field, value) end
-- one of each, of the ability of `a` (the module itself: not linked)
local function all(a)
	a:Bar("b", 8, "icon", true, "White")
	a:Message("m", "Urgent", false, nil, false)
	a:Sound("Info")
	a:WarningSign("icon", 2, true, "w")
end
local DEFAULT = "bar b 8 true White; message m Urgent -; sound Info; sign 2 true w"

wow.test("nothing chosen: the same as an alert that is not linked", function()
	reset()
	all(m)
	wow.eq(said(), DEFAULT)
	all(m:Ability("bomb"))
	wow.eq(said(), DEFAULT)
	all(m:Ability("bomb", you))
	wow.eq(said(), DEFAULT)
	all(m:Ability("bomb", "Someone"))
	wow.eq(said(), DEFAULT)
	all(m:Ability("no such option"))
	wow.eq(said(), DEFAULT)
	wow.eq(m.db.profile.abilitySettings, nil, "and nothing is written")
end)

wow.test("each setting alone", function()
	local cases = {
		{ "bar", false, "message m Urgent -; sound Info; sign 2 true w" },
		{ "sound", false, "bar b 8 true White; message m Urgent false; sign 2 true w" },
		{ "sign", false, "bar b 8 true White; message m Urgent -; sound Info" },
		{ "color", "red", "bar b 8 true red; message m red -; sound Info; sign 2 true w" },
		{ "sound", "Alarm", "bar b 8 true White; message m Urgent Alarm; sign 2 true w" }, -- (heard once)
		-- the raid warning sent to the others stays, and so does the sound
		{ "message", false, "bar b 8 true White; sound -; message m Urgent - others; sound Info; sign 2 true w" },
	}
	for _, c in ipairs(cases) do
		reset()
		set(c[1], c[2])
		all(m:Ability("bomb"))
		wow.eq(said(), c[3], c[1])
		all(m)
		wow.eq(said(), DEFAULT, "an alert not linked")
		all(m:Ability("wound"))
		wow.eq(said(), DEFAULT, "another ability")
	end
end)

wow.test("no message and no sound: the others are still told, silently here", function()
	reset()
	set("message", false)
	set("sound", false)
	m:Ability("bomb"):Message("m", "Urgent", false, "Beware", false)
	wow.eq(said(), "message m Urgent false others")
end)

wow.test("only when it is on me: someone else's is held back, an unknown one is not", function()
	reset()
	set("me", true)
	all(m:Ability("bomb", you))
	wow.eq(said(), DEFAULT)
	all(m:Ability("bomb"))
	wow.eq(said(), DEFAULT, "nobody knows on whom")
	all(m:Ability("bomb", "Someone"))
	wow.eq(said(), "bar b 8 true White; message m Urgent false others", "its bar, and what is for the raid")
	set("bar", false)
	all(m:Ability("bomb", "Someone"))
	wow.eq(said(), "message m Urgent false others", "no bar when the bars are not wanted")
end)

wow.test("delayed alerts: the choice of the moment they come", function()
	reset()
	local a = m:Ability("bomb")
	local function plan()
		a:DelayedBar(1, "b", 8, "icon", true, "White")
		a:DelayedMessage(1, "m", "Urgent", false, false, false)
		a:DelayedSound(1, "Info")
		a:DelayedWarningSign(1, "icon", 2)
	end
	plan()
	wow.advance(1.5)
	local s = said()
	for _, part in ipairs({ "bar b 8 true White", "message m Urgent false", "sound Info", "sign 2 - -" }) do
		wow.ok(string.find(s, part, 1, true), part .. " in " .. s)
	end
	plan()
	set("bar", false)
	set("sound", false)
	set("sign", false)
	wow.advance(1.5)
	wow.eq(said(), "message m Urgent false")
	-- cancelled the usual way
	reset()
	plan()
	m:CancelDelayedBar("b")
	m:CancelDelayedMessage("m")
	m:CancelDelayedSound("Info")
	m:CancelDelayedWarningSign("icon")
	wow.advance(1.5)
	wow.eq(said(), "")
end)

wow.test("the countdown: off unless asked for, stops with its bar", function()
	reset()
	local a = m:Ability("bomb")
	a:Countdown("b", 5)
	wow.advance(6)
	wow.eq(said(), "")
	set("countdown", true)
	a:Countdown("b", 5)
	wow.advance(6)
	wow.eq(said(), "sound Three; sound Two; sound One")
	a:Countdown("b", 2.5)
	wow.advance(3)
	wow.eq(said(), "sound Two; sound One", "a short bar")
	a:Countdown("b", 5)
	wow.advance(2.4)
	m:RemoveBar("b")
	wow.advance(3)
	wow.eq(said(), "sound Three")
	a:Countdown("b", 5)
	set("countdown", false)
	wow.advance(6)
	wow.eq(said(), "", "turned off meanwhile")
	-- hiding the bar does not stop it
	reset()
	set("countdown", true)
	set("bar", false)
	a:Bar("b", 5, "icon")
	a:Countdown("b", 5)
	wow.advance(6)
	wow.eq(said(), "sound Three; sound Two; sound One")
	-- one that is there from the start
	reset()
	m.countdownOn = { bomb = true }
	a:Countdown("b", 5)
	wow.advance(6)
	wow.eq(said(), "sound Three; sound Two; sound One")
	set("countdown", false)
	a:Countdown("b", 5)
	wow.advance(6)
	wow.eq(said(), "")
	m.countdownOn = nil
end)

wow.test("about two options: shown while one that is on wants it", function()
	reset()
	local a = m:Ability("bomb+wound")
	m.db.profile.bomb, m.db.profile.wound = true, true
	set("bar", false, "bomb")
	a:Bar("b", 8, "icon", true, "White")
	wow.eq(said(), "bar b 8 true White")
	set("bar", false, "wound")
	a:Bar("b", 8, "icon", true, "White")
	wow.eq(said(), "")
	set("bar", true, "wound")
	m.db.profile.wound = false
	a:Bar("b", 8, "icon", true, "White")
	wow.eq(said(), "", "the one that wants it is off")
	m.db.profile.wound = true
end)

wow.test("an alert creates nothing: the same objects each time", function()
	wow.ok(m:Ability("bomb") == m:Ability("bomb"))
	wow.ok(m:Ability("bomb", you) == m:Ability("bomb", you))
	wow.ok(m:Ability("bomb", "A") == m:Ability("bomb", "B"))
end)

wow.test("only what differs from the default is written", function()
	reset()
	set("bar", true)
	set("me", false)
	set("countdown", false)
	set("color", nil)
	wow.eq(m.db.profile.abilitySettings, nil)
	set("bar", false)
	set("sound", "Alarm")
	wow.eq(m.db.profile.abilitySettings.bomb.bar, false)
	wow.ok(BigWigs:IsAbilityChanged(m, "bomb") and not BigWigs:IsAbilityChanged(m, "wound"))
	set("bar", true)
	set("sound", true)
	wow.eq(m.db.profile.abilitySettings, nil)
	set("bar", false)
	set("bar", false, "wound")
	BigWigs:ResetAbility(m, "bomb")
	wow.ok(not BigWigs:IsAbilityChanged(m, "bomb") and BigWigs:IsAbilityChanged(m, "wound"))
	BigWigs:ResetAbility(m)
	wow.eq(m.db.profile.abilitySettings, nil)
end)

wow.test("another profile has its own settings, and the options kept theirs", function()
	reset()
	wow.eq(m.db.profile.bomb, true)
	wow.eq(m.db.profile.curse, false, "off by default, still off")
	m.db.profile.wound = false
	set("bar", false)
	local before = BigWigs:GetProfile()
	BigWigs:SetProfile("char")
	if BigWigs:GetProfile() == before then BigWigs:SetProfile("Other") end
	wow.ok(BigWigs:GetProfile() ~= before)
	wow.eq(m.db.profile.wound, true)
	all(m:Ability("bomb"))
	wow.eq(said(), DEFAULT, "nothing chosen in this profile")
	set("sign", false)
	BigWigs:SetProfile(before)
	wow.eq(m.db.profile.wound, false, "the option turned off is still off")
	all(m:Ability("bomb"))
	wow.eq(said(), "message m Urgent -; sound Info; sign 2 true w")
	m.db.profile.wound = true
	reset()
end)

wow.test("an option turned off: the settings never turn it on", function()
	reset()
	local g = BigWigs:GetModule("Gehennas")
	local LG = AceLibrary("AceLocale-2.2"):new("BigWigsGehennas")
	BigWigs:EnableModule("Gehennas")
	BigWigs:SetAbilitySetting(g, "curse", "color", "red")
	g.db.profile.curse = false
	g:OnEngage()
	g:BigWigs_RecvSync("GehennasCurse" .. g.revision)
	wow.eq(string.find(said(), LG["bar_curseCd"], 1, true), nil)
	g.db.profile.curse = true
	BigWigs:ResetAbility(g)
	BigWigs:DisableModule("Gehennas")
end)
