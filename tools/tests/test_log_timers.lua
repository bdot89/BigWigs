-- From the addon folder: wowtest . Raids/Onyxia Raids/ZG Raids/Karazhan Raids/UBRS Raids/BlackMorass tools/tests/test_log_timers.lua
-- Timers measured in the combat logs and sentences read in the recordings of OctoWoW: Axelus,
-- Hazza'rah, Lord Blackwald II, Araxxna, Howlfang, Rend's waves, Epochronos, Antnormi.

wow.advance(20)

local bars, said, death, signs
local function start(name)
	BigWigs:EnableModule(name)
	local m = BigWigs:GetModule(name)
	for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	bars, said, death, signs = {}, {}, nil, 0
	m.Bar = function(self, text, time) bars[text] = { GetTime(), time } end
	m.IntervalBar = function(self, text, a, b) bars[text] = { GetTime(), a, b } end
	m.RemoveBar = function(self, text) bars[text] = nil end
	m.Message = function(self, text) table.insert(said, text) end
	m.WarningSign = function() signs = signs + 1 end
	m.SendBossDeathSync = function() death = true end
	return m, AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
end
local function stop(name) BigWigs:DisableModule(name) end
local function count(text) local n = 0; for _, t in ipairs(said) do if t == text then n = n + 1 end end; return n end
local function is(bar, a, b)
	wow.ok(bar, "bar shown")
	wow.eq(bar[2], a)
	wow.eq(bar[3], b)
end

wow.test("Axelus: a Warder at 15 s then every 45 s, one more with his yell; his last words", function()
	local m, L = start("Broodcommander Axelus")
	m:Engage()
	is(bars[L["bar_warderSpawn"]], 15)
	wow.advance(16)
	is(bars[L["bar_warderSpawn"]], 45)
	local at = bars[L["bar_warderSpawn"]][1]
	wow.advance(17)
	wow.fire("CHAT_MSG_MONSTER_YELL", "I will not fall, warders to me!", "Broodcommander Axelus")
	wow.eq(count(L["msg_warderSpawn"]), 1)
	wow.eq(bars[L["bar_warderSpawn"]][1], at)
	wow.advance(28)
	wow.ok(math.abs(bars[L["bar_warderSpawn"]][1] - at - 45) < 1)
	wow.eq(death, nil)
	wow.fire("CHAT_MSG_MONSTER_YELL", "Broodmother, they're… coming…", "Broodcommander Axelus")
	wow.eq(death, true)
	stop("Broodcommander Axelus")
end)

wow.test("Hazza'rah: Sleep and Chain Burn from the pull", function()
	local m, L = start("Hazza'rah")
	m:Engage()
	is(bars[L["bar_sleepCd"]], 12, 15)
	is(bars[L["bar_chainBurn"]], 20, 26)
	stop("Hazza'rah")
end)

wow.test("Lord Blackwald II: adds at 31 s then 44-51 s; the Boon is told, without a bar", function()
	local m, L = start("Lord Blackwald II")
	m:Engage()
	is(bars[L["bar_summon"]], 31)
	m:Summon()
	is(bars[L["bar_summon"]], 44, 51)
	local n = table.getn(said)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Alice is afflicted by Blackwalds Boon.")
	wow.eq(count("Boon on Alice"), 1)
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Blackwalds Boon fades from Alice.")
	stop("Lord Blackwald II")
end)

wow.test("Araxxna's eggs, Howlfang's curse", function()
	local m, L = start("Brood Queen Araxxna")
	m:Engage()
	is(bars[L["bar_eggSpawn"]], 30)
	m:EggSpawn()
	is(bars[L["bar_eggSpawn"]], 28, 34)
	stop("Brood Queen Araxxna")
	m, L = start("Clawlord Howlfang")
	m:Engage()
	is(bars[L["bar_curseCd"]], 50)
	stop("Clawlord Howlfang")
end)

wow.test("Rend: the 7 waves on their clock, whatever dies; Gyth with his yell", function()
	local m, L = start("Warchief Rend Blackhand")
	local waves = "rendWaves" .. m.revision
	m:Engage()
	wow.advance(14.5)
	for i = 1, 7 do
		wow.ok(bars[L["bar_waves" .. i]], "wave " .. i)
		if i > 1 then wow.eq(bars[L["bar_waves" .. (i - 1)]], nil) end
		if i < 7 then is(bars[L["bar_beforeWave" .. (i + 1)]], 34.1) end
		for j = 1, 6 do wow.fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Chromatic Whelp dies.") end
		m:BigWigs_RecvSync(waves, nil, "OldVersion") -- sent for each cleared wave by older versions
		wow.eq(bars[L["bar_beforeWaveBoss"]], nil)
		wow.advance(i < 7 and 34.2 or 20)
	end
	wow.fire("CHAT_MSG_MONSTER_YELL", L["trigger_bossNext"], "Lord Victor Nefarius")
	is(bars[L["bar_beforeWaveBoss"]], 36.5)
	wow.eq(bars[L["bar_waves7"]], nil)
	stop("Warchief Rend Blackhand")
end)
wow.test("Rend: his yell before the 7th wave stops the clock", function()
	local m, L = start("Warchief Rend Blackhand")
	m:Engage()
	wow.advance(60)
	wow.fire("CHAT_MSG_MONSTER_YELL", L["trigger_bossNext"], "Lord Victor Nefarius")
	is(bars[L["bar_beforeWaveBoss"]], 36.5)
	wow.advance(35)
	for i = 1, 7 do wow.eq(bars[L["bar_waves" .. i]], nil) end
	stop("Warchief Rend Blackhand")
end)

wow.test("Epochronos: standing in Death & Decay", function()
	local m, L = start("Time-Lord Epochronos")
	m:Engage()
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You suffer 300 Shadow damage from Echo of the Lich King's Death & Decay.")
	wow.eq(signs, 1)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You suffer 300 Shadow damage from Echo of the Lich King's Devouring Plague.")
	wow.eq(signs, 1)
	stop("Time-Lord Epochronos")
end)

wow.test("Antnormi: the emote 5 s before each roar, every 25 s", function()
	local m, L = start("Antnormi")
	local delayed
	m.DelayedBar = function(self, delay, text, time) delayed = delay + time end
	m:Engage()
	is(bars[L["bar_fearCd"]], 20)
	m:FearCastStart()
	is(bars[L["bar_fearCast"]], 5)
	m:FearCastEnd()
	wow.eq(delayed, 19.5)
	stop("Antnormi")
end)
wow.done()
