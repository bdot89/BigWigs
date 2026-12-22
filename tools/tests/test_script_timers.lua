-- From the addon folder: wowtest . Raids/AQ40 Raids/Naxxramas Raids/EmeraldSanctum Raids/DireMaul Raids/UBRS Raids/BlackMorass tools/tests/test_script_timers.lua
-- Timers of the server's scripts: Huhuran, Defenders, Erennius, Captain Kromcrush, King Gordok,
-- Solakar's waves, Thaddius' phase 2, Noth's balconies; Mossheart's Dredge Sickness (health, logs).

wow.advance(20)

local bars, said
local function start(name)
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	bars, said = {}, {}
	local function bar(delay) return function(self, text, a, b) bars[text] = { a, type(b) == "number" and b or nil, at = GetTime() + delay } end end
	m.Bar, m.IntervalBar = bar(0), bar(0)
	m.DelayedBar = function(self, delay, text, a) bars[text] = { a, at = GetTime() + delay } end
	m.DelayedIntervalBar = function(self, delay, text, a, b) bars[text] = { a, b, at = GetTime() + delay } end
	m.CancelDelayedBar = function(self, text) bars[text] = nil end
	m.RemoveBar = function(self, text) bars[text] = nil end
	m.Message = function(self, text) said[text] = (said[text] or 0) + 1 end
	m:Engage()
	return m, AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
end
local function is(bar, a, b, delay)
	wow.ok(bar, "bar")
	wow.eq(bar[1], a)
	wow.eq(bar[2], b)
	if delay then wow.ok(math.abs(bar.at - GetTime() - delay) < 0.01, "delay " .. (bar.at - GetTime())) end
end

wow.test("Princess Huhuran: Frenzy and Noxious Poison, no 5-minute enrage", function()
	local m, L = start("Princess Huhuran")
	is(bars[L["bar_frenzyCd"]], 10, 20)
	is(bars[L["bar_noxiousPoisonCd"]], 10, 20)
	for text, bar in pairs(bars) do wow.ok(bar[1] < 60, text) end
	m:NoxiousPoison()
	is(bars[L["bar_noxiousPoisonCd"]], 4, 16, 8)
	BigWigs:DisableModule("Princess Huhuran")
end)

wow.test("Anubisath Defender: each Thunderclap, Shadow Storm or Meteor starts its bar, said once", function()
	local m, L = start("Anubisath Defender")
	m:Thunderclap(nil, 1, true)
	is(bars[L["bar_thunderClap"]], 3, 8)
	bars = {}
	m:Thunderclap(nil, 1, true)
	is(bars[L["bar_thunderClap"]], 3, 8)
	wow.eq(said[L["msg_thunderClap"]], 1)
	m:Meteor(nil, 1, true) m:Meteor(nil, 1, true)
	is(bars[L["bar_meteor"]], 4, 13)
	wow.eq(said[L["msg_meteor"]], 1)
	m:ShadowStorm(nil, 1, true)
	is(bars[L["bar_shadowStorm"]], 3, 8)
	wow.eq(bars[L["bar_thunderClap"]], nil)
	BigWigs:DisableModule("Anubisath Defender")
end)

wow.test("Erennius: first Howl at 37 s, then 22-25 s after the silence; Volley 9-13 s", function()
	local m, L = start("Erennius")
	is(bars[L["bar_howlOfErenniusCD"]], 37)
	m:HowlOfErennius()
	is(bars[L["bar_howlOfErenniusCD"]], 22, 25, 8)
	m:Volley()
	is(bars[L["bar_volley"]], 9, 13)
	BigWigs:DisableModule("Erennius")
end)

wow.test("Captain Kromcrush: first fear at 10 s, then 30-35 s", function()
	local m, L = start("Captain Kromcrush")
	is(bars[L["fearBar"]], 10)
	m:Fear()
	is(bars[L["fearBar"]], 30, 35)
	BigWigs:DisableModule("Captain Kromcrush")
end)

