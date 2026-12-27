
local module, L = BigWigs:ModuleDeclaration("Chromaggus", "Blackwing Lair")

module.revision = 30142
module.enabletrigger = module.translatedName
module.toggleoptions = {"frenzy", "tranq", "enrage", -1, "breath", "shelter", "worldicons", "vulnerability", "affliction", "bosskill"}
module.countdownOn = { breath = true } -- it always had one
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	frenzy = "bar message sound sign for:tranq",
	tranq = "message sound sign for:tranq",
	enrage = "message sound sign",
	breath = "bar message sound countdown",
	vulnerability = "bar message sound sign countdown",
	affliction = "message sound sign",
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Chromaggus",

	frenzy_cmd = "frenzy",
	frenzy_name = "Frenzy Alert",
	frenzy_desc = "Warn for Frenzy",
	
	enrage_cmd = "enrage",
	enrage_name = "Enrage Alert",
	enrage_desc = "Warn for Enrage",

	breath_cmd = "breath",
	breath_name = "Breaths Alert",
	breath_desc = "Warn for Breaths",

	shelter_cmd = "shelter",
	shelter_name = "Sheltered or exposed",
	shelter_desc = "While a breath is cast, a sign says whether you are sheltered from it (a wall or a door between you and Chromaggus) or exposed, and follows you as you move. During Time Lapse only the players who are sheltered see it (requires the DucielPerf DLL 1.1 or newer)",
	sign_sheltered = "|cff20ff20SAFE|r",
	sign_exposed = "|cffff3030EXPOSED|r",

	worldicons_cmd = "worldicons",
	worldicons_name = "Breath World Icon",
	worldicons_desc = "Show the next breath's icon over Chromaggus with the time until he casts it, from 10 s before, then the time left of the cast (also needs the Breaths Alert option). Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

	vulnerability_cmd = "vulnerability",
	vulnerability_name = "Vulnerability Alert",
	vulnerability_desc = "Warn for Vulnerability",
	
	affliction_cmd = "affliction",
	affliction_name = "Afflictions Alert",
	affliction_desc = "Warn for Afflictions",
	

	trigger_frenzy = "Chromaggus gains Frenzy.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_frenzyFade = "Frenzy fades from Chromaggus.", --CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_frenzyCd = "Frenzy CD",
	bar_frenzyDur = "Frenzy!",
	msg_frenzy = "Frenzy - Tranq now!",

	tranq_cmd = "tranq",
	tranq_name = "Tranq call-outs",
	tranq_desc = "Everyone sees who tranq'd each frenzy. Hunters also get 'Frenzy in 3s', 'TRANQ NOW!' on the frenzy, and a nudge if it is still up 3 s later or a tranq missed (turn order is the raid's own)",
	msg_tranqd = "Tranq: %s",
	msg_tranqSoon = "Frenzy in 3s",
	sign_tranqNow = "TRANQ NOW!",
	msg_tranqBackup = "Still frenzied - TRANQ!",
	msg_tranqMissed = "%s's tranq missed - TRANQ!",
	sign_tranqBackup = "TRANQ NOW!",
	tranq_spell = "Tranquilizing Shot",

	msg_lowHp = "Chromaggus under 25% - Enrages soon (at 20%)!",

	trigger_enrage = "Chromaggus gains Enrage.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	msg_enrage = "Chromaggus is Enraged!",


	--5 breaths, 2sec cast time, 30sec between and from start
		--Incinerate
			--3675 Fire Dmg
		--Corrosive Acid
			--875 - 1125 Nature dmg /3sec, -4500 armor, 15sec
		--Frost Burn
			--1750 Frost Dmg, -400% atk speed, 15sec
		--Ignite Flesh
			--657 Fire dmg /3sec, stacks, 60sec
		--Time Lapse
			--Stunned and loses aggro, 8sec (or 6?)

	trigger_breath = "Chromaggus begins to cast (.+).", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_breathCast = "Casting ",
	bar_breathCd = " CD",
	msg_breathSoon5 = " in 5 seconds",
	msg_breathSoon3 = " in 3s - HIDE NOW!",
	msg_breathSoon3Assigned = " in 3s - only ASSIGNED hide!",
	msg_breathCast = "Casting ",


	trigger_vulnerabilityChanged = "flinches as its skin shimmers.", --CHAT_MSG_MONSTER_EMOTE
	msg_vulnerability = "Current Vulnerability - ",
	bar_vulnerability = " Vulnerability",
	
		-- "^[%w]+[%s's]* ([%w%s:]+) ([%w]+) Chromaggus for ([%d]+) ([%w]+) damage%.[%s%(]*([%d]*)"
		-- [Fashu's] [Firebolt] [hits] Battleguard Sartura for [44] [Fire] damage. ([14] resisted)
		-- spellName: Firebolt; hitOrCrit: hits; dmg: 44; school: Fire; partial: 14
		-- Kan's Life Steal crits Battleguard Sartura for 45 Shadow damage. (15 resisted)
	trigger_directDamage = "^[%w]+[%s's]* ([%w%s:]+) ([%w]+) Chromaggus for ([%d]+) ([%w]+) damage%.[%s%(]*([%d]*)",
	trigger_dotDamage = "^Chromaggus suffers ([%d]+) ([%w]+) damage from [%w]+[%s's]* ([%w%s:]+)%.[%s%(]*([%d]*)",


	--5 afflictions
		--Black
			--inv_misc_head_dragon_black
			--Curse, +100% fire damage taken, 10min
				--if not Ignite Flesh and not Incinerate, don't bother!
		--Blue
			--inv_misc_head_dragon_blue
			--Magic, Burns Mana, 50% slow cast, 30% slow move, 10min
		--Bronze
			--inv_misc_head_dragon_bronze
			--N/A, Random 4sec Stun, 10min
		--Green
			--inv_misc_head_dragon_green
			--Poison, 250dmg/5sec, -50% healing, 10min
		--Red
			--inv_misc_head_dragon_01
			--Disease, 50dmg/3sec, Heals Chromag 150k on death, 10min

	trigger_bronzeYou = "You are afflicted by Brood Affliction: Bronze.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	msg_bronzeYou = "Brood Affliction: Bronze - Consider using Hourglass Sand",
} end )

