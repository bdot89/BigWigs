-- From the addon folder:
--   wowtest . Raids/AQ20 Raids/BWL Raids/Onyxia tools/tests/test_ground_lines.lua
-- The lines on the ground (Plugins/GroundLines.lua): from Buru to the player he chases,
-- from Ezzel to the player he charges. How they start, every way they end, and clients without
-- DP_SpawnLine. The real modules on a simulated raid.

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

----------------------------------------------------------------- the simulated world
local ME, ANNA, BERT, CARL = "0x0000000000000A00", "0x0000000000000A01", "0x0000000000000A02", "0x0000000000000A03"
local BOSS = "0xF130003C1A000001"
local CHARGE = 30205
local world, targets, raid = {}, {}, {}
local superwow = true
local function guidFor(u)
	if type(u) ~= "string" then return nil end
	if string.sub(u, 1, 2) == "0x" then
		if not superwow then error("Unknown unit name: " .. u) end
		local guid, more = string.sub(u, 1, 18), string.sub(u, 19)
		if more == "" then return world[guid] and guid end
		return world[guid] and not world[guid].away and world[guid].target
	end
	u = string.lower(u)
	if u == "player" then return ME end
	local _, _, n, more = string.find(u, "^raid(%d+)(.*)$")
	if n then
		if more == "" then return raid[tonumber(n)] end
		local t = targets["raid" .. n]
		return more == "target" and t or more == "targettarget" and world[t or ""] and world[t].target or nil
	end
end
local function C(u)
	local g = guidFor(u)
	local c = world[g or ""]
	-- (a raid member out of sight is still known by raidN, not by GUID)
	if c and c.away and string.sub(u, 1, 2) == "0x" then return nil end
	return c, g
end
UnitName = function(u) local c = C(u); return c and c.name or type(u) == "string" and string.len(u) == 18 and "Unknown" or nil end
UnitExists = function(u) local c, g = C(u); if c then return 1, superwow and g or nil end end
UnitIsDead = function(u) local c = C(u); return c and c.hp <= 0 and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitHealth = function(u) local c = C(u); return c and c.hp or 0 end
UnitHealthMax = function(u) return C(u) and 100 or 0 end
UnitClass = function() return "Warrior", "WARRIOR" end
UnitIsUnit = function(a, b) return guidFor(a) and guidFor(a) == guidFor(b) and 1 or nil end
UnitIsPlayer = function(u) local g = guidFor(u); return g and string.sub(g, 1, 6) == "0x0000" and 1 or nil end
UnitAffectingCombat = function(u) return C(u) and 1 or nil end
UnitBuff, UnitDebuff = function() return nil end, function() return nil end
GetNumRaidMembers = function() return table.getn(raid) end
GetNumPartyMembers = function() return 0 end
GetRaidRosterInfo = function(i) local c = world[raid[i] or ""]; if c then return c.name, 0, 1, 60, "Warrior", "WARRIOR", "" end end
IsRaidLeader, IsRaidOfficer = function() return nil end, function() return nil end
GetPlayerMapPosition = function() return 0, 0 end

----------------------------------------------------------------- the simulated DLL
local lines, nextId, spawned = {}, 0, 0
local function gone(l)
	for _, g in ipairs({ l.a, l.b }) do if world[g] and world[g].hp <= 0 then return true end end
end
local function spawnLine(a, b, spec)
	local x, y = guidFor(a), guidFor(b)
	if not x or not y then return nil, "no unit" end
	wow.ok(spec.untilDeath and not spec.check, "what the DLL is given")
	nextId, spawned = nextId + 1, spawned + 1
	lines[nextId] = { a = x, b = y }
	return nextId
end
local function shown()
	local list = {}
	for id, l in pairs(lines) do
		if gone(l) then
			lines[id] = nil
		elseif not world[l.a].away and not world[l.b].away then
			local one, two = world[l.a].name, world[l.b].name
			if two < one and l.a ~= BOSS then one, two = two, one end
			table.insert(list, one .. "-" .. two)
		end
	end
	return table.concat(list, " ")
