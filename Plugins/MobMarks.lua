assert(BigWigs, "BigWigs not found!")

-- Mob marks plugin
--
-- Shows the raid mark of a monster (skull, cross...) as an icon beside its name, in the timer
-- bars and the messages that are about this monster. Only the display changes: the texts, the
-- names of the bars, the syncs and what is sent to the raid stay the same.
--
-- For a boss module:
--   module.markedMobs = { "Smoldaris", "Basalthar" }
--     The monsters of the fight with a name of their own: whenever one is named in a bar or a
--     message of the module, its mark comes before the name. For a text that shortens the name:
--     { ["Kri"] = "Lord Kri" }.
--   module:MobText(text, who)
--     The bar or message `text` is about `who`: a GUID, the way to tell apart monsters of the same
--     name (call it each time the text is used for another one), or a name, for a text that does
--     not name the monster (its mark comes first then).
--   module:MobCast(caster, seconds, text1, text2)
--     The same from UNIT_CASTEVENT, for a cast that any of several monsters of one name can make.
--
-- A GUID always gets its own mark. A name gets one only when a single living monster of that name
-- is around: with two of them, no telling which one is meant, and no mark is shown.
--
-- Where: in the text, as |T...|t, that the client only draws with ClassicAPI (measured, see
-- CanDrawInText). Without it, or when the bar is too short for the text and the mark, the mark is
-- on the left of the bar's icon; a message is left as it is. A bar follows its monster: the mark
-- put, changed or taken off (RAID_TARGET_UPDATE), and once a second for the monsters that come in
-- sight. Reading marks needs SuperWoW (a GUID as a unit): without it nothing is shown.

local L = AceLibrary("AceLocale-2.2"):new("BigWigsMobMarks")
local candybar = AceLibrary("CandyBar-2.2")

L:RegisterTranslations("enUS", function()
	return {
		["Mob Marks"] = true,
		["mobmarks"] = true,
		["Show the raid mark of a monster (skull, cross...) beside its name in the bars and the messages."] = true,
		["show"] = true,
		["Show raid marks"] = true,
		["Show the raid mark of a monster as an icon beside its name, in the bars and the messages about it. Only on your screen. Needs SuperWoW, and ClassicAPI for the messages."] = true,
	}
end)

----------------------------------
--      Module Declaration      --
----------------------------------

BigWigsMobMarks = BigWigs:NewModule(L["Mob Marks"])
BigWigsMobMarks.revision = 1
BigWigsMobMarks.defaultDB = {
	show = true,
}
BigWigsMobMarks.consoleCmd = L["mobmarks"]
BigWigsMobMarks.consoleOptions = {
	type = "group",
	name = L["Mob Marks"],
	desc = L["Show the raid mark of a monster (skull, cross...) beside its name in the bars and the messages."],
	args = {
		[L["show"]] = {
			type = "toggle",
			name = L["Show raid marks"],
			desc = L["Show the raid mark of a monster as an icon beside its name, in the bars and the messages about it. Only on your screen. Needs SuperWoW, and ClassicAPI for the messages."],
			order = 1,
			get = function() return BigWigsMobMarks.db.profile.show end,
			set = function(v)
				BigWigsMobMarks.db.profile.show = v
				BigWigsMobMarks:Refresh()
			end,
		},
	},
}

local SHEET = "Interface\\TargetingFrame\\UI-RaidTargetingIcons"
local REFRESH = 1
local REFRESH_ID = "BigWigsMobMarksRefresh"

-- the icons of the sheet: 4 on a row of 64 pixels
local function sheetCell(mark)
	return math.mod(mark - 1, 4), math.floor((mark - 1) / 4)
end

-- as high as the text around it, and a space before the name
local inText = {}
for mark = 1, 8 do
	local col, row = sheetCell(mark)
	inText[mark] = string.format("|T%s:0:0:0:0:64:64:%d:%d:%d:%d|t ", SHEET, col * 16, col * 16 + 16, row * 16, row * 16 + 16)
end

------------------------------
--      Who wears what      --
------------------------------

local holders = {} -- [mark] = GUID or false (filled by the DLL)
local wearer = {}  -- [mark] = GUID, upper case; and [GUID] = mark
local readAt

