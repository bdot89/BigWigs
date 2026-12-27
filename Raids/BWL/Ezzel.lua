local module, L = BigWigs:ModuleDeclaration("Ezzel Darkbrewer", "Blackwing Lair")
local print = print or function(t) if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(tostring(t)) end end

-- module variables
module.revision = 30141
module.enabletrigger = module.translatedName
module.toggleoptions = { "charge", "chargemark", "groundline", "precharge", "chemicalRage", "acid", "transmute", "tongues", "worldicons", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	charge = "bar message sound sign me",
	precharge = "message sound",
	chemicalRage = "bar message sound",
	acid = "sound sign",
	transmute = "bar sound",
	tongues = "sound sign",
}

-- module defaults
module.defaultDB = {
	charge = true,
	chargemark = true,
	groundline = true,
	precharge = true,
	chemicalRage = true,
	acid = true,
	transmute = true,
	tongues = true,
	worldicons = true,
}

-- localization
L:RegisterTranslations("enUS", function()
	return {
		cmd = "EzzelDarkbrewer",

		charge_cmd = "charge",
		charge_name = "Charge Alert",
		charge_desc = "Alerts about incoming Charges",

		chargemark_cmd = "chargemark",
		chargemark_name = "Charge Mark",
		chargemark_desc = "Mark Charge victims with Triangle",

		groundline_cmd = "groundline",
		groundline_name = "Line to Charged Player",
		groundline_desc = "Draw a line on the ground from Ezzel to the player he is about to charge, until he charges. Needs SuperWoW and a DucielPerf DLL newer than 1.4; does nothing without them.",

		precharge_cmd = "precharge",
		precharge_name = "Charge Soon Alert",
		precharge_desc = "Warns a few seconds before an upcoming Charge",

		chemicalRage_cmd = "chemicalRage",
		chemicalRage_name = "Chemical Rage",
		chemicalRage_desc = "Shows a bar while the boss has 80% damage reduction",

		acid_cmd = "acid",
		acid_name = "Acid Alert",
		acid_desc = "Warns when you are standing in Acid",

		transmute_cmd = "transmute",
		transmute_name = "Transmute to Gold Alert",
		transmute_desc = "Warns when the boss begins to cast Transmute to Gold (wipe mechanic)",

		tongues_cmd = "tongues",
		tongues_name = "Curse of Tongues Alert",
		tongues_desc = "Shows an icon from 15% health until the boss begins to cast Transmute, as long as Curse of Tongues is not on the boss",

		worldicons_cmd = "worldicons",
		worldicons_name = "Transmute to Gold World Icon",
		worldicons_desc = "Show an icon over Ezzel while he casts Transmute to Gold, with the time left to kill him (longer with Curse of Tongues). No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

		trigger_charge = "Raka begins charging (.+)!",
		bar_charge = "Charge on %s",
		say_charge = "Charge On Me!",
		warn_charge = "HIDE",
		msg_chargeYou = "Charge on you - HIDE!",
		msg_preCharge = "Charge soon!",

		trigger_concussion = "Ezzel Darkbrewer .+ Concussion%.",
		msg_chemicalRage = "Chemical Rage - 80% damage reduction until Ezzel hits a pillar",
		bar_chemicalRage = "Damage Reduction active",

		trigger_acid = "You are afflicted by Acid Bomb",
		trigger_acidTick = "You suffer (.+) damage from Ezzel Darkbrewer's Acid Bomb",
		warn_acid = "ACID - MOVE",

		trigger_transmute = "Ezzel Darkbrewer begins to cast Transmute to Gold",
		bar_transmute = "Kill Boss",
		warn_tongues = "CoT missing!",
	}
end)

-- timer and icon variables
local timer = {
	charge = 8,
	transmute = 8,
}

local icon = {
	charge = "ABILITY_MOUNT_MOUNTAINRAM",
	chemicalRage = "Spell_Nature_AncestralGuardian",
	acid = "ABILITY_CREATURE_POISON_06",
	transmute = "SPELL_HOLY_HARMUNDEADAURA",
	tongues = "Spell_Shadow_CurseOfTounges",
}

-- over him while he casts it (Plugins/WorldIcons.lua)
local transmuteIcon = { texture = "Interface\\Icons\\" .. icon.transmute, size = 2.5 }

