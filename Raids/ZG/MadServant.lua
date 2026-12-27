
local module, L = BigWigs:ModuleDeclaration("Mad Servant", "Zul'Gurub")

module.revision = 30059
module.enabletrigger = {}--module.translatedName
module.toggleoptions = {"portal"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	portal = "bar message sound sign countdown",
}
module.trashMod = true
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Zul'Gurub"],
	AceLibrary("Babble-Zone-2.2")["Zul'Gurub"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "madservant",

	portal_cmd = "portal",
	portal_name = "Portal Alert",
	portal_desc = "Warn Portal of Madness.",

	trigger_portal = "Mad Servant casts Portal of Madness.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
	bar_portal = "Void Spawn - Portal ",
	msg_portal = "D E L A Y  killing other imps if you value your life!",
} end )

module.defaultDB = {
	bosskill = nil,
}


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "madservant",

    portal_cmd = "portal",
    portal_name = "传送门警报",
    portal_desc = "疯狂之门出现警告。",

    trigger_portal = "Mad Servant casts Portal of Madness.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    bar_portal = "虚空产生 - 传送门 ",
    msg_portal = "如果你想保命，那就暂缓击杀其他小鬼！",
} end )
local timer = {
	portal = 11,
}
local icon = {
	portal = "spell_shadow_sealofkings",
}
local color = {
	portal = "White",
}
local portalNum = 1
local lastPortalTime = GetTime()

function module:OnRegister()
	self:RegisterEvent("MINIMAP_ZONE_CHANGED")
end

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Event")--trigger_portal
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:CheckForWipe(event)
end

function module:MINIMAP_ZONE_CHANGED(msg)
	if not self.core:InZone("Edge of Madness", GetMinimapZoneText()) or self.core:IsModuleActive(module.translatedName) then
		return
	elseif self.core:InZone("Edge of Madness", GetMinimapZoneText()) then
		self.core:EnableModule(module.translatedName)
	end
end

function module:Event(msg)
	if msg == L["trigger_portal"] and self.db.profile.portal then
		self:Portal()
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
end


function module:Portal()
	if (GetTime() - lastPortalTime) > timer.portal then
		self:ResetCount()
	end
	
	self:Ability("portal"):Bar(L["bar_portal"]..portalNum, timer.portal, icon.portal, true, color.portal)
	self:Ability("portal"):Countdown(L["bar_portal"]..portalNum, timer.portal)
	self:Ability("portal"):Message(L["msg_portal"], "Urgent", false, nil, false)
	self:Ability("portal"):WarningSign(icon.portal, 1)
	self:Ability("portal"):Sound("Info")
	
	portalNum = portalNum + 1
	
	lastPortalTime = GetTime()
end

function module:ResetCount()
	portalNum = 1
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	portalNum = keep("portalNum", portalNum)
	lastPortalTime = keep("lastPortalTime", lastPortalTime, "time")
end)
