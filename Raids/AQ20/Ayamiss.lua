
local module, L = BigWigs:ModuleDeclaration("Ayamiss the Hunter", "Ruins of Ahn'Qiraj")
local p2 -- phase flag: OnEngage's 'local p2' shadowed it, so it was never reset and the other handlers set a global

module.revision = 30069
module.enabletrigger = module.translatedName
module.toggleoptions = {"bigicon", "sacrifice", "enrage", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	bigicon = "sign me",
	sacrifice = "bar message sound countdown me",
	enrage = "message sound",
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Ayamiss",

	sacrifice_cmd = "sacrifice",
	sacrifice_name = "Sacrifice Alert",
	sacrifice_desc = "Warn for Sacrifice",
	
	bigicon_cmd = "bigicons",
	bigicon_name = "Kill the larva icon alert",
	bigicon_desc = "Shows a big icon when a larva spawns",
	
	enrage_cmd = "enrage",
	enrage_name = "Enrage Alert",
	enrage_desc = "Warn when Ayamiss enrages (20% health)",
	
	
	sacrificeother_trigger = "(.*) is afflicted by Paralyze.",
	sacrificeyou_trigger = "(.*) are afflicted by Paralyze.",
	-- CHAT_MSG_SPELL_AURA_GONE_*: the larva only walks to a player who has Paralyze and feeds
	-- on them at the end of its path (server: mob_zara_larvaAI); once Paralyze is gone (10 s, or
	-- the player died or broke the stun), the larva stops and can no longer hurt anyone
	sacrificeend_trigger = "Paralyze fades from",
	
	larva_bar = "Larva >Click Me!<",
	nextlarva_bar = "Larva/Sacrifice CD",
	
	msg_sacrifice = " Sacrificed, Kill the larva!",
	
	p2_msg = "Phase 2",

	enrage_trigger = " gains Enrage.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS, after her name
	msg_enrage = "Ayamiss is enraged!",

	larvaname = "Hive'Zara Larva",	
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "Ayamiss",

	sacrifice_cmd = "sacrifice",
	sacrifice_name = "祭品警报",
	sacrifice_desc = "被作为祭品时进行警告",
	
	bigicon_cmd = "bigicons",
	bigicon_name = "击杀幼虫时显示图标警报",
	bigicon_desc = "当幼虫产生时显示大图标警告",
	
	enrage_cmd = "enrage",
	enrage_name = "狂怒警报",
	enrage_desc = "阿亚米斯狂怒时进行警告（20%生命值）",
	
	
	sacrificeother_trigger = "(.*)受到了麻痹效果的影响。",
	sacrificeyou_trigger = "你受到了麻痹效果的影响。",
	sacrificeend_trigger = "麻痹效果从",
	
	larva_bar = "幼虫 >点我!<",
	nextlarva_bar = "幼虫/牺牲冷却",
	
	msg_sacrifice = " 牺牲，击杀幼虫!",
	
	p2_msg = "第二阶段",

	enrage_trigger = "获得了狂怒的效果",
	msg_enrage = "阿亚米斯狂怒了！",

	larvaname = "札拉幼虫",	
} end )
local timer = {
	sacrifice = 10,
	larvacd = 14,
}

local icon = {
	sacrifice = "ability_creature_poison_05",
}

local syncName = {
	sacrifice = "AyamissSacrifice"..module.revision,
	p2 = "AyamissP2"..module.revision,
	larvaend = "AyamissLarvaEnd"..module.revision,
	enrage = "AyamissEnrage"..module.revision,
}

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") -- Paralyze fades
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")
	self:RegisterEvent("UNIT_HEALTH")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") -- Enrage
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") -- Enrage, in any language
	end
	
	self:ThrottleSync(5, syncName.sacrifice)
	self:ThrottleSync(5, syncName.p2)
	self:ThrottleSync(3, syncName.larvaend)
	self:ThrottleSync(30, syncName.enrage)
end

function module:OnSetup()
self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
end

