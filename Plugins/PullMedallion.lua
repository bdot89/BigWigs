assert(BigWigs, "BigWigs not found!")

--[[

The medallion of the last seconds of a /pull (Plugins/Pulltimer.lua starts and stops it).

A big gold digit in a medallion, in the upper middle of the screen. The gold ring around it
starts dark at each digit and fills clockwise from the top in one second; the next digit comes
when it is full. After the 1, the full ring brings two crossed swords, which fade away.

Only Lua and the textures of the addon, no DLL:
- Textures\PullMedallion: the medallion with its ring dark.
- Textures\PullMedallionRing: the same ring in gold, cut into 60 sectors of 6 degrees (8 x 8 cells
  of 64 px). Each sector is a texture laid where it belongs; they are shown one after the other and
  the newest one fades in, so the filling looks continuous without rotating or clipping anything
  (the 1.12 client can do neither).
- Textures\PullMedallionDigits1: 5 4 3 2, and PullMedallionDigits2: 1, the swords, the glow and the
  whole gold ring (2 x 2 cells of 256 px each; the client without ClassicAPI refuses a file with a
  side above 512 px, and the medallion stays empty). The sectors overlap a little, so that no line shows between them; made transparent
  they would show these overlaps, so the whole ring takes their place while the medallion fades.
- The same four at half their size, Textures\PullMedallion...Small: the client does not smooth a
  picture it makes much smaller, its edges turn to steps. M:UseTextures takes the ones that fit.

Everything is worked out from the time left (GetTime), never from the number of frames: a client
at 5 frames per second shows the same digit and the same ring as one at 100. The frame is hidden
outside of the last seconds, and a hidden frame has no OnUpdate: nothing runs once it is over.

--]]

BigWigsPullMedallion = {}
local M = BigWigsPullMedallion
AceLibrary("AceEvent-2.0"):embed(M)

local PATH = "Interface\\AddOns\\BigWigs\\Textures\\"
local LAST = 5 -- seconds shown
local SEGMENTS = 60
local SMALL_UP_TO = 260 -- pixels on the screen: up to there, the 256 px medallion; the 512 px one above
local SIZE = 240 -- size on screen of the 512 px medallion, at scale 1 (it is 0.5 unless the player changes it)
local PX = SIZE / 512
local CELL = 64 * PX -- a sector of the ring
local DIGIT = 256 * PX
local SWORDS = 300 * PX
local GLOW = 640 * PX -- the glow ring sits on the gold ring
local END_HOLD, END_FADE = 1.1, 0.4 -- the swords stay, then fade
local SHOW_EVENT = "BigWigsPullMedallionShow"

-- top left corner of each sector in the 512 px medallion, clockwise from the top
-- (printed by tools/pull_medallion_textures.py, which draws the textures and cuts the ring)
local RING = {
	235,7, 258,10, 280,14, 302,21, 323,31, 342,42, 361,55, 377,71, 393,87, 406,106,
	417,125, 427,146, 434,168, 438,190, 441,213, 441,235, 438,258, 434,280, 427,302, 417,323,
	406,342, 393,361, 377,377, 361,393, 342,406, 323,417, 302,427, 280,434, 258,438, 235,441,
	213,441, 190,438, 168,434, 146,427, 125,417, 106,406, 87,393, 71,377, 55,361, 42,342,
	31,323, 21,302, 14,280, 10,258, 7,235, 7,213, 10,190, 14,168, 21,146, 31,125,
	42,106, 55,87, 71,71, 87,55, 106,42, 125,31, 146,21, 168,14, 190,10, 213,7,
}

-- cells of PullMedallionDigits1 (0 to 3) and 2 (4 to 7): digits by their value, 0 = the swords
local CELLS = { [5] = 0, [4] = 1, [3] = 2, [2] = 3, [1] = 4, [0] = 5 }
local GLOW_CELL = 6
local FULL_RING_CELL = 7 -- the whole gold ring in one piece, for the fade at the end

local function setCell(texture, index)
	local cell = math.mod(index, 4)
	local col = math.mod(cell, 2)
	local row = (cell - col) / 2
	texture:SetTexture(PATH .. "PullMedallionDigits" .. ((index - cell) / 4 + 1) .. M.suffix)
	texture:SetTexCoord(col / 2, (col + 1) / 2, row / 2, (row + 1) / 2)
end

