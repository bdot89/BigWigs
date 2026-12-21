-- From the addon folder:
--   wowtest . Raids/MC Raids/Naxxramas tools/tests/test_boss_icon_times.lua
-- The time left on the world icons of Baron Geddon, Grobbulus, Majordomo and Shazzrah, on a
-- simulated client: SuperWoW or not, DucielPerf with text (1.4), without (1.2), or missing.

----------------------------------------------------------------- the simulated world
local world, raid, tokens = {}, {}, {}
local superwow, iconVersion = true, 2
local ME = "0x0000000000000001"
world[ME] = { name = "Tester", player = true }
local BOMB, INJECTION, MAGIC, SHIELD, DEADEN = 20475, 28169, 20619, 21075, 19714
local TEXTURE = {
	[BOMB] = "Interface\\Icons\\INV_Enchant_EssenceAstralSmall",
	[INJECTION] = "Interface\\Icons\\Spell_Shadow_CallofBone",
	[MAGIC] = "Interface\\Icons\\Spell_Frost_FrostShock",
	[SHIELD] = "Interface\\Icons\\Spell_Shadow_AntiShadow",
	[DEADEN] = "Interface\\Icons\\Spell_Holy_SealOfSalvation",
}
local function guidFor(unit)
	if type(unit) ~= "string" then return nil end
	if string.sub(unit, 1, 2) == "0x" then return unit end
	unit = string.lower(unit)
	if unit == "player" then return ME end
	if tokens[unit] then return tokens[unit] end
	local _, _, n = string.find(unit, "^raid(%d+)$")
	return n and raid[tonumber(n)] or nil
end
local function U(unit)
	if type(unit) == "string" and string.sub(unit, 1, 2) == "0x" and not superwow then return nil end
	local u = world[guidFor(unit) or ""]
	return u and not u.away and u or nil
end
UnitName = function(unit) local u = U(unit); return u and u.name or nil end
UnitExists = function(unit)
	if not U(unit) then return nil end
	return 1, superwow and guidFor(unit) or nil
end
UnitIsDead = function(unit) local u = U(unit); return u and u.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitIsGhost = function() return nil end
UnitIsUnit = function(a, b) return guidFor(a) and guidFor(a) == guidFor(b) and 1 or nil end
UnitBuff = function(unit, i)
	local u = U(unit)
	local id = u and u.buffs and u.buffs[i]
	if id then return TEXTURE[id], 1, superwow and id or nil end
end
UnitDebuff = function(unit, i)
	local u = U(unit)
	local id = u and u.debuffs and u.debuffs[i]
	if id then return TEXTURE[id], 1, nil, superwow and id or nil end
end
UnitGUID, GetUnitField = nil, nil
GetNumRaidMembers = function() return table.getn(raid) end
GetNumPartyMembers = function() return 0 end
IsRaidLeader = function() return nil end
IsRaidOfficer = function() return nil end

----------------------------------------------------------------- the simulated DLL
local models, nextId = {}, 0
local TEXT = { "text", "topText", "bottomText", "textColor", "textSize", "textOutline", "countdown", "countdownTotal", "countdownDecimals", "clock" }
local function give(m, spec)
	for k, v in pairs(spec) do m[k] = v end
	if spec.countdown then m.countAt = GetTime() end
end
local DLL = {}
function DLL.DP_AttachIcon(spec, unit)
	local guid = guidFor(unit)
	local u = guid and world[guid]
	if not u or u.away or u.dead then return nil, "no unit" end
	nextId = nextId + 1
	models[nextId] = { guid = guid }
	give(models[nextId], spec)
	return nextId
end
local function dllFrame()
	for id, m in pairs(models) do
		local u = world[m.guid]
		if not u or u.away or u.dead then models[id] = nil end
	end
end
function DLL.DP_ModelExists(id) dllFrame(); return models[id] and 1 or nil end
function DLL.DP_RemoveModel(id) models[id] = nil; return 1 end
function DLL.DP_UpdateIcon(id, spec)
	if not models[id] then return nil, "no model" end
	give(models[id], spec)
	return 1
end
function DLL.DP_GetModelStats() return { iconVersion = iconVersion } end
function DLL.DP_ScanCreatures(out)
	local n = 0
	for guid, u in pairs(world) do
		if not u.player and not u.away then
			n = n + 1
			out[n] = out[n] or {}
			out[n].guid, out[n].name, out[n].dead = guid, u.name, u.dead or false
		end
	end
	return n
