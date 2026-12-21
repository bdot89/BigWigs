-- From the addon folder: wowtest . Raids/* tools/tests/test_mob_names.lua
-- and once per client language: wowtest --locale frFR . Raids/* tools/tests/test_mob_names.lua
-- (frFR deDE esES ruRU koKR zhCN zhTW). The names of creatures come from the server and are often
-- not Babble-Boss's (MobNames.lua): the boss modules must know their mobs under both. And the
-- zones the client has no name for (French, Korean: "") are known by their number (Zones.lua).

local locale = GetLocale()
local BB = AceLibrary("Babble-Boss-2.2")
local BZ = AceLibrary("Babble-Zone-2.2")

-- seen in game, on the server, in that client language
local seen = {
	frFR = { ["Firelord"] = "Seigneur du feu", ["Golemagg the Incinerator"] = "Golemagg l'Incinérateur" },
	deDE = { ["Firelord"] = "Feuerlord", ["Golemagg the Incinerator"] = "Golemagg der Verbrenner" },
	zhCN = { ["Maexxna"] = "梅克丝娜" },
}

local target
local unitName, unitExists = UnitName, UnitExists
UnitName = function(u) if u == "target" then return target end return unitName(u) end
UnitExists = function(u) if u == "target" then return target and 1 or nil end return unitExists(u) end
UnitIsDead = function() return nil end
UnitIsCorpse = function() return nil end
UnitPlayerControlled = function() return nil end
GetNumRaidMembers = function() return 1 end

wow.test("a mob is known by the server's, Babble-Boss's and its English name", function()
	local names = { ["Maexxna"] = 1, ["Firelord"] = 1, ["Onyxia"] = 1, ["Solnius"] = 1 }
	for en, shown in pairs(seen[locale] or {}) do
		wow.ok(BigWigs:IsMob(shown, en), en .. " shown as " .. shown)
		wow.eq(BigWigs:MobName(en), shown)
		names[en] = 1
	end
	for en in pairs(names) do
		wow.ok(BigWigs:IsMob(en, en), en)
		wow.ok(BigWigs:IsMob(BigWigs:MobName(en), en), en)
		if BB:HasTranslation(en) then
			wow.ok(BigWigs:IsMob(BB[en], en), en)
			wow.ok(BigWigs:IsMob(BigWigs:MobName(en), BB[en]), en .. " from its translation")
			wow.ok(BigWigs:IsMob(en, BB[en]), en .. " from its translation")
		end
	end
	wow.ok(not BigWigs:IsMob("Onyxia", "Maexxna"))
	wow.ok(not BigWigs:IsMob(nil, "Maexxna"))
	wow.ok(not BigWigs:IsMob("Maexxna", nil))
end)

wow.test("two mobs BigWigs tells apart do not share a name", function()
	-- (Core Hound and Ancient Core Hound have the same name on the server in some languages)
	for _, pair in ipairs({ { "Feugen", "Stalagg" }, { "Emperor Vek'lor", "Emperor Vek'nilash" },
		{ "Thane Korth'azz", "Sir Zeliek" }, { "Lord Kri", "Vem" }, { "Gyth", "Warchief Rend Blackhand" },
		{ "Red Drakonid", "Blue Drakonid" }, { "Zealot Zath", "Zealot Lor'Khan" },
		{ "Death Talon Wyrmguard", "Death Talon Overseer" } }) do
		for _, name in ipairs(BigWigs:MobNames(pair[1])) do
			wow.ok(not BigWigs:IsMob(name, pair[2]), pair[1] .. " / " .. pair[2] .. ": " .. name)
		end
	end
end)

wow.test("the death line, with every name", function()
	for _, name in ipairs(BigWigs:MobNames("Firelord")) do
		wow.ok(BigWigs:IsMobDeath(string.format(UNITDIESOTHER, name), "Firelord"), name)
	end
	wow.ok(not BigWigs:IsMobDeath(string.format(UNITDIESOTHER, "Onyxia"), "Firelord"))
end)

wow.test("the boss turns its module on, starts it and ends it, whatever its name", function()
	for _, en in ipairs({ "Maexxna", "Firelord", "Golemagg the Incinerator", "Solnius", "Gluth" }) do
		local name = BB:HasTranslation(en) and BB[en] or en
		local module = BigWigs:HasModule(name) and BigWigs:GetModule(name)
		wow.ok(module, en .. ": no module " .. name)
		for _, shown in ipairs(BigWigs:MobNames(en)) do
			wow.ok(BigWigs:MobIsTrigger(module, shown), en .. " / " .. shown)
			if not module.multipleMobs then
				local ended = false
				local old = module.SendBossDeathSync
				module.SendBossDeathSync = function() ended = true end
				BigWigs:CheckForBossDeath(string.format(UNITDIESOTHER, shown), module)
				module.SendBossDeathSync = old
				wow.ok(ended, en .. " / " .. shown .. ": death")
			end
		end
		wow.ok(not BigWigs:MobIsTrigger(module, "Hogger"))
	end
end)

wow.test("the target monitor sees the mob under every name", function()
	local module = BigWigs:GetModule("Target Monitor")
	local sent
	local old = module.TriggerEvent
	module.TriggerEvent = function(_, event, name) if event == "BigWigs_TargetSeen" then sent = name end end
	for name, m in BigWigs:IterateModules() do module:BigWigs_RegisterForTargetting(m.zonename, m.enabletrigger) end
	for _, en in ipairs({ "Maexxna", "Firelord", "Solnius" }) do
		for _, shown in ipairs(BigWigs:MobNames(en)) do
			sent, target = nil, shown
			module:PLAYER_TARGET_CHANGED()
			wow.eq(sent, shown)
		end
	end
	target = nil
	module.TriggerEvent = old
end)

-- no code left that compares a name of the game to an English or translated one directly
local function files(dir, list)
	for _, entry in ipairs(wow.sys.dir(dir)) do
		local path = dir .. "/" .. entry.name
		if not string.find(entry.name, "^%.") then
			if entry.dir then files(path, list) elseif string.find(entry.name, "%.lua$") then table.insert(list, path) end
		end
	end
	return list
end
wow.test("no direct comparison to a mob's name in the modules", function()
	local bad = {}
	for _, path in ipairs(files("./Raids", files("./Plugins", {}))) do
		local f = wow.io.open(path, "rb")
		local n = 0
		for line in string.gfind(f:read("*a") .. "\n", "(.-)\r?\n") do
			n = n + 1
			if string.find(line, 'UnitName%([^()]*%)%s*[=~]=%s*"%u%l') and not string.find(line, "Relar")
				or string.find(line, "UnitName%([^()]*%)%s*[=~]=%s*%a+%.translatedName")
				or string.find(line, "msg == string%.format%(UNITDIESOTHER")
				or string.find(line, 'TargetByName%("') then
				table.insert(bad, path .. ":" .. n)
			end
		end
		f:close()
	end
	wow.eq(table.concat(bad, " "), "")
end)

------------------------------
--      Zones by number     --
------------------------------

local real, minimap, map, area = "", "", nil, nil
GetRealZoneText = function() return real end
GetZoneText = function() return real end
GetMinimapZoneText = function() return minimap end
GetInstanceInfo = function() return "", "none", 0, "", 0, 0, false, map end
C_Map = { GetBestMapForUnit = function() return area end }

local english = locale == "enUS" or locale == "enGB"
local function here(name, m, a) real, minimap, map, area = name, name, m, a end

if not english then
	wow.test("a zone without a name is known by its number", function()
		for m, zone in pairs({ [409] = "Molten Core", [329] = "Stratholme", [429] = "Dire Maul",
			[269] = "The Black Morass", [533] = "Naxxramas", [532] = "Tower of Karazhan" }) do
			-- (the area is still the previous zone's just after the loading screen)
			here("", m, 139)
			local shown = BZ:HasTranslation(zone) and BZ[zone] or zone
			wow.ok(BigWigs:InZone(zone), zone)
			wow.ok(not BigWigs:InZone("Eastern Plaguelands"), zone)
			wow.eq(BigWigs:ZoneName(real), shown)
			if locale ~= "ruRU" or m ~= 532 then wow.eq(BigWigs:EnglishZone(real), zone) end
			wow.eq(BigWigs:IsSoloZone() and true or false, m == 329 or m == 429 or m == 269)
		end
		here("", 0, 139)
		wow.ok(BigWigs:InZone("Eastern Plaguelands"))
		wow.ok(BigWigs:InZone("Eastern Plaguelands", GetMinimapZoneText()))
		here("", 0, 2017) -- at the entrance
		wow.ok(BigWigs:InZone("Stratholme"))
		wow.ok(BigWigs:IsSoloZone())
		here("", 814, 5557)
		wow.ok(BigWigs:InZone("The Rock of Desolation"))
		here("", 1, 14)
		wow.eq(BigWigs:ZoneName(real), "")
		here("", 389, 139)
		wow.eq(BigWigs:ZoneName(real), "")
	end)
	wow.test("a name nobody knows, too (Portuguese); not the name of a part of the zone", function()
		here("Núcleo Derretido", 409, 2717)
		wow.ok(BigWigs:InZone("Molten Core"))
		minimap = "Covil de Ragnaros"
		wow.ok(not BigWigs:InZone("Molten Core", GetMinimapZoneText()))
		wow.ok(not BigWigs:InZone("Ragnaros' Lair", GetMinimapZoneText()))
	end)
end

wow.test("a known name is believed, whatever the number", function()
	here(BZ["Molten Core"], 0, 139)
	wow.ok(BigWigs:InZone("Molten Core"))
	wow.ok(not BigWigs:InZone("Eastern Plaguelands"))
	wow.eq(BigWigs:EnglishZone(real), "Molten Core")
end)

wow.test("without ClassicAPI, or with errors: no zone, no error", function()
	here("", 409, 2717)
	GetInstanceInfo = nil
	wow.eq(BigWigs:ZoneName(real), "")
	wow.ok(not BigWigs:InZone("Molten Core"))
	GetInstanceInfo = function() error("x") end
	wow.eq(BigWigs:ZoneName(real), "")
	GetInstanceInfo = function() return "", "none", 0, "", 0, 0, false, 0 end
	C_Map = nil
	wow.eq(BigWigs:ZoneName(real), "")
end)

wow.done()
