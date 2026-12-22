-- From the addon folder: wowtest . tools/tests/test_same_name_mobs.lua
-- Monsters of the same name (2.0.71): the bars and messages of each show its own raid mark
-- (modulePrototype:MobCasts, MobSync, MobLine; BigWigs:OnlyMob), and none when nothing tells
-- which one it is.

SUPERWOW_VERSION = "1.5" -- (some modules read it when they load)
for _, pack in ipairs({ "AQ20", "AQ40", "Naxxramas", "Karazhan", "KarazhanUpper", "EmeraldSanctum", "ZG", "UBRS", "TMH" }) do
	wow.loadAddon("Raids/" .. pack)
end

----------------------------------------------------------------- the simulated world
local world, marks, tokens = {}, {}, {} -- GUID -> { name, auras, hp, dead }; mark -> GUID; unit -> GUID
local function guidOf(unit)
	if type(unit) ~= "string" then return nil end
	if string.sub(unit, 1, 2) == "0x" then return SUPERWOW_VERSION and unit or nil end
	local _, _, n = string.find(unit, "^mark(%d)$")
	if n then return SUPERWOW_VERSION and marks[tonumber(n)] or nil end
	return tokens[unit]
end
local function U(unit) return world[guidOf(unit) or ""] end
UnitName = function(unit)
	local u = U(unit)
	if u then return u.name end
	if unit == "player" then return "Tester" end
end
UnitExists = function(unit)
	if U(unit) then return 1, SUPERWOW_VERSION and guidOf(unit) or nil end
	if unit == "player" then return 1 end
end
UnitIsDead = function(unit) local u = U(unit); return u and u.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitIsPlayer = function(unit) return unit == "player" and 1 or nil end
UnitHealth = function(unit) local u = U(unit); return u and u.hp or 100 end
UnitHealthMax = function() return 100 end
UnitAffectingCombat = function() return 1 end
UnitClass = function() return "Warrior", "WARRIOR" end
GetRaidTargetIndex = function(unit)
	local g = guidOf(unit)
	for mark, guid in pairs(marks) do if guid == g then return mark end end
end
GetUnitField = function(guid, field) return field == "aura" and world[guid] and world[guid].auras or nil end
DP_GetRaidTargets = function(out)
	for mark = 1, 8 do out[mark] = marks[mark] or false end
	return 8
end
DP_ScanCreatures = nil
DP_GetNearbyCreatures = function()
	local list = {}
	for guid in pairs(world) do table.insert(list, guid) end
	return list
end

local candybar = AceLibrary("CandyBar-2.2")
BigWigsMobMarks.CanDrawInText = function() return true end
if not BigWigs:IsActive() then BigWigs:ToggleActive(true) end

-- the mark shown on the bar `text`: its number, false for none; nil without this bar
local function markIn(text)
	local _, _, x, y = string.find(text or "", ":64:64:(%d+):%d+:(%d+):%d+|t")
	return x and x / 16 + y / 16 * 4 + 1 or false
end
local function markOn(text)
	local h = candybar.var.handlers["BigWigsBar " .. text]
	if not h then return nil end
	local side = h.frame.bwRaidMark
	return markIn(h.text) or side and side:IsShown() and side.mark or false
end
local function setMark(mark, guid)
	for m, g in pairs(marks) do if g == guid then marks[m] = nil end end
	if mark then marks[mark] = guid end
	wow.fire("RAID_TARGET_UPDATE")
end
local messages = {} -- { text, mark }
local current
local realMessage = BigWigsMessages.BigWigs_Message
BigWigsMessages.BigWigs_Message = function(self, text, a, b, c, d, e)
	table.insert(messages, { text = text, mark = markIn(BigWigsMobMarks:MessageText(current, text)) })
	return realMessage(self, text, a, b, c, d, e)
