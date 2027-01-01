-- From the addon folder: wowtest . tools/tests/test_grellkin_channeler.lua
-- Grellfire of the Grellkin Channelers (2.0.102): on the player, on someone else, two Channelers at once,
-- interrupted, a Channeler dead, who can interrupt and who can't, no SuperWoW. Real module, events, bars,
-- large text and big icon; only the units and the spellbook are simulated.

SUPERWOW_VERSION = "1.5"
wow.loadAddon("Raids/Karazhan")
wow.advance(20)

local GRELLFIRE, HEAL = 57089, 57090
local A, B, C = "0xF13000EF0D000001", "0xF13000EF0D000002", "0xF13000EF0D000003"
local ME, YONA = "0x0000000000000001", "0x0000000000000002"
local world, marks = {}, {}
local function U(unit) return type(unit) == "string" and world[unit] or nil end
local unitName, unitExists = UnitName, UnitExists
UnitName = function(u) if U(u) then return U(u).name end return unitName(u) end
UnitExists = function(u) if U(u) then return 1, u end return unitExists(u) end
UnitIsDead = function(u) return U(u) and U(u).dead or nil end
UnitIsPlayer = function(u) return (u == "player" or u == ME or u == YONA) and 1 or nil end
UnitClass = function() return "Warrior", "WARRIOR" end
DP_GetRaidTargets = function(out)
	for mark = 1, 8 do out[mark] = marks[mark] or false end
	return 8
end
GetRaidTargetIndex = function(u) for mark, guid in pairs(marks) do if guid == u then return mark end end end
local book = {}
GetSpellName = function(i, kind) if kind ~= "pet" and book[i] then return book[i][1], "" end end
GetSpellTexture = function(i, kind) return kind ~= "pet" and book[i] and "Interface\\Icons\\" .. book[i][2] or nil end
GetSpellCooldown = function() return 0, 0, 1 end

local KICK = { { "Pummel", "INV_Gauntlets_04" } }
local NO_KICK = { { "Battle Shout", "Ability_Warrior_BattleShout" } }

local candybar = AceLibrary("CandyBar-2.2")
BigWigsMobMarks.CanDrawInText = function() return true end
if not BigWigs:IsActive() then BigWigs:ToggleActive(true) end
local m = BigWigs:GetModule("Grellkin Channeler")
local L = AceLibrary("AceLocale-2.2"):new("BigWigsGrellkin Channeler")
local me = UnitName("player")
local YOU, ON_YONA = string.format(L["msg_grellfireYou"], 6), string.format(L["msg_grellfireOther"], "Yona")
local BAR_ME, BAR_YONA = string.format(L["bar_grellfire"], me), string.format(L["bar_grellfire"], "Yona")
local SIGN = "Interface\\Icons\\Spell_Holy_SearingLight"

local messages, sounds, sent = {}, {}, {}
local message, sound = BigWigsMessages.BigWigs_Message, BigWigsSound.BigWigs_Sound
BigWigsMessages.BigWigs_Message = function(self, text, a, b, c, broadcastOnly, e)
	if not broadcastOnly then table.insert(messages, text) end
	return message(self, text, a, b, c, broadcastOnly, e)
end
BigWigsSound.BigWigs_Sound = function(self, name) table.insert(sounds, name) return sound(self, name) end
SendAddonMessage = function(_, msg) table.insert(sent, msg) end
SendChatMessage = function(msg) table.insert(sent, msg) end

local function start(spells, superwow)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(m:ToString()) end
	for id in pairs(candybar.var.handlers) do candybar:Unregister(id) end
	SUPERWOW_VERSION = superwow ~= false and "1.5" or nil
	world = { [ME] = { name = me }, [YONA] = { name = "Yona" } }
	for _, guid in ipairs({ A, B, C }) do world[guid] = { name = "Grellkin Channeler" } end
	marks = {}
	book = spells
	m.db.profile.grellfire, m.db.profile.interrupt, m.db.profile.abilitySettings = true, true, nil
	BigWigsOnYou.db.profile.enable = true
	wow.fire("SPELLS_CHANGED")
	wow.advance(11)
	BigWigs:EnableModule(m:ToString())
	m:Engage()
	wow.advance(5)
	messages, sounds, sent = {}, {}, {}
