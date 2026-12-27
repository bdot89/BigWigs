local module, L = BigWigs:ModuleDeclaration("C'Thun", "Ahn'Qiraj")
local cthunmap -- was an accidental global

module.revision = 30080
module.enabletrigger = { "Eye of C'Thun", "C'Thun" }
module.recordMobs = module.enabletrigger -- the eye, then the body (Plugins/BossRecords.lua)
module.toggleoptions = {
	"cthuneyebeam",
	"darkglare",
	"smalltentacle",
	"smallclaw",
	-1,
	"gianttimer",
	"gianteyeeyebeam",
	"groundtremor",
	"window",
	"weakened",
	"acid",
	-1,
	"map",
	"stomachhp",
	"proximity",
	"stomachplayers",
	-1,
	"raidicon",
	"bosskill"
}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	cthuneyebeam = "bar message sound sign countdown",
	darkglare = "bar message sound sign countdown",
	smalltentacle = "bar message sound countdown",
	smallclaw = "bar countdown",
	gianttimer = "bar countdown",
	gianteyeeyebeam = "bar message sound sign",
	groundtremor = "bar",
	window = "bar countdown",
	weakened = "bar message sound countdown",
	acid = "message sound sign",
	stomachhp = "bar message sound",
}
module.defaultDB = {
	mapX = 600,
	mapY = -400,
	mapAlpha = 1,
	mapScale = 1,
	autotarget = false,
	window = false,
}

