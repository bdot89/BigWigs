
local module, L = BigWigs:ModuleDeclaration("Clawlord Howlfang", "Karazhan")

module.revision = 30037
module.enabletrigger = module.translatedName
module.toggleoptions = {"terrifyingpresence", "swap", "dpsstacks", "curse", "enrage", "drawareas", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	terrifyingpresence = "bar",
	swap = "message sound me for:taunt",
	dpsstacks = "bar message sound sign countdown",
	curse = "bar message sound sign countdown for:curse",
	enrage = "message sound sign",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Tower of Karazhan"],
	AceLibrary("Babble-Zone-2.2")["Tower of Karazhan"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "ClawlordHowlfang",

	terrifyingpresence_cmd = "terrifyingpresence",
	terrifyingpresence_name = "Terrifying Presence Alert",
	terrifyingpresence_desc = "Warn for Terrifying Presence",

	curse_cmd = "curse",
	curse_name = "Curse Alert",
	curse_desc = "Warn for Curse",
	
	enrage_cmd = "enrage",
	enrage_name = "Enrage Alert",
	enrage_desc = "Warns for Enrage",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Terrifying Presence range (10 yd) around Howlfang for the whole fight. Needs the DucielPerf DLL; does nothing without it.",



	trigger_terrifyingPresenceSelf = "You are afflicted by Terrifying Presence %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	--trigger_terrifyingPresence = "^(.+) is afflicted by Terrifying Presence %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	bar_terrifyingPresence = "% reduced",
	
	trigger_curse = "afflicted by Shadowbane Curse.",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	msg_curse = "Shadowbane Curse, Decurse!",
	bar_curseCd = "Shadowbane Curse CD",

	swap_cmd = "swap",
	swap_name = "Tank Swap Alert",
	swap_desc = "Alert when the tank Howlfang is hitting has enough Terrifying Presence stacks to need a taunt swap",

	--OctoWoW: the stack count goes to 50, +1 a second within 10 yd, -5% armor each (no armor
		--left at 20)
	trigger_terrifyingPresenceOther = "^(.+) is afflicted by Terrifying Presence %((%d+)%)",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	msg_swap = "%s has %d stacks (armor -%d%%) - TAUNT SWAP!",

	dpsstacks_cmd = "dpsstacks",
	dpsstacks_name = "DPS Stack Reset Alert",
	dpsstacks_desc = "Alert you (when attacking Howlfang without tanking him) to step out and drop your Terrifying Presence stacks",

	--OctoWoW: every stack takes a flat 3-3.5 damage off each physical hit. White hits of
		--130-190 are at ~50% by 20 stacks and near zero by 35; two-hand hits of 450+ lose
		--only ~30% at the 50 cap. The debuff drops 10 sec after the last stack.
	trigger_terrifyingPresenceFadeSelf = "Terrifying Presence fades from you.",--CHAT_MSG_SPELL_AURA_GONE_SELF
	msg_dpsStacks = "%d stacks on you - step 10+ yd away for 10 sec to reset!",
	warn_dpsStacks = "RESET STACKS",
	bar_dpsStacks = "Your stacks drop (stay out)",
	msg_dpsStacksGone = "Stacks gone - back in!",

	--OctoWoW spell 57082, at 30% health: +35% attack speed for 2 min
	trigger_bloodfrenzy = "Clawlord Howlfang gains Bloodfrenzy.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	msg_enrageSoon = "Howlfang near 30% - Bloodfrenzy soon!",

	msg_enrage = "Bloodfrenzy - Howlfang attacks 35% faster!",
	
	trigger_engage = "So it was you I smelled! Such a foul taint.",--CHAT_MSG_MONSTER_YELL
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "ClawlordHowlfang",

    terrifyingpresence_cmd = "terrifyingpresence",
    terrifyingpresence_name = "恐怖气场警报",
    terrifyingpresence_desc = "恐怖气场出现时进行警告",

    curse_cmd = "curse",
    curse_name = "诅咒警报",
    curse_desc = "诅咒出现时进行警告",
    
    enrage_cmd = "enrage",
    enrage_name = "激怒警报",
    enrage_desc = "激怒出现时进行警告",
    


    trigger_terrifyingPresenceSelf = "You are afflicted by Terrifying Presence %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    --trigger_terrifyingPresence = "^(.+) is afflicted by Terrifying Presence %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
    bar_terrifyingPresence = "% 减益效果",
    
    trigger_curse = "afflicted by Shadowbane Curse.",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    msg_curse = "影刃诅咒，快驱散！",
    
    msg_enrage = "激怒！",
    
    trigger_engage = "So it was you I smelled! Such a foul taint.",--CHAT_MSG_MONSTER_YELL
} end )
local timer = {
	terrifyingPresence = 10,
	--OctoWoW: first 49.8-50.1 sec into the fight whatever his health, the next 48 later
	curseFirstCd = 50,
	curseCd = 48,
}
local swapAt = 13 --stacks on the current tank at the first swap call
local swapRepeat = 3 --and again every this many stacks until someone takes him
local bossName = "Clawlord Howlfang"
local enrageSoon = nil
local tpBars = {} --player -> the text of their Terrifying Presence bar
local dpsAt = 20 --own stacks at which a damage dealer is told to step out
local dpsRepeat = 5 --seconds between repeats while still stacking
local dpsLastAlert = 0
local dpsWarned = nil
local icon = {
	terrifyingPresence = "Spell_Shadow_VampiricAura",
	curse = "Spell_Shadow_GatherShadows",
	enrage = "Spell_Shadow_UnholyFrenzy",
}
local color = {
	terrifyingPresence = "White",
	curse = "Black",
	dpsStacks = "Red",
}
local syncName = {
	terrifyingPresence2 = "ClawlordHowlfangTerrifyingPresence2"..module.revision,
	curse = "ClawlordHowlfangCurse"..module.revision,
	enrage = "ClawlordHowlfangEnrage"..module.revision,
	enrageSoon = "ClawlordHowlfangEnrageSoon"..module.revision,
}