local timer = {
	frenzyDur = 8,
	-- OctoWoW: 2nd frenzy 17 s after the 1st, then every 15 s from its start
	frenzyNext = 15,
	frenzySecond = 17,
	-- OctoWoW: first frenzy ~12 s into the pull; the ones after it keep the 17/15 s clock within 0.4 s
	frenzyFirst = {11.5, 12.5}, -- fallback, from engage, when his first shield cast wasn't seen
	-- OctoWoW: Chromaggus runs on his own clock from aggro, which is when he casts his first
	-- Elemental Shield (seconds before anyone reaches him), then the usual 17/15 s and 30 s rhythms.
	-- Measured from nampower's shield AURA_CAST (what ShieldCast sees) in 5 local pulls (3 kills
	-- in Nov, wipe + kill 2026-12-11): first frenzy 14.75-14.9 s, first breath cast start 29.75-29.9 s.
	-- Chronicle's aura stream puts that shield ~1.6 s later (13.2 / 28.3 over 11 pulls); the
	-- 2026-12-10 audit took those and made both bars 1.5 s early, so back to the local values.
	aggroFrenzy = 14.85,
	aggroBreath = 29.85,
	aggroSpread = 1.0,
	frenzySpread = 0.4,
	tranqWarn = 3, -- "frenzy in 3s"
	tranqBackup = 3, -- frenzy still up this long after it starts, no tranq: call the next hunter
	tranqRecheck = 1.5, -- still up this long after a tranq: it missed, call the next hunter

	breathFirstCd = 30,
	breathCd = 28, --30 - 2sec cast
	breathCast = 2,

	vulnerability = 20,--was 45, changed to 20 in early dec 2023 patch

	breathIconLead = 10, -- the next breath's icon, from this long before its cast
}
local icon = {
	frenzy = "Ability_Druid_ChallangingRoar",
	tranquil = "Spell_Nature_Drowsy",

	enrage = "Spell_Shadow_UnholyFrenzy",

	breath1 = "INV_Misc_QuestionMark",
	breath2 = "INV_Misc_QuestionMark",
	--breath_unknown = "INV_Misc_QuestionMark",
	breath_corrosiveAcid = "spell_nature_acid_01",
	breath_frostBurn = "spell_frost_chillingblast",
	breath_igniteFlesh = "spell_fire_fire",
	breath_incinerate = "spell_fire_flameshock",
	breath_timeLapse = "spell_arcane_portalorgrimmar",

	--vulnerability_unknown = "INV_Misc_QuestionMark",
	vulnerability_arcane = "spell_nature_starfall",
	vulnerability_fire = "spell_fire_flamebolt",
	vulnerability_frost = "spell_frost_frostbolt02",
	vulnerability_nature = "spell_nature_protectionformnature",
	vulnerability_shadow = "spell_shadow_shadowbolt",

	affliction_bronze = "inv_misc_head_dragon_bronze",
}
local color = {
	frenzyCd = "Black",
	frenzyDur = "Magenta",

	breath1 = "White",
	breath2 = "White",
	--breath_unknown = "White",
	breath_corrosiveAcid = "Green",
	breath_frostBurn = "Blue",
	breath_igniteFlesh = "Orange",
	breath_incinerate = "Red",
	breath_timeLapse = "Yellow",

	vulnerability_arcane = "Magenta",
	vulnerability_fire = "Red",
	vulnerability_frost = "Blue",
	vulnerability_nature = "Green",
	vulnerability_shadow = "Black",

	--curse = "White",
	--magic = "White",
	--poison = "White",
	--disease = "White",
}
local syncName = {
	frenzy = "ChromaggusFrenzyStart"..module.revision,
	frenzyFade = "ChromaggusFrenzyStop"..module.revision,
	lowHp = "ChromaggusLowHp"..module.revision,
	enrage = "ChromaggusEnrage"..module.revision,

	breath = "ChromaggusBreath2"..module.revision,

	vulnerability = "ChromaggusVulnerability2"..module.revision,
	shield = "ChromaggusShield"..module.revision,
}

-- Every ~20s Chromaggus gets a new Elemental Shield; its spell id names the one school that gets through.
local shieldSchool = {
	[22277] = "Fire",
	[22278] = "Frost",
	[22279] = "Shadow",
	[22280] = "Nature",
	[22281] = "Arcane",
}

local frenzyStartTime = 0
local frenzyEndTime = 0
local lowHp = nil

