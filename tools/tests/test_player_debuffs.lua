-- From the addon folder:
--   wowtest . Raids/MC Raids/BWL Raids/Naxxramas tools/tests/test_player_debuffs.lua
-- What a module shows for a debuff on a player (bar, sign, area, world icon, alert at its
-- end) lasts as long as the debuff, not as long as the fight (Plugins/PlayerDebuffs.lua).
-- The real bars, signs, areas and icons, on a simulated world and DucielPerf.

local world, raid, models, nextId = {}, {}, {}, 0
local superwow = true
local ME = "0x0000000000000001"
world[ME] = { name = "Tester", debuffs = {} }

local function guidFor(unit)
	if type(unit) ~= "string" then return nil end
	if string.sub(unit, 1, 2) == "0x" then return unit end
	unit = string.lower(unit)
	if unit == "player" then return ME end
	local _, _, n = string.find(unit, "^raid(%d+)$")
	return n and raid[tonumber(n)] or nil
end
local function U(unit)
	local guid = guidFor(unit)
	local u = guid and world[guid]
	if not u then return nil end
	if guid == unit and (u.away or not superwow) then return nil end
	return u
end
UnitName = function(unit) local u = U(unit); return u and u.name or nil end
UnitExists = function(unit)
	if not U(unit) then return nil end
	return 1, superwow and guidFor(unit) or nil
end
UnitIsDead = function(unit) local u = U(unit); return u and u.dead and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitIsVisible = function(unit) local u = U(unit); return u and not u.away and 1 or nil end
UnitBuff = function() return nil end
UnitDebuff = function(unit, i)
	local u = U(unit)
	local id = u and not u.away and u.debuffs[i]
	if id then
		return id == 20475 and "Interface\\Icons\\INV_Enchant_EssenceAstralSmall" or "Interface\\Icons\\Spell_Shadow_CallofBone",
			1, nil, superwow and id or nil
	end
end
UnitGUID, GetUnitField = nil, nil
GetNumRaidMembers = function() return table.getn(raid) end
GetNumPartyMembers = function() return 0 end
-- (the version query looks for the player in the roster)
GetRaidRosterInfo = function(i) return i == 1 and "Tester" or UnitName("raid" .. i), 0, 1, 60, "Warrior", "WARRIOR", "" end
IsRaidLeader = function() return nil end
IsRaidOfficer = function() return nil end
local said = {}
SendChatMessage = function(text) table.insert(said, text) end

local function spawn(kind, guid, t)
	nextId = nextId + 1
	models[nextId] = { kind = kind, guid = guid, ends = t and t > 0 and GetTime() + t or nil }
	return nextId
end
local function frame()
	for id, m in pairs(models) do
		local u = m.guid and world[m.guid]
		if m.kind == "icon" and (not u or u.away or u.dead or m.ends and GetTime() >= m.ends) then models[id] = nil end
	end
end
DP_AttachIcon = function(spec, unit)
	local u = world[guidFor(unit) or ""]
	if not u or u.away or u.dead then return nil, "no unit" end
	return spawn("icon", guidFor(unit), spec.duration)
end
DP_UpdateIcon = function(id, spec)
	if not models[id] then return nil, "no model" end
	models[id].ends = spec.duration and spec.duration > 0 and GetTime() + spec.duration or models[id].ends
	return 1
end
DP_ModelExists = function(id) frame(); return models[id] and 1 or nil end
DP_RemoveModel = function(id) models[id] = nil; return 1 end
DP_GetModelStats = function() return { iconVersion = 1 } end
DP_SpawnModel = function() return spawn("area") end
DP_ShapeModelPath = function() return "shape" end
DP_AttachModel = function(id, unit) models[id].guid = guidFor(unit); return 1 end
DP_ScanCreatures = function() return 0 end

local function shown(kind, guid)
	frame()
	local n = 0
	for _, m in pairs(models) do if m.kind == kind and (not guid or m.guid == guid) then n = n + 1 end end
	return n
end

----------------------------------------------------------------- the real modules
local sounds, messages = {}, {}
local function module(name)
	local m = BigWigs:GetModule(name)
	wow.ok(m, name)
	m.Sync = function(self, s) -- only a module that is on hears a sync
		local _, _, sync, rest = string.find(s, "^(%S+)%s*(.*)$")
		if BigWigs:IsModuleActive(self) then self:BigWigs_RecvSync(sync, rest ~= "" and rest or nil, "Tester") end
	end
	m.Sound = function(_, s) table.insert(sounds, s) end
	m.Message = function(_, s) messages[s] = true end
	if not m.db.profile then m.db.profile = {} end
	return m
