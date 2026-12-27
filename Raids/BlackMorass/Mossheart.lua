
local module, L = BigWigs:ModuleDeclaration("Mossheart", "The Black Morass")

module.revision = 30029
module.enabletrigger = module.translatedName
module.toggleoptions = {"mosscoveredhands", "entanglingroots", "dredgesickness", "rejuvenation", "drawareas", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	mosscoveredhands = "bar sound sign me for:magic",
	entanglingroots = "bar sound sign countdown for:magic",
	dredgesickness = "message sound sign for:disease",
	rejuvenation = "bar message sound sign countdown for:purge",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["The Black Morass"],
	AceLibrary("Babble-Zone-2.2")["The Black Morass"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Mossheart",

	mosscoveredhands_cmd = "mosscoveredhands",
	mosscoveredhands_name = "Moss Covered Hands Alert",
	mosscoveredhands_desc = "Warn for Moss Covered Hands",
	
	entanglingroots_cmd = "entanglingroots",
	entanglingroots_name = "Entangling Roots Alert",
	entanglingroots_desc = "Warns for Rntangling Roots",
	
	dredgesickness_cmd = "dredgesickness",
	dredgesickness_name = "Dredge Sickness Alert",
	dredgesickness_desc = "Warns before Dredge Sickness, at 50% and 25% of Mossheart's health, and when it is there to be cured",
	
	rejuvenation_cmd = "rejuvenation",
	rejuvenation_name = "Rejuvenation Alert",
	rejuvenation_desc = "Warns for Rejuvenation",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Entangling Roots range (25 yd) around Mossheart shortly before the roots are due. Needs the DucielPerf DLL; does nothing without it.",
	
	
	trigger_engage = "Who dares defile the sanctity of the morass...",--CHAT_MSG_MONSTER_YELL
	
	trigger_mossCoveredHandsYou = "You are afflicted by Moss Covered Hands.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_mossCoveredHandsOther = "^(.+) is afflicted by Moss Covered Hands.",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_mossCoveredHandsFade = "Moss Covered Hands fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_mossCoveredHands = " Moss",
	
	trigger_entanglingRoots = "The very earth rises in defiance...",--CHAT_MSG_MONSTER_YELL
	bar_entanglingRootsCd = "Entangling Roots CD",
	
	--on everyone within 10 yd when he goes under 50% and under 25% health (12 pulls in the logs)
	msg_dredgeSickness = "Dredge Sickness soon - stay 10 yards away from him!",
	trigger_dredgeSickness = "afflicted by Dredge Sickness",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	
	trigger_rejuvenation = "Mossheart gains Rejuvenation.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_rejuvenationFade = "Rejuvenation fades from Mossheart.",--CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_rejuvenation = "Rejuvenation",
	msg_rejuvenation = "Mossheart gains Rejuvenation, Purge / Dispel!",
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Mossheart",

    mosscoveredhands_cmd = "mosscoveredhands",
    mosscoveredhands_name = "苔藓覆手警报",
    mosscoveredhands_desc = "苔藓覆手出现时进行警告",
    
    entanglingroots_cmd = "entanglingroots",
    entanglingroots_name = "纠缠根须警报",
    entanglingroots_desc = "纠缠根须出现时进行警告",
    
    dredgesickness_cmd = "dredgesickness",
    dredgesickness_name = "病弱警报",
    dredgesickness_desc = "在莫斯哈特生命值50%和25%的病弱之前，以及需要驱散时进行警告",
    
    rejuvenation_cmd = "rejuvenation",
    rejuvenation_name = "回春术警报",
    rejuvenation_desc = "回春术出现时进行警告",
    
    
    trigger_engage = "Who dares defile the sanctity of the morass...",--CHAT_MSG_MONSTER_YELL
    
    trigger_mossCoveredHandsYou = "You are afflicted by Moss Covered Hands.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_mossCoveredHandsOther = "^(.+) is afflicted by Moss Covered Hands.",--CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
    trigger_mossCoveredHandsFade = "Moss Covered Hands fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_mossCoveredHands = "苔藓",
    
    trigger_entanglingRoots = "The very earth rises in defiance...",--CHAT_MSG_MONSTER_YELL
    bar_entanglingRootsCd = "纠缠根须冷却",
    
    --on everyone within 10 yd when he goes under 50% and under 25% health (12 pulls in the logs)
    msg_dredgeSickness = "病弱即将到来 - 离他10码以外！",
    trigger_dredgeSickness = "afflicted by Dredge Sickness",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
    
    trigger_rejuvenation = "Mossheart gains Rejuvenation.",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    trigger_rejuvenationFade = "Rejuvenation fades from Mossheart.",--CHAT_MSG_SPELL_AURA_GONE_OTHER
    bar_rejuvenation = "回春术",
    msg_rejuvenation = "莫斯哈特获得回春术，快驱散！",
} end )
local timer = {
	mossCoveredHands = 18,
	entanglingRootsCd = 25,
	--dredgeSickness = 300,
	rejuvenation = 12,
}
local icon = {
	mossCoveredHands = "spell_nature_magicimmunity",
	entanglingRootsCd = "spell_nature_stranglevines",
	dredgeSickness = "spell_nature_nullifydisease",
	rejuvenation = "spell_nature_rejuvenation",
}
local color = {
	mossCoveredHands = "Black",
	entanglingRootsCd = "Red",
	rejuvenation = "Green",
}
local syncName = {
	mossCoveredHands = "MossheartMossCoveredHands"..module.revision,
	mossCoveredHandsFade = "MossheartMossCoveredHandsFade"..module.revision,
	entanglingRoots = "MosshearTentanglingRoots"..module.revision,
	dredgeSickness = "MossheartDredgeSickness"..module.revision,
	rejuvenation = "MossheartRejuvenation"..module.revision,
	rejuvenationFade = "MossheartRejuvenationFade"..module.revision,
}

