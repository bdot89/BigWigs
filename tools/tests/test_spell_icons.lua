-- From the addon folder:
--   wowtest --pre tools/tests/pre_superwow.lua . Raids/MC Raids/BWL Raids/Onyxia Raids/Karazhan tools/tests/test_spell_icons.lua
-- The icons with the time left of thirteen spells (self:AuraIcon and self:WorldIcon, see
-- Plugins/WorldIcons.lua): shown, their time, taken away, option off, with and without
-- SuperWoW, without the DLL. The real modules on a simulated raid.

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

----------------------------------------------------------------- the simulated world
local ME, ANNA, BERT = "0x0000000000000001", "0x0000000000000011", "0x0000000000000012"
local PET = "0xF140001234000001"
local world, raid = {}, {}
local function guidOfToken(u)
	if u == "Player" then u = "player" end -- (tokens in any case)
	if u == "player" then return ME end
	local _, _, n = string.find(u or "", "^raid(%d+)$")
	if n then return raid[tonumber(n)] end
	if u == "target" then return world.target end
	if world[u] and SUPERWOW_VERSION then return u end -- (a GUID as a unit: SuperWoW only)
end
local function U(u) local g = guidOfToken(u); return g and world[g], g end
local function seen(u) local m, g = U(u); if m and not m.away then return m, g end end
UnitName = function(u) local m = U(u); return m and m.name end
UnitExists = function(u)
	local m, g = U(u)
	if m and (not m.away or u ~= g) then return 1, SUPERWOW_VERSION and g or nil end
end
UnitIsVisible = function(u) return seen(u) and 1 or nil end
UnitIsDead = function(u) local m = seen(u); return m and m.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitIsFriend, UnitCanAttack = function() return nil end, function() return nil end
UnitIsPlayer = function(u) local m = U(u); return m and m.player and 1 or nil end
UnitIsUnit = function(a, b) local x, y = U(a), U(b); return x and x == y and 1 or nil end
UnitAffectingCombat = function() return 1 end
UnitHealth, UnitHealthMax = function() return 100 end, function() return 100 end
UnitClass = function() return "Warrior", "WARRIOR" end
local function aura(list, i)
	local a = list and list[i]
	return a
end
UnitBuff = function(u, i)
	local a = aura((seen(u) or {}).buffs, i)
	if a then return a.texture, 1, SUPERWOW_VERSION and a.id or nil end
end
UnitDebuff = function(u, i)
	local a = aura((seen(u) or {}).debuffs, i)
	if a then return a.texture, 1, nil, SUPERWOW_VERSION and a.id or nil end
end
GetUnitField = nil
GetNumRaidMembers = function() return table.getn(raid) end
GetNumPartyMembers = function() return 0 end
IsRaidLeader, IsRaidOfficer = function() return nil end, function() return nil end

----------------------------------------------------------------- the simulated DLL
local icons, nextId = {}, 0
local DLL = {}
function DLL.DP_SpawnModel() return nil end
function DLL.DP_ShapeModelPath() return nil end
function DLL.DP_AttachModel() return nil end
function DLL.DP_AttachGroundShape() nextId = nextId + 1; return nextId end
local function give(m, spec)
	for k, v in pairs(spec) do m[k] = v end
	if spec.countdown then m.endsAt = GetTime() + spec.countdown elseif spec.countdown == false then m.endsAt = nil end
end
-- (like the DLL: not on a unit dead or out of sight)
function DLL.DP_AttachIcon(spec, unit)
	local m, g = U(unit)
	if not m and world[unit] then m, g = world[unit], unit end -- (the DLL knows GUIDs by itself)
	if not m or m.away or m.dead then return nil, "no unit" end
	nextId = nextId + 1
	icons[nextId] = { guid = g }
	give(icons[nextId], spec)
	return nextId
end
function DLL.DP_UpdateIcon(id, spec)
	if not icons[id] then return nil end
	give(icons[id], spec)
	return 1
end
function DLL.DP_RemoveModel(id) icons[id] = nil; return 1 end
function DLL.DP_ModelExists(id)
	local i = icons[id]
	if i and (world[i.guid].dead or world[i.guid].away) then icons[id] = nil end
	return icons[id] and 1 or nil
