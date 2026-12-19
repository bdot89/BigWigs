-- From the addon folder:
--   wowtest --pre tools/tests/pre_autoreply_settings.lua . Raids/MC tools/tests/test_autoreply_settings.lua
-- The AutoReply plugin is gone (2.0.29). Saved variables that still hold its settings must
-- cause no error, and the other settings saved with them are still read.

wow.test("the old settings are loaded, without the plugin", function()
	local raw = BigWigs.db.raw
	wow.eq(raw.namespaces.AutoReply.profiles.Default.statusRequest, true)
	wow.eq(raw.disabledModules.Default.AutoReply, true)
	wow.ok(not BigWigs:HasModule("AutoReply"), "no module")
	wow.eq(BigWigsAutoReply, nil)
end)

wow.test("the other saved settings apply", function()
	wow.eq(BigWigsBars.db.profile.scale, 1.3)
	wow.ok(not BigWigs:IsModuleActive("Threat"), "Threat stays off")
	wow.ok(BigWigs:IsModuleActive("Bars"), "Bars is on")
end)

wow.test("a whisper, a kill and a wipe", function()
	wow.fire("CHAT_MSG_WHISPER", "status", "Alice")
	for _, name in ipairs({ "Lucifron", "Magmadar" }) do
		local m = BigWigs:GetModule(name)
		if not BigWigs:IsModuleActive(name) then BigWigs:EnableModule(name) end
		m:Engage()
		wow.ok(m.engaged, name .. " engaged")
		if name == "Lucifron" then m:Victory() else m:Disengage() end
		wow.ok(not m.engaged, name .. " ended")
		BigWigs:DisableModule(name)
	end
	wow.advance(5)
end)

wow.test("BigWigs turned off, on, and to another profile and back", function()
	BigWigs:ToggleActive(false)
	BigWigs:ToggleActive(true)
	BigWigs:SetProfile("char")
	BigWigs:SetProfile("Default")
	wow.ok(BigWigs:IsActive(), "active")
	wow.eq(BigWigsBars.db.profile.scale, 1.3)
	wow.ok(not BigWigs:IsModuleActive("Threat"), "Threat still off")
end)

wow.done()
