assert(BigWigs, "BigWigs not found!")

-- The options window (right-click on the BigWigs icon, or /bw options): raids and bosses on
-- the left, the options of the selected one on the right.
--
-- Everything shown is read from BigWigs.cmdtable, the option table /bw uses, so a boss module
-- or a plugin gets its place here with nothing more than its toggleoptions/consoleOptions.
-- Nothing is created before the window is first opened, and nothing runs while it is closed.

------------------------------
--      Are you local?      --
------------------------------

local L = AceLibrary("AceLocale-2.2"):new("BigWigsOptionsWindow")
local CL = AceLibrary("AceLocale-2.2"):new("BigWigs") -- the core's: keys of the option table
local BB = AceLibrary("Babble-Boss-2.2")
local BZ = AceLibrary("Babble-Zone-2.2")

local getn, tinsert = table.getn, table.insert
local lower, find, format = string.lower, string.find, string.format

----------------------------
--      Localization      --
----------------------------

L:RegisterTranslations("enUS", function()
	return {
		["BigWigs options"] = true,
		["Search a boss or an option"] = true,
		["Bosses"] = true,
		["General settings"] = true,
		["General"] = true,
		["On your screen"] = true,
		["Sounds and colors"] = true,
		["In the world"] = true,
		["Raid"] = true,
		["Other"] = true,
		["Target: %s"] = true,
		["not loaded"] = true,
		["after combat"] = true,
		["%d changed"] = true,
		["%d options"] = true,
		["Running"] = true,
		["Waiting for the boss"] = true,
		["Start"] = true,
		["Stop"] = true,
		["Default options"] = true,
		["Put every option of %s back to its default? The other bosses are not changed."] = true,
		["Choose a boss on the left."] = true,
		["You are in combat. The boss modules of %s will be loaded when the combat ends."] = true,
		["The boss modules of %s could not be loaded. The reason is in the chat."] = true,
		["The boss modules of %s are not loaded."] = true,
		["Nothing found."] = true,
		["Load all raids to search their options (%d)"] = true,
		["Big Wigs is currently disabled."] = true,
		["Enable"] = true,
		["Test"] = true,
		["Stop test"] = true,
		["Move displays"] = true,
		["Drag each display where you want it."] = true,
		["Reset all"] = true,
		["Done"] = true,
		["Close"] = true,
		["Options window"] = true,
		["Open or close the options window."] = true,
		["Customize"] = true,
		["Customized: %s"] = true,
		["Bar"] = true,
		["Message"] = true,
		["Sound"] = true,
		["Big icon"] = true,
		["Spoken countdown"] = true,
		["Only when it is on me"] = true,
		["Even when I can't answer it"] = true,
		["Color"] = true,
		["Default"] = true,
		["No sound"] = true,
		["Reset this ability"] = true,
		["Show the timer bars of this ability."] = true,
		["Show its messages on your screen. The raid warnings you send to the others are still sent."] = true,
		["Show its icon in the middle of your screen."] = true,
		["A voice counts the last seconds. Which voice, and from 3, 5 or 10: General settings, Sounds."] = true,
		["When it is on someone else: no message, no sound, no big icon, no countdown. Its bar stays."] = true,
		["For an interrupt, a dispel or a taunt: shown even when your role or your spells can't answer it."] = true,
		["Off: its messages, sounds and big icon are only for those who can %s. Right now you can."] = true,
		["Off: its messages, sounds and big icon are only for those who can %s. Right now you can't."] = true,
		["Off: its messages, sounds and big icon are only for those who can %s. You can't, but you lead the raid: all but the big icon."] = true,
		["%s or %s"] = true,
		["even when I can't answer it"] = true,
		["interrupt"] = true,
		["dispel magic"] = true,
		["remove a curse"] = true,
		["cure a poison"] = true,
		["cure a disease"] = true,
		["dispel an enemy's magic"] = true,
		["calm an enraged enemy"] = true,
		["use Mind Control"] = true,
		["tank"] = true,
		["The sound played with it. It is played when you choose it."] = true,
		["Color of its bars and messages."] = true,
		["no bar"] = true,
		["no message"] = true,
		["no big icon"] = true,
		["no sound"] = true,
		["sound: %s"] = true,
		["countdown"] = true,
		["no countdown"] = true,
		["only on me"] = true,
		["White"] = true,
		["Yellow"] = true,
		["Orange"] = true,
		["Red"] = true,
		["Magenta"] = true,
		["Blue"] = true,
		["Cyan"] = true,
		["Green"] = true,
		["Long"] = true,
		["Info"] = true,
		["Alert"] = true,
		["Alarm"] = true,
		["On you"] = true,
		["Under you"] = true,
		["Victory"] = true,
		["Beware"] = true,
		["Run Away"] = true,
	}
end)

L:RegisterTranslations("zhCN", function()
	return {
		["BigWigs options"] = "BigWigs 选项",
		["Search a boss or an option"] = "搜索首领或选项",
		["Bosses"] = "首领",
		["General settings"] = "常规设置",
		["General"] = "常规",
		["On your screen"] = "屏幕显示",
		["Sounds and colors"] = "声音和颜色",
		["In the world"] = "游戏世界中",
		["Raid"] = "团队",
		["Other"] = "其他",
		["Target: %s"] = "目标：%s",
		["not loaded"] = "未加载",
		["after combat"] = "战斗后加载",
		["%d changed"] = "已修改 %d 项",
		["%d options"] = "%d 个选项",
		["Running"] = "运行中",
		["Waiting for the boss"] = "等待首领",
		["Start"] = "启动",
		["Stop"] = "停止",
		["Default options"] = "默认选项",
		["Put every option of %s back to its default? The other bosses are not changed."] = "将 %s 的所有选项恢复为默认值？其他首领不受影响。",
		["Choose a boss on the left."] = "请在左侧选择一个首领。",
		["You are in combat. The boss modules of %s will be loaded when the combat ends."] = "你正在战斗中。%s 的首领模块将在战斗结束后加载。",
		["The boss modules of %s could not be loaded. The reason is in the chat."] = "无法加载 %s 的首领模块。原因见聊天窗口。",
		["The boss modules of %s are not loaded."] = "%s 的首领模块未加载。",
		["Nothing found."] = "没有找到。",
		["Load all raids to search their options (%d)"] = "加载所有副本以搜索其选项（%d）",
		["Big Wigs is currently disabled."] = "Big Wigs 当前已禁用。",
		["Enable"] = "启用",
		["Test"] = "测试",
		["Stop test"] = "停止测试",
		["Move displays"] = "移动显示框体",
		["Drag each display where you want it."] = "将各个框体拖到你想要的位置。",
		["Reset all"] = "全部重置",
		["Done"] = "完成",
		["Close"] = "关闭",
		["Options window"] = "选项窗口",
		["Open or close the options window."] = "打开或关闭选项窗口。",
		["Customize"] = "自定义",
		["Customized: %s"] = "已自定义：%s",
		["Bar"] = "计时条",
		["Message"] = "信息",
		["Sound"] = "声音",
		["Big icon"] = "大图标",
		["Spoken countdown"] = "语音倒数",
		["Only when it is on me"] = "仅当目标是我时",
		["Color"] = "颜色",
		["Even when I can't answer it"] = "即使我无法应对",
		["For an interrupt, a dispel or a taunt: shown even when your role or your spells can't answer it."] = "用于打断、驱散或嘲讽：即使你的职责或法术无法应对也会显示。",
		["Off: its messages, sounds and big icon are only for those who can %s. Right now you can."] = "关闭时：信息、声音和大图标仅提供给能够%s的玩家。你现在可以。",
		["Off: its messages, sounds and big icon are only for those who can %s. Right now you can't."] = "关闭时：信息、声音和大图标仅提供给能够%s的玩家。你现在不可以。",
		["Off: its messages, sounds and big icon are only for those who can %s. You can't, but you lead the raid: all but the big icon."] = "关闭时：信息、声音和大图标仅提供给能够%s的玩家。你不可以，但你是团队领袖：除大图标外都会显示。",
		["%s or %s"] = "%s或%s",
		["even when I can't answer it"] = "即使我无法应对",
		["interrupt"] = "打断施法",
		["dispel magic"] = "驱散魔法",
		["remove a curse"] = "解除诅咒",
		["cure a poison"] = "解毒",
		["cure a disease"] = "祛除疾病",
		["dispel an enemy's magic"] = "驱散敌人的魔法",
		["calm an enraged enemy"] = "安抚激怒的敌人",
		["use Mind Control"] = "使用精神控制",
		["tank"] = "担任坦克",
		["Default"] = "默认",
		["No sound"] = "无声音",
		["Reset this ability"] = "重置此技能",
		["Show the timer bars of this ability."] = "显示此技能的计时条。",
		["Show its messages on your screen. The raid warnings you send to the others are still sent."] = "在你的屏幕上显示此技能的信息。你发送给他人的团队警报仍会发送。",
		["Show its icon in the middle of your screen."] = "在屏幕中央显示此技能的图标。",
		["A voice counts the last seconds. Which voice, and from 3, 5 or 10: General settings, Sounds."] = "用语音数出最后几秒。语音以及从 3、5 或 10 开始：常规设置，声音。",
		["When it is on someone else: no message, no sound, no big icon, no countdown. Its bar stays."] = "目标是其他人时：没有信息、声音、大图标和倒数，但保留计时条。",
		["The sound played with it. It is played when you choose it."] = "此技能播放的声音。选择时会试听。",
		["Color of its bars and messages."] = "计时条和信息的颜色。",
		["no bar"] = "无计时条",
		["no message"] = "无信息",
		["no big icon"] = "无大图标",
		["no sound"] = "无声音",
		["sound: %s"] = "声音：%s",
		["countdown"] = "倒数",
		["no countdown"] = "无倒数",
		["only on me"] = "仅限自己",
		["White"] = "白色",
		["Yellow"] = "黄色",
		["Orange"] = "橙色",
		["Red"] = "红色",
		["Magenta"] = "品红",
		["Blue"] = "蓝色",
		["Cyan"] = "青色",
		["Green"] = "绿色",
		["Long"] = "长音",
		["Info"] = "提示",
		["Alert"] = "警示",
		["Alarm"] = "警报",
		["On you"] = "针对你",
		["Under you"] = "在你脚下",
		["Victory"] = "胜利",
		["Beware"] = "当心",
		["Run Away"] = "快跑",
	}
end)

