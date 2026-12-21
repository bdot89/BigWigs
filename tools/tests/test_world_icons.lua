-- From the addon folder:
--   wowtest . Raids/MC Raids/BWL Raids/Naxxramas tools/tests/test_world_icons.lua
-- World icons (Plugins/WorldIcons.lua) and the six modules that use them, on a simulated
-- client: with and without DucielPerf (missing, older, models off, refusing), with and
-- without SuperWoW.

----------------------------------------------------------------- the simulated world
local world = {}    -- GUID -> { name, buffs = { ids }, debuffs = { ids }, dead, away, player }
local tokens = {}   -- unit token -> GUID
local raid = {}     -- names' GUIDs, raid1..n
local superwow = true

local TEXTURE = {
	[20619] = "Interface\\Icons\\Spell_Frost_FrostShock",
	[21075] = "Interface\\Icons\\Spell_Shadow_AntiShadow",
	[19714] = "Interface\\Icons\\Spell_Holy_SealOfSalvation",
	[20475] = "Interface\\Icons\\INV_Enchant_EssenceAstralSmall",
	[28169] = "Interface\\Icons\\Spell_Shadow_CallofBone",
}
local function textureOf(id) return TEXTURE[id] or "Interface\\Icons\\Spell_Shadow_BlackPlague" end

local ME = "0x0000000000000001"
world[ME] = { name = "Tester", player = true }
local function guidFor(unit)
	if type(unit) ~= "string" then return nil end
	if string.sub(unit, 1, 2) == "0x" then return unit end
	unit = string.lower(unit)
	if tokens[unit] then return tokens[unit] end
	if unit == "player" then return ME end
	local _, _, n = string.find(unit, "^raid(%d+)$")
	if n then return raid[tonumber(n)] end
	return nil
end
-- a unit as the client's API sees it: a GUID is only a unit with SuperWoW
local function U(unit)
	if type(unit) == "string" and string.sub(unit, 1, 2) == "0x" and not superwow then return nil end
	local u = world[guidFor(unit) or ""]
	if u and not u.away then return u end
	-- (a raid member out of sight is still in the raid)
	if u and type(unit) == "string" and string.find(unit, "^raid%d+$") then return { name = u.name, player = true, far = true } end
	return nil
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
	if id then return textureOf(id), 1, superwow and id or nil end
end
UnitDebuff = function(unit, i)
	local u = U(unit)
	local id = u and u.debuffs and u.debuffs[i]
	if id then return textureOf(id), 1, nil, superwow and id or nil end
end
UnitGUID, GetUnitField = nil, nil
GetNumRaidMembers = function() return table.getn(raid) end
GetNumPartyMembers = function() return 0 end
IsRaidLeader = function() return nil end
IsRaidOfficer = function() return nil end
local marks = 0
SetRaidTarget = function() marks = marks + 1 end

----------------------------------------------------------------- the simulated DLL
local models, nextId, calls = {}, 0, {}
local refuse = nil -- reason DP_AttachIcon gives, when set
local DLL = {}
function DLL.DP_AttachIcon(spec, unit)
	if type(spec) ~= "table" or type(unit) ~= "string" then error("Usage: DP_AttachIcon(spec, unit)") end
	calls.attach = (calls.attach or 0) + 1
	if refuse then return nil, refuse end
	local guid = guidFor(unit)
	local u = guid and world[guid]
	if not u or u.away or (u.dead and spec.untilDeath) then return nil, "no unit" end
	nextId = nextId + 1
	local m = { guid = guid, icon = true }
	for k, v in pairs(spec) do m[k] = v end
	if m.duration and m.duration > 0 then m.ends = GetTime() + m.duration end
	models[nextId] = m
	return nextId
end
function DLL.DP_SpawnIcon() return nil, "no unit" end
-- what the DLL does by itself every frame
local function dllFrame()
	for id, m in pairs(models) do
		local u = world[m.guid or ""]
		if m.icon and (not u or u.away or (u.dead and m.untilDeath) or (m.ends and GetTime() >= m.ends)) then models[id] = nil end
	end
