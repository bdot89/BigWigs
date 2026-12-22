-- From the addon folder:
--   wowtest . Raids/MC Raids/BWL tools/tests/test_taunt_icons.lua
-- Taunt icons (Plugins/TauntIcons.lua) over the hostile trackings of Plugins/WorldIcons.lua,
-- on a simulated client: with and without SuperWoW, with and without DucielPerf.

----------------------------------------------------------------- the simulated world
local world = {}    -- GUID -> { name, debuffs = { ids }, dead, away, player, friendly }
local tokens = {}   -- unit token -> GUID
local raid = {}     -- raid1..n GUIDs
local superwow = true
local reads = 0     -- UnitDebuff calls

local TEXTURE = {
	[355] = "Interface\\Icons\\Spell_Nature_Reincarnation",
	[694] = "Interface\\Icons\\Ability_Warrior_PunishingBlow",
	[1161] = "Interface\\Icons\\Ability_BullRush",
	[5209] = "Interface\\Icons\\Ability_Druid_ChallangingRoar",
	[12323] = "Interface\\Icons\\Ability_Druid_ChallangingRoar", -- Piercing Howl: the same texture
	[4507] = "Interface\\Icons\\Spell_Shadow_Teleport",
	[19451] = "Interface\\Icons\\Ability_Druid_ChallangingRoar", -- Frenzy, a buff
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
local function U(unit)
	if type(unit) == "string" and string.sub(unit, 1, 2) == "0x" and not superwow then return nil end
	local u = world[guidFor(unit) or ""]
	if u and not u.away then return u end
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
UnitCanAttack = function(a, b) local u = U(b); return u and not u.player and not u.friendly and 1 or nil end
UnitBuff = function(unit, i)
	local u = U(unit)
	local id = u and u.buffs and u.buffs[i]
	if id then return textureOf(id), 1, superwow and id or nil end
end
UnitDebuff = function(unit, i)
	reads = reads + 1
	local u = U(unit)
	local id = u and u.debuffs and u.debuffs[i]
	if id then return textureOf(id), 1, nil, superwow and id or nil end
end
UnitGUID, GetUnitField = nil, nil
GetNumRaidMembers = function() return table.getn(raid) end
GetNumPartyMembers = function() return 0 end

----------------------------------------------------------------- the simulated DLL
local models, nextId = {}, 0
local iconVersion = 1 -- 2: text and countdown
local badText = nil   -- a text field given to a DLL without text
local TEXT = { "text", "topText", "bottomText", "textColor", "textSize", "textOutline", "countdown", "countdownTotal", "countdownDecimals", "clock" }
-- (the fields given replace the old ones, the others stay; a countdown starts when given)
local function give(m, spec)
	for k, v in pairs(spec) do m[k] = v end
	if spec.countdown then m.countAt = GetTime() end
	if iconVersion < 2 then
		for _, k in ipairs(TEXT) do if spec[k] ~= nil then badText = k end end
	end
end
local DLL = {}
function DLL.DP_AttachIcon(spec, unit)
	if type(spec) ~= "table" or type(unit) ~= "string" then error("Usage: DP_AttachIcon(spec, unit)") end
	local guid = guidFor(unit)
	local u = guid and world[guid]
	if not u or u.away or (u.dead and spec.untilDeath) then return nil, "no unit" end
	nextId = nextId + 1
	local m = { guid = guid }
	give(m, spec)
	models[nextId] = m
	return nextId
end
local function dllFrame()
	for id, m in pairs(models) do
		local u = world[m.guid or ""]
		if not u or u.away or (u.dead and m.untilDeath) then models[id] = nil end
	end
end
function DLL.DP_ModelExists(id) dllFrame(); return models[id] and 1 or nil end
function DLL.DP_RemoveModel(id) models[id] = nil; return 1 end
function DLL.DP_UpdateIcon(id, spec)
	local m = models[id]
	if not m then return nil, "no model" end
	give(m, spec)
	return 1
end
function DLL.DP_GetModelStats() return { models = 0, iconVersion = iconVersion, icons = 0 } end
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

----------------------------------------------------------------- helpers
local T = BigWigsTauntIcons
wow.ok(T, "the plugin is loaded")
wow.ok(BigWigsWorldIcons.WatchAuraMobs, "hostile trackings")

local function icons(guid)
	dllFrame()
	local list = {}
	for _, m in pairs(models) do
		if not guid or m.guid == guid then table.insert(list, m) end
	end
	return list
end
local function on(guid) return table.getn(icons(guid)) end
local function spellOn(guid) local m = icons(guid)[1]; return m and m.spell end

-- the time the DLL shows on the icon of this mob, nil for none
local function left(guid)
	local m = icons(guid)[1]
	local t = m and m.countdown and m.countdown - (GetTime() - m.countAt) or 0
	return t > 0 and t or nil
end
local function near(got, want, label)
	wow.ok(got and math.abs(got - want) < 0.03, (label or "time left") .. ": " .. tostring(got) .. ", expected " .. want)
end

local cvarAuras, api -- nampower's aura events on; ClassicAPI's auras by GUID
local function reset(sw)
	iconVersion, badText, cvarAuras, api = 1, nil, false, {}
	GetNampowerVersion, C_UnitAuras = nil, nil
	BigWigsWorldIcons:HideAll()
	wow.advance(2, 0.1) -- (the creature list is shared for up to 0.9 s)
	superwow = sw
	SUPERWOW_VERSION = sw and "1.5" or nil
	world, tokens, raid, models = {}, {}, {}, {}
	world[ME] = { name = "Tester", player = true }
	for name in pairs(ALL) do setglobal(name, DLL[name]) end
	BigWigsWorldIcons.db.profile.show = true
	T.db.profile.show, T.db.profile.single, T.db.profile.aoe, T.db.profile.dummy = true, true, true, true
	T:Refresh(true)
	reads = 0
end
local function wait(s) wow.advance(s, 0.05) end
local function mob(n, name, ...)
	local guid = string.format("0xF130002D8F0000%02X", n)
	world[guid] = { name = name, debuffs = arg }
	return guid
end
local function player(n, name)
	local guid = string.format("0x00000000000000%02X", 16 + n)
	world[guid] = { name = name, player = true }
	raid[n] = guid
	return guid
end
local function cast(target, spell) wow.fire("UNIT_CASTEVENT", ME, target or "", "CAST", spell, 0) end
local function line(mobName, spell) wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", mobName .. " is afflicted by " .. spell .. ".") end

----------------------------------------------------------------- SuperWoW
wow.test("single-target taunt: the icon on that mob only, among mobs of the same name", function()
	reset(true)
	local a, b, c = mob(1, "Blackwing Taskmaster"), mob(2, "Blackwing Taskmaster"), mob(3, "Blackwing Taskmaster")
	cast(b, 355)
	wait(0.3)
	wow.eq(on(), 0, "the cast alone shows nothing")
	world[b].debuffs = { 11597, 355 }
	wait(0.3)
	wow.eq(on(b), 1, "the aura is seen")
	wow.eq(spellOn(b), 355)
	wow.eq(on(a) + on(c), 0)
	world[b].debuffs = { 11597 }
	wait(0.3)
	wow.eq(on(), 0, "the aura went")
end)

wow.test("resisted or immune: nothing, and the watch ends", function()
	reset(true)
	local a = mob(1, "Razorgore the Untamed")
	cast(a, 355)
	wait(5)
	wow.eq(on(), 0)
	reads = 0
	wait(2)
	wow.eq(reads, 0, "nothing is read any more")
end)

wow.test("the icon lasts as long as the aura, even past the watch", function()
	reset(true)
	local a = mob(1, "Death Talon Overseer", 694)
	cast(a, 694)
	wait(0.3)
	wow.eq(spellOn(a), 694)
	wait(5.5) -- Mocking Blow: 6 s; the watch (7.5 s) has ended, the aura is still there
	wow.eq(on(a), 1)
	wait(3)
	wow.eq(on(a), 1, "an icon keeps its mob read")
	world[a].debuffs = {}
	wait(0.3)
	wow.eq(on(), 0)
end)

wow.test("death removes it, nothing on the corpse", function()
	reset(true)
	local a = mob(1, "Blackwing Mage", 355)
	cast(a, 355)
	wait(0.3)
	wow.eq(on(a), 1)
	world[a].dead = true
	wait(0.3)
	wow.eq(on(), 0)
	cast(a, 355)
	wait(0.5)
	wow.eq(on(), 0)
end)

wow.test("AoE taunt: every hostile mob that carries it, not the others", function()
	reset(true)
	local a, b, c = mob(1, "Death Talon Hatcher", 1161), mob(2, "Blackwing Guardsman", 1161), mob(3, "Death Talon Hatcher")
	local critter = mob(4, "Rat", 1161)
	world[critter].friendly = true
	cast(nil, 1161)
	wait(0.3)
	wow.eq(spellOn(a), 1161); wow.eq(spellOn(b), 1161)
	wow.eq(on(c), 0, "not hit (out of range, immune)")
	wow.eq(on(critter), 0, "not an enemy")
	world[c].debuffs = { 1161 } -- seen late, while the scan runs
	wait(0.3)
	wow.eq(on(c), 1)
	world[a].debuffs, world[b].debuffs, world[c].debuffs = {}, {}, {}
	wait(0.3)
	wow.eq(on(), 0)
end)

wow.test("the scan ends with the AoE taunt; a mob taunted later needs its own cast or line", function()
	reset(true)
	local a = mob(1, "Blackwing Guardsman")
	cast(nil, 5209)
	wait(8)
	world[a].debuffs = { 5209 }
	wait(0.5)
	wow.eq(on(), 0, "no scan any more")
	line("Blackwing Guardsman", "Challenging Roar")
	wait(0.3)
	wow.eq(on(a), 1, "the combat log names it")
end)

wow.test("several taunts on one mob: the one seen last, then the other again", function()
	reset(true)
	local a = mob(1, "Chromaggus", 355)
	cast(a, 355)
	wait(0.3)
	wow.eq(spellOn(a), 355)
	world[a].debuffs = { 355, 694 }
	cast(a, 694)
	wait(0.3)
	wow.eq(on(a), 1, "one icon")
	wow.eq(spellOn(a), 694, "the newest")
	world[a].debuffs = { 355 }
	wait(0.3)
	wow.eq(spellOn(a), 355)
end)

wow.test("combat log line alone: the mobs of that name are read", function()
	reset(true)
	local a, b = mob(1, "Blackwing Legionnaire", 355), mob(2, "Blackwing Legionnaire")
	line("Blackwing Legionnaire", "Taunt")
	wait(0.3)
	wow.eq(on(a), 1); wow.eq(on(b), 0)
end)

wow.test("Cursive's \"(1)\" in the line", function()
	reset(true)
	local a = mob(1, "Blackwing Legionnaire", 355)
	local saved = AURAADDEDOTHERHARMFUL
	AURAADDEDOTHERHARMFUL = "%s is afflicted by %s (1)."
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "Blackwing Legionnaire is afflicted by Taunt (1).")
	AURAADDEDOTHERHARMFUL = saved
	wait(0.3)
	wow.eq(on(a), 1)
end)