------------------------------
--      What is shown       --
------------------------------

BigWigsOptionsWindow = {}
local W = BigWigsOptionsWindow

-- Raids in the order of the list, by the zone their group of options is made from. A group
-- not listed here comes after them, by name; the outdoor bosses are last.
local RAIDS = {
	"Molten Core", "Onyxia's Lair", "Blackwing Lair", "Zul'Gurub", "Ruins of Ahn'Qiraj", "Ahn'Qiraj",
	"Naxxramas", "Tower of Karazhan", "Emerald Sanctum", "Timbermaw Hold", "The Black Morass",
	"Blackrock Spire", "Dire Maul",
}

-- Where each plugin's options go in "General settings", by the plugin's global (a plugin's
-- name is translated). Any other is in "Other".
local SECTIONS = {
	{ "On your screen", { "BigWigsBars", "BigWigsMessages", "BigWigsOnYou", "BigWigsMobMarks", "BigWigsWarningSign", "BigWigsProximity", "BigWigsFrostBlast", "BigWigsMageTools" } },
	{ "Sounds and colors", { "BigWigsSound", "BigWigsColors", "BigWigsBossBlock" } },
	{ "In the world", { "BigWigsAreas", "BigWigsWorldIcons", "BigWigsTauntIcons", "BigWigsWorldMarkers", "BigWigsFarclip" } },
	{ "Raid", { "BigWigsRaidIcon", "BigWigsRaidWarn", "BigWigsPulltimer", "BigWigsBreak", "BigWigsFlash", "BigWigsCustomBar", "BigWigsGearCheck", "BigWigsCommonAuras",
		"BigWigsCombatAnnouncement", "BigWigsSpellRequests", "BigWigsTranq", "BigWigsRespawnTimers", "BigWigsWorldBuffs", "BigWigsVersionQuery" } },
}

-- Entries of the option table with a button of their own in the window
local OWN_BUTTON = { editlayout = true, priest = true, test = true, preview = true, options = true }
local BOSS_HEADER = { [CL["toggle"]] = true, [CL["reboot"]] = true, [CL["rebootall"]] = true, headerblankspotthingy = true }

-- An option's get/set/func/hidden/disabled: a function, or the name of a method of its handler
local function call(opt, handler, field, a)
	local f = opt[field]
	if type(f) == "function" then return f(a) end
	if type(f) == "string" then return handler[f](handler, a) end
	return f
end

local function nameOf(opt, key)
	return opt.guiName or opt.name or tostring(key)
end

-- Same order as the menus had: by order (100 when not given), then by name; negative orders last
local function sorted(args)
	local list = {}
	for key, opt in pairs(args) do
		local order = opt.order or 100
		tinsert(list, { key = key, opt = opt, late = order < 0, order = order, name = string.upper(nameOf(opt, key)) })
	end
	table.sort(list, function(a, b)
		if a.late ~= b.late then return b.late end
		if a.order ~= b.order then return a.order < b.order end
		if a.name ~= b.name then return a.name < b.name end
		return tostring(a.key) < tostring(b.key)
	end)
	return list
end

