-- For test_rejoin.lua (wowtest --pre): runs the client of the raider who answers (rejoin_first.lua) in a
-- process of its own, in another language than this one (German; English for a German client).
local path = (wow.os.getenv("TEMP") or ".") .. "\\bwrejoin" .. wow.os.time() .. "_" .. math.random(1, 1e6) .. string.gsub(tostring({}), "[^%w]", "") .. ".lua"
local home = string.gsub(wow.clientDir, "/", "\\") .. "\\.."
local packs = ""
for _, p in ipairs({ "AQ20", "AQ40", "BWL", "BlackMorass", "DireMaul", "EmeraldSanctum", "Karazhan", "KarazhanUpper", "MC", "Naxxramas", "Onyxia", "TMH", "UBRS", "ZG" }) do
	packs = packs .. " Raids/" .. p
end
local locale = wow.os.getenv("BWGIVER") or GetLocale()
local command = 'set "BWREJOIN=' .. path .. '" && set "BWASKER=' .. GetLocale() .. '" && "' .. home .. '\\bin\\lua50.exe" "' .. home .. '\\lua\\wowtest.lua"' .. (wow.vanilla and " --vanilla" or "")
	.. " --locale " .. locale .. " --pre tools/tests/reload_common.lua ." .. packs .. " tools/tests/rejoin_first.lua"
local code = wow.os.execute('"' .. command .. '"')
local f = wow.io.open(path, "rb")
assert(f and code == 0, "the other client failed (" .. tostring(code) .. ")")
f:close()
local common = wow.io.open("tools/tests/reload_common.lua", "rb")
local source = common:read("*a")
common:close()
assert(loadstring(source))()
wow.runFile(path)
wow.os.remove(path)
-- (nobody fights yet when this client enters the world)
wow.units.player.inCombat, wow.raid[1].inCombat, wow.raid[2].inCombat = nil, nil, nil