-- fight clock: his first shield cast is his aggro
local aggroTime = nil
local lastShieldCast = 0
local breathCount = 0

-- tranq rotation
local frenzyCount = 0
local frenzyActive = nil
local lastTranq = nil -- hunter who tranq'd last
local tranqSeenAt = {} -- hunter -> GetTime() of their last tranq ping (dedupe)

-- Chromaggus by his GUID's creature entry (14020 = 0x36C4), whatever the GUID's letter case
local function IsChromaggus(guid)
	return type(guid) == "string" and string.find(string.upper(guid), "^0XF1300036C4") and true or false
end
local tranqSinceFrenzy = nil
local tranqSpell = {[19801] = true}

local breath1 = "???"
local breath2 = "???"
local breathA = true

-- The 3-second breath warning. Time Lapse is the one breath the raid stays out for:
-- only the players assigned to hide from it should move.
local function HideWarning(breath)
	if breath == "Time Lapse" then
		return breath .. L["msg_breathSoon3Assigned"]
	end
	return breath .. L["msg_breathSoon3"]
end

-- Over Chromaggus (Plugins/WorldIcons.lua), the same clock as the bars: the next breath's icon
-- with the time until he starts it (its last 10 s), then the time left of the cast, bigger.
-- Measured in 15 Chronicle logs: 30.0 s (29.9-30.1) from a breath's start to the next one's,
-- casts of 1.97-2.08 s. The first breath is timed from his aggro, within about 1 s.
-- height: the default (the name point); not seen in game (summoning him outside BWL crashes the server).
local BREATH_ICON_HEIGHT = nil

local currentVulnerability = "???"
local vulnerabilityResetTime = GetTime()

-- When the last shield told the school. A raider without nampower syncs "???" on the emote,
-- which comes with the shield's cast, 0.02-0.08 s before the shield itself: that sync may arrive
-- after it (up to 1.04 s, 53 shields in 8 raid recordings) and is about the shield already known.
-- The shields are 19.9 s apart or more, so the next emote's "???" still gets through.
local shieldKnownAt = nil
local SHIELD_HOLDS = 5

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug

	self:RegisterEvent("UNIT_HEALTH") --lowHp

	self:RegisterEvent("CHAT_MSG_MONSTER_EMOTE") --trigger_vulnerabilityChanged

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_frenzy, trigger_enrage

	--self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --
	--self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_frenzyFade

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_breath

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_bronzeYou

	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "Event") --trigger_directDamage
	self:RegisterEvent("CHAT_MSG_SPELL_PARTY_DAMAGE", "Event") --trigger_directDamage
	self:RegisterEvent("CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_directDamage
	self:RegisterEvent("CHAT_MSG_SPELL_PET_DAMAGE", "Event") --trigger_directDamage

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "Event") --trigger_dotDamage

	if GetUnitField then
		self:RegisterEvent("BUFF_ADDED_OTHER") --nampower: shield applied, any range
		self:RegisterEvent("PLAYER_TARGET_CHANGED") --nampower: read the current shield off the target
		--nampower, CVar NP_EnableAuraCastEvents: fires on every shield cast, including a recast of the
		--same school, which replaces the aura without a BUFF_ADDED_OTHER
		pcall(self.RegisterEvent, self, "AURA_CAST_ON_OTHER", "AURA_CAST")
		-- tranq rotation: every hunter's Tranquilizing Shot, BigWigs or not (CVar NP_EnableSpellGoEvents)
		pcall(self.RegisterEvent, self, "SPELL_GO_SELF", "TranqSpellGo")
		pcall(self.RegisterEvent, self, "SPELL_GO_OTHER", "TranqSpellGo")
	end


	self:ThrottleSync(5, syncName.frenzy)
	self:ThrottleSync(1, syncName.frenzyFade)
	self:ThrottleSync(10, syncName.lowHp)
	self:ThrottleSync(10, syncName.enrage)

	self:ThrottleSync(25, syncName.breath)

	self:ThrottleSync(0.5, syncName.vulnerability)
	self:ThrottleSync(2, syncName.shield) --every nampower user sends the same change

end

function module:OnEngage()
	frenzyStartTime = 0
	frenzyEndTime = 0
	lowHp = nil
	
	breathA = true
	
	currentVulnerability = "???"
	vulnerabilityResetTime = GetTime()
	shieldKnownAt = nil

	frenzyCount = 0
	frenzyActive = nil
	lastTranq = nil
	tranqSeenAt = {}
	tranqSinceFrenzy = nil

	if self.db.profile.frenzy then
		self:FrenzyCdBar(timer.frenzyFirst[1], timer.frenzyFirst[2])
	end
	self:ScheduleTranqWarn(timer.frenzyFirst[1] - timer.tranqWarn)
	
	breathCount = 0
	self:FirstBreathBar(timer.breathFirstCd)

	-- he aggroed (first shield cast) before the raid engaged: time the openers from that
	if aggroTime and GetTime() - aggroTime < 20 then
		self:AnchorToAggro()
	end

	if self.db.profile.vulnerability then
		--self:Bar(currentVulnerability..L["bar_vulnerability"], timer.vulnerability, icon.vulnerability, true, color.vulnerability)
		self:PLAYER_TARGET_CHANGED() --the pull shield may have landed before engage reset it
	end
	end

