local module, L = BigWigs:ModuleDeclaration("Timbermaw Trash", "Timbermaw Hold")
local print = print or function(t) if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(tostring(t)) end end

-- module variables
module.revision = 30141
module.trashMod = true
module.enabletrigger = { "Withermaw Pathfinder", "Withermaw Shaman", "Withermaw Defiler", "Withermaw Ursa", "Corruption of Loktanag", "Tainted Mass",  "Son of Ursol", "Foulheart Trickster" }
module.toggleoptions = { "pathfinder_illumination", "shaman_blessing", "defiler_defiling", "defiler_defilingother", "defiler_defilingmark", "defiler_cloud", "ursa_command", "ursa_roar", -1, "corruption_boils", "corruption_euyonalia", "son_rage", -1, "trickster_siphon" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	pathfinder_illumination = "message sound",
	shaman_blessing = "message sound",
	defiler_defiling = "bar message sound countdown me",
	defiler_defilingother = "message sound me",
	defiler_cloud = "sound sign",
	ursa_command = "message sound",
	ursa_roar = "bar sound",
	corruption_boils = "message sound me",
	corruption_euyonalia = "bar message sound",
	son_rage = "message sound",
	trickster_siphon = "message sound me",
}

local _, playerClass = UnitClass("player")

-- module defaults
module.defaultDB = {
	pathfinder_illumination = false,
	shaman_blessing = true,
	defiler_defiling = true,
	defiler_defilingother = true,
	defiler_defilingmark = true,
	defiler_cloud = true,
	ursa_command = playerClass == "HUNTER",
	ursa_roar = true,
	corruption_boils = playerClass == "SHAMAN" or playerClass == "PRIEST" or playerClass == "PALADIN",
	corruption_euyonalia = true,
	son_rage = playerClass == "HUNTER",
	trickster_siphon = playerClass == "PALADIN" or playerClass == "PRIEST",
}
module.leaderOn = { ursa_command = true, corruption_boils = true, son_rage = true, trickster_siphon = true }