L:RegisterTranslations("enUS", function()
	return {
		cmd = "Cthun",

		map_cmd = "map",
		map_name = "Positions Map",
		map_desc = "Show live cthun positions map",

		cthuneyebeam_cmd = "cthuneyebeam",
		cthuneyebeam_name = "C'Thun's Eye Beam Alert",
		cthuneyebeam_desc = "Warn for C'Thun's Eye Beam",

		darkglare_cmd = "darkglare",
		darkglare_name = "Dark Glare Alert",
		darkglare_desc = "Warn for Dark Glare",

		smalltentacle_cmd = "smalltentacle",
		smalltentacle_name = "Small Eye Tentacles Alert",
		smalltentacle_desc = "Warn for Small Eye Tentacles",

		smallclaw_cmd = "smallclaw",
		smallclaw_name = "Small Claw Alert",
		smallclaw_desc = "Warn for Small Claw Tentacle",

		gianttimer_cmd = "gianttimer",
		gianttimer_name = "Giant Claw/Eye Spawn Alert",
		gianttimer_desc = "Warn for Giant Claw and Giant Eye spawns",

		gianteyeeyebeam_cmd = "gianteyeeyebeam",
		gianteyeeyebeam_name = "Giant Eye's Eye Beam Alert",
		gianteyeeyebeam_desc = "Warn for Giant Eye's Eye Beam",

		groundtremor_cmd = "groundtremor",
		groundtremor_name = "Ground Tremor Alert",
		groundtremor_desc = "Warn for Ground Tremor",

		window_cmd = "window",
		window_name = "Window of Opportunity Alert",
		window_desc = "Warn for best time to push weaken",

		weakened_cmd = "weakened",
		weakened_name = "Weakened Alert",
		weakened_desc = "Warn for Weakened State",

		acid_cmd = "acid",
		acid_name = "Digestive Acid Alert",
		acid_desc = "Warn for High Digestive Acid Stacks",

		stomachhp_cmd = "stomachhp",
		stomachhp_name = "Stomach Tentacle HP",
		stomachhp_desc = "Bars and Warnings for Stomach Tentacles' HP",

		proximity_cmd = "proximity",
		proximity_name = "Proximity Warning Frame",
		proximity_desc = "Show Proximity Warning Frame",

		stomachplayers_cmd = "stomachplayers",
		stomachplayers_name = "Players in Stomach Frame",
		stomachplayers_desc = "Show Players in Stomach Frame",

		raidicon_cmd = "raidicon",
		raidicon_name = "Skull on Eye Beams",
		raidicon_desc = "Put a Skull on Eye Beam targets",


		bar_startRandomBeams = "Start of Random Beams!",

		trigger_cthun_eyeBeam = "Eye of C'Thun begins to cast Eye Beam.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
		bar_eyeBeam = "Eye Beam on ",
		msg_eyeBeamYou = "Eye Beam on you - AWAY FROM OTHERS!",

		--no dark glare trigger
		bar_darkGlareCd = "Next Dark Glare",
		bar_darkGlareCasting = "Casting Dark Glare!",
		bar_darkGlareDur = "Dark Glare!",
		msg_darkGlareCasting = "Dark Glare!",
		msg_darkGlareEndsSoon = "Dark Glare ends in 5 sec",

		trigger_smallEyeTentacles = "Eye Tentacle begins to cast Birth.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
		msg_smallEyeTentaclesSoon = "Small Eye Tentacles in 3 sec",
		bar_smallEyeTentacles = "Small Eye Tentacles",
		bar_smallEyesDead = "/8 Eye Tentacles Dead",

		trigger_smallClaw = "Claw Tentacle begins to cast Birth.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
		bar_smallClaw = "Small Claw Spawn",

		msg_phase2 = "The Eye is dead - Body incoming!",

		trigger_giantClaw = "Giant Claw Tentacle begins to cast Birth.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
		bar_giantClaw = "Giant Claw Spawns",

		trigger_giantEye = "Giant Eye Tentacle begins to cast Birth.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
		bar_giantEye = "Giant Eye Spawns",

		trigger_giantEye_eyeBeam = "Giant Eye Tentacle begins to cast Eye Beam.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
		--bar_eyeBeam = "Eye Beam on ",

		trigger_groundTremor = "afflicted by Ground Tremor.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
		bar_groundTremorDur = "Ground Tremor Stun",

		bar_windowOfOpportunity = "Window of Opportunity",

		--must be a string.find
		trigger_weakened = "is weakened!", --CHAT_MSG_MONSTER_EMOTE
		bar_weakened = "C'Thun is Weakened!",
		msg_weakened = "C'Thun is Weakened!",
		msg_weakenedFade = "Weaken is Over",

		trigger_digestiveAcid = "You are afflicted by Digestive Acid %((.+)%).", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		msg_digestiveAcid = " Acid Stacks - Consider getting out of the Stomach",

		hpBar_firstTentacle = "First Tentacle",
		hpBar_secondTentacle = "Second Tentacle",
		msg_firstTentacleDead = "First Tentacle Dead",

		frameHeader_playersInStomach = "Players in Stomach",
	}
end)


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Cthun",
	
	cthuneyebeam_cmd = "cthuneyebeam",
    cthuneyebeam_name = "克苏恩的眼棱警报",
    cthuneyebeam_desc = "克苏恩的眼棱出现时进行警告",
	
	darkglare_cmd = "darkglare",
    darkglare_name = "黑暗闪耀警报",
    darkglare_desc = "黑暗闪耀出现时进行警告",
	
	smalltentacle_cmd = "smalltentacle",
    smalltentacle_name = "小眼触须警报",
    smalltentacle_desc = "小眼触须出现时进行警告",
	
	smallclaw_cmd = "smallclaw",
    smallclaw_name = "小爪子警报",
    smallclaw_desc = "小爪触须出现时进行警告",
	
	gianttimer_cmd = "gianttimer",
    gianttimer_name = "巨型利爪触须/眼睛刷新警报",
    gianttimer_desc = "巨型利爪触须和巨眼触须刷新时进行警告",
	
	gianteyeeyebeam_cmd = "gianteyeeyebeam",
    gianteyeeyebeam_name = "巨眼眼棱警报",
    gianteyeeyebeam_desc = "巨眼眼棱出现时进行警告",
	
	groundtremor_cmd = "groundtremor",
    groundtremor_name = "大地震颤警报",
    groundtremor_desc = "大地震颤出现时进行警告",
	
	window_cmd = "window",
    window_name = "机会窗口警报",
    window_desc = "提示最佳削弱时机",
	
	weakened_cmd = "weakened",
    weakened_name = "虚弱状态警报",
    weakened_desc = "虚弱状态出现时进行警告",
	
	acid_cmd = "acid",
    acid_name = "消化酸液警报",
    acid_desc = "消化酸层数过高时进行警告",
	
	stomachhp_cmd = "stomachhp",
    stomachhp_name = "胃部触须血量",
    stomachhp_desc = "显示胃部触须的血量条和警告",
	
	proximity_cmd = "proximity",
    proximity_name = "距离警告框",
    proximity_desc = "显示距离警告框",
	
	stomachplayers_cmd = "stomachplayers",
    stomachplayers_name = "胃部玩家框体",
    stomachplayers_desc = "显示胃部的玩家框体",
	
	raidicon_cmd = "raidicon",
    raidicon_name = "在眼棱目标上标记骷髅",
    raidicon_desc = "在眼棱目标上标记骷髅",
	
	
    bar_startRandomBeams = "随机眼棱开始！",

	trigger_cthun_eyeBeam = "克苏恩之眼开始施放眼棱。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
    bar_eyeBeam = "眼棱即将攻击 ",
    msg_eyeBeamYou = "眼棱在你身上，远离人群！",
	
	--no dark glare trigger
    bar_darkGlareCd = "下一次黑暗闪耀（红光）",
    bar_darkGlareCasting = "正在施放黑暗闪耀！",
    bar_darkGlareDur = "黑暗闪耀！",
    msg_darkGlareCasting = "黑暗闪耀！",
    msg_darkGlareEndsSoon = "黑暗闪耀将在5秒内结束",
	
	trigger_smallEyeTentacles = "眼球触须开始施放出生。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    msg_smallEyeTentaclesSoon = "小眼触须将在3秒内出现",
	bar_smallEyeTentacles = "小眼触须",
	bar_smallEyesDead = "/8 小眼触须已死",
	
	trigger_smallClaw = "利爪触须开始施放出生。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    bar_smallClaw = "小爪刷新",

    msg_phase2 = "眼睛已死 - 本体即将出现！",
	
	trigger_giantClaw = "巨型利爪触须开始施放出生。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    bar_giantClaw = "巨型利爪触须刷新",
	
	trigger_giantEye = "巨眼触须开始施放出生。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
    bar_giantEye = "巨眼触须刷新",
	
	trigger_giantEye_eyeBeam = "巨眼触须开始施放眼棱。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	--bar_eyeBeam = "Eye Beam on ",
	
	trigger_groundTremor = "受到了大地震颤效果的影响。", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
    bar_groundTremorDur = "大地震颤昏迷",
	
    bar_windowOfOpportunity = "机会窗口",
	
		--must be a string.find
	trigger_weakened = "被削弱了！", --CHAT_MSG_MONSTER_EMOTE
    bar_weakened = "虚弱时间，全力输出！",
    msg_weakened = "克苏恩虚弱了！",
    msg_weakenedFade = "虚弱结束",
	
	trigger_digestiveAcid = "你受到了消化酸液效果的影响%（(.+)%）。", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    msg_digestiveAcid = " 消化酸层数过高 - 考虑离开胃部",
	
    hpBar_firstTentacle = "第一个触须",
    hpBar_secondTentacle = "第二个触须",
    msg_firstTentacleDead = "第一个触须已死",
	
    frameHeader_playersInStomach = "胃部玩家",
} end )
local timer = {
	p1_startRandomBeams = 8,
	eyeBeamCast = 2,

	darkGlareFirstCd = 45,
	darkGlareCd = 87,
	darkGlareCasting = 3,
	darkGlareDur = 39,

	p1_smallEyeTentaclesFirstCd = 45,
	p1_smallEyeTentaclesCd = 45,

	smallClaw = 8,


	p2_smallEyeTentaclesFirstCd = 42,
	p2_smallEyeTentaclesCd = 30,
	p2_smallEyeTentaclesAfterWeakenCd = 38,

	giantClawFirstCd = 12,
	giantClawCd = 30,
	giantClawAfterWeakenCd = 8,

	giantEyeCd = 30,

	p2_timeBetweenGiantSpawn = 30,

	groundTremor = 2,

	weakenedDur = 45,
}
local icon = {
	eyeBeam = "spell_shadow_lifedrain02",
	darkGlare = "Inv_misc_ahnqirajtrinket_04",
	smallEyeTentacles = "spell_shadow_siphonmana",
	smallClaw = "spell_nature_thorns",

	giantClaw = "spell_nature_thorns",
	giantEye = "inv_misc_eye_01",

	groundTremor = "spell_nature_earthquake",

	window = "inv_misc_pocketwatch_01",
	weakened = "spell_shadow_deadofnight",

	digestiveAcid = "ability_creature_disease_02",

	stomachTentacle = "inv_misc_ahnqirajtrinket_05",
}
local color = {
	startRandomBeams = "Cyan",
	eyeBeam = "Green",

	darkGlareCd = "Orange",
	darkGlareCast = "Red",
	darkGlareDur = "Red",

	smallEyeTentacles = "Blue",
	smallEyesDead = "Yellow",
	smallClaw = "Black",

	giantClaw = "Black",
	giantEye = "Cyan",

	groundTremor = "Yellow",

	window = "White",
	weakened = "White",

	stomachTentacle = "Magenta",
}
local syncName = {
	eyeBeam = "CThunEyeBeam" .. module.revision,

	smallEyeTentacles = "CThunSmallEyeTentaclesSpawn" .. module.revision,
	allSmallEyeTentaclesDead = "CThunAllSmallEyeTentaclesDead" .. module.revision,

	smallClaw = "CThunSmallClawTentacleSpawn" .. module.revision,

	phase2 = "CThunP2Start" .. module.revision,

	giantClaw = "CThunGiantClaw" .. module.revision,
	giantEye = "CThunGiantEye" .. module.revision,

	groundTremor = "CThunGroundTremor" .. module.revision,

	window = "CThunWindow" .. module.revision,

	weakened = "CThunWeakened" .. module.revision,
	weakenedOver = "CThunWeakenedOver2" .. module.revision,

	firstStomachTentacleDead = "CThunFleshTentacleDead2" .. module.revision,
}

