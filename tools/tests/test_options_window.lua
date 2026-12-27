-- From the addon folder:
--   wowtest --pre tools/tests/pre_lod_packs.lua . tools/tests/test_options_window.lua
-- The options window (OptionsWindow.lua): built from BigWigs.cmdtable, raid packs loaded from
-- it but never in a fight, every kind of option read and set. The tests run in order.

local W = BigWigsOptionsWindow
local babble = AceLibrary("Babble-Boss-2.2")
local BB = setmetatable({}, { __index = function(_, name)
	return babble:HasTranslation(name) and babble[name] or name
end })
local target, fighting = nil, nil
local unitName, unitExists = UnitName, UnitExists
UnitName = function(u)
	if u == "target" then return target end
	return unitName(u)
end
UnitExists = function(u)
	if u == "target" then return target and 1 or nil end
	return unitExists(u)
end
UnitIsPlayer = function(u) return u ~= "target" and 1 or nil end
UnitAffectingCombat = function() return fighting end

local function click(frame) wow.script(frame, "OnClick", "LeftButton") end
local function item(text)
	for _, i in ipairs(W.list.items) do
		if i.text == text then return i end
	end
end
local function raidItem(key) return item(W.raidByKey[key].name) end
local function line(text)
	for _, f in ipairs(W.shown) do
		if f.row.text == text then return f end
	end
end
local function page(global)
	for _, section in ipairs(W.sections) do
		for _, p in ipairs(section.pages) do
			if p.opt == getglobal(global).consoleOptions then return p end
		end
	end
end

wow.test("nothing exists before the window is first opened", function()
	wow.ok(not W.frame and not getglobal("BigWigsOptionsFrame"))
	wow.ok(not BigWigsOptions.OnMenuRequest, "no cascading menu left")
end)

wow.test("right-click on the icon opens and closes it, and so does /bw options", function()
	BigWigs:ToggleActive(true)
	BigWigsOptions:OpenMenu()
	wow.ok(W.frame:IsVisible(), "opened")
	BigWigsOptions:OpenMenu()
	wow.ok(not W.frame:IsVisible(), "closed")
	wow.slash("/bw options")
	wow.ok(W.frame:IsVisible(), "opened by the command")
	wow.ok(W.frame:GetWidth() <= 1024 and W.frame:GetHeight() <= 700, "fits 1024x768")
end)

wow.test("in a fight a raid is listed, and loaded once the fight is over", function()
	fighting = 1
	raidItem("MC").click()
	wow.ok(not IsAddOnLoaded("BigWigs_MC"), "not loaded in the fight")
	local boss = item(BB["Incindis"])
	wow.ok(boss, "its bosses are already there")
	wow.eq(raidItem("MC").note, "after combat")
	boss.click()
	wow.ok(string.find(W.frame.message:GetText(), "when the combat ends"), "and it is said")
	fighting = nil
	wow.fire("PLAYER_REGEN_ENABLED")
	wow.ok(IsAddOnLoaded("BigWigs_MC"), "loaded after the fight")
	wow.eq(W.frame.message:GetText() or "", "")
	wow.eq(W.frame.title:GetText(), BB["Incindis"])
	wow.ok(table.getn(W.shown) > 3, "its options are shown")
end)

wow.test("closing the window forgets a raid waiting for the end of the fight", function()
	fighting = 1
	raidItem("ZG").click()
	W.frame:Hide()
	fighting = nil
	wow.fire("PLAYER_REGEN_ENABLED")
	wow.ok(not IsAddOnLoaded("BigWigs_ZG"))
	W:Open()
end)

wow.test("out of a fight, opening a raid loads it at once", function()
	if W.open.ZG then raidItem("ZG").click() end
	raidItem("ZG").click()
	wow.ok(IsAddOnLoaded("BigWigs_ZG"))
	wow.eq(raidItem("ZG").note, tostring(table.getn(W.raidByKey.ZG.bosses)))
	wow.ok(not item("Load boss modules"), "the menu's placeholder is not shown")
end)