-- localization
L:RegisterTranslations("enUS", function()
	return {
		cmd = "TimbermawTrash",

		pathfinder_illumination_cmd = "pathfinder_illumination",
		pathfinder_illumination_name = "Cauterizing Illumination Alert",
		pathfinder_illumination_desc = "Warns when Withermaw Pathfinders gain their 8yd fire aura",

		shaman_blessing_cmd = "shaman_blessing",
		shaman_blessing_name = "Withermaw Blessing Alert",
		shaman_blessing_desc = "Warns when Withermaw Shamans apply their Blessing to others (physical damage immunity)",

		defiler_defiling_cmd = "defiler_defiling",
		defiler_defiling_name = "Withered Defiling Alert",
		defiler_defiling_desc = "Get a personal warning when a Withermaw Defiler puts Withered Defiling on you, and announce it to /say",

		defiler_defilingother_cmd = "defiler_defilingother",
		defiler_defilingother_name = "Withered Defiling Warning",
		defiler_defilingother_desc = "Get warnings about other players suffering from Withered Defiling",

		defiler_defilingmark_cmd = "defiler_defilingmark",
		defiler_defilingmark_name = "Withered Defiling Mark",
		defiler_defilingmark_desc = "Mark players suffering from Withered Defiling",

		defiler_cloud_cmd = "defiler_cloud",
		defiler_cloud_name = "Poison Cloud Alert",
		defiler_cloud_desc = "Warn when you are standing in a Poison Cloud cast by a Withermaw Defiler or Tainted Mass",

		ursa_command_cmd = "ursa_command",
		ursa_command_name = "Ursol's Command Alert",
		ursa_command_desc = "Warn when a Withermaw Ursa applies their buff aura (Frenzy dispel)",

		ursa_roar_cmd = "ursa_roar",
		ursa_roar_name = "Roar of the Ursa Alert",
		ursa_roar_desc = "Warns when a Withermaw Ursa begins to cast their aoe fear",

		corruption_boils_cmd = "corruption_boils",
		corruption_boils_name = "Black Boils Warning",
		corruption_boils_desc = "Warn when Corruption of Loktanag applies Black Boils so they can be cleansed",

		corruption_euyonalia_cmd = "corruption_euyonalia",
		corruption_euyonalia_name = "Euyonalia Alert",
		corruption_euyonalia_desc = "Cast bar and personal alert when you are afflicted by Euyonalia so you can distance before getting dispelled",

		son_rage_cmd = "son_rage",
		son_rage_name = "Ancient Rage Alert",
		son_rage_desc = "Warn when Son of Ursol frenzies",

		trickster_siphon_cmd = "trickster_siphon",
		trickster_siphon_name = "Foulheart Siphon Warning",
		trickster_siphon_desc = "Warn about victims of Foulheart Siphon (drain) by Foulheart Tricksters",


		trigger_pathfinder_illumination = "Withermaw Pathfinder .+ Cauterizing Illumination",
		msg_pathfinder_illumination = "Fire Aura around Pathfinder!",

		trigger_shaman_blessing = "^(.+) gains Withermaw Blessing",
		msg_shaman_blessing = "%s immune to physical - Purge!",

		trigger_defiler_defiling = "^(.+) ...? afflicted by Withered Defiling",
		msg_defiler_defiling = "Get out of the raid! - Withered Defiling",
		msg_defiler_defilingOther = "Withered Defiling on %s",
		bar_defiler_defiling = "Withered Defiling",
		say_defiler_defiling = "Don't be near me - Withered Defiling!",
		trigger_defiler_cloud = "You are afflicted by Poison Cloud",
		trigger_defiler_cloudTick = "You suffer (.+) Nature damage from Withermaw Defiler's Poison Cloud",
		warn_defiler_cloud = "MOVE",

		trigger_ursa_command = "Withermaw Ursa gains Ursol's Command",
		msg_ursa_command = "Ursa Buff Aura active - Tranq Shot!",
		trigger_ursa_roar = "Withermaw Ursa begins to perform Roar of the Ursa.",
		bar_ursa_roar = "Ursa Fear",

		trigger_corruption_boils = "^(.+) ...? afflicted by Black Boils",
		msg_corruption_boils = "Black Boils on %s - cleanse them!",
		trigger_corruption_euyonaliaCast = "Corruption of Loktanag begins to cast Euyonalia.",
		bar_corruption_euyonaliaCast = "AoE Disease",
		trigger_corruption_euyonalia = "You are afflicted by Euyonalia",
		msg_corruption_euyonalia = "You have Euyonalia - spreads on cleanse!",

		trigger_son_rage = "Son of Ursol gains Ancient Rage",
		msg_son_rage = "Bear Enrage - Tranq Shot!",

		trigger_trickster_siphon = "^(.+) ...? afflicted by Foulheart Siphon.",
		msg_trickster_siphon = "Drain on %s - dispel them!",
	}
end)

-- timer and icon variables
local timer = {
	defiler_defiling = 12,
	ursa_roar = 3,
	corruption_euyonaliaCast = 2,
}

local icon = {
	defiler_defiling = "Spell_Shadow_CreepingPlague",
	poisonCloud = "ABILITY_CREATURE_POISON_06",
	euyonalia = "Spell_Shadow_CallofBone",
	ursa_roar = "Ability_Druid_DemoralizingRoar",
}

local syncName = {
	defiler_defiling = "THDefilerDefiling" .. module.revision,
	corruption_boils = "THCorruptionBoils" .. module.revision,
	trickster_siphon = "THTricksterSiphon" .. module.revision,
	pathfinder_illumination = "THPathfinderIllumination" .. module.revision,
	ursa_command = "THUrsaCommand" .. module.revision,
	son_rage = "THSonRage" .. module.revision,
	shaman_blessing = "THShamanBlessing" .. module.revision,
	corruption_euyonaliaCast = "THCorruptionEuyonaliaCast" .. module.revision,
	ursa_roar = "THUrsaRoar" .. module.revision,
}

