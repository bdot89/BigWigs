
local module, L = BigWigs:ModuleDeclaration("Gluth", "Naxxramas")

module.revision = 30072
module.enabletrigger = module.translatedName
module.toggleoptions = {"frenzy", "fear", "decimate", "enrage", "zombies", "wound", -1, "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	frenzy = "bar message sound sign countdown for:tranq",
	fear = "bar countdown",
	decimate = "bar message sound countdown",
	enrage = "bar message sound sign countdown",
	zombies = "bar countdown",
	wound = "bar",
}

local _, englishClass = UnitClass("player");

module.defaultDB = {
	enrage = false,
	frenzy = englishClass == "HUNTER",
}
module.leaderOn = { frenzy = true }

L:RegisterTranslations("enUS", function() return {
	cmd = "Gluth",

	fear_cmd = "fear",
	fear_name = "Fear Alert",
	fear_desc = "Warn for fear",

	frenzy_cmd = "frenzy",
	frenzy_name = "Frenzy Alert",
	frenzy_desc = "Warn for frenzy",

	enrage_cmd = "enrage",
	enrage_name = "Enrage Timer",
	enrage_desc = "Warn for Enrage",

	decimate_cmd = "decimate",
	decimate_name = "Decimate Alert",
	decimate_desc = "Warn for Decimate",
	
	zombies_cmd = "zombies",
	zombies_name = "Zombie Spawn",
	zombies_desc = "Shows timer for zombies",
	
	wound_cmd = "wound",
	wound_name = "Mortal Wounds Alert",
	wound_desc = "Warn for Mortal Wounds",
	
	
	trigger_frenzyGain = "Gluth gains Frenzy.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_frenzyFade = "Frenzy fades from Gluth.",--CHAT_MSG_SPELL_AURA_GONE_OTHER
	msg_frenzy = "Frenzy - Tranq!",
	bar_frenzyGain = "Frenzy - Tranq!",
	bar_frenzyCD = "Frenzy CD",
	
	trigger_enrage = "Gluth gains Berserk.",--to be confirmed
	msg_enrage60 = "Enrage in 60 seconds",
	msg_enrage10 = "Enrage in 10 seconds",
	msg_enrage = "Enrage!",
	bar_enrage = "Enrage",
		
	trigger_decimate = "Decimate hits",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_decimate5 = "Decimate in 5",
	bar_decimate = "Decimate",
	
	bar_zombies = "Next Zombie - %d",
		
	trigger_fear = "afflicted by Terrifying Roar",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_fearCD = "Fear CD",
	
	trigger_woundYou = "You are afflicted by Mortal Wound %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_woundOther = "^(.+) is afflicted by Mortal Wound %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_woundYouOne = "^You are afflicted by Mortal Wound%.$",--the first one has no number
	trigger_woundOtherOne = "^(.+) is afflicted by Mortal Wound%.$",
	bar_wound = " Wounds",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "Gluth",

	fear_cmd = "fear",
    fear_name = "恐惧警报",
    fear_desc = "恐惧出现时进行警告",

    frenzy_cmd = "frenzy",
    frenzy_name = "疯狂警报",
    frenzy_desc = "疯狂出现时进行警告",

    enrage_cmd = "enrage",
    enrage_name = "狂暴计时器",
    enrage_desc = "狂暴出现时进行警告",

    decimate_cmd = "decimate",
    decimate_name = "屠杀警报",
    decimate_desc = "屠杀出现时进行警告",
    
    zombies_cmd = "zombies",
    zombies_name = "僵尸刷新",
    zombies_desc = "显示僵尸刷新计时器",
    
    wound_cmd = "wound",
    wound_name = "重伤警报",
    wound_desc = "重伤出现时进行警告",
	
	
	trigger_frenzyGain = "格拉斯获得了疯狂的效果。", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_frenzyFade = "疯狂效果从格拉斯身上消失。",--CHAT_MSG_SPELL_AURA_GONE_OTHER
    msg_frenzy = "疯狂 - 使用宁神射击！",
    bar_frenzyGain = "疯狂 - 宁神射击！",
    bar_frenzyCD = "疯狂 CD",
	
	trigger_enrage = "格拉斯获得了狂暴的效果。",--to be confirmed
    msg_enrage60 = "60秒后狂暴",
    msg_enrage10 = "10秒后狂暴",
    msg_enrage = "狂暴！",
    bar_enrage = "狂暴",
		
	trigger_decimate = "残杀击中",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
    msg_decimate5 = "5秒后残杀",
    bar_decimate = "残杀",
	
    bar_zombies = "下一个僵尸 - %d",
		
	trigger_fear = "恐惧怒吼效果的影响",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_fearCD = "恐惧 CD",
	
	trigger_woundYou = "你受到了重伤效果的影响%（(.+)%）。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_woundOther = "^(.+)受到了重伤效果的影响%（(.+)%）。",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_woundYouOne = "^你受到了重伤效果的影响。$",--the first one has no number
	trigger_woundOtherOne = "^(.+)受到了重伤效果的影响。$",
    bar_wound = " 重伤",
} end )
local timer = {
	decimate = 105,
	zombie = 6,
	enrage = 330,
	firstfear = 20,
	fear = 20,
	frenzy = 10,
	wound = 15,
}
local icon = {
	zombie = "Ability_Seal",
	enrage = "Spell_Shadow_UnholyFrenzy",
	fear = "Spell_Shadow_PsychicScream",
	decimate = "INV_Shield_01",
	tranquil = "Spell_Nature_Drowsy",
	frenzy = "Ability_Druid_ChallangingRoar",
	wound = "ability_criticalstrike",
}
local color = {
	zombie = "Green",
	enrage = "Cyan",
	fear = "Blue",
	decimate = "Black",
	frenzyGain = "Red",
	frenzyCd = "White",
	wound = "Magenta",
}
local syncName = {
	frenzy = "GluthFrenzyStart"..module.revision,
	frenzyOver = "GluthFrenzyEnd"..module.revision,
	
	enrage = "GluthEnrage"..module.revision,
	decimate = "GluthDecimate"..module.revision,
	fear = "GluthFear"..module.revision,
	wound = "GluthWound"..module.revision,
}

