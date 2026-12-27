-- From the addon folder: wowtest . Raids/MC Raids/Onyxia Raids/BWL Raids/ZG Raids/AQ20 tools/tests/test_new_alerts.lua
-- The alerts added in 2.0.68: Ragnaros' Magma Blast, Majordomo's Teleports, Gehennas, Onyxia's
-- whelps, Nefarian's Shadow Bolt Volley, Moam, Ayamiss, Rajaxx, Jin'do, Zath and Mandokir.

wow.advance(20)

local BB = AceLibrary("Babble-Boss-2.2")
local world = {} -- GUID -> name, as SuperWoW's UnitName reads it
local unitName = UnitName
UnitName = function(unit)
	if unit and world[unit] then return world[unit] end
	return unitName(unit)
end
local me = UnitName("player")

local bars, said, signs, sounds
-- the module on a client with SuperWoW or not; off = the options as they come
local function start(name, sw, asShipped)
	SUPERWOW_VERSION, SetAutoloot = sw and "1.5" or nil, nil
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	if not asShipped then
		for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	end
	bars, said, signs, sounds = {}, {}, {}, 0
	m.Bar = function(self, text, a) bars[text] = { a, at = GetTime() } end
	m.IntervalBar = function(self, text, a, b) bars[text] = { a, b, at = GetTime() } end
	m.RemoveBar = function(self, text) bars[text] = nil end
	m.Message = function(self, text) said[text] = (said[text] or 0) + 1 end
	m.OnYou = m.Message -- (in large letters: Plugins/OnYou.lua)
	m.WarningSign = function(self, icon) signs[icon] = (signs[icon] or 0) + 1 end
	m.Sound = function() sounds = sounds + 1 end
	m:Engage()
	return m, AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
end
local function stop(name) BigWigs:DisableModule(name) end
local function near(a, b) return math.abs(a - b) < 0.05 end
local function is(bar, a, b, ago)
	wow.ok(bar, "bar")
	wow.ok(near(bar[1], a), "first " .. tostring(bar[1]))
	if b then wow.ok(bar[2] and near(bar[2], b), "last " .. tostring(bar[2])) else wow.eq(bar[2], nil) end
	if ago then wow.ok(math.abs(GetTime() - bar.at - ago) < 0.5, "started " .. (GetTime() - bar.at) .. " s ago") end
end
local function cast(caster, target, action, spell, time) wow.fire("UNIT_CASTEVENT", caster, target, action, spell, time or 0) end
local BOSS, P1, P2, P3 = "0xF130002EF2895BBA", "0x01", "0x02", "0x03"
world[P1], world[P2], world[P3] = "Alice", "Bob", "Carol"

-- first: the tests below turn everything on
wow.test("what comes on and off by default", function()
	for name, options in pairs({
		["Ragnaros"] = { magmablast = true }, ["Majordomo Executus"] = { teleport = true },
		["Gehennas"] = { curse = true, rain = true }, ["Onyxia"] = { whelps = true }, ["Nefarian"] = { volley = true },
		["Moam"] = { eruption = true }, ["Ayamiss the Hunter"] = { enrage = true }, ["General Rajaxx"] = { enrage = true },
		["Jin'do the Hexxer"] = { banish = true },
		["High Priest Thekal"] = { sweepingstrikes = false }, ["Bloodlord Mandokir"] = { mortalstrike = false },
	}) do
		local m = BigWigs:GetModule(name)
		for option, on in pairs(options) do wow.eq(m.db.profile[option] and true or false, on, name .. " " .. option) end
	end
end)

------------------------------------------------------------------ Molten Core
local YELL = "MY PATIENCE IS DWINDLING! COME GNATS TO YOUR DEATH!"

wow.test("Ragnaros: Magma Blast said at each yell, once while the blasts go on", function()
	local m, L = start("Ragnaros")
	wow.fire("CHAT_MSG_MONSTER_YELL", YELL, "Ragnaros")
	wow.eq(said[L["msg_magmaBlast"]], 1)
	-- the blasts of the same episode (nampower)
	for _ = 1, 8 do
		wow.advance(2.5)
		m:SpellGo(0, 20565, "0xF130002CEE000001")
	end
	wow.eq(said[L["msg_magmaBlast"]], 1)
	wow.advance(30)
	m:SpellGo(0, 20565, "0xF130002CEE000001") -- the yell not understood (another language)
	wow.eq(said[L["msg_magmaBlast"]], 2)
	m:SpellGo(0, 20565, "0xF130001111000001")
	wow.advance(30)
	m:SpellGo(0, 20565, "0xF130001111000001") -- someone else's
	wow.eq(said[L["msg_magmaBlast"]], 2)
	m.db.profile.magmablast = false
	wow.fire("CHAT_MSG_MONSTER_YELL", YELL, "Ragnaros")
	wow.eq(said[L["msg_magmaBlast"]], 2)
	stop("Ragnaros")
end)