local function onUpdate()
	M:Update(GetTime())
end

local function db()
	return BigWigsPulltimer and BigWigsPulltimer.db and BigWigsPulltimer.db.profile
end

local function ease(u)
	if u <= 0 then return 0 end
	if u >= 1 then return 1 end
	u = 1 - u
	return 1 - u * u * u
end

-----------------------------------------------------------------------
--      What is on screen at a given time
-----------------------------------------------------------------------

-- The digit (0 = the swords) and how full the ring is (0 to 1) when `remaining` seconds are left;
-- nil when nothing is shown (too early, or over). `since`: seconds since that digit's turn began.
function M:State(remaining)
	if remaining > LAST then
		return nil
	elseif remaining > 0 then
		local digit = math.ceil(remaining)
		if digit > LAST then digit = LAST end
		local since = digit - remaining
		if since < 0 then since = 0 end
		return digit, since, since
	elseif -remaining < END_HOLD + END_FADE then
		return 0, 1, -remaining
	end
	return nil
end

-----------------------------------------------------------------------
--      Frames
-----------------------------------------------------------------------

function M:Create()
	if self.holder then return end

	self:CreateAnchor()

	-- the holder keeps the place and the player's scale; the body is what moves and pulses
	local holder = CreateFrame("Frame", "BigWigsPullMedallionFrame", UIParent)
	holder:Hide()
	holder:SetWidth(SIZE)
	holder:SetHeight(SIZE)
	holder:SetFrameStrata("HIGH")
	holder:EnableMouse(false)
	holder:SetPoint("BOTTOM", self.anchor, "TOP", 0, 0)
	holder:SetScale(self:GetScale())
	self.holder = holder

	local body = CreateFrame("Frame", nil, holder)
	body:SetWidth(SIZE)
	body:SetHeight(SIZE)
	body:EnableMouse(false)
	body:SetPoint("CENTER", holder, "CENTER", 0, 0)
	self.body = body

	local base = body:CreateTexture(nil, "BACKGROUND")
	base:SetAllPoints(body)
	self.base = base

	self.segments = {}
	for i = 1, SEGMENTS do
		local s = body:CreateTexture(nil, "BORDER")
		local col = math.mod(i - 1, 8)
		local row = (i - 1 - col) / 8
		s:SetTexCoord(col / 8, (col + 1) / 8, row / 8, (row + 1) / 8)
		s:SetWidth(CELL)
		s:SetHeight(CELL)
		s:SetPoint("TOPLEFT", body, "TOPLEFT", RING[i * 2 - 1] * PX, -RING[i * 2] * PX)
		s:Hide()
		self.segments[i] = s
	end

	local fullRing = body:CreateTexture(nil, "BORDER")
	fullRing:SetAllPoints(body)
	fullRing:Hide()
	self.fullRing = fullRing

	-- two of them: the digit that leaves fades while the next one comes
	self.digitTextures = {}
	for i = 1, 2 do
		local d = body:CreateTexture(nil, "ARTWORK")
		d:SetPoint("CENTER", body, "CENTER", 0, 0)
		d:Hide()
		self.digitTextures[i] = d
	end

	local glow = body:CreateTexture(nil, "OVERLAY")
	glow:SetBlendMode("ADD")
	glow:SetPoint("CENTER", body, "CENTER", 0, 0)
	glow:SetWidth(GLOW)
	glow:SetHeight(GLOW)
	glow:Hide()
	self.glow = glow

	self.lit, self.shown = 0, 0
	self:UseTextures()
end

-- the medallion's size on the screen, in pixels
function M:GetPixels()
	local _, _, height = string.find(GetCVar("gxResolution") or "", "x(%d+)")
	return SIZE * self:GetScale() * UIParent:GetEffectiveScale() * (tonumber(height) or 768) / 768
end

-- the textures drawn for the size it has now: small ones up to SMALL_UP_TO pixels
function M:UseTextures()
	local small = self:GetPixels() <= SMALL_UP_TO
	if small == self.small then return end
	self.small = small
	-- (nil: the client has not found the file, the large one is used)
	local suffix = small and self.base:SetTexture(PATH .. "PullMedallionSmall") and "Small" or ""
	self.suffix = suffix
	self.base:SetTexture(PATH .. "PullMedallion" .. suffix)
	for i = 1, SEGMENTS do
		self.segments[i]:SetTexture(PATH .. "PullMedallionRing" .. suffix)
	end
	setCell(self.fullRing, FULL_RING_CELL)
	setCell(self.glow, GLOW_CELL)
	-- the digits on screen, else the first ones to come
	setCell(self.digitTextures[1], CELLS[self.digit or LAST])
	setCell(self.digitTextures[2], CELLS[self.leaving or LAST])
