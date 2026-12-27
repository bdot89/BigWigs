
local module, L = BigWigs:ModuleDeclaration("Vaelastrasz the Corrupt", "Blackwing Lair")

module.revision = 30085
module.enabletrigger = module.translatedName
module.toggleoptions = {"start", "adrenaline", "icon","flamebreath", "flamebreathdot", "firenova", "blaze", "tailsweep", "parry", "drawareas", "worldicons", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	start = "bar message sound countdown",
	adrenaline = "bar message sound sign countdown me",
	flamebreath = "bar",
	flamebreathdot = "bar",
	firenova = "bar",
	blaze = "bar message sound",
	tailsweep = "message sound sign",
	parry = "message sound sign",
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Vaelastrasz",
	
	start_cmd = "start",
	start_name = "Engage Alert",
	start_desc = "Warn for Engage",
	
	adrenaline_cmd = "adrenaline",
	adrenaline_name = "Burning Adrenaline Alert",
	adrenaline_desc = "Warn for Burning Adrenaline. When you have it, /say tells it, then counts its last three seconds.",
	
	icon_cmd = "icon",
	icon_name = "Burning Adrenaline Raid Icon",
	icon_desc = "Place a Skull on Burning Adrenaline Target",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Burning Adrenaline explosion range (10 yd) around each afflicted player and the Tail Sweep zone (90 degrees, 30 yd) behind Vaelastrasz. Flame Breath's cone is drawn by the Areas plugin. Needs the DucielPerf DLL; does nothing without it.",
	
	worldicons_cmd = "worldicons",
	worldicons_name = "Burning Adrenaline World Icon",
	worldicons_desc = "Show the Burning Adrenaline icon over every player who has it, with their name and the time before they explode. No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

	flamebreath_cmd = "flamebreath",
	flamebreath_name = "Flame Breath Alert",
	flamebreath_desc = "Warn for Flame Breath",
	
	flamebreathdot_cmd = "flamebreathdot",
	flamebreathdot_name = "Flame Breath DoT Alert",
	flamebreathdot_desc = "Warn for Flame Breath DoT",
	
	firenova_cmd = "firenova",
	firenova_name = "Fire Nova Alert",
	firenova_desc = "Warn for Fire Nova",
	
	tailsweep_cmd = "tailsweep",
	tailsweep_name = "Tail Sweep Alert",
	tailsweep_desc = "Warn for Tail Sweep",
	
	parry_cmd = "parry",
	parry_name = "Parry Alert",
	parry_desc = "Warn for Parries",
	
	
	trigger_gossip1 = "Too late, friends", --CHAT_MSG_MONSTER_YELL
	trigger_gossip2 = "I beg you, mortals", --CHAT_MSG_MONSTER_YELL
	trigger_gossip3 = "FLAME! DEATH! DESTRUCTION!", --CHAT_MSG_MONSTER_YELL
	bar_gossip = "Engage",
	msg_gossip = "Vaelastrasz Event Started!",
	
	trigger_engage = "afflicted by Essence of the Red.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	
	--burning adrenaline on mana user every 15sec, every 45s on the tank ALSO
		-- -5% hp per second
	trigger_adrenalineYou = "You are afflicted by Burning Adrenaline.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_adrenalineOther = "^(.+) is afflicted by Burning Adrenaline.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_adrenalineFade = "Burning Adrenaline fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER --guessing
	bar_adrenalineCd = "Burning Adrenaline CD",
	bar_adrenalineDur = " Burning!",
	msg_adrenaline = " has Burning Adrenaline",
	msg_adrenalineYou = "YOU have Burning Adrenaline - RUN OUT of the raid!",
	sign_adrenalineYou = "BURNING ADRENALINE - RUN OUT!",
	adrenaline_spell = "Burning Adrenaline",
	
	trigger_dieYou = "You die.", --CHAT_MSG_COMBAT_FRIENDLY_DEATH
	trigger_dieOther = "^(.+) dies.", --CHAT_MSG_COMBAT_FRIENDLY_DEATH
	
	trigger_flameBreath = "Vaelastrasz the Corrupt begins to cast Flame Breath.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_flameBreathCd = "Flame Breath CD",
	bar_flameBreathCast = "Casting Flame Breath!",
	
	trigger_flameBreathDotYou = "You are afflicted by Flame Breath %((.+)%).", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_flameBreathDotOther = "^(.+) is afflicted by Flame Breath %((.+)%).", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_flameBreathDotFade = "Flame Breath fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_flameBreathDot = " Flame Breath DoT",
	
	trigger_fireNova = "Vaelastrasz the Corrupt's Fire Nova", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_fireNova = "Fire Nova CD",
	
	trigger_tailSweepYou = "Vaelastrasz the Corrupt's Tail Sweep hits you", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_tailSweep = "Tail Sweep hits behind the boss for 30 yards.",
	
	trigger_parryYou = "You attack. Vaelastrasz the Corrupt parries.", --CHAT_MSG_COMBAT_SELF_MISSES
	msg_parryYou = "Vaelastrasz the Corrupt Parried your attack - Stop killing the tank you idiot!",

	blaze_cmd = "blaze",
	blaze_name = "Blaze of Glory Alert",
	blaze_desc = "Bar for Blaze of Glory (raid-wide fire damage every 15 seconds, stacking)",
	bar_blaze = "Blaze of Glory",
	bar_blazeStacks = "Blaze x%d: +%d%% speed",
	msg_blaze = "Blaze of Glory x%d - +%d%% attack/cast speed, %d fire per second",
} end)

