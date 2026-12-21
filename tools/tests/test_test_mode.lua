-- From the addon folder:
--   wowtest --pre tools/tests/pre_lod_packs.lua . tools/tests/test_test_mode.lua
-- /bw testmode: BigWigs stays on outside a raid group, a module enabled in the middle of a fight
-- looks for its boss at once, and nothing goes out to other players. In a raid group, and with
-- the mode off, nothing changes. The tests run in order, in one session. The /reload is in
-- test_test_mode_reload.lua.

local raid = 0
local party = 0
local zone = "Stormwind City"
local fighting = {} -- unit -> in combat
local names = {} -- unit -> name
local sent, printed = {}, {}

local unitName, unitExists = UnitName, UnitExists
local function known(u) return u == "target" or string.find(u, "^raid%d+") or string.find(u, "^party%d") end
UnitName = function(u) if u and known(u) then return names[u] end return unitName(u) end
UnitExists = function(u) if u and known(u) then return names[u] and 1 or nil end return unitExists(u) end
UnitIsDead = function() return nil end
UnitIsCorpse = function() return nil end
UnitIsDeadOrGhost = function(u) return u == "player" and fighting.dead and 1 or nil end
UnitPlayerControlled = function() return nil end
UnitAffectingCombat = function(u) return fighting[u] and 1 or nil end
GetNumRaidMembers = function() return raid end
GetNumPartyMembers = function() return party end
GetRaidRosterInfo = function(i) if i == 1 and raid > 0 then return unitName("player"), 2, 1, 60, "Mage", "MAGE", zone end end
GetRealZoneText = function() return zone end
GetZoneText = function() return zone end
SendAddonMessage = function(prefix, msg, channel) table.insert(sent, prefix .. "|" .. msg .. "|" .. channel) end
SendChatMessage = function(msg, kind) table.insert(sent, kind .. "|" .. msg) end
local add = DEFAULT_CHAT_FRAME.AddMessage
DEFAULT_CHAT_FRAME.AddMessage = function(self, text, a, b, c, d) table.insert(printed, tostring(text)) return add(self, text, a, b, c, d) end

local function count(list, part)
	local n = 0
	for _, text in ipairs(list) do if string.find(text, part, 1, true) then n = n + 1 end end
	return n
end
local function join() raid = 2 wow.fire("CHAT_MSG_SYSTEM", ERR_RAID_YOU_JOINED) wow.advance(10) end
local function leave() raid = 0 wow.fire("CHAT_MSG_SYSTEM", ERR_RAID_YOU_LEFT) wow.advance(10) end
local function enter(name) zone = name wow.fire("ZONE_CHANGED_NEW_AREA") wow.advance(2) end
local function targets(name) names.target = name wow.fire("PLAYER_TARGET_CHANGED") wow.advance(.1) end
local function slash() SlashCmdList[BWSLASH]("testmode") end
for name in pairs(SlashCmdList) do
	for i = 1, 3 do if getglobal("SLASH_" .. name .. i) == "/bw" then BWSLASH = name end end
end
local function active(name) return BigWigs:HasModule(name) and BigWigs:IsModuleActive(name) and true or false end
local function module(name) return BigWigs:GetModule(name) end
-- a new pull: the module off, out of combat, no sync remembered by the throttle
local function calm(name)
	if active(name) then BigWigs:DisableModule(name) end
	names, fighting = {}, {}
	wow.advance(30)
	sent, printed = {}, {}
end

wow.advance(10)

wow.test("off by default: BigWigs is off outside a raid group, without a word", function()
	wow.ok(not BigWigs.db.char.testmode)
	wow.ok(not BigWigs:IsActive())
	enter("Molten Core")
	wow.ok(not BigWigs:IsActive(), "in the raid zone too")
	wow.eq(count(printed, "Test mode"), 0)
end)

wow.test("/bw testmode turns BigWigs on, already in the zone: it is watched at once", function()
	slash()
	wow.ok(BigWigs.db.char.testmode)
	wow.ok(BigWigs:IsActive())
	wow.ok(count(printed, "Test mode is on") == 1, "the player is told")
	wow.ok(BigWigsTargetMonitor.monitoring, "monitoring")
	targets("Incindis")
	wow.ok(active("Incindis"), "Incindis enabled by its target")
end)

wow.test("kept in the saved variables, for this character", function()
	wow.eq(BigWigsDBPerChar.global.testmode, true)
end)

wow.test("module enabled out of combat: not engaged; the pull engages it", function()
	calm("Incindis")
	targets("Incindis")
	wow.advance(2)
	wow.ok(active("Incindis") and not module("Incindis").engaged, "before the pull")
	fighting.player, fighting.target = true, true
	wow.fire("PLAYER_REGEN_DISABLED")
	wow.advance(1)
	wow.ok(module("Incindis").engaged, "at the pull")
end)

