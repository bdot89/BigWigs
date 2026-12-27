local module, L = BigWigs:ModuleDeclaration("Thaddius", "Naxxramas")
local feugen = AceLibrary("Babble-Boss-2.2")["Feugen"]
local stalagg = AceLibrary("Babble-Boss-2.2")["Stalagg"]

module.revision = 30091
module.enabletrigger = { module.translatedName, feugen, stalagg }
module.toggleoptions = { "power", "magneticPull", "manaburn", "tankthreat", -1, "phase", -1, "enrage", "selfcharge", "polarity", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	power = "bar message sound countdown",
	magneticPull = "bar sign countdown",
	manaburn = "message sound sign",
	phase = "bar message sound countdown",
	enrage = "bar message sound sign countdown",
	selfcharge = "bar message sound sign countdown",
	polarity = "bar message sound countdown",
}

module.defaultDB = {
	enrage = false,
	tankframeposx = 100,
	tankframeposy = 500,
}

L:RegisterTranslations("enUS", function()
	return {
		cmd = "Thaddius",

		power_cmd = "power",
		power_name = "Power Surge Alert",
		power_desc = "Warn for Stalagg's Power Surge",

		magneticPull_cmd = "magneticPull",
		magneticPull_name = "Magnetic Pull Alerts",
		magneticPull_desc = "Warn for Magnetic Pull",

		manaburn_cmd = "manaburn",
		manaburn_name = "Mana Burn Alerts",
		manaburn_desc = "Warn for Mana Burn",

		tankthreat_cmd = "tankthreat",
		tankthreat_name = "Tank Threat Status",
		tankthreat_desc = "Displays the threat of both tanks on Feugen and Stalagg so you aren't caught off guard on magnetic pull.",

		phase_cmd = "phase",
		phase_name = "Phase Alerts",
		phase_desc = "Warn for Phase transitions",

		enrage_cmd = "enrage",
		enrage_name = "Enrage Alert",
		enrage_desc = "Warn for Enrage",

		polarity_cmd = "polarity",
		polarity_name = "Polarity Shift Alert",
		polarity_desc = "Warn for polarity shifts",

		selfcharge_cmd = "selfcharge",
		selfcharge_name = "Charge Change Alert",
		selfcharge_desc = "Warn for your Positive/Negative charge changing.",


		trigger_engage = "Stalagg crush you!", --CHAT_MSG_MONSTER_YELL
		trigger_engage1 = "Feed you to master!", --CHAT_MSG_MONSTER_YELL

		trigger_powerSurge = "Stalagg gains Power Surge.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
		bar_powerSurge = "Power Surge",
		msg_powerSurge = "Power Surge on Stalagg!",

		bar_magneticPull = "Magnetic Pull",

		trigger_manaBurn = "Feugen's Static Field hits you for", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
		trigger_manaBurn2 = "You absorb Feugen's Static Field.", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
		msg_manaBurn = "Feugen Mana Burned You! 30 yards AoE",

		trigger_feugenDeadYell = "No... more... Feugen...", --CHAT_MSG_MONSTER_YELL
		trigger_stalaggDeadYell = "Master save me...", --CHAT_MSG_MONSTER_YELL

		trigger_3sec = "%s overloads!", --CHAT_MSG_RAID_BOSS_EMOTE
		bar_phase2 = "Thaddius Active",
		msg_positionReminder = "- - - - -  Thaddius  + + + + +",

		trigger_enrage = "Thaddius gains Berserk", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
		bar_enrage = "Enrage",
		msg_enrage = "Enrage!",
		msg_enrage60 = "Enrage in 60 seconds",
		msg_enrage10 = "Enrage in 10 seconds",

		posicontext = "Positive",
		negicontext = "Negative",

		positivetype = "Interface\\Icons\\Spell_ChargePositive",
		poswarn = "You changed to a Positive Charge!",
		negativetype = "Interface\\Icons\\Spell_ChargeNegative",
		negwarn = "You changed to a Negative Charge!",
		posfirst = "You are Positive - take your side!",
		negfirst = "You are Negative - take your side!",
		polaritytickbar = "Polarity tick",

		stayedpos = "You stayed Positive, don't move!",
		stayedneg = "You stayed Negative, don't move!",

		trigger_polarityShiftCast = "Thaddius begins to cast Polarity Shift.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
		bar_polarityShiftCast = "Polarity Shift Cast",
		msg_polarityShift = "Casting Polarity Shift!",

		trigger_polarityShiftAfflic = "Now YOU feel pain!", --CHAT_MSG_MONSTER_YELL
		bar_polarityShiftCd = "Polarity Shift CD",
	}
end)


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
	cmd = "Thaddius",
	
	power_cmd = "power",
	power_name = "能量涌动警报",
	power_desc = "斯塔拉格能量涌动时进行警告",
	
	magneticPull_cmd = "magneticPull",
	magneticPull_name = "磁性吸引警报",
	magneticPull_desc = "磁性吸引时进行警告",
	
	manaburn_cmd = "manaburn",
	manaburn_name = "静止力场警报",
	manaburn_desc = "静止力场时进行警告",
	
	phase_cmd = "phase",
	phase_name = "阶段警报",
	phase_desc = "阶段转换时进行警告",
	
	enrage_cmd = "enrage",
	enrage_name = "激怒警报",
	enrage_desc = "激怒出现时进行警告",

	polarity_cmd = "polarity",
	polarity_name = "极性转换警报",
	polarity_desc = "极性转换时进行警告",

	selfcharge_cmd = "selfcharge",
	selfcharge_name = "电荷变化警报",
	selfcharge_desc = "你的正/负电荷变化时进行警告。",

	
	trigger_engage = "斯塔拉格碾压你！", --CHAT_MSG_MONSTER_YELL
	trigger_engage1 = "喂你当主人！", --CHAT_MSG_MONSTER_YELL
	
	trigger_powerSurge = "斯塔拉格获得了能量涌动的效果。",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	bar_powerSurge = "能量涌动",
	msg_powerSurge = "斯塔拉格获得能量涌动！",
	
	bar_magneticPull = "磁性吸引",
	
	trigger_manaBurn = "费尔根的静止力场击中", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	trigger_manaBurn2 = "You absorb Feugen's Static Field.",--CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_manaBurn = "费尔根的静止力场！30码范围AOE",
	
	trigger_feugenDeadYell = "不...更多...费根...",--CHAT_MSG_MONSTER_YELL
	trigger_stalaggDeadYell = "主宰救救我吧...",--CHAT_MSG_MONSTER_YELL
	
	trigger_3sec = "%s 超载！",--CHAT_MSG_RAID_BOSS_EMOTE
	bar_phase2 = "塔迪乌斯激活",
	msg_positionReminder = "+ + + + +  塔迪乌斯  - - - - -",
	
	trigger_enrage = "塔迪乌斯获得了狂暴的效果。", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	bar_enrage = "狂暴",
	msg_enrage = "狂暴！",
	msg_enrage60 = "60秒后狂暴",
	msg_enrage10 = "10秒后狂暴",
	
	trigger_polarityShiftCast = "塔迪乌斯开始施放极性转化。", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_polarityShiftCast = "开始极性转换",
	msg_polarityShift = "正在施放极性转换！",
	
	trigger_polarityShiftAfflic = "现在你感到疼痛了！", --CHAT_MSG_MONSTER_YELL
	bar_polarityShiftCd = "极性转换倒计时",
} end )
-- raid mark of the monster in the bars and messages (Plugins/MobMarks.lua)
module.markedMobs = { feugen, stalagg }
module:MobText(L["bar_powerSurge"], stalagg)

