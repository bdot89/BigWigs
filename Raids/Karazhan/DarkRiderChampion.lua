
local module, L = BigWigs:ModuleDeclaration("Dark Rider Champion", "Karazhan")

module.revision = 30026
module.enabletrigger = module.translatedName
module.toggleoptions = {"reaverstorm"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	reaverstorm = "bar",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Tower of Karazhan"],
	AceLibrary("Babble-Zone-2.2")["Tower of Karazhan"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "darkriderchampion",

	reaverstorm_cmd = "reaverstorm",
	reaverstorm_name = "Reaver Storm Alert",
	reaverstorm_desc = "Warn for Reaver Storm",


	trigger_reaverstorm = "Dark Rider Champion begins to perform Reaver Storm.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_reaverstormCd = "Reaver Storm CD",
	bar_reaverstormCast = "Reaver Storm Cast",
} end )

module.defaultDB = {
	bosskill = nil,
}


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "darkriderchampion",

    reaverstorm_cmd = "reaverstorm",
    reaverstorm_name = "掠夺者风暴警报",
    reaverstorm_desc = "掠夺者风暴施放时进行警告",


    trigger_reaverstorm = "Dark Rider Champion begins to perform Reaver Storm.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_reaverstormCd = "掠夺者风暴冷却",
    bar_reaverstormCast = "掠夺者风暴施放",
} end )
local timer = {
	reaverstormCd = 5.5,
	reaverstormCast = 1.5,
}
local icon = {
	reaverstorm = "Ability_Whirlwind",
}
local color = {
	reaverstormCd = "White",
	reaverstormCast = "Red",
}
local syncName = {
	reaverstorm = "DarkRiderChampionReaverstorm"..module.revision,
}

-- each monster by its casts (BigWigs.modulePrototype:MobCasts): its own bars, with its mark
local casts = {
	reaverstorm = { spell = 57066, action = "START", show = "Reaverstorm", option = "reaverstorm", seconds = timer.reaverstormCast + timer.reaverstormCd, window = 5 },
}

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")--trigger_reaverstorm
	
	self:ThrottleSync(5, syncName.reaverstorm)
	self:MobCasts(casts, "Dark Rider Champion")
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_reaverstorm"] then
		self:Sync(syncName.reaverstorm)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.reaverstorm then
		self:MobSync(casts.reaverstorm)
	end
end


function module:Reaverstorm(guid, n)
	local cast, cd = self:MobLine(L["bar_reaverstormCast"], guid, n), self:MobLine(L["bar_reaverstormCd"], guid, n)
	self:RemoveBar(cd)
	self:Ability("reaverstorm"):Bar(cast, timer.reaverstormCast, icon.reaverstorm, true, color.reaverstormCast)
	self:Ability("reaverstorm"):DelayedBar(timer.reaverstormCast, cd, timer.reaverstormCd, icon.reaverstorm, true, color.reaverstormCd)
end
