-- From the addon folder: wowtest . tools/tests/test_pull_medallion.lua
-- The medallion of the last 5 seconds of a /pull (Plugins/PullMedallion.lua, Plugins/Pulltimer.lua), 2.0.82.

local you = UnitName("player")
local rank = { [you] = 2, Assist = 1 }
local order = { you, "Assist" }
GetNumRaidMembers = function() return 2 end
GetRaidRosterInfo = function(i) local n = order[i] if n then return n, rank[n], 1, 60, "Warrior", "WARRIOR", "", 1 end end
IsRaidLeader = function() return rank[you] == 2 and 1 or nil end
IsRaidOfficer = function() return rank[you] == 1 and 1 or nil end

local sent, shown, sounds, mouse = {}, {}, {}, {}
SendAddonMessage = function(prefix, msg) if string.find(msg, "Pulltimer") then table.insert(sent, msg) end end
-- which frames take the mouse, and their scale: the mock does not keep them
local realCreateFrame = CreateFrame
CreateFrame = function(kind, name, parent, template)
	local f = realCreateFrame(kind, name, parent, template)
	local enable = f.EnableMouse
	local scale = 1
	f.SetScale = function(_, v) scale = v end
	f.GetScale = function() return scale end
	f.EnableMouse = function(self, v) mouse[self] = v and true or false return enable(self, v) end
	return f
end

wow.advance(12)
BigWigs:ToggleActive(true)
wow.advance(3)

local P, M = BigWigsPulltimer, BigWigsPullMedallion
local L = AceLibrary("AceLocale-2.2"):new("BigWigsPulltimer")
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Message", function(text) table.insert(shown, text) end)
watcher:RegisterEvent("BigWigs_Sound", function(sound) table.insert(sounds, { sound, GetTime() }) end)

local updates = 0
local realUpdate = M.Update
M.Update = function(self, now) updates = updates + 1 return realUpdate(self, now) end

local function reset()
	P.db.profile.enable, P.db.profile.bignumbers = true, true
	P:BigWigs_StopPulltimer()
	M:HideAnchor()
	wow.advance(3)
	sent, shown, sounds = {}, {}, {}
end
local function receive(msg, from) wow.fire("CHAT_MSG_ADDON", "BigWigs", msg, "RAID", from) end
local function visible() return BigWigsPullMedallionFrame and BigWigsPullMedallionFrame:IsVisible() and true or false end
local function lit() -- sectors of the ring shown, and the last one's alpha
	local n, alpha = 0, nil
	for i = 1, 60 do
		if M.segments[i]:IsShown() then n = n + 1 alpha = M.segments[i]:GetAlpha() end
	end
	return n, alpha
end
local function amount() -- how many sectors' worth of gold: the whole ones and the share of the newest
	local n, alpha = lit()
	return n == 0 and 0 or n - 1 + alpha
end
local function said(text)
	for _, m in ipairs(shown) do if string.find(m, text, 1, true) then return true end end
	return false
end
local function heard(sound)
	for _, s in ipairs(sounds) do if s[1] == sound then return s[2] end end
end
local function bar()
	local registered, total, elapsed, running = P:BarStatus(L["Pull"])
	return registered and running and total - elapsed or nil
end
local function near(a, b, tolerance) return a and math.abs(a - b) <= (tolerance or 0.11) end

wow.test("what is shown when: the digit and the ring from the time left only", function()
	wow.eq(M:State(5.01), nil, "too early")
	local digit, fill = M:State(5)
	wow.eq(digit, 5) wow.eq(fill, 0)
	digit, fill = M:State(4.25)
	wow.eq(digit, 5) wow.ok(near(fill, 0.75, 0.001))
	digit, fill = M:State(4)
	wow.eq(digit, 4) wow.eq(fill, 0)
	digit, fill = M:State(0.001)
	wow.eq(digit, 1) wow.ok(fill > 0.99)
	digit, fill = M:State(0)
	wow.eq(digit, 0, "the swords") wow.eq(fill, 1, "on a full ring")
	wow.eq((M:State(-1.4)), 0, "they stay and fade")
	wow.eq(M:State(-1.6), nil, "over")
end)

