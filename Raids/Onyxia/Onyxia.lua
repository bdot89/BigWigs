
----------------------------------
--      Module Declaration      --
----------------------------------

local module, L = BigWigs:ModuleDeclaration("Onyxia", "Onyxia's Lair")

module.revision = 20004 -- To be overridden by the module!
module.enabletrigger = module.translatedName -- string or table {boss, add1, add2}
module.toggleoptions = {"flamebreath", "deepbreath", "wingbuffet", "fireball", "whelps", "phase", "onyfear", "drawareas", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	flamebreath = "bar",
	deepbreath = "bar message sound sign",
	wingbuffet = "bar",
	fireball = "bar sign",
	whelps = "bar countdown",
	phase = "message sound",
	onyfear = "bar message sound sign countdown",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Onyxia's Lair"],
	AceLibrary("Babble-Zone-2.2")["Onyxia's Lair"],
}

---------------------------------
--      Module specific Locals --
---------------------------------


local timer = {
	firstFear = 5,
	-- Onyxia Chronicle logs (Nov 2026, 40 fears): 17.3-28.7 s from one fear to the next
	-- (5-95%, 16.0-32.6 at the extremes), so 15.5-31 s after the 1.5 s cast; was 15
	fear = {15.5, 31},
	fearCast = 1.5,
	wingbuffet = 1,
	-- Flame Breath (2 s cast), same logs: the first starts 10.2-18.8 s after the pull
	-- (13), then 10.9-19.9 s apart (5-95%, 76): 8.9-18 s after a cast ends
	flameBreathFirst = {10, 19},
	flameBreath = {8.9, 18},
	flameBreathCast = 2,
	fireball = 3,
	fireballMarks = 5,
	-- Whelps of phase 2 (raid recordings of 9 fights, Nov-Dec 2026), from her yell: 16 of them from
	-- 16.2-17.9 s on, over 7 s; the next wave (6-8) 38.1-38.4 s after the first one began, then one
	-- every 33-34 s
	whelpsFirst = 17,
	whelpsSecond = 38.2,
	whelps = 33.1,
}
local icon = {
	wingbuffet = "INV_Misc_MonsterScales_14",
	fear = "Spell_Shadow_Possession",
	deepbreath = "Spell_Fire_SelfDestruct",
	deepbreath_sign = "Spell_Fire_Lavaspawn",
	fireball = "Spell_Fire_FlameBolt",
	whelps = "INV_Misc_Head_Dragon_Black",
}
local syncName = {
	deepbreath = "OnyDeepBreath"..module.revision,
	phase2 = "OnyPhaseTwo"..module.revision,
	phase3 = "OnyPhaseThree"..module.revision,
	flamebreath = "OnyFlameBreath"..module.revision,
	fireball = "OnyFireball"..module.revision,
	fear = "OnyBellowingRoar"..module.revision,
}

local transitioned = false
local phase = 0

----------------------------
--      Localization      --
----------------------------