wow.test("target dummy: put down, the mobs around taunted", function()
	reset(true)
	local a, b = mob(1, "Corrupted Infernal"), mob(2, "Corrupted Infernal")
	cast(nil, 4071) -- Target Dummy (the item)
	wait(1)
	world[a].debuffs, world[b].debuffs = { 4507 }, { 4507 }
	wait(0.3)
	wow.eq(on(a) + on(b), 2)
	wow.eq(spellOn(a), 4507)
end)

wow.test("over the icons a module shows on the same mob", function()
	reset(true)
	local a = mob(1, "Death Talon Wyrmguard", 355)
	local guard = BigWigs:GetModule("Death Talon Wyrmguard")
	guard.db.profile.worldicons = true
	guard:WorldIcon("shield", a, { spell = 22277 })
	cast(a, 355)
	wait(0.3)
	local taunt
	for _, m in ipairs(icons(a)) do if m.spell == 355 then taunt = m end end
	wow.ok(taunt, "both icons")
	wow.ok(taunt.height > 1, "lifted: " .. tostring(taunt and taunt.height))
	guard:RemoveWorldIcons()
	wait(0.3)
	wow.ok(taunt.height < 1, "back down")
end)

wow.test("cost: single taunts in a crowded room read only their mob", function()
	reset(true)
	local first
	for i = 1, 40 do
		local g = mob(i, "Death Talon Wyrmkin")
		first = first or g
	end
	wait(2)
	wow.eq(reads, 0, "nothing taunted: nothing read")
	world[first].debuffs = { 355 }
	cast(first, 355)
	wait(1)
	wow.eq(on(first), 1)
	wow.ok(reads <= 12, "one mob read, 4 times a second: " .. reads)
end)

