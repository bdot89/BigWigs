assert(BigWigs, "BigWigs not found!")

--[[
An alert about the player themselves does not look like those about the raid (issue #210): a large
sentence on a dark band in the middle of the screen, a coloured frame around the screen that lights
up slowly twice, a sound of its own.

A module asks for it with self:Ability(key, player):OnYou(...) or :UnderYou(...) (Core.lua, OnYou):
the usual message is then not shown to that player, or comes back if the zone is off. The zone, the
frame and the sounds are each turned on and off on their own.

The frame never flickers: two pulses in 2.4 seconds, and one that runs is never started again.
--]]

local name = "On you"
local L = AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)

L:RegisterTranslations("enUS", function() return {
	["On you"] = true,
	["The alerts about you: a large text, a frame around the screen and a sound of their own."] = true,
	["Large text"] = true,
	["Show the alerts about you in large letters, in the place of the usual message. Off: the usual message comes back."] = true,
	["Frame around the screen"] = true,
	["Light up the edges of the screen, slowly, twice at most. It works without the large text too."] = true,
	["Their own sound"] = true,
	["A sound kept for the alerts about you, in the place of the usual one."] = true,
	["Size"] = true,
	["Size of the large text."] = true,
	["Duration"] = true,
	["Seconds the large text stays."] = true,
	["Show anchor"] = true,
	["Show the anchor, to move the large text."] = true,
	["Test"] = true,
	["Show an example."] = true,
	["Reset position"] = true,
	["Put the large text back in its place."] = true,
	["Close"] = true,
	["Edit"] = true,
	["Plugins -> On you"] = true,
	["You are the bomb!"] = true,
} end)

L:RegisterTranslations("esES", function() return {
	["On you"] = "Sobre ti",
	["The alerts about you: a large text, a frame around the screen and a sound of their own."] = "Las alertas sobre ti: un texto grande, un marco alrededor de la pantalla y un sonido propio.",
	["Large text"] = "Texto grande",
	["Show the alerts about you in large letters, in the place of the usual message. Off: the usual message comes back."] = "Muestra en letras grandes las alertas sobre ti, en lugar del mensaje habitual. Desactivado: vuelve el mensaje habitual.",
	["Frame around the screen"] = "Marco alrededor de la pantalla",
	["Light up the edges of the screen, slowly, twice at most. It works without the large text too."] = "Ilumina los bordes de la pantalla, despacio, dos veces como máximo. También funciona sin el texto grande.",
	["Their own sound"] = "Sonido propio",
	["A sound kept for the alerts about you, in the place of the usual one."] = "Un sonido reservado para las alertas sobre ti, en lugar del habitual.",
	["Size"] = "Tamaño",
	["Size of the large text."] = "Tamaño del texto grande.",
	["Duration"] = "Duración",
	["Seconds the large text stays."] = "Segundos que permanece el texto grande.",
	["Show anchor"] = "Mostrar ancla",
	["Show the anchor, to move the large text."] = "Muestra el ancla para mover el texto grande.",
	["Test"] = "Probar",
	["Show an example."] = "Muestra un ejemplo.",
	["Reset position"] = "Restablecer posición",
	["Put the large text back in its place."] = "Devuelve el texto grande a su sitio.",
	["Close"] = "Cerrar",
	["Edit"] = "Editar",
	["You are the bomb!"] = "¡Eres la bomba!",
} end)

L:RegisterTranslations("deDE", function() return {
	["On you"] = "Auf dir",
	["Large text"] = "Großer Text",
	["Frame around the screen"] = "Rahmen um den Bildschirm",
	["Their own sound"] = "Eigener Ton",
	["Size"] = "Größe",
	["Duration"] = "Dauer",
	["Show anchor"] = "Verankerung anzeigen",
	["Test"] = "Test",
	["Reset position"] = "Position zurücksetzen",
	["Close"] = "Schließen",
	["You are the bomb!"] = "Du bist die Bombe!",
} end)

