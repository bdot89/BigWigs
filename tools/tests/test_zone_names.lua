-- From the addon folder: wowtest . Raids/* tools/tests/test_zone_names.lua
-- and once per client language: wowtest --locale frFR . Raids/* tools/tests/test_zone_names.lua
-- (frFR deDE esES ruRU koKR zhCN zhTW).
--
-- The zones the code knows, as the client names them in the language of the test: the core comes
-- on outside a raid group, packs load, boss modules see their zone, battleground modules start.

-- Every name of these zones in AreaTable.dbc, and in WMOAreaTable.dbc for the parts of an instance
-- that are only there (Alterac Valley: both). No official names were found for zhTW.
local OFFICIAL = {
	frFR = {
		["Ahn'Qiraj"] = { "Ahn’Qiraj" },
		["Alterac Valley"] = { "Vallée d'Alterac" },
		["Arathi Basin"] = { "Bassin d'Arathi" },
		["Ashenvale"] = { "Orneval" },
		["Azshara"] = { "Azshara" },
		["Blackrock Spire"] = { "Pic Blackrock" },
		["Blackwing Lair"] = { "Repaire de l'Aile noire" },
		["Blasted Lands"] = { "Terres foudroyées (Blasted Lands)" },
		["Blood Ring"] = { "Anneau de sang" },
		["Deadwind Pass"] = { "Défilé de Deuillevent (Deadwind Pass)" },
		["Desolace"] = { "Désolace" },
		["Dire Maul"] = { "Hache-tripes" },
		["Duskwood"] = { "Bois de la Pénombre (Duskwood)" },
		["Dustwallow Marsh"] = { "Marécage d'Âprefange (Dustwallow Marsh)" },
		["Eastern Plaguelands"] = { "Maleterres de l'est (Eastern Plaguelands)" },
		["Edge of Madness"] = { "Frontière de la folie" },
		["Emerald Sanctum"] = { "Sanctum d'émeraude" },
		["Feralas"] = { "Féralas" },
		["Gates of Ahn'Qiraj"] = { "Portes d'Ahn'Qiraj" },
		["Karazhan"] = { "Karazhan" },
		["Karazhan Crypt"] = { "Crypte de Karazhan" },
		["Lower Karazhan Halls"] = { "Salles inférieures de Karazhan" },
		["Molten Core"] = { "Cœur du Magma" },
		["Naxxramas"] = { "Naxxramas" },
		["Onyxia's Lair"] = { "Repaire d'Onyxia" },
		["Ruins of Ahn'Qiraj"] = { "Ruines d'Ahn'Qiraj" },
		["Stratholme"] = { "Stratholme" },
		["Tanaris"] = { "Tanaris" },
		["The Black Morass"] = { "Le Noir Marécage" },
		["The Hinterlands"] = { "Les Hinterlands" },
		["The Rock of Desolation"] = { "Le Rocher de la Désolation" },
		["The Scarab Wall"] = { "Le Mur du scarabée" },
		["Timbermaw Hold"] = { "Repaire des Grumegueules" },
		["Tower of Karazhan"] = { "Tour de Karazhan" },
		["Zul'Gurub"] = { "Zul’Gurub" },
		["Ragnaros' Lair"] = { "Antre de Ragnaros" },
		["Sapphiron's Lair"] = { "Repaire de Saphiron" },
		["Kel'Thuzad Chamber"] = { "Appartements de Kel'Thuzad" },
		["Elders' Square"] = { "Place des Anciens" },
		["Hall of Binding"] = { "Hall des liens" },
		["Blackrock Stadium"] = { "Stade des Blackrock" },
		["The Rookery"] = { "La colonie" },
	},
	deDE = {
		["Ahn'Qiraj"] = { "Ahn'Qiraj" },
		["Alterac Valley"] = { "Alteractal" },
		["Arathi Basin"] = { "Arathibecken" },
		["Ashenvale"] = { "Eschental" },
		["Azshara"] = { "Azshara" },
		["Blackrock Spire"] = { "Blackrockspitze", "Schwarzfelsspitze" },
		["Blackwing Lair"] = { "Pechschwingenhort" },
		["Blasted Lands"] = { "Verwüstete Lande" },
		["Blood Ring"] = { "Blutring" },
		["Deadwind Pass"] = { "Gebirgspass der Totenwinde" },
		["Desolace"] = { "Desolace" },
		["Dire Maul"] = { "Düsterbruch" },
		["Duskwood"] = { "Dämmerwald" },
		["Dustwallow Marsh"] = { "Marschen von Dustwallow" },
		["Eastern Plaguelands"] = { "Östliche Pestländer" },
		["Edge of Madness"] = { "Rand des Wahnsinns" },
		["Emerald Sanctum"] = { "Smaragdsanktum" },
		["Feralas"] = { "Feralas" },
		["Gates of Ahn'Qiraj"] = { "Tore von Ahn'Qiraj" },
		["Karazhan"] = { "Karazhan" },
		["Karazhan Crypt"] = { "Karazhan Krypta" },
		["Lower Karazhan Halls"] = { "Untere Hallen von Karazhan" },
		["Molten Core"] = { "Geschmolzener Kern" },
		["Naxxramas"] = { "Naxxramas" },
		["Onyxia's Lair"] = { "Onyxias Hort" },
		["Ruins of Ahn'Qiraj"] = { "Ruinen von Ahn'Qiraj" },
		["Stratholme"] = { "Stratholme" },
		["Tanaris"] = { "Tanaris" },
		["The Black Morass"] = { "Das schwarze Fenn", "Der schwarze Morast" },
		["The Hinterlands"] = { "Hinterland" },
		["The Rock of Desolation"] = { "Fels der Verwüstung" },
		["The Scarab Wall"] = { "Der Skarabäuswall" },
		["Timbermaw Hold"] = { "Holzschlundfeste" },
		["Tower of Karazhan"] = { "Turm von Karazhan" },
		["Zul'Gurub"] = { "Zul'Gurub" },
		["Ragnaros' Lair"] = { "Ragnaros' Unterschlupf" },
		["Sapphiron's Lair"] = { "Saphirons Hort" },
		["Kel'Thuzad Chamber"] = { "Kel'Thuzads Gemächer" },
		["Elders' Square"] = { "Ältestenplatz" },
		["Hall of Binding"] = { "Halle der Bindung" },
		["Blackrock Stadium"] = { "Schwarzfelsstadion" },
		["The Rookery"] = { "Der Krähenhorst" },
	},
	esES = {
		["Ahn'Qiraj"] = { "Ahn'Qiraj" },
		["Alterac Valley"] = { "Valle de Alterac" },
		["Arathi Basin"] = { "Cuenca de Arathi" },
		["Ashenvale"] = { "Vallefresno" },
		["Azshara"] = { "Azshara" },
		["Blackrock Spire"] = { "Cima Roca Negra", "Cumbre de Roca Negra" },
		["Blackwing Lair"] = { "Guarida Ala Negra", "Guarida Alanegra" },
		["Blasted Lands"] = { "Tierras Devastadas" },
		["Blood Ring"] = { "Anillo de Sangre" },
		["Deadwind Pass"] = { "Paso de la Muerte" },
		["Desolace"] = { "Desolace" },
		["Dire Maul"] = { "La Masacre", "Mazmorras de Gordok" },
		["Duskwood"] = { "Bosque del Ocaso" },
		["Dustwallow Marsh"] = { "Marjal Revolcafango" },
		["Eastern Plaguelands"] = { "Tierras de la Peste del Este" },
		["Edge of Madness"] = { "Borde de la Locura" },
		["Emerald Sanctum"] = { "Santuario Esmeralda" },
		["Feralas"] = { "Feralas" },
		["Gates of Ahn'Qiraj"] = { "Puertas de Ahn'Qiraj" },
		["Karazhan"] = { "Karazhan" },
		["Karazhan Crypt"] = { "Cripta de Karazhan" },
		["Lower Karazhan Halls"] = { "Salas Inferiores de Karazhan" },
		["Molten Core"] = { "Núcleo de Magma" },
		["Naxxramas"] = { "Naxxramas" },
		["Onyxia's Lair"] = { "Guarida de Onyxia" },
		["Ruins of Ahn'Qiraj"] = { "Ruinas de Ahn'Qiraj" },
		["Stratholme"] = { "Stratholme" },
		["Tanaris"] = { "Tanaris" },
		["The Black Morass"] = { "El Morass Negro", "La Ciénaga Negra" },
		["The Hinterlands"] = { "Tierras del Interior" },
		["The Rock of Desolation"] = { "La Roca de la Desolación" },
		["The Scarab Wall"] = { "Murallas del Escarabajo" },
		["Timbermaw Hold"] = { "Bastión Fauces de Madera", "Bastión de los Timbermaw" },
		["Tower of Karazhan"] = { "Torre de Karazhan" },
		["Zul'Gurub"] = { "Zul'Gurub" },
		["Ragnaros' Lair"] = { "Guarida de Ragnaros" },
		["Sapphiron's Lair"] = { "Guarida de Sapphiron" },
		["Kel'Thuzad Chamber"] = { "Cámara de Kel'Thuzad" },
		["Elders' Square"] = { "Plaza de los Ancestros" },
		["Hall of Binding"] = { "Sala de Vínculo" },
		["Blackrock Stadium"] = { "Estadio de Roca Negra" },
		["The Rookery"] = { "El Grajero" },
	},
	ruRU = {
		["Ahn'Qiraj"] = { "Ан'Кираж" },
		["Alterac Valley"] = { "Альтеракская Долина", "Альтеракская долина" },
		["Arathi Basin"] = { "Низина Арати" },
		["Ashenvale"] = { "Ясеневый Лес" },
		["Azshara"] = { "Азшара" },
		["Blackrock Spire"] = { "Пик Черной Горы" },
		["Blackwing Lair"] = { "Логово Крыла Тьмы" },
		["Blasted Lands"] = { "Выжженные Земли" },
		["Blood Ring"] = { "Кровавое Кольцо" },
		["Deadwind Pass"] = { "Перевал Мертвого Ветра" },
		["Desolace"] = { "Пустоши" },
		["Dire Maul"] = { "Забытый Город" },
		["Duskwood"] = { "Сумеречный Лес" },
		["Dustwallow Marsh"] = { "Пылевые Топи" },
		["Eastern Plaguelands"] = { "Восточные Чумные Земли" },
		["Edge of Madness"] = { "Грань Безумия" },
		["Emerald Sanctum"] = { "Изумрудное Святилище" },
		["Feralas"] = { "Фералас" },
		["Gates of Ahn'Qiraj"] = { "Врата Ан'Киража" },
		["Karazhan"] = { "Каражан" },
		["Karazhan Crypt"] = { "Склеп Каражана" },
		["Lower Karazhan Halls"] = { "Нижний Ярус Каражана" },
		["Molten Core"] = { "Огненные Недра" },
		["Naxxramas"] = { "Наксрамас" },
		["Onyxia's Lair"] = { "Логово Ониксии" },
		["Ruins of Ahn'Qiraj"] = { "Руины Ан'Киража" },
		["Stratholme"] = { "Стратхольм" },
		["Tanaris"] = { "Танарис" },
		["The Black Morass"] = { "Черные Топи" },
		["The Hinterlands"] = { "Внутренние Земли" },
		["The Rock of Desolation"] = { "Скала Запустения" },
		["The Scarab Wall"] = { "Стена Скарабея" },
		["Timbermaw Hold"] = { "Крепость Древобрюхов" },
		["Tower of Karazhan"] = { "Каражан" },
		["Zul'Gurub"] = { "Зул'Гуруб" },
		["Ragnaros' Lair"] = { "Логово Рагнароса" },
		["Sapphiron's Lair"] = { "Логово Сапфирона" },
		["Kel'Thuzad Chamber"] = { "Зал Кел'Тузада" },
		["Elders' Square"] = { "Площадь Старейшин" },
		["Hall of Binding"] = { "Зал Оков" },
		["Blackrock Stadium"] = { "Стадион Черной горы" },
		["The Rookery"] = { "Гнездовье" },
	},
	koKR = {
		["Ahn'Qiraj"] = { "안퀴라즈" },
		["Alterac Valley"] = { "알터랙 계곡" },
		["Arathi Basin"] = { "아라시 분지" },
		["Ashenvale"] = { "잿빛 골짜기" },
		["Azshara"] = { "아즈샤라" },
		["Blackrock Spire"] = { "검은바위 첨탑" },
		["Blackwing Lair"] = { "검은날개 둥지" },
		["Blasted Lands"] = { "저주받은 땅" },
		["Blood Ring"] = { "피의 투기장" },
		["Deadwind Pass"] = { "죽음의 고개" },
		["Desolace"] = { "잊혀진 땅" },
		["Dire Maul"] = { "혈투의 전장" },
		["Duskwood"] = { "그늘숲" },
		["Dustwallow Marsh"] = { "먼지진흙 습지대" },
		["Eastern Plaguelands"] = { "동부 역병지대" },
		["Edge of Madness"] = { "광란의 경계" },
		["Emerald Sanctum"] = { "에메랄드 성소" },
		["Feralas"] = { "페랄라스" },
		["Gates of Ahn'Qiraj"] = { "안퀴라즈 성문" },
		["Karazhan"] = { "카라잔" },
		["Karazhan Crypt"] = { "카라잔 납골당" },
		["Lower Karazhan Halls"] = { "카라잔 하층 전당" },
		["Molten Core"] = { "화산 심장부" },
		["Naxxramas"] = { "낙스라마스" },
		["Onyxia's Lair"] = { "오닉시아의 둥지" },
		["Ruins of Ahn'Qiraj"] = { "안퀴라즈 폐허" },
		["Stratholme"] = { "스트라솔름" },
		["Tanaris"] = { "타나리스" },
		["The Black Morass"] = { "검은늪" },
		["The Hinterlands"] = { "동부 내륙지" },
		["The Rock of Desolation"] = { "황폐의 바위" },
		["The Scarab Wall"] = { "스카라베 성벽" },
		["Timbermaw Hold"] = { "나무구렁 요새" },
		["Tower of Karazhan"] = { "카라잔 탑" },
		["Zul'Gurub"] = { "줄구룹" },
		["Ragnaros' Lair"] = { "라그나로스의 둥지" },
		["Sapphiron's Lair"] = { "서리고룡의 방" },
		["Kel'Thuzad Chamber"] = { "켈투자드의 방" },
		["Elders' Square"] = { "장로의 광장" },
		["Hall of Binding"] = { "속박의 전당" },
		["Blackrock Stadium"] = { "검은바위 투기장" },
		["The Rookery"] = { "부화장" },
	},
	zhCN = {
		["Ahn'Qiraj"] = { "安其拉" },
		["Alterac Valley"] = { "奥特兰克山谷" },
		["Arathi Basin"] = { "阿拉希盆地" },
		["Ashenvale"] = { "灰谷" },
		["Azshara"] = { "艾萨拉" },
		["Blackrock Spire"] = { "黑石塔" },
		["Blackwing Lair"] = { "黑翼之巢" },
		["Blasted Lands"] = { "诅咒之地" },
		["Blood Ring"] = { "血环" },
		["Deadwind Pass"] = { "逆风小径" },
		["Desolace"] = { "凄凉之地" },
		["Dire Maul"] = { "厄运之槌" },
		["Duskwood"] = { "暮色森林" },
		["Dustwallow Marsh"] = { "尘泥沼泽" },
		["Eastern Plaguelands"] = { "东瘟疫之地" },
		["Edge of Madness"] = { "疯狂之缘" },
		["Emerald Sanctum"] = { "翡翠圣殿" },
		["Feralas"] = { "菲拉斯" },
		["Gates of Ahn'Qiraj"] = { "安其拉之门" },
		["Karazhan"] = { "卡拉赞" },
		["Karazhan Crypt"] = { "卡拉赞墓穴" },
		["Lower Karazhan Halls"] = { "卡拉赞下层大厅" },
		["Molten Core"] = { "熔火之心" },
		["Naxxramas"] = { "纳克萨玛斯" },
		["Onyxia's Lair"] = { "奥妮克希亚的巢穴" },
		["Ruins of Ahn'Qiraj"] = { "安其拉废墟" },
		["Stratholme"] = { "斯坦索姆" },
		["Tanaris"] = { "塔纳利斯" },
		["The Black Morass"] = { "黑色沼泽" },
		["The Hinterlands"] = { "辛特兰" },
		["The Rock of Desolation"] = { "荒芜巨岩" },
		["The Scarab Wall"] = { "甲虫之墙" },
		["Timbermaw Hold"] = { "木喉要塞" },
		["Tower of Karazhan"] = { "卡拉赞之塔" },
		["Zul'Gurub"] = { "祖尔格拉布" },
		["Ragnaros' Lair"] = { "拉格纳罗斯之巢" },
		["Sapphiron's Lair"] = { "冰霜巨龙的大厅" },
		["Kel'Thuzad Chamber"] = { "克尔苏加德的大厅" },
		["Elders' Square"] = { "长者广场" },
		["Hall of Binding"] = { "禁锢之厅" },
		["Blackrock Stadium"] = { "黑石竞技场" },
		["The Rookery"] = { "孵化间" },
	},
}

local locale = GetLocale()
local BB, BZ = AceLibrary("Babble-Boss-2.2"), AceLibrary("Babble-Zone-2.2")

local function namesOf(zone)
	if OFFICIAL[locale] then return OFFICIAL[locale][zone] or {} end
	return { BZ:HasTranslation(zone) and BZ[zone] or zone }
end

local zone, part, raid, reals = "Nowhere", nil, 0, nil
GetRealZoneText = function() return zone end
GetZoneText = function() return zone end
GetMinimapZoneText = function() return part or zone end
GetNumRaidMembers = function() return raid end

local function read(path)
	local f = wow.io.open(path, "rb")
	local s = f:read("*a")
	f:close()
	s = string.gsub(s, "\r", "")
	s = string.gsub(s, "%-%-%[%[.-%]%]", "")
	return (string.gsub(s, "%-%-[^\n]*", ""))
end
local sources = {}
local function walk(dir)
	for _, entry in ipairs(wow.sys.dir(dir)) do
		local path = dir .. "/" .. entry.name
		if not string.find(entry.name, "^%.") and path ~= "./tools" and path ~= "./Libs" then
			if entry.dir then walk(path) elseif string.find(path, "%.lua$") then sources[path] = read(path) end
		end
	end
end
walk(".")

local function report(list)
	table.sort(list)
	local text = table.getn(list) .. " found:"
	for i = 1, math.min(table.getn(list), 12) do text = text .. "\n  " .. list[i] end
	wow.ok(table.getn(list) == 0, text)
end
local function moduleOf(name)
	name = BB:HasTranslation(name) and BB[name] or name
	return BigWigs:HasModule(name) and BigWigs:GetModule(name)
end
local function active(name)
	local module = moduleOf(name)
	return module and BigWigs:IsModuleActive(module) and true or false
end

wow.advance(10)

-- "Outland" is in neither file: no other name to give it
wow.test("no zone text is compared to an English name directly", function()
	local bad = {}
	for path, s in pairs(sources) do
		for name in string.gfind(s, 'ZoneText%(%)%s*[=~]=%s*"([^"]*)"') do
			if name ~= "Outland" then table.insert(bad, path .. ": " .. name) end
		end
		for name in string.gfind(s, 'zonename%s*=%s*"([^"]*)"') do table.insert(bad, path .. ": " .. name) end
	end
	report(bad)
end)

-- (modules are registered under their name in the client's language)
wow.test("a module asked for by a name written in the code exists under it", function()
	local bad = {}
	for path, s in pairs(sources) do
		for method, name in string.gfind(s, ':([%a]+)%("([^"]+)"') do
			if (method == "IsModuleActive" or method == "EnableModule" or method == "DisableModule" or method == "GetModule"
				or method == "HasModule" or method == "ToggleModuleActive") and not BigWigs:HasModule(name) then
				table.insert(bad, path .. ": " .. name)
			end
		end
	end
	report(bad)
end)

wow.test("the zones given to InZone have an official name in this language", function()
	local bad, uses = {}, 0
	for path, s in pairs(sources) do
		for name in string.gfind(s, 'InZone%("([^"]+)"') do
			uses = uses + 1
			if not namesOf(name)[1] then table.insert(bad, path .. ": " .. name) end
			for _, here in ipairs(namesOf(name)) do
				if not BigWigs:InZone(name, here) then table.insert(bad, name .. ": " .. here) end
				if name ~= "Naxxramas" and BigWigs:InZone("Naxxramas", here) then table.insert(bad, here .. " taken for Naxxramas") end
			end
		end
	end
	wow.ok(uses > 20, uses .. " uses")
	report(bad)
end)

wow.test("every boss module sees its zone", function()
	local n, bad = 0, {}
	for path, s in pairs(sources) do
		for name, english in string.gfind(s, 'BigWigs:ModuleDeclaration%("([^"]+)", "([^"]+)"%)') do
			local module = moduleOf(name)
			if module and string.find(path, "^%./Raids/") then
				n = n + 1
				-- declared "Karazhan": the raid is the zone "Tower of Karazhan"
				local names = namesOf(english == "Karazhan" and "Tower of Karazhan" or english)
				if not names[1] then table.insert(bad, name .. ": no name for " .. english) end
				for _, here in ipairs(names) do
					if not BigWigs:ZoneIsTrigger(module, here) then table.insert(bad, name .. ": " .. here) end
				end
				if BigWigs:ZoneIsTrigger(module, "Nowhere") then table.insert(bad, name .. ": Nowhere") end
			end
		end
	end
	wow.ok(n > 100, n .. " boss modules (load the packs: wowtest . Raids/* ...)")
	report(bad)
end)

wow.test("every pack loads in its zone, whichever name it has", function()
	local tocs = {}
	for _, dir in ipairs(wow.sys.dir("Raids")) do
		if dir.dir and not string.find(dir.name, "^%.") and dir.name ~= "Other" then
			local toc = read("Raids/" .. dir.name .. "/BigWigs_" .. dir.name .. ".toc")
			local _, _, zones = string.find(toc, "## X%-BigWigs%-LoadInZone: ([^\n]*)")
			table.insert(tocs, { name = dir.name, zones = zones })
		end
	end
	wow.ok(table.getn(tocs) >= 14, table.getn(tocs) .. " packs")
	reals = { GetNumAddOns, IsAddOnLoaded, IsAddOnLoadOnDemand, GetAddOnMetadata, BigWigsLoD.LoadPacks }
	local got
	GetNumAddOns = function() return table.getn(tocs) end
	IsAddOnLoaded = function() return nil end
	IsAddOnLoadOnDemand = function() return 1 end
	GetAddOnMetadata = function(i, field) return field == "X-BigWigs-LoadInZone" and tocs[i].zones or nil end
	BigWigsLoD.LoadPacks = function(_, packs) for _, i in ipairs(packs) do got[i] = true end end
	local bad = {}
	for i, toc in ipairs(tocs) do
		for english in string.gfind(toc.zones, "%s*([^,]+)") do
			for _, here in ipairs(namesOf(english)) do
				got = {}
				BigWigsLoD:InitializeLoD()
				BigWigsLoD:LoadZone(here)
				if not got[i] then table.insert(bad, toc.name .. ": " .. here) end
			end
		end
	end
	GetNumAddOns, IsAddOnLoaded, IsAddOnLoadOnDemand, GetAddOnMetadata, BigWigsLoD.LoadPacks = unpack(reals)
	report(bad)
end)

wow.test("BigWigs comes on outside a raid group in the three dungeons, not elsewhere", function()
	BigWigs.db.profile.showfirsttimepopup = false
	for _, english in ipairs({ "The Black Morass", "Dire Maul", "Stratholme" }) do
		for _, here in ipairs(namesOf(english)) do
			-- walking in
			zone = "Nowhere"
			BigWigs:ToggleActive(false)
			wow.fire("ZONE_CHANGED_NEW_AREA")
			wow.ok(not BigWigs:IsActive(), "off elsewhere")
			zone = here
			wow.fire("ZONE_CHANGED_NEW_AREA")
			wow.ok(BigWigs:IsActive(), "on in " .. here)
			-- login or /reload inside
			BigWigs.loading = true
			BigWigs:AceEvent_FullyInitialized()
			wow.ok(BigWigs:IsActive(), "stays on at login in " .. here)
		end
	end
	zone = "Nowhere"
	BigWigs.loading = true
	BigWigs:AceEvent_FullyInitialized()
	wow.ok(not BigWigs:IsActive(), "off at login elsewhere")
	BigWigs:ToggleActive(true)
end)

wow.test("the battleground modules start in their battleground", function()
	for _, english in ipairs({ "Alterac Valley", "Arathi Basin" }) do
		for _, here in ipairs(namesOf(english)) do
			zone = "Nowhere"
			BigWigs:DisableModule(english)
			wow.fire("ZONE_CHANGED_NEW_AREA")
			wow.ok(not active(english), english .. " off elsewhere")
			zone = here
			wow.fire("ZONE_CHANGED_NEW_AREA")
			wow.ok(active(english), english .. " on in " .. here)
			BigWigs:DisableModule(english)
		end
	end
	zone = "Nowhere"
end)

-- Through the client's event: the module hears it again each time it was turned off (boss dead),
-- but not after the player stopped it by hand (see test_module_cycles.lua).
wow.test("the modules enabled by a part of their instance", function()
	raid = 1
	local function walkTo(name)
		part = name
		wow.fire("MINIMAP_ZONE_CHANGED")
	end
	for name, english in pairs({
		["Ragnaros"] = "Ragnaros' Lair", ["Sapphiron"] = "Sapphiron's Lair", ["Kel'Thuzad"] = "Kel'Thuzad Chamber",
		["Pyroguard Emberseer"] = "Hall of Binding", ["Warchief Rend Blackhand"] = "Blackrock Stadium",
		["Solakar Flamewreath"] = "The Rookery",
	}) do
		local module = moduleOf(name)
		wow.ok(module, name)
		for _, here in ipairs(namesOf(english)) do
			for try = 1, 2 do
				BigWigs:DisableModule(module:ToString())
				walkTo("Nowhere")
				wow.ok(not active(name), name .. " off elsewhere")
				walkTo(here)
				wow.ok(active(name), name .. " on in " .. here .. ", time " .. try)
			end
			BigWigs:ToggleModuleActive(module, false)
			walkTo("Nowhere")
			walkTo(here)
			wow.ok(not active(name), name .. " stopped by hand stays off in " .. here)
			BigWigs:ToggleModuleActive(module, true)
			BigWigs:DisableModule(module:ToString())
		end
	end
	part, raid = nil, 0
end)

wow.test("a module that turns others off when its fight starts finds them", function()
	raid = 1
	for name, other in pairs({
		["Emeriss"] = "Lethon", ["Lethon"] = "Taerar", ["Taerar"] = "Ysondre", ["Ysondre"] = "Emeriss",
		["Qiraji Mindslayer"] = "The Prophet Skeram",
	}) do
		local module, second = moduleOf(name), moduleOf(other)
		BigWigs:EnableModule(module:ToString(), true)
		BigWigs:EnableModule(second:ToString(), true)
		wow.ok(active(other), other .. " on")
		module:Engage()
		wow.ok(not active(other), other .. " turned off by " .. name)
		BigWigs:DisableModule(module:ToString())
	end
	BigWigs:EnableModule(moduleOf("The Twin Emperors"):ToString(), true)
	moduleOf("The Twin Emperors"):Engage()
	BigWigs:DisableModule(moduleOf("The Twin Emperors"):ToString())
	raid = 0
end)

wow.test("the danger areas and the options window know the zone too", function()
	for _, english in ipairs({ "Molten Core", "Blackwing Lair", "Onyxia's Lair", "Zul'Gurub", "The Black Morass", "Feralas" }) do
		for _, here in ipairs(namesOf(english)) do
			wow.eq(BigWigs:EnglishZone(here), english)
			wow.eq(BigWigs:ZoneName(here), BZ[english])
		end
	end
	wow.eq(BigWigs:EnglishZone("Nowhere"), "Nowhere")
	wow.eq(BigWigs:ZoneName(nil), nil)
end)

wow.done()
