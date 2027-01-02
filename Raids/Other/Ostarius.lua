local module, L = BigWigs:ModuleDeclaration("Ostarius", "Tanaris")

module.revision = 30049
module.enabletrigger = module.translatedName
module.toggleoptions = { "conflagbar", "conflagyou", -1, "chainlightning", -1, "blizzard", "rainoffire", "frostbreath", "sonicburst", -1, "traps", "eq", "stomp", -1, "activation", -1, "phase", "portals", -1, "drawareas", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	conflagbar = "bar",
	conflagyou = "message sound sign",
	chainlightning = "bar countdown",
	blizzard = "message sound sign",
	rainoffire = "message sound sign",
	frostbreath = "message sound sign",
	sonicburst = "bar message sound sign",
	traps = "message sound sign",
	eq = "message sound sign",
	stomp = "bar",
	activation = "bar message sound countdown",
	phase = "message sound",
	portals = "bar message sound countdown",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Outdoor Raid Bosses Zone"],
	AceLibrary("Babble-Zone-2.2")["Tanaris"],
}

L:RegisterTranslations("enUS", function()
	return {
		cmd = "Ostarius",

		conflagbar_cmd = "conflagbar",
		conflagbar_name = "Conflagration Timer",
		conflagbar_desc = "Timer for Conflagration",

		conflagyou_cmd = "conflagyou",
		conflagyou_name = "Conflagration Damage Alert",
		conflagyou_desc = "Warn for Conflagration Damage",

		chainlightning_cmd = "chainlightning",
		chainlightning_name = "Chain Lightning Alert",
		chainlightning_desc = "Warn for Chain Lightning",

		blizzard_cmd = "blizzard",
		blizzard_name = "Blizzard Alert",
		blizzard_desc = "Warn for Blizzard",

		rainoffire_cmd = "rainoffire",
		rainoffire_name = "Rain of Fire Alert",
		rainoffire_desc = "Warn for Rain of Fire",

		frostbreath_cmd = "frostbreath",
		frostbreath_name = "Frost Breath Alert",
		frostbreath_desc = "Warn when you stand in front of a Defense Sentry about to breathe frost (120 degrees, 20 yards, about 3 seconds after its Blizzard). Only you are warned. Needs SuperWoW and the DucielPerf DLL.",

		drawareas_cmd = "drawareas",
		drawareas_name = "Draw Danger Areas",
		drawareas_desc = "Draw the Defensive Storm around Ostarius (silence and slow within 15 yd, damage within 10) until he loses it at 30%, the reach of his Earthquake (18 yd) shortly before each one, and the Frost Breath cone (20 yd) of a Defense Sentry from its Blizzard until it breathes, about 3 seconds later. Needs SuperWoW and the DucielPerf DLL; does nothing without them.",

		sonicburst_cmd = "sonicburst",
		sonicburst_name = "Sonic Burst Alert",
		sonicburst_desc = "Below 30%: bar until the next Sonic Burst is possible (10s after the start of the last phase, then 25 to 53s after each one), and a warning just before for a healer or a caster damage dealer within its 30 yards. It silences for 10 seconds.",

		activation_cmd = "activation",
		activation_name = "Activation timer",
		activation_desc = "Timer for boss' activation",

		phase_cmd = "phase",
		phase_name = "Phase Alert",
		phase_desc = "Warn for phase changes",

		portals_cmd = "portals",
		portals_name = "Portals Alert",
		portals_desc = "Warn for Portals",

		traps_cmd = "traps",
		traps_name = "Traps Alert",
		traps_desc = "Warn for traps phase start/end",

		eq_cmd = "eq",
		eq_name = "Earthquake Alert",
		eq_desc = "Warn for Earthquake: at the start of the last phase, then each time Ostarius is about to have lost 10% of his health since the last one",

		stomp_cmd = "stomp",
		stomp_name = "Stomp on tank Alert",
		stomp_desc = "Warn for Stomp on tank",

		--using self only because affects many people within the same second
		trigger_conflagYou = "You are afflicted by Conflagration.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		say_conflagYou = "CONFLAG ON ME! RUN AWAY!",
		bar_conflag = " Conflag",
		trigger_conflagYouFade = "Conflagration fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF

		trigger_conflagHitYou = "'s Conflagration hits you for", --CHAT_MSG_SPELL_SELF_DAMAGE
		msg_conflagHitYou = "Move away from Conflagration!",
		msg_conflagYou = "Conflagration on you - RUN AWAY!",

		trigger_chainLightning = "Ostarius's Chain Lightning", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
		bar_chainLightning = "Next Chain Lightning",

		trigger_blizzardPhase = "Elusive... Then face the might of the frost!", --CHAT_MSG_MONSTER_YELL
		msg_blizzardPhase = "No longer casting Rain of Fire - Now casting Blizzard!",
		trigger_blizzardYou = "You are afflicted by Blizzard.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		msg_blizzardYou = "Move away from Blizzard!",
		trigger_blizzardYouFade = "Blizzard fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF

		trigger_rainOfFirePhase = "Fire will burn your corruption!", --CHAT_MSG_MONSTER_YELL
		msg_rainOfFirePhase = "Now casting Rain of Fire! - No more Portals!",
		trigger_rainOfFireYou = "You are afflicted by Rain of Fire.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		msg_rainOfFireYou = "Move away from Rain of Fire!",
		trigger_rainOfFireYouFade = "Rain of Fire fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF

		msg_frostBreathSoon = "Frost Breath on you soon - Leave the cone!",

		trigger_sonicBurstYou = "You are afflicted by Sonic Burst.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		bar_sonicBurst = "Possible Sonic Burst",
		msg_sonicBurstSoon = "Sonic Burst possible soon - out of 30 yards!",
		msg_sonicBurstYou = "Sonic Burst reaches 30 yards...",


		bar_activeX = "Ostarius Activates",
		trigger_active33 = "Welcome, honored guests, to the research facility.", --CHAT_MSG_MONSTER_YELL
		msg_active33 = "Ostarius Active in 33 seconds!",

		trigger_active27 = "Please wait for the initial scanning...", --CHAT_MSG_MONSTER_YELL
		msg_active27 = "Ostarius Active in 27 seconds!",

		trigger_active17 = "WARNING! Curse of the flesh detected!", --CHAT_MSG_MONSTER_YELL
		msg_active17 = "Ostarius Active in 17 seconds!",

		trigger_active13 = "Initiating manual gate override... Gate locked successfully.", --CHAT_MSG_MONSTER_YELL
		msg_active13 = "Ostarius Active in 13 seconds!",

		trigger_active6 = "Activating defensive system for threat elimination.", --CHAT_MSG_MONSTER_YELL
		msg_active6 = "Ostarius Active in 6 seconds!",

		trigger_activeNow = "Guardians, awaken and smite these intruders!", --CHAT_MSG_MONSTER_YELL
		msg_activeNow = "Ostarius Active!",

		bar_portals = "Next Portals",
		msg_portals = "Portals!",

		trigger_engage = "Ostarius gains Defensive Storm.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS


		--p3 only, 30-28%, 20-18%, 10-8%
		trigger_earthquake = "'s Earthquake", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
		msg_earthquakeSoon = "Earthquake soon! Melee out!",
		msg_earthquakeDone = "Earthquake done! Melee in!",

		trigger_stomp = "^(.+) is afflicted by Stomp.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
		trigger_stompYou = "You are afflicted by Stomp.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		trigger_stompFade = "Stomp fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
		bar_stomp = " Stomped",

		--is there a yell for all phases?
		--is p2 or p3 the slow part?
		msg_phase2 = "Phase 2 - AoEs",
		msg_phase3 = "Phase 3 -- No longer casting Blizzard -- Go S L O W...",
		msg_phase4 = "Phase 4 - Kill the boss!",
		msg_traps = "Activating Traps! Disarm on sight!",
		msg_trapsFade = "Traps phase ended!",

		trigger_p3 = "Still you persist, servants of the old ones? Very well.", --CHAT_MSG_MONSTER_YELL
		trigger_p4 = "NO! I will not fail again!", --CHAT_MSG_MONSTER_YELL
	}
end)


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Ostarius",

    conflagbar_cmd = "conflagbar",
    conflagbar_name = "燃烧计时",
    conflagbar_desc = "燃烧技能的计时条",

    conflagyou_cmd = "conflagyou",
    conflagyou_name = "燃烧伤害警告",
    conflagyou_desc = "燃烧造成伤害时进行警告",

    chainlightning_cmd = "chainlightning",
    chainlightning_name = "闪电链警报",
    chainlightning_desc = "闪电链出现时进行警告",

    blizzard_cmd = "blizzard",
    blizzard_name = "暴风雪警告",
    blizzard_desc = "暴风雪出现时进行警告",

    rainoffire_cmd = "rainoffire",
    rainoffire_name = "火焰之雨警告",
    rainoffire_desc = "火焰之雨出现时进行警告",

    frostbreath_cmd = "frostbreath",
    frostbreath_name = "冰霜吐息警告",
    frostbreath_desc = "当你站在即将施放冰霜吐息的防御哨兵前方时警告你（120度，20码，其暴风雪之后约3秒）。只警告你自己。需要SuperWoW和DucielPerf DLL。",

    drawareas_cmd = "drawareas",
    drawareas_name = "绘制危险区域",
    drawareas_desc = "绘制奥兹塔里亚斯周围的防御风暴（15码内沉默并减速，10码内受到伤害），直到其生命值降至30%；每次地震前不久的范围（18码）；并从防御哨兵施放暴风雪开始，绘制其冰霜吐息的锥形范围（20码），直到约3秒后吐息为止。需要SuperWoW和DucielPerf DLL；没有时不起作用。",

    sonicburst_cmd = "sonicburst",
    sonicburst_name = "音爆警告",
    sonicburst_desc = "30%以下：显示下一次音爆可能出现的计时条（最终阶段开始后10秒，之后每次间隔25到53秒），并在此之前警告30码内的治疗者和施法者。音爆会沉默10秒。",

    activation_cmd = "activation",
    activation_name = "激活计时",
    activation_desc = "Boss激活的计时器",

    phase_cmd = "phase",
    phase_name = "阶段警告",
    phase_desc = "阶段出现变化时进行警告",

    portals_cmd = "portals",
    portals_name = "传送门警报",
    portals_desc = "传送门出现时进行警告",

    traps_cmd = "traps",
    traps_name = "陷阱警告",
    traps_desc = "陷阱阶段开始/结束时进行警告",

    eq_cmd = "eq",
    eq_name = "地震警告",
    eq_desc = "地震出现时进行警告",
	
    stomp_cmd = "stomp",
    stomp_name = "坦克践踏警报",
    stomp_desc = "坦克被践踏时进行警告",
	
		--using self only because affects many people within the same second
	trigger_conflagYou = "You are afflicted by Conflagration.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    say_conflagYou = "我中了燃烧！快跑开！",
    bar_conflag = " 燃烧",
	trigger_conflagYouFade = "Conflagration fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF
	
	trigger_conflagHitYou = "'s Conflagration hits you for", --CHAT_MSG_SPELL_SELF_DAMAGE
    msg_conflagHitYou = "远离燃烧效果！",
    msg_conflagYou = "你中了燃烧，快跑开！",
	
	trigger_chainLightning = "Ostarius's Chain Lightning",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_chainLightning = "下一次闪电链",
	
	trigger_blizzardPhase = "Elusive... Then face the might of the frost!", --CHAT_MSG_MONSTER_YELL
    msg_blizzardPhase = "不再施放火焰之雨 - 现在施放暴风雪！",
	trigger_blizzardYou = "You are afflicted by Blizzard.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    msg_blizzardYou = "远离暴风雪区域！",
	trigger_blizzardYouFade = "Blizzard fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF
	
	trigger_rainOfFirePhase = "Fire will burn your corruption!", --CHAT_MSG_MONSTER_YELL
    msg_rainOfFirePhase = "现在施放火焰之雨！",
	trigger_rainOfFireYou = "You are afflicted by Rain of Fire.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    msg_rainOfFireYou = "远离火焰之雨区域！",
	trigger_rainOfFireYouFade = "Rain of Fire fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF

    msg_frostBreathSoon = "冰霜吐息即将命中你 - 离开锥形范围！",

	trigger_sonicBurstYou = "You are afflicted by Sonic Burst.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    bar_sonicBurst = "可能的音爆",
    msg_sonicBurstSoon = "音爆即将可能出现 - 离开30码范围！",
    msg_sonicBurstYou = "音爆影响范围为30码...",
	
	
    bar_activeX = "奥兹塔里亚斯 激活",
	trigger_active33 = "Welcome, honored guests, to the research facility.", --CHAT_MSG_MONSTER_YELL
    msg_active33 = "奥兹塔里亚斯 33秒后激活！",
	
	trigger_active27 = "Please wait for the initial scanning...", --CHAT_MSG_MONSTER_YELL
    msg_active27 = "奥兹塔里亚斯 27秒后激活！",
	
	trigger_active17 = "WARNING! Curse of the flesh detected!", --CHAT_MSG_MONSTER_YELL
    msg_active17 = "奥兹塔里亚斯 17秒后激活！",
	
	trigger_active13 = "Initiating manual gate override... Gate locked successfully.",--CHAT_MSG_MONSTER_YELL
    msg_active13 = "奥兹塔里亚斯 13秒后激活！",
	
	trigger_active6 = "Activating defensive system for threat elimination.", --CHAT_MSG_MONSTER_YELL
    msg_active6 = "奥兹塔里亚斯 6秒后激活！",
	
	trigger_activeNow = "Guardians, awaken and smite these intruders!", --CHAT_MSG_MONSTER_YELL
    msg_activeNow = "奥兹塔里亚斯 已激活！",
	
    bar_portals = "下一次传送门",
    msg_portals = "传送门！",
	
	trigger_engage = "Ostarius gains Defensive Storm.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	
	
	--p3 only, 30-28%, 20-18%, 10-8%
	trigger_earthquake = "'s Earthquake", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    msg_earthquakeSoon = "地震即将来临！近战退后！",
    msg_earthquakeDone = "地震结束！近战输出！",
	
	trigger_stomp = "^(.+) is afflicted by Stomp.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_stompYou = "You are afflicted by Stomp.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_stompFade = "Stomp fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_stomp = " 被践踏",
	
	--is there a yell for all phases?
	--is p2 or p3 the slow part?
    msg_phase2 = "第二阶段 - 范围伤害技能",
    msg_phase3 = "第三阶段 -- 不再施放暴风雪 -- 缓慢输出...",
    msg_phase4 = "第四阶段 - 击败Boss！",
    msg_traps = "启动陷阱！看见就解除！",
    msg_trapsFade = "陷阱阶段结束！",
		
	trigger_p3 = "Still you persist, servants of the old ones? Very well.", --CHAT_MSG_MONSTER_YELL
	trigger_p4 = "NO! I will not fail again!", --CHAT_MSG_MONSTER_YELL
} end )
local timer = {
	active33 = 33,
	active27 = 27,
	active17 = 17,
	active13 = 13,
	active6 = 6,

	portals = 40,

	conflag = 10,

	chainLightning = 15,

	stomp = 12,

	-- from the start of the last phase (its yell), then from each one (server script; same recording:
	-- 10.0 s, then 29.4)
	sonicFirst = 10,
	sonicMin = 25,
	sonicMax = 53,
	sonicWarning = 2, -- before it is possible

	quakeMissed = 30,
}
local icon = {
	activeX = "inv_misc_pocketwatch_01",
	portals = "spell_arcane_portaldarnassus",

	conflag = "spell_fire_incinerate",
	blizzard = "spell_frost_icestorm",
	rainOfFire = "spell_shadow_rainoffire",
	frostBreath = "spell_frost_frostnova",
	sonicBurst = "spell_shadow_teleport",

	traps = "spell_shadow_grimward",
	earthquake = "spell_nature_earthquake",

	chainLightning = "spell_nature_chainlightning",
	stomp = "ability_warstomp",
}
local color = {
	activeX = "White",
	portals = "Cyan",

	conflag = "Red",
	chainLightning = "Blue",
	stomp = "Yellow",
	sonicBurst = "Magenta",
}
local syncName = {
	active33 = "OstariusActive33" .. module.revision,
	active27 = "OstariusActive27" .. module.revision,
	active17 = "OstariusActive17" .. module.revision,
	active13 = "OstariusActive13" .. module.revision,
	active6 = "OstariusActive6" .. module.revision,
	activeNow = "OstariusActiveNow" .. module.revision,

	portals = "OstariusPortals" .. module.revision,

	conflag = "OstariusConflag" .. module.revision,
	conflagFade = "OstariusConflagFade" .. module.revision,

	chainLightning = "OstariusChainLightning" .. module.revision,

	phase2 = "OstariusPhase2" .. module.revision,
	phase3 = "OstariusPhase3" .. module.revision,
	phase4 = "OstariusPhase4" .. module.revision,

	traps = "OstariusTraps" .. module.revision,
	trapsFade = "OstariusTrapsFade" .. module.revision,

	eqSoon = "OstariusEqSoon" .. module.revision,
	eq = "OstariusEq" .. module.revision,
	sonicBurst = "OstariusSonicBurst" .. module.revision,
	stomp = "OstariusStomp" .. module.revision,
	stompFade = "OstariusStompFade" .. module.revision,

	rainOfFirePhase = "OstariusRainOfFirePhase" .. module.revision,
	blizzardPhase = "OstariusBlizzardPhase" .. module.revision,
}