L:RegisterTranslations("enUS", function() return {
	cmd = "Onyxia",
	engage_trigger = "must leave my lair to feed",

	deepbreath_cmd = "deepbreath",
	deepbreath_name = "Deep Breath",
	deepbreath_desc = "Warn when Onyxia begins to cast Deep Breath.",

	flamebreath_cmd = "flamebreath",
	flamebreath_name = "Flame Breath",
	flamebreath_desc = "Warn when Onyxia begins to cast Flame Breath.",

	wingbuffet_cmd = "wingbuffet",
	wingbuffet_name = "Wing Buffet",
	wingbuffet_desc = "Warn for Wing Buffet.",

	fireball_cmd = "fireball",
	fireball_name = "Fireball",
	fireball_desc = "Warn for Fireball and mark its target (needs leader or assistant).",

	whelps_cmd = "whelps",
	whelps_name = "Whelps",
	whelps_desc = "Bar for the next wave of whelps in phase 2 (16 in the first, then 6 to 8).",

	phase_cmd = "phase",
	phase_name = "Phase",
	phase_desc = "Warn for Phase Change.",

	onyfear_cmd = "onyfear",
	onyfear_name = "Fear",
	onyfear_desc = "Warn for Bellowing Roar in phase 3.",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Tail Sweep",
	drawareas_desc = "Draw the Tail Sweep zone (90 degrees, 30 yd) behind Onyxia while she is on the ground. Needs the DucielPerf DLL; does nothing without it. Her breaths, Fireball and Deep Breath are drawn by the Areas plugin.",

	deepbreath_trigger = "takes in a deep breath",
	flamebreath_trigger = "Onyxia begins to cast Flame Breath.",
	wingbuffet_trigger = "Onyxia begins to cast Wing Buffet.",
	fireball_trigger = "Onyxia begins to cast Fireball.",
	phase2_trigger = "from above",
	phase3_trigger = "It seems you'll need another lesson",
	fear_trigger = "Onyxia begins to cast Bellowing Roar.",
	fear_over_trigger = "Bellowing Roar",

	warn1 = "Deep Breath incoming!",
	phase1text = "Phase 1",
	phase2text = "Phase 2",
	phase3text = "Phase 3",
	feartext = "Fear soon!",
	fear_cast = "Fear",
	fear_next = "Next Fear",
	deepbreath_cast = "Deep Breath",
	flamebreath_cast = "Flame Breath",
	flamebreath_next = "Next Flame Breath",
	wingbuffet_cast = "Wing Buffet",
	fireball_cast = "Fireball on %s",
	whelps_first = "Whelps (16)",
	whelps_next = "Next Whelps",
} end )

L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Onyxia",
    engage_trigger = "必须离开巢穴去觅食",

    deepbreath_cmd = "deepbreath",
    deepbreath_name = "深呼吸警报",
    deepbreath_desc = "奥妮克希亚开始施放深呼吸时进行警告",

    flamebreath_cmd = "flamebreath",
    flamebreath_name = "烈焰吐息警报",
    flamebreath_desc = "奥妮克希亚开始施放烈焰吐息时进行警告",

    wingbuffet_cmd = "wingbuffet",
    wingbuffet_name = "龙翼打击警报",
    wingbuffet_desc = "龙翼打击出现时进行警告",

    fireball_cmd = "fireball",
    fireball_name = "火球术警报",
    fireball_desc = "火球术出现时进行警告",

    whelps_cmd = "whelps",
    whelps_name = "雏龙警报",
    whelps_desc = "第二阶段下一波雏龙的计时条（第一波16只，之后每波6到8只）",

    phase_cmd = "phase",
    phase_name = "阶段警报",
    phase_desc = "阶段改变时进行警告",

    onyfear_cmd = "onyfear",
    onyfear_name = "低沉咆哮警报",
    onyfear_desc = "第三阶段低沉咆哮时进行警告",

    -- zhCN is registered first, so AceLocale uses it as the base locale: every key
    -- of the other locales has to be here too, or enUS errors and the module stops
    -- loading (no OnEngage: no Tail Sweep, no Deep Breath warning)
    drawareas_cmd = "drawareas",
    drawareas_name = "Draw Tail Sweep",
    drawareas_desc = "Draw the Tail Sweep zone (90 degrees, 30 yd) behind Onyxia while she is on the ground. Needs the DucielPerf DLL; does nothing without it. Her breaths, Fireball and Deep Breath are drawn by the Areas plugin.",

    deepbreath_trigger = "深吸了一口气",
    flamebreath_trigger = "奥妮克希亚开始施放火息术。",
    wingbuffet_trigger = "奥妮克希亚开始施放龙翼攻击。",
    fireball_trigger = "奥妮克希亚开始施放火球术。",
    phase2_trigger = "从上面把你们",
    phase3_trigger = "看来你还需要再上一课",
    fear_trigger = "奥妮克希亚开始施放低沉咆哮。",
    fear_over_trigger = "低沉咆哮" ,

    warn1 = "深呼吸即将到来！",
    phase1text = "第一阶段",
    phase2text = "第二阶段",
    phase3text = "第三阶段",
    feartext = "即将恐惧！",
    fear_cast = "低沉咆哮",
    fear_next = "下一次低沉咆哮",
    deepbreath_cast = "深呼吸",
    flamebreath_cast = "烈焰吐息",
    flamebreath_next = "下一次烈焰吐息",
    wingbuffet_cast = "龙翼打击",
	fireball_cast = "火球目标 %s",
	whelps_first = "雏龙（16只）",
	whelps_next = "下一波雏龙",
} end )

