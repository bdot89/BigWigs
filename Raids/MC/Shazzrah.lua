
local module, L = BigWigs:ModuleDeclaration("Shazzrah", "Molten Core")

module.revision = 30075
module.enabletrigger = module.translatedName
module.toggleoptions = {"counterspell", "curse", "deaden", "blink", "drawareas", "worldicons", "bosskill"}
module.countdownOn = { counterspell = true } -- it always had one
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	counterspell = "bar message sound sign countdown",
	curse = "bar message sound sign countdown for:curse",
	deaden = "bar message sound sign for:purge",
	blink = "bar message sound countdown",
}
-- on by default only for the classes that can remove Deaden Magic
local _, playerClass = UnitClass("player")
local function Casts()
	return not (UnitClass("Player") == "Warrior" or UnitClass("Player") == "Rogue" or UnitClass("Player") == "Hunter")
end
module.defaultDB = {
	worldicons = playerClass == "PRIEST" or playerClass == "SHAMAN", -- (not in leaderOn: like a big icon, for who can remove it)
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Shazzrah",

	counterspell_cmd = "counterspell",
	counterspell_name = "Counterspell Alert",
	counterspell_desc = "Warn for Counterspell",

	curse_cmd = "curse",
	curse_name = "Shazzrah's Curse Alert",
	curse_desc = "Warn for Shazzrah's Curse",

	deaden_cmd = "deaden",
	deaden_name = "Deaden Magic Alert",
	deaden_desc = "Warn for Deaden Magic",

	blink_cmd = "blink",
	blink_name = "Blink Alert",
	blink_desc = "Warn for Blink",

	worldicons_cmd = "worldicons",
	worldicons_name = "Deaden Magic World Icon",
	worldicons_desc = "Show the Deaden Magic icon over Shazzrah while he has it, with the time left (DucielPerf 1.4 and SuperWoW). On by default for priests and shamans, who can remove it. Needs the DucielPerf DLL 1.2 or newer; does nothing without it.",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Arcane Explosion range (20 yd) around Shazzrah for the whole fight. Needs the DucielPerf DLL; does nothing without it.",
	
	
	trigger_counterspell = "Shazzrah's Counterspell", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	trigger_counterspell2 = "Shazzrah interrupt", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_counterspellCd = "Counterspell CD",
	bar_counterspellSoon = "Counterspell Soon...",
	msg_counterspellSoon = "Counterspell in 3s - STOP CASTING NOW!",
	msg_counterspell = "Counterspell Done - Start Casting!",
	sign_stopCasting = "STOP CASTING",
	
	trigger_curse = "afflicted by Shazzrah's Curse.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_curse2 = "Shazzrah's Curse was resisted", --CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_curseCd = "Shazzrah's Curse CD",
	msg_curse = "Shazzrah's Curse - Decurse!",
	
	trigger_deaden = "Shazzrah gains Deaden Magic.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_deadenFade = "Deaden Magic fades from Shazzrah.", --CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_deadenCd = "Deaden Magic CD",
	bar_deadenDur = "Deaden Magic is UP!",
	msg_deaden = "Deaden Magic - Dispel it!",
	
	--there is no trigger blink
		--instead, checking for target change, if found, expecting a blink to have happenned
	bar_blinkCd = "Blink CD",
	bar_blinkSoon = "Blink Soon...",
	msg_blink = "Blink - Aggro Drop!",
} end)

