-- From the addon folder: wowtest . Raids/AQ40 Raids/Naxxramas Raids/ZG tools/tests/test_real_triggers.lua
-- Enrage of the Twins, the Bug Family, Grobbulus, Hakkar and Lord Kazzak, and Emeriss' Spore Cloud:
-- the sentences the server sends (auras "gains Berserk", "gains Vengeance", yells), not the guessed ones.

wow.advance(20)

local bars, said
local function start(name)
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	m.db.profile.enrage, m.db.profile.berserk = true, true
	bars, said = {}, {}
	m.Bar = function(self, text, time) bars[text] = time end
	m.RemoveBar = function(self, text) bars[text] = nil end
	m.Message = function(self, text) said[text] = (said[text] or 0) + 1 end
	m.OnYou = m.Message -- (in large letters: Plugins/OnYou.lua)
	m:Engage()
	return m, AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
end
local BUFFS = "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS"

local function enrage(name, lines, other)
	wow.test(name, function()
		local m, L = start(name)
		wow.fire(BUFFS, other)
		wow.fire("CHAT_MSG_MONSTER_EMOTE", "%s becomes enraged!", name)
		wow.fire("CHAT_MSG_MONSTER_EMOTE", "%s goes into a berserker rage!", name)
		wow.eq(said[L["msg_enrage"]], nil)
		for _, line in ipairs(lines) do
			said = {}
			wow.fire(BUFFS, line)
			wow.eq(said[L["msg_enrage"]], 1)
			wow.advance(11)
		end
		BigWigs:DisableModule(name)
	end)
end
enrage("The Twin Emperors", { "Emperor Vek'nilash gains Berserk.", "Emperor Vek'lor gains Berserk." }, "Vekniss Drone gains Berserk.")
enrage("The Bug Family", { "Lord Kri gains Vengeance.", "Princess Yauj gains Vengeance." }, "Vem gains Vengeance.")
enrage("Grobbulus", { "Grobbulus gains Berserk." }, "Stoneskin Gargoyle gains Berserk.")
enrage("Hakkar", { "Hakkar gains Berserk." }, "Son of Hakkar gains Berserk.")

wow.test("The Bug Family: no 15-minute bar; the Twins: nothing before the last minute of the hour", function()
	local m = start("The Bug Family")
	for text, time in pairs(bars) do wow.ok(time < 60, text) end
	BigWigs:DisableModule("The Bug Family")
	local L
	m, L = start("The Twin Emperors")
	local at
	m.DelayedMessage = function(self, delay, text) if text == L["msg_enrage60"] then at = delay end end
	m:OnEngage()
	wow.eq(at, 3540)
	BigWigs:DisableModule("The Twin Emperors")
end)

wow.test("Lord Kazzak: berserk on each of his three yells, first Mark at 10 s, Reflection at 12 s", function()
	local yells = { "All life must be eradicated!", "I'll rip the flesh from your bones!", "Kazzak is Supreme!" }
	for i = 1, 3 do
		local m, L = start("Lord Kazzak")
		wow.eq(bars[L["bar_markOfKazzakCd"]], 10)
		wow.eq(bars[L["bar_twistedReflectionCd"]], 12)
		wow.eq(bars[L["bar_berserk"]], 180)
		wow.fire("CHAT_MSG_MONSTER_YELL", yells[i], "Lord Kazzak")
		wow.eq(said[L["msg_berserk"]], 1)
		wow.eq(bars[L["bar_berserk"]], nil)
		BigWigs:DisableModule("Lord Kazzak")
		wow.advance(10)
	end
end)

wow.test("Emeriss: only a Spore Cloud on you", function()
	local m, L = start("Emeriss")
	m.db.profile.sporecloud = true
	wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Alice is afflicted by Spore Cloud.")
	wow.eq(said[L["msg_sporeCloudYou"]], nil)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Spore Cloud.")
	wow.eq(said[L["msg_sporeCloudYou"]], 1)
	BigWigs:DisableModule("Emeriss")
end)
wow.done()
