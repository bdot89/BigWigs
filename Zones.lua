-- Zone names in the client's language.
--
-- GetRealZoneText() is the zone's name in AreaTable.dbc, in the client's language. GetZoneText()
-- and GetMinimapZoneText() can also be a name of WMOAreaTable.dbc (a part of a building). The code
-- compares them to the English name through the functions below, never directly.
--
-- Listed here, from these two files: the names Babble-Zone does not have (parts of an instance),
-- and the other names of a zone that has several in one language (some instances do, depending on
-- the part the player is in). No official names were found for zhTW. English clients use none of this.
--
-- The client's files had no French nor Korean zone names before patch-5 of December 2026: the game then
-- gives "" everywhere, and it has names Babble-Zone does not know in Portuguese. There the whole zones are known by their number,
-- see zoneByNumber (it needs ClassicAPI). The parts of an instance have none.

local BZ = AceLibrary("Babble-Zone-2.2")

local otherNames = {
	frFR = {
		["Le Rocher de la Désolation"] = "The Rock of Desolation",
		["Le Mur du scarabée"] = "The Scarab Wall",
		["Antre de Ragnaros"] = "Ragnaros' Lair",
		["Repaire de Saphiron"] = "Sapphiron's Lair",
		["Appartements de Kel'Thuzad"] = "Kel'Thuzad Chamber",
		["Place des Anciens"] = "Elders' Square",
		["Hall des liens"] = "Hall of Binding",
		["Stade des Blackrock"] = "Blackrock Stadium",
		["La colonie"] = "The Rookery",
		["Frontière de la folie"] = "Edge of Madness",
		["Anneau de sang"] = "Blood Ring",
	},
	deDE = {
		["Schwarzfelsspitze"] = "Blackrock Spire",
		["Das schwarze Fenn"] = "The Black Morass",
		["Fels der Verwüstung"] = "The Rock of Desolation",
		["Der Skarabäuswall"] = "The Scarab Wall",
		["Ragnaros' Unterschlupf"] = "Ragnaros' Lair",
		["Saphirons Hort"] = "Sapphiron's Lair",
		["Kel'Thuzads Gemächer"] = "Kel'Thuzad Chamber",
		["Ältestenplatz"] = "Elders' Square",
		["Halle der Bindung"] = "Hall of Binding",
		["Schwarzfelsstadion"] = "Blackrock Stadium",
		["Der Krähenhorst"] = "The Rookery",
		["Rand des Wahnsinns"] = "Edge of Madness",
		["Blutring"] = "Blood Ring",
	},
	esES = {
		["Cima Roca Negra"] = "Blackrock Spire",
		["Guarida Ala Negra"] = "Blackwing Lair",
		["Guarida de Alanegra"] = "Blackwing Lair",
		["Mazmorras de Gordok"] = "Dire Maul",
		["La Ciénaga Negra"] = "The Black Morass",
		["Bastión de los Fauces de Madera"] = "Timbermaw Hold",
		["Bastión de los Timbermaw"] = "Timbermaw Hold",
		["La Roca de la Desolación"] = "The Rock of Desolation",
		["Murallas del Escarabajo"] = "The Scarab Wall",
		["Guarida de Ragnaros"] = "Ragnaros' Lair",
		["Guarida de Sapphiron"] = "Sapphiron's Lair",
		["Cámara de Kel'Thuzad"] = "Kel'Thuzad Chamber",
		["Plaza de los Ancestros"] = "Elders' Square",
		["Sala de Vínculo"] = "Hall of Binding",
		["Estadio de Roca Negra"] = "Blackrock Stadium",
		["El Grajero"] = "The Rookery",
		["Borde de la Locura"] = "Edge of Madness",
		["Anillo de Sangre"] = "Blood Ring",
	},
	ruRU = {
		["Альтеракская долина"] = "Alterac Valley",
		["Скала Запустения"] = "The Rock of Desolation",
		["Стена Скарабея"] = "The Scarab Wall",
		["Логово Рагнароса"] = "Ragnaros' Lair",
		["Логово Сапфирона"] = "Sapphiron's Lair",
		["Зал Кел'Тузада"] = "Kel'Thuzad Chamber",
		["Площадь Старейшин"] = "Elders' Square",
		["Зал Оков"] = "Hall of Binding",
		["Стадион Черной горы"] = "Blackrock Stadium",
		["Гнездовье"] = "The Rookery",
		["Грань Безумия"] = "Edge of Madness",
		["Кровавое Кольцо"] = "Blood Ring",
	},
	koKR = {
		["황폐의 바위"] = "The Rock of Desolation",
		["스카라베 성벽"] = "The Scarab Wall",
		["라그나로스의 둥지"] = "Ragnaros' Lair",
		["서리고룡의 방"] = "Sapphiron's Lair",
		["켈투자드의 방"] = "Kel'Thuzad Chamber",
		["장로의 광장"] = "Elders' Square",
		["속박의 전당"] = "Hall of Binding",
		["검은바위 투기장"] = "Blackrock Stadium",
		["부화장"] = "The Rookery",
		["광란의 경계"] = "Edge of Madness",
		["피의 투기장"] = "Blood Ring",
	},
	zhCN = {
		["荒芜巨岩"] = "The Rock of Desolation",
		["甲虫之墙"] = "The Scarab Wall",
		["拉格纳罗斯之巢"] = "Ragnaros' Lair",
		["冰霜巨龙的大厅"] = "Sapphiron's Lair",
		["克尔苏加德的大厅"] = "Kel'Thuzad Chamber",
		["长者广场"] = "Elders' Square",
		["禁锢之厅"] = "Hall of Binding",
		["黑石竞技场"] = "Blackrock Stadium",
		["孵化间"] = "The Rookery",
		["疯狂之缘"] = "Edge of Madness",
		["血环"] = "Blood Ring",
	},
}