-- Defense Sentries (4, from 70% to 30% and again from 15%). Kill of 26 Dec 2026 (DucielReplay): Rain
-- of Fire (24669) then, from 50%, Blizzard (21367) every 16.1-25.0 s each, drawn by Plugins/AreasGround.lua;
-- 2.8-3.7 s after its Blizzard (15 of 15) the same sentry breathes frost, with no cast to see. They
-- breathe the way they faced when they appeared, whoever they aim at: 15 players hit up to 50 degrees
-- off it and 18.5 yd, those missed at 68 degrees or from 20.3 yd. Server script: 120 degrees, 20 yd
-- between centers. Their model does turn in the client: its facing is not to be read, so the four
-- places and facings are kept here.
local spellId = {
	blizzard = 21367,
	frostBreath = 22479,
	harshWinds = 57001,
	sonicBurst = 23918,
	earthquake = 19798,
}
local BREATH_LATEST = 4 -- s after the Blizzard
local BREATH_RANGE = 20
local BREATH_HALF_ANGLE = math.pi / 3
local breathCone = { shape = "cone", radius = BREATH_RANGE, angle = 120, r = 0.2, g = 0.85, b = 1, fill = 0.25 }
local sentries = { -- x, y, facing
	{ -9613.08, -2828.02, 1.145 },
	{ -9617.70, -2743.98, 5.265 },
	{ -9572.84, -2840.13, 1.410 },
	{ -9581.63, -2728.22, 4.910 },
}
local SENTRY_NEAR = 3 -- yd