local timer = {
	powerSurge = 10,
	magneticPull = 20.5,

	phase2 = 15, -- from the death of both adds (server script)
	phase2AfterEmote = 4, -- from the emote of the tesla coils
	revive = 5,

	enrage = 300,

	firstPolarity = { 11, 14.2 }, --saw 11, 14.2
	polarityShiftCd = 27, --{25,35},
	polarityShiftCast = 3,
	polarityTick = 5,
	polaritySettle = 1, -- after the shift: the charge still the same by then was kept
}
local icon = {
	powerSurge = "Spell_Shadow_UnholyFrenzy",
	magneticPull = "spell_nature_groundingtotem",

	phase2 = "Inv_misc_pocketwatch_01",

	enrage = "Spell_Shadow_UnholyFrenzy",

	polarityShift = "Spell_Nature_Lightning",
	positive = "Spell_ChargePositive",
	negative = "Spell_ChargeNegative",

	manaBurn = "Spell_Shadow_ManaBurn",

	hpBar = "spell_shadow_raisedead",
}
local color = {
	powerSurge = "Red",
	magneticPull = "Blue",

	phase = "Black",

	enrage = "White",

	polarityShiftCd = "Cyan",
	polarityShiftCast = "Green",

	hpBar = "Magenta"
}
local syncName = {
	powerSurge = "StalaggPower" .. module.revision,

	phase2 = "ThaddiusAddsDead" .. module.revision,

	teslaOverload = "ThaddiusTeslaOverload" .. module.revision,

	enrage = "ThaddiusEnrage" .. module.revision,

	feuganTankThreat = "feuganTankThreat" .. module.revision,
	stalaggTankThreat = "stalaggTankThreat" .. module.revision,

	polarityShiftCast = "ThaddiusPolarityShiftCast" .. module.revision,
	polarity = "ThaddiusPolarity" .. module.revision,
}

