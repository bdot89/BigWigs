-- From the addon folder:
--   wowtest . Raids/Onyxia tools/tests/test_onyxia_breath.lua
-- Onyxia's Deep Breath band (Plugins/Areas.lua, Raids/Onyxia/Onyxia.lua): faint where a breath
-- would go, red on her line from her emote to the end of the fire. The 4 breaths of the raid of
-- 21 Dec 2026, from the server's own messages (DucielReplay recording 2026-12-21_034338): time of
-- the emote and of the fire, the 12 Heated Ground areas with their places, her flight. Those areas
-- are in the egg pits, at the same 12 places for every breath: they tell when, not where.

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

----------------------------------------------------------------- the recorded raid
local GUID = "0xF1300027C800B9D4"
local PITS = {
	{ -52.5, -277.7, -92.8 }, { -31.5, -250.1, -65.1 }, { -82.1, -263.8, -93.9 }, { -96.2, -252.4, -93.7 },
	{ -106.0, -236.1, -94.5 }, { -107.9, -215.3, -96.1 }, { -107.2, -198.4, -94.0 }, { -101.1, -176.7, -93.5 },
	{ -83.2, -166.2, -93.9 }, { -54.4, -146.6, -91.1 }, { -55.1, -158.8, -94.2 }, { -101.1, -176.7, -93.5 },
}
-- from and to: her spots; cast: emote to fire, fire: Heated Ground's life
local BREATHS = {
	{ from = { 22.9, -217.2 }, to = { -65.8, -213.8 }, cast = 4.968, fire = 4.02 },
	{ from = { 6.9, -180.2 }, to = { -63.5, -240.1 }, cast = 4.965, fire = 4.00 },
	{ from = { -63.5, -240.1 }, to = { 6.9, -180.2 }, cast = 4.983, fire = 4.04 },
	{ from = { 10.2, -247.9 }, to = { -58.3, -189.0 }, cast = 4.951, fire = 4.08 },
}
local FLIGHT = 4.2 -- s from one spot to the other

----------------------------------------------------------------- the simulated client
local boss = { x = 0, y = 0, z = -65, seen = true }
local here, shapes, nextId, subs = {}, {}, 0, {}
GetRealZoneText = function() return "Onyxia's Lair" end
UnitName = function(u) if u == GUID or u == "target" then return boss.seen and "Onyxia" or nil end return u == "player" and "Tester" or nil end
UnitExists = function(u)
	if u == "player" then return 1, "0x0000000000000001" end
	if (u == GUID or u == "target") and boss.seen then return 1, GUID end
end
UnitIsDeadOrGhost = function() return nil end
UnitIsFriend = function() return nil end
UnitHealth = function() return 50 end
UnitHealthMax = function() return 100 end
DP_SpawnModel = function() return nil end
DP_ShapeModelPath = function() return nil end
DP_AttachModel = function() return nil end
DP_RemoveModel = function(id) shapes[id] = nil; return 1 end
DP_SpawnGroundShape = function(spec, x, y, z, facing)
	nextId = nextId + 1
	shapes[nextId] = { shape = spec.shape, x = x, y = y, z = z, facing = facing, g = spec.g, length = spec.length }
	return nextId
end
DP_UnitWorldPosition = function(u) if u == GUID and boss.seen then return boss.x, boss.y, boss.z end end
DP_GetModelStats = function() return { scanVersion = 2, groundShapesFreed = 0 } end
DP_GetAreaEffects = function() error("the older function") end
DP_ScanAreaEffects = function(out, range, filter)
	local n = 0
	for guid, a in pairs(here) do
		if filter[a.spell] then
			n = n + 1
			out[n] = out[n] or {}
			local o = out[n]
			o.guid, o.spellId, o.caster, o.radius, o.x, o.y, o.z = guid, a.spell, GUID, 13, a.x, a.y, a.z
		end
	end
	return n
end
local setCall = function(func, filter) subs[func] = subs[func] or { told = {}, filter = filter }; return 1 end
local removeCall = function(func) subs[func] = nil; return 1 end
local FRAME = 0.02
local function frame()
	for func, s in pairs(subs) do
		for guid, spell in pairs(s.told) do
			if not here[guid] then s.told[guid] = nil; func("remove", guid, spell) end
		end
		for guid, a in pairs(here) do
			if not s.told[guid] and s.filter[a.spell] then
				s.told[guid] = a.spell
				func("add", guid, a.spell, GUID, 13, a.x, a.y, a.z, 0)
			end
		end
	end
	wow.advance(FRAME, FRAME)
end
local function wait(s) for i = 1, math.floor(s / FRAME + 0.5) do frame() end end

