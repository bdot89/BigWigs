
local module, L = BigWigs:ModuleDeclaration("Azuregos", "Azshara")

module.revision = 30071
module.enabletrigger = module.translatedName
module.toggleoptions = {"chill", "arcanevacuum", "reflection", "selfreflect", "manastorm", "frostbreath", "worldicons", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	chill = "bar message sound sign countdown me for:magic",
	arcanevacuum = "bar message sound sign countdown",
	reflection = "bar message sound sign countdown",
	selfreflect = "message sound sign",
	manastorm = "message sound sign",
	frostbreath = "bar message sound countdown",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Outdoor Raid Bosses Zone"],
	AceLibrary("Babble-Zone-2.2")["Azshara"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Azuregos",
	
	chill_cmd = "chill",
	chill_name = "Chill Alert",
	chill_desc = "Warn for Chill",
	
	arcanevacuum_cmd = "arcanevacuum",
	arcanevacuum_name = "Arcane Vacuum Alert",
	arcanevacuum_desc = "Warn for Arcane Vacuum (Teleport)",
	
	reflection_cmd = "reflection",
	reflection_name = "Reflection Alert",
	reflection_desc = "Warn for Reflection",
	
	selfreflect_cmd = "selfreflect",
	selfreflect_name = "Reflection on You Alert",
	selfreflect_desc = "Warn for Spells reflected back to you",
	
	manastorm_cmd = "manastorm",
	manastorm_name = "Mana Storm Alert",
	manastorm_desc = "Warn for Mana Storm",
	
	frostbreath_cmd = "frostbreath",
	frostbreath_name = "Frost Breath Alert",
	frostbreath_desc = "Warn for Frost Breath",

	worldicons_cmd = "worldicons",
	worldicons_name = "Reflection World Icon",
	worldicons_desc = "Show the Reflection icon over Azuregos while he reflects spells, with the time it still lasts (DucielPerf 1.4 for the time). Needs the DucielPerf DLL 1.2 or newer; does nothing without it.",
	
	
	--increasing the time between their attacks by 300%, and movement speed by 40%
	trigger_chillYou = "You are afflicted by Chill.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_chillOther = "^(.+) is afflicted by Chill.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_chillFade = "Chill fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_chillCd = "Chill CD",
	bar_chillAfflic = " Chilled",
	msg_chill = "Chill - Dispel the Tank first!",
	
	--teleport close players (data reports 30yd, players report 10yd, probably is 30yd from dead center)
	  --and causes aggro wipe for the teleported players only
	trigger_arcaneVacuum = "Come, little ones. Face me!", --CHAT_MSG_MONSTER_YELL
	bar_arcaneVacuumCd = "Arcane Vacuum CD",
	bar_arcaneVacuumReady = "Arcane Vacuum Ready...",
	msg_arcaneVacuum = "Arcane Vacuum - Teleport + Aggro Wipe on close players only!",
	
	--can be dispelled by felhunter, reflects spells
	trigger_reflection = "Azuregos gains Reflection.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_reflectionFade = "Reflection fades from Azuregos.", --CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_reflectionCd = "Reflection CD",
	bar_reflection = "Reflection!",
	msg_reflectionUp = "Reflection - Stop Casting!",
	msg_reflectionFade = "Reflection Faded",
	
	trigger_reflectYou = "Your (.+) is reflected back by Azuregos.", --CHAT_MSG_SPELL_SELF_DAMAGE
	msg_reflectYou = "Spell Reflect - Stop Killing Yourself!",
	
	--Blizzard-like AoE but burns mana
	trigger_manaStormYou = "You are afflicted by Manastorm.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_manaStormYouFade = "Manastorm fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF
	msg_manaStorm = "Move away from Mana Storm!",
	
	--Frontal Cone, Dmg + slowMove + ManaBurn
	trigger_frostBreathYou = "Azuregos's Frost Breath hits you for", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	trigger_frostBreathCast = "Azuregos begins to perform Frost Breath.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_frostBreathCd = "Frost Breath CD",
	bar_frostBreathCast = "Casting Frost Breath!",
	msg_frostBreath = "Frost Breath = Mana Burn... Don't stand in front!",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "Azuregos",
	
	chill_cmd = "chill",
    chill_name = "冰寒警报",
    chill_desc = "冰寒出现时进行警告",

    arcanevacuum_cmd = "arcanevacuum",
    arcanevacuum_name = "奥术真空警报",
    arcanevacuum_desc = "奥术真空（传送）出现时进行警告",

    reflection_cmd = "reflection",
    reflection_name = "反射警报",
    reflection_desc = "反射出现时进行警告",

    selfreflect_cmd = "selfreflect",
    selfreflect_name = "你身上的反射警报",
    selfreflect_desc = "法术被反射回你时警告",

    manastorm_cmd = "manastorm",
    manastorm_name = "法力风暴警报",
    manastorm_desc = "法力风暴出现时进行警告",

    frostbreath_cmd = "frostbreath",
    frostbreath_name = "冰霜吐息警报",
    frostbreath_desc = "冰霜吐息出现时进行警告",
	
	
	--increasing the time between their attacks by 300%, and movement speed by 40%
	trigger_chillYou = "You are afflicted by Chill.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_chillOther = "^(.+) is afflicted by Chill.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_chillFade = "Chill fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_chillCd = "冰寒 CD",
    bar_chillAfflic = " 受冰寒影响",
    msg_chill = "冰寒 - 首先驱散坦克！",
	
	--teleport close players (data reports 30yd, players report 10yd, probably is 30yd from dead center)
	  --and causes aggro wipe for the teleported players only
	trigger_arcaneVacuum = "Come, little ones. Face me!", --CHAT_MSG_MONSTER_YELL
    bar_arcaneVacuumCd = "奥术真空 CD",
    bar_arcaneVacuumReady = "奥术真空准备...",
    msg_arcaneVacuum = "奥术真空 - 传送 + 只对近战玩家清除仇恨！",
	
	--can be dispelled by felhunter, reflects spells
	trigger_reflection = "Azuregos gains Reflection.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_reflectionFade = "Reflection fades from Azuregos.", --CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_reflectionCd = "反射 CD",
    bar_reflection = "反射！",
    msg_reflectionUp = "反射 - 停止施法！",
    msg_reflectionFade = "反射消失",
	
	trigger_reflectYou = "Your (.+) is reflected back by Azuregos.", --CHAT_MSG_SPELL_SELF_DAMAGE
    msg_reflectYou = "法术反射 - 停止自残！",
	
	--Blizzard-like AoE but burns mana
	trigger_manaStormYou = "You are afflicted by Manastorm.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_manaStormYouFade = "Manastorm fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF
    msg_manaStorm = "远离法力风暴！",
	
	--Frontal Cone, Dmg + slowMove + ManaBurn
	trigger_frostBreathYou = "Azuregos's Frost Breath hits you for", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	trigger_frostBreathCast = "Azuregos begins to perform Frost Breath.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_frostBreathCd = "冰霜吐息 CD",
    bar_frostBreathCast = "施放冰霜吐息！",
    msg_frostBreath = "冰霜吐息 = 法力燃烧... 不要站在前面！",
} end )
local timer = {
	chillFirstCd = 14,
	chillCd = 24,
	chillDur = 30,
	
	arcaneVacuumFirstCd = 20,
	arcaneVacuumCd = 30,
	arcaneVacuumReady = 20,
	
	reflectionFirstCd = 23,
	reflectionCd = {13,22.5}, --{23,32.5} minus duration
	reflectionDur = 10,
	
	manaStormDur = 10,
	
	frostBreathFirstCd = 11.5,
	frostBreathCd = {14,21},
	frostBreathCast = 2,
}
local icon = {
	chill = "spell_frost_glacier",
	arcaneVacuum = "spell_arcane_portalironforge",
	reflection = "spell_shadow_teleport",
	manaStorm = "spell_frost_icestorm",
	frostBreath = "spell_frost_frostnova",
}
-- Reflection (22067) over Azuregos, with the time it still lasts: 10 s (Spell.dbc; the server
-- casts that spell, its creature_spells 61090; no log of him). Gone when it fades or a
-- felhunter devours it, at his death or the end of the fight (Plugins/WorldIcons.lua).
-- height: the default (the name point), not seen in game.
local reflectionIcon = { aura = "Reflection", spell = 22067, duration = timer.reflectionDur, size = 3, height = nil,
	texture = "Interface\\Icons\\" .. icon.reflection, auraTexture = "Interface\\Icons\\" .. icon.reflection }
