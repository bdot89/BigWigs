
local module, L = BigWigs:ModuleDeclaration("Grobbulus", "Naxxramas")

module.revision = 30090
module.enabletrigger = module.translatedName
module.toggleoptions = {"slimespray", "inject", "cloud", "icon", "worldicons", -1, "enrage", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	slimespray = "bar",
	inject = "bar message sound sign countdown me",
	cloud = "bar message sound sign countdown",
	enrage = "bar message sound sign countdown",
}
module.defaultDB = {
	enrage = false,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Grobbulus",

	enrage_cmd = "enrage",
	enrage_name = "Enrage Alert",
	enrage_desc = "Warn for Enrage",
	
	slimespray_cmd = "slimespray",
	slimespray_name = "Slime Spray",
	slimespray_desc = "Show timer for Slime Spray",
	
	inject_cmd = "inject",
	inject_name = "Mutating Injection Alert",
	inject_desc = "Warn when someone is injected. When you have it, /say tells it, then counts its last three seconds.",

	icon_cmd = "icon",
	icon_name = "Place Icon",
	icon_desc = "Place a skull icon on an injected person. (Requires promoted or higher)",

	worldicons_cmd = "worldicons",
	worldicons_name = "Mutating Injection World Icon",
	worldicons_desc = "Show the Mutating Injection icon over every injected player, with their name and the time left (DucielPerf 1.4). No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer; does nothing without it.",

	cloud_cmd = "cloud",
	cloud_name = "Poison Cloud",
	cloud_desc = "Warn for Poison Clouds",
		
		
	trigger_enrage = "Grobbulus gains Berserk.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	bar_enrage = "Enrage",
	msg_enrage60 = "Enrage in 1min",
	msg_enrage10 = "Enrage in 10sec",
	msg_enrage = "Enrage!",
	
	trigger_slimeSpray = "Slime Spray",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	bar_slimeSprayCD = "Slime Spray CD",
	
	trigger_injectYou = "You are afflicted by Mutating Injection.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_injectOther = "^(.+) is afflicted by Mutating Injection.",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_injectFade = "Mutating Injection fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_injected = " Injected",
	msg_inject = " Injected",
	msg_injectYou = "You are injected - GET AWAY!",
	msg_cloudYou = "Poison cloud under you - MOVE!",
	
	trigger_cloudCast = "Grobbulus casts Poison Cloud.",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
	bar_cloudCD = "Poison Cloud CD",
	msg_cloudCast = "Cloud -- Move Grobbulus!",
	trigger_cloudHitsYou = "Grobbulus Cloud's Poison hits you",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	
	msg_lowHp = "Grobbulus <30% - Injecting more Often",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Grobbulus",

	enrage_cmd = "enrage",
    enrage_name = "激怒警报",
    enrage_desc = "激怒出现时进行警告",
	
	slimespray_cmd = "slimespray",
    slimespray_name = "软泥喷射",
    slimespray_desc = "显示软泥喷射的计时条",
	
	inject_cmd = "inject",
    inject_name = "变异注射警报",
    inject_desc = "当有人被注射时进行警告",

    icon_cmd = "icon",
    icon_name = "标记图标",
    icon_desc = "在被注射的人员身上放置一个骷髅图标。(需要是助理或更高权限)",

    worldicons_cmd = "worldicons",
    worldicons_name = "变异注射世界图标",
    worldicons_desc = "在每个被注射的玩家头顶显示变异注射图标、玩家名字和剩余时间（DucielPerf 1.4）。不需要团长或助理权限。需要 DucielPerf DLL 1.2 或更高版本，否则不显示。",

    cloud_cmd = "cloud",
    cloud_name = "毒云",
    cloud_desc = "毒云出现时进行警告",
		
		
	trigger_enrage = "格罗布鲁斯获得了狂暴的效果。",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    bar_enrage = "激怒",
    msg_enrage60 = "1分钟后激怒",
    msg_enrage10 = "10秒后激怒",
    msg_enrage = "激怒！",
	
	trigger_slimeSpray = "软泥喷射",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
    bar_slimeSprayCD = "软泥喷射冷却",
	
	trigger_injectYou = "你受到了变异注射效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_injectOther = "^(.+)受到了变异注射效果的影响。",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_injectFade = "变异注射效果从(.+)身上消失了。",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_injected = " 注射",
    msg_inject = " 注射",
    msg_injectYou = "你被注射了，远离人群！",
    msg_cloudYou = "毒云在你脚下，快离开！",
	
	trigger_cloudCast = "格罗布鲁斯施放了毒性云雾。",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    bar_cloudCD = "毒云冷却",
    msg_cloudCast = "毒云 -- 移动格罗布鲁斯！",
	trigger_cloudHitsYou = "瘟疫毒云的中毒击中你",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	
    msg_lowHp = "格罗布鲁斯生命值低于30% - 更频繁注射",
} end )
local timer = {
	enrage = 720,
	firstSlimeSpray = {20, 30},--25
	slimeSprayCD = {30, 35},--confirmed
	injectDuration = 10,
	cloudCD = 16,
}
local icon = {
	enrage = "Spell_Shadow_UnholyFrenzy",
	slimeSpray = "INV_Misc_Slime_01",
	inject = "Spell_Shadow_CallofBone",
	cloud = "Ability_Creature_Disease_02",
	cleanse = "spell_holy_renew",
}
local color = {
	enrage = "White",
	slimeSpray = "Green",
	inject = "Red",
	cloud = "Blue",
}
local syncName = {
	enrage = "GrobbulusEnrage"..module.revision,
	slimeSpray = "GrobbulusSlimeSpray"..module.revision,
	inject = "GrobbulusInject"..module.revision,
	injectFade = "GrobbulusInjectFade2"..module.revision,
	cloud = "GrobbulusCloud"..module.revision,
	lowHp = "GrobbulusLowHp"..module.revision,
}