wow.test("/pull 7: a bar first, then 5 4 3 2 1 in the medallion and the swords, in place of the messages", function()
	reset()
	wow.slash("/pull 7")
	wow.eq(table.getn(sent), 1, "sent once")
	wow.ok(string.find(sent[1], "PulltimerSync 7", 1, true), sent[1])
	wow.ok(near(bar(), 7), "the bar")
	wow.ok(said("Pull in 7 sec. (Sent by " .. you .. ")"), "the message of the start")
	wow.advance(1.8)
	wow.ok(not visible(), "nothing before the last 5 seconds")
	wow.ok(M:IsRunning())
	local start = GetTime() - 1.8
	for digit = 5, 1, -1 do
		wow.advance(0.5) -- about 0.3 s into the digit's second
		wow.ok(visible(), "shown at " .. digit)
		wow.eq(M.digit, digit)
		local n = lit()
		wow.ok(n >= 12 and n <= 26, digit .. ": the ring about a third full, " .. n)
		wow.advance(0.5)
		n = lit()
		wow.ok(n >= 42 and n <= 56, digit .. ": the ring about four fifths full, " .. n)
		wow.ok(M.digitTextures[1]:IsShown() and M.digitTextures[1]:GetAlpha() == 1, "the digit is readable while the ring fills")
	end
	wow.advance(0.5)
	wow.eq(M.digit, 0, "the swords")
	wow.eq(lit(), 60, "on a full ring")
	wow.ok(visible() and not M.fullRing:IsShown())
	wow.advance(0.9)
	wow.ok(visible() and M.fullRing:IsShown() and lit() == 0, "it fades with the ring in one piece: no line between the sectors")
	wow.ok(M.body:GetAlpha() < 1 and M.body:GetAlpha() > 0, "fading")
	wow.advance(0.6)
	wow.ok(not visible(), "gone")
	wow.ok(not M.fullRing:IsShown() and M.body:GetAlpha() == 1, "and ready for the next one")
	wow.ok(not M:IsRunning())
	wow.ok(said(L["pull0_message"]), "Pull! is still said")
	for i = 1, 5 do wow.ok(not said(L["pull" .. i .. "_message"]), "no 'Pull in " .. i .. "'") end
	-- the voice, on the digits (7 s is over 5.2: all five)
	for i, sound in ipairs({ "One", "Two", "Three", "Four", "Five" }) do
		wow.ok(near(heard(sound), start + 7 - i), sound .. " at " .. tostring(heard(sound) and heard(sound) - start))
	end
	wow.eq(bar(), nil, "bar over")
end)

wow.test("nothing runs before the last 5 seconds of a long countdown, nor once it is over", function()
	reset()
	updates = 0
	receive("PulltimerSync 60", "Assist")
	wow.advance(54)
	wow.eq(updates, 0, "no frame work for 54 s")
	wow.ok(not visible())
	wow.advance(1.5)
	wow.ok(visible(), "then it comes")
	wow.eq(M.digit, 5)
	wow.advance(6.5)
	wow.ok(not visible())
	local before = updates
	wow.advance(20)
	wow.eq(updates, before, "nothing after the end")
	wow.ok(not M:IsEventScheduled("BigWigsPullMedallionShow"))
end)

wow.test("shorter than 5 seconds: it starts at the right digit", function()
	reset()
	receive("PulltimerSync 3", "Assist")
	wow.advance(0.1)
	wow.ok(visible(), "at once")
	wow.eq(M.digit, 3)
	wow.advance(3.5)
	wow.eq(M.digit, 0)
	reset()
	receive("PulltimerSync 1", "Assist")
	wow.advance(0.1)
	wow.eq(M.digit, 1)
	wow.ok(not heard("Two") and not heard("Five"))
	wow.advance(3)
	wow.ok(not visible())
end)

wow.test("received late: the digit and the ring of the time really left", function()
	reset()
	receive("PulltimerBroadcastSync 2.4", "Assist") -- what a leader answers to a player who just logged in
	wow.advance(0.1)
	wow.eq(M.digit, 3)
	local n = lit()
	wow.ok(n >= 40 and n <= 44, "the ring is already 0.7 full: " .. n)
	wow.advance(0.4)
	wow.eq(M.digit, 2)
	wow.ok(lit() <= 8, "and starts again dark at 2")
	-- a second answer changes nothing
	receive("PulltimerBroadcastSync 9", "Assist")
	wow.advance(0.1)
	wow.eq(M.digit, 2)
end)

