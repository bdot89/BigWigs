-- From the addon folder:
--   wowtest . Raids/MC Raids/BWL Raids/ZG Raids/AQ20 Raids/AQ40 Raids/Naxxramas Raids/KarazhanUpper Raids/EmeraldSanctum tools/tests/test_mob_marks.lua
-- The raid mark of a monster in the bars and messages (Plugins/MobMarks.lua, module.markedMobs,
-- module:MobText), on a simulated client: with and without SuperWoW, DucielPerf and the icons
-- in a text (ClassicAPI).

----------------------------------------------------------------- the simulated world
local world, marks, tokens = {}, {}, {} -- GUID -> { name, dead, away }; mark -> GUID; token -> GUID
local calls = 0
local SMOLDARIS, BASALTHAR = "0xF130000A5C000001", "0xF130000A5D000002"
local PRIEST_A, PRIEST_B = "0xF130002D8E000003", "0xF130002D8E000004"

local function guidOf(unit)
	if type(unit) ~= "string" then return nil end
	if string.sub(unit, 1, 2) == "0x" then return SUPERWOW_VERSION and unit or nil end
	local _, _, n = string.find(unit, "^mark(%d)$")
	if n then
		local g = SUPERWOW_VERSION and marks[tonumber(n)]
		return g and world[g] and not world[g].away and g or nil
	end
	return tokens[unit]
end
local function U(unit)
	local u = world[guidOf(unit) or ""]
	return u and not u.away and u or nil
end
local realName = UnitName
UnitName = function(unit)
	local u = U(unit)
	if u then return u.name end
	if unit == "player" then return realName(unit) end
end
UnitExists = function(unit)
	if U(unit) then return 1, SUPERWOW_VERSION and guidOf(unit) or nil end
	if unit == "player" then return 1 end
end
UnitIsDead = function(unit) local u = U(unit); return u and u.dead and 1 or nil end
UnitIsPlayer = function(unit) return unit == "player" and 1 or nil end
GetRaidTargetIndex = function(unit)
	calls = calls + 1
	local g = guidOf(unit)
	for mark, guid in pairs(marks) do if guid == g then return mark end end
end

local function dll()
	DP_GetRaidTargets = function(out)
		local n = 0
		for mark = 1, 8 do
			out[mark] = marks[mark] or false
			if marks[mark] then n = n + 1 end
		end
		return n
	end
	DP_GetNearbyCreatures = function()
		local list = {}
		for guid, u in pairs(world) do if not u.away then table.insert(list, guid) end end
		return list
	end
end

-- a text is 6 px a character; an icon in it, 12 px, or as long as it is written
local icons = true
local widget = CreateFrame("Frame"):CreateFontString()
local Widget = wow.Widget or getmetatable(widget).__index
local function stringWidth(self)
	local text = self:GetText() or ""
	local n = 0
	if icons then text, n = string.gsub(text, "|T[^|]*|t", "") end
	return string.len(text) * 6 + n * 12
end

local candybar = AceLibrary("CandyBar-2.2")
local plugin = BigWigsMobMarks
local golems = BigWigs:GetModule("Twin Golems")
local L = AceLibrary("AceLocale-2.2"):new("BigWigsTwin Golems")
wow.ok(plugin and golems and L, "loaded")
if not BigWigs:IsActive() then BigWigs:ToggleActive(true) end
if not BigWigs:IsModuleActive(golems) then BigWigs:ToggleModuleActive(golems, true) end

local function T(mark)
	local col, row = math.mod(mark - 1, 4) * 16, math.floor((mark - 1) / 4) * 16
	return string.format("|TInterface\\TargetingFrame\\UI-RaidTargetingIcons:0:0:0:0:64:64:%d:%d:%d:%d|t ", col, col + 16, row, row + 16)
end
local STAR, CIRCLE, CROSS, SKULL = T(1), T(2), T(7), T(8)

local function handler(text) return candybar.var.handlers["BigWigsBar " .. text] end
-- what the bar shows; "<side n>" when the mark is on the left of its icon
local function shown(text)
	local h = handler(text)
	if not h then return nil end
	local out = h.frame.text:GetText()
	local side = h.frame.bwRaidMark
	if side and side:IsShown() then out = "<side " .. side.mark .. ">" .. out end
	return out
