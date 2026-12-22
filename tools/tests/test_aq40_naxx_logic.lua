-- From the addon folder: wowtest . Raids/AQ40 Raids/Naxxramas tools/tests/test_aq40_naxx_logic.lua
-- Skeram told from his images by his maximum health, Viscidus' physical hits and his thaw,
-- Thaddius' two adds dead within 5 s, Loatheb's Doom every 15 s from the 7th on.
-- Numbers from the server's scripts (tortoise-wow: boss_skeram, boss_viscidus, boss_thaddius, boss_loatheb).

wow.advance(20)

local target, marked
UnitName = function(u)
	u = string.lower(u or "")
	if u == "player" then return "Tester" end
	return u == "target" and target and target.name or nil
end
UnitHealth = function() return target and target.hp or 0 end
UnitHealthMax = function() return target and target.max or 0 end
IsRaidLeader = function() return 1 end
SetRaidTarget = function(u, n) marked = n end

local log, counters
local function start(name)
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	log, counters = {}, {}
	for _, k in ipairs({ "Bar", "Message", "DelayedMessage" }) do
		local kind = k
		m[k] = function(self, a, b) table.insert(log, { kind, a, b }) end
	end
	local trigger = m.TriggerEvent
	m.TriggerEvent = function(self, ev, a, b, c, d, e, f, g)
		if ev == "BigWigs_StartCounterBar" then counters[b] = { max = c }
		elseif ev == "BigWigs_StopCounterBar" then counters[b] = nil
		elseif ev == "BigWigs_SetCounterBar" then if counters[b] then counters[b].value = c end
		else return trigger(self, ev, a, b, c, d, e, f, g) end
	end
	m:Engage()
	return m
end
local function said(kind, text)
	for _, e in ipairs(log) do if e[1] == kind and e[2] == text then return e end end
end

----------------------------------------------------------------- Skeram
local function look(hp, max) marked = nil; target = { name = "The Prophet Skeram", hp = hp, max = max }; wow.advance(1); return marked end

wow.test("Skeram: images never marked, whatever the size of the raid", function()
	for _, raiders in ipairs({ 15, 20, 23, 40 }) do
		local size = raiders
		GetNumRaidMembers = function() return size end
		start("The Prophet Skeram")
		wow.eq(look(466375, 466375), 6)
		wow.eq(look(170000, 233187), nil)
		wow.eq(look(330000, 466375), 6)
		BigWigs:DisableModule("The Prophet Skeram")
	end
end)
wow.test("Skeram: his maximum is not known yet, or he has less on this server", function()
	start("The Prophet Skeram")
	wow.eq(look(170000, 233187), nil)
	wow.eq(look(330000, 466375), 6)
	BigWigs:DisableModule("The Prophet Skeram")
	start("The Prophet Skeram")
	wow.eq(look(300000, 300000), 6)
	wow.eq(look(100000, 150000), nil)
	wow.eq(look(200000, 300000), 6)
	BigWigs:DisableModule("The Prophet Skeram")
	target = nil
end)

----------------------------------------------------------------- Viscidus
local VL = AceLibrary("AceLocale-2.2"):new("BigWigsViscidus")
local FROST, POKE = VL["bar_frostDmg"], VL["bar_poke"]
local function emote(text) wow.fire("CHAT_MSG_RAID_BOSS_EMOTE", "%s" .. text, "Viscidus") end
local function hits(n) for i = 1, n do wow.fire("CHAT_MSG_COMBAT_FRIENDLYPLAYER_HITS", "Alice hits Viscidus for 200.") end end

wow.test("Viscidus: white hits and abilities count to 150, the emotes set 50 and 100", function()
	start("Viscidus")
	wow.fire("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Frostbolt hits Viscidus for 900 Frost damage.")
	wow.eq(counters[FROST].value, 1)
	emote(" is frozen solid!")
	wow.eq(counters[POKE].max, 150)
	wow.eq(counters[FROST], nil)
	hits(3)
	wow.fire("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Sinister Strike hits Viscidus for 300.")
	wow.fire("CHAT_MSG_SPELL_PARTY_DAMAGE", "Bob's Heroic Strike crits Viscidus for 900. (30 blocked)")
	wow.eq(counters[POKE].value, 5)
	wow.fire("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Fireball hits Viscidus for 900 Fire damage.")
	wow.fire("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Sinister Strike hits Glob of Viscidus for 300.")
	wow.eq(counters[POKE].value, 5)
	emote(" begins to crack!")
	wow.eq(counters[POKE].value, 50)
	hits(2)
	emote(" looks ready to shatter!")
	wow.eq(counters[POKE].value, 100)
end)
wow.test("Viscidus: not shattered in 15 s, the frost count starts again at 0", function()
	wow.advance(16)
	wow.eq(counters[POKE], nil)
	wow.eq(counters[FROST].value, 0)
	hits(3)
	wow.eq(counters[POKE], nil)
	wow.fire("CHAT_MSG_SPELL_SELF_DAMAGE", "Your Frostbolt hits Viscidus for 900 Frost damage.")
	wow.eq(counters[FROST].value, 1)
end)
wow.test("Viscidus: shattered, the frost count waits for him", function()
	local m = BigWigs:GetModule("Viscidus")
	emote(" is frozen solid!")
	emote(" looks ready to shatter!")
	m:Appears("0x1", "Glob of Viscidus")
	wow.ok(counters[VL["bar_glob"]])
	wow.advance(20)
	wow.eq(counters[FROST], nil)
	m:Appears("0x2", "Viscidus")
	wow.eq(counters[FROST].value, 0)
	-- the next time he thaws without globs
	wow.advance(10)
	emote(" is frozen solid!")
	wow.advance(16)
	wow.eq(counters[FROST].value, 0)
	BigWigs:DisableModule("Viscidus")
end)

----------------------------------------------------------------- Thaddius
local TL = AceLibrary("AceLocale-2.2"):new("BigWigsThaddius")
local function dies(name) wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", name .. " dies.") end
wow.test("Thaddius: he comes only when both adds died within 5 s", function()
	start("Thaddius")
	dies("Feugen"); wow.advance(6); dies("Stalagg"); wow.advance(1)
	wow.eq(said("Bar", TL["bar_phase2"]), nil)
	wow.advance(2)
	dies("Feugen"); wow.advance(1)
	wow.ok(said("Bar", TL["bar_phase2"]))
	BigWigs:DisableModule("Thaddius")
end)

----------------------------------------------------------------- Loatheb
local LL = AceLibrary("AceLocale-2.2"):new("BigWigsLoatheb")
wow.test("Loatheb: Doom 2 to 7 come 30 s after the last one, the next ones 15 s", function()
	local m = start("Loatheb")
	wow.eq(said("Bar", string.format(LL["doombar"], 1))[3], 120)
	-- seconds late each time: the 7th comes well after the 5 minutes
	wow.advance(125)
	for i = 1, 9 do
		log = {}
		m:Doom(tostring(i))
		wow.eq(said("Bar", string.format(LL["doombar"], i + 1))[3], i >= 7 and 15 or 30)
		wow.advance(31)
	end
	BigWigs:DisableModule("Loatheb")
end)
wow.done()