-- from him to the player he charges, while he prepares it (Plugins/GroundLines.lua)
local chargeLine = { width = 0.8, r = 1, g = 0.15, b = 0.1 }
local charging = nil -- his GUID, and the GUID of the charged player
local charged = nil

local syncName = {
	charge = "EzzelCharge" .. module.revision,
	concussion = "EzzelConcussion" .. module.revision,
	transmute = "EzzelTransmute" .. module.revision,
}

local spellId = {
	tongues = { 11719, 1714 }, -- ranks 2 and 1
	transmute = 30204,
	charge = 30205,
}

-- his GUID in the logs; FindEzzel reads the real one, which changes if he is spawned anew
local loggedGuid = "0xF13000FE7C279933"
local guid = {
	ezzel = loggedGuid,
}

local nextHealthThreshold = 80
local tonguesHealth = 15
local tonguesSign = nil -- the "CoT missing!" icon is asked for
local tonguesSounded = nil -- the sound was played for the current absence
local tonguesOver = nil -- Transmute has begun, the curse no longer matters
local testHealth = nil -- health given by Test(), there is no boss to read

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "AfflictionEvent")

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "CastEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "CastEvent")

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "EnemyDebuffEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "EnemyDebuffEvent")
	
	self:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE")
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --transmute, charge
	end

	self:ThrottleSync(3, syncName.charge)
	self:ThrottleSync(3, syncName.concussion)
	self:ThrottleSync(3, syncName.transmute)
end

function module:OnSetup()
end

function module:OnEngage()
	if self.core:IsModuleActive("Blackwing Alchemist", "Blackwing Lair") then
		self.core:DisableModule("Blackwing Alchemist", "Blackwing Lair")
	end

	nextHealthThreshold = 80
	tonguesSign, tonguesSounded, tonguesOver, testHealth = nil, nil, nil, nil
	guid.ezzel = loggedGuid
	self:FindEzzel()
	self:WatchCreature("boss", "Ezzel Darkbrewer", { health = "BossHealth" })
end

function module:OnDisengage()
end

-- told by his number or name around us (DucielPerf), else by the target (SuperWoW)
function module:FindEzzel()
	if BigWigsAreas and BigWigsAreas.FindNearbyCreatures then
		local found = BigWigsAreas:FindNearbyCreatures("Ezzel Darkbrewer", 100)
		if found[1] then
			guid.ezzel = found[1]
			return
		end
	end
	if SUPERWOW_VERSION and BigWigs:IsMob(UnitName("target"), "Ezzel Darkbrewer") then
		local _, targetGuid = UnitExists("target")
		guid.ezzel = targetGuid or guid.ezzel
	end
end

function module:AfflictionEvent(msg)
	if self.db.profile.acid and (string.find(msg, L["trigger_acid"]) or string.find(msg, L["trigger_acidTick"]) )then
		self:Ability("acid"):Sound("Info")
		-- one icon at a time: this one is urgent, the next check brings the other back
		self:HideTonguesSign()
		self:Ability("acid"):WarningSign(icon.acid, 1, false, L["warn_acid"])
	end
end

function module:CastEvent(msg)
	if string.find(msg, L["trigger_transmute"]) then
		self:Sync(syncName.transmute)
	end
end

-- The cast event gives the real length: 8 s, 12.8 or 16 with Curse of Tongues (logs).
function module:UNIT_CASTEVENT(caster, target, action, spell, castTime)
	if spell == spellId.charge then
		self:ChargeCast(caster, target, action, castTime)
		return
	end
	if spell ~= spellId.transmute then return end
	if action == "START" then
		self:TransmuteIcon(caster, castTime and castTime > 0 and castTime / 1000 or timer.transmute)
	elseif action == "CAST" or action == "FAIL" then
		self:RemoveWorldIcon("transmute")
	end
end

-- He targets the player when the cast begins and charges that one 8 s later, 10 with Curse of
-- Tongues: 29 charges out of 29 in the raid recordings. Once he has left, the line goes.
function module:ChargeCast(caster, target, action, castTime)
	if action == "START" and target and target ~= "" and target ~= caster then
		charging, charged = caster, target
		self:DrawLine("charge", caster, target, chargeLine, (castTime and castTime > 0 and castTime / 1000 or timer.charge) + 0.5)
	else
		self:RemoveLine("charge")
	end
