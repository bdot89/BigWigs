-- From the addon folder: wowtest . tools/tests/test_bar_drawing.lua
-- CandyBar (2.0.70): a bar is drawn again only once it moved by a quarter of a point. Whatever is
-- done to the bars, what is drawn must stay within that of the exact place, and the time be right.

local cb = AceLibrary("CandyBar-2.2")
local now = 1000
GetTime = function() return now end
this = cb.var.frame

local handlers = cb.var.handlers
local draws, checks = 0, 0
local function watch(name)
	local bar = handlers[name].frame.statusbar
	if bar.watched then return end
	bar.watched = true
	local real = bar.SetValue
	bar.SetValue = function(self, v) draws = draws + 1; self.drawn = v; return real(self, v) end
end

-- one frame, then the drawing of every running bar against the exact one
local function frame(dt)
	now = now + dt
	this = cb.var.frame
	cb:OnUpdate()
	for name, c in pairs(handlers) do
		if c.running then
			checks = checks + 1
			local width = c.width or cb.var.defaults.width
			local left = c.time - (now - c.starttime)
			local exact = c.reversed and 1 - left / c.time or left / c.time
			local off = math.abs(c.frame.statusbar.drawn - exact) * width
			if off > .2501 then wow.ok(false, name .. ": bar off by " .. off) end
			local point, _, relative, x = c.frame.spark:GetPoint(1)
			local place = width * left / c.time
			if math.abs(math.abs(x) - place) > .2501 or relative ~= (c.reversed and "RIGHT" or "LEFT") or (c.reversed and x > 0) then
				wow.ok(false, name .. ": spark at " .. tostring(x) .. " " .. tostring(relative) .. ", should be " .. place)
			end
			if left < 60 and not c.timeformat then
				local shown = tonumber(c.frame.timertext:GetText())
				local slack = left < 10 and .11 or 1.01
				if not shown or math.abs(shown - left) > slack then
					wow.ok(false, name .. ": time " .. tostring(shown) .. ", should be " .. left)
				end
			end
		end
	end
end
local function frames(n, dt) for _ = 1, n do frame(dt or .009) end end
local function bar(name, time, ...)
	cb:Register(name, time, name, "Interface\\Icons\\Spell_Fire_Fire", "red")
	watch(name)
	cb:Start(name, true)
end

wow.test("bars of all lengths stay within a quarter of a point", function()
	bar("Short", 2); bar("Middle", 25); bar("Long", 600)
	cb:SetWidth("Middle", 300)
	frames(1500)
	wow.ok(not handlers["Short"], "the short one ended")
	wow.ok(checks > 3000, "checked " .. checks)
	wow.ok(draws < checks / 2, draws .. " drawings for " .. checks .. " frames of bars")
end)

wow.test("pause, start again, reverse, width, scale, colour, text, time left", function()
	local m, l = "Middle", "Long"
	cb:Pause(m); frames(50); cb:Start(m, true); frames(3)
	wow.ok(handlers[m].running, "running again")
	cb:SetReversed(m, true); frames(3)
	cb:SetReversed(l, true); frames(3); cb:SetReversed(l, false); frames(3)
	cb:SetWidth(m, 120); frames(3); cb:SetWidth(m, 260); frames(3)
	cb:SetWidth(l, 90); cb:SetHeight(l, 30); frames(3)
	cb:SetScale(m, 2); frames(3)
	cb:SetColor(m, "green"); cb:SetText(m, "Other"); frames(3)
	wow.eq(handlers[m].frame.text:GetText(), "Other")
	wow.eq(handlers[m].frame.statusbar.drawn ~= nil, true)
	cb:SetTimeLeft(l, 30); frames(3); cb:SetTimeLeft(l, 500); frames(3)
	cb:SetTexture(m, "Interface\\TargetingFrame\\UI-StatusBar"); frames(3)
	cb:Start(l, true); frames(3) -- started again while running
end)

wow.test("a bar recycled after another one, a stop, a fade", function()
	cb:Stop("Middle"); frame(.009)
	bar("Again", 25); frames(5)
	cb:SetFade("Again", 1)
	cb:Stop("Again"); frames(20)
	wow.ok(handlers["Again"] and handlers["Again"].fading, "fading")
	bar("Again", 25); frames(5)
	wow.ok(handlers["Again"].running and handlers["Again"].frame.spark:IsShown(), "back, with its spark")
	cb:SetFade("Again", 0.2)
	frames(3000)
	wow.ok(not handlers["Again"], "ended and faded")
end)

wow.test("a bar with its own text gets it every frame; a gradient goes on", function()
	bar("Own", 25)
	local n = 0
	cb:SetTimeFormat("Own", function(t) n = n + 1; return "x" .. n end)
	frames(10)
	wow.eq(n, 10); wow.eq(handlers["Own"].frame.timertext:GetText(), "x10")
	cb:Register("Grad", 100, "Grad", nil, "green", "red")
	watch("Grad"); cb:Start("Grad", true)
	local colors = 0
	local sb = handlers["Grad"].frame.statusbar
	local real = sb.SetStatusBarColor
	sb.SetStatusBarColor = function(...) colors = colors + 1 end
	frames(10)
	wow.eq(colors, 10)
	sb.SetStatusBarColor = real
end)