-- The bosses of a pack not loaded yet, from its .toc (## X-BigWigs-Bosses: A, B, C)
local function packBosses(pack)
	local names = {}
	for name in string.gfind(GetAddOnMetadata(pack, "X-BigWigs-Bosses") or "", "[^,]+") do
		name = string.gsub(string.gsub(name, "^%s+", ""), "%s+$", "")
		tinsert(names, BB:HasTranslation(name) and BB[name] or name)
	end
	return names
end

local function byName(a, b) return a.name < b.name end

-- The raids: { key, name, bosses = { { name, opt, module } }, packs }. `packs` are its packs not
-- loaded yet (nil when there is none); their bosses have a name only.
function W:ReadRaids()
	local groups = BigWigs.cmdtable.args[CL["boss"]].args
	local rank, zoneOf = {}, {}
	for i, zone in ipairs(RAIDS) do
		local here = BZ:HasTranslation(zone) and BZ[zone] or zone
		local key = BigWigs:GetZoneMenuKey(here)
		rank[key], zoneOf[key] = i, here
	end
	rank[CL["Outdoor Raid Bosses"]] = 1000

	local raids, byKey = {}, {}
	for key, group in pairs(groups) do
		local raid = { key = key, name = zoneOf[key] or group.name or key, bosses = {}, rank = rank[key] or 999 }
		for _, opt in pairs(group.args) do
			if opt.type == "group" then
				tinsert(raid.bosses, { name = opt.name, opt = opt, raid = raid,
					module = BigWigs:HasModule(opt.name) and BigWigs:GetModule(opt.name) or nil })
			end
		end
		for _, pack in ipairs(BigWigs.lodMenus[key] or {}) do
			if not IsAddOnLoaded(pack) then
				raid.packs = raid.packs or {}
				tinsert(raid.packs, pack)
				for _, name in ipairs(packBosses(pack)) do
					tinsert(raid.bosses, { name = name, raid = raid })
				end
			end
		end
		table.sort(raid.bosses, byName)
		if raid.packs or getn(raid.bosses) > 0 then
			tinsert(raids, raid)
			byKey[key] = raid
		end
	end
	table.sort(raids, function(a, b)
		if a.rank ~= b.rank then return a.rank < b.rank end
		return a.name < b.name
	end)
	self.raids, self.raidByKey, self.targets = raids, byKey, nil
	return raids
end

function W:FindBoss(raidKey, name)
	local raid = self.raidByKey[raidKey]
	if not raid then return nil end
	for _, boss in ipairs(raid.bosses) do
		if boss.name == name then return boss, raid end
	end
end

-- The boss the player targets, when it is one of the list (any mob that enables its module counts)
function W:TargetBoss()
	if not UnitExists("target") or UnitIsPlayer("target") then return nil end
	if not self.targets then
		local t = {}
		self.targets = t
		for _, raid in ipairs(self.raids) do
			for _, boss in ipairs(raid.bosses) do
				local trigger = boss.module and boss.module.enabletrigger
				if type(trigger) == "string" then
					t[trigger] = t[trigger] or boss
				elseif type(trigger) == "table" then
					for _, name in pairs(trigger) do
						if type(name) == "string" then t[name] = t[name] or boss end
					end
				end
			end
		end
		for _, raid in ipairs(self.raids) do
			for _, boss in ipairs(raid.bosses) do t[boss.name] = boss end
		end
	end
	return self.targets[UnitName("target") or ""]
end

-- The pages of "General settings": { title, pages = { { name, opt } } } per section
function W:ReadSections()
	local root = BigWigs.cmdtable.args
	local pageOf, left = {}, {}
	for _, parent in ipairs({ CL["plugin"], CL["extra"] }) do
		for key, opt in pairs(root[parent].args) do
			if opt.type == "group" then
				local page = { name = nameOf(opt, key), opt = opt, parent = root[parent] }
				pageOf[opt] = page
				tinsert(left, page)
			end
		end
	end
	-- what is directly in the table: the icon, the profile, on/off...
	local general = { type = "group", name = L["General"], args = {} }
	for key, opt in pairs(root) do
		if not OWN_BUTTON[key] and key ~= CL["boss"] and key ~= CL["plugin"] and key ~= CL["extra"] then
			general.args[key] = opt
		end
	end
	for key, opt in pairs(root[CL["plugin"]].args) do
		if opt.type ~= "group" then general.args[key] = opt end
	end

	local sections = { { title = "BigWigs", pages = { { name = L["General"], opt = general } } } }
	for _, def in ipairs(SECTIONS) do
		local section = { title = L[def[1]], pages = {} }
		for _, name in ipairs(def[2]) do
			local module = getglobal(name)
			local page = module and module.consoleOptions and pageOf[module.consoleOptions]
			if page and not page.placed then
				page.placed = true
				tinsert(section.pages, page)
			end
		end
		if getn(section.pages) > 0 then tinsert(sections, section) end
	end
	local other = { title = L["Other"], pages = {} }
	for _, page in ipairs(left) do
		if not page.placed then tinsert(other.pages, page) end
	end
	table.sort(other.pages, byName)
	if getn(other.pages) > 0 then tinsert(sections, other) end
	self.sections = sections
	return sections
end

-- A group's options as a flat list of lines { kind, opt, handler, off }; a group inside it is
-- a title followed by its own options
local function readRows(rows, group, handler, parents, skip, all)
	handler = group.handler or handler
	for _, entry in ipairs(sorted(group.args)) do
		local opt = entry.opt
		local h = opt.handler or handler
		if not (skip and skip[entry.key]) and (all or not call(opt, h, "hidden")) then
			local last = rows[getn(rows)]
			if opt.type == "group" then
				tinsert(rows, { kind = "title", opt = opt, text = nameOf(opt, entry.key) })
				local with = { opt }
				for _, p in ipairs(parents) do tinsert(with, p) end
				local before = getn(rows)
				readRows(rows, opt, h, with, nil, all)
				if getn(rows) == before then table.remove(rows) end
			elseif opt.type == "header" then
				local text = opt.name
				if type(text) == "string" and find(text, "%S") then
					tinsert(rows, { kind = "title", opt = opt, text = text })
				elseif last and last.kind ~= "line" and last.kind ~= "title" then
					tinsert(rows, { kind = "line" })
				end
			else
				local kind = opt.type
				if kind == "text" then kind = type(opt.validate) == "table" and "choice" or "edit" end
				tinsert(rows, { kind = kind, opt = opt, handler = h, parents = parents, text = nameOf(opt, entry.key) })
			end
		end
	end
	local n = getn(rows)
	if n > 0 and rows[n].kind == "line" then table.remove(rows) end
	return rows
end

-- The options of a boss with settings of their own (module.abilities, see Abilities.lua): their
-- keys, by the entry of the option table
local function abilitiesOf(module, group)
	local keys = {}
	if not module or not module.abilities then return keys end
	local names = AceLibrary("AceLocale-2.2"):new("BigWigs" .. module:ToString())
	for key in pairs(module.abilities) do
		local opt = names:HasTranslation(key .. "_cmd") and group.args[names[key .. "_cmd"]]
		if opt then keys[opt] = key end
	end
	return keys
end

function W:ReadPage(page)
	local rows = {}
	if page.boss then
		local title, lines = BigWigsBossRecords:GetLines(page.boss.module)
		if title then
			tinsert(rows, { kind = "title", text = title })
			for _, text in ipairs(lines) do tinsert(rows, { kind = "info", text = text }) end
			tinsert(rows, { kind = "line" })
		end
	end
	readRows(rows, page.opt, BigWigs, page.parent and { page.parent } or {}, page.boss and BOSS_HEADER)
	if page.boss then
		local module = page.boss.module
		local keys = abilitiesOf(module, page.opt)
		for _, row in ipairs(rows) do
			local key = row.kind == "toggle" and keys[row.opt]
			if key then row.module, row.key = module, key end
		end
	end
	return rows
end

local function isOff(row)
	if call(row.opt, row.handler, "disabled") then return true end
	for _, parent in ipairs(row.parents) do
		if call(parent, parent.handler or BigWigs, "disabled") then return true end
	end
	return false
end

-- Default of a boss module's option, as the core registers it (Core.lua, RegisterModule)
local function defaultOf(module, key)
	local v = module.defaultDB and module.defaultDB[key]
	if v == nil then return true end
	return v
end

-- How many options of a boss there are, and how many are not at their default
function W:CountOptions(module)
	local total, changed = 0, 0
	for _, key in pairs(module.toggleoptions or {}) do
		if key ~= -1 then
			total = total + 1
			local off = module.db.profile.offByHand
			if (module.db.profile[key] or false) ~= defaultOf(module, key) or off and off[key] or BigWigs:IsAbilityChanged(module, key) then changed = changed + 1 end
		end
	end
	return total, changed
end

function W:ResetBoss(module)
	for _, key in pairs(module.toggleoptions or {}) do
		if key ~= -1 then module.db.profile[key] = defaultOf(module, key) end
	end
	module.db.profile.offByHand = nil
	BigWigs:ResetAbility(module)
end

------------------------------
--         Search           --
------------------------------

-- { raid/boss/page lines } for the left list. Names and descriptions, in the client's language.
function W:Search(text)
	text = lower(text)
	local function has(s) return type(s) == "string" and find(lower(s), text, 1, true) end
	local bosses, pages, unloaded = {}, {}, 0

	local function matches(page)
		local hits = {}
		for _, row in ipairs(self:ReadPage(page)) do
			if row.opt and row.kind ~= "title" and (has(row.text) or has(row.opt.desc)) then
				tinsert(hits, row)
			end
		end
		return hits
	end

	for _, section in ipairs(self.sections) do
		for _, page in ipairs(section.pages) do
			local hits = matches(page)
			if has(page.name) or getn(hits) > 0 then tinsert(pages, { page = page, hits = hits }) end
		end
	end
	-- the bosses found by their own name first
	for pass = 1, 2 do
		for _, raid in ipairs(self.raids) do
			if pass == 1 and raid.packs then unloaded = unloaded + 1 end
			for _, boss in ipairs(raid.bosses) do
				local named = has(boss.name)
				if (pass == 1) == (named and true or false) then
					local hits = boss.opt and matches({ opt = boss.opt, boss = boss }) or {}
					if named or getn(hits) > 0 then tinsert(bosses, { boss = boss, hits = hits }) end
				end
			end
		end
	end
	return bosses, pages, unloaded
end

------------------------------
--      Loading packs       --
------------------------------

-- Loads what a raid misses; while the player fights, once the combat is over
function W:LoadRaid(raid)
	if not raid.packs then return end
	if UnitAffectingCombat("player") then
		self.pending = self.pending or {}
		self.pending[raid.key] = true
		self.frame:RegisterEvent("PLAYER_REGEN_ENABLED")
		return
	end
	self:LoadNow({ [raid.key] = true })
end

function W:LoadNow(keys)
	self.failed = self.failed or {}
	for key in pairs(keys) do
		local raid = self.raidByKey[key]
		if raid and raid.packs then
			BigWigsLoD:LoadPacks(raid.packs, raid.name)
			self.failed[key] = nil
			for _, pack in ipairs(raid.packs) do
				if not IsAddOnLoaded(pack) then self.failed[key] = true end
			end
		end
	end
	self:ReadRaids()
end

function W:ForgetPending()
	self.pending = nil
	self.frame:UnregisterEvent("PLAYER_REGEN_ENABLED")
end

------------------------------
--         Widgets          --
------------------------------

local LIST_LINE = 21
local LIST_LINES = 23
local PAGE_WIDTH = 520

local GOLD, WHITE, GREY, ORANGE = { 1, .82, 0 }, { 1, 1, 1 }, { .62, .62, .62 }, { 1, .6, .24 }

local function backdrop(frame, alpha)
	frame:SetBackdrop({
		bgFile = "Interface\\ChatFrame\\ChatFrameBackground", tile = true, tileSize = 16, -- plain white
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	frame:SetBackdropColor(.05, .05, .07, alpha)
	frame:SetBackdropBorderColor(.6, .6, .6, 1)
end

local function label(parent, font, width, height)
	local s = parent:CreateFontString(nil, "ARTWORK", font)
	s:SetJustifyH("LEFT")
	if width then s:SetWidth(width) end
	if height then s:SetHeight(height) end
	return s
end

local function setText(s, text, color)
	s:SetText(text or "")
	if color then s:SetTextColor(color[1], color[2], color[3]) end
end

local function button(parent, onClick)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetHeight(22)
	b:SetScript("OnClick", onClick)
	return b
end

local function setButton(b, text, minWidth)
	b:SetText(text)
	b:SetWidth(math.max(minWidth or 60, b:GetTextWidth() + 24))
end

local function setEnabled(b, on)
	if on then b:Enable() else b:Disable() end
end

local function highlight(frame)
	local t = frame:CreateTexture(nil, "HIGHLIGHT")
	t:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
	t:SetBlendMode("ADD")
	t:SetAlpha(.5)
	t:SetAllPoints(frame)
end

-- A list of lines of one height: only those seen have a frame, however long it is.
-- An item: { text, note, color, indent, sign, selected, click = function }
local function createList(parent, name, width, lines)
	local list = CreateFrame("Frame", nil, parent)
	list:SetWidth(width)
	list:SetHeight(lines * LIST_LINE + 10)
	backdrop(list, .9)
	list.lines, list.items = {}, {}

	local scroll = CreateFrame("ScrollFrame", name, list, "FauxScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", list, "TOPLEFT", 5, -5)
	scroll:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", -27, 5)
	list.scroll = scroll

	for i = 1, lines do
		local line = CreateFrame("Button", nil, list)
		line:SetHeight(LIST_LINE)
		line:SetPoint("TOPLEFT", list, "TOPLEFT", 6, -5 - (i - 1) * LIST_LINE)
		line.back = line:CreateTexture(nil, "BACKGROUND")
		line.back:SetAllPoints(line)
		line.back:SetTexture(.55, .43, .08, .5)
		highlight(line)
		line.sign = label(line, "GameFontNormal", 12, 14)
		line.note = label(line, "GameFontNormalSmall", nil, 14)
		line.note:SetJustifyH("RIGHT")
		line.note:SetPoint("RIGHT", line, "RIGHT", -4, 0)
		line.text = label(line, "GameFontNormal", nil, 14)
		line:SetScript("OnClick", function()
			if this.item and this.item.click then this.item.click() end
		end)
		list.lines[i] = line
	end

	list.Draw = function(self)
		local n = getn(self.items)
		FauxScrollFrame_Update(self.scroll, n, lines, LIST_LINE)
		local offset = FauxScrollFrame_GetOffset(self.scroll)
		local room = width - (n > lines and 34 or 12)
		for i, line in ipairs(self.lines) do
			local item = self.items[i + offset]
			line.item = item
			if item then
				local indent = item.indent or 4
				line:SetWidth(room)
				setText(line.sign, item.sign or "", GOLD)
				line.sign:SetPoint("LEFT", line, "LEFT", 4, 0)
				setText(line.note, item.note or "", item.noteColor or GREY)
				line.text:ClearAllPoints()
				line.text:SetPoint("LEFT", line, "LEFT", indent, 0)
				line.text:SetWidth(room - indent - 8 - (item.note and line.note:GetStringWidth() or 0))
				setText(line.text, item.text, item.color or WHITE)
				if item.selected then line.back:Show() else line.back:Hide() end
				line:EnableMouse(item.click and true or false)
				line:Show()
			else
				line:Hide()
			end
		end
	end
	list.Set = function(self, items, fromTop)
		self.items = items
		if fromTop then
			self.scroll.offset = 0
			getglobal(name .. "ScrollBar"):SetValue(0)
		end
		self:Draw()
	end
	scroll:SetScript("OnVerticalScroll", function()
		FauxScrollFrame_OnVerticalScroll(LIST_LINE, function() list:Draw() end)
	end)
	return list
end

------------------------------
--     Lines of a page      --
------------------------------

local function isTyping(box) return box.typing end

local function valueOf(row)
	return call(row.opt, row.handler, "get")
end

-- every change goes through here: the option's own `set`, then what it may have changed around
local function setValue(row, value)
	call(row.opt, row.handler, "set", value)
	W:Refresh()
end

-- the choices of a "text" option with a validate table: value to set, text to show
local function choicesOf(opt)
	if opt.choices then return opt.choices end
	local list, isList = {}, true
	for key in pairs(opt.validate) do
		if type(key) ~= "number" then isList = false end
	end
	if isList then
		for _, text in ipairs(opt.validate) do tinsert(list, { value = text, name = tostring(text) }) end
	else
		for key, text in pairs(opt.validate) do tinsert(list, { value = key, name = tostring(text) }) end
		table.sort(list, byName)
	end
	return list
end

local function numberText(opt, v)
	if opt.isPercent then return format("%d%%", v * 100 + .5) end
	local step = opt.step or 0
	if step >= 1 then return format("%d", v + .5) end
	return format(step > 0 and step < .1 and "%.2f" or "%.1f", v)
end

-- Per kind of line: create its frame, and fill it with a row. `value` shows the current value
-- and is also called while the window stays open (a /bw command may change it).
local KINDS = {}

KINDS.line = {
	create = function(f)
		local t = f:CreateTexture(nil, "ARTWORK")
		t:SetTexture(.3, .3, .3, 1)
		t:SetHeight(1)
		t:SetPoint("LEFT", f, "LEFT", 4, 0)
		t:SetPoint("RIGHT", f, "RIGHT", -4, 0)
	end,
	fill = function() return 11 end,
}

KINDS.title = {
	create = function(f)
		f.text:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -10)
	end,
	color = GOLD,
	fill = function() return 30 end,
}

-- a text to read only (statistics)
KINDS.info = {
	create = function(f)
		f.text:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -1)
	end,
	fill = function() return 15 end,
}

local function checkBox(f)
	f.box = f:CreateTexture(nil, "ARTWORK")
	f.box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
	f.box:SetWidth(24)
	f.box:SetHeight(24)
	f.box:SetPoint("TOPLEFT", f, "TOPLEFT", 1, 1)
	f.check = f:CreateTexture(nil, "OVERLAY")
	f.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
	f.check:SetAllPoints(f.box)
	f.text:SetPoint("TOPLEFT", f, "TOPLEFT", 28, -4)
	highlight(f)
	f:SetScript("OnClick", function()
		if not this.off then setValue(this.row, not valueOf(this.row)) end
	end)
end

KINDS.toggle = {
	indent = 28,
	create = function(f)
		checkBox(f)
		-- for an ability with settings of its own (Abilities.lua): opens them under the line
		f.more = button(f, function() W:OpenAbility(this:GetParent().row) end)
		f.more:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -3)
		f.custom = label(f, "GameFontNormalSmall")
	end,
	fill = function(f, row)
		if row.key then
			setButton(f.more, W:IsAbilityOpen(row) and L["Close"] or L["Customize"], 84)
			f.more:Show()
		else
			f.more:Hide()
		end
		f.text:SetWidth(PAGE_WIDTH - (row.key and 130 or 40))
		return 22
	end,
	value = function(f, v)
		if v then f.check:Show() else f.check:Hide() end
	end,
}