local timer = {
	counterspellFirstCd = 14, --saw 14.703, supposed to be 15
	counterspellCd = 16, --saw 17.92, supposed to be 16,18
	counterspellSoon = 3,
	counterspellWarn = 3, --stop-casting warning + 3-2-1 countdown, this long before the CD bar ends
	
	curseFirstCd = 10, --saw 9.81, supposed to be 10
	curseCd =  20, --saw 19.926, supposed to be 20
	
	deadenFirstCd = 4.5, --saw 4.696, supposed to be 5
	deadenCd = {7,14}, -- saw 7.412, 10.423, supposed to be 7,14
	deadenDur = 30,

	blinkFirstCd = 25, --saw 30, supposed to be 25,30
	blinkCd = 30, --supposed to be 30,35
	blinkSoon = 5,
}
local icon = {
	counterspell = "Spell_Frost_IceShock",
	curse = "Spell_Shadow_AntiShadow",
	deaden = "Spell_Holy_SealOfSalvation",
	blink = "Spell_Arcane_Blink",
}
local color = {
	counterspellCd = "Orange",
	counterspellSoon = "Red",
	
	curseCd = "Magenta",
	
	deadenCd = "Cyan",
	deadenDur = "Blue",
	
	blinkCd = "White",
	blinkSoon = "Black",
}
local syncName = {
	counterspell = "ShazzrahCounterspell2"..module.revision,
	curse = "ShazzrahCurse"..module.revision,
	
	deaden = "ShazzrahDeadenMagicOn"..module.revision,
	deadenFade = "ShazzrahDeadenMagicOff"..module.revision,
	
	blink = "ShazzrahBlink2"..module.revision,
	enableCheckBlink = "ShazzrahCheckBlink"..module.revision,
}

local deadenStartTime = 0
local deadenEndTime = 0
local shazzTarget = nil

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_curse
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_curse
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_curse
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_deaden
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_deadenFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_counterspell, trigger_counterspell2
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_counterspell, trigger_counterspell2, trigger_curse2
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_counterspell, trigger_counterspell2, trigger_curse2
	
	
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --Deaden Magic world icon
	end

	self:ThrottleSync(5, syncName.counterspell)
	self:ThrottleSync(10, syncName.curse)
	
	self:ThrottleSync(5, syncName.deaden)
	self:ThrottleSync(0.1, syncName.deadenFade)
	
	self:ThrottleSync(10, syncName.enableCheckBlink)
	self:ThrottleSync(10, syncName.blink)
end

function module:OnSetup()
end

-- Deaden Magic (19714). With SuperWoW the cast gives his GUID; the icon then waits for
-- the buff to show on him, and goes when it is purged.
local DEADEN = 19714
local deadenAura = { spell = DEADEN, texture = "Interface\\Icons\\" .. icon.deaden }
-- The time left (DucielPerf 1.4) is counted from the cast only: he can cast it again while he has
-- it, and the combat log says nothing then, so without SuperWoW the icon has no time.
local deadenIcon = { spell = DEADEN, size = 2, aura = deadenAura, keepCountdown = true }
local deadenCastIcon = { spell = DEADEN, size = 2, aura = deadenAura, confirm = true, countdown = timer.deadenDur }

function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell ~= DEADEN or action ~= "CAST" or not BigWigs:IsMob(UnitName(caster), module.translatedName) then return end
	self:WorldIcon("deaden", caster, deadenCastIcon, timer.deadenDur)
end

-- Arcane Explosion (19712): instant, so drawn for the whole fight.
-- Spell.dbc radius 20 yd; hits in the logs stop at ~20 yd. Follows him through Blink.
local aeArea = { shape = "circle", radius = 20, r = 0.7, g = 0.3, b = 1, fill = 0.12, edge = 0.9 }
local aeDrawn = nil

-- retried every second until someone in the raid targets Shazzrah (needed to find him)
function module:ArcaneExplosionArea()
	if aeDrawn then
		self:CancelScheduledEvent("ShazzrahArcaneArea")
		return
	end
	aeDrawn = self:DrawArea("arcaneExplosion", module.translatedName, aeArea)
end

