-- From the addon folder: wowtest . Raids/* tools/tests/test_on_you_modules.lua
-- The modules that make the player say something use the "on you" alert (issue #210): on me the large
-- text once and not the usual message; on someone else no large text; turned off, the usual message.

UnitClass = function() return "Mage", "MAGE" end
local you = UnitName("player")
wow.advance(20)
BigWigs:ToggleActive(true)
local BB = AceLibrary("Babble-Boss-2.2")
BigWigs.SendChat = function() end

local messages = {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Message", function(t, _, _, _, others) if not others then table.insert(messages, t) end end)
local P = BigWigsOnYou

local function call(name) return function(m, who) m[name](m, who) end end
-- { module, what puts it on `who`, option(s), only me: nothing to call for someone else }
local CASES = {
	{ "Buru the Gorger", call("Watch") },
	{ "General Rajaxx", call("AttackOrder") },
	{ "Anubisath Guardian", call("Plague") },
	{ "Anubisath Defender", call("Plague") },
	{ "C'Thun", function(m, who)
		local real = UnitName
		UnitName = function(u)
			u = string.lower(u)
			if u == "target" then return "Eye of C'Thun" elseif u == "targettarget" then return who end
			return real(u)
		end
		m:DelayedEyeBeamCheck()
		UnitName = real
	end },
	{ "Blackwing Alchemist", call("AlchemistsFire") },
	{ "Ezzel Darkbrewer", call("Charge") },
	{ "Vaelastrasz the Corrupt", function(m, who) m:AdrenalinePlayerFade(who) m:AdrenalinePlayer(who) end },
	{ "Captain Kromcrush", function(m) m.toldOfHurt = nil m:RetaliationHurt() end, true },
	{ "King", call("VoidZoneAlert") },
	{ "Echo of Medivh", call("CorruptionOfMedivh") },
	{ "Ley-Watcher Incantagos", call("LeyBeamStarted") },
	{ "Rupturan the Broken", call("DirtMoundSpawn") },
	{ "Baron Geddon", call("Bomb") },
	{ "Grobbulus", call("Inject") },
	{ "The Four Horsemen", function(m, who) m.CheckTarget = function() return who end m:DelayedVoidZoneEvent() end },
	{ "Kel'Thuzad", call("Detonate") },
	{ "Sapphiron", call("IceBlock") },
	{ "Broodcommander Axelus", call("ChainsHit") },
	{ "Ostarius", function(m) m:Event("You are afflicted by Conflagration.") end, true },
	{ "Twilight Corrupter", call("CreatureOfNightmare") },
	{ "Timbermaw Trash", call("WitheredDefiling") },
	{ "Bloodlord Mandokir", call("Gaze") },
}

local function run(m, alert, who)
	P:Hide()
	messages = {}
	alert(m, who)
	local said = {}
	for _, row in ipairs(P.shown or {}) do table.insert(said, row.text:GetText()) end
	return table.getn(said), table.concat(said, "; "), table.concat(messages, "; ")
end

for _, case in ipairs(CASES) do
	local name, alert, onlyMe = case[1], case[2], case[3]
	local function setup()
		local m = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
		BigWigs:EnableModule(m:ToString())
		for _, key in ipairs(m.toggleoptions) do
			if type(key) == "string" then m.db.profile[key] = true end
		end
		if m.OnSetup then m:OnSetup() end
		m:CancelAllScheduledEvents()
		return m
	end
	wow.test(name, function()
		P.db.profile.enable = true
		local n, text, usual = run(setup(), alert, you)
		wow.eq(n, 1, "one large text: " .. text)
		wow.ok(not string.find(text, you, 1, true) and string.len(text) > 8, text)
		wow.ok(not string.find(usual, you, 1, true) and not string.find(usual, text, 1, true), "said twice: " .. usual)
		wow.ok(P.flash:IsShown(), "frame")
		wow.advance(12)
		if not onlyMe then
			local m = setup()
			n, text = run(m, alert, "Someone")
			wow.eq(n, 0, "someone else's: " .. text)
			wow.ok(not P.flash:IsShown(), "no frame")
			wow.advance(12)
		end
		P.db.profile.enable = false
		n, text, usual = run(setup(), alert, you)
		wow.eq(n, 0, text)
		wow.ok(usual ~= "", "the usual message is back")
		P.db.profile.enable = true
		wow.advance(12)
	end)
end
