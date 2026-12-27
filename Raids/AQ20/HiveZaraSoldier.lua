
local module, L = BigWigs:ModuleDeclaration("Hive'Zara Soldier", "Ruins of Ahn'Qiraj")

module.revision = 30040
module.enabletrigger = module.translatedName
module.toggleoptions = {"retaliationgain" , "retaliationhityou"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	retaliationgain = "message sound",
	retaliationhityou = "message sound sign",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)

L:RegisterTranslations("enUS", function() return {
	cmd = "HiveZaraSoldier",

	retaliationgain_cmd = "retaliationgain",
	retaliationgain_name = "Retaliation Gain Alert",
	retaliationgain_desc = "Warn for Retaliation Gain",
	
	retaliationhityou_cmd = "retaliationhityou",
	retaliationhityou_name = "Retaliation Hit You Alert",
	retaliationhityou_desc = "Warn for Retaliation Hit You",
	
	trigger_retaliationGain = "Hive'Zara Soldier gains Retaliation.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	msg_retaliationGain = "Hive'Zara Soldier gains Retaliation!",
	
	trigger_retaliationHitYou = "Hive'Zara Soldier's Retaliation hits you for",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_retaliationHitYou = "STOP KILLING YOURSELF!",
} end )

module.defaultDB = {
	bosskill = nil,
}


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "HiveZaraSoldier",

	retaliationgain_cmd = "retaliationgain",
	retaliationgain_name = "反击风暴获得警报",
	retaliationgain_desc = "警告获得反击风暴",
	
	retaliationhityou_cmd = "retaliationhityou",
	retaliationhityou_name = "反击风暴警报",
	retaliationhityou_desc = "警报反击风暴对你的攻击",
	
	trigger_retaliationGain = "佐拉士兵获得了反击风暴的效果。",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	msg_retaliationGain = "佐拉士兵获得了反击风暴！",
	
	trigger_retaliationHitYou = "佐拉士兵的反击风暴击中你造成",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_retaliationHitYou = "请停止自残！",
} end )
local icon = {
	retaliation = "ability_warrior_challange",
}
local syncName = {
	retaliationGain = "HiveZaraSoldierRetaliationGain"..module.revision,
}

-- each monster by its casts (BigWigs.modulePrototype:MobCasts): its own bars, with its mark
local casts = {
	retaliation = { spell = 22857, show = "RetaliationGain", option = "retaliationgain", window = 2 },
}

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event")--trigger_retaliationGain
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event")--trigger_retaliationHitYou
	
	self:ThrottleSync(2, syncName.retaliationGain)
	self:MobCasts(casts, "Hive'Zara Soldier")
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_retaliationGain"] then
		self:Sync(syncName.retaliationGain)
	
	elseif string.find(msg, L["trigger_retaliationHitYou"]) and self.db.profile.retaliationhityou then
		self:HitYou()
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.retaliationGain then
		self:MobSync(casts.retaliation)
	end
end


function module:RetaliationGain(guid, n, fresh)
	if fresh then
		self:Ability("retaliationgain"):Message(self:MobLine(L["msg_retaliationGain"], guid), "Attention", false, nil, false)
	end
end

function module:HitYou()
	self:Ability("retaliationhityou"):Say("stopattacking"):Message(L["msg_retaliationHitYou"], "Personal", false, nil, false)
	self:Ability("retaliationhityou"):WarningSign(icon.retaliation, 0.7)
	self:Ability("retaliationhityou"):Say("stopattacking"):Sound("Info")
end