wow.test("options: off, a kind off, the world icons off", function()
	reset(true)
	local a, b = mob(1, "Blackwing Guardsman", 355), mob(2, "Blackwing Guardsman", 1161)
	T.db.profile.single = false
	T:Refresh(true)
	cast(a, 355)
	cast(nil, 1161)
	wait(0.3)
	wow.eq(on(a), 0, "single-target off")
	wow.eq(on(b), 1)
	T.db.profile.show = false
	T:Refresh(true)
	wow.eq(on(), 0, "off: gone at once")
	cast(nil, 1161)
	wait(0.3)
	wow.eq(on(), 0)
	T.db.profile.show = true
	T:Refresh(true)
	BigWigsWorldIcons.db.profile.show = false
	cast(nil, 1161)
	wait(0.3)
	wow.eq(on(), 0, "world icons off")
end)

wow.test("the plugin off (BigWigs on standby): nothing, events let go", function()
	reset(true)
	local a = mob(1, "Blackwing Guardsman", 355)
	T:OnDisable()
	cast(a, 355)
	wait(0.3)
	wow.eq(on(), 0)
end)

----------------------------------------------------------------- without SuperWoW
wow.test("no SuperWoW: a texture counts only with the combat log line of that taunt", function()
	reset(false)
	local p = player(1, "Anna")
	local a = mob(1, "Blackwing Guardsman", 12323) -- Piercing Howl: the texture of Challenging Roar
	tokens.raid1target, world[p].target = a, a
	cast(nil, 5209) -- (no UNIT_CASTEVENT without SuperWoW: ignored here anyway)
	line("Blackwing Guardsman", "Piercing Howl")
	wait(0.3)
	wow.eq(on(), 0, "not a taunt")
	world[a].debuffs = { 12323, 5209 }
	line("Blackwing Guardsman", "Challenging Roar")
	wait(0.3)
	wow.eq(on(a), 1, "the line and the texture")
	wow.eq(spellOn(a), 5209)
	world[a].debuffs = { 12323 }
	wait(0.3)
	wow.eq(on(a), 1, "Piercing Howl stays: the texture can't tell yet")
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Challenging Roar fades from Blackwing Guardsman.")
	wait(0.3)
	wow.eq(on(), 0, "the fade line tells")
end)