end

local function button(parent, text, x, onClick)
	local b = CreateFrame("Button", nil, parent)
	b:SetWidth(40)
	b:SetHeight(25)
	b:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", x, 10)
	b:SetScript("OnClick", onClick)

	local t = b:CreateTexture()
	t:SetWidth(50)
	t:SetHeight(32)
	t:SetPoint("CENTER", b, "CENTER")
	t:SetTexture("Interface\\Buttons\\UI-Panel-Button-Up")
	t:SetTexCoord(0, 0.625, 0, 0.6875)
	b:SetNormalTexture(t)

	t = b:CreateTexture(nil, "BACKGROUND")
	t:SetTexture("Interface\\Buttons\\UI-Panel-Button-Down")
	t:SetTexCoord(0, 0.625, 0, 0.6875)
	t:SetAllPoints(b)
	b:SetPushedTexture(t)

	t = b:CreateTexture()
	t:SetTexture("Interface\\Buttons\\UI-Panel-Button-Highlight")
	t:SetTexCoord(0, 0.625, 0, 0.6875)
	t:SetAllPoints(b)
	t:SetBlendMode("ADD")
	b:SetHighlightTexture(t)

	local label = b:CreateFontString(nil, "OVERLAY")
	label:SetFontObject(GameFontHighlight)
	label:SetText(text)
	label:SetAllPoints(b)
	return b
end

-- The same anchor as the warning sign's: a box to drag, with Test, Edit and Close. The medallion
-- sits on top of it.
function M:CreateAnchor()
	local L = AceLibrary("AceLocale-2.2"):new("BigWigsPulltimer")
	local anchor = CreateFrame("Frame", "BigWigsPullMedallionAnchor", UIParent)
	anchor:Hide()
	anchor:SetWidth(170)
	anchor:SetHeight(75)
	anchor:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", tile = true, tileSize = 16,
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	anchor:SetBackdropBorderColor(.5, .5, .5)
	anchor:SetBackdropColor(0, 0, 0)
	anchor:EnableMouse(true)
	anchor:RegisterForDrag("LeftButton")
	anchor:SetMovable(true)
	if anchor.SetClampedToScreen then anchor:SetClampedToScreen(true) end
	anchor:SetScript("OnDragStart", function() this:StartMoving() end)
	anchor:SetScript("OnDragStop", function()
		this:StopMovingOrSizing()
		M:SavePosition()
	end)
	self.anchor = anchor

	local header = anchor:CreateFontString(nil, "OVERLAY")
	header:SetFont(GameFontNormal:GetFont(), 14)
	header:SetWidth(150)
	header:SetText("Plugins -> " .. L["Pull Timer"])
	header:SetTextColor(1, .8, 0)
	header:SetPoint("TOP", anchor, "TOP", 0, -10)

	button(anchor, L["Test"], 10, function() BigWigsPulltimer:Test() end)
	button(anchor, L["Edit"], 65, function()
		if BigWigsOptionsWindow then BigWigsOptionsWindow:Open(BigWigsPulltimer.consoleOptions) end
	end)
	button(anchor, L["Close"], 120, function() M:HideAnchor() end)

	self:RestorePosition()
end

-----------------------------------------------------------------------
--      Place and scale
-----------------------------------------------------------------------

-- The anchor's top middle, from the middle of the screen, in the units of the interface: the
-- place holds when the resolution or the interface scale changes.
function M:SavePosition()
	local p = db()
	if not p or not self.anchor or not self.anchor:GetLeft() then return end
	local a = self.anchor
	-- (GetCenter and not half of GetWidth: with an interface scale, UIParent's own width is not the screen's)
	local x, y = UIParent:GetCenter()
	p.posx = a:GetLeft() + a:GetWidth() / 2 - x
	p.posy = a:GetTop() - y
	self:RestorePosition() -- dragging left it tied to a corner of the screen
end