end
DP_RemoveModel = function(id) wow.ok(id, "an id"); lines[id] = nil; return 1 end
DP_ModelExists = function(id) shown(); return lines[id] and 1 or nil end

local function start(name, how)
	how = how or {}
	for _, n in ipairs({ "Broodcommander Axelus", "Buru the Gorger", "Ezzel Darkbrewer" }) do BigWigs:DisableModule(n) end
	wow.eq(shown(), "", "nothing left when the module is off")
	superwow = how.superwow ~= false
	SUPERWOW_VERSION = superwow and "1.5" or nil
	DP_SpawnLine = how.dll ~= false and spawnLine or nil
	UnitGUID = CLASSIC_API_VERSION and superwow and function(u) local c, g = C(u); return c and g end or nil
	world = { [ME] = { name = "Tester", hp = 100 }, [ANNA] = { name = "Anna", hp = 100 }, [BERT] = { name = "Bert", hp = 100 },
		[CARL] = { name = "Carl", hp = 100 }, [BOSS] = { name = name, hp = 100 } }
	raid, targets, lines, spawned = { ME, ANNA, BERT, CARL }, { raid2 = BOSS }, {}, 0
	wow.advance(35, 1) -- (sync throttles)
	local m = BigWigs:GetModule(name)
	m.db.profile.groundline = true
	BigWigsAreas.db.profile.draw = true
	BigWigs:ToggleActive(true)
	BigWigs:EnableModule(name)
	m:Engage()
	wow.ok(m.engaged, "engaged")
	return m
end
local function wait(s) wow.advance(s, 0.05) end
local function cast(caster, target, action, spell, ms) wow.fire("UNIT_CASTEVENT", caster, target or "", action, spell, ms or 0) end

local AXELUS, BURU, EZZEL = "Broodcommander Axelus", "Buru the Gorger", "Ezzel Darkbrewer"

----------------------------------------------------------------- Ezzel
local function charge(g, ms)
	cast(BOSS, g, "START", CHARGE, ms or 8000)
	wow.fire("CHAT_MSG_RAID_BOSS_EMOTE", "Ton'Raka begins charging " .. world[g].name .. "!", EZZEL)
	wait(0.05) -- (his target comes a little after, recordings)
	world[BOSS].target = g
end
wow.test("Ezzel: from the cast to the charge", function()
	start(EZZEL)
	world[BOSS].target = CARL
	charge(ANNA)
	wow.eq(shown(), EZZEL .. "-Anna")
	wait(7.9)
	wow.eq(shown(), EZZEL .. "-Anna"); wow.eq(spawned, 1, "drawn once")
	cast(BOSS, ANNA, "CAST", CHARGE)
	wow.eq(shown(), "", "he has left")
	wait(0.6); charge(BERT) -- (he missed the pillar)
	wow.eq(shown(), EZZEL .. "-Bert", "the next one")
end)
wow.test("Ezzel: Curse of Tongues, 10 s", function()
	start(EZZEL); charge(ANNA, 10000); wait(9.8)
	wow.eq(shown(), EZZEL .. "-Anna")
	wait(1); wow.eq(shown(), "", "the end not seen")
end)
wow.test("Ezzel: interrupted, or he looks at someone else", function()
	start(EZZEL); charge(ANNA); wait(2)
	cast(BOSS, "", "FAIL", CHARGE); wow.eq(shown(), "")
	charge(BERT); wait(2); world[BOSS].target = CARL; wait(0.3); wow.eq(shown(), "")
end)
wow.test("Ezzel: the charged player dies, Ezzel dies, Ezzel out of sight", function()
	start(EZZEL)
	charge(ANNA); wait(1); world[ANNA].hp = 0; wow.eq(shown(), "", "at once")
	wait(0.3); world[ANNA].hp = 100; wait(1); wow.eq(shown(), "", "brought back to life")
	charge(BERT); wait(1); world[BOSS].away = true; wait(1); wow.eq(shown(), "")
	world[BOSS].away = nil; wait(0.3); wow.eq(shown(), EZZEL .. "-Bert", "back")
	world[BOSS].hp = 0; wait(0.3); wow.eq(shown(), "")
end)
wow.test("Ezzel: no target told, no line; his other spells draw nothing", function()
	start(EZZEL)
	cast(BOSS, "", "START", CHARGE, 8000); cast(BOSS, ANNA, "START", 30195, 2000); wait(1)
	wow.eq(spawned, 0)
end)

