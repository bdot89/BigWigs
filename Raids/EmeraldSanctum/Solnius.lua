
local module, L = BigWigs:ModuleDeclaration("Solnius", "Emerald Sanctum")
local isImmune -- was an accidental global

module.revision = 30029
module.enabletrigger = module.translatedName
module.toggleoptions = {"transitions", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	transitions = "bar message sound countdown",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Emerald Sanctum"],
	AceLibrary("Babble-Zone-2.2")["Emerald Sanctum"],
}

	--Abilities not used in the mod
--Call of Nightmare		Not Dispellable		Sleep + DoT				10sec		Sometimes does Dreamstate instead, why?
--Emerald Rot			Disease				Atk and cast -80%		30sec
-->>>>>>>>>				-> CureDisease 		->50%					->120sec	Still called Emerald Rot
--Bane of Eranikus		Not Dispellable		Casting speed -30%		30sec
--Dreamfever			Disease				Reduced Atk Spd			??sec
--Emerald Instability	Magic				200 nature dmg taken	??sec
--Sanctum Mind Decay	Magic				Mana Drain				??sec
-->>>>>>>>>				-> Dispel 			-> 75% reduce cast time for 30sec

L:RegisterTranslations("enUS", function() return {
	cmd = "Solnius",

	transitions_cmd = "transitions",
	transitions_name = "Transitions Alert",
	transitions_desc = "Warn for Transitions",
	
	bar_isImmune = "Solnius is Immune",
	msg_isImmune = "Solnius is Immune",
	
	trigger_solniusSleep = "Solnius gains Sleep Visual DND.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_solniusSleepFade = "Sleep Visual DND fades from Solnius.",--CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_isSleeping = "Solnius is Sleeping",
	msg_isSleeping = "Mobs Incoming! 45sec to kill",
	msg_isSleepingFade = "Solnius is Awake!",
	
	trigger_engage = "You think you can interfere with my eternal duty? The awakening has been fortold long before your kind has existed mortals, you shall regret setting foot on our hallowed ground!",--CHAT_MSG_MONSTER_YELL
	
	trigger_hardMode = "You will not disturb the Awakener...",--CHAT_MSG_MONSTER_YELL
	msg_hardModeOn = "Erennius is joining the fight; Hard Mode - Good Luck!",
	msg_hardModeOff = "Erennius died before Solnius; Hard Mode Cancelled - *chicken*",
	
	--trigger_yellSmt = "The dream beckons us all, you shall remain here forever...",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Solnius",

    transitions_cmd = "transitions",
    transitions_name = "过渡阶段警报",
    transitions_desc = "过渡阶段出现时进行警告",

    bar_isImmune = "索尔纽斯免疫",
    msg_isImmune = "索尔纽斯免疫",
    
    trigger_solniusSleep = "索尔纽斯获得了Sleep Visual DND的效果。",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    trigger_solniusSleepFade = "Sleep Visual DND效果从索尔纽斯身上消失。",--CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_isSleeping = "索尔纽斯正在沉睡",
    msg_isSleeping = "小怪来袭！45秒内击杀",
    msg_isSleepingFade = "索尔纽斯醒来了！",

    trigger_engage = "You think you can interfere with my eternal duty? The awakening has been fortold long before your kind has existed mortals, you shall regret setting foot on our hallowed ground!",--CHAT_MSG_MONSTER_YELL
    
    trigger_hardMode = "You will not disturb the Awakener...",--CHAT_MSG_MONSTER_YELL
    msg_hardModeOn = "埃伦纽斯加入战斗；困难模式开启 - 祝你好运！",
    msg_hardModeOff = "埃伦纽斯在索尔纽斯之前死亡；困难模式取消 - *胆小鬼*",
    
    --trigger_yellSmt = "The dream beckons us all, you shall remain here forever...",
} end )
-- raid mark of the monster in the bars and messages (Plugins/MobMarks.lua)
module.markedMobs = { "Solnius", "Erennius" }

local timer = {
	isImmune = 600,
	isSleeping = 45,
}
local icon = {
	isImmune = "Inv_Misc_Pocketwatch_01",
	isSleeping = "Inv_Misc_Pocketwatch_01",
}
local color = {
	isImmune = "White",
	isSleeping = "White",
}
local syncName = {
	hardMode = "SolniusHardMode"..module.revision,
	hardModeOff = "SolniusHardModeOff"..module.revision,
	isImmune = "SolniusIsImmune"..module.revision,
	isSleeping = "SolniusIsSleeping"..module.revision,
	isSleepingFade = "SolniusIsSleepingFade"..module.revision,
}