local phase2started = nil
local stalaggDead = nil -- time of its last death
local feugenDead = nil

module:RegisterYellEngage(L["trigger_engage"])
module:RegisterYellEngage(L["trigger_engage1"])

function module:OnEnable()
	self.threatWasListening = BigWigsThreat:IsListening()

	self:RegisterEvent("CHAT_MSG_MONSTER_YELL") --trigger_engage, trigger_engage1, trigger_feugenDeadYell, trigger_stalaggDeadYell, trigger_polarityShiftAfflic
	self:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE") --trigger_3sec
	self:RegisterEvent("PLAYER_AURAS_CHANGED")
	self:RegisterEvent("UNIT_AURA")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_polarityShiftCast
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_manaBurn, trigger_manaBurn2

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_powerSurge, trigger_enrage

	self:ThrottleSync(4, syncName.powerSurge)

	self:ThrottleSync(20, syncName.phase2)
	self:ThrottleSync(5, syncName.teslaOverload)

	self:ThrottleSync(10, syncName.enrage)
	self:ThrottleSync(5, syncName.polarityShiftCast)
	self:ThrottleSync(5, syncName.polarity)

	self:ThrottleSync(0.5, syncName.feuganTankThreat, true) -- the threat value changes all the time
	self:ThrottleSync(0.5, syncName.stalaggTankThreat, true)

	self.checkAuras = true
	self.shiftSettled = 0

	self:UpdateTankStatusFrame()
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")

	self.previousCharge = ""
end

