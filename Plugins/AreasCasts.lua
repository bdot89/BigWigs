assert(BigWigs, "BigWigs not found!")

-- Areas plugin: the areas of spells being cast or about to be (SuperWoW's UNIT_CASTEVENT, a mob's
-- pull, ExpectCast). A new spell is an entry of castSpells. See Areas.lua.

local shared = BigWigsAreas.shared
local realZone, currentZone, K10_ZONES = shared.realZone, shared.currentZone, shared.K10_ZONES
local TARGET_TOKENS, RAID_TARGETS, PARTY_TARGETS, unitState = shared.TARGET_TOKENS, shared.RAID_TARGETS, shared.PARTY_TARGETS, shared.unitState
local friendlyMob, resolveTarget, SNAPSHOT_SLOW, hasCreatureList = shared.friendlyMob, shared.resolveTarget, shared.SNAPSHOT_SLOW, shared.hasCreatureList
local isOneOf = shared.isOneOf
local unitAreas, pendingAreas, pendingSpots = shared.unitAreas, shared.pendingAreas, shared.pendingSpots

------------------------------
--   Cast areas (SuperWoW)  --
------------------------------
-- Frontal breaths drawn on the caster for exactly the cast, from SuperWoW's
-- UNIT_CASTEVENT. Cone width measured from Chronicle logs (Shadow Flame hits
-- up to ~60 deg off the boss's facing); size from Spell.dbc.
local castSpells = {
	-- Ebonroc, Flamegor, Firemaw, Nefarian (2 s cast)
	[22539] = { name = "Shadow Flame", zones = { "Blackwing Lair" },
	            spec = { shape = "cone", radius = 45, angle = 120, r = 0.6, g = 0.2, b = 1, fill = 0.2, turn = true } },
	-- Ebonroc, Flamegor, Firemaw (1 s cast, knockback)
	[23339] = { name = "Wing Buffet", zones = { "Blackwing Lair" },
	            spec = { shape = "cone", radius = 20, angle = 120, r = 0.3, g = 0.7, b = 1, fill = 0.2, turn = true } },
	-- Vaelastrasz (2 s cast)
	[23461] = { name = "Flame Breath", zones = { "Blackwing Lair" },
	            spec = { shape = "cone", radius = 45, angle = 120, r = 1, g = 0.3, b = 0, fill = 0.2, turn = true } },

	-- Black Morass: Time-Lord Epochronos (2 s cast, 20 yd)
	[20717] = { name = "Sand Breath", zones = { "The Black Morass" },
	            spec = { shape = "cone", radius = 20, angle = 120, r = 1, g = 0.85, b = 0.3, fill = 0.2, turn = true } },
	-- Black Morass: Drifting Avatar of Sand (2.5 s cast, 10 yd around it; hits measured up to ~10.8 yd)
	[57104] = { name = "Blinding Sand", zones = { "The Black Morass" },
	            spec = { shape = "circle", radius = 10, r = 1, g = 0.85, b = 0.3, fill = 0.2 } },
	-- Black Morass: Temporal Dust trash. Instant buff, one hit (15576, 8 yd) when it
	-- ends ~2 s later; hits measured up to ~8 yd. `instant`: drawn on CAST for that long.
	[17207] = { name = "Whirlwind", zones = { "The Black Morass" }, instant = 2.1,
	            spec = { shape = "circle", radius = 8, r = 1, g = 0.5, b = 0.2, fill = 0.2 } },
	-- Black Morass: Infinite Rift-Lord. Instant cast; the hit (15589, 8 yd) comes
	-- 2.1-3.0 s later in the logs, hits measured up to ~7 yd.
	[24236] = { name = "Whirlwind (Rift-Lord)", zones = { "The Black Morass" }, instant = 3.1,
	            spec = { shape = "circle", radius = 8, r = 1, g = 0.5, b = 0.2, fill = 0.2 } },

	-- Onyxia's Lair: Onyxia (2 s cast, 45 yd). Same targeting as Shadow Flame, whose
	-- width was measured (~120 deg); Onyxia's own logs have too few samples.
	-- `ground`: laid over her lair's uneven floor, which hid most of the flat cones.
	[18435] = { name = "Flame Breath (Onyxia)", zones = { "Onyxia's Lair" },
	            spec = { shape = "cone", radius = 45, angle = 120, r = 1, g = 0.3, b = 0, fill = 0.2, turn = true, ground = true } },
	-- Onyxia (1 s cast, 20 yd, knockback)
	[18500] = { name = "Wing Buffet (Onyxia)", zones = { "Onyxia's Lair" },
	            spec = { shape = "cone", radius = 20, angle = 120, r = 0.3, g = 0.7, b = 1, fill = 0.2, turn = true, ground = true } },
	-- Onyxia, phase 2 (3 s cast): 8 yd splash around her target. `onTarget`: drawn
	-- on the cast's target so that player and those near them can move apart.
	[18392] = { name = "Fireball (Onyxia)", zones = { "Onyxia's Lair" }, onTarget = true,
	            spec = { shape = "circle", radius = 8, r = 1, g = 0.45, b = 0, fill = 0.2 } },
	-- Onyxian Warder trash: instant Fire Nova, 20 yd. Logs: each Warder recasts it
	-- 14.0-15.9 s after its previous one (mostly ~14.2). `every`: after each cast,
	-- drawn from `every` s later for `window` s (until the next cast removes it).
	-- The first nova of each Warder can't be predicted and is not drawn.
	[20203] = { name = "Fire Nova (Onyxian Warder)", zones = { "Onyxia's Lair" }, every = 12.8, window = 4,
	            spec = { shape = "circle", radius = 20, r = 1, g = 0.35, b = 0, fill = 0.12 } },

	-- Blackwing Lair: Death Talon Hatcher and Blackwing Spellbinder (2 s cast). Aimed at
	-- where the caster's target stands when the cast starts: logs put the hits within
	-- ~5 yd of that spot. `atCasterTarget`: a fixed circle there for the cast; the
	-- 8 s fire that follows is drawn from the ground list.
	[22275] = { name = "Flamestrike", zones = { "Blackwing Lair" }, atCasterTarget = true,
	            spec = { shape = "circle", radius = 5, r = 1, g = 0.5, b = 0, fill = 0.2 } },
	-- Blackwing Lair: Blackwing Technician Bomb (1.5 s cast, 5 yd). Thrown at the spot
	-- where its target stood when the cast started, then flies there: hits come up to
	-- ~2 s after the cast ends. `landing`: the circle stays that long after the cast,
	-- one per throw (a Technician starts the next one right away).
	[22334] = { name = "Bomb (Blackwing Technician)", zones = { "Blackwing Lair" }, atCasterTarget = true, landing = 2.2,
	            spec = { shape = "circle", radius = 5, r = 1, g = 0.2, b = 0.2, fill = 0.25 } },
	-- Blackwing Lair: Death Talon Wyrmguard War Stomp, instant, 15 yd (hits up to ~15),
	-- recast every 8-14 s. Razorgore uses the same spell: `casters` keeps it to the Wyrmguards.
	-- The first one comes 7.8-8.0 s after the Wyrmguard's pull (94 in the BWL logs).
	[24375] = { name = "War Stomp (Wyrmguard)", zones = { "Blackwing Lair" }, every = 7.5, window = 7,
	            casters = { ["Death Talon Wyrmguard"] = true },
	            mob = "Death Talon Wyrmguard", firstFrom = 6.5, firstUntil = 8.5,
	            spec = { shape = "circle", radius = 15, r = 1, g = 0.75, b = 0.2, fill = 0.12 } },
	-- Blackwing Lair: Wyrmguard's Brood Power: Bronze on its target (the tank): stunned,
	-- it spins and hits everyone within 10 yd every second (22311, cast by the tank;
	-- hits stop at 10 yd), usually for 4.5-5 s. Drawn on the tank from the debuff,
	-- kept up by each spin hit and gone ~1.6 s after the last one.
	-- (cyan, so the spinning tank is not mistaken for the orange War Stomp range)
	[22291] = { name = "Brood Power: Bronze", zones = { "Blackwing Lair" }, instant = 5.2, onTarget = true,
	            group = "bronze", refresh = true,
	            spec = { shape = "circle", radius = 10, r = 0.2, g = 0.85, b = 1, fill = 0.2 } },
	[22311] = { name = "Brood Power: Bronze (spin)", zones = { "Blackwing Lair" }, instant = 1.6,
	            group = "bronze", refresh = true,
	            spec = { shape = "circle", radius = 10, r = 0.2, g = 0.85, b = 1, fill = 0.2 } },

	-- Blackwing Lair: Razorgore the Untamed (BWL logs, phase 2):
	-- Fireball Volley (22425, 2 s cast) hits everyone within 45 yd: drawn during the cast.
	-- The Death Talon Wyrmkin trash casts it too: only Razorgore's is drawn.
	[22425] = { name = "Fireball Volley (Razorgore)", zones = { "Blackwing Lair" },
	            casters = { ["Razorgore the Untamed"] = true },
	            spec = { shape = "circle", radius = 45, r = 1, g = 0.4, b = 0, fill = 0.05, edge = 0.7 } },
	-- Conflagration (23023, instant): a 30 yd cone in front (hits within 60 deg of his
	-- facing, up to ~32 yd = 120 deg), every 16-25 s (mostly 16-20): drawn 15-20 s
	-- after each. His War Stomp (24375, instant, 15 yd; hits stop at 15) comes exactly
	-- 10.0 s after a Conflagration (8 of 10 stomps): drawn 7.5-10.5 s after each one.
	-- His pull is minutes before he is free: the first Conflagration of phase 3 (2.1-6.1
	-- s after the 20th egg in the logs) is drawn from the Razorgore module (ExpectCast).
	[23023] = { name = "Conflagration (Razorgore)", zones = { "Blackwing Lair" }, every = 15, window = 5,
	            casters = { ["Razorgore the Untamed"] = true },
	            after = { delay = 7.5, length = 3,
	                      spec = { shape = "circle", radius = 15, r = 1, g = 0.75, b = 0.2, fill = 0.12 } },
	            spec = { shape = "cone", radius = 30, angle = 120, r = 1, g = 0.3, b = 0, fill = 0.15, turn = true } },

	-- (Razzashi Adder's Venom Spit, 24011, is not drawn: its cone was removed after the
	-- 24 Nov ZG, where it was in the way more than it helped.)
	-- Zul'Gurub: Gahz'ranka (2 s cast, 20 yd)
	[16099] = { name = "Frost Breath (Gahz'ranka)", zones = { "Zul'Gurub" },
	            spec = { shape = "cone", radius = 20, angle = 120, r = 0.3, g = 0.7, b = 1, fill = 0.2, turn = true } },
	-- Zul'Gurub: Mad Servant (2 s cast, 5 yd), aimed like the BWL Hatchers' (logs: hits
	-- within ~5 yd of where the target stood at the start); the fire after is a ground area
	[24612] = { name = "Flamestrike (Mad Servant)", zones = { "Zul'Gurub" }, atCasterTarget = true,
	            spec = { shape = "circle", radius = 5, r = 1, g = 0.5, b = 0, fill = 0.2 } },
	-- Zul'Gurub: Gurubashi Bat Rider (3 s cast, 10 yd). The bomb lands where the bat was
	-- when the cast started (logs: hits 0-10 yd from there, 13-34 yd from where it is at
	-- the end). `atCaster`: a fixed circle at the caster's start position for the cast.
	[24024] = { name = "Unstable Concoction (Bat Rider)", zones = { "Zul'Gurub" }, atCaster = true,
	            spec = { shape = "circle", radius = 10, r = 1, g = 0.3, b = 0.1, fill = 0.2 } },
	-- Karazhan halls: Lord Blackwald II and Dark Rider Champion (1.5 s cast, 8 yd around)
	[57066] = { name = "Reaver Storm", zones = K10_ZONES,
	            spec = { shape = "circle", radius = 8, r = 0.8, g = 0.2, b = 0.2, fill = 0.2 } },
	-- Azuregos (Azshara): Frost Breath, cast, 30 yd cone (Spell.dbc); width as the
	-- breaths measured in BWL (no log of this fight yet)
	[21099] = { name = "Frost Breath (Azuregos)", zones = { "Azshara" },
	            spec = { shape = "cone", radius = 30, angle = 120, r = 0.3, g = 0.7, b = 1, fill = 0.2, turn = true } },

	-- Molten Core: Magmadar's Lava Bomb (instant, at a player or a totem). The fire it
	-- leaves burns everyone in it (Conflagration 19428, 5 yd). MC logs (120 bombs):
	-- the burn is caught 0-5 yd from where the target stood, mostly in the first 2 s
	-- but up to ~15 s after the bomb. `atTargetFor`: a ground circle there that long.
	[19411] = { name = "Lava Bomb (Magmadar)", zones = { "Molten Core" }, atTargetFor = 15,
	            spec = { shape = "circle", radius = 5, r = 1, g = 0.35, b = 0, fill = 0.25 } },
	[20474] = { name = "Lava Bomb (Magmadar)", zones = { "Molten Core" }, atTargetFor = 15,
	            spec = { shape = "circle", radius = 5, r = 1, g = 0.35, b = 0, fill = 0.25 } },

	-- Molten Core: Lava Elemental's Pyroclast Barrage (instant cone, 20 yd). MC logs
	-- (129 casts): 12-15 s between two (mostly 12 or 14); 412 hits, most within 45 deg
	-- of its facing, tailing off to 60 (120 deg), up to 20 yd. Drawn 11-15 s after each.
	-- The first one came 6-11 s after the first combat event on the elemental in the
	-- logs (12-15 s after the pull in game): drawn from 6 s after each elemental's
	-- pull until it comes (at most 15 s), see `mob` / `firstFrom` / `firstUntil`.
	-- Measured again from UNIT_COMBAT (Dec logs): 4.7-9.7 s for most (a few 17-36 s),
	-- so from 4.5 s.
	[19641] = { name = "Pyroclast Barrage (Lava Elemental)", zones = { "Molten Core" }, every = 11, window = 4,
	            mob = "Lava Elemental", firstFrom = 4.5, firstUntil = 15,
	            spec = { shape = "cone", radius = 20, angle = 120, r = 1, g = 0.4, b = 0, fill = 0.15, turn = true } },
	-- Molten Core: Smoldaris' Gout of Flame, an 8 s channel of a frontal cone (47376,
	-- Spell.dbc 50 yd; hits seen up to 36 yd, within 60 deg of his facing = 120 deg).
	-- Logs: first 11-13 s after the pull, then every 11-15 s. Drawn while it lasts,
	-- 10-15 s after each, and for the first one 9-14.5 s after his pull (first casts
	-- 10.1-14.1 s after UNIT_COMBAT in the Dec logs: the window ended too soon).
	[47377] = { name = "Gout of Flame (Smoldaris)", zones = { "Molten Core" }, every = 10, window = 5, during = 8.5,
	            mob = "Smoldaris", firstFrom = 9, firstUntil = 14.5,
	            spec = { shape = "cone", radius = 50, angle = 120, r = 1, g = 0.3, b = 0, fill = 0.12, turn = true } },
	-- (Basalthar's Wide Backhand is kept behind him for the whole fight by the Twin
	-- Golems module: no one should stand there at any time.)

	-- Measured with tools/chronicle_areas.py on the Nov 2026 Chronicle logs (MC 10,
	-- BWL 10, Onyxia 11); "95%" = 95% of the hits on players within that distance.
	-- Molten Core: Molten Giant's Smash, instant, 10 yd (95% within 9.6, ~11 players a
	-- cast). First 7.5-8.1 s after its pull (41), then every 9.3-11.0 s (21).
	-- On the test server the first comes 6.3 s after the combat flag (4 pulls): from 4.5.
	[18944] = { name = "Smash (Molten Giant)", zones = { "Molten Core" }, every = 9, window = 2.5,
	            mob = "Molten Giant", firstFrom = 4.5, firstUntil = 9,
	            spec = { shape = "circle", radius = 10, r = 0.85, g = 0.6, b = 0.2, fill = 0.15 } },
	-- Molten Core: Molten Destroyer's Massive Tremor, instant, 13 yd (95% within 12.0,
	-- ~14 players a cast). First 9.6-14.2 s after its pull (31), then every 10.8-12.8 s.
	[19129] = { name = "Massive Tremor (Molten Destroyer)", zones = { "Molten Core" }, every = 10.3, window = 3,
	            mob = "Molten Destroyer", firstFrom = 9, firstUntil = 14.5,
	            spec = { shape = "circle", radius = 13, r = 0.85, g = 0.6, b = 0.2, fill = 0.15 } },
	-- Molten Core: Flamewaker Healer's Shadow Shock, instant, 20 yd (95% within 18.8,
	-- ~17 players a cast). Every 10.9-15.9 s (82); the first (11-54 s in) can't be told.
	[20603] = { name = "Shadow Shock (Flamewaker Healer)", zones = { "Molten Core" }, every = 10.5, window = 5.5,
	            spec = { shape = "circle", radius = 20, r = 0.55, g = 0.25, b = 0.85, fill = 0.1 } },
	-- Molten Core: Blast Wave of the Flamewaker Elites and Majordomo, instant, 10 yd (95%
	-- within 9.5). Every 9.9-14.1 s (117; longer when crowd-controlled). The Elites' first
	-- can't be told (1-17 s after the pull); Majordomo's comes 9.9-10.0 s after his.
	[20229] = { name = "Blast Wave (Flamewaker Elite)", zones = { "Molten Core" }, every = 9.6, window = 5,
	            firsts = { ["Majordomo Executus"] = { 8.5, 10.5 } },
	            spec = { shape = "circle", radius = 10, r = 1, g = 0.4, b = 0, fill = 0.15 } },
	-- Molten Core: Cone of Fire of Flameguards and Ancient Core Hounds, instant 20 yd cone
	-- (95% within 18.0; hits 10+ yd out within 58 deg of the facing = 120 deg). Every
	-- 6.1-8.0 s (91). The first: 4.0-7.0 s after an Ancient Core Hound's pull (a few at
	-- 0.5-3), 11-14.3 s after a Flameguard's (a few later).
	[19630] = { name = "Cone of Fire", zones = { "Molten Core" }, every = 5.8, window = 2.5,
	            firsts = { ["Ancient Core Hound"] = { 3.5, 7.2 }, ["Flameguard"] = { 10.5, 14.5 } },
	            spec = { shape = "cone", radius = 20, angle = 120, r = 1, g = 0.35, b = 0, fill = 0.15, turn = true } },
	-- Molten Core: Sulfuron's Flame Spear, 0.5 s cast, 10 yd around its target (95% within
	-- 11.0 of where the target is when it lands, ~16 players a cast), landing 0.2-1.3 s
	-- after the cast. Drawn on the target from the cast until it has landed.
	[19781] = { name = "Flame Spear (Sulfuron)", zones = { "Molten Core" }, onTarget = true, instant = 1.9, refresh = true,
	            spec = { shape = "circle", radius = 10, r = 1, g = 0.5, b = 0, fill = 0.2 } },

	-- Blackwing Lair: Blackwing Alchemist's Intense Cold pulses every 2.0 s (126) around
	-- it, 8 yd (95% within 7.4, ~20 players a pulse): kept on it while it pulses.
	[36739] = { name = "Intense Cold (Blackwing Alchemist)", zones = { "Blackwing Lair" }, instant = 2.6, refresh = true,
	            spec = { shape = "circle", radius = 8, r = 0.4, g = 0.75, b = 1, fill = 0.15 } },
	-- Blackwing Lair: Death Talon Wyrmkin's Blast Wave, instant, 10 yd (95% within 9.1).
	-- Every 18.5-32.8 s (11 seen); the first (6-83 s in) can't be told.
	[22424] = { name = "Blast Wave (Death Talon Wyrmkin)", zones = { "Blackwing Lair" }, every = 18, window = 15,
	            spec = { shape = "circle", radius = 10, r = 1, g = 0.4, b = 0, fill = 0.12 } },

	-- Onyxia's Lair: Cindarion's Flame Breath, 2 s cast, 45 yd (hits up to 42), every
	-- 14.9-16.1 s. Width drawn as the other dragons' breaths (120 deg): its cast target
	-- isn't where it faces, so the logs can't measure it.
	[33439] = { name = "Flame Breath (Cindarion)", zones = { "Onyxia's Lair" },
	            spec = { shape = "cone", radius = 45, angle = 120, r = 1, g = 0.3, b = 0, fill = 0.2, turn = true } },
}