-- each monster by its casts (BigWigs.modulePrototype:MobCasts): its own bars, with its mark
local casts = {
	pathfinder_illumination = { spell = 52773, mob = "Withermaw Pathfinder", show = "PathfinderIllumination", option = "pathfinder_illumination", window = 1 },
	ursa_command = { spell = 52767, mob = "Withermaw Ursa", show = "UrsaCommand", option = "ursa_command", window = 1 },
	son_rage = { spell = 52761, mob = "Son of Ursol", show = "SonRage", option = "son_rage", window = 1 },
	shaman_blessing = { spell = 52789, mob = "Withermaw Shaman", on = "target", show = "ShamanBlessing", option = "shaman_blessing", window = 1 },
	corruption_euyonalia = { spell = 52794, mob = "Corruption of Loktanag", action = "START", show = "EuyonaliaCast", option = "corruption_euyonalia", seconds = timer.corruption_euyonaliaCast, window = 1 },
	ursa_roar = { spell = 52768, mob = "Withermaw Ursa", action = "START", show = "UrsaRoar", option = "ursa_roar", seconds = timer.ursa_roar, window = 1 },
}

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "AfflictionEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "AfflictionEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "AfflictionEvent")

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "EnemyBuffEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "EnemyBuffEvent")

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "CastEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "CastEvent")

	self:ThrottleSync(1, syncName.defiler_defiling)
	self:ThrottleSync(1, syncName.corruption_boils)
	self:ThrottleSync(1, syncName.trickster_siphon)
	self:ThrottleSync(1, syncName.pathfinder_illumination)
	self:ThrottleSync(1, syncName.ursa_command)
	self:ThrottleSync(1, syncName.son_rage)
	self:ThrottleSync(1, syncName.shaman_blessing)
	self:ThrottleSync(1, syncName.corruption_euyonaliaCast)
	self:ThrottleSync(1, syncName.ursa_roar)
	self:MobCasts(casts)
end

function module:OnSetup()
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:AfflictionEvent(msg)
	if string.find(msg, L["trigger_defiler_cloud"]) then
		self:PoisonCloud()
		return
	elseif string.find(msg, L["trigger_defiler_cloudTick"]) then
		self:PoisonCloud()
		return
	elseif self.db.profile.corruption_euyonalia and string.find(msg, L["trigger_corruption_euyonalia"]) then
		self:Ability("corruption_euyonalia"):Message(L["msg_corruption_euyonalia"], "Attention", true, "Alert")
		return
	end

	local _, _, player = string.find(msg, L["trigger_defiler_defiling"])
	if player then
		player = player == "You" and UnitName("player") or player
		self:Sync(syncName.defiler_defiling .. " " .. player)
		return
	end

	local _, _, player = string.find(msg, L["trigger_corruption_boils"])
	if player then
		player = player == "You" and UnitName("player") or player
		self:Sync(syncName.corruption_boils .. " " .. player)
		return
	end

	local _, _, player = string.find(msg, L["trigger_trickster_siphon"])
	if player then
		player = player == "You" and UnitName("player") or player
		self:Sync(syncName.trickster_siphon .. " " .. player)
		return
	end
end

function module:EnemyBuffEvent(msg)
	if string.find(msg, L["trigger_pathfinder_illumination"]) then
		self:Sync(syncName.pathfinder_illumination)
		return
	elseif string.find(msg, L["trigger_ursa_command"]) then
		self:Sync(syncName.ursa_command)
		return
	elseif string.find(msg, L["trigger_son_rage"]) then
		self:Sync(syncName.son_rage)
		return
	end
	local _, _, mob = string.find(msg, L["trigger_shaman_blessing"])
	if mob then
		self:Sync(syncName.shaman_blessing .. " " .. mob)
		return
	end
	local _, _, pet = string.find(msg, L["trigger_defiler_defiling"])
	if pet then
		self:Sync(syncName.defiler_defiling .. " " .. pet)
		return
	end
end

