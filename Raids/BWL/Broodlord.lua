
local module, L = BigWigs:ModuleDeclaration("Broodlord Lashlayer", "Blackwing Lair")

module.revision = 30141
module.enabletrigger = module.translatedName
module.toggleoptions = {"ms", "bw", "knock", "serrated", "drawareas", -1, "targeticon", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	ms = "bar message sound countdown me",
	bw = "bar countdown",
	knock = "bar countdown",
	serrated = "bar",
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Broodlord",
	
	ms_cmd = "ms",
	ms_name = "Mortal Strike Alert",
	ms_desc = "Warn for Mortal Strike",

	bw_cmd = "bw",
	bw_name = "Blast Wave Alert",
	bw_desc = "Warn for Blast Wave",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Blast Wave range (20 yd) around Broodlord while it can come. Needs the DucielPerf DLL; does nothing without it.",
	
	knock_cmd = "knock",
	knock_name = "Knock Away Alert",
	knock_desc = "Warn for Knock Away",
	
	serrated_cmd = "serrated",
	serrated_name = "Serrated Wound Duration",
	serrated_desc = "Show a bar for the debuff duration of Serrated Wound (click to target victim)",
	
	targeticon_cmd = "targeticon",
	targeticon_name = "Skull Icon on Bloodlord's Target",
	targeticon_desc = "Put a Skull Raid Icon on Bloodlord's Target",
	
	
	trigger_engage = "None of your kind should be here! You've doomed only yourselves!",
	
	trigger_msEvade = "Broodlord Lashlayer's Mortal Strike was", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	msg_msEvade = "Mortal Strike was Dodged!",
	
	trigger_msYou = "You are afflicted by Mortal Strike.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_msOther = "^(.+) is afflicted by Mortal Strike.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_msFade = "Mortal Strike fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_msCd = "Mortal Strike CD",
	bar_msSoon = "Mortal Strike Soon...",
	bar_msDur = " Mortal Strike",
	msg_ms = " Mortal Strike",
	
	trigger_bw = "Broodlord Lashlayer's Blast Wave", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_bwCd = "Blast Wave CD",
	bar_bwSoon = "Blast Wave Soon...",
	
	trigger_knock = "Broodlord Lashlayer's Knock Away", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_knockCd = "Knock Away CD",
	bar_knockSoon = "Knock Away Soon...",
	
	trigger_serratedYou = "You are afflicted by Serrated Wound", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_serratedOther = "^(.+) is afflicted by Serrated Wound", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_serratedFade = "Serrated Wound fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_serratedDur = ">%s< bleeding",
	-- his cast line: hits, and also the dodged / parried / missed ones that leave no debuff.
	-- Ticks ("X suffers ... from Broodlord Lashlayer's Serrated Wound") don't start with his name.
	trigger_serratedCast = "^Broodlord Lashlayer's Serrated Wound", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_serratedCd = "Serrated Wound CD",
} end )

local timer = {
	msFirstCd = 25, -- BWL Chronicle logs (Nov 2026, 10 pulls): 24.9-25.1 s after the pull; was 30 (one Sept log saw 32.61 s)
	msCd = 20,--cd supposed to be {20,30}, saw 26, 27
	msSoon = 10,
	msDur = 5,
	
	bwCd = 20,--first is 20, next are 20 minimum
	bwSoon = 15,--20+15=35, saw 29, 25, 31, supposed to be {20,35}
	
	knockFirstCd = 20,
	knockFirstSoon = 5,
	knockCd = 12,--first is 20-25, next are 12,25
	knockSoon = 13,
	
	serratedDur = 10,
	-- Serrated Wound (52754): BWL Chronicle logs (Nov-Dec 2026, 6 pulls) first 20.4-24.8 s after
	-- the pull, then 20.3-22.8 s apart; lebron fork (10 pulls): first 18.8-23.2, then 20.3-24.9
	serratedFirstCd = {20,25},
	serratedCd = {20,25},
}
local icon = {
	ms = "Ability_Warrior_SavageBlow",
	bw = "Spell_Holy_Excorcism_02",
	knock = "INV_Gauntlets_05",
	serrated = "Ability_Rogue_Rupture",
}
local color = {
	msCd = "Black",
	msSoon = "Black",
	msDur = "Magenta",
	
	bwCd = "Orange",
	bwSoon = "Red",
	
	knockCd = "Cyan",
	knockSoon = "Blue",
	serrated = "Yellow",
	serratedCd = "White",
}
local syncName = {
	ms = "BroodlordMs"..module.revision,
	msFade = "BroodlordMsFade"..module.revision,
	bw = "BroodlordBlastWave"..module.revision,
	knock = "BroodlordKnockAway"..module.revision,
	serrated = "BroodlordSerrated"..module.revision,
	serratedFade = "BroodlordSerratedFade"..module.revision,
	serratedCast = "BroodlordSerratedCast"..module.revision,
}

