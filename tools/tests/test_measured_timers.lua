-- From the addon folder: wowtest --pre tools/tests/pre_superwow_full.lua . Raids/AQ40 Raids/KarazhanUpper tools/tests/test_measured_timers.lua
-- and without SuperWoW: wowtest . Raids/AQ40 Raids/KarazhanUpper tools/tests/test_measured_timers.lua
-- Measured in game: Ouro's submerge is a cast (26063, SuperWoW), Keeper Gnarlmoon's Lunar Shift
-- comes every 26 s, Incantagos' Ley-Line Disturbance every 30 s and his Ley-Beam at random.

wow.advance(20)

local names = { ["0xF130003C9D000001"] = "Ouro", ["0xF130003C9D000002"] = "Qiraji Scarab", player = "Tester" }
UnitName = function(u) return names[u] end

local bars, said
local function start(name)
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	bars, said = {}, {}
	m.Bar = function(self, text, time) bars[text] = time end
	m.IntervalBar = function(self, text, a, b) bars[text] = { a, b } end
	m.DelayedBar = function(self, delay, text, time) bars[text] = delay + time end
	m.RemoveBar = function(self, text) bars[text] = nil end
	m.Message = function(self, text) said[text] = (said[text] or 0) + 1 end
	m:Engage()
	return m, AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
end

wow.test("Ouro: under ground from his cast, not from his missing target", function()
	local m, L = start("Ouro")
	m.IsOuroVisible = function() return m.seen end
	m.seen = true
	wow.advance(12)
	if SUPERWOW_VERSION then
		m.seen = false -- nobody targets him: he is still there
		wow.advance(12)
		wow.eq(said[L["msg_submerge"]], nil)
		wow.fire("UNIT_CASTEVENT", "0xF130003C9D000002", "", "START", 26063, 1500)
		wow.fire("UNIT_CASTEVENT", "0xF130003C9D000001", "", "START", 26103, 1500)
		wow.eq(said[L["msg_submerge"]], nil)
		wow.fire("UNIT_CASTEVENT", "0xF130003C9D000001", "", "START", 26063, 1500)
		wow.eq(said[L["msg_submerge"]], 1)
		wow.eq(bars[L["bar_submergeDuration"]], 30)
		wow.advance(1.5)
		wow.fire("UNIT_CASTEVENT", "0xF130003C9D000001", "", "CAST", 26063, 0)
		wow.eq(said[L["msg_submerge"]], 1)
		wow.advance(28)
		wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Ouro's Ground Rupture hits Alice for 1000 Nature damage.")
		wow.eq(said[L["msg_emerge"]], 1)
		wow.fire("UNIT_CASTEVENT", "0xF130003C9D000001", "", "START", 26063, 1500)
		wow.eq(said[L["msg_submerge"]], 2)
	else
		m.seen = false
		wow.advance(2)
		wow.eq(said[L["msg_submerge"]], 1)
		wow.eq(bars[L["bar_submergeDuration"]], 27)
	end
	BigWigs:DisableModule("Ouro")
end)

wow.test("Keeper Gnarlmoon: Lunar Shift every 26 s", function()
	local m, L = start("Keeper Gnarlmoon")
	wow.eq(bars[L["bar_lunarShiftCD"]], 26)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Keeper Gnarlmoon begins to perform Lunar Shift.")
	wow.eq(bars[L["bar_lunarShiftCD"]], 26)
	BigWigs:DisableModule("Keeper Gnarlmoon")
end)

wow.test("Incantagos: Ley-Line every 30 s, no Ley-Beam bar", function()
	local m, L = start("Ley-Watcher Incantagos")
	wow.eq(bars[L["bar_leyLineCD"]], 30)
	for text in pairs(bars) do wow.eq(string.find(text, "Beam"), nil) end
	bars = {}
	m:LeyLine()
	wow.eq(bars[L["bar_leyLineCD"]], 30)
	BigWigs:DisableModule("Ley-Watcher Incantagos")
end)
wow.done()
