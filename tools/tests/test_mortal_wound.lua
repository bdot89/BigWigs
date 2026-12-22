-- From the addon folder: wowtest . Raids/AQ20 Raids/AQ40 Raids/Naxxramas tools/tests/test_mortal_wound.lua
-- The first Mortal Wound has no number in the combat log ("You are afflicted by Mortal Wound."),
-- the next ones do ("... Mortal Wound (2)."): Kurinaxx, Fankriss and Gluth show both.

wow.advance(20)

local bars
local function start(name)
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	m.db.profile.wound = true
	bars = {}
	m.DebuffBar = function(self, aura, player, text, time) bars[text] = { player, time } end
	m.RemoveBar = function(self, text) bars[text] = nil end
	m:Engage()
	return m
end
local function count() local n = 0; for _ in pairs(bars) do n = n + 1 end; return n end
local ME = UnitName("player")

for _, boss in ipairs({ "Kurinnaxx", "Fankriss the Unyielding", "Gluth" }) do
	local name = boss
	wow.test(name .. ": first Mortal Wound, then the numbered ones, one bar per player", function()
		start(name)
		wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Mortal Wound.")
		wow.ok(bars[ME .. " 1 Wounds"], "first one on me")
		wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Alice is afflicted by Mortal Wound.")
		wow.ok(bars["Alice 1 Wounds"], "first one on Alice")
		wow.advance(4)
		wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Mortal Wound (2).")
		wow.fire("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Alice is afflicted by Mortal Wound (2).")
		wow.ok(bars[ME .. " 2 Wounds"] and bars["Alice 2 Wounds"], "second ones")
		wow.eq(count(), 2)
	end)
	wow.test(name .. ": a pet's name with a space, other sentences", function()
		wow.advance(20)
		bars = {}
		wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Big Cat is afflicted by Mortal Wound.")
		wow.ok(bars["Big Cat 1 Wounds"])
		wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Bob is afflicted by Mortal Wounds.")
		wow.eq(count(), 1)
		BigWigs:DisableModule(name)
	end)
end
wow.done()