local lowHp = nil
local amInjected = nil

function module:OnEnable()
	self:RegisterEvent("UNIT_HEALTH")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event")--trigger_enrage

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--inject
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--inject
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--inject
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event")--slimeSpray, cloudHitsYou
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event")--slimeSpray
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")--slimeSpray
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Event")--cloudCast
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_injectFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")--trigger_injectFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_injectFade
	
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --Mutating Injection world icon
	end

	self:ThrottleSync(10, syncName.enrage)
	self:ThrottleSync(10, syncName.slimeSpray)
	self:ThrottleSync(3, syncName.inject)
	self:ThrottleSync(0.1, syncName.injectFade)
	self:ThrottleSync(5, syncName.cloud)
	self:ThrottleSync(10, syncName.lowHp)
end

function module:OnEngage()
	lowHp = nil
	-- (amInjected stays: an injection can outlive a wipe)
	
	if self.db.profile.enrage then
		self:Ability("enrage"):Bar(L["bar_enrage"], timer.enrage, icon.enrage, true, color.enrage)
		self:Ability("enrage"):Countdown(L["bar_enrage"], timer.enrage)
		self:Ability("enrage"):DelayedMessage(timer.enrage - 60, L["msg_enrage60"], "Important", false, nil, false)
		self:Ability("enrage"):DelayedMessage(timer.enrage - 10, L["msg_enrage10"], "Important", false, nil, false)
	end
	
	if self.db.profile.slimespray then
		self:Ability("slimespray"):IntervalBar(L["bar_slimeSprayCD"], timer.firstSlimeSpray[1], timer.firstSlimeSpray[2], icon.slimeSpray, true, color.slimeSpray)
	end
	
	if self.db.profile.cloud then
		self:Ability("cloud"):Bar(L["bar_cloudCD"], timer.cloudCD, icon.cloud, true, color.cloud)
		self:Ability("cloud"):Countdown(L["bar_cloudCD"], timer.cloudCD)
	end
