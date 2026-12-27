
local module, L = BigWigs:ModuleDeclaration("Razorgore the Untamed", "Blackwing Lair")

module.revision = 30141
module.enabletrigger = {"Razorgore the Untamed", "Grethok the Controller"}
module.toggleoptions = {"polymorph", "dominatemind", "slow", -1, "phase", "eggs", "orb", "mindexhaustion", -1, "volley", "conflagration", "warstomp", "drawareas", "worldicons", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	polymorph = "bar message sound sign me for:magic",
	dominatemind = "bar message sound sign countdown me for:magic",
	slow = "bar message sound sign countdown for:magic",
	phase = "bar message sound countdown",
	eggs = "bar message sound countdown",
	orb = "bar message sound sign countdown me",
	mindexhaustion = "bar",
	volley = "bar message sound sign countdown",
	conflagration = "bar message sound sign me",
	warstomp = "bar countdown",
}

local eggsTotal = 20

L:RegisterTranslations("enUS", function() return {
	cmd = "Razorgore",

	--Phase 1
	polymorph_cmd = "polymorph",
	polymorph_name = "Polymorph Alert",
	polymorph_desc = "Warn for Polymorph",
	
	dominatemind_cmd = "dominatemind",
	dominatemind_name = "Dominate Mind Alert",
	dominatemind_desc = "Warn for Dominate Mind",
	
	
	slow_cmd = "slow",
	slow_name = "Slow Alert",
	slow_desc = "Warn for Slow",

	--Phase 2
	phase_cmd = "phase",
	phase_name = "Phase Change Alert",
	phase_desc = "Warn for Phase Change",
	
	eggs_cmd = "eggs",
	eggs_name = "Eggs Counter",
	eggs_desc = "Counter for Black Dragon Eggs destroyed",

	orb_cmd = "orb",
	orb_name = "Orb Control Alert",
	orb_desc = "Warn for Orb Control",
	
	mindexhaustion_cmd = "mindexhaustion",
	mindexhaustion_name = "Mind Exhaustion Alert",
	mindexhaustion_desc = "Warn for Mind Exhaustion",
	
--Phase 3
	volley_cmd = "volley",
	volley_name = "Fireball Volley Alert",
	volley_desc = "Warn for Fireball Volley",

	worldicons_cmd = "worldicons",
	worldicons_name = "Conflagration World Icon",
	worldicons_desc = "Show the Conflagration icon over every player who burns, with their name and the time left. No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

	conflagration_cmd = "conflagration",
	conflagration_name = "Conflagration Alert",
	conflagration_desc = "Warn for Conflagration",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw a 5 yd circle around each player hit by Conflagration (they burn everyone near them) while it lasts. His Fireball Volley, Conflagration cone and War Stomp are drawn by the Areas plugin. Needs the DucielPerf DLL; does nothing without it.",
	
	warstomp_cmd = "warstomp",
	warstomp_name = "War Stomp Alert",
	warstomp_desc = "Warn for War Stomp",
	
	
--Phase 1
	trigger_engage = "Intruders have breached the hatchery!", --CHAT_MSG_MONSTER_YELL
	
	trigger_polyYou = "You are afflicted by Greater Polymorph.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_polyOther = "^(.+) is afflicted by Greater Polymorph.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_polyFade = "Greater Polymorph fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY //CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_poly = " Polymorph",
	msg_poly = " Polymorphed - Dispel!",
	
	trigger_mcYou =  "You are afflicted by Dominate Mind", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE -- spell 14515, by Grethok (12 s into the fight, if he lives that long)
	trigger_mcOther2 = "^(.+) %(.+%) is afflicted by Dominate Mind", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE -- spell 14515
	trigger_mcOther = "^(.+) is afflicted by Dominate Mind", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE -- spell 14515
	trigger_mcFade = "Dominate Mind fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY //CHAT_MSG_SPELL_AURA_GONE_OTHER -- spell 14515
	bar_mc = " MC",
	msg_mc = " MC - Dispel!",
	
	trigger_slow = "afflicted by Slow.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	bar_slow = "Slowed",
	msg_slow = "Slow - Dispel!",
	
--Phase 2
		--there is no p2 trigger, orb is controllable from the start
		--timer for mobs spawn starts when?
	bar_mobsSpawn = "Mobs Spawn",
	
	trigger_destroyEggCast = "Razorgore the Untamed begins to cast Destroy Egg.", --CHAT_MSG_SPELL_FRIENDLYPLAYER_BUFF
	bar_destroyEggCast = "Destroying Egg",
	bar_destroyEggCd = "Destroy Egg CD",
	
		--doesn't happen every time; unreliable
	--trigger_eggDestroyed1 = "You'll pay for forcing me to do this!", --CHAT_MSG_MONSTER_YELL
	--trigger_eggDestroyed2 = "Fools! These eggs are more precious than you know!", --CHAT_MSG_MONSTER_YELL
	--trigger_eggDestroyed3 = "No! Not another one! I'll have your heads for this atrocity!", --CHAT_MSG_MONSTER_YELL
	
		--without SuperWoW: eggCast, then no re-cast and the orb still held for 3sec -> destroyed
	bar_eggsCounter = "Eggs Left",
	msg_eggCounter = "/"..eggsTotal.." Eggs Destroyed",
	
	trigger_mindExhaustionYou = "You are afflicted by Mind Exhaustion.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_mindExhaustionOther = "^(.+) is afflicted by Mind Exhaustion.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_mindExhaustionFade = "Mind Exhaustion fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY //CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_mindExhaustion = " Mind Exhaustion",
	
		--there is no orb control trigger, aside from gain mind exhaustion
			--and then, there is no orb control fade trigger at all
				--must go with check raid pet
	--trigger_orbControl = "",
	bar_orb = " Orb Control",
	msg_orb = " is Controlling Razorgore",
	msg_orbFade = "Razorgore is loose!",
	
--Phase 3
	trigger_phase3 = "troops flee as the power of the controlling power of the orb is drained.", --CHAT_MSG_MONSTER_EMOTE
	msg_phase3 = "All Eggs are Destroyed - Phase 3 - Razorgore is free!",
	
	trigger_volleyCast = "Razorgore the Untamed begins to cast Fireball Volley.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_volleyCd = "Fireball Volley CD",
	bar_volleyCast = "Casting Fireball Volley",
	msg_volley = "Fireball Volley - Hide!",
	
	trigger_conflagrationYou = "You are afflicted by Conflagration.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_conflagrationOther = "^(.+) is afflicted by Conflagration.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_conflagrationFade = "Conflagration fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY //CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_conflagrationCd = "Conflagration CD",
	bar_conflagrationDur = " Conflagration",
	msg_conflagration = " Conflagration",
	
	trigger_conflagHitYou = "Conflagration hits you for", --CHAT_MSG_SPELL_SELF_DAMAGE
	msg_conflagHitYou = "Move away from Conflag'd person you idiot!!!",
	
	trigger_warStomp = "Razorgore the Untamed's War Stomp", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_warStompDur = "War Stomped",
	bar_warStompCd = "War Stomp CD",
} end)