end
function DLL.DP_ModelExists(id) dllFrame(); return models[id] and 1 or nil end
function DLL.DP_RemoveModel(id) models[id] = nil; return 1 end
function DLL.DP_RemoveAllModels() error("other addons' models") end
function DLL.DP_UpdateIcon(id, spec)
	calls.update = (calls.update or 0) + 1
	local m = models[id]
	if not m then return nil, "no model" end
	for k, v in pairs(spec) do m[k] = v end
	m.ends = spec.duration and spec.duration > 0 and GetTime() + spec.duration or (spec.duration == nil and m.ends or nil)
	return 1
end
function DLL.DP_GetModelStats() return { models = 0, groundShapesFreed = 0, iconVersion = 1, icons = 0 } end
function DLL.DP_SpawnModel() nextId = nextId + 1; models[nextId] = { area = true }; return nextId end
function DLL.DP_ShapeModelPath() return "shape" end
function DLL.DP_AttachModel(id, unit) models[id].guid = guidFor(unit); return 1 end
function DLL.DP_ScanCreatures(out, range)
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
	local guid = guidFor(unit)
	return guid and world[guid] and world[guid].target or nil
end

local ALL = {}
for name in pairs(DLL) do ALL[name] = true end
-- which = nil: DucielPerf 1.2; else a function changing the globals after that
local function installDll(change)
	for name in pairs(ALL) do setglobal(name, DLL[name]) end
	if change then change() end
end

----------------------------------------------------------------- helpers
local bars, messages, errors = {}, {}, {}
local MODULES = { "Shazzrah", "Majordomo Executus", "Baron Geddon", "Grobbulus", "Nefarian", "Death Talon Wyrmguard" }
local realTrigger = {}
for _, name in ipairs(MODULES) do
	local m = BigWigs:GetModule(name)
	wow.ok(m, "module " .. name)
	m.Bar = function(self, text) bars[text] = true end
	m.IntervalBar = m.Bar
	m.ClickBar = m.Bar
	m.RemoveBar = function(self, text) bars[text] = nil end
	m.Message = function(self, text) messages[text] = true end
	m.Sound = function() end
	m.WarningSign = function() end
	m.Sync = function(self, s)
		local _, _, sync, rest = string.find(s, "^(%S+)%s*(.*)$")
		if rest == "" then rest = nil end
		self:BigWigs_RecvSync(sync, rest, "Tester")
	end
end
local realActive = BigWigs.IsModuleActive
BigWigs.IsModuleActive = function() return true end

local function count(filter)
	dllFrame()
	local n = 0
	for _, m in pairs(models) do if m.icon and (not filter or filter(m)) then n = n + 1 end end
	return n
end
local function on(guid, filter) return count(function(m) return m.guid == guid and (not filter or filter(m)) end) end
local function spell(id) return function(m) return m.spell == id end end

local function reset(sw)
	BigWigsWorldIcons:HideAll()
	BigWigsAreas:RemoveAll()
	for _, name in ipairs(MODULES) do BigWigs:GetModule(name):CancelAllScheduledEvents() end
	wow.advance(2, 0.1) -- (the creature list is shared for up to 0.9 s)
	superwow = sw
	SUPERWOW_VERSION = sw and "1.5" or nil
	world, tokens, raid, models, calls, refuse = {}, {}, {}, {}, {}, nil
	bars, messages, marks = {}, {}, 0
	world[ME] = { name = "Tester", player = true }
	installDll()
	for _, name in ipairs(MODULES) do BigWigs:GetModule(name).db.profile.worldicons = true end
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

----------------------------------------------------------------- the common function
local boss = BigWigs:GetModule("Baron Geddon")
local FIRE = { spell = 133 }

wow.test("shown on a player by name, updated, removed by key", function()
	reset(true)
	local a, b = player(1, "Anna"), player(2, "Bert")
	boss:WorldIcon("x", "Anna", FIRE)
	boss:WorldIcon("y", "Bert", FIRE)
	wow.eq(on(a), 1); wow.eq(on(b), 1)
	local id = next(models)
	boss:WorldIcon("x", "Anna", { spell = 116, size = 3 })
	wow.eq(on(a), 1, "same icon, not a second one")
	wow.eq(on(a, spell(116)), 1, "its look changed")
	wow.eq(calls.update, 1)
	boss:RemoveWorldIcon("x")
	wow.eq(on(a), 0); wow.eq(on(b), 1)
	boss:WorldIcon("y", "Anna", FIRE)
	wow.eq(on(a), 1, "same key, another player: it moves"); wow.eq(on(b), 0)
end)