function module:CastEvent(msg)
	if string.find(msg, L["trigger_corruption_euyonaliaCast"]) then
		self:Sync(syncName.corruption_euyonaliaCast)
		return
	elseif string.find(msg, L["trigger_ursa_roar"]) then
		self:Sync(syncName.ursa_roar)
		return
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.defiler_defiling and rest then
		self:WitheredDefiling(rest)
		return
	end
	local _, _, player = string.find(sync, syncName.defiler_defiling .. "(.+)")
	if player then
		self:WitheredDefiling(player)
		return
	end
	if sync == syncName.corruption_boils and rest and self:IsOn("corruption_boils") then
		self:Ability("corruption_boils", rest):Message(string.format(L["msg_corruption_boils"],rest), "Attention")
		return
	end
	local _, _, player = string.find(sync, syncName.corruption_boils .. "(.+)")
	if player and self:IsOn("corruption_boils") then
		self:Ability("corruption_boils", player):Message(string.format(L["msg_corruption_boils"],player), "Attention")
		return
	end
	if sync == syncName.trickster_siphon and rest and self:IsOn("trickster_siphon") then
		self:Ability("trickster_siphon", rest):Message(string.format(L["msg_trickster_siphon"],rest), "Attention")
		return
	end
	local _, _, player = string.find(sync, syncName.trickster_siphon .. "(.+)")
	if player and self:IsOn("trickster_siphon") then
		self:Ability("trickster_siphon", player):Message(string.format(L["msg_trickster_siphon"],player), "Attention")
		return
	end

	if sync == syncName.pathfinder_illumination then
		self:MobSync(casts.pathfinder_illumination)
	elseif sync == syncName.ursa_command then
		self:MobSync(casts.ursa_command)
	elseif sync == syncName.son_rage then
		self:MobSync(casts.son_rage)
	elseif sync == syncName.shaman_blessing and rest then
		self:MobSync(casts.shaman_blessing, rest)
	elseif sync == syncName.corruption_euyonaliaCast then
		self:MobSync(casts.corruption_euyonalia)
	elseif sync == syncName.ursa_roar then
		self:MobSync(casts.ursa_roar)
	end
end

function module:PathfinderIllumination(guid, n, fresh)
	if fresh then self:Ability("pathfinder_illumination"):Message(self:MobLine(L["msg_pathfinder_illumination"], guid), "Urgent") end
end

function module:UrsaCommand(guid, n, fresh)
	if fresh then self:Ability("ursa_command"):Message(self:MobLine(L["msg_ursa_command"], guid), "Attention") end
end

function module:SonRage(guid, n, fresh)
	if fresh then self:Ability("son_rage"):Message(self:MobLine(L["msg_son_rage"], guid), "Urgent") end
end

-- guid: the one that gets it
function module:ShamanBlessing(guid, n, fresh, name)
	if not fresh then return end
	local text = string.format(L["msg_shaman_blessing"], guid and UnitName(guid) or name)
	self:Ability("shaman_blessing"):Message(self:MobLine(text, guid), "Attention", nil, "Alert")
end

function module:EuyonaliaCast(guid, n, fresh)
	self:Ability("corruption_euyonalia"):Bar(self:MobLine(L["bar_corruption_euyonaliaCast"], guid, n), timer.corruption_euyonaliaCast, icon.euyonalia, true, "Yellow")
	if fresh then self:Ability("corruption_euyonalia"):Sound("Beware") end
end

function module:UrsaRoar(guid, n, fresh)
	self:Ability("ursa_roar"):Bar(self:MobLine(L["bar_ursa_roar"], guid, n), timer.ursa_roar, icon.ursa_roar, true, "Cyan")
	if fresh then self:Ability("ursa_roar"):Sound("Alarm") end
end

function module:PoisonCloud()
	if not self.db.profile.defiler_cloud then return end

	self:Ability("defiler_cloud"):WarningSign(icon.poisonCloud, 1, false, L["warn_defiler_cloud"])
	self:Ability("defiler_cloud"):Sound("Info")
end

