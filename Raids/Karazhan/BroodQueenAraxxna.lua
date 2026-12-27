
local module, L = BigWigs:ModuleDeclaration("Brood Queen Araxxna", "Karazhan")

module.revision = 30037
module.enabletrigger = module.translatedName
module.toggleoptions = {"volley", "leechingbite", "egg", "worldicons", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	volley = "bar sign",
	leechingbite = "bar",
	egg = "bar message sound countdown",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Tower of Karazhan"],
	AceLibrary("Babble-Zone-2.2")["Tower of Karazhan"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "BroodQueenAraxxna",

	volley_cmd = "volley",
	volley_name = "Brood Venom Volley Alert",
	volley_desc = "Warn for Brood Venom Volley",

	leechingbite_cmd = "leechingbite",
	leechingbite_name = "Leeching Bite Alert",
	leechingbite_desc = "Warn for Leeching Bite",
	
	egg_cmd = "egg",
	egg_name = "Egg Spawn Alert",
	egg_desc = "Warns for Egg Spawn",

	worldicons_cmd = "worldicons",
	worldicons_name = "Egg World Icons",
	worldicons_desc = "Show an icon over each Skitterweb Egg with the time left until it hatches (also needs the Egg Spawn Alert option). Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

	trigger_volley = "Brood Queen Araxxna's Brood Venom Volley hits",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	bar_volley = "Brood Venom Volley",
	
	trigger_leechingBiteYou = "You are afflicted by Leeching Bite.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_leechingBiteOther = "^(.+) is afflicted by Leeching Bite.",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_leechingBiteFade = "Leeching Bite fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_SELF
	bar_leechingBite = " Leeching Bite",

	trigger_eggSpawn = "My minions shall consume you!",--CHAT_MSG_MONSTER_YELL
	bar_eggHatch = "Skitterweb Egg Hatch",
	msg_eggSpawn = "2 Eggs Spawned!",
	bar_eggSpawn = "Eggs spawn",
	
	trigger_engage = "What goes there, new prey to be entangled?",--CHAT_MSG_MONSTER_YELL
} end )


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "BroodQueenAraxxna",

	volley_cmd = "volley",
	volley_name = "巢毒齐射警报",
	volley_desc = "巢毒齐射出现时进行警告",

	leechingbite_cmd = "leechingbite",
	leechingbite_name = "水蛭叮咬警报",
	leechingbite_desc = "水蛭叮咬出现时进行警告",
	
	egg_cmd = "egg",
	egg_name = "产卵警报",
	egg_desc = "产卵时进行警告",
	
	
	
	trigger_volley = "Brood Queen Araxxna's Brood Venom Volley hits",--CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	bar_volley = "巢毒齐射",
	
	trigger_leechingBiteYou = "You are afflicted by Leeching Bite.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_leechingBiteOther = "^(.+) is afflicted by Leeching Bite.",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	trigger_leechingBiteFade = "Leeching Bite fades from (.+).",--CHAT_MSG_SPELL_AURA_GONE_OTHER // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_SELF
	bar_leechingBite = " 水蛭叮咬",

	trigger_eggSpawn = "My minions shall consume you!",--CHAT_MSG_MONSTER_YELL
	bar_eggHatch = "掠网蛛卵孵化",
	msg_eggSpawn = "2个卵即将孵化！",
	
	trigger_engage = "What goes there, new prey to be entangled?",--CHAT_MSG_MONSTER_YELL
} end )
local timer = {
	--OctoWoW: first volley lands 9-12 sec into the fight, then 9-12 apart
	volley = {9, 12},
	leechingBite = 10,
	eggHatch = 20,
	--OctoWoW logs: first pair at 30.0, the next one 30-31 later; 28-34 in the server's script
	eggFirst = 30,
	eggNext = {28, 34},
	eggsSearchFor = 3, -- they come with the yell, 15 yd from her
}
local icon = {
	volley = "Spell_Nature_InsectSwarm",
	leechingBite = "ability_poisonsting",
	eggHatch = "inv_egg_02",
}
local color = {
	volley = "Green",
	leechingBite = "Blue",
	eggHatch = "Red",
	eggSpawn = "Yellow",
}
-- Over each egg, its time left until it hatches (Plugins/WorldIcons.lua). The server spawns 2
-- Skitterweb Eggs (30008) with her yell; each kills itself 20 s later and a spider comes out
-- (boss_brood_queen_araxxna.cpp; in the logs, 19.4 s from one egg seen to the next one's
-- spider). One killed first loses its icon with its death. height: the default (the name point), not seen in game.
local eggIcon = { texture = "Interface\\Icons\\" .. icon.eggHatch, size = 1.5, height = nil }
local eggCount = 2
local eggsHatchAt = nil  --when the last pair hatches (GetTime)
local eggsFound = {}     --GUIDs of the pair that got their icon
local eggsFoundCount = 0

local syncName = {
	volley = "BroodQueenAraxxnaVolley"..module.revision,
	leechingBite = "BroodQueenAraxxnaLeechingBite"..module.revision,
	leechingBiteFade = "BroodQueenAraxxnaLeechingBiteFade"..module.revision,
	eggSpawn = "BroodQueenAraxxnaEggSpawn"..module.revision,
}

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_leechingBiteYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--trigger_leechingBiteOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_leechingBiteOther
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event")--trigger_leechingBiteFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event")--trigger_leechingBiteFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_leechingBiteFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")--trigger_volley
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event")--trigger_volley
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event")--trigger_volley
	
	self:RegisterEvent("CHAT_MSG_MONSTER_YELL")--trigger_eggSpawn
	
	self:ThrottleSync(5, syncName.volley)
	self:ThrottleSync(5, syncName.leechingBite)
	self:ThrottleSync(0, syncName.leechingBiteFade)
	self:ThrottleSync(5, syncName.eggSpawn)
