
local module, L = BigWigs:ModuleDeclaration("Sanctum Wyrmkin", "Emerald Sanctum")

module.revision = 30020
module.enabletrigger = module.translatedName
module.toggleoptions = {"wyrmkinsvenom"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	wyrmkinsvenom = "bar",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Emerald Sanctum"],
	AceLibrary("Babble-Zone-2.2")["Emerald Sanctum"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "SanctumWyrmkin",

	wyrmkinsvenom_cmd = "wyrmkinsvenom",
	wyrmkinsvenom_name = "Wyrmkins Venom Alert",
	wyrmkinsvenom_desc = "Warn for Wyrmkins Venom",

	trigger_wyrmkinsVenomYou = "You are afflicted by Wyrmkins Venom.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_wyrmkinsVenomFade = "Wyrmkins Venom fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY
	trigger_wyrmkinsVenomOther = "^(.+) is afflicted by Wyrmkins Venom.",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	
	bar_wyrmkinsVenom = " Venom",
	
} end )

module.defaultDB = {
	bosskill = nil,
}


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "SanctumWyrmkin",

    wyrmkinsvenom_cmd = "wyrmkinsvenom",
    wyrmkinsvenom_name = "龙族毒液警报",
    wyrmkinsvenom_desc = "龙族毒液出现时进行警告",

    trigger_wyrmkinsVenomYou = "你受到了龙族毒液效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_wyrmkinsVenomFade = "龙族毒液效果从(.+)身上消失了。",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY
    trigger_wyrmkinsVenomOther = "^(.+)受到了龙族毒液效果的影响。",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
    
    bar_wyrmkinsVenom = " 中了毒液（驱毒）！！！",
    
} end )
local timer = {
	wyrmkinsVenom = 25,
}
local icon = {
	wyrmkinsVenom = "Ability_Creature_Poison_03",
}
local color = {
	wyrmkinsVenom = "Green",
}
local syncName = {
	wyrmkinsVenomOn = "SanctumWyrmkinWyrmkinsVenomOn"..module.revision,
	wyrmkinsVenomOff = "SanctumWyrmkinWyrmkinsVenomOff"..module.revision,
}

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_wyrmkinsVenomYou
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_wyrmkinsVenomFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_wyrmkinsVenomFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")--trigger_wyrmkinsVenomFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_wyrmkinsVenomOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--trigger_wyrmkinsVenomOther
	
	self:ThrottleSync(0, syncName.wyrmkinsVenomOn)
	self:ThrottleSync(0, syncName.wyrmkinsVenomOff)
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_wyrmkinsVenomYou"] then
		self:Sync(syncName.wyrmkinsVenomOn .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_wyrmkinsVenomFade"]) then
		local _,_, wyrmkinsVenomOffTarget, _ = string.find(msg, L["trigger_wyrmkinsVenomFade"])
		if wyrmkinsVenomOffTarget == "you" then wyrmkinsVenomOffTarget = UnitName("Player") end
		self:Sync(syncName.wyrmkinsVenomOff .. " " .. wyrmkinsVenomOffTarget)
	
	elseif string.find(msg, L["trigger_wyrmkinsVenomOther"]) then
		local _,_, wyrmkinsVenomOnTarget, _ = string.find(msg, L["trigger_wyrmkinsVenomOther"])
		self:Sync(syncName.wyrmkinsVenomOn .. " " .. wyrmkinsVenomOnTarget)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.wyrmkinsVenomOn and rest and self.db.profile.wyrmkinsvenom then
		self:WyrmkinsVenomOn(rest)
	elseif sync == syncName.wyrmkinsVenomOff and rest and self.db.profile.wyrmkinsvenom then
		self:WyrmkinsVenomOff(rest)
	end
end


function module:WyrmkinsVenomOn(rest)
	self:Ability("wyrmkinsvenom"):DebuffBar("Wyrmkins Venom", rest, rest..L["bar_wyrmkinsVenom"], timer.wyrmkinsVenom, icon.wyrmkinsVenom, true, color.wyrmkinsVenom)
end

function module:WyrmkinsVenomOff(rest)
	self:RemoveBar(rest..L["bar_wyrmkinsVenom"])
end
