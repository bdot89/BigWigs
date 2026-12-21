-- From the addon folder:
--   wowtest . Raids/BWL tools/tests/test_drake_timers.lua
-- Ebonroc's Shadow of Ebonroc CD bar and Spark wave bars (issues #36 and #179), and Firemaw's
-- Shadow Flame CD bar (issue #32),
-- at the times measured in the raid logs: Shadow of Ebonroc 8 s after the pull, then 10 s,
-- then every 8 s; Spark waves 16 s after the pull, 10 s later, then every 8 s, 1 s more after a
-- wave under a Wing Buffet; Firemaw's first Shadow Flame 16 s after the pull, then 14 s after each hit.
-- Everything goes through the real events, syncs and bars.

wow.advance(6)

local roster = { "Tester", "Alice", "Bob" }
local function nameOf(u)
	u = string.lower(u or "")
	if u == "player" then return "Tester" end
	local _, _, n = string.find(u, "^raid(%d+)$")
	return n and roster[tonumber(n)]
end
UnitName = nameOf
UnitExists = function(u) return nameOf(u) and 1 or nil end
UnitClass = function() return "Warrior", "WARRIOR" end
GetNumRaidMembers = function() return 3 end
GetRaidRosterInfo = function(i) return roster[i], 0, 1, 60, "Warrior", "WARRIOR", "" end

local SHADOW, FLAME = "Shadow of Ebonroc CD", "Shadow Flame CD"
local PARTY, OTHER = "CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE"

local started = {} -- bar text -> times started
local spy = {}
AceLibrary("AceEvent-2.0"):embed(spy)
spy:RegisterEvent("BigWigs_StartBar", function(_, text) started[text] = (started[text] or 0) + 1 end)

local function near(a, b, what)
	wow.ok(a and math.abs(a - b) < 0.3, (what or "") .. " expected " .. tostring(b) .. ", got " .. tostring(a))
end
-- seconds left on a running bar, nil without one
local function left(m, text)
	local registered, time, elapsed, running = m:BarStatus(text)
	if registered and running then return time - elapsed end
end
local function pull(name)
	local m = BigWigs:GetModule(name)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(name) end
	wow.advance(6) -- past every sync throttle
	BigWigs:EnableModule(name, true)
	m.db.profile.curse, m.db.profile.shadowflame = true, true
	started = {}
	m:Engage()
	return m
end
-- what another raider's BigWigs sends, with the revision older versions have too
local function sync(name, arg, from)
	wow.fire("CHAT_MSG_ADDON", "BigWigs", name .. (arg and " " .. arg or ""), "RAID", from or "Bob")
end

wow.test("Shadow of Ebonroc: 8 s at the pull, 10 s after the first, then 8 s", function()
	local m = pull("Ebonroc")
	near(left(m, SHADOW), 8, "pull")
	wow.advance(7.9)
	wow.fire(PARTY, "Alice is afflicted by Shadow of Ebonroc.")
	near(left(m, SHADOW), 10, "after the first")
	near(left(m, "Alice Shadow of Ebonroc"), 8, "the debuff's own bar")
	wow.advance(5)
	near(left(m, SHADOW), 5, "running")
	wow.advance(5)
	wow.fire(OTHER, "Bob is afflicted by Shadow of Ebonroc.")
	near(left(m, SHADOW), 8, "after the second")
	wow.advance(8)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Shadow of Ebonroc.")
	near(left(m, SHADOW), 8, "after the third, on you")
	wow.eq(started[SHADOW], 4)
	wow.advance(9)
	wow.eq(left(m, SHADOW), nil, "over: nothing until the next one")
end)

wow.test("Shadow of Ebonroc: the first one resisted, the next is not taken for it", function()
	local m = pull("Ebonroc")
	wow.advance(17.9)
	wow.fire(PARTY, "Alice is afflicted by Shadow of Ebonroc.")
	near(left(m, SHADOW), 8)
end)

wow.test("Shadow of Ebonroc: by sync only, by both, sent twice: one start for each cast", function()
	local m = pull("Ebonroc")
	wow.advance(7.9)
	sync("EbonrocShadow30146", "Alice")
	near(left(m, SHADOW), 10, "by sync")
	wow.eq(started[SHADOW], 2)
	wow.advance(1)
	sync("EbonrocShadow30146", "Alice", "Alice")
	wow.fire(PARTY, "Alice is afflicted by Shadow of Ebonroc.")
	near(left(m, SHADOW), 9, "not started again")
	wow.eq(started[SHADOW], 2)
	sync("EbonrocShadowFade30146", "Alice")
	near(left(m, SHADOW), 9, "the fade leaves it")
	wow.advance(9)
	wow.fire(PARTY, "Alice is afflicted by Shadow of Ebonroc.")
	sync("EbonrocShadow30146", "Alice")
	near(left(m, SHADOW), 8, "next cast, own line first")
	wow.eq(started[SHADOW], 3)
end)

wow.test("Shadow of Ebonroc: nothing with the option off", function()
	local m = pull("Ebonroc")
	BigWigs:DisableModule("Ebonroc")
	wow.advance(6)
	m.db.profile.curse = false
	BigWigs:EnableModule("Ebonroc", true)
	started = {}
	m:Engage()
	wow.advance(7.9)
	wow.fire(PARTY, "Alice is afflicted by Shadow of Ebonroc.")
	sync("EbonrocShadow30146", "Bob")
	wow.eq(left(m, SHADOW), nil)
	wow.eq(started[SHADOW], nil)
	m.db.profile.curse = true
end)

wow.test("Shadow of Ebonroc: gone at the end of the fight, 10 s again at the next pull", function()
	local m = pull("Ebonroc")
	wow.advance(17.9)
	sync("EbonrocShadow30146", "Alice")
	wow.ok(left(m, SHADOW))
	m:Victory()
	wow.eq(left(m, SHADOW), nil, "killed")
	wow.advance(10)
	wow.eq(started[SHADOW], 2, "not started after the kill")
	m = pull("Ebonroc")
	wow.advance(7.9)
	sync("EbonrocShadow30146", "Alice")
	near(left(m, SHADOW), 10)
	BigWigs:BigWigs_RebootModule("Ebonroc")
	wow.eq(left(m, SHADOW), nil, "wipe")
end)

local function wave(n) return "Sparks (" .. n .. ")" end
local BUFFET = "Ebonroc begins to cast Wing Buffet."
-- moves to `t` seconds after the pull
local function to(t) wow.advance(t - (GetTime() - wow.pulledAt)) end
local function pullSparks()
	local m = pull("Ebonroc")
	wow.pulledAt = GetTime()
	return m
end
-- wave n still to come just before `t`, announced just after, and no other
local function waveAt(m, n, t)
	to(t - 0.3)
	near(left(m, wave(n)), 0.3, "wave " .. n .. " at " .. t .. ":")
	to(t + 0.3)
	wow.eq(left(m, wave(n)), nil, "wave " .. n .. " announced at " .. t)
	wow.ok(left(m, wave(n + 1)), "bar of wave " .. (n + 1))
	wow.eq(started[wave(n + 1)], 1)
end

wow.test("Sparks: 16 s, then 10 s, then every 8 s; the next wave 1 s later after a Wing Buffet", function()
	local m = pullSparks()
	near(left(m, wave(1)), 16, "pull")
	waveAt(m, 1, 16)
	waveAt(m, 2, 26)
	to(29.8)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", BUFFET) -- between two waves
	waveAt(m, 3, 34)
	waveAt(m, 4, 42)
	waveAt(m, 5, 50)
	waveAt(m, 6, 58)
	to(59.8)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", BUFFET)
	waveAt(m, 7, 66)
	waveAt(m, 8, 74)
	waveAt(m, 9, 82)
	to(89.8)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", BUFFET) -- over the wave of 90 s
	waveAt(m, 10, 90)
	waveAt(m, 11, 99)
	waveAt(m, 12, 107)
	m:Victory()
	wow.eq(left(m, wave(13)), nil, "killed")
end)

wow.test("Sparks: a Wing Buffet heard just after the wave, its alert off: same delay, once", function()
	local m = pullSparks()
	m.db.profile.wingbuffet = false
	for n, t in ipairs({ 16, 26, 34, 42, 50, 58, 66, 74, 82 }) do
		waveAt(m, n, t)
	end
	waveAt(m, 10, 90)
	to(90.4)
	sync("EbonrocWingBuffet30146")
	near(left(m, wave(11)), 8.6, "pushed to 99 s:")
	sync("EbonrocWingBuffet30146", nil, "Alice")
	near(left(m, wave(11)), 8.6, "not twice:")
	to(98.7)
	near(left(m, wave(11)), 0.3)
	to(99.3)
	wow.eq(left(m, wave(11)), nil)
	near(left(m, wave(12)), 7.7, "8 s again:")
	m.db.profile.wingbuffet = true
	m:Victory()
end)

wow.test("Firemaw: first Shadow Flame 16 s after the pull, then 14 s after each hit", function()
	local m = pull("Firemaw")
	near(left(m, FLAME), 16, "pull")
	wow.advance(15.9)
	sync("FiremawShadowflame" .. m.revision)
	wow.eq(left(m, FLAME), nil, "being cast")
	wow.advance(2)
	sync("FiremawShadowflameHit" .. m.revision)
	near(left(m, FLAME), 14, "after the hit")
	wow.advance(1)
	wow.fire("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Firemaw's Shadow Flame hits Alice for 3319 Shadow damage.")
	near(left(m, FLAME), 13, "one start for each hit")
	wow.eq(started[FLAME], 2)
	m:Victory()
	wow.eq(left(m, FLAME), nil, "killed")
end)

wow.test("Firemaw: no Shadow Flame bar with the option off", function()
	local m = pull("Firemaw")
	BigWigs:DisableModule("Firemaw")
	wow.advance(6)
	m.db.profile.shadowflame = false
	BigWigs:EnableModule("Firemaw", true)
	started = {}
	m:Engage()
	sync("FiremawShadowflameHit" .. m.revision)
	wow.eq(left(m, FLAME), nil)
	wow.eq(started[FLAME], nil)
	m.db.profile.shadowflame = true
end)