-- times: one entry per cast, in seconds from the pull; each cast moves two players
local function majordomo(times, check)
	local m, L = start("Majordomo Executus", true)
	is(bars[L["bar_teleport1"]], 10, 30)
	is(bars[L["bar_teleport2"]], 10, 30)
	local pull = GetTime()
	for n, t in ipairs(times) do
		wow.advance(pull + t - GetTime())
		for _, who in ipairs({ P1, P2 }) do
			cast(BOSS, who, "CAST", 20618)
		end
		if times[n + 1] ~= t then
			wow.advance(0.6)
			check(n, L)
		end
	end
	return m, L
end

-- the fight of the Chronicle log of 2026-12-09
local FIGHT = { 13.0, 16.9, 36.9, 43.9, 56.9, 67.9, 86.9, 89.9 }

wow.test("Majordomo: each Teleport restarts the bar of its own timer, and every cast falls in its bar", function()
	local due = { { 10, 30 }, { 10, 30 } }
	local m, L = majordomo(FIGHT, function(n, L)
		local i = math.mod(n - 1, 2) + 1
		local t = FIGHT[n]
		wow.ok(t >= due[i][1] - 0.3 and t <= due[i][2] + 0.3, "cast " .. n .. " out of its bar")
		due[i] = { t + 20, t + 30 }
		is(bars[L["bar_teleport" .. i]], 19.7, 29.7, 0)
		local other = bars[L["bar_teleport" .. (3 - i)]]
		wow.ok(GetTime() - other.at > 1, "the other bar is left alone")
	end)
	wow.eq(said[L["msg_teleport"]], 8)
	stop("Majordomo Executus")
end)

wow.test("Majordomo: both timers in the same moment (log of 2026-12-17)", function()
	local m, L = majordomo({ 26, 26, 52, 52 }, function(n, L)
		is(bars[L["bar_teleport1"]], 19.7, 29.7, 0)
		is(bars[L["bar_teleport2"]], 19.7, 29.7, 0)
	end)
	wow.eq(said[L["msg_teleport"]], 2)
	-- only the end of a cast counts
	bars = {}
	cast(BOSS, P1, "FAIL", 20618)
	wow.advance(1)
	wow.eq(next(bars), nil)
	stop("Majordomo Executus")
end)

wow.test("Majordomo: a client without SuperWoW takes the raid's word, once per cast", function()
	local m, L = start("Majordomo Executus", false)
	local sync = "DomoTeleport" .. m.revision
	wow.advance(13)
	m:BigWigs_RecvSync(sync, "1", "Alice")
	m:BigWigs_RecvSync(sync, "1", "Bob") -- the same one
	is(bars[L["bar_teleport1"]], 19.7, 29.7, 0)
	is(bars[L["bar_teleport2"]], 10, 30, 13)
	wow.advance(4)
	m:BigWigs_RecvSync(sync, "1", "Bob")
	is(bars[L["bar_teleport2"]], 19.7, 29.7, 0)
	is(bars[L["bar_teleport1"]], 19.7, 29.7, 4)
	wow.eq(said[L["msg_teleport"]], 2)
	stop("Majordomo Executus")
	-- with SuperWoW, a late word is not a second cast
	m, L = start("Majordomo Executus", true)
	m:BigWigs_RecvSync(sync, "1", "Alice")
	wow.eq(said[L["msg_teleport"]], nil)
	stop("Majordomo Executus")
end)

