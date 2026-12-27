local module, L = BigWigs:ModuleDeclaration("Jin'do the Hexxer", "Zul'Gurub")

module.revision = 30077
module.enabletrigger = module.translatedName
module.toggleoptions = { "curse", "hex", "brainwash", "healingward", "banish", "autotarget", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	curse = "bar message sound sign",
	hex = "bar message sound sign me for:magic",
	brainwash = "message sound sign",
	healingward = "message sound sign",
	banish = "bar message sound sign me",
}
module.defaultDB = {
	autotarget = false,
}

L:RegisterTranslations("enUS", function()
	return {
		cmd = "Jindo",

		curse_cmd = "curse",
		curse_name = "Curse Alert",
		curse_desc = "Warn when players get Delusions of Jin'do.",

		hex_cmd = "hex",
		hex_name = "Hex Alert",
		hex_desc = "Warn when players get Hex.",

		brainwash_cmd = "brainwash",
		brainwash_name = "Brain Wash Totem Alert",
		brainwash_desc = "Warn when Jin'do summons Brain Wash Totems.",

		healingward_cmd = "healingward",
		healingward_name = "Healing Totem Alert",
		healingward_desc = "Warn when Jin'do summons Powerful Healing Wards.",

		banish_cmd = "banish",
		banish_name = "Banish Alert",
		banish_desc = "Warn when Jin'do sends a player to the skeletons' pit, with a bar for the next time.",

		autotarget_cmd = "autotarget",
		autotarget_name = "Autotargetting of Totems",
		autotarget_desc = "Autotargetting of Totems",


		trigger_engage = "Welcome to the great show, friends. Step right up to die!", --CHAT_MSG_MONSTER_YELL

		trigger_hexYou = "You are afflicted by Hex.", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
		trigger_hexOther = "^(.+) is afflicted by Hex.", --CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
		trigger_hexFade = "Hex fades from (.+).", ----CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_SELF
		bar_hex = " Hexxed",
		msg_hex = " is Hexxed - Dispel!",

		trigger_curseYou = "You are afflicted by Delusions of Jin'do.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		msg_curseYou = "You are cursed! Kill the Shades!",
		trigger_curseOther = "^(.+) is afflicted by Delusions of Jin'do.", --CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
		bar_curse = " Cursed",
		trigger_curseFade = "Delusions of Jin'do fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_SELF

		trigger_curseDispel = "Delusions of Jin'do is removed.", --CHAT_MSG_SPELL_BREAK_AURA
		msg_curseDispel = "Delusions of Jin'do was decursed!",

		trigger_brainWash = "Jin'do the Hexxer casts Summon Brain Wash Totem.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
		msg_brainWash = "Brain Wash Totem!",
		--trigger_brainWashDeath = "Brain Wash Totem is destroyed.",--CHAT_MSG_COMBAT_HOSTILE_DEATH

		trigger_healingWard = "Jin'do the Hexxer casts Powerful Healing Ward.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
		msg_healingWard = "Healing Totem!",
		--trigger_healingWardDeath = "Powerful Healing Ward is destroyed.",--CHAT_MSG_COMBAT_HOSTILE_DEATH

		--no line of the combat log is known for it: the spell only moves the player
		trigger_banish = "Jin'do the Hexxer casts Banish on (.+)%.", --guessing CHAT_MSG_SPELL_CREATURE_VS_*
		bar_banish = "Next Banish",
		msg_banish = "%s is in the skeletons' pit!",
		msg_banishUnknown = "A player is in the skeletons' pit!",
		msg_banishYou = "You are in the skeletons' pit - Get out!",
	}
end)


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Jindo",
	
	curse_cmd = "curse",
    curse_name = "诅咒警报",
    curse_desc = "当玩家受到金度的欺骗时进行警告。",

	hex_cmd = "hex",
    hex_name = "妖术警报",
    hex_desc = "当玩家受到妖术时进行警告。",
	
	brainwash_cmd = "brainwash",
    brainwash_name = "洗脑图腾警报",
    brainwash_desc = "当金度召唤洗脑图腾时进行警告。",

	healingward_cmd = "healingward",
    healingward_name = "治疗图腾警报",
    healingward_desc = "当金度召唤强力治疗图腾时进行警告。",

	banish_cmd = "banish",
    banish_name = "放逐警报",
    banish_desc = "当金度把玩家传送到骷髅坑时进行警告，并显示下一次的计时条。",

	autotarget_cmd = "autotarget",
    autotarget_name = "自动标记图腾",
    autotarget_desc = "自动标记图腾",
	
	
	trigger_engage = "朋友，欢迎参加这场盛宴。来吧，狂欢至死吧！",--CHAT_MSG_MONSTER_YELL
	
	trigger_hexYou = "你受到了妖术效果的影响。",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	trigger_hexOther = "^(.+)受到了妖术效果的影响。",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_hexFade = "妖术效果从(.+)身上消失了。",----CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_SELF
    bar_hex = " 妖术",
    msg_hex = " 被妖术 - 驱散！",
	
	trigger_curseYou = "你受到了金度的欺骗效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    msg_curseYou = "你被诅咒了！转火影子！",
	trigger_curseOther = "^(.+)受到了金度的欺骗效果的影响。",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
    bar_curse = " 被诅咒",
	trigger_curseFade = "金度的欺骗效果从(.+)身上消失了。",--CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_SELF
	
	trigger_curseDispel = "金度的欺骗被移除了。",--CHAT_MSG_SPELL_BREAK_AURA
    msg_curseDispel = "金度的欺骗被驱散了！",
	
	trigger_brainWash = "妖术师金度施放了召唤洗脑图腾。",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    msg_brainWash = "快打洗脑图腾！",
	--trigger_brainWashDeath = "Brain Wash Totem is destroyed.",--CHAT_MSG_COMBAT_HOSTILE_DEATH
	
	trigger_healingWard = "妖术师金度施放了强力治疗结界。",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    msg_healingWard = "快打治疗图腾！",
	--trigger_healingWardDeath = "Powerful Healing Ward is destroyed.",--CHAT_MSG_COMBAT_HOSTILE_DEATH

	trigger_banish = "妖术师金度对(.+)施放了放逐。",
    bar_banish = "下一次放逐",
    msg_banish = "%s 被传送到骷髅坑！",
    msg_banishUnknown = "有玩家被传送到骷髅坑！",
    msg_banishYou = "你在骷髅坑里 - 快出来！",
} end )
local timer = {
	-- Banish (24466): 15-30 s after the pull, then 15-35 s apart in the server's script; 15.0-28.1 s
	-- (15 fights) and 15.1-29.0 s (8) in the Chronicle logs
	banishFirst = {15,30},
	banish = {15,35},
	hexDuration = 5,
	curseDuration = 20,
}
local icon = {
	hex = "Spell_Nature_Polymorph",
	curse = "Spell_Shadow_UnholyFrenzy",
	brainWash = "Spell_Totem_WardOfDraining",
	healingWard = "Spell_Holy_LayOnHands",
	banish = "Spell_Magic_LesserInvisibilty",
}
local color = {
	hex = "Green",
	curse = "Blue",
	banish = "Magenta",
}
local syncName = {
	hex = "JindoHexStart" .. module.revision,
	hexFade = "JindoHexStop" .. module.revision,
	curse = "JindoCurse" .. module.revision,
	curseFade = "JindoCurseStop" .. module.revision,
	curseDispel = "JindoCurseDispel" .. module.revision,
	brainWash = "JindoBrainWash" .. module.revision,
	healingWard = "JindoHealingWard" .. module.revision,
	banish = "JindoBanish" .. module.revision,
}

