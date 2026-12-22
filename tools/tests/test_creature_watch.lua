-- From the addon folder:
--   wowtest . tools/tests/test_creature_watch.lua      (and with --vanilla)
-- self:WatchCreature (Plugins/CreatureWatch.lua): a creature's target, health percent, death and
-- going out of sight, told by the client's events (ClassicAPI, nampower) when it has them, else
-- by a look every half second at the creature (SuperWoW) or at whoever targets it (no DLL).

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

----------------------------------------------------------------- the simulated world
local BOSS, BOSS2, ADD1, ADD2 = "0xF130001BC1000001", "0xF130001BC2000002", "0xF130003D3300A001", "0xF130003D3300A002"
local TANK, MAGE = "0x0000000000000A01", "0x0000000000000A02"
local world, targets, raidSize = {}, {}, 0
local guidUnits, guidGiven = true, true -- the client takes a GUID as a unit; gives one
local function C(u)
	if type(u) ~= "string" then return nil end
	if string.sub(u, 1, 2) == "0x" then
		if not guidUnits then error("Unknown unit name: " .. u) end
		local _, _, guid, more = string.find(u, "^(0x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x)(.*)$")
		if more == "" then return world[guid], guid end
		local c = world[guid]
		return c and c.target and world[c.target], c and c.target
	end
	if targets[u] then return world[targets[u]], targets[u] end
	local _, _, owner = string.find(u, "^(.+)target$")
	local c = owner and targets[owner] and world[targets[owner]]
	return c and c.target and world[c.target], c and c.target
end
local reads = 0
UnitName = function(u)
	reads = reads + 1
	local c = C(u)
	-- (as in game: a GUID out of sight has a name)
	return c and c.name or guidUnits and type(u) == "string" and string.len(u) == 18 and string.sub(u, 1, 2) == "0x" and "Unknown" or nil
end
UnitExists = function(u) reads = reads + 1; if C(u) then return 1 end end
UnitIsDead = function(u) local c = C(u); return c and c.hp <= 0 and 1 or nil end
UnitIsDeadOrGhost = UnitIsDead
UnitHealth = function(u) local c = C(u); return c and c.hp or 0 end
UnitHealthMax = function(u) local c = C(u); return c and c.max or 0 end
GetNumRaidMembers = function() return raidSize end
GetNumPartyMembers = function() return 0 end
local function readGuid(u) if not guidGiven then return nil end local c, g = C(u); return c and g end

local W, A = BigWigsCreatureWatch, BigWigsCreatureAppear
local vanilla = CLASSIC_API_VERSION == nil

