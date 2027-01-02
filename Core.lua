------------------------------
--      Are you local?      --
------------------------------

local BZ = AceLibrary("Babble-Zone-2.2")
local BB = AceLibrary("Babble-Boss-2.2")
local L = AceLibrary("AceLocale-2.2"):new("BigWigs")

local surface = AceLibrary("Surface-1.0")

surface:Register("Armory", "Interface\\AddOns\\BigWigs\\Textures\\Armory")
surface:Register("Otravi", "Interface\\AddOns\\BigWigs\\Textures\\otravi")
surface:Register("Smooth", "Interface\\AddOns\\BigWigs\\Textures\\smooth")
surface:Register("Glaze", "Interface\\AddOns\\BigWigs\\Textures\\glaze")
surface:Register("Charcoal", "Interface\\AddOns\\BigWigs\\Textures\\Charcoal")
surface:Register("BantoBar", "Interface\\AddOns\\BigWigs\\Textures\\default")

----------------------------
--      Localization      --
----------------------------

L:RegisterTranslations("enUS", function()
	return {
		["Now on: you lead the raid."] = true,
		["%s mod enabled"] = true,
		["%s engaged!"] = true,
		["%s: timers back after the /reload"] = true, -- the boss
		["%s: timers back, given by %s"] = true, -- the boss, a raider
		["%s has been defeated"] = true, -- "<boss> has been defeated"

		-- AceConsole strings
		["boss"] = true,
		["Bosses"] = true,
		["Options for boss modules."] = true,
		["Options for bosses in %s."] = true, -- "Options for bosses in <zone>"
		["Options for %s (r%s)."] = true, -- "Options for <boss> (<revision>)"
		["plugin"] = true,
		["Plugins"] = true,
		["Options for plugins."] = true,
		["extra"] = true,
		["Extras"] = true,
		["Options for extras."] = true,
		["Test mode"] = true,
		["Keep BigWigs on outside a raid group, to try a boss module alone. Nothing is sent to other players meanwhile; no effect in a raid group. Kept for this character until you turn it off."] = true,
		["Test mode is on: BigWigs stays on outside a raid group and sends nothing to other players there. Turn it off with /bw testmode."] = true,
		["Test mode is off."] = true,
		["Test mode, not sent (%s): %s"] = true,
		["toggle"] = true,
		["Active"] = true,
		["Activate or deactivate this module."] = true,
		["reboot"] = true,
		["rebootall"] = true,
		["Reboot"] = true,
		["Reboot All"] = true,
		["Reboot this module."] = true,
		["debug"] = true,
		["Debugging"] = true,
		["Show debug messages."] = true,
		["Forces the module to reset for everyone in the raid.\n\n(Requires assistant or higher)"] = true,
		["%s has requested forced reboot for the %s module."] = true,
		bosskill_cmd = "kill",
		bosskill_name = "Boss death",
		bosskill_desc = "Announce when boss is defeated",

		-- AceConsole zone commands
		["Zul'Gurub"] = "ZG",
		["Molten Core"] = "MC",
		["Blackwing Lair"] = "BWL",
		["Ahn'Qiraj"] = "AQ40",
		["Ruins of Ahn'Qiraj"] = "AQ20",
		["Onyxia's Lair"] = "Onyxia",
		["Naxxramas"] = "Naxxramas",
		["Emerald Sanctum"] = "EmeraldSanctum",
		["Tower of Karazhan"] = "Karazhan",
		["Karazhan"] = "Karazhan", -- one name for both in Russian, the options group must not depend on which one is found
		["Dire Maul"] = "DireMaul",
		["Blackrock Spire"] = "BlackrockSpire",
		["The Black Morass"] = "BlackMorass",
		["Timbermaw Hold"] = "TMH",
		["Silithus"] = true,
		["Outdoor Raid Bosses"] = "Outdoor",
		["Outdoor Raid Bosses Zone"] = "Outdoor Raid Bosses", -- DO NOT EVER TRANSLATE untill I find a more elegant option

		["Battlegrounds"] = true,
		["Alterac Valley"] = true,
		["Arathi Basin"] = true,

		--Name for exception bosses (neutrals that enable modules)
		["Vaelastrasz the Corrupt"] = true,
		["Lord Victor Nefarius"] = true,
		["Solnius"] = true,
		["Lieutenant General Andorov"] = true,

		["You have slain %s!"] = true,
	}
end)

L:RegisterTranslations("esES", function()
	return {
		["Now on: you lead the raid."] = "Activada ahora: diriges la banda.",
		["%s mod enabled"] = "Módulo de %s activado",
		["%s engaged!"] = "¡Entrando en combate con %s!",
		["%s: timers back after the /reload"] = "%s: temporizadores recuperados tras el /reload",
		["%s: timers back, given by %s"] = "%s: temporizadores recuperados, enviados por %s",
		["%s has been defeated"] = "%s fue derrotado", -- "<boss> has been defeated"

		-- AceConsole strings
		--["boss"] = "jefe",
		["Bosses"] = "Jefes",
		["Options for boss modules."] = "Opciones para módulos del jefe",
		["Options for bosses in %s."] = "Opciones para jefes en %s", -- "Options for bosses in <zone>"
		["Options for %s (r%s)."] = "Opciones para %s (r%s).", -- "Options for <boss> (<revision>)"
		--["plugin"] = "plugin",
		["Plugins"] = "Plugins",
		["Options for plugins."] = "Opciones para plugins",
		--["extra"] = "extra",
		["Extras"] = "Extras",
		["Options for extras."] = "Opciones para extras",
		--["toggle"] = "alternar",
		["Active"] = "Activo",
		["Activate or deactivate this module."] = "Activa o desactiva este módulo",
		--["reboot"] = "reiniciar",
		--["rebootall"] = "reiniciartodos",
		["Reboot"] = "Reiniciar",
		["Reboot All"] = "Reiniciar Todos",
		["Reboot this module."] = "Reinicia este módulo",
		--["debug"] = "depurar",
		["Debugging"] = "Depurando",
		["Show debug messages."] = "Muestra mensajes de depura",
		["Forces the module to reset for everyone in the raid.\n\n(Requires assistant or higher)"] = "Obliga al módulo que se reinicia para todos en la banda.\n\n(Requiere que seas asistente o líder)",
		["%s has requested forced reboot for the %s module."] = "%s solicita un reinicio para el módulo %s",
		--bosskill_cmd = "kill",
		bosskill_name = "Muerte del Jefe",
		bosskill_desc = "Anuncia cuando sea derrotado el jefe",

		-- AceConsole zone commands
		["Zul'Gurub"] = "ZG",
		["Molten Core"] = "NM",
		["Blackwing Lair"] = "GAN",
		["Ahn'Qiraj"] = "AQ40",
		["Ruins of Ahn'Qiraj"] = "AQ20",
		["Onyxia's Lair"] = "Onyxia",
		["Naxxramas"] = "Naxxramas",
		["Emerald Sanctum"] = "EmeraldSanctum",
		["Silithus"] = "Silithus",
		["Outdoor Raid Bosses"] = "Afuera",
		-- ["Outdoor Raid Bosses Zone"] = "Outdoor Raid Bosses", -- DO NOT EVER TRANSLATE untill I find a more elegant option

		--Name for exception bosses (neutrals that enable modules)
		["Vaelastrasz the Corrupt"] = "Vaelastrasz el Corrupto",
		["Lord Victor Nefarius"] = "Lord Victor Nefarius",

		["You have slain %s!"] = "¡Has matado %s!",
	}
end)

L:RegisterTranslations("deDE", function()
	return {
		["Now on: you lead the raid."] = "Jetzt an: Du leitest den Schlachtzug.",
		["%s mod enabled"] = "%s Modul aktiviert",
		["%s engaged!"] = "%s angegriffen!",
		["%s: timers back after the /reload"] = "%s: Timer nach dem /reload wiederhergestellt",
		["%s: timers back, given by %s"] = "%s: Timer wiederhergestellt, gesendet von %s",
		["%s has been defeated"] = "%s wurde besiegt", -- "<boss> has been defeated"

		-- AceConsole strings
		-- ["boss"] = true,
		["Bosses"] = "Bosse",
		["Options for boss modules."] = "Optionen für Boss Module.",
		["Options for bosses in %s."] = "Optionen für Bosse in %s.", -- "Options for bosses in <zone>"
		["Options for %s (r%s)."] = "Optionen für %s (r%s).", -- "Options for <boss> (<revision>)"
		-- ["plugin"] = true,
		["Plugins"] = "Plugins",
		["Options for plugins."] = "Optionen für Plugins.",
		-- ["extra"] = true,
		["Extras"] = "Extras",
		["Options for extras."] = "Optionen für Extras.",
		-- ["toggle"] = true,
		["Active"] = "Aktivieren",
		["Activate or deactivate this module."] = "Aktiviert oder deaktiviert dieses Modul.",
		-- ["reboot"] = true,
		["Reboot"] = "Neustarten",
		["Reboot All"] = "Alles Neustarten",
		["Reboot this module."] = "Startet dieses Modul neu.",
		-- ["debug"] = true,
		["Debugging"] = "Debugging",
		["Show debug messages."] = "Zeige Debug Nachrichten.",
		["Forces the module to reset for everyone in the raid.\n\n(Requires assistant or higher)"] = "Erzwingt dass das Modul für jeden im Raid zurückgesetzt wird.\n\n(Benötigt Schlachtzugleiter oder Assistent)",
		["%s has requested forced reboot for the %s module."] = "%s hat einen Zwangsneustart für das %s-Modul beantragt.",
		-- bosskill_cmd = "kill",
		bosskill_name = "Boss besiegt",
		bosskill_desc = "Melde, wenn ein Boss besiegt wurde.",

		-- AceConsole zone commands
		["Zul'Gurub"] = "ZG",
		["Molten Core"] = "MC",
		["Blackwing Lair"] = "BWL",
		["Ahn'Qiraj"] = "AQ40",
		["Ruins of Ahn'Qiraj"] = "AQ20",
		["Onyxia's Lair"] = "Onyxia",
		["Naxxramas"] = "Naxxramas",
		["Emerald Sanctum"] = "EmeraldSanctum",
		-- ["Silithus"] = true,
		["Outdoor Raid Bosses"] = "Outdoor",
		-- ["Outdoor Raid Bosses Zone"] = "Outdoor Raid Bosses", -- DO NOT EVER TRANSLATE untill I find a more elegant option

		["You have slain %s!"] = "Ihr habt %s getötet!",
	}
end)

L:RegisterTranslations("zhCN", function()
	return {
		["Now on: you lead the raid."] = "当前开启：你是团队领袖。",
		["%s mod enabled"] = "%s 模块已启用",
		["%s engaged!"] = "%s 开战！",
		["%s: timers back after the /reload"] = "%s：/reload 后计时条已恢复",
		["%s: timers back, given by %s"] = "%s：计时条已恢复，由 %s 提供",
		["%s has been defeated"] = "%s 已被击败",

		["boss"] = "boss",
		["Bosses"] = "Boss 模块",
		["Options for boss modules."] = "Boss 模块设置。",
		["Options for bosses in %s."] = "%s 的 Boss 模块设置。",
		["Options for %s (r%s)."] = "%s (r%s) 的设置。",
		["plugin"] = "插件",
		["Plugins"] = "插件模块",
		["Options for plugins."] = "插件模块设置。",
		["extra"] = "额外",
		["Extras"] = "额外功能",
		["Options for extras."] = "额外功能设置。",
		["Test mode"] = "测试模式",
		["Keep BigWigs on outside a raid group, to try a boss module alone. Nothing is sent to other players meanwhile; no effect in a raid group. Kept for this character until you turn it off."] = "不在团队中时也保持 BigWigs 启用，用于单独测试 Boss 模块。期间不会向其他玩家发送任何信息；在团队中无效。此角色会一直保留该设置，直到你将其关闭。",
		["Test mode is on: BigWigs stays on outside a raid group and sends nothing to other players there. Turn it off with /bw testmode."] = "测试模式已开启：不在团队中时 BigWigs 保持启用，且不会向其他玩家发送任何信息。使用 /bw testmode 关闭。",
		["Test mode is off."] = "测试模式已关闭。",
		["Test mode, not sent (%s): %s"] = "测试模式，未发送（%s）：%s",
		["toggle"] = "切换",
		["Active"] = "启用",
		["Activate or deactivate this module."] = "启用或停用此模块。",
		["reboot"] = "重启",
		["rebootall"] = "重启全部",
		["Reboot"] = "重启",
		["Reboot All"] = "重启全部",
		["Reboot this module."] = "重启此模块。",
		["debug"] = "调试",
		["Debugging"] = "调试",
		["Show debug messages."] = "显示调试信息。",
		["Forces the module to reset for everyone in the raid.\n\n(Requires assistant or higher)"] = "强制重置团队中所有人的模块。\n\n(需要助理或更高权限)",
		["%s has requested forced reboot for the %s module."] = "%s 请求强制重启 %s 模块。",
		bosskill_cmd = "kill",
		bosskill_name = "Boss 死亡",
		bosskill_desc = "当 Boss 被击败时通告",

		["Zul'Gurub"] = "ZG",
		["Molten Core"] = "MC",
		["Blackwing Lair"] = "BWL",
		["Ahn'Qiraj"] = "AQ40",
		["Ruins of Ahn'Qiraj"] = "AQ20",
		["Onyxia's Lair"] = "Onyxia",
		["Naxxramas"] = "Naxxramas",
		["Emerald Sanctum"] = "EmeraldSanctum",
		["Tower of Karazhan"] = "Karazhan",
		["Dire Maul"] = "DireMaul",
		["Blackrock Spire"] = "BlackrockSpire",
		["The Black Morass"] = "BlackMorass",
		["Silithus"] = "Silithus",
		["Outdoor Raid Bosses"] = "Outdoor",
		["Outdoor Raid Bosses Zone"] = "Outdoor Raid Bosses",

		["Battlegrounds"] = "战场",
		["Alterac Valley"] = "Alterac Valley",
		["Arathi Basin"] = "Arathi Basin",

		["Vaelastrasz the Corrupt"] = "堕落的瓦拉斯塔兹",
		["Lord Victor Nefarius"] = "维克多·奈法里奥斯领主",
		["Solnius"] = "索尔纽斯",
		["Lieutenant General Andorov"] = "安多洛夫中将",

		["You have slain %s!"] = "你击杀了 %s！",
	}
end)


---------------------------------
--      Addon Declaration      --
---------------------------------

BigWigs = AceLibrary("AceAddon-2.0"):new("AceEvent-2.0", "AceDebug-2.0", "AceModuleCore-2.0", "AceConsole-2.0", "AceDB-2.0", "AceHook-2.1")
BigWigs:SetModuleMixins("AceDebug-2.0", "AceEvent-2.0", "CandyBar-2.2")
BigWigs:RegisterDB("BigWigsDB", "BigWigsDBPerChar")
BigWigs.cmdtable = {
	type = "group",
	handler = BigWigs,
	args = {
		[L["boss"]] = {
			type = "group",
			name = L["Bosses"],
			desc = L["Options for boss modules."],
			order = 1,
			args = {},
			disabled = function()
				return not BigWigs:IsActive()
			end,
		},
		[L["plugin"]] = {
			type = "group",
			name = L["Plugins"],
			desc = L["Options for plugins."],
			order = 2,
			args = {},
			disabled = function()
				return not BigWigs:IsActive()
			end,
		},
		[L["extra"]] = {
			type = "group",
			name = L["Extras"],
			desc = L["Options for extras."],
			order = 3,
			args = {},
			disabled = function()
				return not BigWigs:IsActive()
			end,
		},
		["editlayout"] = {
			type = "execute",
			name = "Edit Layout",
			order = 4,
			desc = "Edit frame layout and alert sizes",
			func = function()
				BigWigs:EditLayout()
			end,
			disabled = function()
				return not BigWigs:IsActive()
			end,
		},
		["priest"] = {
			type = "execute",
			name = "Priest Healer Profile",
			order = 5,
			desc = "Optimize BigWigs for Priest Healers (compact bars, no screen flash, clutter disabled).",
			func = function()
				BigWigs:ConfirmHealerProfile()
			end,
		},
		["test"] = {
			type = "execute",
			name = "Test / Preview",
			order = 6,
			desc = "Start or stop a test of BigWigs timer bars, messages, and warning icons.",
			func = function()
				if BigWigsTest and not BigWigs:IsModuleActive(BigWigsTest) then
					BigWigs:ToggleModuleActive(BigWigsTest, true)
				end
				if BigWigsTest and BigWigsTest.BigWigs_Test then
					BigWigsTest:BigWigs_Test()
				else
					BigWigs:TriggerEvent("BigWigs_Test")
				end
			end,
		},
		["preview"] = {
			type = "execute",
			name = "Preview Bars & Layout",
			order = 7,
			desc = "Preview timer bars, messages, and layout.",
			func = function()
				if BigWigsTest and not BigWigs:IsModuleActive(BigWigsTest) then
					BigWigs:ToggleModuleActive(BigWigsTest, true)
				end
				if BigWigsTest and BigWigsTest.BigWigs_Test then
					BigWigsTest:BigWigs_Test()
				else
					BigWigs:TriggerEvent("BigWigs_Test")
				end
			end,
		},
		["testmode"] = {
			type = "toggle",
			name = L["Test mode"],
			order = 8,
			desc = L["Keep BigWigs on outside a raid group, to try a boss module alone. Nothing is sent to other players meanwhile; no effect in a raid group. Kept for this character until you turn it off."],
			get = function() return BigWigs.db.char.testmode and true or false end,
			set = function(v) BigWigs:SetTestMode(v) end,
		},
	}
}
BigWigs:RegisterChatCommand({ "/bw", "/BigWigs" }, BigWigs.cmdtable)

-- What shows a debuff on a player stays at most this many seconds after its fight when the
-- debuff's end isn't seen (Plugins/PlayerDebuffs.lua, Areas.lua, WorldIcons.lua).
BigWigs.DEBUFF_KEPT_MAX = 30

------------------------------
--    Altered aura lines    --
------------------------------
-- Some addons (Cursive) change the client's sentences for a first aura application, for
-- every addon: "You are afflicted by Living Bomb (1)." instead of "... Living Bomb.", in
-- English on any client. The triggers comparing the whole line would never match. So a line
-- made from a changed sentence is put back in the client's own one before a module gets it.
-- Real stacks ("(2)" and more) come from other sentences and are left alone.
-- The sentences are read here, when BigWigs loads: before Cursive, in alphabetical order.
local AURA_SENTENCES = { "AURAADDEDSELFHARMFUL", "AURAADDEDSELFHELPFUL", "AURAADDEDOTHERHARMFUL", "AURAADDEDOTHERHELPFUL" }
local auraSentence = {}  -- global's name -> the client's own sentence
local auraPattern = {}   -- changed sentence -> pattern that reads it, or false
for _, name in ipairs(AURA_SENTENCES) do
	local s = getglobal(name)
	-- (changed before BigWigs loaded: the count is taken off)
	if type(s) == "string" then auraSentence[name] = string.gsub(s, " ?%(1%)", "") end
