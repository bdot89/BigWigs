-- From the addon folder: wowtest . Raids/BWL tools/tests/test_wyrmguard_bars.lua
-- Death Talon Wyrmguard and Overseer (2.0.93): the vulnerability of each is remembered as soon as it is
-- known, and has a bar only while the mob has a raid mark or is in combat.
-- Their first War Stomp (2.0.96): a bar for each Wyrmguard from its own pull, and for no other.
-- (After a /reload: test_reload.lua, and the last tests here for the pulls.)

local world, tokens, raid = {}, {}, 0 -- GUID -> { name, auras, mark, combat, dead, away }; unit -> GUID
local superwow = true
local function U(unit)
	if type(unit) ~= "string" then return nil end
	local guid = tokens[unit]
	if string.sub(unit, 1, 2) == "0x" then guid = superwow and unit or nil end
	local u = world[guid or ""]
	if u and not u.away then return u, guid end
end
UnitName = function(unit) local u = U(unit); return u and u.name or unit == "player" and "Tester" or nil end
UnitExists = function(unit)
	local u, guid = U(unit)
	if u then return 1, superwow and guid or nil end
	return unit == "player" and 1 or nil
end
local function unitGuid(unit) local _, guid = U(unit); return guid end
UnitIsDead = function(unit) local u = U(unit); return u and u.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitAffectingCombat = function(unit) local u = U(unit); return u and u.combat and 1 or nil end
GetRaidTargetIndex = function(unit) local u = U(unit); return u and u.mark or nil end
UnitBuff = function() end
local function field(unit, name) local u = U(unit); return u and name == "aura" and u.auras or nil end
GetNumRaidMembers = function() return raid end
GetNumPartyMembers = function() return 0 end

local guard = BigWigs:GetModule("Death Talon Wyrmguard")
local plates = {}
BigWigs.GetNameplateGuids = function() return plates, table.getn(plates) end
if not BigWigs:IsActive() then BigWigs:ToggleActive(true) end

local FIRE, FROST, NATURE, BRONZE, RED = 22277, 22278, 22280, 22286, 22283
local bars, stomps, sent, alerts, clicks = {}, {}, {}, {}, {} -- (the War Stomp bars apart)
local trigger = guard.TriggerEvent
guard.TriggerEvent = function(self, event, a1, a2, a3, a4)
	if event == "BigWigs_StartBar" then
		if string.find(a2, "War Stomp") then stomps[a2] = { at = GetTime(), time = a3 } else bars[a2] = GetTime() end
	elseif event == "BigWigs_StartIntervalBar" then stomps[a2] = { at = GetTime(), time = a3, max = a4 }
	elseif event == "BigWigs_StopBar" and stomps[a2] then stomps[a2] = nil
	elseif event == "BigWigs_StopBar" then bars[a2] = nil
	elseif event == "BigWigs_SendSync" then table.insert(sent, a1) return
	elseif event == "BigWigs_Message" or event == "BigWigs_ShowWarningSign" or event == "BigWigs_Sound" then table.insert(alerts, event) end
	return trigger(self, event, a1, a2, a3, a4)
end
BigWigs.SendChat = function(_, msg) table.insert(clicks, msg) end

local function shown()
	local list = {}
	for text in pairs(bars) do table.insert(list, text) end
	table.sort(list)
	return table.concat(list, ", ")
end
local series = 0 -- (other mobs in each test: the living ones stay remembered)
local function guidOf(n) return string.format("0xF1300030AC%06X", series * 256 + n) end
local function mob(n, ...)
	local guid = guidOf(n)
	world[guid] = { name = "Death Talon Wyrmguard", auras = arg }
	return guid, world[guid]
end
local function start(withSuperWoW, withGuids)
	if BigWigs:IsModuleActive(guard) then guard:Disable() end
	world, tokens, plates, raid = {}, {}, {}, 0
	superwow, UnitGUID = withSuperWoW, withGuids and unitGuid or nil
	series = series + 1
	SUPERWOW_VERSION = withSuperWoW and "1.5" or nil
	GetUnitField = withSuperWoW and field or nil
	for _, option in ipairs({ "vulnerability", "brood", "bronze", "warstomp" }) do guard.db.profile[option] = true end
	BigWigs:EnableModule("Death Talon Wyrmguard", true)
	bars, stomps, sent, alerts, clicks = {}, {}, {}, {}, {}