end
local function cast(guid, target, action, time) wow.fire("UNIT_CASTEVENT", guid, target, action or "START", GRELLFIRE, time or 6000) end
local function bar(text) return candybar.var.handlers["BigWigsBar " .. text] and true or false end
local function bars()
	local n = 0
	for id in pairs(candybar.var.handlers) do if string.find(id, "^BigWigsBar ") then n = n + 1 end end
	return n
end
local function large() -- the sentence in large letters that stays, without its raid mark
	local n, text = 0, nil
	for _, row in ipairs(BigWigsOnYou.shown or {}) do n, text = n + 1, string.gsub(row.said, "|T.-|t ", "") end
	return n > 0 and text or nil
end
local function sign() return BigWigsWarningSign:GetShown() == SIGN end
local function said() return table.concat(messages, " | ") end
local function heard() return table.concat(sounds, " ") end

wow.test("on the player: large text, its sound, a bar of 6 s, no usual message; nothing is sent", function()
	start(NO_KICK)
	cast(A, ME)
	wow.eq(large(), YOU)
	wow.ok(string.find(YOU, "HIDE", 1, true), "it says what to do")
	wow.eq(said(), "") wow.eq(heard(), "OnYou")
	wow.ok(bar(BAR_ME)) wow.ok(not sign(), "can't interrupt")
	local _, time = m:BarStatus(BAR_ME)
	wow.eq(time, 6)
	wow.eq(table.getn(sent), 0)
	wow.advance(6)
	cast(A, ME, "CAST")
	wow.eq(bars(), 0)
end)

wow.test("on the player, large letters off: the usual message still tells to hide", function()
	start(NO_KICK)
	BigWigsOnYou.db.profile.enable = false
	cast(A, ME)
	wow.eq(said(), YOU) wow.eq(large(), nil)
end)

wow.test("on someone else, can't interrupt: a message without a sound and a bar", function()
	start(NO_KICK)
	cast(A, YONA)
	wow.eq(said(), ON_YONA) wow.eq(heard(), "") wow.eq(large(), nil)
	wow.ok(bar(BAR_YONA)) wow.ok(not sign())
	wow.eq(table.getn(sent), 0)
end)

wow.test("can interrupt: big icon and sound; on the player themselves: the icon, and one sound only", function()
	start(KICK)
	cast(A, YONA)
	wow.eq(said(), ON_YONA) wow.eq(heard(), "Info") wow.ok(sign())
	cast(A, YONA, "FAIL")
	wow.ok(not sign()) wow.eq(bars(), 0)
	start(KICK)
	cast(A, ME)
	wow.eq(large(), YOU) wow.eq(heard(), "OnYou") wow.ok(sign())
end)

wow.test("interrupted: all of it goes at once, the large text too", function()
	start(KICK)
	cast(A, ME)
	wow.advance(1)
	wow.eq(large(), YOU)
	cast(A, ME, "FAIL")
	wow.advance(0.5)
	wow.eq(large(), nil) wow.eq(bars(), 0) wow.ok(not sign())
end)

wow.test("two Channelers, two players: the end of one leaves the other's", function()
	start(KICK)
	marks[8], marks[7] = A, B
	wow.fire("RAID_TARGET_UPDATE")
	cast(A, ME) wow.advance(1) cast(B, YONA)
	wow.ok(bar(BAR_ME)) wow.ok(bar(BAR_YONA))
	local h = candybar.var.handlers["BigWigsBar " .. BAR_ME] -- its mark: in the text, or beside a short bar
	local side = h.frame.bwRaidMark
	wow.ok(string.find(h.text, "|T", 1, true) or side and side:IsShown() and side.mark == 8, "the mark of the Channeler")
	cast(B, YONA, "FAIL")
	wow.advance(0.5)
	wow.ok(bar(BAR_ME)) wow.ok(not bar(BAR_YONA)) wow.ok(sign()) wow.eq(large(), YOU)
	cast(A, ME, "FAIL")
	wow.advance(0.5)
	wow.eq(bars(), 0) wow.ok(not sign()) wow.eq(large(), nil)
end)