wow.test("Gehennas: the curse and its bar, once per cast; the Rain on you only", function()
	local m, L = start("Gehennas", false)
	is(bars[L["bar_curseCd"]], 5, 10)
	wow.advance(8)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Alice is afflicted by Gehennas' Curse.")
	is(bars[L["bar_curseCd"]], 25, 30, 0)
	wow.advance(1)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Gehennas' Curse.")
	is(bars[L["bar_curseCd"]], 25, 30, 1)
	wow.advance(26)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Gehennas's Gehennas' Curse was resisted by Alice.")
	is(bars[L["bar_curseCd"]], 25, 30, 0)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Alice is afflicted by Rain of Fire.")
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You suffer 900 Fire damage from Magmadar's Rain of Fire.")
	wow.eq(signs["Spell_Shadow_RainOfFire"], nil)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Rain of Fire.")
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You suffer 900 Fire damage from Gehennas's Rain of Fire. (100 resisted)")
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You absorb Gehennas's Rain of Fire.")
	wow.eq(signs["Spell_Shadow_RainOfFire"], 3)
	stop("Gehennas")
	m, L = start("Gehennas", true)
	wow.advance(7)
	cast(BOSS, P1, "CAST", 19716)
	is(bars[L["bar_curseCd"]], 25, 30, 0)
	stop("Gehennas")
end)

wow.test("Gehennas: his death ends the module", function()
	local m = start("Gehennas", false)
	wow.ok(BigWigs:IsModuleActive("Gehennas"))
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Gehennas dies.")
	wow.advance(2)
	wow.ok(not m.engaged, "no longer engaged")
	wow.eq(BigWigsCreatureIds and BigWigsCreatureIds["Gehennas"] and BigWigsCreatureIds["Gehennas"][1] or 12259, 12259)
	stop("Gehennas")
end)

------------------------------------------------------------------ Onyxia
local function phase2()
	local m, L = start("Onyxia")
	wow.advance(40)
	wow.fire("CHAT_MSG_MONSTER_YELL", "This meaningless exertion bores me. I'll incinerate you all from above!", "Onyxia")
	return m, L
end

wow.test("Onyxia: whelps 17 s after the yell, 38.2 s later, then every 33.1 s, until phase 3", function()
	local m, L = phase2()
	is(bars[L["whelps_first"]], 17, nil, 0)
	wow.advance(17.5)
	is(bars[L["whelps_next"]], 38.2, nil, 0.3)
	wow.advance(38.2)
	is(bars[L["whelps_next"]], 33.1, nil, 0.3)
	wow.advance(33.1)
	is(bars[L["whelps_next"]], 33.1, nil, 0.3)
	wow.fire("CHAT_MSG_MONSTER_YELL", "It seems you'll need another lesson, mortals!", "Onyxia")
	wow.eq(bars[L["whelps_next"]], nil)
	wow.advance(80)
	wow.eq(bars[L["whelps_next"]], nil, "no wave after the landing")
	stop("Onyxia")
end)

wow.test("Onyxia: whelps stop at her roar, at the end of the fight, and with the option off", function()
	local m, L = phase2()
	wow.advance(20)
	m:Fear()
	wow.advance(60)
	wow.eq(bars[L["whelps_next"]], nil)
	stop("Onyxia")
	m, L = phase2()
	m:Disengage()
	bars = {}
	wow.advance(80)
	wow.eq(next(bars), nil, "nothing after a wipe")
	stop("Onyxia")
	m, L = start("Onyxia")
	m.db.profile.whelps = false
	m:Phase2()
	wow.advance(20)
	wow.eq(bars[L["whelps_first"]], nil)
	wow.eq(bars[L["whelps_next"]], nil)
	m.db.profile.whelps = true
	stop("Onyxia")
end)

------------------------------------------------------------------ Blackwing Lair
wow.test("Nefarian: Shadow Bolt Volley every 15 s in phase 1, no more once he lands", function()
	local m, L = start("Nefarian", false)
	is(bars[L["bar_volley"]], 15)
	wow.advance(15)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Lord Victor Nefarius begins to cast Shadow Bolt Volley.")
	is(bars[L["bar_volley"]], 15, nil, 0)
	wow.advance(16)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Blackwing Warlock begins to cast Shadow Bolt Volley.")
	is(bars[L["bar_volley"]], 15, nil, 16)
	m:LandingStart()
	wow.eq(bars[L["bar_volley"]], nil)
	m:BigWigs_RecvSync("NefarianVolley" .. m.revision, nil, "Alice") -- late
	wow.eq(bars[L["bar_volley"]], nil)
	stop("Nefarian")
	m, L = start("Nefarian", true)
	wow.advance(15)
	cast(BOSS, "", "START", 22665, 2000)
	is(bars[L["bar_volley"]], 15, nil, 0)
	m:LandingCast()
	wow.eq(bars[L["bar_volley"]], nil)
	stop("Nefarian")
end)

