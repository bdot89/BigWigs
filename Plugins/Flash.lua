assert(BigWigs, "BigWigs not found!")

--[[
The icon of the game flashes in the taskbar while the player looks at something else: at the
start of a pull timer, at the end of a break and at a ready check. Nothing when the game is in
front (Windows does not flash the window in use).

Needs ClassicAPI (FlashClientIcon) or UnitXP_SP3 (UnitXP("notify", "taskbarIcon")); without
either it does nothing. From another plugin: BigWigsFlash:Flash()
--]]

local L = AceLibrary("AceLocale-2.2"):new("BigWigsFlash")

L:RegisterTranslations("enUS", function() return {
	["Taskbar flash"] = true,
	["Options for the taskbar flash."] = true,
	["Enable"] = true,
	["When the game is in the background, flash its taskbar icon at a pull timer, at the end of a break and at a ready check. Needs ClassicAPI or UnitXP_SP3; does nothing without them."] = true,
} end)

L:RegisterTranslations("esES", function() return {
	["Taskbar flash"] = "Parpadeo en la barra de tareas",
	["Options for the taskbar flash."] = "Opciones del parpadeo en la barra de tareas.",
	["Enable"] = "Activar",
	["When the game is in the background, flash its taskbar icon at a pull timer, at the end of a break and at a ready check. Needs ClassicAPI or UnitXP_SP3; does nothing without them."] = "Con el juego en segundo plano, su icono parpadea en la barra de tareas al empezar un temporizador de tirar, al final de una pausa y en una comprobación de preparados. Necesita ClassicAPI o UnitXP_SP3; no hace nada sin ellos.",
} end)

L:RegisterTranslations("zhCN", function() return {
	["Taskbar flash"] = "任务栏闪烁",
	["Options for the taskbar flash."] = "任务栏闪烁选项。",
	["Enable"] = "启用",
	["When the game is in the background, flash its taskbar icon at a pull timer, at the end of a break and at a ready check. Needs ClassicAPI or UnitXP_SP3; does nothing without them."] = "游戏在后台时，在开怪倒计时、休息结束和准备确认时闪烁任务栏图标。需要 ClassicAPI 或 UnitXP_SP3；没有它们则不起作用。",
} end)

BigWigsFlash = BigWigs:NewModule(L["Taskbar flash"])
BigWigsFlash.revision = 30212
BigWigsFlash.defaultDB = {
	enable = true,
}
BigWigsFlash.consoleCmd = "flash"
BigWigsFlash.consoleOptions = {
	type = "group",
	name = L["Taskbar flash"],
	desc = L["Options for the taskbar flash."],
	args = {
		enable = {
			type = "toggle",
			name = L["Enable"],
			desc = L["When the game is in the background, flash its taskbar icon at a pull timer, at the end of a break and at a ready check. Needs ClassicAPI or UnitXP_SP3; does nothing without them."],
			order = 1,
			get = function() return BigWigsFlash.db.profile.enable end,
			set = function(v) BigWigsFlash.db.profile.enable = v end,
		},
	},
}

function BigWigsFlash:OnEnable()
	self:RegisterEvent("READY_CHECK", "Flash")
end

function BigWigsFlash:Flash()
	if not self.db.profile.enable then return end
	if type(FlashClientIcon) == "function" then
		pcall(FlashClientIcon)
	elseif BigWigs:HasUnitXP() then
		pcall(UnitXP, "notify", "taskbarIcon")
	end
end
