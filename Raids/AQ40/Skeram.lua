local module, L = BigWigs:ModuleDeclaration("The Prophet Skeram", "Ahn'Qiraj")

module.revision = 30067
module.enabletrigger = module.translatedName
module.toggleoptions = {"mc", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	mc = "bar message sound me",
}
module.multipleMobs = true -- his images have his name: the death of one does not end the module (Core: CheckForBossDeath)

L:RegisterTranslations("enUS", function()
	return {
	cmd = "Skeram",

	mc_cmd = "mc",
	mc_name = "Mind Control Alert",
	mc_desc = "Warn for Mind Control",

	
	
		trigger_mcYou = "You are afflicted by True Fulfillment", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE (unconfirmed)
		trigger_mcOther2 = "^(.+) %(.+%) is afflicted by True Fulfillment", --CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE new client pet message format
		trigger_mcOther = "^(.+) is afflicted by True Fulfillment", --CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
	trigger_mcFade = "True Fulfillment fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	msg_mc = " is MC",
	bar_mc = " MC",
	
	kill_trigger = "You only delay",
	}
end)


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Skeram",

    mc_cmd = "mc",
    mc_name = "精神控制警报",
    mc_desc = "精神控制出现时进行警告",

    
    trigger_mcYou = "You are afflicted by True Fulfillment.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE (unconfirmed)
    trigger_mcOther = "^(.+) is afflicted by True Fulfillment.",--CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
    trigger_mcFade = "True Fulfillment fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
    msg_mc = " 被精神控制，快羊他！",
    bar_mc = " 精神控制",
    
    kill_trigger = "You only delay",

} end )
local timer = {
	mc = 20,
}
local icon = {
	mc = "Spell_Shadow_Charm",
}
local color = {
	mc = "White",
}
local syncName = {
	mc = "SkeramMC"..module.revision,
	mcFade = "SkeramMcFade"..module.revision,
}

-- The images come at 75%, 50% and 25% of his health, with his health percent but at most half of his
-- maximum health (server script: 10%, 20%, 50%). So whoever is above 75% is him, and tells his maximum.
local trueMaxHealth = nil
local maxHealthUnknown = 350000 -- maximum not seen yet: he has 466k, his images 233k at most

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--mcYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--mcOther (written before the player turns hostile)
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--mcOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE", "Event")--mcOther
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_mcFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")--trigger_mcFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_mcFade
	
	self:ThrottleSync(1, syncName.mc)
	self:ThrottleSync(1, syncName.mcFade)
end

function module:OnEngage()
	trueMaxHealth = nil

	if self.core:IsModuleActive("Anubisath Sentinel", "Ahn'Qiraj") then
		self.core:DisableModule("Anubisath Sentinel", "Ahn'Qiraj")
	end
	
	self:ScheduleRepeatingEvent("CheckTrueSkeram", self.CheckTrueSkeram, 0.5, self)
end

function module:OnDisengage()
	self:CancelScheduledEvent("CheckTrueSkeram")
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if string.find(msg, L["kill_trigger"]) then
		self:SendBossDeathSync()
	end
end

function module:CheckTrueSkeram()
	if not BigWigs:IsMob(UnitName("Target"), "The Prophet Skeram") then
		return
	end

	local maxHealth = UnitHealthMax("Target")
	if maxHealth <= 100 then -- a percent, not his health
		return
	end

	if UnitHealth("Target") > maxHealth * 0.76 then
		trueMaxHealth = math.max(trueMaxHealth or 0, maxHealth)
	end

	if maxHealth > (trueMaxHealth and trueMaxHealth * 0.75 or maxHealthUnknown) and (IsRaidLeader() or IsRaidOfficer())
			and GetRaidTargetIndex("target") ~= 6 then
		SetRaidTarget("target",6)
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_mcYou"]) then
		self:Sync(syncName.mc .. " " .. UnitName("Player"))
	elseif string.find(msg, L["trigger_mcOther2"]) then
		local _, _, mcPerson = string.find(msg, L["trigger_mcOther2"])
		self:Sync(syncName.mc .. " " .. mcPerson)
	elseif string.find(msg, L["trigger_mcOther"]) then
		local _, _, mcPerson = string.find(msg, L["trigger_mcOther"])
		self:Sync(syncName.mc .. " " .. mcPerson)
	elseif string.find(msg, L["trigger_mcFade"]) then
		local _, _, mcFadePerson = string.find(msg, L["trigger_mcFade"])
		if mcFadePerson == "you" then
			mcFadePerson = UnitName("Player")
		end
		self:Sync(syncName.mcFade .. " " .. mcFadePerson)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.mc and rest and self.db.profile.mc then
		self:MC(rest)
	elseif sync == syncName.mcFade and rest and self.db.profile.mc then
		self:McFade(rest)
	end
end

function module:MC(rest)
	self:SetRaidTargetForPlayer(rest, 4)
		
	self:Ability("mc"):Bar(rest..L["bar_mc"].. " >Click Me<", timer.mc, icon.mc, true, color.mc)
	self:SetCandyBarOnClick("BigWigsBar " .. rest .. L["bar_mc"] .. " >Click Me<", function(name, button, extra)
		TargetByName(extra, true)
	end, rest)
	self:Ability("mc", rest):Message(rest..L["msg_mc"], "Attention", false, nil, false)
end

function module:McFade(rest)
	self:RemoveBar(rest..L["bar_mc"].. " >Click Me<")
	
	self:RestorePreviousRaidTargetForPlayer(rest)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	trueMaxHealth = keep("trueMaxHealth", trueMaxHealth)
end)
