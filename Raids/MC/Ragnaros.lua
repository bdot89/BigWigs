
local module, L = BigWigs:ModuleDeclaration("Ragnaros", "Molten Core")

module.revision = 30082
module.enabletrigger = module.translatedName
module.toggleoptions = {"emerge", "submergehp", "wrathofragnaros", "magmablast", "adds", "melt", "elementalfire", "drawareas", "proximity", -1, "tankalert", "tankwrathhit", "tankwrathresist", "tankmark", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	emerge = "bar message sound sign countdown",
	submergehp = "message sound",
	wrathofragnaros = "bar message sound sign countdown",
	magmablast = "message sound sign for:taunt",
	adds = "message sound",
	melt = "bar",
	elementalfire = "bar",
	tankalert = "message sound me",
	tankwrathhit = "message sound me",
	tankwrathresist = "message sound me",
}
module.wipemobs = {"Son of Flame"}
module.defaultDB = {
	adds = false,
	elementalfire = false,
	submergehp = true,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Ragnaros",

	emerge_cmd = "emerge",
	emerge_name = "Emerge Alert",
	emerge_desc = "Warn for Ragnaros Emerge",

	submergehp_cmd = "submergehp",
	submergehp_name = "Submerge Health Alert",
	submergehp_desc = "Warn when Ragnaros is approaching 50% HP (Submerge Phase)",
	--OctoWoW: he submerges at 50% health, not on a 3 minute timer
	msg_submergeHpSoon = "Ragnaros near 50% - Submerge soon, get ready to STACK UP!",
	
	wrathofragnaros_cmd = "wrathofragnaros",
	wrathofragnaros_name = "Wrath of Ragnaros (Knockback) Alert",
	wrathofragnaros_desc = "Warn for Wrath of Ragnaros Knockback",

	magmablast_cmd = "magmablast",
	magmablast_name = "Magma Blast Alert",
	magmablast_desc = "Warn when nobody is in Ragnaros' melee range: he then throws a Magma Blast at a random player every 2.5 seconds",
	
	adds_cmd = "adds",
	adds_name = "Son of Flame Dies Alert",
	adds_desc = "Warn for Son of Flame Deaths",
	
	melt_cmd = "melt",
	melt_name = "Melt Weapon Alert",
	melt_desc = "Warn for Melt Weapon",

	elementalfire_cmd = "elementalfire",
	elementalfire_name = "Elemental Fire Bars",
	elementalfire_desc = "Show a duration bar for all current victims of Elemental Fire",

	tankalert_cmd = "tankalert",
	tankalert_name = "Tank Swap Alert",
	tankalert_desc = "Warning message whenever the character receiving melee hits changes, with a sound when it is you",

	tankwrathhit_cmd = "tankwrathhit",
	tankwrathhit_name = "Tank Knockback Alert",
	tankwrathhit_desc = "Warns when the current tank gets knocked back by Wrath of Ragnaros",

	tankwrathresist_cmd = "tankwrathresist",
	tankwrathresist_name = "Tank Knockback Resist",
	tankwrathresist_desc = "Confirms that the current tank resisted Wrath of Ragnaros' knockback",

	tankmark_cmd = "tankmark",
	tankmark_name = "Tank Mark",
	tankmark_desc = "Marks the current tank with Skull, clears mark on knockback",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Wrath of Ragnaros knockback range (25 yd) around Ragnaros from \"Melee Out\" until \"Melee In\", for melee and tanks only (see the role setting of the Areas plugin). Needs the DucielPerf DLL; does nothing without it.",

	proximity_cmd = "proximity",
	proximity_name = "Proximity Warning Frame (mana users)",
	proximity_desc = "Show Proximity Warning Frame listing the mana users within 10 yards of you (warriors, rogues and druids in bear or cat form are left out)",


		--84.3 (to "Ragnaros attackable", see timer.domoStart1)
	trigger_domoStart1 ="Imprudent whelps! You've rushed headlong to your own deaths! See now, the master stirs!", --CHAT_MSG_MONSTER_YELL
	bar_domoStart = "Ragnaros Engage",
	msg_domoStart = "Ragnaros RP has started - Tanks, equip your Fire Resist!",
		--69.0
	trigger_domoStart2 = "Behold Ragnaros, the Firelord! He who was ancient when this world was young! Bow before him, mortals! Bow before your ending!", --CHAT_MSG_MONSTER_YELL
		--55.7
	trigger_domoStart3 = "TOO SOON! YOU HAVE AWAKENED ME TOO SOON, EXECUTUS! WHAT IS THE MEANING OF THIS INTRUSION???", --CHAT_MSG_MONSTER_YELL
		--42.3
	trigger_domoStart4 = "These mortal infidels, my lord! They have invaded your sanctum and seek to steal your secrets!", --CHAT_MSG_MONSTER_YELL
		--34.1
	trigger_domoStart5 = "FOOL! YOU ALLOWED THESE INSECTS TO RUN RAMPANT THROUGH THE HALLOWED CORE, AND NOW YOU LEAD THEM TO MY VERY LAIR? YOU HAVE FAILED ME, EXECUTUS! JUSTICE SHALL BE MET, INDEED!", --CHAT_MSG_MONSTER_YELL
		--19:44:21.439
	trigger_engage = "NOW FOR YOU, INSECTS! BOLDLY, YOU SOUGHT THE POWER OF RAGNAROS. NOW YOU SHALL SEE IT FIRSTHAND!", --CHAT_MSG_MONSTER_YELL
		--he yells that as he kills Majordomo and can only be attacked 10 sec later
	trigger_domoDeath = "Majordomo Executus dies.", --CHAT_MSG_COMBAT_HOSTILE_DEATH // CHAT_MSG_COMBAT_FRIENDLY_DEATH
	bar_attackable = "Ragnaros attackable",

	trigger_submerge = "COME FORTH, MY SERVANTS! DEFEND YOUR MASTER!", --CHAT_MSG_MONSTER_YELL (to be confirmed)
	trigger_submerge2 = "YOU CANNOT DEFEAT THE LIVING FLAME! COME YOU MINIONS OF FIRE! COME FORTH YOU CREATURES OF HATE! YOUR MASTER CALLS!", --CHAT_MSG_MONSTER_YELL (to be confirmed)
	bar_nextEmerge = "Emerge",
	msg_submerge = "Ragnaros Submerged - STACK UP! Sons of Flame incoming!",
	warn_stack = "STACK UP",
	
	msg_emergeSoon = "Emerge in 10 seconds!",
	msg_emerge = "Ragnaros Emerged!",
	
		--melee knockback
	trigger_knockback = "TASTE THE FLAMES OF SULFURON!", --CHAT_MSG_MONSTER_YELL
	trigger_knockbackLine = "^Ragnaros's Wrath of Ragnaros", --hits X / was resisted by X: CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // _PARTY_DAMAGE // _CREATURE_DAMAGE
	bar_knockbackCd = "Knockback CD",
	bar_knockbackSoon = "Knockback Soon...",
	msg_knockbackSoon = "Knockback Soon - Melee Out!",
	msg_knockback = "Knockback - Melee In!",
	
		--nobody in his melee range: yelled once each time it happens, with the first Magma Blast
	trigger_magmaBlast = "MY PATIENCE IS DWINDLING! COME GNATS TO YOUR DEATH!", --CHAT_MSG_MONSTER_YELL
	msg_magmaBlast = "Nobody in melee - Magma Blasts! Tank, get in!",
	warn_magmaBlast = "GET IN",

	msg_addDead = "/10 Son of Flame Dead",
	
	trigger_meltWeapon = "Ragnaros casts Melt Weapon on you: (.+) damaged.", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	bar_melt = "Melt Damage: ",

	trigger_elementalFireYou = "You are afflicted by Elemental Fire.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_elementalFireOther = "^(.+) is afflicted by Elemental Fire.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE //CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_elementalFireFade = "Elemental Fire fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_elementalFire = "%s - Elemental Fire",

	trigger_hitCrit = "Ragnaros .-its (.+) for",
	trigger_miss = "Ragnaros misses (.+)%.",
	-- (the name can have spaces: a pet of another player's is "Pet (Owner)")
	trigger_absorbResist = "Ragnaros attacks%. (.+) %a+ all the damage%.",
	trigger_dodgeParry = "Ragnaros attacks%. (.+) %a+%.", --dodge, parry, block, deflect, evade
	trigger_immune = "Ragnaros attacks but (.+) %a+ immune%.",
	msg_newTank = "%s is tanking",
	msg_youTank = "YOU are tanking",

	trigger_wrathHit = "Wrath of Ragnaros hits (.+) for",
	trigger_wrathResist = "Wrath of Ragnaros was resisted by (.+)%.",
	trigger_wrathResistYou = "Wrath of Ragnaros was resisted%.",
	msg_tankWrathHit = "Knockback on Tank! %s is flying.",
	msg_tankWrathResist = "Resisted Knockback. %s still tanking.",
} end)

