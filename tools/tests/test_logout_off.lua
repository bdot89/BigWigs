-- From the addon folder:
--   wowtest . tools/tests/test_logout_off.lua
-- The logout (or a /reload) with BigWigs off, as it is outside a raid group: Reload.lua hears
-- PLAYER_LOGOUT after AceDB, which has just taken "Default" out of the saved profiles.

wow.inRaid = false

wow.test("a profile turned off for another character does not lose the fight of this one", function()
	local raw = BigWigs.db.raw
	local was = { raw.currentProfile, raw.disabled, BigWigs.IsRaidFighting, BigWigs.IterateModules, BigWigs.IsModuleActive }
	local asked
	BigWigs.IsRaidFighting = function() return true end
	BigWigs.IterateModules = function() asked = true return pairs({}) end
	raw.currentProfile, raw.disabled = nil, { ["char/Other"] = true }
	local ok, err = pcall(BigWigsReload.Save, BigWigsReload)
	raw.currentProfile, raw.disabled = was[1], was[2]
	BigWigs.IsRaidFighting, BigWigs.IterateModules, BigWigs.IsModuleActive = was[3], was[4], was[5]
	wow.ok(ok, err)
	wow.ok(asked, "the fights are looked for")
end)

-- (last: AceDB is done with the settings after it)
wow.test("BigWigs off: no error, no fight saved, the settings are", function()
	BigWigs:ToggleActive(false)
	wow.ok(not BigWigs:IsActive())
	BigWigsBars.db.profile.width = 321
	BigWigs.db.char.testmode = true
	BigWigsReloadDB = "stale"
	wow.fire("PLAYER_LOGOUT")
	wow.eq(BigWigsReloadDB, nil)
	wow.eq(BigWigsDB.namespaces[BigWigsBars:ToString()].profiles.Default.width, 321)
	wow.ok(BigWigsDB.disabled.Default, "off at the next start too, until the raid group")
end)