-- Spells whose first cast comes a fixed time after the mob's pull: mob name -> list
-- of { spell, info, from, untilT }. checkPulls() watches these mobs enter combat
-- (DucielPerf). An `every` spell is otherwise only drawn before its next cast, never
-- before the first one: `mob` + `firstFrom` / `firstUntil` give that window for one
-- caster, `firsts` = { [mob name] = { from, until } } for several (Cone of Fire).
local pullWatch = {}
local function watchPull(mob, spell, info, from, untilT)
	pullWatch[mob] = pullWatch[mob] or {}
	table.insert(pullWatch[mob], { spell = spell, info = info, from = from, untilT = untilT })
end
for spell, info in pairs(castSpells) do
	if info.mob and info.firstFrom then
		watchPull(info.mob, spell, info, info.firstFrom, info.firstUntil)
	end
	if info.firsts then
		for mob, w in pairs(info.firsts) do watchPull(mob, spell, info, w[1], w[2]) end
	end
end
-- mob name -> zone -> true: where each watched mob's spells are drawn (made once
-- instead of walking every entry's zone list on every scan)
local pullZones = {}
for name, entries in pairs(pullWatch) do
	pullZones[name] = {}
	for _, e in ipairs(entries) do
		for _, z in ipairs(e.info.zones) do pullZones[name][z] = true end
	end