local timer = {
	polymorph = 20,
	mc = 15,
	slow = 10,
	
	mobSpawn = 46, --from engage
	
	orb = 90,
	mindExhaustion = 60,
	
	eggCast = 3,
	eggCd = 7, -- from Destroy Egg SPELL_GO to the next SPELL_START: min 7.04s, median 7.5s over 152 casts (BWL Chronicle logs)
	
	volleyFirstCd = 10,
	volleyCd = {12.5,17.5}, -- {14.5,19.5} - 2sec cast; Chronicle logs: 16.7 to 19.6 cast to cast (lebron's fork: 14.7 to 19.2)
	volleyCast = 2,
	
	conflagrationCd = {6,14}, --{16,24} - 10sec dur; Chronicle logs: 16.8 to 22.3 (lebron's fork: 16.4 to 23.8)
	conflagrationFirst = {2,12}, -- phase 3's first after the 20th egg / the emote (0.2 s apart): 2.1-6.1 s in the Chronicle logs (11 kills), 8.1 and 11.9 s in the two replay recordings
	conflagrationDur = 10,
	warStompAfterConflag = 10, -- phase 3's first War Stomp: 10.0 s after his first Conflagration (logs)

	warStompFirstCd = 9, --saw 9.615
	warStompCd = 25, --30 - 5sec dur, saw 30.628
	warStompDur = 5,
}
local icon = {
	polymorph = "spell_nature_polymorph",
	mc = "spell_shadow_shadowworddominate",
	slow = "spell_nature_slow",
	
	mobSpawn = "spell_holy_prayerofspirit",
	
	orb = "INV_Misc_Gem_Pearl_03",
	mindExhaustion = "spell_shadow_teleport",
	
	egg = "inv_egg_03",
	
	volley = "Spell_Fire_FlameBolt",
	
	conflagration = "spell_fire_incinerate",
	
	warStomp = "ability_warstomp",
}
local color = {
	polymorph = "Blue",
	mc = "Black",
	slow = "Yellow",
	
	mobSpawn = "White",
	
	orb = "Cyan",
	mindExhaustion = "Black",
	
	eggCast = "Green",
	eggCd = "Yellow",
	eggBar = "Magenta",
	
	volleyCd = "Cyan",
	volleyCast = "Blue",
	
	conflagrationCd = "Orange",
	conflagrationDur = "Red",
	
	warStompCd = "Magenta",
	warStompDur = "Black",
}
local syncName = {
--Phase 1
	polymorph = "RazorgorePolymorph"..module.revision,
	polymorphFade = "RazorgorePolymorphFade"..module.revision,
	
	mc = "RazorgoreMc"..module.revision,
	mcFade = "RazorgoreMcFade"..module.revision,
	
	slow = "RazorgoreSlow"..module.revision,
	
--Phase 2
	orb = "RazorgoreOrbStart2"..module.revision,
	orbFade = "RazorgoreOrbStop2"..module.revision,
	
	mindExhaustion = "RazorgoreMindExhaustion"..module.revision,
	mindExhaustionFade = "RazorgoreMindExhaustionFade"..module.revision,
	
	destroyEggCast = "RazorgoreEggStart2"..module.revision,
	eggDestroyed = "RazorgoreEgg2"..module.revision, -- the count, seen or guessed from the chat
	eggSeen = "RazorgoreEggCast"..module.revision, -- the count of a client that sees the casts, see Egg count
	
--Phase 3
	phase3 = "RazorgorePhase3"..module.revision,
	volley = "RazorgoreVolleyCast"..module.revision,
	
	conflagration = "RazorgoreConflagration"..module.revision,
	conflagrationFade = "RazorgoreConflagrationFade"..module.revision,
	
	warStomp = "RazorgoreWarStomp"..module.revision,
}

local spellId = {
	destroyEgg = 19873, -- logs: 20 successful casts per kill, ~10.5s apart; START (3s) then GO or FAIL
	conflagration = 23023, -- its cone is drawn by the Areas plugin (Plugins/Areas.lua castSpells)
}

-- over each player it hits (Plugins/WorldIcons.lua)
local conflagIcon = { aura = "Conflagration", spell = spellId.conflagration, duration = timer.conflagrationDur, outlives = true,
	texture = "Interface\\Icons\\" .. icon.conflagration, auraTexture = "Interface\\Icons\\" .. icon.conflagration,
	size = 2, showName = true }
local conflagCastAt = nil -- GetTime() of his last cast of it (SuperWoW)

local phase = "phase1"
local eggsDestroyed = 0
local eggAt = -100 -- GetTime() of the last egg counted
local eggWatchedAt = -100 -- GetTime() of the last cast event of Destroy Egg, ours or another client's
local eggsSure = nil -- the count comes from cast events since the pull, with no guess in it
local eggsBase = nil -- the count started with the fight, or was taken from the raid since (reload)
local pullAt = -100 -- GetTime() of the engage yell
local castEventEggs = nil -- true once a SuperWoW cast event has been seen
local castEggs = 0 -- Destroy Egg casts this client saw itself (SuperWoW)
local orbController = nil
local exhaustedMinds = {}
local lastConflagTime = nil -- GetTime() of his last Conflagration
local stompFromConflag = nil -- phase 3's first War Stomp bar already set from a Conflagration
-- GetTime() of what led to phase 3 and of his first Conflagration, for /bwrazordebug
local dbg = {}

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL") --trigger_engage
	
	self:RegisterEvent("CHAT_MSG_MONSTER_EMOTE") --trigger_phase3
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_polyYou, trigger_mcYou, trigger_slow, trigger_mindExhaustionYou, trigger_conflagrationYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_polyOther, trigger_mcOther, trigger_slow, trigger_mindExhaustionOther, trigger_conflagrationOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_polyOther, trigger_mcOther, trigger_slow, trigger_mindExhaustionOther, trigger_conflagrationOther
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_polyFade, trigger_mcFade, trigger_mindExhaustionFade, trigger_conflagrationFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_polyFade, trigger_mcFade, trigger_mindExhaustionFade, trigger_conflagrationFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_polyFade, trigger_mcFade, trigger_mindExhaustionFade, trigger_conflagrationFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_FRIENDLYPLAYER_BUFF", "Event") --trigger_destroyEggCast

	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "Event") --trigger_conflagHitYou
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_warStomp
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_warStomp
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_volleyCast, trigger_warStomp

	-- SuperWoW: exact Destroy Egg start/success/fail instead of guessing from chat
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT")
	end

	self:ThrottleSync(3, syncName.polymorph)
	self:ThrottleSync(3, syncName.polymorphFade)
	self:ThrottleSync(3, syncName.mc)
	self:ThrottleSync(3, syncName.mcFade)
	self:ThrottleSync(3, syncName.slow)
	
	self:ThrottleSync(1, syncName.orb)
	self:ThrottleSync(1, syncName.orbFade)
	
	self:ThrottleSync(1, syncName.mindExhaustion)
	self:ThrottleSync(1, syncName.mindExhaustionFade)
	
	self:ThrottleSync(1, syncName.destroyEggCast)
	self:ThrottleSync(3, syncName.eggDestroyed)
	self:ThrottleSync(3, syncName.eggSeen)
	
		self:ThrottleSync(5, syncName.phase3)
	self:ThrottleSync(5, syncName.volley)
	
	self:ThrottleSync(5, syncName.conflagration)
	self:ThrottleSync(3, syncName.conflagrationFade)
	
	self:ThrottleSync(3, syncName.warStomp)
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
end

function module:OnEngage()
	phase = "phase 1"
	eggsDestroyed = 0
	castEventEggs = nil
	castEggs = 0
	orbController = nil
	eggAt, eggWatchedAt = -100, -100
	-- engaged by the yell: no egg yet. Otherwise (reload, late arrival) some may be gone
	eggsBase = (GetTime() - pullAt) < 10
	eggsSure = eggsBase
	dbg.eggLog = {}
	exhaustedMinds = {}
	lastConflagTime = nil
	stompFromConflag = nil

	if self.db.profile.eggs then
		self:Ability("eggs"):StartBar("BigWigs_StartCounterBar", L["bar_eggsCounter"], eggsTotal, "Interface\\Icons\\"..icon.egg, true, color.eggBar)
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_eggsCounter"], eggsDestroyed)
	end
	self:ScheduleRepeatingEvent("Razorgore_OrbControlCheck", self.OrbControlCheck, 0.5, self)
	
	if self.db.profile.phase then
		self:Ability("phase"):Bar(L["bar_mobsSpawn"], timer.mobSpawn, icon.mobSpawn, true, color.mobSpawn)
		self:Ability("phase"):Countdown(L["bar_mobsSpawn"], timer.mobSpawn)
	end
end

function module:OnDisengage()
	self:CancelScheduledEvent("Razorgore_OrbControlCheck")
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if string.find(msg, L["trigger_engage"]) then
		pullAt = GetTime()
		if eggsDestroyed == 0 then eggsBase, eggsSure = true, true end
		module:SendEngageSync()
	end
end

function module:CHAT_MSG_MONSTER_EMOTE(msg)
	if string.find(msg, L["trigger_phase3"]) then
		dbg.emoteAt = GetTime()
		self:Sync(syncName.phase3)
	end
end

function module:Event(msg)
--phase 1
	if msg == L["trigger_polyYou"] then
		self:Sync(syncName.polymorph .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_polyOther"]) then
		local _,_,polyPlayer,_ = string.find(msg, L["trigger_polyOther"])
		self:Sync(syncName.polymorph .. " " .. polyPlayer)
		
	elseif string.find(msg, L["trigger_polyFade"]) then
		local _,_,polyFadePlayer,_ = string.find(msg, L["trigger_polyFade"])
		if polyFadePlayer == "you" then polyFadePlayer = UnitName("Player") end
		self:Sync(syncName.polymorphFade .. " " .. polyFadePlayer)
		
		
	elseif string.find(msg, L["trigger_mcYou"]) then
		self:Sync(syncName.mc .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_mcOther2"]) then
		local _,_,mcPlayer,_ = string.find(msg, L["trigger_mcOther2"])
		self:Sync(syncName.mc .. " " .. mcPlayer)

	elseif string.find(msg, L["trigger_mcOther"]) then
		local _,_,mcPlayer,_ = string.find(msg, L["trigger_mcOther"])
		self:Sync(syncName.mc .. " " .. mcPlayer)
		
	elseif string.find(msg, L["trigger_mcFade"]) then
		local _,_,mcFadePlayer,_ = string.find(msg, L["trigger_mcFade"])
		if mcFadePlayer == "you" then mcFadePlayer = UnitName("Player") end
		self:Sync(syncName.mcFade .. " " .. mcFadePlayer)
		
	
	elseif string.find(msg, L["trigger_slow"]) then
		self:Sync(syncName.slow)
		
		
--phase 2
	elseif msg == L["trigger_destroyEggCast"] then
		self:Sync(syncName.destroyEggCast)

		-- fallback guess when nobody sees the cast events
		self:CancelScheduledEvent("Razorgore_DestroyEgg")
		self:ScheduleEvent("Razorgore_DestroyEgg", self.Razorgore_DestroyEgg, 3, self)
		
	
	
	elseif msg == L["trigger_mindExhaustionYou"] then
		self:Sync(syncName.mindExhaustion .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_mindExhaustionOther"]) then
		local _,_,mindExhaustionPlayer,_ = string.find(msg, L["trigger_mindExhaustionOther"])
		self:Sync(syncName.mindExhaustion .. " " .. mindExhaustionPlayer)
		
	elseif string.find(msg, L["trigger_mindExhaustionFade"]) then
		-- (it lasts 60 s from the orb click, whatever he casts then: no sign of an interrupted cast)
		local _,_,mindExhaustionFadePlayer,_ = string.find(msg, L["trigger_mindExhaustionFade"])
		if mindExhaustionFadePlayer == "you" then mindExhaustionFadePlayer = UnitName("Player") end
		self:Sync(syncName.mindExhaustionFade .. " " .. mindExhaustionFadePlayer)



--phase 3
	elseif msg == L["trigger_volleyCast"] then
		self:Sync(syncName.volley)
		
		
	elseif msg == L["trigger_conflagrationYou"] then
		if not dbg.firstConflagChat then dbg.firstConflagChat, dbg.firstConflagMsg = GetTime(), msg end
		self:ConflagratedArea(UnitName("Player"))
		self:AuraIcon(conflagIcon, UnitName("player"), "line", conflagCastAt)
		self:Sync(syncName.conflagration .. " " .. UnitName("Player"))

	elseif string.find(msg, L["trigger_conflagrationOther"]) then
		local _,_,conflagPlayer,_ = string.find(msg, L["trigger_conflagrationOther"])
		if not dbg.firstConflagChat then dbg.firstConflagChat, dbg.firstConflagMsg = GetTime(), msg end
		self:ConflagratedArea(conflagPlayer)
		self:AuraIcon(conflagIcon, conflagPlayer, "line", conflagCastAt)
		self:Sync(syncName.conflagration .. " " .. conflagPlayer)

	elseif string.find(msg, L["trigger_conflagrationFade"]) then
		local _,_,conflagFadePlayer,_ = string.find(msg, L["trigger_conflagrationFade"])
		if conflagFadePlayer == "you" then conflagFadePlayer = UnitName("Player") end
		self:RemoveArea("conflag" .. conflagFadePlayer)
		self:Sync(syncName.conflagrationFade .. " " .. conflagFadePlayer)
	
	elseif string.find(msg, L["trigger_conflagHitYou"]) and self.db.profile.conflagration and not string.find(msg, "Your Conflagration hits you for") then
		self:ConflagHitYou()
	
	elseif string.find(msg, L["trigger_warStomp"]) then
		self:Sync(syncName.warStomp)
	end
end

-- Egg count
-- ---------
-- With SuperWoW the cast events tell an egg from an interrupted cast. The chat only shows the
-- start of the cast: a client without SuperWoW guesses the egg 3 s later, and is wrong when
-- the cast was interrupted (14 of the 18 interrupted casts in the logs).
-- * eggSeen: only from clients that see the cast events and whose count has no guess in it, at
--   the start of each cast (count unchanged: "I am watching this one") and at each egg. It is
--   believed, up or down.
-- * eggDestroyed: every client, as in 2.0.42 and before, where it is the only one and anyone's
--   guess counts. Ignored for a cast that is watched; otherwise one egg at most per report.
--   prodigeomix's BigWigs 2.0.7 sends it without a count, just after our own cast event.
local EGG_GAP = 9 -- two eggs are 10.0 s apart at least (logs); less: one of them was a guess
local EGG_SAME = 5 -- a cast event this soon after an egg is that egg, already reported
local EGG_WATCH = 8 -- a cast is watched for this long after its last cast event

local function logEgg(text)
	if not dbg.eggLog or table.getn(dbg.eggLog) >= 150 then return end
	table.insert(dbg.eggLog, string.format("%.1f s: %s (count %d)", GetTime() - pullAt, text, eggsDestroyed))
end

local function eggWatched()
	return (GetTime() - eggWatchedAt) < EGG_WATCH
end

local function razorgoreHeld()
	for i=1,GetNumRaidMembers() do
		if BigWigs:IsMob(UnitName("RaidPet"..i), "Razorgore the Untamed") then return true end
	end
end

-- 3 s after the chat line of the cast
function module:Razorgore_DestroyEgg()
	if eggWatched() or (GetTime() - eggAt) < EGG_GAP then return end
	if orbController and not razorgoreHeld() then
		logEgg("orb lost during the cast, not counted")
		return
	end
	eggsSure = nil
	self:SetEggs(eggsDestroyed + 1)
	logEgg("guessed from the chat")
	self:Sync(syncName.eggDestroyed .. " " .. eggsDestroyed)
end

function module:UNIT_CASTEVENT(caster, target, action, spell, castTime)
	-- (a cone: the cast names no player, the lines that follow it do)
	if spell == spellId.conflagration and action == "CAST" then conflagCastAt = GetTime() end
	if spell ~= spellId.destroyEgg then return end
	castEventEggs = true
	eggWatchedAt = GetTime()

	if action == "START" then
		self:Sync(syncName.destroyEggCast)
		if eggsSure then
			self:Sync(syncName.eggSeen .. " " .. eggsDestroyed)
		end
	elseif action == "CAST" then
		self:CancelScheduledEvent("Razorgore_DestroyEgg")
		castEggs = castEggs + 1
		dbg.lastEggAt = GetTime()
		if (GetTime() - eggAt) >= EGG_SAME then
			self:SetEggs(eggsDestroyed + 1)
			logEgg("cast seen")
			-- send the resulting count so every client converges on the same number
			self:Sync(syncName.eggDestroyed .. " " .. eggsDestroyed)
			if eggsSure then
				self:Sync(syncName.eggSeen .. " " .. eggsDestroyed)
			end
		end
		-- the last egg frees him: phase 3 starts now. The emote can come after his
		-- first Conflagration (2-6 s after this egg), which then had no warning.
		-- Counted from the casts this client saw (a guessed count may run ahead).
		if castEggs >= eggsTotal and phase ~= "phase3" then
			self:Sync(syncName.phase3)
		end
	elseif action == "FAIL" then
		-- interrupted (orb control lost): not an egg
		logEgg("cast interrupted")
		self:CancelScheduledEvent("Razorgore_DestroyEgg")
		self:CancelDelayedBar(L["bar_destroyEggCd"])
		self:RemoveBar(L["bar_destroyEggCast"])
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.polymorph and rest and self.db.profile.polymorph then
		self:Polymorph(rest)
	elseif sync == syncName.polymorphFade and rest and self.db.profile.polymorph then
		self:PolymorphFade(rest)
		
	elseif sync == syncName.mc and rest and self.db.profile.dominatemind then
		self:Mc(rest)
	elseif sync == syncName.mcFade and rest and self.db.profile.dominatemind then
		self:McFade(rest)
		
	elseif sync == syncName.slow and self.db.profile.slow then
		self:Slow()
		
		
--Phase 2
	elseif sync == syncName.orb and rest and self.db.profile.orb then
		self:Orb(rest)
	-- (told with the option off too: OrbControlCheck waits for it to look for the next controller)
	elseif sync == syncName.orbFade and rest then
		self:OrbFade(rest)
		
	elseif sync == syncName.mindExhaustion and rest and self.db.profile.mindexhaustion then
		self:MindExhaustion(rest)
	elseif sync == syncName.mindExhaustionFade and rest and self.db.profile.mindexhaustion then
		self:MindExhaustionFade(rest)
		
	elseif sync == syncName.destroyEggCast and self.db.profile.eggs then
		self:DestroyEggCast()
	-- counted with the option off too: the others rely on this client's count
	elseif sync == syncName.eggDestroyed then
		self:EggReported(tonumber(rest), nick)
	elseif sync == syncName.eggSeen then
		self:EggSeen(tonumber(rest), nick)

		
--Phase 3
	elseif sync == syncName.phase3 then
		self:Phase3()
		
	elseif sync == syncName.volley and self.db.profile.volley then
		self:Volley()
		
	elseif sync == syncName.conflagration and rest then
		self:AuraIcon(conflagIcon, rest)
		lastConflagTime = GetTime()
		if not dbg.firstConflagSync then dbg.firstConflagSync = GetTime() end
		self:FirstStompAfterConflag()
		if self.db.profile.conflagration then
			self:Conflagration(rest)
		end
	elseif sync == syncName.conflagrationFade and rest and self.db.profile.conflagration then
		self:ConflagrationFade(rest)
		
	elseif sync == syncName.warStomp and self.db.profile.warstomp then
		self:WarStomp()
	end
end


--Phase 1
function module:Polymorph(rest)
	self:Ability("polymorph"):DebuffBar("Greater Polymorph", rest, rest..L["bar_poly"], timer.polymorph, icon.polymorph, true, color.polymorph)
	
	self:AbilityFor("polymorph", rest, "magic"):Say("dispel"):Message(rest..L["msg_poly"], "Important", false, nil, false)
	self:AbilityFor("polymorph", rest, "magic"):Say("dispel"):Sound("Info")
	self:AbilityFor("polymorph", rest, "magic"):WarningSign(icon.polymorph, 1)
end
function module:PolymorphFade(rest)
	self:RemoveBar(rest..L["bar_poly"])
	self:RemoveWarningSign(icon.polymorph)
end

function module:Mc(rest)
	self:Ability("dominatemind"):Bar(rest..L["bar_mc"], timer.mc, icon.mc, true, color.mc)
	self:Ability("dominatemind", rest):Countdown(rest..L["bar_mc"], timer.mc)
	
	self:AbilityFor("dominatemind", rest, "magic"):Say("dispel"):Message(rest..L["msg_mc"], "Important", false, nil, false)
	self:AbilityFor("dominatemind", rest, "magic"):Say("dispel"):Sound("Info")
	self:AbilityFor("dominatemind", rest, "magic"):WarningSign(icon.mc, 1)
end
function module:McFade(rest)
	self:RemoveBar(rest..L["bar_mc"])
	self:RemoveWarningSign(icon.mc)
end

function module:Slow()
	self:Ability("slow"):Bar(L["bar_slow"], timer.slow, icon.slow, true, color.slow)
	self:Ability("slow"):Countdown(L["bar_slow"], timer.slow)
	
	self:AbilityFor("slow", nil, "magic"):Say("dispel"):Message(L["msg_slow"], "Important", false, nil, false)
	self:AbilityFor("slow", nil, "magic"):Say("dispel"):Sound("Info")
	self:AbilityFor("slow", nil, "magic"):WarningSign(icon.slow, 1)
end

function module:OrbControlCheck()
	if orbController == nil then
		for i=1,GetNumRaidMembers() do
			if BigWigs:IsMob(UnitName("RaidPet"..i), "Razorgore the Untamed") then
				self:Sync(syncName.orb .. " " .. UnitName("Raid"..i))
				orbController = UnitName("Raid"..i)
				break
			end
		end
		
	elseif orbController ~= nil and self.core:InZone("Blackwing Lair") then
		if not razorgoreHeld() then
			-- his cast stops with the control
			self:CancelScheduledEvent("Razorgore_DestroyEgg")
			self:Sync(syncName.orbFade .. " " .. orbController)
		end
	end
end

function module:Orb(rest)
	orbController = rest
	
	self:RemoveWarningSign(icon.orb)
	
	self:Ability("orb"):Bar(rest..L["bar_orb"], timer.orb, icon.orb, true, color.orb)
	self:Ability("orb", rest):Countdown(rest..L["bar_orb"], timer.orb)
	self:Ability("orb", rest):Message(rest..L["msg_orb"], "Positive", false, nil, false)
end
function module:OrbFade(rest)
	orbController = nil
	if not self.db.profile.orb then return end
	self:RemoveBar(rest..L["bar_orb"])
	
	if phase == "phase 1" then
		self:Ability("orb"):Message(L["msg_orbFade"], "Urgent", false, nil, false)
		self:Ability("orb"):WarningSign(icon.orb, 1)
		self:Ability("orb"):Sound("Beware")
	end
end

function module:MindExhaustion(rest)
	self:Ability("mindexhaustion"):DebuffBar("Mind Exhaustion", rest, rest..L["bar_mindExhaustion"], timer.mindExhaustion, icon.mindExhaustion, true, color.mindExhaustion)
	table.insert(exhaustedMinds, rest)
	
	--can cast volley in p1, volley stops on orb control
	self:RemoveBar(L["bar_volleyCast"])
	self:RemoveWarningSign(icon.volley)
	self:CancelDelayedBar(L["bar_volleyCd"])
	self:RemoveBar(L["bar_volleyCd"])
	
	--can cast warStomp in p1
	self:RemoveBar(L["bar_warStompDur"])
	self:CancelDelayedBar(L["bar_warStompCd"])
	self:RemoveBar(L["bar_warStompCd"])
	
	--can cast conflag in p1
	self:CancelDelayedBar(L["bar_conflagrationCd"])
	self:RemoveBar(L["bar_conflagrationCd"])
end
function module:MindExhaustionFade(rest)
	self:RemoveBar(rest..L["bar_mindExhaustion"])
	for i=1,table.getn(exhaustedMinds) do
		if exhaustedMinds[i] == rest then
			table.remove(exhaustedMinds, i)
			break
		end
	end
end

function module:DestroyEggCast()
	self:CancelDelayedBar(L["bar_destroyEggCd"])
	self:RemoveBar(L["bar_destroyEggCd"])
	
	self:Ability("eggs"):Bar(L["bar_destroyEggCast"], timer.eggCast, icon.egg, true, color.eggCast)
	
	self:Ability("eggs"):DelayedBar(timer.eggCast, L["bar_destroyEggCd"], timer.eggCd, icon.egg, true, color.eggCd)
	self:Ability("eggs"):Countdown(L["bar_destroyEggCd"], timer.eggCast + timer.eggCd)
end

-- a report that may be a guess. count: the sender's total (nil: one more)
function module:EggReported(count, nick)
	if nick == UnitName("player") then return end -- ours, already counted
	count = count or (eggsDestroyed + 1)
	if count <= eggsDestroyed then return end -- an egg already counted

	if not eggsBase and count > eggsDestroyed + 1 then
		-- after a reload in the fight: take the raid's count, once
		eggsBase, eggsSure = true, nil
		self:SetEggs(count)
		logEgg("raid's count taken from " .. tostring(nick))
	elseif eggWatched() or (GetTime() - eggAt) < EGG_GAP then
		logEgg("report " .. count .. " of " .. tostring(nick) .. " ignored")
	else
		eggsSure = nil
		self:SetEggs(eggsDestroyed + 1)
		logEgg("report " .. count .. " of " .. tostring(nick))
	end
end

-- the count of a client that sees the casts
function module:EggSeen(count, nick)
	if not count or nick == UnitName("player") then return end
	eggWatchedAt = GetTime()
	eggsBase = true

	if count > eggsDestroyed then
		self:SetEggs(count)
		logEgg("seen by " .. tostring(nick))
	elseif count < eggsDestroyed then
		-- a late one from before the last egg, or a client that missed some
		if eggsSure or (GetTime() - eggAt) < EGG_SAME then return end
		self:SetEggs(count)
		logEgg("put right by " .. tostring(nick))
	end
	eggsSure = true
end

function module:SetEggs(count)
	if count > eggsTotal then count = eggsTotal end
	if count == eggsDestroyed then return end
	local more = count > eggsDestroyed
	eggsDestroyed = count
	if more then eggAt = GetTime() end

	if self.db.profile.eggs then
		if more then self:Ability("eggs"):Message(eggsDestroyed..L["msg_eggCounter"]) end
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_eggsCounter"], eggsDestroyed)
	end
end


--Phase 3
function module:Phase3()
	-- from the 20th egg (SuperWoW) and again from the emote: once
	if phase == "phase3" then return end
	phase = "phase3"
	dbg.phase3At = GetTime()
	dbg.firstConflagChat, dbg.firstConflagSync = nil, nil

	self:CancelScheduledEvent("Razorgore_OrbControlCheck")
	if orbController then
		self:RemoveBar(orbController..L["bar_orb"])
	end
	for i=1,table.getn(exhaustedMinds) do
		self:RemoveBar(exhaustedMinds[i]..L["bar_mindExhaustion"])
	end
	exhaustedMinds = {}
	
	self:CancelScheduledEvent("Razorgore_DestroyEgg")
	self:TriggerEvent("BigWigs_StopCounterBar", self, L["bar_eggsCounter"])
	self:CancelDelayedBar(L["bar_destroyEggCd"])
	self:RemoveBar(L["bar_destroyEggCd"])
	
	if self.db.profile.phase then
		self:Ability("phase"):Message(L["msg_phase3"], "Important", false, nil, false)
		self:Ability("phase"):Sound("Long")
	end
	
	if self.db.profile.volley then
		self:Ability("volley"):Bar(L["bar_volleyCd"], timer.volleyFirstCd, icon.volley, true, color.volleyCd)
		self:Ability("volley"):Countdown(L["bar_volleyCd"], timer.volleyFirstCd)
	end
	
	-- his first Conflagration may already have come (the emote can be late): its own
	-- bars are up then, and only its War Stomp is left to set
	local sinceConflag = lastConflagTime and (GetTime() - lastConflagTime)
	local conflagJustCame = sinceConflag and sinceConflag < timer.warStompAfterConflag
	stompFromConflag = nil

	if self.db.profile.conflagration and not conflagJustCame then
		-- (was a Bar given both ends of the interval: a 5 s bar with a broken icon)
		self:Ability("conflagration"):IntervalBar(L["bar_conflagrationCd"], timer.conflagrationFirst[1], timer.conflagrationFirst[2], icon.conflagration, true, color.conflagrationCd)
	end
	-- its cone, drawn on him until it comes (the Areas plugin only predicts a
	-- Conflagration from the one before it; its "casts" option, like his later cones)
	if BigWigsAreas and BigWigsAreas.ExpectCast and not conflagJustCame then
		BigWigsAreas:ExpectCast(spellId.conflagration, "Razorgore the Untamed", 0, timer.conflagrationFirst[2] + 1)
	end

	if self.db.profile.warstomp then
		if conflagJustCame then
			stompFromConflag = true
			self:Ability("warstomp"):Bar(L["bar_warStompCd"], timer.warStompAfterConflag - sinceConflag, icon.warStomp, true, color.warStompCd)
			self:Ability("warstomp"):Countdown(L["bar_warStompCd"], timer.warStompAfterConflag - sinceConflag)
		else
			self:Ability("warstomp"):Bar(L["bar_warStompCd"], timer.warStompFirstCd, icon.warStomp, true, color.warStompCd)
			self:Ability("warstomp"):Countdown(L["bar_warStompCd"], timer.warStompFirstCd)
		end
	end
end

function module:Volley()
	self:RemoveBar(L["bar_volleyCd"])
	
	self:Ability("volley"):Bar(L["bar_volleyCast"], timer.volleyCast, icon.volley, true, color.volleyCast)
	self:Ability("volley"):Message(L["msg_volley"], "Important", false, nil, false)
	self:Ability("volley"):Sound("Alarm")
	self:Ability("volley"):WarningSign(icon.volley, timer.volleyCast)
	
	self:Ability("volley"):DelayedIntervalBar(timer.volleyCast, L["bar_volleyCd"], timer.volleyCd[1], timer.volleyCd[2], icon.volley, true, color.volleyCd)
end

function module:Conflagration(rest)
	self:RemoveBar(L["bar_conflagrationCd"])
	
	self:Ability("conflagration"):DebuffBar("Conflagration", rest, rest..L["bar_conflagrationDur"], timer.conflagrationDur, icon.conflagration, true, color.conflagrationDur)
	self:Ability("conflagration", rest):Message(rest..L["msg_conflagration"], "Urgent", false, nil, false)
	
	self:Ability("conflagration"):DelayedIntervalBar(timer.conflagrationDur, L["bar_conflagrationCd"], timer.conflagrationCd[1], timer.conflagrationCd[2], icon.conflagration, true, color.conflagrationCd)
end
-- A player hit by Conflagration (23023) wanders for 10 s and burns everyone within
-- 5 yd (16806, Spell.dbc 5 yd). Drawn on each of them, straight from this client's
-- combat log (the sync is throttled and would keep only the first one of a cone).
-- aura: kept until it fades, also when Razorgore dies first
local conflagratedArea = { shape = "circle", radius = 5, r = 1, g = 0.3, b = 0, fill = 0.25, edge = 0.9, aura = "Conflagration" }

function module:ConflagratedArea(player)
	if not player then return end
	self:DrawArea("conflag" .. player, player, conflagratedArea, timer.conflagrationDur + 0.5)
end

-- phase 3's first War Stomp comes 10.0 s after his first Conflagration (every kill in
-- the logs): that bar replaces the one started from the phase change
function module:FirstStompAfterConflag()
	if phase ~= "phase3" or stompFromConflag then return end
	stompFromConflag = true
	if self.db.profile.warstomp then
		self:Ability("warstomp"):Bar(L["bar_warStompCd"], timer.warStompAfterConflag, icon.warStomp, true, color.warStompCd)
		self:Ability("warstomp"):Countdown(L["bar_warStompCd"], timer.warStompAfterConflag)
	end
end

function module:ConflagrationFade(rest)
	self:RemoveBar(rest..L["bar_conflagrationDur"])
end

function module:ConflagHitYou()
	self:Ability("conflagration"):Message(L["msg_conflagHitYou"], "Personal", false, nil, false)
	self:Ability("conflagration"):Sound("Info")
	self:Ability("conflagration"):WarningSign(icon.conflagration, 0.7)
end

function module:WarStomp()
	-- (a Conflagration after it no longer sets the stomp bar)
	if phase == "phase3" then stompFromConflag = true end
	self:Ability("warstomp"):Bar(L["bar_warStompDur"], timer.warStompDur, icon.warStomp, true, color.warStompDur)
	
	self:Ability("warstomp"):DelayedBar(timer.warStompDur, L["bar_warStompCd"], timer.warStompCd, icon.warStomp, true, color.warStompCd)
	self:Ability("warstomp"):Countdown(L["bar_warStompCd"], timer.warStompDur + timer.warStompCd)
end

-- /bwrazordebug: why the first Conflagration of phase 3 was or wasn't warned/drawn.
-- Run it ~15 s after he is freed (with /bwareasdebug for the cone itself).
-- /bwrazordebug eggs: every egg counted or refused since the pull, and who reported it.
local function ago(t)
	if not t then return "never" end
	return string.format("%.1f s ago", GetTime() - t)
end
local function after(t, from)
	if not t or not from then return "" end
	return string.format(" (%+.1f s from phase 3)", t - from)
end
SLASH_BWRAZORDEBUG1 = "/bwrazordebug"
SlashCmdList["BWRAZORDEBUG"] = function(arg)
	local p = function(msg) DEFAULT_CHAT_FRAME:AddMessage("|cffff7f00Razorgore:|r " .. msg) end
	if arg == "eggs" then
		for _, line in ipairs(dbg.eggLog or {}) do p(line) end
	end
	p("active " .. tostring(BigWigs:IsModuleActive(module)) .. ", engaged " .. tostring(module.engaged)
		.. ", phase " .. tostring(phase) .. ", eggs " .. tostring(eggsDestroyed) .. " (casts seen " .. tostring(castEggs)
		.. ", SuperWoW " .. tostring(castEventEggs and true or false) .. ", count sure " .. tostring(eggsSure and true or false) .. ")")
	p("last egg cast " .. ago(dbg.lastEggAt) .. ", emote " .. ago(dbg.emoteAt) .. ", phase 3 " .. ago(dbg.phase3At))
	p("first Conflagration after phase 3: combat log " .. ago(dbg.firstConflagChat) .. after(dbg.firstConflagChat, dbg.phase3At)
		.. ", sync " .. ago(dbg.firstConflagSync) .. after(dbg.firstConflagSync, dbg.phase3At))
	if dbg.firstConflagMsg then p("  \"" .. dbg.firstConflagMsg .. "\"") end
	p("options: conflagration " .. tostring(module.db.profile.conflagration) .. ", Areas " .. tostring(BigWigsAreas ~= nil)
		.. ", ExpectCast " .. tostring(BigWigsAreas and BigWigsAreas.ExpectCast ~= nil)
		.. ", Areas casts " .. tostring(BigWigsAreas and BigWigsAreas.db and BigWigsAreas.db.profile.casts))
end

-- after a /reload in the fight (Reload.lua)
-- not kept: dbg, the log for /dump
module:KeepOnReload(function(keep)
	conflagCastAt = keep("conflagCastAt", conflagCastAt, "time")
	phase = keep("phase", phase)
	eggsDestroyed = keep("eggsDestroyed", eggsDestroyed)
	eggAt = keep("eggAt", eggAt, "time")
	eggWatchedAt = keep("eggWatchedAt", eggWatchedAt, "time")
	eggsSure = keep("eggsSure", eggsSure)
	eggsBase = keep("eggsBase", eggsBase)
	pullAt = keep("pullAt", pullAt, "time")
	castEventEggs = keep("castEventEggs", castEventEggs, "mine")
	castEggs = keep("castEggs", castEggs)
	orbController = keep("orbController", orbController)
	exhaustedMinds = keep("exhaustedMinds", exhaustedMinds)
	lastConflagTime = keep("lastConflagTime", lastConflagTime, "time")
	stompFromConflag = keep("stompFromConflag", stompFromConflag)
end)