local timer = {
	-- the old values (74.137, 58.792, 45.457, 32.144, 23.9) ran to the "NOW FOR YOU,
	-- INSECTS" yell. OctoWoW (lebron's fork, Chronicle logs): Majordomo dies with that yell,
	-- 10.2 s before Ragnaros can be hit, so the bars now run to the moment he can be hit
	domoStart1 = 84.3,
	domoStart2 = 69.0,
	domoStart3 = 55.7,
	domoStart4 = 42.3,
	domoStart5 = 34.1,
	attackable = 10.2,

	nextEmerge = 90,
	emergeCast = 2.9, -- Ragnaros Emerge (20568) is cast the moment the 10th Son dies
	stackSign = 6,

	-- counted from Ragnaros' pull (his first melee swing), not from the engage yell: the
	-- yell comes ~10 s before he can be attacked and raids may wait long after it (51 s
	-- and 95 s in two MC logs). First Wrath 25.2-29.8 s after the pull (15 kills).
	firstKnockbackCd = 24,
	firstKnockbackSoon = 6, -- 24 + 6 = 30s

	knockbackCd = 22,
	knockbackSoon = 5, -- 22 + 5 = 27s (calibrated to recurring 25.1s-28.3s intervals)

	-- Magma Blasts come 2.5 s apart (Chronicle log of 2026-12-12) while nobody is in melee:
	-- one seen this long after the last starts a new alert
	magmaBlastGap = 10,

	elementalFire = 8,
}
local icon = {
	domoStart = "inv_misc_pocketwatch_01",

	emerge = "ability_stealth",
	stack = "spell_fire_lavaspawn",

	knockback = "ability_smash",

	magmaBlast = "Spell_Fire_FlameShock",

	elementalFire = "spell_fire_flametongue",

	melt = "inv_sword_36",
}
local color = {
	domoStart = "White",

	emerge = "White",

	knockbackCd = "Black",
	knockbackSoon = "Cyan",

	elementalFire = "Red",

	melt = "Yellow",
}
-- new sync names must not start with an older one: older versions take any sync that
-- starts with "RagnarosSubmerge", "RagnarosEmerge"... as that sync
local syncName = {
	submergeSoon = "RagnarosNearSubmerge"..module.revision,
	submerge = "RagnarosSubmerge"..module.revision,
	emerge = "RagnarosEmerge"..module.revision, -- target check: someone sees him fighting again
	emergeCast = "RagnarosRiseCast"..module.revision, -- the 10th Son died: his emerge cast starts
	emergeGo = "RagnarosRiseGo"..module.revision, -- nampower saw his emerge cast end

	knockback = "RagnarosKnockback"..module.revision,

	magmaBlast = "RagnarosMagmaBlast"..module.revision,

	addDead = "RagnarosSonDead"..module.revision,

	elementalFire = "RagnarosElementalFire"..module.revision,
	elementalFireFade = "RagnarosElementalFireFade"..module.revision,
	newTank = "RagnarosNewTank"..module.revision,
	tankWrathHit = "RagnarosTankWrathHit"..module.revision,
	tankWrathResist = "RagnarosTankWrathResist"..module.revision,
}