KINDS.execute = {
	create = function(f)
		f.button = button(f, function()
			local row = this:GetParent().row
			call(row.opt, row.handler, "func")
			W:Refresh()
		end)
		f.button:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -2)
	end,
	fill = function(f, row)
		setText(f.text, "")
		setButton(f.button, row.text, 110)
		return 27
	end,
	enable = function(f, on) setEnabled(f.button, on) end,
}

KINDS.range = {
	create = function(f)
		f.text:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -6)
		f.text:SetWidth(210)
		f.text:SetHeight(14)
		local s = CreateFrame("Slider", nil, f)
		s:SetOrientation("HORIZONTAL")
		s:SetWidth(180)
		s:SetHeight(17)
		s:SetPoint("TOPLEFT", f, "TOPLEFT", 222, -4)
		s:SetBackdrop({
			bgFile = "Interface\\Buttons\\UI-SliderBar-Background", tile = true, tileSize = 8,
			edgeFile = "Interface\\Buttons\\UI-SliderBar-Border", edgeSize = 8,
			insets = { left = 3, right = 3, top = 6, bottom = 6 },
		})
		s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
		s:EnableMouse(true)
		f.number = label(f, "GameFontNormal", 60, 14)
		f.number:SetPoint("LEFT", s, "RIGHT", 8, 0)
		s:SetScript("OnValueChanged", function()
			local line = this:GetParent()
			if line.filling or line.off or not line.row then return end
			local opt, v = line.row.opt, this:GetValue()
			local min, step = opt.min or 0, opt.step or 0
			if step > 0 then v = min + math.floor((v - min) / step + .5) * step end
			v = math.min(v, opt.max or 1)
			if v == line.shown then return end
			line.shown = v
			setText(line.number, numberText(opt, v))
			call(opt, line.row.handler, "set", v) -- (no refresh in the middle of a drag)
		end)
		f.slider = s
	end,
	fill = function(f, row)
		f.filling = true
		f.slider:SetMinMaxValues(row.opt.min or 0, row.opt.max or 1)
		f.slider:SetValueStep(row.opt.step or .01)
		f.filling = nil
		return 25
	end,
	value = function(f, v)
		v = tonumber(v) or f.row.opt.min or 0
		if f.shown and math.abs(v - f.shown) < .0001 then return end
		f.filling, f.shown = true, v
		f.slider:SetValue(v)
		f.filling = nil
		setText(f.number, numberText(f.row.opt, v))
	end,
	enable = function(f, on) f.slider:EnableMouse(on) end,
}

local function choiceButton(f, width, x)
	local b = CreateFrame("Button", nil, f)
	b:SetWidth(width)
	b:SetHeight(24)
	b:SetPoint("TOPLEFT", f, "TOPLEFT", x, -2)
	backdrop(b, .9)
	highlight(b)
	f.chosen = label(b, "GameFontHighlight", width - 38, 14)
	f.chosen:SetPoint("LEFT", b, "LEFT", 8, 0)
	local arrow = b:CreateTexture(nil, "ARTWORK")
	arrow:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
	arrow:SetWidth(22)
	arrow:SetHeight(22)
	arrow:SetPoint("RIGHT", b, "RIGHT", -2, 0)
	b:SetScript("OnClick", function() W:OpenChoices(this:GetParent()) end)
	f.button = b
end

KINDS.choice = {
	create = function(f)
		f.text:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -7)
		f.text:SetWidth(210)
		f.text:SetHeight(14)
		choiceButton(f, 200, 220)
	end,
	fill = function() return 28 end,
	value = function(f, v)
		local text, color = v, nil
		for _, choice in ipairs(choicesOf(f.row.opt)) do
			if choice.value == v then text, color = choice.name, choice.color end
		end
		setText(f.chosen, text ~= nil and tostring(text) or "", color or WHITE)
	end,
	enable = function(f, on) f.button:EnableMouse(on) end,
}

KINDS.edit = {
	create = function(f)
		f.text:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -7)
		f.text:SetWidth(210)
		f.text:SetHeight(14)
		W.edits = (W.edits or 0) + 1
		local e = CreateFrame("EditBox", "BigWigsOptionsFrameEdit" .. W.edits, f, "InputBoxTemplate")
		e:SetAutoFocus(false)
		e:SetWidth(190)
		e:SetHeight(20)
		e:SetPoint("TOPLEFT", f, "TOPLEFT", 227, -4)
		e:SetScript("OnEditFocusGained", function() this.typing = true end)
		e:SetScript("OnEditFocusLost", function() this.typing = nil end)
		e:SetScript("OnEscapePressed", function() this:ClearFocus() end)
		e:SetScript("OnEnterPressed", function()
			local row, text = this:GetParent().row, this:GetText()
			local ok = true
			if type(row.opt.validate) == "function" or type(row.opt.validate) == "string" then
				ok = call(row.opt, row.handler, "validate", text)
			end
			if not ok then return end
			this:ClearFocus()
			this.typing = nil
			if row.opt.get == false then this:SetText("") end
			setValue(row, text)
		end)
		f.edit = e
	end,
	fill = function(f, row)
		if f.opt ~= row.opt then -- (the same page drawn again keeps what is being typed)
			f.opt = row.opt
			f.edit:ClearFocus()
			f.edit.typing = nil
			f.edit:SetText("")
		end
		return 27
	end,
	value = function(f, v)
		v = v and tostring(v) or ""
		if f.row.opt.get == false or isTyping(f.edit) or f.edit:GetText() == v then return end
		f.edit:SetText(v)
	end,
	enable = function(f, on)
		f.edit:EnableMouse(on)
		if not on then f.edit:ClearFocus() end
	end,
}

