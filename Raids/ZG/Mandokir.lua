
local module, L = BigWigs:ModuleDeclaration("Bloodlord Mandokir", "Zul'Gurub")

module.revision = 30078
module.enabletrigger = module.translatedName
module.wipemobs = {"Ohgan"}
module.toggleoptions = {"gaze", "cancelaction", -1, "whirlwind", "charge", "enrage", "sunder", "mortalstrike", -1, "levelup", "drawareas", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	gaze = "bar message sound sign countdown me",
	whirlwind = "bar countdown",
	charge = "bar countdown",
	enrage = "bar message sound sign countdown",
	sunder = "bar message sound sign",
	mortalstrike = "bar countdown me",
	levelup = "message sound",
}
module.defaultDB = {
	mortalstrike = false,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Mandokir",
	
	gaze_cmd = "gaze",
	gaze_name = "Threatening Gaze Alert",
	gaze_desc = "Warn for Threatening Gaze",
	
	cancelaction_cmd = "cancelaction",
	cancelaction_name = "Auto-Cancel all actions on Gaze",
	cancelaction_desc = "Automatically cancel all actions when you get Threatening Gaze",
	
	whirlwind_cmd = "whirlwind",
	whirlwind_name = "Whirlwind Alert",
	whirlwind_desc = "Warn for Whirlwind",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Whirlwind",
	drawareas_desc = "Draw Whirlwind's range (8 yd) around Mandokir before it is due and while he winds it up, until it hits. Needs the DucielPerf DLL; does nothing without it.",
	
	charge_cmd = "charge",
	charge_name = "Charge Alert",
	charge_desc = "Warn for Charge",
	
	enrage_cmd = "enrage",
	enrage_name = "Enrage Alert",
	enrage_desc = "Warn for Enrage",
	
	sunder_cmd = "sunder",
	sunder_name = "Sunder Alert",
	sunder_desc = "Warn for Sunder",
	
	mortalstrike_cmd = "mortalstrike",
	mortalstrike_name = "Mortal Strike Bars",
	mortalstrike_desc = "Bars for Mortal Strike: how long its victim is healed for less, and when Mandokir can use it again (only on a victim under 50% health)",
	
	levelup_cmd = "levelup",
	levelup_name = "Level Up Alert",
	levelup_desc = "Warn for Level Up",
	
	
	trigger_engage = "I'll feed your souls to Hakkar himself!", --CHAT_MSG_MONSTER_YELL
	
	trigger_gaze = "^(.+)! I'm watching you!", --CHAT_MSG_MONSTER_YELL
	trigger_gazeFade = "Threatening Gaze fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_gazeCd = "Threatening Gaze CD",
	bar_gazeDur = " Gaze!",
	msg_gaze = "Threatening Gaze - Stop all Actions ",
	msg_gazeYou = "Threatening Gaze on you - STOP EVERYTHING!",
	
	trigger_whirlwind = "Bloodlord Mandokir gains Whirlwind.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	bar_whirlwindCd = "Whirlwind CD",
	bar_whirlwindCast = "Casting Whirlwind!",
	
	trigger_charge = "Bloodlord Mandokir's Charge", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_chargeCd = "Charge CD",
	
	
	trigger_enrage = "Bloodlord Mandokir gains Enrage.", --guessing CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_enrageFade = "Enrage fades from Bloodlord Mandokir.", --guessing CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_enrage = "Enrage",
	msg_enrage = "You killed Ohgan - Mandokir is Enraged!",
	msg_enrageFade = "Mandokir is no longer Enraged!",
	
	trigger_sunderYou = "You are afflicted by Sunder Armor %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_sunderOther = "^(.+) is afflicted by Sunder Armor %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	bar_sunder = " Sunders",
	msg_sunderHigh = " Sunder Stacks - Seek Replacement!",
	
	trigger_mortalYou = "You are afflicted by Mortal Strike",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_mortalOther = "^(.+) is afflicted by Mortal Strike",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	bar_mortal = " Mortal Strike",
	bar_mortalCd = "Mortal Strike CD",
	
	trigger_levelUp = "DING!", --CHAT_MSG_MONSTER_YELL
	msg_levelUp = "Mandokir Leveled Up by killing someone - He is now Level "
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Mandokir",
	
	gaze_cmd = "gaze",
    gaze_name = "威慑凝视警报",
    gaze_desc = "威慑凝视时进行警告",
	
	cancelaction_cmd = "cancelaction",
    cancelaction_name = "威慑凝视时自动取消所有动作",
    cancelaction_desc = "当你受到威慑凝视时自动取消所有动作",
	
	whirlwind_cmd = "whirlwind",
    whirlwind_name = "旋风斩警报",
    whirlwind_desc = "旋风斩时进行警告",
	
	charge_cmd = "charge",
    charge_name = "冲锋警报",
    charge_desc = "冲锋时进行警告",
	
	enrage_cmd = "enrage",
    enrage_name = "激怒警报",
    enrage_desc = "激怒时进行警告",
	
	sunder_cmd = "sunder",
    sunder_name = "破甲警报",
    sunder_desc = "破甲时进行警告",
	
	mortalstrike_cmd = "mortalstrike",
    mortalstrike_name = "致死打击计时条",
    mortalstrike_desc = "致死打击的计时条：目标受到治疗降低的时间，以及曼多基尔再次可用的时间（仅对生命值低于50%的目标）",
	
	levelup_cmd = "levelup",
    levelup_name = "升级警报",
    levelup_desc = "升级时进行警告",
	
	
	trigger_engage = "我会把你们的灵魂喂给哈卡本人！", --CHAT_MSG_MONSTER_YELL
	
	trigger_gaze = "^(.+)！我在看着你！", --CHAT_MSG_MONSTER_YELL
	trigger_gazeFade = "威慑凝视效果从(.+)身上消失了。", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_gazeCd = "威慑凝视冷却",
    bar_gazeDur = " 凝视！",
    msg_gaze = "威慑凝视 - 停止所有动作",
    msg_gazeYou = "威慑凝视在你身上，停止一切动作！",
	
	trigger_whirlwind = "血领主曼多基尔获得了旋风斩的效果。", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    bar_whirlwindCd = "旋风斩冷却",
    bar_whirlwindCast = "施放旋风斩！",
	
	trigger_charge = "血领主曼多基尔的冲锋击中", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_chargeCd = "冲锋冷却",
	
	
	trigger_enrage = "血领主曼多基尔获得了激怒的效果。", --guessing CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_enrageFade = "激怒效果从血领主曼多基尔身上消失。", --guessing CHAT_MSG_SPELL_AURA_GONE_OTHER
    msg_enrage = "你杀死了奥根 - 血领主曼多基尔激怒了！",
    msg_enrageFade = "血领主曼多基尔不再激怒！",
	
	trigger_sunderYou = "你受到了破甲效果的影响%（(.+)%）。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_sunderOther = "^(.+)受到了破甲效果的影响%（(.+)%）。",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
    bar_sunder = " 破甲",
    msg_sunderHigh = " 破甲层数高 - 换坦！",
	
	trigger_mortalYou = "你受到了致死打击效果的影响",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_mortalOther = "^(.+)受到了致死打击效果的影响",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
    bar_mortal = " 致死打击",
    bar_mortalCd = "致死打击冷却",
	
	trigger_levelUp = "叮！", --CHAT_MSG_MONSTER_YELL
    msg_levelUp = "血领主曼多基尔通过杀人升级 - 他现在是等级 ",
} end )
local timer = {
	gazeFirstCd = 33,
	gazeCd = 12,
	gazeDur = 8, --2sec cast + 6sec dur
	
	whirlwindFirstCd = 20, -- ZG Chronicle logs (Nov 2026): 19.8-20.0 s after the pull (7)
	whirlwindCast = 2,     -- he gains Whirlwind, the hit comes 2.1 s later
	-- after that: 18.4-22.6 s from one Whirlwind to the next (10; median 21), so a
	-- window 16.4-20.6 s after the 2 s; was a fixed 18 (always said 20)
	whirlwindCd = {16.4,20.6},
	-- (whirlwindArea, WW_EARLY, WW_HIT_MARGIN: right after this table)
	
	chargeFirstCd = 15.8,
	chargeCd = {30,35},
	
	enrage = 90,

	sunder = 20,
	
	-- Mortal Strike (16856): 5 s (Spell.dbc). Its timer is 15 s, but he waits for a victim under 50%
	-- health: 15.0-32.1 s apart in the ZG Chronicle logs (6), so the bar says "not before"
	mortal = 5,
	mortalCd = 15,
}
-- Whirlwind (13736, hit 15589): 8 yd around him. ZG logs: hits on players up to 7.3 yd
-- from him (100), client radius 8; the hit comes 2.1 s after he gains Whirlwind.
-- Drawn before it is due and through the wind-up, removed once it has hit (the
-- circle seen before came from patch-O's spell decal: after the cast, lingering).
local whirlwindArea = { shape = "circle", radius = 8, r = 1, g = 0.3, b = 0.2, fill = 0.15, edge = 0.9 }
local WW_EARLY = 3         -- the first one: drawn from this long before it is due
local WW_HIT_MARGIN = 0.4  -- kept past the 2 s wind-up (the hit comes at 2.1)
local icon = {
	gaze = "Spell_Shadow_Charm",
	whirlwind = "Ability_Whirlwind",
	charge = "Ability_Warrior_Charge",
	enrage = "Spell_Shadow_UnholyFrenzy",
	sunder = "ability_warrior_sunder",
	mortal = "Ability_Warrior_SavageBlow",
}
local color = {
	gazeCd = "Orange",
	gazeDur = "Red",
	
	whirlwindCd = "Cyan",
	whirlwindCast = "Blue",
	
	chargeCd = "White",
	
	enrage = "Green",
	
	sunder = "Black",
	
	mortal = "Magenta",
	mortalCd = "White",
}
local syncName = {
	gaze = "MandokirGaze2"..module.revision,
	gazeFade = "MandokirGazeEnd2"..module.revision,
	
	whirlwind = "MandokirWWStart"..module.revision,

	charge = "MandokirCharge"..module.revision,
	
	enrage = "MandokirEnrageStart"..module.revision,
	enrageFade = "MandokirEnrageEnd"..module.revision,
	
	sunder = "MandokirSunder"..module.revision,
	
	mortal = "MandokirMortalStrike"..module.revision,
}

local fightningMandokir = nil
local bossLevel = 63

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL") --trigger_engage, trigger_gaze
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_gazeFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_gazeFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_gazeFade, trigger_enrageFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_whirlwind, trigger_enrage
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_sunderYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_sunderOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_sunderOther
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_charge
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_charge
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_charge
	
	
	self:ThrottleSync(5, syncName.gaze)
	self:ThrottleSync(5, syncName.gazeFade)
	
	self:ThrottleSync(5, syncName.whirlwind)
	
	self:ThrottleSync(5, syncName.charge)
	
	self:ThrottleSync(5, syncName.enrage)
	self:ThrottleSync(5, syncName.enrageFade)
	
	self:ThrottleSync(1, syncName.sunder)
	self:ThrottleSync(3, syncName.mortal)
end

function module:OnSetup()
end

function module:OnEngage()
	fightningMandokir = true
	bossLevel = 63
	
	if self.db.profile.gaze then
		self:Ability("gaze"):Bar(L["bar_gazeCd"], timer.gazeFirstCd, icon.gaze, true, color.gazeCd)
		self:Ability("gaze"):Countdown(L["bar_gazeCd"], timer.gazeFirstCd)
	end
	
	if self.db.profile.whirlwind then
		self:Ability("whirlwind"):Bar(L["bar_whirlwindCd"], timer.whirlwindFirstCd, icon.whirlwind, true, color.whirlwindCd)
		self:Ability("whirlwind"):Countdown(L["bar_whirlwindCd"], timer.whirlwindFirstCd)
	end
	-- the first one is due at 20 s: drawn from 3 s before until it should have hit
	self:WhirlwindArea(timer.whirlwindFirstCd - WW_EARLY, WW_EARLY + timer.whirlwindCast + WW_HIT_MARGIN)
	
	if self.db.profile.charge then
		self:Ability("charge"):Bar(L["bar_chargeCd"], timer.chargeFirstCd, icon.charge, true, color.chargeCd)
		self:Ability("charge"):Countdown(L["bar_chargeCd"], timer.chargeFirstCd)
	end
end

function module:OnDisengage()
	fightningMandokir = nil
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L["trigger_engage"] then
		module:SendEngageSync()
	
	elseif string.find(msg, L["trigger_gaze"]) then
		local _,_,gazePlayer,_ = string.find(msg, L["trigger_gaze"])
		self:Sync(syncName.gaze .. " " .. gazePlayer)
		
	elseif msg == L["trigger_levelUp"] and self.db.profile.levelup then
		bossLevel = bossLevel + 1
		self:Ability("levelup"):Message(L["msg_levelUp"]..bossLevel)
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_gazeFade"]) then
		local _,_,gazeFadePlayer,_ = string.find(msg, L["trigger_gazeFade"])
		if gazeFadePlayer == "you" then gazeFadePlayer = UnitName("Player") end
		self:Sync(syncName.gazeFade .. " " .. gazeFadePlayer)
	
	elseif msg == L["trigger_whirlwind"] then
		self:Sync(syncName.whirlwind)

	elseif string.find(msg, L["trigger_charge"]) then
		self:Sync(syncName.charge)
	
	elseif msg == L["trigger_enrage"] then
		self:Sync(syncName.enrage)
	elseif msg == L["trigger_enrageFade"] then
		self:Sync(syncName.enrageFade)

	-- the cooldown starts with the hit, and Ohgan has no Mortal Strike
	elseif string.find(msg, L["trigger_mortalYou"]) and fightningMandokir then
		self:Sync(syncName.mortal .. " " .. UnitName("Player"))
	elseif string.find(msg, L["trigger_mortalOther"]) and fightningMandokir then
		local _,_,mortalPlayer = string.find(msg, L["trigger_mortalOther"])
		if not BigWigs:IsMob(mortalPlayer, "Bloodlord Mandokir") and not BigWigs:IsMob(mortalPlayer, "Ohgan") then
			self:Sync(syncName.mortal .. " " .. mortalPlayer)
		end

	elseif string.find(msg, L["trigger_sunderYou"]) and fightningMandokir then
		local _,_,sunderQty,_ = string.find(msg, L["trigger_sunderYou"])
		local sunderPlayer = UnitName("Player")
		local sunderPlayerAndSunderQty = sunderPlayer .. " " .. sunderQty
		self:Sync(syncName.sunder.." "..sunderPlayerAndSunderQty)
		
	elseif string.find(msg, L["trigger_sunderOther"]) and fightningMandokir then
		local _,_,sunderPlayer,sunderQty = string.find(msg, L["trigger_sunderOther"])
		if sunderPlayer ~= "Bloodlord Mandokir" and sunderPlayer ~= "Ohgan" then
			local sunderPlayerAndSunderQty = sunderPlayer .. " " .. sunderQty
			self:Sync(syncName.sunder.." "..sunderPlayerAndSunderQty)
		end
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.gaze and rest and self.db.profile.gaze then
		self:Gaze(rest)
	elseif sync == syncName.gazeFade and rest and self.db.profile.gaze then
		self:GazeFade(rest)
	
	elseif sync == syncName.whirlwind then
		if self.db.profile.whirlwind then self:Whirlwind() end
		self:WhirlwindAreas() -- (their own option: drawareas)
	
	elseif sync == syncName.charge and self.db.profile.charge then
		self:Charge()
		
	elseif sync == syncName.enrage and self.db.profile.enrage then
		self:Enrage()
	elseif sync == syncName.enrageFade and self.db.profile.enrage then
		self:EnrageFade()
	
	
	elseif sync == syncName.sunder and rest and self.db.profile.sunder then
		self:Sunder(rest)
	elseif sync == syncName.mortal and rest and self.db.profile.mortalstrike then
		self:Ability("mortalstrike"):DebuffBar("Mortal Strike", rest, rest..L["bar_mortal"], timer.mortal, icon.mortal, true, color.mortal)
		self:Ability("mortalstrike"):Bar(L["bar_mortalCd"], timer.mortalCd, icon.mortal, true, color.mortalCd)
		self:Ability("mortalstrike", rest):Countdown(L["bar_mortalCd"], timer.mortalCd)
	end
end


function module:Gaze(rest)
	self:RemoveBar(L["bar_gazeCd"])
	
	self:Ability("gaze"):Bar(rest..L["bar_gazeDur"], timer.gazeDur, icon.gaze, true, color.gazeDur)
	self:Ability("gaze", rest):Say("stopattacking"):OnYou(L["msg_gazeYou"], L["msg_gaze"]..rest, "Urgent")
	
	if rest == UnitName("Player") then
		self:Ability("gaze", rest):Say("stopattacking"):Sound("Beware")
		self:Ability("gaze", rest):WarningSign(icon.gaze, timer.gazeDur)
		BigWigs:SendChat("Threatening Gaze on "..UnitName("Player").." !", "SAY")
		
		if self.db.profile.cancelaction then
			self:CancelAllAction()
			self:ScheduleRepeatingEvent("MandokirCancelAllAction", self.CancelAllAction, 0.25, self)
			self:ScheduleEvent("MandokirLetMeFree", self.LetMeFree, timer.gazeDur, self)
		end
	end
	
	if IsRaidLeader() or IsRaidOfficer() then
		for i=1,GetNumRaidMembers() do
			if UnitName("raid"..i) == rest then
				SetRaidTarget("raid"..i, 8)
			end
		end
	end
	
	self:Ability("gaze"):DelayedBar(timer.gazeDur, L["bar_gazeCd"], timer.gazeCd, icon.gaze, true, color.gazeCd)
	self:Ability("gaze", rest):Countdown(L["bar_gazeCd"], timer.gazeDur + timer.gazeCd)
end
	function module:CancelAllAction()
		if PlayerFrame.inCombat then AttackTarget() end
		SpellStopCasting()
		ClearTarget()
	end
	function module:LetMeFree()
		self:CancelScheduledEvent("MandokirCancelAllAction")
	end

function module:GazeFade(rest)
	self:RemoveBar(rest..L["bar_gazeDur"])
	
	if rest == UnitName("Player") and self.db.profile.cancelaction then
		self:RemoveWarningSign(icon.gaze)
		self:LetMeFree()
	end
	
	if IsRaidLeader() or IsRaidOfficer() then
		for i=1,GetNumRaidMembers() do
			if UnitName("raid"..i) == rest then
				SetRaidTarget("raid"..i, 0)
			end
		end
	end
end

function module:Whirlwind()
	self:RemoveBar(L["bar_whirlwindCd"])
	
	self:Ability("whirlwind"):Bar(L["bar_whirlwindCast"], timer.whirlwindCast, icon.whirlwind, true, color.whirlwindCast)
	
	self:Ability("whirlwind"):DelayedIntervalBar(timer.whirlwindCast, L["bar_whirlwindCd"], timer.whirlwindCd[1], timer.whirlwindCd[2], icon.whirlwind, true, color.whirlwindCd)
end

function module:WhirlwindAreas()
	-- he gains Whirlwind now and it hits 2.1 s later: drawn until then, not past it
	self:CancelScheduledEvent("MandokirWhirlwindArea")
	self:DrawArea("whirlwind", module.translatedName, whirlwindArea, timer.whirlwindCast + WW_HIT_MARGIN)
	-- and the next one: from 1 s before its window opens until its latest hit
	local from = timer.whirlwindCast + timer.whirlwindCd[1] - 1
	local to = timer.whirlwindCast + timer.whirlwindCd[2] + timer.whirlwindCast + WW_HIT_MARGIN
	self:WhirlwindArea(from, to - from)
end

function module:WhirlwindArea(delay, duration)
	self:CancelScheduledEvent("MandokirWhirlwindArea")
	self:ScheduleEvent("MandokirWhirlwindArea", self.WhirlwindAreaNow, delay, self, duration)
end
function module:WhirlwindAreaNow(duration)
	self:DrawArea("whirlwind", module.translatedName, whirlwindArea, duration)
end

function module:Charge()
	self:RemoveBar(L["bar_chargeCd"])
	self:Ability("charge"):IntervalBar(L["bar_chargeCd"], timer.chargeCd[1], timer.chargeCd[2], icon.charge, true, color.chargeCd)
end

function module:Enrage()
	self:Ability("enrage"):Bar(L["bar_enrage"], timer.enrage, icon.enrage, true, color.enrage)
	self:Ability("enrage"):Countdown(L["bar_enrage"], timer.enrage)
	self:Ability("enrage"):Message(L["msg_enrage"], "Urgent", false, nil, false)
	self:Ability("enrage"):Sound("RaidWarning")
	self:Ability("enrage"):WarningSign(icon.enrage, 0.7)
end

function module:EnrageFade()
	self:RemoveBar(L["bar_enrage"])
	self:Ability("enrage"):Message(L["msg_enrageFade"], "Urgent", false, nil, false)
end

function module:Sunder(rest)
	local sunderPlayer = strsub(rest,0,strfind(rest," ") - 1)
	local sunderQty = tonumber(strsub(rest,strfind(rest," ") + 1,strlen(rest)))
	if not sunderQty then return end

	self:RemoveBar(sunderPlayer.." ".."1"..L["bar_sunder"])
	self:RemoveBar(sunderPlayer.." ".."2"..L["bar_sunder"])
	self:RemoveBar(sunderPlayer.." ".."3"..L["bar_sunder"])
	self:RemoveBar(sunderPlayer.." ".."4"..L["bar_sunder"])
	self:RemoveBar(sunderPlayer.." ".."5"..L["bar_sunder"])
	self:RemoveBar(sunderPlayer.." ".."6"..L["bar_sunder"])
	self:RemoveBar(sunderPlayer.." ".."7"..L["bar_sunder"])
	self:RemoveBar(sunderPlayer.." ".."8"..L["bar_sunder"])
	self:RemoveBar(sunderPlayer.." ".."9"..L["bar_sunder"])
	self:RemoveBar(sunderPlayer.." ".."10"..L["bar_sunder"])

	self:Ability("sunder"):DebuffBar("Sunder Armor", sunderPlayer, sunderPlayer.." "..sunderQty..L["bar_sunder"], timer.sunder, icon.sunder, true, color.sunder)
	
	if sunderPlayer == UnitName("Player") and sunderQty >= 5 then
		self:Ability("sunder"):WarningSign(icon.sunder, 0.7)
		if math.mod(sunderQty, 5) == 0 then -- in large letters at 5 stacks and every 5 more, not at each one
			self:Ability("sunder"):OnYou(sunderQty..L["msg_sunderHigh"], nil, "Personal")
		else
			self:Ability("sunder"):Message(sunderQty..L["msg_sunderHigh"], "Personal", false, nil, false)
		end
	end
end

-- after a /reload in the fight (Reload.lua)
module.raidMarks = { MandokirCancelAllAction = "mine", MandokirLetMeFree = "mine" }
module:KeepOnReload(function(keep)
	fightningMandokir = keep("fightningMandokir", fightningMandokir)
	bossLevel = keep("bossLevel", bossLevel)
end)