end
function DLL.DP_ScanCreatures(out, range, filter)
	local n = 0
	for g, m in pairs(world) do
		if type(m) == "table" and m.entry and (not filter or filter[m.name] or filter[m.entry]) then
			n = n + 1
			out[n] = { guid = g, name = m.name, dead = m.dead or false, entry = m.entry, facing = 0 }
		end
	end
	return n
end
local function install(on)
	for name, f in pairs(DLL) do setglobal(name, on and f or nil) end
	DP_GetModelStats = on and function() return { groundShapesFreed = 0, scanVersion = 2, iconVersion = 2 } end or nil
end

----------------------------------------------------------------- the spells
local function tex(name) return "Interface\\Icons\\" .. name end
local GAIN = { party = "CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", self = "CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE" }

-- module, spell, its name, seconds, the image shown, its own icon; caster: who casts it
-- ("self": the victim; "cone": the boss, with no target); outlives: stays after the fight
local AURAS = {
	{ "Vaelastrasz the Corrupt", 23620, "Burning Adrenaline", 20, "spell_shadow_mindbomb", "INV_Gauntlets_03", caster = "self", outlives = true },
	{ "Blackwing Alchemist", 36735, "Alchemist's Fire", 8, "INV_Potion_33", "INV_Potion_33", outlives = true },
	{ "Lucifron", 20604, "Dominate Mind", 15, "Spell_Shadow_ShadowWordDominate", "Spell_Shadow_ShadowWordDominate" },
	{ "Nefarian", 22667, "Shadow Command", 15, "Spell_Shadow_Charm", "Spell_Shadow_UnholyFrenzy", option = "mcworldicon" },
	{ "Razorgore the Untamed", 23023, "Conflagration", 10, "spell_fire_incinerate", "Spell_Fire_Incinerate", caster = "cone", outlives = true },
	{ "Broodcommander Axelus", 47406, "Searing Chains", 12, "Spell_BurningChains", "Spell_BurningChains", outlives = true },
}
local BOSS = "0xF130009999000001"

local function start(name, how)
	how = how or {}
	for _, s in ipairs(AURAS) do if BigWigs:IsModuleActive(BigWigs:GetModule(s[1])) then BigWigs:DisableModule(s[1]) end end
	for _, n in ipairs({ "Twin Golems", "Ezzel Darkbrewer", "Sulfuron Harbinger", "Baron Geddon", "Azuregos", "Brood Queen Araxxna", "Chromaggus" }) do
		if BigWigs:IsModuleActive(BigWigs:GetModule(n)) then BigWigs:DisableModule(n) end
	end
	BigWigsWorldIcons:HideAll()
	wow.advance(35, 1) -- (sync throttles)
	SUPERWOW_VERSION = how.superwow ~= false and "1.5" or nil
	install(how.dll ~= false)
	world = { [ME] = { name = "Tester", player = true }, [ANNA] = { name = "Anna", player = true },
	          [BERT] = { name = "Bert", player = true }, [PET] = { name = "Rex" }, [BOSS] = { name = "Boss", entry = 9999 } }
	raid, icons = { ME, ANNA, BERT }, {}
	wow.advance(1, 0.1)
	local m = BigWigs:GetModule(name)
	m.db.profile.worldicons = true
	BigWigs:ToggleActive(true)
	BigWigs:EnableModule(m:ToString())
	m:Engage()
	return m
end
local function wait(s) wow.advance(s, s > 1 and 0.1 or 0.05) end
local function icon(guid)
	local found
	for id, i in pairs(icons) do
		if i.guid == guid then wow.ok(not found, "one icon only"); found = i end
	end
	return found
end
local function count() local n = 0; for _ in pairs(icons) do n = n + 1 end; return n end
local function left(guid) local i = icon(guid); return i and i.endsAt and i.endsAt - GetTime() end
local function shows(guid, seconds, what)
	local l = left(guid)
	wow.ok(l and math.abs(l - seconds) < 0.31, (what or "") .. ": expected " .. seconds .. " s left, got " .. tostring(l))
end
local function event(caster, target, action, spell, ms) wow.fire("UNIT_CASTEVENT", caster, target or "", action, spell, ms or 0) end

