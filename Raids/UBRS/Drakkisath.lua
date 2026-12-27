local module, L = BigWigs:ModuleDeclaration("General Drakkisath", "Blackrock Spire")

module.revision = 30025
module.enabletrigger = module.translatedName
module.toggleoptions = {"flamestrike", "conflag", "conflagproxy", "adds", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	flamestrike = "message sound sign",
	conflag = "bar message sound me",
	conflagproxy = "message sound sign",
	adds = "message sound",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Blackrock Spire"],
	AceLibrary("Babble-Zone-2.2")["Blackrock Spire"],
}

--[[Testing stuff
/script SendAddonMessage("BigWigs","DrakkisathAddDead", "RAID", "Relar");
/script SendAddonMessage("BigWigs","MagmadarPanic"..20041, "RAID", "Relar");
/script SendAddonMessage("BigWigs","DrakkisathConflagged"..20059 .."_ Relar", "RAID", "Relar"); works with rest method
/script SendAddonMessage("BigWigs","FaerlinaDispel"..30010 .." Relar", "RAID", "Relar");
/script SendAddonMessage("BigWigs","DrakkisathConflagged"..20059 .."_Relar", "RAID", "Relar"); works with substring method
--]]

L:RegisterTranslations("enUS", function() return {
	cmd = "Drakkisath",
	
	flamestrike_cmd = "flamestrike",
	flamestrike_name = "Standing in Flamestrike alert",
	flamestrike_desc = "Warn if you are standing in Flamestrike area",
	
	conflag_cmd = "conflag",
	conflag_name = "Conflagration alerts",
	conflag_desc = "Warn for Conflagration",
	
	conflagproxy_cmd = "conflagproxy",
	conflagproxy_name = "Damage from nearby Conflagration alert",
	conflagproxy_desc = "Warn for Damage from nearby Conflagration friendly fire",
	
	adds_cmd = "adds",
	adds_name = "Dead adds counter",
	adds_desc = "Announces dead Chromatic Elite Guards",
	
	
	
	trigger_conflagSelf = "You are afflicted by Conflagration.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_conflagOther = "^(.+) is afflicted by Conflagration.",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_conflagFade = "Conflagration fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_Other
	bar_conflag = " Conflag",
	msg_conflag = " Conflag",
	
	trigger_flamestrike = "You are afflicted by Flamestrike.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_flamestrikeFade = "Flamestrike fades from you.",--CHAT_MSG_SPELL_AURA_GONE_SELF
	trigger_flamestrikeHit = "General Drakkisath's Flamestrike hits you",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE (OctoWoW logs show Flamestrike damage but no aura; boss-anchored so a Conflagrated mage's Flamestrike doesn't fire it)
	trigger_flamestrikeCrit = "General Drakkisath's Flamestrike crits you",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_flamestrike = "Move away from Flamestrike!",
	
	trigger_conflagProxy = "Conflagration hits you for",--CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE
	msg_conflagProxy = "Move away from Conflag'd person you idiot!!!",

	msg_addDead = "/2 add dead",
	msg_bringBossBack = "Adds are dead, bring Drakkisath back!",
} end)


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Drakkisath",

    flamestrike_cmd = "flamestrike",
    flamestrike_name = "烈焰风暴警报",
    flamestrike_desc = "当站在烈焰风暴范围时进行警告",

    conflag_cmd = "conflag",
    conflag_name = "燃烧警报",
    conflag_desc = "燃烧出现时进行警告",

    conflagproxy_cmd = "conflagproxy",
    conflagproxy_name = "附近燃烧伤害警报",
    conflagproxy_desc = "对附近友方造成的燃烧伤害进行警告",

    adds_cmd = "adds",
    adds_name = "已死亡增援计数",
    adds_desc = "通报死亡的多彩精英卫兵数量",



    trigger_conflagSelf = "You are afflicted by Conflagration.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_conflagOther = "^(.+) is afflicted by Conflagration.",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
    trigger_conflagFade = "Conflagration fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_Other
    bar_conflag = " 燃烧",
    msg_conflag = " 燃烧",

    trigger_flamestrike = "You are afflicted by Flamestrike.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_flamestrikeFade = "Flamestrike fades from you.",--CHAT_MSG_SPELL_AURA_GONE_SELF
    trigger_flamestrikeHit = "Flamestrike hits you",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
    trigger_flamestrikeCrit = "Flamestrike crits you",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
    msg_flamestrike = "从烈焰风暴中离开！",

    trigger_conflagProxy = "Conflagration hits you for",--CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE
    msg_conflagProxy = "远离附近燃烧的人，你这个傻瓜！！！",

    msg_addDead = "/2 增援死亡",
    msg_bringBossBack = "增援死了，把达基萨斯拉回来！",
} end)
local timer = {
	conflag = 10,
}
local icon = {
	flamestrike = "spell_fire_selfdestruct",
	conflag = "spell_fire_incinerate",
}
local color = {
	conflag = "Red",
}
local syncName = {
	conflag = "DrakkisathConflag"..module.revision,
	conflagFade = "DrakkisathConflagFade"..module.revision,
	addsDead = "DrakkisathAddsDead"..module.revision,
}