end
-- first casts a boss module said were coming (ExpectCast): spell -> { who, untilT,
-- asked, state, done, castAt }, kept after the fight for /bwareasdebug
local expected = {}

-- bumped by ClearCasts: the drawings scheduled before it do nothing when their time comes
local castGen = 0

-- First casts after a pull (castSpells `mob` + `firstFrom` / `firstUntil`, or `firsts`): every scan
-- the watched mobs around (listed about once a second) are checked; when one enters
-- combat, its spell is drawn on it from firstFrom s after that until firstUntil
-- (removed earlier when the cast comes, see onCastEvent). Only a mob seen out of combat
-- before: one first seen already fighting (/reload, joining a fight) has been pulled
-- for an unknown time. Its death or leaving combat drops what was scheduled or drawn.
local pulledMobs = {}   -- mob guid -> its pullWatch entries, while in combat
local idleMobs = {}     -- mob guid -> true: seen out of combat, its pull will be noticed
local pullMobs = {}     -- name -> guids around (refreshed once a second)
local instantDrawn = {} -- key -> GetTime() of the last draw (one draw per cast)

-- the fight of a pulled mob is over for it (dead, or back to idle): nothing of what
-- was to come is drawn on it, what is drawn goes
local function dropPull(guid)
	local self = BigWigsAreas
	for _, e in ipairs(pulledMobs[guid]) do
		local key = "cast" .. e.spell .. guid
		self:CancelScheduledEvent("BigWigsAreaFirst" .. key)
		self:CancelScheduledEvent("BigWigsAreaEvery" .. key)
		self:Remove(self, key)
		instantDrawn[key] = nil
	end
	pulledMobs[guid] = nil
