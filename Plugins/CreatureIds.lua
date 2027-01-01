assert(BigWigs, "BigWigs not found!")

-- Creature numbers (entries), the same in every client language, for the creature lookups of
-- Plugins/Areas.lua: DucielPerf after 1.2 gives the number of each creature it lists. With an
-- older DLL they are not used and creatures are told by their name alone.
--
-- Where they come from (checked 19 Dec 2026), never from memory:
--   logs  the GUID of "UNIT_INFO" lines in the OctoWoW combat logs (0xF130 + entry on 6 hex
--         digits + counter) next to the name on the same line: Oct-Dec 2026, 887 logs
--   db    creature_template of the server's published database
--         (github.com/tortoise-wow/tortoise-wow, 48cb227). It names the 464 entries it shares
--         with the logs the same way, but lacks OctoWoW's own ones
--   web   wowhead.com/classic/npc=<entry>
-- A name missing here is simply looked up by name: add an entry only from such a source.
-- Left out on purpose: the Corrupted whelps of BWL, whose names and numbers do not match in
-- the logs (14022-14025, each seen under the four names).
BigWigs.creatureIds = {
	-- Molten Core (logs + db)
	["Ancient Core Hound"] = { 11673 },
	["Core Rager"] = { 11672 },
	["Firesworn"] = { 12099 },
	["Flameguard"] = { 11667 },
	["Flamewaker Elite"] = { 11664 },
	["Flamewaker Healer"] = { 11663 },
	["Flamewaker Protector"] = { 12119 },
	["Gehennas"] = { 12259 }, -- db only
	["Large Incendic Egg"] = { 52147 }, -- logs only
	["Lava Elemental"] = { 12076 },
	["Lava Reaver"] = { 12100 },
	["Lava Spawn"] = { 12265 },
	["Majordomo Executus"] = { 12018 },
	["Molten Destroyer"] = { 11659 },
	["Molten Giant"] = { 11658 },
	["Shazzrah"] = { 12264 },
	["Small Incendic Egg"] = { 52146 }, -- logs only
	["Smoldaris"] = { 65021 }, -- logs only

	-- Blackwing Lair (logs + db)
	["Blackwing Alchemist"] = { 51233 }, -- logs only
	["Blackwing Guardsman"] = { 14456 },
	["Blackwing Legionnaire"] = { 12416 },
	["Broodlord Lashlayer"] = { 12017 },
	["Chromaggus"] = { 14020 },
	["Corrupted Fire Nova Totem V"] = { 14662 },
	["Corrupted Stoneskin Totem VI"] = { 14663 },
	["Corrupted Healing Stream Totem V"] = { 14664 },
	["Corrupted Windfury Totem III"] = { 14666 },
	["Death Talon Captain"] = { 12467 },
	["Death Talon Dragonspawn"] = { 12422 },
	["Death Talon Overseer"] = { 12461 },
	["Death Talon Wyrmguard"] = { 12460 },
	["Ezzel Darkbrewer"] = { 65148 }, -- logs only
	["Nefarian"] = { 11583 },
	["Razorgore the Untamed"] = { 12435 },
	["Shadowflame Jet"] = { 29476 },   -- logs only
	["Shadowflame Spark"] = { 65151 }, -- logs only
	["Vaelastrasz the Corrupt"] = { 13020 },

	-- Onyxia's Lair (logs + db)
	["Onyxia"] = { 10184 },
	["Onyxian Flamespawn"] = { 49017 }, -- logs only
	["Onyxian Warder"] = { 12129, 40068 }, -- two kinds (40068: logs only)

	-- Zul'Gurub, Tower of Karazhan (logs + db)
	["Gurubashi Bat Rider"] = { 14750 },
	["Dark Rider Champion"] = { 61204 },
	["Grellkin Channeler"] = { 61197 },
	["Phantom Servant"] = { 61205 },
	["Skitterweb Egg"] = { 30008 },

	-- no log of these yet: db + web
	["Anubisath Defender"] = { 15277 },
	["Glob of Viscidus"] = { 15667 }, -- db only
	["Anubisath Sentinel"] = { 15264 },
	["Anubisath Warder"] = { 15311 },
	["Death Lord"] = { 16861 },
	["Deathknight Captain"] = { 16145 },
	["Deathknight Cavalier"] = { 16163 },
	["Dream Fog"] = { 15224 },
	["Hive'Zara Soldier"] = { 15320 },
	["Qiraji Brainwasher"] = { 15247 },
	["Qiraji Champion"] = { 15252 },
	["Qiraji Mindslayer"] = { 15246 },
	["Shade of Taerar"] = { 15302 },
	["The Prophet Skeram"] = { 15263 },
	["Viscidus"] = { 15299 }, -- db only
	-- creatures of this server, no log: db + `.lookup creature` on a test server in game
	["Lurking Shadow"] = { 81266 },
	["Sanctum Dragonkin"] = { 60743 },
	["Sanctum Dreamer"] = { 60742 },
	["Sanctum Supressor"] = { 61212 },
	["Sanctum Wyrm"] = { 60744 },
	["Sanctum Wyrmkin"] = { 60745 },
}

-- entry -> its English name, and, when Babble-Boss translates it, the name the modules of this
-- client ask for (module.translatedName), which may differ from what the client shows
BigWigs.creatureNames = {}
BigWigs.creatureLocalNames = {}

local BB = AceLibrary("Babble-Boss-2.2")
-- a name asked for -> its entries: the English names and their translations
local idsByName = {}
for name, entries in pairs(BigWigs.creatureIds) do
	local translated = BB:HasTranslation(name) and BB[name] or name
	for _, n in ipairs(translated ~= name and { name, translated } or { name }) do
		idsByName[n] = idsByName[n] or {}
		for _, entry in ipairs(entries) do table.insert(idsByName[n], entry) end
	end
	for _, entry in ipairs(entries) do
		BigWigs.creatureNames[entry] = name
		if translated ~= name then BigWigs.creatureLocalNames[entry] = translated end
	end
end

-- the entries of a creature, from its English name or the translation the modules use, or nil
function BigWigs:GetCreatureIds(name)
	return idsByName[name]
end