KINDS.color = {
	indent = 28,
	create = function(f)
		local border = f:CreateTexture(nil, "BORDER")
		border:SetTexture(.7, .7, .7, 1)
		border:SetWidth(18)
		border:SetHeight(18)
		border:SetPoint("TOPLEFT", f, "TOPLEFT", 5, -2)
		f.swatch = f:CreateTexture(nil, "ARTWORK")
		f.swatch:SetWidth(14)
		f.swatch:SetHeight(14)
		f.swatch:SetPoint("CENTER", border, "CENTER", 0, 0)
		f.text:SetPoint("TOPLEFT", f, "TOPLEFT", 28, -4)
		highlight(f)
		f:SetScript("OnClick", function()
			if this.off then return end
			local row = this.row
			local r, g, b = valueOf(row)
			local function pick(r, g, b)
				local set = row.opt.set
				if type(set) == "string" then row.handler[set](row.handler, r, g, b) else set(r, g, b) end
				W:ShowValues()
			end
			ColorPickerFrame.func = nil
			ColorPickerFrame.hasOpacity = nil
			ColorPickerFrame:SetColorRGB(r or 1, g or 1, b or 1)
			ColorPickerFrame.func = function() pick(ColorPickerFrame:GetColorRGB()) end
			ColorPickerFrame.cancelFunc = function() pick(r or 1, g or 1, b or 1) end
			ShowUIPanel(ColorPickerFrame)
		end)
	end,
	fill = function() return 22 end,
	value = function(f, r, g, b)
		f.swatch:SetTexture(r or 1, g or 1, b or 1, 1)
	end,
}

------------------------------
--  Settings of an ability  --
------------------------------

-- What each setting is called, and what it does (its tooltip; under the line for "me")
local FIELDS = {
	bar = { L["Bar"], L["Show the timer bars of this ability."], off = L["no bar"] },
	message = { L["Message"], L["Show its messages on your screen. The raid warnings you send to the others are still sent."], off = L["no message"] },
	sign = { L["Big icon"], L["Show its icon in the middle of your screen."], off = L["no big icon"] },
	countdown = { L["Spoken countdown"], L["A voice counts the last seconds. Which voice, and from 3, 5 or 10: General settings, Sounds."], on = L["countdown"], off = L["no countdown"] },
	me = { L["Only when it is on me"], L["When it is on someone else: no message, no sound, no big icon, no countdown. Its bar stays."], on = L["only on me"] },
	everyone = { L["Even when I can't answer it"], L["For an interrupt, a dispel or a taunt: shown even when your role or your spells can't answer it."], on = L["even when I can't answer it"] },
	sound = { L["Sound"], L["The sound played with it. It is played when you choose it."] },
	color = { L["Color"], L["Color of its bars and messages."] },
}
-- The lines of the panel: one or two settings each, those the ability doesn't have left out
local LAYOUT = { { "bar", "message", "sign", "countdown" }, { "me" }, { "everyone" }, { "sound", "color" } }
-- those alone on their line, with their help under it
local WIDE = { me = true, everyone = true }

-- The needs of Roles.lua, after "those who can"
local NEEDS = {
	interrupt = L["interrupt"], magic = L["dispel magic"], curse = L["remove a curse"], poison = L["cure a poison"], disease = L["cure a disease"],
	purge = L["dispel an enemy's magic"], tranq = L["calm an enraged enemy"], mindcontrol = L["use Mind Control"], taunt = L["tank"],
}
local function needHelp(module, key)
	local needs, text = BigWigs:AbilityNeed(module, key), nil
	for need in string.gfind(needs, "[^+]+") do
		text = text and format(L["%s or %s"], text, NEEDS[need]) or NEEDS[need]
	end
	if BigWigs:LeadsRaid() and not BigWigs:CanAnswer(needs) then
		return format(L["Off: its messages, sounds and big icon are only for those who can %s. You can't, but you lead the raid: all but the big icon."], text)
	end
	return format(BigWigs:CanAnswer(needs) and L["Off: its messages, sounds and big icon are only for those who can %s. Right now you can."]
		or L["Off: its messages, sounds and big icon are only for those who can %s. Right now you can't."], text)
end

-- (values: what Abilities.lua keeps; "default" stands for nothing chosen)
local SOUNDS = {
	{ value = "default", name = L["Default"] }, { value = "none", name = L["No sound"] },
	{ value = "Long", name = L["Long"] }, { value = "Info", name = L["Info"] }, { value = "Alert", name = L["Alert"] },
	{ value = "Alarm", name = L["Alarm"] }, { value = "Victory", name = L["Victory"] }, { value = "Beware", name = L["Beware"] },
	{ value = "RunAway", name = L["Run Away"] }, { value = "OnYou", name = L["On you"] }, { value = "UnderYou", name = L["Under you"] },
}
local COLORS = {
	{ value = "default", name = L["Default"] },
	{ value = "white", name = L["White"], color = { 1, 1, 1 } }, { value = "yellow", name = L["Yellow"], color = { 1, 1, 0 } },
	{ value = "orange", name = L["Orange"], color = { 1, .5, 0 } }, { value = "red", name = L["Red"], color = { 1, 0, 0 } },
	{ value = "magenta", name = L["Magenta"], color = { 1, 0, 1 } }, { value = "blue", name = L["Blue"], color = { .2, .4, 1 } },
	{ value = "cyan", name = L["Cyan"], color = { 0, 1, 1 } }, { value = "green", name = L["Green"], color = { 0, 1, 0 } },
}

local function nameIn(choices, value)
	for _, choice in ipairs(choices) do
		if choice.value == value then return choice.name end
	end
	return tostring(value)
end

-- An entry like those of the option table, so that the lines and the list of choices work alike
local function fieldOption(module, key, field)
	local opt = { disabled = function() return not module:IsOn(key) end }
	if field == "sound" then
		opt.choices = SOUNDS
		opt.get = function()
			local v = BigWigs:GetAbilitySetting(module, key, "sound")
			if v == true then return "default" end
			return v or "none"
		end
		opt.set = function(v)
			local sound = v
			if v == "default" then sound = true elseif v == "none" then sound = false end
			BigWigs:SetAbilitySetting(module, key, "sound", sound)
			if type(sound) == "string" then BigWigs:TriggerEvent("BigWigs_Sound", sound) end
		end
	elseif field == "color" then
		opt.choices = COLORS
		opt.get = function() return BigWigs:GetAbilitySetting(module, key, "color") or "default" end
		opt.set = function(v)
			if v == "default" then v = nil end
			BigWigs:SetAbilitySetting(module, key, "color", v)
		end
	else
		opt.get = function() return BigWigs:GetAbilitySetting(module, key, field) end
		opt.set = function(v) BigWigs:SetAbilitySetting(module, key, field, v and true or false) end
	end
	return opt
end

-- What was changed, in a few words ("" when nothing was)
function W:AbilitySummary(module, key)
	if not BigWigs:IsAbilityChanged(module, key) then return "" end
	local set, text = module.db.profile.abilitySettings[key], nil
	for _, line in ipairs(LAYOUT) do
		for _, field in ipairs(line) do
			local v, word = set[field], nil
			if v ~= nil and BigWigs:HasAbilitySetting(module, key, field) then
				if field == "color" then
					word = nameIn(COLORS, v)
				elseif field == "sound" then
					word = v and format(L["sound: %s"], nameIn(SOUNDS, v)) or L["no sound"]
				else
					word = v and FIELDS[field].on or not v and FIELDS[field].off
				end
			end
			if word then text = text and text .. ", " .. word or word end
		end
	end
	return text and format(L["Customized: %s"], text) or ""
end

function W:IsAbilityOpen(row)
	return self.ability and self.ability.module == row.module and self.ability.key == row.key and true or false
end

-- One at a time: opening one closes the other
function W:OpenAbility(row)
	if self:IsAbilityOpen(row) then
		self.ability = nil
	else
		self.ability = { module = row.module, key = row.key, show = true }
	end
	self:Refresh()
end

local function showHelp()
	local field = FIELDS[this.field]
	GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
	GameTooltip:SetText(field[1], 1, .82, 0)
	GameTooltip:AddLine(field[2], 1, 1, 1, 1)
	GameTooltip:Show()
end
local function hideHelp() GameTooltip:Hide() end

-- The panel under the line of an ability. A setting to add: FIELDS, LAYOUT and fieldOption; the
-- panel gets as many lines as the ability needs.
local HALF = 232
local function createField(f, name)
	local field = CreateFrame("Button", nil, f.box)
	field.field = name
	field.text = label(field, "GameFontHighlight", nil, 14)
	field.text:SetText(FIELDS[name][1])
	if name == "sound" or name == "color" then
		field:SetWidth(HALF)
		field:SetHeight(26)
		field.kind = KINDS.choice
		field.text:SetPoint("TOPLEFT", field, "TOPLEFT", 6, -7)
		choiceButton(field, 160, 64)
	else
		field:SetWidth(WIDE[name] and 2 * HALF or HALF)
		field:SetHeight(22)
		field.kind = KINDS.toggle
		checkBox(field)
		if WIDE[name] then
			field.help = label(field, "GameFontNormalSmall", 2 * HALF - 34)
			field.help:SetPoint("TOPLEFT", field, "TOPLEFT", 28, -18)
			setText(field.help, FIELDS[name][2], GREY)
		end
	end
	field:SetScript("OnEnter", showHelp)
	field:SetScript("OnLeave", hideHelp)
	field:SetScript("OnHide", hideHelp)
	return field
end

