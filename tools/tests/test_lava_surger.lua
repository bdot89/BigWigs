-- From the addon folder:
--   wowtest --pre tools/tests/pre_superwow.lua . Raids/MC tools/tests/test_lava_surger.lua
-- Lava Surger's Surge: one alert a charge, for the player it was cast on. Real module, events,
-- syncs and timers; only the units are simulated.

wow.advance(6) -- the version query has run, as after a login

local SURGE = 19196
local A, B = "0xF130002F4500DE07", "0xF130002F4500DE08"
local names = {
	["0x01"] = "Tester", ["0x02"] = "Yona", ["0x03"] = "Yoror", ["0x04"] = "Veridius",
	["0x05"] = "Fluffy", ["0x06"] = "Water Elemental", ["0x07"] = "Unknown",
}
local realUnitName = UnitName
UnitName = function(u)
	if type(u) == "string" and string.lower(u) == "player" then return "Tester" end
	if type(u) == "string" and string.sub(u, 1, 2) == "0x" then return names[u] end
	return realUnitName(u)
end

local m = BigWigs:GetModule("Lava Surger")
local messages, sounds, signs = {}, 0, 0
m.Message = function(self, text) table.insert(messages, text) end
m.OnYou = m.Message -- (in large letters: Plugins/OnYou.lua)
m.Sound = function() sounds = sounds + 1 end
m.WarningSign = function() signs = signs + 1 end
local sent = {}
SendAddonMessage = function(prefix, msg) if prefix == "BigWigs" then table.insert(sent, msg) end end

local YOU = "S T A C K on the Surger"
local UNKNOWN = "Someone failed to stack on the Surger"
local function failed(name) return name .. " failed to stack on the Surger" end

local superwow, setAutoloot, unitField = SUPERWOW_VERSION, SetAutoloot, GetUnitField
local function start(source)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule("Lava Surger") end
	SUPERWOW_VERSION, SetAutoloot, GetUnitField = nil, nil, nil
	if source == "superwow" then SUPERWOW_VERSION = "1.5" end
	if source == "nampower" then GetUnitField = function() end end
	wow.advance(30) -- past the throttles of the test before
	m.db.profile.surge = true
	BigWigs:EnableModule("Lava Surger")
	messages, sounds, signs, sent = {}, 0, 0, {}
end
local function cast(surger, target) wow.fire("UNIT_CASTEVENT", surger, target, "CAST", SURGE, 0) end
local function hit(name, crit)
	local event = name == "you" and "SELF" or name == "Yona" and "PARTY" or "CREATURE"
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_" .. event .. "_DAMAGE",
		"Lava Surger's Surge " .. (crit and "crits " or "hits ") .. name .. " for 1000.")
end
local function receive(msg, sender) wow.fire("CHAT_MSG_ADDON", "BigWigs", msg, "RAID", sender or "Raider") end
local function got(what, ...)
	wow.eq(table.concat(messages, " | "), table.concat(arg, " | "), what)
end

local mine -- the sync of a charge

wow.test("several players hit, the target neither first nor last: one alert, for the target", function()
	start("superwow")
	wow.fire("UNIT_CASTEVENT", A, "0x03", "START", SURGE, 0)
	got("nothing before the charge leaves")
	cast(A, "0x03")
	wow.advance(0.4)
	hit("Yona") hit("you") hit("Yoror") hit("Veridius") hit("Fluffy")
	wow.advance(4)
	got("several players hit", failed("Yoror"))
	wow.eq(sounds + signs, 0, "hit without being the target: no sound nor sign")
	wow.eq(table.getn(sent), 1, "one sync")
end)

wow.test("the player is the target", function()
	start("superwow")
	cast(A, "0x01")
	wow.advance(0.4)
	hit("Yona") hit("you")
	wow.advance(4)
	got("the player charged", YOU)
	wow.eq(sounds, 1, "one sound") wow.eq(signs, 1, "one sign")
end)

wow.test("a critical hit, with and without the cast (issue #24)", function()
	start("superwow")
	cast(A, "0x02")
	wow.advance(0.4)
	hit("Yona", true) hit("Yoror", true)
	wow.advance(4)
	got("critical hit", failed("Yona"))
	start("none")
	hit("Yona", true) hit("you", true)
	wow.advance(4)
	got("critical hit, cast unknown", UNKNOWN)
end)