wow.test("a boss's toggle, the count of changes, and its defaults with a confirmation", function()
	local geddon, garr = BigWigs:GetModule(BB["Baron Geddon"]), BigWigs:GetModule(BB["Garr"])
	W:SelectBoss(W:FindBoss("MC", BB["Baron Geddon"]))
	wow.ok(not W.frame.defaults:IsEnabled() or W.frame.defaults:IsEnabled() == 0, "nothing to put back")
	local key = geddon.toggleoptions[1]
	local before = geddon.db.profile[key]
	local f
	for _, shown in ipairs(W.shown) do
		if shown.row.kind == "toggle" and not f then f = shown end
	end
	local text = f.row.text
	click(f)
	local _, changed = W:CountOptions(geddon)
	wow.eq(changed, 1)
	wow.eq(item(BB["Baron Geddon"]).note, "1")
	garr.db.profile[garr.toggleoptions[1]] = not garr.db.profile[garr.toggleoptions[1]]
	click(W.frame.defaults)
	_, changed = W:CountOptions(geddon)
	wow.eq(changed, 1, "not before the confirmation")
	StaticPopupDialogs["BIGWIGS_BOSS_DEFAULTS"].OnAccept()
	_, changed = W:CountOptions(geddon)
	wow.eq(changed, 0)
	_, changed = W:CountOptions(garr)
	wow.eq(changed, 1, "another boss keeps its own")
	W:ResetBoss(garr)
end)

wow.test("your role and the alerts that call for an answer (issue #212)", function()
	W:SelectBoss(W:FindBoss("MC", BB["Lucifron"]))
	local lucifron = BigWigs:GetModule(BB["Lucifron"])
	local function panel()
		for _, f in ipairs(W.shown) do
			if f.row.kind == "ability" then return f end
		end
	end
	local function open(key)
		for _, f in ipairs(W.shown) do
			if f.row.kind == "toggle" and f.row.key == key then click(f.more) return panel() end
		end
	end
	local p = open("mc")
	wow.ok(p.fields.everyone:IsShown() and not p.fields.everyone.check:IsShown(), "offered, off by default")
	wow.ok(string.find(p.fields.everyone.help:GetText(), "interrupt or dispel magic", 1, true), "it says what for: " .. p.fields.everyone.help:GetText())
	wow.ok(string.find(p.fields.everyone.help:GetText(), "Right now you can't.", 1, true), p.fields.everyone.help:GetText())
	local members, lead = GetNumRaidMembers, IsRaidLeader
	GetNumRaidMembers, IsRaidLeader = function() return 20 end, function() return 1 end
	W:Refresh()
	p = panel()
	wow.ok(string.find(p.fields.everyone.help:GetText(), "you lead the raid", 1, true), p.fields.everyone.help:GetText())
	GetNumRaidMembers, IsRaidLeader = members, lead
	W:Refresh()
	p = panel()
	click(p.fields.everyone)
	wow.eq(lucifron.db.profile.abilitySettings.mc.everyone, true)
	local seen
	for _, f in ipairs(W.shown) do
		if f.custom and f.custom:GetText() == "Customized: even when I can't answer it" then seen = true end
	end
	wow.ok(seen, "told under the line")
	click(panel().fields.everyone)
	wow.eq(lucifron.db.profile.abilitySettings, nil)
	local now = BigWigs.cmdtable.args.role.now
	BigWigs:SetRoleSetting("healer")
	wow.eq(now(), "Now: healer.")
	BigWigs:SetRoleSetting("auto")
	W:Refresh() -- (as on PLAYER_ROLES_ASSIGNED)
end)

