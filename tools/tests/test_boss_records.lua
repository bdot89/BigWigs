-- From the addon folder: wowtest . Raids/MC Raids/AQ40 Raids/BWL tools/tests/test_boss_records.lua
-- Statistics of the bosses (Plugins/BossRecords.lua, issue #202): pulls, kills, wipes, health
-- the boss had left and best attempt, and their lines in the options window.

local R = BigWigsBossRecords
local babble = AceLibrary("Babble-Boss-2.2")
local function BB(name) return babble:HasTranslation(name) and babble[name] or name end

-- a raid: every unit's name, health, combat and death
local units, playerFights, playerDead = {}, nil, nil
local real = { UnitName = UnitName, UnitAffectingCombat = UnitAffectingCombat, UnitIsDead = UnitIsDead,
	UnitHealth = UnitHealth, UnitHealthMax = UnitHealthMax, UnitExists = UnitExists }
UnitExists = function(u) return units[u] and 1 or real.UnitExists(u) end
UnitName = function(u) if units[u] then return units[u].name end if u == "target" then return nil end return real.UnitName(u) end
UnitHealth = function(u) if units[u] then return units[u].health end return real.UnitHealth(u) end
UnitHealthMax = function(u) if units[u] then return units[u].max or 100 end return real.UnitHealthMax(u) end
UnitIsDead = function(u) if units[u] then return units[u].dead end return real.UnitIsDead(u) end
UnitAffectingCombat = function(u)
	if units[u] then return units[u].combat end
	if u == "player" then return playerFights end
	return nil
end
UnitIsDeadOrGhost = function(u) return u == "player" and playerDead or nil end
GetNumRaidMembers = function() return 3 end
GetPlayerMapPosition = function() return 0, 0 end
GetRaidRosterInfo = function(i) return i == 1 and UnitName("player") or "Member" .. i, i == 1 and 2 or 0, 1, 60, "Warrior", "WARRIOR", "", 1 end

local said = {}
DEFAULT_CHAT_FRAME.AddMessage = function(self, text) table.insert(said, text) end
local function lastSaid() return said[table.getn(said)] or "" end

BigWigs:ToggleActive(true)
-- (over 8 s: a fight seen right after a login may have begun before it, the raid is asked, see Rejoin.lua)
wow.advance(10)

local function boss(name) return BigWigs:GetModule(BB(name)) end
local function mob(unit, name, health, dead)
	units[unit] = name and { name = BB(name), health = health, combat = not dead and 1 or nil, dead = dead and 1 or nil } or nil
end
local function pull(m)
	units, playerFights, playerDead = {}, 1, nil
	BigWigs:EnableModule(m:ToString())
	m:Engage()
	wow.ok(m.engaged, "engaged")
end
-- the raid is dead: the boss goes home with all its health
local function wipe(m)
	playerFights, playerDead = nil, 1
	for _, u in pairs(units) do u.combat, u.health = nil, 100 end
	wow.advance(4)
	BigWigs:BigWigs_RebootModule(m:ToString())
	wow.ok(not m.engaged, "reset")
end
local function lines(m)
	local title, list = R:GetLines(m)
	return title and table.concat(list, "\n")
end
local function attempts(m) return (R.db.profile.attempts or {})[m:ToString()] end

wow.test("no pull yet", function()
	wow.eq(lines(boss("Gehennas")), "No pull recorded yet.")
	wow.eq(R:GetLines(boss("Firelord")), nil, "trash has no statistics")
end)

wow.test("a wipe: health left before the boss went home, time of the fight only", function()
	local m = boss("Gehennas")
	pull(m)
	mob("raid2target", "Gehennas", 80)
	wow.advance(60)
	mob("raid2target", "Gehennas", 41.2)
	wow.advance(30)
	wipe(m)
	local a = attempts(m)
	wow.eq(a.wipes, 1)
	wow.eq(a.best, 41.2)
	wow.ok(a.bestTime >= 88 and a.bestTime <= 91, "time " .. a.bestTime)
	wow.ok(string.find(lastSaid(), "42%% health left. Pull 1%."), lastSaid())
	wow.ok(string.find(lines(m), "Pulls: 1     Kills: 0     Wipes: 1", 1, true), lines(m))
end)

wow.test("a worse attempt keeps the best one, a better one replaces it", function()
	local m = boss("Gehennas")
	pull(m)
	mob("target", "Gehennas", 70)
	wow.advance(40)
	wipe(m)
	wow.eq(attempts(m).best, 41.2)
	wow.eq(attempts(m).last, 70)
	wow.ok(string.find(lastSaid(), "Your best attempt: 42% health left", 1, true), lastSaid())
	pull(m)
	mob("target", "Gehennas", .3)
	wow.advance(40)
	wipe(m)
	wow.eq(attempts(m).wipes, 3)
	wow.ok(string.find(lastSaid(), "New best attempt!", 1, true), lastSaid())
	wow.ok(string.find(lines(m), "Best attempt: 1% health left", 1, true), "0.3% is not 0%")
end)

wow.test("an attempt under 30 s does not count, nor does a boss never fought", function()
	local m = boss("Gehennas")
	pull(m)
	mob("target", "Gehennas", 90)
	wow.advance(20)
	wipe(m)
	wow.eq(attempts(m).wipes, 3)
	pull(m)
	playerFights = nil
	wow.advance(60)
	wipe(m)
	wow.eq(attempts(m).wipes, 3)
end)

wow.test("a module reset by hand in the fight: one wipe, once the raid is dead", function()
	local m = boss("Gehennas")
	pull(m)
	mob("target", "Gehennas", 60)
	wow.advance(40)
	BigWigs:BigWigs_RebootModule(m:ToString())
	wow.eq(attempts(m).wipes, 3, "not a wipe yet")
	m:Engage()
	mob("target", "Gehennas", 50)
	wow.advance(20)
	wipe(m)
	wow.eq(attempts(m).wipes, 4)
	wow.eq(attempts(m).last, 50)
	wow.ok(attempts(m).lastTime > 55, "the whole fight: " .. attempts(m).lastTime)
	-- reset, then lost without starting again
	pull(m)
	mob("target", "Gehennas", 55)
	wow.advance(40)
	BigWigs:BigWigs_RebootModule(m:ToString())
	playerFights, playerDead = nil, 1
	units = {}
	wow.advance(5)
	wow.eq(attempts(m).wipes, 5)
	wow.ok(string.find(lines(m), "Last wipe: 55% health left", 1, true), lines(m))
end)

wow.test("a kill counts as before, over records of an older version", function()
	local m = boss("Lucifron")
	R.db.profile[m:ToString()] = { 4, 100, 120 }
	wow.ok(string.find(lines(m), "Pulls: 4     Kills: 4     Wipes: 0\nFastest kill: 1min 40s     Last kill: 2min 0s", 1, true), lines(m))
	pull(m)
	mob("target", "Lucifron", 10)
	wow.advance(90)
	m:Victory()
	local k = R.db.profile[m:ToString()]
	wow.eq(k[1], 5)
	wow.ok(k[2] < 91 and k[3] == k[2], "new record")
	playerFights = nil
	wow.advance(5)
	wow.eq(attempts(m), nil, "a kill is not a wipe")
	wow.eq(boss("Gehennas") and R.db.profile.attempts[BB("Gehennas")].wipes, 5, "the other bosses keep theirs")
end)

wow.test("a boss that died without its module knowing is not a wipe", function()
	local m = boss("Lucifron")
	pull(m)
	mob("target", "Lucifron", 5)
	wow.advance(60)
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, "Nobody"))
	mob("target", "Lucifron", 0, true)
	wow.advance(2)
	playerFights = nil
	BigWigs:BigWigs_RebootModule(m:ToString())
	wow.eq(attempts(m), nil)