local color = {
	chillCd = "White",
	chillDur = "Orange",
	
	arcaneVacuumCd = "Green",
	arcaneVacuumReady = "Red",
	
	reflectionCd = "Black",
	reflectionDur = "Magenta",
	
	frostBreathCd = "Cyan",
	frostBreathCast = "Blue",
}
local syncName = {
	chill = "AzuregosChill"..module.revision,
	chillFade = "AzuregosChillFade"..module.revision,
	arcaneVacuum = "AzuregosArcaneVacuum"..module.revision,
	reflection = "AzuregosReflection"..module.revision,
	reflectionFade = "AzuregosReflectionFade"..module.revision,
	frostBreath = "AzuregosFrostBreath"..module.revision,
}

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug

	self:RegisterEvent("CHAT_MSG_MONSTER_YELL") --trigger_arcaneVacuum

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_chillYou, trigger_manaStormYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_chillOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_chillOther

	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_chillFade, trigger_manaStormYouFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_chillFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_chillFade, trigger_reflectionFade

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_reflection

	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "Event") --trigger_reflectYou

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_frostBreathYou
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_frostBreathCast
	
	
	self:ThrottleSync(0.1, syncName.chill)
	self:ThrottleSync(0.1, syncName.chillFade)
	self:ThrottleSync(5, syncName.arcaneVacuum)
	self:ThrottleSync(5, syncName.reflection)
	self:ThrottleSync(5, syncName.reflectionFade)
	self:ThrottleSync(5, syncName.frostBreath)

	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --Reflection world icon
	end