KINDS.ability = {
	create = function(f)
		f.box = CreateFrame("Frame", nil, f)
		f.box:SetPoint("TOPLEFT", f, "TOPLEFT", 28, 0)
		f.box:SetWidth(2 * HALF + 16)
		backdrop(f.box, .9)
		f.fields = {}
		for _, line in ipairs(LAYOUT) do
			for _, name in ipairs(line) do f.fields[name] = createField(f, name) end
		end
		f.reset = button(f.box, function()
			local row = this:GetParent():GetParent().row
			BigWigs:ResetAbility(row.module, row.key)
			W:Refresh()
		end)
		setButton(f.reset, L["Reset this ability"], 110)
		f.reset:SetPoint("BOTTOMRIGHT", f.box, "BOTTOMRIGHT", -8, 7)
	end,
	fill = function(f, row)
		local y = 8
		for _, line in ipairs(LAYOUT) do
			local column, tall = 0, 0
			for _, name in ipairs(line) do
				local field = f.fields[name]
				if BigWigs:HasAbilitySetting(row.module, row.key, name) then
					if column == 2 then column, y = 0, y + tall end
					field.row = { opt = fieldOption(row.module, row.key, name), handler = row.module, parents = {} }
					if name == "everyone" then setText(field.help, needHelp(row.module, row.key), GREY) end
					field:ClearAllPoints()
					field:SetPoint("TOPLEFT", f.box, "TOPLEFT", 8 + column * HALF, -y)
					tall = field:GetHeight() + 2 + (field.help and math.max(field.help:GetHeight(), 11) or 0)
					column = column + 1
					field:Show()
				else
					field.row = nil
					field:Hide()
				end
			end
			y = y + tall
		end
		f.box:SetHeight(y + 34)
		return y + 38
	end,
	value = function(f)
		for _, field in pairs(f.fields) do
			if field.row then
				field.off = f.off
				field.kind.value(field, valueOf(field.row))
			end
		end
		setEnabled(f.reset, not f.off and BigWigs:IsAbilityChanged(f.row.module, f.row.key))
	end,
	enable = function(f, on)
		for name, field in pairs(f.fields) do
			field:EnableMouse(on)
			if field.button then field.button:EnableMouse(on) end
		end
	end,
}

-- The lines' frames are kept per kind and used again by the next page
function W:TakeLine(kind)
	local pool = self.pools[kind]
	if not pool then
		pool = { used = 0 }
		self.pools[kind] = pool
	end
	pool.used = pool.used + 1
	local f = pool[pool.used]
	if not f then
		f = CreateFrame("Button", nil, self.page)
		f:SetWidth(PAGE_WIDTH)
		f.back = f:CreateTexture(nil, "BACKGROUND")
		f.back:SetTexture(1, .82, 0, .18)
		f.back:SetAllPoints(f)
		f.text = label(f, "GameFontHighlight", PAGE_WIDTH - 40, 14)
		f.desc = label(f, "GameFontNormalSmall")
		f.desc:SetJustifyV("TOP")
		KINDS[kind].create(f)
		pool[pool.used] = f
	end
	return f
end

local function descriptionOf(row)
	local desc = row.opt and row.opt.desc
	if desc == row.text or type(desc) ~= "string" then desc = nil end
	local now = desc and row.opt.now and row.opt.now()
	if now then desc = desc .. " " .. now end
	if row.opt and row.opt.usage and row.kind == "edit" then
		desc = (desc and desc .. " " or "") .. row.opt.usage
	end
	return desc
end

function W:DrawPage(page, fromTop)
	for _, pool in pairs(self.pools) do
		pool.used = 0
		for _, f in ipairs(pool) do f:Hide() end
	end
	self.shown = {}
	local y, hit, panel = 0, nil, nil
	local rows = page and self:ReadPage(page) or {}
	for i, row in ipairs(rows) do
		if row.key and self:IsAbilityOpen(row) then
			local module, key = row.module, row.key
			tinsert(rows, i + 1, { kind = "ability", module = module, key = key, handler = module, parents = row.parents,
				opt = { disabled = function() return not module:IsOn(key) end } })
			break
		end
	end
	for _, row in ipairs(rows) do
		local kind = KINDS[row.kind]
		local f = self:TakeLine(row.kind)
		f.row, f.kind = row, kind
		if f.row.kind == "range" then f.shown = nil end
		setText(f.text, row.text, kind.color or WHITE)
		local height = kind.fill(f, row)
		local desc = descriptionOf(row)
		if desc then
			local x = kind.indent or 4
			f.desc:ClearAllPoints()
			if row.kind == "execute" then
				x = f.button:GetWidth() + 14
				f.desc:SetPoint("TOPLEFT", f, "TOPLEFT", x, -7)
			else
				f.desc:SetPoint("TOPLEFT", f, "TOPLEFT", x, 4 - height)
			end
			f.desc:SetWidth(PAGE_WIDTH - x - (row.kind == "toggle" and row.key and 102 or 6))
			setText(f.desc, desc, GREY)
			f.desc:Show()
			local tall = math.max(f.desc:GetHeight(), 11)
			height = row.kind == "execute" and math.max(height, tall + 13) or height + tall
		else
			f.desc:Hide()
		end
		if row.kind == "toggle" then
			local summary = row.key and self:AbilitySummary(row.module, row.key) or ""
			f.custom:ClearAllPoints()
			f.custom:SetPoint("TOPLEFT", f, "TOPLEFT", 28, 3 - height)
			f.custom:SetWidth(PAGE_WIDTH - 130)
			setText(f.custom, summary, ORANGE)
			if summary ~= "" then height = height + math.max(f.custom:GetHeight(), 11) + 1 end
			if row.key then height = math.max(height, 28) end
		elseif row.kind == "ability" then
			panel = y + height
		end
		f:SetHeight(height)
		f:ClearAllPoints()
		f:SetPoint("TOPLEFT", self.page, "TOPLEFT", 0, -y)
		if self.hit and self.hit == row.opt then
			f.back:Show()
			hit = y
		elseif row.kind == "toggle" and row.key and self:IsAbilityOpen(row) then
			f.back:Show()
		else
			f.back:Hide()
		end
		f:Show()
		tinsert(self.shown, f)
		y = y + height + 3
	end
	self.page:SetHeight(math.max(y, 1))
	self.scroll:UpdateScrollChildRect()
	if fromTop then
		local top = math.max(0, y - self.scroll:GetHeight())
		self.scroll:SetVerticalScroll(0)
		getglobal("BigWigsOptionsFramePageScrollBar"):SetMinMaxValues(0, top)
		getglobal("BigWigsOptionsFramePageScrollBar"):SetValue(hit and math.min(top, math.max(0, hit - 60)) or 0)
	elseif panel and self.ability.show then
		-- just opened: the whole panel in sight
		local hidden = panel - self.scroll:GetHeight()
		if hidden > self.scroll:GetVerticalScroll() then
			local bar = getglobal("BigWigsOptionsFramePageScrollBar")
			bar:SetMinMaxValues(0, math.max(0, y - self.scroll:GetHeight()))
			bar:SetValue(hidden)
		end
	end
	if self.ability then self.ability.show = nil end
	self:ShowValues()
end

function W:ShowValues()
	for _, f in ipairs(self.shown) do
		if f.row.handler then
			local off = isOff(f.row)
			f.off = off
			f:SetAlpha(off and .4 or 1)
			if f.kind.enable then f.kind.enable(f, not off) end
			if f.kind.value then f.kind.value(f, valueOf(f.row)) end
		end
	end
end

-- The list of an option's choices, under its button
function W:OpenChoices(line)
	if line.off then return end
	local menu = self.choices
	if not menu then
		menu = createList(self.frame, "BigWigsOptionsFrameChoices", 200, 10)
		menu:SetFrameStrata("DIALOG")
		menu:EnableMouse(true)
		self.choices = menu
	elseif menu:IsShown() and menu.row == line.row then
		menu:Hide()
		return
	end
	local row, current = line.row, valueOf(line.row)
	local items = {}
	for _, choice in ipairs(choicesOf(row.opt)) do
		local value = choice.value
		tinsert(items, { text = choice.name, color = choice.color, selected = value == current, click = function()
			menu:Hide()
			setValue(row, value)
		end })
	end
	menu.row = row
	menu:SetHeight(math.min(getn(items), 10) * LIST_LINE + 10)
	menu:ClearAllPoints()
	local bottom, limit = line.button:GetBottom(), self.frame:GetBottom()
	if bottom and limit and bottom - menu:GetHeight() < limit then
		menu:SetPoint("BOTTOMLEFT", line.button, "TOPLEFT", 0, -2) -- (no room under it)
	else
		menu:SetPoint("TOPLEFT", line.button, "BOTTOMLEFT", 0, 2)
	end
	menu:Show()
	menu:Set(items, true)
end

------------------------------
--      The left list       --
------------------------------

function W:SelectBoss(boss, hit)
	self.tab, self.hit, self.ability = "boss", hit, nil
	self.boss = { raid = boss.raid.key, name = boss.name }
	self.open[boss.raid.key] = true
	self:LoadRaid(boss.raid)
	self:Refresh(true)
end

function W:SelectPage(page, hit)
	self.tab, self.hit = "general", hit
	self.general = page.opt
	self:Refresh(true)
end

function W:ToggleRaid(raid)
	self.open[raid.key] = not self.open[raid.key] or nil
	if self.open[raid.key] then self:LoadRaid(raid) end
	self:Refresh()
end

function W:LoadAll()
	local keys = {}
	for _, raid in ipairs(self.raids) do
		if raid.packs then
			if UnitAffectingCombat("player") then self:LoadRaid(raid) else keys[raid.key] = true end
		end
	end
	self:LoadNow(keys)
	self:Refresh()
end

function W:BossItem(boss, indent)
	local item = { text = boss.name, indent = indent, click = function() self:SelectBoss(boss) end }
	item.selected = self.tab == "boss" and self.boss and self.boss.name == boss.name and self.boss.raid == boss.raid.key
	if not boss.opt then
		item.color = GREY
	elseif boss.module then
		local _, changed = self:CountOptions(boss.module)
		if changed > 0 then item.note, item.noteColor = tostring(changed), ORANGE end
	end
	return item
end

