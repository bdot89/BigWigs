-- From the addon folder:
--   wowtest . Raids/Naxxramas tools/tests/test_faerlina_sapphiron.lua
-- Faerlina's silences (issue #90) and Sapphiron's enrage (issue #76), with the timings of the server
-- script (D:\MyServer\tortoise-wow, boss_faerlina.cpp, boss_sapphiron.cpp): Faerlina enrages every
-- 60 s; Widow's Embrace takes her Enrage away and puts the next one at max(time left, 30 s).
-- Sapphiron casts Berserk after 15 min with the emote "%s enrages!".

wow.advance(20) -- after the version query, and after BigWigs went to standby outside a raid

local log = {}
local spied = { "Bar", "Message", "WarningSign", "Sound", "RemoveBar", "DelayedMessage", "DelayedWarningSign",
	"DelayedSound", "CancelDelayedMessage", "CancelDelayedWarningSign", "CancelDelayedSound", "DelayedBar",
	"DelayedSync", "CancelDelayedSync", "CancelDelayedBar", "RemoveProximity", "Proximity" }
local function mod(name)
	local m = BigWigs:GetModule(name)
	wow.ok(m, "module " .. name)
	for _, k in ipairs(spied) do
		local key = k
		m[key] = function(self, a, b, c, d, e) table.insert(log, { key, a, b, c, d, e }) end
	end
	-- a sync comes back at once, as from the raid
	m.Sync = function(self, text)
		table.insert(log, { "Sync", text })
		local _, _, sync, rest = string.find(text, "^(%S+)%s*(.*)$")
		if rest == "" then rest = nil end
		self:BigWigs_RecvSync(sync, rest, "Tester")
	end
	return m
end
local function reset() log = {} end
local function all(kind, a)
	local r = {}
	for _, v in ipairs(log) do if v[1] == kind and (a == nil or v[2] == a) then table.insert(r, v) end end
	return r
end
local function find(kind, a) return all(kind, a)[1] end

----------------------------------------------------------------- Faerlina
local F = mod("Grand Widow Faerlina")
local FL = AceLibrary("AceLocale-2.2"):new("BigWigsGrand Widow Faerlina")
for _, o in ipairs({ "silence", "enrage", "mc", "bigicon", "sounds" }) do F.db.profile[o] = true end

local function engage() reset(); F:OnEngage() end
-- a mind controlled worshipper sacrificed: his Mind Control fades and he dies in the same second
local function sacrifice()
	F:BigWigs_RecvSync("FaerlinaMcEnd" .. F.revision, "Priest")
	F:BigWigs_RecvSync("FaerlinaWorshipperDies" .. F.revision)
end
local function enrageBar() local b = find("Bar", FL["bar_enrageCD"]); return b and math.floor(b[3] + 0.5) end

wow.test("Faerlina: the enrage bar at the pull is 60 s", function()
	engage()
	wow.eq(enrageBar(), 60)
	wow.ok(find("DelayedMessage", 50))
end)

wow.test("Faerlina: a silence 20 s after the pull does not move the enrage", function()
	engage(); wow.advance(20); reset()
	sacrifice()
	wow.ok(find("Message", FL["msg_silenceZero"]))
	wow.ok(find("Bar", FL["bar_silence"]))
	wow.eq(enrageBar(), nil)
end)

wow.test("Faerlina: a silence 45 s after the pull puts the enrage 30 s away", function()
	engage(); wow.advance(45); reset()
	sacrifice()
	wow.ok(find("Message", FL["msg_silencedHalf"]))
	wow.ok(find("Bar", FL["bar_silence"]))
	wow.eq(enrageBar(), 30)
end)

wow.test("#90 Faerlina: a silence 75 s after the last reset shows the message and the bars", function()
	engage(); wow.advance(75); reset()
	sacrifice()
	wow.ok(find("Message", FL["msg_silencedHalf"]), "message")
	wow.ok(find("Bar", FL["bar_silence"]), "silence bar")
	wow.eq(enrageBar(), 30)
end)

wow.test("#90 Faerlina: two silences in a row, the second 70 s after the first", function()
	engage(); wow.advance(45); sacrifice()
	wow.advance(70); reset()
	sacrifice()
	wow.ok(find("Message", FL["msg_silencedHalf"]))
	wow.ok(find("Bar", FL["bar_silence"]))
	wow.eq(enrageBar(), 30)
end)

wow.test("Faerlina: Enrage taken away 5 s after it came, next one 55 s after", function()
	engage(); wow.advance(60)
	F:Event(FL["trigger_enrage"])
	wow.ok(find("Message", FL["msg_enrageGain"]))
	wow.advance(5); reset()
	F:Event(FL["trigger_enrageFade"])
	wow.ok(find("Message", string.format(FL["msg_silencedEnrageFull"], 55)))
	wow.ok(find("Bar", FL["bar_silence"]))
	wow.eq(enrageBar(), 55)
	-- the worshipper's death that goes with it says nothing more
	reset(); sacrifice()
	wow.eq(table.getn(all("Message")), 0)
end)

wow.test("Faerlina: Enrage taken away 40 s after it came, next one 30 s after", function()
	engage(); wow.advance(60)
	F:Event(FL["trigger_enrage"])
	wow.advance(40); reset()
	sacrifice() -- the worshipper's death first, then the fade
	wow.ok(find("Message", string.format(FL["msg_silencedEnrageFull"], 30)))
	wow.eq(enrageBar(), 30)
	reset(); F:Event(FL["trigger_enrageFade"])
	wow.eq(table.getn(all("Message")), 0)
end)

wow.test("Faerlina: the silence is seen with the MC bars turned off", function()
	F.db.profile.mc = false
	engage(); wow.advance(75); reset()
	sacrifice()
	wow.ok(find("Message", FL["msg_silencedHalf"]))
	F.db.profile.mc = true
end)

----------------------------------------------------------------- Sapphiron
local S = mod("Sapphiron")
local SL = AceLibrary("AceLocale-2.2"):new("BigWigsSapphiron")

wow.test("#76 Sapphiron: the enrage events are registered", function()
	S:OnEnable()
	wow.ok(S:IsEventRegistered("CHAT_MSG_MONSTER_EMOTE"))
	wow.ok(S:IsEventRegistered("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS"))
end)

wow.test("#76 Sapphiron: her enrage emote gives the alert", function()
	S.db.profile.enrage = true
	wow.advance(15); reset()
	S:CHAT_MSG_MONSTER_EMOTE("%s enrages!", "Sapphiron")
	wow.ok(find("Message", SL["msg_enrage"]))
	wow.ok(find("RemoveBar", SL["bar_enrage"]))
	wow.ok(find("WarningSign"))
end)

wow.test("#76 Sapphiron: the Berserk buff line gives the alert too", function()
	S.db.profile.enrage = true
	wow.advance(15); reset()
	S:Event("Sapphiron gains Berserk.")
	wow.ok(find("Message", SL["msg_enrage"]))
end)

wow.test("#76 Sapphiron: another monster's emote or the option off say nothing", function()
	S.db.profile.enrage = true
	wow.advance(15); reset()
	S:CHAT_MSG_MONSTER_EMOTE("%s enrages!", "Frozen Wastes")
	wow.eq(table.getn(log), 0)
	S.db.profile.enrage = false
	wow.advance(15); reset()
	S:CHAT_MSG_MONSTER_EMOTE("%s enrages!", "Sapphiron")
	wow.eq(find("Message"), nil)
end)
