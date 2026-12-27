
local module, L = BigWigs:ModuleDeclaration("Princess Huhuran", "Ahn'Qiraj")

module.revision = 30033
module.enabletrigger = module.translatedName
module.toggleoptions = {"wyvernsting", "frenzy", "noxiouspoison", "berserk", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	wyvernsting = "bar sign countdown",
	frenzy = "bar message sound sign countdown for:tranq",
	noxiouspoison = "bar sign countdown",
	berserk = "message sound sign",
}

module.defaultDB = {
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Huhuran",

	wyvernsting_cmd = "wyvernsting",
	wyvernsting_name = "Wyvern Sting Alert",
	wyvernsting_desc = "Warn for Wyvern Sting",

	frenzy_cmd = "frenzy",
	frenzy_name = "Frenzy Alert",
	frenzy_desc = "Warn for Frenzy",

	noxiouspoison_cmd = "noxiouspoison",
	noxiouspoison_name = "Noxious Poison Alert",
	noxiouspoison_desc = "Warn for Noxious Poison",
	
	berserk_cmd = "berserk",
	berserk_name = "Low Hp Berserk Alert",
	berserk_desc = "Warn for Low Hp Berserk",
	
	
	
	trigger_wyvernSting = "afflicted by Wyvern Sting",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_wyvernStingYou = "You are afflicted by Wyvern Sting.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_wyvernStingYouFade = "Wyvern Sting fades from you.",--CHAT_MSG_SPELL_AURA_GONE_SELF
	bar_wyvernStingDuration = "Wyvern Stung",
	bar_wyvernStingCd = "Wyvern Sting CD",
	
	trigger_frenzyGain = "Princess Huhuran gains Frenzy.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_frenzyFade = "Frenzy fades from Princess Huhuran.",--CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_frenzyDuration = "Frenzy!",
	bar_frenzyCd = "Frenzy CD",
	msg_frenzy = "Frenzy - Tranq Shot!",

	trigger_noxiousPoison = "afflicted by Noxious Poison",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_noxiousPoisonYou = "You are afflicted by Noxious Poison.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_noxiousPoisonYouFade = "Noxious Poison fades from you.",--CHAT_MSG_SPELL_AURA_GONE_SELF
	bar_noxiousPoisonDuration = "People Silenced",
	bar_noxiousPoisonCd = "Noxious Poison CD",
	
	trigger_berserk = "Princess Huhuran gains Berserk.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	msg_berserk = "Berserk! Soak poison!",
	
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Huhuran",

    wyvernsting_cmd = "wyvernsting",
    wyvernsting_name = "飞龙钉刺警报",
    wyvernsting_desc = "飞龙钉刺出现时进行警告",

    frenzy_cmd = "frenzy",
    frenzy_name = "狂乱警报",
    frenzy_desc = "狂乱出现时进行警告",

    noxiouspoison_cmd = "noxiouspoison",
    noxiouspoison_name = "剧毒警报",
    noxiouspoison_desc = "剧毒出现时进行警告",
    
    berserk_cmd = "berserk",
    berserk_name = "低血量狂暴警报",
    berserk_desc = "低血量狂暴出现时进行警告",
    
    
    
    trigger_wyvernSting = "受到了翼龙钉刺效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
    trigger_wyvernStingYou = "受到了翼龙钉刺效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_wyvernStingYouFade = "翼龙钉刺效果从你身上消失了。",--CHAT_MSG_SPELL_AURA_GONE_SELF
    bar_wyvernStingDuration = "翼龙钉刺效果",
    bar_wyvernStingCd = "翼龙钉刺冷却",
    
    trigger_frenzyGain = "哈霍兰公主获得了疯狂的效果。",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    trigger_frenzyFade = "疯狂效果从哈霍兰公主身上消失。",--CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_frenzyDuration = "狂乱！",
    bar_frenzyCd = "狂乱冷却",
    msg_frenzy = "狂乱 - 宁神射击！",

    trigger_noxiousPoison = "受到了致命剧毒效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
    trigger_noxiousPoisonYou = "你受到了致命剧毒效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_noxiousPoisonYouFade = "致命剧毒效果从你身上消失了。",--CHAT_MSG_SPELL_AURA_GONE_SELF
    bar_noxiousPoisonDuration = "沉默效果",
    bar_noxiousPoisonCd = "剧毒冷却",
    
    trigger_berserk = "哈霍兰公主获得了狂暴的效果。",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    msg_berserk = "狂暴！开管家铃！召唤各种小弟！",
    
} end )
local timer = {
	wyvernStingCdFirst = {18,28},
	wyvernStingCd = {3,20},--15,32 minus 12sec duration
	wyvernStingDuration = 12,
	
	frenzyCd = {10,20},
	frenzyDuration = 8,
	
	noxiousPoisonCdFirst = {10,20},
	noxiousPoisonCd = {4,16},--12,24 minus 8sec duration
	noxiousPoisonDuration = 8,
}
local icon = {
	wyvernSting = "INV_Spear_02",
	frenzy = "Ability_Druid_ChallangingRoar",
	tranq = "Spell_Nature_Drowsy",
	noxiousPoison = "spell_nature_corrosivebreath",
	berserk = "Spell_Shadow_UnholyFrenzy",
}
local color = {
	wyvernStingCd = "Yellow",
	wyvernStingDuration = "Blue",
	frenzyCd = "Cyan",
	frenzyDuration = "Red",
	noxiousPoisonCd = "Black",
	noxiousPoisonDuration = "Green",
}
local syncName = {
	wyvernSting = "HuhuranWyvernSting"..module.revision,
	frenzyGain = "HuhuranFrenzyGain"..module.revision,
	frenzyFade = "HuhuranFrenzyFade"..module.revision,
	noxiousPoison = "HuhuranNoxiousCD"..module.revision,
	berserk = "HuhuranBerserk"..module.revision,
}

