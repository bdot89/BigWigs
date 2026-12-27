
local module, L = BigWigs:ModuleDeclaration("Gurubashi Bat Rider", "Zul'Gurub")

module.revision = 20001
module.enabletrigger = module.translatedName
module.toggleoptions = {"bigicon", "bars"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	bigicon = "sign",
	bars = "bar",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)

L:RegisterTranslations("enUS", function() return {
	cmd = "BatRider",

	bars_cmd = "bars",
	bars_name = "Toggle bars",
	bars_desc = "Toggles showing bars for timers.",
	
	bigicon_cmd = "bigicon",
	bigicon_name = "BigIcon warnings",
	bigicon_desc = "Big icon warning on explosion",
	
	explodingTrigger = "gets a crazed look in his eye",
	explodingTrigger2 = "becomes fully engulfed in flames",
	explodingBar = "Exploding",
	explodingMsg = "Exploding!",
} end )

module.defaultDB = {
	bosskill = nil,
}


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "BatRider",

    bars_cmd = "bars",
    bars_name = "显示计时条开关",
    bars_desc = "切换是否显示计时条。",

    bigicon_cmd = "bigicon",
    bigicon_name = "大图标警告",
    bigicon_desc = "爆炸时的大图标警告",

    explodingTrigger = "gets a crazed look in his eye",
    explodingTrigger2 = "becomes fully engulfed in flames",
    explodingBar = "即将爆炸",
    explodingMsg = "即将爆炸！",
} end )
local timer = {
	exploding = 3,
}

local icon = {
	exploding = "spell_fire_incinerate",
}

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_MONSTER_EMOTE", "Emote")
end

function module:OnEngage()
end

function module:OnDisengage()
end

-- below 40% he says one of the two and starts casting Unstable Concoction (3 s, spell 24024).
-- The server writes his name in the sentence itself ("Gurubashi Bat Rider gets a crazed..."),
-- other mobs' emotes come with "%s": only the end is compared, so both work.
function module:Emote(msg)
	if string.find(msg, L["explodingTrigger"], 1, true) or string.find(msg, L["explodingTrigger2"], 1, true) then
		if self.db.profile.bars then
			self:Ability("bars"):Bar(L["explodingBar"], timer.exploding, icon.exploding, true, "Red")
		end
		self:Message(L["explodingMsg"], "Important") -- no ability: it has no option
		if self.db.profile.bigicon then
			self:Ability("bigicon"):WarningSign(icon.exploding, 1)
		end
		
		self:Sound("RunAway") -- no ability: it has no option
	end
end
