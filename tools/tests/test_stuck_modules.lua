-- From the addon folder: wowtest . Raids/MC Raids/AQ20 Raids/AQ40 Raids/ZG Raids/Naxxramas Raids/BWL Raids/UBRS tools/tests/test_stuck_modules.lua
-- Modules that ended too early or never (2.0.70): packs whose first death turned the module off,
-- the Twin Golems without a victory, Skeram and Solakar still engaged after a wipe, Razorgore's
-- lost orb told again every second with the "orb" option off.

wow.advance(30)
local units, combat, zone = {}, true, "Molten Core"
local function low(u) return string.lower(type(u) == "string" and u or "") end
UnitName = function(u)
	u = low(u)
	if u == "player" then return "Leader" end
	local _, _, n = string.find(u, "^raid(%d+)$")
	if n then return "P" .. n end
	return units[u]
end
UnitExists = function(u) return UnitName(u) and 1 end
UnitIsDead = function() end
UnitIsCorpse = function() end
UnitIsDeadOrGhost = function() end
UnitPlayerControlled = function() end
UnitAffectingCombat = function() return combat and 1 or nil end
UnitCanAttack = function() return 1 end
UnitIsPlayer = function(u) return string.find(low(u), "^raid%d+$") and 1 end
UnitHealth = function() return 50 end
UnitHealthMax = function() return 100 end
GetNumRaidMembers = function() return 3 end
GetRaidRosterInfo = function(i) return "P" .. i, 0, 1, 60, "Warrior", "WARRIOR", "" end
GetRealZoneText = function() return zone end
GetZoneText = GetRealZoneText
local sent = {}
SendAddonMessage = function(_, msg) sent[msg] = (sent[msg] or 0) + 1 end
BigWigs:ToggleActive(true)
wow.advance(1)

local function start(name)
	wow.advance(20) -- (the throttles of the test before)
	local m = BigWigs:GetModule(name)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(m:ToString()) end
	BigWigs:EnableModule(m:ToString())
	combat = true
	m:Engage()
	wow.ok(m.engaged, name .. " engaged")
	return m
end
local function dies(mob)
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", mob .. " dies.")
	wow.advance(2)
end

for _, name in ipairs({ "Ancient Core Hound", "Firelord", "Lava Surger", "Anubisath Guardian", "Flesh Hunter",
	"Living Monstrosity", "Gurubashi Berserker" }) do
	local mob = name
	wow.test(mob .. ": the module lasts until the last one of the pack", function()
		local m = start(mob)
		units.target = mob
		dies(mob)
		wow.ok(BigWigs:IsModuleActive(m), "another one fights")
		units.target = nil
		dies(mob)
		wow.ok(not BigWigs:IsModuleActive(m), "the last one is dead")
	end)
end

wow.test("Twin Golems: the second death is the victory", function()
	local m = start("Twin Golems")
	local victories = 0
	local real = m.Victory
	m.Victory = function(self) victories = victories + 1 return real(self) end
	units.target = "Basalthar"
	dies("Smoldaris")
	wow.eq(victories, 0)
	wow.ok(m.engaged, "still engaged")
	units.target = nil
	dies("Basalthar")
	wow.eq(victories, 1)
	m.Victory = nil
end)

wow.test("Skeram: a wipe resets the module", function()
	zone = "Ahn'Qiraj"
	local m = start("The Prophet Skeram")
	combat = false
	wow.fire("PLAYER_REGEN_ENABLED")
	wow.advance(20)
	wow.ok(not m.engaged, "no longer engaged")
end)

wow.test("Solakar: the yell of the next try starts the waves again", function()
	zone = "Blackrock Spire"
	local YELL = "Intruders are destroying our eggs!  Stop!!"
	local m = start("Solakar Flamewreath")
	local engages = 0
	local real = m.OnEngage
	m.OnEngage = function(self) engages = engages + 1 return real(self) end
	-- out of combat between two waves: the event goes on
	combat = false
	wow.fire("PLAYER_REGEN_ENABLED")
	wow.advance(20)
	wow.ok(m.engaged, "still engaged between two waves")
	wow.fire("CHAT_MSG_MONSTER_YELL", YELL, "Rookery Hatcher")
	wow.advance(1)
	wow.eq(engages, 1)
	wow.ok(m.engaged, "engaged again")
	-- the yell that comes just after another raider's sync: nothing starts twice
	wow.fire("CHAT_MSG_MONSTER_YELL", YELL, "Rookery Hatcher")
	wow.advance(1)
	wow.eq(engages, 1)
	m.OnEngage = nil
	BigWigs:DisableModule(m:ToString())
end)

for _, on in ipairs({ true, false }) do
	local option = on
	wow.test("Razorgore: a lost orb is told once, option " .. (option and "on" or "off"), function()
		zone = "Blackwing Lair"
		local m = start("Razorgore the Untamed")
		local shown = 0
		m.Message = function(_, text) if text == "Razorgore is loose!" then shown = shown + 1 end end
		m.db.profile.orb = option
		units.raidpet1 = "Razorgore the Untamed"
		wow.advance(3)
		units.raidpet1 = nil
		sent = {}
		wow.advance(20)
		wow.eq(sent["RazorgoreOrbStop230141 P1"], 1)
		-- the next controller is seen
		sent = {}
		units.raidpet2 = "Razorgore the Untamed"
		wow.advance(3)
		wow.eq(sent["RazorgoreOrbStart230141 P2"], 1)
		units.raidpet2 = nil
		if not option then wow.eq(shown, 0) end
		m.Message = nil
		m.db.profile.orb = true
		BigWigs:DisableModule(m:ToString())
	end)
end