function W:ListItems()
	local items = {}
	local text = self.search
	if text then
		local bosses, pages, unloaded = self:Search(text)
		if getn(pages) > 0 then tinsert(items, { text = L["General settings"], color = GOLD }) end
		for _, found in ipairs(pages) do
			local page = found.page
			tinsert(items, { text = page.name, indent = 10, selected = self.tab == "general" and self.general == page.opt,
				click = function() self:SelectPage(page) end })
			for _, row in ipairs(found.hits) do
				local opt = row.opt
				tinsert(items, { text = row.text, indent = 24, color = GREY, click = function() self:SelectPage(page, opt) end })
			end
		end
		if getn(bosses) > 0 then tinsert(items, { text = L["Bosses"], color = GOLD }) end
		for _, found in ipairs(bosses) do
			local boss = found.boss
			local item = self:BossItem(boss, 10)
			item.note, item.noteColor = boss.raid.name, GREY
			tinsert(items, item)
			for _, row in ipairs(found.hits) do
				local opt = row.opt
				tinsert(items, { text = row.text, indent = 24, color = GREY, click = function() self:SelectBoss(boss, opt) end })
			end
		end
		if getn(items) == 0 then tinsert(items, { text = L["Nothing found."], color = GREY }) end
		if unloaded > 0 then
			tinsert(items, { text = format(L["Load all raids to search their options (%d)"], unloaded), color = ORANGE,
				note = self.pending and L["after combat"], click = function() self:LoadAll() end })
		end
	elseif self.tab == "general" then
		for _, section in ipairs(self.sections) do
			tinsert(items, { text = section.title, color = GOLD })
			for _, p in ipairs(section.pages) do
				local page = p
				tinsert(items, { text = page.name, indent = 16, selected = self.general == page.opt, click = function() self:SelectPage(page) end })
			end
		end
	else
		local target = self:TargetBoss()
		if target then
			tinsert(items, { text = format(L["Target: %s"], target.name), color = ORANGE, click = function() self:SelectBoss(target) end })
		end
		for _, r in ipairs(self.raids) do
			local raid = r
			local open = self.open[raid.key]
			local note = tostring(getn(raid.bosses))
			if raid.packs then note = self.pending and self.pending[raid.key] and L["after combat"] or L["not loaded"] end
			tinsert(items, { text = raid.name, indent = 18, sign = open and "-" or "+", color = raid.packs and GREY or GOLD,
				note = note, click = function() self:ToggleRaid(raid) end })
			if open then
				for _, boss in ipairs(raid.bosses) do tinsert(items, self:BossItem(boss, 28)) end
			end
		end
	end
	return items
end

------------------------------
--       The window         --
------------------------------

StaticPopupDialogs["BIGWIGS_BOSS_DEFAULTS"] = {
	text = L["Put every option of %s back to its default? The other bosses are not changed."],
	button1 = YES,
	button2 = NO,
	OnAccept = function()
		if W.resetting then W:ResetBoss(W.resetting) end
		W.resetting = nil
		if W.frame:IsVisible() then W:Refresh() end
	end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
}

-- What the header and the list show that can change by itself while the window is open
function W:State()
	local module = self.module
	local target = self:TargetBoss()
	local _, changed, pulls = 0, 0, 0
	if module then
		_, changed = self:CountOptions(module)
		pulls = BigWigsBossRecords:GetStatistics(module)
	end
	return changed .. "/" .. pulls .. "/" .. (BigWigs:LeadsRaid() and "1" or "0") .. (BigWigs:IsActive() and "1" or "0") .. (module and BigWigs:IsModuleActive(module) and "1" or "0")
		.. (BigWigsTest and BigWigsTest.testRunning and "1" or "0") .. (target and target.name or "")
end

function W:DrawHeader()
	local f = self.frame
	local title, sub, message = "", "", nil
	self.module = nil
	local page
	if self.tab == "boss" then
		local boss, raid
		if self.boss then boss, raid = self:FindBoss(self.boss.raid, self.boss.name) end
		if not boss then
			message = L["Choose a boss on the left."]
		elseif not boss.opt then
			title, sub = boss.name, raid.name
			if self.pending and self.pending[raid.key] then
				message = format(L["You are in combat. The boss modules of %s will be loaded when the combat ends."], raid.name)
			elseif self.failed and self.failed[raid.key] then
				message = format(L["The boss modules of %s could not be loaded. The reason is in the chat."], raid.name)
			else
				message = format(L["The boss modules of %s are not loaded."], raid.name)
			end
		else
			page = { opt = boss.opt, boss = boss, parent = BigWigs.cmdtable.args[CL["boss"]] }
			title, sub = boss.name, raid.name
			self.module = boss.module
		end
	else
		for _, section in ipairs(self.sections) do
			for _, p in ipairs(section.pages) do
				if p.opt == self.general then page = p end
			end
		end
		page = page or self.sections[1].pages[1]
		self.general = page.opt
		title, sub = page.name, page.opt.desc ~= page.name and page.opt.desc or ""
	end

	local module, active = self.module, BigWigs:IsActive()
	if module then
		local running = BigWigs:IsModuleActive(module)
		local total, changed = self:CountOptions(module)
		sub = sub .. " - " .. format(L["%d options"], total)
		if changed > 0 then sub = sub .. " - |cffff9a3c" .. format(L["%d changed"], changed) .. "|r" end
		setText(f.state, running and L["Running"] or L["Waiting for the boss"])
		if running then f.state:SetTextColor(.12, 1, 0) else f.state:SetTextColor(.62, .62, .62) end
		setButton(f.start, running and L["Stop"] or L["Start"], 80)
		setButton(f.defaults, L["Default options"], 100)
		setEnabled(f.start, active)
		setEnabled(f.defaults, active and changed > 0)
		f.state:Show()
		f.start:Show()
		f.defaults:Show()
		if running then
			f.reboot:Show()
			f.rebootAll:Show()
		else
			f.reboot:Hide()
			f.rebootAll:Hide()
		end
	else
		f.state:Hide()
		f.start:Hide()
		f.defaults:Hide()
		f.reboot:Hide()
		f.rebootAll:Hide()
	end
	setText(f.title, title)
	setText(f.sub, sub, GREY)
	setText(f.message, message or "")
	if active then f.banner:Hide() else f.banner:Show() end

	-- the page starts under what its header needs
	local top = 116 + (module and 28 or 0)
	if not active then
		f.banner:ClearAllPoints()
		f.banner:SetPoint("TOPLEFT", f, "TOPLEFT", 276, -top)
		top = top + 32
	end
	self.scroll:SetPoint("TOPLEFT", f, "TOPLEFT", 280, -top - 4)
	self.scroll:SetHeight(556 - top)

	for tab, b in pairs(f.tabs) do
		if tab == self.tab and not self.search then b:LockHighlight() else b:UnlockHighlight() end
	end
	setButton(f.test, BigWigsTest and BigWigsTest.testRunning and L["Stop test"] or L["Test"], 90)
	setEnabled(f.move, active)
	return page
end

function W:Refresh(fromTop)
	if not self.frame or not self.frame:IsVisible() then return end
	if self.choices then self.choices:Hide() end
	local page = self:DrawHeader()
	self.list:Set(self:ListItems(), self.listFromTop)
	self.listFromTop = nil
	self:DrawPage(page, fromTop)
	self.state = self:State()
end

