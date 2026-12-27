
local module, L = BigWigs:ModuleDeclaration("Buru the Gorger", "Ruins of Ahn'Qiraj")
module.revision = 30039
module.enabletrigger = module.translatedName
module.toggleoptions = {"watch", "icon", "groundline", "dismember", "phase", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	watch = "message sound sign me",
	dismember = "bar",
	phase = "message sound",
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Buru",

	watch_cmd = "watch",
	watch_name = "Watched Alert",
	watch_desc = "Warns for who is being watched",

	icon_cmd = "icon",
	icon_name = "Raid Icon on Watched Player",
	icon_desc = "Put a Skull on the player Buru is watching. (Requires assistant or higher)",
	
	dismember_cmd = "dismember",
	dismember_name = "Dismember Alert",
	dismember_desc = "Warns for Dismember",
	
	phase_cmd = "phase",
	phase_name = "Phase Alert",
	phase_desc = "Warns for Phases",
	
	groundline_cmd = "groundline",
	groundline_name = "Line to Chased Player",
	groundline_desc = "Draw a line on the ground from Buru to the player he is chasing. Needs SuperWoW and a DucielPerf DLL newer than 1.4; does nothing without them.",

	trigger_watch = "sets eyes on (.+)!",--CHAT_MSG_MONSTER_EMOTE
	msg_watch = " is being watched!",
	msg_watchYou = "Buru is chasing you - RUN!",
	trigger_watchEnd = "Buru Egg's Explosion hits Buru the Gorger for",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	msg_watchEnd = "Buru stopped following you.",
	
	trigger_dismemberYouOne = "You are afflicted by Dismember.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		trigger_dismemberYouMore = "You are afflicted by Dismember %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_dismemberOtherOne = "^(.+) is afflicted by Dismember.",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
		trigger_dismemberOtherMore = "^(.+) is afflicted by Dismember %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	bar_dismember = " Dismember",
	
	msg_phase2 = "Phase2, DPS Buru!",
} end )

L:RegisterTranslations("deDE", function() return {



	trigger_watch = "beh\195\164lt (.+) im Blickfeld!",
} end )

L:RegisterTranslations("esES", function() return {
	--cmd = "Buru",

	--you_cmd = "you",

	--other_cmd = "other",

	--icon_cmd = "icon",

	trigger_watch = "sets eyes on (.+)!",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "Buru",

	watch_cmd = "watch",
	watch_name = "凝视警报",
	watch_desc = "警告谁正在被凝视",

	icon_cmd = "icon",
	icon_name = "凝视目标团队标记",
	icon_desc = "在被布鲁凝视的玩家身上放置骷髅标记（需要助理或更高权限）",
	
	dismember_cmd = "dismember",
	dismember_name = "肢解警报",
	dismember_desc = "肢解出现时进行警告",
	
	phase_cmd = "phase",
	phase_name = "阶段警报",
	phase_desc = "阶段转换时进行警告",
	
	groundline_cmd = "groundline",
	groundline_name = "追击目标连线",
	groundline_desc = "在地面上绘制一条从布鲁到被追击玩家的连线。需要 SuperWoW 和高于 1.4 版本的 DucielPerf DLL；没有时不显示。",

	trigger_watch = "sets eyes on (.+)!",--CHAT_MSG_MONSTER_EMOTE
	msg_watch = " 被布鲁盯上了！",
	msg_watchYou = "布鲁正在追你，快跑！",
	trigger_watchEnd = "Buru Egg's Explosion hits Buru the Gorger for",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	msg_watchEnd = "布鲁不再跟踪你了。",
	
	trigger_dismemberYouOne = "You are afflicted by Dismember.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		trigger_dismemberYouMore = "You are afflicted by Dismember %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_dismemberOtherOne = "^(.+) is afflicted by Dismember.",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
		trigger_dismemberOtherMore = "^(.+) is afflicted by Dismember %((.+)%).",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	bar_dismember = " 斩杀",
	
	msg_phase2 = "第二阶段，DPS全力输出布鲁!",
} end )
local timer = {
	dismember = 10,
}
local icon = {
	watch = "ability_cheapshot",
	dismember = "ability_backstab",
}
local color = {
	dismember = "Red",
}
local syncName = {
	watch = "BuruWatch"..module.revision,
	watchEnd = "BuruWatchEnd"..module.revision,
	dismember = "BuruDismember"..module.revision,
	p2 = "BuruP2"..module.revision,
}