end

local function auraPatternOf(sentence)
	local p = auraPattern[sentence]
	if p == nil then
		-- (only plain "%s": an order like "%2$s" is not read)
		local _, args = string.gsub(sentence, "%%", "")
		local _, plain = string.gsub(sentence, "%%s", "")
		p = args == plain and "^" .. string.gsub(string.gsub(sentence, "([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"), "%%s", "(.+)") .. "$"
		auraPattern[sentence] = p
	end
	return p
end

local lastAuraLine, lastAuraClean
-- The line as the client says it without those addons, or nil when it is not a changed one.
function BigWigs:OriginalAuraLine(msg)
	local changed
	for _, name in ipairs(AURA_SENTENCES) do
		if auraSentence[name] and getglobal(name) ~= auraSentence[name] then changed = true end
	end
	if not changed or type(msg) ~= "string" then return nil end
	if msg == lastAuraLine then return lastAuraClean or nil end -- (several modules get the same line)
	lastAuraLine, lastAuraClean = msg, false
	for _, name in ipairs(AURA_SENTENCES) do
		local now = getglobal(name)
		if auraSentence[name] and type(now) == "string" and now ~= auraSentence[name] then
			local pattern = auraPatternOf(now)
			local found, _, a, b
			if pattern then found, _, a, b = string.find(msg, pattern) end
			if found then
				lastAuraClean = string.format(auraSentence[name], a, b)
				return lastAuraClean
			end
		end
	end
	return nil
end