local function put(s, guid) world[guid].debuffs = { { id = 1, texture = "x" }, { id = s[2], texture = tex(s[6]) } } end
local function take(guid) world[guid].debuffs = nil end
local function cast(s, guid)
	if s.caster == "cone" then event(BOSS, nil, "CAST", s[2])
	else event(s.caster == "self" and guid or BOSS, guid, "CAST", s[2]) end
end
local function line(s, guid)
	local name = world[guid].name
	if name == "Tester" then wow.fire(GAIN.self, "You are afflicted by " .. s[3] .. ".")
	else wow.fire(GAIN.party, name .. " is afflicted by " .. s[3] .. ".") end
end
local function fade(s, guid)
	local name = world[guid].name
	if name == "Tester" then wow.fire("CHAT_MSG_SPELL_AURA_GONE_SELF", s[3] .. " fades from you.")
	else wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", s[3] .. " fades from " .. name .. ".") end
end
-- what the game sends when it lands: the cast, the aura, the line a little later
local function land(s, ...)
	for i = 1, table.getn(arg) do if i == 1 or s.caster ~= "cone" then cast(s, arg[i]) end end
	for i = 1, table.getn(arg) do put(s, arg[i]) end
	wait(0.05)
	for i = 1, table.getn(arg) do line(s, arg[i]) end
	wait(0.3)
end
local function lose(s, guid) take(guid); fade(s, guid) end

for _, spell in ipairs(AURAS) do
	local s = spell
	local function test(what, f) wow.test(s[3] .. ": " .. what, f) end

	test("two players at once, each their icon, name and time; it ends with the debuff", function()
		start(s[1]); land(s, ANNA, BERT)
		wow.eq(count(), 2)
		shows(ANNA, s[4] - 0.35); shows(BERT, s[4] - 0.35)
		wow.eq(string.lower(icon(ANNA).texture), string.lower(tex(s[5]))); wow.eq(icon(ANNA).spell, nil)
		wow.eq(icon(ANNA).bottomText, "Anna"); wow.eq(icon(BERT).bottomText, "Bert")
		wow.eq(icon(ANNA).countdownTotal, s[4])
		wait(2); shows(ANNA, s[4] - 2.35)
		lose(s, ANNA); wait(0.05)
		wow.ok(not icon(ANNA), "gone at the fade line"); wow.ok(icon(BERT))
		take(BERT); wait(0.7)
		wow.eq(count(), 0, "dispelled out of the combat log's range: read on the player")
	end)

	test("on the tester, and never longer than it lasts", function()
		start(s[1]); land(s, ME); shows(ME, s[4] - 0.35); wow.eq(icon(ME).bottomText, "Tester")
		wow.eq(icon(ME).height, 1.1) -- (over the raid mark some of these fights set)
		wait(s[4] - 1); wow.ok(icon(ME)); wait(1.5); wow.ok(not icon(ME), "time over, its end missed")
	end)

	test("death takes it away", function()
		start(s[1]); land(s, ANNA, BERT); world[ANNA].dead = true; wait(0.5)
		wow.eq(count(), 1); wow.ok(icon(BERT))
		world[ANNA].dead = nil; take(ANNA); wait(0.5); wow.ok(not icon(ANNA), "not back when resurrected")
	end)

	test("put again while it is on: the time starts again, the old one's fade is ignored", function()
		start(s[1]); land(s, ANNA); wait(3)
		cast(s, ANNA)
		if s.caster == "cone" then line(s, ANNA) else fade(s, ANNA) end
		wait(0.5)
		shows(ANNA, s[4] - 0.5); wow.eq(count(), 1)
		wait(s[4] - 3); wow.ok(icon(ANNA), "past the first one's end")
	end)

	test("the end of the fight", function()
		local m = start(s[1]); land(s, ANNA, BERT)
		m:Disengage(); wait(0.5)
		if s.outlives then
			wow.eq(count(), 2, "the debuff goes on without its caster")
			lose(s, ANNA); wait(0.05); wow.ok(not icon(ANNA)); wow.ok(icon(BERT))
			take(BERT); wait(1); wow.eq(count(), 0)
		else
			wow.eq(count(), 0, "a mind control ends with the fight")
		end
	end)

	test("its option off: nothing; back on: shown", function()
		local m = start(s[1])
		local option = s.option or "worldicons"
		wow.eq(m.db.profile[option], true, "on by default")
		m.db.profile[option] = false
		land(s, ANNA); wow.eq(count(), 0)
		m.db.profile[option] = true
		land(s, BERT); wow.eq(count(), 1); wow.ok(icon(BERT))
	end)

	test("without the DLL: nothing, no error", function()
		local m = start(s[1], { dll = false })
		land(s, ANNA); wait(1); lose(s, ANNA); wait(1); m:Disengage()
		wow.eq(count(), 0)
	end)

	test("without SuperWoW: the line gives the time", function()
		start(s[1], { superwow = false })
		put(s, ANNA); line(s, ANNA); wait(0.3)
		shows(ANNA, s[4] - 0.3)
		lose(s, ANNA); wait(0.05); wow.eq(count(), 0)
	end)

	test("told by another raider only: no time rather than a wrong one", function()
		local m = start(s[1])
		put(s, ANNA)
		wow.eq(count(), 0)
		-- (what each module does with the sync)
		line(s, ANNA); wait(0.5)
		wow.ok(icon(ANNA)); wow.eq(left(ANNA), nil, "no cast seen: when it began isn't known")
		cast(s, ANNA)
		if s.caster == "cone" then line(s, ANNA) end
		wait(0.1); shows(ANNA, s[4] - 0.1, "then a cast seen")
	end)

	if s.caster ~= "cone" and s.caster ~= "self" then
		test("resisted: nothing", function()
			start(s[1]); cast(s, ANNA); wait(3); wow.eq(count(), 0)
		end)
	end
	test("out of sight then back: the time goes on", function()
		start(s[1]); land(s, ANNA); world[ANNA].away = true; wait(1); wow.eq(count(), 0)
		world[ANNA].away = nil; wait(0.8); shows(ANNA, s[4] - 2.15)
	end)
	test("a start or a failed cast shows nothing, another spell neither", function()
		start(s[1])
		event(BOSS, ANNA, "START", s[2], 2000); event(BOSS, ANNA, "FAIL", s[2]); event(BOSS, ANNA, "CAST", 133)
		wait(1); wow.eq(count(), 0)
	end)
