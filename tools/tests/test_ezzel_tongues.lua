-- From the addon folder:
--   wowtest . Raids/BWL tools/tests/test_ezzel_tongues.lua
-- Ezzel's "CoT missing!" (issue #164): real module, timers, syncs and WarningSign plugin; only the
-- boss is simulated. The icon stays from 15% to Transmute while Curse of Tongues is missing, with
-- one sound per absence.

wow.advance(6) -- the version query has run, as after a login
SUPERWOW_VERSION = nil

local GUID = "0xF13000FE7C279933"
local ICON = "Interface\\Icons\\Spell_Shadow_CurseOfTounges"
local ACID = "Interface\\Icons\\ABILITY_CREATURE_POISON_06"
local CHARGE = "Interface\\Icons\\ABILITY_MOUNT_MOUNTAINRAM"
local RANK1, RANK2 = 1714, 11719
local TRANSMUTE = "Ezzel Darkbrewer begins to cast Transmute to Gold."

local boss = {} -- visible, health, debuffs, buffs
local raidDead = false
local function isBoss(u) return (u == GUID or u == "raid1target") and boss.visible end
local function player(u)
	if type(u) ~= "string" then return nil end
	u = string.lower(u)
	return u == "player" and "Tester" or (string.find(u, "^raid[1-5]$") and "Raider" .. string.sub(u, 5)) or nil
end
UnitName = function(u) return isBoss(u) and "Ezzel Darkbrewer" or player(u) end
UnitExists = function(u) if UnitName(u) then return 1, isBoss(u) and GUID or nil end end
UnitGUID = nil -- (no events: his health is looked at every 0.5 s)
UnitAffectingCombat = function(u) if UnitName(u) then return 1 end end
UnitIsDead = function(u) if isBoss(u) and boss.health <= 0 then return 1 end end
UnitIsDeadOrGhost = function(u) if player(u) and raidDead then return 1 end end
UnitHealth = function(u) return isBoss(u) and boss.health * 100 or 100 end
UnitHealthMax = function(u) return isBoss(u) and 10000 or 100 end
UnitDebuff = function(u, i)
	local id = isBoss(u) and boss.debuffs[i]
	if id then return "texture", 1, "Curse", id end
end
UnitBuff = function(u, i)
	local id = isBoss(u) and boss.buffs[i]
	if id then return "texture", 1, id end
end
GetNumRaidMembers = function() return 5 end
GetRaidTargetIndex = function() return nil end
SetRaidTarget = function() end
GetRealZoneText = function() return "Blackwing Lair" end

local m = BigWigs:GetModule("Ezzel Darkbrewer")
local alerts, soon = 0, 0
local realSound, realMessage = m.Sound, m.Message
m.Sound = function(self, sound)
	if sound == "Alert" then alerts = alerts + 1 end
	return realSound(self, sound)
end
m.Message = function(self, text, a, b, c)
	if text == "Charge soon!" then soon = soon + 1 end
	return realMessage(self, text, a, b, c)
end

local function shown() return BigWigsWarningSign:GetShown() end
local function visible()
	return shown() == ICON and BigWigsWarningSign.frames.sign:IsShown() and true or false
end
-- looks at the icon every 0.1 s for t seconds: it must never blink
local function always(want, t, what)
	for i = 1, t * 10 do
		wow.advance(0.1)
		wow.eq(visible(), want, what .. " (after " .. i / 10 .. " s)")
	end
end

local function pull(health, debuffs, buffs)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule("Ezzel Darkbrewer") end
	wow.advance(30) -- (past the sync throttles of the test before)
	boss = { visible = true, health = health or 100, debuffs = debuffs or {}, buffs = buffs or {} }
	raidDead = false
	for _, option in ipairs({ "tongues", "transmute", "precharge", "acid", "charge" }) do m.db.profile[option] = true end
	BigWigs:EnableModule("Ezzel Darkbrewer")
	alerts, soon = 0, 0
	m:Engage() -- (his health is read at once)
	wow.ok(m.engaged, "engaged")
end

wow.test("missing: nothing above 15%, then the icon stays, one sound", function()
	pull(40)
	always(false, 3, "above 15%")
	boss.health = 15.4
	always(false, 2, "at 15.4%")
	wow.eq(alerts, 0, "sounds above 15%")
	boss.health = 15
	wow.advance(0.6)
	always(true, 10, "at 15%")
	boss.health = 11
	always(true, 5, "at 11%")
	wow.eq(alerts, 1, "sounds")
end)

wow.test("present: no icon, no sound", function()
	pull(20, { 12345, RANK2 })
	boss.health = 14
	always(false, 5, "rank 2")
	wow.eq(alerts, 0, "sounds")
end)

wow.test("rank 1 counts", function()
	pull(14, { RANK1 })
	always(false, 5, "rank 1")
	wow.eq(alerts, 0, "sounds")
end)

wow.test("pushed among the buffs by a full debuff list: counts", function()
	pull(14, nil, { 12345, RANK2 })
	always(false, 3, "in the buffs")
	wow.eq(alerts, 0, "sounds")
end)

for name, id in pairs({ ["rank 1"] = RANK1, ["rank 2"] = RANK2 }) do
	local id = id
	wow.test("cast late (" .. name .. "): the icon goes", function()
		pull(14)
		wow.advance(3)
		wow.ok(visible(), "icon while missing")
		boss.debuffs = { id }
		wow.advance(0.6)
		always(false, 4, "once cast")
		wow.eq(alerts, 1, "sounds")
	end)
