local module, L = BigWigs:ModuleDeclaration("Ley-Watcher Incantagos", "Karazhan")

-- module variables
module.revision = 30002
module.enabletrigger = module.translatedName
module.toggleoptions = { "leyline", "summonseeker", "summonwhelps", "affinity", "beam", "cursewarning", "proximity", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	leyline = "bar message sound countdown",
	summonseeker = "message sound",
	summonwhelps = "message sound",
	affinity = "bar message sound sign countdown",
	beam = "bar message sound sign countdown me",
	cursewarning = "message sound",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Tower of Karazhan"],
	AceLibrary("Babble-Zone-2.2")["Tower of Karazhan"],
}

-- module defaults
module.defaultDB = {
	leyline = true,
	summonseeker = true,
	summonwhelps = true,
	affinity = true,
	beam = true,
	cursewarning = true,
	proximity = true,
}

-- localization
L:RegisterTranslations("enUS", function()
	return {
		cmd = "Incantagos",

		leyline_cmd = "leyline",
		leyline_name = "Ley-Line Disturbance Alert",
		leyline_desc = "Warns when Ley-Watcher Incantagos casts Ley-Line Disturbance",

		summonseeker_cmd = "summonseeker",
		summonseeker_name = "Summon Ley-Seeker Alert",
		summonseeker_desc = "Warns when Ley-Watcher Incantagos summons Manascale Ley-Seeker",

		summonwhelps_cmd = "summonwhelps",
		summonwhelps_name = "Summon Whelps Alert",
		summonwhelps_desc = "Warns when Ley-Watcher Incantagos summons Manascale Whelps",

		affinity_cmd = "affinity",
		affinity_name = "Affinity Alert",
		affinity_desc = "Warns when players get an affinity that requires action",

		beam_cmd = "beam",
		beam_name = "Guided Ley-Beam Alert",
		beam_desc = "Warns when players are affected by Guided Ley-Beam",

		cursewarning_cmd = "cursewarning",
		cursewarning_name = "Curse of Manascale Warning",
		cursewarning_desc = "Warns when boss reaches 38%, as Curse of Manascale comes at 33%",

		proximity_cmd = "proximity",
		proximity_name = "Proximity Warning",
		proximity_desc = "Show Proximity Warning Frame",

		trigger_summonSeekerCast = "Watcher Incantagos begins to cast Summon Manascale Ley",
		msg_summonSeeker = "Manascale Ley-Seeker spawning in 2 sec!",

		trigger_summonWhelpsCast = "Watcher Incantagos begins to cast Summon Manascale Whelps",
		msg_summonWhelps = "Manascale Whelps spawning in 2 sec!",

		trigger_leyLineCast = "Watcher Incantagos begins to cast (.+)Line Disturbance",
		bar_leyLineCast = "Ley-Line Disturbance casting",
		bar_leyLineCD = "Next Possible Ley-Line Disturbance",
		msg_leyLine = "Ley-Line Disturbance casting!",

		trigger_greenAffinity = "gains Green Affinity",
		trigger_blackAffinity = "gains Black Affinity",
		trigger_redAffinity = "gains Red Affinity",
		trigger_blueAffinity = "gains Blue Affinity",
		trigger_manaAffinity = "gains Mana Affinity",
		trigger_crystalAffinity = "gains Crystal Affinity",

		msg_greenAffinity = "GREEN AFFINITY - Shamans and Druids handle this!",
		msg_blackAffinity = "BLACK AFFINITY - Priests and Warlocks handle this!",
		msg_redAffinity = "RED AFFINITY - Mages and Warlocks handle this!",
		msg_blueAffinity = "BLUE AFFINITY - Mages handle this!",
		msg_manaAffinity = "MANA AFFINITY - Mages and Druids handle this!",
		msg_crystalAffinity = "CRYSTAL AFFINITY - Warriors, Rogues, Paladins and Hunters handle this!",

		bar_greenAffinity = "Green Affinity (Shamans/Druids)",
		bar_blackAffinity = "Black Affinity (Priests/Warlocks)",
		bar_redAffinity = "Red Affinity (Mages/Warlocks)",
		bar_blueAffinity = "Blue Affinity (Mages)",
		bar_manaAffinity = "Mana Affinity (Mages/Druids)",
		bar_crystalAffinity = "Crystal Affinity (Melee/Hunters)",

		trigger_leyBeamGain = "^(.+) gain.? Guided Ley",
		trigger_leyBeamAfflicted = "afflicted by Guided Ley",
		msg_leyBeam = "LEY-BEAM on %s - AVOID THEM!",
		msg_leyBeamYou = "LEY-BEAM on YOU - GET AWAY FROM OTHERS!",
		msg_leyBeamSay = "Guided Ley-Beam on me! STAY AWAY!",

		msg_curseWarning = "38% - CURSE OF MANASCALE coming at 33%!",

		warningSign_beam = "IN BEAM, MOVE",
	}
end)

