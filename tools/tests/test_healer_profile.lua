-- From the addon folder: wowtest . tools/tests/test_healer_profile.lua
-- "Priest Healer Profile" asks first (2.0.29): no setting changes on the click, nor when the
-- player refuses (Cancel, Escape); the profile is applied by "Apply" only.

local shown
StaticPopup_Show = function(which)
	shown = which
	return CreateFrame("Frame")
end

-- what the client does with a button or Escape (FrameXML/StaticPopup.lua)
local function answer(button)
	local info = StaticPopupDialogs[shown]
	shown = nil
	if button == 1 then
		info.OnAccept()
	elseif info.OnCancel then
		info.OnCancel(nil, "clicked")
	end
end

local function dump(v)
	if type(v) ~= "table" then return tostring(v) end
	local keys = {}
	for k in pairs(v) do table.insert(keys, tostring(k) .. "=" .. dump(v[k])) end
	table.sort(keys)
	return "{" .. table.concat(keys, ",") .. "}"
end

-- every setting: the saved tables, each module's profile (defaults included), what is on or off
local function settings()
	local out = { dump(BigWigsDB), dump(BigWigsDBPerChar), tostring(BigWigs:IsActive()) }
	for name, module in BigWigs:IterateModules() do
		local line = name .. ":" .. tostring(BigWigs:IsModuleActive(name))
		if module.db then
			for k in pairs(module.defaultDB or {}) do line = line .. "," .. k .. "=" .. dump(module.db.profile[k]) end
		end
		table.insert(out, line)
	end
	table.sort(out)
	return table.concat(out, "\n")
end

local function click() BigWigs.cmdtable.args["priest"].func() end

BigWigsBars.db.profile.scale = 1.3
BigWigsBars.db.profile.posx = 321
BigWigsCommonAuras.db.profile.portal = true
if not BigWigs:IsModuleActive("Threat") then BigWigs:ToggleModuleActive("Threat", true) end

wow.test("the profile leaves the plugin that starts the boss modules", function()
	wow.ok(BigWigs:IsModuleActive("Target Monitor"), "on before")
	click()
	answer(1)
	wow.ok(BigWigs:IsModuleActive("Target Monitor"), "on after")
	wow.ok(not BigWigs:IsModuleActive("Threat"), "Threat is off")
	BigWigs:ToggleModuleActive("Threat", true)
	BigWigsBars.db.profile.scale = 1.3
	BigWigsBars.db.profile.posx = 321
	BigWigsCommonAuras.db.profile.portal = true
end)

settings() -- AceDB creates its empty tables at the first read: not a change of settings

wow.test("the click only opens a window with two buttons", function()
	local before = settings()
	click()
	wow.ok(shown, "window shown")
	local info = StaticPopupDialogs[shown]
	wow.ok(info.text and info.button1 and info.button2, "text and buttons")
	wow.ok(info.hideOnEscape, "closed by Escape")
	wow.eq(info.timeout, 0)
	wow.ok(settings() == before, "no setting changed")
end)

wow.test("refused: no setting changes", function()
	click()
	local before = settings()
	answer(2)
	wow.advance(2)
	wow.ok(settings() == before, "no setting changed")
	wow.eq(BigWigsBars.db.profile.scale, 1.3)
end)

wow.test("refused with BigWigs off: it stays off", function()
	BigWigs:ToggleActive(false)
	local before = settings()
	click()
	answer(2)
	wow.ok(not BigWigs:IsActive(), "still off")
	wow.ok(settings() == before, "no setting changed")
	BigWigs:ToggleActive(true)
end)

wow.test("accepted: the profile is applied", function()
	click()
	wow.eq(BigWigsBars.db.profile.scale, 1.3)
	answer(1)
	wow.eq(BigWigsBars.db.profile.scale, 0.85)
	wow.eq(BigWigsBars.db.profile.posx, 960)
	wow.eq(BigWigsCommonAuras.db.profile.portal, false)
	wow.ok(not BigWigs:IsModuleActive("Threat"), "Threat off")
	wow.ok(wow.chatHas("Profile optimized"), "message")
end)

wow.done()
