
local module, L = BigWigs:ModuleDeclaration("Sanctum Wyrm", "Emerald Sanctum")

module.revision = 30020
module.enabletrigger = module.translatedName
module.toggleoptions = {"volley"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	volley = "bar message sound sign",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Emerald Sanctum"],
	AceLibrary("Babble-Zone-2.2")["Emerald Sanctum"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "SanctumWyrm",

	volley_cmd = "volley",
	volley_name = "Poison Volley Alert",
	volley_desc = "Warn for Poison Volley",

	trigger_volley = "Sanctum Wyrm's Poison Bolt Volley",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	bar_volley = "Poison Bolt Volley",
	
	trigger_volleyYou = "Sanctum Wyrm's Poison Bolt Volley hits you",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_volley = "Get max range to avoid Poison Volley!",
	
} end )

module.defaultDB = {
	bosskill = nil,
}


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "SanctumWyrm",

    volley_cmd = "volley",
    volley_name = "毒箭齐射警报",
    volley_desc = "毒箭齐射出现时进行警告",

    trigger_volley = "圣所巨龙的毒箭之雨",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
    bar_volley = "毒箭齐射（清毒）",
    
    trigger_volleyYou = "圣所巨龙的毒箭之雨击中你造成",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
    msg_volley = "保持最远距离以躲避毒箭齐射！",
    
} end )
local timer = {
	volley = 15,
}
local icon = {
	volley = "Spell_Nature_CorrosiveBreath",
}
local color = {
	volley = "Black",
}
local syncName = {
	volley = "SanctumWyrmVolley"..module.revision,
}

-- each monster by its casts (BigWigs.modulePrototype:MobCasts): its own bars, with its mark
local casts = {
	volley = { spell = 24099, show = "Volley", option = "volley", seconds = timer.volley, window = 1 },
}

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")--trigger_volley
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event")--trigger_volley
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event")--trigger_volley, trigger_volleyYou
	
	self:ThrottleSync(1, syncName.volley)
	self:MobCasts(casts, "Sanctum Wyrm")
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:Event(msg)
	if string.find(msg, L["trigger_volley"]) then
		self:Sync(syncName.volley)
	end
	
	if self.db.profile.volley and string.find(msg, L["trigger_volleyYou"]) then
		if UnitClass("Player") == "Mage" then
			self:Ability("volley"):Message(L["msg_volley"], "Urgent", false, nil, false)
			self:Ability("volley"):Sound("Info")
		elseif UnitClass("Player") == "Warlock" then
			self:Ability("volley"):Message(L["msg_volley"], "Urgent", false, nil, false)
			self:Ability("volley"):Sound("Info")
		elseif UnitClass("Player") == "Priest" then
			self:Ability("volley"):Message(L["msg_volley"], "Urgent", false, nil, false)
			self:Ability("volley"):Sound("Info")
		end
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.volley then
		self:MobSync(casts.volley)
	end
end


function module:Volley(guid, n, fresh)
	local bar = self:MobLine(L["bar_volley"], guid, n)
	self:RemoveBar(bar)
	self:Ability("volley"):Bar(bar, timer.volley, icon.volley, true, color.volley)
	
	if fresh and UnitClass("Player") == "Shaman" then
		self:Ability("volley"):WarningSign(icon.volley, 0.7)
	end
end