L:RegisterTranslations("esES", function() return {
	--cmd = "Onyxia",
	engage_trigger = "must leave my lair to feed",

	--deepbreath_cmd = "deepbreath",
	deepbreath_name = "Respiración",
	deepbreath_desc = "Avisa cuando Onyxia comience a lanzar Respiración.",

	--flamebreath_cmd = "flamebreath",
	flamebreath_name = "Aliento de llamarada",
	flamebreath_desc = "Avisa cuando Onyxia comience a lanzar Aliento de llamarada.",

	--wingbuffet_cmd = "wingbuffet",
	wingbuffet_name = "Festín de alas",
	wingbuffet_desc = "Avisa para Festín de alas.",

	--fireball_cmd = "fireball",
	fireball_name = "Bola de Fuego",
	fireball_desc = "Avisa para Bola de Fuego.",

	--phase_cmd = "phase",
	phase_name = "Fase",
	phase_desc = "Avisa para cambio de fase.",

	--onyfear_cmd = "onyfear",
	onyfear_name = "Miedo",
	onyfear_desc = "Avisa para Clamor bramante en fase 3.",

	deepbreath_trigger = "takes in a deep breath",
	flamebreath_trigger = "Onyxia comienza a lanzar Aliento de llamarada.",
	wingbuffet_trigger = "Onyxia comienza a lanzar Festín de alas.",
	fireball_trigger = "Onyxia comienza a lanzar Bola de Fuego.",
	phase2_trigger = "de encima",
	phase3_trigger = "It seems you'll need another lesson",
	fear_trigger = "Onyxia comienza a lanzar Clamor bramante.",
	fear_over_trigger = "Clamor bramante",

	warn1 = "¡Respiración entrante!",
	phase1text = "Fase 1",
	phase2text = "Fase 2",
	phase3text = "Fase 3",
	feartext = "¡Miedo pronto!",
	fear_cast = "Miedo",
	fear_next = "Próximo Miedo",
	deepbreath_cast = "Respiración",
	flamebreath_cast = "Aliento de llamarada",
	wingbuffet_cast = "Festín de alas",
	fireball_cast = "Bola de Fuego a %s",
	whelps_first = "Crías (16)",
	whelps_next = "Próximas crías",
} end )