wow.test("cancelled: it goes at once, no voice after", function()
	reset()
	wow.slash("/pull 7")
	wow.advance(3.5)
	wow.eq(M.digit, 4)
	sounds, shown = {}, {}
	wow.slash("/pull 0")
	wow.advance(0.1)
	wow.ok(not visible(), "hidden")
	wow.ok(not M:IsRunning())
	wow.ok(said("Pull aborted"))
	wow.advance(6)
	wow.eq(table.getn(sounds), 0, "no voice")
	wow.ok(not said(L["pull0_message"]))
	wow.ok(not visible())
	-- cancelled before the last 5 seconds: it never comes
	reset()
	receive("PulltimerSync 20", "Assist")
	wow.advance(5)
	receive("PulltimerStopSync", "Assist")
	wow.advance(20)
	wow.ok(not visible() and not M:IsRunning())
	wow.ok(not M:IsEventScheduled("BigWigsPullMedallionShow"))
end)

wow.test("started again while it counts: the new time only", function()
	reset()
	receive("PulltimerSync 7", "Assist")
	wow.advance(4.5)
	wow.eq(M.digit, 3)
	receive("PulltimerSync 10", "Assist")
	wow.advance(0.2)
	wow.ok(not visible(), "the first one is gone")
	wow.eq(lit(), 0)
	wow.advance(4.5)
	wow.ok(not visible(), "nothing where the first one ended")
	wow.advance(0.8)
	wow.ok(visible())
	wow.eq(M.digit, 5)
	wow.advance(1)
	wow.eq(M.digit, 4)
	-- a shorter one over it
	receive("PulltimerSync 2", "Assist")
	wow.advance(0.1)
	wow.eq(M.digit, 2)
	wow.ok(lit() <= 8)
	wow.advance(4)
	wow.ok(not visible())
end)

wow.test("the option off: the messages 'Pull in 5' to 'Pull in 1' as before, no medallion", function()
	reset()
	local option = P.consoleOptions.args.bignumbers
	option.set(false)
	wow.ok(not option.get())
	receive("PulltimerSync 7", "Assist")
	for i = 1, 90 do
		wow.advance(0.1)
		wow.ok(not visible(), "never shown")
	end
	for i = 1, 5 do wow.ok(said(L["pull" .. i .. "_message"]), "'Pull in " .. i .. "'") end
	wow.ok(said(L["pull0_message"]))
	wow.ok(heard("Five") and heard("One"), "the voice too")
	-- turned off while it counts
	reset()
	receive("PulltimerSync 4", "Assist")
	wow.advance(1)
	wow.ok(visible())
	option.set(false)
	wow.ok(not visible())
	option.set(true)
end)

wow.test("plugin off: nothing; turned off while it counts: gone", function()
	reset()
	P.consoleOptions.args.enable.set(false)
	receive("PulltimerSync 3", "Assist")
	wow.advance(1)
	wow.ok(not visible() and not M:IsRunning())
	P.consoleOptions.args.enable.set(true)
	wow.advance(3)
	receive("PulltimerSync 4", "Assist")
	wow.advance(1)
	wow.ok(visible())
	P.consoleOptions.args.enable.set(false)
	wow.ok(not visible(), "gone with the bar")
	wow.eq(bar(), nil)
	P.consoleOptions.args.enable.set(true)
	-- the module disabled by the core
	wow.advance(3)
	receive("PulltimerSync 4", "Assist")
	wow.advance(1)
	wow.ok(visible())
	P:OnDisable()
	wow.ok(not visible())
end)