wow.test("module enabled in the middle of the fight: engaged at once", function()
	calm("Incindis")
	fighting.player, fighting.target = true, true
	targets("Incindis")
	wow.ok(module("Incindis").engaged)
end)

wow.test("a far boss targeted during another fight: not engaged, and forgotten after it", function()
	calm("Incindis")
	fighting.player = true
	targets("Incindis")
	wow.advance(3)
	wow.ok(active("Incindis") and not module("Incindis").engaged, "the boss is not in combat")
	fighting.player = nil
	wow.fire("PLAYER_REGEN_ENABLED")
	wow.advance(12)
	wow.ok(not module("Incindis"):IsEventScheduled("Incindis_CheckStart"), "no search left running")
	fighting.target = true -- someone else pulls it later
	wow.advance(3)
	wow.ok(not module("Incindis").engaged)
end)

wow.test("after a wipe (dead, the boss still in combat): not engaged", function()
	calm("Incindis")
	fighting.dead, fighting.target = true, true
	targets("Incindis")
	wow.advance(3)
	wow.ok(active("Incindis") and not module("Incindis").engaged)
end)

wow.test("nothing goes out: syncs work for the player alone, chat is shown to them", function()
	party = 1
	calm("Incindis")
	fighting.player, fighting.target = true, true
	targets("Incindis")
	module("Incindis"):Say("on me")
	BigWigs:TriggerEvent("BigWigs_SendSync", "TestModeSync")
	BigWigsGearCheck:AskForTanks()
	wow.advance(10)
	wow.ok(module("Incindis").engaged)
	wow.eq(table.getn(sent), 0, table.concat(sent, " "))
	wow.eq(count(printed, "not sent (SAY): on me"), 1)
	party = 0
end)

wow.test("no module sends chat behind BigWigs:SendChat", function()
	local function walk(dir)
		for _, entry in ipairs(wow.sys.dir(dir)) do
			local path = dir .. "/" .. entry.name
			if entry.dir then
				if not string.find(entry.name, "^%.") then walk(path) end
			elseif string.find(path, "%.lua$") and not string.find(path, "RaidIcon.lua", 1, true) then
				local f = wow.io.open(path, "rb")
				local source = f:read("*a")
				f:close()
				wow.ok(not string.find(source, "SendChatMessage(", 1, true), path)
			end
		end
	end
	walk("./Raids")
	walk("./Plugins")
end)

wow.test("in a raid group, test mode changes nothing: no late engage, syncs and chat go out", function()
	calm("Incindis")
	join()
	sent = {}
	fighting.player, fighting.target = true, true
	targets("Incindis")
	wow.advance(3)
	wow.ok(active("Incindis") and not module("Incindis").engaged, "enabled in combat, not engaged")
	wow.eq(count(sent, "EnableModule Incindis|RAID"), 1)
	wow.eq(count(sent, "BossEngaged"), 0)
	module("Incindis"):Say("on me")
	wow.eq(count(sent, "SAY|on me"), 1)
end)

wow.test("leaving the raid group: BigWigs stays on, and says why", function()
	calm("Incindis")
	leave()
	wow.ok(BigWigs:IsActive())
	wow.eq(count(printed, "Test mode is on"), 1)
end)

wow.test("/bw testmode again, outside a raid group: BigWigs is off, as before", function()
	slash()
	wow.ok(not BigWigs.db.char.testmode)
	wow.ok(not BigWigs:IsActive())
	wow.eq(count(printed, "Test mode is off"), 1)
	wow.eq(BigWigsDBPerChar.global.testmode, nil)
	join()
	wow.ok(BigWigs:IsActive(), "on in a raid group")
	leave()
	wow.ok(not BigWigs:IsActive(), "off after it")
end)

wow.test("mode off in a raid group: BigWigs stays on; enabled in combat, not engaged", function()
	join()
	slash()
	slash()
	wow.ok(BigWigs:IsActive() and not BigWigs.db.char.testmode)
	calm("Incindis")
	fighting.player, fighting.target = true, true
	targets("Incindis")
	wow.advance(3)
	wow.ok(active("Incindis") and not module("Incindis").engaged)
	leave()
	wow.ok(not BigWigs:IsActive())
end)

wow.test("mode off in a solo zone: BigWigs stays on there", function()
	enter("Stratholme")
	wow.ok(BigWigs:IsActive())
	slash()
	slash()
	wow.ok(BigWigs:IsActive())
end)