-- The first breath bar with its 5 s / 3 s warnings and 3-2-1 countdown, `delay` from now.
function module:FirstBreathBar(delay)
	if not self.db.profile.breath then return end
	self:CancelDelayedMessage(breath1..L["msg_breathSoon5"])
	self:CancelDelayedMessage(HideWarning(breath1))
	self:RemoveBar(breath1..L["bar_breathCd"])
	self:Ability("breath"):Bar(breath1..L["bar_breathCd"], delay, icon.breath1, true, color.breath1)
	self:Ability("breath"):Countdown(breath1..L["bar_breathCd"], delay)
	if delay > 5 then self:Ability("breath"):DelayedMessage(delay - 5, breath1..L["msg_breathSoon5"], "Attention", false, nil, false) end
	if delay > 3 then
		self:Ability("breath"):DelayedMessage(delay - 3, HideWarning(breath1), "Urgent", false, nil, false)
	end
	self:ScheduleBreathIcon(1, delay)
end

-- the icon of breath 1 or 2 over Chromaggus, `seconds` before he casts it, or while he does
function module:BreathIcon(which, seconds, casting)
	local name = which == 1 and icon.breath1 or icon.breath2
	self:WorldIcon("breath", module.translatedName, { texture = "Interface\\Icons\\" .. name,
		size = casting and 4 or 3, height = BREATH_ICON_HEIGHT, countdown = seconds },
		seconds + (casting and 0.3 or 1))
end

-- that icon, from timer.breathIconLead before the cast due in `delay`
function module:ScheduleBreathIcon(which, delay)
	self:CancelScheduledEvent("ChromaggusBreathIcon")
	if delay <= timer.breathIconLead then
		self:BreathIcon(which, delay)
	else
		self:ScheduleEvent("ChromaggusBreathIcon", self.BreathIcon, delay - timer.breathIconLead, self, which, timer.breathIconLead)
	end
end

