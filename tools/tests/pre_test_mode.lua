-- For test_test_mode_reload.lua (wowtest --pre): the saved variables test_test_mode.lua ends its
-- "kept" test with (test mode on), the raid packs, and a player already in Molten Core, alone,
-- whose client does not know the zone's name yet (the test sets zoneKnown).
local f = wow.io.open("tools/tests/pre_lod_packs.lua", "rb")
local source = f:read("*a")
f:close()
assert(loadstring(source))()

BigWigsDBPerChar = { global = { testmode = true } }

printed = {}
local add = DEFAULT_CHAT_FRAME.AddMessage
DEFAULT_CHAT_FRAME.AddMessage = function(self, text, a, b, c, d) table.insert(printed, tostring(text)) return add(self, text, a, b, c, d) end

zoneKnown = false
local function zone() return zoneKnown and "Molten Core" or "" end
GetRealZoneText = zone
GetZoneText = zone
GetNumRaidMembers = function() return 0 end