local BANISH = 24466
local lastBanish = 0

module:RegisterYellEngage(L["trigger_engage"])

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Event")--summon totems, banish
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event")--banish
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")--banish
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT")--banish
	end

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event")--hexYou

	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--hexFade, curseFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")--hexFade, curseFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--hexFade, curseFade

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--curseYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--curseOther, hexOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--curseOther, hexOther

	self:RegisterEvent("CHAT_MSG_SPELL_BREAK_AURA", "Event")--curseDispel


	self:ThrottleSync(3, syncName.hex)
	self:ThrottleSync(3, syncName.hexFade)
	self:ThrottleSync(3, syncName.curse)
	self:ThrottleSync(3, syncName.curseFade)
	self:ThrottleSync(3, syncName.curseDispel)
	self:ThrottleSync(3, syncName.brainWash)
	self:ThrottleSync(3, syncName.healingWard)
	self:ThrottleSync(3, syncName.banish)
end

function module:OnSetup()
end

function module:OnEngage()
	lastBanish = 0
	if self.db.profile.banish then
		self:Ability("banish"):IntervalBar(L["bar_banish"], timer.banishFirst[1], timer.banishFirst[2], icon.banish, true, color.banish)
	end
end

function module:OnDisengage()
end

function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell ~= BANISH or action ~= "CAST" then return end
	local name = UnitName(target)
	self:Sync(syncName.banish .. (name and " " .. name or ""))