wow.test("the settings of an ability: opened under its line, one at a time, set and put back", function()
	local geddon = BigWigs:GetModule(BB["Baron Geddon"])
	W:SelectBoss(W:FindBoss("MC", BB["Baron Geddon"]))
	local function row(key)
		for i, f in ipairs(W.shown) do
			if f.row.kind == "toggle" and f.row.key == key then return f, W.shown[i + 1] end
		end
	end
	local function panel()
		local found, n = nil, 0
		for _, f in ipairs(W.shown) do
			if f.row.kind == "ability" then found, n = f, n + 1 end
		end
		wow.ok(n <= 1, "one at a time")
		return found
	end
	local lines = table.getn(W.shown)
	wow.ok(not panel(), "closed at first")
	wow.ok(row("bomb").more:IsShown() and line("Boss death") and not line("Boss death").more:IsShown(), "a button only where there is something to set")

	click(row("bomb").more)
	local _, under = row("bomb")
	local p = panel()
	wow.ok(p and under == p, "right under its line")
	wow.eq(table.getn(W.shown), lines + 1)
	wow.eq(row("bomb").more:GetText(), "Close")
	for _, field in ipairs({ "bar", "message", "sign", "countdown", "me", "sound", "color" }) do wow.ok(p.fields[field]:IsShown(), field) end
	wow.ok(string.find(p.fields.me.help:GetText(), "bar stays", 1, true), "what it does with someone else's is said")
	wow.ok(p.fields.bar.check:IsShown() and not p.fields.me.check:IsShown() and not p.fields.countdown.check:IsShown(), "the defaults")

	click(p.fields.bar)
	wow.eq(BigWigs:GetAbilitySetting(geddon, "bomb", "bar"), false)
	click(panel().fields.me)
	local sounds = 0
	local own = BigWigsSound.BigWigs_Sound
	BigWigsSound.BigWigs_Sound = function(_, sound) sounds = sounds + (sound == "Alarm" and 1 or 100) end
	click(panel().fields.sound.button)
	for _, choice in ipairs(W.choices.items) do
		if choice.text == "Alarm" then choice.click() break end
	end
	BigWigsSound.BigWigs_Sound = own
	wow.eq(sounds, 1, "heard when chosen")
	click(panel().fields.color.button)
	for _, choice in ipairs(W.choices.items) do
		if choice.text == "Red" then choice.click() break end
	end
	local set = geddon.db.profile.abilitySettings.bomb
	wow.ok(set.bar == false and set.me == true and set.sound == "Alarm" and set.color == "red")
	wow.eq(row("bomb").custom:GetText(), "Customized: no bar, only on me, sound: Alarm, Red")
	wow.eq(panel().fields.sound.chosen:GetText(), "Alarm")
	local _, changed = W:CountOptions(geddon)
	wow.eq(changed, 1, "one option of the boss is changed")
	wow.ok(geddon.db.profile.bomb, "and it is still on")

	-- the option off: its settings are kept, and can't be changed
	click(row("bomb"))
	click(panel().fields.bar)
	wow.eq(set.bar, false)
	click(row("bomb"))
	click(panel().fields.bar)
	wow.eq(set.bar, nil)

	click(row("inferno").more)
	wow.eq(panel().row.key, "inferno")
	wow.ok(not panel().fields.me:IsShown(), "not where the module doesn't know who it is on")
	BigWigs:SetAbilitySetting(geddon, "inferno", "sound", false)
	W:Refresh()
	click(panel().reset)
	wow.ok(not BigWigs:IsAbilityChanged(geddon, "inferno") and BigWigs:IsAbilityChanged(geddon, "bomb"), "this ability alone")
	click(row("inferno").more)
	wow.ok(not panel(), "closed")

	click(W.frame.defaults)
	StaticPopupDialogs["BIGWIGS_BOSS_DEFAULTS"].OnAccept()
	wow.eq(geddon.db.profile.abilitySettings, nil, "the boss's defaults take them too")
	wow.eq((row("bomb").custom:GetText()) or "", "")
end)

