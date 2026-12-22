-- From the addon folder: wowtest . Raids/Karazhan Raids/Onyxia tools/tests/test_light_events.lua
-- Work left out of the events of a raid (2.0.70): what is shown must be the same as before.

wow.advance(6)
local CLASS = { "WARRIOR", "MAGE", "PRIEST", "ROGUE" }
local lookups = 0
local onyxiaSeen = false
local ONYXIA = "0xF1300027C800B9D4"
local function number(u) local _, _, n = string.find(u or "", "^raid(%d+)$") return tonumber(n) end
UnitName = function(u)
	lookups = lookups + 1
	if u == ONYXIA then return onyxiaSeen and "Onyxia" or nil end
	if u == "player" then return "Player1" end
	return number(u) and "Player" .. number(u) or nil
end
UnitClass = function(u) local c = CLASS[math.mod(number(u) or 0, 4) + 1] return c, c end
UnitExists = function(u)
	if u == ONYXIA then if onyxiaSeen then return 1, ONYXIA end return end
	if UnitName(u) then return 1, "0x00000000000000" .. string.format("%02d", number(u) or 1) end
end
UnitIsDeadOrGhost = function() end
UnitIsDead = function() end
UnitIsPlayer = function(u) return (u == "player" or number(u)) and 1 end
UnitIsFriend = function(_, u) return u ~= ONYXIA and 1 or nil end
GetNumRaidMembers = function() return 40 end
GetRaidRosterInfo = function(i) return "Player" .. i, 0, math.floor((i - 1) / 5) + 1, 60, "Warrior", "WARRIOR", "" end
local zone = "Tower of Karazhan"
GetRealZoneText = function() return zone end
GetZoneText = GetRealZoneText
BigWigs:ToggleActive(true)
wow.advance(1)

local AE = AceLibrary("AceEvent-2.0")
local function listened(event) return AE.registry[event] and next(AE.registry[event]) and true or false end

wow.test("UNIT_AURA is received only while Zombie Food is ticked", function()
	local on = BigWigsZombieFood.consoleOptions.args.on
	wow.eq(on.get(), false)
	wow.eq(listened("UNIT_AURA"), false, "unticked")
	wow.fire("PLAYER_TARGET_CHANGED")
	wow.fire("PLAYER_AURAS_CHANGED")
	wow.eq(listened("UNIT_AURA"), false, "still not")
	on.set(true)
	wow.eq(listened("UNIT_AURA") and listened("UNIT_AURASTATE"), true, "ticked")
	local said, m, dazed = {}, BigWigs:GetModule("Clawlord Howlfang"), nil
	BigWigs:EnableModule("Clawlord Howlfang")
	local trigger = BigWigsZombieFood.TriggerEvent
	BigWigsZombieFood.TriggerEvent = function(self, event, text) if event == "BigWigs_Message" then table.insert(said, text) end end
	UnitDebuff = function(u, i) if u == "raid7" and i == 1 and dazed then return "Interface\\Icons\\Spell_Frost_Stun", 1 end end
	AceLibrary("Gratuity-2.0").SetUnitDebuff = function() end
	local line = AceLibrary("Gratuity-2.0").GetLine
	AceLibrary("Gratuity-2.0").GetLine = function() return "Dazed" end
	wow.fire("UNIT_AURA", "raid7")
	wow.eq(table.getn(said), 0)
	dazed = true
	wow.fire("UNIT_AURA", "raid7")
	wow.eq(table.getn(said), 1)
	wow.ok(string.find(said[1], "Player7"), said[1])
	BigWigsZombieFood.TriggerEvent, AceLibrary("Gratuity-2.0").GetLine = trigger, line
	on.set(false)
	wow.fire("UNIT_AURA", "raid7")
	wow.eq(listened("UNIT_AURA"), false, "unticked again")
	BigWigs:DisableModule("Clawlord Howlfang")
end)

wow.test("another addon that listens to the library gets its events again", function()
	local other, got = {}, 0
	AE:embed(other)
	other.Gained = function() got = got + 1 end
	other:RegisterEvent("SpecialEvents_UnitDebuffGained", "Gained")
	wow.fire("PLAYER_TARGET_CHANGED")
	wow.eq(listened("UNIT_AURA"), true)
	other:UnregisterEvent("SpecialEvents_UnitDebuffGained")
	wow.fire("PLAYER_TARGET_CHANGED")
	wow.eq(listened("UNIT_AURA"), false)
end)