wow.test("few frames per second: the same digit and the same ring as a fast client", function()
	reset()
	M:Start(5)
	local t0 = GetTime()
	-- one frame every 0.7 s, then every 2 s: each frame draws what the clock says
	for _, at in ipairs({ 0.7, 1.4, 2.1, 2.8, 4.8, 4.95 }) do
		M:Update(t0 + at)
		local digit, fill = M:State(5 - at)
		wow.eq(M.digit, digit, "digit at " .. at)
		local n = lit()
		wow.ok(near(amount(), fill * 60, 0.001), "the ring at " .. at .. ": " .. amount())
		for i = n + 1, 60 do wow.ok(not M.segments[i]:IsShown(), "nothing lit ahead") end
		for i = 1, n - 1 do wow.eq(M.segments[i]:GetAlpha(), 1, "full behind") end
	end
	-- a frame that skips two digits, then one after the end
	M:Start(5)
	t0 = GetTime()
	M:Update(t0 + 0.5)
	wow.eq(M.digit, 5)
	M:Update(t0 + 3.1)
	wow.eq(M.digit, 2)
	wow.ok(near(amount(), 6, 0.001))
	M:Update(t0 + 5.3)
	wow.eq(M.digit, 0)
	wow.eq((lit()), 60)
	M:Update(t0 + 9)
	wow.ok(not visible() and not M:IsRunning(), "a frame long after the end closes it")
	-- the same with the game's clock, 4 frames per second
	M:Start(5)
	for i = 1, 20 do
		wow.update(0.25)
		local digit = M:State(5 - i * 0.25)
		wow.eq(M.digit, digit, "at " .. i * 0.25)
	end
end)

wow.test("it never takes the mouse, the anchor does", function()
	reset()
	wow.eq(mouse[BigWigsPullMedallionFrame], false, "the medallion lets the clicks through")
	wow.eq(mouse[M.body], false)
	wow.eq(mouse[BigWigsPullMedallionAnchor], true, "the anchor is dragged")
	wow.eq(BigWigsPullMedallionFrame:GetFrameStrata(), "HIGH")
end)

