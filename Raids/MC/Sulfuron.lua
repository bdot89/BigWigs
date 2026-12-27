
local module, L = BigWigs:ModuleDeclaration("Sulfuron Harbinger", "Molten Core")

module.revision = 30078
module.enabletrigger = module.translatedName
module.toggleoptions = {"heal", "knockback", "flamespear", "inspire", "shadowwordpain", "immolate", "adds", "drawareas", "worldicons", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	heal = "bar message sound sign for:interrupt",
	knockback = "bar countdown",
	flamespear = "bar",
	inspire = "bar message sound",
	shadowwordpain = "message sound sign for:magic",
	immolate = "message sound sign for:magic",
	adds = "message sound",
}
module.wipemobs = {"Flamewaker Priest"}

L:RegisterTranslations("enUS", function() return {
	cmd = "Sulfuron",

	knockback_cmd = "knockback",
	knockback_name = "Hand of Ragnaros Alert",
	knockback_desc = "Warn for Hand of Ragnaros",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Hand of Ragnaros range (10 yd) around Sulfuron from 3 s before it is due until it lands. Needs the DucielPerf DLL; does nothing without it.",

	worldicons_cmd = "worldicons",
	worldicons_name = "Dark Mending World Icon",
	worldicons_desc = "Show an icon over each Flamewaker Priest while it casts Dark Mending, with the time left to interrupt it. Needs SuperWoW, which tells which priest casts. No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

	heal_cmd = "heal",
	heal_name = "Dark Mending Alert",
	heal_desc = "Warn for Dark Mending",
	
	flamespear_cmd = "flamespear",
	flamespear_name = "Flame Spear Alert",
	flamespear_desc = "Warn for Flame Spear",
	
	inspire_cmd = "inspire",
	inspire_name = "Inspire Alert",
	inspire_desc = "Warn for Inspire",
	
	shadowwordpain_cmd = "shadowwordpain",
	shadowwordpain_name = "Shadow word: Pain Alert",
	shadowwordpain_desc = "Warn for Shadow word: Pain",
	
	immolate_cmd = "immolate",
	immolate_name = "Immolate Alert",
	immolate_desc = "Warn for Immolate",
	
	adds_cmd = "adds",
	adds_name = "Add Dies Alert",
	adds_desc = "Warn for Adds Deaths",
	
	
	trigger_handOfRagnaros = "afflicted by Hand of Ragnaros.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	bar_handOfRagnarosCd = "Hand of Ragnaros CD",
	bar_handOfRagnarosDur = "Hand of Ragnaros Stun",
	
	trigger_darkMending = "Flamewaker Priest begins to cast Dark Mending.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF
	bar_darkMending = "Dark Mending",
	msg_darkMending = "Dark Mending - Interrupt!",
	
	trigger_flameSpear = "Sulfuron Harbinger begins to perform Flame Spear.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_flameSpearCd = "Flame Spear CD",
	bar_flameSpearCast = "Flame Spear!",
	
	trigger_inspire = "gains Inspire.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	bar_inspireDur = "Inspire",
	msg_inspire = "Inspire - Attack Speed +100%, Damage +25%, Damage Taken -30%", --OctoWoW adds the -30% (spell 44059)
	
	trigger_shadowWordPain = "^(.+) is afflicted by Shadow Word: Pain.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_shadowWordPainYou = "You are afflicted by Shadow Word: Pain.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	msg_shadowWordPain = "Shadow Word: Pain - Dispel!",
	
	trigger_immolate = "^(.+) is afflicted by Immolate.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_immolateYou = "You are afflicted by Immolate.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	msg_immolate = "Immolate - Dispel!",
	
	msg_addDead = "/4 Flamewaker Priests Dead",

	bar_inspireCd = "Inspire CD",
} end)

local timer = {
	handOfRagnarosFirstCd = 6, -- MC Chronicle logs (Nov 2026, 10 pulls): 5.9-6.0 s after the pull; was 4
	handOfRagnarosCd = 12, -- logs (3 fights): 12.3-15 s between two, mostly ~14 (cycle = Dur + Cd)
	handOfRagnarosDur = 2,
	
	darkMendingCast = 2,
	
	flameSpearFirstCd = 2,
	flameSpearCd = {12,16},
	flameSpearCast = 1,
	
	inspireDur = 10,
	--OctoWoW: first at 12-13; Chronicle 10 kills (2026-12): 20.6-25.0 between casts (median 22.9)
	inspireFirstCd = 12,
	inspireCd = {10.5,15}, --after the 10 sec Inspire: 20.5-25 between casts
}
local icon = {
	handOfRagnaros = "Spell_Fire_Fireball",
	darkMending = "Spell_Shadow_ChillTouch",
	flameSpear = "Spell_Fire_FlameBlades",
	inspire = "ability_warrior_battleshout",
	shadowWordPain = "spell_shadow_shadowwordpain",
	immolate = "spell_fire_immolation",
}
-- over the priest that casts (Plugins/WorldIcons.lua): they all have the same name, only
-- the cast event tells which one, so there is none without SuperWoW
local DARK_MENDING = 19775
local mendingIcon = { texture = "Interface\\Icons\\" .. icon.darkMending, size = 2 }
local color = {
	handOfRagnarosCd = "Black",
	handOfRagnarosDur = "White",
	
	darkMendingCast = "Green",
	
	flameSpearCd = "Red",
	flameSpearCast = "Orange",
	
	inspire = "Blue",
	inspireCd = "Cyan",
}
local syncName = {
	handOfRagnaros = "SulfuronKnockback"..module.revision,
	darkMending = "SulfuronAddHeal"..module.revision,
	flameSpear = "SulfuronSpear"..module.revision,
	inspire = "SulfuronInspire"..module.revision,
	shadowWordPain = "SulfuronShadowWordPain"..module.revision,
	immolate = "SulfuronImmolate"..module.revision,
	addDead = "SulfuronAddDead"..module.revision,
}