end
local function sync(guid, rest)
	guard:BigWigs_RecvSync("WyrmguardVuln20043" .. guid, rest, "Other")
end

wow.test("seen without a mark nor combat: told to the raid, no bar; then a mark, put and taken off", function()
	start(true, true)
	local guid, m = mob(1, RED, NATURE)
	plates = { guid }
	wow.advance(3)
	wow.eq(shown(), "")
	wow.eq(sent[1], "WyrmguardVuln20043" .. guid .. " Nature 0 Red", "same sync as before")
	wow.eq(table.getn(sent), 1)
	plates = {} -- (nobody looks at it any more)
	m.mark = 8
	wow.fire("RAID_TARGET_UPDATE")
	wow.eq(shown(), "Nature Vulnerability - Red", "at once")
	guard:BarClicked("Nature Vulnerability - Red")
	m.mark = nil
	wow.fire("RAID_TARGET_UPDATE")
	wow.advance(3)
	wow.eq(shown(), "Nature Vulnerability - Red", "held")
	wow.advance(3)
	wow.eq(shown(), "")
	wow.eq(table.getn(sent), 1)
end)

wow.test("combat, then evade; no blink for an instant out of combat or unreadable", function()
	start(true, true)
	local guid, m = mob(1, FIRE)
	plates = { guid }
	wow.advance(1)
	m.combat = true
	wow.advance(0.6)
	wow.eq(shown(), "Fire Vulnerability")
	local since = bars["Fire Vulnerability"]
	m.combat = nil
	wow.advance(2)
	m.combat = true
	wow.advance(2)
	m.away = true
	wow.advance(3)
	m.away = nil
	wow.advance(8)
	wow.eq(bars["Fire Vulnerability"], since, "never started again")
	m.combat = nil
	wow.advance(6)
	wow.eq(shown(), "")
	m.combat = true
	wow.advance(0.6)
	wow.eq(shown(), "Fire Vulnerability", "pulled again")
end)

wow.test("a pack walked around: never a bar; a marked one left behind loses its own, and has it back in sight", function()
	start(true, true)
	for n = 1, 6 do plates[n] = mob(n, NATURE) end
	world[plates[1]].mark = 8
	wow.advance(1)
	wow.eq(shown(), "Nature Vulnerability")
	for n = 1, 6 do world[guidOf(n)].away = true end
	plates = {}
	wow.advance(6)
	wow.eq(shown(), "")
	wow.advance(60)
	wow.eq(shown(), "")
	world[guidOf(1)].away = nil
	wow.advance(0.6)
	wow.eq(shown(), "Nature Vulnerability")
end)

wow.test("death takes the bar off, also with its mark", function()
	start(true, true)
	local guid, m = mob(1, FIRE)
	m.mark, m.combat = 8, true
	plates = { guid }
	wow.advance(1)
	wow.eq(shown(), "Fire Vulnerability")
	m.dead, m.combat = true, nil
	wow.advance(0.6)
	wow.eq(shown(), "")
	wow.advance(10)
	wow.eq(shown(), "")
end)

wow.test("numbers count the bars, not the mobs remembered", function()
	start(true, true)
	for n = 1, 4 do plates[n] = mob(n, NATURE) end
	wow.advance(1)
	world[guidOf(3)].mark = 8
	wow.advance(0.6)
	wow.eq(shown(), "Nature Vulnerability")
	world[guidOf(4)].combat = true
	wow.advance(0.6)
	wow.eq(shown(), "Nature Vulnerability, Nature Vulnerability 2")
	world[guidOf(3)].dead = true
	wow.advance(0.6)
	wow.eq(shown(), "Nature Vulnerability 2")
	world[guidOf(1)].mark = 1
	wow.advance(0.6)
	wow.eq(shown(), "Nature Vulnerability, Nature Vulnerability 2")
end)