-- timer and icon variables
local timer = {
	leyLineCD = 30, -- in game: 30.0, 60.1, 90.1, 122.4 s after the pull (30 s in the server's script)
	leyLineCast = 3,
	affinity = 15,
	beam = 13, -- 10 sec duration, starts 3 sec after initial targeting buff
}

local icon = {
	leyLine = "Spell_Arcane_PortalIronForge",
	greenAffinity = "Spell_Nature_AbolishMagic",
	blackAffinity = "Spell_Shadow_ShadowBolt",
	redAffinity = "Spell_Fire_FlameBolt",
	blueAffinity = "Spell_Frost_FrostBolt02",
	manaAffinity = "Spell_Nature_StarFall",
	crystalAffinity = "INV_Sword_04",
	beam = "Spell_Arcane_StarFire",
}

local color = {
	leyLine = "Blue",
}

local syncName = {
	summonSeeker = "IncantagosSummonSeeker" .. module.revision,
	summonWhelps = "IncantagosSummonWhelps" .. module.revision,
	leyLine = "IncantagosLeyLine" .. module.revision,
	greenAffinity = "IncantagosGreenAffinity" .. module.revision,
	blackAffinity = "IncantagosBlackAffinity" .. module.revision,
	redAffinity = "IncantagosRedAffinity" .. module.revision,
	blueAffinity = "IncantagosBlueAffinity" .. module.revision,
	manaAffinity = "IncantagosManaAffinity" .. module.revision,
	crystalAffinity = "IncantagosCrystalAffinity" .. module.revision,
	beam = "IncantagosLeyBeam" .. module.revision,
}

-- Proximity Plugin
module.proximityYards = 11.11
module.proximitySilent = true

-- module functions
function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "BeginsCastEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "BeginsCastEvent")

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS", "BuffEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_BUFFS", "BuffEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_BUFFS", "BuffEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "BuffEvent")

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE")

	if SUPERWOW_VERSION then
		self:RegisterCastEventsForUnitName("Ley-Watcher Incantagos", "IncantagosCastEvent")
	end

	self:ThrottleSync(5, syncName.summonSeeker)
	self:ThrottleSync(5, syncName.summonWhelps)
	self:ThrottleSync(5, syncName.leyLine)
	self:ThrottleSync(20, syncName.greenAffinity)
	self:ThrottleSync(20, syncName.blackAffinity)
	self:ThrottleSync(20, syncName.redAffinity)
	self:ThrottleSync(20, syncName.blueAffinity)
	self:ThrottleSync(20, syncName.manaAffinity)
	self:ThrottleSync(20, syncName.crystalAffinity)
	self:ThrottleSync(2, syncName.beam)
end

function module:OnSetup()
	self.curseWarned = nil
	self.bossHealth = 100
end

function module:OnEngage()
	if self.db.profile.leyline then
		self:Ability("leyline"):Bar(L["bar_leyLineCD"], timer.leyLineCD, icon.leyLine, true, color.leyLine)
		self:Ability("leyline"):Countdown(L["bar_leyLineCD"], timer.leyLineCD)
	end

	if self.db.profile.proximity then
		self:Proximity()
	end

	self.curseWarned = nil
	self.bossHealth = 100

	-- Start health monitoring
	if self.db.profile.cursewarning then
		self:WatchCreature("boss", module.translatedName, { health = "BossHealth", every = 1 })
	end