-- Defensive Storm (57002), on him until 30%, not from 15% on: Harsh Winds (57001) every second, from
-- his center (same recording, 530 of them): silence and slow within 15 yd, 2000 damage within 10.
-- Drawn as long as the winds blow: right too for who arrives in the fight, and after a /reload.
-- Almost no fill: the melee stand in it all along. Pink: his portals light the floor violet.
local STORM_GAP = 3
local stormEdge = { shape = "circle", radius = 15, r = 1, g = 0.15, b = 0.5, fill = 0.02, edge = 1 }
local stormCore = { shape = "circle", radius = 10, r = 1, g = 0.15, b = 0.5, fill = 0.03, edge = 0.6 }

-- Earthquake (19798), below 30%: 18 yd from his center, with the Stomp (27993, 10 yd). Not at fixed
-- healths: the first within 5 s of the yell of the last phase, whatever his health, then each time he
-- has lost 10% since the last one, its decimals dropped. Same recording: 27.6%, 17.0%, 6.2%; in
-- game 29.3% then 19.0%, a player 17.5 yd away hit.
local QUAKE_AHEAD = 2 -- % before it, 4 to 5 s in that raid
local quakeArea = { shape = "circle", radius = 18, r = 1, g = 0.85, b = 0.2, fill = 0.1 }