end

wow.test("a sync that comes after the dispel shows nothing", function()
	local m = start("Lucifron")
	m:BigWigs_RecvSync("LucifronMc30085", "Anna", "Bert"); wait(2); wow.eq(count(), 0)
	put(AURAS[3], ANNA); m:BigWigs_RecvSync("LucifronMc30085", "Anna", "Bert"); wait(0.5)
	wow.ok(icon(ANNA)); wow.eq(left(ANNA), nil)
end)

wow.test("Alchemist's Fire on a pet", function()
	start("Blackwing Alchemist"); cast(AURAS[2], PET); put(AURAS[2], PET); wait(0.5)
	shows(PET, 7.5); lose(AURAS[2], PET); wait(0.1); wow.eq(count(), 0)
end)

wow.test("Alchemist's Fire: 'You' is the tester, with the alerts off too", function()
	local m = start("Blackwing Alchemist")
	m.db.profile.fire, m.db.profile.fireother = false, false
	land(AURAS[2], ME, ANNA); wow.eq(count(), 2)
	m.db.profile.fire, m.db.profile.fireother = true, true
end)

wow.test("the alerts off: the icons stay (their own option)", function()
	for _, o in ipairs({ { 1, "adrenaline" }, { 3, "mc" }, { 4, "mc" }, { 5, "conflagration" }, { 6, "chains" } }) do
		local s = AURAS[o[1]]
		local m = start(s[1])
		m.db.profile[o[2]] = false
		land(s, ANNA); shows(ANNA, s[4] - 0.35, s[3])
		m.db.profile[o[2]] = true
	end
end)

wow.test("Nefarian: the two world icon options are apart", function()
	local m = start("Nefarian")
	m.db.profile.worldicons = false
	land(AURAS[4], ANNA); wow.eq(count(), 1, "totems off, mind control on")
	m.db.profile.mcworldicon = false; wait(0.5); wow.eq(count(), 0, "turned off while shown")
	m.db.profile.mcworldicon, m.db.profile.worldicons = true, true
end)

