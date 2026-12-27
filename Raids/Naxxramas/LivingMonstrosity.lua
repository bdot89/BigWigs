
local module, L = BigWigs:ModuleDeclaration("Living Monstrosity", "Naxxramas")

module.revision = 30067
module.enabletrigger = module.translatedName
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.toggleoptions = {"lightningtotem", "autotarget"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	lightningtotem = "message sound sign",
}
module.trashMod = true
module.defaultDB = {
	bosskill = false,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Monstrosity",
	
	lightningtotem_cmd = "lightningtotem",
	lightningtotem_name = "Lightning Totem Alert",
	lightningtotem_desc = "Warn for Lightning Totem summon",
	
	autotarget_cmd = "autotarget",
	autotarget_name = "Auto-Target Lightning Totem",
	autotarget_desc = "Targets the totem automatically upon summon",
	
	
	trigger_totemUp = "Living Monstrosity casts Lightning Totem.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
	msg_totemUp = "Lightning Totem!",
	
	trigger_totemDead = "Lightning Totem dies.",--CHAT_MSG_COMBAT_HOSTILE_DEATH
	msg_totemDead = "Totem is dead =)",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Monstrosity",

    lightningtotem_cmd = "lightningtotem",
    lightningtotem_name = "闪电图腾警报",
    lightningtotem_desc = "召唤闪电图腾时进行警告",

    autotarget_cmd = "autotarget",
    autotarget_name = "自动目标闪电图腾",
    autotarget_desc = "召唤图腾时自动选择为目标",

    trigger_totemUp = "畸形妖开始施放闪电图腾。",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    msg_totemUp = "转火闪电图腾！",

    trigger_totemDead = "闪电图腾死亡了。",--CHAT_MSG_COMBAT_HOSTILE_DEATH
    msg_totemDead = "图腾死了 =)",
} end )
local icon = {
	lightningTotem = "Spell_Nature_Lightning"
}
-- each monster by its casts (BigWigs.modulePrototype:MobCasts): its own bars, with its mark
local casts = {
	totem = { spell = 28294, show = "TotemUp", option = "lightningtotem", window = 0.5 },
}

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Event")--totem up
	-- totem deaths arrive via OnEnemyDeath: Core's SetupModule re-registers
	-- CHAT_MSG_COMBAT_HOSTILE_DEATH after OnEnable, replacing a handler set here
	self:MobCasts(casts, "Living Monstrosity")
end

function module:OnEnemyDeath(msg)
	self:Event(msg)
end

function module:OnSetup()
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:TotemUp(guid, n, fresh)
	if fresh then
		self:Ability("lightningtotem"):Message(self:MobLine(L["msg_totemUp"], guid), "Urgent", false, nil, false)
		self:Ability("lightningtotem"):WarningSign(icon.lightningTotem, 0.7)
	end
end

function module:Event(msg)
	if msg == L["trigger_totemUp"] then
		self:MobSync(casts.totem)
		if self.db.profile.autotarget then
			if UnitClass("Player") == "Rogue" then
				TargetByName(BigWigs:MobName("Lightning Totem"),true)
				--DEFAULT_CHAT_FRAME:AddMessage("Rogue")
			end
			--if UnitClass("Player") == "Paladin" then
			--	DEFAULT_CHAT_FRAME:AddMessage("Paladin")
			--end
			if UnitClass("Player") == "Hunter" then
				TargetByName(BigWigs:MobName("Lightning Totem"),true)
				--DEFAULT_CHAT_FRAME:AddMessage("Hunter")
			end
			if UnitClass("Player") == "Warrior" then
				TargetByName(BigWigs:MobName("Lightning Totem"),true)
				--DEFAULT_CHAT_FRAME:AddMessage("Warrior")
			end
			if UnitClass("Player") == "Mage" then
				TargetByName(BigWigs:MobName("Lightning Totem"),true)
				--DEFAULT_CHAT_FRAME:AddMessage("Mage")
			end
			if UnitClass("Player") == "Warlock" then
				TargetByName(BigWigs:MobName("Lightning Totem"),true)
				--DEFAULT_CHAT_FRAME:AddMessage("Warlock")
			end
		end
	elseif msg == L["trigger_totemDead"] and self.db.profile.lightningtotem then
		self:Ability("lightningtotem"):Message(L["msg_totemDead"], "Urgent", false, nil, false)
	end
end