module:RegisterYellEngage(L["trigger_engage"])

local lastSerrated = 0

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_msYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_msOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_msOther
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_msFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_msFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_msFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_bw, trigger_knock, trigger_msEvade
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_bw, trigger_knock, trigger_msEvade
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_bw, trigger_knock, trigger_msEvade
	
	
	self:ThrottleSync(3, syncName.ms)
	self:ThrottleSync(3, syncName.msFade)
	self:ThrottleSync(3, syncName.bw)
	self:ThrottleSync(3, syncName.knock)
	self:ThrottleSync(3, syncName.serrated)
	self:ThrottleSync(3, syncName.serratedFade)
	self:ThrottleSync(5, syncName.serratedCast)
end

-- Blast Wave (23331) is instant, so it is drawn while it can come: logs show the
-- first at exactly 20 s, then 21-35 s apart. Spell.dbc radius 20 yd.
local bwArea = { shape = "circle", radius = 20, r = 1, g = 0.4, b = 0, fill = 0.15, edge = 0.9 }

function module:BlastWaveArea(duration)
	self:DrawArea("blastWave", module.translatedName, bwArea, duration)
end

function module:OnEngage()
	if self.db.profile.bw then
		-- 3 s before the first wave until 2 s after it is due
		self:ScheduleEvent("BroodlordBlastWaveArea", self.BlastWaveArea, timer.bwCd - 3, self, 5)
	end

	if self.db.profile.ms then
		self:Ability("ms"):Bar(L["bar_msCd"], timer.msFirstCd, icon.ms, true, color.msCd)
		self:Ability("ms"):Countdown(L["bar_msCd"], timer.msFirstCd)
	end
	
	if self.db.profile.bw then
		self:Ability("bw"):Bar(L["bar_bwCd"], timer.bwCd, icon.bw, true, color.bwCd)
		self:Ability("bw"):Countdown(L["bar_bwCd"], timer.bwCd)
	end
	
	if self.db.profile.knock then
		self:Ability("knock"):Bar(L["bar_knockCd"], timer.knockFirstCd, icon.knock, true, color.knockCd)
		self:Ability("knock"):Countdown(L["bar_knockCd"], timer.knockFirstCd)
		self:Ability("knock"):DelayedBar(timer.knockFirstCd, L["bar_knockSoon"], timer.knockFirstSoon, icon.knock, true, color.knockSoon)
	end

	lastSerrated = 0
	if self.db.profile.serrated then
		self:Ability("serrated"):IntervalBar(L["bar_serratedCd"], timer.serratedFirstCd[1], timer.serratedFirstCd[2], icon.serrated, true, color.serratedCd)
	end
	
	if self.db.profile.targeticon then
		self:WatchCreature("boss", "Broodlord Lashlayer", { target = "BroodlordTarget" })
	end
end

function module:BroodlordTarget(boss)
	-- only mark when Skull isn't already there (each SetRaidTarget fires RAID_TARGET_UPDATE for
	-- every raider's addons)
	if boss.targetUnit and (IsRaidLeader() or IsRaidOfficer()) and GetRaidTargetIndex(boss.targetUnit) ~= 8 then
		SetRaidTarget(boss.targetUnit, 8)
	end
end

function module:Event(msg)
	if msg == L["trigger_msYou"] then
		self:Sync(syncName.ms .. " "..UnitName("player"))
	
	elseif string.find(msg, L["trigger_msOther"]) then
		local _,_,msPerson, _ = string.find(msg, L["trigger_msOther"])
		self:Sync(syncName.ms .. " "..msPerson)
	
	elseif string.find(msg, L["trigger_msFade"]) then
		local _,_,msFadePerson, _ = string.find(msg, L["trigger_msFade"])
		if msFadePerson == "you" then msFadePerson = UnitName("Player") end
		self:Sync(syncName.msFade .. " "..msFadePerson)
		
	elseif string.find(msg, L["trigger_msEvade"]) then
		self:Sync(syncName.ms .. " ".."msEvade")
	

	elseif string.find(msg, L["trigger_bw"]) then
		self:Sync(syncName.bw)
		
	elseif string.find(msg, L["trigger_knock"]) then
		self:Sync(syncName.knock)

	elseif string.find(msg, L["trigger_serratedCast"]) then
		self:Sync(syncName.serratedCast)
		
	elseif string.find(msg, L["trigger_serratedYou"]) then
		self:Sync(syncName.serrated .. " "..UnitName("player"))
		
	elseif string.find(msg, L["trigger_serratedOther"]) then
		local _,_,serratedPerson = string.find(msg, L["trigger_serratedOther"])
		if serratedPerson then
			self:Sync(syncName.serrated .. " "..serratedPerson)
		end
		
	elseif string.find(msg, L["trigger_serratedFade"]) then
		local _,_,serratedFadePerson = string.find(msg, L["trigger_serratedFade"])
		if serratedFadePerson then
			if serratedFadePerson == "you" then serratedFadePerson = UnitName("Player") end
			self:Sync(syncName.serratedFade .. " "..serratedFadePerson)
		end
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.ms and rest and self.db.profile.ms then
		self:Ms(rest)
	elseif sync == syncName.msFade and rest and self.db.profile.ms then
		self:MsFade(rest)
	
	elseif sync == syncName.bw and self.db.profile.bw then
		self:BW()
		
	elseif sync == syncName.knock and self.db.profile.knock then
		self:Knock()
		
	elseif sync == syncName.serrated and rest and self.db.profile.serrated then
		self:Serrated(rest)
	elseif sync == syncName.serratedFade and rest and self.db.profile.serrated then
		self:SerratedFade(rest)
	elseif sync == syncName.serratedCast and self.db.profile.serrated then
		self:SerratedCast()
	end