local locale = GetLocale()
local english = locale == "enUS" or locale == "enGB"
local others = otherNames[locale] or {}
otherNames = nil

local function known(name)
	return others[name] or BZ:HasReverseTranslation(name)
end

-- Map.dbc: the instances
local zoneOfMap = {
	[30] = "Alterac Valley",
	[229] = "Blackrock Spire",
	[249] = "Onyxia's Lair",
	[269] = "The Black Morass",
	[309] = "Zul'Gurub",
	[329] = "Stratholme",
	[409] = "Molten Core",
	[429] = "Dire Maul",
	[469] = "Blackwing Lair",
	[509] = "Ruins of Ahn'Qiraj",
	[529] = "Arathi Basin",
	[531] = "Ahn'Qiraj",
	[532] = "Tower of Karazhan", -- (its zone in AreaTable.dbc, also for the lower halls)
	[533] = "Naxxramas",
	[800] = "Karazhan Crypt",
	[807] = "Emerald Sanctum",
	[814] = "Tower of Karazhan",
	[819] = "Timbermaw Hold",
}
-- AreaTable.dbc: the outdoor zones with a module, and the instances' own zones, which begin
-- outside them, at their entrance
local zoneOfArea = {
	[4] = "Blasted Lands",
	[10] = "Duskwood",
	[15] = "Dustwallow Marsh",
	[16] = "Azshara",
	[41] = "Deadwind Pass",
	[47] = "The Hinterlands",
	[139] = "Eastern Plaguelands",
	[331] = "Ashenvale",
	[357] = "Feralas",
	[405] = "Desolace",
	[440] = "Tanaris",
	[1583] = "Blackrock Spire",
	[1977] = "Zul'Gurub",
	[2017] = "Stratholme",
	[2159] = "Onyxia's Lair",
	[2366] = "The Black Morass",
	[2557] = "Dire Maul",
	[2597] = "Alterac Valley",
	[2677] = "Blackwing Lair",
	[2717] = "Molten Core",
	[3358] = "Arathi Basin",
	[3428] = "Ahn'Qiraj",
	[3429] = "Ruins of Ahn'Qiraj",
	[3456] = "Naxxramas",
	[3457] = "Tower of Karazhan",
	[5086] = "Karazhan Crypt",
	[5097] = "Emerald Sanctum",
	[5640] = "Timbermaw Hold",
}
local desolation = { [5557] = true, [5558] = true, [5560] = true } -- The Rock of Desolation

-- The English name of the zone the player is in, from its number; nil: not one of these, or no
-- ClassicAPI. In an instance the area number can still be the previous zone's just after the
-- loading screen, the map's never is.
local function zoneByNumber()
	if type(GetInstanceInfo) ~= "function" then return nil end
	local ok, _, _, _, _, _, _, _, map = pcall(GetInstanceInfo)
	map = ok and tonumber(map)
	if not map then return nil end
	local area
	if (map <= 1 or map == 814) and type(C_Map) == "table" and C_Map.GetBestMapForUnit then
		local okArea, a = pcall(C_Map.GetBestMapForUnit, "player")
		area = okArea and tonumber(a)
	end
	if map == 814 and desolation[area or 0] then return "The Rock of Desolation" end
	if map > 1 then return zoneOfMap[map] end
	return zoneOfArea[area or 0]
end

-- The English name of the zone when `here`, the client's name for it, says nothing: "" or a name
-- not known. Not for the name of a part of the zone (GetMinimapZoneText()): that one stays unknown.
local function unnamedZone(here)
	if english or not here or here ~= "" and known(here) then return nil end
	local zone = GetRealZoneText()
	if here == "" and zone and zone ~= "" then return nil end
	if here ~= "" and here ~= zone and here ~= GetZoneText() then return nil end
	return zoneByNumber()
end

local function translated(zone)
	return BZ:HasTranslation(zone) and BZ[zone] or zone
end

-- The name boss modules know a zone by (module.zonename) for a name the client gives.
function BigWigs:ZoneName(here)
	local zone = here and others[here] or unnamedZone(here)
	return zone and translated(zone) or here
end

-- Is the player in this zone (English name)? `here`: what the client says when it is not
-- GetRealZoneText(), e.g. GetMinimapZoneText().
function BigWigs:InZone(zone, here)
	here = here or GetRealZoneText()
	return here == translated(zone) or here and others[here] == zone or unnamedZone(here) == zone
end

-- The English name of a zone, for tables whose keys are English names. In Russian the Karazhan
-- zones share one name: either English name can come out.
function BigWigs:EnglishZone(here)
	if english or not here then return here end
	return others[here] or here ~= "" and BZ:HasReverseTranslation(here) and BZ:GetReverseTranslation(here)
		or unnamedZone(here) or here
end

-- BigWigs is on in these zones even outside a raid group.
function BigWigs:IsSoloZone()
	local here = GetZoneText()
	return self:InZone("The Black Morass", here) or self:InZone("Dire Maul", here) or self:InZone("Stratholme", here)
end