-- from Buru to the player he chases (Plugins/GroundLines.lua)
local chaseLine = { width = 0.8, r = 1, g = 0.15, b = 0.1 }

local phase2 = nil
local watchedPlayer = nil

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	
	self:RegisterEvent("CHAT_MSG_MONSTER_EMOTE")--trigger_watch
	self:RegisterEvent("UNIT_HEALTH")--p2
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")--trigger_watchEnd
end

function module:OnSetup()
	self:ThrottleSync(3, syncName.watch)
	self:ThrottleSync(3, syncName.watchEnd)
	self:ThrottleSync(2, syncName.dismember)
	self:ThrottleSync(10, syncName.p2)
end

function module:OnEngage()
	phase2 = false
	watchedPlayer = nil
	self:WatchCreature("boss", module.translatedName, { target = "BuruTarget", gone = "RemoveChase", died = "RemoveChase" })
end

function module:OnDisengage()
end

function module:CHAT_MSG_MONSTER_EMOTE(msg)
	if string.find(msg, L["trigger_watch"]) then
		local _, _, watchedPlayer = string.find(msg, L["trigger_watch"])
		if watchedPlayer == "you" then watchedPlayer = UnitName("Player") end
		self:Sync(syncName.watch.." "..watchedPlayer)
	end
end

function module:UNIT_HEALTH(arg1)
	if BigWigs:IsMob(UnitName(arg1), module.translatedName) then
		local health = UnitHealth(arg1)
		local maxHealth = UnitHealthMax(arg1)
		if math.ceil(100*health/maxHealth) > 5 and math.ceil(100*health/maxHealth) <= 20 and not phase2 then
			self:Sync(syncName.p2)
			phase2 = true
		end
	end
end

function module:Event(msg)
	if msg == L["trigger_dismemberYouOne"] then
		local dismemberPlayerAndDismemberQty = UnitName("Player") .. " " .. "1"
		self:Sync(syncName.dismember.." "..dismemberPlayerAndDismemberQty)
	
	elseif string.find(msg, L["trigger_dismemberYouMore"]) then
		local _,_,dismemberQty,_ = string.find(msg, L["trigger_dismemberYouMore"])
		local dismemberPlayerAndDismemberQty = UnitName("Player") .. " " .. dismemberQty
		self:Sync(syncName.dismember.." "..dismemberPlayerAndDismemberQty)
	
	elseif string.find(msg, L["trigger_dismemberOtherMore"]) then
		local _,_,dismemberPlayer,dismemberQty = string.find(msg, L["trigger_dismemberOtherMore"])
		local dismemberPlayerAndDismemberQty = dismemberPlayer .. " " .. dismemberQty
		self:Sync(syncName.dismember.." "..dismemberPlayerAndDismemberQty)
	
	elseif string.find(msg, L["trigger_dismemberOtherOne"]) then
		local _,_,dismemberPlayer = string.find(msg, L["trigger_dismemberOtherOne"])
		local dismemberPlayerAndDismemberQty = dismemberPlayer .. " " .. "1"
		self:Sync(syncName.dismember .. " " .. dismemberPlayerAndDismemberQty)
	
	
		
	elseif string.find(msg, L["trigger_watchEnd"]) then
		self:Sync(syncName.watchEnd)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.watch and rest then
		self:Watch(rest)
	elseif sync == syncName.watchEnd then
		self:WatchEnd()
	elseif sync == syncName.dismember and rest and self.db.profile.dismember then
		self:Dismember(rest)
	elseif sync ==syncName.p2 then
		self:Phase2()
	end