local function unitExists(unit)
	local ok, exists, guid = pcall(UnitExists, unit)
	return ok and exists and true or false, ok and guid or nil
end

local function isDead(unit)
	local ok, dead = pcall(UnitIsDead, unit)
	return ok and dead and true or false
end

local function nameOf(unit)
	local ok, name = pcall(UnitName, unit)
	return ok and name or nil
end

-- The 8 marks in one go: DP_GetRaidTargets (DucielPerf 1.3), else SuperWoW's units "mark1" to
-- "mark8". Where both answer and disagree, or the game shows another mark on the monster, the
-- mark is left out.
local function readMarks()
	local now = GetTime()
	if readAt == now then return end
	readAt = now
	for key in pairs(wearer) do wearer[key] = nil end
	if not SUPERWOW_VERSION then return end
	local fromDll = false
	if type(DP_GetRaidTargets) == "function" then
		for mark = 1, 8 do holders[mark] = false end
		local ok, n = pcall(DP_GetRaidTargets, holders)
		fromDll = ok and type(n) == "number"
	end
	for mark = 1, 8 do
		local guid = fromDll and type(holders[mark]) == "string" and string.upper(holders[mark]) or nil
		local shown, other = unitExists("mark" .. mark)
		if shown and type(other) == "string" then
			other = string.upper(other)
			if not fromDll then guid = other elseif guid ~= other then guid = nil end
		end
		if guid then
			local unit = "0x" .. string.sub(guid, 3)
			if unitExists(unit) then
				local ok, index = pcall(GetRaidTargetIndex, unit)
				if not ok or index ~= mark then guid = nil end
			end
		end
		if guid then
			wearer[mark] = guid
			wearer[guid] = mark
		end
	end
end

-- is another living monster of this name around?
local function hasTwin(name, guid)
	local function other(unit, g)
		if not g then
			local exists
			exists, g = unitExists(unit)
			if not exists or type(g) ~= "string" then return false end
		end
		return string.upper(g) ~= guid and BigWigs:IsMob(nameOf(unit), name) and not isDead(unit)
	end
	if BigWigsAreas and (type(DP_ScanCreatures) == "function" or type(DP_GetNearbyCreatures) == "function") then
		-- (the list is shared: at most one reading a second)
		local around = BigWigsAreas:FindNearbyCreatures(name, 100, nil, REFRESH)
		for i = 1, table.getn(around) do
			if string.upper(around[i]) ~= guid then return true end
		end
		return false
	end
	local guids, n = BigWigs:GetNameplateGuids()
	for i = 1, n or 0 do
		if other(guids[i], guids[i]) then return true end
	end
	if other("target") or other("mouseover") then return true end
	for i = 1, GetNumRaidMembers() do
		if other("raid" .. i .. "target") then return true end
	end
	return false
end

-- who: a GUID or the name of a monster. Its mark, or nil: none, or no telling.
function BigWigsMobMarks:MarkOf(who)
	if type(who) ~= "string" or not SUPERWOW_VERSION then return nil end
	readMarks()
	if string.sub(who, 1, 2) == "0x" then return wearer[string.upper(who)] end
	local found, guid
	for mark = 1, 8 do
		local g = wearer[mark]
		local unit = g and "0x" .. string.sub(g, 3)
		if unit and unitExists(unit) and BigWigs:IsMob(nameOf(unit), who) and not isDead(unit) and not UnitIsPlayer(unit) then
			if found then return nil end
			found, guid = mark, g
		end
	end
	if not found or hasTwin(who, guid) then return nil end
	return found
end

------------------------------
--      In a text           --
------------------------------

-- Does this client draw |T...|t in a text? If not, it writes it out: far wider than an icon.
local ruler, drawsInText
local function measure(text, font, size, flags)
	if not ruler then
		ruler = CreateFrame("Frame", nil, UIParent):CreateFontString(nil, "OVERLAY", "GameFontNormal")
		ruler:Hide()
	end
	if font then ruler:SetFont(font, size, flags) end
	ruler:SetText(text)
	return ruler:GetStringWidth() or 0
end

function BigWigsMobMarks:CanDrawInText()
	if drawsInText == nil then
		local _, size = GameFontNormal:GetFont()
		local width = measure(inText[8])
		if width <= 0 then return false end -- (font not loaded yet: asked again)
		drawsInText = width < (size or 12) * 3
	end
	return drawsInText