function W:Create()
	local f = CreateFrame("Frame", "BigWigsOptionsFrame", UIParent)
	self.frame, self.pools, self.shown, self.open, self.tab = f, {}, {}, {}, "boss"
	f:Hide()
	f:SetWidth(840)
	f:SetHeight(600)
	f:SetFrameStrata("HIGH")
	f:SetToplevel(true)
	f:EnableMouse(true)
	f:SetMovable(true)
	if f.SetClampedToScreen then f:SetClampedToScreen(true) end
	backdrop(f, .96)
	tinsert(UISpecialFrames, "BigWigsOptionsFrame") -- Escape closes it

	local settings = BigWigsOptions.db.profile
	if settings.windowX and settings.windowY then
		f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", settings.windowX, settings.windowY)
	else
		f:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
	end
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", function() this:StartMoving() end)
	f:SetScript("OnDragStop", function()
		this:StopMovingOrSizing()
		settings = BigWigsOptions.db.profile
		settings.windowX, settings.windowY = this:GetLeft(), this:GetTop()
	end)

	local name = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	name:SetPoint("TOP", f, "TOP", 0, -14)
	name:SetText(L["BigWigs options"])
	local x = CreateFrame("Button", nil, f, "UIPanelCloseButton")
	x:SetPoint("TOPRIGHT", f, "TOPRIGHT", -3, -3)
	x:SetScript("OnClick", function() f:Hide() end)

	-- search
	local search = CreateFrame("EditBox", "BigWigsOptionsFrameSearch", f, "InputBoxTemplate")
	search:SetAutoFocus(false)
	search:SetWidth(238)
	search:SetHeight(20)
	search:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -42)
	local hint = label(search, "GameFontDisableSmall", 230, 14)
	hint:SetPoint("LEFT", search, "LEFT", 2, 0)
	hint:SetText(L["Search a boss or an option"])
	local function showHint()
		if search.typing or search:GetText() ~= "" then hint:Hide() else hint:Show() end
	end
	search:SetScript("OnEditFocusGained", function()
		this.typing = true
		showHint()
	end)
	search:SetScript("OnEditFocusLost", function()
		this.typing = nil
		showHint()
	end)
	search:SetScript("OnEnterPressed", function() this:ClearFocus() end)
	search:SetScript("OnEscapePressed", function()
		this:SetText("")
		this:ClearFocus()
	end)
	search:SetScript("OnTextChanged", function()
		showHint()
		local text = this:GetText()
		text = string.len(text) > 1 and text or nil
		if text == self.search then return end
		self.search, self.listFromTop = text, true
		if not text then self.hit = nil end
		self:Refresh()
	end)
	self.searchBox = search

	-- tabs
	f.tabs = {}
	local function tab(key, text, anchor)
		local b = button(f, function()
			self.tab, self.hit, self.listFromTop = key, nil, true
			search:SetText("")
			search:ClearFocus()
			self.search = nil
			self:Refresh(true)
		end)
		setButton(b, text, 110)
		if anchor then b:SetPoint("LEFT", anchor, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", f, "TOPLEFT", 276, -41) end
		f.tabs[key] = b
		return b
	end
	tab("general", L["General settings"], tab("boss", L["Bosses"]))

	self.list = createList(f, "BigWigsOptionsFrameList", 254, LIST_LINES)
	self.list:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -68)

	-- header of the page
	f.title = label(f, "GameFontNormalLarge", 360, 18)
	f.title:SetPoint("TOPLEFT", f, "TOPLEFT", 280, -74)
	f.state = label(f, "GameFontNormal", 180, 16)
	f.state:SetJustifyH("RIGHT")
	f.state:SetPoint("TOPRIGHT", f, "TOPRIGHT", -18, -75)
	f.sub = label(f, "GameFontNormalSmall", 540, 14)
	f.sub:SetPoint("TOPLEFT", f, "TOPLEFT", 280, -96)
	f.message = label(f, "GameFontHighlight", 440)
	f.message:SetJustifyH("CENTER")
	f.message:SetPoint("TOP", f, "TOPLEFT", 552, -240)

	local boss = BigWigs.cmdtable.args[CL["boss"]]
	local function bossOption(key)
		return function()
			local found = self:FindBoss(self.boss.raid, self.boss.name)
			local opt = found and found.opt and found.opt.args[CL[key]]
			if opt and not call(boss, BigWigs, "disabled") then
				call(opt, BigWigs, opt.type == "execute" and "func" or "set")
			end
			self:Refresh()
		end
	end
	f.start = button(f, bossOption("toggle"))
	f.start:SetPoint("TOPLEFT", f, "TOPLEFT", 278, -116)
	f.defaults = button(f, function()
		self.resetting = self.module
		if self.resetting then StaticPopup_Show("BIGWIGS_BOSS_DEFAULTS", self.boss.name) end
	end)
	f.defaults:SetPoint("LEFT", f.start, "RIGHT", 6, 0)
	f.reboot = button(f, bossOption("reboot"))
	setButton(f.reboot, CL["Reboot"], 80)
	f.reboot:SetPoint("LEFT", f.defaults, "RIGHT", 6, 0)
	f.rebootAll = button(f, bossOption("rebootall"))
	setButton(f.rebootAll, CL["Reboot All"], 80)
	f.rebootAll:SetPoint("LEFT", f.reboot, "RIGHT", 6, 0)

	f.banner = CreateFrame("Frame", nil, f)
	f.banner:SetWidth(548)
	f.banner:SetHeight(30)
	backdrop(f.banner, .9)
	f.banner:SetBackdropBorderColor(1, .6, .24, 1)
	local off = label(f.banner, "GameFontNormal", 380, 14)
	off:SetPoint("LEFT", f.banner, "LEFT", 10, 0)
	setText(off, L["Big Wigs is currently disabled."], ORANGE)
	local enable = button(f.banner, function()
		BigWigs:ToggleActive(true)
		self:Refresh()
	end)
	setButton(enable, L["Enable"], 80)
	enable:SetPoint("RIGHT", f.banner, "RIGHT", -6, 0)

	-- the page
	self.scroll = CreateFrame("ScrollFrame", "BigWigsOptionsFramePage", f, "UIPanelScrollFrameTemplate")
	self.scroll:SetWidth(PAGE_WIDTH)
	self.scroll.scrollBarHideable = 1
	self.page = CreateFrame("Frame", nil, self.scroll)
	self.page:SetWidth(PAGE_WIDTH)
	self.page:SetHeight(1)
	self.scroll:SetScrollChild(self.page)
	getglobal("BigWigsOptionsFramePageScrollBar"):Hide() -- until a page is long enough for it
	-- an open list of choices would stay where its line was
	getglobal("BigWigsOptionsFramePageScrollBar"):SetScript("OnValueChanged", function()
		this:GetParent():SetVerticalScroll(arg1)
		if self.choices then self.choices:Hide() end
	end)

	-- buttons at the bottom
	f.test = button(f, function()
		BigWigs.cmdtable.args.test.func()
		self:Refresh()
	end)
	f.test:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 12, 10)
	f.move = button(f, function() self:MoveDisplays() end)
	setButton(f.move, L["Move displays"], 110)
	f.move:SetPoint("LEFT", f.test, "RIGHT", 6, 0)
	local close = button(f, function() f:Hide() end)
	setButton(close, L["Close"], 80)
	close:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -12, 10)
	local healer = button(f, function() BigWigs.cmdtable.args.priest.func() end)
	setButton(healer, BigWigs.cmdtable.args.priest.name, 110)
	healer:SetPoint("RIGHT", close, "LEFT", -6, 0)

	f:SetScript("OnEvent", function()
		local keys = self.pending or {}
		self:ForgetPending()
		self:LoadNow(keys)
		self:Refresh(true)
	end)
	f:SetScript("OnHide", function()
		self:ForgetPending()
		if self.choices then self.choices:Hide() end
	end)
	local wait = 0
	f:SetScript("OnUpdate", function()
		wait = wait + arg1
		if wait < .3 then return end
		wait = 0
		if self:State() ~= self.state or self.raidCount ~= self:CountGroups() then
			self:ReadRaids()
			self.raidCount = self:CountGroups()
			self:Refresh()
		else
			self:ShowValues()
		end
	end)
end

-- packs not loaded yet: the list is read again when the zone or the raid loads one
function W:CountGroups()
	local n = 0
	for _, packs in pairs(BigWigs.lodMenus) do
		for _, pack in ipairs(packs) do
			if not IsAddOnLoaded(pack) then n = n + 1 end
		end
	end
	return n
end

-- page: the options to show (a plugin's consoleOptions), else the boss targeted or the last page
function W:Open(page)
	if not self.frame then self:Create() end
	self:ReadRaids()
	self:ReadSections()
	self.raidCount = self:CountGroups()
	self.frame:Show()
	if page then
		self.searchBox:SetText("")
		self.search, self.listFromTop = nil, true
		self:SelectPage({ opt = page })
		return
	end
	local target = self:TargetBoss()
	if target then
		self.searchBox:SetText("")
		self.search, self.listFromTop = nil, true
		self:SelectBoss(target)
		return
	end
	if not self.boss then
		-- first time: the raid the player is in
		local zone = BigWigs:ZoneName(GetRealZoneText())
		for _, raid in ipairs(self.raids) do
			if raid.name == zone then self.open[raid.key] = true end
		end
	end
	self:Refresh(true)
end

function W:Toggle()
	if self.frame and self.frame:IsVisible() then
		self.frame:Hide()
	elseif self.mover and self.mover:IsVisible() then
		self:StopMoving()
	else
		self:Open()
	end
end

------------------------------
--     Move the displays    --
------------------------------

-- The anchors of BigWigs:EditLayout(), and the proximity window
function W:MoveDisplays()
	local m = self.mover
	if not m then
		m = CreateFrame("Frame", "BigWigsOptionsMoveFrame", UIParent)
		m:SetWidth(520)
		m:SetHeight(44)
		m:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 56) -- (the bars' anchor is at the top)
		m:EnableMouse(true)
		m:SetMovable(true)
		m:RegisterForDrag("LeftButton")
		m:SetScript("OnDragStart", function() this:StartMoving() end)
		m:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
		m:SetFrameStrata("DIALOG")
		backdrop(m, .96)
		local text = label(m, "GameFontNormal", 280, 14)
		text:SetPoint("LEFT", m, "LEFT", 12, 0)
		text:SetText(L["Drag each display where you want it."])
		local done = button(m, function() self:StopMoving() end)
		setButton(done, L["Done"], 80)
		done:SetPoint("RIGHT", m, "RIGHT", -10, 0)
		local reset = button(m, function()
			BigWigsBars:ResetAnchor()
			BigWigsMessages:ResetAnchor()
			BigWigsWarningSign:ResetPosition()
			BigWigsOnYou:ResetPosition()
			BigWigsPullMedallion:ResetPosition()
			if self.proximity then BigWigsProximity:ResetAnchor() end
		end)
		setButton(reset, L["Reset all"], 90)
		reset:SetPoint("RIGHT", done, "LEFT", -6, 0)
		self.mover = m
	end
	self.frame:Hide()
	BigWigs:EditLayout()
	-- in a fight the proximity window belongs to the boss module
	self.proximity = not UnitAffectingCombat("player") and not BigWigsProximity.db.profile.disabled
	if self.proximity then BigWigsProximity:BigWigs_ShowProximity() end
	m:Show()
end

function W:StopMoving()
	self.mover:Hide()
	BigWigsBars:BigWigs_HideAnchors()
	BigWigsMessages:BigWigs_HideAnchors()
	BigWigsWarningSign:HideAnchor()
	BigWigsOnYou:HideAnchor()
	BigWigsPullMedallion:HideAnchor()
	local _, class = UnitClass("player")
	if class == "MAGE" and BigWigsMageTools.HideAnchors then BigWigsMageTools:HideAnchors() end
	if self.proximity and not UnitAffectingCombat("player") then BigWigsProximity:BigWigs_HideProximity() end
	self.proximity = nil
	self:Open()
end

BigWigs.cmdtable.args["options"] = {
	type = "execute",
	name = L["Options window"],
	desc = L["Open or close the options window."],
	order = 8,
	func = function() W:Toggle() end,
}