end

function module:Event(msg)
	if msg == L["trigger_hexYou"] then
		self:Sync(syncName.hex .. " " .. UnitName("Player"))

	elseif string.find(msg, L["trigger_hexOther"]) then
		local _, _, hexPlayer = string.find(msg, L["trigger_hexOther"])
		self:Sync(syncName.hex .. " " .. hexPlayer)

	elseif string.find(msg, L["trigger_hexFade"]) then
		local _, _, hexFadePlayer = string.find(msg, L["trigger_hexFade"])
		if hexFadePlayer == "you" then hexFadePlayer = UnitName("Player") end
		self:Sync(syncName.hexFade .. " " .. hexFadePlayer)


	elseif msg == L["trigger_curseYou"] then
		self:Sync(syncName.curse .. " " .. UnitName("Player"))

	elseif string.find(msg, L["trigger_curseOther"]) then
		local _, _, cursedPlayer = string.find(msg, L["trigger_curseOther"])
		self:Sync(syncName.curse .. " " .. cursedPlayer)

	elseif string.find(msg, L["trigger_curseFade"]) then
		local _, _, curseFadePlayer = string.find(msg, L["trigger_curseFade"])
		if curseFadePlayer == "you" then curseFadePlayer = UnitName("Player") end
		self:Sync(syncName.curseFade .. " " .. curseFadePlayer)

	elseif string.find(msg, L["trigger_curseDispel"]) then
		self:Sync(syncName.curseDispel)


	elseif msg == L["trigger_brainWash"] then
		self:Sync(syncName.brainWash)
	elseif msg == L["trigger_healingWard"] then
		self:Sync(syncName.healingWard)

	elseif string.find(msg, L["trigger_banish"]) then
		local _, _, banished = string.find(msg, L["trigger_banish"])
		if banished == "you" then banished = UnitName("Player") end
		self:Sync(syncName.banish .. " " .. banished)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.hex and self.db.profile.hex and rest then
		self:Hex(rest)
	elseif sync == syncName.hexFade and self.db.profile.hex and rest then
		self:HexFade(rest)

	elseif sync == syncName.curse and self.db.profile.curse and rest then
		self:Curse(rest)
	elseif sync == syncName.curseFade and self.db.profile.curse and rest then
		self:CurseFade(rest)
	elseif sync == syncName.curseDispel and self.db.profile.curse then
		self:CurseDispel()

	elseif sync == syncName.brainWash and self.db.profile.brainwash then
		self:BrainWash()
	elseif sync == syncName.healingWard and self.db.profile.healingward then
		self:HealingWard()

	elseif sync == syncName.banish and self.db.profile.banish then
		self:Banish(rest)
	end
end

function module:Curse(rest)
	if rest == UnitName("Player") then
		self:Ability("curse"):WarningSign(icon.curse, 1)
		self:Ability("curse"):Message(L["msg_curseYou"], "Personal", false, nil, false)
		self:Ability("curse"):Sound("Beware")
	end

	self:Ability("curse"):DebuffBar("Delusions of Jin'do", rest, rest .. L["bar_curse"], timer.curseDuration, icon.curse, true, color.curse)