-- Proximity frame: only mana users count (their power bar is mana when checked), so
-- warriors, rogues and druids in bear or cat form are left out. 10 yards, the radius of
-- the splashes Ragnaros puts on players (Elemental Fire 44058, Lava Shield of the Sons
-- of Flame); CheckInteractDistance's 9.9 yd bracket without DucielPerf nor UnitXP_SP3.
module.proximityYards = 10
module.proximityFilter = function(unit)
	return UnitPowerType(unit) == 0
end
module.proximitySilent = false

local addDead = 0

local melt1 = nil
local melt2 = nil
local melt3 = nil

local meltCount1 = 50
local meltCount2 = 50
local meltCount3 = 50

local phase = nil

local lastKnockTime = 0
local submergeTime = 0
local awaitingPull = nil -- engaged, Ragnaros not attacked yet: the first knockback timer waits for his pull
local pullTime = 0
local introEndTime = 0 -- when the engage yell or Majordomo's death was last handled

local submergeSoon = nil -- "near 50%" warning sent or shown this pull
local submergeSeen = nil -- he submerged this pull (once, at 50%)
local emergeSeenAt = 0
local emergeHow = 0 -- how exact the emerge time used for the bars was: 1 target check, 2 cast start, 3 cast end

local lastMagmaBlast = 0 -- last yell or Magma Blast seen
local knownTank = nil

-- nampower SPELL_GO casts by Ragnaros (creature entry 11502 = 0x2CEE in his GUID)
local WRATH_SPELL = 20566
local EMERGE_SPELL = 20568
local MAGMA_BLAST_SPELL = 20565

function module:OnRegister()
	self:RegisterEvent("MINIMAP_ZONE_CHANGED")
end

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL") --trigger_domoStart1, 2, 3, 4, 5, trigger_engage

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "SpellHitEvent") --trigger_meltWeapon, trigger_wrathHit, trigger_wrathResistYou
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "SpellHitEvent") --trigger_wrathHit, trigger_wrathResist
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "SpellHitEvent") --trigger_wrathHit, trigger_wrathResist

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_elementalFireYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_elementalFireOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_elementalFireOther

	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_elementalFireFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_elementalFireFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_elementalFireFade

	self:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", "MeleeHitEvent")
	self:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES", "MeleeHitEvent")
	self:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_PARTY_HITS", "MeleeHitEvent")
	self:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_PARTY_MISSES", "MeleeHitEvent")
	self:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_CREATURE_HITS", "MeleeHitEvent") --non-party raid members
	self:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_CREATURE_MISSES", "MeleeHitEvent") --non-party raid members

	self:RegisterEvent("UNIT_HEALTH")

	self:ThrottleSync(5, syncName.knockback)
	self:ThrottleSync(5, "RagnarosKnockback")
	self:ThrottleSync(5, "RagnarosKnockback30078")
	self:ThrottleSync(5, "RagnarosKnockback30079")
	self:ThrottleSync(5, "RagnarosKnockback30081")
	self:ThrottleSync(2, syncName.magmaBlast)

	self:ThrottleSync(5, syncName.submerge)
	self:ThrottleSync(5, "RagnarosSubmerge")
	self:ThrottleSync(5, "RagnarosSubmerge30078")
	self:ThrottleSync(5, "RagnarosSubmerge30079")
	self:ThrottleSync(5, "RagnarosSubmerge30081")

	self:ThrottleSync(5, syncName.emerge)
	self:ThrottleSync(5, "RagnarosEmerge")
	self:ThrottleSync(5, "RagnarosEmerge30078")
	self:ThrottleSync(5, "RagnarosEmerge30079")
	self:ThrottleSync(5, "RagnarosEmerge30081")
	self:ThrottleSync(5, syncName.emergeCast)
	self:ThrottleSync(5, syncName.emergeGo)
	self:ThrottleSync(30, syncName.submergeSoon)

	self:ThrottleSync(0.5, syncName.addDead)
	self:ThrottleSync(0.5, "RagnarosSonDead")
	self:ThrottleSync(1, syncName.elementalFire)
	self:ThrottleSync(1, "RagnarosElementalFire")
	self:ThrottleSync(0.1, syncName.elementalFireFade)
	self:ThrottleSync(0.1, "RagnarosElementalFireFade")
	self:ThrottleSync(1, syncName.newTank)
	self:ThrottleSync(1, "RagnarosNewTank")
	self:ThrottleSync(5, syncName.tankWrathHit)
	self:ThrottleSync(5, "RagnarosTankWrathHit")
	self:ThrottleSync(5, syncName.tankWrathResist)
	self:ThrottleSync(5, "RagnarosTankWrathResist")
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
end

function module:OnEngage()
	self:RemoveBar(L["bar_domoStart"])

	if self.db.profile.proximity then
		self:Proximity()
	end
	
	addDead = 0
	
	melt1 = nil
	melt2 = nil
	melt3 = nil

	meltCount1 = 50
	meltCount2 = 50
	meltCount3 = 50
	
	phase = "emerged"

	lastKnockTime = 0
	submergeTime = 0
	awaitingPull = true
	pullTime = 0

	submergeSoon = nil
	lastMagmaBlast = 0
	submergeSeen = nil
	emergeSeenAt = 0
	emergeHow = 0

	knownTank = nil
end