function module:OnEngage()
	if self.db.profile.tankthreat then
		BigWigsThreat:StartListening()
		BigWigsThreat:EnableEventsForTank()
		self:RegisterEvent("BigWigs_ThreatUpdate", "ThreatUpdate")
	end

	phase2started = false

	self.previousCharge = ""

	stalaggDead = nil
	feugenDead = nil

	self.feugenHP = 100
	self.stalaggHP = 100
	self:TriggerEvent("BigWigs_StartHPBar", self, feugen, 100, "Interface\\Icons\\" .. icon.hpBar, true, color.hpBar) -- no ability: it has no option
	self:TriggerEvent("BigWigs_SetHPBar", self, feugen, 0)
	self:TriggerEvent("BigWigs_StartHPBar", self, stalagg, 100, "Interface\\Icons\\" .. icon.hpBar, true, color.hpBar) -- no ability: it has no option
	self:TriggerEvent("BigWigs_SetHPBar", self, stalagg, 0)

	self:WatchCreature("adds", { feugen, stalagg }, { health = "AddHealth" })

	if self.db.profile.magneticPull then
		self:Ability("magneticPull"):Bar(L["bar_magneticPull"], timer.magneticPull, icon.magneticPull, true, color.magneticPull)
		self:Ability("magneticPull"):Countdown(L["bar_magneticPull"], timer.magneticPull)
		self:ScheduleRepeatingEvent("MagneticPull", self.MagneticPull, timer.magneticPull, self)
	end
end

function module:OnDisengage()
	-- stop listening for tank threat updates when combat ends
	BigWigsThreat:DisableEventsForTank()
	if self.threatWasListening == false then
		BigWigsThreat:StopListening()
	end

	if self.tankStatusFrame then
		self.tankStatusFrame:Hide()
	end
end