end

-- false: he looks at someone else, this is not the charge we think
chargeLine.check = function()
	if not UnitExists(charging .. "target") then return nil end
	return UnitIsUnit(charging .. "target", charged) and true or false
end

function module:TransmuteIcon(who, seconds)
	transmuteIcon.countdown = seconds
	self:WorldIcon("transmute", who, transmuteIcon, seconds + 0.5)
end

function module:EnemyDebuffEvent(msg)
	if string.find(msg, L["trigger_concussion"]) then
		self:Sync(syncName.concussion)
	end
end

function module:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	local _, _, player = string.find(msg, L["trigger_charge"])
	if player then
		self:Sync(syncName.charge .. " " .. player)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.transmute then
		self:StopTongues()
		self:TransmuteToGold()
	elseif sync == syncName.concussion then
		self:RemoveBar(L["bar_chemicalRage"])
	elseif sync == syncName.charge and rest then
		self:Charge(rest)
	end
end

function module:TransmuteToGold()
	if not SUPERWOW_VERSION then -- (with it, the cast event)
		self:TransmuteIcon(module.translatedName, timer.transmute * BigWigs:GetCastTimeCoefficient(guid.ezzel))
	end
	if not self.db.profile.transmute then return end

	self:Ability("transmute"):Bar(L["bar_transmute"], timer.transmute * BigWigs:GetCastTimeCoefficient(guid.ezzel), icon.transmute)
	self:Ability("transmute"):Sound("Beware")
end

function module:Charge(player)
	if self.db.profile.charge then
		self:Ability("charge"):Bar(string.format(L["bar_charge"],player), timer.charge * BigWigs:GetCastTimeCoefficient(guid.ezzel), icon.charge)
		if player == UnitName("player") then
			self:Ability("charge", player):Say("runaway"):OnYou(L["msg_chargeYou"], nil, "Important", true)
			self:Ability("charge", player):WarningSign(icon.charge, 4, true, L["warn_charge"])
			self:Ability("charge", player):Say("runaway"):Sound("RunAway")
			BigWigs:SendChat(L["say_charge"], "SAY")
		else
			self:Ability("charge", player):Sound("Alarm")
		end
	end

	if self.db.profile.chargemark then
		self:SetRaidTargetForPlayer(player, "Triangle")
		self:ScheduleEvent("RemoveChargeMark", self.RestoreInitialRaidTargetForPlayer, timer.charge * BigWigs:GetCastTimeCoefficient(guid.ezzel), self, player)
	end

	if self.db.profile.chemicalRage then
		self:Ability("chemicalRage"):CounterBar(L["bar_chemicalRage"], 80, icon.chemicalRage, nil, nil, nil, "%d%%", true, "Cyan")
		self:Ability("chemicalRage"):Message(L["msg_chemicalRage"], "Core", nil, false)
	end
end

function module:BossHealth(boss)
	guid.ezzel = boss.guid or guid.ezzel
	self:CheckBossHealth()
end

function module:CheckBossHealth(testValue)
	testHealth = testValue or testHealth
	local percent = BigWigs:GetHealthPercent(guid.ezzel)
	if not percent then
		self:FindEzzel()
		percent = BigWigs:GetHealthPercent(guid.ezzel) or testHealth
	end
	self:CheckTongues(percent)
	if not percent then return end

	-- his curse has no event: looked at every 0.5 s, only while it matters
	if percent > tonguesHealth or tonguesOver then
		self:CancelScheduledEvent("CheckBossHealth")
	elseif not self:IsEventScheduled("CheckBossHealth") then
		self:ScheduleRepeatingEvent("CheckBossHealth", self.CheckBossHealth, 0.5, self)
	end

	if percent < nextHealthThreshold then
		if self.db.profile.precharge then
			self:Ability("precharge"):Message(L["msg_preCharge"], "Attention")
		end
		nextHealthThreshold = nextHealthThreshold - 25
	end
	-- no more charges to announce so close to Transmute
	if percent <= tonguesHealth then
		nextHealthThreshold = 0
	end
end