-- Sonic Burst (23918): 30 yd from his center (hit up to 27.5 yd, missed from 31.2), silence for 10 s
local SONIC_RANGE = 30
local notCasters = { WARRIOR = true, ROGUE = true, HUNTER = true }

local cones = {} -- sentry about to breathe -> { ends, told, x, y, z, facing }

local phase = 1
local traps = nil
local portalsOver = nil
local lastHealth = nil  -- his health, last seen (percent)
local quakeHealth = nil -- his health at the last earthquake (percent)
local quakeTold = nil   -- the next earthquake was told

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug

	self:RegisterEvent("CHAT_MSG_MONSTER_YELL") --trigger_active33, trigger_active27, trigger_active17, trigger_active13, trigger_active6, trigger_activeNow, trigger_p3, trigger_p4, trigger_blizzardPhase, trigger_rainOfFirePhase

	self:RegisterEvent("UNIT_HEALTH")

	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --Harsh Winds of Ostarius, Frost Breath of the Defense Sentries
	end

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_earthquake, trigger_chainLightning
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_earthquake, trigger_chainLightning
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_earthquake, trigger_chainLightning

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_engage

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_conflagYou, trigger_blizzardYou, trigger_rainOfFireYou, trigger_sonicBurstYou, trigger_stomp
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_stomp
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_stomp

	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "Event") --trigger_conflagHitYou

	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_conflagYouFade, trigger_blizzardYouFade, trigger_rainOfFireYouFade, trigger_stompFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_stompFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_stompFade


	self:ThrottleSync(3, syncName.active33)
	self:ThrottleSync(3, syncName.active27)
	self:ThrottleSync(3, syncName.active17)
	self:ThrottleSync(3, syncName.active13)
	self:ThrottleSync(3, syncName.active6)
	self:ThrottleSync(3, syncName.activeNow)

	self:ThrottleSync(10, syncName.portals)

	self:ThrottleSync(0, syncName.conflag)
	self:ThrottleSync(0, syncName.conflagFade)

	self:ThrottleSync(5, syncName.chainLightning)

	self:ThrottleSync(10, syncName.phase2)
	self:ThrottleSync(10, syncName.phase3)
	self:ThrottleSync(10, syncName.phase4)

	self:ThrottleSync(10, syncName.traps)
	self:ThrottleSync(10, syncName.trapsFade)

	self:ThrottleSync(10, syncName.eqSoon)
	self:ThrottleSync(10, syncName.eq)
	self:ThrottleSync(10, syncName.sonicBurst)
	self:ThrottleSync(5, syncName.stomp)
	self:ThrottleSync(0, syncName.stompFade)

	self:ThrottleSync(10, syncName.blizzardPhase)
	self:ThrottleSync(10, syncName.rainOfFirePhase)