function module:UpdateTankStatusFrame()
	if not self.db.profile.tankthreat then
		return
	end

	-- create frame if needed
	if not self.tankStatusFrame then
		self.tankStatusFrame = CreateFrame("Frame", "ThaddiusTankStatusFrame", UIParent)
		self.tankStatusFrame.module = self
		self.tankStatusFrame:SetWidth(250)
		self.tankStatusFrame:SetHeight(50)
		self.tankStatusFrame:ClearAllPoints()
		local s = self.tankStatusFrame:GetEffectiveScale()
		self.tankStatusFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", (self.db.profile.tankframeposx or 100) / s, (self.db.profile.tankframeposy or 500) / s)
		self.tankStatusFrame:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true,
			tileSize = 16,
			edgeSize = 16,
			insets = { left = 4, right = 4, top = 4, bottom = 4 }
		})
		self.tankStatusFrame:SetBackdropColor(0, 0, 0, 1)

		-- allow dragging
		self.tankStatusFrame:SetMovable(true)
		self.tankStatusFrame:EnableMouse(true)
		self.tankStatusFrame:RegisterForDrag("LeftButton")
		self.tankStatusFrame:SetScript("OnDragStart", function()
			this:StartMoving()
		end)
		self.tankStatusFrame:SetScript("OnDragStop", function()
			this:StopMovingOrSizing()

			local scale = this:GetEffectiveScale()
			this.module.db.profile.tankframeposx = this:GetLeft() * scale
			this.module.db.profile.tankframeposy = this:GetTop() * scale
		end)

		local font = "Fonts\\FRIZQT__.TTF"
		local fontSize = 9

		self.tankStatusFrame.feugen = self.tankStatusFrame:CreateFontString(nil, "ARTWORK")
		self.tankStatusFrame.feugen:SetFontObject(GameFontNormal)
		self.tankStatusFrame.feugen:SetPoint("TOPLEFT", self.tankStatusFrame, "TOPLEFT", 10, -10)
		self.tankStatusFrame.feugen:SetText("Feugen Tank:")
		self.tankStatusFrame.feugen:SetFont(font, fontSize)

		self.tankStatusFrame.feugenTank = self.tankStatusFrame:CreateFontString(nil, "ARTWORK")
		self.tankStatusFrame.feugenTank:SetFontObject(GameFontNormal)
		self.tankStatusFrame.feugenTank:SetPoint("TOP", self.tankStatusFrame, "TOP", 0, -10)
		self.tankStatusFrame.feugenTank:SetJustifyH("CENTER")
		self.tankStatusFrame.feugenTank:SetFont(font, fontSize)

		self.tankStatusFrame.feugenTankThreat = self.tankStatusFrame:CreateFontString(nil, "ARTWORK")
		self.tankStatusFrame.feugenTankThreat:SetFontObject(GameFontNormal)
		self.tankStatusFrame.feugenTankThreat:SetPoint("TOPRIGHT", self.tankStatusFrame, "TOPRIGHT", -10, -10)
		self.tankStatusFrame.feugenTankThreat:SetJustifyH("RIGHT")
		self.tankStatusFrame.feugenTankThreat:SetFont(font, fontSize)

		self.tankStatusFrame.stalagg = self.tankStatusFrame:CreateFontString(nil, "ARTWORK")
		self.tankStatusFrame.stalagg:SetFontObject(GameFontNormal)
		self.tankStatusFrame.stalagg:SetPoint("TOPLEFT", self.tankStatusFrame.feugen, "BOTTOMLEFT", 0, -10)
		self.tankStatusFrame.stalagg:SetText("Stalagg Tank:")
		self.tankStatusFrame.stalagg:SetFont(font, fontSize)

		self.tankStatusFrame.stalaggTank = self.tankStatusFrame:CreateFontString(nil, "ARTWORK")
		self.tankStatusFrame.stalaggTank:SetFontObject(GameFontNormal)
		self.tankStatusFrame.stalaggTank:SetPoint("TOP", self.tankStatusFrame.feugenTank, "BOTTOM", 0, -10)
		self.tankStatusFrame.stalaggTank:SetJustifyH("CENTER")
		self.tankStatusFrame.stalaggTank:SetFont(font, fontSize)

		self.tankStatusFrame.stalaggTankThreat = self.tankStatusFrame:CreateFontString(nil, "ARTWORK")
		self.tankStatusFrame.stalaggTankThreat:SetFontObject(GameFontNormal)
		self.tankStatusFrame.stalaggTankThreat:SetPoint("TOPRIGHT", self.tankStatusFrame.feugenTankThreat, "BOTTOMRIGHT", 0, -10)
		self.tankStatusFrame.stalaggTankThreat:SetJustifyH("RIGHT")
		self.tankStatusFrame.stalaggTankThreat:SetFont(font, fontSize)
	end
	self.tankStatusFrame:Show()

	self.tankStatusFrame.feugenTank:SetText(self.feugenTank or "?")

	if self.feugenTankThreat and type(self.feugenTankThreat) == "number" then
		-- divide by 1000 and round to 1 decimal
		self.tankStatusFrame.feugenTankThreat:SetText(string.format("%.1f k", self.feugenTankThreat / 1000))
	else
		self.tankStatusFrame.feugenTankThreat:SetText("?")
	end

	self.tankStatusFrame.stalaggTank:SetText(self.stalaggTank or "?")

	if self.stalaggTankThreat and type(self.stalaggTankThreat) == "number" then
		self.tankStatusFrame.stalaggTankThreat:SetText(string.format("%.1f k", self.stalaggTankThreat / 1000))
	else
		self.tankStatusFrame.stalaggTankThreat:SetText("?")
	end
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)

	if (BigWigs:IsMobDeath(msg, "Feugen")) then
		self:AddDied(feugen)
	elseif (BigWigs:IsMobDeath(msg, "Stalagg")) then
		self:AddDied(stalagg)
	end
end

-- An add gets up again 5 s after its death if the other one still lives: both must die within 5 s.
function module:AddDied(name)
	local now = GetTime()
	if name == feugen then
		feugenDead = now
	else
		stalaggDead = now
	end

	if feugenDead and stalaggDead and math.abs(feugenDead - stalaggDead) <= timer.revive then
		self:Sync(syncName.phase2)
	end
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L["trigger_feugenDeadYell"] then
		self:AddDied(feugen)
	elseif msg == L["trigger_stalaggDeadYell"] then
		self:AddDied(stalagg)
	elseif msg == L["trigger_polarityShiftAfflic"] then
		self:Sync(syncName.polarity)
	end
