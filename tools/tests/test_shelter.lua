-- From the addon folder:  wowtest . Raids/BWL tools/tests/test_shelter.lua
-- Plugins/Shelter.lua and Chromaggus's sign during the breaths: sheltered, exposed, at the
-- edge of a wall, unknown line of sight, no DLL or an old one, wipe, boss and player death.

local BOSS = "0xF1300036C4000001"
local sign = {} -- what is on the screen
local bossAlive, playerDead, inRange = true, false, true
local me = { x = 0, y = -20 }

-- a wall along y = 0 from x = 5 to x = 60; the boss is at (30, 20)
local function seen(x1, y1, x2, y2)
	if (y1 > 0) == (y2 > 0) then return true end
	local x = x1 + (x2 - x1) * (0 - y1) / (y2 - y1)
	return x < 5 or x > 60
end
local function fullDLL()
	DP_UnitWorldPosition = function(u)
		if u == "player" then return me.x, me.y, 0, 0, 0.4, 2.4 end
		if u == BOSS and inRange then return 30, 20, 0, 0, 1, 6.2 end
	end
	DP_LineOfSight = function(x1, y1, z1, x2, y2, z2) return seen(x1, y1, x2, y2), 1 end
	DP_UnitLineOfSight = function(a, b)
		if a ~= BOSS or b ~= "player" or not inRange then return nil, "no unit" end
		return seen(30, 20, me.x, me.y), 1
	end
end
BigWigsAreas.FindNearbyCreature = function() return bossAlive and BOSS or nil end
UnitIsDeadOrGhost = function(u) return u == "player" and playerDead and 1 or nil end

local m = BigWigs:GetModule("Chromaggus")
wow.ok(m, "module Chromaggus")
local L = AceLibrary("AceLocale-2.2"):new("BigWigsChromaggus")
local show, hide = m.WarningSign, m.RemoveWarningSign
m.WarningSign = function(self, icon, dur, force, text)
	sign = { icon = icon, text = text, force = force }
	return show(self, icon, dur, force, text)
end
m.RemoveWarningSign = function(self, icon, force)
	if force or icon == sign.icon then sign = {} end
	return hide(self, icon, force)
end

local function at(x, y) me.x, me.y = x, y end
local HIDDEN, EXPOSED = { 30, -20 }, { -30, -20 }
local function start(breath)
	bossAlive, playerDead, inRange = true, false, true
	fullDLL()
	BigWigs:EnableModule("Chromaggus")
	m.db.profile.breath, m.db.profile.shelter = true, true
	if not m.engaged then m:Engage() end
	sign = {}
	m:BigWigs_RecvSync("ChromaggusBreath2" .. m.revision, breath or "Incinerate", "Tester")
end
local function stop() m:Disengage() wow.ok(not m.shelterWatch, "watch ended") wow.eq(sign.text, nil) end

wow.test("exposed at once, sheltered after two checks, live, gone after the cast", function()
	at(unpack(EXPOSED)) start()
	wow.eq(sign.text, L["sign_exposed"]) wow.eq(sign.icon, "spell_fire_flameshock")
	wow.ok(not sign.force, "never forced: TRANQ NOW! stays on top")
	at(unpack(HIDDEN)) wow.advance(0.25)
	wow.eq(sign.text, L["sign_exposed"], "one hidden check is not enough")
	wow.advance(0.25)
	wow.eq(sign.text, L["sign_sheltered"])
	at(unpack(EXPOSED)) wow.advance(0.25)
	wow.eq(sign.text, L["sign_exposed"])
	wow.advance(1.6)
	wow.eq(sign.text, nil) wow.ok(not m.shelterWatch)
	stop()
end)

wow.test("at the edge of the wall: exposed, not sheltered", function()
	-- the shadow at y = -20 starts at x = -20; the line from the boss is slanted there
	at(-19.5, -20) fullDLL()
	wow.eq(DP_UnitLineOfSight(BOSS, "player"), false)
	wow.eq(BigWigsShelter:IsSheltered(BOSS), false)
	at(-15, -20) wow.eq(BigWigsShelter:IsSheltered(BOSS), true)
	at(-19.5, -20) start() wow.advance(0.6)
	wow.eq(sign.text, L["sign_exposed"]) stop()
end)