end
local function setMark(mark, guid)
	for m, g in pairs(marks) do if g == guid then marks[m] = nil end end
	if mark then marks[mark] = guid end
	wow.fire("RAID_TARGET_UPDATE")
end

-- the last line on the screen, and what the other plugins get
local onScreen
BigWigsMessages.msgframe.AddMessage = function(self, text) onScreen = text end
local said, synced = {}, {}
SendChatMessage = function(text) table.insert(said, text) end
SendAddonMessage = function(prefix, text) table.insert(synced, text) end

local function reset()
	for id in pairs(candybar.var.handlers) do candybar:Unregister(id) end
	world = {
		[SMOLDARIS] = { name = "Smoldaris" }, [BASALTHAR] = { name = "Basalthar" },
		[PRIEST_A] = { name = "Flamewaker Priest" }, [PRIEST_B] = { name = "Flamewaker Priest" },
	}
	marks, tokens, onScreen, said, synced = {}, {}, nil, {}, {}
	SUPERWOW_VERSION, icons = "1.5", true
	dll()
	plugin.db.profile.show = true
	BigWigsMessages.db.profile.display = "BigWigs frame"
	BigWigsBars.db.profile.width, BigWigsBars.db.profile.height = 300, nil
	wow.advance(1.1) -- (the lists of creatures are kept for a second)
	plugin:Refresh()
end
local BAR = "Smoldaris Bulwark"
local function bulwark(mob)
	golems:Bar(string.format(L["bar_bulwark"], mob or "Smoldaris"), 15, "ability_mage_moltenarmor", true, "Red")
end

----------------------------------------------------------------- the client
wow.test("a client that writes |T...|t out has no mark in a text", function()
	reset()
	icons = false
	Widget.GetStringWidth = stringWidth
	wow.eq(plugin:CanDrawInText(), false)
	marks[8] = SMOLDARIS
	bulwark()
	wow.eq(shown(BAR), "<side 8>" .. BAR, "on the left of the spell's icon")
	golems:Message("SWITCH to Smoldaris", "Attention")
	wow.eq(onScreen, "SWITCH to Smoldaris")
	setMark(7, SMOLDARIS)
	wow.eq(shown(BAR), "<side 7>" .. BAR)
	setMark(nil, SMOLDARIS)
	wow.eq(shown(BAR), BAR)
	setMark(8, SMOLDARIS)
	golems:RemoveBar(BAR)
	golems:Bar("Other", 10, "ability_mage_moltenarmor")
	wow.eq(shown("Other"), "Other", "the frame is used again without the mark")
end)

-- from here on, a client that draws them (the answer is kept: ask again)
wow.test("a client that draws |T...|t", function()
	reset()
	plugin:ForgetClient()
	wow.eq(plugin:CanDrawInText(), true)
end)

----------------------------------------------------------------- bars
wow.test("marked before the bar", function()
	reset()
	marks[8], marks[7] = SMOLDARIS, BASALTHAR
	bulwark()
	wow.eq(shown(BAR), SKULL .. BAR)
	bulwark("Basalthar")
	wow.eq(shown("Basalthar Bulwark"), CROSS .. "Basalthar Bulwark")
	wow.eq(handler(BAR).frame.icon ~= nil, true, "the spell's icon stays")
end)

wow.test("marked, changed, taken off during the bar", function()
	reset()
	bulwark()
	wow.eq(shown(BAR), BAR, "no mark: as before")
	setMark(8, SMOLDARIS)
	wow.eq(shown(BAR), SKULL .. BAR)
	setMark(1, SMOLDARIS)
	wow.eq(shown(BAR), STAR .. BAR)
	setMark(nil, SMOLDARIS)
	wow.eq(shown(BAR), BAR)
	setMark(8, BASALTHAR)
	wow.eq(shown(BAR), BAR, "the other golem's mark")
end)

wow.test("a monster that comes in sight during the bar", function()
	reset()
	world[SMOLDARIS].away = true
	marks[8] = SMOLDARIS
	bulwark()
	wow.eq(shown(BAR), BAR)
	world[SMOLDARIS].away = nil
	wow.advance(2.2)
	wow.eq(shown(BAR), SKULL .. BAR)
end)