end

function module:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if msg == L["trigger_3sec"] then
		self:Sync(syncName.teslaOverload)
	end
end

function module:AddHealth(add)
	local health = math.ceil(add.percent)
	if add.name == feugen then self.feugenHP = health else self.stalaggHP = health end
	self:TriggerEvent("BigWigs_SetHPBar", self, add.name, 100 - health)
end

function module:ThreatUpdate(player, threat, perc, tank, melee)
	-- ignore other threat updates
	if not tank then
		return
	end

	local currentTarget = UnitName("target")
	if not currentTarget then
		return
	end

	if BigWigs:IsMob(currentTarget, feugen) then
		self:Sync(syncName.feuganTankThreat .. " " .. player .. " " .. threat)
	elseif BigWigs:IsMob(currentTarget, stalagg) then
		self:Sync(syncName.stalaggTankThreat .. " " .. player .. " " .. threat)
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_powerSurge"]) then
		self:Sync(syncName.powerSurge)

	elseif string.find(msg, L["trigger_manaBurn"]) or string.find(msg, L["trigger_manaBurn2"]) then
		if self.db.profile.manaburn then
			self:ManaBurn()
		end

	elseif string.find(msg, L["trigger_enrage"]) then
		self:Sync(syncName.enrage)

	elseif msg == L["trigger_polarityShiftCast"] then
		self:Sync(syncName.polarityShiftCast)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.feuganTankThreat and self.db.profile.tankthreat then
		local _, _, tankName, threat = string.find(rest, "(.+) (%d+)")
		if tankName and threat then
			self.feugenTank = tankName
			self.feugenTankThreat = tonumber(threat)
			self:UpdateTankStatusFrame()
		end
	elseif sync == syncName.stalaggTankThreat and self.db.profile.tankthreat then
		local _, _, tankName, threat = string.find(rest, "(.+) (%d+)")
		if tankName and threat then
			self.stalaggTank = tankName
			self.stalaggTankThreat = tonumber(threat)
			self:UpdateTankStatusFrame()
		end
	elseif sync == syncName.powerSurge and self.db.profile.power then
		self:PowerSurge()
	elseif sync == syncName.phase2 then
		self:Phase2()
	elseif sync == syncName.teslaOverload then
		self:ThreeSec()

	elseif sync == syncName.enrage and self.db.profile.enrage then
		self:Enrage()

	elseif sync == syncName.polarity then
		self:ExpectCharge(0)
		if self.db.profile.polarity then
			self:PolarityShift()
		end
	elseif sync == syncName.polarityShiftCast then
		self:ExpectCharge(timer.polarityShiftCast)
		if self.db.profile.polarity then
			self:PolarityShiftCast()
		end
	end
end

function module:PowerSurge()
	self:Ability("power"):Message(L["msg_powerSurge"], "Important", false, nil, false)
	self:Ability("power"):Bar(L["bar_powerSurge"], timer.powerSurge, icon.powerSurge, true, color.powerSurge)
	self:Ability("power"):Countdown(L["bar_powerSurge"], timer.powerSurge)
end

function module:MagneticPull()
	self:Ability("magneticPull"):WarningSign(icon.magneticPull, 0.7)
	self:Ability("magneticPull"):Bar(L["bar_magneticPull"], timer.magneticPull, icon.magneticPull, true, color.magneticPull)
	self:Ability("magneticPull"):Countdown(L["bar_magneticPull"], timer.magneticPull)
end

function module:ManaBurn()
	self:Ability("manaburn"):WarningSign(icon.manaBurn, 0.7)
	self:Ability("manaburn"):OnYou(L["msg_manaBurn"], nil, "Urgent")
	self:Ability("manaburn"):Sound("Beware")
end

