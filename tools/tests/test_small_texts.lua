-- From the addon folder: wowtest . Raids/AQ40 tools/tests/test_small_texts.lua
-- and on a Chinese client: wowtest --locale zhCN . Raids/AQ40 tools/tests/test_small_texts.lua
-- Cause Insanity (Mindslayer, Brainwasher) in the client's language; Alterac Valley closing in
-- "seconds", and no bar for the mines.

wow.advance(20)

local synced
local function start(name)
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	synced = {}
	m.Sync = function(self, s) table.insert(synced, s) end
	return m
end

local zh = GetLocale() == "zhCN"
local YOU = zh and "你受到了导致疯狂效果的影响。" or "You are afflicted by Cause Insanity."
local OTHER = zh and "Alice受到了导致疯狂效果的影响。" or "Alice is afflicted by Cause Insanity."
local FADE = zh and "导致疯狂效果从你身上消失。" or "Cause Insanity fades from you."
local FADE2 = zh and "导致疯狂效果从Alice身上消失。" or "Cause Insanity fades from Alice."

for _, n in ipairs({ "Qiraji Mindslayer", "Qiraji Brainwasher" }) do
	local name = n
	wow.test(name .. ": Cause Insanity", function()
		local m = start(name)
		local me = UnitName("player")
		wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", YOU)
		wow.fire("CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE", OTHER)
		wow.fire("CHAT_MSG_SPELL_AURA_GONE_SELF", FADE)
		wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", FADE2)
		wow.eq(table.getn(synced), 4)
		for i, who in ipairs({ me, "Alice", me, "Alice" }) do
			wow.ok(string.find(synced[i], " " .. who .. "$"), synced[i])
		end
		BigWigs:DisableModule(name)
	end)
end

if not zh then
	wow.test("Alterac Valley: the game closes in seconds; no bar for a mine", function()
		local m = start("Alterac Valley")
		m:CHAT_MSG_SYSTEM("Not enough players. This game will close in 45 seconds.")
		m:CHAT_MSG_SYSTEM("Not enough players. This game will close in 4 mins.")
		wow.ok(string.find(synced[1], " 45$"), synced[1])
		wow.ok(string.find(synced[2], " 240$"), synced[2])
		local bar
		m.Bar = function(self, text) bar = text end
		m:CHAT_MSG_MONSTER_YELL("The Alliance has taken the Irondeep Mine! Its supplies will now be used for reinforcements!", "Herald")
		wow.eq(bar, nil)
	end)
end
wow.done()