L:RegisterTranslations("zhCN", function() return {
	["On you"] = "针对你的警报",
	["The alerts about you: a large text, a frame around the screen and a sound of their own."] = "针对你的警报：大号文字、屏幕边框和专用声音。",
	["Large text"] = "大号文字",
	["Show the alerts about you in large letters, in the place of the usual message. Off: the usual message comes back."] = "用大号文字显示针对你的警报，代替普通信息。关闭后恢复普通信息。",
	["Frame around the screen"] = "屏幕边框",
	["Light up the edges of the screen, slowly, twice at most. It works without the large text too."] = "缓慢点亮屏幕边缘，最多两次。关闭大号文字时也有效。",
	["Their own sound"] = "专用声音",
	["A sound kept for the alerts about you, in the place of the usual one."] = "针对你的警报使用专用声音，代替普通声音。",
	["Size"] = "大小",
	["Size of the large text."] = "大号文字的大小。",
	["Duration"] = "持续时间",
	["Seconds the large text stays."] = "大号文字停留的秒数。",
	["Show anchor"] = "显示锚点",
	["Show the anchor, to move the large text."] = "显示锚点以移动大号文字。",
	["Test"] = "测试",
	["Show an example."] = "显示一个示例。",
	["Reset position"] = "重置位置",
	["Put the large text back in its place."] = "将大号文字恢复到默认位置。",
	["Close"] = "关闭",
	["Edit"] = "编辑",
	["Plugins -> On you"] = "插件 -> 针对你的警报",
	["You are the bomb!"] = "你是炸弹！",
} end)

----------------------------------
--      Module Declaration      --
----------------------------------

BigWigsOnYou = BigWigs:NewModule(name)
BigWigsOnYou.revision = 30219
BigWigsOnYou.defaultDB = {
	enable = true,
	flash = true,
	sound = true,
	scale = 1,
	duration = 4.5,
	-- x, y: the middle of the text, from the center of the screen, once it was moved
}
BigWigsOnYou.consoleCmd = "onyou"

local function profile() return BigWigsOnYou.db.profile end
local function toggle(key, title, desc, order)
	return { type = "toggle", name = L[title], desc = L[desc], order = order,
		get = function() return profile()[key] end,
		set = function(v)
			profile()[key] = v
			if not v and key == "enable" then BigWigsOnYou:HideText() end
			if not v and key == "flash" then BigWigsOnYou:HideFlash() end
		end }
end
BigWigsOnYou.consoleOptions = {
	type = "group",
	name = L["On you"],
	desc = L["The alerts about you: a large text, a frame around the screen and a sound of their own."],
	args = {
		enable = toggle("enable", "Large text", "Show the alerts about you in large letters, in the place of the usual message. Off: the usual message comes back.", 1),
		flash = toggle("flash", "Frame around the screen", "Light up the edges of the screen, slowly, twice at most. It works without the large text too.", 2),
		sound = toggle("sound", "Their own sound", "A sound kept for the alerts about you, in the place of the usual one.", 3),
		scale = {
			type = "range", name = L["Size"], desc = L["Size of the large text."], order = 4, min = .5, max = 2, step = .1,
			get = function() return profile().scale end,
			set = function(v)
				profile().scale = v
				BigWigsOnYou:Layout()
			end,
			disabled = function() return not profile().enable end,
		},
		duration = {
			type = "range", name = L["Duration"], desc = L["Seconds the large text stays."], order = 5, min = 2, max = 10, step = .5,
			get = function() return profile().duration end,
			set = function(v) profile().duration = v end,
			disabled = function() return not profile().enable end,
		},
		show = {
			type = "toggle", name = L["Show anchor"], desc = L["Show the anchor, to move the large text."], order = 6,
			get = function() return BigWigsOnYou.anchor and BigWigsOnYou.anchor:IsShown() and true or false end,
			set = function(v) if v then BigWigsOnYou:ShowAnchor() else BigWigsOnYou:HideAnchor() end end,
			disabled = function() return not profile().enable end,
		},
		try = {
			type = "execute", name = L["Test"], desc = L["Show an example."], order = 7,
			func = function() BigWigsOnYou:Try() end,
		},
		reset = {
			type = "execute", name = L["Reset position"], desc = L["Put the large text back in its place."], order = 8,
			func = function() BigWigsOnYou:ResetPosition() end,
		},
	},
}

------------------------------
--      Initialization      --
------------------------------

function BigWigsOnYou:OnEnable()
	self:RegisterEvent("PLAYER_DEAD", "Hide")
	self:RegisterEvent("BigWigs_OnYouText", "ShowText")
	self:RegisterEvent("BigWigs_OnYouOver", "EndText")
	self:RegisterEvent("BigWigs_OnYouFlash", "Flash")
end

function BigWigsOnYou:OnDisable()
	self:Hide()
	self:HideAnchor()
end

function BigWigsOnYou:Hide()
	self:HideText()
	self:HideFlash()
end

-- does the large text take the place of the message? If not, the module shows it as before
function BigWigsOnYou:HasZone()
	return self.db.profile.enable and BigWigs:IsModuleActive(self) and true or false
end
function BigWigsOnYou:HasSound()
	return self.db.profile.sound and BigWigs:IsModuleActive(self) and true or false
end

