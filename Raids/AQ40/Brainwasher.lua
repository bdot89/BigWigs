local module, L = BigWigs:ModuleDeclaration("Qiraji Brainwasher", "Ahn'Qiraj")

module.revision = 30075
module.enabletrigger = module.translatedName
module.toggleoptions = { "mc", "mindflay" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	mc = "bar",
	mindflay = "bar",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.defaultDB = {
	bosskill = nil,
}

L:RegisterTranslations("enUS", function()
	return {
		cmd = "BrainWasher",

		mc_cmd = "mc",
		mc_name = "Mind Control Alert",
		mc_desc = "Warn for Mind Control",

		mindflay_cmd = "mindflay",
		mindflay_name = "Mind Flay Alert",
		mindflay_desc = "Warn for Mind Flay",


		trigger_mcYou = "You are afflicted by Cause Insanity", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		trigger_mcOther2 = "^(.+) %(.+%) is afflicted by Cause Insanity", --CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE new client pet message format
		trigger_mcOther = "^(.+) is afflicted by Cause Insanity", --CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
		trigger_mcFade = "Cause Insanity fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
		bar_mc = " MC",

		trigger_mindFlayYou = "You are afflicted by Mind Flay.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		trigger_mindFlayOther = "^(.+) is afflicted by Mind Flay.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
		trigger_mindFlayFade = "Mind Flay fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
		bar_mindFlay = " Mind Flay",
	}
end)


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "BrainWasher",

    mc_cmd = "mc",
    mc_name = "精神控制警报",
    mc_desc = "精神控制出现时进行警告",

    mindflay_cmd = "mindflay",
    mindflay_name = "心灵震爆警报",
    mindflay_desc = "心灵震爆出现时进行警告",


    trigger_mcYou = "你受到了导致疯狂效果的影响",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_mcOther = "^(.+)受到了导致疯狂效果的影响",--CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
    trigger_mcFade = "导致疯狂效果从(.+)身上消失",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_mc = " 精神控制",

    trigger_mindFlayYou = "你受到了精神鞭笞效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_mindFlayOther = "^(.+)受到了精神鞭笞效果的影响。",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
    trigger_mindFlayFade = "精神鞭笞效果从(.+)身上消失了。",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_mindFlay = " 精神鞭笞（死缠效果）",

} end )
local timer = {
	mc = 10,
	mindFlay = 8,
}
local icon = {
	mc = "spell_shadow_shadowworddominate",
	mindFlay = "spell_shadow_siphonmana",
}
local color = {
	mc = "Black",
	mindFlay = "Blue",
}
local syncName = {
	mc = "BrainwasherMc" .. module.revision,
	mcFade = "BrainwasherMcFade" .. module.revision,
	mindFlay = "BrainwasherMindFlay" .. module.revision,
	mindFlayFade = "BrainwasherMindFlayFade" .. module.revision,
}

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Events")--Debug

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE", "Events")--trigger_mcOther, trigger_mindFlayOther

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Events")--trigger_mcYou, trigger_mindFlayYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Events")--trigger_mcYou, trigger_mindFlayOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Events")--trigger_mcYou, trigger_mindFlayOther

	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Events")--trigger_mcFade, trigger_mindFlayFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Events")--trigger_mcFade, trigger_mindFlayFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Events")--trigger_mcFade, trigger_mindFlayFade


	self:ThrottleSync(1, syncName.mc)
	self:ThrottleSync(0.2, syncName.mcFade)
	self:ThrottleSync(1, syncName.mindFlay)
	self:ThrottleSync(0.2, syncName.mindFlayFade)
end

function module:OnEngage()
	if self.core:IsModuleActive("Anubisath Sentinel", "Ahn'Qiraj") then
		self.core:DisableModule("Anubisath Sentinel", "Ahn'Qiraj")
	end
end

function module:OnDisengage()
end

function module:Events(msg)
	if string.find(msg, L["trigger_mcYou"]) then
		self:Sync(syncName.mc .. " " .. UnitName("Player"))

	elseif string.find(msg, L["trigger_mcOther2"]) then
		local _, _, mcPerson, _ = string.find(msg, L["trigger_mcOther2"])
		self:Sync(syncName.mc .. " " .. mcPerson)

	elseif string.find(msg, L["trigger_mcOther"]) then
		local _, _, mcPerson, _ = string.find(msg, L["trigger_mcOther"])
		self:Sync(syncName.mc .. " " .. mcPerson)

	elseif string.find(msg, L["trigger_mcFade"]) then
		local _, _, mcFadePerson, _ = string.find(msg, L["trigger_mcFade"])
		if mcFadePerson == "you" or mcFadePerson == "你" then
			mcFadePerson = UnitName("Player")
		end
		self:Sync(syncName.mcFade .. " " .. mcFadePerson)


	elseif msg == L["trigger_mindFlayYou"] then
		self:Sync(syncName.mindFlay .. " " .. UnitName("Player"))

	elseif string.find(msg, L["trigger_mindFlayOther"]) then
		local _, _, mindFlayPerson, _ = string.find(msg, L["trigger_mindFlayOther"])
		self:Sync(syncName.mindFlay .. " " .. mindFlayPerson)

	elseif string.find(msg, L["trigger_mindFlayFade"]) then
		local _, _, mindFlayFadePerson, _ = string.find(msg, L["trigger_mindFlayFade"])
		if mindFlayFadePerson == "you" then
			mindFlayFadePerson = UnitName("Player")
		end
		self:Sync(syncName.mindFlayFade .. " " .. mindFlayFadePerson)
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
	end
end

function module:Mc(rest)
	self:Ability("mc"):Bar(rest .. L["bar_mc"] .. " >Click Me<", timer.mc, icon.mc, true, color.mc)
	self:SetCandyBarOnClick("BigWigsBar " .. rest .. L["bar_mc"] .. " >Click Me<", function(name, button, extra)
		TargetByName(extra, true)
	end, rest)

	self:SetRaidTargetForPlayer(rest, 6)
end

function module:McFade(rest)
	self:RemoveBar(rest .. L["bar_mc"] .. " >Click Me<")

	self:RestorePreviousRaidTargetForPlayer(rest)
end

function module:MindFlay(rest)
	self:Ability("mindflay"):Bar(rest .. L["bar_mindFlay"], timer.mindFlay, icon.mindFlay, true, color.mindFlay)
end

function module:MindFlayFade(rest)
	self:RemoveBar(rest .. L["bar_mindFlay"])
end