local bwDrakAddsDead = 0
local lastFlamestrikeHit = nil

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE", "Event")--conflagProxyTrigger
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--flamestrikeTrigger
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event")--trigger_flamestrikeHit, trigger_flamestrikeCrit
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--trigger_conflagOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_conflagOther
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--flamestrikeEndTrigger, trigger_conflagFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")--trigger_conflagFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_conflagFade
	
	self:ThrottleSync(0.5, syncName.addsDead)
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
	bwDrakAddsDead = 0 -- (not in OnEngage: a guard may die before the pull)
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	if BigWigs:IsMobDeath(msg, "Chromatic Elite Guard") then
		bwDrakAddsDead = bwDrakAddsDead + 1
		if self.db.profile.adds then
			self:Ability("adds"):Message(bwDrakAddsDead..L["msg_addDead"], "Important", false, nil, false)
		end
		if bwDrakAddsDead == 2 then
			self:Sync(syncName.addsDead)
		end
		
	elseif msg == "General Drakkisath dies." then
		self:SendBossDeathSync()
	end
end

function module:Event(msg)
	if msg == L["trigger_flamestrike"] then
		if self.db.profile.flamestrike then
			self:Flamestrike()
		end
	elseif msg == L["trigger_flamestrikeFade"] then
		self:FlamestrikeFade()

	elseif string.find(msg, L["trigger_flamestrikeHit"], 1, true) or string.find(msg, L["trigger_flamestrikeCrit"], 1, true) then
		-- damage-line fallback: no fade line follows, so a short sign, at most once per 3 s
		if self.db.profile.flamestrike and (not lastFlamestrikeHit or GetTime() - lastFlamestrikeHit > 3) then
			lastFlamestrikeHit = GetTime()
			self:Flamestrike(3)
		end

	elseif string.find(msg, L["trigger_conflagProxy"]) and not string.find(msg, "^General Drakkisath's") then
		-- (CREATURE_VS_SELF is registered now too: the boss's own Conflagration hit is not friendly fire)
		if self.db.profile.conflagproxy then
			self:ConflagProxy()
		end
	
	
	elseif string.find(msg, L["trigger_conflagSelf"]) then
		self:Sync(syncName.conflag .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_conflagOther"]) then
		local _,_, conflagPlayer, _ = string.find(msg, L["trigger_conflagOther"])
		self:Sync(syncName.conflag .. " " .. conflagPlayer)
		
	elseif string.find(msg, L["trigger_conflagFade"]) then
		local _,_, conflagFadePlayer, _ = string.find(msg, L["trigger_conflagFade"])
		if conflagFadePlayer == "you" then conflagFadePlayer = UnitName("Player") end
		self:Sync(syncName.conflagFade .. " " .. conflagFadePlayer)
	
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.conflag and rest and self.db.profile.conflag then
		self:Conflag(rest)
	elseif sync == syncName.conflagFade and rest and self.db.profile.conflag then
		self:ConflagFade(rest)
	elseif sync == syncName.addsDead and self.db.profile.adds then
		self:AddsDead()
	end
end


function module:Flamestrike(signTime)
	self:Ability("flamestrike"):WarningSign(icon.flamestrike, signTime or 10)
	self:Ability("flamestrike"):Say("move"):Sound("Info")
	self:Ability("flamestrike"):Say("move"):Message(L["msg_flamestrike"], "Urgent", false, nil, false)
end

function module:FlamestrikeFade()
	self:RemoveWarningSign(icon.flamestrike)
end

function module:ConflagProxy()
	self:Ability("conflagproxy"):WarningSign(icon.conflag, 0.7)
	self:Ability("conflagproxy"):Say("move"):Sound("Info")
	self:Ability("conflagproxy"):Say("move"):Message(L["msg_conflagProxy"], "Urgent", false, nil, false)
end

function module:Conflag(rest)
	self:Ability("conflag", rest):Message(rest..L["msg_conflag"], "Important", false, nil, false)
	self:Ability("conflag", rest):Sound("Beware")
	self:Ability("conflag"):DebuffBar("Conflagration", rest, rest..L["bar_conflag"], timer.conflag, icon.conflag, true, color.conflag)
end

function module:ConflagFade(rest)
	self:RemoveBar(rest..L["bar_conflag"])
end

function module:AddsDead()
	self:Ability("adds"):Message(L["msg_bringBossBack"], "Important", false, nil, false)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	bwDrakAddsDead = keep("bwDrakAddsDead", bwDrakAddsDead)
	lastFlamestrikeHit = keep("lastFlamestrikeHit", lastFlamestrikeHit, "time")
end)