wow.test("the bar is stopped by its own text, and leaves nothing running", function()
	reset()
	marks[8] = SMOLDARIS
	bulwark()
	wow.eq(plugin:IsEventScheduled("BigWigsMobMarksRefresh") and true, true)
	golems:RemoveBar(BAR)
	wow.eq(handler(BAR), nil)
	setMark(1, SMOLDARIS)
	wow.eq(plugin:IsEventScheduled("BigWigsMobMarksRefresh") and true or false, false)
	bulwark()
	wow.advance(17)
	wow.eq(handler(BAR), nil, "ran out")
	wow.eq(plugin:IsEventScheduled("BigWigsMobMarksRefresh") and true or false, false)
end)

wow.test("a bar that does not name its monster; a bar about nobody", function()
	reset()
	marks[8], marks[7] = SMOLDARIS, BASALTHAR
	golems:GoutOfFlame()
	golems:CrushingSlam("Bob")
	wow.eq(shown(L["bar_gout"]), SKULL .. L["bar_gout"])
	wow.eq(shown(L["bar_goutCd"]), SKULL .. L["bar_goutCd"])
	wow.eq(shown(L["bar_slamCd"]), CROSS .. L["bar_slamCd"])
	wow.eq(shown("Bob stunned"), "Bob stunned")
end)

wow.test("a text too long for the bar: the mark goes on the left, the text is not cut", function()
	reset()
	marks[8] = SMOLDARIS
	bulwark()
	local room = handler(BAR).frame.text:GetWidth()
	wow.ok(room > 0, "width of the text")
	-- just enough for the text alone
	golems:RemoveBar(BAR)
	BigWigsBars.db.profile.width = (string.len(BAR) * 6 + 5) / .9 + (300 - room / .9)
	bulwark()
	wow.eq(shown(BAR), "<side 8>" .. BAR)
	setMark(nil, SMOLDARIS)
	wow.eq(shown(BAR), BAR)
end)

wow.test("the text of the bar changes while it runs", function()
	reset()
	marks[8] = SMOLDARIS
	bulwark()
	golems:UpdateBar(BAR, nil, "On Smoldaris")
	wow.eq(shown(BAR), "On " .. SKULL .. "Smoldaris")
	golems:UpdateBar(BAR, nil, "Soon over")
	wow.eq(shown(BAR), SKULL .. "Soon over")
	setMark(nil, SMOLDARIS)
	wow.eq(shown(BAR), "Soon over")
	golems:UpdateBar(BAR, nil, nil, true)
	setMark(7, SMOLDARIS)
	golems:UpdateBar(BAR, nil, nil, false)
	wow.eq(shown(BAR), CROSS .. "Soon over", "after a pause")
end)

----------------------------------------------------------------- two monsters of the same name
wow.test("same name, by GUID: each its own mark", function()
	reset()
	marks[1], marks[2] = PRIEST_A, PRIEST_B
	golems:MobText("Heal 1", PRIEST_A)
	golems:Bar("Heal 1", 10, "spell_holy_heal")
	golems:Bar("Flamewaker Priest heals", 10, "spell_holy_heal")
	golems:MobText("Flamewaker Priest heals", PRIEST_B) -- (after the bar)
	wow.eq(shown("Heal 1"), STAR .. "Heal 1")
	wow.eq(shown("Flamewaker Priest heals"), CIRCLE .. "Flamewaker Priest heals")
	setMark(nil, PRIEST_B)
	wow.eq(shown("Flamewaker Priest heals"), "Flamewaker Priest heals")
	wow.eq(shown("Heal 1"), STAR .. "Heal 1")
	golems:MobText("Heal 1", PRIEST_B)
	wow.eq(shown("Heal 1"), "Heal 1", "the bar is now about the other one")
	golems:MobText("Heal 1", nil)
	golems:MobText("Flamewaker Priest heals", nil)
end)