--module:RegisterYellEngage(L["trigger_engage"])
local bwSolniusEngaged = false
local bwSolniusHardMode = false
local bwSolniusHardModeHardOn = false

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event")--trigger_solniusSleep
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_solniusSleepFade
	
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")--trigger_hardMode
	self:RegisterEvent("UNIT_HEALTH")--isImmune
	
	self:ThrottleSync(10, syncName.hardMode)
	self:ThrottleSync(10, syncName.hardModeOff)
	self:ThrottleSync(10, syncName.isImmune)
	self:ThrottleSync(10, syncName.isSleeping)
	self:ThrottleSync(10, syncName.isSleepingFade)
end

function module:OnEngage()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
	
	bwSolniusEngaged = true
	bwSolniusHardMode = false
	bwSolniusHardModeHardOn = false
end

function module:OnDisengage()
end

function module:UNIT_HEALTH(arg1)
	if BigWigs:IsMob(UnitName(arg1), module.translatedName) then
		local health = UnitHealth(arg1)
		local maxHealth = UnitHealthMax(arg1)
		if not maxHealth or maxHealth == 0 then return end
		local healthPct = math.ceil(100*health/maxHealth)
		if healthPct > 0 and healthPct < 59 and not isImmune then
			self:Sync(syncName.isImmune)
			isImmune = true
		elseif healthPct > 60 and isImmune then
			isImmune = nil
		end
	end
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	-- overriding the prototype handler skipped the kill check (no victory)
	BigWigs:CheckForBossDeath(msg, self)

	if BigWigs:IsMobDeath(msg, "Erennius") and bwSolniusHardMode == true then
		if bwSolniusHardModeHardOn == false then
			self:Sync(syncName.hardModeOff)
		end
	elseif BigWigs:IsMobDeath(msg, "Solnius") and bwSolniusHardMode == true then
		bwSolniusHardModeHardOn = true
	end
end

function module:CHAT_MSG_MONSTER_YELL(msg, sender)
	if msg == L["trigger_engage"] and BigWigs:IsMob(sender, "Solnius") then
		module:SendEngageSync()
	elseif msg == L["trigger_hardMode"] and bwSolniusEngaged == true then
		self:Sync(syncName.hardMode)
	end
end

function module:Event(msg)
	if msg == L["trigger_solniusSleep"] then
		self:Sync(syncName.isSleeping)
	elseif msg == L["trigger_solniusSleepFade"] then
		self:Sync(syncName.isSleepingFade)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.hardMode then
		self:HardMode()
	elseif sync == syncName.hardModeOff then
		self:HardModeOff()
	elseif sync == syncName.isImmune then
		-- already announced by someone: don't send it again and restart the bar
		isImmune = true
		if self.db.profile.transitions then
			self:IsImmune()
		end
	elseif sync == syncName.isSleeping and self.db.profile.transitions then
		self:IsSleeping()
	elseif sync == syncName.isSleepingFade and self.db.profile.transitions then
		self:IsSleepingFade()
	end
end


function module:HardMode()
	bwSolniusHardMode = true
	self:Message(L["msg_hardModeOn"], "Urgent", false, nil, false) -- no ability: it has no option
end

function module:HardModeOff()
	bwSolniusHardMode = false
	self:Message(L["msg_hardModeOff"], "Urgent", false, nil, false) -- no ability: it has no option
end

function module:IsImmune()
	self:Ability("transitions"):Bar(L["bar_isImmune"], timer.isImmune, icon.isImmune, true, color.isImmune)
	self:Ability("transitions"):Countdown(L["bar_isImmune"], timer.isImmune)
	self:Ability("transitions"):Message(L["msg_isImmune"], "Urgent", false, nil, false)
end

function module:IsSleeping()
	self:RemoveBar(L["bar_isImmune"])
	self:Ability("transitions"):Bar(L["bar_isSleeping"], timer.isSleeping, icon.isSleeping, true, color.isSleeping)
	self:Ability("transitions"):Countdown(L["bar_isSleeping"], timer.isSleeping)
	self:Ability("transitions"):Message(L["msg_isSleeping"], "Urgent", false, nil, false)
end

function module:IsSleepingFade()
	self:RemoveBar(L["bar_isSleeping"])
	self:Ability("transitions"):Message(L["msg_isSleepingFade"], "Urgent", false, nil, false)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	isImmune = keep("isImmune", isImmune)
	bwSolniusEngaged = keep("bwSolniusEngaged", bwSolniusEngaged)
	bwSolniusHardMode = keep("bwSolniusHardMode", bwSolniusHardMode)
	bwSolniusHardModeHardOn = keep("bwSolniusHardModeHardOn", bwSolniusHardModeHardOn)
end)