wow.test("Conflagration: a line long after the cone has no time", function()
	start("Razorgore the Untamed")
	cast(AURAS[5]); wait(3); put(AURAS[5], ANNA); line(AURAS[5], ANNA); wait(0.3)
	wow.ok(icon(ANNA)); wow.eq(left(ANNA), nil)
end)

----------------------------------------------------------------- Molten Bulwark
local BAS, SMOL = "0xF13000FDFC000001", "0xF13000FDFD000002"
local bulwark = { id = 47375, texture = tex("ability_mage_moltenarmor") }
local function golems(how)
	local m = start("Twin Golems", how)
	world[BAS], world[SMOL] = { name = "Basalthar", entry = 65020 }, { name = "Smoldaris", entry = 65021 }
	wait(1)
	return m
end
local function gain(guid) world[guid].buffs = { bulwark }; wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", world[guid].name .. " gains Molten Bulwark.") end
local function drop(guid) world[guid].buffs = nil; wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Molten Bulwark fades from " .. world[guid].name .. ".") end

wow.test("Molten Bulwark: over the golem that has it, from one to the other", function()
	golems(); event(BAS, BAS, "CAST", 47375); gain(BAS); wait(0.3)
	shows(BAS, 14.7); wow.eq(count(), 1); wow.eq(icon(BAS).bottomText, false); wow.eq(icon(BAS).countdownTotal, 15)
	wow.eq(icon(BAS).texture, bulwark.texture)
	wait(14.5); drop(BAS); wait(0.05); wow.eq(count(), 0)
	event(SMOL, "", "CAST", 47375); gain(SMOL); wait(0.3)
	wow.eq(count(), 1); shows(SMOL, 14.7)
	world[SMOL].dead = true; wait(0.5); wow.eq(count(), 0)
end)
wow.test("Molten Bulwark: end of the fight, option off, no DLL", function()
	local m = golems(); event(BAS, BAS, "CAST", 47375); gain(BAS); wait(0.3); m:Disengage(); wow.eq(count(), 0)
	m = golems(); wow.eq(m.db.profile.worldicons, true)
	m.db.profile.worldicons = false; event(BAS, BAS, "CAST", 47375); gain(BAS); wait(0.5); wow.eq(count(), 0)
	golems({ dll = false }); event(BAS, BAS, "CAST", 47375); gain(BAS); wait(0.5); drop(BAS); wow.eq(count(), 0)
end)
wow.test("Molten Bulwark without SuperWoW: by the golem's name", function()
	golems({ superwow = false }); gain(SMOL); wait(0.3)
	wow.ok(not icon(BAS)); shows(SMOL, 14.7)
	drop(SMOL); wait(0.1); wow.eq(count(), 0)
end)

----------------------------------------------------------------- Dark Mending
local P1, P2 = "0xF130002D8E000001", "0xF130002D8E000002"
local function priests(how)
	local m = start("Sulfuron Harbinger", how)
	world[P1], world[P2] = { name = "Flamewaker Priest", entry = 11662 }, { name = "Flamewaker Priest", entry = 11662 }
	return m
end
wow.test("Dark Mending: at once, over the priest that casts, gone when interrupted or done", function()
	priests(); event(P1, P2, "START", 19775, 2000)
	wow.eq(count(), 1); shows(P1, 2); wow.eq(icon(P1).texture, tex("Spell_Shadow_ChillTouch")); wow.eq(icon(P1).countdownTotal, 2)
	event(P2, P1, "START", 19775, 2000); wow.eq(count(), 2)
	wait(1); event(P1, P2, "FAIL", 19775); wow.eq(count(), 1); shows(P2, 1)
	wait(1); event(P2, P1, "CAST", 19775); wow.eq(count(), 0)
	event(P1, P2, "START", 19775, 2000); wait(2.8); wow.eq(count(), 0, "its end not told")
	event(P1, P2, "START", 19775, 2000); world[P1].dead = true; wait(0.5); wow.eq(count(), 0)
	event(P2, P1, "START", 9999, 2000); wow.eq(count(), 0, "another spell")
end)
wow.test("Dark Mending: end of the fight, option off, no DLL, alert off", function()
	local m = priests(); event(P1, P2, "START", 19775, 2000); m:Disengage(); wow.eq(count(), 0)
	m = priests(); wow.eq(m.db.profile.worldicons, true)
	m.db.profile.worldicons = false; event(P1, P2, "START", 19775, 2000); wow.eq(count(), 0)
	priests({ dll = false }); event(P1, P2, "START", 19775, 2000); event(P1, P2, "FAIL", 19775); wow.eq(count(), 0)
	m = priests(); m.db.profile.heal = false; event(P1, P2, "START", 19775, 2000); wow.eq(count(), 1); m.db.profile.heal = true
end)
wow.test("Dark Mending without SuperWoW: never a guess between the priests", function()
	priests({ superwow = false }); world.target = P1
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Flamewaker Priest begins to cast Dark Mending.")
	wait(1); wow.eq(count(), 0)
end)