end
local geddon, grob = module("Baron Geddon"), module("Grobbulus")
local alch, razor = module("Blackwing Alchemist"), module("Razorgore the Untamed")
local vael, emeriss, kazzak = module("Vaelastrasz the Corrupt"), module("Emeriss"), module("Lord Kazzak")
local ALL = { geddon, grob, alch, razor, vael, emeriss, kazzak }

local function bar(m, text) return BigWigsBars:GetBarStatus(m, text) and true or false end
local function sign()
	local t = BigWigsWarningSign:GetShown()
	return t ~= "" and string.lower(t) or nil
end
local function wait(s) wow.advance(s, 0.05) end
-- a line of the combat log: the modules that are on hear it, and the plugins always
local function log(event, line)
	for _, m in ipairs(ALL) do
		if BigWigs:IsModuleActive(m) and m.Event then m:Event(line) end
	end
	wow.fire(event, line)
end
local function fade(aura, name)
	log(name == "you" and "CHAT_MSG_SPELL_AURA_GONE_SELF" or "CHAT_MSG_SPELL_AURA_GONE_OTHER", aura .. " fades from " .. name .. ".")
end
local function player(n, name, debuff)
	local guid = string.format("0x00000000000000%02X", 16 + n)
	world[guid] = { name = name, debuffs = { debuff } }
	raid[n] = guid
	return guid
end
local function reset(sw, emphasize)
	BigWigs:ToggleActive(true)
	superwow = sw
	SUPERWOW_VERSION = sw and "1.5" or nil
	BigWigsPlayerDebuffs:RemoveAll()
	BigWigsWorldIcons:HideAll()
	BigWigsAreas:RemoveAll()
	BigWigsBars.db.profile.emphasize = emphasize ~= false
	for _, m in ipairs(ALL) do
		BigWigs:EnableModule(m:ToString(), true)
		m:Disengage()
		m.engaged, m.db.profile.worldicons = true, true
	end
	BigWigsPlayerDebuffs:RemoveAll()
	BigWigsWarningSign:BigWigs_HideWarningSign("", true)
	wait(1)
	world, raid, models, said, sounds, messages = {}, {}, {}, {}, {}, {}
	world[ME] = { name = "Tester", debuffs = {} }
end
-- both ways a fight ends with the module off / still on
local function kill(m) m:Victory() end
local function wipe(m) BigWigs:BigWigs_RebootModule(m:ToString()) end
local CD = "Next Living Bomb"

local function each(f)
	for _, sw in ipairs({ true, false }) do
		for _, emphasize in ipairs({ true, false }) do f(sw, emphasize) end
	end
end

wow.test("Geddon dies with a bomb on a player: bar, area and icon stay until it fades", function()
	each(function(sw, emphasize)
		reset(sw, emphasize)
		local a = player(1, "Anna", 20475)
		geddon:Event("Anna is afflicted by Living Bomb.")
		geddon:Inferno()
		wait(1)
		wow.ok(bar(geddon, "Anna Bomb!")); wow.ok(bar(geddon, "Inferno!"), "boss bar up")
		wow.eq(shown("icon", a), 1); wow.ok(shown("area", a) >= 1)
		kill(geddon)
		wow.ok(not BigWigs:IsModuleActive(geddon), "module off")
		wait(3)
		wow.ok(bar(geddon, "Anna Bomb!"), "the bomb's bar stays")
		wow.ok(not bar(geddon, "Inferno!"), "the boss's bars go")
		wow.eq(shown("icon", a), 1); wow.eq(shown("area"), 1, "the bomb's area, not the Inferno")
		fade("Living Bomb", "Anna")
		wow.ok(not bar(geddon, "Anna Bomb!"))
		wow.eq(shown("icon"), 0); wow.eq(shown("area"), 0)
	end)
end)