end

-- every scan, in any zone: a mob out of sight ("gone") is left alone, it can't be told
local function checkPulledMobs()
	for guid in pairs(pulledMobs) do
		local state = unitState(guid)
		local ok, inCombat = pcall(UnitAffectingCombat, guid)
		if state == "dead" then
			dropPull(guid)
		elseif not state and ok and not inCombat then
			dropPull(guid) -- (allowed while iterating: only removes this guid)
			idleMobs[guid] = true
		end
	end
end

local function scheduleFirst(guid, e)
	local self = BigWigsAreas
	local key = "cast" .. e.spell .. guid
	-- its first cast came before this scan noticed the pull
	local last = instantDrawn[key]
	if last and GetTime() - last < e.untilT then return end
	local spec, length, gen = e.info.spec, e.untilT - e.from, castGen
	self:ScheduleEvent("BigWigsAreaFirst" .. key, function()
		if gen ~= castGen or friendlyMob(guid) then return end
		-- back to idle since the last scan (dead: Draw draws nothing)
		local ok, inCombat = pcall(UnitAffectingCombat, guid)
		if ok and not inCombat and not unitState(guid) then return end
		self:Draw(self, key, guid, spec, length)
	end, e.from)
end

-- refresh: list the watched mobs around again (once a second)
local function checkPulls(refresh)
	local self = BigWigsAreas
	if not next(pullWatch) or not (self.db and self.db.profile.casts) or not self:CanDraw() then return end
	if not hasCreatureList() then return end
	local zone = currentZone()
	for name, entries in pairs(pullWatch) do
		if pullZones[name][zone] then
			if refresh or not pullMobs[name] then
				pullMobs[name] = self:FindNearbyCreatures(name, 100, nil, SNAPSHOT_SLOW)
			end
			for _, guid in ipairs(pullMobs[name]) do
				local ok, inCombat = pcall(UnitAffectingCombat, guid)
				-- (only a change is looked at closer: idle for the first time, or idle until now)
				local idle = idleMobs[guid] and true or false
				if ok and not pulledMobs[guid] and idle == (inCombat and true or false) and not friendlyMob(guid) then
					if not inCombat then
						idleMobs[guid] = true
					else
						idleMobs[guid] = nil
						pulledMobs[guid] = entries
						for _, e in ipairs(entries) do scheduleFirst(guid, e) end
					end
				end
			end
		end
	end
