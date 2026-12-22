-- From the addon folder: wowtest . Raids/AQ20 Raids/BlackMorass Raids/TMH tools/tests/test_repeated_syncs.lua
-- The same news told by each raider is handled once (2.0.70): Kurinaxx's trap, Blinding Sand, Partath's
-- stacks, Karrsh's seeds. Two players at the same time both pass, and so does the next one of a player.

wow.advance(6)
UnitName = function(u) if string.lower(u or "") == "player" then return "Leader" end end
local zone = ""
GetRealZoneText = function() return zone end
GetNumRaidMembers = function() return 3 end -- (BigWigs turns itself off outside a group)
BigWigs:ToggleActive(true)

local cases = {
	{ "Kurinnaxx", "KurinaxxTrap", "Trap" },
	{ "Drifting Avatar of Sand", "DriftingAvatarOfSandBlindingSand", "BlindingSand" },
	{ "Drifting Avatar of Sand", "DriftingAvatarOfSandBlindingSandFade", "BlindingSandFade" },
	{ "Chieftain Partath", "PartathMight", "UpdateMight", "3", "4" },
	{ "Karrsh the Sentinel", "KarrshSeedGain", "SeedGain" },
	{ "Karrsh the Sentinel", "KarrshSeedFade", "SeedFade" },
}
for _, case in ipairs(cases) do
	local name, sync, method, one, two = case[1], case[2], case[3], case[4] or "Alice", case[5] or "Bob"
	wow.test(name .. ": " .. method, function()
		local m = BigWigs:GetModule(name)
		for _, k in ipairs(m.toggleoptions) do if type(k) == "string" then m.db.profile[k] = true end end
		zone = type(m.zonename) == "table" and "The Black Morass" or m.zonename
		BigWigs:EnableModule(name)
		local calls = 0
		m[method] = function() calls = calls + 1 end
		local function told(what, by) BigWigsComm:CHAT_MSG_ADDON("BigWigs", sync .. m.revision .. " " .. what, "RAID", by) end
		told(one, "Alice"); told(one, "Bob"); wow.advance(0.3); told(one, "Carol")
		wow.eq(calls, 1, "three raiders, one alert")
		told(two, "Alice")
		wow.eq(calls, 2, "another one passes")
		wow.advance(1.1)
		told(one, "Alice")
		wow.eq(calls, 3, "and the next one")
		m[method] = nil
		BigWigs:DisableModule(name)
	end)
end