wow.test("King Gordok: his War Stomp, Mortal Strike and Charge, not someone else's", function()
	local m, L = start("King Gordok")
	is(bars[L["charge_bar"]], 9, 12)
	local function fires(event, line, bar)
		bars = {}
		wow.fire(event, line)
		wow.advance(6)
		wow.eq(bars[L[bar]] ~= nil, true)
	end
	local function silent(event, line)
		bars = {}
		wow.fire(event, line)
		wow.eq(next(bars), nil)
	end
	silent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Wolf's Charge hits King Gordok for 50.")
	silent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Gordok Ogre's War Stomp hits Alice for 300.")
	silent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Gordok Brute's Mortal Strike hits Alice for 900.")
	fires("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "King Gordok's War Stomp hits Alice for 300.", "warStomp_bar")
	fires("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "King Gordok's Mortal Strike hits you for 900.", "ms_bar")
	fires("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Alice is afflicted by Mortal Strike.", "ms_bar")
	fires("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "King Gordok's Berserker Charge hits Alice for 300.", "charge_bar")
	is(bars[L["charge_bar"]], 25, 30)
	BigWigs:DisableModule("King Gordok")
end)

wow.test("Solakar: a wave 5 s after the flame, then every 30-40 s; his yell stops the bars", function()
	local m, L = start("Solakar Flamewreath")
	is(bars[L["bar_timeToWave2"]], 35, 45, 0)
	is(bars[L["bar_timeToWave3"]], 30, 40, 40)
	is(bars[L["bar_timeToWave4"]], 30, 40, 75)
	is(bars[L["bar_timeToWave5"]], 30, 40, 110)
	is(bars[L["bar_timeToBoss"]], 30, 40, 145)
	m:BossSpawn()
	wow.eq(next(bars), nil)
	BigWigs:DisableModule("Solakar Flamewreath")
end)

wow.test("Thaddius: phase 2, and the 5 minutes, 4 s after the tesla coils' emote", function()
	local m, L = start("Thaddius")
	m:Phase2()
	is(bars[L["bar_phase2"]], 15)
	m:ThreeSec()
	is(bars[L["bar_phase2"]], 4)
	is(bars[L["bar_enrage"]], 300, nil, 4)
	BigWigs:DisableModule("Thaddius")
end)

wow.test("Noth: balconies of 70, 95, 120 and 145 s", function()
	local m, L = start("Noth the Plaguebringer")
	for _, time in ipairs({ 70, 95, 120, 145, 145 }) do
		m:TeleportToBalcony()
		is(bars[L["bar_teleport"]], time)
		m:TeleportToRoom()
	end
	BigWigs:DisableModule("Noth the Plaguebringer")
end)

wow.test("Mossheart: Dredge Sickness told before 50% and before 25%, once each, at every pull", function()
	local hp = 100
	local unitName, health, healthMax = UnitName, UnitHealth, UnitHealthMax
	UnitName = function(u) if u == "target" then return "Mossheart" elseif u == "party1" then return "Alice" end return unitName(u) end
	UnitHealth, UnitHealthMax = function() return hp end, function() return 100 end
	for pull = 1, 2 do
		local m, L = start("Mossheart")
		local total = 0
		for _, step in ipairs({ { 100, 0 }, { 56, 0 }, { 55, 1 }, { 52, 1 }, { 40, 1 }, { 31, 1 }, { 29, 2 }, { 26, 2 }, { 10, 2 } }) do
			hp = step[1]
			wow.fire("UNIT_HEALTH", "party1")
			wow.fire("UNIT_HEALTH", "target")
			wow.eq(said[L["msg_dredgeSickness"]] or 0, step[2])
		end
		BigWigs:DisableModule("Mossheart")
	end
	UnitName, UnitHealth, UnitHealthMax = unitName, health, healthMax
end)
wow.done()
