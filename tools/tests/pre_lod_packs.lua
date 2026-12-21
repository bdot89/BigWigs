-- For test_zone_activation.lua, test_module_cycles.lua and test_options_window.lua (wowtest --pre): the raid packs as load-on-demand addons, which
-- BigWigs' own LoadOnDemand.lua then finds and loads on entering their zone, and the settings
-- of a player who has already seen the first-time popup (the core then turns itself off at a
-- login outside a raid group).
BigWigsDB = { profiles = { Default = { showfirsttimepopup = false } } }

local packs = {
	{ name = "BigWigs_MC", dir = "Raids/MC", zone = "Molten Core" },
	{ name = "BigWigs_BWL", dir = "Raids/BWL", zone = "Blackwing Lair" },
	{ name = "BigWigs_ZG", dir = "Raids/ZG", zone = "Zul'Gurub" },
	{ name = "BigWigs_AQ40", dir = "Raids/AQ40", zone = "Ahn'Qiraj" },
	{ name = "BigWigs_Naxxramas", dir = "Raids/Naxxramas", zone = "Naxxramas" },
	{ name = "BigWigs_UBRS", dir = "Raids/UBRS", zone = "Upper Blackrock Spire" },
}
local byName = {}
for _, pack in ipairs(packs) do byName[pack.name] = pack end

-- the packs come after the addons the mock has loaded
local numAddOns, addOnInfo, onDemand, metadata, loadAddOn = GetNumAddOns, GetAddOnInfo, IsAddOnLoadOnDemand, GetAddOnMetadata, LoadAddOn
local base -- the addons loaded before any pack (the mock counts a pack once it is loaded)
local function count()
	base = base or numAddOns()
	return base
end
local function packOf(i)
	if type(i) == "number" then return packs[i - count()] end
	return byName[i]
end
GetNumAddOns = function() return count() + table.getn(packs) end
GetAddOnInfo = function(i)
	local pack = packOf(i)
	if pack then return pack.name, pack.name, nil, 1, 1, nil, "INSECURE" end
	return addOnInfo(i)
end
IsAddOnLoadOnDemand = function(i)
	if packOf(i) then return 1 end
	return onDemand(i)
end
GetAddOnMetadata = function(i, field)
	local pack = packOf(i)
	if not pack then return metadata(i, field) end
	local f = wow.io.open(pack.dir .. "/" .. pack.name .. ".toc", "rb")
	local toc = f:read("*a")
	f:close()
	local _, _, value = string.find(toc, "## " .. string.gsub(field, "%-", "%%-") .. ": ([^\r\n]*)")
	return value
end
local isLoaded = IsAddOnLoaded
IsAddOnLoaded = function(i)
	local pack = packOf(i)
	return isLoaded(pack and pack.name or i)
end
LoadAddOn = function(i)
	local pack = packOf(i)
	if not pack then return loadAddOn(i) end
	wow.loadAddon(pack.dir)
	return 1
end