wow.test("Proximity: five players, then five, no more; in their class color", function()
	local near = 0
	DP_ScanPlayers = function(out)
		for i = 1, near do
			out[i] = out[i] or {}
			out[i].name, out[i].dist, out[i].reach, out[i].dead = "Player" .. (i + 1), 8, 3, false
		end
		return near
	end
	local texts = {}
	BigWigsProximity:BigWigs_ShowProximity({ ToString = function() return "x" end, proximityYards = 15, db = { profile = { proximity = true } } })
	local function shown(n)
		near = n
		wow.advance(0.3)
		return BigWigsProximityAnchor.text:GetText() or "", BigWigsProximityAnchor.text2:GetText() or ""
	end
	local function lines(s) local n = 0 for _ in string.gfind(s, "Player%d+") do n = n + 1 end return n end
	for _, c in ipairs({ { 0, 0, 0 }, { 3, 3, 0 }, { 5, 5, 0 }, { 7, 5, 2 }, { 25, 5, 5 }, { 1, 1, 0 }, { 0, 0, 0 } }) do
		local a, b = shown(c[1])
		wow.eq(lines(a) .. "+" .. lines(b), c[2] .. "+" .. c[3], c[1] .. " close")
		wow.eq(BigWigsProximity:PlayerCanChain() and true or false, c[1] > 0)
		local _, breaks = string.gsub(a, "\n", "")
		wow.eq(breaks, math.max(c[2] - 1, 0), "one line each")
		if c[1] > 0 then
			local color = RAID_CLASS_COLORS[CLASS[3]] -- Player2, raid2
			local want = string.format("|cff%02x%02x%02x Player2|r", color.r * 255, color.g * 255, color.b * 255)
			wow.eq(string.sub(a, 1, string.len(want)), want)
			wow.ok(string.find(a, "G1", 1, true), a)
		end
	end
	BigWigsProximity:BigWigs_HideProximity()
	DP_ScanPlayers = nil
end)

wow.test("Howlfang: one bar per player, the one of their last stack", function()
	local m = BigWigs:GetModule("Clawlord Howlfang")
	for _, k in ipairs(m.toggleoptions) do if type(k) == "string" then m.db.profile[k] = true end end
	BigWigs:EnableModule("Clawlord Howlfang")
	m:Engage()
	local function bars(player)
		local n, last = 0, nil
		for id, bar in pairs(AceLibrary("CandyBar-2.2").var.handlers) do
			if string.find(id, player .. " %d+%% reduced") and bar.running then n, last = n + 1, id end
		end
		return n, last
	end
	for i = 1, 4 do m:TerrifyingPresence("Player3 " .. i) end
	m:TerrifyingPresence("Player4 9")
	local n, last = bars("Player3")
	wow.eq(n, 1)
	wow.ok(string.find(last, "Player3 20%%"), last)
	wow.eq(bars("Player4"), 1)
	BigWigs:DisableModule("Clawlord Howlfang")
end)

wow.test("Onyxia flying, targeted by no one: her breath is watched without reading 80 names each time", function()
	zone, onyxiaSeen = "Onyxia's Lair", true
	local bands = 0
	DP_GetModelStats = function() return { scanVersion = 2, groundShapesFreed = 0 } end
	DP_SpawnModel = function() end
	DP_ShapeModelPath = function() end
	DP_AttachModel = function() end
	DP_RemoveModel = function() bands = bands - 1 return 1 end
	DP_SpawnGroundShape = function(spec) bands = bands + 1 return bands + 100 end
	DP_ScanAreaEffects = function() return 0 end
	DP_GetAreaEffects = function() return {} end
	DP_GetNearbyCreatures = function() return { ONYXIA } end
	DP_UnitWorldPosition = function(u) if u == ONYXIA and onyxiaSeen then return 22.9, -217.2, -65 end end
	BigWigs:EnableModule("Onyxia")
	wow.advance(3)
	wow.ok(bands > 0, "the faint band is drawn")
	lookups = 0
	wow.advance(5)
	print("UnitName per second: " .. lookups / 5)
	wow.ok(lookups / 5 < 150, lookups / 5 .. " names read per second")
	onyxiaSeen = false -- gone, then back (found by name again)
	wow.advance(2)
	onyxiaSeen = true
	wow.advance(3)
	lookups = 0
	wow.advance(5)
	wow.ok(lookups / 5 < 150, lookups / 5 .. " names read per second once she is back")
end)