end

-- he casts it on himself, instantly
function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell == reflectionIcon.spell and action == "CAST" then
		self:AuraIcon(reflectionIcon, caster, "cast")
	end
end

function module:OnEngage()
	if self.db.profile.chill then
		self:Ability("chill"):Bar(L["bar_chillCd"], timer.chillFirstCd, icon.chill, true, color.chillCd)
		self:Ability("chill"):Countdown(L["bar_chillCd"], timer.chillFirstCd)
	end
	
	if self.db.profile.arcanevacuum then
		self:Ability("arcanevacuum"):Bar(L["bar_arcaneVacuumCd"], timer.arcaneVacuumFirstCd, icon.arcaneVacuum, true, color.arcaneVacuumCd)
		self:Ability("arcanevacuum"):Countdown(L["bar_arcaneVacuumCd"], timer.arcaneVacuumFirstCd)
		self:Ability("arcanevacuum"):DelayedBar(timer.arcaneVacuumFirstCd, L["bar_arcaneVacuumReady"], timer.arcaneVacuumReady, icon.arcaneVacuum, true, color.arcaneVacuumReady)
	end
	
	if self.db.profile.reflection then
		self:Ability("reflection"):Bar(L["bar_reflectionCd"], timer.reflectionFirstCd, icon.reflection, true, color.reflectionCd)
		self:Ability("reflection"):Countdown(L["bar_reflectionCd"], timer.reflectionFirstCd)
	end
	
	if self.db.profile.frostbreath then
		self:Ability("frostbreath"):Bar(L["bar_frostBreathCd"], timer.frostBreathFirstCd, icon.frostBreath, true, color.frostBreathCd)
		self:Ability("frostbreath"):Countdown(L["bar_frostBreathCd"], timer.frostBreathFirstCd)
	end
end