wow.test("duration", function()
	reset(true)
	local a = player(1, "Anna")
	boss:WorldIcon("x", "Anna", FIRE, 3)
	wait(2); wow.eq(on(a), 1)
	boss:WorldIcon("x", "Anna", FIRE, 3)
	wait(2); wow.eq(on(a), 1, "asked again: the end moves")
	wait(1.5); wow.eq(on(a), 0)
end)

wow.test("out of range, then back: shown again, not after its end", function()
	for _, sw in ipairs({ true, false }) do
		reset(sw)
		local a = player(1, "Anna")
		boss:WorldIcon("x", "Anna", FIRE, 8)
		world[a].away = true
		wait(2); wow.eq(on(a), 0)
		world[a].away = nil
		wait(1); wow.eq(on(a), 1, "back")
		world[a].away = true
		wait(6)
		world[a].away = nil
		wait(1); wow.eq(on(a), 0, "over meanwhile")
	end
end)

wow.test("asked while out of sight: shown when in sight", function()
	reset(true)
	local a = player(1, "Anna")
	world[a].away = true
	boss:WorldIcon("x", "Anna", FIRE, 8)
	wait(1); wow.eq(count(), 0)
	world[a].away = nil
	wait(1); wow.eq(on(a), 1)
end)

-- (iconVersion 2, DucielPerf 1.4)
local TEXT = { "text", "topText", "bottomText", "textColor", "textSize", "textOutline", "countdown", "countdownTotal", "countdownDecimals", "clock" }
local function icon(guid)
	dllFrame()
	for _, m in pairs(models) do if m.icon and m.guid == guid then return m end end
end
wow.test("text and countdown: given, renewed, put back with the time left, taken away", function()
	reset(true)
	DP_GetModelStats = function() return { iconVersion = 2 } end
	local a = player(1, "Anna")
	local bomb = { spell = 20475, topText = "Bomb", bottomText = "Anna", countdown = true, textColor = { 1, 0, 0 } }
	boss:WorldIcon("bomb", "Anna", bomb, 8)
	local m = icon(a)
	wow.eq(m.topText, "Bomb"); wow.eq(m.bottomText, "Anna"); wow.eq(m.textColor[2], 0)
	wow.eq(m.countdown, 8); wow.eq(m.countdownTotal, 8); wow.eq(m.clock, true); wow.eq(m.countdownDecimals, -1)
	wow.advance(3, 0.05)
	boss:WorldIcon("bomb", "Anna", bomb, 8)
	wow.eq(count(), 1); wow.eq(icon(a).countdown, 8, "again: from the start")
	wow.advance(2, 0.05)
	world[a].away = true
	wow.advance(1, 0.05)
	wow.eq(count(), 0)
	world[a].away = nil
	wow.advance(1, 0.05)
	m = icon(a)
	wow.ok(m and m.countdown > 4 and m.countdown < 5.1, "about 5 s left: " .. tostring(m and m.countdown))
	wow.eq(m.countdownTotal, 8)
	boss:WorldIcon("bomb", "Anna", { spell = 20475, text = 3 }, 8)
	m = icon(a)
	wow.eq(m.text, 3); wow.eq(m.countdown, false); wow.eq(m.topText, false); wow.eq(m.bottomText, false); wow.eq(m.textColor[2], 1)
	boss:WorldIcon("bomb", "Anna", { spell = 20475 }, 8)
	wow.eq(icon(a).text, false, "no text any more")
	boss:RemoveWorldIcon("bomb")
	boss:WorldIcon("bomb", "Anna", { spell = 20475, countdown = 3 }, 8)
	wow.eq(icon(a).countdown, 3)
	boss:RemoveWorldIcon("bomb")
	boss:WorldIcon("bomb", "Anna", { spell = 20475 }, 8)
	for _, k in ipairs(TEXT) do wow.eq(icon(a)[k], nil, k) end
	boss:RemoveWorldIcons()
end)