end

-- The line goes to the player Buru has as his target, read from him: he locks one with a huge
-- threat at the pull and 6 s after each egg that explodes on him, and has none in between
-- (server's script). His emote draws it at once, then his target confirms or corrects it.
function module:BuruTarget(buru)
	if phase2 or not buru.targetUnit or not UnitIsPlayer(buru.targetUnit) then
		self:RemoveChase()
	else
		self:DrawLine("chase", buru.guid or module.translatedName, buru.targetName, chaseLine)
	end
end
function module:RemoveChase()
	self:RemoveLine("chase")
end
function module:CheckChase()
	local buru = self:WatchedCreature("boss")
	if buru then self:BuruTarget(buru) end
end

function module:Watch(rest)
	if not phase2 then
		local buru = self:WatchedCreature("boss")
		self:DrawLine("chase", buru and buru.guid or module.translatedName, rest, chaseLine)
		self:ScheduleEvent("BuruCheckChase", self.CheckChase, 1, self)
	end
	if watchedPlayer and watchedPlayer ~= rest then
		self:RestorePreviousRaidTargetForPlayer(watchedPlayer)
	end
	watchedPlayer = rest
	if self.db.profile.icon then
		self:SetRaidTargetForPlayer(rest, 8)
	end
	
	if self.db.profile.watch then
		self:Ability("watch", rest):Say("runaway"):OnYou(L["msg_watchYou"], rest..L["msg_watch"], "Attention")
		
		if rest == UnitName("Player") then
			BigWigs:SendChat("Buru is chasing me!", "SAY")
			self:Ability("watch", rest):WarningSign(icon.watch, 2)
			self:Ability("watch", rest):Say("runaway"):Sound("RunAway")
		end
	end
end

function module:WatchEnd()
	-- (an egg too far from him explodes without stopping him: his target tells)
	self:RemoveChase()
	self:ScheduleEvent("BuruCheckChase", self.CheckChase, 1.5, self)
	-- whatever the option (it may have been turned off since): only a mark this module put
	self:RestorePreviousRaidTargetForPlayer(watchedPlayer)
	
	if self.db.profile.watch then
		if watchedPlayer == UnitName("Player") then
			self:Ability("watch"):Message(L["msg_watchEnd"], "Positive", false, nil, false)
			self:Ability("watch"):Sound("Alert")
		end
	end
end

function module:Dismember(rest)
	local dismemberPlayer = strsub(rest,0,strfind(rest," ") - 1)
	local dismemberQty = tonumber(strsub(rest,strfind(rest," "),strlen(rest)))
	
	self:RemoveBar(dismemberPlayer.." ".."1"..L["bar_dismember"])
	self:RemoveBar(dismemberPlayer.." ".."2"..L["bar_dismember"])
	self:RemoveBar(dismemberPlayer.." ".."3"..L["bar_dismember"])
	self:RemoveBar(dismemberPlayer.." ".."4"..L["bar_dismember"])
	self:RemoveBar(dismemberPlayer.." ".."5"..L["bar_dismember"])


	self:Ability("dismember"):DebuffBar("Dismember", dismemberPlayer, dismemberPlayer.." "..dismemberQty..L["bar_dismember"], timer.dismember, icon.dismember, true, color.dismember)
end

function module:Phase2()
	if self.db.profile.phase then
		self:Ability("phase"):Message(L["msg_phase2"], "Attention", false, nil, false)
		self:Ability("phase"):Sound("Long")
	end
	self:WatchEnd()
	phase2 = true -- (he fights the raid as any boss from now on)
	self:CancelScheduledEvent("BuruCheckChase")
	self:CancelWatchCreature("boss")
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	phase2 = keep("phase2", phase2)
	watchedPlayer = keep("watchedPlayer", watchedPlayer)
end)