wow.test("no SuperWoW: a texture alone, once the line is old, is not a taunt", function()
	reset(false)
	local p = player(1, "Anna")
	local a = mob(1, "Blackwing Guardsman", 5209)
	tokens.raid1target, world[p].target = a, a
	line("Blackwing Guardsman", "Challenging Roar")
	wait(0.3)
	wow.eq(on(a), 1)
	wait(8) -- 6 s + 1.5: the aura was renewed without a line? not believed
	wow.eq(on(), 0)
end)

wow.test("no SuperWoW: nobody targets the mob: nothing rather than a guess", function()
	reset(false)
	mob(1, "Blackwing Guardsman", 355)
	line("Blackwing Guardsman", "Taunt")
	wait(0.5)
	wow.eq(on(), 0)
end)

----------------------------------------------------------------- the time left
local A, B, C = "0x00000000000000A1", "0x00000000000000B1", "0x00000000000000C1"
-- a client with a DLL that writes. nampower: its version, or nil; auraEvents: its CVar;
-- classic: ClassicAPI
local function texts(sw, nampower, auraEvents, classic)
	reset(sw)
	iconVersion = 2
	DP_GetModelStats = function() return DLL.DP_GetModelStats() end -- (a new DLL: asked again)
	world[A] = { name = "Avixt", player = true }
	world[B] = { name = "Hapto", player = true }
	world[C] = { name = "Bjorn", player = true }
	cvarAuras = auraEvents
	if nampower then GetNampowerVersion = function() return nampower, 0, 2 end end
	if classic then
		C_UnitAuras = { GetUnitAuras = function(unit, filter)
			wow.eq(filter, "HARMFUL")
			return api[guidFor(unit) or ""] or {}
		end }
	end
	T:Refresh(true)