wow.test("unknown line of sight: nothing shown, and an earlier sign goes", function()
	at(unpack(HIDDEN)) start() wow.advance(0.5)
	wow.eq(sign.text, L["sign_sheltered"])
	inRange = false wow.advance(0.25) wow.eq(sign.text, nil)
	inRange = true wow.advance(0.25) wow.ok(sign.text ~= L["sign_sheltered"], "two checks again")
	DP_LineOfSight = function() return nil, "too long" end
	wow.advance(0.3) wow.eq(sign.text, nil)
	DP_LineOfSight = function() error("boom") end
	wow.advance(0.3) wow.eq(sign.text, nil)
	DP_UnitLineOfSight = function() error("boom") end
	wow.advance(0.3) wow.eq(sign.text, nil)
	stop()
	at(unpack(HIDDEN)) start() DP_UnitWorldPosition = function() end
	wow.advance(0.5) wow.eq(sign.text, nil) stop()
end)

wow.test("no DLL, or one before 1.1: the cast message as before, no sign, no error", function()
	for _, case in ipairs({ "none", "old" }) do
		bossAlive, playerDead = true, false
		fullDLL() BigWigs:EnableModule("Chromaggus") m.db.profile.breath, m.db.profile.shelter = true, true
		if not m.engaged then m:Engage() end
		sign = {}
		DP_UnitLineOfSight, DP_LineOfSight = nil, nil
		if case == "none" then DP_UnitWorldPosition = nil end
		local msg, bar
		m.Message = function(self, t) msg = t end
		m.Bar = function(self, t) bar = t end
		wow.eq(BigWigsShelter:IsSheltered(BOSS), nil)
		m:BigWigs_RecvSync("ChromaggusBreath2" .. m.revision, "Incinerate", "Tester")
		wow.advance(1)
		m.Message, m.Bar = nil, nil
		wow.ok(msg and string.find(msg, "^" .. L["msg_breathCast"]), case .. ": message " .. tostring(msg))
		wow.ok(bar and string.find(bar, "^" .. L["bar_breathCast"]), case .. ": bar " .. tostring(bar))
		wow.eq(sign.text, nil) wow.ok(not m.shelterWatch) stop()
	end
end)

wow.test("wipe, boss death and player death take it off", function()
	at(unpack(HIDDEN)) start() wow.advance(0.5) wow.eq(sign.text, L["sign_sheltered"])
	m:Disengage() wow.eq(sign.text, nil)
	wow.advance(0.5) wow.eq(sign.text, nil, "no check left")

	at(unpack(EXPOSED)) start() wow.eq(sign.text, L["sign_exposed"])
	bossAlive = false m:Victory() wow.eq(sign.text, nil) wow.advance(0.5) wow.eq(sign.text, nil)

	at(unpack(EXPOSED)) start() playerDead = true wow.advance(0.25)
	wow.eq(sign.text, nil) wow.ok(not m.shelterWatch) stop()
end)

wow.test("Time Lapse: only the sheltered see it", function()
	at(unpack(EXPOSED)) start("Time Lapse") wow.advance(0.5) wow.eq(sign.text, nil)
	at(unpack(HIDDEN)) wow.advance(0.5) wow.eq(sign.text, L["sign_sheltered"]) stop()
end)

wow.test("options: shelter off, or breaths off and shelter on", function()
	at(unpack(EXPOSED)) start() stop()
	BigWigs:EnableModule("Chromaggus") m:Engage()
	m.db.profile.shelter = false sign = {}
	m:BigWigs_RecvSync("ChromaggusBreath2" .. m.revision, "Frost Burn", "Tester")
	wow.eq(sign.text, nil)
	m.db.profile.shelter, m.db.profile.breath = true, false
	m:BigWigs_RecvSync("ChromaggusBreath2" .. m.revision, "Frost Burn", "Tester")
	wow.eq(sign.text, L["sign_exposed"]) wow.eq(sign.icon, "spell_frost_chillingblast")
	m.db.profile.breath = true stop()
end)

wow.test("every breath has its icon", function()
	for _, b in ipairs({ "Corrosive Acid", "Frost Burn", "Ignite Flesh", "Incinerate" }) do
		at(unpack(EXPOSED)) start(b) wow.ok(sign.icon ~= "INV_Misc_QuestionMark", b) stop()
	end
end)