end

------------------------------
--      Cast watcher        --
------------------------------

local castZones = {}
for _, info in pairs(castSpells) do
	for _, zone in ipairs(info.zones) do castZones[zone] = true end
end

-- a unit token ("target", "raid3target"...) currently showing this GUID, or nil
local function tokenIs(token, guid)
	local ok, exists, g = pcall(UnitExists, token)
	return ok and exists and g == guid
end

local function tokenForGuid(guid)
	for i = 1, table.getn(TARGET_TOKENS) do
		if tokenIs(TARGET_TOKENS[i], guid) then return TARGET_TOKENS[i] end
	end
	for i = 1, GetNumRaidMembers() do
		if tokenIs(RAID_TARGETS[i], guid) then return RAID_TARGETS[i] end
	end
	for i = 1, GetNumPartyMembers() do
		if tokenIs(PARTY_TARGETS[i], guid) then return PARTY_TARGETS[i] end
	end
	return nil
end

local throwCount = 0 -- unique keys for thrown spells (several can be in the air)

-- world position of the caster's current target (who a "cast at a position" spell
-- such as Flamestrike or a Technician's Bomb is aimed at), or nil. The caster has to
-- be someone's target or mouseover so that its own target can be read.
local function casterTargetPosition(caster)
	if type(DP_UnitWorldPosition) ~= "function" then return nil end
	-- DucielPerf DP_UnitTarget (if present): any visible unit's target, without
	-- anyone having the caster targeted
	if type(DP_UnitTarget) == "function" then
		local ok, tguid = pcall(DP_UnitTarget, caster)
		if ok and type(tguid) == "string" and tguid ~= "" and tguid ~= "0x0000000000000000" then
			local ok2, x, y, z = pcall(DP_UnitWorldPosition, tguid)
			if ok2 and x and y then return x, y, z end
		end
	end
	local token = tokenForGuid(caster)
	if not token then return nil end
	local ok, exists, tguid = pcall(UnitExists, token .. "target")
	if not (ok and exists) then return nil end
	local ok2, x, y, z = pcall(DP_UnitWorldPosition, tguid or (token .. "target"))
	if ok2 and x and y then return x, y, z end
	return nil