end

function module:OnDisengage()
	self:RemoveProximity()
end

function module:IncantagosCastEvent(casterGuid, targetGuid, eventType, spellId, castTime)
	if eventType == "CHANNEL" and spellId == 51187 then
		if IsRaidLeader() or IsRaidOfficer() then
			SetRaidTarget(targetGuid, 8)
		end
	end
end

function module:BossHealth(boss)
	if boss.dead then return end
	self.bossHealth = math.ceil(boss.percent)

	if self.bossHealth <= 38 and not self.curseWarned then
		self.curseWarned = true
		if self.db.profile.cursewarning then -- (it can be turned off during the fight)
			self:Ability("cursewarning"):Message(L["msg_curseWarning"], "Important", nil, "Alarm")
		end
	end
end

function module:BeginsCastEvent(msg)
	if string.find(msg, L["trigger_summonSeekerCast"]) then
		self:Sync(syncName.summonSeeker)
	elseif string.find(msg, L["trigger_summonWhelpsCast"]) then
		self:Sync(syncName.summonWhelps)
	elseif string.find(msg, L["trigger_leyLineCast"]) then
		self:Sync(syncName.leyLine)
	end
end

function module:BuffEvent(msg)
	if string.find(msg, L["trigger_greenAffinity"]) then
		self:Sync(syncName.greenAffinity)
	elseif string.find(msg, L["trigger_blackAffinity"]) then
		self:Sync(syncName.blackAffinity)
	elseif string.find(msg, L["trigger_redAffinity"]) then
		self:Sync(syncName.redAffinity)
	elseif string.find(msg, L["trigger_blueAffinity"]) then
		self:Sync(syncName.blueAffinity)
	elseif string.find(msg, L["trigger_manaAffinity"]) then
		self:Sync(syncName.manaAffinity)
	elseif string.find(msg, L["trigger_crystalAffinity"]) then
		self:Sync(syncName.crystalAffinity)
	else
		local _, _, player = string.find(msg, L["trigger_leyBeamGain"])
		if player then
			if player == "You" then player = UnitName("player") end
			self:Sync(syncName.beam .. " " .. player)
		end
	end
end

function module:CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE(msg)
	if self.db.profile.beam and string.find(msg, L["trigger_leyBeamAfflicted"]) then
		self:Ability("beam"):WarningSign(icon.beam, 5, true, L["warningSign_beam"])
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.summonSeeker then
		self:SummonSeeker()
	elseif sync == syncName.summonWhelps then
		self:SummonWhelps()
	elseif sync == syncName.leyLine then
		self:LeyLine()
	elseif sync == syncName.greenAffinity and self.db.profile.affinity then
		self:GreenAffinity()
	elseif sync == syncName.blackAffinity and self.db.profile.affinity then
		self:BlackAffinity()
	elseif sync == syncName.redAffinity and self.db.profile.affinity then
		self:RedAffinity()
	elseif sync == syncName.blueAffinity and self.db.profile.affinity then
		self:BlueAffinity()
	elseif sync == syncName.manaAffinity and self.db.profile.affinity then
		self:ManaAffinity()
	elseif sync == syncName.crystalAffinity and self.db.profile.affinity then
		self:CrystalAffinity()
	elseif sync == syncName.beam and self.db.profile.beam then
		self:LeyBeamStarted(rest)
	end
end

function module:SummonSeeker()
	if self.db.profile.summonseeker then
		self:Ability("summonseeker"):Message(L["msg_summonSeeker"], "Attention")
	end
end

function module:SummonWhelps()
	if self.db.profile.summonwhelps then
		self:Ability("summonwhelps"):Message(L["msg_summonWhelps"], "Attention")
	end
end