L:RegisterTranslations("deDE", function() return {
	cmd = "Onyxia",
	engage_trigger = "must leave my lair to feed",

	deepbreath_cmd = "deepbreath",
	deepbreath_name = "Tiefer Atem",
	deepbreath_desc = "Warnen, wenn Onyxia beginnt Tiefer Atem zu casten.",

	flamebreath_cmd = "flamebreath",
	flamebreath_name = "Flammenatem",
	flamebreath_desc = "Warnen, wenn Onyxia beginnt Flammenatem zu casten.",

	wingbuffet_cmd = "wingbuffet",
	wingbuffet_name = "Fl\195\188gelsto\195\159",
	wingbuffet_desc = "Alarm f\195\188r Fl\195\188gelsto\195\159.",

	fireball_cmd = "fireball",
	fireball_name = "Feuerball",
	fireball_desc = "Alarm f\195\188r Feuerball.",

	phase_cmd = "phase",
	phase_name = "Phasen-Benachrichtigung",
	phase_desc = "Verk\195\188ndet den Phasenwechsel des Bosses.",

	onyfear_cmd = "onyfear",
	onyfear_name = "Furcht",
	onyfear_desc = "Warne vor Dr\195\182hnendes Gebr\195\188ll in Phase 3.",

	deepbreath_trigger = "holt tief Luft",
	flamebreath_trigger = "Onyxia beginnt Flammenatem zu wirken.",
	wingbuffet_trigger = "Onyxia beginnt Fl\195\188gelsto\195\159 zu wirken.",
	fireball_trigger = "Onyxia beginnt Feuerball zu wirken.",
	fear_trigger = "Onyxia beginnt Dr\195\182hnendes Gebr\195\188ll zu wirken.",
	fear_over_trigger = "Dr\195\182hnendes Gebr\195\188ll",
	phase2_trigger = "from above",
	phase3_trigger = "Es scheint, als wenn Ihr eine weitere Lektion braucht",

	warn1 = "Tiefer Atem kommen!",
	phase1text = "Phase 1",
	phase2text = "Phase 2",
	phase3text = "Phase 3",
	feartext = "Furcht bald!",
	fear_cast = "Furcht",
	fear_next = "Nächste Furcht",
	deepbreath_cast = "Tiefer Atem",
	flamebreath_cast = "Flammenatem",
	wingbuffet_cast = "Fl\195\188gelsto\195\159",
	fireball_cast = "Feuerball on %s",
	whelps_first = "Welpen (16)",
	whelps_next = "Nächste Welpen",
} end )

local fireballTarget = nil
local iconNumber = 8

------------------------------
--      Initialization      --
------------------------------

module:RegisterYellEngage(L["engage_trigger"])

-- called after module is enabled
function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE")
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE")
	self:RegisterEvent("UNIT_HEALTH")
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF")

	self:ThrottleSync(10, syncName.deepbreath)
	self:ThrottleSync(10, syncName.phase2)
	self:ThrottleSync(10, syncName.phase3)
	self:ThrottleSync(5, syncName.flamebreath)
	self:ThrottleSync(2, syncName.fireball)
	self:ThrottleSync(5, syncName.fear)
end

-- called after module is enabled and after each wipe
function module:OnSetup()
	transitioned = false
	self.started = false
	phase = 0
	fireballTarget = nil
	iconNumber = 8
end

-- Tail Sweep (15847): logs show hits up to 40-45 deg either side of straight
-- behind (none past 50), up to 30 yd. Drawn while she is on the ground, laid over
-- the lair's uneven floor (`ground`) and laid again when she moves or turns.
local tailSweepArea = { shape = "cone", radius = 30, angle = 90, rotation = 180, turn = true, ground = true,
                        r = 1, g = 0.5, b = 0, fill = 0.12, edge = 0.8 }

-- called after boss is engaged
function module:OnEngage()
	if self.db.profile.phase and not self.started then
		self:Ability("phase"):Message(L["phase1text"], "Attention")
	end
	phase = 1
	self:KeepArea("tailSweep", module.translatedName, tailSweepArea)
	if self.db.profile.flamebreath then
		self:Ability("flamebreath"):IntervalBar(L["flamebreath_next"], timer.flameBreathFirst[1], timer.flameBreathFirst[2], "Spell_Fire_Fire", true, "orange")
	end
end

-- called after boss is disengaged (wipe(retreat) or victory)
function module:OnDisengage()
end

------------------------------
--      Event Handlers      --
------------------------------

function module:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if string.find(msg, L["deepbreath_trigger"]) then
		self:Sync(syncName.deepbreath)
	end
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if (string.find(msg, L["phase2_trigger"])) then
		self:Sync(syncName.phase2)
	elseif (string.find(msg, L["phase3_trigger"])) then
		self:Sync(syncName.phase3)
	end
end

function module:UNIT_HEALTH(arg1) --temporary workaround until Phase2 yell gets fixed
	if BigWigs:IsMob(UnitName(arg1), module.translatedName) then
		local health = UnitHealth(arg1)
		if health > 60 and health <= 65 and not transitioned then
			self:Sync(syncName.phase2)
		elseif health > 65 then
			transitioned = false
		end