function module:Phase2()
	phase2started = true

	self:TriggerEvent("BigWigs_StopHPBar", self, feugen)
	self:TriggerEvent("BigWigs_StopHPBar", self, stalagg)
	self:CancelWatchCreature("adds")
	self:CancelScheduledEvent("MagneticPull")
	self:RemoveBar(L["bar_magneticPull"])
	self:RemoveBar(L["bar_powerSurge"])

	if self.db.profile.phase then
		self:Ability("phase"):Bar(L["bar_phase2"], timer.phase2, icon.phase2, true, color.phase)
		self:Ability("phase"):Countdown(L["bar_phase2"], timer.phase2)
		self:Ability("phase"):Message(L["msg_positionReminder"])
	end
end

function module:ThreeSec()
	if phase2started == true then
		if self.db.profile.phase then
			self:RemoveBar(L["bar_phase2"])
			self:Ability("phase"):Bar(L["bar_phase2"], timer.phase2AfterEmote, icon.phase2, true, color.phase)
			self:Ability("phase"):Message(L["msg_positionReminder"])
		end

		if self.db.profile.enrage then
			self:Ability("enrage"):DelayedBar(timer.phase2AfterEmote, L["bar_enrage"], timer.enrage, icon.enrage, true, color.enrage)
			self:Ability("enrage"):Countdown(L["bar_enrage"], timer.phase2AfterEmote + timer.enrage)
			self:Ability("enrage"):DelayedMessage(timer.phase2AfterEmote + timer.enrage - 60, L["msg_enrage60"], "Urgent", false, nil, false)
			self:Ability("enrage"):DelayedMessage(timer.phase2AfterEmote + timer.enrage - 10, L["msg_enrage10"], "Important", false, nil, false)
		end

		if self.db.profile.polarity then
			self:Ability("polarity"):DelayedIntervalBar(3, L["bar_polarityShiftCd"], timer.firstPolarity[1], timer.firstPolarity[2], icon.polarityShift, true, color.polarityShiftCd)
			if not self.db.profile.phase then -- (said above)
				self:Ability("polarity"):Message(L["msg_positionReminder"])
			end
		end
	end
end

function module:Enrage()
	self:RemoveBar(L["bar_enrage"])
	self:CancelDelayedMessage(L["msg_enrage60"])
	self:CancelDelayedMessage(L["msg_enrage10"])

	self:Ability("enrage"):Message(L["msg_enrage"], "Important", false, nil, false)
	self:Ability("enrage"):Sound("Beware")
	self:Ability("enrage"):WarningSign(icon.enrage, 0.7)
end

function module:PolarityShiftCast()
	self:RemoveBar(L["bar_polarityShiftCd"])
	self:Ability("polarity"):Message(L["msg_polarityShift"], "Important", false, nil, false)
	self:Ability("polarity"):Bar(L["bar_polarityShiftCast"], timer.polarityShiftCast, icon.polarityShift, true, color.polarityShiftCast)
end

function module:PolarityShift()
	self:Ability("polarity"):Bar(L["bar_polarityShiftCd"], timer.polarityShiftCd, icon.polarityShift, true, color.polarityShiftCd)
	self:Ability("polarity"):Countdown(L["bar_polarityShiftCd"], timer.polarityShiftCd)
end