wow.test("told by another raider: out of sight, in sight, marked", function()
	start(true, true)
	local guid, m = mob(1, 0)
	m.away = true
	sync(guid, "Frost 8 Red")
	wow.advance(1)
	wow.eq(shown(), "", "out of sight here")
	m.away = nil
	wow.advance(1)
	wow.eq(shown(), "", "its mark is gone since")
	m.mark = 7
	wow.advance(0.6)
	wow.eq(shown(), "Frost Vulnerability - Red")
	raid = 5
	guard:BarClicked("Frost Vulnerability - Red")
	wow.eq(clicks[1], "Cross: Frost vulnerability (Brood Power: Red)")
end)

wow.test("Bronze: same rule, told once per mob, also after another pack", function()
	start(true, true)
	local guid, m = mob(1, BRONZE, FIRE)
	plates = { guid }
	wow.advance(2)
	wow.eq(shown(), ""); wow.eq(table.getn(alerts), 0)
	m.mark = 8
	wow.advance(0.6)
	wow.eq(shown(), "BRONZE Fire Vulnerability")
	local n = table.getn(alerts)
	wow.ok(n >= 3, "message, sign, sound: " .. n)
	m.mark = nil
	wow.advance(6)
	wow.eq(shown(), "")
	m.combat = true
	wow.advance(1)
	wow.eq(shown(), "BRONZE Fire Vulnerability")
	guard:Disengage() -- the end of a fight
	guard:OnSetup()
	wow.advance(1)
	wow.eq(shown(), "BRONZE Fire Vulnerability", "found again")
	wow.eq(table.getn(alerts), n)
	m.dead = true
	wow.advance(1)
	wow.eq(shown(), "")
	-- without the bars
	start(true, true)
	guard.db.profile.vulnerability = false
	local _, other = mob(2, RED, FIRE)
	_, m = mob(3, BRONZE, FROST)
	plates = { guidOf(2), guidOf(3) }
	other.combat, m.combat = true, true
	wow.advance(1)
	wow.eq(shown(), "BRONZE Frost Vulnerability")
end)

wow.test("the end of a fight: the living stay remembered; one that came back is read again", function()
	start(true, true)
	for n = 1, 3 do plates[n] = mob(n, NATURE) end
	wow.advance(1)
	plates = {} -- (nobody looks at them any more)
	world[guidOf(1)].combat, world[guidOf(2)].mark = true, 8
	wow.advance(1)
	wow.eq(shown(), "Nature Vulnerability, Nature Vulnerability 2")
	world[guidOf(1)].dead, world[guidOf(1)].combat = true, nil
	wow.advance(1)
	guard:Disengage()
	guard:OnSetup()
	wow.eq(shown(), "Nature Vulnerability", "still marked, at once")
	world[guidOf(3)].auras = { FROST }
	world[guidOf(3)].combat = true
	wow.advance(1)
	wow.eq(shown(), "Frost Vulnerability, Nature Vulnerability")
end)

wow.test("without SuperWoW, with GUIDs: read through the targets of the raid", function()
	start(false, true)
	local guid, m = mob(1)
	local other, o = mob(2)
	raid = 5
	sync(guid, "Fire 0")
	sync(other, "Fire 0")
	wow.advance(2)
	wow.eq(shown(), "")
	tokens.raid3target = guid
	m.combat = true
	wow.advance(0.6)
	wow.eq(shown(), "Fire Vulnerability", "this one only")
	tokens.raid3target = nil
	wow.advance(20)
	wow.eq(shown(), "Fire Vulnerability", "nobody on it for a while")
	wow.advance(12)
	wow.eq(shown(), "")
	tokens.raid3target, m.combat, m.mark = guid, nil, 8
	wow.advance(0.6)
	wow.eq(shown(), "Fire Vulnerability")
	m.dead = true
	wow.advance(0.6)
	wow.eq(shown(), "")
	wow.eq(table.getn(sent), 0)
end)

wow.test("without any GUID: the mark told, else a mob without one in combat", function()
	start(false, false)
	local _, m = mob(1)
	raid = 5
	sync(guidOf(1), "Fire 8")
	wow.eq(shown(), "Fire Vulnerability", "marked when it was told")
	wow.advance(32)
	wow.eq(shown(), "")
	tokens.raid2target, m.mark, m.combat = guidOf(1), 7, true
	wow.advance(1)
	wow.eq(shown(), "", "another mark: another mob")
	m.mark = 8
	wow.advance(0.6)
	wow.eq(shown(), "Fire Vulnerability")
	sync(guidOf(2), "Frost 0")
	wow.eq(shown(), "Fire Vulnerability")
	m.mark = nil
	wow.advance(0.6)
	wow.eq(shown(), "Fire Vulnerability, Frost Vulnerability")
end)