end

local function onCastEvent(caster, target, action, spell, castTime)
	local info = castSpells[spell]
	if not info or not caster then return end
	local self = BigWigsAreas
	if not (self.db and self.db.profile.casts) then return end
	if info.casters and not isOneOf(caster, info.casters) then return end
	local key = "cast" .. spell .. caster
	if friendlyMob(caster) then
		-- enslaved / mind-controlled: nothing of it is drawn, and what was is dropped
		self:CancelScheduledEvent("BigWigsAreaEvery" .. key)
		self:CancelScheduledEvent("BigWigsAreaFirst" .. key)
		self:Remove(self, key)
		return
	end
	if info.atTargetFor then
		-- instant, leaves something on the ground where its target stands now
		-- (Magmadar's Lava Bomb): one ground circle per throw, for atTargetFor s
		if action ~= "START" and action ~= "CAST" then return end
		if not target or target == "" or target == "0x0000000000000000" then return end
		if not castZones[realZone()] then return end
		if type(DP_UnitWorldPosition) ~= "function" then return end
		local now = GetTime()
		local once = key .. target
		if instantDrawn[once] and now - instantDrawn[once] < 1 then return end -- START then CAST
		instantDrawn[once] = now
		local ok, x, y, z = pcall(DP_UnitWorldPosition, target)
		if not (ok and x and y) then return end
		throwCount = throwCount + 1
		self:DrawAt(self, key .. ":" .. throwCount, x, y, z, info.spec, info.atTargetFor)
		return
	end
	if info.every then
		-- instant spell recast on a fixed timer by each mob: draw it before the next one.
		-- A channel (Gout of Flame) is only sent as CHANNEL.
		if action ~= "START" and action ~= "CAST" and action ~= "CHANNEL" then return end
		if not castZones[realZone()] then return end
		local now = GetTime()
		if instantDrawn[key] and now - instantDrawn[key] < 1 then return end
		instantDrawn[key] = now
		local e = expected[spell]
		if e and not e.castAt and now >= e.asked then e.castAt = now end -- (for /bwareasdebug)
		self:CancelScheduledEvent("BigWigsAreaFirst" .. key) -- the first cast came before its drawing
		self:Remove(self, key) -- this cast is the one the circle was warning about
		-- `during`: also drawn now, for as long as the spell hits (a channel)
		if info.during then self:Draw(self, key, caster, info.spec, info.during) end
		local gen = castGen
		self:ScheduleEvent("BigWigsAreaEvery" .. key, function()
			if gen ~= castGen then return end
			local ok, dead = pcall(UnitIsDead, caster)
			if ok and dead then return end
			if friendlyMob(caster) then return end -- enslaved meanwhile
			self:Draw(self, key, caster, info.spec, info.window)
		end, info.every)
		-- `after`: another spell this one is followed by at a fixed time (Razorgore's
		-- War Stomp 10 s after his Conflagration), drawn on the caster before it
		if info.after then
			local a = info.after
			local afterKey = "after" .. spell .. caster
			self:ScheduleEvent("BigWigsAreaAfter" .. afterKey, function()
				if gen ~= castGen then return end
				local ok, dead = pcall(UnitIsDead, caster)
				if ok and dead then return end
				self:Draw(self, afterKey, caster, a.spec, a.length)
			end, a.delay)
		end
	elseif info.instant then
		-- instant or channeled spell whose hit comes later. Whirlwind is channeled:
		-- SuperWoW sends START (cast time 0) then CHANNEL (with the channel length),
		-- not CAST, so draw on whichever comes first and don't redraw for the others.
		if action ~= "START" and action ~= "CHANNEL" and action ~= "CAST" then return end
		if not castZones[realZone()] then return end
		-- on the caster, or on the unit the spell was cast on (a debuff)
		local who = caster
		if info.onTarget then
			who = target
			if not who or who == "" or who == "0x0000000000000000" then return end
		end
		-- spells sharing a `group` share one drawing per unit (Brood Power: Bronze
		-- on the tank and its spin hits, cast by the tank itself every second)
		if info.group then key = "cast" .. info.group .. who end
		local now = GetTime()
		if instantDrawn[key .. spell] and now - instantDrawn[key .. spell] < 0.5 then return end
		instantDrawn[key .. spell] = now
		local duration = info.instant
		if action == "CHANNEL" and castTime and castTime > 0 then
			duration = castTime / 1000 + 0.2
		end
		-- `refresh`: already drawn, only push its end back (no flicker)
		if info.refresh and self:Extend(self, key, duration) then return end
		self:Draw(self, key, who, info.spec, duration)
	elseif action == "START" then
		if not castZones[realZone()] then return end
		if info.atCasterTarget then
			-- cast at the spot where the caster's target stands now; the circle stays
			-- there even if that player moves (Flamestrike)
			local x, y, z = casterTargetPosition(caster)
			if x then
				if info.landing then
					-- one circle per throw, left to land after the cast ends
					throwCount = throwCount + 1
					key = key .. ":" .. throwCount
					self:DrawAt(self, key, x, y, z, info.spec, (castTime or 1500) / 1000 + info.landing)
				else
					-- the cast dies with its caster: so does the circle
					self:DrawAt(self, key, x, y, z, info.spec, (castTime or 2000) / 1000 + 0.3, caster)
				end
			end
			return
		end
		if info.atCaster then
			-- dropped where the caster is now, even if it moves on (Bat Rider bombs)
			if type(DP_UnitWorldPosition) ~= "function" then return end
			local ok, x, y, z = pcall(DP_UnitWorldPosition, caster)
			if ok and x and y then
				-- the caster may fly (bats): draw on the ground below it
				if type(DP_GroundHeight) == "function" then
					local ok2, gz = pcall(DP_GroundHeight, x, y, z)
					if ok2 and type(gz) == "number" then z = gz end
				end
				self:DrawAt(self, key, x, y, z, info.spec, (castTime or 3000) / 1000 + 0.3, caster)
			end
			return
		end
		-- on the caster, or on the cast's target (Fireball splash)
		local who = caster
		if info.onTarget then
			who = target
			if not who or who == "" or who == "0x0000000000000000" then return end
		end
		-- drawn until the cast ends; removed early on CAST/FAIL
		self:Draw(self, key, who, info.spec, (castTime or 2000) / 1000 + 0.3)
	elseif (action == "CAST" or action == "FAIL") and not info.landing then
		-- (thrown spells keep their circle until they land; removed by their timer)
		self:Remove(self, key)
	end
end

-- A boss module knows when the first cast of an `every` spell is due, which the
-- cast watcher can't (it only predicts a cast from the one before): Razorgore's
-- first Conflagration after he is freed. Draws the spell's area on `who` (a name,
-- unit or GUID) from `from` s from now until `untilT` s from now, under the same key
-- as the cast watcher's own drawings: the cast removes it when it comes.
-- Nothing is drawn if that mob cast it since the call, or within `every` s before
-- (the usual prediction already covers its next one). While the mob can't be found,
-- or still shows friendly (Razorgore is let go by his controller at that very moment,
-- and his faction may change a moment after the emote), it is tried again every
-- EXPECT_RETRY s. A second call while one is running is ignored (phase 3 seen from the
-- 20th egg, then from the emote). /bwareasdebug shows what happened.
local EXPECT_RETRY = 0.25

