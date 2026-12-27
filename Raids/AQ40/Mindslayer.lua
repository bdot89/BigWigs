
local BB = AceLibrary("Babble-Boss-2.2")
local module, L = BigWigs:ModuleDeclaration("Qiraji Mindslayer", "Ahn'Qiraj")

module.revision = 30075
module.enabletrigger = module.translatedName
module.toggleoptions = {"mc", "mindflay", "disorient"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	mc = "bar message sound sign me",
	mindflay = "bar",
	disorient = "bar message sound",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.defaultDB = {
	bosskill = nil,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Mindslayer",

	mc_cmd = "mc",
	mc_name = "Mind Control Alert",
	mc_desc = "Warn for Mind Control",
	
	mindflay_cmd = "mindflay",
	mindflay_name = "Mind Flay Alert",
	mindflay_desc = "Warn for Mind Flay",
	
	disorient_cmd = "disorient",
	disorient_name = "Mana Burn Disorient Alert",
	disorient_desc = "Warn for Mana Burn Disorient",
	
	
	trigger_mcYou = "You are afflicted by Cause Insanity", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_mcOther2 = "^(.+) %(.+%) is afflicted by Cause Insanity", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
	trigger_mcOther = "^(.+) is afflicted by Cause Insanity", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
	trigger_mcFade = "Cause Insanity fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_mc = " MC",
	msg_mc = "MC on ",

	trigger_mindFlayYou = "You are afflicted by Mind Flay.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_mindFlayOther = "(.*) is afflicted by Mind Flay.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
	trigger_mindFlayFade = "Mind Flay fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_mindFlay = " Mind Flay",
	
	trigger_disorient = "afflicted by Mana Burn.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
	bar_disorient = "Mana Burn & Disorient",
	msg_disorientSoon = "Qiraji Mindslayer < 20% HP - 30 Yards Mana Burn & Disorient Soon!",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Mindslayer",

    mc_cmd = "mc",
    mc_name = "精神控制警报",
    mc_desc = "精神控制出现时进行警告",

    mindflay_cmd = "mindflay",
    mindflay_name = "精神鞭笞警报",
    mindflay_desc = "精神鞭笞出现时进行警告",

    disorient_cmd = "disorient",
    disorient_name = "法力燃烧&迷惑警报",
    disorient_desc = "法力燃烧&迷惑出现时进行警告",


    trigger_mcYou = "你受到了导致疯狂效果的影响", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_mcOther = "^(.+)受到了导致疯狂效果的影响", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
    trigger_mcFade = "导致疯狂效果从(.+)身上消失", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_mc = " 精神控制",
    msg_mc = "精神控制在 ",

    trigger_mindFlayYou = "You are afflicted by Mind Flay.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_mindFlayOther = "(.*) is afflicted by Mind Flay.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
    trigger_mindFlayFade = "Mind Flay fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_mindFlay = " 精神鞭笞",

    trigger_disorient = "afflicted by Mana Burn.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
    bar_disorient = "法力燃烧&迷惑",
    msg_disorientSoon = "其拉斩灵者血量 < 20% HP - 即将出现30码范围法力燃烧&迷惑！",

} end )
local timer = {
	mc = 9.5,
	mindFlay = 8,
	disorient = 8,
}
local icon = {
	mc = "Spell_Shadow_Charm",
	mindFlay = "spell_shadow_siphonmana",
	disorient = "spell_shadow_manaburn",
}
local color = {
	mc = "Red",
	mindFlay = "Black",
	disorient = "Cyan",
}
local syncName = {
	mc = "MindslayerMC"..module.revision,
	mcFade = "MindslayerMCEnd"..module.revision,
	mindFlay = "MindslayerMindFlay"..module.revision,
	mindFlayFade = "MindslayerMindFlayEnd"..module.revision,
	disorient = "MindslayerDisorient"..module.revision,
	disorientSoon = "MindslayerDisorientSoon"..module.revision,
}

local disorientSoonCheck = nil
local lowMindslayer = nil -- GUID of the one just seen under 20%

local function isLow(guid)
	local health, max = UnitHealth(guid), UnitHealthMax(guid)
	return health > 0 and health * 100 / max < 20
end

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE", "Event")
	
	self:RegisterEvent("UNIT_HEALTH")
	
	
	self:ThrottleSync(1, syncName.mc)
	self:ThrottleSync(1, syncName.mcFade)
	self:ThrottleSync(1, syncName.mindFlay)
	self:ThrottleSync(1, syncName.mindFlayFade)
	self:ThrottleSync(1, syncName.disorient)
	self:ThrottleSync(5, syncName.disorientSoon)
end

function module:OnEngage()
	if self.core:IsModuleActive("Qiraji Brainwasher", "Ahn'Qiraj") then self.core:DisableModule("Qiraji Brainwasher", "Ahn'Qiraj") end
	if self.core:IsModuleActive(BB["The Prophet Skeram"], "Ahn'Qiraj") then self.core:DisableModule(BB["The Prophet Skeram"], "Ahn'Qiraj") end
	
	disorientSoonCheck = true