module.proximityYards = 11.11
module.proximitySilent = false

local doCheckForWipe = false
local phase = "phase1"
local eyeTarget = nil
local lastEyeTarget = nil

local firstStomachTentacleDead = nil
local secondTentacleLowWarn = nil
local firstTentacleHP = 100
local secondTentacleHP = 100

local smallEyeDead = 0
local smallEyeDeadCounter = 8

local lastspawn = 0

function module:OnRegister()
	self:RegisterEvent("MINIMAP_ZONE_CHANGED")
end

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug

	self:RegisterEvent("CHAT_MSG_MONSTER_EMOTE") --trigger_weakened

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_cthun_eyeBeam, trigger_giantEye_eyeBeam

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Event") --trigger_smallEyeTentacles, trigger_smallClaw, trigger_giantClaw, trigger_giantEye

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_groundTremor, trigger_digestiveAcid
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_groundTremor
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_groundTremor


	self:ThrottleSync(1, syncName.eyeBeam)

	self:ThrottleSync(10, syncName.smallEyeTentacles)
	self:ThrottleSync(10, syncName.allSmallEyeTentaclesDead)

	self:ThrottleSync(5, syncName.smallClaw)

	self:ThrottleSync(10, syncName.phase2)

	self:ThrottleSync(10, syncName.giantClaw)
	self:ThrottleSync(10, syncName.giantEye)

	self:ThrottleSync(3, syncName.groundTremor)

	self:ThrottleSync(3, syncName.window)

	self:ThrottleSync(10, syncName.weakened)
	self:ThrottleSync(10, syncName.weakenedOver)

	self:ThrottleSync(2, syncName.firstStomachTentacleDead)

	self:SetupMap()
end

function module:HideMap()
	if cthunmap then cthunmap:Hide() end
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
end

function module:OnEngage()
	if self.core:IsModuleActive("Qiraji Mindslayer", "Ahn'Qiraj") then
		self.core:DisableModule("Qiraji Mindslayer", "Ahn'Qiraj")
	end

	doCheckForWipe = false
	phase = "phase1"
	eyeTarget = nil
	lastEyeTarget = nil

	firstStomachTentacleDead = nil
	secondTentacleLowWarn = nil
	firstTentacleHP = 100
	secondTentacleHP = 100

	smallEyeDead = 0
	smallEyeDeadCounter = 8

	lastspawn = 0

	if self.db.profile.map then
		if not cthunmap then
			self:SetupMap()
		end
		if cthunmap then
			cthunmap:Show()
		end
	end

	if self.db.profile.cthuneyebeam then
		self:Ability("cthuneyebeam"):Bar(L["bar_startRandomBeams"], timer.p1_startRandomBeams, icon.giantEye, true, color.startRandomBeams)
		self:Ability("cthuneyebeam"):Countdown(L["bar_startRandomBeams"], timer.p1_startRandomBeams)
	end

	if self.db.profile.darkglare then
		self:Ability("darkglare"):Bar(L["bar_darkGlareCd"], timer.darkGlareFirstCd, icon.darkGlare, true, color.darkGlareCd)
		self:Ability("darkglare"):Countdown(L["bar_darkGlareCd"], timer.darkGlareFirstCd)
		self:ScheduleEvent("CthunDarkGlare", self.DarkGlare, timer.darkGlareFirstCd, self)
	end

	if self.db.profile.smalltentacle then
		self:Ability("smalltentacle"):Bar(L["bar_smallEyeTentacles"], timer.p1_smallEyeTentaclesFirstCd, icon.smallEyeTentacles, true, color.smallEyeTentacles)
		self:Ability("smalltentacle"):Countdown(L["bar_smallEyeTentacles"], timer.p1_smallEyeTentaclesFirstCd)

		self:Ability("smalltentacle"):DelayedMessage(timer.p1_smallEyeTentaclesFirstCd - 3, L["msg_smallEyeTentaclesSoon"], "Urgent", false, nil, false)
		self:Ability("smalltentacle"):DelayedSound(timer.p1_smallEyeTentaclesFirstCd - 3, "Alert")
	end

	if self.db.profile.smallclaw then
		self:Ability("smallclaw"):Bar(L["bar_smallClaw"], timer.smallClaw, icon.smallClaw, true, color.smallClaw)
		self:Ability("smallclaw"):Countdown(L["bar_smallClaw"], timer.smallClaw)
	end

	if self.db.profile.proximity then
		self:Proximity()
	end

end

function module:OnDisengage()
	cthunmap:Hide()

	self:TriggerEvent("BigWigs_StopDebuffTrack", self:ToString())
	self:RemoveProximity()

	self:CancelScheduledEvent("CthunP1Claw")
	self:CancelScheduledEvent("CthunDarkGlare")
	self:CancelScheduledEvent("CThunDelayedEyeBeamCheck")
	self:CancelWatchCreature("stomach")
end

function module:MINIMAP_ZONE_CHANGED(msg)
	--The Scarab Wall when you release, then Gates of Ahn'Qiraj as you run back, then Ahn'Qiraj when you zone in
	if (self.core:InZone("The Scarab Wall", GetMinimapZoneText()) or self.core:InZone("Gates of Ahn'Qiraj", GetMinimapZoneText())) and self.core:IsModuleActive(module.translatedName) then
		self:TriggerEvent("BigWigs_RebootModule", module.translatedName)
		self:ResetModule()
		DEFAULT_CHAT_FRAME:AddMessage("|cff7fff7f   [BigWigs]|r - Auto-Rebooting Module: " .. module.translatedName)
	end
end