local timer = {
	gossip1 = 36,
	gossip2 = 26,
	gossip3 = 10,
	
	adrenalineCd = 15,
	adrenalineDur = 20,
	
	-- after the 2 s cast. BWL Chronicle logs (Nov 2026): 5.8-10.0 s from one cast start
	-- to the next (52; median 8.2; 34 of 62 casts fail, so count starts, not hits),
	-- so 3.8-8 s; was 5-10 (the window opened 1-2 s after the earliest breaths)
	flameBreathCd = {3.8,8},
	flameBreathCast = 2,
	flameBreathDot = 15,
	
	fireNovaCd = {2,4}, --saw from 2 to 3.878, first at 3.966

	-- OctoWoW: Blaze of Glory (52755) lands on the whole raid every 15 s (Chronicle logs:
	-- 15.0-15.1 s) and stacks: each stack is 50 fire/s and +5% attack and cast speed
	blazeFirstCd = 15,
	blazeCd = 15,
}
local icon = {
	gossip = "inv_misc_head_dragon_01",
	adrenaline = "INV_Gauntlets_03",
	adrenalineDur = "spell_shadow_mindbomb",
	flameBreath = "spell_fire_fire",
	flameBreathDot = "spell_fire_incinerate",
	tailSweep = "inv_misc_monsterscales_05",
	fireNova = "spell_fire_sealoffire",
	parry = "ability_parry",
	blaze = "Spell_Fire_Immolation",
}
-- over each player who has it (Plugins/WorldIcons.lua)
local adrenalineIcon = { aura = "Burning Adrenaline", spell = 23620, duration = timer.adrenalineDur, outlives = true,
	texture = "Interface\\Icons\\" .. icon.adrenalineDur, auraTexture = "Interface\\Icons\\" .. icon.adrenaline,
	size = 2, showName = true }
local color = {
	gossip = "White",
	
	adrenalineCd = "Orange",
	adrenalineDur = "Red",
	
	flameBreathCd = "Cyan",
	flameBreathCast = "Blue",
	flameBreathDot = "Magenta",
	
	fireNovaCd = "Black",

	blaze = "Yellow",
}
local syncName = {
	gossip1 = "VaelGossip1"..module.revision,
	gossip2 = "VaelGossip2"..module.revision,
	gossip3 = "VaelGossip3"..module.revision,
	
	adrenaline = "VaelAdrenaline2"..module.revision,
	adrenalinePlayer = "VaelAdrenalinePlayer"..module.revision,
	adrenalinePlayerFade = "VaelAdrenalinePlayerFade"..module.revision,
	
	flameBreath = "VaelBreath"..module.revision,
	flameBreathDot = "VaelBreathDot"..module.revision,
	flameBreathDotFade = "VaelBreathDotFade"..module.revision,
	
	fireNova = "VaelFireNova"..module.revision,
}

local engaged = nil
local adrenalineCount = 1
local adrenalinePlayers = {}

