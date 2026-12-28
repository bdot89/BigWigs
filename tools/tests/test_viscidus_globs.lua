-- From the addon folder: wowtest . Raids/AQ40 tools/tests/test_viscidus_globs.lua
-- Viscidus makes one glob for each whole 5% of the health he has when he explodes (2.0.92): boss_viscidus.cpp,
-- uint32(GetHealthPercent() / 5). In game on 2026-12-27: 43.7%, 8 globs.

wow.advance(20)
local VISC = "0xF130003BC300A000"
local boss
UnitName = function(u) if u == "player" then return "Tester" end if boss and (u == "target" or u == VISC) then return "Viscidus" end end
UnitExists = function(u) if UnitName(u) then return 1 end end
UnitGUID = function(u) if u == "target" and boss then return VISC end end
UnitHealth = function() return boss and boss.hp or 0 end
UnitHealthMax = function() return boss and boss.max or 0 end
UnitIsDead = function() return boss and boss.dead and 1 or nil end
-- without ClassicAPI his health is read every half second
if wow.vanilla then for _, f in ipairs(wow.frames) do f.RegisterGUIDEvent = false end end
local m = BigWigs:GetModule("Viscidus")
local GLOBS = AceLibrary("AceLocale-2.2"):new("BigWigsViscidus")["bar_glob"]
local bar
local spy = {}
AceLibrary("AceEvent-2.0"):embed(spy)
spy:RegisterEvent("BigWigs_StartCounterBar", function(_, text, max) if text == GLOBS then bar = { max = max } end end)
spy:RegisterEvent("BigWigs_StopCounterBar", function(_, text) if text == GLOBS then bar = nil end end)
spy:RegisterEvent("BigWigs_SetCounterBar", function(_, text, n) if text == GLOBS and bar then bar.dead = n end end)

local function engage(hp, max)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(m:ToString()) end
	boss = hp and { hp = hp, max = max or 100 } or nil
	bar = nil
	BigWigs:ToggleActive(true)
	BigWigs:EnableModule(m:ToString())
	m:Engage()
	wow.advance(1)
end
local function health(hp, dead)
	boss.hp, boss.dead = hp, dead
	if wow.fireGUID then wow.fireGUID("UNIT_HEALTH", VISC) end
	wow.advance(1)
end
local function sync(name) m:BigWigs_RecvSync("Viscidus" .. name .. m.revision) end
local function freeze(hp)
	sync("Slow")
	sync("Frozen")
	if boss and hp then health(hp) end
	wow.advance(1)
	sync("Shatter")
end
local function explode()
	if boss then health(0, true) end -- (what the client says of him in game)
	wow.advance(0.5)
	m:Appears("0x1", "Glob of Viscidus")
end
local function dies(n) for _ = 1, n do wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Glob of Viscidus dies.") end end

wow.test("one glob for each whole 5% left", function()
	for _, c in ipairs({ { 100, 20 }, { 99, 19 }, { 95, 19 }, { 94, 18 }, { 50, 10 }, { 49, 9 }, { 10, 2 }, { 9, 1 }, { 5, 1 } }) do
		engage(100)
		freeze(c[1])
		explode()
		wow.eq(bar and bar.max, c[2], c[1] .. "%")
	end
	engage(1998600, 1998600)
	freeze(873500)
	explode()
	wow.eq(bar.max, 8, "his real health, 43.7%")
end)

wow.test("the next explosion counts again, from the health he has then", function()
	engage(97)
	freeze()
	explode()
	wow.eq(bar.max, 19)
	dies(9)
	wow.eq(bar.max, 19); wow.eq(bar.dead, 9)
	health(52)
	wow.advance(1)
	m:Appears("0x2", "Viscidus")
	wow.eq(bar, nil)
	wow.advance(5)
	freeze(47)
	explode()
	wow.eq(bar.max, 9)
	wow.eq(bar.dead, 0)
end)

wow.test("a glob dead before one is seen does not lower the count", function()
	engage(97)
	freeze()
	health(0, true)
	wow.advance(0.5)
	dies(2)
	health(87)
	wow.advance(1)
	m:Appears("0x3", "Glob of Viscidus")
	wow.eq(bar.max, 19); wow.eq(bar.dead, 2)
end)

wow.test("his health never seen: 18, as before; lost for a while: the last one seen", function()
	engage(nil)
	freeze()
	explode()
	wow.eq(bar.max, 18)
	engage(72)
	boss = nil
	wow.advance(2)
	freeze()
	explode()
	wow.eq(bar.max, 14)
	-- another fight does not keep it
	engage(nil)
	freeze()
	explode()
	wow.eq(bar.max, 18)
	BigWigs:DisableModule(m:ToString())
end)
wow.done()