function module:OnDisengage()
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L["trigger_arcaneVacuum"] then
		self:Sync(syncName.arcaneVacuum)
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_reflectYou"]) and not string.find(msg, "Elemental Vulnerability") and not string.find(msg, "Fire Strike") and self.db.profile.selfreflect then
		self:SelfReflect()
	end
	
	
	if msg == L["trigger_chillYou"] then
		self:Sync(syncName.chill .. " " .. UnitName("Player"))
		
	elseif string.find(msg, L["trigger_chillOther"]) then
		local _,_, chillPlayer, _ = string.find(msg, L["trigger_chillOther"])
		self:Sync(syncName.chill .. " " .. chillPlayer)
	
	elseif string.find(msg, L["trigger_chillFade"]) then
		local _,_, chillFadePlayer, _ = string.find(msg, L["trigger_chillFade"])
		if chillFadePlayer == "you" then chillFadePlayer = UnitName("Player") end
		self:Sync(syncName.chillFade .. " " .. chillFadePlayer)
	

	elseif string.find(msg, L["trigger_reflection"]) then
		self:AuraIcon(reflectionIcon, module.translatedName, "line")
		self:Sync(syncName.reflection)
	elseif string.find(msg, L["trigger_reflectionFade"]) then
		self:Sync(syncName.reflectionFade)
	
	elseif string.find(msg, L["trigger_manaStormYou"]) and self.db.profile.manastorm then
		self:ManaStorm()
	elseif string.find(msg, L["trigger_manaStormYouFade"]) and self.db.profile.manastorm then
		self:ManaStormFade()

	elseif string.find(msg, L["trigger_frostBreathYou"]) and self.db.profile.frostbreath then
		self:FrostBreathYou()
	elseif string.find(msg, L["trigger_frostBreathCast"]) and self.db.profile.frostbreath then
		self:Sync(syncName.frostBreath)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.chill and rest and self.db.profile.chill then
		self:Chill(rest)
	elseif sync == syncName.chillFade and rest and self.db.profile.chill then
		self:ChillFade(rest)
	
	elseif sync == syncName.arcaneVacuum and self.db.profile.arcanevacuum then
		self:ArcaneVacuum()
	
	elseif sync == syncName.reflection then
		self:AuraIcon(reflectionIcon, module.translatedName) -- (its own option; no time: maybe late)
		if self.db.profile.reflection then self:Reflection() end
	elseif sync == syncName.reflectionFade and self.db.profile.reflection then
		self:ReflectionFade()
		
	elseif sync == syncName.frostBreath and self.db.profile.frostbreath then
		self:FrostBreath()
	end
end


function module:Chill(rest)
	self:Ability("chill"):Bar(L["bar_chillCd"], timer.chillCd, icon.chill, true, color.chillCd)
	self:Ability("chill", rest):Countdown(L["bar_chillCd"], timer.chillCd)
	
	self:AbilityFor("chill", rest, "magic"):Say("dispel"):Message(L["msg_chill"], "Attention", false, nil, false)
	self:AbilityFor("chill", rest, "magic"):WarningSign(icon.chill, 1)
	self:AbilityFor("chill", rest, "magic"):Say("dispel"):Sound("Info")
	
	for i=1,GetNumRaidMembers() do
		if UnitName("raid"..i) == rest then
			if BigWigs:IsMob(UnitName("raid"..i.."Target"), "Azuregos") and UnitName("raid"..i.."TargetTarget") == rest then
				self:Ability("chill"):DebuffBar("Chill", rest, rest..L["bar_chillAfflic"], timer.chillDur, icon.chill, true, color.chillDur)
			end
		end
	end
end

function module:ChillFade(rest)
	self:RemoveBar(rest..L["bar_chillAfflic"])
end