end)

wow.test("several bosses: the average of them all, one bar for the Twin Emperors", function()
	local m = boss("The Bug Family")
	wow.ok(m, "Bug Family")
	pull(m)
	mob("raid1target", "Lord Kri", 0, true)
	mob("raid2target", "Princess Yauj", 60)
	wow.advance(40)
	wipe(m)
	wow.eq(attempts(m).best, 53.3, "(0 + 60 + 100 for Vem, never seen) / 3")

	m = boss("The Twin Emperors")
	pull(m)
	mob("raid1target", "Emperor Vek'lor", 35)
	wow.advance(40)
	wipe(m)
	wow.eq(attempts(m).best, 35)
end)

wow.test("C'Thun: his eye, then his body", function()
	local m = boss("C'Thun")
	pull(m)
	mob("target", "Eye of C'Thun", 20)
	wow.advance(40)
	wipe(m)
	wow.eq(attempts(m).best, 60)
	pull(m)
	mob("target", "Eye of C'Thun", 3)
	wow.advance(20)
	mob("target", nil)
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, BB("Eye of C'Thun")))
	mob("target", "C'Thun", 70)
	wow.advance(40)
	wipe(m)
	wow.eq(attempts(m).best, 35)
end)

wow.test("a phase without the boss: at the same health the longest attempt is the best", function()
	local m = boss("Nefarian")
	pull(m)
	wow.advance(50)
	wipe(m)
	wow.eq(attempts(m).best, 100)
	pull(m)
	wow.advance(80)
	wipe(m)
	wow.ok(attempts(m).bestTime > 75, "time " .. attempts(m).bestTime)
	pull(m)
	wow.advance(60)
	wipe(m)
	wow.ok(attempts(m).bestTime > 75 and attempts(m).lastTime < 65)
	wow.eq(attempts(m).wipes, 3)
end)