wow.test("resisted: the cast alone, or only the others are hit", function()
	start("superwow")
	cast(A, "0x02")
	wow.advance(0.4)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Lava Surger's Surge was resisted by Yona.")
	hit("Yoror")
	wow.advance(4)
	got("resisted by the target", failed("Yona"))
end)

wow.test("two Surgers at once: one alert each, also on the same player", function()
	start("superwow")
	cast(A, "0x02")
	wow.advance(0.3)
	cast(B, "0x03")
	wow.advance(0.3)
	hit("Yona") hit("Yoror") hit("Veridius")
	wow.advance(4)
	got("two Surgers", failed("Yona"), failed("Yoror"))
	start("superwow")
	cast(A, "0x02")
	wow.advance(0.7)
	cast(B, "0x02")
	wow.advance(4)
	got("two Surgers on the same player", failed("Yona"), failed("Yona"))
end)

wow.test("the same Surger again, 4.4 s later at the soonest", function()
	start("superwow")
	cast(A, "0x02")
	wow.advance(4.4)
	cast(A, "0x02")
	wow.advance(4)
	got("the next charge", failed("Yona"), failed("Yona"))
end)

wow.test("the same charge seen by several raiders", function()
	start("superwow")
	cast(A, "0x02")
	mine = sent[1]
	for i = 1, 5 do wow.advance(0.1) receive(mine, "Raider" .. i) end
	wow.advance(4)
	got("told by five more raiders", failed("Yona"))
	start("superwow")
	receive(mine, "Raider1")
	cast(A, "0x02")
	wow.advance(4)
	got("told by a raider first", failed("Yona"))
	wow.eq(table.getn(sent), 0, "not told again")
end)

wow.test("older versions: one sync for each player hit", function()
	start("superwow")
	cast(A, "0x03")
	wow.advance(0.4)
	for _, name in ipairs({ "Yona", "Tester", "Yoror", "Veridius" }) do receive("LavaSurgerSurge30073 " .. name) end
	wow.advance(4)
	got("older versions in the raid", failed("Yoror"))
	wow.eq(sounds + signs, 0, "older versions: no sound nor sign")
end)

wow.test("a pet as the target, its name in two words; another spell; a cast that fails", function()
	start("superwow")
	cast(A, "0x06")
	wow.advance(4)
	got("a pet", failed("Water Elemental"))
	start("superwow")
	wow.fire("UNIT_CASTEVENT", A, "0x02", "CAST", 133, 0)
	wow.fire("UNIT_CASTEVENT", A, "0x02", "FAIL", SURGE, 0)
	wow.advance(4)
	got("other casts")
end)

wow.test("nampower without SuperWoW", function()
	start("nampower")
	wow.fire("SPELL_GO_OTHER", 0, SURGE, A, "0x03", 256, 4, 0)
	wow.advance(0.4)
	hit("Yona") hit("Yoror")
	wow.advance(4)
	got("nampower", failed("Yoror"))
end)

wow.test("the target unknown: one alert a charge, naming nobody", function()
	for _, case in ipairs({ "none", "0x07", "0x99" }) do
		start(case == "none" and "none" or "superwow")
		if case ~= "none" then cast(A, case) end
		wow.advance(0.4)
		hit("Yona") wow.advance(0.2) hit("you") wow.advance(0.27) hit("Yoror")
		wow.advance(3)
		got("target unknown (" .. case .. ")", UNKNOWN)
		wow.eq(sounds + signs, 0, "target unknown: no sound nor sign")
		wow.eq(table.getn(sent), 0, "target unknown: nothing told")
		wow.advance(1)
		hit("Veridius")
		wow.advance(3)
		got("target unknown, next charge", UNKNOWN, UNKNOWN)
	end
end)

wow.test("no way to see the cast, but another raider tells it, before or after the hits", function()
	start("none")
	receive(mine)
	wow.advance(0.4)
	hit("Yona") hit("you")
	wow.advance(4)
	got("told before the hits", failed("Yona"))
	start("none")
	hit("Yona") hit("you")
	wow.advance(0.5)
	receive(mine)
	wow.advance(4)
	got("told after the hits", failed("Yona"))
end)

wow.test("the option turned off", function()
	start("superwow")
	m.db.profile.surge = false
	cast(A, "0x01")
	wow.advance(4)
	hit("you")
	wow.advance(4)
	got("option off")
	wow.eq(sounds + signs, 0, "option off: no sound nor sign")
end)

SUPERWOW_VERSION, SetAutoloot, GetUnitField = superwow, setAutoloot, unitField
wow.done()