wow.test("time left on tracked auras of named mobs (spec.timing)", function()
	reset(true)
	DP_GetModelStats = function() return { iconVersion = 2 } end
	local a = mob(1, "Flamewaker Elite", 20619)
	local ends = GetTime() + 10
	boss:TrackAuraIcons("t", { names = { ["Flamewaker Elite"] = true }, auras = { { spell = 20619, icon = { spell = 20619 } } },
	                        timing = function(aura, guid) wow.eq(aura.spell, 20619); wow.eq(guid, a); return ends, 12, "Anna" end })
	wait(1) -- (the creature list is shared for up to 0.9 s)
	local m = icon(a)
	wow.ok(m and m.countdown and m.countdown > 8.9 and m.countdown < 10, tostring(m and m.countdown)); wow.eq(m.countdownTotal, 12); wow.eq(m.bottomText, "Anna")
	boss:RemoveWorldIcons()
end)

wow.test("an older DLL (iconVersion 1): no text field given", function()
	reset(true)
	local a = player(1, "Anna")
	boss:WorldIcon("bomb", "Anna", { spell = 20475, topText = "Bomb", countdown = true }, 8)
	wow.eq(count(), 1)
	for _, k in ipairs(TEXT) do wow.eq(icon(a)[k], nil, k) end
	boss:RemoveWorldIcons()
end)

wow.test("the raid order changes: the icon stays on the player (no SuperWoW)", function()
	reset(false)
	local a, b = player(1, "Anna"), player(2, "Bert")
	boss:WorldIcon("x", "Anna", FIRE, 20)
	raid[1], raid[2] = b, a
	world[a].away = true
	wait(1)
	world[a].away = nil
	wait(1)
	wow.eq(on(a), 1); wow.eq(on(b), 0)
end)

wow.test("death removes it, it does not come back on the corpse", function()
	for _, sw in ipairs({ true, false }) do
		reset(sw)
		local a = player(1, "Anna")
		boss:WorldIcon("x", "Anna", FIRE, 8)
		world[a].dead = true
		wait(2); wow.eq(on(a), 0)
	end
end)

wow.test("the fight ends (wipe, module off): only this module's icons go", function()
	reset(true)
	local a = player(1, "Anna")
	models[9999] = { icon = true, guid = a } -- another addon's
	boss:WorldIcon("x", "Anna", FIRE)
	BigWigs:GetModule("Grobbulus"):WorldIcon("x", "Anna", FIRE)
	wow.eq(on(a), 3)
	boss:Disengage()
	wow.eq(on(a), 2)
	wait(1); wow.eq(on(a), 2, "not put back")
	BigWigs:GetModule("Grobbulus"):Disengage()
	wow.eq(on(a), 1, "the other addon's stays")
end)

wow.test("module option, plugin option", function()
	reset(true)
	local a = player(1, "Anna")
	boss:WorldIcon("x", "Anna", FIRE)
	boss.db.profile.worldicons = false
	wait(0.5); wow.eq(on(a), 0, "turned off while shown")
	boss:WorldIcon("x", "Anna", FIRE)
	wow.eq(on(a), 0)
	boss.db.profile.worldicons = true
	BigWigsWorldIcons.db.profile.show = false
	boss:WorldIcon("x", "Anna", FIRE)
	wow.eq(on(a), 0)
	wow.eq(boss:CanShowWorldIcons(), false)
	BigWigsWorldIcons.db.profile.show = true
	wow.eq(boss:CanShowWorldIcons(), true)
	BigWigsWorldIcons:Test()
	wow.eq(on(ME), 1, "test icon over yourself")
	wait(8.5); wow.eq(on(ME), 0)
end)

----------------------------------------------------------------- Majordomo
local domo = BigWigs:GetModule("Majordomo Executus")
local DOMO = "0xF130002EE2000099"

wow.test("Majordomo, SuperWoW: the cast gives him as target; only the add with the buff", function()
	reset(true)
	world[DOMO] = { name = "Majordomo Executus" }
	local h1, h2 = mob(1, "Flamewaker Healer"), mob(2, "Flamewaker Healer")
	local e1 = mob(3, "Flamewaker Elite")
	domo:UNIT_CASTEVENT(DOMO, DOMO, "CAST", 20619, 0)
	wait(0.3); wow.eq(count(), 0, "nobody has it yet")
	world[h2].buffs = { 20619 }
	world[e1].buffs = { 21075 }
	wait(0.3)
	wow.eq(on(h1), 0, "same name, no buff: nothing")
	wow.eq(on(h2, spell(20619)), 1); wow.eq(on(h2), 1)
	wow.eq(on(e1, spell(21075)), 1); wow.eq(on(e1), 1)
	world[h2].buffs = {}
	wait(0.3)
	wow.eq(on(h2), 0, "buff gone"); wow.eq(on(e1), 1)
	world[e1].dead = true
	wait(0.3); wow.eq(count(), 0, "dead")
end)