end
end

function module:CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE(msg)
	if msg == L["fear_trigger"] then
		self:Sync(syncName.fear)
	elseif msg == L["flamebreath_trigger"] then
		self:Sync(syncName.flamebreath)
	elseif msg == L["wingbuffet_trigger"] and self.db.profile.wingbuffet then -- made local because 1s cast, with sync it would not be very accurate
		self:Ability("wingbuffet"):Bar(L["wingbuffet_cast"], timer.wingbuffet, icon.wingbuffet, true, "yellow")
	elseif msg == L["fireball_trigger"] then
		self:Sync(syncName.fireball)
	end
end

function module:CHAT_MSG_SPELL_AURA_GONE_SELF(msg)
	if string.find(msg, L["fear_over_trigger"]) then
		self:RemoveWarningSign(icon.fear)
	end
end


------------------------------
--      Synchronization	    --
------------------------------

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.phase2 then
		self:Phase2()
	elseif sync == syncName.phase3 then
		self:Phase3()
	elseif sync == syncName.deepbreath then
		self:DeepBreath()
	elseif sync == syncName.flamebreath  then
		self:FlameBreath()
	elseif sync == syncName.fireball  then
		self:Fireball()
	elseif sync == syncName.fear  then
		self:Fear()
	end
end

------------------------------
--      Sync Handlers	    --
------------------------------

function module:Phase2()
	if phase < 3 then
		self:RemoveArea("tailSweep") -- in the air
		-- no Flame Breath while she flies: drop the pending bar
		self:CancelDelayedBar(L["flamebreath_next"])
		self:RemoveBar(L["flamebreath_next"])
	end
	if phase < 2 then
		transitioned = true --to stop sending new syncs
		phase = 2
		if self.db.profile.phase then
			self:Ability("phase"):Message(L["phase2text"], "Important", false, "Alarm")
		end
		self:WhelpsIn(L["whelps_first"], timer.whelpsFirst, timer.whelpsSecond)
	end
end

-- the bar of a wave due in `delay` s; the one after it comes `after` s later
function module:WhelpsIn(text, delay, after)
	if self.db.profile.whelps then
		self:Ability("whelps"):Bar(text, delay, icon.whelps, true, "magenta")
		self:Ability("whelps"):Countdown(text, delay)
	end
	self:ScheduleEvent("OnyxiaWhelps", self.WhelpsIn, delay, self, L["whelps_next"], after, timer.whelps)
end

function module:StopWhelps()
	self:CancelScheduledEvent("OnyxiaWhelps")
	self:RemoveBar(L["whelps_first"])
	self:RemoveBar(L["whelps_next"])
end

function module:Phase3()
	if phase < 3 then
		self:StopWhelps()
		self:KeepArea("tailSweep", module.translatedName, tailSweepArea) -- landed
		if self.db.profile.phase then
			self:Ability("phase"):Message(L["phase3text"], "Important", true, "Beware")
		end
		if self.db.profile.onyfear then
			self:Ability("onyfear"):Bar(L["fear_next"], timer.firstFear + timer.fearCast, icon.fear, true, "blue")
			self:Ability("onyfear"):Countdown(L["fear_next"], timer.firstFear + timer.fearCast)
		end
		phase = 3
	end
end

function module:DeepBreath()
	-- the Areas plugin turns the predicted breath band red from now (the ~5 s cast) to the end of the fire
	if BigWigsAreas and BigWigsAreas.DeepBreathCast then BigWigsAreas:DeepBreathCast() end
	if self.db.profile.deepbreath then
		self:Ability("deepbreath"):Say("runaway"):Message(L["warn1"], "Important", true, "RunAway")
		self:Ability("deepbreath"):Bar(L["deepbreath_cast"], 5, icon.deepbreath, true, "black")
		self:Ability("deepbreath"):WarningSign(icon.deepbreath_sign, 5)
	end