end

wow.test("falls off after 15%: icon and sound, again at each absence", function()
	pull(14, { RANK2 })
	wow.advance(2)
	wow.eq(alerts, 0, "sounds while present")
	boss.debuffs = {}
	wow.advance(0.6)
	always(true, 3, "fallen off")
	wow.eq(alerts, 1, "first absence")
	boss.debuffs = { RANK2 }
	wow.advance(0.6)
	always(false, 2, "cast again")
	boss.debuffs = {}
	wow.advance(0.6)
	always(true, 3, "fallen off again")
	wow.eq(alerts, 2, "second absence")
end)

for _, transmute in ipairs({ true, false }) do
	local transmute = transmute
	wow.test("Transmute begins (its own option " .. (transmute and "on" or "off") .. "): over", function()
		pull(12)
		m.db.profile.transmute = transmute
		wow.advance(2)
		wow.ok(visible(), "icon before")
		wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", TRANSMUTE)
		wow.ok(not visible(), "gone at once")
		boss.health = 6
		always(false, 8, "after Transmute")
		wow.eq(alerts, 1, "sounds")
	end)
end

wow.test("falls off during Transmute: nothing", function()
	pull(12, { RANK2 })
	wow.advance(1)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", TRANSMUTE)
	boss.debuffs = {}
	always(false, 5, "during Transmute")
	wow.eq(alerts, 0, "sounds")
end)

wow.test("the next pull starts afresh after a Transmute", function()
	pull(12)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", TRANSMUTE)
	wow.advance(2)
	pull(12)
	wow.advance(0.6)
	wow.ok(visible(), "icon"); wow.eq(alerts, 1, "sounds")
end)

wow.test("victory: the icon goes, a dead boss brings no alert", function()
	pull(14)
	wow.advance(2)
	wow.ok(visible(), "icon before")
	boss.health = 0
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Ezzel Darkbrewer dies.")
	wow.advance(1)
	wow.ok(not m.engaged, "ended")
	always(false, 4, "after the death")

	pull(14, { RANK2 })
	wow.advance(2)
	boss.health, boss.debuffs = 0, {}
	always(false, 3, "dead, curse gone, module still on")
	wow.eq(alerts, 0, "sounds")
end)

wow.test("wipe: the icon goes", function()
	pull(14)
	wow.advance(2)
	wow.ok(visible(), "icon before")
	raidDead = true
	wow.fire("CHAT_MSG_COMBAT_FRIENDLY_DEATH", "Raider1 dies.")
	wow.advance(12)
	wow.ok(not m.engaged, "reset")
	always(false, 4, "after the wipe")
	wow.eq(alerts, 1, "sounds")
end)

wow.test("module turned off: the icon goes", function()
	pull(14)
	wow.advance(2)
	wow.ok(visible(), "icon before")
	BigWigs:DisableModule("Ezzel Darkbrewer")
	always(false, 4, "module off")
end)

wow.test("the option commands it all, in the middle of the fight too", function()
	pull(20)
	m.db.profile.tongues = false
	boss.health = 14
	always(false, 3, "option off")
	wow.eq(alerts, 0, "sounds, option off")
	m.db.profile.tongues = true
	wow.advance(0.6)
	wow.ok(visible(), "option on")
	m.db.profile.tongues = false
	wow.advance(0.6)
	always(false, 3, "option off again")
	wow.eq(alerts, 1, "sounds")
end)

wow.test("boss out of reach: no icon, no second sound when he is back", function()
	pull(14)
	wow.advance(2)
	boss.visible = false
	wow.advance(0.6)
	always(false, 3, "out of reach")
	boss.visible = true
	wow.advance(0.6)
	always(true, 2, "back")
	wow.eq(alerts, 1, "sounds")
end)

wow.test("the acid and charge icons still show, then this one is back", function()
	pull(14)
	wow.advance(2)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Acid Bomb.")
	wow.eq(shown(), ACID, "acid")
	wow.advance(0.7)
	wow.eq(shown(), ACID, "acid, after a check")
	wow.advance(1.2)
	wow.ok(visible(), "back after the acid")
	wow.fire("CHAT_MSG_RAID_BOSS_EMOTE", "Ton'Raka begins charging Tester!")
	wow.eq(shown(), CHARGE, "charge")
	boss.debuffs = { RANK2 }
	wow.advance(1)
	wow.eq(shown(), CHARGE, "charge, the curse cast meanwhile")
	boss.debuffs = {}
	wow.advance(4)
	wow.ok(visible(), "back after the charge")
end)

wow.test("charge soon: at 80, 55 and 30%, never near Transmute", function()
	pull(100)
	for health = 100, 1, -1 do
		boss.health = health
		wow.advance(0.6)
	end
	wow.eq(soon, 3, "charge soon messages")
	pull(14)
	wow.advance(5)
	wow.eq(soon, 1, "engaged at 14%")
end)

wow.test("Test(): the icon shows without a boss", function()
	pull(100)
	boss.visible = false
	BigWigs:DisableModule("Ezzel Darkbrewer")
	m:Test()
	wow.advance(32)
	wow.eq(alerts, 0, "sounds before")
	wow.advance(1.8)
	wow.ok(visible(), "icon"); wow.eq(alerts, 1, "sounds")
	wow.advance(0.6)
	always(false, 5, "after Transmute")
	wow.advance(10)
	wow.ok(not m.engaged, "test over")
end)

wow.done()