function module:OnEngage()
	p2 = nil
	if self.db.profile.sacrifice then
		self:Ability("sacrifice"):Bar(L["nextlarva_bar"], timer.larvacd, icon.sacrifice, true, "white")
		self:Ability("sacrifice"):Countdown(L["nextlarva_bar"], timer.larvacd)
	end
end

function module:OnDisengage()
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)
	if BigWigs:IsMobDeath(msg, L["larvaname"]) then
		self:Sync(syncName.larvaend)
	end
end

function module:UNIT_HEALTH(arg1)
	if BigWigs:IsMob(UnitName(arg1), module.translatedName) then
		local health = UnitHealth(arg1)
		local maxHealth = UnitHealthMax(arg1)
		if math.ceil(100*health/maxHealth) > 65 and math.ceil(100*health/maxHealth) <= 70 and not p2 then
			self:Sync(syncName.p2)
			p2 = true
		elseif math.ceil(100*health/maxHealth) > 70 and p2 then
			p2 = nil
		end
	end
end

-- Enrage (8269) is cast by many monsters: only Ayamiss's counts
function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell == 8269 and action == "CAST" and BigWigs:IsMob(UnitName(caster), module.translatedName) then
		self:Sync(syncName.enrage)
	end
end

function module:Event(msg)
	local _,_,sacrificeother = string.find(msg, L["sacrificeother_trigger"])
	if string.find(msg, L["sacrificeyou_trigger"]) then
		self:Sync(syncName.sacrifice.." "..UnitName("player"))
	elseif sacrificeother then
		self:Sync(syncName.sacrifice.." "..sacrificeother)
	end
	if string.find(msg, L["sacrificeend_trigger"]) then
		self:Sync(syncName.larvaend)
	end
	if string.find(msg, L["enrage_trigger"], 1, true) and BigWigs:StartsWithMob(msg, module.translatedName) then
		self:Sync(syncName.enrage)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.sacrifice and rest and self.db.profile.sacrifice then
		self:Sacrifice(rest)
	elseif sync == syncName.p2 then
		self:Phase2()
	elseif sync == syncName.larvaend and self.db.profile.sacrifice then
		self:LarvaEnd()
	elseif sync == syncName.enrage and self.db.profile.enrage then
		self:Ability("enrage"):Message(L["msg_enrage"], "Attention")
	end
end

function module:Sacrifice(rest)
	self:Ability("sacrifice", rest):Message(rest..L["msg_sacrifice"], "Urgent", false, "Beware")
	self:Ability("sacrifice"):Bar(L["larva_bar"], timer.sacrifice, icon.sacrifice, true, "red")
	self:SetCandyBarOnClick("BigWigsBar "..L["larva_bar"], function(name, button, extra) TargetByName(BigWigs:MobName("Hive'Zara Larva"), true) end, rest)
	
	if self.db.profile.bigicon then
		self:Ability("bigicon", rest):WarningSign(icon.sacrifice, 0.7)
	end
	
	bwPlayerIsAttacking = nil
	if IsRaidLeader() or IsRaidOfficer() then
		if UnitClass("Player") ~= "Rogue" and UnitClass("Player") ~= "Druid" then
			if PlayerFrame.inCombat then
				bwPlayerIsAttacking = true
			end
			
			TargetByName(rest,true)
			SetRaidTarget("target",8)
			TargetLastTarget()
			if bwPlayerIsAttacking then
				AttackTarget()
			end
		end
	end
	
	self:Ability("sacrifice"):Bar(L["nextlarva_bar"], timer.larvacd, icon.sacrifice, true, "white")
	self:Ability("sacrifice", rest):Countdown(L["nextlarva_bar"], timer.larvacd)
end

function module:Phase2()
	self:Message(L["p2_msg"], "Attention") -- no ability: it has no option
	p2 = true
end

function module:LarvaEnd()
	self:RemoveBar(L["larva_bar"])
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	p2 = keep("p2", p2)
end)