end

function module:OnDisengage()
	disorientSoonCheck = true
end

function module:UNIT_HEALTH(msg)
	if BigWigs:IsMob(UnitName(msg), self.translatedName) and disorientSoonCheck == true then
		local healthPct = UnitHealth(msg) * 100 / UnitHealthMax(msg)
		if healthPct < 20 then
			local _, guid = UnitExists(msg)
			lowMindslayer = guid -- (SuperWoW; the sync is received at once here)
			self:Sync(syncName.disorientSoon)
			lowMindslayer = nil
		end
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_mcYou"]) then
		self:Sync(syncName.mc .. " " .. UnitName("player"))
	elseif string.find(msg, L["trigger_mcOther2"]) then
		local _,_, mcPlayer, _ = string.find(msg, L["trigger_mcOther2"])
		self:Sync(syncName.mc .. " " .. mcPlayer)
	elseif string.find(msg, L["trigger_mcOther"]) then
		local _,_, mcPlayer, _ = string.find(msg, L["trigger_mcOther"])
		self:Sync(syncName.mc .. " " .. mcPlayer)
	elseif string.find(msg, L["trigger_mcFade"]) then
		local _,_, mcFadePlayer, _ = string.find(msg, L["trigger_mcFade"])
		if mcFadePlayer == "you" or mcFadePlayer == "你" then mcFadePlayer = UnitName("Player") end
		self:Sync(syncName.mcFade .. " " .. mcFadePlayer)
	
	elseif msg == L["trigger_mindFlayYou"] then
		self:Sync(syncName.mindFlay .. " " .. UnitName("player"))
	elseif string.find(msg, L["trigger_mindFlayOther"]) then
		local _,_, mindFlayPlayer, _ = string.find(msg, L["trigger_mindFlayOther"])
		self:Sync(syncName.mindFlay .. " " .. mindFlayPlayer)
	elseif string.find(msg, L["trigger_mindFlayFade"]) then
		local _,_, mindFlayFadePlayer, _ = string.find(msg, L["trigger_mindFlayFade"])
		if mindFlayFadePlayer == "you" then mindFlayFadePlayer = UnitName("Player") end
		self:Sync(syncName.mindFlayFade .. " " .. mindFlayFadePlayer)

	elseif string.find(msg, L["trigger_disorient"]) then
		self:Sync(syncName.disorient)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.mc and rest and self.db.profile.mc then
		self:Mc(rest)
	elseif sync == syncName.mcFade and rest and self.db.profile.mc then
		self:McFade(rest)
		
	elseif sync == syncName.mindFlay and rest and self.db.profile.mindflay then
		self:MindFlay(rest)
	elseif sync == syncName.mindFlayFade and rest and self.db.profile.mindflay then
		self:MindFlayFade(rest)
		
	elseif sync == syncName.disorient and self.db.profile.disorient then
		self:Disorient()
	elseif sync == syncName.disorientSoon and self.db.profile.disorient then
		self:DisorientSoon()
	end
end


function module:Mc(rest)
	self:Ability("mc"):Bar(rest..L["bar_mc"].." >Click Me<", timer.mc, icon.mc, true, color.mc)
	self:SetCandyBarOnClick("BigWigsBar "..rest..L["bar_mc"].. " >Click Me<", function(name, button, extra) TargetByName(extra, true) end, rest)
	self:Ability("mc", rest):Message(L["msg_mc"]..rest, "Attention", false, nil, false)
	
	self:SetRaidTargetForPlayer(rest, 4)
	
	if UnitClass("Player") == "Mage" then
		self:Ability("mc", rest):WarningSign(icon.mc, 1)
		self:Ability("mc", rest):Sound("Info")
	end
end

function module:McFade(rest)
	self:RemoveBar(rest..L["bar_mc"].. " >Click Me<")
	
	self:RestorePreviousRaidTargetForPlayer(rest)
end

function module:MindFlay(rest)
	self:Ability("mindflay"):Bar(rest..L["bar_mindFlay"], timer.mindFlay, icon.mindFlay, true, color.mindFlay)
end

function module:MindFlayFade(rest)
	self:RemoveBar(rest..L["bar_mindFlay"])
end

function module:Disorient()
	self:Ability("disorient"):Bar(L["bar_disorient"], timer.disorient, icon.disorient, true, color.disorient)
end

function module:DisorientSoon()
	disorientSoonCheck = nil
	
	-- told by another player: only if a single one around is that low
	local guid = lowMindslayer or BigWigs:OnlyMob("Qiraji Mindslayer", isLow)
	self:Ability("disorient"):Message(self:MobLine(L["msg_disorientSoon"], guid), "Urgent", false, nil, false)
	self:ScheduleEvent("EnableDisorientSoonCheck", self.EnableDisorientSoonCheck, 5, self)
end

function module:EnableDisorientSoonCheck()
	disorientSoonCheck = true
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	disorientSoonCheck = keep("disorientSoonCheck", disorientSoonCheck)
	lowMindslayer = keep("lowMindslayer", lowMindslayer)
end)
