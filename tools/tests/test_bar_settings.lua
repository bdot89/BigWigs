-- From the addon folder: wowtest . Raids/MC tools/tests/test_bar_settings.lua
-- Settings of the bars (Plugins/Bars.lua, issue #205): width, height, font, text size, space
-- between bars, seconds left of the emphasis. Seen at once on the bars that are up; untouched,
-- the bars are CandyBar's own.

GetNumRaidMembers = function() return 1 end
GetRaidRosterInfo = function() return UnitName("player"), 2, 1, 60, "Warrior", "WARRIOR", "", 1 end
wow.advance(12)
BigWigs:ToggleActive(true)
wow.advance(1)

local cb = AceLibrary("CandyBar-2.2")
local B = BigWigsBars
local args = B.consoleOptions.args
local emphasis = args.emphasize.args
local owner = BigWigs:GetModule("Garr")
local KEYS = { "width", "height", "font", "fontSize", "spacing" }

local function start(text, time) owner:Bar(text, time, "Spell_Fire_Fire", true, "Red") end
local function handler(text) return cb.var.handlers["BigWigsBar " .. text] end
local function frame(text) return handler(text).frame end
local function reset()
	for _, text in ipairs({ "A", "B", "C", "Old" }) do owner:RemoveBar(text) end
	for _, key in ipairs(KEYS) do B.db.profile[key] = nil end
	B.db.profile.emphasizeAt = 10
	B:Restyle()
end
-- what is drawn, as one text
local function look(text)
	local f, t = frame(text), {}
	local function add(...) for i = 1, arg.n do table.insert(t, tostring(arg[i])) end end
	for _, part in ipairs({ f, f.icon, f.statusbar, f.statusbarbg, f.text, f.timertext, f.spark }) do
		add(part:GetWidth(), part:GetHeight())
	end
	add(f.text:GetFont())
	add(f.timertext:GetFont())
	return table.concat(t, " ")
end
local function yOf(text) local _, _, _, _, y = frame(text):GetPoint(1) return y end

wow.test("never touched: the bars are CandyBar's own", function()
	for _, key in ipairs(KEYS) do wow.eq(B.db.profile[key], nil, key) end
	start("A", 100)
	local set, real = 0, {}
	for _, name in ipairs({ "SetWidth", "SetHeight", "SetFontSize" }) do
		local n = name
		real[n] = B[ "SetCandyBar" .. string.sub(n, 4) ]
		B["SetCandyBar" .. string.sub(n, 4)] = function(...) set = set + 1; return real[n](unpack(arg)) end
	end
	start("B", 100)
	wow.eq(set, 0, "nothing set on it")
	for n, f in pairs(real) do B["SetCandyBar" .. string.sub(n, 4)] = f end
	local f = frame("B")
	wow.eq(f.statusbar:GetWidth(), 200)
	wow.eq(f:GetHeight(), 22)
	wow.eq(f.text:GetHeight(), 22)
	wow.eq(math.abs(yOf("A") - yOf("B")), 22, "one under the other, no space")
end)

wow.test("the options show what is drawn, before anything is set", function()
	reset()
	wow.eq(args.width.get(), 200)
	wow.eq(args.height.get(), 22)
	wow.eq(args.fontsize.get(), 11)
	wow.eq(args.spacing.get(), 0)
	wow.eq(args.font.get(), "Default")
	wow.eq(emphasis.time.get(), 10)
end)

wow.test("width and height: the bars up now, and the next ones", function()
	reset()
	start("A", 100); start("B", 100)
	args.width.set(300)
	args.height.set(30)
	start("C", 100)
	for _, text in ipairs({ "A", "B", "C" }) do
		local f = frame(text)
		wow.eq(f.statusbar:GetWidth(), 300, text)
		wow.eq(f:GetWidth(), 330, text)
		wow.eq(f:GetHeight(), 30, text)
		wow.eq(f.icon:GetHeight(), 30, text)
		wow.eq(f.text:GetWidth(), (300 - 33) * .9, text)
	end
	wow.eq(math.abs(yOf("A") - yOf("B")), 30, "the group follows")
	wow.eq(look("A"), look("C"))
end)

wow.test("the bar keeps its time and its place while it is changed", function()
	reset()
	start("A", 100)
	wow.advance(50)
	args.width.set(400)
	local h = handler("A")
	wow.ok(math.abs(h.time - h.elapsed - 50) < .3)
	local _, _, _, x = h.frame.spark:GetPoint(1)
	wow.ok(math.abs(x - 200) < 2, "spark at " .. tostring(x))
end)

wow.test("font and text size", function()
	reset()
	start("A", 100)
	args.fontsize.set(18)
	args.font.set("Morpheus")
	start("B", 100)
	for _, text in ipairs({ "A", "B" }) do
		for _, part in ipairs({ "text", "timertext" }) do
			local font, size = frame(text)[part]:GetFont()
			wow.eq(font, "Fonts\\MORPHEUS.TTF", text .. part)
			wow.eq(size, 18, text .. part)
		end
	end
	args.font.set("Default")
	wow.eq((frame("A").text:GetFont()), (GameFontHighlight:GetFont()))
	wow.eq(B.db.profile.font, nil)
end)

wow.test("a font this client has not: its own one", function()
	reset()
	B.db.profile.font = "Gone"
	start("A", 100)
	wow.eq((frame("A").text:GetFont()), (GameFontHighlight:GetFont()))
	wow.eq(args.font.get(), "Default")
end)

wow.test("one line of text whatever the sizes", function()
	reset()
	start("A", 100)
	for _, height in ipairs({ 12, 22, 40 }) do
		for _, size in ipairs({ 6, 11, 24 }) do
			args.height.set(height)
			args.fontsize.set(size)
			local line = frame("A").text:GetHeight()
			wow.ok(line >= size and line < 2 * size, height .. "/" .. size .. ": " .. line)
			wow.ok(frame("A").text:GetWidth() > 0)
		end
	end
	args.width.set(100)
	args.fontsize.set(24)
	wow.ok(frame("A").text:GetWidth() > 0, "narrowest bar, largest text")
end)

wow.test("the space between bars", function()
	reset()
	start("A", 100); start("B", 100)
	args.spacing.set(8)
	wow.eq(math.abs(yOf("A") - yOf("B")), 30)
	args.spacing.set(0)
	wow.eq(math.abs(yOf("A") - yOf("B")), 22)
end)

wow.test("back to the default values: the look of the first day", function()
	reset()
	start("Old", 100)
	local before = look("Old")
	args.width.set(150); args.height.set(35); args.fontsize.set(20); args.font.set("Skurri"); args.spacing.set(5)
	wow.ok(look("Old") ~= before)
	reset()
	start("Old", 100)
	wow.eq(look("Old"), before, "on a frame that had the other sizes")
end)

wow.test("another addon's bar on the same frames is not touched", function()
	reset()
	args.width.set(300)
	cb:Register("Other", 50, "Other", "Interface\\Icons\\Spell_Fire_Fire", "red")
	cb:Start("Other", true)
	args.width.set(350)
	wow.eq(cb.var.handlers.Other.frame.statusbar:GetWidth(), 200)
	cb:Unregister("Other")
end)

-- the group of a bar: "BigWigsEmphasizedGroup" once emphasized
local function emphasized(text)
	return B.frames.emphasizeAnchor.movingBars["BigWigsBar " .. text] and true or handler(text).group == "BigWigsEmphasizedGroup"
end

wow.test("emphasis at 10 s by default, bars of 20 s and less from the start", function()
	reset()
	start("A", 20); start("B", 21)
	wow.ok(emphasized("A") and not emphasized("B"))
	wow.advance(10.5)
	wow.ok(not emphasized("B"))
	wow.advance(1)
	wow.ok(emphasized("B"))
end)

wow.test("emphasis at another time, also for the bars already waiting", function()
	reset()
	start("A", 60)
	emphasis.time.set(30)
	wow.advance(29)
	wow.ok(not emphasized("A"))
	wow.advance(1.5)
	wow.ok(emphasized("A"), "30 s left")
	reset()
	start("A", 60)
	wow.advance(45)
	wow.ok(not emphasized("A"))
	emphasis.time.set(20)
	wow.advance(.3)
	wow.ok(emphasized("A"), "15 s left, 20 asked")
	reset()
	emphasis.time.set(3)
	start("A", 7)
	wow.ok(not emphasized("A"))
	wow.advance(4.5)
	wow.ok(emphasized("A"))
	start("B", 12)
	emphasis.time.set(5)
	wow.advance(6)
	wow.ok(not emphasized("B"))
	owner:RemoveBar("B")
	wow.advance(3)
	wow.ok(not handler("B"), "a bar stopped meanwhile stays stopped")
end)

wow.test("the raid mark fits the text or goes beside the bar, at every size", function()
	reset()
	if not BigWigsMobMarks then return end
	local asked = 0
	local can, of = BigWigsMobMarks.CanDrawInText, BigWigsMobMarks.MarkOf
	BigWigsMobMarks.CanDrawInText = function() return true end
	BigWigsMobMarks.MarkOf = function() return 8 end
	start("A", 100)
	B:BigWigs_SetBarRaidMark(owner, "A", "0xF130000001000001", 8)
	for _, height in ipairs({ 12, 40 }) do
		args.height.set(height)
		for _, size in ipairs({ 6, 24 }) do
			args.fontsize.set(size)
			local f = frame("A")
			local inside = string.find(handler("A").text, "|T", 1, true)
			local side = f.bwRaidMark and f.bwRaidMark:IsShown()
			wow.ok((inside and not side) or (side and not inside), "one mark at " .. height .. "/" .. size)
			if side then wow.eq(f.bwRaidMark:GetHeight(), height, "as high as the bar") end
		end
	end
	BigWigsMobMarks.CanDrawInText, BigWigsMobMarks.MarkOf = can, of
end)

wow.test("everything is in the saved variables", function()
	reset()
	args.width.set(250); args.height.set(25); args.fontsize.set(14); args.font.set("Skurri"); args.spacing.set(4); emphasis.time.set(15)
	local found
	local function find(t, seen)
		if seen[t] then return end
		seen[t] = true
		if rawget(t, "width") == 250 and t.height == 25 and t.fontSize == 14 and t.font == "Skurri" and t.spacing == 4 and t.emphasizeAt == 15 then found = true end
		for _, v in pairs(t) do if type(v) == "table" then find(v, seen) end end
	end
	find(BigWigsDB, {})
	wow.ok(found, "BigWigsDB")
	reset()
end)