----------------------------------------------------------------- Transmute to Gold
local EZZEL = "0xF13000FE7C000005" -- (not the GUID written in the module)
local function ezzel(how)
	local m = start("Ezzel Darkbrewer", how)
	world[EZZEL] = { name = "Ezzel Darkbrewer", entry = 65148 }
	wait(1)
	return m
end
wow.test("Transmute to Gold: the length of the cast, 8 s or longer with Curse of Tongues", function()
	for _, ms in ipairs({ 8000, 12800, 16000 }) do
		ezzel(); event(EZZEL, "", "START", 30204, ms)
		wow.eq(count(), 1); shows(EZZEL, ms / 1000); wow.ok(math.abs(icon(EZZEL).countdownTotal - ms / 1000) < 0.01)
		wow.eq(icon(EZZEL).texture, tex("SPELL_HOLY_HARMUNDEADAURA"))
		wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Ezzel Darkbrewer begins to cast Transmute to Gold.")
		wait(5); wow.eq(count(), 1); shows(EZZEL, ms / 1000 - 5)
		event(EZZEL, "", "FAIL", 30204); wow.eq(count(), 0)
	end
end)
wow.test("Transmute to Gold: death, end of the fight, option off, no DLL", function()
	local m = ezzel(); event(EZZEL, "", "START", 30204, 8000); world[EZZEL].dead = true; wait(0.5); wow.eq(count(), 0)
	m = ezzel(); event(EZZEL, "", "START", 30204, 8000); m:Disengage(); wow.eq(count(), 0)
	m = ezzel(); wow.eq(m.db.profile.worldicons, true)
	m.db.profile.worldicons = false; event(EZZEL, "", "START", 30204, 8000); wow.eq(count(), 0)
	ezzel({ dll = false }); event(EZZEL, "", "START", 30204, 8000); event(EZZEL, "", "FAIL", 30204); wow.eq(count(), 0)
	m = ezzel(); m.db.profile.transmute = false; event(EZZEL, "", "START", 30204, 8000); wow.eq(count(), 1); m.db.profile.transmute = true
end)
wow.test("Transmute to Gold without SuperWoW: from the combat log", function()
	ezzel({ superwow = false })
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Ezzel Darkbrewer begins to cast Transmute to Gold.")
	wait(0.3); shows(EZZEL, 7.7)
	wait(8.5); wow.eq(count(), 0)
end)