function module:OnEngage()
	deadenStartTime = 0
	deadenEndTime = 0
	shazzTarget = nil

	aeDrawn = nil
	if self:CanDrawAreas() and self.db.profile.drawareas ~= false then
		self:ScheduleRepeatingEvent("ShazzrahArcaneArea", self.ArcaneExplosionArea, 1, self)
		self:ArcaneExplosionArea()
	end
	
	if self.db.profile.counterspell then
		self:Ability("counterspell"):Bar(L["bar_counterspellCd"], timer.counterspellFirstCd, icon.counterspell, true, color.counterspellCd)
		
		if Casts() then
			self:Ability("counterspell"):DelayedBar(timer.counterspellFirstCd, L["bar_counterspellSoon"], timer.counterspellSoon, icon.counterspell, true, color.counterspellSoon)
		end
		self:StopCastingWarning(timer.counterspellFirstCd)
	end
	
	if self.db.profile.curse then
		self:Ability("curse"):Bar(L["bar_curseCd"], timer.curseFirstCd, icon.curse, true, color.curseCd)
		self:Ability("curse"):Countdown(L["bar_curseCd"], timer.curseFirstCd)
	end
	
	if self.db.profile.deaden then
		self:Ability("deaden"):Bar(L["bar_deadenCd"], timer.deadenFirstCd, icon.deaden, true, color.deadenCd)
	end
	
	if self.db.profile.blink then
		self:Ability("blink"):Bar(L["bar_blinkCd"], timer.blinkFirstCd, icon.blink, true, color.blinkCd)
		self:Ability("blink"):Countdown(L["bar_blinkCd"], timer.blinkFirstCd)
		
		self:DelayedSync(timer.blinkFirstCd - 5, syncName.enableCheckBlink)
		self:Ability("blink"):DelayedBar(timer.blinkFirstCd, L["bar_blinkSoon"], timer.blinkSoon, icon.blink, true, color.blinkSoon)
	end
end

function module:OnDisengage()
	aeDrawn = nil
	self:CancelScheduledEvent("ShazzrahArcaneArea")
	self:CancelDelayedSync(syncName.enableCheckBlink)
end

function module:Event(msg)
	if string.find(msg, L["trigger_counterspell"]) or string.find(msg, L["trigger_counterspell2"]) then
		self:Sync(syncName.counterspell)
	
	elseif string.find(msg, L["trigger_curse"]) or string.find(msg, L["trigger_curse2"]) then
		self:Sync(syncName.curse)
		
	elseif msg == L["trigger_deaden"] then
		self:Sync(syncName.deaden)
	
	elseif msg == L["trigger_deadenFade"] then
		self:Sync(syncName.deadenFade)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	-- the world icon has its own option
	if sync == syncName.deaden then
		self:WorldIcon("deaden", module.translatedName, deadenIcon, timer.deadenDur)
	elseif sync == syncName.deadenFade then
		self:RemoveWorldIcon("deaden")
	end

	if sync == syncName.counterspell and self.db.profile.counterspell then
		self:Counterspell()
	
	elseif sync == syncName.curse and self.db.profile.curse then
		self:Curse()
		
	elseif sync == syncName.deaden and self.db.profile.deaden then
		self:Deaden()
	elseif sync == syncName.deadenFade and self.db.profile.deaden then
		self:DeadenFade()
		
	elseif sync == syncName.enableCheckBlink and self.db.profile.blink then
		self:EnableCheckBlink()
	elseif sync == syncName.blink and self.db.profile.blink then
		self:Blink()
	end
end


-- Chromaggus-style "hide now" for casters, `delay` from now is the earliest Counterspell:
-- red message and a forced STOP CASTING sign 3 s before, a 3-2-1 voice countdown, and the
-- sign stays up through the Counterspell Soon window until the Counterspell lands.
function module:StopCastingWarning(delay)
	local casts = Casts()
	local warn = delay - timer.counterspellWarn
	self:AbilityFor("counterspell", nil, casts):DelayedMessage(warn, L["msg_counterspellSoon"], "Urgent", false, nil, false)
	self:AbilityFor("counterspell", nil, casts):DelayedWarningSign(warn, icon.counterspell, timer.counterspellWarn + timer.counterspellSoon + 1, "stop", true, L["sign_stopCasting"])
	self:AbilityFor("counterspell", nil, casts):Countdown(L["bar_counterspellCd"], delay)
end

function module:CancelStopCastingWarning()
	self:CancelDelayedMessage(L["msg_counterspellSoon"])
	self:CancelDelayedWarningSign(icon.counterspell, "stop")
	self:CancelCountdown(L["bar_counterspellCd"])
	self:RemoveWarningSign(icon.counterspell)
end

function module:Counterspell()
	self:CancelDelayedBar(L["bar_counterspellSoon"])
	self:CancelStopCastingWarning()
	
	self:RemoveBar(L["bar_counterspellSoon"])
	
	self:Ability("counterspell"):Bar(L["bar_counterspellCd"], timer.counterspellCd, icon.counterspell, true, color.counterspellCd)
	
	local casts = Casts()
	self:AbilityFor("counterspell", nil, casts):Message(L["msg_counterspell"], "Positive", false, nil, false)
	self:AbilityFor("counterspell", nil, casts):Sound("RaidWarning")
	if casts then
		self:Ability("counterspell"):DelayedBar(timer.counterspellCd, L["bar_counterspellSoon"], timer.counterspellSoon, icon.counterspell, true, color.counterspellSoon)
	end
	self:StopCastingWarning(timer.counterspellCd)
