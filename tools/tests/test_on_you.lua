-- From the addon folder: wowtest . Raids/MC Raids/BWL Raids/Naxxramas Raids/Onyxia Raids/KarazhanUpper tools/tests/test_on_you.lua
-- The alerts about the player themselves (issue #210, Plugins/OnYou.lua): on me, on someone else, each
-- part turned off, the raid warnings, the frame that never flickers.

local you = UnitName("player")
wow.advance(20)
BigWigs:ToggleActive(true)
local BB = AceLibrary("Babble-Boss-2.2")

local log = {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Message", function(t, color, _, sound, others) table.insert(log, (others and "others " or "message ") .. t .. (others and "" or " " .. tostring(sound))) end)
watcher:RegisterEvent("BigWigs_Sound", function(sound) table.insert(log, "sound " .. tostring(sound)) end)
watcher:RegisterEvent("BigWigs_ShowWarningSign", function(_, _, _, t) table.insert(log, "sign " .. tostring(t)) end)
local function said()
	local s = table.concat(log, "; ")
	log = {}
	return s
end
local P = BigWigsOnYou
local function large() -- the sentences in large letters, the last one first
	local t = {}
	for _, row in ipairs(P.shown or {}) do if row:IsShown() then table.insert(t, row.text:GetText()) end end
	return table.concat(t, "; ")
end
local function boss(name)
	local m = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
	BigWigs:EnableModule(m:ToString())
	m.db.profile.abilitySettings = nil
	m:CancelAllScheduledEvents()
	P:Hide()
	local p = P.db.profile
	p.enable, p.flash, p.sound = true, true, true
	wow.advance(5)
	log = {}
	return m
end
local MINE, NAMED = "You are the bomb - RUN AWAY!", you .. " is the Bomb!"

wow.test("on me: large text, frame, its own sound, and not the usual message", function()
	local m = boss("Baron Geddon")
	m:Bomb(you)
	wow.eq(said(), "others " .. NAMED .. "; sound OnYou; sign nil; sound RunAway")
	wow.eq(large(), MINE)
	wow.ok(P.flash and P.flash:IsShown(), "frame")
	wow.advance(6)
	wow.eq(large(), "", "gone")
	wow.ok(not P.flash:IsShown() and not P.zone:IsShown(), "all of it")
end)

wow.test("on someone else: the usual message and nothing more", function()
	local m = boss("Baron Geddon")
	m:Bomb("Someone")
	wow.eq(said(), "message Someone is the Bomb! nil")
	wow.eq(large(), "")
	wow.ok(not P.flash:IsShown(), "no frame")
end)

wow.test("the large text off: the usual message is back, the frame and the sound stay", function()
	local m = boss("Baron Geddon")
	P.consoleOptions.args.enable.set(false)
	m:Bomb(you)
	wow.eq(said(), "message " .. NAMED .. " OnYou; sign nil; sound RunAway")
	wow.eq(large(), "")
	wow.ok(P.flash:IsShown(), "frame")
	boss("Baron Geddon")
	P.db.profile.enable, P.db.profile.flash, P.db.profile.sound = false, false, false
	m:Bomb(you)
	wow.eq(said(), "message " .. NAMED .. " nil; sign nil; sound RunAway", "all off: as before")
	wow.ok(not P.flash:IsShown(), "no frame")
end)

wow.test("the frame off, the sound off: each alone", function()
	local m = boss("Baron Geddon")
	P.consoleOptions.args.flash.set(false)
	m:Bomb(you)
	wow.eq(large(), MINE)
	wow.ok(not P.flash:IsShown(), "no frame")
	boss("Baron Geddon")
	P.db.profile.sound = false
	m:Bomb(you)
	wow.ok(string.find(said(), "sound nil", 1, true), "the usual sound")
end)

wow.test("the plugin turned off: the usual message", function()
	local m = boss("Baron Geddon")
	BigWigs:ToggleModuleActive(P, false)
	m:Bomb(you)
	wow.eq(said(), "message " .. NAMED .. " nil; sign nil; sound RunAway")
	BigWigs:ToggleModuleActive(P, true)
end)

wow.test("the settings of the ability: message off, sound chosen or off, color, only on me", function()
	local m = boss("Baron Geddon")
	local function set(field, value) BigWigs:SetAbilitySetting(m, "bomb", field, value) end
	set("message", false)
	m:Bomb(you)
	wow.eq(large(), "")
	wow.ok(not P.flash:IsShown() and not string.find(said(), "message", 1, true), "no text at all")
	set("message", true)
	set("sound", "Alarm")
	wow.advance(1)
	m:Bomb(you)
	wow.eq(said(), "others " .. NAMED .. "; sound Alarm; sign nil", "the chosen one, once")
	set("sound", false)
	m:Bomb(you)
	wow.ok(not string.find(said(), "sound", 1, true), "none")
	set("me", true)
	m:Bomb(you)
	wow.eq(large(), MINE)
	m:Bomb("Someone")
	wow.ok(string.find(said(), "others Someone is the Bomb!", 1, true), "someone else's: for the raid only")
	set("color", "green")
	m:Bomb(you)
	local r, g, b = P.shown[1].text:GetTextColor()
	wow.ok(r == 0 and g == 1 and b == 0, "color")
end)

wow.test("the raid leader still tells the raid, once and by name", function()
	local m = boss("Baron Geddon")
	local sent, realSend, realLead = {}, BigWigs.SendChat, IsRaidLeader
	BigWigs.SendChat = function(_, text, channel) if channel ~= "SAY" then table.insert(sent, text) end end
	IsRaidLeader = function() return true end
	BigWigsRaidWarn.db.profile.broadcast = true
	m:Bomb(you)
	BigWigsRaidWarn.db.profile.broadcast = false
	BigWigs.SendChat, IsRaidLeader = realSend, realLead
	wow.eq(table.concat(sent, "; "), "*** " .. NAMED .. " ***")
end)

wow.test("several alerts at once: none is lost, the same one is not doubled", function()
	boss("Baron Geddon")
	P:ShowText("one", "Urgent")
	P:ShowText("two", "Urgent")
	wow.eq(large(), "two; one")
	P:ShowText("one", "Urgent")
	wow.eq(large(), "one; two")
	P:ShowText("three", "Urgent")
	P:ShowText("four", "Urgent")
	wow.eq(large(), "four; three; one")
	wow.advance(6)
	wow.eq(large(), "")
end)

wow.test("the frame: two slow pulses, never started again while it runs", function()
	boss("Baron Geddon")
	P:Flash("Urgent")
	local rises, last, up = 0, 0, false
	for i = 1, 23 do -- (the mock draws a frame every 0.1 s)
		wow.advance(.1)
		P:Flash("Urgent") -- asked for all the time
		local a = P.flash:GetAlpha()
		if a > last and not up then rises, up = rises + 1, true elseif a < last then up = false end
		last = a
	end
	wow.eq(rises, 2)
end)

wow.test("the big icon does not repeat the large text", function()
	local m = boss("Ley-Watcher Incantagos")
	m:LeyBeamStarted(you)
	wow.eq(large(), "LEY-BEAM on YOU - GET AWAY FROM OTHERS!")
	wow.ok(string.find(said(), "sign nil", 1, true), "icon alone")
	P:Hide()
	P.db.profile.enable = false
	wow.advance(2)
	m:LeyBeamStarted(you)
	wow.ok(string.find(said(), "sign LEY-BEAM", 1, true), "with its text without the large one")
	P.db.profile.enable = true
end)

wow.test("one text for me, one for the others", function()
	local m = boss("Grobbulus")
	m:Inject(you)
	wow.eq(large(), "You are injected - GET AWAY!")
	m:InjectFade(you)
	wow.eq(large(), "Poison cloud under you - MOVE!; You are injected - GET AWAY!")
	wow.ok(string.find(said(), "sound UnderYou", 1, true), "the sound of the ground")
	P:Hide()
	m:Inject("Someone")
	wow.eq(large(), "")
	wow.ok(string.find(said(), "message Someone Injected", 1, true), "usual")
	m = boss("Vaelastrasz the Corrupt")
	m.db.profile.adrenaline = true
	m:AdrenalinePlayer(you)
	wow.eq(large(), "YOU have Burning Adrenaline - RUN OUT of the raid!")
end)

wow.test("size, place and duration", function()
	boss("Baron Geddon")
	local args = P.consoleOptions.args
	P:ShowText("a sentence", "Urgent")
	local scale
	P.zone.SetScale = function(_, v) scale = v end
	args.scale.set(1.5)
	P.zone.SetScale = nil
	wow.eq(scale, 1.5)
	P:Hide()
	args.scale.set(1)
	args.duration.set(2)
	P:ShowText("a sentence", "Urgent")
	wow.advance(2.2)
	wow.eq(large(), "")
	args.duration.set(4.5)
	args.show.set(true)
	wow.ok(args.show.get(), "anchor")
	P:SavePosition()
	wow.ok(P.db.profile.x and P.db.profile.y, "kept")
	P:ResetPosition()
	wow.ok(not P.db.profile.x, "reset")
	args.show.set(false)
	wow.ok(not args.show.get(), "hidden")
end)

UIParent.GetWidth = function() return 1365 end
-- (from the center of the screen, in the units of the interface)
local function place(frame)
	local point, _, to, x, y = frame:GetPoint()
	return x, y, point, to
end
wow.test("its place: under the medallion of a /pull at any size, above the usual messages", function()
	local p, M = P.db.profile, BigWigsPullMedallion
	p.x, p.y, p.scale = nil, nil, 1
	P:ShowAnchor()
	M:ShowAnchor()
	local _, y = place(P.zone)
	local bottom, top = y - P.zone:GetHeight() / 2, y + P.zone:GetHeight() / 2
	local messages = 100 - BigWigsMessages.frames.anchor:GetHeight() / 2
	wow.ok(bottom >= messages - 1, "messages: " .. bottom .. " / " .. messages)
	local _, box = place(M.anchor)
	for _, scale in ipairs({ .3, .5, 1, 2 }) do
		-- (its dark edge is at 17 of the 512 px of its texture)
		wow.ok(top + 3 <= box + 17 / 512 * M.holder:GetWidth() * scale + .5, "medallion at " .. scale)
	end
	-- a larger text grows up, never over the messages
	for _, scale in ipairs({ .5, 2 }) do
		P.consoleOptions.args.scale.set(scale)
		local _, at = place(P.zone)
		wow.ok(math.abs((at - P.zone:GetHeight() / 2) * scale - bottom) < .01, "text at " .. scale)
	end
	P.consoleOptions.args.scale.set(1)
	-- the boxes: side by side
	local x = place(P.anchor)
	wow.ok(x - P.anchor:GetWidth() / 2 >= M.anchor:GetWidth() / 2, "boxes: " .. x)
	M:HideAnchor()
	P:HideAnchor()
end)

wow.test("a place chosen by hand is kept, and the box gives back the place of the text", function()
	local p = P.db.profile
	p.x, p.y = 40, 177
	P:ShowAnchor()
	local x, y = place(P.zone)
	wow.eq(x, 40) wow.eq(y, 177)
	-- dropped where it is: nothing moves; also at the right edge, where the box is on the left
	for _, at in ipairs({ 40, 480 }) do
		p.x = at
		P:Layout()
		local bx, by = place(P.anchor)
		local cx, cy = UIParent:GetCenter()
		P.anchor.GetCenter = function() return cx + bx, cy + by end
		P:SavePosition()
		wow.eq(p.x, at) wow.eq(p.y, 177)
		wow.ok(math.abs(bx) + P.anchor:GetWidth() / 2 <= UIParent:GetWidth() / 2, "in the screen: " .. bx)
	end
	P.anchor.GetCenter = nil
	P:HideAnchor()
	P:ResetPosition()
end)

wow.test("dead: nothing stays", function()
	boss("Baron Geddon")
	P:Try()
	wow.ok(large() ~= "", "example")
	wow.fire("PLAYER_DEAD")
	wow.eq(large(), "")
	wow.ok(not P.flash:IsShown(), "frame")
end)