------------------------------------------------------------------ Ruins of Ahn'Qiraj
wow.test("Moam: Arcane Eruption said once at his emote", function()
	local m, L = start("Moam")
	wow.fire("CHAT_MSG_MONSTER_EMOTE", "%s bristles with energy!", "Moam")
	wow.fire("CHAT_MSG_RAID_BOSS_EMOTE", "%s bristles with energy!", "Moam")
	wow.eq(said[L["msg_eruption"]], 1)
	stop("Moam")
end)

wow.test("Ayamiss and Rajaxx: their own Enrage, not another monster's", function()
	local m, L = start("Ayamiss the Hunter", true)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Hive'Zara Wasp gains Enrage.")
	world["0xA"], world["0xB"], world["0xC"] = "Hive'Zara Wasp", BB["Ayamiss the Hunter"], BB["General Rajaxx"]
	cast("0xA", "0xA", "CAST", 8269)
	wow.eq(said[L["msg_enrage"]], nil)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Ayamiss the Hunter gains Enrage.")
	cast("0xB", "0xB", "CAST", 8269)
	wow.eq(said[L["msg_enrage"]], 1)
	stop("Ayamiss the Hunter")

	m, L = start("General Rajaxx", true)
	wow.fire("CHAT_MSG_MONSTER_EMOTE", "%s becomes enraged!", "Swarmguard Needler")
	cast("0xA", "0xA", "CAST", 8269)
	wow.eq(said[L["msg_enrage"]], nil)
	wow.fire("CHAT_MSG_MONSTER_EMOTE", "%s becomes enraged!", "General Rajaxx")
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "General Rajaxx gains Enrage.")
	cast("0xC", "0xC", "CAST", 8269)
	wow.eq(said[L["msg_enrage"]], 1)
	stop("General Rajaxx")
end)

------------------------------------------------------------------ Zul'Gurub
wow.test("Jin'do: Banish 15-30 s after the pull, then 15-35 s; who, and you", function()
	local m, L = start("Jin'do the Hexxer", true)
	is(bars[L["bar_banish"]], 15, 30)
	wow.advance(21)
	cast(BOSS, P1, "START", 24466)
	cast(BOSS, P1, "CAST", 24466)
	is(bars[L["bar_banish"]], 15, 35, 0)
	wow.eq(said[string.format(L["msg_banish"], "Alice")], 1)
	m:BigWigs_RecvSync("JindoBanish" .. m.revision, nil, "Bob") -- the same, by someone who can't name her
	wow.eq(said[L["msg_banishUnknown"]], nil)
	wow.advance(20)
	cast(BOSS, "0x99", "CAST", 24466)
	wow.eq(said[L["msg_banishUnknown"]], 1)
	wow.advance(20)
	world["0xME"] = me
	cast(BOSS, "0xME", "CAST", 24466)
	wow.eq(said[L["msg_banishYou"]], 1)
	wow.eq(signs["Spell_Magic_LesserInvisibilty"], 1)
	stop("Jin'do the Hexxer")
end)

wow.test("Zath: Sweeping Strikes at 13 s, then 22-26 s; gone with him and with phase 1", function()
	local m, L = start("High Priest Thekal", false)
	local bar = L["bar_sweepingStrikes"]
	is(bars[bar], 13)
	wow.advance(13)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Zealot Lor'Khan gains Sweeping Strikes.")
	is(bars[bar], 13, nil, 13)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Zealot Zath gains Sweeping Strikes.")
	is(bars[bar], 22, 26, 0)
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Zealot Zath dies.")
	wow.eq(bars[bar], nil)
	wow.advance(6)
	m:SweepingStrikes()
	wow.eq(bars[bar], nil, "dead")
	wow.fire("CHAT_MSG_MONSTER_EMOTE", "%s is resurrected by a nearby ally!", "Zealot Zath")
	m:SweepingStrikes()
	is(bars[bar], 22, 26, 0)
	m:Phase2()
	wow.eq(bars[bar], nil)
	stop("High Priest Thekal")
end)

wow.test("Mandokir: Mortal Strike bars, victim and cooldown", function()
	local m, L = start("Bloodlord Mandokir")
	wow.fire("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Ohgan is afflicted by Mortal Strike.")
	wow.eq(bars[L["bar_mortalCd"]], nil)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Alice is afflicted by Mortal Strike.")
	is(bars["Alice" .. L["bar_mortal"]], 5)
	is(bars[L["bar_mortalCd"]], 15)
	stop("Bloodlord Mandokir")
end)