function module:ResetModule()
	doCheckForWipe = false
	phase = "phase1"
	eyeTarget = nil

	firstStomachTentacleDead = nil
	secondTentacleLowWarn = nil
	firstTentacleHP = 100
	secondTentacleHP = 100

	smallEyeDead = 0
	smallEyeDeadCounter = 8

	lastspawn = 0

	self:TriggerEvent("BigWigs_StopDebuffTrack", self:ToString())
	self:RemoveProximity()

	self:CancelScheduledEvent("CthunP1Claw")
	self:CancelScheduledEvent("CthunDarkGlare")
	self:CancelScheduledEvent("CThunDelayedEyeBeamCheck")
	self:CancelWatchCreature("stomach")
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)

	if (BigWigs:IsMobDeath(msg, "Eye of C'Thun")) then
		self:Sync(syncName.phase2)

	elseif (BigWigs:IsMobDeath(msg, "Giant Claw Tentacle")) then
		self:Sync(syncName.window)

	elseif (BigWigs:IsMobDeath(msg, "Giant Eye Tentacle")) then
		self:Sync(syncName.window)

	elseif (BigWigs:IsMobDeath(msg, "Flesh Tentacle")) and not firstStomachTentacleDead then
		self:Sync(syncName.firstStomachTentacleDead)

	elseif (BigWigs:IsMobDeath(msg, "Eye Tentacle")) then
		smallEyeDead = smallEyeDead + 1
		smallEyeDeadCounter = 8 - smallEyeDead
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_smallEyesDead"], smallEyeDeadCounter)
		if smallEyeDead >= 8 then
			self:Sync(syncName.allSmallEyeTentaclesDead)
		end
	end
end

function module:CheckForWipe(event)
	if doCheckForWipe then
		BigWigs:CheckForWipe(self)
	end
end

function module:CHAT_MSG_MONSTER_EMOTE(msg)
	if string.find(msg, L["trigger_weakened"]) then
		self:Sync(syncName.weakened)
	end
end

function module:Event(msg)
	if msg == L["trigger_cthun_eyeBeam"] then
		module:SendEngageSync()
		self:Sync(syncName.eyeBeam)

	elseif msg == L["trigger_smallEyeTentacles"] then
		self:Sync(syncName.smallEyeTentacles)

	elseif msg == L["trigger_smallClaw"] then
		self:Sync(syncName.smallClaw)

	elseif msg == L["trigger_giantClaw"] then
		self:Sync(syncName.giantClaw)

	elseif msg == L["trigger_giantEye"] then
		self:Sync(syncName.giantEye)


	elseif msg == L["trigger_giantEye_eyeBeam"] then
		self:Sync(syncName.eyeBeam)

	elseif string.find(msg, L["trigger_groundTremor"]) then
		self:Sync(syncName.groundTremor)

	elseif string.find(msg, L["trigger_digestiveAcid"]) and self.db.profile.acid then
		local _, _, acidQty, _ = string.find(msg, L["trigger_digestiveAcid"])
		if tonumber(acidQty) >= 5 then
			self:DigestiveAcid(acidQty)
		end
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.eyeBeam then
		self:EyeBeam()

	elseif sync == syncName.smallEyeTentacles and self.db.profile.smalltentacle then
		self:SmallEyeTentacles()
	elseif sync == syncName.allSmallEyeTentaclesDead and self.db.profile.smalltentacle then
		self:AllSmallEyeTentaclesDead()

	elseif sync == syncName.smallClaw and self.db.profile.smallclaw then
		self:SmallClaw()

	elseif sync == syncName.phase2 then
		self:Phase2()

	elseif sync == syncName.giantClaw then
		self:GiantClaw()

	elseif sync == syncName.giantEye then
		self:GiantEye()

	elseif sync == syncName.groundTremor and self.db.profile.groundtremor then
		self:GroundTremor()

	elseif sync == syncName.window and self.db.profile.window then
		self:Window()

	elseif sync == syncName.weakened then
		self:Weakened()
	elseif sync == syncName.weakenedOver then
		self:WeakenedOver()

	elseif sync == syncName.firstStomachTentacleDead and self.db.profile.stomachhp then
		self:FleshTentacleDead()

	end
end

function module:EyeBeam()
	self:ScheduleEvent("CThunDelayedEyeBeamCheck", self.DelayedEyeBeamCheck, 0.2, self) -- has to be done delayed since the target change is delayed
end

function module:DelayedEyeBeamCheck()
	local name = "Unknown"
	self:CheckTarget()

	if eyeTarget then
		name = eyeTarget

		if self.db.profile.raidicon and name ~= lastEyeTarget then
			self:RestorePreviousRaidTargetForPlayer(lastEyeTarget)
			lastEyeTarget = name
			self:SetRaidTargetForPlayer(name, 8)
		end

		if name == UnitName("player") then
			if (phase == "phase1" and self.db.profile.cthuneyebeam) or (phase == "phase2" and self.db.profile.gianteyeeyebeam) then
				self:Ability("cthuneyebeam+gianteyeeyebeam"):Say("runaway"):OnYou(L["msg_eyeBeamYou"], nil, "Important", true)
				self:Ability("cthuneyebeam+gianteyeeyebeam"):WarningSign(icon.eyeBeam, 2 - 0.1)
				BigWigs:SendChat("Eye Beam On Me !", "SAY")
			end
		else
			for i = 1, GetNumRaidMembers(), 1 do
				if name == UnitName('Raid' .. i) and BigWigs:CheckInteractDistance("Raid" .. i, 3) then
					if (phase == "phase1" and self.db.profile.cthuneyebeam) or (phase == "phase2" and self.db.profile.gianteyeeyebeam) then
						self:Ability("cthuneyebeam+gianteyeeyebeam"):Message("Eye Beam on " .. name .. " ! Move away !", "Important", false, nil, false)
					end
				end
			end
		end
	end

	if (phase == "phase1" and self.db.profile.cthuneyebeam) or (phase == "phase2" and self.db.profile.gianteyeeyebeam) then
		self:Ability("cthuneyebeam+gianteyeeyebeam"):Bar(L["bar_eyeBeam"] .. name, timer.eyeBeamCast - 0.1, icon.giantEye, true, color.eyeBeam)
	end
end
function module:CheckTarget()
	local newtarget = nil
	local enemy = "Eye of C'Thun"

	if phase == "phase2" then
		enemy = "Giant Eye Tentacle"
	end
	if BigWigs:IsMob(UnitName("Target"), enemy) then
		newtarget = UnitName("TargetTarget")
	else
		for i = 1, GetNumRaidMembers() do
			if BigWigs:IsMob(UnitName("Raid" .. i .. "Target"), enemy) then
				newtarget = UnitName("Raid" .. i .. "TargetTarget")
				break
			end
		end
	end
	-- nil when nobody targets the eye: "Unknown", not the previous target
	eyeTarget = newtarget