wow.test("the guess from the damage: not hidden by a school only remembered", function()
	start(false, false)
	raid = 5
	guard:OnEngage()
	sync(guidOf(1), "Fire 0")
	guard:PlayerDamageEvents("Your Fireball hits Death Talon Wyrmguard for 2000 Fire damage.")
	wow.eq(shown(), "No Icon Fire Vulnerability")
	start(false, false)
	guard:OnEngage()
	sync(guidOf(1), "Fire 8")
	guard:PlayerDamageEvents("Your Fireball hits Death Talon Wyrmguard for 2000 Fire damage.")
	wow.eq(shown(), "Fire Vulnerability", "already told")
end)

----------------------------------------------------------------- the first War Stomp
local function stompBars()
	local list = {}
	for text, b in pairs(stomps) do
		if GetTime() - b.at < (b.max or b.time) then table.insert(list, text) end
	end
	table.sort(list)
	return table.concat(list, ", ")
end
local function left(text) return stomps[text].at + stomps[text].time - GetTime() end
local function near(a, b, late) wow.ok(a <= b + 0.01 and a >= b - (late or 0.55), a .. " / " .. b) end

wow.test("War Stomp: a pack seen, marked or not, has no bar, even when the module engages", function()
	start(true, true)
	for n = 1, 4 do plates[n] = mob(n, NATURE) end
	world[plates[1]].mark = 8
	wow.advance(2)
	guard:OnEngage()
	wow.advance(10)
	wow.eq(stompBars(), "")
end)