end

function module:OnEngage()
	phase = 1
	traps = nil
	portalsOver = nil
	lastHealth, quakeHealth, quakeTold = nil, nil, nil
	self:BreathsOver()
end

function module:OnDisengage()
	self:BreathsOver()
	self:StormOver()
	self:QuakeOver()
	self:CancelScheduledEvent("OstariusSonic")
end

function module:UNIT_CASTEVENT(caster, target, action, spell)
	if action ~= "CAST" or not caster then return end
	if spell == spellId.blizzard then
		self:BreathSoon(caster)
	elseif spell == spellId.frostBreath then
		self:BreathOver(caster)
	elseif spell == spellId.harshWinds then
		self:StormBlows(caster)
	elseif spell == spellId.sonicBurst and BigWigs:IsMob(UnitName(caster), module.translatedName) then
		self:Sync(syncName.sonicBurst)
	elseif spell == spellId.earthquake and BigWigs:IsMob(UnitName(caster), module.translatedName) then
		self:Sync(syncName.eq)
	end
end

function module:StormBlows(boss)
	self:CancelScheduledEvent("OstariusStorm")
	self:ScheduleEvent("OstariusStorm", self.StormOver, STORM_GAP, self)
	if not self:CanDrawAreas() then return end
	local kept = BigWigsAreas:Of(self)
	if kept and kept.storm then return end
	self:KeepArea("storm", boss, stormEdge)
	self:KeepArea("stormcore", boss, stormCore)
end

function module:StormOver()
	self:CancelScheduledEvent("OstariusStorm")
	self:RemoveArea("storm")
	self:RemoveArea("stormcore")
end

function module:OnOptionSet(key)
	-- (back on: drawn again at the next winds, or the next breath)
	if key == "drawareas" and not self.db.profile.drawareas then
		self:RemoveAreas()
	end
end

local function SentryAt(guid)
	local ok, x, y, z = pcall(DP_UnitWorldPosition, guid)
	if not (ok and x and y and z) then return nil end
	for _, s in ipairs(sentries) do
		if math.abs(x - s[1]) <= SENTRY_NEAR and math.abs(y - s[2]) <= SENTRY_NEAR then
			return { ends = GetTime() + BREATH_LATEST, x = x, y = y, z = z, facing = s[3] }
		end
	end
	return nil
end

function module:BreathSoon(sentry)
	-- (not where the four stand: which way it breathes is not known, and a wrong cone is worse than none)
	local cone = type(DP_UnitWorldPosition) == "function" and SentryAt(sentry)
	if not cone then return end
	cones[sentry] = cone
	self:DrawAreaAt("breath" .. sentry, cone.x, cone.y, cone.z, cone.facing, breathCone, BREATH_LATEST, sentry)
	if not self:IsEventScheduled("OstariusBreath") then
		self:ScheduleRepeatingEvent("OstariusBreath", self.CheckBreaths, 0.2, self)
	end
	self:CheckBreaths()
end

function module:BreathOver(sentry)
	if not cones[sentry] then return end
	cones[sentry] = nil
	self:RemoveArea("breath" .. sentry)
	if not next(cones) then
		self:CancelScheduledEvent("OstariusBreath")
		self:RemoveWarningSign(icon.frostBreath)
	end
end

function module:BreathsOver()
	for sentry in pairs(cones) do self:BreathOver(sentry) end
end

local function InCone(cone)
	if UnitIsDeadOrGhost("player") then return false end
	local ok, x, y, z = pcall(DP_UnitWorldPosition, "player")
	if not (ok and x and y and z) then return false end
	x, y, z = x - cone.x, y - cone.y, z - cone.z
	if x * x + y * y + z * z > BREATH_RANGE * BREATH_RANGE then return false end
	local off = math.mod(math.abs(math.atan2(y, x) - cone.facing), 2 * math.pi)
	if off > math.pi then off = 2 * math.pi - off end
	return off <= BREATH_HALF_ANGLE
end

-- also for who walks into a cone before the breath; once for each breath; never for the raid warnings
function module:CheckBreaths()
	local now = GetTime()
	for sentry, cone in pairs(cones) do
		if now >= cone.ends then
			self:BreathOver(sentry)
		elseif not cone.told and self.db.profile.frostbreath and InCone(cone) then
			cone.told = true
			self:Ability("frostbreath"):Say("move"):UnderYou(L["msg_frostBreathSoon"], nil, "Urgent", true)
			self:Ability("frostbreath"):WarningSign(icon.frostBreath, cone.ends - now)
			self:Ability("frostbreath"):Say("move"):Sound("RunAway")
		end
	end
	if not next(cones) then self:CancelScheduledEvent("OstariusBreath") end
end