function module:ArcaneVacuum()
	self:CancelDelayedBar(L["bar_arcaneVacuumReady"])
	self:RemoveBar(L["bar_arcaneVacuumReady"])
	
	self:Ability("arcanevacuum"):Bar(L["bar_arcaneVacuumCd"], timer.arcaneVacuumCd, icon.arcaneVacuum, true, color.arcaneVacuumCd)
	self:Ability("arcanevacuum"):Countdown(L["bar_arcaneVacuumCd"], timer.arcaneVacuumCd)
	self:Ability("arcanevacuum"):Message(L["msg_arcaneVacuum"], "Urgent", false, nil, false)
	self:Ability("arcanevacuum"):Sound("Beware")
	self:Ability("arcanevacuum"):WarningSign(icon.arcaneVacuum, 0.7)
	
	self:Ability("arcanevacuum"):DelayedBar(timer.arcaneVacuumCd, L["bar_arcaneVacuumReady"], timer.arcaneVacuumReady, icon.arcaneVacuum, true, color.arcaneVacuumReady)
end

function module:Reflection()
	self:RemoveBar(L["bar_reflectionCd"])
	
	self:Ability("reflection"):Bar(L["bar_reflection"], timer.reflectionDur, icon.reflection, true, color.reflectionDur)
	
	local casts = UnitClass("Player") == "Mage" or UnitClass("Player") == "Warlock"
	local mana = casts or UnitClass("Player") == "Shaman" or UnitClass("Player") == "Paladin" or UnitClass("Player") == "Priest" or UnitClass("Player") == "Druid" or UnitClass("Player") == "Hunter"
	self:AbilityFor("reflection", nil, mana):Message(L["msg_reflectionUp"], "Attention", false, nil, false)
	self:AbilityFor("reflection", nil, mana):Sound("Long")
	self:AbilityFor("reflection", nil, mana):WarningSign(icon.reflection, casts and timer.reflectionDur or 0.7)
end

function module:ReflectionFade()
	self:RemoveBar(L["bar_reflection"])
	
	self:Ability("reflection"):IntervalBar(L["bar_reflectionCd"], timer.reflectionCd[1], timer.reflectionCd[2], icon.reflection, true, color.reflectionCd)
	
	local casts = UnitClass("Player") == "Mage" or UnitClass("Player") == "Warlock"
	local mana = casts or UnitClass("Player") == "Shaman" or UnitClass("Player") == "Paladin" or UnitClass("Player") == "Priest" or UnitClass("Player") == "Druid" or UnitClass("Player") == "Hunter"
	self:AbilityFor("reflection", nil, mana):Message(L["msg_reflectionFade"], "Positive", false, nil, false)
	if casts then self:RemoveWarningSign(icon.reflection) end
	self:AbilityFor("reflection", nil, mana):Sound("Alert")
end

function module:SelfReflect()
	if not (UnitClass("Player") == "Mage" or UnitClass("Player") == "Warlock") then
		self:Ability("selfreflect"):WarningSign(icon.reflection, 0.7)
	end
	
	self:Ability("selfreflect"):Say("stopattacking"):Message(L["msg_reflectYou"], "Urgent", false, nil, false)
	self:Ability("selfreflect"):Say("stopattacking"):Sound("Info")
end

function module:ManaStorm()
	self:Ability("manastorm"):WarningSign(icon.manaStorm, timer.manaStormDur)
	self:Ability("manastorm"):Say("move"):Message(L["msg_manaStorm"], "Important", false, nil, false)
	self:Ability("manastorm"):Say("move"):Sound("Info")
end

function module:ManaStormFade()
	self:RemoveWarningSign(icon.manaStorm)
end

function module:FrostBreath()
	self:RemoveBar(L["bar_frostBreathCd"])
	
	self:Ability("frostbreath"):Bar(L["bar_frostBreathCast"], timer.frostBreathCast, icon.frostBreath, true, color.frostBreathCast)
	
	self:Ability("frostbreath"):DelayedIntervalBar(timer.frostBreathCast, L["bar_frostBreathCd"], timer.frostBreathCd[1], timer.frostBreathCd[2], icon.frostBreath, true, color.frostBreathCd)
end

function module:FrostBreathYou()
	if BigWigs:IsMob(UnitName("Target"), "Azuregos") and UnitName("TargetTarget") == UnitName("Player") then
		return
	end
	
	self:Ability("frostbreath"):Message(L["msg_frostBreath"], "Important", false, nil, false)
end