local function tryExpected(spell)
	local self = BigWigsAreas
	local e = expected[spell]
	local info = castSpells[spell]
	if not e or e.done or not info then return end
	local left = e.asked + e.untilT - GetTime()
	if left <= 0.2 then
		e.done = true
		e.state = "gave up (" .. e.state .. ")"
		return
	end
	local guid = resolveTarget(e.who)
	if type(guid) ~= "string" or string.sub(guid, 1, 2) ~= "0x" then
		e.state = "waiting: " .. tostring(e.who) .. " not found"
	elseif friendlyMob(guid) then
		e.state = "waiting: " .. tostring(e.who) .. " still friendly"
	else
		e.done = true
		local key = "cast" .. spell .. guid
		local last = instantDrawn[key]
		if last and (last >= e.asked or e.asked - last < info.every) then
			e.state = string.format("not drawn: cast %.1f s after the call", last - e.asked)
			return
		end
		local id = self:Draw(self, key, guid, info.spec, left)
		e.state = string.format("drawn on %s for %.1f s%s", guid, left, id and "" or " (waiting to spawn)")
		return
	end
	self:ScheduleEvent("BigWigsAreaExpect" .. spell, tryExpected, EXPECT_RETRY, spell)
end

function BigWigsAreas:ExpectCast(spell, who, from, untilT)
	local info = castSpells[spell]
	if not info or not info.every or not who or not untilT then return end
	if not (self.db and self.db.profile.casts) or not castZones[realZone()] then return end
	local now = GetTime()
	local e = expected[spell]
	if e and now - e.asked < e.untilT then return end
	expected[spell] = { who = who, untilT = untilT, asked = now, state = "scheduled" }
	self:ScheduleEvent("BigWigsAreaExpect" .. spell, tryExpected, from or 0, spell)