end

function module:OnDisengage()
end

function module:UNIT_HEALTH(msg)
	if BigWigs:IsMob(UnitName(msg), module.translatedName) then
		local healthPct = UnitHealth(msg) * 100 / UnitHealthMax(msg)
		if healthPct >= 30 and lowHp ~= nil then
			lowHp = nil
		elseif healthPct < 30 and lowHp == nil then
			self:Sync(syncName.lowHp)
		end
	end
end

function module:Event(msg)
	if msg == L["trigger_enrage"] then
		self:Sync(syncName.enrage)
	
	elseif string.find(msg, L["trigger_slimeSpray"]) then
		self:Sync(syncName.slimeSpray)
	
	
	elseif msg == L["trigger_injectYou"] then
		self:InjectIcon(UnitName("Player"), UnitName("Player"), "line")
		self:Sync(syncName.inject.." "..UnitName("Player"))
	
	elseif string.find(msg, L["trigger_injectOther"]) then
		local _,_, injectPerson, _ = string.find(msg, L["trigger_injectOther"])
		self:InjectIcon(injectPerson, injectPerson, "line")
		self:Sync(syncName.inject.." "..injectPerson)
	
	elseif string.find(msg, L["trigger_injectFade"]) then
		local _,_, injectFadePerson, _ = string.find(msg, L["trigger_injectFade"])
		if injectFadePerson == "you" then injectFadePerson = UnitName("Player") end
		if injectFadePerson == UnitName("Player") then self:CancelSayCountdown("inject") end
		self:Sync(syncName.injectFade.." "..injectFadePerson)
	
	elseif msg == L["trigger_cloudCast"] then
		self:Sync(syncName.cloud)
		
	elseif string.find(msg, L["trigger_cloudHitsYou"]) then
		if self.db.profile.cloud then
			self:Ability("cloud"):WarningSign(icon.cloud, 0.7)
			self:Ability("cloud"):Sound("Info")
		end
	end
end


-- Mutating Injection (28169). With SuperWoW the cast gives the player's GUID; the icon then
-- waits for the debuff to show on them (it can be resisted).
local INJECTION = 28169
local injectAura = { spell = INJECTION, texture = "Interface\\Icons\\" .. icon.inject }
-- (debuff: kept on the player until it fades, also when Grobbulus dies first)
-- Under it the player's name, in the middle the time left (DucielPerf 1.4). `from`:
--   "cast": seen with SuperWoW, the aura starts now;
--   "line": this client's own combat log. With SuperWoW the cast would have been seen: without
--     it the start isn't known (the player has just come into view), so no time;
--   "sync": another raider's, maybe late: no time.
-- A countdown running is only started again by a cast.
function module:InjectIcon(player, who, from)
	local known = from == "cast" or (from == "line" and not (SUPERWOW_VERSION or SetAutoloot))
	self:WorldIcon("inject" .. player, who, { spell = INJECTION, size = 2, float = true, aura = injectAura, debuff = "Mutating Injection",
		confirm = from == "cast", bottomText = player,
		countdown = known and timer.injectDuration or nil, keepCountdown = from ~= "cast" }, timer.injectDuration + 1)
end

function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell ~= INJECTION or action ~= "CAST" or not target then return end
	local name = UnitName(target)
	if name then self:InjectIcon(name, target, "cast") end
end

function module:BigWigs_RecvSync( sync, rest, nick )
	-- the world icon has its own option
	if sync == syncName.inject and rest then
		self:InjectIcon(rest, rest, "sync")
	elseif sync == syncName.injectFade and rest then
		self:RemoveWorldIcon("inject" .. rest)
	end

	if sync == syncName.enrage and self.db.profile.enrage then
		self:Enrage()
	elseif sync == syncName.slimeSpray and self.db.profile.slimespray then
		self:SlimeSpray()
	elseif sync == syncName.inject and rest and self.db.profile.inject then
		self:Inject(rest)
	elseif sync == syncName.injectFade and rest and self.db.profile.inject then
		self:InjectFade(rest)
	elseif sync == syncName.cloud and self.db.profile.cloud then
		self:Cloud()
	elseif sync == syncName.lowHp and self.db.profile.inject then
		self:LowHp()
	end