wow.test("Majordomo: out of range then back while it lasts; both buffs side by side", function()
	reset(true)
	local h1 = mob(1, "Flamewaker Healer", 20619)
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	wait(0.3); wow.eq(on(h1), 1)
	world[h1].away = true
	wait(1.5); wow.eq(on(h1), 0)
	world[h1].away = nil
	wait(1.3); wow.eq(on(h1), 1)
	world[h1].buffs = { 20619, 21075 }
	wait(0.3); wow.eq(on(h1), 2)
	local heights = {}
	for _, m in pairs(models) do heights[m.spell] = m.height end
	wow.ok(heights[21075] - heights[20619] >= 1.5, "one above the other")
	world[h1].buffs = { 21075 }
	wait(0.3); wow.eq(on(h1), 1)
	for _, m in pairs(models) do wow.eq(m.height, 0.25, "back down") end
end)

wow.test("Majordomo: nothing long after the cast; wipe", function()
	reset(true)
	local h1 = mob(1, "Flamewaker Healer")
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	wait(12)
	world[h1].buffs = { 20619 }
	wait(1); wow.eq(count(), 0)
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	wait(0.3); wow.eq(count(), 1)
	domo:Disengage()
	wow.eq(count(), 0)
	wait(1); wow.eq(count(), 0)
end)

wow.test("Majordomo without SuperWoW: the adds someone targets, by their buffs", function()
	reset(false)
	local a, b = player(1, "Anna"), player(2, "Bert")
	local h1, h2, h3 = mob(1, "Flamewaker Healer"), mob(2, "Flamewaker Healer", 20619), mob(3, "Flamewaker Healer", 20619)
	tokens.raid1target, world[a].target = h1, h1
	tokens.raid2target, world[b].target = h2, h2
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	wait(0.3)
	wow.eq(on(h1), 0); wow.eq(on(h2), 1)
	wow.eq(on(h3), 0, "nobody targets it: not certain, nothing")
	tokens.raid2target, world[b].target = h1, h1
	wait(1.5)
	wow.eq(count(), 0, "nobody can tell any more")
end)

----------------------------------------------------------------- Wyrmguards
local guard = BigWigs:GetModule("Death Talon Wyrmguard")
local function tex(part) return function(m) return m.texture and string.find(m.texture, part) and true or false end end

wow.test("Wyrmguards: each its own school, change, death, reboot", function()
	reset(true)
	local g1, g2, g3 = mob(1, "Death Talon Wyrmguard", 22277), mob(2, "Death Talon Wyrmguard", 22283, 22278), mob(3, "Death Talon Wyrmguard")
	local o1 = mob(4, "Death Talon Overseer", 22281)
	local other = mob(5, "Death Talon Captain", 22280)
	guard:StartVulnScan()
	wait(0.3)
	wow.eq(on(g1, tex("Spell_Fire_")), 1); wow.eq(on(g1), 1)
	wow.eq(on(g2, tex("Spell_Frost_")), 1); wow.eq(on(g2), 1)
	wow.eq(on(g3), 0, "no shield read: nothing")
	wow.eq(on(o1, tex("StarFall")), 1)
	wow.eq(on(other), 0)
	world[g1].buffs = { 22280 }
	wait(0.3)
	wow.eq(on(g1, tex("Spell_Nature_")), 1, "vulnerability changed"); wow.eq(on(g1), 1)
	world[g2].dead = true
	wait(0.3); wow.eq(on(g2), 0); wow.eq(on(g1), 1)
	guard:Disengage()
	wow.eq(count(), 0)
	guard:OnSetup()
	wait(1); wow.eq(on(g1), 1, "found again after the reboot")
end)

wow.test("Wyrmguards without SuperWoW: five shields, one texture: nothing; the bars guess as before", function()
	reset(false)
	local g1 = mob(1, "Death Talon Wyrmguard", 22277)
	tokens.target = g1
	guard:OnEngage()
	wait(1)
	guard:PlayerDamageEvents("Your Fireball hits Death Talon Wyrmguard for 2000 Fire damage.")
	wait(1)
	wow.eq(count(), 0)
	wow.ok(next(bars), "vulnerability bar")
end)

