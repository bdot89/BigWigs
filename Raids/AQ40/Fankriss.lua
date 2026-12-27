
local module, L = BigWigs:ModuleDeclaration("Fankriss the Unyielding", "Ahn'Qiraj")

module.revision = 30067
module.enabletrigger = module.translatedName
module.toggleoptions = {"wound", "entangle", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	wound = "bar",
	entangle = "bar",
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Fankriss",
	
	wound_cmd = "wound",
	wound_name = "Mortal Wound stack bars",
	wound_desc = "Show a bar with each player's Mortal Wound stack count",
	
	entangle_cmd = "entangle",
	entangle_name = "Entangle Alert",
	entangle_desc = "Warn for Entangle",
	
	
	trigger_entangleYou = "You are afflicted by Entangle.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_entangleOther = "^(.+) is afflicted by Entangle.",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_entangleFade = "Entangle fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_SELF
	bar_entangle = " Entangled",
	
	trigger_woundYou = "You are afflicted by Mortal Wound %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_woundOther = "^(.+) is afflicted by Mortal Wound %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_woundYouOne = "^You are afflicted by Mortal Wound%.$",--the first one has no number
	trigger_woundOtherOne = "^(.+) is afflicted by Mortal Wound%.$",
	bar_wound = " Wounds",
} end )

L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "Fankriss",
	
	wound_cmd = "wound",
    wound_name = "重伤层数计时条",
    wound_desc = "为每个玩家显示重伤层数计时条",
    
    entangle_cmd = "entangle",
    entangle_name = "纠缠警报",
    entangle_desc = "纠缠出现时进行警告",
	
	
	trigger_entangleYou = "你受到了纠缠效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_entangleOther = "^(.+)受到了纠缠效果的影响。",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_entangleFade = "纠缠效果从(.+)身上消失了。",--CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_SELF
    bar_entangle = " 纠缠持续",
	
	trigger_woundYou = "你受到了重伤效果的影响%（(.+)%）。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_woundOther = "^(.+)受到了重伤效果的影响%（(.+)%）。",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_woundYouOne = "^你受到了重伤效果的影响。$",--the first one has no number
	trigger_woundOtherOne = "^(.+)受到了重伤效果的影响。$",
    bar_wound = " 重伤持续",
} end )
local timer = {
	entangle = 8,
	wound = 15,
}
local icon = {
	entangle = "Spell_Nature_Web",
	wound = "ability_criticalstrike",
}
local color = {
	entangle = "White",
	wound = "Black",
}
local syncName = {
	entangle = "FankrissEntangle"..module.revision,
	entangleFade = "FankrissEntangleFade"..module.revision,
	wound = "FankrissWound"..module.revision,
}

local woundStacks = {} -- player -> stack count shown in their bar

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_entangleYou, trigger_woundYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--trigger_entangleOther, trigger_woundOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_entangleOther, trigger_woundOther
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_entangleFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")--trigger_entangleFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_entangleFade
	
	self:ThrottleSync(0.1, syncName.entangle)
	self:ThrottleSync(0.1, syncName.entangleFade)
	self:ThrottleSync(3, syncName.wound)
end

function module:OnSetup()
end

function module:OnEngage()
	woundStacks = {}
end

function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_entangleYou"] then
		self:Sync(syncName.entangle .. " " .. UnitName("Player"))
		
	elseif string.find(msg, L["trigger_entangleOther"]) then
		local _,_,entangledPerson = string.find(msg, L["trigger_entangleOther"])
		self:Sync(syncName.entangle .. " " .. entangledPerson)
		
	elseif string.find(msg, L["trigger_entangleFade"]) then
		local _,_,entangledFadePerson = string.find(msg, L["trigger_entangleFade"])
		if entangledFadePerson == "you" then entangledFadePerson = UnitName("Player") end
		self:Sync(syncName.entangleFade .. " " .. entangledFadePerson)
		
		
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
	if sync == syncName.entangle and rest and self.db.profile.entangle then
		self:Entangle(rest)
	elseif sync == syncName.entangleFade and rest and self.db.profile.entangle then
		self:EntangleFade(rest)
	elseif sync == syncName.wound and rest and self.db.profile.wound then
		self:Wound(rest)
	end
end

function module:Entangle(rest)
	self:Ability("entangle"):DebuffBar("Entangle", rest, rest..L["bar_entangle"], timer.entangle, icon.entangle, true, color.entangle)
end

function module:EntangleFade(rest)
	self:RemoveBar(rest..L["bar_entangle"])
end

function module:Wound(rest)
	-- the stack count is the last word: the name may contain spaces (pets)
	local _, _, woundPlayer, woundQty = string.find(rest, "^(.+) (%d+)$")
	if not woundPlayer then
		return
	end

	-- one bar per player, whatever the stack count
	if woundStacks[woundPlayer] then
		self:RemoveBar(woundPlayer.." "..woundStacks[woundPlayer]..L["bar_wound"])
	end
	woundStacks[woundPlayer] = woundQty

	self:Ability("wound"):DebuffBar("Mortal Wound", woundPlayer, woundPlayer.." "..woundQty..L["bar_wound"], timer.wound, icon.wound, true, color.wound)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	woundStacks = keep("woundStacks", woundStacks)
end)