end

local function isCastKey(key)
	return string.find(key, "^cast") or string.find(key, "^after")
end

-- The cast areas go, with those still scheduled and what was known of the mobs' pulls:
-- the "casts" option turned off, and RemoveAll (loading screen, "draw" turned off).
function BigWigsAreas:ClearCasts()
	castGen = castGen + 1
	for _, e in pairs(expected) do
		e.done, e.untilT, e.state = true, 0, "cleared"
	end
	for guid in pairs(pulledMobs) do pulledMobs[guid] = nil end
	for guid in pairs(idleMobs) do idleMobs[guid] = nil end
	for name in pairs(pullMobs) do pullMobs[name] = nil end
	for key in pairs(instantDrawn) do instantDrawn[key] = nil end
	local keys = {}
	local function collect(list)
		if not list then return end
		for key in pairs(list) do
			if isCastKey(key) then table.insert(keys, key) end
		end
	end
	collect(unitAreas[self])
	collect(pendingAreas[self])
	collect(pendingSpots[self])
	for _, key in ipairs(keys) do self:Remove(self, key) end
end

local castWatcher = CreateFrame("Frame")
if SUPERWOW_VERSION or SetAutoloot then
	castWatcher:RegisterEvent("UNIT_CASTEVENT")
	castWatcher:SetScript("OnEvent", function()
		onCastEvent(arg1, arg2, arg3, arg4, arg5)
	end)
end

-- for the next files of the plugin
shared.castSpells = castSpells
shared.expected = expected
shared.checkPulledMobs = checkPulledMobs
shared.checkPulls = checkPulls