-- as the messages: the name of a kind ("Urgent") or of a color
local function rgb(color)
	if type(color) == "table" and type(color.r) == "number" and type(color.g) == "number" and type(color.b) == "number" then return color.r, color.g, color.b end
	if type(BigWigsColors) == "table" and type(BigWigsColors.MsgColor) == "function" then color = BigWigsColors:MsgColor(color) end
	local _, r, g, b = AceLibrary("PaintChips-2.0"):GetRGBPercent(color or "white")
	return r or 1, g or 1, b or 1
end

function BigWigsOnYou:Try()
	if self:HasZone() then self:ShowText(L["You are the bomb!"], "Urgent") end
	self:Flash("Urgent")
	if self:HasSound() then self:TriggerEvent("BigWigs_Sound", "OnYou") end
end

------------------------------
--        Large text        --
------------------------------

local ROWS = 3 -- at most this many sentences at once: the last one stays in place, the others go up
local HEIGHT, STEP = 60, 64
-- (the client draws letters 32 pixels high at most, whatever SetFont is given: SetTextHeight enlarges them)
local FONT, DRAWN = 36, 32
local MARGIN = 110 -- of the band, on each side of the sentence
local FADE_IN, FADE_OUT = .15, .6
-- Its place, until it is moved: from here up, just above the usual messages (their first line starts at 45)
-- and under the medallion of a /pull (Plugins/PullMedallion.lua: its lower edge is at 108 at least).
local BOTTOM = 44
-- The box to move it is beside the text (clear of the example): that of the medallion is under it.
local BESIDE, HALF_BOX = 260, 95

local function texture(frame, layer)
	local t = frame:CreateTexture(nil, layer)
	t:SetTexture(1, 1, 1)
	return t
end

-- a strip that fades out at both ends: three textures
local function strip(frame, layer, height, point)
	local s = { texture(frame, layer), texture(frame, layer), texture(frame, layer) }
	for i = 1, 3 do s[i]:SetHeight(height) end
	s[1]:SetPoint(point .. "LEFT", frame, point .. "LEFT", 0, 0)
	s[2]:SetPoint(point .. "LEFT", s[1], point .. "RIGHT", 0, 0)
	s[3]:SetPoint(point .. "LEFT", s[2], point .. "RIGHT", 0, 0)
	return s
end
local function paintStrip(s, width, r, g, b, a)
	for i = 1, 3 do s[i]:SetWidth(i == 2 and width / 2 or width / 4) end
	s[1]:SetGradientAlpha("HORIZONTAL", r, g, b, 0, r, g, b, a)
	s[2]:SetGradientAlpha("HORIZONTAL", r, g, b, a, r, g, b, a)
	s[3]:SetGradientAlpha("HORIZONTAL", r, g, b, a, r, g, b, 0)
end

function BigWigsOnYou:SetupFrames()
	if self.zone then return end
	local zone = CreateFrame("Frame", "BigWigsOnYouFrame", UIParent)
	zone:SetWidth(10)
	zone:SetHeight(HEIGHT)
	zone:SetFrameStrata("HIGH")
	zone:SetFrameLevel(10) -- (over the glow of the medallion)
	zone:SetScript("OnUpdate", function() self:Animate() end)
	zone:Hide()
	self.rows = {}
	for i = 1, ROWS do
		local row = CreateFrame("Frame", nil, zone)
		row:SetHeight(HEIGHT)
		row.band = strip(row, "BACKGROUND", HEIGHT, "TOP")
		row.top = strip(row, "BORDER", 2, "TOP")
		row.bottom = strip(row, "BORDER", 2, "BOTTOM")
		row.text = row:CreateFontString(nil, "OVERLAY")
		row.text:SetFont(GameFontNormal:GetFont(), DRAWN, "OUTLINE")
		row.text:SetPoint("CENTER", row, "CENTER", 0, 0)
		row.text:SetShadowOffset(2, -2)
		row.text:SetShadowColor(0, 0, 0, .8)
		row:Hide()
		self.rows[i] = row
	end
	self.shown = {} -- rows on the screen, the last alert first
	self.zone = zone
	self:Layout()
end

-- the middle of the text, from the center of the screen
function BigWigsOnYou:GetPlace()
	local p = self.db.profile
	return p.x or 0, p.y or BOTTOM + HEIGHT / 2 * p.scale
end