----------------------------------------------------------------- what is drawn
local function band(b, red) -- is there a red (or faint) band on the breath's line?
	local want = math.atan2(b.to[2] - b.from[2], b.to[1] - b.from[1])
	for _, s in pairs(shapes) do
		if s.shape == "rect" and (s.g < 0.3) == red then
			local turn = math.abs(math.mod(s.facing - want + 3 * math.pi, 2 * math.pi) - math.pi)
			local dx, dy = s.x - b.from[1], s.y - b.from[2]
			if turn < 0.05 and dx * dx + dy * dy < 4 then return true end
		end
	end
	return false
end
local function count(red)
	local n = 0
	for _, s in pairs(shapes) do if s.shape == "rect" and (s.g < 0.3) == red then n = n + 1 end end
	return n
end
local function state(b) -- what the player sees
	local s = band(b, true) and "red" or band(b, false) and "faint" or "none"
	if count(true) > (s == "red" and 1 or 0) then s = s .. "+red elsewhere" end
	return s
end

----------------------------------------------------------------- the real module
local m = BigWigs:GetModule("Onyxia")
local function pull(callbacks)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule("Onyxia") end
	BigWigsAreas:ClearGround()
	here, boss.seen = {}, true
	DP_SetAreaCallback = callbacks and setCall or nil
	DP_RemoveAreaCallback = callbacks and removeCall or nil
	wait(15) -- (past the sync throttle and the breath before)
	BigWigs:EnableModule("Onyxia")
	wait(1)
end
local function hover(b) boss.x, boss.y, boss.z = b.from[1], b.from[2], -65 end
local function emote() wow.fire("CHAT_MSG_RAID_BOSS_EMOTE", "%s takes in a deep breath...", "Onyxia") end

-- plays breath b; look(t, state) every 0.1 s, t = 0 at the fire. opts: emote, ground (heard / seen)
local serial = 0
local function play(b, opts, look)
	hover(b)
	wait(1)
	wow.eq(state(b), "faint", "while she hovers")
	if opts.emote then emote() end
	local steps = math.floor(b.cast / 0.1)
	wait(b.cast - steps * 0.1)
	for i = 1, steps do
		look((i - steps) * 0.1 - 0.1, state(b))
		wait(0.1)
	end
	serial = serial + 1
	if opts.ground then
		for i, p in ipairs(PITS) do
			here[string.format("0xF100000000%02X%04X", serial, i)] = { spell = 22190 + i, x = p[1], y = p[2], z = p[3] }
		end
	end
	for i = 1, 60 do
		local t = i * 0.1
		local k = math.min(t / FLIGHT, 1)
		boss.x, boss.y = b.from[1] + (b.to[1] - b.from[1]) * k, b.from[2] + (b.to[2] - b.from[2]) * k
		if t >= b.fire then here = {} end
		wait(0.1)
		look(t, state(b))
	end
end

-- red from `first` to the end of the fire, never outside, nothing red anywhere else
local function check(b, opts, first)
	play(b, opts, function(t, s)
		local at = string.format("%.1f s after the fire's start", t)
		if t < first - 0.05 then wow.eq(s, "faint", at)
		elseif t <= b.fire - 0.1 and t > first + 0.35 then wow.eq(s, "red", at)
		elseif t > b.fire + 0.6 then wow.eq(s, "none", at) end
	end)
end

for _, calls in ipairs({ true, false }) do
	local dll = calls and "areas told by the DLL" or "areas scanned"
	for i, b in ipairs(BREATHS) do
		local b, i = b, i
		wow.test("breath " .. i .. " of the raid: red on her line from the emote to the end of the fire, " .. dll, function()
			pull(calls)
			check(b, { emote = true, ground = true }, -b.cast)
		end)
		wow.test("breath " .. i .. " without the emote: red from the fire on, " .. dll, function()
			pull(calls)
			check(b, { ground = true }, 0)
		end)
		wow.test("breath " .. i .. " with the emote alone: red as long, " .. dll, function()
			pull(calls)
			check(b, { emote = true }, -b.cast)
		end)
	end
end

wow.test("no breath: faint while she hovers, nothing between two spots, never red", function()
	pull(true)
	for _, b in ipairs(BREATHS) do
		hover(b)
		wait(0.5); wow.eq(state(b), "faint")
		wait(5); wow.eq(state(b), "faint")
		boss.x, boss.y = -30, -214 -- (from one spot to another)
		wait(0.5); wow.eq(count(true) + count(false), 0)
	end
end)

wow.test("on the ground: nothing, even with a stray emote", function()
	pull(true)
	hover(BREATHS[1]); wait(1)
	boss.z = -88
	wait(0.5); wow.eq(count(true) + count(false), 0)
	emote()
	wait(1); wow.eq(count(true) + count(false), 0)
end)

wow.test("after a breath: faint again at the next spot", function()
	pull(true)
	play(BREATHS[2], { emote = true, ground = true }, function() end)
	hover(BREATHS[4])
	wait(0.5); wow.eq(state(BREATHS[4]), "faint")
	wait(10); wow.eq(state(BREATHS[4]), "faint")
end)