----------------------------------------------------------------- Axelus
wow.test("Axelus: the end of the chains and of the wound, without the final dot", function()
	local m = start(AXELUS)
	local sent = {}
	local sync = m.Sync
	m.Sync = function(_, text) table.insert(sent, text) end
	for _, spell in ipairs({ "Searing Chains", "Searing Wound" }) do
		wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", spell .. " fades from Anna.")
	end
	m.Sync = sync
	wow.eq(table.getn(sent), 2)
	for _, text in ipairs(sent) do wow.ok(string.find(text, " Anna$"), text) end
	wow.eq(spawned, 0, "no line: the spell shows its own chain")
end)

----------------------------------------------------------------- Buru
local function setTarget(g)
	world[BOSS].target = g
	if CLASSIC_API_VERSION and superwow then wow.fireGUID("UNIT_TARGET", BOSS) end
	wait(0.6) -- (without the event: looked at every 0.5 s)
end
local function emote(who) wow.fire("CHAT_MSG_MONSTER_EMOTE", "Buru the Gorger sets eyes on " .. who .. "!", BURU) end

wow.test("Buru: from the emote to the egg", function()
	start(BURU)
	emote("Anna")
	wow.eq(shown(), BURU .. "-Anna", "at once")
	setTarget(ANNA); wait(2)
	wow.eq(shown(), BURU .. "-Anna")
	setTarget(nil) -- (an egg exploded)
	wow.eq(shown(), "")
	wait(5); emote("Bert"); setTarget(BERT); wait(1)
	wow.eq(shown(), BURU .. "-Bert")
end)
wow.test("Buru: his target decides", function()
	start(BURU)
	setTarget(ANNA); wow.eq(shown(), BURU .. "-Anna", "no emote seen")
	setTarget(CARL); wow.eq(shown(), BURU .. "-Carl", "changes target")
	emote("Bert"); wait(1.2); wow.eq(shown(), BURU .. "-Carl", "a wrong name is corrected")
	setTarget(nil); wow.eq(shown(), "")
	emote("Bert"); wait(1.2); wow.eq(shown(), "", "nobody chased")
end)
wow.test("Buru: without SuperWoW nothing tells which monster he is: no line, no error", function()
	start(BURU, { superwow = false })
	emote("Anna"); setTarget(ANNA); wait(2)
	wow.eq(spawned, 0)
	setTarget(nil); wait(1); wow.eq(shown(), "")
end)
wow.test("Buru: an egg that explodes too far from him does not stop him", function()
	start(BURU)
	setTarget(ANNA)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Buru Egg's Explosion hits Buru the Gorger for 100.")
	wow.eq(shown(), "")
	wait(1.6); wow.eq(shown(), BURU .. "-Anna")
end)
wow.test("Buru: phase 2, no line any more", function()
	local m = start(BURU)
	setTarget(ANNA); m:Phase2()
	wow.eq(shown(), "")
	setTarget(BERT); emote("Carl"); wait(2)
	wow.eq(shown(), "")
end)
wow.test("Buru: the chased player dies, Buru dies, Buru out of sight", function()
	start(BURU)
	setTarget(ANNA); world[ANNA].hp = 0; wait(0.3); wow.eq(shown(), "")
	setTarget(BERT); wow.eq(shown(), BURU .. "-Bert")
	world[BOSS].away = true; wait(1); wow.eq(shown(), "")
	world[BOSS].away = nil; wait(1); wow.eq(shown(), BURU .. "-Bert")
	world[BOSS].hp = 0; wait(1); wow.eq(shown(), "")
end)