end
function DLL.DP_UnitTarget(unit)
	local u = world[guidFor(unit) or ""]
	return u and u.target or nil
end

----------------------------------------------------------------- helpers
local MODULES = { "Baron Geddon", "Grobbulus", "Majordomo Executus", "Shazzrah" }
for _, name in ipairs(MODULES) do
	local m = BigWigs:GetModule(name)
	for _, f in ipairs({ "Bar", "IntervalBar", "RemoveBar", "Message", "Sound", "WarningSign", "DrawArea" }) do m[f] = function() end end
	m.Sync = function(self, s)
		local _, _, sync, rest = string.find(s, "^(%S+)%s*(.*)$")
		self:BigWigs_RecvSync(sync, rest ~= "" and rest or nil, "Tester")
	end
end
local realActive = BigWigs.IsModuleActive
BigWigs.IsModuleActive = function() return true end
local geddon, grob = BigWigs:GetModule("Baron Geddon"), BigWigs:GetModule("Grobbulus")
local domo, shazz = BigWigs:GetModule("Majordomo Executus"), BigWigs:GetModule("Shazzrah")
local BOSS, SHAZZ = "0xF130002EE2000099", "0xF130002EE8000001"

local function reset(sw, version)
	BigWigsWorldIcons:HideAll()
	for _, name in ipairs(MODULES) do
		local m = BigWigs:GetModule(name)
		m:CancelAllScheduledEvents()
		m.db.profile.worldicons = true
	end
	wow.advance(40, 1) -- (the casts of the last test are forgotten)
	superwow, iconVersion = sw, version or 2
	SUPERWOW_VERSION, SetAutoloot = sw and "1.5" or nil, nil
	world, raid, tokens, models = {}, {}, {}, {}
	world[ME] = { name = "Tester", player = true }
	world[BOSS] = { name = "Boss" }
	-- (a new function each time: the version is read again)
	for name in pairs(DLL) do setglobal(name, DLL[name]) end
	DP_GetModelStats = function() return { iconVersion = iconVersion } end
end
local function wait(s) wow.advance(s, 0.05) end
local function player(n, name)
	local guid = string.format("0x00000000000000%02X", 16 + n)
	world[guid] = { name = name, player = true }
	raid[n] = guid
	return guid
end
local function mob(n, name, ...)
	local guid = string.format("0xF130002D8F0000%02X", n)
	world[guid] = { name = name, buffs = arg }
	return guid
end
local function icons(guid)
	dllFrame()
	local n, found = 0, nil
	for _, m in pairs(models) do if m.guid == guid then n, found = n + 1, m end end
	return n, found
end
local function left(m) return m.countdown and m.countdown - (GetTime() - m.countAt) end
local function shows(guid, seconds, total, name)
	local n, m = icons(guid)
	wow.eq(n, 1, "one icon")
	if seconds then
		local l = left(m)
		wow.ok(l and math.abs(l - seconds) < 0.11, "expected " .. seconds .. " s left, got " .. tostring(l))
		wow.eq(m.countdownTotal, total)
	else
		wow.ok(not m.countdown, "no time, got " .. tostring(m.countdown))
	end
	wow.eq(m.bottomText or nil, name)
end