wow.test("the bomb on you: your sign stays after the boss's death, and goes at its end", function()
	each(function(sw, emphasize)
		reset(sw, emphasize)
		world[ME].debuffs = { 20475 }
		geddon:Event("You are afflicted by Living Bomb.")
		wait(1)
		kill(geddon)
		wait(2)
		wow.eq(sign(), "interface\\icons\\inv_enchant_essenceastralsmall")
		wow.ok(bar(geddon, "Tester Bomb!"))
		grob:Disengage() -- another module ends meanwhile
		wow.ok(sign(), "still there")
		fade("Living Bomb", "you")
		wow.eq(sign(), nil); wow.ok(not bar(geddon, "Tester Bomb!"))
	end)
end)

wow.test("a sign of the boss goes with the fight, whatever debuffs are up", function()
	reset(true)
	player(1, "Anna", 20475)
	geddon:Event("Anna is afflicted by Living Bomb.")
	geddon:WarningSign("Spell_Nature_WispSplode", 5)
	kill(geddon)
	wow.eq(sign(), nil)
	wow.ok(bar(geddon, "Anna Bomb!"))
end)

wow.test("the player dies after the boss: everything goes", function()
	each(function(sw, emphasize)
		reset(sw, emphasize)
		local a = player(1, "Anna", 20475)
		local b = player(2, "Bert", 20475)
		geddon:Event("Anna is afflicted by Living Bomb.")
		geddon:Event("Bert is afflicted by Living Bomb.")
		wait(1); kill(geddon)
		world[a].dead, world[a].debuffs = true, {}
		wait(2)
		wow.ok(not bar(geddon, "Anna Bomb!")); wow.eq(shown("icon", a), 0); wow.eq(shown("area", a), 0)
		wow.ok(bar(geddon, "Bert Bomb!"), "the other one's stay"); wow.eq(shown("icon", b), 1)
	end)
end)

wow.test("dispelled, the fade line missed: seen on the player's debuffs", function()
	for _, sw in ipairs({ true, false }) do
		reset(sw)
		local a = player(1, "Anna", 20475)
		geddon:Event("Anna is afflicted by Living Bomb.")
		wait(1); kill(geddon); wait(1)
		wow.ok(bar(geddon, "Anna Bomb!"))
		world[a].debuffs = {}
		wait(1)
		wow.ok(not bar(geddon, "Anna Bomb!")); wow.eq(shown("icon"), 0)
	end
end)

wow.test("nothing heard, player out of range or offline: over with the debuff's duration", function()
	each(function(sw, emphasize)
		reset(sw, emphasize)
		local a = player(1, "Anna", 28169)
		grob:Event("Anna is afflicted by Mutating Injection.")
		wait(2); kill(grob)
		world[a].away = true
		wait(3)
		wow.ok(bar(grob, "Anna Injected"), "not taken for a fade")
		wait(8)
		wow.ok(not bar(grob, "Anna Injected"))
		wow.ok(not BigWigsPlayerDebuffs:KeepsBar(grob, "Anna Injected"))
		wow.eq(shown("icon"), 0); wow.eq(shown("area"), 0)
	end)
end)

wow.test("Grobbulus dead: the alert at the end of your injection still comes, once", function()
	for _, how in ipairs({ kill, wipe }) do
		reset(true)
		world[ME].debuffs = { 28169 }
		grob:Event("You are afflicted by Mutating Injection.")
		wait(5); how(grob)
		said, sounds = {}, {}
		wait(1); wow.eq(table.getn(said), 0); wow.eq(table.getn(sounds), 0)
		world[ME].debuffs = {}
		fade("Mutating Injection", "you")
		wow.eq(table.concat(said, "/"), "Poison Cloud under Me!")
		wow.eq(table.concat(sounds, "/"), "Long")
		wow.eq(sign(), "interface\\icons\\spell_holy_renew")
		wait(2)
		wow.eq(table.getn(said), 1); wow.eq(sign(), nil)
	end
end)

wow.test("Grobbulus dead, then you too: no alert", function()
	reset(true)
	world[ME].debuffs = { 28169 }
	grob:Event("You are afflicted by Mutating Injection.")
	wait(1); kill(grob); said = {}
	world[ME].dead, world[ME].debuffs = true, {}
	wait(2)
	wow.eq(table.getn(said), 0); wow.ok(not bar(grob, "Tester Injected"))
end)

wow.test("no new fight alert after the end: scheduled bars and messages are gone", function()
	reset(true)
	player(1, "Anna", 28169)
	grob:OnEngage()
	grob:Event("Anna is afflicted by Mutating Injection.")
	wait(1); kill(grob); messages = {}
	wait(2)
	wow.ok(bar(grob, "Anna Injected"))
	wow.ok(not bar(grob, "Enrage")); wow.ok(not bar(grob, "Poison Cloud CD"))
	wow.advance(720, 1)
	wow.eq(next(messages), nil)
end)