function module:OnDisengage()
	self:WatchSpellGo(false)
	self:CancelScheduledEvent("CheckForEmerge")
	self:ClearKnownTank()
	self:RemoveProximity()
	-- a wipe while he is submerged must not leave the next pull "submerged"
	phase = nil
	awaitingPull = nil
	lastKnockTime = 0
	submergeTime = 0
	pullTime = 0
end

-- exact Wrath of Ragnaros and emerge casts through nampower's SPELL_GO_OTHER (needs the
-- CVar NP_EnableSpellGoEvents, which Chronicle Companion turns on). The knockback yell
-- and the Wrath's hit lines stay the backups. Listened for only from the end of the
-- intro (or his pull) until disengage: it fires for every cast in range.
function module:WatchSpellGo(on)
	if not GetUnitField then return end -- no nampower
	local registered = self:IsEventRegistered("SPELL_GO_OTHER")
	if on and not registered then
		pcall(self.RegisterEvent, self, "SPELL_GO_OTHER", "SpellGo")
	elseif not on and registered then
		-- checked first: pfUI's global error() prints instead of throwing, so pcall can't hide it
		self:UnregisterEvent("SPELL_GO_OTHER")
	end
end

function module:SpellGo(itemId, spellId, casterGuid)
	if spellId ~= WRATH_SPELL and spellId ~= EMERGE_SPELL and spellId ~= MAGMA_BLAST_SPELL then return end
	if type(casterGuid) ~= "string" or not string.find(string.upper(casterGuid), "^0XF130002CEE") then return end
	if spellId == WRATH_SPELL then
		self:Sync(syncName.knockback)
	elseif spellId == MAGMA_BLAST_SPELL then
		self:Sync(syncName.magmaBlast)
	else
		self:Sync(syncName.emergeGo)
	end
end

function module:MINIMAP_ZONE_CHANGED(msg)
	if not self.core:InZone("Ragnaros' Lair", GetMinimapZoneText()) or self.core:IsModuleActive(module.translatedName) then
		return
	end
	
	self.core:EnableModule(module.translatedName)
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)

	if msg == L["trigger_domoDeath"] then
		self:IntroEnd()
	elseif (BigWigs:IsMobDeath(msg, "Son of Flame")) then
		addDead = addDead + 1
		if addDead <= 10 then
			self:Sync(syncName.addDead .. " " .. addDead)
		end
		-- sent on its own: the addDead throttle (by sync name) drops the 10th when two Sons die together
		if addDead == 10 and phase == "submerged" then
			self:Sync(syncName.emergeCast)
		end
	end
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L["trigger_domoStart1"] then
		self:DomoStart1()
	elseif msg == L["trigger_domoStart2"] then
		self:DomoStart2()
	elseif msg == L["trigger_domoStart3"] then
		self:DomoStart3()
	elseif msg == L["trigger_domoStart4"] then
		self:DomoStart4()
	elseif msg == L["trigger_domoStart5"] then
		self:DomoStart5()
	
	elseif msg == L["trigger_knockback"] then
		self:Sync(syncName.knockback)
	
	elseif msg == L["trigger_magmaBlast"] then
		self:Sync(syncName.magmaBlast)
	
	elseif msg == L["trigger_submerge"] or msg == L["trigger_submerge2"] then
		self:Sync(syncName.submerge)
	
	elseif string.find(msg, L["trigger_engage"]) then
		self:SendEngageSync()
		self:IntroEnd()
	end
end

-- the engage yell and Majordomo's death are the same moment, 10.2 s before Ragnaros can
-- be attacked; whichever is seen first counts. The knockback timers still wait for his
-- pull (Pulled): raids often wait long after the yell.
function module:IntroEnd()
	local now = GetTime()
	if introEndTime > 0 and now - introEndTime < 30 then return end
	introEndTime = now
	self:WatchSpellGo(true)

	self:RemoveBar(L["bar_domoStart"])
	if pullTime == 0 then
		self:Bar(L["bar_attackable"], timer.attackable, icon.domoStart, true, color.domoStart) -- no ability: no option
	end
end

-- Wrath of Ragnaros (20566): Spell.dbc radius 25 yd; hits in the logs reach 25 yd.
-- Shown from the "Melee Out" warning (3 s before the soon window) until the knockback.
local wrathArea = { shape = "circle", radius = 25, r = 1, g = 0.55, b = 0, fill = 0.12, edge = 0.9,
                    roles = { melee = true, tank = true } } -- only the melee need it (Areas role setting)

function module:WrathArea()
	-- capped in case the knockback is never seen; removed on knockback or submerge
	-- laid over the ground: Ragnaros never moves, so his spot is read once
	self:DrawGroundArea("wrath", module.translatedName, wrathArea, 15)
end

function module:ScheduleWrathArea(delay)
	self:CancelScheduledEvent("RagnarosWrathArea")
	self:RemoveArea("wrath")
	if delay and delay > 0 then
		self:ScheduleEvent("RagnarosWrathArea", self.WrathArea, delay, self)
	else
		self:WrathArea()
	end
end

function module:StopWrathArea()
	self:CancelScheduledEvent("RagnarosWrathArea")
	self:RemoveArea("wrath")
end

function module:CancelKnockbackBars()
	self:StopWrathArea()
	self:RemoveBar(L["bar_knockbackCd"])
	self:CancelDelayedBar(L["bar_knockbackSoon"])
	self:RemoveBar(L["bar_knockbackSoon"])
	self:CancelDelayedWarningSign(icon.knockback)
	self:RemoveWarningSign(icon.knockback)
	self:CancelDelayedMessage(L["msg_knockbackSoon"])
	self:CancelDelayedSound("RunAway")
end