end

function module:DarkGlare()
	self:RestorePreviousRaidTargetForPlayer(lastEyeTarget)
	lastEyeTarget = nil

	self:Ability("darkglare"):Bar(L["bar_darkGlareCasting"], timer.darkGlareCasting, icon.darkGlare, true, color.darkGlareCast)
	self:Ability("darkglare"):WarningSign(icon.darkGlare, timer.darkGlareCasting)
	self:Ability("darkglare"):Say("runaway"):Message(L["msg_darkGlareCasting"], "Urgent", false, nil, false)
	self:Ability("darkglare"):Say("runaway"):Sound("RunAway")

	self:Ability("darkglare"):DelayedBar(timer.darkGlareCasting, L["bar_darkGlareDur"], timer.darkGlareDur, icon.darkGlare, true, color.darkGlareDur)
	self:Ability("darkglare"):Say("runaway"):DelayedMessage(timer.darkGlareCasting + timer.darkGlareDur - 5, L["msg_darkGlareEndsSoon"], "Urgent", false, nil, false)
	self:Ability("darkglare"):DelayedBar(timer.darkGlareCasting + timer.darkGlareDur, L["bar_darkGlareCd"], timer.darkGlareCd - timer.darkGlareCasting - timer.darkGlareDur, icon.darkGlare, true, color.darkGlareCd)

	self:ScheduleEvent("CthunDarkGlare", self.DarkGlare, timer.darkGlareCd, self)
end

function module:SmallEyeTentacles()
	self:CancelDelayedMessage(L["msg_smallEyeTentaclesSoon"])
	self:CancelDelayedSound("Alert")

	self:Ability("smalltentacle"):StartBar("BigWigs_StartCounterBar", L["bar_smallEyesDead"], 8, "Interface\\Icons\\" .. icon.smallEyeTentacles, true, color.smallEyesDead)
	self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_smallEyesDead"], (8 - 0.1))

	smallEyeDead = 0
	smallEyeDeadCounter = 8

	if phase == "phase1" then
		self:Ability("smalltentacle"):Bar(L["bar_smallEyeTentacles"], timer.p1_smallEyeTentaclesCd, icon.smallEyeTentacles, true, color.smallEyeTentacles)
		self:Ability("smalltentacle"):Countdown(L["bar_smallEyeTentacles"], timer.p1_smallEyeTentaclesCd)

		self:Ability("smalltentacle"):DelayedMessage(timer.p1_smallEyeTentaclesCd - 3, L["msg_smallEyeTentaclesSoon"], "Urgent", false, nil, false)
		self:Ability("smalltentacle"):DelayedSound(timer.p1_smallEyeTentaclesCd - 3, "Alert")

	elseif phase == "phase2" then
		self:Ability("smalltentacle"):Bar(L["bar_smallEyeTentacles"], timer.p2_smallEyeTentaclesCd, icon.smallEyeTentacles, true, color.smallEyeTentacles)
		self:Ability("smalltentacle"):Countdown(L["bar_smallEyeTentacles"], timer.p2_smallEyeTentaclesCd)

		self:Ability("smalltentacle"):DelayedMessage(timer.p2_smallEyeTentaclesCd - 3, L["msg_smallEyeTentaclesSoon"], "Urgent", false, nil, false)
		self:Ability("smalltentacle"):DelayedSound(timer.p2_smallEyeTentaclesCd - 3, "Alert")
	end
end

function module:AllSmallEyeTentaclesDead()
	smallEyeDead = 0
	smallEyeDeadCounter = 8
	self:TriggerEvent("BigWigs_StopCounterBar", self, L["bar_smallEyesDead"])
end

function module:SmallClaw()
	self:Ability("smallclaw"):Bar(L["bar_smallClaw"], timer.smallClaw, icon.smallClaw, true, color.smallClaw)
	self:Ability("smallclaw"):Countdown(L["bar_smallClaw"], timer.smallClaw)
end

function module:Phase2()
	phase = "phase2"

	-- the Eye is dead: the last phase 1 Eye Beam target gets their own mark back
	self:RestorePreviousRaidTargetForPlayer(lastEyeTarget)
	lastEyeTarget = nil

	doCheckForWipe = false -- disable wipe check since we get out of combat, enable it later again

	self:Message(L["msg_phase2"], "Positive", false, nil, false) -- no ability: it has no option

	-- cancel C'thun map
	self:ScheduleEvent("hideCthunMap", self.HideMap, 8, self)

	-- cancel dark glare
	self:CancelScheduledEvent("CthunDarkGlare")
	self:CancelDelayedBar(L["bar_darkGlareCd"])
	self:CancelDelayedBar(L["bar_darkGlareDur"])
	self:RemoveBar(L["bar_darkGlareCasting"])
	self:RemoveBar(L["bar_darkGlareCd"])
	self:RemoveBar(L["bar_darkGlareDur"])
	self:CancelDelayedMessage(L["msg_darkGlareEndsSoon"])
	self:RemoveWarningSign(icon.darkGlare)

	-- cancel small eye tentacles
	self:CancelDelayedMessage(L["msg_smallEyeTentaclesSoon"])
	self:CancelDelayedSound("Alert")
	self:RemoveBar(L["bar_smallEyeTentacles"])

	-- cancel small claw tentacle
	self:RemoveBar(L["bar_smallClaw"])

	if self.db.profile.smalltentacle then
		self:Ability("smalltentacle"):DelayedMessage(timer.p2_smallEyeTentaclesFirstCd - 3, L["msg_smallEyeTentaclesSoon"], "Urgent", false, nil, false)
		self:Ability("smalltentacle"):DelayedSound(timer.p2_smallEyeTentaclesFirstCd - 3, "Alert")
		self:Ability("smalltentacle"):Bar(L["bar_smallEyeTentacles"], timer.p2_smallEyeTentaclesFirstCd, icon.smallEyeTentacles, true, color.smallEyeTentacles)
		self:Ability("smalltentacle"):Countdown(L["bar_smallEyeTentacles"], timer.p2_smallEyeTentaclesFirstCd)
	end

	if self.db.profile.gianttimer then
		self:Ability("gianttimer"):Bar(L["bar_giantClaw"], timer.giantClawFirstCd, icon.giantClaw, true, color.giantClaw)
		self:Ability("gianttimer"):Countdown(L["bar_giantClaw"], timer.giantClawFirstCd)
	end

	if self.db.profile.stomachhp then
		firstStomachTentacleDead = nil
		secondTentacleLowWarn = nil
		firstTentacleHP = 100
		secondTentacleHP = 100

		self:Ability("stomachhp"):StartBar("BigWigs_StartHPBar", L["hpBar_firstTentacle"], 100, "Interface\\Icons\\" .. icon.stomachTentacle, true, color.stomachTentacle)
		self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_firstTentacle"], 0)
		self:Ability("stomachhp"):StartBar("BigWigs_StartHPBar", L["hpBar_secondTentacle"], 100, "Interface\\Icons\\" .. icon.stomachTentacle, true, color.stomachTentacle)
		self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_secondTentacle"], 0)

		self:WatchCreature("stomach", "Flesh Tentacle", { health = "TentacleHealth", many = true })
	end

	if self.db.profile.stomachplayers then
		self:TriggerEvent("BigWigs_StartDebuffTrack", self:ToString(), "Interface\\Icons\\Ability_Creature_Disease_02", L["frameHeader_playersInStomach"])
	end