end
local LENGTH = { [355] = 3, [6795] = 3, [694] = 6, [1161] = 6, [4507] = 5 }
-- one spell as the client tells it: the cast, the mobs hit, those that resisted
local function taunt(caster, spell, target, hit, missed)
	if superwow then wow.fire("UNIT_CASTEVENT", caster, target or "", "CAST", spell, 0) end
	for _, guid in ipairs(hit or {}) do
		if GetNampowerVersion and cvarAuras then
			wow.fire("AURA_CAST_ON_OTHER", spell, caster, guid, 6, 11, 0, 0, LENGTH[spell] * 1000, 0)
		end
		if C_UnitAuras then -- (one entry per slot: another caster's renewal is not seen)
			local row = nil
			api[guid] = api[guid] or {}
			for _, a in ipairs(api[guid]) do if a.spellId == spell and a.expirationTime > GetTime() then row = a end end
			if not row then
				table.insert(api[guid], { spellId = spell, duration = LENGTH[spell], expirationTime = GetTime() + LENGTH[spell], sourceGUID = caster })
			elseif row.sourceGUID == caster then
				row.expirationTime = GetTime() + LENGTH[spell]
			end
		end
		local has = false
		for _, id in ipairs(world[guid].debuffs) do has = has or id == spell end
		if not has then table.insert(world[guid].debuffs, spell) end
	end
	for _, guid in ipairs(missed or {}) do
		if GetNampowerVersion then
			if cvarAuras then wow.fire("AURA_CAST_ON_OTHER", spell, caster, "", 6, 11, 0, 0, LENGTH[spell] * 1000, 0) end
			wow.fire("SPELL_MISS_OTHER", caster, "0x30930149A4DF0002", spell, 48) -- (its target can be wrong)
		end
	end
end
local function top(guid) return icons(guid)[1].topText end
local function bottom(guid) return icons(guid)[1].bottomText end

-- what a client can have; every one with SuperWoW
local CLIENTS = {
	{ "nampower with its aura events", 5, true, false },
	{ "the same and ClassicAPI", 5, true, true },
	{ "nampower without them, ClassicAPI", 5, false, true },
	{ "nampower without them", 5, false, false },
	{ "ClassicAPI alone", nil, false, true },
	{ "SuperWoW alone", nil, false, false },
}
for _, client in ipairs(CLIENTS) do
	local label, np, events, classic = client[1], client[2], client[3], client[4]
	local tells = np ~= nil -- resisted taunts are told
	local function start() texts(true, np, events, classic) end

	wow.test("single taunt: time left and caster, no name (" .. label .. ")", function()
		start()
		local a, b = mob(1, "Blackwing Taskmaster"), mob(2, "Blackwing Taskmaster")
		taunt(A, 355, a, { a })
		wait(0.5)
		wow.eq(on(a), 1); wow.eq(on(b), 0)
		wow.ok(not top(a), "no spell name"); wow.eq(bottom(a), "Avixt")
		near(left(a), 2.5)
		near(icons(a)[1].countdownTotal, 3, "whole length")
		wow.eq(icons(a)[1].duration, nil, "no end of its own: it goes with the aura")
		-- the aura outlives the estimate: the text ends, the icon stays
		wait(2.7)
		wow.eq(left(a), nil); wow.eq(on(a), 1)
		wait(3)
		wow.eq(left(a), nil); wow.eq(on(a), 1)
		world[a].debuffs = {}
		wait(0.3)
		wow.eq(on(), 0)
	end)

	wow.test("the aura ends before its time: the icon goes (" .. label .. ")", function()
		start()
		local a = mob(1, "Blackwing Taskmaster")
		taunt(A, 355, a, { a })
		wait(1)
		near(left(a), 2)
		world[a].debuffs = {}
		wait(0.3)
		wow.eq(on(), 0)
	end)

	wow.test("taunted again by another tank (" .. label .. ")", function()
		start()
		local a = mob(1, "Chromaggus")
		taunt(A, 355, a, { a })
		wait(2)
		near(left(a), 1)
		taunt(B, 355, a, { a })
		wait(0.3)
		wow.eq(on(a), 1, "one icon")
		if tells then
			near(left(a), 2.7)
			wow.eq(bottom(a), "Hapto")
			wait(1)
			near(left(a), 1.7, "past the first one's end")
		else
			-- it may have been resisted: no time rather than a wrong one
			wow.eq(left(a), nil); wow.eq(bottom(a), false)
		end
	end)

	wow.test("the second taunt is resisted: the first one's time goes on (" .. label .. ")", function()
		start()
		local a = mob(1, "Chromaggus")
		taunt(A, 355, a, { a })
		wait(1)
		taunt(B, 355, a, {}, { a })
		wait(0.3)
		if tells then
			near(left(a), 1.7)
			wow.eq(bottom(a), "Avixt")
		else
			wow.eq(left(a), nil, "never three seconds")
		end
	end)

	wow.test("resisted, then another tank's hits (" .. label .. ")", function()
		start()
		local a = mob(1, "Chromaggus")
		taunt(A, 355, a, {}, { a })
		wait(1)
		wow.eq(on(), 0)
		taunt(B, 355, a, { a })
		wait(0.5)
		near(left(a), 2.5)
		wow.eq(bottom(a), "Hapto")
	end)

	wow.test("another taunt spell takes over (" .. label .. ")", function()
		start()
		local a = mob(1, "Chromaggus")
		taunt(A, 694, a, { a })
		wait(1)
		wow.eq(spellOn(a), 694); wow.ok(not top(a)); near(left(a), 5)
		taunt(B, 6795, a, { a })
		wait(0.5)
		wow.eq(on(a), 1)
		wow.eq(spellOn(a), 6795); wow.ok(not top(a)); wow.eq(bottom(a), "Hapto"); near(left(a), 2.5)
		world[a].debuffs = { 694 }
		wait(1)
		wow.eq(spellOn(a), 694); wow.ok(not top(a)); wow.eq(bottom(a), "Avixt"); near(left(a), 3.5)
	end)

	wow.test("AoE taunt: each mob hit, one time (" .. label .. ")", function()
		start()
		local a, b, c = mob(1, "Death Talon Hatcher"), mob(2, "Blackwing Guardsman"), mob(3, "Death Talon Hatcher")
		taunt(A, 1161, nil, { a, b })
		wait(0.5)
		for _, guid in ipairs({ a, b }) do
			wow.ok(not top(guid), "no spell name"); wow.eq(bottom(guid), "Avixt"); near(left(guid), 5.5)
		end
		wow.eq(on(c), 0)
		-- a second one, that only reaches b
		wait(1.5)
		taunt(B, 1161, nil, { b })
		wait(0.5)
		if events then
			near(left(a), 3.5); wow.eq(bottom(a), "Avixt")
			near(left(b), 5.5); wow.eq(bottom(b), "Hapto")
		else
			wow.eq(left(a), nil, "which mobs it hit is not told")
			wow.eq(left(b), nil)
			world[a].debuffs = {}
			wait(4.5) -- the first one can only be over: b has the second
			wow.eq(on(a), 0)
			near(left(b), 1); wow.eq(bottom(b), "Hapto")
		end
	end)

	wow.test("the start was not seen: the icon alone (" .. label .. ")", function()
		start()
		local a, b = mob(1, "Blackwing Guardsman", 355), mob(2, "Blackwing Guardsman")
		if classic then -- (the mob came into view: a guess of ClassicAPI, without a caster)
			api[a] = { { spellId = 355, duration = 3, expirationTime = GetTime() + 3 } }
		end
		T:HitEvent(355, A, b, 3000) -- (another mob's)
		wow.fire("UNIT_CASTEVENT", A, "", "CAST", 1161, 0) -- a scan, for another taunt
		wait(0.5)
		wow.eq(on(a), 1)
		wow.ok(not top(a)); wow.ok(not bottom(a)); wow.eq(left(a), nil)
	end)

	wow.test("unknown caster: the time, no caster (" .. label .. ")", function()
		start()
		local a = mob(1, "Blackwing Guardsman")
		taunt("0x00000000000000FF", 355, a, { a })
		wait(0.5)
		near(left(a), 2.5)
		wow.eq(bottom(a), false)
	end)

	wow.test("target dummy: its name, no caster (" .. label .. ")", function()
		start()
		local a, dummy = mob(1, "Corrupted Infernal"), mob(9, "Target Dummy")
		world[dummy].friendly = true
		taunt(dummy, 4507, nil, { a })
		wait(0.5)
		wow.eq(top(a), "Target Dummy"); wow.eq(bottom(a), false); near(left(a), 4.5)
	end)

	wow.test("out of range and back: the time went on (" .. label .. ")", function()
		start()
		local a = mob(1, "Death Talon Overseer")
		taunt(A, 694, a, { a })
		wait(1)
		world[a].away = true
		wait(1)
		wow.eq(on(), 0)
		world[a].away = nil
		wait(1)
		near(left(a), 3)
		near(icons(a)[1].countdownTotal, 6, "whole length")
	end)
end

wow.test("no spell name over any single-target or AoE taunt", function()
	for _, id in ipairs({ 355, 6795, 45806, 51302, 51365, 694, 7400, 7402, 20559, 20560, 1161, 5209 }) do
		texts(true, nil, false, false)
		local p = player(1, "Anna")
		local a = mob(1, "Core Hound")
		wow.fire("UNIT_CASTEVENT", p, a, "CAST", id, 0)
		world[a].debuffs = { id }
		wait(0.5)
		wow.eq(spellOn(a), id)
		wow.ok(not top(a), "no name over " .. id)
		wow.eq(bottom(a), "Anna")
		wow.ok(left(a), "the time left, " .. id)
	end
end)

wow.test("combat log alone: the time, no caster; two lines of one name: the icon alone", function()
	texts(false)
	local p = player(1, "Anna")
	local a = mob(1, "Blackwing Guardsman", 355)
	tokens.raid1target, world[p].target = a, a
	line("Blackwing Guardsman", "Taunt")
	wait(0.5)
	wow.ok(not top(a)); wow.eq(bottom(a), false); near(left(a), 2.5)
	wait(0.5)
	line("Blackwing Guardsman", "Taunt") -- this mob, or another one of that name
	wait(0.3)
	wow.eq(on(a), 1); wow.eq(left(a), nil)
	wait(2.2) -- the first one is over: it is the second
	near(left(a), 0.5)
end)

wow.test("ClassicAPI without SuperWoW: time, and the caster by its unit token", function()
	texts(false, nil, false, true)
	local p = player(1, "Anna")
	local a = mob(1, "Blackwing Guardsman", 355)
	tokens.raid1target, world[p].target = a, a
	api[a] = { { spellId = 355, duration = 3, expirationTime = GetTime() + 3, sourceGUID = p, sourceUnit = "raid1" } }
	line("Blackwing Guardsman", "Taunt")
	wait(0.5)
	near(left(a), 2.5); wow.eq(bottom(a), "Anna")
end)

wow.test("odd answers of ClassicAPI and nampower: no error", function()
	for _, answer in ipairs({ function() error("no") end, function() return nil end, function() return { 1, {}, { spellId = 355 } } end }) do
		texts(true, 5, false, false)
		C_UnitAuras = { GetUnitAuras = answer }
		GetNampowerVersion = function() error("no") end
		local a = mob(1, "Blackwing Guardsman")
		wow.fire("AURA_CAST_ON_OTHER", 355)
		wow.fire("SPELL_MISS_OTHER", nil, nil, 355)
		taunt(A, 355, a, { a })
		wait(0.5)
		near(left(a), 2.5)
	end
end)

wow.test("the DLL renews the text only when something changed", function()
	texts(true, 5, true, true)
	local a = mob(1, "Chromaggus")
	taunt(A, 694, a, { a })
	wait(0.3)
	local updates, real = 0, DP_UpdateIcon
	DP_UpdateIcon = function(id, spec) updates = updates + 1; return real(id, spec) end
	wait(4)
	wow.eq(updates, 0)
	taunt(B, 694, a, { a })
	wait(1)
	wow.eq(updates, 1)
end)

wow.test("an older DLL (iconVersion 1): the icon as before, no text field given", function()
	texts(true, 5, true, true)
	iconVersion = 1
	DP_GetModelStats = function() return DLL.DP_GetModelStats() end
	local a = mob(1, "Chromaggus")
	taunt(A, 355, a, { a })
	wait(0.5)
	taunt(B, 355, a, { a })
	wait(0.5)
	wow.eq(on(a), 1); wow.eq(spellOn(a), 355)
	wow.eq(badText, nil)
end)

----------------------------------------------------------------- without DucielPerf
local function gone(...) local names = arg; return function() for i = 1, table.getn(names) do setglobal(names[i], nil) end end end
local cases = {
	{ "DLL missing", function() for name in pairs(ALL) do setglobal(name, nil) end end },
	{ "older DLL: no icon functions", gone("DP_AttachIcon", "DP_UpdateIcon") },
	{ "no iconVersion", function() DP_GetModelStats = function() return { models = 0 } end end },
	{ "DP_GetModelStats errors", function() DP_GetModelStats = function() error("no") end end },
	{ "DP_AttachIcon errors", function() DP_AttachIcon = function() error("Usage") end end },
}
for _, sw in ipairs({ true, false }) do
	for _, case in ipairs(cases) do
		wow.test(case[1] .. (sw and " (SuperWoW)" or " (no SuperWoW)") .. ": no icon, no error", function()
			texts(sw, 5, true, true)
			case[2]()
			local p = player(1, "Anna")
			local a = mob(1, "Blackwing Guardsman", 355)
			tokens.raid1target, world[p].target = a, a
			cast(a, 355)
			cast(nil, 1161)
			taunt(A, 355, a, { a })
			line("Blackwing Guardsman", "Taunt")
			wait(1)
			wow.eq(on(), 0)
		end)
	end
end

reset(true)
T:OnDisable()