end

function module:Curse()
	self:Ability("curse"):Bar(L["bar_curseCd"], timer.curseCd, icon.curse, true, color.curseCd)
	self:Ability("curse"):Countdown(L["bar_curseCd"], timer.curseCd)
	
	self:AbilityFor("curse", nil, "curse"):Say("dispel"):Message(L["msg_curse"], "Important", false, nil, false)
	self:AbilityFor("curse", nil, "curse"):Say("dispel"):Sound("Info")
	self:AbilityFor("curse", nil, "curse"):WarningSign(icon.curse, 0.7)
end

function module:Deaden()
	self:RemoveBar(L["bar_deadenCd"])
	
	self:AbilityFor("deaden", nil, "purge"):Say("dispel"):Message(L["msg_deaden"], "Urgent", false, nil, false)
	self:AbilityFor("deaden", nil, "purge"):Say("dispel"):Sound("Info")
	self:AbilityFor("deaden", nil, "purge"):WarningSign(icon.deaden, timer.deadenDur)
	
	self:Ability("deaden"):Bar(L["bar_deadenDur"], timer.deadenDur, icon.deaden, true, color.deadenDur)
	deadenStartTime = GetTime()
end

function module:DeadenFade()
	self:RemoveBar(L["bar_deadenDur"])
	self:RemoveWarningSign(icon.deaden)
	
	deadenEndTime = GetTime()
	
	-- the cooldown runs from the cast: if the buff lasted longer, only the rest of the window is left
	local deadenUp = deadenEndTime - deadenStartTime
	local cdMin = timer.deadenCd[1] - deadenUp
	local cdMax = timer.deadenCd[2] - deadenUp
	if cdMin > 0 then
		self:Ability("deaden"):IntervalBar(L["bar_deadenCd"], cdMin, cdMax, icon.deaden, true, color.deadenCd)
	elseif cdMax > 0 then
		self:Ability("deaden"):Bar(L["bar_deadenCd"], cdMax, icon.deaden, true, color.deadenCd)
	end
end

function module:EnableCheckBlink()
	shazzTarget = nil
	self:WatchCreature("blink", "Shazzrah", { target = "CheckBlink" })
end

-- another target than the first one seen: a blink, most likely
function module:CheckBlink(shazzrah)
	if not shazzrah.targetName then return end
	if not shazzTarget then
		shazzTarget = shazzrah.targetName
	elseif shazzTarget ~= shazzrah.targetName then
		self:Sync(syncName.blink)
	end
end

function module:Blink()
	self:CancelWatchCreature("blink")
	self:CancelDelayedSync(syncName.enableCheckBlink)
	
	self:RemoveBar(L["bar_blinkCd"])
	self:CancelDelayedBar(L["bar_blinkSoon"])
	self:RemoveBar(L["bar_blinkSoon"])
	
	self:Ability("blink"):Bar(L["bar_blinkCd"], timer.blinkCd, icon.blink, true, color.blinkCd)
	self:Ability("blink"):Countdown(L["bar_blinkCd"], timer.blinkCd)
	self:Ability("blink"):Message(L["msg_blink"], "Important", false, nil, false)
	self:Ability("blink"):Sound("Alarm")
		
	self:DelayedSync(timer.blinkCd - 5, syncName.enableCheckBlink)
	self:Ability("blink"):DelayedBar(timer.blinkCd, L["bar_blinkSoon"], timer.blinkSoon, icon.blink, true, color.blinkSoon)
	
	shazzTarget = nil
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	deadenStartTime = keep("deadenStartTime", deadenStartTime, "time")
	deadenEndTime = keep("deadenEndTime", deadenEndTime, "time")
	shazzTarget = keep("shazzTarget", shazzTarget)
	aeDrawn = keep("aeDrawn", aeDrawn, "mine")
end)