wow.test("Wyrmguards with nampower alone: the aura field gives the school", function()
	reset(false)
	local g1 = mob(1, "Death Talon Wyrmguard", 22279)
	GetUnitField = function(unit, field)
		local u = world[guidFor(unit) or ""]
		return u and field == "aura" and (u.buffs or {}) or nil
	end
	guard:StartVulnScan()
	wait(0.3)
	GetUnitField = nil
	wow.eq(on(g1, tex("Spell_Shadow_AntiShadow")), 1)
end)

----------------------------------------------------------------- Shazzrah
local shazz = BigWigs:GetModule("Shazzrah")
local SHAZZ = "0xF130002EE8000001"

wow.test("Shazzrah: on at the cast once the buff shows, off when purged", function()
	reset(true)
	world[SHAZZ] = { name = "Shazzrah" }
	shazz:UNIT_CASTEVENT(SHAZZ, SHAZZ, "START", 19714, 1000)
	shazz:UNIT_CASTEVENT(SHAZZ, SHAZZ, "CAST", 19714, 0)
	wow.eq(count(), 0, "the buff isn't seen yet")
	world[SHAZZ].buffs = { 19714 }
	wait(0.3); wow.eq(on(SHAZZ, spell(19714)), 1)
	shazz:Event("Shazzrah gains Deaden Magic.")
	wait(0.3); wow.eq(on(SHAZZ), 1, "cast and combat log: one icon")
	world[SHAZZ].buffs = {}
	wait(0.8); wow.eq(count(), 0, "purged")
end)

wow.test("Shazzrah without SuperWoW: combat log and name; fade line; death", function()
	reset(false)
	world[SHAZZ] = { name = "Shazzrah", buffs = { 19714 } }
	shazz:Event("Shazzrah gains Deaden Magic.")
	wait(0.3); wow.eq(on(SHAZZ), 1)
	shazz:Event("Deaden Magic fades from Shazzrah.")
	wow.eq(count(), 0)
	shazz:Event("Shazzrah gains Deaden Magic.")
	wait(0.3); wow.eq(on(SHAZZ), 1)
	world[SHAZZ].dead = true
	wait(1); wow.eq(count(), 0)
end)

wow.test("Shazzrah: off by default for a class that can't remove it (the tester is a warrior)", function()
	wow.eq(shazz.defaultDB.worldicons, false)
end)

----------------------------------------------------------------- Geddon, Grobbulus
wow.test("Geddon: on the bomb, off at the fade, also with the bomb alert off", function()
	for _, sw in ipairs({ true, false }) do
		reset(sw)
		local a = player(1, "Anna")
		boss.db.profile.bomb = false
		world[a].debuffs = { 20475 }
		boss:Event("Anna is afflicted by Living Bomb.")
		wait(0.5); wow.eq(on(a, spell(20475)), 1)
		boss:Event("Living Bomb fades from Anna.")
		wow.eq(on(a), 0)
		boss.db.profile.bomb = true
		boss:Event("You are afflicted by Living Bomb.")
		wow.eq(on(ME), 1, "on yourself")
		wow.ok(bars["Tester Bomb!"])
		boss:Event("Living Bomb fades from you.")
		wow.eq(on(ME), 0)
	end
end)

wow.test("Geddon: a resisted cast shows nothing; the debuff gone without a line", function()
	reset(true)
	local a = player(1, "Anna")
	boss:UNIT_CASTEVENT("0xF130002EE0000001", a, "CAST", 20475, 0)
	wait(3); wow.eq(calls.attach, nil, "never shown")
	world[a].debuffs = { 20475 }
	boss:UNIT_CASTEVENT("0xF130002EE0000001", a, "CAST", 20475, 0)
	wait(0.3); wow.eq(on(a), 1)
	world[a].debuffs = {}
	wait(0.8); wow.eq(on(a), 0)
end)