function M:RestorePosition()
	local p = db()
	local x, y = p and p.posx, p and p.posy
	if not x or not y then
		x, y = 0, 106 -- just above the large text "on you" (Plugins/OnYou.lua: up to 104)
	end
	self.anchor:ClearAllPoints()
	self.anchor:SetPoint("TOP", UIParent, "CENTER", x, y)
end

function M:ResetPosition()
	local p = db()
	if p then p.posx, p.posy = nil, nil end
	if self.anchor then self:RestorePosition() end
end

function M:GetScale()
	local p = db()
	local s = p and tonumber(p.scale) or BigWigsPulltimer.defaultDB.scale
	if s < 0.3 then s = 0.3 elseif s > 2 then s = 2 end
	return s
end

function M:SetScale(scale)
	local p = db()
	if p then p.scale = scale end
	if self.holder then
		self.holder:SetScale(self:GetScale())
		self:UseTextures()
	end
end

-----------------------------------------------------------------------
--      Drawing
-----------------------------------------------------------------------

-- the ring filled up to `fill` (0 to 1): whole sectors, and the next one as transparent as it is unfinished
function M:DrawRing(fill)
	local n = fill * SEGMENTS
	local full = math.floor(n)
	if full > SEGMENTS then full = SEGMENTS end
	local seg = self.segments
	local last = full < SEGMENTS and full + 1 or SEGMENTS
	for i = last + 1, self.shown do -- a new second: back to dark
		seg[i]:Hide()
	end
	local from = self.lit < full and self.lit + 1 or full + 1
	for i = from, full do
		seg[i]:SetAlpha(1)
		seg[i]:Show()
	end
	if full < SEGMENTS then
		seg[last]:SetAlpha(n - full)
		seg[last]:Show()
	end
	self.lit, self.shown = full, last
end

local function sizeDigit(texture, digit, factor)
	local size = (digit == 0 and SWORDS or DIGIT) * factor
	texture:SetWidth(size)
	texture:SetHeight(size)
end

-- a new digit on screen: the one before it becomes the one that leaves
function M:SetDigit(digit, now)
	local d = self.digitTextures
	d[1], d[2] = d[2], d[1]
	self.leaving = self.digit
	if self.leaving then
		d[2]:SetAlpha(1)
		d[2]:Show()
	else
		d[2]:Hide()
	end
	setCell(d[1], CELLS[digit])
	sizeDigit(d[1], digit, 1)
	d[1]:SetAlpha(1)
	d[1]:Show()
	self.digit, self.digitAt, self.settled = digit, now, nil
end

function M:SetBody(scale, alpha, lift)
	if scale ~= self.bodyScale or lift ~= self.bodyLift then
		self.body:SetScale(scale)
		self.body:SetPoint("CENTER", self.holder, "CENTER", 0, lift / scale)
		self.bodyScale, self.bodyLift = scale, lift
	end
	if alpha ~= self.bodyAlpha then
		self.body:SetAlpha(alpha)
		self.bodyAlpha = alpha
	end
end

-- everything back to rest: nothing lit, no digit
function M:Clear()
	for i = 1, self.shown do self.segments[i]:Hide() end
	self.lit, self.shown = 0, 0
	self.fullRing:Hide()
	self.fading = nil
	for i = 1, 2 do
		self.digitTextures[i]:Hide()
		setCell(self.digitTextures[i], CELLS[LAST]) -- its file stays loaded for the next /pull
	end
	self.glow:Hide()
	self.digit, self.leaving, self.digitAt, self.settled = nil, nil, nil, nil
	self:SetBody(1, 1, 0)
end

