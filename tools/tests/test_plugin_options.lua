-- From the addon folder: wowtest . tools/tests/test_plugin_options.lua
-- The plugin options that did nothing (2.0.70): Pull Timer, Soulwell, the anchor of the warning sign,
-- "Emphasize" turned on during play.

wow.advance(6)
UnitName = function(u) if u == "player" then return "Leader" end end
BigWigs:ToggleActive(true)

wow.test("Pull Timer: off, nothing is shown and the running one stops", function()
	local p = BigWigsPulltimer
	local set = p.consoleOptions.args.enable.set
	set(true)
	p:BigWigs_Pulltimer("10", "Bob")
	local _, _, _, running = p:BarStatus(AceLibrary("AceLocale-2.2"):new("BigWigsPulltimer")["Pull"])
	wow.ok(running, "running")
	set(false)
	_, _, _, running = p:BarStatus(AceLibrary("AceLocale-2.2"):new("BigWigsPulltimer")["Pull"])
	wow.ok(not running, "stopped")
	local called = 0
	local real = p.BigWigs_Pulltimer
	p.BigWigs_Pulltimer = function() called = called + 1 end
	p:BigWigs_RecvSync("PulltimerSync", "10", "Bob")
	wow.eq(called, 0, "off: ignored")
	set(true)
	p:BigWigs_RecvSync("PulltimerSync", "10", "Bob")
	wow.eq(called, 1, "on: shown")
	p.BigWigs_Pulltimer = real
end)

wow.test("Common Auras: Soulwell has its own option", function()
	local c = BigWigsCommonAuras
	local bars = 0
	local real = c.TriggerEvent
	c.TriggerEvent = function(self, event) if event == "BigWigs_StartBar" then bars = bars + 1 end end
	c.db.profile.orange, c.db.profile.soulwell = true, false
	c:BigWigs_RecvSync("BWCAWL", nil, "Bob")
	wow.eq(bars, 0, "off")
	c.db.profile.orange, c.db.profile.soulwell = false, true
	c:BigWigs_RecvSync("BWCAWL", nil, "Bob")
	wow.eq(bars, 1, "on")
	c.db.profile.orange = true
	c.TriggerEvent = real
end)

wow.test("Warning sign: 'Show anchor' shows and hides it", function()
	local show = BigWigsWarningSign.consoleOptions.args.show
	wow.ok(not show.get(), "hidden first")
	show.set(true)
	wow.ok(show.get() and BigWigsWarningSignAnchor:IsShown(), "shown")
	BigWigsWarningSign:BigWigs_ShowWarningSign("Interface\\Icons\\Spell_Fire_Fire", 1)
	wow.advance(2)
	wow.ok(show.get(), "a sign shown and gone changes nothing")
	show.set(false)
	wow.ok(not show.get() and not BigWigsWarningSignAnchor:IsShown(), "hidden")
end)

wow.test("Bars: 'Emphasize' turned on during play works at once", function()
	local b = BigWigsBars
	local args = b.consoleOptions.args.emphasize.args
	b.db.profile.emphasizeMove = true
	args.emphasize.set(false)
	b.frames = nil
	b:SetupFrames(); b:SetupFrames(true)
	wow.ok(not b.frames.emphasizeAnchor, "no second anchor while off")
	args.emphasize.set(true)
	local main = b.frames.anchor
	args.growup.set(true)
	wow.ok(b.frames.emphasizeAnchor and b.frames.anchor == main, "'Grow bars upwards' has its anchor")
	b.frames.emphasizeAnchor = nil
	local m = BigWigs:GetModule("Common Auras")
	b:BigWigs_StartBar(m, "Short", 8, "Interface\\Icons\\Spell_Fire_Fire")
	wow.ok(b.frames.emphasizeAnchor and b.frames.anchor == main, "and a bar too")
	wow.eq(AceLibrary("CandyBar-2.2").var.handlers["BigWigsBar Short"].group, b.frames.emphasizeAnchor.candyBarGroupId, "short bar emphasized")
	b:BigWigs_StopBar(m, "Short")
end)