end

function module:FlameBreath()
	if self.db.profile.flamebreath then
		self:RemoveBar(L["flamebreath_next"])
		self:Ability("flamebreath"):Bar(L["flamebreath_cast"], timer.flameBreathCast, "Spell_Fire_Fire", true, "red")
		-- the next one's window, from the end of the cast (phases 1 and 3)
		self:Ability("flamebreath"):DelayedIntervalBar(timer.flameBreathCast, L["flamebreath_next"], timer.flameBreath[1], timer.flameBreath[2],
			"Spell_Fire_Fire", true, "orange")
	end
end

-- Her target is the Fireball's target when the cast starts, and turns to the NEXT one's
-- 0.03-0.15 s later (8 raid recordings, 225 Fireballs: right in all of them 0.005-0.02 s after
-- the start, in only 107 at 0.1 s). So it is read at once. The first Fireball of a series starts
-- just before she has a target: read again on the next frame.
function module:Fireball()
	self:CancelScheduledEvent("OnyxiaDelayedFireballCheck")
	self:CheckTarget()
	if fireballTarget then
		self:FireballOn(fireballTarget)
	else
		self:ScheduleEvent("OnyxiaDelayedFireballCheck", self.DelayedFireballCheck, 0.01, self)
	end
end

function module:DelayedFireballCheck()
	self:CheckTarget()
	self:FireballOn(fireballTarget)
end

-- name: nil when nobody in the raid shows her target
function module:FireballOn(name)
	if not self.db.profile.fireball then return end
	if name then
		self:Icon(name, iconNumber)
		iconNumber = iconNumber - 1
		if iconNumber < 7 then
			iconNumber = 8
		end
		if name == UnitName("player") then
			self:Ability("fireball"):WarningSign(icon.fireball, timer.fireball)
		end
		-- one every 3 s in a series: after the last one, the marks go back
		self:ScheduleEvent("OnyxiaFireballMarks", self.RemoveIcon, timer.fireballMarks, self, true)
	else
		-- the marks still up belong to earlier targets
		self:CancelScheduledEvent("OnyxiaFireballMarks")
		self:RemoveIcon(true)
	end
	self:Ability("fireball"):Bar(string.format(L["fireball_cast"], name or "Unknown"), timer.fireball, icon.fireball, true, "red")
end

function module:Fear()
	self:StopWhelps() -- she only roars on the ground: phase 3, even if its yell was missed
	if self.db.profile.onyfear then
		self:RemoveBar(L["fear_next"]) -- remove timer bar

		self:Ability("onyfear"):Message(L["feartext"], "Important", true, "Alarm")
		self:Ability("onyfear"):Bar(L["fear_cast"], timer.fearCast, icon.fear, true, "white") -- add cast bar
		-- the next one's window, from the end of the cast
		self:Ability("onyfear"):DelayedIntervalBar(timer.fearCast, L["fear_next"], timer.fear[1], timer.fear[2], icon.fear, true, "blue")
		self:Ability("onyfear"):WarningSign(icon.fear, 5)
	end
end

-----------------------
-- Utility Functions --
-----------------------

-- fireballTarget: her target now, nil if nobody shows it
function module:CheckTarget()
	local i
	local newtarget = nil
	local enemy = self:ToString()

	if BigWigs:IsMob(UnitName("playertarget"), enemy) then
		newtarget = UnitName("playertargettarget")
	else
		for i = 1, GetNumRaidMembers(), 1 do
			if BigWigs:IsMob(UnitName("Raid"..i.."target"), enemy) then
				newtarget = UnitName("Raid"..i.."targettarget")
				break
			end
		end
	end
	fireballTarget = newtarget
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	transitioned = keep("transitioned", transitioned)
	phase = keep("phase", phase)
	fireballTarget = keep("fireballTarget", fireballTarget)
	iconNumber = keep("iconNumber", iconNumber)
end)