--who Howlfang is attacking, read from the first raid member that targets him
local function BossTargetName()
	if BigWigs:IsMob(UnitName("target"), bossName) then
		return UnitName("targettarget")
	end
	for i = 1, GetNumRaidMembers() do
		if BigWigs:IsMob(UnitName("raid"..i.."target"), bossName) then
			return UnitName("raid"..i.."targettarget")
		end
	end
end

--module:RegisterYellEngage(L["trigger_engage"])

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_terrifyingPresenceSelf, trigger_curse
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--trigger_terrifyingPresence, trigger_curse
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_terrifyingPresence, trigger_curse
	
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")--trigger_engage
	
	self:ThrottleSync(0.5, syncName.terrifyingPresence2)
	self:ThrottleSync(10, syncName.curse)
	self:ThrottleSync(10, syncName.enrage)

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event")--trigger_bloodfrenzy
	self:RegisterEvent("UNIT_HEALTH")--enrageSoon
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_terrifyingPresenceFadeSelf
	self:ThrottleSync(30, syncName.enrageSoon)
end

--my own stacks while I attack Howlfang without tanking him
function module:MyStacks(qty)
	if not qty or qty < dpsAt or not self.db.profile.dpsstacks then return end

	dpsWarned = true
	--a stack lands every second while in range, so this bar only runs down once I am out
	self:Ability("dpsstacks"):Bar(L["bar_dpsStacks"], timer.terrifyingPresence, icon.terrifyingPresence, true, color.dpsStacks)
	self:Ability("dpsstacks"):Countdown(L["bar_dpsStacks"], timer.terrifyingPresence)

	local now = GetTime()
	if now - dpsLastAlert >= dpsRepeat then
		dpsLastAlert = now
		self:Ability("dpsstacks"):Message(string.format(L["msg_dpsStacks"], qty), "Personal", true, nil, false)
		self:Ability("dpsstacks"):WarningSign(icon.terrifyingPresence, 3, true, L["warn_dpsStacks"])
		self:Ability("dpsstacks"):Sound("Alert")
	end
end

function module:MyStacksGone()
	self:RemoveBar(L["bar_dpsStacks"])
	if dpsWarned then
		dpsWarned = nil
		if self.db.profile.dpsstacks then -- (it can be turned off during the fight)
			self:Ability("dpsstacks"):Message(L["msg_dpsStacksGone"], "Positive", true, nil, false)
			self:Ability("dpsstacks"):Sound("Info")
		end
	end
end

-- Terrifying Presence (57083): pulsed every second on everyone within 10 yd
-- (Spell.dbc; in the logs 99% of the debuffed players stood within 10 yd of him),
-- so drawn around him for the whole fight.
local presenceArea = { shape = "circle", radius = 10, r = 0.6, g = 0.1, b = 0.6, fill = 0.12, edge = 0.9 }

function module:OnEngage()
	enrageSoon = nil
	dpsLastAlert = 0
	dpsWarned = nil
	-- kept: drawn again whenever it is missing (not found yet, or lost to a scan)
	self:KeepArea("terrifyingPresence", module.translatedName, presenceArea)
	if self.db.profile.curse then
		self:Ability("curse"):Bar(L["bar_curseCd"], timer.curseFirstCd, icon.curse, true, color.curse)
		self:Ability("curse"):Countdown(L["bar_curseCd"], timer.curseFirstCd)
	end
end

function module:UNIT_HEALTH(msg)
	if enrageSoon or not BigWigs:IsMob(UnitName(msg), bossName) then return end

	local healthMax = UnitHealthMax(msg)
	if not healthMax or healthMax == 0 then return end

	local healthPct = UnitHealth(msg) * 100 / healthMax
	if healthPct <= 36 then
		enrageSoon = true
		if healthPct > 30 then
			self:Sync(syncName.enrageSoon)
		end
	end
