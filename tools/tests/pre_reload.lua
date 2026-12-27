-- For test_reload.lua (wowtest --pre): runs the session before the /reload (reload_first.lua) in a
-- process of its own, and puts what it saved where the client puts it.
local path = (wow.os.getenv("TEMP") or ".") .. "\\bwreload" .. wow.os.time() .. "_" .. math.random(1, 1e6) .. string.gsub(tostring({}), "[^%w]", "") .. ".lua"
local home = string.gsub(wow.clientDir, "/", "\\") .. "\\.."
local packs = ""
for _, p in ipairs({ "AQ20", "AQ40", "BWL", "BlackMorass", "DireMaul", "EmeraldSanctum", "Karazhan", "KarazhanUpper", "MC", "Naxxramas", "Onyxia", "TMH", "UBRS", "ZG" }) do
	packs = packs .. " Raids/" .. p
end
local command = 'set "BWRELOAD=' .. path .. '" && "' .. home .. '\\bin\\lua50.exe" "' .. home .. '\\lua\\wowtest.lua"' .. (wow.vanilla and " --vanilla" or "")
	.. " --pre tools/tests/reload_common.lua ." .. packs .. " tools/tests/reload_first.lua"
local code = wow.os.execute('"' .. command .. '"')
local f = wow.io.open(path, "rb")
assert(f and code == 0, "the first session failed (" .. tostring(code) .. ")")
f:close()
local common = wow.io.open("tools/tests/reload_common.lua", "rb")
local source = common:read("*a")
common:close()
assert(loadstring(source))()
wow.runFile(path)
wow.os.remove(path)

-- the interface is back 4 s after the logout, in the fight with Garr
wow.setTime(SEEN.real.clock + 4)
BigWigsReloadDB = RELOADS.real
raidZone = SEEN.real.zone
wow.units.raid2target = { name = "Garr", npc = true, inCombat = true, health = 80, healthMax = 100, hostile = true }

-- Garr's module also follows an aura from its OnEngage, as the Wyrmguards' does (world icons: DucielPerf)
DP_AttachIcon, DP_UpdateIcon, DP_RemoveModel, DP_ModelExists = function() end, function() end, function() end, function() end
DP_GetModelStats = function() return { iconVersion = 2 } end
local packs = CreateFrame("Frame")
packs:RegisterEvent("ADDON_LOADED")
packs:SetScript("OnEvent", function()
	if not (BigWigs and BigWigs.HasModule and BigWigs:HasModule("Garr")) then return end
	packs:UnregisterAllEvents()
	local garr = BigWigs:GetModule("Garr")
	local engage = garr.OnEngage
	garr.OnEngage = function(self)
		engage(self)
		self:TrackAuraIcons("test", { names = {}, auras = {} })
	end
end)

-- all that is sent, told or played
sent, told = {}, {}