-- The polarity shifts in `delay` seconds. The old charge lasts 60 s: the player still has it
-- during the cast, and for a moment after the yell. So another charge than the last one told
-- is always new, and told at once; the same one is told as kept only once the shift has settled.
function module:ExpectCharge(delay)
	self.checkAuras = true
	self.shiftSettled = math.max(self.shiftSettled or 0, GetTime() + delay + timer.polaritySettle)
	-- (also if PLAYER_AURAS_CHANGED doesn't fire, which happens)
	self:ScheduleEvent("ThaddiusCheckCharge", self.CheckAuras, self.shiftSettled - GetTime(), self)
end

function module:PLAYER_AURAS_CHANGED(msg)
	self:CheckAuras()
end

function module:UNIT_AURA(unit)
	if not unit or unit == "player" then
		self:CheckAuras()
	end
end

function module:CheckAuras()
	if not self.db.profile.selfcharge then
		return
	end

	local same, other = nil, nil -- the last charge told, another one
	local i = 1
	local texture = UnitDebuff("player", i)
	while texture do
		if texture == self.previousCharge then
			same = texture
		elseif texture == L["positivetype"] or texture == L["negativetype"] then
			other = texture
		end
		i = i + 1
		texture = UnitDebuff("player", i)
	end

	if self.checkAuras then
		if not other and (not same or GetTime() < self.shiftSettled) then
			return
		end
	elseif not other or same or (self.previousCharge or "") == "" then
		-- nothing new: an old charge still fading, or one left from before the pull
		return
	end
	self:NewPolarity(other or same)
	self.checkAuras = false
end

function module:NewPolarity(chargeType)
	if self.db.profile.selfcharge then
		-- (a charge that was kept is told once the shift has settled)
		local tick = self.previousCharge == chargeType and timer.polarityTick - timer.polaritySettle or timer.polarityTick
		local first = (self.previousCharge or "") == ""
		-- (you have to move: large letters, with no sound but the voice; when you stay, the usual message)
		if not first and self.previousCharge ~= chargeType then
			if chargeType == L["positivetype"] then
				self:Ability("selfcharge"):WarningSign(icon.positive, 3, false, L["posicontext"])
				self:Ability("selfcharge"):OnYou(L["poswarn"], nil, "Positive", true, false)
				self:Ability("selfcharge"):Sound("PositiveSwitchSides")
			elseif chargeType == L["negativetype"] then
				self:Ability("selfcharge"):WarningSign(icon.negative, 3, false, L["negicontext"])
				self:Ability("selfcharge"):OnYou(L["negwarn"], nil, "Important", true, false)
				self:Ability("selfcharge"):Sound("NegativeSwitchSides")
			end
		elseif chargeType == L["positivetype"] then
			if not first then
				self:Ability("selfcharge"):Message(L["stayedpos"], "Positive", true, nil, false)
			else
				self:Ability("selfcharge"):OnYou(L["posfirst"], nil, "Positive", true, false)
			end
			self:Ability("selfcharge"):WarningSign(icon.positive, 3, false, L["posicontext"])
			self:Ability("selfcharge"):Sound("Positive")
		elseif chargeType == L["negativetype"] then
			if not first then
				self:Ability("selfcharge"):Message(L["stayedneg"], "Important", true, nil, false)
			else
				self:Ability("selfcharge"):OnYou(L["negfirst"], nil, "Important", true, false)
			end
			self:Ability("selfcharge"):WarningSign(icon.negative, 3, false, L["negicontext"])
			self:Ability("selfcharge"):Sound("Negative")
		end

		if chargeType == L["positivetype"] then
			self:Ability("selfcharge"):Bar(L["polaritytickbar"], tick, icon.positive, true, "blue")
			self:Ability("selfcharge"):Countdown(L["polaritytickbar"], tick)
		elseif chargeType == L["negativetype"] then
			self:Ability("selfcharge"):Bar(L["polaritytickbar"], tick, icon.negative, true, "red")
			self:Ability("selfcharge"):Countdown(L["polaritytickbar"], tick)
		end
	end
	self.previousCharge = chargeType
end

-- after a /reload in the fight (Reload.lua)
module.raidMarks = { previousCharge = "mine", checkAuras = "mine", shiftSettled = "mine", threatWasListening = "mine", ThaddiusCheckCharge = "mine" }
module:KeepOnReload(function(keep)
	phase2started = keep("phase2started", phase2started)
	stalaggDead = keep("stalaggDead", stalaggDead, "time")
	feugenDead = keep("feugenDead", feugenDead, "time")
end)
function module:OnReloaded()
	if self.feugenTank or self.stalaggTank then self:UpdateTankStatusFrame() end
end