local lastFrenzy = 0

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_frenzyGain
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_frenzyFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_decimate, trigger_fear
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_decimate
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_decimate
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_fear, trigger_woundOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_fear, trigger_woundOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_fear, trigger_woundYou
	
	
	self:ThrottleSync(5, syncName.frenzy)
	self:ThrottleSync(1, syncName.frenzyOver)
	self:ThrottleSync(5, syncName.enrage)
	self:ThrottleSync(5, syncName.decimate)
	self:ThrottleSync(5, syncName.fear)
	self:ThrottleSync(3, syncName.wound)
end

function module:OnSetup()
	self.zomnum = 1
	lastFrenzy = 0
end

function module:OnEngage()
	if self:IsOn("frenzy") then
		self:Ability("frenzy"):Bar(L["bar_frenzyCD"], timer.frenzy, icon.frenzy, true, color.frenzyCd)
		self:Ability("frenzy"):Countdown(L["bar_frenzyCD"], timer.frenzy)
	end
	
	if self.db.profile.enrage then
		self:Ability("enrage"):Bar(L["bar_enrage"], timer.enrage, icon.enrage, true, color.enrage)
		self:Ability("enrage"):Countdown(L["bar_enrage"], timer.enrage)
		self:Ability("enrage"):DelayedMessage(timer.enrage - 60, L["msg_enrage60"], "Important", false, nil, false)
		self:Ability("enrage"):DelayedMessage(timer.enrage - 10, L["msg_enrage10"], "Important", false, nil, false)
	end
	
	if self.db.profile.decimate then
		self:Ability("decimate"):Bar(L["bar_decimate"], timer.decimate, icon.decimate, true, color.decimate)
		self:Ability("decimate"):Countdown(L["bar_decimate"], timer.decimate)
		self:Ability("decimate"):DelayedMessage(timer.decimate - 5, L["msg_decimate5"], "Urgent", false, nil, false)
	end
	
	if self.db.profile.fear then
		self:Ability("fear"):Bar(L["bar_fearCD"], timer.firstfear, icon.fear, true, color.fear)
		self:Ability("fear"):Countdown(L["bar_fearCD"], timer.firstfear)
	end
	
	if self.db.profile.zombies then
		self.zomnum = 1
		self:Ability("zombies"):Bar(string.format(L["bar_zombies"],self.zomnum), timer.zombie, icon.zombie, true, color.zombie)
		self:Ability("zombies"):Countdown(string.format(L["bar_zombies"],self.zomnum), timer.zombie)
		self.zomnum = self.zomnum + 1
		self:Zombie()
	end
end

function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_frenzyGain"] then
		self:Sync(syncName.frenzy)
	
	elseif msg == L["trigger_frenzyFade"] then
		self:Sync(syncName.frenzyOver)
	
	elseif msg == L["trigger_enrage"] then
		self:Sync(syncName.enrage)
	
	elseif string.find(msg, L["trigger_decimate"]) then
		self:Sync(syncName.decimate)
	
	elseif string.find(msg, L["trigger_fear"]) then
		self:Sync(syncName.fear)
		
	elseif string.find(msg, L["trigger_woundYou"]) then
		local _,_,woundQty,_ = string.find(msg, L["trigger_woundYou"])
		local woundPlayer = UnitName("Player")
		local woundPlayerAndWoundQty = woundPlayer .. " " .. woundQty
		self:Sync(syncName.wound.." "..woundPlayerAndWoundQty)
		
	elseif string.find(msg, L["trigger_woundOther"]) then
		local _,_,woundPlayer,woundQty = string.find(msg, L["trigger_woundOther"])
		local woundPlayerAndWoundQty = woundPlayer .. " " .. woundQty
		self:Sync(syncName.wound.." "..woundPlayerAndWoundQty)

	elseif string.find(msg, L["trigger_woundYouOne"]) then
		self:Sync(syncName.wound.." "..UnitName("Player").." 1")

	elseif string.find(msg, L["trigger_woundOtherOne"]) then
		local _,_,woundPlayer = string.find(msg, L["trigger_woundOtherOne"])
		self:Sync(syncName.wound.." "..woundPlayer.." 1")
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.frenzy and self:IsOn("frenzy") then
		self:Frenzy()
	elseif sync == syncName.frenzyOver and self:IsOn("frenzy") then
		self:FrenzyOver()
	elseif sync == syncName.enrage and self.db.profile.enrage then
		self:Enrage()
	elseif sync == syncName.decimate then
		self:Decimate()
	elseif sync == syncName.fear and self.db.profile.fear then
		self:Fear()
	elseif sync == syncName.wound and rest and self.db.profile.wound then
		self:Wound(rest)
	end