----------------------------------------------------------------- both
local function begin(name, how)
	local m = start(name, how)
	if name == EZZEL then charge(ANNA) else setTarget(ANNA) end
	return m
end
for _, name in ipairs({ EZZEL, BURU }) do
	for what, f in pairs({
		wipe = function(m) BigWigs:BigWigs_RebootModule(m:ToString()) end,
		victory = function(m) m:Victory() end,
		["module off"] = function(m) BigWigs:DisableModule(m:ToString()) end,
		["BigWigs off"] = function() BigWigs:ToggleActive(false) end,
		["option off"] = function(m) m.db.profile.groundline = false; wait(0.3) end,
		["Areas > Draw off"] = function() BigWigsAreas.db.profile.draw = false; wait(0.3) end,
	}) do
		wow.test(name .. ": " .. what, function()
			local m = begin(name)
			wow.ok(shown() ~= "", "a line first")
			f(m)
			wow.eq(shown(), ""); wow.eq(BigWigsGroundLines:Count(), 0, "nothing kept")
			wait(2); wow.eq(shown(), "")
		end)
	end
	wow.test(name .. ": the option off from the start", function()
		local m = start(name)
		m.db.profile.groundline = false
		if name == EZZEL then charge(ANNA) else emote("Anna"); setTarget(ANNA) end
		wait(1); wow.eq(spawned, 0)
	end)
	wow.test(name .. ": a client without DP_SpawnLine", function()
		local m = begin(name, { dll = false })
		if name == BURU then emote("Bert") end
		wait(2)
		wow.eq(spawned, 0); wow.eq(BigWigsGroundLines:Count(), 0)
		m:Victory()
	end)
	for _, client in ipairs({ { "SuperWoW" }, { "no SuperWoW either", superwow = false } }) do
		wow.test(name .. ": no DucielPerf at all, " .. client[1], function()
			-- every DP_ function gone, as on a client that never had the DLL
			local kept = {}
			for k, v in pairs(getfenv(0)) do
				if type(k) == "string" and string.sub(k, 1, 3) == "DP_" then kept[k] = v end
			end
			for k in pairs(kept) do setglobal(k, nil) end
			local ok, err = pcall(function()
				local m = start(name, { dll = false, superwow = client.superwow })
				wow.eq(DP_RemoveModel, nil); wow.eq(DP_ModelExists, nil)
				if name == EZZEL then
					charge(ANNA); wait(2); cast(BOSS, ANNA, "CAST", CHARGE); charge(BERT); cast(BOSS, "", "FAIL", CHARGE)
				else
					emote("Anna"); setTarget(ANNA); wait(2); setTarget(nil); emote("Bert"); setTarget(BERT)
				end
				world[BERT].hp = 0; wait(2)
				wow.eq(BigWigsGroundLines:Count(), 0)
				m:Victory()
				m = start(name, { dll = false, superwow = client.superwow })
				BigWigs:DisableModule(name); BigWigs:ToggleActive(false); wait(1)
			end)
			for k, v in pairs(kept) do setglobal(k, v) end
			if not ok then error(err, 0) end
			wow.eq(spawned, 0)
		end)
	end
	wow.test(name .. ": the DLL refuses or fails", function()
		start(name)
		DP_SpawnLine = function() return nil, "lines full" end
		if name == EZZEL then charge(ANNA) else setTarget(ANNA) end
		DP_SpawnLine = function() error("boom") end
		wait(1)
		DP_SpawnLine = spawnLine
		wait(0.3); wow.ok(shown() ~= "", "drawn as soon as it can")
	end)
end

----------------------------------------------------------------- Version query
wow.test("Version: the player missing from the raid's list", function()
	local V = BigWigsVersionQuery
	BigWigs:ToggleActive(true)
	BigWigs:ToggleModuleActive(V, true)
	wow.advance(10)
	raid = { ANNA, BERT }
	V:QueryVersion("Molten Core")
	local mine = V.responseTable["Tester"]
	wow.ok(mine and type(mine[1]) == "number" and mine[2], "own answer")
	wow.eq(V.responseTable["Anna"][1], -3)
end)