-- Knockback CD bar for `cd` s, then the "soon" bar for `soon` s, with the "Melee Out"
-- warning and the knockback range 3 s before the soon bar.
-- cd at or below 0: the window is already open, only the rest of the soon bar is shown.
-- quiet: bars already up are re-timed, so a warning due now doesn't play again.
function module:KnockbackBars(cd, soon, quiet)
	self:CancelKnockbackBars()
	if not self.db.profile.wrathofragnaros then return end

	if cd <= 0 then
		soon = soon + cd
		if soon < 2 then soon = 2 end
		cd = 0
		self:Ability("wrathofragnaros"):Bar(L["bar_knockbackSoon"], soon, icon.knockback, true, color.knockbackSoon)
	else
		self:Ability("wrathofragnaros"):Bar(L["bar_knockbackCd"], cd, icon.knockback, true, color.knockbackCd)
		self:Ability("wrathofragnaros"):Countdown(L["bar_knockbackCd"], cd)
		self:Ability("wrathofragnaros"):DelayedBar(cd, L["bar_knockbackSoon"], soon, icon.knockback, true, color.knockbackSoon)
	end

	local warnAt = cd - 3
	-- the sign stays up until the knockback, or 4 s after the soon window if it is missed
	local signDur = soon + 7
	self:ScheduleWrathArea(warnAt)

	local close = not (UnitClass("Player") == "Mage" or UnitClass("Player") == "Priest" or UnitClass("Player") == "Warlock")
	if warnAt <= 0 then
		self:AbilityFor("wrathofragnaros", nil, close):WarningSign(icon.knockback, cd + soon + 4)
		if not quiet then
			self:AbilityFor("wrathofragnaros", nil, close):Say("runaway"):Message(L["msg_knockbackSoon"], "Urgent", false, nil, false)
			self:AbilityFor("wrathofragnaros", nil, close):Say("runaway"):Sound("RunAway")
		end
	else
		self:AbilityFor("wrathofragnaros", nil, close):DelayedWarningSign(warnAt, icon.knockback, signDur)
		self:AbilityFor("wrathofragnaros", nil, close):Say("runaway"):DelayedMessage(warnAt, L["msg_knockbackSoon"], "Urgent", false, nil, false)
		self:AbilityFor("wrathofragnaros", nil, close):Say("runaway"):DelayedSound(warnAt, "RunAway")
	end
end

-- Ragnaros is pulled (his first melee swing, synced as a new tank, or his health going
-- down): the first knockback comes 25.2-29.8 s later. Once per fight.
function module:Pulled()
	if not awaitingPull then return end
	awaitingPull = nil
	pullTime = GetTime()
	self:RemoveBar(L["bar_attackable"])
	self:RemoveBar(L["bar_domoStart"])
	self:WatchSpellGo(true)
	-- a Wrath already seen (cast or yell) set the right timers
	if lastKnockTime == 0 then
		self:KnockbackBars(timer.firstKnockbackCd, timer.firstKnockbackSoon)
	end
end