end


function module:Frenzy()
	self:Ability("frenzy"):Message(L["msg_frenzy"], "Attention", false, nil, false)
	self:Ability("frenzy"):Sound("Alert")
	self:Ability("frenzy"):Bar(L["bar_frenzyGain"], timer.frenzy, icon.frenzy, true, color.frenzyGain)
	lastFrenzy = GetTime()
	
	self:AbilityFor("frenzy", nil, "tranq"):WarningSign(icon.tranquil, timer.frenzy)
end

function module:FrenzyOver()
	self:RemoveBar(L["bar_frenzyGain"])
	self:RemoveWarningSign(icon.tranquil)
	
	if lastFrenzy ~= 0 then
		local NextTime = (lastFrenzy + timer.frenzy) - GetTime()
		self:Ability("frenzy"):Bar(L["bar_frenzyCD"], NextTime, icon.frenzy, true, color.frenzyCd)
		self:Ability("frenzy"):Countdown(L["bar_frenzyCD"], NextTime)
	end
end

function module:Enrage()
	self:RemoveBar(L["bar_enrage"])
	self:CancelDelayedMessage(L["msg_enrage60"])
	self:CancelDelayedMessage(L["msg_enrage10"])
	
	self:Ability("enrage"):Message(L["msg_enrage"], "Important", false, nil, false)
	self:Ability("enrage"):WarningSign(icon.enrage, 0.7)
	self:Ability("enrage"):Sound("Info")
end

function module:Decimate()
	if self.db.profile.decimate then
		self:RemoveBar(L["bar_decimate"])
		self:Ability("decimate"):Bar(L["bar_decimate"], timer.decimate, icon.decimate, true, color.decimate)
		self:Ability("decimate"):Countdown(L["bar_decimate"], timer.decimate)
		self:Ability("decimate"):DelayedMessage(timer.decimate - 5, L["msg_decimate5"], "Urgent", false, nil, false)
		self:Ability("decimate"):Sound("Beware")
	end
	
	if self.db.profile.zombies then
		self.zomnum = 1
		self:Ability("zombies"):Bar(string.format(L["bar_zombies"],self.zomnum), timer.zombie, icon.zombie, true, color.zombie)
		self:Ability("zombies"):Countdown(string.format(L["bar_zombies"],self.zomnum), timer.zombie)
		self.zomnum = self.zomnum + 1
		self:Zombie()
	end
end

function module:Fear()
	self:Ability("fear"):Bar(L["bar_fearCD"], timer.fear, icon.fear, true, color.fear)
	self:Ability("fear"):Countdown(L["bar_fearCD"], timer.fear)
end

function module:Zombies()
	self:Ability("zombies"):Bar(string.format(L["bar_zombies"],self.zomnum), timer.zombie, icon.zombie, true, color.zombie)
	self:Ability("zombies"):Countdown(string.format(L["bar_zombies"],self.zomnum), timer.zombie)

	if self.zomnum <= 10 then
		self.zomnum = self.zomnum + 1
	elseif self.zomnum > 10 then
		self:CancelScheduledEvent("Zombies")
		self:RemoveBar(string.format(L["bar_zombies"], self.zomnum ))
		self.zomnum = 1
	end
end

function module:Zombie()
	self:ScheduleRepeatingEvent("Zombies", self.Zombies, timer.zombie, self)
end

function module:Wound(rest)
	-- the stack count is the last word: the name may contain spaces (pets)
	local _, _, woundPlayer, woundQty = string.find(rest, "^(.+) (%d+)$")
	if not woundPlayer then
		return
	end

	-- one bar per player, whatever the stack count
	for i = 1, 10 do
		self:RemoveBar(woundPlayer.." "..i..L["bar_wound"])
	end

	self:Ability("wound"):DebuffBar("Mortal Wound", woundPlayer, woundPlayer.." "..woundQty..L["bar_wound"], timer.wound, icon.wound, true, color.wound)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	lastFrenzy = keep("lastFrenzy", lastFrenzy, "time")
end)