local lastFrenzy = 0

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_wyvernSting, trigger_noxiousPoison,trigger_noxiousPoisonYou , trigger_wyvernStingYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--trigger_wyvernSting, trigger_noxiousPoison
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_wyvernSting, trigger_noxiousPoison
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event")--trigger_frenzyGain, trigger_berserk
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_frenzyFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_noxiousPoisonYouFade, trigger_wyvernStingYouFade

	self:ThrottleSync(5, syncName.wyvernSting)
	self:ThrottleSync(5, syncName.frenzyGain)
	self:ThrottleSync(5, syncName.frenzyFade)
	self:ThrottleSync(5, syncName.noxiousPoison)
	self:ThrottleSync(5, syncName.berserk)
end

function module:OnSetup()
end

function module:OnEngage()
	if self.db.profile.wyvernsting then
		self:Ability("wyvernsting"):IntervalBar(L["bar_wyvernStingCd"], timer.wyvernStingCdFirst[1], timer.wyvernStingCdFirst[2], icon.wyvernSting, true, color.wyvernStingCd)
	end
	if self.db.profile.frenzy then
		self:Ability("frenzy"):IntervalBar(L["bar_frenzyCd"], timer.frenzyCd[1], timer.frenzyCd[2], icon.frenzy, true, color.frenzyCd)
	end
	if self.db.profile.noxiouspoison then
		self:Ability("noxiouspoison"):IntervalBar(L["bar_noxiousPoisonCd"], timer.noxiousPoisonCdFirst[1], timer.noxiousPoisonCdFirst[2], icon.noxiousPoison, true, color.noxiousPoisonCd)
	end
end
function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_noxiousPoisonYou"] then
		if self.db.profile.noxiouspoison then
			self:Ability("noxiouspoison"):DebuffSign("Noxious Poison", UnitName("player"), icon.noxiousPoison, timer.noxiousPoisonDuration)
		end
	elseif msg == L["trigger_noxiousPoisonYouFade"] then
		self:RemoveWarningSign(icon.noxiousPoison)
	end
	
	if msg == L["trigger_wyvernStingYou"] then
		if self.db.profile.wyvernsting then
			self:Ability("wyvernsting"):DebuffSign("Wyvern Sting", UnitName("player"), icon.wyvernSting, timer.wyvernStingDuration)
		end
	elseif msg == L["trigger_wyvernStingYouFade"] then
		self:RemoveWarningSign(icon.wyvernSting)
	end
	
	
	if string.find(msg, L["trigger_wyvernSting"]) then
		self:Sync(syncName.wyvernSting)
	
	elseif msg == L["trigger_frenzyGain"] then
		self:Sync(syncName.frenzyGain)
	elseif msg == L["trigger_frenzyFade"] then
		self:Sync(syncName.frenzyFade)
		
	elseif string.find(msg, L["trigger_noxiousPoison"]) then
		self:Sync(syncName.noxiousPoison)

	elseif msg == L["trigger_berserk"] then
		self:Sync(syncName.berserk)
		
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.wyvernSting and self.db.profile.wyvernsting then
		self:WyvernSting()
	elseif sync == syncName.frenzyGain and self.db.profile.frenzy then
		self:FrenzyGain()
	elseif sync == syncName.frenzyFade and self.db.profile.frenzy then
		self:FrenzyFade()
	elseif sync == syncName.noxiousPoison and self.db.profile.noxiouspoison then
		self:NoxiousPoison()
	elseif sync == syncName.berserk and self.db.profile.berserk then
		self:Berserk()
	end