local grob = BigWigs:GetModule("Grobbulus")
wow.test("Grobbulus: several players at once, fade of one, death of another, wipe", function()
	for _, sw in ipairs({ true, false }) do
		reset(sw)
		local a, b, c = player(1, "Anna"), player(2, "Bert"), player(3, "Cleo")
		for _, g in ipairs({ a, b, c }) do world[g].debuffs = { 28169 } end
		grob:Event("Anna is afflicted by Mutating Injection.")
		grob:Event("Bert is afflicted by Mutating Injection.")
		grob:Event("Cleo is afflicted by Mutating Injection.")
		wait(0.5)
		wow.eq(on(a), 1); wow.eq(on(b), 1); wow.eq(on(c), 1)
		grob:Event("Mutating Injection fades from Bert.")
		wow.eq(on(b), 0); wow.eq(count(), 2)
		world[a].dead = true
		wait(1); wow.eq(on(a), 0); wow.eq(on(c), 1)
		grob:Disengage()
		wow.eq(on(c), 1, "a debuff on a player outlives the fight")
		wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Mutating Injection fades from Cleo.")
		wow.eq(count(), 0)
	end
end)

----------------------------------------------------------------- Nefarian
local nef = BigWigs:GetModule("Nefarian")
local function shamanCall()
	nef:CHAT_MSG_MONSTER_YELL(AceLibrary("AceLocale-2.2"):new("BigWigsNefarian")["trigger_classCall_Shaman"])
end

wow.test("Nefarian: an icon per Corrupted Totem, not lead, marks and class call alerts off", function()
	for _, sw in ipairs({ true, false }) do
		reset(sw)
		nef.db.profile.totemmarks, nef.db.profile.classcall = false, false
		local fire, fire2 = mob(1, "Corrupted Fire Nova Totem V"), mob(2, "Corrupted Fire Nova Totem V")
		local heal, wind = mob(3, "Corrupted Healing Stream Totem V"), mob(4, "Corrupted Windfury Totem III")
		local stone, odd = mob(5, "Corrupted Stoneskin Totem VI"), mob(6, "Corrupted Strange Totem")
		mob(7, "Corrupted Red Whelp"); mob(8, "Fire Nova Totem V"); mob(11, "Corrupted Totem")
		wait(1); wow.eq(count(), 0, "no call, no icon")
		shamanCall()
		wait(0.5)
		wow.eq(on(fire, spell(1535)), 1); wow.eq(on(fire2, spell(1535)), 1)
		wow.eq(on(heal, spell(5394)), 1); wow.eq(on(wind, spell(8512)), 1)
		wow.eq(on(stone, spell(8071)), 1)
		wow.eq(on(odd, tex("spell_totem_wardofdraining")), 1, "unknown kind: the totem icon")
		wow.eq(count(), 6, "no whelp, no shaman's own totem, not the invisible Corrupted Totem")
		for _, m in pairs(models) do wow.eq(m.onTop, true) end
		wow.eq(marks, 0)
		world[fire].dead = true
		wait(0.5); wow.eq(on(fire), 0); wow.eq(count(), 5)
		wait(2); wow.eq(on(fire), 0, "not on the corpse")
		world[heal] = nil
		world[wind].away = true
		wait(0.5); wow.eq(count(), 3)
		world[wind].away = nil
		local new = mob(9, "Corrupted Windfury Totem III")
		wait(0.5); wow.eq(on(wind), 1, "back in range"); wow.eq(on(new), 1, "next set")
		wait(32)
		wow.eq(on(new), 1, "still alive after the call: still shown")
		mob(10, "Corrupted Windfury Totem III")
		wait(1); wow.eq(count(), 5, "no new one after the call")
		nef:Disengage()
		wow.eq(count(), 0)
		nef.db.profile.totemmarks, nef.db.profile.classcall = true, true
	end
end)