function module:CHAT_MSG_MONSTER_YELL(msg, sender)
	if msg == L["trigger_active33"] then
		self:Sync(syncName.active33)
	elseif msg == L["trigger_active27"] then
		self:Sync(syncName.active27)
	elseif msg == L["trigger_active17"] then
		self:Sync(syncName.active17)
	elseif msg == L["trigger_active13"] then
		self:Sync(syncName.active13)
	elseif msg == L["trigger_active6"] then
		self:Sync(syncName.active6)
	elseif msg == L["trigger_activeNow"] then
		self:Sync(syncName.activeNow)

	elseif msg == L["trigger_p3"] then
		self:Sync(syncName.phase3)
	elseif msg == L["trigger_p4"] then
		self:Sync(syncName.phase4)

	elseif msg == L["trigger_blizzardPhase"] then
		self:Sync(syncName.blizzardPhase)
	elseif msg == L["trigger_rainOfFirePhase"] then
		self:Sync(syncName.rainOfFirePhase)
	end
end

function module:UNIT_HEALTH(msg)
	if BigWigs:IsMob(UnitName(msg), module.translatedName) then
		-- (in points for him, not in percent)
		local health = BigWigs:GetHealthPercent(msg)
		if not health then return end
		lastHealth = health
		if health >= 71 and phase ~= 1 then
			phase = 1
			if traps ~= nil then
				traps = nil
			end
		elseif phase == 1 and health < 70 and health >= 31 then
			self:Sync(syncName.phase2)
		elseif traps == nil and health < 50 and health >= 31 then
			self:Sync(syncName.traps)
		elseif traps == true and health <= 30 then
			self:Sync(syncName.trapsFade)
		elseif quakeHealth and not quakeTold and health > 0 and health <= quakeHealth - 10 + QUAKE_AHEAD then
			self:Sync(syncName.eqSoon)
		end
	end
end

function module:Event(msg)
	if msg == L["trigger_engage"] then
		module:SendEngageSync()

	elseif msg == L["trigger_conflagYou"] then
		self:Sync(syncName.conflag .. " " .. UnitName("Player"))
		if self.db.profile.conflagyou then
			BigWigs:SendChat(L["say_conflagYou"], "SAY")
			self:Ability("conflagyou"):Say("runaway"):OnYou(L["msg_conflagYou"], nil, "Urgent", true)
		end

	elseif msg == L["trigger_conflagYouFade"] then
		self:Sync(syncName.conflagFade .. " " .. UnitName("Player"))

	elseif string.find(msg, L["trigger_conflagHitYou"]) and self.db.profile.conflagyou then
		self:Ability("conflagyou"):Say("move"):UnderYou(L["msg_conflagHitYou"], nil, "Urgent")
		self:Ability("conflagyou"):WarningSign(icon.conflag, 0.7)
		self:Ability("conflagyou"):Say("move"):Sound("Info")


	elseif string.find(msg, L["trigger_chainLightning"]) then
		self:Sync(syncName.chainLightning)


	elseif string.find(msg, L["trigger_stomp"]) then
		local _, _, stompPlayer, _ = string.find(msg, L["trigger_stomp"])
		if UnitName("Target") ~= nil and UnitName("TargetTarget") ~= nil then
			if BigWigs:IsMob(UnitName("Target"), "Ostarius") and UnitName("TargetTarget") == stompPlayer then
				self:Sync(syncName.stomp .. " " .. stompPlayer)
			end
		end

	elseif string.find(msg, L["trigger_stompYou"]) then
		if UnitName("Target") ~= nil and UnitName("TargetTarget") ~= nil then
			if BigWigs:IsMob(UnitName("Target"), "Ostarius") and UnitName("TargetTarget") == UnitName("Player") then
				self:Sync(syncName.stomp .. " " .. UnitName("Player"))
			end
		end

	elseif string.find(msg, L["trigger_stompFade"]) then
		local _, _, stompFadePlayer, _ = string.find(msg, L["trigger_stompFade"])
		if stompFadePlayer == "you" then
			stompFadePlayer = UnitName("Player")
		end
		self:Sync(syncName.stompFade .. " " .. stompFadePlayer)


	elseif msg == L["trigger_blizzardYou"] and self.db.profile.blizzard then
		self:Ability("blizzard"):Say("move"):UnderYou(L["msg_blizzardYou"], nil, "Urgent")
		self:Ability("blizzard"):WarningSign(icon.blizzard, 10)
		self:Ability("blizzard"):Say("move"):Sound("RunAway")

	elseif msg == L["trigger_blizzardYouFade"] and self.db.profile.blizzard then
		self:RemoveWarningSign(icon.blizzard)


	elseif msg == L["trigger_rainOfFireYou"] and self.db.profile.rainoffire then
		self:Ability("rainoffire"):Say("move"):UnderYou(L["msg_rainOfFireYou"], nil, "Urgent")
		self:Ability("rainoffire"):WarningSign(icon.rainOfFire, 10)
		self:Ability("rainoffire"):Say("move"):Sound("RunAway")

	elseif msg == L["trigger_rainOfFireYouFade"] and self.db.profile.rainoffire then
		self:RemoveWarningSign(icon.rainOfFire)


	elseif msg == L["trigger_sonicBurstYou"] and self.db.profile.sonicburst then
		if UnitClass("Player") == "Priest" or UnitClass("Player") == "Mage" or UnitClass("Player") == "Warlock" or UnitClass("Player") == "Hunter" then
			self:Ability("sonicburst"):Message(L["msg_sonicBurstYou"], "Urgent", false, nil, false)
			self:Ability("sonicburst"):WarningSign(icon.sonicBurst, 1)
		end

	elseif string.find(msg, L["trigger_earthquake"]) then
		self:Sync(syncName.eq)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.active33 and self.db.profile.activation then
		self:Active33()
	elseif sync == syncName.active27 and self.db.profile.activation then
		self:Active27()
	elseif sync == syncName.active17 and self.db.profile.activation then
		self:Active17()
	elseif sync == syncName.active13 and self.db.profile.activation then
		self:Active13()
	elseif sync == syncName.active6 and self.db.profile.activation then
		self:Active6()
	elseif sync == syncName.activeNow then
		-- always run: it also starts the portal loop
		self:ActiveNow()

	elseif sync == syncName.portals and self.db.profile.portals then
		self:Portals()

	elseif sync == syncName.conflag and rest and self.db.profile.conflagbar then
		self:Conflag(rest)
	elseif sync == syncName.conflagFade and rest and self.db.profile.conflagbar then
		self:ConflagFade(rest)

	elseif sync == syncName.chainLightning and self.db.profile.chainlightning then
		self:ChainLightning()

	-- phase changes always run (phase tracking, portal loop); "phase" only hides the messages
	elseif sync == syncName.phase2 then
		self:Phase2()
	elseif sync == syncName.phase3 then
		self:Phase3()
	elseif sync == syncName.phase4 then
		self:Phase4()

	elseif sync == syncName.blizzardPhase then
		self:BlizzardPhase()
	elseif sync == syncName.rainOfFirePhase then
		self:RainOfFirePhase()

	elseif sync == syncName.traps and self.db.profile.traps then
		self:Traps()
	elseif sync == syncName.trapsFade then
		self:TrapsFade()

	elseif sync == syncName.eqSoon then
		self:QuakeSoon()
	elseif sync == syncName.eq then
		self:EQ()

	elseif sync == syncName.sonicBurst then
		self:SonicBurst()

	elseif sync == syncName.stomp and rest and self.db.profile.stomp then
		self:Stomp(rest)
	elseif sync == syncName.stompFade and rest and self.db.profile.stomp then
		self:StompFade(rest)
	end