end

function module:CurseFade(rest)
	self:RemoveBar(rest .. L["bar_curse"])
end

function module:CurseDispel()
	self:Ability("curse"):Message(L["msg_curseDispel"], "Urgent", false, nil, false)
end

function module:Hex(rest)
	self:Ability("hex"):DebuffBar("Hex", rest, rest .. L["bar_hex"], timer.hexDuration, icon.hex, true, color.hex)

	self:AbilityFor("hex", rest, "magic"):Say("dispel"):Message(rest .. L["msg_hex"], "Important", false, nil, false)
	self:AbilityFor("hex", rest, "magic"):Say("dispel"):Sound("Info")
	self:AbilityFor("hex", rest, "magic"):WarningSign(icon.hex, 0.7)
end

function module:HexFade(rest)
	self:RemoveBar(rest .. L["bar_hex"])
end

-- player: nil when the raid member who saw the cast doesn't know who it was
function module:Banish(player)
	if lastBanish > 0 and GetTime() - lastBanish < 3 then return end -- the same one, told by another
	lastBanish = GetTime()

	self:Ability("banish"):IntervalBar(L["bar_banish"], timer.banish[1], timer.banish[2], icon.banish, true, color.banish)
	if player == UnitName("Player") then
		self:Ability("banish", player):Message(L["msg_banishYou"], "Personal", false, nil, false)
		self:Ability("banish", player):WarningSign(icon.banish, 1)
		self:Ability("banish", player):Sound("Beware")
	elseif player and player ~= "" then
		self:Ability("banish", player):Message(string.format(L["msg_banish"], player), "Attention", false, nil, false)
	else
		self:Ability("banish"):Message(L["msg_banishUnknown"], "Attention", false, nil, false)
	end
end

function module:BrainWash()
	self:Ability("brainwash"):WarningSign(icon.brainWash, 0.7)
	self:Ability("brainwash"):Message(L["msg_brainWash"], "Attention", false, nil, false)
	self:Ability("brainwash"):Sound("Alarm")

	if BigWigs:IsMob(UnitName("Target"), "Jin'do the Hexxer") and UnitName("TargetTarget") == UnitName("Player") then
		return
	end

	if BigWigs:IsMob(UnitName("Target"), "Shade of Jin'do") then
		return
	end

	if UnitClass("Player") == "Warrior" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Brain Wash Totem"), true)
	elseif UnitClass("Player") == "Rogue" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Brain Wash Totem"), true)
	elseif UnitClass("Player") == "Hunter" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Brain Wash Totem"), true)
	elseif UnitClass("Player") == "Mage" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Brain Wash Totem"), true)
	elseif UnitClass("Player") == "Warlock" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Brain Wash Totem"), true)
	end
end

function module:HealingWard()
	self:Ability("healingward"):WarningSign(icon.healingWard, 0.7)
	self:Ability("healingward"):Message(L["msg_healingWard"], "Attention", false, nil, false)
	self:Ability("healingward"):Sound("Alarm")

	if BigWigs:IsMob(UnitName("Target"), "Brain Wash Totem") then
		return
	end
	if BigWigs:IsMob(UnitName("Target"), "Jin'do the Hexxer") and UnitName("TargetTarget") == UnitName("Player") then
		return
	end

	if UnitClass("Player") == "Warrior" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Powerful Healing Ward"), true)
	elseif UnitClass("Player") == "Rogue" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Powerful Healing Ward"), true)
	elseif UnitClass("Player") == "Hunter" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Powerful Healing Ward"), true)
	elseif UnitClass("Player") == "Mage" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Powerful Healing Ward"), true)
	elseif UnitClass("Player") == "Warlock" and self.db.profile.autotarget then
		TargetByName(BigWigs:MobName("Powerful Healing Ward"), true)
	end
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	lastBanish = keep("lastBanish", lastBanish, "time")
end)