-- place and size
function BigWigsOnYou:Layout()
	if not self.zone then return end
	local scale = self.db.profile.scale
	local x, y = self:GetPlace()
	self.zone:SetScale(scale)
	self.zone:ClearAllPoints()
	self.zone:SetPoint("CENTER", UIParent, "CENTER", x / scale, y / scale)
	if self.anchor then
		-- on its right; on its left where the right would be out of the screen
		self.beside = x + BESIDE + HALF_BOX > UIParent:GetWidth() / 2 and -BESIDE or BESIDE
		self.anchor:ClearAllPoints()
		self.anchor:SetPoint("CENTER", UIParent, "CENTER", x + self.beside, y)
	end
end

function BigWigsOnYou:PlaceRows()
	for i, row in ipairs(self.shown) do
		row:ClearAllPoints()
		row:SetPoint("CENTER", self.zone, "CENTER", 0, (i - 1) * STEP)
	end
end

function BigWigsOnYou:ShowText(text, color)
	self:SetupFrames()
	local row
	for i, r in ipairs(self.shown) do
		if r.said == text then -- again: it only stays longer
			row = table.remove(self.shown, i)
			break
		end
	end
	local now = GetTime()
	if row then
		row.from = now - FADE_IN
	else
		if table.getn(self.shown) == ROWS then row = table.remove(self.shown) end
		for i = 1, ROWS do
			if row then break end
			local free = self.rows[i]
			for _, r in ipairs(self.shown) do if r == free then free = nil break end end
			row = free
		end
		row.from = now
	end
	row.said = text
	row.till = now + self.db.profile.duration
	local r, g, b = rgb(color)
	row.text:SetText(text)
	row.text:SetTextColor(r, g, b)
	-- a sentence wider than the screen is written smaller
	row.text:SetWidth(0)
	row.text:SetTextHeight(FONT)
	local width, room = row.text:GetStringWidth(), UIParent:GetWidth() * .92 / self.db.profile.scale - 40
	if width > room then
		row.text:SetTextHeight(math.max(10, math.floor(FONT * room / width)))
		width = room
	end
	row.text:SetWidth(width + 40) -- (its own width may be a letter short: the end of the sentence would be cut)
	width = math.min(width + 2 * MARGIN, room + 40)
	row:SetWidth(width)
	paintStrip(row.band, width, 0, 0, 0, .75)
	paintStrip(row.top, width, r, g, b, 1)
	paintStrip(row.bottom, width, r, g, b, 1)
	table.insert(self.shown, 1, row)
	self:PlaceRows()
	row:Show()
	self.zone:Show()
	self:Animate()
end

function BigWigsOnYou:Animate()
	local now, i = GetTime(), 1
	while self.shown[i] do
		local row = self.shown[i]
		if now >= row.till then
			row:Hide()
			row.said = nil
			table.remove(self.shown, i)
		else
			local alpha = 1
			if now - row.from < FADE_IN then alpha = math.max(0, (now - row.from) / FADE_IN) end
			if row.till - now < FADE_OUT then alpha = math.min(alpha, (row.till - now) / FADE_OUT) end
			row:SetAlpha(alpha)
			i = i + 1
		end
	end
	if i == 1 then self.zone:Hide() end
end

-- this sentence only (module:RemoveOnYou)
function BigWigsOnYou:EndText(text)
	if not self.zone then return end
	for _, row in ipairs(self.shown) do
		if row.said == text then row.till = math.min(row.till, GetTime() + FADE_OUT / 2) end
	end
end

function BigWigsOnYou:HideText()
	if not self.zone then return end
	for _, row in ipairs(self.rows) do
		row.said = nil
		row:Hide()
	end
	self.shown = {}
	self.zone:Hide()
end

------------------------------
--  Frame around the screen --
------------------------------

local EDGE, DARK, GLOW = 5, 3, 95
-- { seconds, brightness }: two slow pulses, none of them brighter or faster than that
local PULSES = { { 0, 0 }, { .35, 1 }, { 1.2, .12 }, { 1.55, .85 }, { 2.4, 0 } }

function BigWigsOnYou:SetupFlash()
	if self.flash then return end
	local f = CreateFrame("Frame", "BigWigsOnYouFlash", UIParent)
	f:SetAllPoints(UIParent)
	f:SetFrameStrata("HIGH")
	f:EnableMouse(false)
	f:SetScript("OnUpdate", function() self:Pulse() end)
	f:Hide()
	-- from the edge: the color, a dark line (it stands out on a ground of the same color), a glow
	f.edges, f.darks, f.glows = {}, {}, {}
	for i, side in ipairs({ "LEFT", "RIGHT", "TOP", "BOTTOM" }) do
		local flat = i > 2
		local from = 0
		for _, part in ipairs({ { f.edges, EDGE, "ARTWORK" }, { f.darks, DARK, "ARTWORK" }, { f.glows, GLOW, "BACKGROUND" } }) do
			local t, inset = texture(f, part[3]), from
			if flat then
				local y = side == "TOP" and -inset or inset
				t:SetPoint(side .. "LEFT", f, side .. "LEFT", inset, y)
				t:SetPoint(side .. "RIGHT", f, side .. "RIGHT", -inset, y)
				t:SetHeight(part[2])
			else
				local x = side == "LEFT" and inset or -inset
				t:SetPoint("TOP" .. side, f, "TOP" .. side, x, -inset)
				t:SetPoint("BOTTOM" .. side, f, "BOTTOM" .. side, x, inset)
				t:SetWidth(part[2])
			end
			part[1][side] = t
			from = from + part[2]
		end
	end
	self.flash = f