----------------------------------------------------------------- Geddon, Grobbulus: a debuff on a player
local function debuffTests(m, label, id, total, aura, syncName)
	local sync = syncName .. m.revision
	local function line(name) m:Event(name .. " is afflicted by " .. aura .. ".") end
	local function fade(name) m:Event(aura .. " fades from " .. name .. ".") end
	local function other(name) m:BigWigs_RecvSync(sync, name, "Bert") end

	wow.test(label .. ": from the cast, the real time and the name; the line and a late sync change nothing", function()
		reset(true)
		local a = player(1, "Anna")
		m:UNIT_CASTEVENT(BOSS, a, "CAST", id, 0)
		wow.eq(icons(a), 0, "not before the debuff shows")
		wait(0.3)
		world[a].debuffs = { id }
		line("Anna")
		wait(0.3)
		shows(a, total - 0.6, total, "Anna")
		wait(4.4)
		other("Anna")
		shows(a, total - 5, total, "Anna")
		wait(total - 5 + 0.3)
		wow.eq(icons(a), 1, "at zero the icon stays, with the debuff")
		world[a].debuffs = {}
		wait(0.8)
		wow.eq(icons(a), 0, "gone with it")
	end)

	wow.test(label .. ": out of sight and back, a sync meanwhile: the time goes on", function()
		reset(true)
		local a = player(1, "Anna")
		world[a].debuffs = { id }
		m:UNIT_CASTEVENT(BOSS, a, "CAST", id, 0)
		wait(1)
		shows(a, total - 1, total, "Anna")
		world[a].away = true
		wait(2)
		wow.eq(icons(a), 0)
		other("Anna")
		wait(1)
		world[a].away = nil
		wait(1)
		shows(a, total - 5, total, "Anna")
	end)

	wow.test(label .. ": start unknown (SuperWoW saw no cast): the icon and the name, no time", function()
		reset(true)
		local a, b = player(1, "Anna"), player(2, "Bert")
		world[a].debuffs, world[b].debuffs = { id }, { id }
		other("Anna")
		line("Bert")
		wait(0.5)
		shows(a, nil, nil, "Anna"); shows(b, nil, nil, "Bert")
		fade("Anna")
		wow.eq(icons(a), 0); wow.eq(icons(b), 1)
	end)

	wow.test(label .. ": without SuperWoW, from your own combat log; a sync alone has no time", function()
		reset(false)
		local a, b = player(1, "Anna"), player(2, "Bert")
		world[a].debuffs, world[b].debuffs, world[ME].debuffs = { id }, { id }, { id }
		line("Anna")
		other("Bert")
		m:Event("You are afflicted by " .. aura .. ".")
		wait(3)
		shows(a, total - 3, total, "Anna"); shows(b, nil, nil, "Bert"); shows(ME, total - 3, total, "Tester")
		line("Anna")
		shows(a, total - 3, total, "Anna")
		fade("Anna"); fade("you")
		wow.eq(icons(a), 0); wow.eq(icons(ME), 0)
		line("Anna")
		shows(a, total, total, "Anna")
		line("Bert")
		shows(b, total, total, "Bert")
	end)

	wow.test(label .. ": again after the fade: from the start", function()
		reset(true)
		local a = player(1, "Anna")
		world[a].debuffs = { id }
		m:UNIT_CASTEVENT(BOSS, a, "CAST", id, 0)
		wait(3)
		fade("Anna")
		wow.eq(icons(a), 0)
		m:UNIT_CASTEVENT(BOSS, a, "CAST", id, 0)
		wait(0.5)
		shows(a, total - 0.5, total, "Anna")
	end)
end
debuffTests(geddon, "Geddon", BOMB, 8, "Living Bomb", "GeddonBomb")
debuffTests(grob, "Grobbulus", INJECTION, 10, "Mutating Injection", "GrobbulusInject")

----------------------------------------------------------------- Majordomo
wow.test("Majordomo: each shield from its own cast, over each add that has it", function()
	reset(true)
	local h1, h2, e1 = mob(1, "Flamewaker Healer"), mob(2, "Flamewaker Healer"), mob(3, "Flamewaker Elite")
	domo:UNIT_CASTEVENT(BOSS, BOSS, "CAST", MAGIC, 0)
	world[h1].buffs = { MAGIC }
	wait(3)
	shows(h1, 7, 10)
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	domo:UNIT_CASTEVENT(BOSS, BOSS, "CAST", SHIELD, 0)
	world[e1].buffs = { SHIELD }
	wait(1)
	shows(h1, 6, 10); shows(e1, 9, 10)
	wow.eq(icons(h2), 0)
	wait(6.5)
	wow.eq(icons(h1), 1, "past zero, still on: the icon stays")
	world[h1].buffs = {}
	wait(0.3)
	wow.eq(icons(h1), 0, "gone with the shield"); wow.eq(icons(e1), 1)
	wait(22)
	world[e1].buffs, world[h1].buffs = {}, { MAGIC }
	domo:UNIT_CASTEVENT(BOSS, BOSS, "CAST", MAGIC, 0)
	wait(1)
	shows(h1, 9, 10)
end)

wow.test("Majordomo: start unknown (no cast seen): no time", function()
	reset(true)
	local h1 = mob(1, "Flamewaker Healer", MAGIC)
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	wait(1)
	shows(h1)
	world[h1].buffs = {}
	wait(0.3)
	wow.eq(icons(h1), 0)
end)

wow.test("Majordomo without SuperWoW: from the first line here, none from a sync", function()
	reset(false)
	local a = player(1, "Anna")
	local h1 = mob(1, "Flamewaker Healer", MAGIC)
	tokens.raid1target, world[a].target = h1, h1
	domo:BigWigs_RecvSync("DomoAuraMagic" .. domo.revision, nil, "Bert")
	wait(1)
	shows(h1)
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	wait(2)
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	wait(0.3)
	shows(h1, 7.7, 10)
end)