end
local function told(text)
	local n, mark = 0, nil
	for _, m in ipairs(messages) do if m.text == text then n, mark = n + 1, m.mark end end
	return n, mark
end

local count = 0
local function spawn(name, auras)
	count = count + 1
	local guid = string.format("0xF1300000%02X%06X", 10, count)
	world[guid] = { name = name, auras = auras or {} }
	return guid
end
local m, L
local function start(name, superwow)
	if m and BigWigs:IsModuleActive(m) then BigWigs:DisableModule(m:ToString()) end
	for id in pairs(candybar.var.handlers) do candybar:Unregister(id) end
	wow.update(16, 1) -- (the longest throttle)
	SUPERWOW_VERSION = superwow ~= false and "1.5" or nil
	world, marks, tokens, messages = {}, {}, {}, {}
	m = BigWigs:GetModule(name)
	wow.ok(m, name)
	current = m
	L = AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
	BigWigs:EnableModule(m:ToString())
	m:Engage()
	messages = {}
end
local function cast(guid, spell, action, target) wow.fire("UNIT_CASTEVENT", guid, target or "0x0000000000000000", action or "CAST", spell, 1500) end

----------------------------------------------------------------- the bars
-- sync: its name without the revision; line: { event, text } in the chat; later: how long after the
-- cast its other bar comes
local cases = {
	{ "Anubisath Warder", "Anubisath Warder", 26070, "START", "WarderFear", "bar_fearCast", cd = "bar_fearCd", later = 1.6,
		line = { "CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "trigger_fear" }, say = "msg_foundFear", each = true },
	{ "Anubisath Warder", "Anubisath Warder", 26069, "START", "WarderSilence", "bar_silenceCast", cd = "bar_silenceCd", later = 1.6 },
	{ "Anubisath Warder", "Anubisath Warder", 26071, "START", "WarderRoots", "bar_rootsCast", cd = "bar_rootsCd", later = 1.6 },
	{ "Anubisath Warder", "Anubisath Warder", 26072, "START", "WarderDust", "bar_dustCast", cd = "bar_dustCd", later = 1.6 },
	{ "Qiraji Champion", "Qiraji Champion", 19134, "CAST", "QirajiChampionFear", "bar_fear" },
	{ "Gurubashi Berserker", "Gurubashi Berserker", 16508, "CAST", "BerserkerDebuff", "bar_fear" },
	{ "Gurubashi Berserker", "Gurubashi Berserker", 11130, "CAST", "BerserkerKnockBack", "bar_knockAway" },
	{ "Gurubashi Berserker", "Gurubashi Berserker", 15588, "CAST", "BerserkerThunderclap", "bar_thunderclap" },
	{ "Dark Rider Champion", "Dark Rider Champion", 57066, "START", "DarkRiderChampionReaverstorm", "bar_reaverstormCast", cd = "bar_reaverstormCd", later = 1.6 },
	{ "Phantom Servant", "Phantom Servant", 57062, "CAST", "PhantomServantPhantomScream2", "bar_phantomScreamCd" },
	{ "Sanctum Wyrm", "Sanctum Wyrm", 24099, "CAST", "SanctumWyrmVolley", "bar_volley" },
	{ "Sanctum Dragonkin", "Sanctum Dragonkin", 27564, "CAST", "SanctumDragonkinReflect", "bar_reflect",
		line = { "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "trigger_reflect" } },
	{ "Anub'Rekhan", "Crypt Guard", 28991, "CAST", "AnubWeb", "bar_webCd" },
	{ "Anubisath Defender", "Anubisath Defender", 26554, "CAST", "DefenderThunderclap", "bar_thunderClap", say = "msg_thunderClap",
		line = { "CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "trigger_thunderClap" } },
	{ "Anubisath Defender", "Anubisath Defender", 26555, "CAST", "DefenderShadowstorm", "bar_shadowStorm", say = "msg_shadowStorm" },
	{ "Anubisath Defender", "Anubisath Defender", 26558, "CAST", "DefenderMeteor", "bar_meteor", say = "msg_meteor" },
	{ "Anubisath Defender", "Anubisath Defender", 25698, "CAST", "DefenderExplode", "bar_explode", say = "msg_explode",
		line = { "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "trigger_explode" } },
	{ "Anubisath Guardian", "Anubisath Guardian", 26554, "CAST", "GuardianThunderclap", "bar_thunderClap", say = "msg_thunderClap" },
	{ "Anubisath Guardian", "Anubisath Guardian", 26546, "CAST", "GuardianShadowstorm", "bar_shadowStorm", say = "msg_shadowStorm" },
	{ "Anubisath Guardian", "Anubisath Guardian", 24340, "CAST", "GuardianMeteor", "bar_meteor", say = "msg_meteor" },
	{ "Anubisath Guardian", "Anubisath Guardian", 25698, "CAST", "GuardianExplode", "bar_explode", say = "msg_explode" },
	{ "Kara Trash", "Crumbling Protector", 57652, "START", "SelfDestruct", "bar_self_destruct" },
	{ "Timbermaw Trash", "Withermaw Ursa", 52768, "START", "THUrsaRoar", "bar_ursa_roar",
		line = { "CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "trigger_ursa_roar" } },
	{ "Timbermaw Trash", "Corruption of Loktanag", 52794, "START", "THCorruptionEuyonaliaCast", "bar_corruption_euyonaliaCast",
		line = { "CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "trigger_corruption_euyonaliaCast" } },
	-- messages only
	{ "Anub'Rekhan", "Crypt Guard", 28747, "CAST", "AnubEnrage", nil, say = "msg_enrage",
		line = { "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "trigger_enrage" } },
	{ "Anubisath Defender", "Anubisath Defender", 8269, "CAST", "DefenderEnrage", nil, say = "msg_enrage" },
	{ "Anubisath Guardian", "Anubisath Guardian", 8269, "CAST", "GuardianEnrage", nil, say = "msg_enrage" },
	{ "Hive'Zara Soldier", "Hive'Zara Soldier", 22857, "CAST", "HiveZaraSoldierRetaliationGain", nil, say = "msg_retaliationGain",
		line = { "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "trigger_retaliationGain" } },
	{ "Timbermaw Trash", "Withermaw Pathfinder", 52773, "CAST", "THPathfinderIllumination", nil, say = "msg_pathfinder_illumination" },
	{ "Timbermaw Trash", "Withermaw Ursa", 52767, "CAST", "THUrsaCommand", nil, say = "msg_ursa_command",
		line = { "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "trigger_ursa_command" } },
	{ "Timbermaw Trash", "Son of Ursol", 52761, "CAST", "THSonRage", nil, say = "msg_son_rage",
		line = { "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "trigger_son_rage" } },
}

for _, case in ipairs(cases) do
	local c = case
	local name, mob, spell, action = c[1], c[2], c[3], c[4]
	local label = name .. ", " .. (c[6] or c.say)
	local function begin(superwow)
		start(name, superwow)
		m.db.profile[m.mobCastSpells[spell].option] = true -- (some are off by default)
		return c[6] and L[c[6]], c.say and L[c.say]
	end
	local function sync() m:TriggerEvent("BigWigs_RecvSync", c[5] .. m.revision, "", "Bob") end

	wow.test(label .. ": its mark, followed while the bar runs; a second one beside it", function()
		local bar, say = begin()
		local a, b = spawn(mob), spawn(mob)
		setMark(8, a); setMark(3, b)
		cast(a, spell, action)
		if say then
			local n, mark = told(say)
			wow.eq(n, 1, "one message"); wow.eq(mark, 8, "with its mark")
		end
		if bar then
			wow.eq(markOn(bar), 8, "skull")
			setMark(7, a); wow.eq(markOn(bar), 7, "changed")
			setMark(nil, a); wow.eq(markOn(bar), false, "taken off")
			setMark(8, a); wow.eq(markOn(bar), 8, "put back")
			wow.advance(0.3)
			cast(b, spell, action)
			wow.eq(markOn(bar), 8, "the first keeps its bar")
			wow.eq(markOn(bar .. " 2"), 3, "the second has its own")
			wow.eq(markOn(bar .. " 3"), nil)
		end
		if c.later then
			wow.advance(c.later)
			wow.eq(markOn(L[c.cd]), 8, "cooldown of the first")
			wow.eq(markOn(L[c.cd] .. " 2"), 3, "cooldown of the second")
		end
		if say then
			local n, mark = told(say)
			wow.eq(n, c.each and 2 or 1, "told once in a while, not once for each")
			if c.each then wow.eq(mark, 3) end
		end
	end)

	wow.test(label .. ": a sync alone, no telling which one: no mark", function()
		local bar, say = begin()
		setMark(8, spawn(mob)); spawn(mob)
		sync()
		wow.advance(0.2)
		if bar then wow.eq(markOn(bar), false) wow.eq(markOn(bar .. " 2"), nil) end
		if say then
			local n, mark = told(say)
			wow.eq(n, 1); wow.eq(mark, false)
		end
	end)

	if c.line then
		wow.test(label .. ": the line of the chat, then the cast: shown once, with the mark", function()
			local bar, say = begin()
			local a = spawn(mob)
			spawn(mob)
			setMark(5, a)
			wow.fire(c.line[1], L[c.line[2]])
			cast(a, spell, action)
			wow.advance(0.5)
			sync() -- (another player's, late)
			wow.advance(0.5)
			if bar then wow.eq(markOn(bar), 5) wow.eq(markOn(bar .. " 2"), nil) end
			if say then
				local n, mark = told(say)
				wow.eq(n, 1); wow.eq(mark, 5)
			end
		end)
	end

	wow.test(label .. ": without SuperWoW, at once and plain", function()
		local bar, say = begin(false)
		setMark(8, spawn(mob))
		sync()
		if bar then wow.eq(markOn(bar), false) end
		if say then
			local n, mark = told(say)
			wow.eq(n, 1); wow.eq(mark, false)
		end
	end)
end
SUPERWOW_VERSION = "1.5"

wow.test("the same monster keeps its bar; the bar of a dead one is used again; other casts are nothing", function()
	start("Phantom Servant")
	local bar = L["bar_phantomScreamCd"]
	local a, b, d = spawn("Phantom Servant"), spawn("Phantom Servant"), spawn("Phantom Servant")
	setMark(1, a); setMark(2, b); setMark(4, d)
	cast(a, 57062); cast(b, 57062)
	wow.advance(6)
	cast(b, 57062)
	wow.eq(markOn(bar), 1); wow.eq(markOn(bar .. " 2"), 2); wow.eq(markOn(bar .. " 3"), nil)
	world[a].dead = true
	cast(d, 57062)
	wow.eq(markOn(bar), 4, "the bar of the dead one"); wow.eq(markOn(bar .. " 3"), nil)
	wow.advance(30)
	cast(b, 57062)
	wow.eq(markOn(bar), 2, "alone again: the plain text")
	wow.advance(30)
	cast(spawn("Somebody Else"), 57062); cast(b, 57062, "START"); cast(b, 1); cast("0xF1300000AA00FFFF", 57062)
	wow.eq(markOn(bar), nil)
end)

wow.test("the option off: nothing", function()
	start("Phantom Servant")
	m.db.profile.phantomscream = false
	cast(spawn("Phantom Servant"), 57062)
	m:TriggerEvent("BigWigs_RecvSync", "PhantomServantPhantomScream2" .. m.revision, "", "Bob")
	wow.advance(1)
	wow.eq(markOn(L["bar_phantomScreamCd"]), nil)
	m.db.profile.phantomscream = true
end)

----------------------------------------------------------------- the others
wow.test("Deathknight Captains: whirlwinds and cooldowns side by side, the dead one has none", function()
	start("Deathknight Captain")
	local a, b, d = spawn("Deathknight Captain"), spawn("Deathknight Captain"), spawn("Deathknight Captain")
	setMark(8, a); setMark(7, b); setMark(6, d)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", L["trigger_whirlwind"])
	cast(a, 28334, "CHANNEL")
	wow.advance(1.2)
	cast(b, 28334, "CHANNEL")
	cast(d, 28334, "CHANNEL")
	wow.eq(markOn(L["bar_whirlwind1"]), 8); wow.eq(markOn(L["bar_whirlwind2"]), 7); wow.eq(markOn("Whirlwind 3"), 6)
	wow.advance(4)
	world[b].dead = true
	wow.advance(0.9)
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", L["trigger_whirlwindFade"])
	wow.advance(1.5)
	wow.eq(markOn(L["bar_whirlwindCd1"]), 8); wow.eq(markOn(L["bar_whirlwindCd2"]), nil); wow.eq(markOn("Whirlwind CD 3"), 6)
	setMark(5, a); wow.eq(markOn(L["bar_whirlwindCd1"]), 5)
end)

wow.test("Deathknight Captains: syncs only, no mark", function()
	for _, superwow in ipairs({ true, false }) do
		start("Deathknight Captain", superwow)
		setMark(8, spawn("Deathknight Captain"))
		m:TriggerEvent("BigWigs_RecvSync", "DkCapWW" .. m.revision, "", "Bob")
		wow.advance(0.2)
		wow.eq(markOn(L["bar_whirlwind1"]), false)
		wow.advance(5.8)
		m:TriggerEvent("BigWigs_RecvSync", "DkCapWWEnd" .. m.revision, "", "Bob")
		wow.eq(markOn(L["bar_whirlwindCd1"]), false)
	end
	SUPERWOW_VERSION = "1.5"
end)

wow.test("Living Monstrosity: the totem's message has the mark of the one that casts", function()
	start("Living Monstrosity")
	local a = spawn("Living Monstrosity")
	setMark(8, spawn("Living Monstrosity")); setMark(4, a)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", L["trigger_totemUp"])
	cast(a, 28294)
	wow.advance(0.3)
	local n, mark = told(L["msg_totemUp"])
	wow.eq(n, 1); wow.eq(mark, 4)
	-- the line without the event
	start("Living Monstrosity")
	setMark(8, spawn("Living Monstrosity"))
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", L["trigger_totemUp"])
	wow.advance(0.3)
	n, mark = told(L["msg_totemUp"])
	wow.eq(n, 1); wow.eq(mark, false)
end)

for _, name in ipairs({ "Anubisath Defender", "Anubisath Guardian" }) do
	local mob = name
	local prefix = mob == "Anubisath Defender" and "Defender" or "Guardian"
	local function reflect(which) m:TriggerEvent("BigWigs_RecvSync", prefix .. which .. "Reflect" .. m.revision, "", "Bob") end
	wow.test(mob .. ": a reflection is of the only one that has it", function()
		start(mob)
		local a, b = spawn(mob, { 13022 }), spawn(mob, { 19595, 0 })
		setMark(8, a); setMark(7, b)
		reflect("Arcane")
		wow.eq(markOn(L["bar_fireArcaneReflect"]), 8)
		setMark(2, a); wow.eq(markOn(L["bar_fireArcaneReflect"]), 2)
		reflect("Shadow")
		wow.eq(markOn(L["bar_shadowFrostReflect"]), 7)
		wow.eq(markOn(L["bar_fireArcaneReflect"]), 2, "the bar of the other one stays")
	end)
	wow.test(mob .. ": two with the same reflection, or auras that can't be read: no mark, one bar", function()
		start(mob)
		setMark(8, spawn(mob, { 13022 })); spawn(mob, { 13022 })
		reflect("Arcane")
		wow.eq(markOn(L["bar_fireArcaneReflect"]), false)
		reflect("Shadow")
		wow.eq(markOn(L["bar_shadowFrostReflect"]), false)
		wow.eq(markOn(L["bar_fireArcaneReflect"]), nil, "replaced, as before")
		start(mob)
		setMark(8, spawn(mob, { 13022 }))
		world[spawn(mob)].auras = nil
		reflect("Arcane")
		wow.eq(markOn(L["bar_fireArcaneReflect"]), false)
	end)
end

wow.test("Anubisath Sentinels: the mark itself in place of its name, then as it changes", function()
	start("Anubisath Sentinel")
	local a = spawn("Anubisath Sentinel", { 25777 })
	spawn("Anubisath Sentinel", { 2834 })
	setMark(8, a)
	local function sync(which, rest) m:TriggerEvent("BigWigs_RecvSync", "Sentinel" .. which .. m.revision, rest, "Bob") end
	sync("Thorns", "Skull")
	wow.eq(markOn("Skull has Thorns"), nil)
	wow.eq(markOn("Sentinel has Thorns"), 8)
	setMark(1, a); wow.eq(markOn("Sentinel has Thorns"), 1)
	-- no mark yet: the only one that has it; it gets one later
	sync("Thunderclap", "NoIcon")
	wow.eq(markOn("Sentinel has Thunderclap"), false)
	for guid in pairs(world) do if guid ~= a then setMark(3, guid) end end
	wow.eq(markOn("Sentinel has Thunderclap"), 3)
	-- two have it, neither with the mark told
	spawn("Anubisath Sentinel", { 2147 }); spawn("Anubisath Sentinel", { 2147 })
	sync("Mend", "Cross")
	wow.eq(markOn("Cross has Mending"), false, "as before")
	-- the one with this mark does not have it
	sync("Manaburn", "Star")
	wow.eq(markOn("Star has Mana Burn"), false)
	m:ResetAllBars()
	wow.eq(markOn("Sentinel has Thorns"), nil); wow.eq(markOn("Cross has Mending"), nil)
end)

wow.test("Anubisath Sentinels: marks not shown, or no SuperWoW: the name of the mark", function()
	for _, superwow in ipairs({ true, false }) do
		start("Anubisath Sentinel", superwow)
		setMark(8, spawn("Anubisath Sentinel", { 25777 }))
		BigWigsMobMarks.db.profile.show = not superwow
		m:TriggerEvent("BigWigs_RecvSync", "SentinelThorns" .. m.revision, "Skull", "Bob")
		wow.eq(markOn("Skull has Thorns"), false)
	end
	BigWigsMobMarks.db.profile.show = true
	SUPERWOW_VERSION = "1.5"
end)

wow.test("Qiraji Mindslayer under 20%: the one seen; told by another, the only one that low", function()
	local function told20() return told(L["msg_disorientSoon"]) end
	start("Qiraji Mindslayer")
	local a, b = spawn("Qiraji Mindslayer"), spawn("Qiraji Mindslayer")
	setMark(8, a); setMark(7, b)
	world[a].hp, world[b].hp = 15, 10
	tokens.target = b
	wow.fire("UNIT_HEALTH", "target")
	local n, mark = told20(); wow.eq(n, 1); wow.eq(mark, 7)
	start("Qiraji Mindslayer")
	a, b = spawn("Qiraji Mindslayer"), spawn("Qiraji Mindslayer")
	setMark(8, a); setMark(7, b)
	world[a].hp = 15
	local function sync() m:TriggerEvent("BigWigs_RecvSync", "MindslayerDisorientSoon" .. m.revision, "", "Bob") end
	sync()
	n, mark = told20(); wow.eq(n, 1); wow.eq(mark, 8)
	world[b].hp = 5
	wow.advance(6)
	sync()
	n, mark = told20(); wow.eq(n, 2); wow.eq(mark, false, "two of them")
end)

wow.test("Manascale Drakes: the mark of the one pulled; two pulled: one pair of bars, no mark", function()
	start("Kara Trash")
	m.db.profile.frigid_mana_breath = true
	local a, b = "0xF13000F1F4270001", "0xF13000F1F4270002"
	world[a], world[b] = { name = "Manascale Drake" }, { name = "Manascale Drake" }
	setMark(8, a); setMark(7, b)
	wow.fire("UNIT_FLAGS", a)
	wow.eq(markOn(L.bar_frigid_mana_breath), 8)
	setMark(6, a); wow.eq(markOn(L.bar_frigid_mana_breath), 6)
	wow.fire("UNIT_FLAGS", b)
	wow.eq(markOn(L.bar_frigid_mana_breath), false)
end)

wow.test("Withermaw Blessing: the mark of the one that gets it", function()
	start("Timbermaw Trash")
	local shaman, other = spawn("Withermaw Shaman"), spawn("Withermaw Ursa")
	setMark(8, shaman); setMark(7, other)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Withermaw Ursa gains Withermaw Blessing.")
	cast(shaman, 52789, "CAST", other)
	wow.advance(0.3)
	local n, mark = told(string.format(L["msg_shaman_blessing"], "Withermaw Ursa"))
	wow.eq(n, 1); wow.eq(mark, 7)
	-- the event does not tell the target
	wow.advance(5)
	messages = {}
	wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Withermaw Shaman gains Withermaw Blessing.")
	cast(shaman, 52789)
	wow.advance(0.3)
	n, mark = told(string.format(L["msg_shaman_blessing"], "Withermaw Shaman"))
	wow.eq(n, 1); wow.eq(mark, false)
end)

wow.test("Rend and Gyth: each text the mark of its own", function()
	start("Warchief Rend Blackhand")
	setMark(8, spawn("Gyth")); setMark(6, spawn("Warchief Rend Blackhand"))
	m:Flamebreath(); m:Whirlwind(); m:Enrage(); m:Freeze()
	wow.eq(markOn(L["bar_flamebreathCast"]), 8)
	wow.eq(markOn(L["bar_whirlwindCast"]), 6)
	setMark(5, marks[6]); wow.eq(markOn(L["bar_whirlwindCast"]), 5)
	local _, mark = told(L["msg_enrage"]); wow.eq(mark, 6)
	_, mark = told(L["msg_freeze"]); wow.eq(mark, 8)
	spawn("Gyth")
	wow.advance(1.1)
	wow.eq(markOn(L["bar_flamebreathCast"]), false, "two of this name")
end)

wow.test("Mar'li: the spider's skull in the message, unless there are several", function()
	for spiders = 1, 2 do
		start("High Priestess Mar'li")
		local a = spawn("Spawn of Mar'li")
		if spiders == 2 then spawn("Spawn of Mar'li") end
		m:SpidersSpawn()
		wow.advance(0.2)
		setMark(8, a) -- (the leader's, back from the server)
		wow.advance(0.3)
		local n, mark = told(L["msg_spidersSpawn"])
		wow.eq(n, 1); wow.eq(mark, spiders == 1 and 8 or false)
	end
end)

wow.test("a new fight forgets the monsters of the last one", function()
	start("Phantom Servant")
	local a = spawn("Phantom Servant")
	setMark(8, a)
	cast(a, 57062)
	m:Disengage()
	wow.advance(1)
	m:Engage()
	m:TriggerEvent("BigWigs_RecvSync", "PhantomServantPhantomScream2" .. m.revision, "", "Bob")
	wow.advance(0.2)
	wow.eq(markOn(L["bar_phantomScreamCd"]), false)
end)