wow.test("every ability of the raids that have them opens, without a name missing", function()
	local n = 0
	for _, boss in ipairs(W.raidByKey.MC.bosses) do
		W:SelectBoss(boss)
		for key in pairs(boss.module.abilities or {}) do
			W:OpenAbility({ module = boss.module, key = key })
			local found
			for _, f in ipairs(W.shown) do found = found or f.row.kind == "ability" and f end
			wow.ok(found and found:GetHeight() < W.scroll:GetHeight() - 60, boss.name .. " " .. key .. ": there, and room for one more line")
			n = n + 1
		end
	end
	wow.ok(n > 45, "abilities: " .. n)
	W:SelectBoss(W:FindBoss("MC", BB["Baron Geddon"]))
end)

wow.test("an option changed by /bw while the window is open: its box and the counts follow", function()
	local geddon = BigWigs:GetModule(BB["Baron Geddon"])
	local key = geddon.toggleoptions[1]
	geddon.db.profile[key] = not geddon.db.profile[key]
	wow.advance(1)
	wow.ok(string.find(W.frame.sub:GetText(), "1 changed"))
	wow.eq(item(BB["Baron Geddon"]).note, "1")
	W:ResetBoss(geddon)
	wow.advance(1)
	wow.ok(not item(BB["Baron Geddon"]).note)
end)

wow.test("start and stop a boss module by hand", function()
	local geddon = BigWigs:GetModule(BB["Baron Geddon"])
	wow.eq(W.frame.state:GetText(), "Waiting for the boss")
	click(W.frame.start)
	wow.ok(BigWigs:IsModuleActive(geddon), "started")
	wow.eq(W.frame.state:GetText(), "Running")
	wow.ok(W.frame.reboot:IsShown())
	click(W.frame.start)
	wow.ok(not BigWigs:IsModuleActive(geddon), "stopped")
	wow.ok(not W.frame.reboot:IsShown())
end)

wow.test("the targeted boss is one click away, and selected when the window opens on it", function()
	target = BB["Ragnaros"]
	wow.advance(1)
	local shortcut = item("Target: " .. BB["Ragnaros"])
	wow.ok(shortcut, "shown on top")
	shortcut.click()
	wow.eq(W.frame.title:GetText(), BB["Ragnaros"])
	W.frame:Hide()
	target = BB["Garr"]
	W:Open()
	wow.eq(W.frame.title:GetText(), BB["Garr"])
	target = nil
	wow.advance(1)
	wow.ok(not item("Target: " .. BB["Garr"]))
end)

wow.test("the target names a boss of a raid not loaded yet", function()
	wow.ok(not IsAddOnLoaded("BigWigs_BWL"))
	target = BB["Firemaw"]
	wow.advance(1)
	wow.ok(item("Target: " .. BB["Firemaw"]))
	wow.ok(not IsAddOnLoaded("BigWigs_BWL"), "targeting alone loads nothing from here")
	target = nil
	wow.advance(1)
end)

wow.test("search: bosses not loaded by name, options by name, and loading the rest", function()
	W.searchBox:SetText("firemaw")
	wow.script(W.searchBox, "OnTextChanged")
	wow.ok(item(BB["Firemaw"]), "a boss not loaded")
	W.searchBox:SetText("texture")
	wow.script(W.searchBox, "OnTextChanged")
	wow.ok(item(page("BigWigsBars").name), "the page with the option")
	local load = W.list.items[table.getn(W.list.items)]
	wow.ok(string.find(load.text, "Load all raids"))
	load.click()
	wow.ok(IsAddOnLoaded("BigWigs_BWL"))
	wow.ok(not string.find(W.list.items[table.getn(W.list.items)].text, "Load all raids"))
	W.searchBox:SetText("")
	wow.script(W.searchBox, "OnTextChanged")
end)