function module:WitheredDefiling(player)
	if player == UnitName("player") and self.db.profile.defiler_defiling then
		self:Ability("defiler_defiling"):Say("runaway"):OnYou(L["msg_defiler_defiling"], nil, "Important", true, "own")
		self:Ability("defiler_defiling"):Say("runaway"):Sound("RunAway")
		self:Ability("defiler_defiling"):Bar(L["bar_defiler_defiling"], timer.defiler_defiling, icon.defiler_defiling, true, "Red")
		self:Ability("defiler_defiling", player):Countdown(L["bar_defiler_defiling"], timer.defiler_defiling)
		BigWigs:SendChat(L["say_defiler_defiling"], "SAY")
	elseif self.db.profile.defiler_defilingother then
		self:Ability("defiler_defilingother", player):Message(string.format(L["msg_defiler_defilingOther"],player), "Urgent")
	end
	if self.db.profile.defiler_defilingmark then
		local markToUse = self:GetAvailableRaidMark(nil, nil, player)
		if markToUse then
			self:SetRaidTargetForPlayer(player, markToUse)
			self:ScheduleEvent("RemoveDefilingMark"..player, self.RestorePreviousRaidTargetForPlayer, timer.defiler_defiling, self, player)
		end
	end
end

function module:Test()
	self:Engage()

	-- test characters
	local player = UnitName("player")
	local raid1 = UnitName("raid1") or "Raid1"
	local raid2 = UnitName("raid2") or "Raid2"

	local events = {
		-- Pathfinders
		{ time = 2, func = function()
			local msg = "Withermaw Pathfinder is afflicted by Cauterizing Illumination."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", msg)
		end },

		-- Shamans
		{ time = 5, func = function()
			local msg = "Withermaw Shaman gains Withermaw Blessing."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", msg)
		end },

		-- Defilers
		{ time = 8, func = function()
			local msg = "You are afflicted by Withered Defiling."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", msg)
		end },
		{ time = 14, func = function()
			local msg = raid1.." is afflicted by Withered Defiling."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", msg)
		end },
		{ time = 14, func = function()
			local msg = "Pet is afflicted by Withered Defiling."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", msg)
		end },
		{ time = 14, func = function()
			local msg = raid2.." is afflicted by Withered Defiling."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", msg)
		end },

		{ time = 18, func = function()
			local msg = "You are afflicted by Poison Cloud."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", msg)
		end },
		{ time = 19, func = function()
			local msg = "You suffer 432 Nature damage from Withermaw Defiler's Poison Cloud."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", msg)
		end },

		-- Ursas
		{ time = 22, func = function()
			local msg = "Withermaw Ursa gains Ursol's Command."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", msg)
		end },
		{ time = 25, func = function()
			local msg = "Withermaw Ursa begins to perform Roar of the Ursa."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", msg)
		end },

		-- Ursas
		{ time = 28, func = function()
			local msg = raid2.." is afflicted by Black Boils."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", msg)
		end },
		{ time = 30, func = function()
			local msg = "You are afflicted by Black Boils."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", msg)
		end },
		{ time = 32, func = function()
			local msg = "Corruption of Loktanag begins to cast Euyonalia."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", msg)
		end },
		{ time = 34, func = function()
			local msg = "You are afflicted by Euyonalia."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", msg)
		end },

		-- Sons
		{ time = 37, func = function()
			local msg = "Son of Ursol gains Ancient Rage."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", msg)
		end },

		-- Tricksters
		{ time = 37, func = function()
			local msg = raid1.." is afflicted by Foulheart Siphon."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", msg)
		end },

		-- End of Test
		{ time = 40, func = function()
			print("Test: Disengage")
			module:Disengage()
		end },
	}

	-- Schedule each event
	for i, event in ipairs(events) do
		self:ScheduleEvent("TimbermawTrashTest" .. i, event.func, event.time)
	end

	self:Message(module.translatedName .. " test started", "Positive") -- no ability: the test
	return true
end

-- Test command: /run BigWigs:GetModule("Timbermaw Trash"):Test()