wow.test("wipe, then a new pull: the old debuff ends by itself, the new one starts anew", function()
	each(function(sw, emphasize)
		reset(sw, emphasize)
		local a, b = player(1, "Anna", 20475), player(2, "Bert", 20475)
		geddon:Event("Anna is afflicted by Living Bomb.")
		geddon:Event("Bert is afflicted by Living Bomb.")
		wait(2); wipe(geddon)
		wow.ok(BigWigs:IsModuleActive(geddon))
		wait(1)
		wow.ok(bar(geddon, "Anna Bomb!")); wow.ok(bar(geddon, "Bert Bomb!"))
		geddon.engaged = true; geddon:OnEngage()
		wow.ok(bar(geddon, CD), "the new pull's bars")
		fade("Living Bomb", "Anna")
		wow.ok(not bar(geddon, "Anna Bomb!")); wow.eq(shown("icon", a), 0)
		wow.ok(bar(geddon, "Bert Bomb!"))
		geddon:Event("Bert is afflicted by Living Bomb.") -- again, in the new fight
		wait(6)
		wow.ok(bar(geddon, "Bert Bomb!"), "the old one's end does not take it away")
		world[b].debuffs = {}
		fade("Living Bomb", "Bert")
		wow.ok(not bar(geddon, "Bert Bomb!")); wow.eq(shown("icon"), 0); wow.eq(shown("area"), 0)
		wipe(geddon)
		wow.ok(not bar(geddon, CD))
	end)
end)

wow.test("loading screen, BigWigs turned off: nothing left", function()
	for _, how in ipairs({ function() wow.fire("PLAYER_ENTERING_WORLD") end, function() BigWigs:ToggleActive(false) end }) do
		reset(true)
		world[ME].debuffs = { 20475 }
		geddon:Event("You are afflicted by Living Bomb.")
		wait(1); kill(geddon)
		wow.ok(bar(geddon, "Tester Bomb!")); wow.ok(sign())
		how()
		wow.ok(not bar(geddon, "Tester Bomb!")); wow.eq(sign(), nil)
		wow.eq(shown("icon"), 0); wow.eq(shown("area"), 0)
	end
	BigWigs:ToggleActive(true)
end)

wow.test("a fade of another debuff, or on another player, changes nothing", function()
	reset(true)
	player(1, "Anna", 20475); player(2, "Bert", 20475)
	geddon:Event("Anna is afflicted by Living Bomb.")
	wait(1); kill(geddon)
	fade("Renew", "Anna"); fade("Living Bomb", "Bert"); fade("Living Bomb", "you")
	wait(1)
	wow.ok(bar(geddon, "Anna Bomb!")); wow.eq(shown("icon"), 1)
end)

wow.test("RemoveBar and RemoveWarningSign end what DebuffBar and DebuffSign follow", function()
	reset(true)
	player(1, "Anna")
	geddon:DebuffBar("Test", "Anna", "Anna test", 60, "x")
	geddon:DebuffSign("Test", "Anna", "y", 60)
	geddon:RemoveBar("Anna test")
	geddon:RemoveWarningSign("y")
	wow.ok(not bar(geddon, "Anna test")); wow.eq(sign(), nil)
	-- a bar of the same text started afterwards, for something else, is not the debuff's
	geddon:Bar("Anna test", 60, "x")
	wow.ok(bar(geddon, "Anna test"))
	kill(geddon)
	wow.ok(not bar(geddon, "Anna test"), "goes with the fight")
end)

wow.test("stacks: only the last count stays, and goes at the fade", function()
	reset(true)
	player(1, "Anna")
	vael:FlameBreathDot("Anna 3"); wait(1); vael:FlameBreathDot("Anna 4")
	kill(vael); wait(1)
	wow.ok(not bar(vael, "Anna 3 Flame Breath DoT")); wow.ok(bar(vael, "Anna 4 Flame Breath DoT"))
	fade("Flame Breath", "Anna")
	wow.ok(not bar(vael, "Anna 4 Flame Breath DoT"))
end)