-- His shield cast, seen through nampower at any range. The first one after a quiet spell is
-- his aggro: the fight clock starts there.
function module:ShieldCast(guid)
	local now = GetTime()
	-- shields come every 20 s while he fights; a gap means a new pull, but only if he is
	-- still at full health (a reload or a missed recast mid-fight isn't his aggro)
	if now - lastShieldCast > 30 then
		local okHp, hp = pcall(UnitHealth, guid)
		local okMax, maxHp = pcall(UnitHealthMax, guid)
		if not (okHp and okMax and hp and maxHp and maxHp > 0 and hp < maxHp * 0.99) then
			aggroTime = now
			if self.engaged then self:AnchorToAggro() end
		end
	end
	lastShieldCast = now
end

-- Re-time the first frenzy (and tranq warning) and the first breath from his aggro.
function module:AnchorToAggro()
	if not aggroTime then return end
	local since = GetTime() - aggroTime
	local frenzyIn = timer.aggroFrenzy - since
	if frenzyCount == 0 and frenzyIn > 0 then
		if self.db.profile.frenzy then
			self:FrenzyCdBar(frenzyIn - timer.aggroSpread, frenzyIn + timer.aggroSpread)
		end
		self:ScheduleTranqWarn(frenzyIn - timer.tranqWarn)
	elseif frenzyCount == 0 then
		-- engaged after the first frenzy was due: the from-engage guess would be wrong
		self:RemoveFrenzyCdBar()
		self:CancelScheduledEvent("ChromaggusTranqWarn")
	end
	local breathIn = timer.aggroBreath - since
	if breathCount == 0 and breathIn > 0 then
		self:FirstBreathBar(breathIn)
	end
end

function module:BUFF_ADDED_OTHER(guid, slot, spellId)
	local school = shieldSchool[spellId]
	if school and IsChromaggus(guid) then --Chromaggus, not a Wyrmguard
		self:ShieldCast(guid)
		self:Sync(syncName.shield .. " " .. school)
	end
end

function module:AURA_CAST(spellId, caster, target)
	local school = shieldSchool[spellId]
	if school and IsChromaggus(caster) then
		self:ShieldCast(caster)
		self:Sync(syncName.shield .. " " .. school)
	end
end

function module:PLAYER_TARGET_CHANGED()
	if not GetUnitField or not BigWigs:IsMob(UnitName("target"), module.translatedName) then return end
	local ok, auras = pcall(GetUnitField, "target", "aura")
	if not ok or type(auras) ~= "table" then return end
	for _, id in pairs(auras) do
		local school = shieldSchool[id or 0]
		if school then
			if school ~= currentVulnerability then
				self:Sync(syncName.shield .. " " .. school)
			end
			return
		end
	end
end

function module:OnDisengage()
	if BigWigsShelter then BigWigsShelter:Stop(self) end
end

function module:UNIT_HEALTH( msg )
	if BigWigs:IsMob(UnitName(msg), module.translatedName) then
		local healthPct = UnitHealth(msg) * 100 / UnitHealthMax(msg)
		if healthPct > 26 and lowHp ~= nil then
			lowHp = nil
		elseif healthPct <= 25 and lowHp == nil then
			self:Sync(syncName.lowHp)
		end
	end
end

function module:CHAT_MSG_MONSTER_EMOTE(msg)
	--with nampower the shield events say the new school outright; an emote landing after one would wipe it
	if GetUnitField then return end
	if string.find(msg, L["trigger_vulnerabilityChanged"]) then
		self:Sync(syncName.vulnerability .. " " .."???")
		end
	end

function module:Event(msg)
	if msg == L["trigger_frenzy"] then
		self:Sync(syncName.frenzy)
	elseif msg == L["trigger_frenzyFade"] then
		self:Sync(syncName.frenzyFade)
	
	elseif msg == L["trigger_enrage"] then
		self:Sync(syncName.enrage)
	
	elseif string.find(msg, L["trigger_breath"]) then
		local _,_, breath, _ = string.find(msg, L["trigger_breath"])
		self:Sync(syncName.breath .. " " ..breath)
			end
	
	
	
	--check for vulnerability from dots (only without nampower; with it the shield aura says it outright)
	if not GetUnitField and string.find(msg, L["trigger_dotDamage"]) and currentVulnerability == "???" and (GetTime() > (vulnerabilityResetTime + 3)) then
		local _, _, dmg, school, spellName, partial = string.find(msg, L["trigger_dotDamage"])
		if dmg == nil or school == nil then return end
		if type(school) ~= "string" then return end
		dmg = tonumber(dmg)
		if partial and partial ~= "" then dmg = tonumber(dmg) + tonumber(partial) end
		
		if school == "Arcane" then
			if dmg >= 250 then
				self:Sync(syncName.vulnerability .. " " ..school)
		end
			
		elseif school == "Fire" and not string.find(spellName, "Ignite") then
			if dmg >= 400 then
				self:Sync(syncName.vulnerability .. " " ..school)
	end

		elseif school == "Nature" then
			if dmg >= 300 then
				self:Sync(syncName.vulnerability .. " " ..school)
	end

		elseif school == "Shadow" then
			if string.find(spellName, "Curse of Doom") then
				if dmg >= 3000 then
					self:Sync(syncName.vulnerability .. " " ..school)
					end
				else
				if dmg >= 500 then
					self:Sync(syncName.vulnerability .. " " ..school)
					end
				end
					end
					end
	
	--check for vulnerability from hits / crits
	if not GetUnitField and string.find(msg, L["trigger_directDamage"]) and currentVulnerability == "???" and (GetTime() > (vulnerabilityResetTime + 3)) then
		local _, _, spellName, hitOrCrit, dmg, school, partial = string.find(msg, L["trigger_directDamage"])
		local hit = nil
		local crit = nil
		if hitOrCrit == nil or dmg == nil or school == nil then return end
		if type(school) ~= "string" then return end
		if hitOrCrit == "hits" then hit = true elseif hitOrCrit == "crits" then crit = true end
		dmg = tonumber(dmg)
		if partial and partial ~= "" then dmg = tonumber(dmg) + tonumber(partial) end
		
		if school == "Arcane" then
			if string.find(spellName, "Starfire") then
				if (hit and dmg >= 800) or (crit and dmg >= 1200) then 
					self:Sync(syncName.vulnerability .. " " ..school)
				end
				else
				if (hit and dmg >= 600) or (crit and dmg >= 1200) then 
					self:Sync(syncName.vulnerability .. " " ..school)
					end
				end
			
		elseif school == "Fire" then
			if (hit and dmg >= 1300) or (crit and dmg >= 2600) then 
				self:Sync(syncName.vulnerability .. " " ..school)
						end
		
		elseif school == "Frost" then
			if (hit and dmg >= 800) or (crit and dmg >= 1600) then 
				self:Sync(syncName.vulnerability .. " " ..school)
						end
		
		elseif school == "Nature" then
			if string.find(spellName, "Thunderfury") then
				if (hit and dmg >= 800) or (crit and dmg >= 1200) then 
					self:Sync(syncName.vulnerability .. " " ..school)
					end
				else
				if (hit and dmg >= 900) or (crit and dmg >= 1800) then 
					self:Sync(syncName.vulnerability .. " " ..school)
						end
						end
		
		elseif school == "Shadow" then
			if (hit and dmg >= 1700) or (crit and dmg >= 3400) then 
				self:Sync(syncName.vulnerability .. " " ..school)
					end
				end
			end
	
	
	if msg == L["trigger_bronzeYou"] and self.db.profile.affliction then
		self:BronzeYou()
		end
	end


function module:BigWigs_RecvSync(sync, rest, nick)
	-- (the tranq call-outs have their own option)
	if sync == syncName.frenzy and (self.db.profile.frenzy or self.db.profile.tranq) then
		self:Frenzy()
	elseif sync == syncName.frenzyFade and (self.db.profile.frenzy or self.db.profile.tranq) then
		self:FrenzyFade()
	elseif sync == "TranqShotFired" and rest and self.db.profile.tranq then
		self:TranqFired(rest) -- BigWigs Tranq plugin, for hunters out of nampower's sight

	elseif sync == syncName.lowHp and lowHp == nil then
		self:LowHp()
	elseif sync == syncName.enrage and self.db.profile.enrage then
		self:Enrage()

	elseif sync == syncName.vulnerability and rest and self.db.profile.vulnerability then
		self:Vulnerability(rest)
	elseif sync == syncName.shield and rest and self.db.profile.vulnerability then
		self:Shield(rest)

	elseif sync == syncName.breath and rest then
		if self.db.profile.breath then
			self:Breath(rest)
		end
		if self.db.profile.shelter then
			self:Shelter(rest)
		end
				end
			end


function module:Frenzy()
	self:RemoveFrenzyCdBar()
	frenzyCount = frenzyCount + 1
	frenzyActive = true
	tranqSinceFrenzy = nil

	-- Hunters only (and the raid leader). No rotation guessing (the raid assigns tranqs in Discord): every hunter
	-- is told, and everyone sees who tranq'd (TranqFired). With the tranq option off a hunter
	-- still gets the plain frenzy alert, as before.
	if self.db.profile.frenzy then
		self:AbilityFor("frenzy", nil, "tranq"):Message(L["msg_frenzy"], "Urgent", false, nil, false)
	end
	if self.db.profile.tranq then
		self:AbilityFor("tranq", nil, "tranq"):WarningSign(icon.tranquil, timer.frenzyDur, true, L["sign_tranqNow"])
		self:AbilityFor("tranq", nil, "tranq"):Sound("Alarm")
		self:ScheduleEvent("ChromaggusTranqBackup", self.TranqBackup, timer.tranqBackup, self)
	else
		self:AbilityFor("frenzy+tranq", nil, "tranq"):WarningSign(icon.tranquil, 1)
		self:AbilityFor("frenzy+tranq", nil, "tranq"):Sound("Info")
	end

	if self.db.profile.frenzy then
		self:Ability("frenzy"):Bar(L["bar_frenzyDur"], timer.frenzyDur, icon.frenzy, true, color.frenzyDur)
	end
	frenzyStartTime = GetTime()

	local nextIn = frenzyCount == 1 and timer.frenzySecond or timer.frenzyNext
	self:ScheduleTranqWarn(nextIn - timer.tranqWarn)
end

function module:FrenzyFade()
	self:RemoveBar(L["bar_frenzyDur"])
	self:RemoveWarningSign(icon.tranquil)
	self:CancelScheduledEvent("ChromaggusTranqBackup")
	frenzyActive = nil

	frenzyEndTime = GetTime()

	-- the next frenzy is on a fixed clock from this one's start (17 s after the 1st, then 15 s)
	local nextIn = (frenzyCount == 1 and timer.frenzySecond or timer.frenzyNext) - (frenzyEndTime - frenzyStartTime)
	self:FrenzyCdBar(nextIn - timer.frenzySpread, nextIn + timer.frenzySpread)
end

------------------------------
--      Tranq call-outs     --
------------------------------

function module:FrenzyCdBar(minTime, maxTime)
	self:RemoveFrenzyCdBar()
	if not self.db.profile.frenzy then return end
	self:Ability("frenzy"):IntervalBar(L["bar_frenzyCd"], math.max(minTime, 0.1), math.max(maxTime, 0.2), icon.frenzy, true, color.frenzyCd)
end

function module:RemoveFrenzyCdBar()
	self:RemoveBar(L["bar_frenzyCd"])
end

function module:ScheduleTranqWarn(delay)
	self:CancelScheduledEvent("ChromaggusTranqWarn")
	if delay > 0 then
		self:ScheduleEvent("ChromaggusTranqWarn", self.TranqWarn, delay, self)
	end
end

function module:TranqWarn()
	if not self.db.profile.tranq then return end
	self:AbilityFor("tranq", nil, "tranq"):Message(L["msg_tranqSoon"], "Attention", false, nil, false)
end

-- Frenzy still up: nobody tranq'd in time, or the tranq missed. Hunters only, and the raid leader.
function module:TranqBackup()
	if not frenzyActive or not self.db.profile.tranq then return end
	if tranqSinceFrenzy then
		self:AbilityFor("tranq", nil, "tranq"):Message(format(L["msg_tranqMissed"], lastTranq or "?"), "Important", false, nil, false)
	else
		self:AbilityFor("tranq", nil, "tranq"):Message(L["msg_tranqBackup"], "Important", false, nil, false)
	end
	self:AbilityFor("tranq", nil, "tranq"):WarningSign(icon.tranquil, timer.frenzyDur, true, L["sign_tranqBackup"])
	self:AbilityFor("tranq", nil, "tranq"):Sound("Alarm")
end

-- Someone tranq'd: ping who, for everyone. nampower's SPELL_GO and the Tranq plugin's sync
-- both report the same shot (the sync can arrive after another hunter's SPELL_GO), so each
-- name is pinged once per 3 s.
function module:TranqFired(name)
	if not name then return end
	local now = GetTime()
	if tranqSeenAt[name] and now - tranqSeenAt[name] < 3 then return end
	tranqSeenAt[name] = now
	lastTranq = name
	if self.db.profile.tranq then
		self:Ability("tranq"):Message(format(L["msg_tranqd"], name), "Positive", false, nil, false)
	end
	if frenzyActive then
		tranqSinceFrenzy = true
		self:RemoveWarningSign(icon.tranquil)
		self:CancelScheduledEvent("ChromaggusTranqBackup")
		-- a tranq lands ~0.8 s after the shot; still frenzied after this means it missed
		self:ScheduleEvent("ChromaggusTranqBackup", self.TranqBackup, timer.tranqRecheck, self)
	end
end

function module:TranqSpellGo(itemId, spellId, casterGuid, targetGuid)
	if not IsChromaggus(targetGuid) then return end -- on Chromaggus
	if not (tranqSpell[spellId] or (GetSpellRecField and GetSpellRecField(spellId, "name") == L["tranq_spell"])) then return end
	self:TranqFired(UnitName(casterGuid))
end

function module:LowHp()
	lowHp = true
	
	if self.db.profile.enrage then
		self:Ability("enrage"):Message(L["msg_lowHp"], "Important", false, nil, false)
						end
						end

function module:Enrage()
	self:Ability("enrage"):Message(L["msg_enrage"], "Important", false, nil, false)
	self:Ability("enrage"):Sound("Beware")
	self:Ability("enrage"):WarningSign(icon.enrage, 0.7)
					end

-- The breaths hit everyone Chromaggus sees, all around him, when the cast ends: tell the
-- player whether a wall or a door is in the way (Plugins/Shelter.lua).
function module:Shelter(breath)
	if not BigWigsShelter then return end
	local breathIcon = {
		["Corrosive Acid"] = icon.breath_corrosiveAcid,
		["Frost Burn"] = icon.breath_frostBurn,
		["Ignite Flesh"] = icon.breath_igniteFlesh,
		["Incinerate"] = icon.breath_incinerate,
	}
	BigWigsShelter:Watch(self, module.translatedName, timer.breathCast, {
		shelteredText = L["sign_sheltered"],
		-- Time Lapse: the raid stays out for it (see HideWarning), a red sign would send them away
		exposedText = breath ~= "Time Lapse" and L["sign_exposed"] or nil,
		exposedIcon = breathIcon[breath] or "INV_Misc_QuestionMark",
	})
end

function module:Breath(rest)
	breathCount = breathCount + 1
	self:CancelDelayedMessage(breath1..L["msg_breathSoon5"])
	self:CancelDelayedMessage(HideWarning(breath1))
	self:CancelDelayedMessage(breath2..L["msg_breathSoon5"])
	self:CancelDelayedMessage(HideWarning(breath2))
	self:RemoveBar(breath1..L["bar_breathCd"])
	self:RemoveBar(breath2..L["bar_breathCd"])
	
	if breath1 == "???" and breathA then
		breath1 = rest
		if breath1 == "Corrosive Acid" then
			icon.breath1 = icon.breath_corrosiveAcid
			color.breath1 = color.breath_corrosiveAcid
		elseif breath1 == "Frost Burn" then
			icon.breath1 = icon.breath_frostBurn
			color.breath1 = color.breath_frostBurn
		elseif breath1 == "Ignite Flesh" then
			icon.breath1 = icon.breath_igniteFlesh
			color.breath1 = color.breath_igniteFlesh
		elseif breath1 == "Incinerate" then
			icon.breath1 = icon.breath_incinerate
			color.breath1 = color.breath_incinerate
		elseif breath1 == "Time Lapse" then
			icon.breath1 = icon.breath_timeLapse
			color.breath1 = color.breath_timeLapse
				end
		
	elseif breath2 == "???" and not breathA then
		breath2 = rest
		if breath2 == "Corrosive Acid" then
			icon.breath2 = icon.breath_corrosiveAcid
			color.breath2 = color.breath_corrosiveAcid
		elseif breath2 == "Frost Burn" then
			icon.breath2 = icon.breath_frostBurn
			color.breath2 = color.breath_frostBurn
		elseif breath2 == "Ignite Flesh" then
			icon.breath2 = icon.breath_igniteFlesh
			color.breath2 = color.breath_igniteFlesh
		elseif breath2 == "Incinerate" then
			icon.breath2 = icon.breath_incinerate
			color.breath2 = color.breath_incinerate
		elseif breath2 == "Time Lapse" then
			icon.breath2 = icon.breath_timeLapse
			color.breath2 = color.breath_timeLapse
					end
					end
	
	if breathA then
		self:Ability("breath"):Message(L["msg_breathCast"]..breath1, "Attention", false, nil, false)
		
		self:Ability("breath"):Bar(L["bar_breathCast"]..breath1, timer.breathCast, icon.breath1, true, color.breath1)
		self:BreathIcon(1, timer.breathCast, true)
		self:ScheduleBreathIcon(2, timer.breathCast + timer.breathCd)
		
		self:Ability("breath"):DelayedBar(timer.breathCast, breath2..L["bar_breathCd"], timer.breathCd, icon.breath2, true, color.breath2)
		self:Ability("breath"):Countdown(breath2..L["bar_breathCd"], timer.breathCast + timer.breathCd)
		self:Ability("breath"):DelayedMessage(timer.breathCast + timer.breathCd - 5, breath2..L["msg_breathSoon5"], "Attention", false, nil, false)
		self:Ability("breath"):DelayedMessage(timer.breathCast + timer.breathCd - 3, HideWarning(breath2), "Urgent", false, nil, false)

		breathA = nil
				else
		self:Ability("breath"):Message(L["msg_breathCast"]..breath2, "Attention", false, nil, false)
		
		self:Ability("breath"):Bar(L["bar_breathCast"]..breath2, timer.breathCast, icon.breath2, true, color.breath2)
		self:BreathIcon(2, timer.breathCast, true)
		self:ScheduleBreathIcon(1, timer.breathCast + timer.breathCd)
		
		self:Ability("breath"):DelayedBar(timer.breathCast, breath1..L["bar_breathCd"], timer.breathCd, icon.breath1, true, color.breath1)
		self:Ability("breath"):Countdown(breath1..L["bar_breathCd"], timer.breathCast + timer.breathCd)
		self:Ability("breath"):DelayedMessage(timer.breathCast + timer.breathCd - 5, breath1..L["msg_breathSoon5"], "Attention", false, nil, false)
		self:Ability("breath"):DelayedMessage(timer.breathCast + timer.breathCd - 3, HideWarning(breath1), "Urgent", false, nil, false)
		
		breathA = true
	end
end

function module:Shield(school)
	vulnerabilityResetTime = GetTime()
	shieldKnownAt = GetTime()
	self:Vulnerability(school, true)
end

function module:Vulnerability(rest, fromShield)
	-- the shield's word beats "???" and a school guessed from damage
	if not fromShield and shieldKnownAt and GetTime() - shieldKnownAt < SHIELD_HOLDS then return end

	self:RemoveBar(currentVulnerability..L["bar_vulnerability"])

	currentVulnerability = rest

	if rest == "???" then
		vulnerabilityResetTime = GetTime()
		-- nampower: a recast of the same school may come without any event (CVar
		-- NP_EnableAuraCastEvents off); by then the target shows the shield he has
		if GetUnitField then
			self:ScheduleEvent("ChromaggusReadShield", self.PLAYER_TARGET_CHANGED, 0.5, self)
		end
	elseif fromShield or (GetTime() > (vulnerabilityResetTime + 3)) then
		if currentVulnerability == "Arcane" then
			icon.vulnerability = icon.vulnerability_arcane
			color.vulnerability = color.vulnerability_arcane
			if UnitClass("Player") == "Mage" or UnitClass("Player") == "Druid" then
				self:Ability("vulnerability"):WarningSign(icon.vulnerability, 1)
		end

		elseif currentVulnerability == "Fire" then
			icon.vulnerability = icon.vulnerability_fire
			color.vulnerability = color.vulnerability_fire
			if UnitClass("Player") == "Mage" or UnitClass("Player") == "Warlock" then
				self:Ability("vulnerability"):WarningSign(icon.vulnerability, 1)
			end

		elseif currentVulnerability == "Frost" then
			icon.vulnerability = icon.vulnerability_frost
			color.vulnerability = color.vulnerability_frost
			if UnitClass("Player") == "Mage" then
				self:Ability("vulnerability"):WarningSign(icon.vulnerability, 1)
			end
			
		elseif currentVulnerability == "Nature" then
			icon.vulnerability = icon.vulnerability_nature
			color.vulnerability = color.vulnerability_nature
			if UnitClass("Player") == "Shaman" or UnitClass("Player") == "Druid" then
				self:Ability("vulnerability"):WarningSign(icon.vulnerability, 1)
		end
			
		elseif currentVulnerability == "Shadow" then
			icon.vulnerability = icon.vulnerability_shadow
			color.vulnerability = color.vulnerability_shadow
			if UnitClass("Player") == "Warlock" or UnitClass("Player") == "Priest" then
				self:Ability("vulnerability"):WarningSign(icon.vulnerability, 1)
			end
		end
		
		self:Ability("vulnerability"):Bar(currentVulnerability..L["bar_vulnerability"], timer.vulnerability - (GetTime() - vulnerabilityResetTime), icon.vulnerability, true, color.vulnerability)
		self:Ability("vulnerability"):Countdown(currentVulnerability..L["bar_vulnerability"], timer.vulnerability - (GetTime() - vulnerabilityResetTime))
		
		self:Ability("vulnerability"):Message(L["msg_vulnerability"]..currentVulnerability, "Positive", false, nil, false)
	end
end

function module:BronzeYou()
	self:Ability("affliction"):WarningSign(icon.affliction_bronze, 1.5)
	self:Ability("affliction"):Message(L["msg_bronzeYou"], "Personal", false, nil, false)
	self:Ability("affliction"):Sound("Info")
end

-- after a /reload in the fight (Reload.lua)
-- not kept: BREATH_ICON_HEIGHT, a setting of the tests
module:KeepOnReload(function(keep)
	icon = keep("icon", icon)
	color = keep("color", color)
	frenzyStartTime = keep("frenzyStartTime", frenzyStartTime, "time")
	frenzyEndTime = keep("frenzyEndTime", frenzyEndTime, "time")
	lowHp = keep("lowHp", lowHp)
	aggroTime = keep("aggroTime", aggroTime, "time")
	lastShieldCast = keep("lastShieldCast", lastShieldCast, "time")
	breathCount = keep("breathCount", breathCount)
	frenzyCount = keep("frenzyCount", frenzyCount)
	frenzyActive = keep("frenzyActive", frenzyActive)
	lastTranq = keep("lastTranq", lastTranq)
	tranqSeenAt = keep("tranqSeenAt", tranqSeenAt, "time")
	tranqSinceFrenzy = keep("tranqSinceFrenzy", tranqSinceFrenzy)
	breath1 = keep("breath1", breath1)
	breath2 = keep("breath2", breath2)
	breathA = keep("breathA", breathA)
	currentVulnerability = keep("currentVulnerability", currentVulnerability)
	vulnerabilityResetTime = keep("vulnerabilityResetTime", vulnerabilityResetTime, "time")
	shieldKnownAt = keep("shieldKnownAt", shieldKnownAt, "time")
end)
