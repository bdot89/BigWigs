-- From the addon folder:
--   wowtest --pre tools/tests/pre_lod_packs.lua . tools/tests/test_module_cycles.lua
-- AceEvent drops every event registration of a module when it is disabled (issue #162).
-- Whatever the number of times a boss module goes off and on:
-- * the events it registered in OnRegister (a zone event for ten modules, and a yell for
--   Kel'Thuzad) are heard again, once each, unless the player stopped the module by hand or
--   BigWigs is off;
-- * enabled again, by hand or not, it has the registrations of the first time.
-- The tests run in order, in one session.

local AceEvent = AceLibrary("AceEvent-2.0")
local L = AceLibrary("AceLocale-2.2"):new("BigWigs")

local raid = false
local zone, subzone = "Stormwind City", ""
local target, altDown = nil, nil

local unitName, unitExists = UnitName, UnitExists
UnitName = function(u)
	if u == "target" then return target end
	return unitName(u)
end
UnitExists = function(u)
	if u == "target" then return target and 1 or nil end
	return unitExists(u)
end
UnitIsDead = function() return nil end
UnitIsCorpse = function() return nil end
UnitPlayerControlled = function() return nil end
UnitAffectingCombat = function() return nil end
GetNumRaidMembers = function() return raid and 1 or 0 end
GetRaidRosterInfo = function(i) if raid and i == 1 then return unitName("player"), 2, 1, 60, "Mage", "MAGE", zone end end
GetRealZoneText = function() return zone end
GetZoneText = function() return zone end
GetMinimapZoneText = function() return subzone end
IsAltKeyDown = function() return altDown end
SetCVar("farclip", 777) -- (Plugins/Farclip.lua reads it in Naxxramas)

local function join()
	raid = true
	wow.fire("CHAT_MSG_SYSTEM", ERR_RAID_YOU_JOINED)
	wow.advance(1)
end
local function leave()
	raid = false
	wow.fire("CHAT_MSG_SYSTEM", ERR_RAID_YOU_LEFT)
	wow.advance(1)
end
local function enter(name)
	zone, subzone = name, name
	wow.fire("ZONE_CHANGED_NEW_AREA")
	wow.advance(2)
end
local function walk(name) -- to a part of the zone
	subzone = name
	wow.fire("MINIMAP_ZONE_CHANGED")
	wow.advance(.1)
	subzone = zone
end
local function targets(name)
	target = name
	wow.fire("PLAYER_TARGET_CHANGED")
	wow.advance(1)
	target = nil
	wow.fire("PLAYER_TARGET_CHANGED")
end
local function active(name) return BigWigs:IsModuleActive(name) and true or false end

-- The module's own options: "Active" in /bw and in the options window
local function toggleByHand(name)
	for _, group in pairs(BigWigs.cmdtable.args[L["boss"]].args) do
		for _, options in pairs(group.args or {}) do
			if options.name == name and options.args and options.args[L["toggle"]] then
				options.args[L["toggle"]].set()
				return
			end
		end
	end
	BigWigs:ToggleModuleActive(name) -- (Gargoyle has no options)
end

-- event -> its handler's name, or "function"
local function registrations(name)
	local module, list = BigWigs:GetModule(name), {}
	for event, objects in pairs(AceEvent.registry) do
		local handler = objects[module]
		if handler and type(event) == "string" then list[event] = type(handler) == "string" and handler or "function" end
	end
	return list
end
-- what `now` has less, more or different
local function difference(first, now)
	local out = {}
	for event, handler in pairs(first) do
		if not now[event] then
			table.insert(out, "-" .. event)
		elseif now[event] ~= handler then
			table.insert(out, event .. ": " .. handler .. " -> " .. now[event])
		end
	end
	for event in pairs(now) do if not first[event] then table.insert(out, "+" .. event) end end
	table.sort(out)
	return table.concat(out, ", ")
end

-- How many times a method of the module runs during fn()
local function calls(name, method, fn)
	local module, n = BigWigs:GetModule(name), 0
	local own, original = rawget(module, method), module[method]
	module[method] = function(a, b, c, d, e) n = n + 1 return original(a, b, c, d, e) end
	fn()
	module[method] = own
	return n
end

-- part: where the module starts by itself; restart: where it resets itself when it runs
-- (the way back after a wipe). untargetable: no target enables it.
local BOSSES = {
	{ zone = "Ahn'Qiraj", name = "C'Thun", restart = "The Scarab Wall" },
	{ zone = "Molten Core", name = "Ragnaros", part = "Ragnaros' Lair" },
	{ zone = "Naxxramas", name = "Gothik the Harvester", restart = "Eastern Plaguelands" },
	{ zone = "Naxxramas", name = "Sapphiron", part = "Sapphiron's Lair", restart = "Eastern Plaguelands" },
	{ zone = "Naxxramas", name = "Kel'Thuzad", part = "Kel'Thuzad Chamber", restart = "Eastern Plaguelands" },
	{ zone = "Stratholme", name = "Atiesh", part = "Elders' Square" },
	{ zone = "Blackrock Spire", name = "Pyroguard Emberseer", part = "Hall of Binding" },
	{ zone = "Blackrock Spire", name = "Warchief Rend Blackhand", part = "Blackrock Stadium", target = "Gyth" },
	{ zone = "Blackrock Spire", name = "Solakar Flamewreath", part = "The Rookery" },
	{ zone = "Zul'Gurub", name = "Mad Servant", part = "Edge of Madness", untargetable = true },
}

-- The zone event reaches the module once, and does its job
local function hears(boss, when)
	local name = boss.name
	when = name .. ", " .. when
	local place = boss.part or "Nowhere"
	wow.eq(calls(name, "MINIMAP_ZONE_CHANGED", function() walk(place) end), 1, when .. ": the event, once")
	if boss.part then wow.ok(active(name), when .. ": enabled by the zone") end
	if boss.restart then
		if not active(name) then BigWigs:EnableModule(name) end
		wow.eq(calls(name, "ResetModule", function() walk(boss.restart) end), 1, when .. ": reset by the zone")
	end
end
local function off(name)
	BigWigs:DisableModule(name)
	wow.ok(not active(name), name .. " is off")
end

wow.advance(10) -- AceEvent is fully initialized: the core has seen it is not in a raid
join()

local firstTime = {} -- boss module -> its registrations when enabled for the first time

wow.test("the zone event works the first time", function()
	for _, boss in ipairs(BOSSES) do
		enter(boss.zone)
		wow.ok(BigWigs:HasModule(boss.name), boss.name .. " is loaded")
		wow.ok(not active(boss.name), boss.name .. " waits")
		hears(boss, "first time")
		if not active(boss.name) then BigWigs:EnableModule(boss.name) end
		firstTime[boss.name] = registrations(boss.name)
		wow.ok(firstTime[boss.name].MINIMAP_ZONE_CHANGED and firstTime[boss.name].PLAYER_REGEN_DISABLED, boss.name)
	end
end)

for _, b in ipairs(BOSSES) do
	local boss = b
	wow.test(boss.name .. ": the zone event is heard after each time the module is disabled", function()
		enter(boss.zone)
		for i = 1, 4 do
			off(boss.name)
			hears(boss, "after " .. i .. " times off")
			if not active(boss.name) then BigWigs:EnableModule(boss.name) end
			wow.eq(difference(firstTime[boss.name], registrations(boss.name)), "", boss.name .. ": same registrations")
		end
		off(boss.name)
	end)
end

wow.test("the zone event is heard after leaving and joining a raid group", function()
	for i = 1, 2 do
		for _, boss in ipairs(BOSSES) do
			enter(boss.zone)
			if not active(boss.name) then BigWigs:EnableModule(boss.name) end
			leave()
			wow.ok(not active(boss.name), boss.name .. " is off with BigWigs")
			wow.eq(calls(boss.name, "MINIMAP_ZONE_CHANGED", function() walk(boss.part or boss.restart) end), 0, boss.name .. ": nothing while BigWigs is off")
			wow.ok(not active(boss.name) and not BigWigs:IsActive(), boss.name .. ": all stays off")
			join()
			wow.ok(not active(boss.name), boss.name .. " waits")
			hears(boss, "back in a raid, " .. i)
			off(boss.name)
		end
	end
end)

wow.test("Kel'Thuzad: his engage yell starts his module after it was disabled", function()
	enter("Naxxramas")
	for i = 1, 3 do
		off("Kel'Thuzad")
		wow.eq(calls("Kel'Thuzad", "CHAT_MSG_MONSTER_YELL", function()
			wow.fire("CHAT_MSG_MONSTER_YELL", "Minions, servants, soldiers of the cold dark, obey the call of Kel'Thuzad!", "Kel'Thuzad")
			wow.advance(1)
		end), 1, "the yell, once")
		wow.ok(active("Kel'Thuzad"), "enabled by the yell")
		wow.ok(BigWigs:GetModule("Kel'Thuzad").engaged, "and engaged")
		wow.advance(30) -- (the engage sync is throttled)
	end
	off("Kel'Thuzad")
end)

wow.test("stopped by hand, a module does not start by itself", function()
	for _, boss in ipairs(BOSSES) do
		local name = boss.name
		enter(boss.zone)
		for i = 1, 2 do
			if not active(name) then BigWigs:EnableModule(name) end
			toggleByHand(name)
			wow.ok(not active(name), name .. " is stopped")
			local function nothing(when)
				walk(boss.part or boss.restart)
				if name == "Kel'Thuzad" then
					wow.fire("CHAT_MSG_MONSTER_YELL", "Minions, servants, soldiers of the cold dark, obey the call of Kel'Thuzad!", name)
					wow.advance(2)
				end
				wow.ok(not active(name), name .. " stays stopped " .. when)
			end
			nothing("in its zone")
			leave()
			join()
			nothing("after leaving and joining a raid group")

			-- started again by hand, then by its boss: as if it had never been stopped
			if i == 1 or boss.untargetable then toggleByHand(name) else targets(boss.target or name) end
			wow.ok(active(name), name .. " is started again")
			wow.eq(difference(firstTime[name], registrations(name)), "", name .. ": same registrations")
			off(name)
			hears(boss, "started again, then off")
			off(name)
		end
	end
end)

wow.test("stopped with Alt-click on the minimap icon, a module does not start by itself", function()
	local ragnaros = BOSSES[2]
	enter(ragnaros.zone)
	for _, stop in ipairs({
		function() BigWigsOptions:ModuleAction(BigWigs:GetModule("Ragnaros")) end,
		function() BigWigsOptions:OnClick() end,
	}) do
		hears(ragnaros, "before the click")
		altDown = 1
		stop()
		altDown = nil
		wow.ok(not active("Ragnaros"), "stopped")
		walk(ragnaros.part)
		wow.ok(not active("Ragnaros"), "stays stopped")
		targets("Ragnaros")
		wow.ok(active("Ragnaros"), "started by its boss")
		off("Ragnaros")
	end
end)

-- (Kel'Thuzad's chamber stops Sapphiron's module from inside its own zone event)
wow.test("Sapphiron and Kel'Thuzad hand over to each other, several times", function()
	enter("Naxxramas")
	for i = 1, 3 do
		walk("Sapphiron's Lair")
		wow.ok(active("Sapphiron"), "Sapphiron on in his lair, " .. i)
		walk("Kel'Thuzad Chamber")
		wow.ok(not active("Sapphiron"), "Sapphiron off in the chamber, " .. i)
		wow.ok(active("Kel'Thuzad"), "Kel'Thuzad on in his chamber, " .. i)
		off("Kel'Thuzad")
	end
end)

wow.test("every boss module: enabled again by hand, it has the registrations of the first time", function()
	enter("Blackwing Lair")
	local count, failed = 0, {}
	for name, module in BigWigs:IterateModules() do
		if module:IsBossModule() then
			count = count + 1
			if active(name) then off(name) end
			BigWigs:EnableModule(name, true)
			local first = registrations(name)
			local setups
			for i = 1, 3 do
				toggleByHand(name)
				setups = calls(name, "OnSetup", function() toggleByHand(name) end)
				local diff = difference(first, registrations(name))
				if not active(name) then diff = diff .. " not active" end
				if setups ~= 1 then diff = diff .. " OnSetup x" .. setups end
				if diff ~= "" then table.insert(failed, name .. " (" .. i .. "): " .. diff) break end
			end
			if not first.PLAYER_REGEN_DISABLED or not first.BigWigs_RecvSync then table.insert(failed, name .. ": no engage events") end
			off(name)
		end
	end
	wow.ok(count > 60, count .. " boss modules")
	wow.eq(table.getn(failed), 0, table.concat(failed, "\n"))
end)

wow.test("the targeting still enables a module, once set up, after many cycles", function()
	enter("Blackwing Lair")
	for i = 1, 3 do
		wow.eq(calls("Firemaw", "OnSetup", function() targets("Firemaw") end), 1, "set up once")
		wow.ok(active("Firemaw"))
		off("Firemaw")
	end
end)
