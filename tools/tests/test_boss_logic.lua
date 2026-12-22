-- From the addon folder: wowtest . Raids/BWL Raids/UBRS Raids/Karazhan tools/tests/test_boss_logic.lua
-- Ezzel read by his real GUID, Howlfang's yell at 50% health, Rend tried again after a wipe,
-- Drakkisath's guards dead before the pull, Emberseer's own Fire Nova.

wow.advance(20)

local log
local function start(name)
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	log = {}
	for _, k in ipairs({ "Bar", "Message", "RemoveBar", "WarningSign" }) do
		local kind = k
		m[k] = function(self, a, b) table.insert(log, { kind, a, b }) end
	end
	return m
end
local function said(kind, text)
	local n = 0
	for _, e in ipairs(log) do if e[1] == kind and (not text or e[2] == text) then n = n + 1 end end
	return n
end
local function T(name) return AceLibrary("AceLocale-2.2"):new("BigWigs" .. name) end

wow.test("Ezzel: another GUID than the one of the logs", function()
	local found, health = {}, {}
	local find, percent = BigWigsAreas.FindNearbyCreatures, BigWigs.GetHealthPercent
	BigWigsAreas.FindNearbyCreatures = function(self, name) return name == "Ezzel Darkbrewer" and found or {} end
	BigWigs.GetHealthPercent = function(self, guid) return health[guid] end
	local m = start("Ezzel Darkbrewer")
	local preCharge = T("Ezzel Darkbrewer")["msg_preCharge"]
	found, health = { "0xF13000FE7C000042" }, { ["0xF13000FE7C000042"] = 79 }
	m:Engage()
	wow.advance(1)
	wow.eq(said("Message", preCharge), 1)
	BigWigs:DisableModule("Ezzel Darkbrewer")
	-- too far at the pull: found later
	m = start("Ezzel Darkbrewer")
	found = {}
	m:Engage()
	wow.advance(1)
	wow.eq(said("Message", preCharge), 0)
	found = { "0xF13000FE7C000042" }
	wow.advance(1)
	wow.eq(said("Message", preCharge), 1)
	BigWigs:DisableModule("Ezzel Darkbrewer")
	-- nothing to find him with: the GUID of the logs
	m = start("Ezzel Darkbrewer")
	found, health = {}, { ["0xF13000FE7C279933"] = 79 }
	m:Engage()
	wow.advance(1)
	wow.eq(said("Message", preCharge), 1)
	BigWigs:DisableModule("Ezzel Darkbrewer")
	BigWigsAreas.FindNearbyCreatures, BigWigs.GetHealthPercent = find, percent
end)

wow.test("Howlfang: the yell at 50% is not the Bloodfrenzy", function()
	local m = start("Clawlord Howlfang")
	m:Engage()
	local L = T("Clawlord Howlfang")
	wow.fire("CHAT_MSG_MONSTER_YELL", "My pack shall tear you apart, bone by bone!", "Clawlord Howlfang")
	wow.eq(said("Message", L["msg_enrage"]), 0)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Clawlord Howlfang gains Bloodfrenzy.")
	wow.eq(said("Message", L["msg_enrage"]), 1)
	BigWigs:DisableModule("Clawlord Howlfang")
end)

wow.test("Rend: the engage yell again is a new try, the waves start over", function()
	local L = T("Warchief Rend Blackhand")
	start("Warchief Rend Blackhand")
	local function yell() wow.fire("CHAT_MSG_MONSTER_YELL", L["trigger_engage"], "Lord Victor Nefarius") end
	yell()
	wow.eq(said("Bar", L["bar_beforeWave1"]), 1)
	yell() -- the same yell told twice
	wow.eq(said("Bar", L["bar_beforeWave1"]), 1)
	wow.advance(60)
	log = {}
	yell()
	wow.eq(said("Bar", L["bar_beforeWave1"]), 1)
	wow.advance(14)
	wow.eq(said("Bar", L["bar_waves1"]), 1)
	BigWigs:DisableModule("Warchief Rend Blackhand")
end)

wow.test("Drakkisath: a guard dead before the pull is counted", function()
	local L = T("General Drakkisath")
	local m = start("General Drakkisath")
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Chromatic Elite Guard dies.")
	m:Engage()
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Chromatic Elite Guard dies.")
	wow.eq(said("Message", "2" .. L["msg_addDead"]), 1)
	-- a new try counts from 0
	m:TriggerEvent("BigWigs_RebootModule", m:ToString())
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Chromatic Elite Guard dies.")
	wow.eq(said("Message", "1" .. L["msg_addDead"]), 2)
	BigWigs:DisableModule("General Drakkisath")
end)

wow.test("Emberseer: only his own Fire Nova", function()
	local L = T("Pyroguard Emberseer")
	local m = start("Pyroguard Emberseer")
	m:Engage()
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Rage Talon Flamescale's Fire Nova hits you for 300 Fire damage.")
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Fire Nova Totem V's Fire Nova hits Pyroguard Emberseer for 300 Fire damage.")
	wow.eq(said("Bar", L["bar_firenova"]), 0)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Pyroguard Emberseer's Fire Nova hits you for 300 Fire damage.")
	wow.eq(said("Bar", L["bar_firenova"]), 1)
	BigWigs:DisableModule("Pyroguard Emberseer")
end)
wow.done()