end

function module:GiantClaw()
	lastspawn = GetTime()

	doCheckForWipe = true

	if self.db.profile.gianttimer then
		self:Ability("gianttimer"):Bar(L["bar_giantEye"], timer.giantEyeCd, icon.giantEye, true, color.giantEye)
		self:Ability("gianttimer"):Countdown(L["bar_giantEye"], timer.giantEyeCd)
	end
end

function module:GiantEye()
	lastspawn = GetTime()

	if self.db.profile.gianttimer then
		self:Ability("gianttimer"):Bar(L["bar_giantClaw"], timer.giantClawCd, icon.giantClaw, true, color.giantClaw)
		self:Ability("gianttimer"):Countdown(L["bar_giantClaw"], timer.giantClawCd)
	end
end

function module:GroundTremor()
	self:Ability("groundtremor"):Bar(L["bar_groundTremorDur"], timer.groundTremor, icon.groundTremor, true, color.groundTremor)
end

function module:Window()
	local window = (lastspawn + timer.p2_timeBetweenGiantSpawn - 2) - GetTime()
	if window > 0 then
		self:Ability("window"):Bar(L["bar_windowOfOpportunity"], window, icon.window, true, color.window)
		self:Ability("window"):Countdown(L["bar_windowOfOpportunity"], window)
	end
end

function module:Weakened()
	firstStomachTentacleDead = nil
	secondTentacleLowWarn = nil
	firstTentacleHP = 100
	secondTentacleHP = 100
	self:TriggerEvent("BigWigs_StopHPBar", self, L["hpBar_firstTentacle"])
	self:TriggerEvent("BigWigs_StopHPBar", self, L["hpBar_secondTentacle"])

	self:CancelDelayedMessage(L["msg_smallEyeTentaclesSoon"])
	self:CancelDelayedSound("Alert")
	self:RemoveBar(L["bar_smallEyeTentacles"])

	self:RemoveBar(L["bar_giantEye"])
	self:RemoveBar(L["bar_giantClaw"])

	if self.db.profile.weakened then
		self:Ability("weakened"):Message(L["msg_weakened"], "Positive", false, nil, false)
		self:Ability("weakened"):Sound("Murloc")
		self:Ability("weakened"):Bar(L["bar_weakened"], timer.weakenedDur, icon.weakened, true, color.weakened)
		self:Ability("weakened"):Countdown(L["bar_weakened"], timer.weakenedDur)
	end

	self:DelayedSync(timer.weakenedDur, syncName.weakenedOver)
end

function module:WeakenedOver()
	self:CancelDelayedSync(syncName.weakenedOver)
	self:RemoveBar(L["bar_weakened"])

	if self.db.profile.weakened then
		self:Ability("weakened"):Message(L["msg_weakenedFade"], "Important", false, nil, false)
	end

	if self.db.profile.smalltentacle then
		self:Ability("smalltentacle"):Bar(L["bar_smallEyeTentacles"], timer.p2_smallEyeTentaclesAfterWeakenCd, icon.smallEyeTentacles, true, color.smallEyeTentacles)
		self:Ability("smalltentacle"):Countdown(L["bar_smallEyeTentacles"], timer.p2_smallEyeTentaclesAfterWeakenCd)
		self:Ability("smalltentacle"):DelayedMessage(timer.p2_smallEyeTentaclesAfterWeakenCd - 3, L["msg_smallEyeTentaclesSoon"], "Urgent", false, nil, false)
		self:Ability("smalltentacle"):DelayedSound(timer.p2_smallEyeTentaclesAfterWeakenCd - 3, "Alert")
	end

	if self.db.profile.gianttimer then
		self:Ability("gianttimer"):Bar(L["bar_giantClaw"], timer.giantClawAfterWeakenCd, icon.giantClaw, true, color.giantClaw)
		self:Ability("gianttimer"):Countdown(L["bar_giantClaw"], timer.giantClawAfterWeakenCd)
	end

	if self.db.profile.stomachhp then
		firstStomachTentacleDead = nil
		secondTentacleLowWarn = nil
		firstTentacleHP = 100
		secondTentacleHP = 100

		self:Ability("stomachhp"):StartBar("BigWigs_StartHPBar", L["hpBar_firstTentacle"], 100, "Interface\\Icons\\" .. icon.stomachTentacle, true, color.stomachTentacle)
		self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_firstTentacle"], 0)
		self:Ability("stomachhp"):StartBar("BigWigs_StartHPBar", L["hpBar_secondTentacle"], 100, "Interface\\Icons\\" .. icon.stomachTentacle, true, color.stomachTentacle)
		self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_secondTentacle"], 0)
	end
end

function module:DigestiveAcid(rest)
	-- (`rest`: the stacks, never who has them: it is always this player)
	if math.mod(tonumber(rest), 5) == 0 then -- in large letters at 5 stacks and every 5 more, not at each one
		self:Ability("acid"):OnYou(rest .. L["msg_digestiveAcid"], nil, "Personal")
	else
		self:Ability("acid"):Message(rest .. L["msg_digestiveAcid"], "Personal", false, nil, false)
	end
	self:Ability("acid"):WarningSign(icon.digestiveAcid, 0.7)
end

function module:FleshTentacleDead()
	if not firstStomachTentacleDead then
		firstStomachTentacleDead = true
		secondTentacleLowWarn = nil

		self:Ability("stomachhp"):Message(L["msg_firstTentacleDead"], "Important", false, nil, false)

		firstTentacleHP = 1
		secondTentacleHP = 100
		self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_firstTentacle"], 100 - firstTentacleHP)
		self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_secondTentacle"], 100 - secondTentacleHP)

		-- the other one may be hurt already: its own health, without waiting for it to change
		local other = self:WatchedCreature("stomach")
		if other then self:TentacleHealth(other) end
	end
