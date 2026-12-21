-- From the addon folder:
--   wowtest --pre tools/tests/pre_test_mode.lua . tools/tests/test_test_mode_reload.lua
-- Test mode after a /reload in the raid zone, outside a raid group: BigWigs is on without a hand,
-- the pack is loaded, the zone is watched, and the player is told.

local target = nil
local unitName, unitExists = UnitName, UnitExists
UnitName = function(u) if u == "target" then return target end return unitName(u) end
UnitExists = function(u) if u == "target" then return target and 1 or nil end return unitExists(u) end
UnitIsDead = function() return nil end
UnitIsCorpse = function() return nil end
UnitPlayerControlled = function() return nil end
UnitAffectingCombat = function() return nil end

wow.advance(10)

wow.test("after a /reload, test mode is still on, BigWigs too, and the player is told", function()
	wow.ok(BigWigs.db.char.testmode, "saved")
	wow.ok(BigWigs:IsActive(), "the core is on")
	wow.ok(BigWigs:IsModuleActive("Target Monitor"))
	local told = 0
	for _, text in ipairs(printed) do
		if string.find(text, "Test mode is on", 1, true) then told = told + 1 end
	end
	wow.eq(told, 1, "one reminder")
end)

wow.test("the pack is loaded and its boss's module is enabled by a target", function()
	zoneKnown = true
	wow.fire("PLAYER_ENTERING_WORLD")
	wow.advance(1)
	wow.ok(IsAddOnLoaded("BigWigs_MC"), "the pack is loaded")
	target = "Incindis"
	wow.fire("PLAYER_TARGET_CHANGED")
	wow.advance(1)
	wow.ok(BigWigs:IsModuleActive("Incindis"))
	wow.ok(not BigWigs:GetModule("Incindis").engaged, "nobody is in combat")
end)

wow.test("the zone's name comes after the plugins are on: the core coming on reads it again", function()
	zoneKnown = false
	wow.fire("ZONE_CHANGED_NEW_AREA")
	wow.ok(not BigWigsTargetMonitor.monitoring, "no zone")
	zoneKnown = true
	BigWigs:TriggerEvent("BigWigs_CoreEnabled")
	wow.ok(BigWigsTargetMonitor.monitoring, "watching")
end)