local addDead = 0

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_handOfRagnaros, trigger_shadowWordPain
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_handOfRagnaros, trigger_shadowWordPain
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_handOfRagnaros, trigger_shadowWordPain
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "Event") --trigger_darkMending
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_flameSpear
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_inspire
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --mendingIcon
	end
	
	
	self:ThrottleSync(1, syncName.darkMending)
	self:ThrottleSync(5, syncName.handOfRagnaros)
	self:ThrottleSync(5, syncName.flameSpear)
	self:ThrottleSync(3, syncName.inspire)
	self:ThrottleSync(3, syncName.shadowWordPain)
	self:ThrottleSync(3, syncName.immolate)
	self:ThrottleSync(0.5, syncName.addDead)
	
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH") --addDead
end

function module:OnEngage()
	addDead = 0
	
	if self.db.profile.knockback then
		self:Ability("knockback"):Bar(L["bar_handOfRagnarosCd"], timer.handOfRagnarosFirstCd, icon.handOfRagnaros, true, color.handOfRagnarosCd)
		self:Ability("knockback"):Countdown(L["bar_handOfRagnarosCd"], timer.handOfRagnarosFirstCd)
	end
	if self.db.profile.flamespear then
		self:Ability("flamespear"):Bar(L["bar_flameSpearCd"], timer.flameSpearFirstCd, icon.flameSpear, true, color.flameSpearCd)
	end
	if self.db.profile.inspire then
		self:Ability("inspire"):Bar(L["bar_inspireCd"], timer.inspireFirstCd, icon.inspire, true, color.inspireCd)
	end
	self:ScheduleHandArea(timer.handOfRagnarosFirstCd)
end

-- Hand of Ragnaros (19780): Spell.dbc 10 yd around Sulfuron; hits in the logs stop
-- at ~10 yd. Drawn on him from HAND_EARLY s before it is due until it lands (or
-- HAND_LATE s after it was due, if it comes late).
local handArea = { shape = "circle", radius = 10, r = 1, g = 0.45, b = 0, fill = 0.15, edge = 0.9 }
local HAND_EARLY, HAND_LATE = 3, 3

function module:ScheduleHandArea(due)
	self:CancelScheduledEvent("SulfuronHandArea")
	self:ScheduleEvent("SulfuronHandArea", self.HandArea, math.max(due - HAND_EARLY, 0), self)
end
function module:HandArea()
	self:DrawArea("hand", module.translatedName, handArea, HAND_EARLY + HAND_LATE)
end

function module:OnDisengage()
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)

	if (BigWigs:IsMobDeath(msg, "Flamewaker Priest")) then
		addDead = addDead + 1
		if addDead <= 4 then
			self:Sync(syncName.addDead .. " " .. addDead)
		end
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_handOfRagnaros"]) then
		self:Sync(syncName.handOfRagnaros)
	
	elseif msg == L["trigger_darkMending"] then
		self:Sync(syncName.darkMending)
	
	elseif msg == L["trigger_flameSpear"] then
		self:Sync(syncName.flameSpear)
		
	elseif string.find(msg, L["trigger_inspire"]) then
		self:Sync(syncName.inspire)
		
	elseif msg == L["trigger_shadowWordPainYou"] then
		self:Sync(syncName.shadowWordPain)

	elseif msg == L["trigger_immolateYou"] then
		self:Sync(syncName.immolate)

	elseif string.find(msg, L["trigger_shadowWordPain"]) then
		local _,_, swpPerson, _ = string.find(msg, L["trigger_shadowWordPain"])
		for i=1,GetNumRaidMembers() do
			if UnitName("raid"..i) == swpPerson then
				self:Sync(syncName.shadowWordPain)
				break
			end
		end
		
	elseif string.find(msg, L["trigger_immolate"]) then
		local _,_, immolatePerson, _ = string.find(msg, L["trigger_immolate"])
		for i=1,GetNumRaidMembers() do
			if UnitName("raid"..i) == immolatePerson then
				self:Sync(syncName.immolate)
				break
			end
		end
	end
end


