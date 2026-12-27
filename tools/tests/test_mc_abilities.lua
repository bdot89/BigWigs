-- From the addon folder: wowtest . Raids/MC tools/tests/test_mc_abilities.lua
-- The settings of each ability (Abilities.lua, issue #209) in the modules of Molten Core.

UnitClass = function() return "Mage", "MAGE" end
-- (what this class learns: Roles.lua reads the spellbook)
table.insert(wow.spellTabs, { name = "Class", spells = { { name = "Counterspell" }, { name = "Remove Lesser Curse" } } })
local you = UnitName("player")
wow.advance(20)
BigWigs:ToggleActive(true)
local BB = AceLibrary("Babble-Boss-2.2")

local log, syncs = {}, {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Message", function(t, _, _, sound, others) table.insert(log, (others and "others " or "message ") .. t) end)
watcher:RegisterEvent("BigWigs_Sound", function(sound) table.insert(log, "sound " .. tostring(sound)) end)
watcher:RegisterEvent("BigWigs_StartBar", function(_, t) table.insert(log, "bar " .. t) end)
watcher:RegisterEvent("BigWigs_StartCounterBar", function(_, t) table.insert(log, "bar " .. t) end)
watcher:RegisterEvent("BigWigs_ShowWarningSign", function() table.insert(log, "sign") end)
watcher:RegisterEvent("BigWigs_SendSync", function(sync) table.insert(syncs, sync) end)
local function said()
	local s = table.concat(log, "; ")
	log = {}
	return s
end
local function boss(name)
	local m = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
	BigWigs:EnableModule(m:ToString())
	m.db.profile.abilitySettings = nil
	m:CancelAllScheduledEvents()
	log, syncs = {}, {}
	return m
end
local function set(m, key, field, value) BigWigs:SetAbilitySetting(m, key, field, value) end

wow.test("Living Bomb, only when it is on me: someone else's keeps its bar alone", function()
	local m = boss("Baron Geddon")
	m:Bomb("Someone")
	wow.eq(said(), "bar Next Living Bomb; bar Someone Bomb!; message Someone is the Bomb!")
	set(m, "bomb", "me", true)
	m:Bomb("Someone")
	wow.eq(said(), "bar Next Living Bomb; bar Someone Bomb!; others Someone is the Bomb!")
	m:Bomb(you)
	local mine = said()
	-- (in large letters: Plugins/OnYou.lua)
	wow.ok(string.find(mine, "; others " .. you .. " is the Bomb!", 1, true) and BigWigsOnYou.shown[1] and string.find(mine, "sign", 1, true) and string.find(mine, "sound RunAway", 1, true), mine)
end)

wow.test("everything of an ability off: its syncs are still sent", function()
	local m = boss("Lucifron")
	for _, field in ipairs({ "bar", "message", "sound", "sign" }) do set(m, "curse", field, false) end
	m:Event("Someone is afflicted by Lucifron's Curse.")
	wow.ok(table.getn(syncs) > 0 and string.find(syncs[1], "^LucifronCurse"), tostring(syncs[1]))
	said()
	m:Curse()
	local s = said()
	wow.ok(string.find(s, "^others [^;]*$"), s)
end)

wow.test("Shazzrah's countdown: there unless it is turned off, and gone with the Counterspell", function()
	local m = boss("Shazzrah")
	m:StopCastingWarning(5)
	wow.advance(5.5)
	local s = said()
	wow.ok(string.find(s, "sound Three.*sound Two.*sound One"), s)
	m:StopCastingWarning(5)
	wow.advance(1)
	m:CancelStopCastingWarning()
	wow.advance(5)
	wow.eq(said(), "")
	set(m, "counterspell", "countdown", false)
	m:StopCastingWarning(5)
	wow.advance(5.5)
	s = said()
	wow.ok(string.find(s, "sign") and not string.find(s, "Three") and not string.find(s, "One"), s)
end)

wow.test("Majordomo's next reflection: shown while one of the two abilities wants it", function()
	local m = boss("Majordomo Executus")
	set(m, "magicreflect", "bar", false)
	m:MagicReflect()
	wow.ok(not string.find(said(), "bar "), "its own bar")
	m:MagicReflectFade()
	wow.eq(said(), "bar Reflection CD")
	m.db.profile.physicalreflect = false
	m:MagicReflectFade()
	wow.eq(said(), "", "the other one is off")
	m.db.profile.physicalreflect = true
	set(m, "physicalreflect", "bar", false)
	m:MagicReflectFade()
	wow.eq(said(), "", "neither wants it")
end)

wow.test("the countdown asked for: beside its bar, and stopped with it", function()
	local m = boss("Baron Geddon")
	set(m, "inferno", "countdown", true)
	m:InfernoFade()
	wow.ok(m.countdowns and m.countdowns["Inferno CD"])
	m:Inferno()
	wow.ok(not m.countdowns["Inferno CD"])
end)

wow.test("Ragnaros' melted weapon: a counter bar of the module's own", function()
	local m = boss("Ragnaros")
	m:MeltBar("Someone")
	wow.ok(string.find(said(), "bar .*Someone"))
	set(m, "melt", "bar", false)
	m:MeltBar("Someone")
	wow.eq(said(), "")
end)