end

function BigWigsOnYou:Flash(color)
	if not self.db.profile.flash or not BigWigs:IsModuleActive(self) then return end
	self:SetupFlash()
	local f = self.flash
	if f:IsShown() then return end -- never faster than its own pulses
	local r, g, b = rgb(color)
	for side, t in pairs(f.edges) do
		t:SetVertexColor(r, g, b, 1)
		f.darks[side]:SetVertexColor(0, 0, 0, .8)
	end
	f.glows.LEFT:SetGradientAlpha("HORIZONTAL", r, g, b, .75, r, g, b, 0)
	f.glows.RIGHT:SetGradientAlpha("HORIZONTAL", r, g, b, 0, r, g, b, .75)
	f.glows.TOP:SetGradientAlpha("VERTICAL", r, g, b, 0, r, g, b, .75)
	f.glows.BOTTOM:SetGradientAlpha("VERTICAL", r, g, b, .75, r, g, b, 0)
	f.from = GetTime()
	f:SetAlpha(0)
	f:Show()
end

function BigWigsOnYou:Pulse()
	local t = GetTime() - self.flash.from
	for i = 2, table.getn(PULSES) do
		local a, b = PULSES[i - 1], PULSES[i]
		if t < b[1] then
			self.flash:SetAlpha(a[2] + (b[2] - a[2]) * (t - a[1]) / (b[1] - a[1]))
			return
		end
	end
	self.flash:Hide()
end

function BigWigsOnYou:HideFlash()
	if self.flash then self.flash:Hide() end
end

------------------------------
--          Anchor          --
------------------------------

function BigWigsOnYou:ShowAnchor()
	if not self.anchor then
		local a = CreateFrame("Frame", "BigWigsOnYouAnchor", UIParent)
		a:SetWidth(190)
		a:SetHeight(70)
		a:SetFrameStrata("DIALOG")
		a:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", tile = true, tileSize = 16,
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16,
			insets = { left = 4, right = 4, top = 4, bottom = 4 },
		})
		a:SetBackdropBorderColor(.5, .5, .5)
		a:SetBackdropColor(0, 0, 0)
		a:EnableMouse(true)
		a:SetMovable(true)
		a:SetClampedToScreen(true)
		a:RegisterForDrag("LeftButton")
		a:SetScript("OnDragStart", function() this:StartMoving() end)
		a:SetScript("OnDragStop", function()
			this:StopMovingOrSizing()
			self:SavePosition()
			if self:HasZone() then self:ShowText(L["You are the bomb!"], "Urgent") end -- where it is now
		end)
		local title = a:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		title:SetPoint("TOP", a, "TOP", 0, -12)
		title:SetText(L["Plugins -> On you"])
		for i, b in ipairs({
			{ L["Test"], function() self:Try() end },
			{ L["Edit"], function() BigWigsOptionsWindow:Open(self.consoleOptions) end },
			{ L["Close"], function() self:HideAnchor() end },
		}) do
			local button = CreateFrame("Button", nil, a, "UIPanelButtonTemplate")
			button:SetWidth(55)
			button:SetHeight(22)
			button:SetPoint("BOTTOMLEFT", a, "BOTTOMLEFT", 10 + (i - 1) * 58, 10)
			button:SetText(b[1])
			button:SetScript("OnClick", b[2])
		end
		self.anchor = a
	end
	self:SetupFrames()
	self:Layout()
	self.anchor:Show()
end

function BigWigsOnYou:HideAnchor()
	if self.anchor then self.anchor:Hide() end
end

function BigWigsOnYou:SavePosition()
	local x, y = self.anchor:GetCenter()
	local cx, cy = UIParent:GetCenter()
	self.db.profile.x, self.db.profile.y = x - cx - self.beside, y - cy
	self:Layout()
end

function BigWigsOnYou:ResetPosition()
	self.db.profile.x, self.db.profile.y = nil, nil
	self:Layout()
end
