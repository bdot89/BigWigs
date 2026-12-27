
local module, L = BigWigs:ModuleDeclaration("Anubisath Sentinel", "Ahn'Qiraj")

module.revision = 30082
module.enabletrigger = module.translatedName
module.toggleoptions = {"abilities", "selfreflect"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	abilities = "bar message sound",
	selfreflect = "message sound",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.defaultDB = {
	bosskill = nil,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Sentinel",
	
	abilities_cmd = "abilities",
	abilities_name = "Abilities Alert",
	abilities_desc = "Warn for Abilities",
	
	selfreflect_cmd = "selfreflect",
	selfreflect_name = "Reflecting Spells on Self Alert",
	selfreflect_desc = "Warn for Spells being Reflected back at you.",
	
	
	mob = "Sentinel", -- in place of the name of its mark, when the mark itself is shown

	bar_knockBack = " has Knockback",
    buffIcon_knockBack = "Interface\\Icons\\Ability_UpgradeMoonGlaive",
	
	bar_manaBurn = " has Mana Burn",
    buffIcon_manaBurn = "Interface\\Icons\\Spell_Shadow_ManaBurn",
	
	bar_mending = " has Mending",
    buffIcon_mending = "Interface\\Icons\\Spell_Nature_ResistNature",
	
	bar_mortalStrike = " has Mortal Strike",
    buffIcon_mortalStrike = "Interface\\Icons\\Ability_Warrior_SavageBlow",
	
	bar_shadowStorm = " has Shadow Storm",
    buffIcon_shadowStorm = "Interface\\Icons\\Spell_Shadow_Haunting",
	
	bar_thorns = " has Thorns",
    buffIcon_thorns = "Interface\\Icons\\Spell_Nature_Thorns",
	
	bar_thunderClap = " has Thunderclap",
	buffIcon_thunderClap = "Interface\\Icons\\Ability_ThunderClap",   

	trigger_fireArcaneReflect1 = "Your Moonfire is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_fireArcaneReflect2 = "Your Scorch is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_fireArcaneReflect3 = "Your Flame Shock is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_fireArcaneReflect4 = "Your Fireball is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_fireArcaneReflect5 = "Your Flame Lash is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_fireArcaneReflect6 = "Your Detect Magic is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_fireArcaneReflectOther = "^(.+)'s Detect Magic is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PARTY_DAMAGE
	bar_fireArcaneReflect = " reflect Fire & Arcane",
		--not used for TurtleWoW
	--buffIcon_fireArcaneReflect = "nil",
	
	trigger_shadowFrostReflect1 = "Your Shadow Word: Pain is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_shadowFrostReflect2 = "Your Corruption is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_shadowFrostReflect3 = "Your Frostbolt is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_shadowFrostReflect4 = "Your Frost Shock is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	trigger_shadowFrostReflectOther = "^(.+)'s Corruption is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PARTY_DAMAGE
	bar_shadowFrostReflect = " reflect Shadow & Frost",
		--not used for TurtleWoW
	--buffIcon_shadowFrostReflect = "Interface\\Icons\\Spell_Arcane_Blink",
	
	trigger_selfReflect = "Your (.*) is reflected back by Anubisath Sentinel.",--CHAT_MSG_SPELL_SELF_DAMAGE
	msg_selfReflect = "STOP KILLING YOURSELF!",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Sentinel",

    abilities_cmd = "abilities",
    abilities_name = "技能警报",
    abilities_desc = "技能出现时进行警告",

    selfreflect_cmd = "selfreflect",
    selfreflect_name = "自身反射法术警报",
    selfreflect_desc = "当法术被反射回自己时进行警告",


    mob = "哨兵",

    bar_knockBack = " 有击退",
    buffIcon_knockBack = "Interface\\Icons\\Ability_UpgradeMoonGlaive",

    bar_manaBurn = " 有法力燃烧",
    buffIcon_manaBurn = "Interface\\Icons\\Spell_Shadow_ManaBurn",

    bar_mending = " 有治愈",
    buffIcon_mending = "Interface\\Icons\\Spell_Nature_ResistNature",

    bar_mortalStrike = " 有致死打击",
    buffIcon_mortalStrike = "Interface\\Icons\\Ability_Warrior_SavageBlow",

    bar_shadowStorm = " 有暗影风暴",
    buffIcon_shadowStorm = "Interface\\Icons\\Spell_Shadow_Haunting",

    bar_thorns = " 有荆棘术",
    buffIcon_thorns = "Interface\\Icons\\Spell_Nature_Thorns",

    bar_thunderClap = " 有雷霆一击",
    buffIcon_thunderClap = "Interface\\Icons\\Ability_ThunderClap",

    trigger_fireArcaneReflect1 = "你的月火术被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_fireArcaneReflect2 = "你的灼烧被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_fireArcaneReflect3 = "你的烈焰震击被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_fireArcaneReflect4 = "你的火球术被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_fireArcaneReflect5 = "你的烈焰鞭笞被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_fireArcaneReflect6 = "你的侦测魔法被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_fireArcaneReflectOther = "^(.+)的侦测魔法被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PARTY_DAMAGE
    bar_fireArcaneReflect = " 反射火焰 & 奥术",
        --not used for TurtleWoW
    --buffIcon_fireArcaneReflect = "nil",
    
    trigger_shadowFrostReflect1 = "你的暗言术：痛被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_shadowFrostReflect2 = "你的腐蚀术被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_shadowFrostReflect3 = "你的寒冰箭被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_shadowFrostReflect4 = "你的冰霜震击被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    trigger_shadowFrostReflectOther = "^(.+)的腐蚀术被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PARTY_DAMAGE
    bar_shadowFrostReflect = " 反射暗影 & 冰霜",
        --not used for TurtleWoW
    --buffIcon_shadowFrostReflect = "Interface\\Icons\\Spell_Arcane_Blink",
    
    trigger_selfReflect = "你的(.*)被阿努比萨斯哨兵反弹回来。",--CHAT_MSG_SPELL_SELF_DAMAGE
    msg_selfReflect = "停止自残！",
} end )
local timer = {
	knockBack = 600,
	manaBurn = 600,
	mending = 600,
	mortalStrike = 600,
	shadowStorm = 600,
	thorns = 600,
	thunderClap = 600,
	fireArcaneReflect = 600,
	shadowFrostReflect = 600,
}
local icon = {
	knockBack = "Inv_Gauntlets_05",
	manaBurn = "Spell_Shadow_Manaburn",
	mending = "spell_nature_resistnature",
	mortalStrike = "ability_warrior_savageblow",
	shadowStorm = "spell_shadow_shadowbolt",
	thorns = "Spell_Nature_Thorns",
	thunderClap = "Ability_ThunderClap",
	fireArcaneReflect = "spell_arcane_portaldarnassus",
	shadowFrostReflect = "spell_arcane_portalundercity",
}
local color = {
	knockBack = "yellow",
	manaBurn = "red",
	mending = "green",
	mortalStrike = "yellow",
	shadowStorm = "red",
	thorns = "orange",
	thunderClap = "orange",
	fireArcaneReflect = "yellow",
	shadowFrostReflect = "yellow",
}
local syncName = {
	knockBack = "SentinelKnockback"..module.revision,
	manaBurn = "SentinelManaburn"..module.revision,
	mending = "SentinelMend"..module.revision,
	mortalStrike = "SentinelMortalstrike"..module.revision,
	shadowStorm = "SentinelShadowstorm"..module.revision,
	thorns = "SentinelThorns"..module.revision,
	thunderClap = "SentinelThunderclap"..module.revision,
	fireArcaneReflect = "SentinelArcref2"..module.revision,
	shadowFrostReflect = "SentinelSharef2"..module.revision,
}