local dredgeWarned = {} -- [50], [25]: said for this pull


function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_mossCoveredHandsYou, trigger_dredgeSickness
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_mossCoveredHandsOther, trigger_dredgeSickness
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--trigger_mossCoveredHandsOther, trigger_dredgeSickness
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_mossCoveredHandsFade, trigger_rejuvenationFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")--trigger_mossCoveredHandsFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_mossCoveredHandsFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event")--trigger_rejuvenation
	
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")--trigger_engage
	self:RegisterEvent("UNIT_HEALTH")--Dredge Sickness soon
	
	self:ThrottleSync(1, syncName.mossCoveredHands)
	self:ThrottleSync(1, syncName.mossCoveredHandsFade)
	self:ThrottleSync(1, syncName.entanglingRoots)
	self:ThrottleSync(1, syncName.dredgeSickness)
	self:ThrottleSync(1, syncName.rejuvenation)
	self:ThrottleSync(1, syncName.rejuvenationFade)
end

-- Entangling Roots (20699) is instant, so it is drawn shortly before it is due:
-- logs show the first at 23-25 s, then 25 s apart. Spell.dbc radius 25 yd.
local rootsArea = { shape = "circle", radius = 25, r = 0.3, g = 0.9, b = 0.2, fill = 0.12, edge = 0.9 }

function module:RootsArea()
	-- removed when the roots yell is seen; capped in case it isn't
	self:DrawArea("roots", module.translatedName, rootsArea, 8)
end

function module:OnEngage()
	dredgeWarned = {}

	if self.db.profile.entanglingroots then
		self:Ability("entanglingroots"):Bar(L["bar_entanglingRootsCd"], timer.entanglingRootsCd, icon.entanglingRootsCd, true, color.entanglingRootsCd)
		self:Ability("entanglingroots"):Countdown(L["bar_entanglingRootsCd"], timer.entanglingRootsCd)
		self:ScheduleEvent("MossheartRootsArea", self.RootsArea, timer.entanglingRootsCd - 3, self)
	end
end

function module:OnDisengage()
end

function module:UNIT_HEALTH(unit)
	if not self.engaged or not BigWigs:IsMob(UnitName(unit), module.translatedName) then return end
	local health = UnitHealth(unit) * 100 / UnitHealthMax(unit)
	for _, step in ipairs({ 50, 25 }) do
		if health > step and health <= step + 5 and not dredgeWarned[step] then
			dredgeWarned[step] = true
			if self.db.profile.dredgesickness then
				self:Ability("dredgesickness"):Message(L["msg_dredgeSickness"], "Attention", false, nil, false)
			end
		end
	end
end

function module:CHAT_MSG_MONSTER_YELL(msg, sender)
	if msg == L["trigger_engage"] then
		module:SendEngageSync()
	elseif msg == L["trigger_entanglingRoots"] then
		self:Sync(syncName.entanglingRoots)
	end
end