wow.test("same name, by name: no mark while two are alive", function()
	reset()
	golems:MobText("Priest", "Flamewaker Priest")
	for _, how in ipairs({ "both marked", "one marked" }) do
		marks = { [1] = PRIEST_A, [2] = how == "both marked" and PRIEST_B or nil }
		golems:Bar("Priest", 10, "spell_holy_heal")
		wow.eq(shown("Priest"), "Priest", how)
	end
	world[PRIEST_B].dead = true
	wow.advance(2.2)
	wow.eq(shown("Priest"), STAR .. "Priest", "the other one is dead")
	world[PRIEST_B].dead, world[PRIEST_A].dead = nil, true
	wow.advance(2.2)
	wow.eq(shown("Priest"), "Priest", "the marked one is dead, not the other")
	golems:MobText("Priest", nil)
end)

wow.test("same name without DucielPerf: the raid's targets tell", function()
	reset()
	DP_GetRaidTargets, DP_GetNearbyCreatures, DP_ScanCreatures = nil, nil, nil
	golems:MobText("Priest", "Flamewaker Priest")
	marks[1] = PRIEST_A
	tokens.target = PRIEST_B
	golems:Bar("Priest", 10, "spell_holy_heal")
	wow.eq(shown("Priest"), "Priest")
	tokens.target = PRIEST_A
	setMark(1, PRIEST_A)
	wow.eq(shown("Priest"), STAR .. "Priest")
	golems:MobText("Priest", nil)
end)

wow.test("the DLL and the game disagree: no mark", function()
	reset()
	marks[8] = SMOLDARIS
	DP_GetRaidTargets = function(out) out[8] = BASALTHAR return 1 end
	bulwark()
	bulwark("Basalthar")
	wow.eq(shown(BAR), BAR)
	wow.eq(shown("Basalthar Bulwark"), "Basalthar Bulwark")
end)

----------------------------------------------------------------- messages
wow.test("messages: the mark before each name", function()
	reset()
	golems:BulwarkFade("Smoldaris")
	wow.eq(onScreen, "SWITCH to Smoldaris", "no mark: as before")
	marks[8], marks[7] = SMOLDARIS, BASALTHAR
	wow.advance(0.1)
	golems:BulwarkFade("Smoldaris")
	wow.eq(onScreen, "SWITCH to " .. SKULL .. "Smoldaris")
	golems:Message(string.format(L["msg_wrongTarget"], "Basalthar", "Smoldaris"), "Personal", true)
	wow.eq(onScreen, "WRONG TARGET - " .. CROSS .. "Basalthar has Bulwark, hit " .. SKULL .. "Smoldaris!")
	golems:Message("Smoldarism and XBasalthar", "Personal", true)
	wow.eq(onScreen, "Smoldarism and XBasalthar", "whole words only")
	golems:DelayedMessage(1, "Smoldaris soon", "Attention")
	wow.advance(1.2)
	wow.eq(onScreen, SKULL .. "Smoldaris soon")
end)

wow.test("nothing sent to the others has the mark", function()
	reset()
	marks[8] = SMOLDARIS
	local got
	golems:RegisterEvent("BigWigs_Message", function(text) got = text end)
	golems:BulwarkFade("Smoldaris")
	golems:Sync("MCTwinGolemsBulwarkGain30000 Smoldaris")
	golems:UnregisterEvent("BigWigs_Message")
	wow.eq(got, "SWITCH to Smoldaris", "the event the other plugins get")
	for _, list in ipairs({ said, synced }) do
		for _, text in ipairs(list) do wow.ok(not string.find(text, "|T", 1, true), text) end
	end
end)

----------------------------------------------------------------- off, or without the DLLs
wow.test("the option takes the marks off and puts them back at once", function()
	reset()
	marks[8] = SMOLDARIS
	bulwark()
	wow.eq(plugin.defaultDB.show, true)
	local opt = plugin.consoleOptions.args.show
	opt.set(false)
	wow.eq(shown(BAR), BAR)
	golems:Message("SWITCH to Smoldaris", "Attention")
	wow.eq(onScreen, "SWITCH to Smoldaris")
	opt.set(true)
	wow.eq(shown(BAR), SKULL .. BAR)
end)