-- One frame of the countdown. `now` is GetTime(); the tests give their own.
function M:Update(now)
	if not self.endTime then return end
	local remaining = self.endTime - now
	if remaining > LAST then return end -- (shown early: nothing to draw yet, and not over)
	local digit, fill, since = self:State(remaining)
	if not digit then
		self:Finish()
		return
	end

	if digit ~= self.digit then
		self:SetDigit(digit, now)
	end
	if digit == 0 and since > END_HOLD then
		-- the fade at the end: the ring in one piece (see the top of the file)
		if not self.fading then
			self.fading = true
			for i = 1, self.shown do self.segments[i]:Hide() end
			self.lit, self.shown = 0, 0
			self.fullRing:Show()
		end
	else
		self:DrawRing(fill)
	end

	-- the digit arrives big and settles, the one before it fades; t: since it came on screen
	local t = now - self.digitAt
	local d = self.digitTextures
	if t < 0.2 then
		sizeDigit(d[1], digit, 1.6 - 0.6 * ease(t / 0.16))
		d[1]:SetAlpha(t < 0.08 and t / 0.08 or 1)
		if self.leaving then
			if t < 0.12 then
				d[2]:SetAlpha(1 - t / 0.12)
				sizeDigit(d[2], self.leaving, 1 - 0.2 * t / 0.12)
			else
				d[2]:Hide()
				self.leaving = nil
			end
		end
	elseif not self.settled then
		sizeDigit(d[1], digit, 1)
		d[1]:SetAlpha(1)
		d[2]:Hide()
		self.leaving, self.settled = nil, true
	end

	-- a flash of the ring at each digit, wider for the swords
	local flash = digit == 0 and 0.6 or 0.4
	if t < flash then
		local u = 1 - t / flash
		local size = GLOW * (digit == 0 and 1 + 0.25 * t / flash or 1)
		self.glow:SetAlpha((digit == 0 and 1 or 0.85) * u * math.sqrt(u))
		self.glow:SetWidth(size)
		self.glow:SetHeight(size)
		self.glow:Show()
	else
		self.glow:Hide()
	end

	-- the medallion drops into place when it appears, pulses a little at each digit, fades at the end
	local age = now - self.appearAt
	local scale, alpha, lift = 1, 1, 0
	if age < 0.2 then
		local e = ease(age / 0.2)
		scale = 1.25 - 0.25 * e
		lift = 30 * (1 - e)
		alpha = age < 0.15 and age / 0.15 or 1
	elseif t < 0.15 then
		scale = 1 + (digit == 0 and 0.1 or 0.05) * (1 - ease(t / 0.15))
	end
	if digit == 0 and since > END_HOLD then
		alpha = 1 - (since - END_HOLD) / END_FADE
		if alpha < 0 then alpha = 0 end
	end
	self:SetBody(scale, alpha, lift)
end

-----------------------------------------------------------------------
--      Start and stop
-----------------------------------------------------------------------

-- The last seconds of a countdown that ends in `duration` seconds. Nothing is shown, and nothing
-- runs, before the last five.
function M:Start(duration)
	self:Stop()
	duration = tonumber(duration)
	if not duration or duration <= 0 then return end
	self.endTime = GetTime() + duration
	if duration > LAST then
		self:ScheduleEvent(SHOW_EVENT, self.Appear, duration - LAST, self)
	else
		self:Appear()
	end
end

function M:Appear()
	if not self.endTime then return end
	self:Create()
	self:Clear()
	self:UseTextures() -- (the interface scale may have changed)
	local now = GetTime()
	self.appearAt = now
	self.running = true
	-- the OnUpdate is there only while it counts: the still medallion of the anchor costs nothing
	self.holder:SetScript("OnUpdate", onUpdate)
	self.holder:Show()
	self:Update(now)
end

-- the countdown is over: hidden, or back to the still picture while the anchor is shown
function M:Finish()
	self.endTime, self.running = nil, nil
	if not self.holder then return end
	self.holder:SetScript("OnUpdate", nil)
	self:Clear()
	if self.anchor:IsShown() then
		self:Preview()
	else
		self.holder:Hide()
	end
end

-- cancelled, started again, plugin off
function M:Stop()
	if self:IsEventScheduled(SHOW_EVENT) then
		self:CancelScheduledEvent(SHOW_EVENT)
	end
	if self.endTime then
		self:Finish()
	end
end

function M:IsRunning()
	return self.endTime and true or false
end

-- a still medallion, to see where it is and how big, while the anchor is shown
function M:Preview()
	self:Create()
	self:Clear()
	local d = self.digitTextures[1]
	setCell(d, CELLS[LAST])
	sizeDigit(d, LAST, 1)
	d:SetAlpha(1)
	d:Show()
	self:DrawRing(0.4)
	self.holder:Show()
end

function M:ShowAnchor()
	self:Create()
	self.anchor:Show()
	if not self.endTime then self:Preview() end
end

function M:HideAnchor()
	if not self.anchor then return end
	self.anchor:Hide()
	if not self.running then
		self:Clear()
		self.holder:Hide()
	end
end

function M:IsAnchorShown()
	return self.anchor and self.anchor:IsShown() and true or false
end