wow.test("its end not seen: bar, sign, area and icon stay 30 s after the fight at most", function()
	for _, how in ipairs({ kill, wipe }) do
		for _, time in ipairs({ 1800, 40, false }) do -- (false: an area and an icon without a duration)
			reset(true)
			local a = player(1, "Anna")
			geddon:DebuffBar("Test", "Anna", "Anna test", time or 60, "x")
			geddon:DebuffSign("Test", "Tester", "Test_Sign", time or 60)
			geddon:WorldIcon("test", "Anna", { spell = 1, debuff = "Test" }, time or nil)
			BigWigsAreas:Draw(geddon, "test", "Anna", { shape = "circle", radius = 5, aura = "Test" }, time or nil)
			wait(5)
			wow.eq(shown("icon", a), 1); wow.eq(shown("area", a), 1)
			how(geddon)
			wow.advance(28, 0.25)
			wow.ok(bar(geddon, "Anna test"), "bar still up"); wow.eq(sign(), "interface\\icons\\test_sign")
			wow.eq(shown("icon", a), 1, "icon still up"); wow.eq(shown("area", a), 1, "area still up")
			wow.advance(3, 0.25)
			wow.ok(not bar(geddon, "Anna test"), "bar gone"); wow.eq(sign(), nil)
			wow.eq(shown("icon"), 0, "icon gone"); wow.eq(shown("area"), 0, "area gone")
		end
	end
end)

wow.test("during the fight a debuff longer than 30 s stays shown", function()
	reset(true)
	player(1, "Anna")
	geddon:DebuffBar("Test", "Anna", "Anna test", 60, "x")
	wow.advance(50, 0.25); wow.ok(bar(geddon, "Anna test"))
	kill(geddon)
	wow.advance(8, 0.25); wow.ok(bar(geddon, "Anna test"), "its own end comes first")
	wow.advance(4, 0.25); wow.ok(not bar(geddon, "Anna test"))
end)

wow.test("an area still waiting for its player at the fight's end gives up after 30 s", function()
	reset(true)
	local a = player(1, "Anna")
	raid[1] = nil -- not found yet
	BigWigsAreas:Draw(geddon, "test", "Anna", { shape = "circle", radius = 5, aura = "Test" }, 120)
	wait(1); wow.eq(shown("area"), 0)
	kill(geddon)
	wow.advance(20, 0.25); raid[1] = a; wow.advance(2, 0.25)
	wow.eq(shown("area", a), 1, "drawn when the player is back")
	wow.advance(10, 0.25); wow.eq(shown("area"), 0, "30 s after the fight")
end)

-- the other modules whose area already outlived the fight: their bar too
local others = {
	{ vael, "Burning Adrenaline", "Anna Burning!", function(p) vael:OnEngage(); vael:AdrenalinePlayer(p) end },
	{ razor, "Conflagration", "Anna Conflagration", function(p) razor:ConflagratedArea(p); razor:Conflagration(p) end },
	{ emeriss, "Volatile Infection", "Anna Volatile Infection", function(p) emeriss:VolatileInfection(p) end },
	{ kazzak, "Mark of Kazzak", "Anna Mark of Kazzak", function(p) kazzak:MarkOfKazzak(p) end },
	{ kazzak, "Twisted Reflection", "Anna Twisted Reflect", function(p) kazzak:TwistedReflection(p) end, true },
	{ alch, "Alchemist's Fire", "Alchemist's Fire", function() alch:AlchemistsFire("Tester") end, false, true },
}
for _, o in ipairs(others) do
	local m, aura, text, start, noArea, onMe = o[1], o[2], o[3], o[4], o[5], o[6]
	wow.test(m:ToString() .. ": " .. aura, function()
		for _, how in ipairs({ kill, wipe }) do
			reset(true)
			player(1, "Anna")
			start("Anna")
			wait(1); wow.ok(bar(m, text), "bar: " .. text)
			how(m); wait(2)
			wow.ok(bar(m, text), "kept")
			if not noArea then wow.eq(shown("area"), 1) end
			fade(aura, onMe and "you" or "Anna")
			wow.ok(not bar(m, text), "gone"); wow.eq(shown("area"), 0)
		end
		-- and without any line
		reset(true)
		player(1, "Anna")
		start("Anna"); wait(1); kill(m)
		wow.advance(125, 0.5)
		wow.ok(not bar(m, text)); wow.eq(shown("area"), 0)
		wow.ok(not BigWigsPlayerDebuffs:KeepsBar(m, text))
	end)
end