-- Spell.dbc "Burning Adrenaline" ids; on OctoWoW 23620 lands on the victim
local adrenalineSpell = {
	[18173] = true,
	[23478] = true,
	[23619] = true,
	[23620] = true,
	[23644] = true,
	[24701] = true,
}

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL") --trigger_gossip1,2,3
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_engage, trigger_adrenalineYou, trigger_flameBreathDotYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_engage, trigger_adrenalineOther, trigger_flameBreathDotOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_engage, trigger_adrenalineOther, trigger_flameBreathDotFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_adrenalineFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_adrenalineFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_adrenalineFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_tailSweepYou, trigger_fireNova
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_fireNova
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_flameBreath, trigger_fireNova
	
	self:RegisterEvent("CHAT_MSG_COMBAT_SELF_MISSES", "Event") --trigger_parryYou

	-- OctoWoW: Burning Adrenaline (23620) is cast by the victim on itself and the chat line
	-- doesn't reliably alert. nampower's GUID aura events name it by spell id; they also
	-- give Blaze of Glory's real stack count.
	if GetUnitField then
		pcall(self.RegisterEvent, self, "AURA_CAST_ON_SELF", "AdrenalineAuraCast")
		pcall(self.RegisterEvent, self, "AURA_CAST_ON_OTHER", "AdrenalineAuraCast")
		pcall(self.RegisterEvent, self, "DEBUFF_ADDED_SELF", "AdrenalineAuraAdded")
		pcall(self.RegisterEvent, self, "DEBUFF_ADDED_OTHER", "AdrenalineAuraAdded")
		pcall(self.RegisterEvent, self, "DEBUFF_REMOVED_SELF", "AdrenalineAuraRemoved")
		pcall(self.RegisterEvent, self, "DEBUFF_REMOVED_OTHER", "AdrenalineAuraRemoved")
	end
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --adrenalineIcon
	end
	
	
	self:ThrottleSync(2, syncName.gossip1)
	self:ThrottleSync(2, syncName.gossip2)
	self:ThrottleSync(2, syncName.gossip3)
	
	self:ThrottleSync(10, syncName.adrenaline)
	self:ThrottleSync(0, syncName.adrenalinePlayer)
	self:ThrottleSync(0, syncName.adrenalinePlayerFade)
	
	self:ThrottleSync(3, syncName.flameBreath)
	self:ThrottleSync(3, syncName.flameBreathDot)
	self:ThrottleSync(3, syncName.flameBreathDotFade)
	
	self:ThrottleSync(1, syncName.fireNova)
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_FRIENDLY_DEATH") --trigger_dieYou, trigger_dieOther
end