wow.test("every page of every boss and plugin is drawn, with one frame per line at most", function()
	for _, section in ipairs(W.sections) do
		for _, p in ipairs(section.pages) do
			W:SelectPage(p)
			wow.ok(table.getn(W.shown) > 0, p.name)
		end
	end
	local most, bosses = 0, 0
	for _, raid in ipairs(W.raids) do
		for _, boss in ipairs(raid.bosses) do
			W:SelectBoss(boss)
			bosses = bosses + 1
			wow.ok(table.getn(W.shown) > 0 or (W:CountOptions(boss.module)) == 0, boss.name)
			wow.ok(not line("Reboot"), boss.name .. ": the header's buttons are not repeated")
		end
	end
	wow.ok(bosses > 40, "bosses: " .. bosses)
	for _, pool in pairs(W.pools) do most = most + table.getn(pool) end
	wow.ok(most < 150, "frames reused: " .. most)
end)

wow.test("a slider, a list of choices, a text and a color set what /bw sets", function()
	W:SelectPage(page("BigWigsBars"))
	local slider, choice
	for _, f in ipairs(W.shown) do
		if f.row.kind == "range" and not slider then slider = f end
		if f.row.kind == "choice" and not choice then choice = f end
	end
	local opt = slider.row.opt
	local goal = opt.get() == opt.max and opt.min or opt.max
	slider.slider:SetValue(goal)
	wow.ok(math.abs(opt.get() - goal) < .001, "slider")
	click(choice.button)
	local picked
	for _, i in ipairs(W.choices.items) do
		if not i.selected then picked = i end
	end
	wow.ok(picked, "another choice than the current one")
	picked.click()
	wow.ok(not W.choices:IsShown(), "the list closes")
	wow.eq(choice.chosen:GetText(), picked.text)

	W:SelectPage(page("BigWigsColors"))
	local color
	for _, f in ipairs(W.shown) do
		if f.row.kind == "color" and not color then color = f end
	end
	click(color)
	ColorPickerFrame:SetColorRGB(.25, .5, .75)
	ColorPickerFrame.func()
	local r, g, b = color.row.opt.get()
	if type(color.row.opt.get) == "function" then
		wow.ok(math.abs(r - .25) < .01 and math.abs(g - .5) < .01 and math.abs(b - .75) < .01, "color")
	end
	ColorPickerFrame:Hide()

	W:SelectPage(page("BigWigsSpellRequests"))
	local edit
	for _, f in ipairs(W.shown) do
		if f.row.kind == "edit" and not edit then edit = f end
	end
	wow.script(edit.edit, "OnEditFocusGained")
	edit.edit:SetText("Some")
	W:Refresh()
	wow.eq(edit.edit:GetText(), "Some", "typing is not lost when the window is drawn again")
	edit.edit:SetText("Someone")
	wow.script(edit.edit, "OnEnterPressed")
	wow.ok(edit.edit:GetText() ~= "", "text kept")
end)

wow.test("BigWigs off: said, nothing can be changed, turned on from the window", function()
	W:SelectBoss(W:FindBoss("MC", BB["Garr"]))
	BigWigs:ToggleActive(false)
	wow.advance(1)
	wow.ok(W.frame.banner:IsShown(), "banner")
	local garr = BigWigs:GetModule(BB["Garr"])
	for _, f in ipairs(W.shown) do
		if f.row.kind == "toggle" then click(f) end
	end
	local _, changed = W:CountOptions(garr)
	wow.eq(changed, 0)
	BigWigs:ToggleActive(true)
	wow.advance(1)
	wow.ok(not W.frame.banner:IsShown())
end)

wow.test("the displays are moved with the window hidden, which comes back after", function()
	click(W.frame.move)
	wow.ok(not W.frame:IsVisible() and W.mover:IsVisible())
	for _, name in ipairs({ "BigWigsBars", "BigWigsMessages", "BigWigsWarningSign" }) do
		local module = getglobal(name)
		local edit = module.frames.middlebutton or module.frames.anchor.middlebutton
		wow.ok(edit, name)
		click(edit)
		wow.eq(W.general, module.consoleOptions, "Edit on its anchor opens the options of " .. name)
		wow.ok(W.frame:IsVisible() and W.mover:IsVisible(), "and the anchors stay")
		W.frame:Hide()
	end
	W:StopMoving()
	wow.ok(W.frame:IsVisible() and not W.mover:IsVisible())
end)