----------------------------------------------------------------- DLL missing or not the right one
-- Every module's mechanic, in a world where each should show an icon. The bars, messages
-- and areas must be the same whatever the DLL.
local function playAll()
	local a = player(1, "Anna")
	world[a].debuffs = { 20475, 28169 }
	world[SHAZZ] = { name = "Shazzrah", buffs = { 19714 } }
	mob(1, "Flamewaker Healer", 20619)
	mob(2, "Corrupted Fire Nova Totem V")
	mob(3, "Death Talon Wyrmguard", 22277)
	boss:WorldIcon("direct", "player", FIRE, 5)
	boss:UNIT_CASTEVENT(DOMO, a, "CAST", 20475, 0)
	boss:Event("Anna is afflicted by Living Bomb.")
	grob:UNIT_CASTEVENT(DOMO, a, "CAST", 28169, 0)
	grob:Event("Anna is afflicted by Mutating Injection.")
	shazz:UNIT_CASTEVENT(SHAZZ, SHAZZ, "CAST", 19714, 0)
	shazz:Event("Shazzrah gains Deaden Magic.")
	domo:UNIT_CASTEVENT(DOMO, DOMO, "CAST", 20619, 0)
	domo:Event("Flamewaker Healer gains Magic Reflection.")
	nef.db.profile.totemmarks = true
	shamanCall()
	guard:StartVulnScan()
	guard:VulnScan()
	wait(3)
	local areas = 0
	for _, m in pairs(models) do if m.area then areas = areas + 1 end end
	local seen = {}
	for text in pairs(bars) do table.insert(seen, text) end
	for text in pairs(messages) do table.insert(seen, "msg " .. text) end
	table.sort(seen)
	local shown = count()
	boss:Event("Living Bomb fades from Anna.")
	grob:Event("Mutating Injection fades from Anna.")
	shazz:Event("Deaden Magic fades from Shazzrah.")
	BigWigsWorldIcons:Test()
	BigWigsWorldIcons:HideOwner(BigWigsWorldIcons)
	for _, name in ipairs(MODULES) do
		local m = BigWigs:GetModule(name)
		m:RemoveWorldIcons()
		m:Disengage()
	end
	wait(1)
	return table.concat(seen, ", "), areas, shown
end
local function gone(...) local names = arg; return function() for i = 1, table.getn(names) do setglobal(names[i], nil) end end end
local function without(field) return function()
	DP_GetModelStats = function() local s = DLL.DP_GetModelStats(); s[field] = nil; return s end
end end

local cases = {
	{ "DLL missing", function() for name in pairs(ALL) do setglobal(name, nil) end end, noAreas = true },
	{ "older DLL: the other DP_ functions, no icon functions nor iconVersion",
		function() gone("DP_AttachIcon", "DP_SpawnIcon", "DP_UpdateIcon")(); without("iconVersion")() end },
	{ "icon functions without iconVersion", without("iconVersion") },
	{ "DP_GetModelStats missing", gone("DP_GetModelStats") },
	{ "DP_GetModelStats returns nil", function() DP_GetModelStats = function() return nil end end },
	{ "DP_GetModelStats errors", function() DP_GetModelStats = function() error("no") end end },
	{ "DP_ModelExists missing", gone("DP_ModelExists") },
	{ "models module off: none of its functions", function()
		for name in pairs(ALL) do setglobal(name, nil) end
		DP_UnitTarget = DLL.DP_UnitTarget
	end, noAreas = true },
	{ "every spawn refused: nil, \"not in game\"", function() refuse = "not in game" end },
	{ "every spawn refused: nil, \"addon cap\"", function() refuse = "addon cap" end },
	{ "nil, \"no texture\"", function() refuse = "no texture" end },
	{ "nil, \"no unit\"", function() refuse = "no unit" end },
	{ "DP_AttachIcon errors", function() DP_AttachIcon = function() error("Usage") end end },
	{ "DP_UpdateIcon and DP_RemoveModel refuse", function()
		DP_UpdateIcon = function() return nil, "no model" end
		DP_RemoveModel = function(id) models[id] = nil; return nil, "no model" end
	end, icons = true },
}
for _, sw in ipairs({ true, false }) do
	local label = sw and " (SuperWoW)" or " (no SuperWoW)"
	local reference, refAreas
	wow.test("DucielPerf 1.2: the reference" .. label, function()
		reset(sw)
		local shown
		reference, refAreas, shown = playAll()
		wow.ok(string.len(reference) > 50, reference)
		wow.ok(refAreas > 0, "areas drawn")
		wow.ok(shown >= (sw and 7 or 5), "icons: " .. shown)
		wow.eq(count(), 0, "none left")
	end)
	for _, case in ipairs(cases) do
		wow.test(case[1] .. label, function()
			reset(sw)
			case[2]()
			local seen, areas, shown = playAll() -- (an error here fails the test)
			wow.eq(seen, reference, "same bars and messages")
			if not case.noAreas then wow.eq(areas, refAreas, "same areas") end
			if not case.icons then wow.eq(shown, 0, "no icon") end
			wow.eq(count(), 0, "none left")
		end)
	end
end

reset(false)
BigWigs.IsModuleActive = realActive
