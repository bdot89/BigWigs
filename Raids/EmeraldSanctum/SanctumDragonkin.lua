local module, L = BigWigs:ModuleDeclaration("Sanctum Dragonkin", "Emerald Sanctum")

module.revision = 30021
module.enabletrigger = module.translatedName
module.toggleoptions = { "reflect" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	reflect = "bar message sound sign",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Emerald Sanctum"],
	AceLibrary("Babble-Zone-2.2")["Emerald Sanctum"],
}

L:RegisterTranslations("enUS", function()
	return {
		cmd = "SanctumDragonkin",

		reflect_cmd = "reflect",
		reflect_name = "Reflect Alert",
		reflect_desc = "Warn for Reflect",

		trigger_reflect = "Sanctum Dragonkin gains Reflection.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS

		bar_reflect = "Dragonkin Spell Reflect",
		msg_reflect = "Dragonkin Spell Reflect",
		next_reflect = "Dragonkin Next Reflect in",

	}
end)

module.defaultDB = {
	bosskill = nil,
}


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "SanctumDragonkin",

    reflect_cmd = "reflect",
    reflect_name = "反射警报",
    reflect_desc = "圣所龙人获得反射时进行警告",

    trigger_reflect = "圣所龙人获得了反射的效果。",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
        
    bar_reflect = "龙人法术反射",
    msg_reflect = "龙人法术反射",
} end )
local timer = {
	reflect = 5,
}
local icon = {
	reflect = "Spell_Arcane_Blink",
}
local color = {
	reflect = "Blue",
}
local syncName = {
	reflect = "SanctumDragonkinReflect" .. module.revision,
}

-- each monster by its casts (BigWigs.modulePrototype:MobCasts): its own bars, with its mark
local casts = {
	reflect = { spell = 27564, show = "Reflect", option = "reflect", seconds = timer.reflect * 2, window = 1 },
}

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event")--trigger_reflect

	self:ThrottleSync(1, syncName.reflect)
	self:MobCasts(casts, "Sanctum Dragonkin")
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_reflect"] then
		self:Sync(syncName.reflect)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.reflect then
		self:MobSync(casts.reflect)
	end
end

function module:Reflect(guid, n, fresh)
	self:Ability("reflect"):Bar(self:MobLine(L["bar_reflect"], guid, n), timer.reflect, icon.reflect, true, color.reflect)
	local caster = UnitClass("Player") ~= "Warrior" and UnitClass("Player") ~= "Rogue"
	if caster then
		self:Ability("reflect"):DelayedBar(timer.reflect, self:MobLine(L["next_reflect"], guid, n), timer.reflect, icon.reflect, true, color.reflect)
	end

	if fresh and UnitName("Target") ~= nil then
		if BigWigs:IsMob(UnitName("Target"), "Sanctum Dragonkin") then
			if UnitClass("Player") == "Mage" then
				self:Ability("reflect"):WarningSign(icon.reflect, 2)
			elseif UnitClass("Player") == "Warlock" then
				self:Ability("reflect"):WarningSign(icon.reflect, 2)
			end

			self:AbilityFor("reflect", nil, caster):Message(self:MobLine(L["msg_reflect"], guid), "Important", false, nil, false)
			self:AbilityFor("reflect", nil, caster):Sound("Long")
		end
	end
end