function module:Event(msg)
	if msg == L["trigger_mossCoveredHandsYou"] then
		self:Sync(syncName.mossCoveredHands .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_mossCoveredHandsOther"]) then
		local _,_, mossCoveredHandsPlayer, _ = string.find(msg, L["trigger_mossCoveredHandsOther"])
		self:Sync(syncName.mossCoveredHands .. " " .. mossCoveredHandsPlayer)
		
	elseif string.find(msg, L["trigger_mossCoveredHandsFade"]) then
		local _,_, mossCoveredHandsFadePlayer, _ = string.find(msg, L["trigger_mossCoveredHandsFade"])
		if mossCoveredHandsFadePlayer == "you" then mossCoveredHandsFadePlayer = UnitName("Player") end
		self:Sync(syncName.mossCoveredHandsFade .. " " .. mossCoveredHandsFadePlayer)
	
	
	elseif string.find(msg, L["trigger_dredgeSickness"]) then
		self:Sync(syncName.dredgeSickness)
	
	
	elseif msg == L["trigger_rejuvenation"] then
		self:Sync(syncName.rejuvenation)
	elseif msg == L["trigger_rejuvenationFade"] then
		self:Sync(syncName.rejuvenationFade)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.mossCoveredHands and rest and self.db.profile.mosscoveredhands then
		self:MossCoveredHands(rest)
	elseif sync == syncName.mossCoveredHandsFade and rest and self.db.profile.mosscoveredhands then
		self:MossCoveredHandsFade(rest)
	
	elseif sync == syncName.entanglingRoots and self.db.profile.entanglingroots then
		self:EntanglingRoots()
		
	elseif sync == syncName.dredgeSickness and self.db.profile.dredgesickness then
		self:DredgeSickness()
	
	
	elseif sync == syncName.rejuvenation and self.db.profile.rejuvenation then
		self:Rejuvenation()
	elseif sync == syncName.rejuvenationFade and self.db.profile.rejuvenation then
		self:RejuvenationFade()
	
	end
end


function module:MossCoveredHands(rest)
	self:Ability("mosscoveredhands"):DebuffBar("Moss Covered Hands", rest, rest..L["bar_mossCoveredHands"], timer.mossCoveredHands, icon.mossCoveredHands, true, color.mossCoveredHands)
	
	self:AbilityFor("mosscoveredhands", rest, "magic"):WarningSign(icon.mossCoveredHands, 0.7)
	self:AbilityFor("mosscoveredhands", rest, "magic"):Say("dispel"):Sound("Info")
end

function module:MossCoveredHandsFade(rest)
	self:RemoveBar(rest..L["bar_mossCoveredHands"])
end

function module:EntanglingRoots()
	self:RemoveBar(L["bar_entanglingRootsCd"])
	self:Ability("entanglingroots"):Bar(L["bar_entanglingRootsCd"], timer.entanglingRootsCd, icon.entanglingRootsCd, true, color.entanglingRootsCd)
	self:Ability("entanglingroots"):Countdown(L["bar_entanglingRootsCd"], timer.entanglingRootsCd)

	self:CancelScheduledEvent("MossheartRootsArea")
	self:RemoveArea("roots")
	self:ScheduleEvent("MossheartRootsArea", self.RootsArea, timer.entanglingRootsCd - 3, self)

	self:AbilityFor("entanglingroots", nil, "magic"):WarningSign(icon.entanglingRootsCd, 0.7)
	self:AbilityFor("entanglingroots", nil, "magic"):Say("dispel"):Sound("Info")
end

function module:DredgeSickness()
	self:AbilityFor("dredgesickness", nil, "disease"):WarningSign(icon.dredgeSickness, 0.7)
	self:AbilityFor("dredgesickness", nil, "disease"):Say("dispel"):Sound("Info")
end

function module:Rejuvenation()
	self:Ability("rejuvenation"):Bar(L["bar_rejuvenation"], timer.rejuvenation, icon.rejuvenation, true, color.rejuvenation)
	self:Ability("rejuvenation"):Countdown(L["bar_rejuvenation"], timer.rejuvenation)
	self:AbilityFor("rejuvenation", nil, "purge"):WarningSign(icon.rejuvenation, timer.rejuvenation)
	self:AbilityFor("rejuvenation", nil, "purge"):Say("dispel"):Sound("Info")
	self:AbilityFor("rejuvenation", nil, "purge"):Say("dispel"):Message(L["msg_rejuvenation"], "Urgent", false, nil, false)
end

function module:RejuvenationFade()
	self:RemoveBar(L["bar_rejuvenation"])
	self:RemoveWarningSign(icon.rejuvenation)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	dredgeWarned = keep("dredgeWarned", dredgeWarned)
end)