wow.test("anchor: shown with a still medallion, moved, scaled, reset", function()
	reset()
	local args = P.consoleOptions.args
	wow.ok(not args.anchor.get())
	updates = 0
	args.anchor.set(true)
	wow.ok(args.anchor.get() and BigWigsPullMedallionAnchor:IsShown(), "anchor shown")
	wow.ok(visible(), "with the medallion on it")
	wow.ok(near(amount(), 24, 0.001), "a still ring")
	wow.ok(M.digitTextures[1]:IsShown())
	wow.advance(5)
	wow.ok(visible(), "it stays")
	wow.ok(not M:IsRunning())
	wow.eq(updates, 0, "and costs nothing: no OnUpdate for a still picture")
	-- the default place: above the middle of the screen
	local point, relativeTo, relativePoint, x, y = BigWigsPullMedallionAnchor:GetPoint()
	wow.eq(point, "TOP") wow.eq(relativeTo, UIParent) wow.eq(relativePoint, "CENTER") wow.eq(x, 0) wow.ok(y > 50)
	-- dragged: kept from the middle of the screen, in interface units
	local a = BigWigsPullMedallionAnchor
	-- (the screen's middle is UIParent:GetCenter(), 512 x 384 here; its GetWidth can be something else)
	UIParent:SetWidth(900) UIParent:SetHeight(700)
	a.GetLeft = function() return 600 end
	a.GetTop = function() return 700 end
	wow.script(a, "OnDragStop")
	wow.eq(P.db.profile.posx, 600 + 85 - 512)
	wow.eq(P.db.profile.posy, 700 - 384)
	point, relativeTo, relativePoint, x, y = a:GetPoint()
	wow.eq(x, 173) wow.eq(y, 316)
	a.GetLeft, a.GetTop = nil, nil
	-- scale
	wow.eq(args.scale.get(), 0.5, "half of the size it had in 2.0.82")
	wow.eq(BigWigsPullMedallionFrame:GetWidth() * BigWigsPullMedallionFrame:GetScale(), 120, "on the screen")
	args.scale.set(1.5)
	wow.eq(args.scale.get(), 1.5)
	P.db.profile.scale = 9
	wow.eq(M:GetScale(), 2, "kept within bounds")
	-- a countdown while the anchor is shown, then the still medallion again
	receive("PulltimerSync 2", "Assist")
	wow.advance(0.5)
	wow.eq(M.digit, 2)
	wow.advance(3.5)
	wow.ok(visible() and not M:IsRunning(), "back to the still one")
	wow.ok(near(amount(), 24, 0.001))
	-- reset
	args.reset.func()
	wow.eq(P.db.profile.posx, nil)
	wow.eq(args.scale.get(), 0.5)
	point, relativeTo, relativePoint, x = a:GetPoint()
	wow.eq(x, 0)
	args.anchor.set(false)
	wow.ok(not visible() and not a:IsShown(), "hidden with its anchor")
end)

wow.test("'Move displays' of the options window: the medallion's anchor with the others", function()
	reset()
	local W = BigWigsOptionsWindow
	W:Open()
	W:MoveDisplays()
	wow.ok(BigWigsPullMedallionAnchor:IsShown() and visible(), "shown with the bars' and the messages' anchors")
	P.db.profile.posx, P.db.profile.posy = 50, 60
	M:RestorePosition()
	local reset_all
	for _, child in ipairs({ BigWigsOptionsMoveFrame:GetChildren() }) do
		if child:GetScript("OnClick") then reset_all = child end -- "Reset all" is made after "Done"
	end
	wow.script(reset_all, "OnClick")
	wow.eq(P.db.profile.posx, nil, "'Reset all' puts it back too")
	W:StopMoving()
	wow.ok(not BigWigsPullMedallionAnchor:IsShown() and not visible(), "hidden with them")
	-- not shown when the big numbers are off
	P.db.profile.bignumbers = false
	W:MoveDisplays()
	wow.ok(not BigWigsPullMedallionAnchor:IsShown())
	W:StopMoving()
	W.frame:Hide()
end)

wow.test("Test: the whole countdown on this screen, nothing sent", function()
	reset()
	P.consoleOptions.args.test.func()
	wow.eq(table.getn(sent), 0, "nothing sent")
	wow.ok(near(bar(), 6), "the bar")
	wow.advance(1.5)
	wow.ok(visible())
	wow.eq(M.digit, 5)
	-- a player who logs in asks for the running countdown: a test is not one
	receive("PulltimerReqSync", "Assist")
	wow.advance(1)
	wow.eq(table.getn(sent), 0, "a test is not handed to a newcomer")
	wow.advance(6)
	wow.ok(not visible())
	wow.ok(heard("Five") and heard("One"), "with the voice")
	-- the anchor's Test button does the same, with the still medallion on screen while the
	-- countdown waits for its last 5 seconds (seen in game: the still medallion ended it)
	reset()
	M:ShowAnchor()
	local test
	for _, child in ipairs({ BigWigsPullMedallionAnchor:GetChildren() }) do
		if not test and child:GetScript("OnClick") then test = child end -- Test is the first of the three
	end
	wow.script(test, "OnClick")
	wow.advance(0.5)
	wow.ok(M:IsRunning(), "still waiting")
	wow.ok(near(bar(), 5.5), "the bar")
	wow.ok(near(amount(), 24, 0.001), "the still medallion meanwhile")
	wow.advance(1)
	wow.eq(M.digit, 5)
	wow.advance(4)
	wow.eq(M.digit, 1)
	wow.advance(3)
	wow.ok(visible() and not M:IsRunning() and near(amount(), 24, 0.001), "and the still one again")
	reset()
end)

wow.test("the sectors: 60 of them, each in its cell and at its place around the ring", function()
	wow.eq(table.getn(M.segments), 60)
	local seen = {}
	for i = 1, 60 do
		local s = M.segments[i]
		local left, right, top, bottom = s:GetTexCoord()
		wow.ok(near(right - left, 1 / 8, 0.0001) and near(bottom - top, 1 / 8, 0.0001), "one cell of 8 x 8")
		local key = left .. ":" .. top
		wow.ok(not seen[key], "a cell each")
		seen[key] = true
		-- its middle is on the ring: 217 px from the centre of the 512 px medallion, at its angle
		local _, _, _, x, y = s:GetPoint()
		local px = 240 / 512
		local cx, cy = x / px + 32 - 256, -y / px + 32 - 256
		local angle = math.rad((i - 0.5) * 6)
		wow.ok(near(cx, 217 * math.sin(angle), 1.5) and near(cy, -217 * math.cos(angle), 1.5), "sector " .. i)
	end
end)

wow.test("the textures: the small ones for a small medallion, the large ones above, or if they are missing", function()
	reset()
	local cvar, missing = GetCVar, false
	GetCVar = function(name) if name == "gxResolution" then return "1920x1080" end return cvar(name) end
	local pictures = { M.base, M.segments[1], M.segments[60], M.fullRing, M.glow, M.digitTextures[1], M.digitTextures[2] }
	local used = {}
	for i, t in ipairs(pictures) do
		local i, set = i, t.SetTexture
		t.SetTexture = function(self, path)
			set(self, path)
			if missing and string.find(path, "Small") then used[i] = nil return nil end
			used[i] = path
			return 1
		end
	end
	local function all(small)
		for i = 1, table.getn(pictures) do
			wow.ok(used[i] and (string.find(used[i], "Small$") and true or false) == small, i .. ": " .. tostring(used[i]))
		end
	end
	local function start() M:Start(5) M:Stop() end
	M.small = nil
	start()
	all(true)
	-- the size of 2.0.82: 320 pixels on that screen
	M:SetScale(1)
	all(false)
	M:SetScale(0.5)
	all(true)
	local left, right = M.glow:GetTexCoord()
	wow.ok(near(left, 0, 0.001) and near(right, 0.5, 0.001), "still its cell")
	missing, M.small = true, nil
	start()
	all(false)
	M.small, GetCVar = nil, cvar
	for _, t in ipairs(pictures) do t.SetTexture = nil end
	M:ResetPosition()
end)

wow.test("each digit, the swords, the glow and the whole ring: their file and their cell, small and large", function()
	reset()
	local cvar = GetCVar
	GetCVar = function(name) if name == "gxResolution" then return "1920x1080" end return cvar(name) end
	local set = M.base.SetTexture
	M.base.SetTexture = function(self, path) set(self, path) return 1 end -- (the mock's gives nothing)
	M.small = nil
	local function check(texture, file, col, row, what)
		local path = texture:GetTexture()
		wow.eq(path, "Interface\\AddOns\\BigWigs\\Textures\\" .. file, what)
		local f = wow.io.open("Textures/" .. file .. ".tga", "rb")
		wow.ok(f, file .. ".tga is there")
		if f then f:close() end
		local left, right, top, bottom = texture:GetTexCoord()
		wow.ok(near(left, col / 2, 0.001) and near(right, (col + 1) / 2, 0.001)
			and near(top, row / 2, 0.001) and near(bottom, (row + 1) / 2, 0.001), what .. ": its cell")
	end
	for scale, suffix in pairs({ [0.5] = "Small", [1] = "" }) do
		M:SetScale(scale)
		local one, two = "PullMedallionDigits1" .. suffix, "PullMedallionDigits2" .. suffix
		local cells = { [5] = { one, 0, 0 }, [4] = { one, 1, 0 }, [3] = { one, 0, 1 }, [2] = { one, 1, 1 },
			[1] = { two, 0, 0 }, [0] = { two, 1, 0 } }
		M:Start(5)
		wow.advance(0.05) -- just after each change of digit
		check(M.glow, two, 0, 1, "the glow")
		check(M.fullRing, two, 1, 1, "the whole ring")
		local seen = 0
		for digit = 5, 0, -1 do
			wow.eq(M.digit, digit)
			local c = cells[digit]
			check(M.digitTextures[1], c[1], c[2], c[3], "digit " .. digit)
			if M.leaving then
				c = cells[digit + 1]
				check(M.digitTextures[2], c[1], c[2], c[3], "the one that leaves " .. digit)
				seen = seen + 1
			end
			if digit == 1 then
				-- the size changes while it counts: the same digit in the other files
				M:SetScale(1.5 - scale)
				check(M.digitTextures[1], "PullMedallionDigits2" .. (suffix == "" and "Small" or ""), 0, 0, "resized")
				M:SetScale(scale)
			end
			wow.advance(1)
		end
		wow.ok(seen >= 1, "a digit that leaves was seen")
		M:Stop()
		check(M.digitTextures[1], one, 0, 0, "ready for the next one")
	end
	M.base.SetTexture, M.small, GetCVar = nil, nil, cvar
	M:ResetPosition()
	P.consoleOptions.args.reset.func()
end)

wow.test("a size chosen in 2.0.82 stays, 1 can be chosen again", function()
	local range = P.consoleOptions.args.scale
	P.db.profile.scale = 0.7
	wow.eq(M:GetScale(), 0.7)
	range.set(1)
	wow.eq(M:GetScale(), 1)
	wow.eq(BigWigsPullMedallionFrame:GetWidth() * BigWigsPullMedallionFrame:GetScale(), 240, "as big as before")
	wow.ok(range.min <= 0.5 and range.max == 2)
	-- never set, as for all those who had the first default: AceDB saves no value like the default
	P.db.profile.scale = nil
	wow.eq(M:GetScale(), 0.5)
	P.consoleOptions.args.reset.func()
end)

wow.done()