-- "events": ClassicAPI and nampower; "health": ClassicAPI alone; "guid": SuperWoW; "none": no DLL
local kind
local function install(k)
	kind = k
	local events = k == "events" or k == "health"
	for _, f in ipairs(wow.frames) do
		if events then f.RegisterGUIDEvent = nil else f.RegisterGUIDEvent = false end -- (nil: the client's own)
	end
	guidUnits, guidGiven = k ~= "none", k ~= "none"
	UnitGUID = k ~= "none" and readGuid or nil
end
-- the client's events after a change
local function fires(guid, what, a2)
	if kind == "events" or kind == "health" then wow.fireGUID(what, guid, a2) end
	wow.advance(0.6, 0.05) -- (the fallback looks every 0.5 s)
end
local function setHealth(guid, hp) world[guid].hp = hp; fires(guid, "UNIT_HEALTH") end
local function setTarget(guid, target) world[guid].target = target; fires(guid, "UNIT_TARGET") end
local function kill(guid)
	world[guid].hp = 0
	if kind == "events" then wow.fire("UNIT_DIED", guid) end
	fires(guid, "UNIT_HEALTH")
	if world[guid] then wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", world[guid].name .. " dies.") end
end

local log, owner, other = {}, {}, {}
local function write(who) return {
	target = function(_, c) table.insert(log, who .. " " .. c.name .. " > " .. (c.targetName or "nobody")) end,
	health = function(_, c) table.insert(log, who .. " " .. c.name .. " " .. math.floor(c.percent)) end,
	died = function(_, c) table.insert(log, who .. " " .. c.name .. " died") end,
	gone = function(_, c) table.insert(log, who .. " " .. c.name .. " gone") end,
} end
local function said() local s = table.concat(log, ", "); log = {}; return s end
local function mob(guid, name, hp, target) world[guid] = { name = name, hp = hp or 1000, max = 1000, target = target } end
local function reset(k)
	W:StopOwner(owner); W:StopOwner(other)
	install(k)
	world, targets, raidSize, log = {}, {}, 0, {}
	mob(TANK, "Tank"); mob(MAGE, "Mage")
	wow.advance(1, 0.1)
end

local KINDS = { "guid", "none" }
if not vanilla then KINDS = { "events", "health", "guid", "none" } end

----------------------------------------------------------------- the utility
for _, k in ipairs(KINDS) do
	wow.test(k .. ": the present state at once, then each change, once", function()
		reset(k)
		mob(BOSS, "Ouro", 1000, TANK); targets["target"] = BOSS
		W:Watch(owner, "t", "Ouro", write("a"))
		wow.eq(said(), "a Ouro 100, a Ouro > Tank", "at once")
		wow.advance(2, 0.05); wow.eq(said(), "", "nothing new")
		setTarget(BOSS, MAGE); wow.eq(said(), "a Ouro > Mage")
		setTarget(BOSS, nil); wow.eq(said(), "a Ouro > nobody")
		setHealth(BOSS, 755); wow.eq(said(), "a Ouro 75")
		setHealth(BOSS, 752); wow.eq(said(), "", "the same whole percent")
		setHealth(BOSS, 750); wow.eq(said(), "a Ouro 75", "exactly 75: rounded up or down it differs")
		kill(BOSS); wow.eq(said(), "a Ouro 0, a Ouro died")
		wow.eq(W:Get(owner, "t"), nil, "dead")
		setHealth(BOSS, 500); wow.eq(said(), "a Ouro 50", "back to life")
		kill(BOSS); wow.eq(said(), "a Ouro 0, a Ouro died")
	end)

	wow.test(k .. ": found when it comes, out of sight and back", function()
		reset(k); raidSize = 3
		W:Watch(owner, "t", { "Ouro", "Lucifron" }, write("a"))
		wow.eq(said(), "")
		mob(BOSS, "Ouro", 900, TANK); targets["raid3target"] = BOSS
		wow.advance(0.6, 0.05); wow.eq(said(), "a Ouro 90, a Ouro > Tank")
		wow.eq(W:Get(owner, "t").percent, 90); wow.eq(W:Get(owner, "t", "Lucifron"), nil)
		local c = world[BOSS]; world[BOSS] = nil
		fires(BOSS, "UNIT_VISIBILITY_CHANGED", false); wow.eq(said(), "a Ouro gone"); wow.eq(W:Get(owner, "t"), nil)
		c.hp = 800; world[BOSS] = c
		fires(BOSS, "UNIT_VISIBILITY_CHANGED", true); wow.eq(said(), "a Ouro 80, a Ouro > Tank")
		mob(BOSS2, "Lucifron", 500); targets["raid1target"] = BOSS2
		wow.advance(0.6, 0.05); wow.eq(said(), "a Lucifron 50")
	end)

	wow.test(k .. ": two modules on the same creature, the first stops", function()
		reset(k)
		mob(BOSS, "Ouro", 1000, TANK); targets["target"] = BOSS
		W:Watch(owner, "t", "Ouro", write("a")); W:Watch(other, "t", "Ouro", { health = write("b").health })
		said()
		setHealth(BOSS, 500); wow.eq(said(), "b Ouro 50, a Ouro 50")
		W:StopOwner(owner)
		setHealth(BOSS, 400); setTarget(BOSS, MAGE); wow.eq(said(), "b Ouro 40")
		W:Cancel(other, "t")
		setHealth(BOSS, 300); wow.eq(said(), ""); wow.eq((W:Count()), 0); wow.eq(A:Count(), 0)
	end)

	wow.test(k .. ": stopped or started over from its own handler", function()
		reset(k)
		mob(BOSS, "Ouro", 1000, TANK); targets["target"] = BOSS
		local n = 0
		W:Watch(owner, "t", "Ouro", { health = function() n = n + 1; W:Cancel(owner, "t") end, target = write("a").target })
		wow.eq(n, 1); wow.eq((W:Count()), 0); wow.eq(said(), ""); wow.eq(A:Count(), 0)
		W:Watch(owner, "t", "Ouro", { health = function(_, c)
			if c.percent < 60 then W:Watch(owner, "t", "Ouro", write("a")) end
		end })
		setHealth(BOSS, 500); wow.eq(said(), "a Ouro 50, a Ouro > Tank"); wow.eq((W:Count()), 1)
	end)
end

wow.test("by name alone: the death line of another client's mob is not taken for it when it may be several", function()
	reset("none"); mob(ADD1, "Glob of Viscidus", 1000); targets["target"] = ADD1
	W:Watch(owner, "t", "Glob of Viscidus", { died = write("a").died, many = true }); said()
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Glob of Viscidus dies."); wow.eq(said(), "")
	W:Watch(owner, "t", "Glob of Viscidus", { died = write("a").died })
	targets = {} -- nobody targets it: the line is all there is
	wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Glob of Viscidus dies."); wow.eq(said(), "a Glob of Viscidus died")
end)

if not vanilla then
	wow.test("events: nothing is looked at while nothing changes", function()
		reset("events")
		mob(BOSS, "Ouro", 1000, TANK); targets["target"] = BOSS
		W:Watch(owner, "t", "Ouro", write("a")); said()
		wow.eq(A:Count(), 0, "no search left")
		reads = 0; wow.advance(10, 0.05); wow.eq(reads, 0)
		install("guid"); W:Watch(owner, "t", "Ouro", write("a"))
		reads = 0; wow.advance(10, 0.05); wow.ok(reads > 20, "the old way: " .. reads .. " reads")
	end)

	wow.test("events: told in the same frame, without any time passing", function()
		reset("events")
		mob(BOSS, "Ouro", 1000, TANK); targets["target"] = BOSS
		W:Watch(owner, "t", "Ouro", write("a")); said(); targets = {} -- (nobody needs to target it)
		world[BOSS].target = MAGE; wow.fireGUID("UNIT_TARGET", BOSS); wow.eq(said(), "a Ouro > Mage")
		world[BOSS].hp = 0; wow.fire("UNIT_DIED", BOSS); wow.eq(said(), "a Ouro 0, a Ouro died")
	end)

	wow.test("events: several of the same name, each its own", function()
		reset("events"); raidSize = 2
		mob(ADD1, "Glob of Viscidus", 1000); targets["raid1target"] = ADD1
		W:Watch(owner, "t", "Glob of Viscidus", { health = function(_, c) table.insert(log, c.guid .. " " .. c.percent) end, many = true })
		wow.eq(said(), ADD1 .. " 100"); wow.eq(A:Count(), 1, "still looking for others")
		mob(ADD2, "Glob of Viscidus", 900); targets["raid2target"] = ADD2; wow.advance(0.3, 0.05)
		wow.eq(said(), ADD2 .. " 90")
		world[ADD1].hp = 400; wow.fireGUID("UNIT_HEALTH", ADD1); wow.eq(said(), ADD1 .. " 40")
		world[ADD1].hp = 0; wow.fire("UNIT_DIED", ADD1); said(); wow.eq(W:Get(owner, "t").guid, ADD2)
	end)

	wow.test("events: a loading screen, nothing heard of what changed meanwhile", function()
		reset("events")
		mob(BOSS, "Ouro", 1000, TANK); targets["target"] = BOSS
		W:Watch(owner, "t", "Ouro", write("a")); said()
		world[BOSS].hp, world[BOSS].target = 300, MAGE
		wow.fire("PLAYER_ENTERING_WORLD"); wow.eq(said(), "a Ouro 30, a Ouro > Mage")
		world[BOSS] = nil; wow.fire("PLAYER_ENTERING_WORLD"); wow.eq(said(), "a Ouro gone")
	end)
end

wow.test("a module's watch stops with its fight, and when it is turned off", function()
	reset(KINDS[1])
	mob(BOSS, "Lucifron"); targets["target"] = BOSS
	local m = BigWigs:NewModule("Watcher")
	m.seen = 0
	function m:Seen(c) self.seen = self.seen + 1 end
	m:WatchCreature("t", "Lucifron", { health = "Seen" })
	wow.eq(m.seen, 1, "by the name of a method"); wow.ok(m:IsWatchingCreature("t")); wow.eq(m:WatchedCreature("t").name, "Lucifron")
	m:CancelWatchCreature("t"); wow.ok(not m:IsWatchingCreature("t"))
	m:WatchCreature("t", "Lucifron", { health = "Seen" })
	W:StopOwner(m); wow.eq((W:Count()), 0)
end)

wow.done()
