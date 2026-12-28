-- From the addon folder: wowtest --pre tools/tests/pre_superwow_full.lua . Raids/KarazhanUpper tools/tests/test_ley_beam.lua
-- Incantagos' Guided Ley-Beam (2.0.92, issue #56), with the events and the lines read in game on 2026-12-27: told
-- as it starts, once, for the player it is for; who walks into it afterwards is not another one.

wow.advance(20)
local BOSS = "0xF130000000000001"
local group = { "Tester", "Alice", "Bob" }
UnitName = function(u)
	u = string.lower(u or "")
	if u == "player" or u == "0xme" then return "Tester" end
	if u == "0xalice" then return "Alice" end
	if u == string.lower(BOSS) then return "Ley-Watcher Incantagos" end
	local _, _, n = string.find(u, "^raid(%d+)$")
	return n and group[tonumber(n)] or nil
end
UnitExists = function(u) if UnitName(u) then return 1 end end
UnitAffectingCombat = function() return 1 end
UnitIsDeadOrGhost = function() end
GetNumRaidMembers = function() return 3 end
GetRealZoneText = function() return "Tower of Karazhan" end
BigWigs:ToggleActive(true)

local m = BigWigs:GetModule("Ley-Watcher Incantagos")
local L = AceLibrary("AceLocale-2.2"):new("BigWigsLey-Watcher Incantagos")
local BAR = ": " .. L["beam_name"]
local log, said = {}, {}
local real = BigWigs.SendChat
BigWigs.SendChat = function(self, text) table.insert(said, text) end
local listener = AceLibrary("AceAddon-2.0"):new("AceEvent-2.0")
local function note(event, f) listener:RegisterEvent(event, function(a, b, c, d, e) local s = f(a, b, c, d, e) if s then table.insert(log, s) end end) end
note("BigWigs_StartBar", function(_, text, time) return string.find(text, BAR, 1, true) and "bar " .. text .. " " .. time end)
note("BigWigs_OnYouText", function(text) return "you " .. text end)
note("BigWigs_Message", function(text, _, _, _, others) return not others and "message " .. text end)
note("BigWigs_ShowWarningSign", function(_, _, _, text) return "sign " .. tostring(text) end)

local function start()
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(m:ToString()) end
	wow.advance(12)
	m.db.profile.proximity = false
	BigWigs:EnableModule(m:ToString())
	m:Engage()
	m.db.profile.beam = true
	log, said = {}, {}
end
local function cast(on, event, spell) wow.fire("UNIT_CASTEVENT", BOSS, on, event or "CHANNEL", spell or 51182, 10000) end
local function line(who, event)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_" .. (event or who and "FRIENDLYPLAYER" or "SELF") .. "_DAMAGE", (who and who .. " is" or "You are") .. " afflicted by Guided Ley-Beam.")
end
local function is(...) wow.eq(table.concat(log, "\n"), table.concat(arg, "\n")) log = {} end
local YOU = "you " .. L["msg_leyBeamYou"]
local ALICE = "message " .. string.format(L["msg_leyBeam"], "Alice")
local IN = "sign " .. L["warningSign_beam"]

for _, how in ipairs({ "cast", "line" }) do
	local byLine = how == "line"
	local function beam(who)
		if not byLine then cast(who and "0x" .. who or "0xme") end
		wow.advance(0.03, 0.03)
		line(who)
		wow.advance(0.6)
	end

	wow.test("on me, by the " .. how .. ": large, at once, 10 s, said once, without the other sign", function()
		start()
		beam()
		is(YOU, "sign nil", "bar Tester" .. BAR .. " 10")
		wow.eq(table.concat(said, "|"), L["msg_leyBeamSay"])
		-- out, then in again: move, but it is not another beam
		wow.advance(4)
		line()
		is(IN)
		-- the next one, 11.4 s after the first in game
		wow.advance(6.4)
		beam()
		is(YOU, "sign nil", "bar Tester" .. BAR .. " 10")
		wow.eq(table.getn(said), 2)
	end)

	wow.test("on someone else, by the " .. how .. ": a usual message; who walks in is not a new one", function()
		start()
		beam("Alice")
		is(ALICE, "bar Alice" .. BAR .. " 10")
		wow.advance(3)
		line("Bob")
		line("Bob", "PARTY")
		wow.advance(1)
		is()
		line()
		is(IN)
		wow.eq(table.getn(said), 0, "I say nothing")
	end)
end

wow.test("both of us under it as it starts, no cast seen: one alert, and I am told to move", function()
	start()
	line("Alice")
	line()
	line("Bob")
	wow.advance(1)
	is(ALICE, "bar Alice" .. BAR .. " 10", IN)
	wow.eq(table.getn(said), 0)
end)

wow.test("the line first, the cast of someone else right after: the cast is right", function()
	start()
	line("Bob")
	cast("0xalice")
	wow.advance(1)
	is(ALICE, "bar Alice" .. BAR .. " 10")
end)

wow.test("told by another raider, too far for me: the same alert; told twice, once", function()
	start()
	local sync = "IncantagosLeyBeam" .. m.revision
	wow.fire("CHAT_MSG_ADDON", "BigWigs", sync .. " Alice", "RAID", "Alice")
	wow.advance(3)
	wow.fire("CHAT_MSG_ADDON", "BigWigs", sync .. " Bob", "RAID", "Bob")
	is(ALICE, "bar Alice" .. BAR .. " 10")
end)

wow.test("not for this: a pet, the channel on the Affinity, the end of the cast, the damage", function()
	start()
	line("Cat")
	cast(BOSS)
	cast("0xalice", "CAST")
	cast("0xalice", "CHANNEL", 51187)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You suffer 3000 Arcane damage from Ley-Watcher Incantagos's Guided Ley-Beam.")
	wow.advance(1)
	is()
end)

wow.test("turned off: nothing at all", function()
	start()
	m.db.profile.beam = false
	cast("0xme")
	line()
	wow.advance(3)
	line()
	is()
	wow.eq(table.getn(said), 0)
	m.db.profile.beam = true
end)
BigWigs.SendChat = real
wow.done()