-- Does one of the module's own triggers need the count of this line? (an armor debuff read
-- with "%((.+)%)": it matches the line with "(1)" and not without)
local countTriggers = {} -- module -> its texts with a parenthesis
local function readsCount(module, msg, clean)
	local list = countTriggers[module]
	if not list then
		list = {}
		countTriggers[module] = list
		local locale = AceLibrary("AceLocale-2.2"):new("BigWigs" .. (module.translatedName or module:ToString()))
		local ok, iterate, texts = pcall(locale.GetIterator, locale)
		if ok then
			for _, text in iterate, texts do
				if type(text) == "string" and string.find(text, "(", 1, true) then table.insert(list, text) end
			end
		end
	end
	for _, text in ipairs(list) do
		if msg == text then return true end
		-- (pcall: a bar's text is not always a valid pattern)
		local ok, found = pcall(string.find, msg, text)
		if ok and found and not string.find(clean, text) then return true end
	end
	return false
end

-- what a module gets for this combat line
function BigWigs:AuraLineFor(module, msg)
	local clean = self:OriginalAuraLine(msg)
	if not clean or readsCount(module, msg, clean) then return msg end
	return clean
end

-- Every module and plugin registers its spell lines through here. On a client that is not in English,
-- the lines of the combat log and the yells are put into English on the way (CombatLines.lua).
local function registerEvent(self, event, method, once)
	local handler = method
	if type(method) ~= "string" and type(method) ~= "function" then handler = event end
	local aura = type(event) == "string" and string.find(event, "^CHAT_MSG_SPELL_") and not string.find(event, "_AURA_GONE_")
	local kind = type(event) == "string" and BigWigs.CombatLineKind and BigWigs:CombatLineKind(event)
	if (aura or kind) and (type(handler) == "function" or type(self[handler]) == "function") then
		if type(method) == "boolean" or type(method) == "number" then once = method end
		method = function(msg, a2, a3, a4, a5, a6, a7, a8, a9)
			if aura then msg = BigWigs:AuraLineFor(self, msg) end
			local english
			if kind then msg, english = BigWigs:EnglishLineFor(self, kind, msg) end
			if type(handler) == "function" then
				handler(msg, a2, a3, a4, a5, a6, a7, a8, a9)
				if english then handler(english, a2, a3, a4, a5, a6, a7, a8, a9) end
			elseif self[handler] then
				self[handler](self, msg, a2, a3, a4, a5, a6, a7, a8, a9)
				if english then self[handler](self, english, a2, a3, a4, a5, a6, a7, a8, a9) end
			end
		end
	end
	-- (the name of the handler, for Reload.lua)
	self.eventMethods = self.eventMethods or {}
	self.eventMethods[event] = type(handler) == "string" and handler or nil
	return AceLibrary("AceEvent-2.0").RegisterEvent(self, event, method, once)
end
-- (on each module: the library's own RegisterEvent comes before modulePrototype's)
local newModule = BigWigs.NewModule
function BigWigs:NewModule(name, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local module = newModule(self, name, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	module.RegisterEvent = registerEvent
	return module
end

-- AceEvent drops every event registration of a module when it is disabled. The events a boss
-- module registered in OnRegister are those it hears while waiting for its boss (the part of
-- the zone it starts in, a yell...): they are noted once, by RegisterModule, and put back here.
local function noteWaitingEvents(module)
	for event, objects in pairs(AceLibrary("AceEvent-2.0").registry) do
		if type(event) == "string" and objects[module] then
			module.waitingEvents = module.waitingEvents or {}
			module.waitingEvents[event] = objects[module]
		end
	end
end
local function hearWaitingEvents(module)
	if not module.waitingEvents then return end
	for event, method in pairs(module.waitingEvents) do
		-- (the handler OnEnable gave the same event stays)
		if not module:IsEventRegistered(event) then
			AceLibrary("AceEvent-2.0").RegisterEvent(module, event, method)
		end
	end
end

-- Every module goes on and off through here. automatic: true when it is not the player who
-- turns the module off (boss dead, BigWigs turned off...). One stopped by hand hears nothing
-- until it is started again, by hand or by its boss (a target, another raider's sync): the
-- zone must not start it.
local toggleModuleActive = BigWigs.ToggleModuleActive
function BigWigs:ToggleModuleActive(module, state, automatic)
	local active = toggleModuleActive(self, module, state)
	if active == nil then return end -- nothing changed, or the module is not started yet
	if type(module) == "string" then module = self:GetModule(module) end
	if type(module.IsBossModule) == "function" and module:IsBossModule() then
		module.stoppedByHand = not active and not automatic or nil
		if active then
			hearWaitingEvents(module)
			self:SetupModule(module:ToString())
			-- Test mode only: started in the middle of a fight, the module looks for its boss
			-- without waiting for the next pull. In a raid this would start the timers late, for
			-- every raider whose module is not engaged (the engage sync): a /reload is enough.
			if self:InTestMode() and UnitAffectingCombat("player") then
				module:ScheduleEvent(module:ToString() .. "_CheckInCombat", module.CheckForEngage, 0, module)
			end
		elseif automatic and self:IsActive() then
			hearWaitingEvents(module)
		end
		if not active then
			if BigWigsCreatureAppear then BigWigsCreatureAppear:StopOwner(module) end
			if BigWigsCreatureWatch then BigWigsCreatureWatch:StopOwner(module) end
			if BigWigsGroundLines then BigWigsGroundLines:StopOwner(module) end
		end
	end
	return active
end
BigWigs.debugFrame = ChatFrame1
BigWigs.revision = tonumber(GetAddOnMetadata("BigWigs", "X-Revision")) or 0
BigWigs.markUnitsWhenNotRaidLeader = false -- true: clients that are neither raid leader nor assistant try to mark too (see CanMarkRaid)

-- the profile overwrites the user's settings: nothing changes until "Apply" is clicked
function BigWigs:ConfirmHealerProfile()
	StaticPopupDialogs["BigWigsHealerProfileDialog"] = {
		text = "Apply the Priest Healer Profile?\n\nIt replaces your settings for bars, messages, common auras, chat blocking, spell requests and warning signs, and turns some plugins on or off. This cannot be undone.",
		button1 = "Apply",
		button2 = CANCEL or "Cancel",
		OnAccept = function()
			BigWigs:OptimizeHealerProfile()
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3, -- avoid some UI taint, see http://www.wowace.com/announcements/how-to-avoid-some-ui-taint/
	}
	StaticPopup_Show("BigWigsHealerProfileDialog")
end

function BigWigs:OptimizeHealerProfile()
	if not self:IsActive() then
		self:ToggleActive(true)
	end

	-- 1. Configure Bars: compact, clean anchor, no screen flashes, no jumping
	if BigWigsBars and BigWigsBars.db and BigWigsBars.db.profile then
		BigWigsBars.db.profile.scale = 0.85
		BigWigsBars.db.profile.width = 185
		BigWigsBars.db.profile.height = 14
		BigWigsBars.db.profile.growup = false
		BigWigsBars.db.profile.texture = "BantoBar"
		BigWigsBars.db.profile.posx = 960
		BigWigsBars.db.profile.posy = 700
		BigWigsBars.db.profile.emphasize = true
		BigWigsBars.db.profile.emphasizeMove = false
		BigWigsBars.db.profile.emphasizeFlash = false
		if BigWigsOnYou then BigWigsOnYou.db.profile.flash = false end
		BigWigsBars.db.profile.emphasizeScale = 1.05
		BigWigsBars.db.profile.duration = 0.5
		BigWigsBars.db.profile.intervalbar = true
		if BigWigsBars.frames and BigWigsBars.frames.anchor then
			BigWigsBars.frames.anchor:ClearAllPoints()
			BigWigsBars.frames.anchor:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 960, 700)
		end
	end

	-- 2. Configure Messages: compact, clean top-center anchor
	if BigWigsMessages and BigWigsMessages.db and BigWigsMessages.db.profile then
		BigWigsMessages.db.profile.scale = 0.85
		BigWigsMessages.db.profile.usecolors = true
		BigWigsMessages.db.profile.posx = 650
		BigWigsMessages.db.profile.posy = 720
		if BigWigsMessages.frames and BigWigsMessages.frames.anchor then
			BigWigsMessages.frames.anchor:ClearAllPoints()
			BigWigsMessages.frames.anchor:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 650, 720)
		end
		if BigWigsMessages.msgframe then
			BigWigsMessages.msgframe:SetScale(0.85)
		end
	end

	-- 3. Configure Common Auras: keep tank & dispel defensives, silence toy & portal spam
	if BigWigsCommonAuras and BigWigsCommonAuras.db and BigWigsCommonAuras.db.profile then
		local cap = BigWigsCommonAuras.db.profile
		cap.fearward = true
		cap.shieldwall = true
		cap.laststand = true
		cap.lifegivinggem = true
		cap.challengingshout = true
		cap.challengingroar = true
		cap.spiritlink = true
		cap.di = true
		cap.bop = true
		cap.powerinfusion = true
		cap.lip = true
		cap.portal = false
		cap.wormhole = false
		cap.orange = false
		cap.soulwell = false
		cap.shutdown = false
		cap.invis = false
		cap.deepwood = false
		cap.broadcast = false
		cap.aq40artifact = false
		cap.aq40insignia = false
	end

	-- 4. Configure BossBlock: suppress chat and emote clutter during encounters
	if BigWigsBossBlock and BigWigsBossBlock.db and BigWigsBossBlock.db.profile then
		local bbp = BigWigsBossBlock.db.profile
		bbp.hideraidchat = true
		bbp.hideraidwarnchat = true
		bbp.hideraidwarn = true
		bbp.hideraidsay = true
		bbp.hidetells = true
	end

	-- 5. Configure Spell Requests: disable floating button frames
	if BigWigsSpellRequests and BigWigsSpellRequests.db and BigWigsSpellRequests.db.profile then
		local srp = BigWigsSpellRequests.db.profile
		srp.showrequestsframe = false
		srp.showcooldownsframe = false
		srp.barDuration = 4
	end

	-- 6. Configure Warning Sign: compact and clean
	if BigWigsWarningSign and BigWigsWarningSign.db and BigWigsWarningSign.db.profile then
		local wsp = BigWigsWarningSign.db.profile
		wsp.scale = 0.65
		wsp.alpha = 0.75
		wsp.posx = 640
		wsp.posy = 560
	end

	-- 7. Disable noisy non-healer plugins (not Target Monitor: it starts the boss modules, when
	-- the boss is targeted). They are back after a /reload.
	local noiseModules = {
		"MageTools",
		"Tranq",
		"Zombie Food",
		"Threat",
		"Resist Check",
		"Combat Announcement",
	}
	for _, modName in ipairs(noiseModules) do
		if self:HasModule(modName) and self:IsModuleActive(modName) then
			self:ToggleModuleActive(modName, false)
		end
	end

	-- 8. Ensure essential plugins are active
	local essentialPlugins = {
		"Bars",
		"Messages",
		"Colors",
		"Sounds",
		"BossBlock",
		"Common Auras",
		"WarningSign",
		"Range",
		"Proximity",
	}
	for _, plugName in ipairs(essentialPlugins) do
		if self:HasModule(plugName) and not self:IsModuleActive(plugName) then
			self:ToggleModuleActive(plugName, true)
		end
	end

	DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[BigWigs]|r Profile optimized for |cffffd100Priest Healer|r! Visual clutter reduced, timers slimmed, and screen flashes disabled.")
end

function BigWigs:EditLayout()
	BigWigsBars:BigWigs_ShowAnchors()
	BigWigsMessages:BigWigs_ShowAnchors()
	BigWigsWarningSign:ShowAnchor()
	if BigWigsOnYou:HasZone() then BigWigsOnYou:ShowAnchor() end
	if BigWigsPulltimer.db.profile.bignumbers then BigWigsPullMedallion:ShowAnchor() end

	-- if mage show mage tools anchor
	local _, englishClass = UnitClass("player");
	if englishClass == "MAGE" then
		BigWigsMageTools:ShowAnchors()
	end
end

function BigWigs:DebugMessage(msg, module)
	if not msg then
		msg = ""
	end
	local prefix = "|cfB34DFFf[BigWigs Debug]|r - ";
	local core = BigWigs
	local debugFrame = DEFAULT_CHAT_FRAME
	if module then
		if module.core then
			core = module.core
		end
		if module.debugFrame then
			debugFrame = self.debugFrame
		end
	end

	if core:IsDebugging() then
		(debugFrame or DEFAULT_CHAT_FRAME):AddMessage(prefix .. msg)
	end
end

--------------------------------
--      Module Prototype      --
--------------------------------

-- do not override
BigWigs.modulePrototype.core = BigWigs
BigWigs.modulePrototype.debugFrame = ChatFrame1
BigWigs.modulePrototype.engaged = false
BigWigs.modulePrototype.bossSync = nil -- "Ouro"

-- override
BigWigs.modulePrototype.revision = 1 -- To be overridden by the module!
BigWigs.modulePrototype.started = false
BigWigs.modulePrototype.zonename = nil -- AceLibrary("Babble-Zone-2.2")["Ahn'Qiraj"]
BigWigs.modulePrototype.enabletrigger = nil -- boss
BigWigs.modulePrototype.wipemobs = nil -- adds that will be considered in CheckForEngage
BigWigs.modulePrototype.toggleoptions = nil -- {"sweep", "sandblast", "scarab", -1, "emerge", "submerge", -1, "berserk", "bosskill"}
BigWigs.modulePrototype.proximityYards = nil -- 11.11: players this close (edge to edge) are shown, see Plugins/Proximity.lua
BigWigs.modulePrototype.proximityFilter = nil -- function(unit) return UnitPowerType(unit) == 0 end
BigWigs.modulePrototype.proximityCheck = nil -- function(unit): a check of its own, only without proximityYards
BigWigs.modulePrototype.proximitySilent = nil -- false

-- do not override
function BigWigs.modulePrototype:IsBossModule()
	return self.zonename and self.enabletrigger and true
end
-- do not override
function BigWigs.modulePrototype:DebugMessage(msg)
	self.core:DebugMessage(msg, self)
end
-- do not override
function BigWigs.modulePrototype:OnInitialize()
	-- Unconditionally register, this shouldn't happen from any other place
	-- anyway.
	self.core:RegisterModule(self.name, self)
end

-- override
function BigWigs.modulePrototype:OnSetup()
end
function BigWigs.modulePrototype:OnEngage()
end
function BigWigs.modulePrototype:OnDisengage()
end

-- do not override
function BigWigs.modulePrototype:Engage()
	self:DebugMessage("Engage() " .. self:ToString())
	-- after a /reload in the fight: its timers are coming back (Reload.lua), not starting again
	if BigWigsReload:Holds(self) then
		BigWigsReload:NotePull(self)
		return
	end

	if not BigWigs:IsActive() then
		BigWigs:ToggleActive(true)
	end

	if not BigWigs:IsModuleActive(self) then
		BigWigs:EnableModule(self:ToString())
	end

	if self.bossSync and not self.engaged then
		self.engaged = true
		self:Message(string.format(L["%s engaged!"], self.translatedName), "Positive")

		BigWigsBossRecords:StartBossfight(self)

		self.storedPlayerMarks = {}

		-- store initial marks for disengage
		self.initialPlayerMarks = {}
		self.recentlyUsedMarks = {}

		if BigWigs:CanMarkRaid() then
			for i = 1, GetNumRaidMembers() do
				local playerUnit = "raid" .. i
				local playerName = UnitName(playerUnit)
				if playerName then
					self.initialPlayerMarks[playerName] = GetRaidTargetIndex(playerUnit) or 0
				end
			end
		end

		self:OnEngage()
		BigWigsReload:NoteEngage(self)
	end
end
function BigWigs.modulePrototype:Disengage()
	if BigWigs:IsModuleActive(self) then
		self.engaged = false
		self.started = false

		-- what shows a debuff on a player stays until the debuff is over, after the boss's
		-- death too: first note which bars and signs do (see PlayerDebuff)
		if BigWigsPlayerDebuffs then
			BigWigsPlayerDebuffs:OnFightEnd(self)
		end

		self:CancelAllScheduledEvents()
		self.sayCountdowns = nil
		self.countdowns = nil
		if BigWigsCreatureAppear then BigWigsCreatureAppear:StopOwner(self) end
		if BigWigsCreatureWatch then BigWigsCreatureWatch:StopOwner(self) end
		if BigWigsGroundLines then BigWigsGroundLines:StopOwner(self) end

		-- marks following mobs' targets (StartTargetMarks) come off the players
		if self.targetMarks then
			for key in pairs(self.targetMarks) do self:StopTargetMarks(key) end
		end

		self:RemoveIcon(true)
		if not (BigWigsPlayerDebuffs and BigWigsWarningSign and BigWigsPlayerDebuffs:KeepsSign(BigWigsWarningSign:GetShown())) then
			self:RemoveWarningSign("", true)
		end
		BigWigsBars:Disable(self)

		self:RemoveProximity()

		if BigWigsWorldMarkers then
			BigWigsWorldMarkers:OnFightEnd(self)
		end

		-- (areas and icons showing a debuff on a player, spec.aura and spec.debuff, stay
		-- until it fades: the debuff outlives the mob that put it)
		if BigWigsAreas then
			BigWigsAreas:RemoveOwner(self, true)
		end
		if BigWigsWorldIcons then
			BigWigsWorldIcons:HideOwner(self, true)
		end

		-- marks the module put on players go back (see SetRaidTargetForPlayer), then
		-- the other raid members get the mark they wore at the pull
		local handled = {}
		if self.storedPlayerMarks then
			for player in pairs(self.storedPlayerMarks) do
				handled[player] = true
			end
			self:RestoreAllRaidTargets()
		end
		if self.initialPlayerMarks then
			for player in pairs(self.initialPlayerMarks) do
				if not handled[player] and not BigWigs:IsMarkedByAnother(self, player) then
					self:RestoreInitialRaidTargetForPlayer(player)
				end
			end
			self.initialPlayerMarks = {}
		end

		self.recentlyUsedMarks = {}

		-- texts about a monster told by its GUID (MobText)
		for text, who in pairs(self.mobTexts or {}) do
			if string.sub(who, 1, 2) == "0x" then self.mobTexts[text] = nil end
		end
		for _, cast in pairs(self.mobCastSpells or {}) do
			cast.slots, cast.seen, cast.told = nil, nil, nil
		end

		self:OnDisengage()
	end
end
function BigWigs.modulePrototype:Victory()
	if self.engaged then
		if self.db.profile.bosskill then
			self:Message(string.format(L["%s has been defeated"], self.translatedName), "Bosskill", nil)
			--Screenshot()
		end

		BigWigsBossRecords:EndBossfight(self)

		self:DebugMessage("Boss dead, disabling module [" .. self:ToString() .. "].")
		self.core:DisableModule(self:ToString())
	end
end
function BigWigs.modulePrototype:Disable()
	self.castEventUnits = nil

	self:Disengage()
	self.core:ToggleModuleActive(self, false, true)
end

-- synchronize functions
function BigWigs.modulePrototype:GetEngageSync()
	return "BossEngaged"
end

function BigWigs.modulePrototype:SendEngageSync()
	if self.bossSync then
		--self:TriggerEvent("BigWigs_SendSync", "BossEngaged "..self:ToString())
		self:Sync(self:GetEngageSync() .. " " .. self.bossSync)
	end
end

function BigWigs.modulePrototype:GetBossDeathSync()
	return "BossDeath"
end
function BigWigs.modulePrototype:SendBossDeathSync()
	if self.bossSync then
		--self:TriggerEvent("BigWigs_SendSync", "Bosskill "..self.bossSync)
		self:Sync(self:GetBossDeathSync() .. " " .. self.bossSync)
	end
end

-- Raid marks the modules put on players
-- -------------------------------------
-- Marks come from the raid leader's and the assistants' clients (the server refuses
-- them from anyone else; BigWigs.markUnitsWhenNotRaidLeader lets every client try).
-- Several of them run the same module at once, so every step checks what the raid
-- shows rather than trusting what this client did:
-- * SetRaidTargetForPlayer(player, mark) remembers the mark the player wore. A player
--   who already wore `mark` (or got it from another BigWigs client first) has nothing
--   to give back on this client. When `mark` is taken from another raid member, that
--   member is remembered too. A second mark on the same player keeps the first
--   remembered mark, unless someone changed it in between.
-- * RestorePreviousRaidTargetForPlayer(player) gives the remembered mark back only if
--   the player still wears the module's mark: a mark put in the meantime (by a player,
--   another module, or another BigWigs client that restored first) is left alone. A
--   remembered mark now worn by another raid member is not taken from them (the
--   module's mark is just removed). The member the mark was taken from gets it back if
--   it is free and they wear none.
-- * At the end of the fight (Disengage) the marks still placed are given back the same
--   way, then the raid members get the mark they wore at the pull (initialPlayerMarks).
-- Marks on mobs are not remembered.
function BigWigs:CanMarkRaid()
	if IsRaidLeader() or IsRaidOfficer() or BigWigs.markUnitsWhenNotRaidLeader then
		return true
	end
	return false
end

local function raidUnitOf(player)
	if not player then return nil end
	for i = 1, GetNumRaidMembers() do
		if UnitName("raid" .. i) == player then
			return "raid" .. i
		end
	end
	return nil
end

local function raidMarkOf(unit)
	return GetRaidTargetIndex(unit) or 0
end

-- the raid member (other than `except`) wearing `mark`
local function raidHolderOf(mark, except)
	if not mark or mark == 0 then return nil end
	for i = 1, GetNumRaidMembers() do
		local unit = "raid" .. i
		local name = UnitName(unit)
		if name and name ~= except and GetRaidTargetIndex(unit) == mark then
			return name
		end
	end
	return nil
end

-- Which marks are taken
-- ---------------------
-- DP_GetRaidTargets (DucielPerf after 1.2) gives the wearer of the 8 marks in one call,
-- mobs nobody targets included. It was never checked in a group, so it is only believed
-- where the game agrees: SuperWoW's "mark1".."mark8" units and GetRaidTargetIndex on the
-- wearer. One contradiction, or no SuperWoW, and the raid is gone through as before.
-- The client also keeps the mark of a mob that died or despawned: such a mark is free,
-- or a raid would run out of them after a few packs.
local markHolders, markTaken = {}, {} -- reused

-- fills markTaken[1..8]; false when the reading is missing or can't be believed
local function readTakenMarks()
	if type(DP_GetRaidTargets) ~= "function" or not SUPERWOW_VERSION then return false end
	for mark = 1, 8 do markHolders[mark] = nil end
	local ok, n = pcall(DP_GetRaidTargets, markHolders)
	if not ok or type(n) ~= "number" then return false end
	for mark = 1, 8 do
		local guid = markHolders[mark]
		if guid ~= false and type(guid) ~= "string" then return false end
		local okMark, shown, wearer = pcall(UnitExists, "mark" .. mark)
		if okMark and shown then
			if not guid then return false end
			if type(wearer) == "string" and string.upper(wearer) ~= string.upper(guid) then return false end
		end
		markTaken[mark] = false
		if guid then
			local okUnit, known = pcall(UnitExists, guid)
			known = okUnit and known
			if known then
				local okIndex, index = pcall(GetRaidTargetIndex, guid)
				if not okIndex or index ~= mark then return false end
			end
			-- a raid member keeps their mark dead or out of sight
			markTaken[mark] = (known and not UnitIsDead(guid)) or raidHolderOf(mark) ~= nil
		end
	end
	return true
end

-- used[mark] = true for every mark worn: read from the DLL (returns true), else by the
-- raid members and their targets
local function addUsedMarks(used)
	if readTakenMarks() then
		for mark = 1, 8 do
			if markTaken[mark] then used[mark] = true end
		end
		return true
	end
	for i = 1, GetNumRaidMembers() do
		local ok, mark = pcall(GetRaidTargetIndex, "raid" .. i)
		if ok and mark then used[mark] = true end
		-- (for a unit that is not there, the client answers the first mark nobody wears)
		if UnitExists("raid" .. i .. "target") then
			ok, mark = pcall(GetRaidTargetIndex, "raid" .. i .. "target")
			if ok and mark then used[mark] = true end
		end
	end
	return false
end

-- GetRaidTargetIndex only changes when the server answers: a mark this client has
-- just taken off someone still shows on them for a moment.
local releasedMarks = {} -- [mark] = { name, time, mark given to them instead }

local function justReleased(mark, name)
	local r = releasedMarks[mark]
	return r and r[1] == name and GetTime() - r[2] < 2
end

-- store[player] = { mark = mark put (0 once another of our marks took it from them),
--   was = that mark then, prev = mark to give back (nil: nothing to give back),
--   before = mark they showed when it was put, time = when,
--   taken = { [mark] = who it was taken from: a raid member's name or a mob's GUID } }
local mobMarksTaken = {} -- [mark] = { GUID, time }: just chosen by PickRaidMark off a mob

local function rememberTaken(rec, mark, who)
	rec.taken = rec.taken or {}
	rec.taken[mark] = who
end

-- `rec` gets the mark another record of ours had: who it was taken from goes along
local function passTaken(rec, other, mark)
	if other.taken and other.taken[mark] then
		rememberTaken(rec, mark, other.taken[mark])
		other.taken[mark] = nil
	end
end

-- `mark` goes back to who it was taken from, if they wear none now and it is free.
-- except: a player being given another mark right now, who still shows this one.
local function giveMarkBack(store, mark, who, except)
	if string.sub(who, 1, 2) == "0x" then
		-- a mob: only a living one in sight, and when the DLL tells that the mark is free
		if not readTakenMarks() then return end
		local ok, exists = pcall(UnitExists, who)
		if not ok or not exists or UnitIsDead(who) or GetRaidTargetIndex(who) then return end
		local worn = markTaken[mark] and UnitName(markHolders[mark])
		if markTaken[mark] and (not worn or worn ~= except) then return end
		pcall(SetRaidTarget, who, mark)
		return
	end
	local unit = raidUnitOf(who)
	if not unit then return end
	local now = raidMarkOf(unit)
	if now ~= 0 and not (justReleased(now, who) and releasedMarks[now][3] == 0) then
		-- they wear another of our marks meanwhile: theirs comes back after it
		local rec = store and store[who]
		if rec and rec.prev == 0 and (now == rec.mark or now == rec.was) then rec.prev = mark end
		return
	end
	local holder = raidHolderOf(mark, except)
	if not holder or justReleased(mark, holder) then
		SetRaidTarget(unit, mark)
	end
end

-- A mark for a new effect
-- -----------------------
-- A mark BigWigs puts matters more than one put before the fight: a free mark is taken
-- while there is one, then the least important of the others, in the game's order (Star 1
-- first ... Skull 8 last). Never one BigWigs itself has in use.

-- own[mark] = true for the marks of BigWigs in use: worn by the player they were put on, or
-- put less than 2 s ago (the server's answer may be on its way)
local function addStoreMarks(own, store)
	for player, rec in pairs(store) do
		if rec.mark and rec.mark ~= 0 and not own[rec.mark] then
			local unit = raidUnitOf(player)
			if unit and (raidMarkOf(unit) == rec.mark or GetTime() - rec.time < 2) then
				own[rec.mark] = true
			end
		end
	end
end

local function addOwnMarks(own, module)
	for _, other in BigWigs:IterateModules() do
		if other == module or BigWigs:IsModuleActive(other) then
			if other.storedPlayerMarks then addStoreMarks(own, other.storedPlayerMarks) end
			for _, state in pairs(other.targetMarks or {}) do
				for _, mark in pairs(state.mark) do own[mark] = true end
			end
		end
	end
	if BigWigsRaidIcon then
		for _, store in pairs(BigWigsRaidIcon:PlacedMarks()) do addStoreMarks(own, store) end
	end
end

-- the mark for `module` to put: candidates = the marks it accepts, in its order of
-- preference; kept = { [mark] = true }: never to give; worn = list of marks known to be worn.
-- Then, when nothing was free: who to give it back to later (or nil), and true.
function BigWigs:PickRaidMark(module, candidates, kept, worn)
	local used, accepted = {}, {}
	local read = addUsedMarks(used)
	for _, mark in ipairs(worn or {}) do used[mark] = true end
	addOwnMarks(kept, module)
	for _, mark in ipairs(candidates) do
		if not used[mark] and not kept[mark] then return mark end
		accepted[mark] = true
	end
	for mark = 1, 8 do
		if accepted[mark] and not kept[mark] then
			local who = raidHolderOf(mark)
			-- (a player out of the raid is not given theirs back)
			if not who and read and markHolders[mark] and not UnitIsPlayer(markHolders[mark]) then
				who = markHolders[mark]
				mobMarksTaken[mark] = { who, GetTime() }
			elseif who and justReleased(mark, who) then
				who = nil -- our own mark, coming off them right now
			end
			return mark, who, true
		end
	end
	return nil
end

function BigWigs:PlaceRaidMark(store, player, mark)
	if not store or not player or not self:CanMarkRaid() then
		return false
	end
	if type(mark) == "string" then
		mark = self:RaidTargetLookup(mark)
	end
	mark = tonumber(mark)
	if not mark then
		return false
	end
	local unit = raidUnitOf(player)
	if not unit then
		return false
	end

	local current = raidMarkOf(unit)
	local rec = store[player]
	if rec then
		-- already marked here: keep the first remembered mark, unless someone changed it
		if current ~= rec.mark and current ~= rec.was and current ~= mark then
			rec.prev = current
			rec.taken = nil
		end
	else
		rec = {}
		store[player] = rec
		if current ~= mark then
			rec.prev = current
		end
	end

	if mark ~= 0 and current ~= mark then
		local holder = raidHolderOf(mark, player)
		if holder and not justReleased(mark, holder) then
			local other = store[holder]
			if other and (other.mark == mark or other.was == mark) then
				-- our own mark moves on: that player gets theirs back later all the same
				other.was = mark
				other.mark = 0
				passTaken(rec, other, mark)
			else
				rememberTaken(rec, mark, holder)
			end
		elseif not holder and mobMarksTaken[mark] and GetTime() - mobMarksTaken[mark][2] < 1 then
			rememberTaken(rec, mark, mobMarksTaken[mark][1])
		end
		mobMarksTaken[mark] = nil
	end

	-- the same mark put on another player a moment ago, the server not having answered yet
	-- (they still show the mark they wore before): it moves on as well
	if mark ~= 0 then
		for name, other in pairs(store) do
			if name ~= player and other.mark == mark and other.before ~= mark and GetTime() - other.time < 2 then
				local otherUnit = raidUnitOf(name)
				if otherUnit and raidMarkOf(otherUnit) == other.before then
					other.was = mark
					other.mark = 0
					if rec.taken and rec.taken[mark] then
						if other.taken then other.taken[mark] = nil end
					else
						passTaken(rec, other, mark)
					end
				end
			end
		end
	end

	rec.mark = mark
	rec.was = nil
	rec.before = current
	rec.time = GetTime()
	SetRaidTarget(unit, mark)
	return true
end

function BigWigs:RestoreRaidMark(store, player)
	local rec = store and player and store[player]
	if not rec then
		return false
	end
	store[player] = nil
	if not self:CanMarkRaid() then
		return false
	end

	local restored = false
	local unit = raidUnitOf(player)
	if unit then
		local current = raidMarkOf(unit)
		if current == rec.mark or (rec.was and current == rec.was) then
			local prev = rec.prev
			if prev and prev ~= 0 then
				local holder = raidHolderOf(prev, player)
				if holder and not justReleased(prev, holder) then
					prev = 0 -- given to someone else meanwhile: leave it to them
				end
			end
			if prev and prev ~= current then
				SetRaidTarget(unit, prev)
				if current ~= 0 then
					releasedMarks[current] = { player, GetTime(), prev }
				end
				restored = true
			end
		end
	end

	-- who the mark was taken from gets it back, if free and they wear none
	for mark, who in pairs(rec.taken or {}) do
		giveMarkBack(store, mark, who, restored and player or nil)
	end

	return restored
end

-- gives back every mark still placed from `store`
function BigWigs:RestoreAllRaidMarks(store)
	if not store then return end
	local players = {}
	for player in pairs(store) do
		table.insert(players, player)
	end
	for _, player in ipairs(players) do
		self:RestoreRaidMark(store, player)
	end
end

-- does this player wear a mark another running module put on them?
function BigWigs:IsMarkedByAnother(module, player)
	local unit = raidUnitOf(player)
	local current = unit and raidMarkOf(unit)
	if not current or current == 0 then
		return false
	end
	if BigWigsRaidIcon and BigWigsRaidIcon:HasPlaced(player, current) then
		return true
	end
	for _, other in self:IterateModules() do
		local rec = other ~= module and other.storedPlayerMarks and other.storedPlayerMarks[player]
		if rec and rec.mark == current and self:IsModuleActive(other) then
			return true
		end
	end
	return false
end

function BigWigs.modulePrototype:SetRaidTargetForPlayer(player, mark)
	if not player or not BigWigs:CanMarkRaid() then
		return false
	end
	self.storedPlayerMarks = self.storedPlayerMarks or {}
	self.initialPlayerMarks = self.initialPlayerMarks or {}
	-- a player not seen at the pull: their mark now is the one to restore at the end
	-- (unless they already wear `mark`: another BigWigs client was first)
	if self.initialPlayerMarks[player] == nil and not self.storedPlayerMarks[player] then
		local unit = raidUnitOf(player)
		local wanted = mark
		if type(wanted) == "string" then
			wanted = BigWigs:RaidTargetLookup(wanted)
		end
		if unit and raidMarkOf(unit) ~= wanted then
			self.initialPlayerMarks[player] = raidMarkOf(unit)
		end
	end
	return BigWigs:PlaceRaidMark(self.storedPlayerMarks, player, mark)
end

function BigWigs.modulePrototype:RestorePreviousRaidTargetForPlayer(player)
	return BigWigs:RestoreRaidMark(self.storedPlayerMarks, player)
end

-- an effect jumping from one player to another takes its mark along
function BigWigs.modulePrototype:PassRaidTarget(from, to)
	local store = self.storedPlayerMarks
	local rec = store and store[from]
	if not rec or not rec.mark or rec.mark == 0 or from == to then return false end
	local mark, taken = rec.mark, rec.taken
	rec.taken = nil
	self:RestorePreviousRaidTargetForPlayer(from)
	local done = self:SetRaidTargetForPlayer(to, mark)
	for m, who in pairs(taken or {}) do
		if not done then
			giveMarkBack(store, m, who, from)
		elseif who ~= to then
			rememberTaken(store[to], m, who)
		end
	end
	return done
end

-- The player a watched creature targets (WatchCreature) wears `mark`; the one before, `marked`,
-- gets theirs back. Returns the player now marked, or nil.
-- e.g. ouroMarked = self:MarkCreatureTarget(creature, 8, ouroMarked)
function BigWigs.modulePrototype:MarkCreatureTarget(creature, mark, marked)
	local name = creature.targetName
	if not name or name == marked then return marked end
	if marked then self:RestorePreviousRaidTargetForPlayer(marked) end
	return self:SetRaidTargetForPlayer(name, mark) and name or nil
end

-- gives back every mark this module still has on players
function BigWigs.modulePrototype:RestoreAllRaidTargets()
	BigWigs:RestoreAllRaidMarks(self.storedPlayerMarks)
end

local MARKS_DOWN, MARKS_UP = { 8, 7, 6, 5, 4, 3, 2, 1 }, { 1, 2, 3, 4, 5, 6, 7, 8 }
-- A mark to put with SetRaidTargetForPlayer: a free one, from Skull down to Star (reverse:
-- from Star up), else the least important of those worn (see PickRaidMark). nil when every
-- mark is excluded or one of BigWigs' own in use.
-- player: who it is for; with no free mark, the one this module has on them is kept.
-- worn: list of marks the module knows to be worn (they are taken last).
function BigWigs.modulePrototype:GetAvailableRaidMark(excludeMarks, reverse, player, worn)
	excludeMarks = excludeMarks or {}
	local keptMarks = {}
	local currentTime = GetTime()

	-- Initialize recentlyUsedMarks if needed
	if not self.recentlyUsedMarks then
		self.recentlyUsedMarks = {}
	end

	-- Excluded marks
	for _, mark in ipairs(excludeMarks) do
		local markIndex = type(mark) == "string" and BigWigs:RaidTargetLookup(mark) or mark
		if markIndex then
			keptMarks[markIndex] = true
		end
	end
	local rec = player and self.storedPlayerMarks and self.storedPlayerMarks[player]
	local own = {}
	if rec then addStoreMarks(own, { [player] = rec }) end
	local theirs = rec and own[rec.mark] and not keptMarks[rec.mark] and rec.mark

	-- Recently used marks (within the last second)
	for mark, timestamp in pairs(self.recentlyUsedMarks) do
		if currentTime - timestamp < 1 then
			keptMarks[mark] = true
		end
	end

	local mark, _, taken = BigWigs:PickRaidMark(self, reverse and MARKS_UP or MARKS_DOWN, keptMarks, worn)
	if theirs and (not mark or taken) then
		mark = theirs
	end
	if mark then
		self.recentlyUsedMarks[mark] = currentTime
	end
	return mark
end

function BigWigs.modulePrototype:RestoreInitialRaidTargetForPlayer(player)
	if not BigWigs:CanMarkRaid() then
		return false
	end
	local initial = self.initialPlayerMarks and self.initialPlayerMarks[player]
	if not initial then
		return false
	end
	local unit = raidUnitOf(player)
	if not unit or raidMarkOf(unit) == initial then
		return false
	end
	SetRaidTarget(unit, initial)
	return true
end


-- event handler
local yellTriggers = {} -- [i] = {yell, bossmod}
function BigWigs.modulePrototype:RegisterYellEngage(yell)
	-- Bosses with Yells as Engagetrigger should go through even when the bossmod isn't active yet.
	tinsert(yellTriggers, { yell, self })
end
function BigWigs:CHAT_MSG_MONSTER_YELL(msg)
	for i = 1, table.getn(yellTriggers) do
		local yell = yellTriggers[i][1]
		local mod = yellTriggers[i][2]
		if string.find(BigWigs.EnglishLineFor and self:EnglishLineFor(mod, "YELL", msg) or msg, yell) then
			-- enable and engage
			self:EnableModule(mod:ToString())
			--self:TriggerEvent("BigWigs_SendSync", "BossEngaged "..self:ToString())
			mod:DebugMessage(mod:ToString() .. " CHAT_MSG_MONSTER_YELL Engage")
			mod:SendEngageSync()
		end
	end
end
BigWigs:RegisterEvent("CHAT_MSG_MONSTER_YELL")

-- name -> true for the boss (enabletrigger) and its wipemobs, made once per module.
-- (This used to append the wipemobs into module.enabletrigger itself on every check,
-- every 0.5 s while waiting for the pull, so a table enabletrigger grew without end,
-- and built a new table and raid unit strings each time.)
local RAID_TARGET_UNITS = {}
for i = 1, 40 do RAID_TARGET_UNITS[i] = "raid" .. i .. "target" end
local function engageMobs(module)
	local t, a = module.enabletrigger, module.wipemobs
	if not t then return nil end
	local c = module.engageMobsCache
	if c and c.trigger == t and c.wipe == a then return c.names end
	local names = {}
	local function add(mob)
		for _, name in ipairs(BigWigs:MobNames(mob)) do names[name] = true end
	end
	if type(t) == "string" then add(t) else for _, v in pairs(t) do add(v) end end
	if type(a) == "string" then add(a) elseif a then for _, v in pairs(a) do add(v) end end
	module.engageMobsCache = { trigger = t, wipe = a, names = names }
	return names
end

-- (the boss and its wipemobs, under every name they may have here: name -> true)
function BigWigs:EngageMobs(module)
	return engageMobs(module)
end

function BigWigs:CheckForEngage(module)
	if module and module:IsBossModule() and not module.engaged then
		local function IsBossInCombat()
			local t = engageMobs(module)
			if not t then
				return false
			end

			if UnitExists("target") and UnitAffectingCombat("target") and t[UnitName("target") or ""] then
				return true
			end

			local num = GetNumRaidMembers()
			for i = 1, num do
				local raidUnit = RAID_TARGET_UNITS[i]
				if UnitExists(raidUnit) and UnitAffectingCombat(raidUnit) and t[UnitName(raidUnit) or ""] then
					return true
				end
			end
			return false
		end

		local inCombat = IsBossInCombat()
		if inCombat and BigWigsReload:Holds(module) then
			BigWigsReload:NotePull(module)
			inCombat = false
		end
		local running = module:IsEventScheduled(module:ToString() .. "_CheckStart")
		if inCombat then
			module:DebugMessage("Scan returned true, engaging [" .. module:ToString() .. "].")
			module:CancelScheduledEvent(module:ToString() .. "_CheckStart")
			module:Engage()
			module:SendEngageSync()
		elseif not running then
			module:ScheduleRepeatingEvent(module:ToString() .. "_CheckStart", module.CheckForEngage, .5, module)
		end
	end
end
function BigWigs.modulePrototype:CheckForEngage()
	BigWigs:CheckForEngage(self)
end

-- someone of the raid is alive, and someone is in combat
function BigWigs:IsRaidFighting()
	local alive, combat = not UnitIsDeadOrGhost("player"), UnitAffectingCombat("player")
	for i = 1, GetNumRaidMembers() do
		if alive and combat then return true end
		local raidUnit = "raid" .. i
		if UnitExists(raidUnit) then
			alive = alive or not UnitIsDeadOrGhost(raidUnit)
			combat = combat or UnitAffectingCombat(raidUnit)
		end
	end
	return alive and combat and true or false
end

function BigWigs:CheckForWipe(module)
	if module and module:IsBossModule() then
		-- prevent reset from someone outside the instance
		if not self:ZoneIsTrigger(module, GetRealZoneText()) then
			return
		end

		--module:DebugMessage("BigWigs." .. module:ToString() .. ":CheckForWipe()")

		-- start wipe check in regular intervals
		local running = module:IsEventScheduled(module:ToString() .. "_CheckWipe")
		if not running then
			module:DebugMessage("CheckForWipe not running")
			module:ScheduleRepeatingEvent(module:ToString() .. "_CheckWipe", module.CheckForWipe, 5, module)
			return
		end

		if not self:IsRaidFighting() then
			module:DebugMessage("Wipe detected for module [" .. module:ToString() .. "].")
			module:CancelScheduledEvent(module:ToString() .. "_CheckWipe")
			self:TriggerEvent("BigWigs_RebootModule", module:ToString())
		end
	end
end

function BigWigs.modulePrototype:CheckForWipe()
	BigWigs:CheckForWipe(self)
end

function BigWigs.modulePrototype:OnFriendlyDeath(msg)
end

-- don't override
function BigWigs.modulePrototype:CHAT_MSG_COMBAT_FRIENDLY_DEATH(msg)
	self:OnFriendlyDeath(msg)
	self:CheckForWipe()
end

-- Is a mob with one of these names (a name, a list, or a name -> true table) alive and
-- in combat? Looks at the target, mouseover, the pet's, party's and raid's targets, and
-- with SuperWoW (a GUID as a unit) at the mobs with a nameplate and, with DucielPerf,
-- at every mob within 100 yards.
local MOB_UNITS = { "target", "mouseover", "pettarget" }
for i = 1, 4 do tinsert(MOB_UNITS, "party" .. i .. "target") end
for i = 1, 40 do tinsert(MOB_UNITS, "raid" .. i .. "target") end

-- `wanted`: the names asked for; `set`: with every name the game may give these mobs
local function mobNameSet(names)
	local wanted, set = {}, {}
	if type(names) == "string" then
		wanted[names] = true
	elseif type(names) == "table" then
		for k, v in pairs(names) do
			if type(v) == "string" then wanted[v] = true elseif v == true then wanted[k] = true end
		end
	end
	for mob in pairs(wanted) do
		for _, name in ipairs(BigWigs:MobNames(mob)) do set[name] = true end
	end
	return set, wanted
end

-- set (optional): only if its name is one of these
local function guidMobInCombat(guid, set)
	if set then
		local ok, name = pcall(UnitName, guid)
		if not ok or not name or not set[name] then return false end
	end
	local okDead, dead = pcall(UnitIsDead, guid)
	local okCombat, combat = pcall(UnitAffectingCombat, guid)
	return okDead and okCombat and combat and not dead and true or false
end

function BigWigs:IsMobInCombat(names)
	local set, wanted = mobNameSet(names)
	for i = 1, table.getn(MOB_UNITS) do
		local unit = MOB_UNITS[i]
		local name = UnitName(unit)
		if name and set[name] and UnitAffectingCombat(unit) and not UnitIsDead(unit) then
			return true
		end
	end
	if not SUPERWOW_VERSION then return false end
	local guids, n = self:GetNameplateGuids()
	for i = 1, n or 0 do
		if guidMobInCombat(guids[i], set) then return true end
	end
	if BigWigsAreas and BigWigsAreas.FindNearbyCreatures then
		for name in pairs(wanted) do
			local found = BigWigsAreas:FindNearbyCreatures(name, 100)
			for i = 1, table.getn(found) do
				-- (no name to compare: it may have been found by its number)
				if guidMobInCombat(found[i]) then return true end
			end
		end
	end
	return false
end

-- module.multipleMobs: mobs that come several at a time under the names in enabletrigger
-- (most trash modules, Skeram and his images). The death of one of them ends the module
-- only when no other one is still alive and in combat; the check runs half a second
-- after the death line, once the dead mob shows as dead. Otherwise the module stays
-- active until the last one dies or the wipe check resets it.
function BigWigs:CheckForLastMobDeath(module)
	if self:IsModuleActive(module) and not self:IsMobInCombat(module.enabletrigger) then
		module:SendBossDeathSync()
	end
end

-- Is msg the death line of this mob? The killing blow of the player has its own sentence:
-- the client's (SELFKILLOTHER); our translation of it differs on some clients (zhCN...).
local function isDeathLine(msg, mob)
	for _, name in ipairs(BigWigs:MobNames(mob)) do
		if msg == string.format(UNITDIESOTHER, name)
			or msg == name .. " dies." or msg == "You have slain " .. name .. "!" -- (CombatLines.lua)
			or msg == string.format(L["You have slain %s!"], name)
			or (SELFKILLOTHER and msg == string.format(SELFKILLOTHER, name)) then
			return true
		end
	end
	return false
end

-- the module's own mob or, with multipleMobs, any of those in enabletrigger
local function isModuleMobDeath(msg, module)
	if isDeathLine(msg, module.translatedName or module:ToString()) then return true end
	if module.multipleMobs and type(module.enabletrigger) == "table" then
		for _, name in pairs(module.enabletrigger) do
			if isDeathLine(msg, name) then return true end
		end
	end
	return false
end

function BigWigs:CheckForBossDeath(msg, module)
	if module and module:IsBossModule() then
		if isModuleMobDeath(msg, module) then
			if module.multipleMobs then
				module:ScheduleEvent(module:ToString() .. "_LastMobDeath", self.CheckForLastMobDeath, 0.5, self, module)
			else
				module:SendBossDeathSync()
			end
		end
	end
end

function BigWigs.modulePrototype:CheckForBossDeath(msg)
	BigWigs:CheckForBossDeath(msg, self)
end

function BigWigs.modulePrototype:OnEnemyDeath(msg)
end

-- don't override
function BigWigs.modulePrototype:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	self:OnEnemyDeath(msg)
	self:CheckForBossDeath(msg)
end

-- override
function BigWigs.modulePrototype:BigWigs_RecvSync(sync, rest, nick)
end

-- test function
function BigWigs.modulePrototype:Test()
	BigWigs:Print("No tests defined for module " .. self:ToString())
end

if SUPERWOW_STRING or SetAutoloot then
	function BigWigs.modulePrototype:RegisterUnitCastEvent()
		if not self:IsEventRegistered("UNIT_CASTEVENT") then
			self:RegisterEvent("UNIT_CASTEVENT", function(casterGuid, targetGuid, eventType, spellId, castTime)
				if self.castEventUnits then
					local unitName = UnitName(casterGuid)

					-- registered under its English name, met under the client's
					if unitName and not self.castEventUnits[unitName] then
						for name in pairs(self.castEventUnits) do
							if BigWigs:IsMob(unitName, name) then unitName = name break end
						end
					end

					if unitName and self.castEventUnits[unitName] then
						local callback = self.castEventUnits[unitName]
						if type(callback) == "function" then
							callback(self, casterGuid, targetGuid, eventType, spellId, castTime)
						elseif type(callback) == "string" and type(self[callback]) == "function" then
							self[callback](self, casterGuid, targetGuid, eventType, spellId, castTime)
						else
							DEFAULT_CHAT_FRAME:AddMessage("Invalid callback for unit " .. unitName)
							self.castEventUnits[unitName] = nil
						end
					end
				end
			end)
		end
	end

	function BigWigs.modulePrototype:RegisterCastEventsForUnitName(unitName, callback)
		self:RegisterUnitCastEvent()

		if not self.castEventUnits then
			self.castEventUnits = {}
		end

		if not self.castEventUnits[unitName] then
			self.castEventUnits[unitName] = callback
		end
	end
end

-- GUIDs of the units that have a nameplate, for the boss modules that look for
-- mobs nobody targets (marking). Returns `guids, n`: guids[1..n] are "0x..."
-- strings; the table is reused call after call, read it before calling again.
-- ClassicAPI: its plates are units "nameplateN", announced by NAME_PLATE_UNIT_ADDED
-- and _REMOVED; the slots in use are kept from those events, so a call reads
-- UnitGUID on them only (no table built). Else (plain client): every child of
-- WorldFrame, whose GetName(1) is its unit's GUID with SuperWoW.
do
	local guidList = {}
	local listSize = 0      -- entries the last call left in guidList
	local plateSlots = {}   -- slot number -> true while "nameplate<slot>" is shown
	local plateTokens = {}  -- slot number -> "nameplate<slot>", built once
	local maxSlot = 0
	local classicPlates = type(C_NamePlate) == "table" and type(C_NamePlate.GetNamePlateForUnit) == "function"
		and type(UnitGUID) == "function"

	local function plateToken(slot)
		local token = plateTokens[slot]
		if not token then
			token = "nameplate" .. slot
			plateTokens[slot] = token
		end
		return token
	end

	local function slotOf(unit)
		if type(unit) ~= "string" then return nil end
		local _, _, n = string.find(unit, "^nameplate(%d+)$")
		return n and tonumber(n)
	end

	-- the plates already shown when this file loads (/reload) sent no ADDED to us
	local PROBE_SLOTS = 64
	local function probeSlots()
		for slot = 1, PROBE_SLOTS do
			local ok, exists = pcall(UnitExists, plateToken(slot))
			if ok and exists then
				plateSlots[slot] = true
				if slot > maxSlot then maxSlot = slot end
			end
		end
	end

	-- the GUID in the "0x" + 16 upper-case hex digits form DucielPerf and SuperWoW
	-- give, so that a mob found both ways is the same table key
	local function normalGuid(guid)
		if type(guid) ~= "string" then return nil end
		local head = string.sub(guid, 1, 2)
		if head ~= "0x" and head ~= "0X" then return nil end
		local digits = string.upper(string.sub(guid, 3))
		local len = string.len(digits)
		if len < 16 then digits = string.rep("0", 16 - len) .. digits end
		return "0x" .. digits
	end

	if classicPlates then
		local plateWatch = CreateFrame("Frame")
		plateWatch:RegisterEvent("NAME_PLATE_UNIT_ADDED")
		plateWatch:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
		plateWatch:RegisterEvent("PLAYER_ENTERING_WORLD")
		plateWatch:SetScript("OnEvent", function()
			if event == "PLAYER_ENTERING_WORLD" then
				for slot in pairs(plateSlots) do plateSlots[slot] = nil end
				probeSlots()
				return
			end
			local slot = slotOf(arg1)
			if not slot then return end
			if event == "NAME_PLATE_UNIT_ADDED" then
				plateSlots[slot] = true
				if slot > maxSlot then maxSlot = slot end
			else
				plateSlots[slot] = nil
			end
		end)
		probeSlots()
	end

	function BigWigs:GetNameplateGuids()
		local n = 0
		if classicPlates then
			for slot = 1, maxSlot do
				if plateSlots[slot] then
					local token = plateToken(slot)
					local ok, guid = pcall(UnitGUID, token)
					guid = ok and normalGuid(guid)
					if not guid and SUPERWOW_VERSION then
						-- not a "0x" GUID: the plate's frame, read as without ClassicAPI
						local okFrame, frame = pcall(C_NamePlate.GetNamePlateForUnit, token)
						if okFrame and frame and frame.GetName then
							local okName, g = pcall(frame.GetName, frame, 1)
							if okName and type(g) == "string" and string.sub(g, 1, 2) == "0x" then guid = g end
						end
					end
					if guid then
						n = n + 1
						guidList[n] = guid
					end
				end
			end
		else
			local frames = { WorldFrame:GetChildren() }
			for _, frame in ipairs(frames) do
				if frame.GetName then
					local ok, guid = pcall(frame.GetName, frame, 1)
					if ok and type(guid) == "string" and string.sub(guid, 1, 2) == "0x" then
						n = n + 1
						guidList[n] = guid
					end
				end
			end
		end
		for i = n + 1, listSize do guidList[i] = nil end
		listSize = n
		return guidList, n
	end
end

------------------------------
--      Unit distances      --
------------------------------

-- Range checks measure the exact distance in yards with the UnitXP_SP3 mod when it is
-- loaded, and fall back on the client's CheckInteractDistance brackets otherwise.
-- UnitXP_SP3 is detected the way the other addons do it (PallyPower, Rinse, AutoMarker):
-- pcall(UnitXP, "nop", "nop") only succeeds with the UnitXP() of the mod.
do
	local hasUnitXP = pcall(UnitXP, "nop", "nop")

	-- yards of the CheckInteractDistance brackets: 1 inspect, 2 trade, 3 duel, 4 follow
	local interactYards = { 10, 11.11, 9.9, 28 }
	BigWigs.interactYards = interactYards

	-- the bracket used without UnitXP_SP3 for a check of the given yards
	local function bracketFor(yards)
		if yards < 10.5 then return 3 end
		if yards < 20 then return 2 end
		return 4
	end

	function BigWigs:HasUnitXP()
		return hasUnitXP
	end

	-- distance in yards between unit and the player (or other), nil without UnitXP_SP3
	-- or when it can't be measured (unit missing, too far away to be known)
	function BigWigs:GetUnitDistance(unit, other)
		if not hasUnitXP or not unit then return nil end
		local ok, distance = pcall(UnitXP, "distanceBetween", other or "player", unit)
		if ok and type(distance) == "number" and distance >= 0 then return distance end
		return nil
	end

	-- distance in yards from the player's centre to the unit's, nil when it can't be measured: for a
	-- blast around a monster, whose reach the server does not add to the radius for players.
	-- (GetUnitDistance takes both reaches off, several yards for a big boss.)
	function BigWigs:GetCenterDistance(unit)
		if not unit then return nil end
		if type(DP_UnitWorldPosition) == "function" then
			local ok, x, y, z = pcall(DP_UnitWorldPosition, unit)
			local okMe, px, py, pz = pcall(DP_UnitWorldPosition, "player")
			if ok and okMe and x and y and z and px and py and pz then
				return math.sqrt((x - px) * (x - px) + (y - py) * (y - py) + (z - pz) * (z - pz))
			end
		end
		if not hasUnitXP then return nil end
		local ok, distance = pcall(UnitXP, "distanceBetween", "player", unit, "Gaussian")
		if ok and type(distance) == "number" and distance >= 0 then return distance end
		return nil
	end

	-- whether unit is within yards of the player. Without UnitXP_SP3, the
	-- CheckInteractDistance bracket fallbackIndex (else the one closest to yards) decides.
	function BigWigs:IsUnitInRange(unit, yards, fallbackIndex)
		local distance = self:GetUnitDistance(unit)
		if distance then return distance <= yards end
		if CheckInteractDistance(unit, fallbackIndex or bracketFor(yards)) then return true end
		return false
	end

	-- drop-in for CheckInteractDistance(unit, index): the bracket's yards, measured
	-- exactly with UnitXP_SP3, the bracket itself without it
	function BigWigs:CheckInteractDistance(unit, index)
		return self:IsUnitInRange(unit, interactYards[index] or 28, index)
	end
end

------------------------------
--      Provided API      --
------------------------------

local delayPrefix = "ScheduledEventPrefix"

function BigWigs.modulePrototype:Sync(sync)
	self:TriggerEvent("BigWigs_SendSync", sync)
end
function BigWigs.modulePrototype:DelayedSync(delay, sync)
	self:ScheduleEvent(delayPrefix .. "Sync" .. self:ToString() .. sync, "BigWigs_SendSync", delay, sync)
end
function BigWigs.modulePrototype:CancelDelayedSync(sync)
	self:CancelScheduledEvent(delayPrefix .. "Sync" .. self:ToString() .. sync)
end
-- the throttle is per sync name and argument; nameOnly: per name only (see Plugins/Comm.lua)
function BigWigs.modulePrototype:ThrottleSync(throttle, sync, nameOnly)
	self:TriggerEvent("BigWigs_ThrottleSync", sync, throttle, nameOnly)
end

-- `ability` (the last argument of these functions, given by self:Ability(...):Message(...) and the
-- like, see Abilities.lua): what the player chose for it applies. Without it: nothing changes.
function BigWigs.modulePrototype:Message(text, priority, noRaidSay, sound, broadcastOnly, ability)
	if ability then
		priority = BigWigs:AbilitySetting(ability, "color") or priority
		if not broadcastOnly then
			sound = BigWigs:AbilitySound(ability, sound)
			if BigWigs:AbilitySetting(ability, "message") == false then
				-- not on this screen; what the raid leader's client tells the raid stays
				if sound ~= false then self:TriggerEvent("BigWigs_Sound", sound) end
				broadcastOnly = true
			end
		end
	end
	self:TriggerEvent("BigWigs_Message", text, priority, noRaidSay, sound, broadcastOnly, self)
end
function BigWigs.modulePrototype:DelayedMessage(delay, text, priority, noRaidSay, sound, broadcastOnly, ability)
	if ability then
		return self:ScheduleEvent(delayPrefix .. "Message" .. self:ToString() .. text, self.Message, delay, self, text, priority, noRaidSay, sound, broadcastOnly, ability)
	end
	return self:ScheduleEvent(delayPrefix .. "Message" .. self:ToString() .. text, "BigWigs_Message", delay, text, priority, noRaidSay, sound, broadcastOnly, self)
end
-- An alert about the player themselves (issue #210, Plugins/OnYou.lua): large text, frame around the
-- screen, a sound of its own.
--   self:Ability("bomb", player):OnYou(L["msg_bombYou"], player .. L["msg_bomb"], "Urgent")
-- in the place of the Message, for everyone: the player it is about gets `you` in large letters and not the
-- usual message; the others get `other` as a usual message (nil: nothing). UnderYou: the same with the sound
-- of what is on the ground under them. Without a player given to Ability, it is about this one.
-- noRaidSay, sound: as for Message, of the usual message. sound = "own": the usual message had none but the
-- voice the module plays beside it (Sound("RunAway")): with "Their own sound" off, that voice alone. Raid warnings say `other` (else `you`), as before.
-- With the large text turned off the usual message comes back: `other`, else `you`.
function BigWigs.modulePrototype:OnYou(you, other, priority, noRaidSay, sound, ability, under)
	local alert = BigWigsOnYou
	self.shownOnYou = nil
	local own = alert and alert:HasSound()
	if sound == "own" then sound = false elseif sound == false then own = nil end
	if ability and ability.me == false then
		if other then self:Message(other, priority, noRaidSay, sound, nil, ability) end
		return
	end
	if not alert or ability and BigWigs:AbilitySetting(ability, "message") == false then
		self:Message(other or you, priority, noRaidSay, sound, nil, ability)
		return
	end
	local color = ability and BigWigs:AbilitySetting(ability, "color") or priority
	-- (by events, so that Reload.lua can hold back what is too old to be told)
	self:TriggerEvent("BigWigs_OnYouFlash", color)
	if own then sound = under and "UnderYou" or "OnYou" end
	if not alert:HasZone() then
		self:Message(other or you, priority, noRaidSay, sound, nil, ability)
		return
	end
	if ability then sound = BigWigs:AbilitySound(ability, sound) end
	-- (only for the raid warnings of the raid leader)
	if not noRaidSay then self:TriggerEvent("BigWigs_Message", other or you, color, noRaidSay, false, true, self) end
	if sound ~= false then self:TriggerEvent("BigWigs_Sound", sound) end
	local shown = BigWigsMobMarks and BigWigsMobMarks:MessageText(self, you) or you
	self:TriggerEvent("BigWigs_OnYouText", shown, color)
	self.toldOnYou, self.toldOnYouAt, self.shownOnYou = you, GetTime(), shown
end
-- what a large text says is over before its time (a cast interrupted): off the screen. shown: what
-- self.shownOnYou was right after that OnYou (the text with its raid mark; nil: no large text, nothing is done)
function BigWigs.modulePrototype:RemoveOnYou(shown)
	if shown then self:TriggerEvent("BigWigs_OnYouOver", shown) end
end
function BigWigs.modulePrototype:CancelDelayedMessage(text)
	self:CancelScheduledEvent(delayPrefix .. "Message" .. self:ToString() .. text)
end

-- Raid mark of a monster in the bars and messages (Plugins/MobMarks.lua), on the screen only.
-- module.markedMobs = { "Boss A", "Boss B" }: their mark goes before their name in every text of
-- the module that has it. MobText: the bar or message `text` is about `who`, a GUID (monsters of
-- the same name) or a name (a text that does not name the monster). Before or after the bar
-- starts; before the message. A GUID is forgotten at the end of the fight, or after `seconds`: the
-- next bar of this text is not about the same monster.
function BigWigs.modulePrototype:MobText(text, who, seconds)
	if not text then return end
	if who and string.upper(string.sub(who, 1, 2)) == "0X" then
		who = "0x" .. string.upper(string.sub(who, 3))
	end
	self.mobTexts = self.mobTexts or {}
	self.mobTextsUntil = self.mobTextsUntil or {}
	self.mobTexts[text] = who
	self.mobTextsUntil[text] = who and seconds and GetTime() + seconds or nil
	if BigWigsMobMarks then BigWigsMobMarks:SetBarMob(self, text, who) end
end

-- One of several monsters of the same name starts a cast (UNIT_CASTEVENT, SuperWoW) that the bar
-- and the message text1, text2 announce for all of them. While two of them cast at the same time,
-- there is no telling which one the bar is about: no mark. seconds: length of the cast.
function BigWigs.modulePrototype:MobCast(caster, seconds, text1, text2)
	if type(caster) ~= "string" then return end
	local now = GetTime()
	self.mobCasts = self.mobCasts or {}
	local cast = self.mobCasts[text1]
	local who = caster
	local ends = now + seconds
	if cast and now < cast.ends and cast.who ~= caster then
		who = nil
		if cast.ends > ends then ends = cast.ends end
	end
	self.mobCasts[text1] = { who = who, ends = ends }
	self:MobText(text1, who, seconds)
	if text2 then self:MobText(text2, who, seconds) end
end
-- that cast is over (landed or interrupted): the next monster to cast is alone
function BigWigs.modulePrototype:MobCastOver(caster, text1)
	local cast = self.mobCasts and self.mobCasts[text1]
	if cast and cast.who == caster then self.mobCasts[text1] = nil end
end
-- The message of such a cast. The line in the chat that announces it comes just before the
-- UNIT_CASTEVENT, in the same frame (seen in game): the message waits for it, as its mark can't
-- be added once it is on the screen.
function BigWigs.modulePrototype:MobCastMessage(text, priority, noRaidSay, sound, broadcastOnly, ability)
	if SUPERWOW_VERSION then
		self:DelayedMessage(0.05, text, priority, noRaidSay, sound, broadcastOnly, ability)
	else
		self:Message(text, priority, noRaidSay, sound, broadcastOnly, ability)
	end
end

-- Several monsters of the same name, told apart by their casts (UNIT_CASTEVENT, SuperWoW): each has
-- its own bars, with its mark.
--   local casts = {
--     fear = { spell = 26070, action = "START", show = "Fear", option = "fear", seconds = 20, window = 3 },
--   }
--   OnEnable: self:MobCasts(casts, "Anubisath Warder")
--   on the sync, that the lines of the chat send as ever: self:MobSync(casts.fear)
--   function module:Fear(guid, n, fresh)
--     self:Bar(self:MobLine(L["bar_fear"], guid, n), ...)
--     if fresh then self:Message(self:MobLine(L["msg_fear"], guid), ...) end
--   end
-- spell: an id or a list of ids. action: "CAST" if not given ("CHANNEL" for a channeled spell). show: the method that shows it. option:
-- its key in db.profile. seconds: how long the bars of a cast last. window (3 s): the throttle of the
-- sync; `fresh` is true once in that time, for what is told once however many monsters do it. mob:
-- for a module about several names. on = "target": it is about the target of the cast.
-- guid is nil when nothing here tells which monster it is (a sync only): plain text, no mark.
-- n: 1, or 2, 3... for the monsters whose bars run beside those of the first one.
function BigWigs.modulePrototype:MobCasts(casts, mob)
	self.mobCastSpells = {}
	for key, cast in pairs(casts) do
		cast.key = key
		cast.mob = cast.mob or mob
		if type(cast.spell) == "table" then
			for _, id in ipairs(cast.spell) do self.mobCastSpells[id] = cast end
		elseif cast.spell then
			self.mobCastSpells[cast.spell] = cast
		end
	end
	if SUPERWOW_VERSION and not self.UNIT_CASTEVENT then
		self:RegisterEvent("UNIT_CASTEVENT", "MobCastEvent")
	end
end
-- (every cast and every swing around comes here)
function BigWigs.modulePrototype:MobCastEvent(caster, target, action, spell)
	local cast = self.mobCastSpells[spell]
	if not cast or action ~= (cast.action or "CAST") then return end
	if type(caster) ~= "string" or not BigWigs:IsMob(UnitName(caster), cast.mob) then return end
	if cast.on == "target" then
		if type(target) ~= "string" or not UnitExists(target) or UnitIsPlayer(target) then return end
		caster = target
	end
	self:MobHappens(cast, caster)
end

-- the monsters whose bars of this cast are running: cast.slots[n] = { guid, ends }
local function mobSlot(cast, guid, now)
	cast.slots = cast.slots or {}
	local slots = cast.slots
	local ends = now + (cast.seconds or 0)
	for n, slot in pairs(slots) do
		if slot.guid == guid and slot.ends > now then
			slot.ends = ends
			return n
		end
	end
	local n = 1
	while slots[n] and slots[n].ends > now and not UnitIsDead(slots[n].guid) do n = n + 1 end
	slots[n] = { guid = guid, ends = ends }
	return n
end
local function mobSyncId(module, cast)
	return delayPrefix .. "MobSync" .. module:ToString() .. cast.key
end

function BigWigs.modulePrototype:MobHappens(cast, guid)
	if cast.option and not self:IsOn(cast.option) then return end
	local now = GetTime()
	local fresh = not cast.told or now - cast.told >= (cast.window or 3)
	if fresh then cast.told = now end
	cast.seen = now
	self:CancelScheduledEvent(mobSyncId(self, cast))
	self[cast.show](self, guid, mobSlot(cast, guid, now), fresh)
end

-- The sync of such a cast. The line of the chat that sends it comes just before the event that tells
-- the monster, in the same frame: it waits a little, and is not shown again if the event was seen.
function BigWigs.modulePrototype:MobSync(cast, rest)
	if cast.option and not self:IsOn(cast.option) then return end
	if not SUPERWOW_VERSION then return self[cast.show](self, nil, 1, true, rest) end
	if cast.seen and GetTime() - cast.seen < (cast.window or 3) then return end
	self:ScheduleEvent(mobSyncId(self, cast), self.MobSyncShow, 0.1, self, cast, rest)
end
function BigWigs.modulePrototype:MobSyncShow(cast, rest)
	cast.told = GetTime()
	if cast.slots then cast.slots[1] = nil end
	self[cast.show](self, nil, 1, true, rest)
end

-- the text of a bar or message of the monster `guid` (nil: not known, no mark), the nth
function BigWigs.modulePrototype:MobLine(text, guid, n)
	if n and n > 1 then text = text .. " " .. n end
	self:MobText(text, guid)
	return text
end

-- does this monster have the aura? nil: its auras can't be read
function BigWigs:HasAura(guid, spell)
	if type(GetUnitField) == "function" then
		local ok, auras = pcall(GetUnitField, guid, "aura")
		if ok and type(auras) == "table" then
			for _, id in pairs(auras) do
				if id == spell then return true end
			end
			return false
		end
	end
	return nil
end

-- The only living monster of this name around for which test(guid) is true: its GUID. nil when
-- several are, none is, one can't be told (test: nil), or all those around can't be listed.
function BigWigs:OnlyMob(name, test)
	if not SUPERWOW_VERSION or not BigWigsAreas then return nil end
	local only
	for _, guid in ipairs(BigWigsAreas:FindNearbyCreatures(name, 100)) do
		local answer = test(guid)
		if answer == nil or (answer and only) then return nil end
		if answer then only = guid end
	end
	return only
end
function BigWigs:OnlyMobWithAura(name, spell)
	return self:OnlyMob(name, function(guid) return self:HasAura(guid, spell) end)
end

local function abilityColor(ability, otherColor, c1, c2)
	local color = BigWigs:AbilitySetting(ability, "color")
	if color then return true, color end
	return otherColor, c1, c2
end
function BigWigs.modulePrototype:Bar(text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, ability)
	if ability then
		if BigWigs:AbilitySetting(ability, "bar") == false then return end
		otherColor, c1, c2 = abilityColor(ability, otherColor, c1, c2)
	end
	self:TriggerEvent("BigWigs_StartBar", self, text, time, "Interface\\Icons\\" .. icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell)
	if ability then self:NoteBarAbility(text, ability) end
end
-- (what the player chose for it applies again when Reload.lua brings the bar back)
function BigWigs.modulePrototype:NoteBarAbility(text, ability)
	if BigWigsBars then BigWigsBars:NoteAbility(self, text, ability) end
end
function BigWigs.modulePrototype:RemoveBar(text)
	if BigWigsPlayerDebuffs then BigWigsPlayerDebuffs:ForgetBar(self, text) end
	self:TriggerEvent("BigWigs_StopBar", self, text)
	self:CancelCountdown(text)
end

function BigWigs.modulePrototype:IntervalBar(text, intervalMin, intervalMax, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, ability)
	if ability then
		if BigWigs:AbilitySetting(ability, "bar") == false then return end
		otherColor, c1, c2 = abilityColor(ability, otherColor, c1, c2)
	end
	self:TriggerEvent("BigWigs_StartIntervalBar", self, text, intervalMin, intervalMax, "Interface\\Icons\\" .. icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	if ability then self:NoteBarAbility(text, ability) end
end
function BigWigs.modulePrototype:DelayedIntervalBar(delay, text, intervalMin, intervalMax, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, ability)
	if ability then
		return self:ScheduleEvent(delayPrefix .. "Bar" .. self:ToString() .. text, self.IntervalBar, delay, self, text, intervalMin, intervalMax, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, ability)
	end
	return self:ScheduleEvent(delayPrefix .. "Bar" .. self:ToString() .. text, "BigWigs_StartIntervalBar", delay, self, text, intervalMin, intervalMax, "Interface\\Icons\\" .. icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
end

function BigWigs.modulePrototype:DelayedBar(delay, text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, ability)
	if ability then
		return self:ScheduleEvent(delayPrefix .. "Bar" .. self:ToString() .. text, self.Bar, delay, self, text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, ability)
	end
	return self:ScheduleEvent(delayPrefix .. "Bar" .. self:ToString() .. text, "BigWigs_StartBar", delay, self, text, time, "Interface\\Icons\\" .. icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell)
end
function BigWigs.modulePrototype:CancelDelayedBar(text)
	self:CancelScheduledEvent(delayPrefix .. "Bar" .. self:ToString() .. text)
	self:CancelCountdown(text)
end

function BigWigs.modulePrototype:ClickBar(text, time, icon, target, spell, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, ability)
	if ability then
		if BigWigs:AbilitySetting(ability, "bar") == false then return end
		otherColor, c1, c2 = abilityColor(ability, otherColor, c1, c2)
	end
	if not otherColor then otherColor = "ClickToTarget" end
	if emphasize == nil then emphasize = false end
	self:TriggerEvent("BigWigs_StartBar", self, text, time, "Interface\\Icons\\" .. icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell)
	if ability then self:NoteBarAbility(text, ability) end
end
function BigWigs.modulePrototype:DelayedClickBar(delay, text, time, icon, target, spell, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, ability)
	if ability then
		return self:ScheduleEvent(delayPrefix .. "Bar" .. self:ToString() .. text, self.ClickBar, delay, self, text, time, icon, target, spell, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, ability)
	end
	if not otherColor then otherColor = "ClickToTarget" end
	if emphasize == nil then emphasize = false end
	return self:ScheduleEvent(delayPrefix .. "Bar" .. self:ToString() .. text, "BigWigs_StartBar", delay, self, text, time, "Interface\\Icons\\" .. icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell)
end

function BigWigs.modulePrototype:MonitorBar(barName, icon, guid, type, displayText, insertMark, emphazise, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, ability)
	if ability then
		if BigWigs:AbilitySetting(ability, "bar") == false then return end
		otherColor, c1, c2 = abilityColor(ability, otherColor, c1, c2)
	end
	self:TriggerEvent("BigWigs_StartMonitorBar", self, barName, "Interface\\Icons\\" .. icon, guid, type, displayText, insertMark, emphazise, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	if ability then self:NoteBarAbility(barName, ability) end
end
function BigWigs.modulePrototype:DelayedMonitorBar(delay, barName, icon, guid, type, displayText, insertMark, emphazise, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	return self:ScheduleEvent(delayPrefix .. "Bar" .. self:ToString() .. barName, "BigWigs_StartMonitorBar", delay, self, barName, "Interface\\Icons\\" .. icon, guid, type, displayText, insertMark, emphazise, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
end

function BigWigs.modulePrototype:CounterBar(barName, max, icon, target, spell, emphasize, timeFormat, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, ability)
	if ability then
		if BigWigs:AbilitySetting(ability, "bar") == false then return end
		otherColor, c1, c2 = abilityColor(ability, otherColor, c1, c2)
	end
	if emphasize == nil then emphasize = false end
	self:TriggerEvent("BigWigs_StartCounterBar", self, barName, max, "Interface\\Icons\\" .. icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, timeFormat)
	if ability then self:NoteBarAbility(barName, ability) end
end
function BigWigs.modulePrototype:DelayedCounterBar(delay, barName, max, icon, target, spell, emphasize, timeFormat, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	return self:ScheduleEvent(delayPrefix .. "Bar" .. self:ToString() .. barName, "BigWigs_StartCounterBar", delay, self, barName, max, "Interface\\Icons\\" .. icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, timeFormat)
end

function BigWigs.modulePrototype:UpdateBar(barName, value, displayText, paused)
	self:TriggerEvent("BigWigs_UpdateBar", self, barName, value, displayText, paused)
end
function BigWigs.modulePrototype:SetBar(barName, timeLeft, timeTotal, timeFormat)
	self:TriggerEvent("BigWigs_SetBar", self, barName, timeLeft, timeTotal, timeFormat)
end
function BigWigs.modulePrototype:ColorBar(barName, color, bgcolor)
	self:TriggerEvent("BigWigs_ColorBar", self, barName, color, bgcolor)
end
function BigWigs.modulePrototype:BarStatus(text)
	local registered, time, elapsed, running = BigWigsBars:GetBarStatus(self, text)
	return registered, time, elapsed, running
end

-- The spoken countdown (on this client only) before the end of the bar `text`, in `time` seconds, for
-- who asked for it: "3, 2, 1", or from 5 or 10 if the player chose so (Plugins/Sound.lua, with the
-- voice). early: a number said alone before, when the countdown starts later than that. RemoveBar and
-- CancelDelayedBar stop it; the /say countdown is another thing (SayCountdown).
--
-- One countdown is heard at a time: the one that ends first. Another one is silent until that one is
-- over, then is heard again only if it still has its "3, 2, 1" to say whole. And a number never starts
-- while another is being said.
local COUNTDOWN = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten" }
local WORD = 0.75 -- a number lasts less than this
local WHOLE = 3 -- what a silenced countdown must still have to say to be heard again
local lastWordAt

local function countdownId(module, text, left)
	return delayPrefix .. "Countdown" .. module:ToString() .. text .. left
end
-- does `o` go before `c`?
local function endsFirst(o, oText, c, cText)
	if (o.sample or false) ~= (c.sample or false) then return not o.sample end
	if math.abs(o.ends - c.ends) > 0.05 then return o.ends < c.ends end
	if o.started ~= c.started then return o.started < c.started end
	return oText < cText
end
-- is another countdown heard now, or about to be, in the place of this one?
local function isSilenced(c, text, now)
	for _, module in BigWigs:IterateModules() do
		for oText, o in pairs(module.countdowns or {}) do
			if o ~= c and o.ends > now and o.ends - now < o.from + WORD and endsFirst(o, oText, c, text)
				and not (o.silenced and o.ends - now < WHOLE - 0.1)
				and (o.over or module:IsEventScheduled(countdownId(module, oText, 1)))
				and (not o.ability or o.ability:Wants("countdown")) then
				return true
			end
		end
	end
	return false
end

function BigWigs.modulePrototype:Countdown(text, time, ability, early)
	self:CancelCountdown(text)
	if ability and BigWigsBars then BigWigsBars:NoteCountdown(self, text, early) end
	if not ability or not ability:Wants("countdown") then return end
	self:StartCountdown(text, time, { ability = ability, early = early })
end
-- The same without an ability. c, a table of its own: from = it starts there at least; margin = the
-- seconds a number must be away to be said (not "1"); sample = only to hear the voice.
function BigWigs.modulePrototype:StartCountdown(text, time, c)
	self:CancelCountdown(text)
	c.started = GetTime()
	c.ends = c.started + time
	c.from = math.max(c.from or 0, BigWigsSound and BigWigsSound:GetCountdownStart() or 3)
	self.countdowns = self.countdowns or {}
	self.countdowns[text] = c
	for left = 1, table.getn(COUNTDOWN) do
		if (left <= c.from or left == c.early) and time >= left + (left > 1 and c.margin or 0) then
			self:ScheduleEvent(countdownId(self, text, left), self.CountdownTick, time - left, self, text, left)
		end
	end
end
function BigWigs.modulePrototype:CountdownTick(text, left)
	local c, now = self.countdowns and self.countdowns[text], GetTime()
	if not c then return end
	if left == 1 then c.over = true end
	if c.ability and not c.ability:Wants("countdown") then return end
	-- (due during a loading screen or a freeze: this number is not true any more)
	if now - (c.ends - left) > 0.5 then return end
	if isSilenced(c, text, now) then
		c.silenced = true
		return
	end
	if c.silenced and left < WHOLE then return end
	c.silenced = nil
	if c.sample then return BigWigsSound:BigWigs_Sound(COUNTDOWN[left]) end
	if lastWordAt and now >= lastWordAt and now - lastWordAt < WORD then return end
	lastWordAt = now
	self:TriggerEvent("BigWigs_Sound", COUNTDOWN[left])
end
function BigWigs.modulePrototype:CancelCountdown(text)
	if not self.countdowns or not self.countdowns[text] then return end
	self.countdowns[text] = nil
	for left = 1, table.getn(COUNTDOWN) do
		self:CancelScheduledEvent(countdownId(self, text, left))
	end
end

function BigWigs.modulePrototype:Sound(sound, ability)
	if ability then
		sound = BigWigs:AbilitySound(ability, sound)
		if sound == false then return end
	end
	self:TriggerEvent("BigWigs_Sound", sound)
end

function BigWigs.modulePrototype:DelayedSound(delay, sound, id, ability)
	if not id then
		id = "_"
	end
	if ability then
		return self:ScheduleEvent(delayPrefix .. "Sound" .. self:ToString() .. sound .. id, self.Sound, delay, self, sound, ability)
	end
	return self:ScheduleEvent(delayPrefix .. "Sound" .. self:ToString() .. sound .. id, "BigWigs_Sound", delay, sound)
end

function BigWigs.modulePrototype:CancelDelayedSound(sound, id)
	if not id then
		id = "_"
	end
	self:CancelScheduledEvent(delayPrefix .. "Sound" .. self:ToString() .. sound .. id)
end

function BigWigs.modulePrototype:Icon(name, iconnumber)
	self:TriggerEvent("BigWigs_SetRaidIcon", name, iconnumber, self)
end
-- the last player this module marked with Icon() gets their mark back; `all`: every player
-- it marked
function BigWigs.modulePrototype:RemoveIcon(all)
	self:TriggerEvent("BigWigs_RemoveRaidIcon", all, self)
end

-- World Markers (worldmarkers.dll, see Plugins/WorldMarkers.lua)
-- index: 1 blue square, 2 green triangle, 3 purple diamond, 4 red cross, 5 yellow star
-- self:WorldMarker(index, unit) or self:WorldMarker(index, x, y, z)
function BigWigs.modulePrototype:WorldMarker(index, a, b, c)
	if BigWigsWorldMarkers then
		return BigWigsWorldMarkers:Place(self, index, a, b, c)
	end
end
-- same, cleared automatically after `duration` seconds
function BigWigs.modulePrototype:TimedWorldMarker(duration, index, a, b, c)
	if BigWigsWorldMarkers then
		return BigWigsWorldMarkers:PlaceTimed(self, duration, index, a, b, c)
	end
end
function BigWigs.modulePrototype:ClearWorldMarker(index)
	if BigWigsWorldMarkers then
		BigWigsWorldMarkers:Clear(self, index)
	end
end
function BigWigs.modulePrototype:ClearWorldMarkers()
	if BigWigsWorldMarkers then
		BigWigsWorldMarkers:ClearOwner(self)
	end
end
-- true if this client would actually place markers (dll loaded, option on, allowed placer)
function BigWigs.modulePrototype:CanPlaceWorldMarkers()
	return BigWigsWorldMarkers and BigWigsWorldMarkers:CanPlace() or false
end

-- Danger areas (DucielPerf DLL, see Plugins/Areas.lua). Silently does nothing
-- without the DLL, with the Areas plugin option off, or with the module's
-- own "drawareas" option off (when the module has one).
-- self:DrawArea(key, unitOrGuidOrName, spec [, duration])
-- spec.aura = "Debuff Name" on an area drawn around a player who has that debuff:
-- the area outlives the fight (boss or trash mob killed, wipe) until the debuff
-- fades from the player, they die, or `duration` ends.
function BigWigs.modulePrototype:DrawArea(key, who, spec, duration)
	if not BigWigsAreas then return nil end
	if self.db and self.db.profile and self.db.profile.drawareas == false then return nil end
	return BigWigsAreas:Draw(self, key, who, spec, duration)
end
-- like DrawArea, but kept drawn until RemoveArea or the fight ends, drawn again
-- whenever it is missing (e.g. while nobody targets the boss)
function BigWigs.modulePrototype:KeepArea(key, who, spec)
	if not BigWigsAreas then return nil end
	if self.db and self.db.profile and self.db.profile.drawareas == false then return nil end
	return BigWigsAreas:Keep(self, key, who, spec)
end
-- like DrawArea, but laid over the ground at the unit's position now: for a unit
-- that doesn't move (Ragnaros). Flat and attached if the unit isn't found yet.
function BigWigs.modulePrototype:DrawGroundArea(key, who, spec, duration)
	if not BigWigsAreas or not BigWigsAreas.DrawOnGround then return self:DrawArea(key, who, spec, duration) end
	if self.db and self.db.profile and self.db.profile.drawareas == false then return nil end
	return BigWigsAreas:DrawOnGround(self, key, who, spec, duration)
end
-- at a fixed spot of the world, pointing to `facing` (radians): for a mob whose model turns in the
-- client while its cone does not. It goes when `unit` (optional) dies or leaves.
function BigWigs.modulePrototype:DrawAreaAt(key, x, y, z, facing, spec, duration, unit)
	if not BigWigsAreas then return nil end
	if self.db and self.db.profile and self.db.profile.drawareas == false then return nil end
	return BigWigsAreas:DrawAt(self, key, x, y, z, spec, duration, unit, facing)
end
-- draw `spec` on every mob named `name` around (Dream Fog clouds), new ones as they
-- come, until RemoveArea(key) / the fight ends. Needs DucielPerf's mob list.
-- `belowHp`: only on the ones at or under that health % (Firesworn at 20%).
function BigWigs.modulePrototype:TrackMobAreas(key, name, spec, belowHp)
	if not BigWigsAreas or not BigWigsAreas.TrackMobs then return end
	if self.db and self.db.profile and self.db.profile.drawareas == false then return end
	BigWigsAreas:TrackMobs(self, key, name, spec, belowHp)
end

-- Target marks: each living mob named `mobName` in sight gets one raid mark of `marks` that is
-- put on the player it targets, and moves when its target changes (a mark is on one unit at a
-- time). Followed by WatchCreature: at once with ClassicAPI, else every `interval` s (0.3).
-- Marks on raid members or their targets are not taken while one of `marks` is free, nor on any
-- living mob around with DP_GetRaidTargets; then the least important is (see PickRaidMark), and
-- goes back to who wore it at the end - or none is with `onlyFree`.
-- A mob dead or gone takes its mark off its last target. Raid leader or assist only.
-- StopTargetMarks(key) (also at the end of the fight) clears them.
local function markIndexOf(unit)
	local ok, mark = pcall(GetRaidTargetIndex, unit)
	if ok then return mark end
	return nil
end

-- takes a mob's mark off its target, for who it was taken from
local function releaseTargetMark(state, mob)
	local mark, target = state.mark[mob], state.target[mob]
	if mark then
		if markIndexOf(target) == mark then
			pcall(SetRaidTarget, target, 0)
			if state.taken[mark] then
				giveMarkBack(nil, mark, state.taken[mark], UnitName(target))
			end
		end
		state.taken[mark] = nil
	end
	state.target[mob] = nil
	state.mark[mob] = nil
end

local function putTargetMark(module, state, mob)
	local guid, target = mob.guid, mob.target
	if not guid or not target or string.sub(target, 1, 6) ~= "0x0000" or target == state.target[guid] then return end
	local mark, from, inUse = state.mark[guid], nil, nil
	if not mark then
		mark, from, inUse = BigWigs:PickRaidMark(module, state.marks, {})
		if inUse and state.onlyFree then mark = nil end
		state.waiting[guid] = not mark and mob or nil -- (for the next mark set free)
	end
	if mark and pcall(SetRaidTarget, target, mark) then
		if from then state.taken[mark] = from end
		state.mark[guid] = mark
		state.target[guid] = target
	end
end

function BigWigs.modulePrototype:StartTargetMarks(key, mobName, marks, interval, onlyFree)
	if not (IsRaidLeader() or IsRaidOfficer()) then return end
	self.targetMarks = self.targetMarks or {}
	self:StopTargetMarks(key)
	local state = { marks = marks, onlyFree = onlyFree, mark = {}, target = {}, taken = {}, waiting = {} }
	self.targetMarks[key] = state
	local function retryWaiting(module)
		for _, other in pairs(state.waiting) do putTargetMark(module, state, other) end
	end
	local function targetChanged(module, mob)
		putTargetMark(module, state, mob)
		retryWaiting(module)
	end
	local function over(module, mob)
		if not mob.guid then return end
		state.waiting[mob.guid] = nil
		releaseTargetMark(state, mob.guid)
		retryWaiting(module)
	end
	self:WatchCreature("targetMarks" .. key, mobName, {
		target = targetChanged, died = over, gone = over, many = true, every = interval or 0.3,
	})
end

function BigWigs.modulePrototype:StopTargetMarks(key)
	local state = self.targetMarks and self.targetMarks[key]
	self:CancelWatchCreature("targetMarks" .. key)
	if not state then return end
	if IsRaidLeader() or IsRaidOfficer() then
		for mob in pairs(state.target) do releaseTargetMark(state, mob) end
	end
	self.targetMarks[key] = nil
end

-- Marks on mobs: each living creature of these names in sight gets the first free mark of
-- `marks` as it appears (OnCreatureAppear). Free: on no raid member, on no other of these
-- creatures and not one of BigWigs' own; a mark on another mob is taken. While some are there,
-- one without a mark (none was free, or its own was taken) is looked at again every second.
-- allowed(module): false while nothing is to be marked. Raid leader or assist only.
-- CancelCreatureMarks(id) (also at the end of the fight): no more marks; those put stay.
function BigWigs.modulePrototype:MarkCreatures(id, names, marks, allowed)
	self.creatureMarks = self.creatureMarks or {}
	local state = { marks = marks, allowed = allowed, mobs = {}, given = {} }
	self.creatureMarks[id] = state
	self:OnCreatureAppear("marks" .. id, names, function(module, guid)
		if not guid then return end
		state.mobs[guid] = true
		module:PutCreatureMarks(id)
		module:ScheduleRepeatingEvent("BigWigsCreatureMarks" .. id, module.PutCreatureMarks, 1, module, id)
	end, nil, function(module, guid)
		if not guid then return end
		state.mobs[guid], state.given[guid] = nil, nil
		if not next(state.mobs) then module:CancelScheduledEvent("BigWigsCreatureMarks" .. id) end
	end)
end

function BigWigs.modulePrototype:CancelCreatureMarks(id)
	self:CancelCreatureAppear("marks" .. id)
	self:CancelScheduledEvent("BigWigsCreatureMarks" .. id)
end

function BigWigs.modulePrototype:PutCreatureMarks(id)
	local state = self.creatureMarks[id]
	if not (IsRaidLeader() or IsRaidOfficer()) or state.allowed and not state.allowed(self) then return end

	local used, unmarked = {}, {}
	local function use(mark) if mark then used[mark] = true end end
	use(markIndexOf("player"))
	for i = 1, GetNumRaidMembers() do use(markIndexOf("raid" .. i)) end
	for i = 1, GetNumPartyMembers() do use(markIndexOf("party" .. i)) end
	addOwnMarks(used, self)
	for guid in pairs(state.mobs) do
		local mark, given = markIndexOf(guid), state.given[guid]
		-- (just put: the server's answer may be on its way)
		if not mark and given and GetTime() - given.time < 2 then mark = given.mark end
		use(mark)
		if not mark then table.insert(unmarked, guid) end
	end

	for _, guid in ipairs(unmarked) do
		local mark
		for _, candidate in ipairs(state.marks) do
			if not used[candidate] then mark = candidate break end
		end
		if not mark then return end
		if pcall(SetRaidTarget, guid, mark) then
			used[mark] = true
			state.given[guid] = { mark = mark, time = GetTime() }
		end
	end
end

function BigWigs.modulePrototype:RemoveArea(key)
	if BigWigsAreas then
		BigWigsAreas:Remove(self, key)
	end
end
function BigWigs.modulePrototype:RemoveAreas()
	if BigWigsAreas then
		BigWigsAreas:RemoveOwner(self)
	end
end
-- What shows a debuff on a player stays after the fight until the debuff fades, the player
-- dies, or its time is over (see Plugins/PlayerDebuffs.lua). Every other bar, sign and
-- scheduled alert ends with the fight.
-- Use these for a debuff that outlives its caster, with `aura` its name as in "X fades from
-- Y."; not for a mind control, a channel, a cooldown, or anything on a mob:
--   self:DebuffBar(aura, player, ...)   then the same arguments as self:Bar
--   self:DebuffSign(aura, player, ...)  then the same arguments as self:WarningSign
-- RemoveBar and RemoveWarningSign end them as usual.
-- The debuff's area and world icon do the same with spec.aura and spec.debuff.
function BigWigs.modulePrototype:DebuffBar(aura, player, text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, ability)
	self:Bar(text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, ability)
	self:KeepDebuffBar(aura, player, text, time)
end
-- for a bar started in another way (ClickBar)
function BigWigs.modulePrototype:KeepDebuffBar(aura, player, text, time)
	self:PlayerDebuff("bar " .. text, player, { aura = aura, bar = text }, time)
end
function BigWigs.modulePrototype:DebuffSign(aura, player, icon, duration, force, text, ability)
	self:WarningSign(icon, duration, force, text, ability)
	self:PlayerDebuff("sign " .. icon, player, { aura = aura, sign = icon }, duration)
end
-- The same for a debuff that needs more than a bar or a sign.
-- spec: aura   = its name, as in "X fades from Y."
--       bar    = text of its bar
--       sign   = icon of its warning sign, only if this player is shown one
--       check  = { spell = id, texture = path }: also looked for on the player
--       onFade = function(module, player): run when it fades after the fight
-- Call PlayerDebuffOver with the same key where the module handles the fade itself.
-- `duration`: of the debuff, in seconds.
function BigWigs.modulePrototype:PlayerDebuff(key, player, spec, duration)
	if BigWigsPlayerDebuffs then BigWigsPlayerDebuffs:Add(self, key, player, spec, duration) end
end
function BigWigs.modulePrototype:PlayerDebuffOver(key)
	if BigWigsPlayerDebuffs then BigWigsPlayerDebuffs:Forget(self, key) end
end

function BigWigs.modulePrototype:CanDrawAreas()
	return BigWigsAreas and BigWigsAreas:CanDraw() or false
end

-- A line on the ground between two units, that follows them (Plugins/GroundLines.lua; DucielPerf
-- newer than 1.4, else nothing). Off with the module's "groundline" option. It goes when one of
-- the two dies, after `duration`, or when the fight ends.
-- e.g. self:DrawLine("chase", creature.guid, "Tester", { r = 1, g = 0.2, b = 0.1 })
function BigWigs.modulePrototype:DrawLine(key, a, b, spec, duration)
	if BigWigsGroundLines then BigWigsGroundLines:Draw(self, key, a, b, spec, duration) end
end
function BigWigs.modulePrototype:RemoveLine(key)
	if BigWigsGroundLines then BigWigsGroundLines:Remove(self, key) end
end

-- Creatures that appear (Plugins/CreatureAppear.lua): handler(module, guid, name) once for each
-- living creature of these names in sight, those already there at once, then each one that
-- comes (again if it went out of sight and came back), until CancelCreatureAppear, `seconds`
-- or the end of the fight. gone(module, guid, name): one of them died or went out of sight.
-- Works with or without the DLL (faster with DucielPerf after 1.2).
-- e.g. self:OnCreatureAppear("eggs", { "Small Incendic Egg", "Large Incendic Egg" }, "EggAppears", 3)
function BigWigs.modulePrototype:OnCreatureAppear(id, names, handler, seconds, gone)
	if BigWigsCreatureAppear then BigWigsCreatureAppear:Watch(self, id, names, handler, seconds, gone) end
end
function BigWigs.modulePrototype:CancelCreatureAppear(id)
	if BigWigsCreatureAppear then BigWigsCreatureAppear:Cancel(self, id) end
end
function BigWigs.modulePrototype:IsWatchingCreatures(id)
	return BigWigsCreatureAppear and BigWigsCreatureAppear:IsWatching(self, id) or false
end

-- Creatures followed by the client's events (Plugins/CreatureWatch.lua): their target, health
-- percent, death and going out of sight are told as they change, until CancelWatchCreature or
-- the end of the fight. Without ClassicAPI they are looked at every spec.every seconds (0.5).
-- e.g. self:WatchCreature("boss", "Ouro", { target = "OuroTarget" }) -> module:OuroTarget(creature)
--      with creature.targetName, .targetUnit, .percent, .guid, .name...
function BigWigs.modulePrototype:WatchCreature(id, names, spec)
	if BigWigsCreatureWatch then BigWigsCreatureWatch:Watch(self, id, names, spec) end
end
function BigWigs.modulePrototype:CancelWatchCreature(id)
	if BigWigsCreatureWatch then BigWigsCreatureWatch:Cancel(self, id) end
end
function BigWigs.modulePrototype:IsWatchingCreature(id)
	return BigWigsCreatureWatch and BigWigsCreatureWatch:IsWatching(self, id) or false
end
-- the first of them alive and in sight (of this name), read now, or nil
function BigWigs.modulePrototype:WatchedCreature(id, name)
	return BigWigsCreatureWatch and BigWigsCreatureWatch:Get(self, id, name) or nil
end

-- World icons (DucielPerf DLL 1.2, see Plugins/WorldIcons.lua for the specs): a spell icon
-- in the world over the mob or player a mechanic is on. Silently does nothing without the
-- DLL or with an older one, with the plugin option off, or with the module's own
-- "worldicons" option off. Every icon goes when the fight ends, except the ones of a debuff
-- on a player (spec.debuff = its name as in "X fades from Y."), which go with the debuff.
-- over one unit, e.g. self:WorldIcon("bomb", "Tester", { spell = 20475 }, 8)
function BigWigs.modulePrototype:WorldIcon(key, who, spec, duration)
	if BigWigsWorldIcons then BigWigsWorldIcons:ShowIcon(self, key, who, spec, duration) end
end
-- over who has an aura, with its time left, until it ends however it does, e.g.
-- self:AuraIcon({ aura = "Dominate Mind", spell = 20604, texture = path, duration = 15 }, guid, "cast")
function BigWigs.modulePrototype:AuraIcon(spec, who, how, at)
	if BigWigsWorldIcons then BigWigsWorldIcons:ShowAura(self, spec, who, how, at) end
end
-- over every mob of some names (or any hostile one: spec.hostile) that carries one of some
-- auras, for as long as it does
function BigWigs.modulePrototype:TrackAuraIcons(key, spec, window)
	if BigWigsWorldIcons then BigWigsWorldIcons:Track(self, key, "aura", spec, window) end
end
-- a hostile tracking also reads this mob (GUID) or the mobs of this name for `seconds`
function BigWigs.modulePrototype:WatchAuraMobs(key, spec, who, seconds)
	if BigWigsWorldIcons then BigWigsWorldIcons:WatchAuraMobs(self, key, spec, who, seconds) end
end
-- over every mob whose name matches a pattern (totems)
function BigWigs.modulePrototype:TrackMobIcons(key, spec, window)
	if BigWigsWorldIcons then BigWigsWorldIcons:Track(self, key, "mob", spec, window) end
end
function BigWigs.modulePrototype:RemoveWorldIcon(key)
	if BigWigsWorldIcons then BigWigsWorldIcons:HideIcon(self, key) end
end
function BigWigs.modulePrototype:RemoveWorldIcons()
	if BigWigsWorldIcons then BigWigsWorldIcons:HideOwner(self) end
end
function BigWigs.modulePrototype:CanShowWorldIcons()
	return BigWigsWorldIcons and BigWigsWorldIcons:CanShow() or false
end

-- The warning sign, the proximity window, the Frost Blast window and the raid icon are shared:
-- each belongs to the module that showed it last, and only that module's calls (or a call
-- that names no module) remove it.
function BigWigs.modulePrototype:WarningSign(icon, duration, force, text, ability)
	if ability and BigWigs:AbilitySetting(ability, "sign") == false then return end
	-- (not a second time what the large text has just said)
	if text and text == self.toldOnYou and GetTime() - self.toldOnYouAt < 1 then text = nil end
	self:TriggerEvent("BigWigs_ShowWarningSign", "Interface\\Icons\\" .. icon, duration, force, text, self)
end
function BigWigs.modulePrototype:RemoveWarningSign(icon, forceHide)
	if BigWigsPlayerDebuffs then BigWigsPlayerDebuffs:ForgetSign(self, "Interface\\Icons\\" .. icon) end
	self:TriggerEvent("BigWigs_HideWarningSign", "Interface\\Icons\\" .. icon, forceHide, self)
end
function BigWigs.modulePrototype:DelayedWarningSign(delay, icon, duration, id, force, text, ability)
	if not id then
		id = "_"
	end
	if ability then
		self:ScheduleEvent(delayPrefix .. "WarningSign" .. self:ToString() .. icon .. id, self.WarningSign, delay, self, icon, duration, force, text, ability)
		return
	end
	self:ScheduleEvent(delayPrefix .. "WarningSign" .. self:ToString() .. icon .. id, "BigWigs_ShowWarningSign", delay, "Interface\\Icons\\" .. icon, duration, force, text, self)
end
function BigWigs.modulePrototype:CancelDelayedWarningSign(icon, id)
	if not id then
		id = "_"
	end
	self:CancelScheduledEvent(delayPrefix .. "WarningSign" .. self:ToString() .. icon .. id)
end

function BigWigs.modulePrototype:Say(msg)
	BigWigs:SendChat(msg, "SAY")
end

-- "Bomb 3", "Bomb 2", "Bomb 1" in /say over the last three seconds of a debuff on the player,
-- so that the people next to them know when it goes off.
--   option: the module's option for the /say of that debuff; there is one countdown per option
--   duration: seconds left on the debuff now
--   aura (optional): { spell = id, texture = path } of the debuff; it stops when it is gone,
--     even if its fade line was missed
-- It stops by itself when the fight ends, the player dies or the option is turned off; call
-- CancelSayCountdown(option) when the debuff fades. One already running goes on: the same
-- debuff comes again from other raiders' syncs, late (cancel it first to start again).
local SAY_COUNTDOWN = 3
function BigWigs.modulePrototype:SayCountdown(option, text, duration, aura)
	local running = self.sayCountdowns and self.sayCountdowns[option]
	if not self.engaged or not self.db.profile[option] or running and running > GetTime() then return end
	self.sayCountdowns = self.sayCountdowns or {}
	self.sayCountdowns[option] = GetTime() + duration
	for left = 1, math.min(SAY_COUNTDOWN, math.ceil(duration) - 1) do
		self:ScheduleEvent(delayPrefix .. "SayCountdown" .. self:ToString() .. option .. left, self.SayCountdownTick, duration - left, self, option, text .. " " .. left, aura)
	end
end

function BigWigs.modulePrototype:SayCountdownTick(option, text, aura)
	if not self.engaged or not self.db.profile[option] or UnitIsDeadOrGhost("player")
		or aura and BigWigsWorldIcons and BigWigsWorldIcons.UnitHasAura("player", aura) == false then
		self:CancelSayCountdown(option)
		return
	end
	self:Say(text)
end

function BigWigs.modulePrototype:CancelSayCountdown(option)
	if self.sayCountdowns then self.sayCountdowns[option] = nil end
	for left = 1, SAY_COUNTDOWN do
		self:CancelScheduledEvent(delayPrefix .. "SayCountdown" .. self:ToString() .. option .. left)
	end
end

-- proximity
function BigWigs:Proximity(moduleName)
	self:TriggerEvent("BigWigs_ShowProximity", moduleName)
end
function BigWigs.modulePrototype:Proximity()
	BigWigs:Proximity(self:ToString())
end

function BigWigs:RemoveProximity(moduleName)
	self:TriggerEvent("BigWigs_HideProximity", moduleName)
end
function BigWigs.modulePrototype:RemoveProximity()
	BigWigs:RemoveProximity(self:ToString())
end


------------------------------
--      Initialization      --
------------------------------

function BigWigs:OnInitialize()
	if not self.version then
		self.version = GetAddOnMetadata("BigWigs", "Version")
	end
	local rev = self.revision
	for name, module in self:IterateModules() do
		--self:RegisterModule(name,module)
		rev = math.max(rev, module.revision)
	end
	self.version = (self.version or "2.0") .. " |cffff8888r" .. rev .. "|r"

	self.loading = true
	-- Activate ourselves, or at least try to. If we were disabled during a reloadUI, OnEnable isn't called,
	-- and self.loading will never be set to something else, resulting in a BigWigs that doesn't enable.
	self:ToggleActive(true)
end

function BigWigs:OnEnable()
	if AceLibrary("AceEvent-2.0"):IsFullyInitialized() then
		self:AceEvent_FullyInitialized()
	else
		self:RegisterEvent("AceEvent_FullyInitialized")
	end
end

function BigWigs:AceEvent_FullyInitialized()
	if (GetNumRaidMembers() > 0) or self:IsSoloZone() or self:InTestMode() or not self.loading then
		-- Enable all disabled modules that are not boss modules.
		for name, module in self:IterateModules() do
			if type(module.IsBossModule) ~= "function" or not module:IsBossModule() then
				self:ToggleModuleActive(module, true)
			elseif not module.stoppedByHand then
				hearWaitingEvents(module) -- (lost if the module was on when BigWigs was turned off)
			end
		end

		if BigWigsLoD then
			self:CreateLoDMenu()
		end

		self:TriggerEvent("BigWigs_CoreEnabled")

		self:RegisterEvent("BigWigs_TargetSeen")
		self:RegisterEvent("BigWigs_RebootModule")

		self:RegisterEvent("BigWigs_RecvSync")
		-- (turning the core off drops the registration made when this file loads)
		self:RegisterEvent("CHAT_MSG_MONSTER_YELL")
	else
		self:ToggleActive(false)
	end
	if self.loading and self.db.char.testmode then self:PrintTestMode() end
	self.loading = nil

	if self.db.profile.showfirsttimepopup == nil then
		self.db.profile.showfirsttimepopup = false
		self:ToggleActive(true)
		BigWigs:ShowFirstTimePopup()
	end
end

-- Test mode (/bw testmode): BigWigs stays on outside a raid group, to try a boss module alone.
-- Kept per character (db.char.testmode); no effect in a raid group.
function BigWigs:InTestMode()
	return self.db.char.testmode and GetNumRaidMembers() == 0
end

function BigWigs:PrintTestMode()
	self:Print(self.db.char.testmode and L["Test mode is on: BigWigs stays on outside a raid group and sends nothing to other players there. Turn it off with /bw testmode."]
		or L["Test mode is off."])
end

function BigWigs:SetTestMode(on)
	self.db.char.testmode = on and true or nil
	self:PrintTestMode()
	if on then
		self:ToggleActive(true)
	elseif GetNumRaidMembers() == 0 and not self:IsSoloZone() then
		self:ToggleActive(false)
	end
	if BigWigsOptions then BigWigsOptions:UpdateTooltip() end
end

-- Every chat message BigWigs sends goes through here (addon messages: Plugins/Comm.lua).
-- In test mode the others get nothing; the player reads what would have been sent.
function BigWigs:SendChat(msg, kind, language, target)
	if self:InTestMode() then
		self:Print(string.format(L["Test mode, not sent (%s): %s"], kind or "SAY", msg))
	else
		SendChatMessage(msg, kind, language, target)
	end
end

function BigWigs:ShowFirstTimePopup()
	StaticPopupDialogs["BigWigsFirstTimeDialog"] = {
		text = "Pepo's Bigwigs is now enabled!  \n\n I recommend editing your alert positions and sizes to your liking by clicking 'Edit Layout'. If you don't want to do it now, you can always do it later right clicking the BigWigs minimap icon and choosing 'Edit Layout'.",
		button1 = "Edit Layout",
		button2 = "Close",
		OnAccept = function()
			StaticPopup_Hide("BigWigsFirstTimeDialog")
			BigWigs:EditLayout()
		end,
		OnCancel = function()
			StaticPopup_Hide("BigWigsFirstTimeDialog")
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3, -- avoid some UI taint, see http://www.wowace.com/announcements/how-to-avoid-some-ui-taint/
	}
	StaticPopup_Show("BigWigsFirstTimeDialog")
end

function BigWigs:OnDisable()
	-- Disable all modules
	for name, module in self:IterateModules() do
		self:ToggleModuleActive(module, false, true)
	end

	self:TriggerEvent("BigWigs_CoreDisabled")
end


-------------------------------
--      Module Handling      --
-------------------------------

function BigWigs:ModuleDeclaration(bossName, zoneName)
	local translatedName = BB:HasTranslation(bossName) and BB[bossName] or bossName
	local module = BigWigs:NewModule(translatedName)
	local L = AceLibrary("AceLocale-2.2"):new("BigWigs" .. translatedName)
	module.translatedName = translatedName

	local name = string.gsub(bossName, "%s", "") -- untranslated, unique string
	module.bossSync = bossName


	-- zone
	local raidZones = { "Blackwing Lair", "Ruins of Ahn'Qiraj", "Ahn'Qiraj", "Molten Core", "Naxxramas", "Emerald Sanctum", "Zul'Gurub", "Timbermaw Hold" }
	local isOutdoorraid = true
	for i, value in ipairs(raidZones) do
		if value == zoneName then
			module.zonename = BZ:HasTranslation(zoneName) and BZ[zoneName] or zoneName
			isOutdoorraid = false
			break
		end
	end
	if isOutdoorraid then
		module.zonename = {
			AceLibrary("AceLocale-2.2"):new("BigWigs")["Outdoor Raid Bosses Zone"],
			BZ:HasTranslation(zoneName) and BZ[zoneName] or zoneName
		}
	end

	return module, L
end

function BigWigs:RegisterModule(name, module)
	if module:IsBossModule() then
		self:ToggleModuleActive(module, false)
	end

	-- Set up DB
	local opts
	if module:IsBossModule() and module.toggleoptions then
		opts = {}
		for _, v in pairs(module.toggleoptions) do
			if module.defaultDB and module.defaultDB[v] ~= nil then
				opts[v] = module.defaultDB[v]
			elseif v ~= -1 then
				opts[v] = true
			end
		end
	end

	if module.db and module.RegisterDefaults and type(module.RegisterDefaults) == "function" then
		module:RegisterDefaults("profile", opts or module.defaultDB or {})
	else
		self:RegisterDefaults(name, "profile", opts or module.defaultDB or {})
	end

	if not module.db then
		module.db = self:AcquireDBNamespace(name)
	end

	-- Set up AceConsole
	local cons
	if module:IsBossModule() then
		local revision = type(module.revision) == "number" and module.revision or -1
		local L2 = AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
		if module.toggleoptions then
			local m = module
			cons = {
				type = "group",
				name = name,
				desc = string.format(L["Options for %s (r%s)."], name, revision),
				args = {
					[L["toggle"]] = {
						type = "toggle",
						name = L["Active"],
						order = 1,
						desc = L["Activate or deactivate this module."],
						get = function()
							return m.core:IsModuleActive(m)
						end,
						set = function()
							m.core:ToggleModuleActive(m)
						end,
					},
					[L["reboot"]] = {
						type = "execute",
						name = L["Reboot"],
						order = 2,
						desc = L["Reboot this module."],
						func = function()
							m.core:TriggerEvent("BigWigs_RebootModule", m:ToString())
						end,
						hidden = function()
							return not m.core:IsModuleActive(m)
						end,
					},
					[L["rebootall"]] = {
						type = "execute",
						name = L["Reboot All"],
						desc = L["Forces the module to reset for everyone in the raid.\n\n(Requires assistant or higher)"],
						order = 3,
						func = function()
							if (IsRaidLeader() or IsRaidOfficer()) then
								m.core:TriggerEvent("BigWigs_SendSync", "RebootModule " .. tostring(module))
							end
						end,
						hidden = function()
							return not m.core:IsModuleActive(m)
						end,
					},
					[L["debug"]] = {
						type = "toggle",
						name = L["Debugging"],
						desc = L["Show debug messages."],
						order = 4,
						get = function()
							return m:IsDebugging()
						end,
						set = function(v)
							m:SetDebugging(v)
						end,
						hidden = function()
							return not m:IsDebugging() and not BigWigs:IsDebugging()
						end,
					},
				},
			}
			local x = 10
			for _, v in pairs(module.toggleoptions) do
				local val = v
				x = x + 1
				if x == 11 and v ~= "bosskill" then
					cons.args["headerblankspotthingy"] = {
						type = "header",
						order = 4,
					}
				end
				if v == -1 then
					cons.args["blankspacer" .. x] = {
						type = "header",
						order = x,
					}
				else
					local l = v == "bosskill" and L or L2
					if l:HasTranslation(v .. "_validate") then
						cons.args[l[v .. "_cmd"]] = {
							type = "text",
							order = v == "bosskill" and -1 or x,
							name = l[v .. "_name"],
							desc = l[v .. "_desc"],
							get = function()
								return m:IsOn(val)
							end,
							set = function(v)
								m:SetOption(val, v)
							end,
							validate = l[v .. "_validate"],
						}
					else
						cons.args[l[v .. "_cmd"]] = {
							type = "toggle",
							order = v == "bosskill" and -1 or x,
							name = l[v .. "_name"],
							desc = l[v .. "_desc"],
							-- (added to the description by the options window)
							now = m.leaderOn and m.leaderOn[val] and function()
								return m:IsOnToLead(val) and L["Now on: you lead the raid."] or nil
							end or nil,
							get = function()
								return m:IsOn(val)
							end,
							set = function(v)
								m:SetOption(val, v)
							end,
						}
					end
				end
			end
		end

		if cons or module.consoleOptions then
			local zonename = type(module.zonename) == "table" and module.zonename[1] or module.zonename
			local zone = self:GetZoneMenuKey(zonename)
			if not self.cmdtable.args[L["boss"]].args[zone] then
				self.cmdtable.args[L["boss"]].args[zone] = {
					type = "group",
					name = zonename,
					desc = string.format(L["Options for bosses in %s."], zonename),
					args = {},
				}
			end
			if module.external then
				self.cmdtable.args[L["extra"]].args[L2["cmd"]] = cons or module.consoleOptions
			else
				self.cmdtable.args[L["boss"]].args[zone].args[L2["cmd"]] = cons or module.consoleOptions
			end
		end
	elseif module.consoleOptions then
		if module.external then
			self.cmdtable.args[L["extra"]].args[module.consoleCmd or name] = cons or module.consoleOptions
		else
			self.cmdtable.args[L["plugin"]].args[module.consoleCmd or name] = cons or module.consoleOptions
		end
	end

	module.registered = true
	if module.OnRegister and type(module.OnRegister) == "function" then
		module:OnRegister()
	end
	if module:IsBossModule() then
		noteWaitingEvents(module)
		BigWigsReload:NoteFields(module)
	end

	-- Set up target monitoring, in case the monitor module has already initialized
	--if module.zonename and module.enabletrigger then
	self:TriggerEvent("BigWigs_RegisterForTargetting", module.zonename, module.enabletrigger)
	--end
end

function BigWigs:EnableModule(moduleName, nosync)
	local m = self:GetModule(moduleName)
	if m and not self:IsModuleActive(moduleName) then
		self:ToggleModuleActive(moduleName, true) -- (and SetupModule)
		if m:IsBossModule() then
			if not m.translatedName then
				m.translatedName = m:ToString()
				self:DebugMessage("translatedName for module " .. m:ToString() .. " missing")
			end
			self:TriggerEvent("BigWigs_Message", string.format(L["%s mod enabled"], m.translatedName or "??"), "Core", true)
		end

		-- balakethelock -
		--if not nosync then self:TriggerEvent("BigWigs_SendSync", (m.external and "EnableExternal " or "EnableModule ") .. (m.synctoken or BB:GetReverseTranslation(moduleName))) end

		-- balakethelock +
		if not nosync then
			local syncToken = m.synctoken or BB:HasReverseTranslation(moduleName) and BB:GetReverseTranslation(moduleName) or moduleName
			self:TriggerEvent("BigWigs_SendSync", (m.external and "EnableExternal " or "EnableModule ") .. syncToken)
		end
	end
end

-- registers generic events
function BigWigs:SetupModule(moduleName)
	local m = self:GetModule(moduleName)
	if m and m:IsBossModule() then
		m:RegisterEvent("PLAYER_REGEN_DISABLED", "CheckForEngage") -- addition
		m:RegisterEvent("PLAYER_REGEN_ENABLED", "CheckForWipe")
		m:RegisterEvent("CHAT_MSG_COMBAT_FRIENDLY_DEATH")
		m:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH") -- addition

		m:RegisterEvent("BigWigs_RecvSync")

		m.engaged = false

		m:OnSetup()
	end
end

function BigWigs:DisableModule(moduleName)
	local m = self:GetModule(moduleName)
	if m then
		if m:IsBossModule() then
			m:Disengage()
		end
		self:ToggleModuleActive(m, false, true)
	end
end

-- event handler
function BigWigs:BigWigs_RebootModule(moduleName)
	local moduleName = BB:HasTranslation(moduleName) and BB[moduleName] or moduleName
	local m = self:GetModule(moduleName)
	if m and m:IsBossModule() then
		self:DebugMessage("BigWigs:BigWigs_RebootModule(): " .. m:ToString())
		-- (reset by hand in the middle of a fight: not a wipe)
		if m.engaged and not self:IsRaidFighting() then BigWigsBossRecords:Wipe(m) end
		BigWigsReload:Forget(m, "reset")
		m:Disengage()
		self:SetupModule(moduleName)
	end
end


-------------------------------
--      Event Handler        --
-------------------------------

function BigWigs:BigWigs_RecvSync(sync, moduleName, nick)
	local s, m, n, playername = "-", "-", "-", UnitName("player")
	if sync then
		if type(sync) == "string" then
			s = sync
		else
			s = type(sync)
		end
	end
	if moduleName then
		if type(moduleName) == "string" then
			m = moduleName
		else
			m = type(moduleName)
		end
	end
	if nick then
		if type(nick) == "string" then
			if nick == playername then
				n = "you"
			else
				n = nick
			end
		else
			n = type(nick)
		end
	end
	self:DebugMessage("sync: " .. s .. " rest: " .. m .. " nick: " .. n)

	local moduleName = BB:HasTranslation(moduleName) and BB[moduleName] or moduleName
	local module = nil
	if self:HasModule(moduleName) then
		module = self:GetModule(moduleName)
	end

	if module and sync == "EnableModule" then
		moduleName = BB:HasTranslation(moduleName) and BB[moduleName] or moduleName

		if self:ZoneIsTrigger(module, GetRealZoneText()) then
			self:EnableModule(moduleName, true)
		end
	elseif module and sync == "EnableExternal" then
		if module.zonename == self:ZoneName(GetRealZoneText()) then
			self:EnableModule(moduleName, true)
		end
	elseif sync == "RebootModule" and moduleName then
		if nick ~= UnitName("player") then
			self:Print(string.format(L["%s has requested forced reboot for the %s module."], nick, moduleName))
		end
		self:TriggerEvent("BigWigs_RebootModule", moduleName)
	elseif module and sync == module:GetEngageSync() then
		if module:IsBossModule() then
			module:Engage()
		end
	elseif module and sync == module:GetBossDeathSync() then
		if module:IsBossModule() then BigWigsReload:Forget(module, "dead") end
		if module:IsBossModule() and BigWigs:IsModuleActive(module) then
			module:Victory()
		end
	end
end

function BigWigs:BigWigs_TargetSeen(mobname, unit)
	for name, module in self:IterateModules() do
		if module:IsBossModule() and self:ZoneIsTrigger(module, GetRealZoneText()) and self:MobIsTrigger(module, mobname)
				and (not module.VerifyEnable or module:VerifyEnable(unit)) then
			self:EnableModule(name)

			--[[if UnitExists(unit.."target") then
			-- if this is true the boss is apparantely already in combat!
			-- this situation can happen on bosses which spawn the same time they enter combat (Arlokk/Mandokir) or when a player without BigWigs engages the boss
			module:SendEngageSync()
			end]]
		end
	end
end

-------------------------------
--      	Utility		     --
-------------------------------

function BigWigs:ZoneIsTrigger(module, zone)
	zone = self:ZoneName(zone)
	local t = module.zonename
	if type(t) == "string" then
		return zone == t
	elseif type(t) == "table" then
		for _, mzone in pairs(t) do
			if mzone == zone then
				return true
			end
		end
	end
end

function BigWigs:MobIsTrigger(module, name)
	local t = module.enabletrigger
	if type(t) == "string" then
		return self:IsMob(name, t)
	elseif type(t) == "table" then
		for _, mob in pairs(t) do
			if self:IsMob(name, mob) then
				return true
			end
		end
	end
end

-- Key of the "boss" options group for a zone; shared by RegisterModule and
-- the LoD placeholders so a pack's modules land in its placeholder group.
function BigWigs:GetZoneMenuKey(zonename)
	if BZ:HasReverseTranslation(zonename) and L:HasTranslation(BZ:GetReverseTranslation(zonename)) then
		return L[BZ:GetReverseTranslation(zonename)]
	elseif L:HasTranslation(zonename) then
		return L[zonename]
	end
	return zonename
end

-- One placeholder group per not-yet-loaded module pack, with a button that
-- loads the pack so its modules can be configured outside their zone.
BigWigs.lodMenus = {}

function BigWigs:CreateLoDMenu()
	for zonename, packs in pairs(BigWigsLoD:GetZones()) do
		self:AddLoDMenu(zonename, packs)
	end
	self:UpdateLoDMenus()
end

function BigWigs:AddLoDMenu(zonename, packs)
	local key = self:GetZoneMenuKey(zonename)
	local bossargs = self.cmdtable.args[L["boss"]].args
	if not bossargs[key] then
		bossargs[key] = {
			type = "group",
			name = zonename,
			desc = string.format(L["Options for bosses in %s."], zonename),
			args = {}
		}
	end
	bossargs[key].args.loadmodules = {
		type = "execute",
		name = "Load modules",
		desc = string.format("Load the boss modules for %s so they can be configured.", zonename),
		order = 1,
		func = function()
			BigWigsLoD:LoadPacks(packs, zonename)
		end,
	}
	self.lodMenus[key] = packs
end

-- Drop the load button (and the group if it stayed empty) once every pack
-- behind a placeholder is loaded.
function BigWigs:UpdateLoDMenus()
	local bossargs = self.cmdtable.args[L["boss"]].args
	for key, packs in pairs(self.lodMenus) do
		local all = true
		for _, i in ipairs(packs) do
			if not IsAddOnLoaded(i) then
				all = false
			end
		end
		if all then
			local group = bossargs[key]
			if group then
				group.args.loadmodules = nil
				if not next(group.args) then
					bossargs[key] = nil
				end
			end
			self.lodMenus[key] = nil
		end
	end
end

-- Requires Superwow for GetPlayerBuffID
function BigWigs:CancelAuraId(spellId)
	if not GetPlayerBuffID then
		self:Print("Superwow required for CancelAuraId")
		return false
	end

	local i = 0
	while true do
		local buffIndex = GetPlayerBuff(i, "HELPFUL")
		i = i + 1
		if buffIndex == -1 then
			break
		end
		local buffId = GetPlayerBuffID(buffIndex)
		buffId = (buffId < -1) and (buffId + 65536) or buffId
		if buffId == spellId then
			CancelPlayerBuff(buffIndex)
			return true
		end
	end
	return false
end

function BigWigs:CancelAuraTexture(texture)
	local i = 0
	while true do
		local buffIndex = GetPlayerBuff(i, "HELPFUL")
		i = i + 1
		if buffIndex == -1 then
			break
		end
		local buffTexture = GetPlayerBuffTexture(buffIndex)
		if string.find(buffTexture, texture) then
			CancelPlayerBuff(buffIndex)
			return true
		end
	end

	return false
end

-- Virtual Tooltip to scan for strings
BigWigs.VTT = CreateFrame("GameTooltip", "BigWigsVTT", nil, "GameTooltipTemplate")
BigWigs.VTT:SetOwner(BigWigsVTT, "ANCHOR_NONE")

function BigWigs:BuffNameByIndex(buffIndex)
	BigWigsVTT:SetPlayerBuff(buffIndex)
	
	local line = getglobal("BigWigsVTTTextLeft1")
	if line and line:IsVisible() then
		return line:GetText()
	else
		BigWigs.VTT:SetOwner(BigWigsVTT, "ANCHOR_NONE")
	end
end

function BigWigs:GetUnitIdByName(name, depth)
	depth = depth or 0 -- default to raid members
	local suffix = ""
	for i = 1, depth do
		suffix = suffix .. "target"
	end

	for i = 1, GetNumRaidMembers() do
		local id = "raid" .. i .. suffix
		if UnitName(id) == name then
			return id
		end
	end
end

function BigWigs:GetTargetByName(name, depth)
	depth = depth or 1 -- default to targets of raid members
	local unitId = BigWigs:GetUnitIdByName(name, depth)
	if unitId then 
		return UnitName(unitId .. "target")
	end
end

function BigWigs:GetGUIDByName(name, depth, ignoredGUIDs)
	depth = depth or 1 -- default to targets of raid members
	local suffix = ""
	for i = 1, depth do
		suffix = suffix .. "target"
	end

	for i = 1, GetNumRaidMembers() do
		local id = "raid" .. i .. suffix
		if UnitName(id) == name then
			local _, targetGUID = UnitExists(id)
			if type(ignoredGUIDs) == "table" then
				for _, excludedGUID in pairs(ignoredGUIDs) do
					if targetGUID == excludedGUID then
						targetGUID = nil
						break
					end
				end
			end
			if targetGUID then
				return targetGUID
			end
		end
	end
end

function BigWigs:OffsetGUID(input, offset)
	local max = 4294967295
	local prefix, highInput, lowInput = string.sub(input, 1, -17), string.sub(input, -16, -9), string.sub(input, -8)

	local lowOutput = tonumber(lowInput, 16) + offset
	local highOutput = tonumber(highInput, 16)
	if lowOutput < 0 then
		lowOutput = lowOutput + max + 1
		highOutput = highOutput - 1
	elseif lowOutput > max then
		lowOutput = lowOutput - max - 1
		highOutput = highOutput + 1
	end

	return prefix .. string.format("%08X", highOutput) .. string.format("%08X", lowOutput)
end

function BigWigs:RaidTargetLookup(input)
	local raidTargets = {
		[0] = "none",
		[1] = "Star",
		[2] = "Circle",
		[3] = "Diamond",
		[4] = "Triangle",
		[5] = "Moon",
		[6] = "Square",
		[7] = "Cross",
		[8] = "Skull"
	}

	if type(input) == "string" then
		input = string.lower(input)
		for i = 0, 8 do
			if input == string.lower(raidTargets[i]) then
				return i
			end
		end
	end
end

function BigWigs:FormatLargeNumber(integer)
	local integerString = tostring(integer)
	local length = string.len(integerString)
		
	if length < 5 then return integerString end
	
	local suffix = "k"
	if length > 7 then
		suffix = "m"
		length = length - 3
	end

	if length == 5 then
		return string.sub(integerString, 1, 2) .. "." .. string.sub(integerString, 3, 4) .. suffix
	elseif length == 6 then
		return string.sub(integerString, 1, 3) .. "." .. string.sub(integerString, 4, 4) .. suffix
	elseif length == 7 then
		return string.sub(integerString, 1, 4) .. suffix
	end
end

function BigWigs:BuffIsPresent(unitId, spellId)
	if UnitExists(unitId) then
		local i = 1
		while UnitBuff(unitId, i) do
			local _, _, foundId = UnitBuff(unitId, i)
			if foundId == spellId then
				return true
			end
			i = i + 1
		end
	end
end

function BigWigs:DebuffIsPresent(unitId, spellId)
	if UnitExists(unitId) then
		local i = 1
		while UnitDebuff(unitId, i) do
			local _, _, _, foundId = UnitDebuff(unitId, i)
			if foundId == spellId then
				return true
			end
			i = i + 1
		end
	end
end

function BigWigs:AuraIsPresent(unitId, spellId)
	return BigWigs:DebuffIsPresent(unitId, spellId) or BigWigs:BuffIsPresent(unitId, spellId)
end

local castDebuffs = {
	[1] = {11719, 1.6, 1}, -- Curse of Tongues Rank 2
	[2] = {1714, 1.5, 0},  -- Curse of Tongues Rank 1
	[3] = {11398, 1.6, 2}, -- Mind-numbing Poison III
	[4] = {8692, 1.5, 1},  -- Mind-numbing Poison II
	[5] = {5760, 1.4, 0},  -- Mind-numbing Poison I
}

function BigWigs:GetCastTimeCoefficient(unitId)
	local coefficient = 1
	
	-- (a GUID is an error for the client without SuperWoW)
	local known, there = pcall(UnitExists, unitId)
	if known and there then
		local i = 1
		local n = table.getn(castDebuffs)
		while i <= n do
			if BigWigs:AuraIsPresent(unitId, castDebuffs[i][1]) then
				coefficient = coefficient * castDebuffs[i][2]
				i = i + castDebuffs[i][3]
			end
			i = i + 1
		end
	end
	
	return coefficient
end

function BigWigs:GetHealthPercent(unitId, round)
	-- (a GUID is an error for the client without SuperWoW)
	local known, there = pcall(UnitExists, unitId)
	if known and there then
		local maxHp = UnitHealthMax(unitId)
		if maxHp and maxHp > 0 then
			if round then
				return math.floor(UnitHealth(unitId) / maxHp * 100)
			else
				return UnitHealth(unitId) / maxHp * 100
			end
		end
	end
end