wow.test("without SuperWoW: as before, nothing read", function()
	reset()
	SUPERWOW_VERSION, DP_GetRaidTargets, DP_GetNearbyCreatures = nil, nil, nil
	marks[8], tokens.target = SMOLDARIS, SMOLDARIS
	wow.advance(0.1)
	calls = 0
	bulwark()
	golems:BulwarkGain("Smoldaris")
	setMark(7, SMOLDARIS)
	wow.advance(3)
	wow.eq(shown(BAR), BAR)
	golems:BulwarkFade("Smoldaris")
	wow.eq(handler(BAR) == nil or handler(BAR).fading == true, true, "stopped")
	wow.eq(onScreen, "SWITCH to Smoldaris")
	wow.eq(calls, 0)
	-- a mark told by the module (Wyrmguards)
	golems:Bar("Fire Vulnerability", 10, "ability_mage_moltenarmor")
	golems:TriggerEvent("BigWigs_SetBarRaidMark", golems, "Fire Vulnerability", nil, 7)
	wow.eq(shown("Fire Vulnerability"), CROSS .. "Fire Vulnerability")
end)

wow.test("cheap: marks are read when they change and once a second, not every frame", function()
	reset()
	marks[8], marks[7] = SMOLDARIS, BASALTHAR
	bulwark()
	bulwark("Basalthar")
	calls = 0
	for i = 1, 100 do wow.advance(0.1) end -- 10 s, 100 frames
	wow.ok(calls <= 24, calls .. " readings for 2 marks in 10 s")
end)

wow.test("a GUID is forgotten at the end of the fight, a name is not", function()
	reset()
	golems:MobText("Heal 1", PRIEST_A)
	local active = BigWigs.IsModuleActive
	BigWigs.IsModuleActive = function() return true end
	golems:Disengage()
	BigWigs.IsModuleActive = active
	wow.eq(golems.mobTexts["Heal 1"], nil)
	wow.eq(golems.mobTexts[L["bar_gout"]], "Smoldaris")
end)

----------------------------------------------------------------- the boss modules
local function text(m, key) return AceLibrary("AceLocale-2.2"):new("BigWigs" .. m)[key] end
-- (what this class learns: Roles.lua reads the spellbook)
table.insert(wow.spellTabs, { name = "Class", spells = { { name = "Pummel" } } })

wow.test("a cast by one of several priests: its mark, none while two cast", function()
	reset()
	local m = BigWigs:GetModule("Sulfuron Harbinger")
	local bar, msg = text("Sulfuron Harbinger", "bar_darkMending"), text("Sulfuron Harbinger", "msg_darkMending")
	marks[1], marks[2] = PRIEST_A, PRIEST_B
	-- (the line in the chat comes first, in the same frame: seen in game)
	local function start(who)
		onScreen = nil
		m:DarkMending()
		m:UNIT_CASTEVENT(who, nil, "START", 19775, 2000)
		wow.eq(onScreen, nil, "the message waits for the caster")
		wow.advance(0.1)
	end
	start(PRIEST_A)
	wow.eq(shown(bar), STAR .. bar)
	wow.eq(onScreen, STAR .. msg)
	wow.advance(1)
	start(PRIEST_B)
	wow.eq(shown(bar), bar, "both cast")
	wow.eq(onScreen, msg)
	wow.advance(4)
	start(PRIEST_B)
	wow.eq(shown(bar), CIRCLE .. bar)
	m:UNIT_CASTEVENT(PRIEST_B, nil, "FAIL", 19775)
	start(PRIEST_A)
	wow.eq(shown(bar), STAR .. bar, "B was interrupted: A is alone")
	wow.advance(4)
	m:DarkMending() -- a cast seen by another raider only
	wow.eq(shown(bar), bar, "no mark of the priest before")
end)

wow.test("Dominate Mind: the Protector that casts", function()
	reset()
	local m = BigWigs:GetModule("Lucifron")
	local bar = text("Lucifron", "bar_mcCast")
	marks[1], marks[2] = PRIEST_A, PRIEST_B
	m:McCast()
	wow.eq(shown(bar), bar, "the log line first")
	m:UNIT_CASTEVENT(PRIEST_B, nil, "START", 20604, 2000)
	wow.eq(shown(bar), CIRCLE .. bar)
	wow.advance(0.1)
	wow.eq(onScreen, CIRCLE .. text("Lucifron", "msg_mcCast"))
	-- without SuperWoW: at once, as before
	local superwow = SUPERWOW_VERSION
	SUPERWOW_VERSION, onScreen = nil, nil
	m:McCast()
	SUPERWOW_VERSION = superwow
	wow.eq(onScreen, text("Lucifron", "msg_mcCast"))
end)