wow.test("test bars are started and stopped", function()
	click(W.frame.test)
	wow.ok(BigWigsTest.testRunning)
	wow.eq(W.frame.test:GetText(), "Stop test")
	click(W.frame.test)
	wow.ok(not BigWigsTest.testRunning)
end)

wow.test("a pack that cannot be loaded is said so", function()
	local boss = { name = "Nobody", raid = { key = "X", name = "Nowhere", bosses = {}, packs = { 1 } } }
	boss.raid.bosses[1] = boss
	local read = W.ReadRaids
	W.ReadRaids = function(self)
		read(self)
		self.raidByKey.X = boss.raid
		return self.raids
	end
	local loadPacks, isLoaded = BigWigsLoD.LoadPacks, IsAddOnLoaded
	BigWigsLoD.LoadPacks = function() end
	IsAddOnLoaded = function(i)
		if i == 1 then return nil end
		return isLoaded(i)
	end
	W:ReadRaids()
	W:SelectBoss(boss)
	wow.ok(string.find(W.frame.message:GetText(), "could not be loaded"))
	W.ReadRaids, BigWigsLoD.LoadPacks, IsAddOnLoaded = read, loadPacks, isLoaded
	W.boss = nil
	W:ReadRaids()
	W:Refresh(true)
	wow.eq(W.frame.message:GetText(), "Choose a boss on the left.")
end)

wow.test("the bosses named in each raid's .toc are its modules with options", function()
	W.frame:Hide()
	local seen = 0
	for _, dir in ipairs(wow.sys.dir("Raids")) do
		local name = dir.name
		local f = wow.io.open("Raids/" .. name .. "/BigWigs_" .. name .. ".toc", "rb")
		if f then
			local toc = f:read("*a")
			f:close()
			local _, _, names = string.find(toc, "## X%-BigWigs%-Bosses: ([^\r\n]*)")
			wow.ok(names, name .. ": X-BigWigs-Bosses")
			local listed, files = {}, 0
			for boss in string.gfind(names or "", "[^,]+") do
				boss = string.gsub(string.gsub(boss, "^ +", ""), " +$", "")
				listed[BB[boss]] = true
			end
			if not IsAddOnLoaded("BigWigs_" .. name) then wow.loadAddon("Raids/" .. name) end
			-- each module's file is one of this .toc: its source names it
			for file in string.gfind(toc, "([^\r\n]+%.lua)") do
				local source = wow.io.open("Raids/" .. name .. "/" .. file, "rb")
				local text = source:read("*a")
				source:close()
				for declared in string.gfind(text, "ModuleDeclaration%(\"([^\"]+)\"") do
					local module = BB[declared]
					wow.ok(BigWigs:HasModule(module), module .. " is registered")
					local options = BigWigs:HasModule(module) and BigWigs:GetModule(module).toggleoptions
					wow.eq(listed[module] and true or false, options and true or false, name .. ": " .. module)
					listed[module] = nil
					files = files + 1
				end
			end
			wow.ok(next(listed) == nil, name .. ": no module named " .. tostring(next(listed)))
			wow.ok(files > 0, name)
			seen = seen + 1
		end
	end
	wow.eq(seen, 14)
	-- and all of them in the window, each raid under its own name
	W:Open()
	for _, raid in ipairs(W.raids) do
		for _, boss in ipairs(raid.bosses) do
			W:SelectBoss(boss)
			wow.ok(boss.module, boss.name)
			wow.ok(table.getn(W.shown) > 0 or (W:CountOptions(boss.module)) == 0, boss.name)
		end
	end
end)
