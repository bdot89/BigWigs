-- From the addon folder: wowtest . Raids/Naxxramas tools/tests/test_leader_options_saved.lua
-- An option off by default because of the class (module.leaderOn, issue #212), turned off by hand: AceDB
-- takes off at the logout every value like the default, the trace of the player's choice stays.
IsRaidLeader = function() return 1 end
GetNumRaidMembers = function() return 40 end
wow.advance(20)
local g = BigWigs:GetModule(AceLibrary("Babble-Boss-2.2")["Gluth"])
wow.test("turned off by hand: kept through a logout; on only to lead: nothing saved", function()
	g.defaultDB.frenzy = false
	wow.ok(g:IsOn("frenzy"))
	g:SetOption("frenzy", false)
	g:SetOption("fear", false)
	g:SetOption("fear", true)
	wow.fire("PLAYER_LOGOUT")
	local out = {}
	for ns, d in pairs(BigWigsDB.namespaces or {}) do
		if string.find(ns, "Gluth") then for _, t in pairs(d.profiles or {}) do for k, v in pairs(t) do table.insert(out, k .. "=" .. (type(v) == "table" and tostring(next(v)) or tostring(v))) end end end
	end
	wow.eq(table.concat(out, " "), "offByHand=frenzy")
end)