wow.test("messages off: the statistics are still kept", function()
	local m = boss("Gehennas")
	R.db.profile.enable = false
	local before = table.getn(said)
	pull(m)
	mob("target", "Gehennas", 60)
	wow.advance(40)
	wipe(m)
	R.db.profile.enable = true
	wow.eq(attempts(m).wipes, 6)
	for i = before + 1, table.getn(said) do wow.ok(not string.find(said[i], "Wipe on"), said[i]) end
end)

wow.test("it is all in the saved variables", function()
	local found
	local function find(t, seen)
		if seen[t] then return end
		seen[t] = true
		for k, v in pairs(t) do
			if v == R.db.profile.attempts then found = true end
			if type(v) == "table" then find(v, seen) end
		end
	end
	find(BigWigsDB, {})
	wow.ok(found, "BigWigsDB")
end)

wow.test("the options window shows them, and shows the next one when it comes", function()
	local W = BigWigsOptionsWindow
	W:Open()
	local function select(name)
		for _, raid in ipairs(W.raids) do
			for _, b in ipairs(raid.bosses) do
				if b.name == BB(name) then W:SelectBoss(b) return end
			end
		end
	end
	local function shown()
		local t = {}
		for _, f in ipairs(W.shown) do
			if f.row.kind == "info" then table.insert(t, f.text:GetText()) end
		end
		return table.concat(t, "\n")
	end
	select("Gehennas")
	wow.eq(W.shown[1].text:GetText(), "Statistics")
	wow.eq(shown(), lines(boss("Gehennas")))
	wow.ok(string.find(shown(), "Wipes: 6", 1, true), shown())
	pull(boss("Gehennas"))
	mob("target", "Gehennas", 60)
	wow.advance(40)
	wipe(boss("Gehennas"))
	wow.advance(1)
	wow.ok(string.find(shown(), "Wipes: 7", 1, true), shown())
	select("Firelord")
	wow.eq(shown(), "")
	-- the search looks at the options only
	W:Search("wipes")
end)