wow.test("Lava Surger: the one that charged", function()
	reset()
	local m = BigWigs:GetModule("Lava Surger")
	marks[2] = PRIEST_B
	m:Surge("Bob", string.gsub(PRIEST_B, "^0x", "0X"))
	wow.eq(onScreen, CIRCLE .. "Bob" .. text("Lava Surger", "msg_surge"))
end)

wow.test("the texts of the other modules get the mark of the right monster", function()
	local cases = {
		{ "The Bug Family", "bar_heal", "Princess Yauj", "Lord Kri" },
		{ "The Bug Family", "msg_heal", "Princess Yauj", "Vem" },
		{ "The Bug Family", "bar_panic", "Princess Yauj", "Lord Kri" },
		{ "The Bug Family", "bar_volley", "Lord Kri", "Princess Yauj" },
		{ "The Four Horsemen", "meteorbar", "Thane Korth'azz", "Sir Zeliek" },
		{ "The Four Horsemen", "wrathbar", "Sir Zeliek", "Lady Blaumeux" },
		{ "The Four Horsemen", "voidbar", "Lady Blaumeux", "Highlord Mograine" },
		{ "The Four Horsemen", "shieldwallbar", "Highlord Mograine", "Sir Zeliek", "Highlord Mograine" },
		{ "Thaddius", "bar_powerSurge", "Stalagg", "Feugen" },
		{ "Thaddius", "msg_powerSurge", "Stalagg", "Feugen", nil, "Power Surge on " },
		{ "Thaddius", "msg_manaBurn", "Feugen", "Stalagg" },
		{ "Solnius", "bar_isImmune", "Solnius", "Erennius" },
		{ "Solnius", "msg_hardModeOn", "Erennius", "Solnius" },
		{ "King", "bar_kingsfury", "King", "Queen" },
		{ "King", "bar_shieldbash", "Rook", "King" },
		{ "King", "bar_charmingpresence", "Queen", "King" },
		{ "King", "msg_queenCastingSubservience", "Queen", "King", "Bob" },
		{ "High Priest Thekal", "bar_heal", "Zealot Lor'Khan", "Zealot Zath" },
		{ "High Priest Thekal", "msg_heal", "Zealot Lor'Khan", "Zealot Zath" },
		{ "General Rajaxx", "bar_fear", "Captain Qeez", "Major Pakkon" },
		{ "General Rajaxx", "bar_shockwave", "Captain Xurrem", "Major Pakkon" },
		{ "General Rajaxx", "bar_shield", "Major Yeggeth", "Major Pakkon" },
		{ "General Rajaxx", "bar_slam", "Major Pakkon", "Colonel Zerran" },
		{ "General Rajaxx", "msg_enlarge", "Colonel Zerran", "Major Pakkon" },
		{ "General Rajaxx", "bar_thundercrash", "General Rajaxx", "Major Pakkon" },
	}
	for _, c in ipairs(cases) do
		local where = c[1] .. " " .. c[2]
		local m = BigWigs:GetModule(c[1])
		reset()
		BigWigsBars.db.profile.width = 600 -- the message texts are longer than a bar's
		world = { ["0xF130000001000001"] = { name = c[3] }, ["0xF130000001000002"] = { name = c[4] } }
		marks = { [8] = "0xF130000001000001", [7] = "0xF130000001000002" }
		local plain = text(c[1], c[2])
		if string.find(plain, "%s", 1, true) then plain = string.format(plain, c[5]) end
		local marked = SKULL .. plain
		if c[6] then marked = c[6] .. SKULL .. string.sub(plain, string.len(c[6]) + 1) end
		wow.advance(1.1)
		m:Bar(plain, 10, "spell_holy_heal")
		wow.eq(shown(plain), marked, where)
		m:Message(plain, "Attention", true)
		wow.eq(onScreen, marked, where)
	end
end)

wow.done()