local markNames = { "Star", "Circle", "Diamond", "Triangle", "Moon", "Square", "Cross", "Skull" }

-- the abilities told by the first buff of a Sentinel, and the mark each gets if it wears none
local abilities = {
	{ "knockBack", 2 },
	{ "manaBurn", 4 },
	{ "mending", 8 },
	{ "mortalStrike", 6 },
	{ "shadowStorm", 5 },
	{ "thorns", 7 },
	{ "thunderClap", 3 },
}
local found = {} -- [ability] = true once told in this fight
local unmarkedSince = {} -- [ability] = when it was first seen here on a Sentinel without a mark
-- the auras of these abilities (the server's script for this monster)
local auras = {
	knockBack = 21737,
	manaBurn = 812,
	mending = 2147,
	mortalStrike = 9347,
	shadowStorm = 2148,
	thorns = 25777,
	thunderClap = 2834,
	fireArcaneReflect = 13022,
	shadowFrostReflect = 19595,
}
local LEADER_MARKS = 1 -- s, left to the leader to put the mark

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "Event") --trigger_selfReflect, reflect type detection
	self:RegisterEvent("CHAT_MSG_SPELL_PARTY_DAMAGE", "Event") --reflect type detection
	self:RegisterEvent("CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "Event") --reflect type detection
	
	
	self:ThrottleSync(5, syncName.knockBack)
	self:ThrottleSync(5, syncName.manaBurn)
	self:ThrottleSync(5, syncName.mending)
	self:ThrottleSync(5, syncName.mortalStrike)
	self:ThrottleSync(5, syncName.shadowStorm)
	self:ThrottleSync(5, syncName.thorns)
	self:ThrottleSync(5, syncName.thunderClap)
	self:ThrottleSync(5, syncName.fireArcaneReflect)
	self:ThrottleSync(5, syncName.shadowFrostReflect)
end

function module:OnEngage()
	self:ResetAllBars()
	
	found = {}
	unmarkedSince = {}

	self:ScheduleRepeatingEvent("AbilitiesScan", self.AbilitiesScan, 0.5, self)
end

-- bars received before the pull (the core takes the others off at the end of the fight)
function module:ResetAllBars()
	for _, mark in ipairs({ "No Icon", "NoIcon", "Star", "Circle", "Diamond", "Triangle", "Moon", "Square", "Cross", "Skull", L["mob"] }) do
		self:RemoveBar(mark .. L["bar_knockBack"])
		self:RemoveBar(mark .. L["bar_manaBurn"])
		self:RemoveBar(mark .. L["bar_mending"])
		self:RemoveBar(mark .. L["bar_mortalStrike"])
		self:RemoveBar(mark .. L["bar_shadowStorm"])
		self:RemoveBar(mark .. L["bar_thorns"])
		self:RemoveBar(mark .. L["bar_thunderClap"])
		self:RemoveBar(mark .. L["bar_fireArcaneReflect"])
		self:RemoveBar(mark .. L["bar_shadowFrostReflect"])
	end
end

function module:OnDisengage()
	self:CancelScheduledEvent("AbilitiesScan")
end

function module:Event(msg)
	if string.find(msg, L["trigger_selfReflect"]) and self.db.profile.selfreflect and not (string.find(msg, "Elemental Vulnerability") or string.find(msg, "Fire Strike")) then
		self:SelfReflect()
	end
	
	
	if not BigWigs:IsMob(UnitName("Target"), "Anubisath Sentinel") then return end

	-- Arcane Reflect
	if not found.fireArcaneReflect then
		if string.find(msg, L["trigger_fireArcaneReflect1"]) or
			string.find(msg, L["trigger_fireArcaneReflect2"]) or
			string.find(msg, L["trigger_fireArcaneReflect3"]) or
			string.find(msg, L["trigger_fireArcaneReflect4"]) or
			string.find(msg, L["trigger_fireArcaneReflect5"]) or
			string.find(msg, L["trigger_fireArcaneReflect6"]) then
			self:Sync(syncName.fireArcaneReflect .. " " .. self:MarkOf("Target"))
			return
		end
		local _, _, player = string.find(msg, L["trigger_fireArcaneReflectOther"])
		if player then
			self:Sync(syncName.fireArcaneReflect .. " " .. self:MarkOfTargetOf(player))
			return
		end
	end

	-- Shadow Reflect
	if not found.shadowFrostReflect then
		if string.find(msg, L["trigger_shadowFrostReflect1"]) or
			string.find(msg, L["trigger_shadowFrostReflect2"]) or
			string.find(msg, L["trigger_shadowFrostReflect3"]) or
			string.find(msg, L["trigger_shadowFrostReflect4"]) then
			self:Sync(syncName.shadowFrostReflect .. " " .. self:MarkOf("Target"))
			return
		end
		local _, _, player = string.find(msg, L["trigger_shadowFrostReflectOther"])
		if player then
			self:Sync(syncName.shadowFrostReflect .. " " .. self:MarkOfTargetOf(player))
		end
	end
end

function module:MarkOf(unit)
	return markNames[GetRaidTargetIndex(unit) or 0] or "No Icon"
end

function module:MarkOfTargetOf(player)
	for i = 1, GetNumRaidMembers() do
		if UnitName("raid" .. i) == player then
			local target = "raid" .. i .. "target"
			return BigWigs:IsMob(UnitName(target), "Anubisath Sentinel") and self:MarkOf(target) or "No Icon"
		end
	end
	return "No Icon"
end

function module:AbilitiesScan()
	if not BigWigs:IsMob(UnitName("Target"), "Anubisath Sentinel") then return end
	local buff = UnitBuff("Target", 1)
	if not buff then return end
	for _, ability in ipairs(abilities) do
		local name, mark = ability[1], ability[2]
		if not found[name] and buff == L["buffIcon_" .. name] then
			local worn = GetRaidTargetIndex("Target")
			if not worn and (IsRaidLeader() or IsRaidOfficer()) then
				SetRaidTarget("Target", mark)
				worn = mark -- (it can only be read once the server has answered)
			elseif not worn then
				unmarkedSince[name] = unmarkedSince[name] or GetTime()
				if GetTime() - unmarkedSince[name] < LEADER_MARKS then return end
			end
			self:Sync(syncName[name] .. " " .. (markNames[worn or 0] or "NoIcon"))
			return
		end
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.knockBack and rest and not found.knockBack then
		self:KnockBack(rest)
	elseif sync == syncName.manaBurn and rest and not found.manaBurn then
		self:ManaBurn(rest)
	elseif sync == syncName.mending and rest and not found.mending then
		self:Mending(rest)
	elseif sync == syncName.mortalStrike and rest and not found.mortalStrike then
		self:MortalStrike(rest)
	elseif sync == syncName.shadowStorm and rest and not found.shadowStorm then
		self:ShadowStorm(rest)
	elseif sync == syncName.thorns and rest and not found.thorns then
		self:Thorns(rest)
	elseif sync == syncName.thunderClap and rest and not found.thunderClap then
		self:ThunderClap(rest)
	
	elseif sync == syncName.fireArcaneReflect and rest and not found.fireArcaneReflect then
		self:FireArcaneReflect(rest)
	elseif sync == syncName.shadowFrostReflect and rest and not found.shadowFrostReflect then
		self:ShadowFrostReflect(rest)
	end
end


-- The Sentinel this is about: the one that wears the mark told by the sync, if it does have the
-- ability, or the only one around that has it. nil: no telling.
function module:WhoHas(ability, rest)
	if not SUPERWOW_VERSION then return nil end
	for mark, name in ipairs(markNames) do
		if name == rest then
			local exists, guid = UnitExists("mark" .. mark)
			if exists and guid and BigWigs:IsMob(UnitName(guid), "Anubisath Sentinel") and BigWigs:HasAura(guid, auras[ability]) then
				return guid
			end
		end
	end
	return BigWigs:OnlyMobWithAura("Anubisath Sentinel", auras[ability])
end

-- "Skull has Thorns", or "Sentinel has Thorns" with the mark it wears now
function module:AbilityBar(ability, rest)
	local guid = self:WhoHas(ability, rest)
	local who = guid and BigWigsMobMarks and BigWigsMobMarks.db.profile.show and L["mob"] or rest
	self:Ability("abilities"):Bar(self:MobLine(who .. L["bar_" .. ability], guid), timer[ability], icon[ability], true, color[ability])
end

function module:ManaBurn(rest)
	found.manaBurn = true
	
	if self.db.profile.abilities then
		self:AbilityBar("manaBurn", rest)
		if BigWigs:IsMob(UnitName("Target"), "Anubisath Sentinel") and UnitName("TargetTarget") == UnitName("Player") then
			if rest == (markNames[GetRaidTargetIndex("Target") or 0] or "NoIcon") then
				self:Ability("abilities"):Message("Mana Burn - Pull "..rest.." Away!", "Urgent", false, nil, false)
			end
		end
	end
end

function module:Mending(rest)
	found.mending = true
	
	if self.db.profile.abilities then	
		self:AbilityBar("mending", rest)
	end
end

function module:MortalStrike(rest)
	found.mortalStrike = true
		
	if self.db.profile.abilities then
		self:AbilityBar("mortalStrike", rest)
	end
end

function module:ShadowStorm(rest)
	found.shadowStorm = true
		
	if self.db.profile.abilities then
		self:AbilityBar("shadowStorm", rest)
		if BigWigs:IsMob(UnitName("Target"), "Anubisath Sentinel") and UnitName("TargetTarget") == UnitName("Player") then
			if rest == (markNames[GetRaidTargetIndex("Target") or 0] or "NoIcon") then
				self:Ability("abilities"):Message("Shadow Storm - Stack "..rest.." on Casters!", "Urgent", false, nil, false)
			end
		end
	end
end

function module:Thorns(rest)
	found.thorns = true
	
	if self.db.profile.abilities then
		self:AbilityBar("thorns", rest)
	end
end

function module:KnockBack(rest)
	found.knockBack = true
		
	if self.db.profile.abilities then
		self:AbilityBar("knockBack", rest)
	end
end

function module:ThunderClap(rest)
	found.thunderClap = true
		
	if self.db.profile.abilities then
		self:AbilityBar("thunderClap", rest)
	end
end


function module:FireArcaneReflect(rest)
	found.fireArcaneReflect = true
		
	if self.db.profile.abilities then
		self:AbilityBar("fireArcaneReflect", rest)
	end
end

function module:ShadowFrostReflect(rest)
	found.shadowFrostReflect = true
		
	if self.db.profile.abilities then
		self:AbilityBar("shadowFrostReflect", rest)
	end
end


function module:SelfReflect()
	self:Ability("selfreflect"):Say("stopattacking"):Message(L["msg_selfReflect"], "Personal", false, nil, false)
	self:Ability("selfreflect"):Say("stopattacking"):Sound("Beware")
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	found = keep("found", found)
	unmarkedSince = keep("unmarkedSince", unmarkedSince, "time")
end)