end

function module:TentacleHealth(tentacle)
	if tentacle.dead then return end
	local health = math.floor(tentacle.percent)

	if secondTentacleLowWarn == true and health > 20 then
		secondTentacleLowWarn = nil
		firstTentacleHP = 1
		secondTentacleHP = 100
		self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_firstTentacle"], 100 - firstTentacleHP)
		self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_secondTentacle"], 100 - secondTentacleHP)
	end

	if not firstStomachTentacleDead then
		if health < firstTentacleHP then
			firstTentacleHP = health
			self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_firstTentacle"], 100 - firstTentacleHP)
			self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_secondTentacle"], 100 - secondTentacleHP)
		elseif health > firstTentacleHP and health < secondTentacleHP then
			secondTentacleHP = health
			self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_firstTentacle"], 100 - firstTentacleHP)
			self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_secondTentacle"], 100 - secondTentacleHP)
		end
	elseif firstStomachTentacleDead then
		firstTentacleHP = 1
		if health < secondTentacleHP then
			secondTentacleHP = health
			self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_firstTentacle"], 100 - firstTentacleHP)
			self:TriggerEvent("BigWigs_SetHPBar", self, L["hpBar_secondTentacle"], 100 - secondTentacleHP)
		end
		if secondTentacleHP <= 20 and not secondTentacleLowWarn then
			self:Ability("stomachhp"):Message("Second Tentacle at " .. secondTentacleHP .. "% HP")
			secondTentacleLowWarn = true
		end
	end
end


-----------------------
-- Utility Functions --
-----------------------

function GetCthunCoords(unit)
	local posX, posY = GetPlayerMapPosition(unit)
	posX = (18.25 * posX - 5.55) * cthunmap.map:GetWidth()
	posY = (-12.1666666667 * posY + 5.5) * cthunmap.map:GetHeight()
	return posX, posY
end

local MAP_UPDATE = 0.1 -- seconds between two updates of the map
function UpdateCthunMap()
	if not cthunmap.map then
		return
	end
	cthunmap.wait = cthunmap.wait - arg1
	if cthunmap.wait > 0 then
		return
	end
	cthunmap.wait = MAP_UPDATE
	local tooltipText = ""
	local tooltipAnchor
	for i = 1, 40 do
		local coordX, coordY = GetCthunCoords("raid" .. i)
		if coordX == 0 and coordY == 0 then
			cthunmap.map.unit[i]:Hide()
		else
			cthunmap.map.unit[i]:Show()
			cthunmap.map.unit[i]:SetPoint("CENTER", cthunmap.map, "TOPLEFT", coordX, coordY)
			CthunMapUnitIcon(i)
			if MouseIsOver(cthunmap.map.unit[i]) and GetRaidRosterInfo(i) ~= UnitName("player") then
				if GetRaidTargetIndex("raid" .. i) then
					tooltipText = tooltipText .. GetRaidRosterInfo(i) .. SpellstatusV2IndexToIcon[GetRaidTargetIndex("raid" .. i)] .. "\n"
				else
					tooltipText = tooltipText .. GetRaidRosterInfo(i) .. "\n"
				end
				tooltipAnchor = cthunmap.map.unit[i]
			end
		end
	end
	if tooltipText ~= "" then
		cthunmap.tooltip:Show()
		cthunmap.tooltip:SetOwner(tooltipAnchor, "ANCHOR_RIGHT");
		cthunmap.tooltip:SetText(tooltipText)
	else
		cthunmap.tooltip:Hide()
	end
end

function CthunMapUnitIcon(i)
	local size, texture = 16, "Interface\\WorldMap\\WorldMapPartyIcon"
	if GetRaidRosterInfo(i) == UnitName("player") then
		size = 32
		if BigWigsProximity:PlayerCanChain() then
			texture = "Interface\\Addons\\BigWigs\\Textures\\PlayerMapIconRed"
		else
			texture = "Interface\\Addons\\BigWigs\\Textures\\PlayerMapIconGreen"
		end
	end
	local unit = cthunmap.map.unit[i]
	if unit.size ~= size then
		unit.size = size
		unit:SetWidth(size)
		unit:SetHeight(size)
	end
	if unit.icon ~= texture then
		unit.icon = texture
		unit.texture:SetTexture(texture)
	end
end

