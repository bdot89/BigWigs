-- For test_ducielperf_notice.lua (wowtest --pre): a login. The addons are loaded before the character
-- exists (UnitLevel gives 0), unlike at a /reload.
local level = UnitLevel
UnitLevel = function() return 0 end
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function() UnitLevel = level end)