-- OctoWoW: he submerges at 50% health (lebron's fork, Chronicle logs). "Near 50%" warning
-- from 56%, and the 50% crossing stands in for the submerge yell if it is not seen.
function module:UNIT_HEALTH(msg)
	if phase ~= "emerged" or not BigWigs:IsMob(UnitName(msg), module.translatedName) then return end

	local health, healthMax = UnitHealth(msg), UnitHealthMax(msg)
	if not healthMax or healthMax == 0 then return end
	if awaitingPull and health < healthMax then
		self:Pulled()
	end
	if submergeSeen then return end

	local healthPct = health * 100 / healthMax
	if healthPct <= 50 then
		if healthPct > 40 then
			self:Sync(syncName.submerge)
		else
			submergeSeen = true -- joined late, below 50%: it is long past
		end
	elseif healthPct <= 56 and not submergeSoon then
		submergeSoon = true
		self:Sync(syncName.submergeSoon)
	end
end

function module:Event(msg)
	if msg == L["trigger_elementalFireYou"] then
		local elementalFirePerson = UnitName("Player")
		self:Sync(syncName.elementalFire .. " " .. elementalFirePerson)

	elseif string.find(msg, L["trigger_elementalFireOther"]) then
		local _,_, elementalFirePerson, _ = string.find(msg, L["trigger_elementalFireOther"])
		self:Sync(syncName.elementalFire .. " " .. elementalFirePerson)

	elseif string.find(msg, L["trigger_elementalFireFade"]) then
		local _,_, elementalFireFadePerson, _ = string.find(msg, L["trigger_elementalFireFade"])
		if elementalFireFadePerson == "you" then elementalFireFadePerson = UnitName("Player") end
		self:Sync(syncName.elementalFireFade .. " " .. elementalFireFadePerson)
	end
end


function module:SpellHitEvent(msg)
	if string.find(msg, L["trigger_meltWeapon"]) and self.db.profile.melt then
		local _,_, meltWeapon, _ = string.find(msg, L["trigger_meltWeapon"])
		self:MeltWeapon(meltWeapon)
		return
	end

	-- the knockback itself, backup for its SPELL_GO and its yell
	if string.find(msg, L["trigger_knockbackLine"]) then
		self:Sync(syncName.knockback)
	end

	local _,_, wrathHitPerson = string.find(msg, L["trigger_wrathHit"])
	if wrathHitPerson then
		if wrathHitPerson == "you" then wrathHitPerson = UnitName("Player") end
		if wrathHitPerson == knownTank then
			self:Sync(syncName.tankWrathHit .. " " .. wrathHitPerson)
		end
		return
	end

	local _,_, wrathResistPerson = string.find(msg, L["trigger_wrathResist"])
	if wrathResistPerson and wrathResistPerson == knownTank then
		self:Sync(syncName.tankWrathResist .. " " .. wrathResistPerson)
		return
	end

	if string.find(msg, L["trigger_wrathResistYou"]) and knownTank == UnitName("Player") then
		self:Sync(syncName.tankWrathResist .. " " .. UnitName("Player"))
		return
	end
end


function module:MeleeHitEvent(msg)
	local victim = "none"

	local _,_, player = string.find(msg, L["trigger_hitCrit"])
	victim = player or victim

	local _,_, player = string.find(msg, L["trigger_miss"])
	victim = player or victim

	-- (in this order: "X absorbs all the damage." is not for the one-word sentences)
	local _,_, player = string.find(msg, L["trigger_absorbResist"])
	if not player then _,_, player = string.find(msg, L["trigger_dodgeParry"]) end
	if not player then _,_, player = string.find(msg, L["trigger_immune"]) end
	victim = player or victim

	if victim ~= "none" then
		if string.lower(victim) == "you" then victim = UnitName("Player") end

		if awaitingPull then self:Pulled() end

		if victim ~= knownTank then
			self:Sync(syncName.newTank .. " " .. victim)
		end
	end
end


-- Before 2.0.100 a swing absorbed or resisted in full was sent as "X absorbs all the" (or "You absorb all
-- the"): not a name. The player hit is known by the lines of this client, or by the next swing.
local function isFalseTank(name)
	return string.find(name, " %a+ all the$") ~= nil
end

local function isSync(msg, prefix)
	return string.find(msg, "^" .. prefix) ~= nil
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.knockback or isSync(sync, "RagnarosKnockback") then
		self:Knockback()

	elseif sync == syncName.magmaBlast then
		self:MagmaBlast()

	elseif sync == syncName.submergeSoon then
		self:SubmergeSoon()
	elseif sync == syncName.submerge or isSync(sync, "RagnarosSubmerge") then
		self:Submerge()
	elseif sync == syncName.emergeCast then
		self:Emerge("cast")
	elseif sync == syncName.emergeGo then
		self:Emerge("go")
	elseif sync == syncName.emerge or isSync(sync, "RagnarosEmerge") then
		self:Emerge()
	elseif (sync == syncName.addDead or isSync(sync, "RagnarosSonDead")) and rest then
		-- counted even with the message off: the 10th death is the emerge signal
		self:AddDead(rest)

	-- the fade first: "RagnarosElementalFireFade" also starts with "RagnarosElementalFire"
	elseif (sync == syncName.elementalFireFade or isSync(sync, "RagnarosElementalFireFade")) and rest then
		self:ElementalFireFade(rest)
	elseif (sync == syncName.elementalFire or isSync(sync, "RagnarosElementalFire")) and rest then
		self:ElementalFire(rest)

	elseif (sync == syncName.newTank or isSync(sync, "RagnarosNewTank")) and rest then
		self:Pulled() -- his first swing tells the raid he is pulled
		if not isFalseTank(rest) then self:NewTank(rest) end
	elseif (sync == syncName.tankWrathHit or isSync(sync, "RagnarosTankWrathHit")) and rest then
		self:TankKnockbackHit(rest)
	elseif (sync == syncName.tankWrathResist or isSync(sync, "RagnarosTankWrathResist")) and rest then
		self:TankKnockbackResist(rest)
	end
end


function module:DomoStart1()
	self:Bar(L["bar_domoStart"], timer.domoStart1, icon.domoStart, true, color.domoStart) -- no ability: no option
	self:Message(L["msg_domoStart"]) -- no ability: no option
end

function module:DomoStart2()
	self:Bar(L["bar_domoStart"], timer.domoStart2, icon.domoStart, true, color.domoStart) -- no ability: no option
end

function module:DomoStart3()
	self:Bar(L["bar_domoStart"], timer.domoStart3, icon.domoStart, true, color.domoStart) -- no ability: no option
end

function module:DomoStart4()
	self:Bar(L["bar_domoStart"], timer.domoStart4, icon.domoStart, true, color.domoStart) -- no ability: no option
end

function module:DomoStart5()
	self:Bar(L["bar_domoStart"], timer.domoStart5, icon.domoStart, true, color.domoStart) -- no ability: no option
end


function module:Knockback()
	-- its SPELL_GO, its hit lines and the yell can all report the same Wrath
	local now = GetTime()
	if now - lastKnockTime < 10 then return end
	lastKnockTime = now
	awaitingPull = nil

	if self.db.profile.wrathofragnaros then
		self:Ability("wrathofragnaros"):Message(L["msg_knockback"], "Important", false, nil, false)
	end
	self:KnockbackBars(timer.knockbackCd, timer.knockbackSoon)
end

function module:SubmergeSoon()
	submergeSoon = true
	if self.db.profile.submergehp or self.db.profile.emerge then
		self:Ability("submergehp+emerge"):Message(L["msg_submergeHpSoon"], "Urgent", false, nil, false)
		self:Ability("submergehp+emerge"):Sound("Alarm")
	end
end

-- His yell comes back each time the melee range empties; the casts (nampower) tell it too, on a
-- client in any language, and keep an alert already given from coming again.
function module:MagmaBlast()
	local now = GetTime()
	local known = lastMagmaBlast > 0 and now - lastMagmaBlast < timer.magmaBlastGap
	lastMagmaBlast = now
	if known or not self.db.profile.magmablast then return end

	self:Ability("magmablast"):Message(L["msg_magmaBlast"], "Urgent", false, nil, false)
	self:Ability("magmablast"):Sound("Alarm")
	self:AbilityFor("magmablast", nil, "taunt"):WarningSign(icon.magmaBlast, 2, true, L["warn_magmaBlast"])
end

function module:Submerge()
	-- the yell and the 50% health check can both report the same submerge
	if phase == "submerged" then return end

	phase = "submerged"
	submergeSoon = true
	submergeSeen = true
	awaitingPull = nil
	self:ClearKnownTank()

	-- the Wrath cooldown stands still until he is back (see EmergeKnockback)
	self:CancelKnockbackBars()

	submergeTime = GetTime()

	if self.db.profile.emerge then
		self:Ability("emerge"):Message(L["msg_submerge"], "Urgent", false, nil, false)
		self:Ability("emerge"):WarningSign(icon.stack, timer.stackSign, true, L["warn_stack"])
		self:Ability("emerge"):Sound("Alarm")

		self:Ability("emerge"):Bar(L["bar_nextEmerge"], timer.nextEmerge, icon.emerge, true, color.emerge)
		self:Ability("emerge"):Countdown(L["bar_nextEmerge"], timer.nextEmerge)
		self:Ability("emerge"):DelayedMessage(timer.nextEmerge - 10, L["msg_emergeSoon"], "Attention", false, nil, false)
	end
	
	self:ScheduleRepeatingEvent("CheckForEmerge", self.CheckForEmerge, 1, self)
end

-- how: "cast" = the 10th Son died (his emerge cast starts, ends 2.9 s later), "go" =
-- nampower saw the emerge cast end, nil = the target check saw him fighting again (or
-- an older version's emerge sync)
local emergeRank = { cast = 2, go = 3 }

function module:Emerge(how)
	local now = GetTime()
	local rank = emergeRank[how] or 1
	local emergeEnd = now
	if how == "cast" then emergeEnd = now + timer.emergeCast end

	if phase ~= "submerged" then
		-- a more exact signal shortly after the first one: move the bars to it, without a
		-- second message or sound (no Wrath since the submerge, and only right after this emerge)
		if phase == "emerged" and submergeTime > 0 and rank > emergeHow and now - emergeSeenAt < 6 and lastKnockTime < submergeTime then
			emergeHow = rank
			self:EmergeKnockback(emergeEnd, true)
		end
		return
	end

	self:CancelScheduledEvent("CheckForEmerge")

	phase = "emerged"
	addDead = 0
	emergeSeenAt = now
	emergeHow = rank

	self:RemoveBar(L["bar_nextEmerge"])
	self:CancelDelayedMessage(L["msg_emergeSoon"])
	
	if self.db.profile.emerge then
		self:Ability("emerge"):Message(L["msg_emerge"], "Attention", false, nil, false)
	end

	self:EmergeKnockback(emergeEnd)
end

-- OctoWoW: the Wrath cooldown stands still from the submerge until his emerge cast ends,
-- so the part of it that ran before the submerge carries over. Time run before the
-- submerge plus after the emerge cast ended, 3 kills (lebron's fork): 26.9, 27.8, 28.5 s.
function module:EmergeKnockback(emergeEnd, quiet)
	local ran, cd, soon
	if lastKnockTime > 0 then
		ran = submergeTime - lastKnockTime
		cd, soon = timer.knockbackCd, timer.knockbackSoon
	elseif pullTime > 0 then
		-- submerged before the first Wrath
		ran = submergeTime - pullTime
		cd, soon = timer.firstKnockbackCd, timer.firstKnockbackSoon
	else
		-- his pull was never seen here: a full cycle from the emerge
		ran = 0
		cd, soon = timer.knockbackCd, timer.knockbackSoon
	end

	self:KnockbackBars(cd - ran + (emergeEnd - GetTime()), soon, quiet)
end

function module:CheckForEmerge()
	if UnitExists("Target") and BigWigs:IsMob(UnitName("Target"), module.translatedName) and UnitExists("TargetTarget") and not BigWigs:IsMob(UnitName("TargetTarget"), "Majordomo Executus") then
		self:Sync(syncName.emerge)
	else
		for i=1,GetNumRaidMembers() do
			if UnitExists("raid"..i.."Target") and BigWigs:IsMob(UnitName("raid"..i.."Target"), module.translatedName) and UnitExists("raid"..i.."TargetTarget") and not BigWigs:IsMob(UnitName("raid"..i.."TargetTarget"), "Majordomo Executus") then
				self:Sync(syncName.emerge)
				break
			end
		end
	end
end

function module:AddDead(rest)
	if self.db.profile.adds then
		self:Ability("adds"):Message(rest..L["msg_addDead"], "Positive", false, nil, false)
	end
	
	if tonumber(rest) == 10 and phase == "submerged" then
		self:Sync(syncName.emergeCast)
	end
end

function module:MeltBar(player)
	local melt = self:Ability("melt")
	if not melt:Wants("bar") then return end
	self:TriggerEvent("BigWigs_StartCounterBar", self, L["bar_melt"]..player, 50, "Interface\\Icons\\"..icon.melt, true, BigWigs:AbilitySetting(melt, "color") or color.melt)
	self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_melt"]..player, (50 - 0.1))
end

function module:MeltWeapon(rest)
	if melt1 == nil then
		self:MeltBar(rest)
		melt1 = rest
	elseif rest ~= melt1 and melt2 == nil then
		self:MeltBar(rest)
		melt2 = rest
	elseif rest ~= melt1 and rest ~= melt2 and melt3 == nil then
		self:MeltBar(rest)
		melt3 = rest
	end
		
	if rest == melt1 then
		meltCount1 = meltCount1 - 1
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_melt"]..melt1, meltCount1)
	elseif rest == melt2 then
		meltCount2 = meltCount2 - 1
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_melt"]..melt2, meltCount2)
	elseif rest == melt3 then
		meltCount3 = meltCount3 - 1
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_melt"]..melt3, meltCount3)
	end
end

function module:ElementalFire(player)
	if self.db.profile.elementalfire then
		self:Ability("elementalfire"):DebuffBar("Elemental Fire", player, string.format(L["bar_elementalFire"], player), timer.elementalFire, icon.elementalFire, true, color.elementalFire)
	end
end

function module:ElementalFireFade(player)
	self:RemoveBar(string.format(L["bar_elementalFire"], player))
end

function module:OnFriendlyDeath(msg)
	-- Majordomo turns friendly once beaten, so his death can come here
	if msg == L["trigger_domoDeath"] then
		self:IntroEnd()
		return
	end

	local _, _, player = string.find(msg, "^(.+) die")
	if player then
		if player == "You" then player = UnitName("player") end

		-- remove Elemental Fire bar when a player dies
		self:ElementalFireFade(player)

		-- clear mark and variable if tank dies
		if player == knownTank then
			self:ClearKnownTank()
		end
	end
end

function module:NewTank(newTank)
	-- sanity check in case remote player has a different knownTank
	if newTank == knownTank then return end

	if self.db.profile.tankalert then
		if newTank == UnitName("player") then
			-- infer whether player is a tank from fire resist
			local _, FR = UnitResistance("player",2)

			if FR < 200 then -- warn for aggro pull
				self:Ability("tankalert", newTank):OnYou(L["msg_youTank"], nil, "Important", true, "Beware")
			else -- player is tanking
				self:Ability("tankalert", newTank):Message(L["msg_youTank"], "Positive", true, "Long")
			end
		else
			-- no sound of its own: after each Wrath the tanks change several times in a few seconds. A
			-- sound the player chose for this ability is played.
			local sound = BigWigs:AbilitySetting(self:Ability("tankalert", newTank), "sound") or false
			self:Ability("tankalert", newTank):Message(string.format(L["msg_newTank"], newTank), "Attention", true, sound)
		end
	end

	self:ClearKnownTank()
	knownTank = newTank

	if self.db.profile.tankmark then
		self:SetRaidTargetForPlayer(newTank, 8)
	end
end

function module:ClearKnownTank()
	if self.db.profile.tankmark and knownTank then
		self:RestorePreviousRaidTargetForPlayer(knownTank)
	end

	knownTank = nil
end

function module:TankKnockbackHit(player)
	-- sanity check in case remote player has a different knownTank
	if player ~= knownTank then return end

	if self.db.profile.tankwrathhit then
		self:Ability("tankwrathhit", knownTank):Message(string.format(L["msg_tankWrathHit"], knownTank), "Urgent", true, "Beware")
	end

	self:ClearKnownTank()
end

function module:TankKnockbackResist(player)
	-- sanity check in case remote player has a different knownTank
	if player ~= knownTank then return end

	if self.db.profile.tankwrathresist then
		self:Ability("tankwrathresist", knownTank):Message(string.format(L["msg_tankWrathResist"], knownTank), "Positive", true, "Long")
	end
end

function module:Test()
	-- Initialize module state
	self:Engage()

	local events = {
		-- Knockback test
		{ time = 2, func = function()
			local msg = L["trigger_knockback"]
			print("Test: Knockback - " .. msg)
			module:CHAT_MSG_MONSTER_YELL(msg)
		end },

		-- Melt Weapon test
		{ time = 8, func = function()
			local msg = "Ragnaros casts Melt Weapon on you: Thunderfury damaged."
			print("Test: Melt Weapon - " .. msg)
			module:Event(msg)
		end },
		{ time = 9, func = function()
			local msg = "Ragnaros casts Melt Weapon on you: Thunderfury damaged."
			print("Test: Melt Weapon (2nd hit) - " .. msg)
			module:Event(msg)
		end },

		-- Second knockback
		{ time = 12, func = function()
			local msg = L["trigger_knockback"]
			print("Test: Knockback 2 - " .. msg)
			module:CHAT_MSG_MONSTER_YELL(msg)
		end },

		-- Submerge test
		{ time = 15, func = function()
			local msg = L["trigger_submerge"]
			print("Test: Submerge - " .. msg)
			module:CHAT_MSG_MONSTER_YELL(msg)
		end },

		-- Son of Flame deaths
		{ time = 18, func = function()
			local msg = string.format(UNITDIESOTHER, "Son of Flame")
			print("Test: Son of Flame dies (1) - " .. msg)
			module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
		end },
		{ time = 19, func = function()
			local msg = string.format(UNITDIESOTHER, "Son of Flame")
			print("Test: Son of Flame dies (2) - " .. msg)
			module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
		end },

		-- Emerge test (simulate via sync)
		{ time = 22, func = function()
			print("Test: Emerge (via sync)")
			module:Sync(syncName.emerge)
		end },

		-- Knockback after emerge
		{ time = 25, func = function()
			local msg = L["trigger_knockback"]
			print("Test: Knockback after emerge - " .. msg)
			module:CHAT_MSG_MONSTER_YELL(msg)
		end },

		-- End of Test
		{ time = 30, func = function()
			print("Test: Disengage")
			module:Disengage()
		end },
	}

	-- Schedule each event at its absolute time
	for i, event in ipairs(events) do
		self:ScheduleEvent("RagnarosTest" .. i, event.func, event.time)
	end

	self:Message("Ragnaros test started", "Positive") -- no ability: the test
	return true
end

-- Test command:
-- /run local m=BigWigs:GetModule("Ragnaros"); BigWigs:SetupModule("Ragnaros");m:Test();

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	addDead = keep("addDead", addDead)
	melt1 = keep("melt1", melt1)
	melt2 = keep("melt2", melt2)
	melt3 = keep("melt3", melt3)
	meltCount1 = keep("meltCount1", meltCount1)
	meltCount2 = keep("meltCount2", meltCount2)
	meltCount3 = keep("meltCount3", meltCount3)
	phase = keep("phase", phase)
	lastKnockTime = keep("lastKnockTime", lastKnockTime, "time")
	submergeTime = keep("submergeTime", submergeTime, "time")
	awaitingPull = keep("awaitingPull", awaitingPull)
	pullTime = keep("pullTime", pullTime, "time")
	introEndTime = keep("introEndTime", introEndTime, "time")
	submergeSoon = keep("submergeSoon", submergeSoon)
	submergeSeen = keep("submergeSeen", submergeSeen)
	emergeSeenAt = keep("emergeSeenAt", emergeSeenAt, "time")
	emergeHow = keep("emergeHow", emergeHow)
	lastMagmaBlast = keep("lastMagmaBlast", lastMagmaBlast, "time")
	knownTank = keep("knownTank", knownTank)
end)