wow.test("two Channelers on the same player: a bar each", function()
	start(NO_KICK)
	cast(A, ME) wow.advance(1) cast(B, ME)
	wow.ok(bar(BAR_ME)) wow.ok(bar(BAR_ME .. " 2"))
	cast(A, ME, "FAIL")
	wow.advance(0.5)
	wow.ok(not bar(BAR_ME)) wow.ok(bar(BAR_ME .. " 2")) wow.eq(large(), YOU, "the other is still on them")
	cast(C, ME)
	wow.ok(bar(BAR_ME), "the free one again")
	cast(B, ME, "FAIL") cast(C, ME, "FAIL")
	wow.advance(0.5)
	wow.eq(bars(), 0) wow.eq(large(), nil)
end)

wow.test("two marked Channelers on the player: the large text of the interrupted one goes, the other stays", function()
	start(NO_KICK)
	marks[8], marks[7] = A, B
	wow.fire("RAID_TARGET_UPDATE")
	cast(A, ME) cast(B, ME)
	wow.eq(table.getn(BigWigsOnYou.shown), 2)
	local second = BigWigsOnYou.shown[1].said
	cast(A, ME, "FAIL")
	wow.advance(0.5)
	wow.eq(table.getn(BigWigsOnYou.shown), 1) wow.eq(BigWigsOnYou.shown[1].said, second)
end)

wow.test("a Channeler dies without a FAIL: its bar goes, not the other's", function()
	start(KICK)
	cast(A, ME) cast(B, YONA)
	world[A].dead = 1
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Grellkin Channeler dies.")
	wow.advance(0.3)
	wow.ok(not bar(BAR_ME)) wow.ok(bar(BAR_YONA)) wow.ok(sign())
	wow.advance(0.6)
	wow.eq(large(), nil)
end)

wow.test("the end of the fight takes all of it off", function()
	start(KICK)
	cast(A, ME) cast(B, YONA)
	m:Disengage()
	wow.advance(0.5)
	wow.eq(bars(), 0) wow.ok(not sign()) wow.eq(large(), nil)
end)

wow.test("its end not seen: the next cast of the same Channeler takes its place", function()
	start(NO_KICK)
	cast(A, YONA) wow.advance(12) cast(A, ME)
	wow.eq(bars(), 1) wow.ok(bar(BAR_ME))
end)

wow.test("slowed by Curse of Tongues: the length of the real cast", function()
	start(NO_KICK)
	cast(A, YONA, "START", 7500)
	local _, time = m:BarStatus(BAR_YONA)
	wow.eq(time, 7.5)
end)

wow.test("other casts, a player the client does not know", function()
	start(KICK)
	wow.fire("UNIT_CASTEVENT", A, B, "START", HEAL, 2500)
	wow.eq(said() .. heard(), "") wow.eq(bars(), 0)
	cast(A, "0x0000000000000009")
	wow.eq(said(), L["msg_grellfireUnknown"]) wow.ok(bar(L["bar_grellfireUnknown"]))
	wow.eq(large(), nil, "not told to be on them") wow.eq(heard(), "Info")
end)

wow.test("the options: each alone, and only when it is on me", function()
	start(KICK)
	m.db.profile.grellfire = false
	cast(A, ME)
	wow.eq(large(), nil) wow.eq(bars(), 0) wow.eq(heard(), "Info") wow.ok(sign())
	start(KICK)
	m.db.profile.interrupt = false
	cast(A, YONA)
	wow.eq(said(), ON_YONA) wow.eq(heard(), "") wow.ok(not sign())
	start(NO_KICK)
	BigWigs:SetAbilitySetting(m, "grellfire", "me", true)
	cast(A, YONA)
	wow.eq(said(), "") wow.ok(bar(BAR_YONA))
	cast(B, ME)
	wow.eq(large(), YOU)
end)

wow.test("without SuperWoW: the line of the chat, without a name", function()
	start(KICK, false)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Grellkin Channeler begins to cast Grellfire.")
	wow.eq(said(), L["msg_grellfireUnknown"]) wow.ok(bar(L["bar_grellfireUnknown"])) wow.ok(sign())
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Grellkin Channeler dies.")
	wow.advance(0.3)
	start(NO_KICK)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Grellkin Channeler begins to cast Grellfire.")
	wow.eq(said(), "", "with SuperWoW the event tells it")
end)