----------------------------------------------------------------- Inferno, Reflection: a buff on the boss
-- module, its GUID, entry, spell, name, seconds, image
local BOSS_AURAS = {
	{ "Baron Geddon", "0xF130002F18000001", 12056, 19695, "Inferno", 8, "Spell_Fire_Incinerate" },
	{ "Azuregos", "0xF1300017DD000001", 6109, 22067, "Reflection", 10, "Spell_Shadow_Teleport" },
}
for _, b in ipairs(BOSS_AURAS) do
	local name, guid, spell, auraName, total = b[1], b[2], b[4], b[5], b[6]
	local function boss(how)
		local m = start(name, how)
		world[guid] = { name = name, entry = b[3] }
		wait(1)
		return m
	end
	local function gain() world[guid].buffs = { { id = spell, texture = tex(b[7]) } }; wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", name .. " gains " .. auraName .. ".") end
	local function drop() world[guid].buffs = nil; wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", auraName .. " fades from " .. name .. ".") end
	wow.test(auraName .. ": over " .. name .. ", the time it lasts, gone when it fades", function()
		boss(); event(guid, guid, "CAST", spell); gain(); wait(0.3)
		wow.eq(count(), 1); shows(guid, total - 0.3); wow.eq(icon(guid).countdownTotal, total)
		wow.eq(string.lower(icon(guid).texture), string.lower(tex(b[7]))); wow.eq(icon(guid).bottomText, false); wow.ok(not icon(guid).text, "no spell name")
		wait(3); shows(guid, total - 3.3)
		drop(); wait(0.05); wow.eq(count(), 0)
		event(guid, guid, "CAST", spell); gain(); wait(0.3); shows(guid, total - 0.3, "again: from the start")
		wait(total - 2); world[guid].buffs = nil; wait(0.8)
		wow.eq(count(), 0, "gone with the aura")
	end)
	wow.test(auraName .. ": death, end of the fight, option off, no DLL", function()
		boss(); event(guid, guid, "CAST", spell); gain(); wait(0.3); world[guid].dead = true; wait(0.5); wow.eq(count(), 0)
		local m = boss(); event(guid, guid, "CAST", spell); gain(); wait(0.3); m:Disengage(); wow.eq(count(), 0)
		m = boss(); wow.eq(m.db.profile.worldicons, true)
		m.db.profile.worldicons = false; event(guid, guid, "CAST", spell); gain(); wait(0.5); wow.eq(count(), 0)
		m.db.profile.worldicons = true
		boss({ dll = false }); event(guid, guid, "CAST", spell); gain(); wait(0.5); drop(); wow.eq(count(), 0)
	end)
	wow.test(auraName .. ": without SuperWoW, by his name from the combat log", function()
		boss({ superwow = false }); gain(); wait(0.3)
		shows(guid, total - 0.3)
		drop(); wait(0.1); wow.eq(count(), 0)
	end)
	wow.test(auraName .. ": the alert off, the icon stays (its own option)", function()
		local m = boss(); local key = string.lower(string.gsub(auraName, " ", ""))
		local was = m.db.profile[key]; m.db.profile[key] = false
		event(guid, guid, "CAST", spell); gain(); wait(0.3); shows(guid, total - 0.3)
		m.db.profile[key] = was
	end)
end

----------------------------------------------------------------- Skitterweb Eggs
local EGG1, EGG2, SPIDER = "0xF130007538000001", "0xF130007538000002", "0xF13000EF16000003"
local function araxxna(how)
	local m = start("Brood Queen Araxxna", how)
	world[SPIDER] = { name = "Skitterweb Spider", entry = 61206 }
	wait(1)
	return m
end
local function eggs(m)
	m:BigWigs_RecvSync("BroodQueenAraxxnaEggSpawn" .. m.revision)
	world[EGG1], world[EGG2] = { name = "Skitterweb Egg", entry = 30008 }, { name = "Skitterweb Egg", entry = 30008 }
end
wow.test("Skitterweb Eggs: over each egg, the time until it hatches", function()
	local m = araxxna(); eggs(m); wait(0.3)
	wow.eq(count(), 2); shows(EGG1, 19.7); shows(EGG2, 19.7); wow.eq(icon(EGG1).countdownTotal, 20)
	wow.eq(icon(EGG1).texture, tex("inv_egg_02")); wow.ok(not icon(EGG1).text and not icon(EGG1).bottomText, "no name")
	world[EGG1].dead = true; wait(0.5); wow.eq(count(), 1, "one killed: its icon goes")
	wait(19.5); world[EGG2].dead = true; wait(0.3); wow.eq(count(), 0, "hatched")
	-- the next pair: new eggs, a new time
	world[EGG1], world[EGG2] = nil, nil
	wait(10); eggs(m); wait(1); wow.eq(count(), 2); shows(EGG2, 19)
end)
wow.test("Skitterweb Eggs: an egg seen late has the same end; none after", function()
	local m = araxxna(); m:BigWigs_RecvSync("BroodQueenAraxxnaEggSpawn" .. m.revision)
	wait(1.5); world[EGG1] = { name = "Skitterweb Egg", entry = 30008 }; wait(0.3)
	wow.eq(count(), 1); shows(EGG1, 18.2)
	wait(3); world[EGG2] = { name = "Skitterweb Egg", entry = 30008 }; wait(0.5)
	wow.eq(count(), 1, "the watch stopped after 3 s")
end)
wow.test("Skitterweb Eggs: option off, egg alert off, no DLL, end of the fight", function()
	local m = araxxna(); m.db.profile.worldicons = false; eggs(m); wait(0.5); wow.eq(count(), 0)
	m.db.profile.worldicons = true
	m = araxxna(); m.db.profile.egg = false; eggs(m); wait(0.5); wow.eq(count(), 0)
	m.db.profile.egg = true
	m = araxxna({ dll = false }); eggs(m); wait(0.5); wow.eq(count(), 0)
	m = araxxna(); eggs(m); wait(0.3); wow.eq(count(), 2); m:Disengage(); wow.eq(count(), 0)
end)

