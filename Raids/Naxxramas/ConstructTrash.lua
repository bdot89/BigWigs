local module, L = BigWigs:ModuleDeclaration("Patchwork Golem", "Naxxramas")

module.revision = 20003
module.enabletrigger = { "Patchwork Golem" }
module.toggleoptions = { "warstomp" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	warstomp = "bar countdown",
}
module.trashMod = true

L:RegisterTranslations("enUS", function()
	return {
		cmd = "ConstructTrash",

		warstomp_cmd = "warstomp",
		warstomp_name = "War Stomp",
		warstomp_desc = "Displays a cooldown and an icon for the initial synchronised warstomp.",

		bar_timeToStomp = "Warstomp",
	}
end)

local timer = {
	warstomp = 8,
}

local icon = {
	warstomp = "ability_bullrush"
}

local color = {
	warstomp = "Red",
}

local deathCount = 0
local stompNumber = 1
local lastStomp = 0

function module:OnEnable()
end

function module:OnSetup()
	-- self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
	-- deathCount = 0
	-- stompNumber = 1
	-- lastStomp = 0
end

function module:OnEngage()
	if self.db.profile.warstomp then
		self:Ability("warstomp"):Bar(L["bar_timeToStomp"], timer.warstomp, icon.warstomp, true, color.warstomp)
		self:Ability("warstomp"):Countdown(L["bar_timeToStomp"], timer.warstomp)
	end
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	-- if BigWigs:IsMobDeath(msg, "Patchwork Golem") then
	-- 	deathCount = deathCount + 1
	-- 	if deathCount == 4 then
	-- 		self:SendBossDeathSync()
	-- 	end
	-- end
end

function module:Event(msg)
end