----------------------------------------------------------------- Shazzrah
wow.test("Shazzrah: from the cast, renewed by the next one, off when purged", function()
	reset(true)
	world[SHAZZ] = { name = "Shazzrah", buffs = { DEADEN } }
	shazz:UNIT_CASTEVENT(SHAZZ, SHAZZ, "CAST", DEADEN, 0)
	shazz:Event("Shazzrah gains Deaden Magic.")
	wait(9)
	shows(SHAZZ, 21, 30)
	shazz:BigWigs_RecvSync("ShazzrahDeadenMagicOn" .. shazz.revision, nil, "Bert")
	shows(SHAZZ, 21, 30)
	shazz:UNIT_CASTEVENT(SHAZZ, SHAZZ, "CAST", DEADEN, 0)
	wait(1)
	shows(SHAZZ, 29, 30)
	world[SHAZZ].buffs = {}
	wait(0.8)
	wow.eq(icons(SHAZZ), 0)
end)

wow.test("Shazzrah out of sight: a sync does not lose the time", function()
	reset(true)
	world[SHAZZ] = { name = "Shazzrah", buffs = { DEADEN } }
	shazz:UNIT_CASTEVENT(SHAZZ, SHAZZ, "CAST", DEADEN, 0)
	wait(1)
	world[SHAZZ].away = true
	wait(1)
	shazz:BigWigs_RecvSync("ShazzrahDeadenMagicOn" .. shazz.revision, nil, "Bert")
	world[SHAZZ].away = nil
	wait(2)
	shows(SHAZZ, 26, 30)
end)

wow.test("Shazzrah: start unknown, or without SuperWoW: no time", function()
	for _, sw in ipairs({ true, false }) do
		reset(sw)
		world[SHAZZ] = { name = "Shazzrah", buffs = { DEADEN } }
		tokens.target = SHAZZ
		shazz:Event("Shazzrah gains Deaden Magic.")
		wait(0.5)
		shows(SHAZZ)
		shazz:Event("Deaden Magic fades from Shazzrah.")
		wow.eq(icons(SHAZZ), 0)
	end
end)

----------------------------------------------------------------- older DLL, none
local function playAll()
	local a, b = player(1, "Anna"), player(2, "Bert")
	world[a].debuffs, world[b].debuffs = { BOMB }, { INJECTION }
	world[SHAZZ] = { name = "Shazzrah", buffs = { DEADEN } }
	local h = mob(1, "Flamewaker Healer", MAGIC)
	tokens.raid1target, world[a].target = h, h
	tokens.target = SHAZZ
	geddon:UNIT_CASTEVENT(BOSS, a, "CAST", BOMB, 0)
	grob:UNIT_CASTEVENT(BOSS, b, "CAST", INJECTION, 0)
	shazz:UNIT_CASTEVENT(SHAZZ, SHAZZ, "CAST", DEADEN, 0)
	domo:UNIT_CASTEVENT(BOSS, BOSS, "CAST", MAGIC, 0)
	geddon:Event("Anna is afflicted by Living Bomb.")
	grob:Event("Bert is afflicted by Mutating Injection.")
	shazz:Event("Shazzrah gains Deaden Magic.")
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	wait(1)
	return { a, b, SHAZZ, h }
end
local function clearAll(units)
	for _, g in ipairs(units) do world[g].buffs, world[g].debuffs = {}, {} end
	-- (without SuperWoW a mob's auras can't be read by GUID: the combat log tells)
	if not superwow then shazz:Event("Deaden Magic fades from Shazzrah.") end
	wait(1.5)
	dllFrame()
	wow.eq(next(models), nil, "gone with the auras")
end
for _, sw in ipairs({ true, false }) do
	local label = sw and " (SuperWoW)" or " (no SuperWoW)"
	wow.test("DucielPerf without text: the four icons as before, no text field given" .. label, function()
		reset(sw, 1)
		local units = playAll()
		for i, g in ipairs(units) do
			local n, m = icons(g)
			wow.eq(n, 1, "icon " .. i)
			for _, k in ipairs(TEXT) do wow.eq(m[k], nil, k) end
		end
		clearAll(units)
	end)
	wow.test("no DucielPerf: nothing, no error" .. label, function()
		reset(sw)
		for name in pairs(DLL) do setglobal(name, nil) end
		clearAll(playAll())
	end)
end

reset(false)
BigWigs.IsModuleActive = realActive