wow.test("War Stomp: one pulled out of two, the second later: each its own 7.9 s", function()
	start(true, true)
	local _, a = mob(1, NATURE)
	local _, b = mob(2) -- (its shield can't be read)
	plates = { guidOf(1), guidOf(2) }
	a.mark, b.mark = 8, 7
	wow.advance(2)
	a.combat = true
	guard:OnEngage()
	wow.eq(stompBars(), "Skull War Stomp", "at once")
	near(left("Skull War Stomp"), 7.9, 0)
	local first = stomps["Skull War Stomp"].at
	wow.advance(5)
	b.combat = true
	wow.advance(0.6)
	wow.eq(stompBars(), "Cross War Stomp, Skull War Stomp")
	wow.eq(stomps["Skull War Stomp"].at, first, "not started again")
	near(left("Cross War Stomp"), 7.9, 0.6)
	near(left("Skull War Stomp"), 2.3, 0.1)
	-- the real one: as before
	wow.advance(2)
	guard:UNIT_CASTEVENT(guidOf(1), nil, "CAST", 24375, 0)
	wow.eq(stomps["Skull War Stomp"].time, 8); wow.eq(stomps["Skull War Stomp"].max, 13.5)
end)

wow.test("War Stomp: pulled out of sight or first seen fighting: no wrong bar; its stomps have theirs", function()
	start(true, true)
	local guid, m = mob(1, NATURE)
	local other, o = mob(2, FIRE)
	o.combat = true
	plates = { guid, other }
	wow.advance(1)
	m.away = true
	wow.advance(3)
	m.combat, m.away = true, nil
	wow.advance(3)
	wow.eq(stompBars(), "")
	guard:UNIT_CASTEVENT(guid, nil, "CAST", 24375, 0)
	wow.eq(stompBars(), "#1 War Stomp")
end)

wow.test("War Stomp: evade takes the bar off, an instant doesn't; pulled again, a new one", function()
	start(true, true)
	local guid, m = mob(1, NATURE)
	plates, m.mark = { guid }, 8
	wow.advance(1)
	m.combat = true
	wow.advance(0.6)
	local at = stomps["Skull War Stomp"].at
	m.combat = nil
	wow.advance(0.6)
	m.combat = true
	wow.advance(1)
	wow.eq(stomps["Skull War Stomp"].at, at, "no blink")
	m.combat = nil
	wow.advance(2)
	wow.eq(stompBars(), "")
	wow.eq(stomps["Skull War Stomp"], nil, "taken off")
	wow.advance(1)
	m.combat = true
	wow.advance(0.6)
	near(left("Skull War Stomp"), 7.9, 0.6)
	-- the bar of a real stomp is left alone
	guard:UNIT_CASTEVENT(guid, nil, "CAST", 24375, 0)
	m.combat = nil
	wow.advance(3)
	wow.eq(stompBars(), "Skull War Stomp")
end)

wow.test("War Stomp: death; and after the end of a fight the next pack, known from before", function()
	start(true, true)
	local _, a = mob(1, NATURE)
	local _, b = mob(2, FIRE)
	plates = { guidOf(1), guidOf(2) }
	wow.advance(1)
	a.combat = true
	wow.advance(0.6)
	wow.eq(stompBars(), "#1 War Stomp")
	a.dead, a.combat = true, nil
	wow.advance(0.6)
	wow.eq(stomps["#1 War Stomp"], nil)
	plates = {}
	guard:Disengage()
	guard:OnSetup()
	wow.advance(2)
	wow.eq(stompBars(), "")
	b.combat = true
	wow.advance(0.6)
	wow.eq(stompBars(), "#1 War Stomp")
end)

wow.test("War Stomp: told by another raider only; an Overseer has none", function()
	start(true, true)
	local guid, m = mob(1, NATURE)
	local boss, o = mob(2, NATURE)
	o.name = "Death Talon Overseer"
	sync(guid, "Nature 0"); sync(boss, "Nature 0")
	plates = { boss }
	wow.advance(1)
	m.combat, o.combat = true, true
	wow.advance(0.6)
	wow.eq(stompBars(), "#1 War Stomp")
end)

wow.test("War Stomp: the options", function()
	for _, on in ipairs({ true, false }) do
		start(true, true)
		guard:Disable()
		for _, option in ipairs({ "vulnerability", "brood", "bronze" }) do guard.db.profile[option] = not on end
		guard.db.profile.warstomp = on
		BigWigs:EnableModule("Death Talon Wyrmguard", true)
		local guid, m = mob(1, NATURE)
		plates = { guid }
		wow.advance(1)
		m.combat = true
		wow.advance(0.6)
		wow.eq(stompBars(), on and "#1 War Stomp" or "")
		wow.eq(shown(), on and "" or "Nature Vulnerability")
	end
	-- its bar unticked in the ability's settings
	start(true, true)
	BigWigs:SetAbilitySetting(guard, "warstomp", "bar", false)
	local guid, m = mob(1, NATURE)
	plates = { guid }
	wow.advance(1)
	m.combat = true
	wow.advance(0.6)
	wow.eq(stompBars(), "")
	BigWigs:SetAbilitySetting(guard, "warstomp", "bar", nil)
end)

wow.test("War Stomp after a /reload: none for those in combat before it or meanwhile, one for the next", function()
	start(true, true)
	for n = 1, 3 do plates[n] = mob(n, NATURE) end
	wow.advance(1)
	world[guidOf(1)].combat = true
	wow.advance(0.6)
	wow.eq(stompBars(), "#1 War Stomp")
	stomps = {}
	-- the interface is loading, and one more is pulled
	local busy = BigWigsReload.IsBusy
	BigWigsReload.IsBusy = function() return true end
	wow.advance(1)
	world[guidOf(2)].combat = true
	guard:OnEngage()
	wow.advance(3)
	BigWigsReload.IsBusy = busy
	wow.advance(2)
	wow.eq(stompBars(), "")
	world[guidOf(3)].combat = true
	wow.advance(0.6)
	wow.eq(stompBars(), "#2 War Stomp")
end)

wow.test("War Stomp without SuperWoW: by numbers, from the stomps only", function()
	start(false, true)
	local guid, m = mob(1)
	raid, tokens.raid1target, m.combat = 5, guid, true
	guard:OnEngage()
	wow.advance(2)
	wow.eq(stompBars(), "")
	guard:BigWigs_RecvSync("WyrmguardWarstomp20043", "", "Other")
	wow.eq(stompBars(), "War Stomp CD1")
end)

wow.done()