end

function module:Active33()
	self:RemoveBar(L["bar_activeX"])
	self:Ability("activation"):Bar(L["bar_activeX"], timer.active33, icon.activeX, true, color.activeX)
	self:Ability("activation"):Countdown(L["bar_activeX"], timer.active33)
	self:Ability("activation"):Message(L["msg_active33"], "Attention", false, nil, false)
end

function module:Active27()
	self:RemoveBar(L["bar_activeX"])
	self:Ability("activation"):Bar(L["bar_activeX"], timer.active27, icon.activeX, true, color.activeX)
	self:Ability("activation"):Countdown(L["bar_activeX"], timer.active27)
	self:Ability("activation"):Message(L["msg_active27"], "Attention", false, nil, false)
end

function module:Active17()
	self:RemoveBar(L["bar_activeX"])
	self:Ability("activation"):Bar(L["bar_activeX"], timer.active17, icon.activeX, true, color.activeX)
	self:Ability("activation"):Countdown(L["bar_activeX"], timer.active17)
	self:Ability("activation"):Message(L["msg_active17"], "Attention", false, nil, false)
end

function module:Active13()
	self:RemoveBar(L["bar_activeX"])
	self:Ability("activation"):Bar(L["bar_activeX"], timer.active13, icon.activeX, true, color.activeX)
	self:Ability("activation"):Countdown(L["bar_activeX"], timer.active13)
	self:Ability("activation"):Message(L["msg_active13"], "Attention", false, nil, false)
end

function module:Active6()
	self:RemoveBar(L["bar_activeX"])
	self:Ability("activation"):Bar(L["bar_activeX"], timer.active6, icon.activeX, true, color.activeX)
	self:Ability("activation"):Countdown(L["bar_activeX"], timer.active6)
	self:Ability("activation"):Message(L["msg_active6"], "Attention", false, nil, false)
end

function module:ActiveNow()
	if self.db.profile.activation then
		self:RemoveBar(L["bar_activeX"])
		self:Ability("activation"):Message(L["msg_activeNow"], "Attention", false, nil, false)
		self:Ability("activation"):Sound("Alarm")
	end

	portalsOver = nil
	self:Sync(syncName.portals)
end

function module:Portals()
	-- no portals after the Rain of Fire phase, even if an older client still syncs them
	if portalsOver then
		return
	end
	self:Ability("portals"):Message(L["msg_portals"], "Urgent", false, nil, false)
	self:Ability("portals"):Bar(L["bar_portals"], timer.portals, icon.portals, true, color.portals)
	self:Ability("portals"):Countdown(L["bar_portals"], timer.portals)
	self:DelayedSync(timer.portals, syncName.portals)
end

function module:Conflag(rest)
	self:Ability("conflagbar"):DebuffBar("Conflagration", rest, rest .. L["bar_conflag"], timer.conflag, icon.conflag, true, color.conflag)
end

function module:ConflagFade(rest)
	self:RemoveBar(rest .. L["bar_conflag"])
end

function module:ChainLightning()
	self:RemoveBar(L["bar_chainLightning"])
	self:Ability("chainlightning"):Bar(L["bar_chainLightning"], timer.chainLightning, icon.chainLightning, true, color.chainLightning)
	self:Ability("chainlightning"):Countdown(L["bar_chainLightning"], timer.chainLightning)
end

function module:Phase2()
	phase = 2
	if self.db.profile.phase then
		self:Ability("phase"):Message(L["msg_phase2"], "Important", false, nil, false)
	end
end

function module:Phase3()
	phase = 3
	self:BreathsOver() -- the sentries leave, and his storm
	self:StormOver()
	self:QuakeSoon()
	self:WaitForSonic(timer.sonicFirst)
	if self.db.profile.phase then
		self:Ability("phase"):Message(L["msg_phase3"], "Important", false, nil, false)
	end

	if self.db.profile.chainlightning then
		self:ChainLightning()
	end
end