function module:SetupMap()
	if cthunmap then
		return
	end
	cthunmap = CreateFrame("Frame", "BigWigsCThunMap", UIParent)
	cthunmap:SetWidth(200)
	cthunmap:SetHeight(32)

	cthunmap:SetBackdrop({
		-- bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", tile = true, tileSize = 16,
		edgeFile = "Interface\\Addons\\BigWigs\\Textures\\otravi-semi-full-border", edgeSize = 32,
		--edgeFile = "", edgeSize = 32,
		insets = { left = 1, right = 1, top = 20, bottom = 1 },
	})
	cthunmap:SetBackdropBorderColor(1.0, 1.0, 1.0)
	cthunmap:SetBackdropColor(24 / 255, 24 / 255, 24 / 255)
	cthunmap:ClearAllPoints()
	cthunmap:SetPoint("TOPLEFT", nil, "TOPLEFT", self.db.profile.mapX, self.db.profile.mapY)
	cthunmap:EnableMouse(true)
	cthunmap:SetClampedToScreen(true)
	cthunmap:RegisterForDrag("LeftButton")
	cthunmap:SetMovable(true)
	cthunmap:SetFrameStrata("LOW")
	cthunmap:SetAlpha(self.db.profile.mapAlpha or 1.0)
	cthunmap:SetScale(self.db.profile.mapScale or 1.0)
	cthunmap:SetScript("OnDragStart", function()
		cthunmap:StartMoving()
	end)
	cthunmap:SetScript("OnDragStop", function()
		cthunmap:StopMovingOrSizing();
		self.db.profile.mapX = cthunmap:GetLeft();
		self.db.profile.mapY = cthunmap:GetTop()
	end)
	cthunmap.wait = 0
	cthunmap:SetScript("OnUpdate", UpdateCthunMap)
	cthunmap:SetScript("OnShow", function()
		cthunmap.wait = 0
	end)
	cthunmap:Hide()

	cthunmap.tooltip = CreateFrame("GameTooltip", "CthunMapTooltip", cthunmap, "GameTooltipTemplate")

	cthunmap.cheader = cthunmap:CreateFontString(nil, "OVERLAY")
	cthunmap.cheader:ClearAllPoints()
	cthunmap.cheader:SetWidth(190)
	cthunmap.cheader:SetHeight(15)
	cthunmap.cheader:SetPoint("TOP", cthunmap, "TOP", 0, -14)
	cthunmap.cheader:SetFont("Fonts\\FRIZQT__.TTF", 12)
	cthunmap.cheader:SetJustifyH("LEFT")
	cthunmap.cheader:SetText("C'thun Map")
	cthunmap.cheader:SetShadowOffset(.8, -.8)
	cthunmap.cheader:SetShadowColor(0, 0, 0, 1)

	cthunmap.closebutton = CreateFrame("Button", nil, cthunmap)
	cthunmap.closebutton:SetWidth(20)
	cthunmap.closebutton:SetHeight(14)
	cthunmap.closebutton:SetHighlightTexture("Interface\\Addons\\BigWigs\\Textures\\otravi-close")
	cthunmap.closebutton:SetNormalTexture("Interface\\Addons\\BigWigs\\Textures\\otravi-close")
	cthunmap.closebutton:SetPushedTexture("Interface\\Addons\\BigWigs\\Textures\\otravi-close")
	cthunmap.closebutton:SetPoint("TOPRIGHT", cthunmap, "TOPRIGHT", -7, -15)
	cthunmap.closebutton:SetScript("OnClick", function()
		cthunmap:Hide()
	end)

	cthunmap.alphabutton = CreateFrame("Button", nil, cthunmap)
	cthunmap.alphabutton:SetWidth(20)
	cthunmap.alphabutton:SetHeight(14)
	cthunmap.alphabutton:SetHighlightTexture("Interface\\Addons\\BigWigs\\Textures\\otravi-alpha")
	cthunmap.alphabutton:SetNormalTexture("Interface\\Addons\\BigWigs\\Textures\\otravi-alpha")
	cthunmap.alphabutton:SetPushedTexture("Interface\\Addons\\BigWigs\\Textures\\otravi-alpha")
	cthunmap.alphabutton:SetPoint("TOPRIGHT", cthunmap, "TOPRIGHT", -27, -15)
	cthunmap.alphabutton:SetScript("OnClick", function()
		if not self.db.profile.mapAlpha or (self.db.profile.mapAlpha < 0.3) then
			self.db.profile.mapAlpha = 1.0
		else
			self.db.profile.mapAlpha = self.db.profile.mapAlpha - 0.2
		end
		cthunmap:SetAlpha(self.db.profile.mapAlpha)
	end)

	cthunmap.scalebutton = CreateFrame("Button", nil, cthunmap)
	cthunmap.scalebutton:SetWidth(20)
	cthunmap.scalebutton:SetHeight(14)
	cthunmap.scalebutton:SetHighlightTexture("Interface\\Addons\\BigWigs\\Textures\\otravi-scale")
	cthunmap.scalebutton:SetNormalTexture("Interface\\Addons\\BigWigs\\Textures\\otravi-scale")
	cthunmap.scalebutton:SetPushedTexture("Interface\\Addons\\BigWigs\\Textures\\otravi-scale")
	cthunmap.scalebutton:SetPoint("TOPRIGHT", cthunmap, "TOPRIGHT", -47, -15)
	cthunmap.scalebutton:SetScript("OnClick", function()
		local oldScale = (self.db.profile.mapScale or 1.0)
		if not self.db.profile.mapScale then
			self.db.profile.mapScale = 1.0
		elseif (self.db.profile.mapScale > 2.0) then
			self.db.profile.mapScale = 0.75
		else
			self.db.profile.mapScale = self.db.profile.mapScale + 0.25
		end
		cthunmap:SetScale(self.db.profile.mapScale)
		self.db.profile.mapX = self.db.profile.mapX * oldScale / self.db.profile.mapScale
		self.db.profile.mapY = self.db.profile.mapY * oldScale / self.db.profile.mapScale
		cthunmap:ClearAllPoints()
		cthunmap:SetPoint("TOPLEFT", nil, "TOPLEFT", self.db.profile.mapX, self.db.profile.mapY)
	end)

	cthunmap.map = CreateFrame("Frame", "CthunMapAnchor", cthunmap)
	cthunmap.map:SetPoint("TOPLEFT", cthunmap, "BOTTOMLEFT", 0, 0)
	cthunmap.map:SetWidth(cthunmap:GetWidth())
	cthunmap.map:SetHeight(200)
	cthunmap.map.texture = cthunmap.map:CreateTexture(nil, "BACKGROUND")
	cthunmap.map.texture:SetAllPoints(cthunmap.map)
	cthunmap.map.texture:SetTexture("Interface\\Addons\\BigWigs\\Textures\\cthunmaptexture")

	cthunmap.map.unit = {}
	for i = 1, 40 do
		cthunmap.map.unit[i] = CreateFrame("Frame", "CthunMapUnit" .. i, cthunmap.map)
		--		cthunmap.map.unit[i]:EnableMouse(true)
		--		cthunmap.map.unit[i]: SetPoint("TOPLEFT", cthunmap.map, "TOPLEFT")
		cthunmap.map.unit[i].texture = cthunmap.map.unit[i]:CreateTexture(nil, "OVERLAY")
		cthunmap.map.unit[i].texture:SetAllPoints(cthunmap.map.unit[i])
		--		cthunmap.map.unit[i]:SetScript("OnLeave", function() GameTooltip:Hide(); DEFAULT_CHAT_FRAME:AddMessage("leave hover") end )
		CthunMapUnitIcon(i)
	end
end

-- after a /reload in the fight (Reload.lua)
-- not kept: cthunmap, its window, see OnReloaded
module:KeepOnReload(function(keep)
	doCheckForWipe = keep("doCheckForWipe", doCheckForWipe)
	phase = keep("phase", phase)
	eyeTarget = keep("eyeTarget", eyeTarget)
	lastEyeTarget = keep("lastEyeTarget", lastEyeTarget)
	firstStomachTentacleDead = keep("firstStomachTentacleDead", firstStomachTentacleDead)
	secondTentacleLowWarn = keep("secondTentacleLowWarn", secondTentacleLowWarn)
	firstTentacleHP = keep("firstTentacleHP", firstTentacleHP)
	secondTentacleHP = keep("secondTentacleHP", secondTentacleHP)
	smallEyeDead = keep("smallEyeDead", smallEyeDead)
	smallEyeDeadCounter = keep("smallEyeDeadCounter", smallEyeDeadCounter)
	lastspawn = keep("lastspawn", lastspawn, "time")
end)
function module:OnReloaded()
	if phase ~= "phase1" and not self:IsEventScheduled("hideCthunMap") then self:HideMap() end
end