end

function module:OnEngage()
	if self.db.profile.volley then
		self:Ability("volley"):IntervalBar(L["bar_volley"], timer.volley[1], timer.volley[2], icon.volley, true, color.volley)
	end
	if self.db.profile.egg then
		self:Ability("egg"):Bar(L["bar_eggSpawn"], timer.eggFirst, icon.eggHatch, true, color.eggSpawn)
		self:Ability("egg"):Countdown(L["bar_eggSpawn"], timer.eggFirst)
	end
end

function module:OnDisengage()
end

function module:CHAT_MSG_MONSTER_YELL(msg, sender)
	if msg == L["trigger_engage"] then
		module:SendEngageSync()
	elseif msg == L["trigger_eggSpawn"] then
		self:Sync(syncName.eggSpawn)
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_volley"]) then
		self:Sync(syncName.volley)
	
	elseif msg == L["trigger_leechingBiteYou"] then
		self:Sync(syncName.leechingBite .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_leechingBiteOther"]) then
		local _,_, leechingBiteTarget, _ = string.find(msg, L["trigger_leechingBiteOther"])
		self:Sync(syncName.leechingBite .. " " .. leechingBiteTarget)
		
	elseif string.find(msg, L["trigger_leechingBiteFade"]) then
		local _,_, leechingBiteFadeTarget, _ = string.find(msg, L["trigger_leechingBiteFade"])
		if leechingBiteFadeTarget == "you" then leechingBiteFadeTarget = UnitName("Player") end
		self:Sync(syncName.leechingBiteFade .. " " .. leechingBiteFadeTarget)
		
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.volley and self.db.profile.volley then
		self:Volley()
	elseif sync == syncName.leechingBite and rest and self.db.profile.leechingbite then
		self:LeechingBite(rest)
	elseif sync == syncName.leechingBiteFade and rest and self.db.profile.leechingbite then
		self:LeechingBiteFade(rest)
	elseif sync == syncName.eggSpawn and self.db.profile.egg then
		self:EggSpawn()
	end
end


function module:Volley()
	self:Ability("volley"):IntervalBar(L["bar_volley"], timer.volley[1], timer.volley[2], icon.volley, true, color.volley)
	
	if UnitClass("Player") == "Shaman" then
		self:Ability("volley"):WarningSign(icon.volley, 0.7)
	end
end

function module:LeechingBite(rest)
	self:Ability("leechingbite"):DebuffBar("Leeching Bite", rest, rest..L["bar_leechingBite"], timer.leechingBite, icon.leechingBite, true, color.leechingBite)
end

function module:LeechingBiteFade(rest)
	self:RemoveBar(rest..L["bar_leechingBite"])
end

function module:EggSpawn()
	bwPlayerIsAttacking = nil
	if IsRaidLeader() or IsRaidOfficer() then
		if UnitClass("Player") ~= "Rogue" and UnitClass("Player") ~= "Druid" then
			if PlayerFrame.inCombat then
				bwPlayerIsAttacking = true
			end
			
			TargetByName(BigWigs:MobName("Skitterweb Egg"),true)
			if BigWigs:IsMob(UnitName("target"), "Skitterweb Egg") then
				SetRaidTarget("target",8)
			end
			TargetLastTarget()
			if bwPlayerIsAttacking then
				AttackTarget()
			end
		end
	end
	
	self:RemoveBar(L["bar_eggSpawn"])
	self:Ability("egg"):Bar(L["bar_eggHatch"], timer.eggHatch, icon.eggHatch, true, color.eggHatch)
	eggsHatchAt = GetTime() + timer.eggHatch
	eggsFound, eggsFoundCount = {}, 0
	if self:CanShowWorldIcons() and self.db.profile.worldicons ~= false then
		self:OnCreatureAppear("AraxxnaEggs", { "Skitterweb Egg" }, "EggAppears", timer.eggsSearchFor)
	end
	self:Ability("egg"):IntervalBar(L["bar_eggSpawn"], timer.eggNext[1], timer.eggNext[2], icon.eggHatch, true, color.eggSpawn)
	self:Ability("egg"):Message(L["msg_eggSpawn"], "Urgent", false, nil, false)
end

-- an egg of the pair just spawned: its icon, with the same end as the bar however late it
-- was found (self:OnCreatureAppear, Plugins/CreatureAppear.lua)
function module:EggAppears(guid)
	if not guid or eggsFound[guid] then return end
	local left = eggsHatchAt and eggsHatchAt - GetTime() or 0
	if left <= 0 then return end
	eggsFound[guid] = true
	eggsFoundCount = eggsFoundCount + 1
	eggIcon.countdown, eggIcon.countdownTotal = left, timer.eggHatch
	self:WorldIcon("egg" .. guid, guid, eggIcon, left + 0.5)
	if eggsFoundCount >= eggCount then self:CancelCreatureAppear("AraxxnaEggs") end
end

-- after a /reload in the fight (Reload.lua)
-- not kept: eggIcon, set for each icon
module:KeepOnReload(function(keep)
	eggsHatchAt = keep("eggsHatchAt", eggsHatchAt, "time")
	eggsFound = keep("eggsFound", eggsFound)
	eggsFoundCount = keep("eggsFoundCount", eggsFoundCount)
end)