-- `longest`: seconds until the latest it was seen or can be; nil: only the first is known
function module:WaitForSonic(first, longest)
	self:RemoveBar(L["bar_sonicBurst"])
	self:ScheduleEvent("OstariusSonic", self.WarnOfSonic, first - timer.sonicWarning, self)
	if not self.db.profile.sonicburst then return end
	if longest then
		self:Ability("sonicburst"):IntervalBar(L["bar_sonicBurst"], first, longest, icon.sonicBurst, true, color.sonicBurst)
	else
		self:Ability("sonicburst"):Bar(L["bar_sonicBurst"], first, icon.sonicBurst, true, color.sonicBurst)
	end
end

function module:SonicBurst()
	self:WaitForSonic(timer.sonicMin, timer.sonicMax)
end

-- (about where this player stands: not for the raid warnings)
function module:WarnOfSonic()
	if not self.db.profile.sonicburst or UnitIsDeadOrGhost("player") or not self:PlaysCaster() then return end
	local boss = BigWigsAreas and BigWigsAreas:FindNearbyCreature("Ostarius")
	local distance = boss and BigWigs:GetCenterDistance(boss)
	if not distance or distance > SONIC_RANGE then return end
	self:Ability("sonicburst"):OnYou(L["msg_sonicBurstSoon"], nil, "Urgent", true, "Info")
end

function module:PlaysCaster()
	local _, class = UnitClass("player")
	if notCasters[class] then return false end
	local role = BigWigs:PlayerRole()
	return role ~= "melee" and role ~= "tank" -- (not known: yes)
end

function module:Phase4()
	phase = 4
	if self.db.profile.phase then
		self:Ability("phase"):Message(L["msg_phase4"], "Important", false, nil, false)
	end
end

function module:RainOfFirePhase()
	portalsOver = true
	self:RemoveBar(L["bar_portals"])
	self:CancelDelayedSync(syncName.portals)

	if self.db.profile.phase then
		self:Ability("phase"):Message(L["msg_rainOfFirePhase"], "Important", false, nil, false)
	end
end

function module:BlizzardPhase()
	if self.db.profile.phase then
		self:Ability("phase"):Message(L["msg_blizzardPhase"], "Important", false, nil, false)
	end
end

function module:Traps()
	if traps == nil and self.db.profile.traps then
		local disarms = UnitClass("Player") == "Rogue"
		self:AbilityFor("traps", nil, disarms):Message(L["msg_traps"], "Personal", false, nil, false)
		self:AbilityFor("traps", nil, disarms):Sound("Beware")
		self:AbilityFor("traps", nil, disarms):WarningSign(icon.traps, 1)
	end
	traps = true
end

function module:TrapsFade()
	if traps == true and self.db.profile.traps then
		local disarms = UnitClass("Player") == "Rogue"
		self:AbilityFor("traps", nil, disarms):Message(L["msg_trapsFade"], "Personal", false, nil, false)
		self:AbilityFor("traps", nil, disarms):Sound("Beware")
		self:AbilityFor("traps", nil, disarms):WarningSign(icon.traps, 1)
	end
	traps = nil
end

-- who is near him: the earthquake reaches them
local function Close()
	return UnitClass("Player") == "Warrior" or UnitClass("Player") == "Rogue" or UnitClass("Player") == "Shaman" or UnitClass("Player") == "Druid" or UnitClass("Player") == "Paladin"
end

-- told when the next one is near: at the start of the last phase, then by his health
function module:QuakeSoon()
	if quakeTold then return end
	quakeTold = true
	self:KeepArea("quake", module.translatedName, quakeArea)
	self:ScheduleEvent("OstariusQuake", self.QuakeMissed, timer.quakeMissed, self)
	if self.db.profile.eq then
		local close = Close()
		self:AbilityFor("eq", nil, close):Say("runaway"):Message(L["msg_earthquakeSoon"], "Urgent", false, nil, false)
		self:AbilityFor("eq", nil, close):Say("runaway"):Sound("RunAway")
		self:AbilityFor("eq", nil, close):WarningSign(icon.earthquake, 1)
	end
end

-- (the raid stopped hitting him, or nobody saw it: the circle does not stay)
function module:QuakeMissed()
	self:RemoveArea("quake")
end

function module:QuakeOver()
	self:CancelScheduledEvent("OstariusQuake")
	self:RemoveArea("quake")
end

-- his health in percent: UnitHealth gives points for him
function module:Health()
	local boss = BigWigsAreas and BigWigsAreas:FindNearbyCreature("Ostarius")
	return boss and BigWigs:GetHealthPercent(boss) or lastHealth
end

function module:EQ()
	self:QuakeOver()
	-- (the server drops the decimals too)
	local health = self:Health()
	quakeHealth = health and math.floor(health) or nil
	quakeTold = nil
	if self.db.profile.eq then
		local close = Close()
		self:AbilityFor("eq", nil, close):Message(L["msg_earthquakeDone"], "Positive", false, nil, false)
		self:AbilityFor("eq", nil, close):WarningSign(icon.earthquake, 1)
		self:AbilityFor("eq", nil, close):Sound("Info")
	end
end

function module:Stomp(rest)
	self:Ability("stomp"):DebuffBar("Stomp", rest, rest .. L["bar_stomp"], timer.stomp, icon.stomp, true, color.stomp)
end

function module:StompFade(rest)
	self:RemoveBar(rest .. L["bar_stomp"])
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	phase = keep("phase", phase)
	traps = keep("traps", traps)
	portalsOver = keep("portalsOver", portalsOver)
	lastHealth = keep("lastHealth", lastHealth)
	quakeHealth = keep("quakeHealth", quakeHealth)
	quakeTold = keep("quakeTold", quakeTold)
end)
-- not kept: cones, over before the end of a loading screen