function module:LeyLine()
	if self.db.profile.leyline then
		self:Ability("leyline"):Message(L["msg_leyLine"], "Important")
		self:RemoveBar(L["bar_leyLineCD"])
		self:Ability("leyline"):Bar(L["bar_leyLineCast"], timer.leyLineCast, icon.leyLine, true, color.leyLine)
		self:Ability("leyline"):Bar(L["bar_leyLineCD"], timer.leyLineCD, icon.leyLine, true, color.leyLine)
		self:Ability("leyline"):Countdown(L["bar_leyLineCD"], timer.leyLineCD)
	end
end

function module:GreenAffinity()
	self:Ability("affinity"):Message(L["msg_greenAffinity"], "Important", true, "Alarm")
	self:Ability("affinity"):WarningSign(icon.greenAffinity, 5, true, "SHAMAN/DRUID")
	self:Ability("affinity"):Bar(L["bar_greenAffinity"], timer.affinity, icon.greenAffinity)
	self:Ability("affinity"):Countdown(L["bar_greenAffinity"], timer.affinity)
end

function module:BlackAffinity()
	self:Ability("affinity"):Message(L["msg_blackAffinity"], "Important", true, "Alarm")
	self:Ability("affinity"):WarningSign(icon.blackAffinity, 5, true, "PRIEST/WARLOCK")
	self:Ability("affinity"):Bar(L["bar_blackAffinity"], timer.affinity, icon.blackAffinity)
	self:Ability("affinity"):Countdown(L["bar_blackAffinity"], timer.affinity)
end

function module:RedAffinity()
	self:Ability("affinity"):Message(L["msg_redAffinity"], "Important", true, "Alarm")
	self:Ability("affinity"):WarningSign(icon.redAffinity, 5, true, "MAGE/WARLOCK")
	self:Ability("affinity"):Bar(L["bar_redAffinity"], timer.affinity, icon.redAffinity)
	self:Ability("affinity"):Countdown(L["bar_redAffinity"], timer.affinity)
end

function module:BlueAffinity()
	self:Ability("affinity"):Message(L["msg_blueAffinity"], "Important", true, "Alarm")
	self:Ability("affinity"):WarningSign(icon.blueAffinity, 5, true, "MAGE")
	self:Ability("affinity"):Bar(L["bar_blueAffinity"], timer.affinity, icon.blueAffinity)
	self:Ability("affinity"):Countdown(L["bar_blueAffinity"], timer.affinity)
end

function module:ManaAffinity()
	self:Ability("affinity"):Message(L["msg_manaAffinity"], "Important", true, "Alarm")
	self:Ability("affinity"):WarningSign(icon.manaAffinity, 5, true, "MAGE/DRUID")
	self:Ability("affinity"):Bar(L["bar_manaAffinity"], timer.affinity, icon.manaAffinity)
	self:Ability("affinity"):Countdown(L["bar_manaAffinity"], timer.affinity)
end

function module:CrystalAffinity()
	self:Ability("affinity"):Message(L["msg_crystalAffinity"], "Important", true, "Alarm")
	self:Ability("affinity"):WarningSign(icon.crystalAffinity, 5, true, "MELEE")
	self:Ability("affinity"):Bar(L["bar_crystalAffinity"], timer.affinity, icon.crystalAffinity)
	self:Ability("affinity"):Countdown(L["bar_crystalAffinity"], timer.affinity)
end

function module:LeyBeamStarted(player)
	-- Combined self and other beam handling into one function
	if player == UnitName("player") then
		self:Ability("beam", player):Say("runaway"):OnYou(L["msg_leyBeamYou"], nil, "Important", true, "Alarm")
		self:Ability("beam", player):WarningSign(icon.beam, 3, true, L["msg_leyBeamYou"])
		BigWigs:SendChat(L["msg_leyBeamSay"], "SAY")
	else
		self:Ability("beam", player):Message(string.format(L["msg_leyBeam"], player), "Important")
	end

	-- Add a timer bar for the beam duration
	self:Ability("beam"):Bar(player .. ": " .. L["beam_name"], timer.beam, icon.beam)
	self:Ability("beam", player):Countdown(player .. ": " .. L["beam_name"], timer.beam)
