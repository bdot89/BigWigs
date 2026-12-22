
local module, L = BigWigs:ModuleDeclaration("Firelord", "Molten Core")

module.revision = 30001
module.enabletrigger = module.translatedName
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.toggleoptions = {"spawnmarks"}
module.trashMod = true
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Molten Core"],
	AceLibrary("Babble-Zone-2.2")["Molten Core"],
}
module.defaultDB = {
	spawnmarks = true,
	bosskill = nil,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Firelord",

	spawnmarks_cmd = "spawnmarks",
	spawnmarks_name = "Mark Lava Spawns",
	spawnmarks_desc = "Put raid marks on the Lava Spawns the Firelords summon (kill them first): Skull, then Cross, Square, Moon, Triangle, Diamond, Circle, Star. A mark on a player or on another Lava Spawn is left alone; a mark on any other mob is taken. Raid leader or assist only. Needs the DucielPerf DLL (finds all the Lava Spawns nearby), or SuperWoW or ClassicAPI (only those targeted or with a nameplate in view); does nothing without one of them.",
} end )

-- Firelords summon Lava Spawns (19392), which split (19569) and must die first.
-- While this module is enabled (someone targeted a Firelord) and you are in
-- combat, the raid leader or an assist marks each living, unmarked Lava Spawn with
-- the first free mark of this list as it appears. Free: not on a raid member and
-- not on another Lava Spawn; a mark on another mob (the pack's Firelord) is taken,
-- since the spawns are the kill priority (Core: MarkCreatures).
local spawnMarkOrder = { 8, 7, 6, 5, 4, 3, 2, 1 }

local function wanted(self)
	return self.db.profile.spawnmarks and UnitAffectingCombat("player")
end

function module:OnEnable()
	self:MarkCreatures("spawns", "Lava Spawn", spawnMarkOrder, wanted)
end

function module:OnEngage()
end

function module:OnDisengage()
	-- Disengage stops every watch: keep marking (it is trash)
	self:MarkCreatures("spawns", "Lava Spawn", spawnMarkOrder, wanted)
end

function module:CheckForWipe()
end