end


function module:Ms(rest)
	self:CancelDelayedBar(L["bar_msSoon"])
	self:RemoveBar(L["bar_msSoon"])
	self:RemoveBar(L["bar_msCd"])
	
	if rest ~= "msEvade" then
		self:Ability("ms"):ClickBar(rest..L["bar_msDur"], timer.msDur, icon.ms, rest, nil, true, color.msDur)
		self:KeepDebuffBar("Mortal Strike", rest, rest..L["bar_msDur"], timer.msDur)
		self:Ability("ms", rest):Message(rest..L["msg_ms"], "Urgent", false, nil, false)
	
		self:Ability("ms"):DelayedBar(timer.msDur, L["bar_msCd"], timer.msCd, icon.ms, true, color.msCd)
		self:Ability("ms", rest):Countdown(L["bar_msCd"], timer.msDur + timer.msCd)
		self:Ability("ms"):DelayedBar(timer.msDur + timer.msCd, L["bar_msSoon"], timer.msSoon, icon.ms, true, color.msSoon)
	else
		self:Ability("ms"):Message(L["msg_msEvade"], "Urgent", false, nil, false)
	
		self:Ability("ms"):Bar(L["bar_msCd"], timer.msDur + timer.msCd, icon.ms, true, color.msCd)
		self:Ability("ms", rest):Countdown(L["bar_msCd"], timer.msDur + timer.msCd)
		self:Ability("ms"):DelayedBar(timer.msDur + timer.msCd, L["bar_msSoon"], timer.msSoon, icon.ms, true, color.msSoon)
	end
end

function module:MsFade(rest)
	self:RemoveBar(rest..L["bar_msDur"])
end

function module:BW()
	self:CancelDelayedBar(L["bar_bwSoon"])
	self:RemoveBar(L["bar_bwSoon"])
	
	self:Ability("bw"):Bar(L["bar_bwCd"], timer.bwCd, icon.bw, true, color.bwCd)
	self:Ability("bw"):Countdown(L["bar_bwCd"], timer.bwCd)
	self:Ability("bw"):DelayedBar(timer.bwCd, L["bar_bwSoon"], timer.bwSoon, icon.bw, true, color.bwSoon)

	-- gone with the wave; back for the next "soon" window
	self:CancelScheduledEvent("BroodlordBlastWaveArea")
	self:RemoveArea("blastWave")
	self:ScheduleEvent("BroodlordBlastWaveArea", self.BlastWaveArea, timer.bwCd, self, timer.bwSoon + 1)
end

function module:Knock()
	self:CancelDelayedBar(L["bar_knockSoon"])
	self:RemoveBar(L["bar_knockSoon"])
	
	self:Ability("knock"):Bar(L["bar_knockCd"], timer.knockCd, icon.knock, true, color.knockCd)
	self:Ability("knock"):Countdown(L["bar_knockCd"], timer.knockCd)
	self:Ability("knock"):DelayedBar(timer.knockCd, L["bar_knockSoon"], timer.knockSoon, icon.knock, true, color.knockSoon)
end

function module:Serrated(rest)
	self:Ability("serrated"):ClickBar(string.format(L["bar_serratedDur"],rest), timer.serratedDur, icon.serrated, rest, nil, true, color.serrated)
	self:KeepDebuffBar("Serrated Wound", rest, string.format(L["bar_serratedDur"],rest), timer.serratedDur)
	self:SerratedCast() -- the debuff lands with the cast
end

-- the cooldown restarts once per cast, from the cast line or the debuff, whichever comes first
function module:SerratedCast()
	local now = GetTime()
	if now - lastSerrated < 5 then return end
	lastSerrated = now
	self:RemoveBar(L["bar_serratedCd"])
	self:Ability("serrated"):IntervalBar(L["bar_serratedCd"], timer.serratedCd[1], timer.serratedCd[2], icon.serrated, true, color.serratedCd)
end

function module:SerratedFade(rest)
	self:RemoveBar(string.format(L["bar_serratedDur"],rest))
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	lastSerrated = keep("lastSerrated", lastSerrated, "time")
end)