end


function module:Enrage()
	self:RemoveBar(L["bar_enrage"])
	self:CancelDelayedMessage(L["msg_enrage60"])
	self:CancelDelayedMessage(L["msg_enrage10"])
	
	self:Ability("enrage"):WarningSign(icon.enrage, 0.7)
	self:Ability("enrage"):Say("runaway"):Message(L["msg_enrage"], "Important", false, nil, false)
	self:Ability("enrage"):Say("runaway"):Sound("RunAway")
end

function module:SlimeSpray()
	self:RemoveBar(L["bar_slimeSprayCD"])
	self:Ability("slimespray"):IntervalBar(L["bar_slimeSprayCD"], timer.slimeSprayCD[1], timer.slimeSprayCD[2], icon.slimeSpray, true, color.slimeSpray)
end

function module:Inject(rest)
	self:Ability("inject"):Bar(rest..L["bar_injected"], timer.injectDuration, icon.inject, true, color.inject)
	self:Ability("inject", rest):Countdown(rest..L["bar_injected"], timer.injectDuration)
	self:Ability("inject", rest):Say("runaway"):OnYou(L["msg_injectYou"], rest..L["msg_inject"], "Urgent")
	
	if self.db.profile.icon then
		self:SetRaidTargetForPlayer(rest, 8)
	end
	
	if rest == UnitName("Player") then
		BigWigs:SendChat("Inject on "..UnitName("Player").."!","SAY")
		self:SayCountdown("inject", "Cloud in", timer.injectDuration, injectAura)
		self:Ability("inject", rest):Sound("Beware")
		self:Ability("inject", rest):WarningSign(icon.inject, 3)
		amInjected = true
	end
	-- its bar and your warnings last as long as it does, also when Grobbulus dies first:
	-- the cloud still appears where it ends
	self:PlayerDebuff("inject" .. rest, rest, { aura = "Mutating Injection", check = injectAura,
		bar = rest..L["bar_injected"], sign = rest == UnitName("Player") and icon.inject or nil,
		onFade = self.InjectFade }, timer.injectDuration)
end

function module:InjectFade(rest)
	self:PlayerDebuffOver("inject" .. rest)
	self:RemoveBar(rest..L["bar_injected"])
	
	self:RestorePreviousRaidTargetForPlayer(rest)
	
	if rest == UnitName("Player") then self:CancelSayCountdown("inject") end
	if rest == UnitName("Player") and amInjected then
		self:RemoveWarningSign(icon.inject)
		BigWigs:SendChat("Poison Cloud under Me!","SAY")
		self:Ability("inject"):Say("move"):UnderYou(L["msg_cloudYou"], nil, "Personal", true)
		self:Ability("inject"):WarningSign(icon.cleanse, 1)
		self:Ability("inject"):Say("move"):Sound("Long")
		amInjected = nil
	end
end

function module:Cloud()
	self:Ability("cloud"):Message(L["msg_cloudCast"], "Important", false, nil, false)
	self:Ability("cloud"):Bar(L["bar_cloudCD"], timer.cloudCD, icon.cloud, true, color.cloud)
	self:Ability("cloud"):Countdown(L["bar_cloudCD"], timer.cloudCD)
end

function module:LowHp()
	lowHp = true
	
	self:Ability("inject"):Message(L["msg_lowHp"], "Important", false, nil, false)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	lowHp = keep("lowHp", lowHp)
	amInjected = keep("amInjected", amInjected, "mine")
end)
