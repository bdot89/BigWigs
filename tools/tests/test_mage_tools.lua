-- From the addon folder: wowtest --pre tools/tests/pre_mage.lua . tools/tests/test_mage_tools.lua
-- Mage Tools (2.0.70): the warnings of one monster don't take the place of another's.

wow.advance(6)
GetNumRaidMembers = function() return 3 end -- (BigWigs goes to sleep out of a group)
BigWigs:ToggleActive(true)
-- calls of method `name` of `object` while `run` runs: a list of argument tables
local function calls(object, name, run)
	local list, real = {}, object[name]
	object[name] = function(self, a, b, c, d, e) table.insert(list, { a, b, c, d, e }) end
	run()
	object[name] = real
	return list
end

wow.test("Mage Tools: a Scorch on another monster leaves the warning of the first", function()
	local g = BigWigsMageTools
	g.eventVersion = 2
	g.target = "0xA"
	g.db.profile.scorchsound = true
	local real = g.StartScorchBar
	g.StartScorchBar = function() end
	g:Scorch("0xA")
	wow.advance(5)
	g:Scorch("0xB")
	local said = calls(g, "Sound", function() wow.advance(22) end)
	wow.eq(table.getn(said), 1, "warned for the target")
	g:Scorch("0xA"); g:Scorch("0xB")
	g:PLAYER_REGEN_ENABLED()
	g.target = "0xA"
	said = calls(g, "Sound", function() wow.advance(30) end)
	wow.eq(table.getn(said), 0, "out of combat: nothing left")
	g.StartScorchBar = real
end)

wow.test("Mage Tools: the owner of the ignite is warned earlier than the others, by GUID too", function()
	local g = BigWigsMageTools
	local candybar = AceLibrary("CandyBar-2.2")
	g.db.profile.ignitethreatenable, g.db.profile.igniteautowarning = true, true
	local ticks
	local realTicks, realName = g.CalcIgniteTicksTillAggro, g.GetOwnerDisplayName
	g.CalcIgniteTicksTillAggro = function() return ticks end
	g.GetOwnerDisplayName = function(self, owner) return owner == "0xME" and g.playerName or "Bob" end
	local function warned(owner)
		return table.getn(calls(g, "WarningSign", function() g:StartThreatBar("0xA", owner, 50, 1000) end))
	end
	ticks = 0
	local others, own
	for n = 0, 9 do
		ticks = n
		if warned("0xBOB") == 1 then others = n end
		if warned("0xME") == 1 then own = n end
	end
	wow.ok(own > others, tostring(own) .. " ticks for me, " .. tostring(others) .. " for the others")
	g.CalcIgniteTicksTillAggro, g.GetOwnerDisplayName = realTicks, realName
end)
