-- From the addon folder: wowtest . Raids/MC Raids/AQ20 tools/tests/test_delayed_alerts.lua
-- An alert sent later comes with every argument of the same alert sent at once, whatever is nil
-- between them. (With ClassicAPI, table.setn does not hold a length whose last slot is nil: AceEvent
-- handed over the arguments up to a nil one only. wowtest does the same since 2026-12-24.)

local you = UnitName("player")
wow.advance(20)
BigWigs:ToggleActive(true)

local m, L = BigWigs:ModuleDeclaration("Test Dummy", "Molten Core")
m.revision = 1
m.enabletrigger = "Test Dummy"
m.toggleoptions = { "bomb", "bosskill" }
m.abilities = { bomb = "bar message sound sign countdown me" }
L:RegisterTranslations("enUS", function() return {
	cmd = "TestDummy", bomb_cmd = "bomb", bomb_name = "Bomb", bomb_desc = "Bomb",
} end)
if not m.db then BigWigs:RegisterModule("Test Dummy", m) end
BigWigs:EnableModule("Test Dummy")

-- every argument of what the displays get
local log = {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
local function text(v) if v == m then return "MODULE" end return tostring(v) end
for _, event in ipairs({ "Message", "Sound", "StartBar", "StartIntervalBar", "StartMonitorBar", "StartCounterBar", "ShowWarningSign" }) do
	local event = event
	watcher:RegisterEvent("BigWigs_" .. event, function(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
		local all = { a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20 }
		local s = event
		for i = 1, 20 do s = s .. " " .. text(all[i]) end
		table.insert(log, s)
	end)
end
local function said()
	table.sort(log) -- an interval bar is two events, in any order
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
local function set(field, value) BigWigs:SetAbilitySetting(m, "bomb", field, value) end

wow.test("AceEvent: nineteen arguments, nil ones between, by function and by event", function()
	local got
	local function take(...) got = arg end
	local function check(what)
		wow.ok(got, what .. ": called")
		wow.eq(got[1], "a", what); wow.eq(got[2], nil, what); wow.eq(got[3], false, what)
		wow.eq(got[9], "i", what); wow.eq(got[18], nil, what); wow.eq(got[19], "t", what)
	end
	watcher:ScheduleEvent("DelayedArgs", take, 1, "a", nil, false, nil, nil, nil, nil, nil, "i", nil, nil, nil, nil, nil, nil, nil, nil, nil, "t")
	wow.advance(1.2)
	check("function")
	got = nil
	watcher:RegisterEvent("BigWigs_DelayedArgs", take)
	watcher:ScheduleEvent("BigWigs_DelayedArgs", 1, "a", nil, false, nil, nil, nil, nil, nil, "i", nil, nil, nil, nil, nil, nil, nil, nil, nil, "t")
	wow.advance(1.2)
	check("event")
	got = nil
	watcher:ScheduleRepeatingEvent("DelayedArgs", take, 1, "a", nil, false, nil, nil, nil, nil, nil, "i", nil, nil, nil, nil, nil, nil, nil, nil, nil, "t")
	wow.advance(1.2)
	check("repeating, once")
	got = nil
	wow.advance(1)
	check("repeating, twice")
	watcher:CancelScheduledEvent("DelayedArgs")
	-- the table of an event that is over serves again: nothing of it stays
	got = nil
	watcher:ScheduleEvent("DelayedArgs", take, 1, nil, "b")
	wow.advance(1.2)
	wow.eq(got[1], nil); wow.eq(got[2], "b"); wow.eq(got[9], nil); wow.eq(got[19], nil)
end)

-- alert, then its arguments (n of them, nil at the end counted)
local ALERTS = {
	{ "Message", 5, "text", "Urgent" },
	{ "Message", 5, "text", "Urgent", nil, "Beware" },
	{ "Message", 5, "text", "Urgent", nil, false },
	{ "Message", 5, "text", "Urgent", nil, nil, true },
	{ "Bar", 17, "text", 8, "icon" },
	{ "Bar", 17, "text", 8, "icon", nil, "Red", nil, nil, nil, nil, nil, nil, nil, nil, nil, true, "Target", "Spell" },
	{ "Bar", 17, "text", 8, "icon", true, "Red", "Blue", nil, nil, nil, nil, nil, nil, nil, nil, nil, "Target", nil },
	{ "IntervalBar", 15, "text", 8, 12, "icon", nil, "Red", nil, nil, nil, nil, nil, nil, nil, nil, "last" },
	{ "ClickBar", 17, "text", 8, "icon", "Target", "Spell" },
	{ "ClickBar", 17, "text", 8, "icon", "Target", nil, nil, "Red", nil, nil, nil, nil, nil, nil, nil, nil, nil, true },
	{ "WarningSign", 4, "icon", 2 },
	{ "WarningSign", 4, "icon", 2, nil, "words" },
	{ "Sound", 1, "Beware" },
}
local function call(who, prefix, a)
	local v = {}
	for i = 1, 17 do v[i] = a[i + 2] end
	local delay = prefix ~= "" and 1 or nil
	local method = who[prefix .. a[1]]
	if a[1] == "WarningSign" and delay then -- its id comes third
		method(who, delay, v[1], v[2], nil, v[3], v[4])
	elseif delay then
		method(who, delay, v[1], v[2], v[3], v[4], v[5], v[6], v[7], v[8], v[9], v[10], v[11], v[12], v[13], v[14], v[15], v[16], v[17])
	else
		method(who, v[1], v[2], v[3], v[4], v[5], v[6], v[7], v[8], v[9], v[10], v[11], v[12], v[13], v[14], v[15], v[16], v[17])
	end
end
local function sameLater(who, what)
	for i, a in ipairs(ALERTS) do
		wow.advance(1.2) -- (a sound just played is not played again)
		log = {}
		call(who, "", a)
		local now = said()
		call(who, "Delayed", a)
		wow.advance(1.2)
		wow.eq(said(), now, what .. ", alert " .. i .. " (" .. a[1] .. ")")
	end
end

wow.test("later as at once: alerts of the module", function()
	reset()
	sameLater(m, "module")
	m:MonitorBar("text", "icon", "0x1", nil, nil, nil, nil, true, "Red", nil, nil, nil, nil, nil, nil, nil, nil, "White")
	local now = said()
	m:DelayedMonitorBar(1, "text", "icon", "0x1", nil, nil, nil, nil, true, "Red", nil, nil, nil, nil, nil, nil, nil, nil, "White")
	wow.advance(1.2)
	wow.eq(said(), now, "MonitorBar")
	m:CounterBar("text", 5, "icon", "Target", "Spell", true, "%d")
	now = said()
	m:DelayedCounterBar(1, "text", 5, "icon", "Target", "Spell", true, "%d")
	wow.advance(1.2)
	wow.eq(said(), now, "CounterBar")
end)

wow.test("later as at once: alerts of an ability, whatever is chosen for it", function()
	reset()
	sameLater(m:Ability("bomb"), "nothing chosen")
	set("color", "Cyan"); set("sound", "Alarm")
	sameLater(m:Ability("bomb"), "a color and a sound")
	set("message", false); set("sound", false)
	sameLater(m:Ability("bomb"), "no message, no sound")
	set("bar", false); set("sign", false)
	sameLater(m:Ability("bomb"), "nothing")
	reset()
	set("me", true)
	sameLater(m:Ability("bomb", "Someone"), "on someone else")
	sameLater(m:Ability("bomb", you), "on me")
end)

wow.test("what is chosen reaches the alert sent later", function()
	reset()
	local a = m:Ability("bomb")
	local function later()
		log = {}
		a:DelayedMessage(1, "m", "Urgent")
		a:DelayedBar(1, "b", 8, "icon")
		wow.advance(1.2)
		local message, bar
		for _, s in ipairs(log) do
			if string.find(s, "^Message") then message = s elseif string.find(s, "^StartBar") then bar = s end
		end
		return message, bar
	end
	set("color", "Cyan"); set("sound", "Alarm")
	local message, bar = later()
	wow.ok(string.find(message, "^Message m Cyan nil Alarm nil MODULE"), message)
	wow.ok(string.find(bar, "Cyan"), bar)
	set("message", false)
	wow.ok(string.find(later(), "^Message m Cyan nil Alarm true MODULE"), "for the others only")
	set("bar", false)
	message, bar = later()
	wow.eq(bar, nil, "no bar")
end)

wow.test("a cast that waits for the monster's mark (SuperWoW)", function()
	local superwow = SUPERWOW_VERSION
	SUPERWOW_VERSION = "1.5"
	reset()
	set("color", "Cyan"); set("sound", false)
	m:Ability("bomb"):MobCastMessage("m", "Urgent")
	wow.eq(said(), "", "not at once")
	wow.advance(0.2)
	local s = said()
	SUPERWOW_VERSION = superwow
	wow.ok(string.find(s, "^Message m Cyan nil false nil MODULE"), s)
end)

wow.test("a real boss: Moam's reminders are for the raid warnings only", function()
	BigWigs:EnableModule("Moam")
	local moam = BigWigs:GetModule("Moam")
	moam.db.profile.adds, moam.db.profile.paralyze = true, true
	local shown, raid = 0, 0
	watcher:RegisterEvent("BigWigs_Message", function(t, _, _, _, broadcastOnly)
		if broadcastOnly then raid = raid + 1 else shown = shown + 1 end
	end)
	moam:Unparalyze()
	shown, raid = 0, 0
	wow.advance(91)
	wow.eq(shown, 0, "on the screen")
	wow.ok(raid >= 4, "for the raid: " .. raid)
end)