end

function module:OnDisengage()
end

function module:CHAT_MSG_MONSTER_YELL(msg, sender)
	if msg == L["trigger_engage"] then
		module:SendEngageSync()
	end
	-- ("My pack shall tear you apart, bone by bone!" is said at 50% health, not at the Bloodfrenzy)
end

function module:Event(msg)
	if string.find(msg, L["trigger_terrifyingPresenceSelf"]) then
		local _,_, tpQty, _ = string.find(msg, L["trigger_terrifyingPresenceSelf"])
		if UnitName("target") ~= nil and UnitName("targettarget") ~= nil then
			if BigWigs:IsMob(UnitName("target"), "Clawlord Howlfang") and UnitName("targettarget") == UnitName("Player") then
				local tpPlayerAndQty = UnitName("Player") .. " " .. tpQty
				self:Sync(syncName.terrifyingPresence2 .. " " .. tpPlayerAndQty)
			elseif BigWigs:IsMob(UnitName("target"), "Clawlord Howlfang") then
				--attacking him without tanking him: my own damage is what the stacks cost
				self:MyStacks(tonumber(tpQty))
			end
		end

	elseif msg == L["trigger_terrifyingPresenceFadeSelf"] then
		self:MyStacksGone()
		
	elseif string.find(msg, L["trigger_curse"]) then
		self:Sync(syncName.curse)

	elseif msg == L["trigger_bloodfrenzy"] then
		self:Sync(syncName.enrage)

	elseif string.find(msg, "Terrifying Presence", 1, true) then
		--someone else's stacks: only the tank's matter, and the tank may not run BigWigs
		local _,_, tpPlayer, tpQty = string.find(msg, L["trigger_terrifyingPresenceOther"])
		if tpPlayer and tpPlayer == BossTargetName() then
			self:Sync(syncName.terrifyingPresence2 .. " " .. tpPlayer .. " " .. tpQty)
		end
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	-- the stack bar and the tank swap call are separate options: either one needs the sync
	if sync == syncName.terrifyingPresence2 and rest and (self.db.profile.terrifyingpresence or self.db.profile.swap) then
		self:TerrifyingPresence(rest)
	elseif sync == syncName.curse and self.db.profile.curse then
		self:Curse()
	elseif sync == syncName.enrage and self.db.profile.enrage then
		self:Enrage()
	elseif sync == syncName.enrageSoon and self.db.profile.enrage then
		enrageSoon = true
		self:Ability("enrage"):Message(L["msg_enrageSoon"], "Attention", false, nil, false)
	end
end


function module:TerrifyingPresence(rest)

	local tpPlayer = strsub(rest,0,strfind(rest," ") - 1)
	local tpQty = tonumber(strsub(rest,strfind(rest," "),strlen(rest)))
	local currentReduction = tpQty * 5
	
	if tpBars[tpPlayer] then
		self:RemoveBar(tpBars[tpPlayer])
		tpBars[tpPlayer] = nil
	end

	if self.db.profile.terrifyingpresence then
		tpBars[tpPlayer] = tpPlayer.." "..currentReduction..L["bar_terrifyingPresence"]
		self:Ability("terrifyingpresence"):DebuffBar("Terrifying Presence", tpPlayer, tpBars[tpPlayer], timer.terrifyingPresence, icon.terrifyingPresence, true, color.terrifyingPresence)
	end

	if self.db.profile.swap and tpQty >= swapAt and math.mod(tpQty - swapAt, swapRepeat) == 0 then
		local armor = currentReduction
		if armor > 100 then armor = 100 end
		self:Ability("swap", tpPlayer, "taunt"):Say("taunt"):Message(string.format(L["msg_swap"], tpPlayer, tpQty, armor), "Urgent", false, nil, false)
		self:Ability("swap", tpPlayer, "taunt"):Say("taunt"):Sound("Alarm")
	end
end

function module:Curse()
	self:Ability("curse"):Bar(L["bar_curseCd"], timer.curseCd, icon.curse, true, color.curse)
	self:Ability("curse"):Countdown(L["bar_curseCd"], timer.curseCd)
	self:Ability("curse", nil, "curse"):Say("dispel"):Message(L["msg_curse"], "Urgent", false, nil, false)

	self:Ability("curse", nil, "curse"):WarningSign(icon.curse, 0.7)
end

function module:Enrage()
	self:Ability("enrage"):Message(L["msg_enrage"], "Attention", false, nil, false)
	self:Ability("enrage"):WarningSign(icon.enrage, 0.7)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	enrageSoon = keep("enrageSoon", enrageSoon)
	tpBars = keep("tpBars", tpBars, "text")
	dpsLastAlert = keep("dpsLastAlert", dpsLastAlert, "mine")
	dpsWarned = keep("dpsWarned", dpsWarned, "mine")
end)