end

function module:Test()
	-- Initialize module state
	self:OnSetup()
	self:Engage()

	local events = {
		-- First Ley-Line
		{ time = 4, func = function()
			print("Test: Ley-Watcher Incantagos begins to cast Ley-Line Disturbance")
			module:BeginsCastEvent("Ley-Watcher Incantagos begins to cast Ley-Line Disturbance.")
		end },
		{ time = 5, func = function()
			print("Test: You are afflicted by Guided Ley-Beam")
			module:CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE("You are afflicted by Guided Ley-Beam (1).")
		end },
		{ time = 6, func = function()
			print("Test: simulate cast event")
			if SUPERWOW_VERSION then
				local _, guid = UnitExists("player")
				module:IncantagosCastEvent(nil, guid, "CHANNEL", 51187, 0)
			end
		end },

		-- Summon Seeker
		{ time = 7, func = function()
			print("Test: Ley-Watcher Incantagos begins to cast Summon Manascale Ley-Seeker")
			module:BeginsCastEvent("Ley-Watcher Incantagos begins to cast Summon Manascale Ley-Seeker.")
		end },
		-- Ley-Beam
		{ time = 10, func = function()
			print("Test: " .. UnitName("player") .. " gains Guided Ley-Beam")
			module:BuffEvent(UnitName("player") .. " gains Guided Ley-Beam (1).")

			-- clear skull
			if IsRaidLeader() or IsRaidOfficer() then
				SetRaidTarget("player", 0)
			end
		end },
		{ time = 15, func = function()
			print("Test: Stormhide gains Guided Ley-Beam")
			module:BuffEvent("Stormhide gains Guided Ley-Beam (1).")
		end },

		{ time = 20, func = function()
			print("Test: You gain Guided Ley-Beam")
			module:BuffEvent("You gain Guided Ley-Beam (1).")
		end },

		-- Summon Whelps
		{ time = 25, func = function()
			print("Test: Ley-Watcher Incantagos begins to cast Summon Manascale Whelps")
			module:BeginsCastEvent("Ley-Watcher Incantagos begins to cast Summon Manascale Whelps.")
		end },

		-- Affinities
		{ time = 27, func = function()
			print("Test: Player1 gains Green Affinity")
			module:BuffEvent("Player1 gains Green Affinity (1).")
		end },
		{ time = 33, func = function()
			print("Test: Player1 gains Black Affinity")
			module:BuffEvent("Player1 gains Black Affinity (1).")
		end },
		{ time = 39, func = function()
			print("Test: Player1 gains Red Affinity")
			module:BuffEvent("Player1 gains Red Affinity (1).")
		end },
		{ time = 45, func = function()
			print("Test: Player1 gains Blue Affinity")
			module:BuffEvent("Player1 gains Blue Affinity (1).")
		end },
		{ time = 51, func = function()
			print("Test: Player1 gains Mana Affinity")
			module:BuffEvent("Player1 gains Mana Affinity (1).")
		end },
		{ time = 57, func = function()
			print("Test: Player1 gains Crystal Affinity")
			module:BuffEvent("Player1 gains Crystal Affinity (1).")
		end },

		-- Second Ley-Line
		{ time = 65, func = function()
			print("Test: Ley-Watcher Incantagos begins to cast Ley-Line Disturbance")
			module:BeginsCastEvent("Ley-Watcher Incantagos begins to cast Ley-Line Disturbance.")
		end },

		{ time = 70, func = function()
			print("Test: Disengage")
			module:Disengage()
		end },
	}

	-- Schedule each event at its absolute time
	for i, event in ipairs(events) do
		self:ScheduleEvent("IncantagosTest" .. i, event.func, event.time)
	end

	self:Message("Ley-Watcher Incantagos test started", "Positive") -- no ability: the test
	return true
end

-- /run local m=BigWigs:GetModule("Ley-Watcher Incantagos"); BigWigs:SetupModule("Ley-Watcher Incantagos");m:Test();