----------------------------------------------------------------- Chromaggus' breaths
local CHROM = "0xF1300036C4000001"
local function chromaggus(how)
	local m = start("Chromaggus", how)
	world[CHROM] = { name = "Chromaggus", entry = 14020 }
	return m
end
local function breath(m, what)
	m:BigWigs_RecvSync("ChromaggusBreath2" .. m.revision, what)
end
wow.test("Chromaggus: the next breath 10 s before, then its cast; the same clock as the bars", function()
	local m = chromaggus() -- (the first breath in 30 s)
	wait(19.5); wow.eq(count(), 0, "not before its last 10 s")
	wait(1); wow.eq(count(), 1); shows(CHROM, 9.5); wow.eq(icon(CHROM).texture, tex("INV_Misc_QuestionMark"))
	wow.ok(not icon(CHROM).text and not icon(CHROM).bottomText, "no name")
	wait(9.5); breath(m, "Frost Burn")
	wow.eq(count(), 1); shows(CHROM, 2); wow.eq(icon(CHROM).texture, tex("spell_frost_chillingblast"))
	local castSize = icon(CHROM).size
	wait(2.5); wow.eq(count(), 0, "gone after the cast")
	wait(17.6); wow.eq(count(), 1); shows(CHROM, 9.9); wow.eq(icon(CHROM).texture, tex("INV_Misc_QuestionMark"))
	wow.ok(icon(CHROM).size < castSize, "smaller before the cast")
	wait(9.9); breath(m, "Ignite Flesh"); wow.eq(icon(CHROM).texture, tex("spell_fire_fire")); shows(CHROM, 2)
	wait(20.1); shows(CHROM, 9.9); wow.eq(icon(CHROM).texture, tex("spell_frost_chillingblast"), "the first breath comes back")
	wait(9.9); breath(m, "Frost Burn"); wait(20.1); wow.eq(icon(CHROM).texture, tex("spell_fire_fire"))
end)
wow.test("Chromaggus: the cast seen late or early sets the clock again", function()
	local m = chromaggus(); wait(20); wow.eq(count(), 1)
	breath(m, "Incinerate"); shows(CHROM, 2) -- (9 s early: his aggro was earlier)
	wait(2.5); wow.eq(count(), 0)
	wait(17.6); shows(CHROM, 9.9)
	wait(11); wow.eq(count(), 0, "a breath never seen: gone 1 s after its time")
end)
wow.test("Chromaggus: option off, breath alert off, no DLL, death, end of the fight", function()
	local m = chromaggus(); m.db.profile.worldicons = false; wait(21); wow.eq(count(), 0)
	breath(m, "Frost Burn"); wow.eq(count(), 0); m.db.profile.worldicons = true
	m = chromaggus(); m.db.profile.breath = false; m:Disengage(); m:Engage(); wait(21); wow.eq(count(), 0); m.db.profile.breath = true
	chromaggus({ dll = false }); wait(21); wow.eq(count(), 0)
	m = chromaggus(); wait(21); wow.eq(count(), 1); world[CHROM].dead = true; wait(0.5); wow.eq(count(), 0)
	m = chromaggus(); wait(21); wow.eq(count(), 1); m:Disengage(); wow.eq(count(), 0)
	wait(20); wow.eq(count(), 0, "nothing scheduled after the fight")
end)

wow.done()