end

function module:WyvernSting()
	self:RemoveBar(L["bar_wyvernStingCd"])
	
	self:Ability("wyvernsting"):Bar(L["bar_wyvernStingDuration"], timer.wyvernStingDuration, icon.wyvernSting, true, color.wyvernStingDuration)
	self:Ability("wyvernsting"):Countdown(L["bar_wyvernStingDuration"], timer.wyvernStingDuration)
	self:Ability("wyvernsting"):DelayedIntervalBar(timer.wyvernStingDuration, L["bar_wyvernStingCd"], timer.wyvernStingCd[1], timer.wyvernStingCd[2], icon.wyvernSting, true, color.wyvernStingCd)
end

function module:FrenzyGain()
	self:RemoveBar(L["bar_frenzyCd"])
	
	self:Ability("frenzy"):Bar(L["bar_frenzyDuration"], timer.frenzyDuration, icon.frenzy, true, color.frenzyDuration)
	self:Ability("frenzy"):Countdown(L["bar_frenzyDuration"], timer.frenzyDuration)
	self:Ability("frenzy"):Message(L["msg_frenzy"], "Important", false, nil, false)
	
	lastFrenzy = GetTime()
	
	self:AbilityFor("frenzy", nil, "tranq"):Sound("Info")
	self:AbilityFor("frenzy", nil, "tranq"):WarningSign(icon.tranq, timer.frenzyDuration)
end

function module:FrenzyFade()
	self:RemoveBar(L["bar_frenzyDuration"])
	self:RemoveWarningSign(icon.tranq)
	
	if lastFrenzy ~= 0 then
		local NextTime = (lastFrenzy + timer.frenzyCd[1]) - GetTime()
		local latestNextTime = (lastFrenzy + timer.frenzyCd[2]) - GetTime()
		self:Ability("frenzy"):IntervalBar(L["bar_frenzyCd"], NextTime, latestNextTime, icon.frenzy, true, color.frenzyCd)
	end
end

function module:NoxiousPoison()
	self:RemoveBar(L["bar_noxiousPoisonCd"])
	
	self:Ability("noxiouspoison"):Bar(L["bar_noxiousPoisonDuration"], timer.noxiousPoisonDuration, icon.noxiousPoison, true, color.noxiousPoisonDuration)
	self:Ability("noxiouspoison"):Countdown(L["bar_noxiousPoisonDuration"], timer.noxiousPoisonDuration)
	self:Ability("noxiouspoison"):DelayedIntervalBar(timer.noxiousPoisonDuration, L["bar_noxiousPoisonCd"], timer.noxiousPoisonCd[1], timer.noxiousPoisonCd[2], icon.noxiousPoison, true, color.noxiousPoisonCd)
end

function module:Berserk()
	--no more frenzy when she berserks
	lastFrenzy = 0 -- a Frenzy fading after this must not bring the CD bar back
	self:RemoveBar(L["bar_frenzyDuration"])
	self:RemoveBar(L["bar_frenzyCd"])
	self:RemoveWarningSign(icon.tranq)

	
	self:Ability("berserk"):Message(L["msg_berserk"], "Urgent", false, nil, false)
	self:Ability("berserk"):Sound("Beware")
	self:Ability("berserk"):WarningSign(icon.berserk, 0.7)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	lastFrenzy = keep("lastFrenzy", lastFrenzy, "time")
end)