end

-- (for the tests)
function BigWigsMobMarks:ForgetClient() drawsInText = nil end

-- where `name` stands in the text, as a word of its own
local function findName(text, name)
	local from = 1
	while true do
		local first, last = string.find(text, name, from, true)
		if not first then return nil end
		if not string.find(string.sub(text, first - 1, first - 1), "%a")
			and not string.find(string.sub(text, last + 1, last + 1), "%a") then
			return first, last
		end
		from = first + 1
	end
end

-- module.markedMobs as a list of { what is written, monster }, longest first ("Flamewaker
-- Priest" before "Flamewaker")
local written = {} -- [the table] = list
local function writtenNames(mobs)
	local list = written[mobs]
	if list then return list end
	list = {}
	for key, mob in pairs(mobs) do
		if type(key) == "string" then table.insert(list, { key, mob }) end
		for _, name in ipairs(BigWigs:MobNames(mob)) do table.insert(list, { name, mob }) end
	end
	table.sort(list, function(a, b)
		if string.len(a[1]) ~= string.len(b[1]) then return string.len(a[1]) > string.len(b[1]) end
		return a[1] < b[1]
	end)
	written[mobs] = list
	return list
end

-- The monsters a text of `module` is about: list of { who, place in the text } by place, or
-- nil. Read once, when the text comes: the marks are looked up afterwards.
local function mobOfText(module, text)
	local who = module.mobTexts and module.mobTexts[text]
	local ends = who and module.mobTextsUntil and module.mobTextsUntil[text]
	if ends and GetTime() > ends then return nil end
	return who or nil
end

local function subjectsOf(module, text, who)
	if who then
		local name, first
		if string.sub(who, 1, 2) == "0x" then name = nameOf(who) else name = who end
		if name then
			for _, n in ipairs(BigWigs:MobNames(name)) do
				first = first or findName(text, n)
			end
		end
		return { { who, first or 1 } }
	end
	if type(module.markedMobs) ~= "table" then return nil end
	local subjects, left = nil, text
	for _, entry in ipairs(writtenNames(module.markedMobs)) do
		local first, last = findName(left, entry[1])
		if first then
			-- (blanked, for a shorter name inside this one)
			left = string.sub(left, 1, first - 1) .. string.rep("\1", last - first + 1) .. string.sub(left, last + 1)
			subjects = subjects or {}
			table.insert(subjects, { entry[2], first })
		end
	end
	if subjects then table.sort(subjects, function(a, b) return a[2] < b[2] end) end
	return subjects
end

-- the text with the marks in it, and the first mark (nil: no mark, same text)
local function decorate(text, subjects, fixed)
	local out, from, firstMark = "", 1, nil
	for _, subject in ipairs(subjects) do
		local mark = fixed or BigWigsMobMarks:MarkOf(subject[1])
		if mark and inText[mark] then
			out = out .. string.sub(text, from, subject[2] - 1) .. inText[mark]
			from = subject[2]
			firstMark = firstMark or mark
		end
	end
	if not firstMark then return text, nil end
	return out .. string.sub(text, from), firstMark
end

local function isOn()
	return BigWigsMobMarks.db.profile.show and true or false
end

-- the text of a message to show on the screen (Plugins/Messages.lua)
function BigWigsMobMarks:MessageText(module, text)
	if type(module) ~= "table" or type(text) ~= "string" or not isOn() or not SUPERWOW_VERSION then return text end
	if not self:CanDrawInText() then return text end
	local subjects = subjectsOf(module, text, mobOfText(module, text))
	return subjects and decorate(text, subjects) or text
end

------------------------------
--      The bars            --
------------------------------

-- bar id -> { handler, module, text, subjects, who, fixed (mark for a monster that can't be read) }
local bars = {}

local function hideSide(frame)
	if frame and frame.bwRaidMark then frame.bwRaidMark:Hide() end
end

-- the mark on the left of the bar's icon
local function showSide(frame, mark)
	local m = frame.bwRaidMark
	if not m then
		m = CreateFrame("Frame", nil, frame)
		m.tex = m:CreateTexture(nil, "OVERLAY")
		m.tex:SetAllPoints(m)
		m.tex:SetTexture(SHEET)
		-- the bars' frames are used again by other bars: gone when this one is
		m:SetScript("OnHide", function() this:Hide() end)
		frame.bwRaidMark = m
	end
	local size = frame.icon and frame.icon:GetHeight() or frame:GetHeight()
	m:ClearAllPoints()
	m:SetWidth(size)
	m:SetHeight(size)
	m:SetPoint("RIGHT", frame.icon or frame, "LEFT", -2, 0)
	local col, row = sheetCell(mark)
	m.tex:SetTexCoord(col * 0.25, col * 0.25 + 0.25, row * 0.25, row * 0.25 + 0.25)
	m.mark = mark
	m:Show()
end

local function fits(frame, text)
	local font, size, flags = frame.text:GetFont()
	return measure(text, font, size, flags) <= (frame.text:GetWidth() or 0)
end

local function updateBar(id, bar)
	local h = candybar.var.handlers[id]
	if not h or h ~= bar.handler or not h.frame then
		bars[id] = nil
		return
	end
	local text, mark = bar.text, nil
	if isOn() then text, mark = decorate(bar.text, bar.subjects, bar.fixed) end
	if mark then
		-- as wide as the last time it was measured: same text, same font, same place for it
		local width = h.frame.text:GetWidth()
		local font, size = h.frame.text:GetFont()
		if bar.asked ~= text or bar.width ~= width or bar.font ~= font or bar.size ~= size then
			bar.asked, bar.width, bar.font, bar.size = text, width, font, size
			bar.inside = BigWigsMobMarks:CanDrawInText() and fits(h.frame, text)
		end
		if not bar.inside then text = bar.text end
	end
	if h.text ~= text then candybar:SetText(id, text) end
	if mark and not bar.inside then showSide(h.frame, mark) else hideSide(h.frame) end
end

local function watch()
	local self = BigWigsMobMarks
	if next(bars) then
		if not self:IsEventScheduled(REFRESH_ID) then
			self:ScheduleRepeatingEvent(REFRESH_ID, self.Refresh, REFRESH, self)
		end
	elseif self:IsEventScheduled(REFRESH_ID) then
		self:CancelScheduledEvent(REFRESH_ID)
	end
end

function BigWigsMobMarks:Refresh()
	readAt = nil
	for id, bar in pairs(bars) do updateBar(id, bar) end
	watch()
end

-- A bar has just started, with its plain text (Plugins/Bars.lua). who, fixed: optional.
function BigWigsMobMarks:BarStarted(module, id, who, fixed)
	local h = candybar.var.handlers[id]
	if not h then return end
	hideSide(h.frame)
	bars[id] = nil
	if type(module) ~= "table" then return end
	if who then fixed = nil else who = not fixed and mobOfText(module, h.text) or nil end
	local subjects = fixed and { { "", 1 } } or subjectsOf(module, h.text, who)
	if not subjects then return end
	bars[id] = { handler = h, module = module, text = h.text, subjects = subjects, who = who, fixed = fixed }
	updateBar(id, bars[id])
	watch()
end

-- the text shown on a bar, changed while it runs (UpdateBar, the health and mana bars)
function BigWigsMobMarks:SetBarText(id, text)
	local bar, h = bars[id], candybar.var.handlers[id]
	if not bar or not h or bar.handler ~= h then return candybar:SetText(id, text) end
	if bar.text ~= text then
		bar.text = text
		if not bar.fixed then
			-- (a text that no longer names the monster: the bar is still about it)
			bar.subjects = subjectsOf(bar.module, text, bar.who) or { { bar.subjects[1][1], 1 } }
		end
	end
	updateBar(id, bar)
end

-- the bar `text` of `module`, if it is up, is about `who`; fixed: the mark to show when there is
-- no `who`
function BigWigsMobMarks:SetBarMob(module, text, who, fixed)
	local id = "BigWigsBar " .. text
	local h = candybar.var.handlers[id]
	if not h then return end
	local bar = bars[id]
	if bar and bar.handler == h then candybar:SetText(id, bar.text) end
	self:BarStarted(module, id, who, fixed)
end

function BigWigsMobMarks:OnEnable()
	self:RegisterEvent("RAID_TARGET_UPDATE", "Refresh")
end
