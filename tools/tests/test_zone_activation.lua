-- From the addon folder:
--   wowtest . --pre tools/tests/pre_lod_packs.lua tools/tests/test_zone_activation.lua
-- A boss module is enabled by targeting its boss whatever the order of: entering the raid (its
-- pack is loaded then, even while BigWigs is off) and joining the group (BigWigs comes on then).
-- Outside a raid group BigWigs turns itself off, and every event registration of its core and
-- plugins goes with it. The tests run in order, in one session.

local raid = false
local zone = "Stormwind City"
local target = nil

local unitName, unitExists = UnitName, UnitExists
UnitName = function(u)
	if u == "target" then return target end
	return unitName(u)
end
UnitExists = function(u)
	if u == "target" then return target and 1 or nil end
	return unitExists(u)
end
UnitIsDead = function() return nil end
UnitIsCorpse = function() return nil end
UnitPlayerControlled = function() return nil end
UnitAffectingCombat = function() return nil end
GetNumRaidMembers = function() return raid and 1 or 0 end
GetRaidRosterInfo = function(i) if raid and i == 1 then return unitName("player"), 2, 1, 60, "Mage", "MAGE", zone end end
GetRealZoneText = function() return zone end
GetZoneText = function() return zone end

local function join()
	raid = true
	wow.fire("CHAT_MSG_SYSTEM", ERR_RAID_YOU_JOINED)
	wow.advance(10)
end
local function leave()
	raid = false
	wow.fire("CHAT_MSG_SYSTEM", ERR_RAID_YOU_LEFT)
	wow.advance(10)
end
local function enter(name)
	zone = name
	wow.fire("ZONE_CHANGED_NEW_AREA")
	wow.advance(2)
end
local function targets(name)
	target = name
	wow.fire("PLAYER_TARGET_CHANGED")
	wow.advance(1)
	target = nil
	wow.fire("PLAYER_TARGET_CHANGED")
end
local function active(name) return BigWigs:HasModule(name) and BigWigs:IsModuleActive(name) and true or false end

wow.advance(10) -- AceEvent is fully initialized: the core has seen it is not in a raid

wow.test("outside a raid group, BigWigs is off", function()
	wow.ok(not BigWigs:IsActive())
	wow.ok(not BigWigs:IsModuleActive("Target Monitor"))
end)

wow.test("zone entered while off, group joined, boss targeted: the module is enabled", function()
	enter("Molten Core")
	wow.ok(IsAddOnLoaded("BigWigs_MC"), "the pack is loaded")
	wow.ok(BigWigs:HasModule("Incindis"), "Incindis")
	targets("Incindis")
	wow.ok(not active("Incindis"), "nothing while off")
	join()
	wow.ok(BigWigs:IsActive())
	targets("Incindis")
	wow.ok(active("Incindis"), "Incindis enabled by its target")
end)

wow.test("already in the raid, zone entered, boss targeted: the module is enabled", function()
	enter("Blackwing Lair")
	wow.ok(IsAddOnLoaded("BigWigs_BWL"), "the pack is loaded")
	targets("Firemaw")
	wow.ok(active("Firemaw"), "Firemaw enabled by its target")
end)

wow.test("turned off and on again: the loaded packs and those loaded meanwhile", function()
	leave()
	wow.ok(not BigWigs:IsActive())
	wow.ok(not active("Incindis") and not active("Firemaw"), "modules off")
	enter("Zul'Gurub")
	wow.ok(IsAddOnLoaded("BigWigs_ZG"), "the pack is loaded")
	targets("High Priestess Jeklik")
	wow.ok(not active("High Priestess Jeklik"), "nothing while off")
	join()
	targets("High Priestess Jeklik")
	wow.ok(active("High Priestess Jeklik"), "Jeklik, loaded while off")
	enter("Molten Core")
	targets("Incindis")
	wow.ok(active("Incindis"), "Incindis, loaded before")
	leave()
	join()
	enter("Blackwing Lair")
	targets("Ebonroc")
	wow.ok(active("Ebonroc"), "Ebonroc, after a second off and on")
end)

wow.test("after being off, a boss's pull yell still enables its module", function()
	leave()
	join()
	enter("Blackwing Lair")
	wow.ok(not active("Broodlord Lashlayer"))
	wow.fire("CHAT_MSG_MONSTER_YELL", "None of your kind should be here! You've doomed only yourselves!", "Broodlord Lashlayer")
	wow.advance(1)
	wow.ok(active("Broodlord Lashlayer"), "Broodlord enabled by his yell")
end)

wow.test("after being off, the bar textures registered meanwhile are listed", function()
	local function listed(name)
		for _, texture in ipairs(BigWigsBars.consoleOptions.args.texture.validate) do
			if texture == name then return true end
		end
		return false
	end
	leave()
	AceLibrary("Surface-1.0"):Register("Later", "Interface\\AddOns\\Later\\later")
	wow.advance(1)
	join()
	wow.ok(listed("Later"), "registered while off")
	AceLibrary("Surface-1.0"):Register("Latest", "Interface\\AddOns\\Latest\\latest")
	wow.advance(1)
	wow.ok(listed("Latest"), "registered while on")
end)