function module:UNIT_CASTEVENT(caster, target, action, spell, castTime)
	if spell ~= DARK_MENDING then return end
	if action == "START" then
		local seconds = castTime and castTime > 0 and castTime / 1000 or timer.darkMendingCast
		mendingIcon.countdown = seconds
		self:WorldIcon("mending" .. caster, caster, mendingIcon, seconds + 0.5)
		self:MobCast(caster, seconds, L["bar_darkMending"], L["msg_darkMending"]) -- (raid mark of the priest)
	elseif action == "CAST" or action == "FAIL" then -- (FAIL: interrupted, at once in the logs)
		self:RemoveWorldIcon("mending" .. caster)
		self:MobCastOver(caster, L["bar_darkMending"])
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.handOfRagnaros then
		self:HandOfRagnaros()
	
	elseif sync == syncName.darkMending and self.db.profile.heal then
		self:DarkMending()
	
	elseif sync == syncName.flameSpear and self.db.profile.flamespear then
		self:FlameSpear()
	
	elseif sync == syncName.inspire and self.db.profile.inspire then
		self:Inspire()
		
	elseif sync == syncName.shadowWordPain and self.db.profile.shadowwordpain then
		self:ShadowWordPain()
		
	elseif sync == syncName.immolate and self.db.profile.immolate then
		self:Immolate()
		
	elseif sync == syncName.addDead and rest and self.db.profile.adds then
		self:AddDead(rest)
	end
end


function module:HandOfRagnaros()
	self:RemoveBar(L["bar_handOfRagnarosCd"])
	
	if self.db.profile.knockback then
		self:Ability("knockback"):Bar(L["bar_handOfRagnarosDur"], timer.handOfRagnarosDur, icon.handOfRagnaros, true, color.handOfRagnarosDur)
		self:Ability("knockback"):DelayedBar(timer.handOfRagnarosDur, L["bar_handOfRagnarosCd"], timer.handOfRagnarosCd, icon.handOfRagnaros, true, color.handOfRagnarosCd)
		self:Ability("knockback"):Countdown(L["bar_handOfRagnarosCd"], timer.handOfRagnarosDur + timer.handOfRagnarosCd)
	end
	-- it landed: the range goes until shortly before the next one
	self:RemoveArea("hand")
	self:ScheduleHandArea(timer.handOfRagnarosDur + timer.handOfRagnarosCd)
end

function module:DarkMending()
	self:Ability("heal"):Bar(L["bar_darkMending"], timer.darkMendingCast, icon.darkMending, true, color.darkMendingCast)
	
	self:AbilityFor("heal", nil, "interrupt"):Say("interrupt"):MobCastMessage(L["msg_darkMending"], "Urgent", false, nil, false)
	self:AbilityFor("heal", nil, "interrupt"):Say("interrupt"):Sound("Info")
	self:AbilityFor("heal", nil, "interrupt"):WarningSign(icon.darkMending, 0.7)
end

function module:FlameSpear()
	self:RemoveBar(L["bar_flameSpearCd"])
	
	self:Ability("flamespear"):Bar(L["bar_flameSpearCast"], timer.flameSpearCast, icon.flameSpear, true, color.flameSpearCast)
	self:Ability("flamespear"):DelayedIntervalBar(timer.flameSpearCast, L["bar_flameSpearCd"], timer.flameSpearCd[1], timer.flameSpearCd[2], icon.flameSpear, true, color.flameSpearCd)
end

function module:Inspire()
	self:RemoveBar(L["bar_inspireCd"])
	self:CancelDelayedBar(L["bar_inspireCd"])

	self:Ability("inspire"):Bar(L["bar_inspireDur"], timer.inspireDur, icon.inspire, true, color.inspire)
	self:Ability("inspire"):DelayedIntervalBar(timer.inspireDur, L["bar_inspireCd"], timer.inspireCd[1], timer.inspireCd[2], icon.inspire, true, color.inspireCd)
	self:Ability("inspire"):Message(L["msg_inspire"], "Attention", false, nil, false)
end

function module:ShadowWordPain()
	self:AbilityFor("shadowwordpain", nil, "magic"):Say("dispel"):Message(L["msg_shadowWordPain"], "Important", false, nil, false)
	self:AbilityFor("shadowwordpain", nil, "magic"):Say("dispel"):Sound("Info")
	self:AbilityFor("shadowwordpain", nil, "magic"):WarningSign(icon.shadowWordPain, 0.7)
end

function module:Immolate()
	self:AbilityFor("immolate", nil, "magic"):Say("dispel"):Message(L["msg_immolate"], "Important", false, nil, false)
	self:AbilityFor("immolate", nil, "magic"):Say("dispel"):Sound("Info")
	self:AbilityFor("immolate", nil, "magic"):WarningSign(icon.immolate, 0.7)
end

function module:AddDead(rest)
	self:Ability("adds"):Message(rest..L["msg_addDead"], "Positive", false, nil, false)
end

-- after a /reload in the fight (Reload.lua)
-- not kept: mendingIcon, set for each icon
module:KeepOnReload(function(keep)
	addDead = keep("addDead", addDead)
end)