function module:HasTongues()
	for _, id in ipairs(spellId.tongues) do
		if BigWigs:AuraIsPresent(guid.ezzel, id) then return true end
	end
	return false
end

-- Every 0.5 s from 15%: the icon stays until Transmute while the curse is missing. percent is
-- nil when the boss can't be read (too far): no icon then, and no new sound when he is back.
function module:CheckTongues(percent)
	if tonguesOver then return end
	-- (a dead boss has no curse either)
	if not percent or percent <= 0 or percent > tonguesHealth or not self.db.profile.tongues then
		self:HideTonguesSign()
		return
	end
	if self:HasTongues() then
		tonguesSounded = nil
		self:HideTonguesSign()
		return
	end

	-- longer than the time between two checks, each one starts it again; not forced: the
	-- charge icon goes over it
	self:Ability("tongues"):WarningSign(icon.tongues, 2, false, L["warn_tongues"])
	tonguesSign = true
	if not tonguesSounded then
		tonguesSounded = true
		self:Ability("tongues"):Sound("Alert")
	end
end

function module:HideTonguesSign()
	if tonguesSign then
		tonguesSign = nil
		self:RemoveWarningSign(icon.tongues)
	end
end

function module:StopTongues()
	tonguesOver = true
	self:HideTonguesSign()
end

function module:Test()
	BigWigs:ToggleActive(true)
	self:Engage()
	
	-- test characters
	local player = UnitName("player")
	local raid1 = UnitName("raid1") or "Raid1"
	local raid2 = UnitName("raid2") or "Raid2"
	
	local events = {
		-- Acid
		{ time = 2, func = function()
			local msg = "You are afflicted by Acid Bomb"
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", msg)
		end },
		{ time = 3, func = function()
			local msg = "You suffer 450 Nature damage from Ezzel Darkbrewer's Acid Bomb."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", msg)
		end },
		{ time = 4, func = function()
			local msg = "You suffer 0 Nature damage from Ezzel Darkbrewer's Acid Bomb. (405 absorbed)"
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", msg)
		end },

		-- Charge
		{ time = 7, func = function()
			print("Test: boss at 79% HP")
			self:CheckBossHealth(79)
		end },
		{ time = 8, func = function()
			local msg = "Ton'Raka begins charging "..raid1.."!"
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_RAID_BOSS_EMOTE", msg)
		end },
		{ time = 17, func = function()
			local msg = "Ezzel Darkbrewer is afflicted by Concussion."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", msg)
		end },
		{ time = 21, func = function()
			print("Test: boss at 54% HP")
			self:CheckBossHealth(54)
		end },
		{ time = 22, func = function()
			local msg = "Ton'Raka begins charging "..player.."!"
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_RAID_BOSS_EMOTE", msg)
		end },
		{ time = 31, func = function()
			local msg = "Ezzel Darkbrewer gains Concussion."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", msg)
		end },

		-- Transmute
		{ time = 33, func = function()
			print("Test: boss at 14% HP")
			self:CheckBossHealth(14)
		end },
		{ time = 34, func = function()
			local msg = "Ezzel Darkbrewer begins to cast Transmute to Gold."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", msg)
		end },

		-- End of Test
		{ time = 44, func = function()
			print("Test: Disengage")
			module:Disengage()
		end },
	}
	
	-- Schedule each event
	for i, event in ipairs(events) do
		self:ScheduleEvent("EzzelTest" .. i, event.func, event.time)
	end

	self:Message(module.translatedName .. " test started", "Positive") -- no ability: the test
	return true
end

-- Test command: /run BigWigs:GetModule("Ezzel Darkbrewer"):Test()

-- after a /reload in the fight (Reload.lua)
-- not kept: transmuteIcon, set for each icon
module:KeepOnReload(function(keep)
	charging = keep("charging", charging)
	charged = keep("charged", charged)
	guid = keep("guid", guid)
	nextHealthThreshold = keep("nextHealthThreshold", nextHealthThreshold)
	tonguesSign = keep("tonguesSign", tonguesSign, "mine")
	tonguesSounded = keep("tonguesSounded", tonguesSounded, "mine")
	tonguesOver = keep("tonguesOver", tonguesOver)
	testHealth = keep("testHealth", testHealth, "mine")
end)