function module:OnEngage()
	engaged = true
	adrenalineCount = 1
	adrenalinePlayers = {}
	
	self:RemoveBar(L["bar_gossip"])
	
	if self.db.profile.adrenaline then
		self:Ability("adrenaline"):Bar(L["bar_adrenalineCd"], timer.adrenalineCd, icon.adrenaline, true, color.adrenalineCd)
		self:Ability("adrenaline"):Countdown(L["bar_adrenalineCd"], timer.adrenalineCd)
	end
	
	if self.db.profile.flamebreath then
		self:Ability("flamebreath"):IntervalBar(L["bar_flameBreathCd"], timer.flameBreathCd[1], timer.flameBreathCd[2], icon.flameBreath, true, color.flameBreathCd)
	end
	
	if self.db.profile.firenova then
		self:Ability("firenova"):IntervalBar(L["bar_fireNova"], timer.fireNovaCd[1], timer.fireNovaCd[2], icon.fireNova, true, color.fireNovaCd)
	end

	if self.db.profile.blaze then
		self:BlazeStart()
	end

	-- Tail Sweep (15847, as Onyxia's): 90 deg cone behind him, 30 yd, whole fight
	self:KeepArea("tailSweep", module.translatedName, { shape = "cone", radius = 30, angle = 90, rotation = 180,
		turn = true, r = 1, g = 0.5, b = 0, fill = 0.12, edge = 0.8 })
end

-- Blaze of Glory comes on a fixed 15 s clock, so the bar re-arms itself; the debuff landing
-- on the player (nampower) puts it back in step and gives the real stack count. The bar
-- counts down to the next stack and names what the raid has now.
local BLAZE_OF_GLORY = 52755
local BLAZE_SPEED = 5 -- % attack and cast speed per stack
local BLAZE_DAMAGE = 50 -- fire per second per stack
local lastBlaze = 0
local blazeStacks = 0
local blazeBarText

local function BlazeText()
	if blazeStacks < 1 then return L["bar_blaze"] end
	return string.format(L["bar_blazeStacks"], blazeStacks, blazeStacks * BLAZE_SPEED)
end

function module:BlazeStart()
	if blazeBarText then self:RemoveBar(blazeBarText) end
	lastBlaze = 0
	blazeStacks = 0
	blazeBarText = nil
	self:BlazeBar(timer.blazeFirstCd)
end

function module:BlazeBar(time)
	if blazeBarText then self:RemoveBar(blazeBarText) end
	blazeBarText = BlazeText()
	self:Ability("blaze"):Bar(blazeBarText, time, icon.blaze, true, color.blaze)
	self:ScheduleEvent("VaelBlazeNext", self.BlazeApplied, time, self)
end

-- A new stack landed. Called by the 15 s clock (stacks unknown: count one up) and by the
-- debuff event (stacks = the real count), whichever comes first; the other only corrects.
function module:BlazeApplied(stacks)
	local now = GetTime()
	if now - lastBlaze <= 5 then
		if stacks and stacks ~= blazeStacks then
			blazeStacks = stacks
			self:BlazeBar(timer.blazeCd - (now - lastBlaze))
		end
		return
	end
	lastBlaze = now
	blazeStacks = stacks or (blazeStacks + 1)
	self:Ability("blaze"):Message(string.format(L["msg_blaze"], blazeStacks, blazeStacks * BLAZE_SPEED, blazeStacks * BLAZE_DAMAGE), "Attention", false, nil, false)
	self:BlazeBar(timer.blazeCd)
end

function module:OnDisengage()
	if blazeBarText then self:RemoveBar(blazeBarText) end
	blazeBarText = nil
end

function module:CHAT_MSG_COMBAT_FRIENDLY_DEATH(msg)
	if engaged then
		BigWigs:CheckForWipe(self)
	end
	
	if msg == L["trigger_dieYou"] then
		self:Sync(syncName.adrenalinePlayerFade .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_dieOther"]) then
		local _, _, deadPerson = string.find(msg, L["trigger_dieOther"])
		self:Sync(syncName.adrenalinePlayerFade .. " " .. deadPerson)
	end
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if string.find(msg, L["trigger_gossip1"]) then
		self:Sync(syncName.gossip1)
	
	elseif string.find(msg, L["trigger_gossip2"]) then
		self:Sync(syncName.gossip2)
	
	elseif string.find(msg, L["trigger_gossip3"]) then
		self:Sync(syncName.gossip3)
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_engage"]) then
		module:SendEngageSync()
		
	elseif msg == L["trigger_adrenalineYou"] then
		self:AuraIcon(adrenalineIcon, UnitName("player"), "line")
		self:Sync(syncName.adrenalinePlayer .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_adrenalineOther"]) then
		local _,_,adrenalinePlayer,_ = string.find(msg, L["trigger_adrenalineOther"])
		self:AuraIcon(adrenalineIcon, adrenalinePlayer, "line")
		self:Sync(syncName.adrenalinePlayer .. " " .. adrenalinePlayer)
		
	elseif string.find(msg, L["trigger_adrenalineFade"]) then
		local _,_,adrenalineFadePlayer,_ = string.find(msg, L["trigger_adrenalineFade"])
		if adrenalineFadePlayer == "you" then adrenalineFadePlayer = UnitName("Player") end
		self:Sync(syncName.adrenalinePlayerFade .. " " .. adrenalineFadePlayer)
	
	
	elseif msg == L["trigger_flameBreath"] then
		self:Sync(syncName.flameBreath)
	
	
	elseif string.find(msg, L["trigger_flameBreathDotYou"]) then
		local _,_,flameBreathDotQty,_ = string.find(msg, L["trigger_flameBreathDotYou"])
		if tonumber(flameBreathDotQty) >= 3 then
			local flameBreathDotPlayer = UnitName("Player")
			local playerAndQuantity = flameBreathDotPlayer .. " " .. flameBreathDotQty
			self:Sync(syncName.flameBreathDot.." "..playerAndQuantity)
		end
	
	elseif string.find(msg, L["trigger_flameBreathDotOther"]) then
		local _,_,flameBreathDotPlayer,flameBreathDotQty = string.find(msg, L["trigger_flameBreathDotOther"])
		if tonumber(flameBreathDotQty) >= 3 then
			local playerAndQuantity = flameBreathDotPlayer .. " " .. flameBreathDotQty
			self:Sync(syncName.flameBreathDot.." "..playerAndQuantity)
		end
		
	elseif string.find(msg, L["trigger_flameBreathDotFade"]) then
		local _,_,flameBreathDotFadePlayer,_ = string.find(msg, L["trigger_flameBreathDotFade"])
		if flameBreathDotFadePlayer == "you" then flameBreathDotFadePlayer = UnitName("Player") end
		self:Sync(syncName.flameBreathDotFade .. " " .. flameBreathDotFadePlayer)
		
		
	elseif string.find(msg, L["trigger_fireNova"]) then
		self:Sync(syncName.fireNova)
		
	elseif string.find(msg, L["trigger_tailSweepYou"]) and self.db.profile.tailsweep then
		self:TailSweep()
		
	elseif string.find(msg, L["trigger_parryYou"]) and self.db.profile.parry then
		if UnitName("Target") ~= nil and UnitName("TargetTarget") ~= nil then
			if BigWigs:IsMob(UnitName("Target"), "Vaelastrasz the Corrupt") and UnitName("TargetTarget") ~= UnitName("Player") then
				self:ParryYou()
			end
		end
	end
end


local function IsAdrenaline(spellId)
	if adrenalineSpell[spellId] then return true end
	return spellId and GetSpellRecField and GetSpellRecField(spellId, "name") == L["adrenaline_spell"]
end

-- fires once per aura effect (three for this spell); AdrenalinePlayer dedupes by name
function module:AdrenalineAuraCast(spellId, casterGuid, targetGuid)
	if not self.db.profile.adrenaline or not IsAdrenaline(spellId) then return end
	local name = targetGuid and UnitName(targetGuid)
	if name then self:AdrenalinePlayer(name) end
end

function module:AdrenalineAuraAdded(guid, slot, spellId, stackCount)
	if spellId == BLAZE_OF_GLORY then
		-- only the player's own debuff is read (registered for SELF and OTHER alike)
		if self.db.profile.blaze and guid and UnitIsUnit(guid, "player") then
			self:BlazeApplied(type(stackCount) == "number" and stackCount >= 1 and stackCount or nil)
		end
		return
	end
	self:AdrenalineAuraCast(spellId, nil, guid)
end

function module:AdrenalineAuraRemoved(guid, slot, spellId)
	if not IsAdrenaline(spellId) then return end
	local name = guid and UnitName(guid)
	if name then self:AdrenalinePlayerFade(name) end
end

-- the victim casts it on themselves, again while they have it: the time starts again
function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell == adrenalineIcon.spell and action == "CAST" then
		self:AuraIcon(adrenalineIcon, caster, "cast")
		-- (the first cast: AdrenalinePlayer starts the countdown)
		local you = UnitName("Player")
		if caster and UnitName(caster) == you and self.sayCountdowns and self.sayCountdowns["adrenaline"] then
			self:CancelSayCountdown("adrenaline")
			self:SayCountdown("adrenaline", "Explosion in", timer.adrenalineDur)
		end
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.adrenalinePlayer and rest then
		self:AuraIcon(adrenalineIcon, rest) -- (its own option)
	end

	if sync == syncName.gossip1 and self.db.profile.start then
		self:Gossip1()
	elseif sync == syncName.gossip2 and self.db.profile.start then
		self:Gossip2()
	elseif sync == syncName.gossip3 and self.db.profile.start then
		self:Gossip3()
	
	elseif sync == syncName.adrenaline and self.db.profile.adrenaline then
		self:Adrenaline()
		
	elseif sync == syncName.adrenalinePlayer and rest and self.db.profile.adrenaline then
		self:AdrenalinePlayer(rest)
	elseif sync == syncName.adrenalinePlayerFade and rest then
		self:AdrenalinePlayerFade(rest)
	
	elseif sync == syncName.flameBreath and self.db.profile.flamebreath then
		self:FlameBreath()
		
	elseif sync == syncName.flameBreathDot and rest and self.db.profile.flamebreathdot then
		self:FlameBreathDot(rest)
	elseif sync == syncName.flameBreathDotFade and rest and self.db.profile.flamebreathdot then
		self:FlameBreathDotFade(rest)
	
	elseif sync == syncName.fireNova and self.db.profile.firenova then
		self:FireNova()
	end
end


function module:Gossip1()
	self:Ability("start"):Bar(L["bar_gossip"], timer.gossip1, icon.gossip, true, color.gossip)
	self:Ability("start"):Countdown(L["bar_gossip"], timer.gossip1)
	self:Ability("start"):Message(L["msg_gossip"], "Attention", false, nil, false)
end
function module:Gossip2()
	self:Ability("start"):Bar(L["bar_gossip"], timer.gossip2, icon.gossip, true, color.gossip)
	self:Ability("start"):Countdown(L["bar_gossip"], timer.gossip2)
end
function module:Gossip3()
	self:Ability("start"):Bar(L["bar_gossip"], timer.gossip3, icon.gossip, true, color.gossip)
	self:Ability("start"):Countdown(L["bar_gossip"], timer.gossip3)
end

function module:Adrenaline()
	self:RemoveBar(L["bar_adrenalineCd"])
	self:RemoveBar("2x "..L["bar_adrenalineCd"])
	
	adrenalineCount = adrenalineCount + 1
	
	if adrenalineCount == 3 or 
		adrenalineCount == 6 or 
		adrenalineCount == 9 or 
		adrenalineCount == 12 or 
		adrenalineCount == 15 or 
		adrenalineCount == 18 then
		self:Ability("adrenaline"):Bar("2x "..L["bar_adrenalineCd"], timer.adrenalineCd, icon.adrenaline, true, color.adrenalineCd)
		self:Ability("adrenaline"):Countdown("2x "..L["bar_adrenalineCd"], timer.adrenalineCd)
	else
		self:Ability("adrenaline"):Bar(L["bar_adrenalineCd"], timer.adrenalineCd, icon.adrenaline, true, color.adrenalineCd)
		self:Ability("adrenaline"):Countdown(L["bar_adrenalineCd"], timer.adrenalineCd)
	end
end

-- is this raid member targeting Vaelastrasz, and he them?
local function IsTanking(player)
	for i = 1, GetNumRaidMembers() do
		if UnitName("raid" .. i) == player then
			return BigWigs:IsMob(UnitName("raid" .. i .. "target"), "Vaelastrasz the Corrupt") and UnitName("raid" .. i .. "targettarget") == player
		end
	end
	return false
end

function module:AdrenalinePlayer(rest)
	local foundRest = nil
	for j,v in ipairs(adrenalinePlayers) do
		if v == rest then
			foundRest = true
			break
		end
	end
	
	if not foundRest then
		
		table.insert(adrenalinePlayers, rest)
		
		self:Ability("adrenaline"):DebuffBar("Burning Adrenaline", rest, rest..L["bar_adrenalineDur"], timer.adrenalineDur, icon.adrenalineDur, true, color.adrenalineDur)
		-- explosion (23478) when it ends: Spell.dbc 10 yd, hits measured up to ~9.5 yd
		self:DrawArea("adrenaline" .. rest, rest, { shape = "circle", radius = 10, r = 1, g = 0.15, b = 0, fill = 0.2, edge = 0.9, aura = "Burning Adrenaline" }, timer.adrenalineDur + 1)

		if rest == UnitName("Player") then
			BigWigs:SendChat(UnitName("Player").." has Burning Adrenaline!","SAY")
			self:SayCountdown("adrenaline", "Explosion in", timer.adrenalineDur)
			self:Ability("adrenaline", rest):Say("runaway"):OnYou(L["msg_adrenalineYou"], nil, "Personal", true) -- never broadcast "YOU"
			-- stays up for the whole debuff (removed on fade/death), forced over other signs
			self:Ability("adrenaline", rest):DebuffSign("Burning Adrenaline", rest, icon.adrenaline, timer.adrenalineDur, true, L["sign_adrenalineYou"])
			self:Ability("adrenaline", rest):Say("runaway"):Sound("RunAway")
		else
			self:Ability("adrenaline", rest):Message(rest..L["msg_adrenaline"], "Urgent", false, nil, false)
		end
		
		-- Square on his tank, Skull on anyone else
		if self.db.profile.icon and self:SetRaidTargetForPlayer(rest, IsTanking(rest) and 6 or 8) then
			-- in case the fade is missed
			self:ScheduleEvent("VaelAdrenalineMark" .. rest, self.AdrenalineMarkFade, timer.adrenalineDur + 1, self, rest)
		end
		
		self:Sync(syncName.adrenaline)
	end
end

-- the player's own mark comes back
function module:AdrenalineMarkFade(player)
	self:CancelScheduledEvent("VaelAdrenalineMark" .. player)
	self:RestorePreviousRaidTargetForPlayer(player)
end

-- Runs whatever the options (they may have been turned off since), and for every death in
-- the raid: it only undoes what AdrenalinePlayer did for that player.
function module:AdrenalinePlayerFade(rest)
	self:AdrenalineMarkFade(rest)
	for j,v in ipairs(adrenalinePlayers) do
		if v == rest then
			table.remove(adrenalinePlayers, j)

			self:RemoveBar(rest..L["bar_adrenalineDur"])
			self:RemoveArea("adrenaline" .. rest)
			
			if rest == UnitName("Player") then
				self:CancelSayCountdown("adrenaline")
				self:RemoveWarningSign(icon.adrenaline)
			end
			break
		end
	end
end

function module:FlameBreath()
	self:RemoveBar(L["bar_flameBreathCd"])
	
	self:Ability("flamebreath"):Bar(L["bar_flameBreathCast"], timer.flameBreathCast, icon.flameBreath, true, color.flameBreathCast)
	
	self:Ability("flamebreath"):DelayedIntervalBar(timer.flameBreathCast, L["bar_flameBreathCd"], timer.flameBreathCd[1], timer.flameBreathCd[2], icon.flameBreath, true, color.flameBreathCd)
end

function module:FlameBreathDot(rest)
	local flameBreathDotPlayer = strsub(rest,0,strfind(rest," ") - 1)
	local flameBreathDotQty = tonumber(strsub(rest,strfind(rest," "),strlen(rest)))
	
	self:RemoveBar(flameBreathDotPlayer.." ".."3"..L["bar_flameBreathDot"])
	self:RemoveBar(flameBreathDotPlayer.." ".."4"..L["bar_flameBreathDot"])
	self:RemoveBar(flameBreathDotPlayer.." ".."5"..L["bar_flameBreathDot"])
	self:RemoveBar(flameBreathDotPlayer.." ".."6"..L["bar_flameBreathDot"])
	self:RemoveBar(flameBreathDotPlayer.." ".."7"..L["bar_flameBreathDot"])
	self:RemoveBar(flameBreathDotPlayer.." ".."8"..L["bar_flameBreathDot"])
	self:RemoveBar(flameBreathDotPlayer.." ".."9"..L["bar_flameBreathDot"])
	self:RemoveBar(flameBreathDotPlayer.." ".."10"..L["bar_flameBreathDot"])

	self:Ability("flamebreathdot"):DebuffBar("Flame Breath", flameBreathDotPlayer, flameBreathDotPlayer.." "..flameBreathDotQty..L["bar_flameBreathDot"], timer.flameBreathDot, icon.flameBreathDot, true, color.flameBreathDot)
end

function module:FlameBreathDotFade(rest)
	self:RemoveBar(rest.." ".."3"..L["bar_flameBreathDot"])
	self:RemoveBar(rest.." ".."4"..L["bar_flameBreathDot"])
	self:RemoveBar(rest.." ".."5"..L["bar_flameBreathDot"])
	self:RemoveBar(rest.." ".."6"..L["bar_flameBreathDot"])
	self:RemoveBar(rest.." ".."7"..L["bar_flameBreathDot"])
	self:RemoveBar(rest.." ".."8"..L["bar_flameBreathDot"])
	self:RemoveBar(rest.." ".."9"..L["bar_flameBreathDot"])
	self:RemoveBar(rest.." ".."10"..L["bar_flameBreathDot"])
end

function module:TailSweep()
	self:Ability("tailsweep"):Message(L["msg_tailSweep"], "Personal", false, nil, false)
	self:Ability("tailsweep"):WarningSign(icon.tailSweep, 1)
end

function module:FireNova()
	self:Ability("firenova"):IntervalBar(L["bar_fireNova"], timer.fireNovaCd[1], timer.fireNovaCd[2], icon.fireNova, true, color.fireNovaCd)
end

function module:ParryYou()
	self:Ability("parry"):WarningSign(icon.parry, 0.7)
	self:Ability("parry"):Message(L["msg_parryYou"], "Personal", false, nil, false)
	self:Ability("parry"):Sound("Info")
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	engaged = keep("engaged", engaged)
	adrenalineCount = keep("adrenalineCount", adrenalineCount)
	adrenalinePlayers = keep("adrenalinePlayers", adrenalinePlayers)
	lastBlaze = keep("lastBlaze", lastBlaze, "time")
	blazeStacks = keep("blazeStacks", blazeStacks)
	blazeBarText = keep("blazeBarText", blazeBarText, "text")
end)
