-- From the addon folder: wowtest . Raids/Naxxramas tools/tests/test_razuvious.lua
-- Instructor Razuvious (issue #224): Mind Exhaustion of each Deathknight Understudy, by its GUID or by the
-- sync of the priest, "can be controlled again" 5 s before, for those who can and the raid leader; the 20 s
-- Taunt of the Understudies on him: again, failed, a warrior's. With SuperWoW, with nampower, without any DLL.

wow.advance(20)
if not BigWigs:IsActive() then BigWigs:ToggleActive(true) end

local world, marks, auras, missed = {}, {}, {}, {}
local oldExists, oldName, oldDead = UnitExists, UnitName, UnitIsDead
local function isGuid(u) return type(u) == "string" and string.sub(u, 1, 2) == "0x" end
UnitExists = function(u) if isGuid(u) then return SUPERWOW_VERSION and world[u] and 1 or nil end return oldExists(u) end
UnitName = function(u) if isGuid(u) then return SUPERWOW_VERSION and world[u] and world[u].name or nil end return oldName(u) end
UnitIsDead = function(u) if isGuid(u) then return world[u] and world[u].dead and 1 or nil end return oldDead(u) end
GetRaidTargetIndex = function(u) return marks[u] end
local class, leader = "PRIEST", nil
UnitClass = function() return class == "PRIEST" and "Priest" or "Warrior", class end
GetSpellName = function(i) if i == 1 then return class == "PRIEST" and "Mind Control" or "Pummel", "" end end
GetSpellTexture = function(i) if i == 1 then return "Interface\\Icons\\X" end end
GetNumRaidMembers = function() return 40 end
IsRaidLeader = function() return leader end

local BOSS = "0xF130003EBD000001"
local A, B, C, D = "0xF1300041A3000011", "0xF1300041A3000012", "0xF1300041A3000013", "0xF1300041A3000014"
local NOBODY = "0x0000000000000000"

local sent = {}
SendAddonMessage = function(prefix, msg) if prefix == "BigWigs" then table.insert(sent, msg) end end
local m, L, bars, said, shown
local TAUNT, EXHAUSTED, LOCKED
local function start(superwow, nampower, who, leads)
	if m then BigWigs:DisableModule("Instructor Razuvious") end
	wow.advance(6) -- (the longest throttle here)
	SUPERWOW_VERSION = superwow and "1.5" or nil
	GetUnitField = nampower and function(guid, field) return field == "aura" and auras[guid] or nil end or nil
	marks, auras, world = {}, {}, { [BOSS] = { name = "Instructor Razuvious" } }
	for _, g in ipairs({ A, B, C, D }) do world[g] = { name = "Deathknight Understudy" } end
	class, leader = who or "PRIEST", leads
	wow.fire("SPELLS_CHANGED")
	m = BigWigs:GetModule("Instructor Razuvious")
	L = AceLibrary("AceLocale-2.2"):new("BigWigsInstructor Razuvious")
	bars, said, shown = {}, {}, {}
	m.Bar = function(self, text, seconds) bars[text] = { ends = GetTime() + seconds, n = (bars[text] and bars[text].n or 0) + 1 } end
	m.RemoveBar = function(self, text) bars[text] = nil end
	BigWigs:EnableModule("Instructor Razuvious")
	for _, option in ipairs(m.toggleoptions) do m.db.profile[option] = true end
	m.Message = nil
	m:Engage()
	m.Message = function(self, text, color, noRaidSay, sound, broadcastOnly, ability)
		if not ability then return end -- (the advice before the pull)
		said[text] = (said[text] or 0) + 1
		shown[text] = not broadcastOnly and BigWigs:AbilitySetting(ability, "message") ~= false
	end
	sent = {}
end
local function left(text) return bars[text] and math.floor(bars[text].ends - GetTime() + 0.5) end
local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
local function cast(who, spell, target) wow.fire("UNIT_CASTEVENT", who, target or NOBODY, "CAST", spell, 0) end
local function sync(text) wow.fire("CHAT_MSG_ADDON", "BigWigs", text, "RAID", "Other") end
local function names() TAUNT, EXHAUSTED, LOCKED = "RazuviousTaunt" .. m.revision, "RazuviousExhausted" .. m.revision, "RazuviousMcLocked" .. m.revision end
local function ready(name) return string.format(L["msg_ready"], name) end

wow.test("each Understudy has its bar, and is announced 5 s before, by its mark", function()
	start(true, true) names()
	marks[A], marks[B] = 8, 7
	cast(A, 29051)
	wow.advance(10)
	cast(B, 29051)
	wow.eq(left("Can't MC Skull"), 50)
	wow.eq(left("Can't MC Cross"), 60)
	wow.eq(count(said), 0)
	wow.advance(44)
	wow.eq(count(said), 0)
	wow.advance(1.2)
	wow.eq(said[ready("Skull")], 1)
	wow.eq(shown[ready("Skull")], true)
	wow.eq(said[ready("Cross")], nil)
	wow.advance(10)
	wow.eq(said[ready("Cross")], 1)
	wow.eq(count(said), 2)
end)

wow.test("without a mark: told apart by their GUID; a mark put since is used", function()
	start(true, true)
	cast(A, 29051) cast(B, 29051) cast(C, 29051)
	wow.eq(left("Can't MC Understudy"), 60)
	wow.eq(left("Can't MC Understudy 2"), 60)
	wow.eq(left("Can't MC Understudy 3"), 60)
	wow.eq(m.mobTexts["Can't MC Understudy 2"], B)
	marks[B] = 1
	wow.advance(55.2)
	wow.eq(said[ready("Understudy")], 1)
	wow.eq(said[ready("Star")], 1)
	wow.eq(said[ready("Understudy 3")], 1)
	wow.advance(10)
	cast(C, 29051)
	wow.eq(left("Can't MC Understudy"), 60)
end)

wow.test("the same exhaustion seen in several ways, and told by the priest: one bar, one message", function()
	start(true, true)
	marks[A] = 8
	-- the priest first (their own fade line), then the monster
	sync(LOCKED .. " Skull")
	wow.advance(0.3)
	cast(A, 29051)
	wow.fire("AURA_CAST_ON_OTHER", 29051, A, A, 6, 77, 0, 1, 60000, 0)
	sync(EXHAUSTED .. " " .. A .. " Skull")
	wow.advance(3)
	wow.eq(bars["Can't MC Skull"].n, 1)
	wow.eq(count(bars), 1)
	-- the monster first; the priest had read another mark
	cast(B, 29051)
	wow.advance(0.5)
	sync(LOCKED .. " NoIcon")
	wow.advance(3)
	wow.eq(count(bars), 2)
	wow.eq(bars["Can't MC Understudy"].n, 1)
	wow.advance(58)
	wow.eq(said[ready("Skull")], 1)
	wow.eq(said[ready("Understudy")], 1)
end)

wow.test("what is sent: the new syncs only, never one that older versions would show twice", function()
	start(true, true)
	marks[A] = 8
	cast(A, 29051)
	cast(A, 29060, BOSS)
	wow.advance(1)
	wow.eq(table.concat(sent, "|"), EXHAUSTED .. " " .. A .. " Skull|" .. TAUNT .. " " .. A)
	-- the priest still tells the older versions
	sent = {}
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_SELF", "Mind Control fades from you.")
	wow.ok(string.find(table.concat(sent, "|"), LOCKED .. " ", 1, true), table.concat(sent, "|"))
end)

wow.test("no DLL: the sync of someone who sees it; else that of the priest, 1 s later with the right end", function()
	start(false, false)
	sync(EXHAUSTED .. " " .. A .. " Moon")
	sync(EXHAUSTED .. " " .. B .. " NoIcon")
	sync(EXHAUSTED .. " " .. C .. " NoIcon")
	wow.eq(left("Can't MC Moon"), 60)
	wow.eq(left("Can't MC Understudy"), 60)
	wow.eq(left("Can't MC Understudy 2"), 60)
	wow.advance(4)
	-- (those of an older priest, nobody with a DLL)
	sync(LOCKED .. " Square")
	sync(LOCKED .. " NoIcon")
	wow.eq(bars["Can't MC Square"], nil)
	wow.advance(1.1)
	wow.eq(left("Can't MC Square"), 59)
	wow.eq(left("Can't MC Understudy 3"), 59)
	wow.advance(54.1)
	wow.eq(said[ready("Square")], 1)
	wow.eq(said[ready("Understudy 3")], 1)
	-- a broken sync does nothing
	sync(EXHAUSTED) sync(EXHAUSTED .. " x") sync(EXHAUSTED .. " x y")
end)

wow.test("nampower without SuperWoW: the aura", function()
	start(false, true)
	wow.fire("DEBUFF_ADDED_OTHER", A, 1, 29051, 1, 60, 32, 0)
	wow.eq(left("Can't MC Understudy"), 60)
	wow.fire("DEBUFF_ADDED_OTHER", BOSS, 1, 29060, 1, 60, 32, 0)
	wow.eq(left(L["bar_taunt"]), 20)
	wow.fire("DEBUFF_ADDED_OTHER", A, 1, 29060, 1, 60, 33, 0)
	wow.eq(bars[L["bar_taunt"]].n, 1)
end)

wow.test("for the priests and the raid leader; the options", function()
	start(true, true, "WARRIOR")
	cast(A, 29051)
	wow.advance(56)
	wow.eq(shown[ready("Understudy")] or false, false)
	wow.eq(left("Can't MC Understudy"), 4)
	start(true, true, "WARRIOR", 1)
	cast(A, 29051)
	wow.advance(56)
	wow.eq(shown[ready("Understudy")], true)
	start(true, true)
	m.db.profile.mc = false
	cast(A, 29051)
	wow.eq(count(bars), 0)
	wow.advance(56)
	wow.eq(said[ready("Understudy")], 1)
	start(true, true)
	m.db.profile.ready, m.db.profile.taunt = false, false
	cast(A, 29051) cast(A, 29060, BOSS)
	wow.advance(56)
	wow.eq(count(said), 0)
	wow.eq(bars[L["bar_taunt"]], nil)
end)

wow.test("a dead Understudy: its bar goes, it is not announced", function()
	start(true, true)
	cast(A, 29051) cast(B, 29051)
	wow.advance(10)
	world[A].dead = true
	wow.fire("UNIT_DIED", A)
	wow.eq(bars["Can't MC Understudy"], nil)
	world[B].dead = true -- (nothing told)
	wow.advance(46)
	wow.eq(count(said), 0)
end)

wow.test("the end of the fight forgets them", function()
	start(true, true)
	cast(A, 29051)
	m:Disengage()
	wow.advance(60)
	wow.eq(count(said), 0)
	wow.eq(count(m.exhaustedAt), 0)
end)

wow.test("Taunt: 20 s, again from the next one; not on another monster; no alert of its own at the end", function()
	start(true, true)
	auras[BOSS] = { 29060 }
	cast(A, 29060, BOSS)
	wow.advance(0.3)
	wow.eq(left(L["bar_taunt"]), 20)
	wow.advance(12)
	cast(B, 29060, BOSS)
	wow.advance(0.3)
	wow.eq(left(L["bar_taunt"]), 20)
	wow.eq(bars[L["bar_taunt"]].n, 2)
	cast(C, 29060, A)
	cast(C, 355, BOSS)
	wow.advance(1)
	wow.eq(bars[L["bar_taunt"]].n, 2)
	wow.advance(25)
	wow.eq(count(said), 0)
	-- told at once by nampower, and not twice
	wow.fire("AURA_CAST_ON_OTHER", 29060, D, BOSS, 6, 11, 0, 0, 20000, 0)
	wow.eq(left(L["bar_taunt"]), 20)
	cast(D, 29060, BOSS)
	wow.advance(1)
	wow.eq(bars[L["bar_taunt"]].n, 3)
end)

wow.test("Taunt that fails: no bar, the running one goes on", function()
	start(true, true)
	auras[BOSS] = { 29060 }
	cast(A, 29060, BOSS)
	wow.advance(5)
	wow.fire("SPELL_MISS_OTHER", B, BOSS, 29060, 2)
	cast(B, 29060, BOSS)
	wow.advance(1)
	cast(C, 29060, BOSS)
	wow.fire("SPELL_MISS_OTHER", C, BOSS, 29060, 2)
	wow.advance(1)
	wow.eq(bars[L["bar_taunt"]].n, 1)
	-- one fails, the other does not
	wow.fire("SPELL_MISS_OTHER", C, BOSS, 29060, 2)
	cast(D, 29060, BOSS)
	wow.advance(1)
	wow.eq(bars[L["bar_taunt"]].n, 2)
	-- nothing told, but he does not have it
	auras[BOSS] = {}
	wow.advance(6)
	cast(A, 29060, BOSS)
	wow.advance(1)
	wow.eq(bars[L["bar_taunt"]].n, 2)
	-- without nampower: the line of the chat
	start(true, false)
	cast(A, 29060, BOSS)
	wow.fire("CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "Deathknight Understudy's Taunt was resisted by Instructor Razuvious.")
	wow.advance(1)
	wow.eq(bars[L["bar_taunt"]], nil)
	cast(B, 29060, BOSS)
	wow.advance(1)
	wow.eq(left(L["bar_taunt"]), 19)
end)

wow.test("Taunt without any DLL: that of a warrior, gone after 3 s, is left out", function()
	start(false, false)
	local on, off = "Instructor Razuvious is afflicted by Taunt.", "Taunt fades from Instructor Razuvious."
	local function line(text) wow.fire(text == on and "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE" or "CHAT_MSG_SPELL_AURA_GONE_OTHER", text) end
	line(on)
	wow.advance(3)
	line(off)
	wow.advance(5)
	wow.eq(bars[L["bar_taunt"]], nil)
	line(on)
	wow.advance(2)
	line(on) -- (a warrior, over it)
	wow.advance(2.2)
	wow.eq(left(L["bar_taunt"]), 16)
	line(off)
	wow.advance(3)
	wow.eq(bars[L["bar_taunt"]].n, 1)
	-- someone with a DLL tells it first
	wow.advance(20)
	line(on)
	sync(TAUNT .. " " .. A)
	wow.eq(left(L["bar_taunt"]), 20)
	wow.advance(5)
	wow.eq(bars[L["bar_taunt"]].n, 2)
end)
