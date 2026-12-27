local module, L = BigWigs:ModuleDeclaration("Twin Golems", "Molten Core")

-- module variables
module.revision = 30000
module.enabletrigger = { "Smoldaris", "Basalthar" }
module.multipleMobs = true -- the second death is the victory (Core: CheckForBossDeath)
module.toggleoptions = { "bulwark", "wrongtarget", "wrongnames", -1, "slam", "gout", "drawareas", "worldicons", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	bulwark = "bar message sound countdown",
	wrongtarget = "message sound sign",
	wrongnames = "message sound",
	slam = "bar message sound me",
	gout = "bar",
}

-- module defaults
module.defaultDB = {
	bulwark = true,
	wrongtarget = true,
	wrongnames = true,
	slam = true,
	gout = true,
	drawareas = true,
	worldicons = true,
}

module.markedMobs = { "Smoldaris", "Basalthar" } -- (raid mark beside their name)

-- localization
L:RegisterTranslations("enUS", function()
	return {
		cmd = "TwinGolems",

		bulwark_cmd = "bulwark",
		bulwark_name = "Molten Bulwark Alert",
		bulwark_desc = "Timer bar and target switch alert for Molten Bulwark (-95% damage taken, fire thorns)",

		drawareas_cmd = "drawareas",
		drawareas_name = "Draw Danger Areas",
		drawareas_desc = "Draw Basalthar's Wide Backhand zone (90 degrees, 10 yd behind him) for the whole fight. Smoldaris' Gout of Flame cone is drawn by the Areas plugin. Needs the DucielPerf DLL; does nothing without it.",

		worldicons_cmd = "worldicons",
		worldicons_name = "Molten Bulwark World Icon",
		worldicons_desc = "Show the Molten Bulwark icon over the golem that has it, with the time left. No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

		trigger_bulwarkGain = "^(.+) gains Molten Bulwark",
		trigger_bulwarkFade = "Molten Bulwark fades from (.+)%.",
		msg_switch = "SWITCH to %s",
		bar_bulwark = "%s Bulwark",

		wrongtarget_cmd = "wrongtarget",
		wrongtarget_name = "Wrong Target Alert",
		wrongtarget_desc = "Alert you while your target is the golem with Molten Bulwark (its tank is left alone)",

		wrongnames_cmd = "wrongnames",
		wrongnames_name = "Wrong Target Names",
		wrongnames_desc = "List the raid members who still target the golem with Molten Bulwark",

		msg_wrongTarget = "WRONG TARGET - %s has Bulwark, hit %s!",
		warn_wrongTarget = "WRONG TARGET",
		msg_wrongNames = "Still on %s: %s",

		slam_cmd = "slam",
		slam_name = "Crushing Slam Alert",
		slam_desc = "Cooldown bar and alert for Basalthar's Crushing Slam (5 sec stun, -50% armor on his tank)",

		gout_cmd = "gout",
		gout_name = "Gout of Flame Alert",
		gout_desc = "Bars for Smoldaris' Gout of Flame channel (700 Fire damage every second for 8 sec)",

		-- OctoWoW spell 47374: first at 14.3-17.8, then 16.3-19.1 apart
		trigger_slamYou = "You are afflicted by Crushing Slam",
		trigger_slamOther = "^(.+) is afflicted by Crushing Slam",
		-- a dodged/parried/blocked/missed/resisted/immune Slam leaves no debuff, only one of these
		-- ("Basalthar's Crushing Slam was dodged by X.", "... missed X.", "... fails. X is immune.");
		-- hit lines ("hits"/"crits") are left to the debuff line
		trigger_slamMiss = "^Basalthar's Crushing Slam [wmf]",
		bar_slamCd = "Crushing Slam CD",
		bar_slam = "%s stunned",
		msg_slam = "Crushing Slam on %s - stunned 5 sec, armor -50%%",

		-- OctoWoW spells 47377 (channel) / 47376 (tick): first at 10.1-13.8, then 11.3-16.5 apart
		trigger_goutGain = "Smoldaris gains Gout of Flame",
		trigger_goutHit = "Smoldaris's Gout of Flame",
		trigger_goutFade = "Gout of Flame fades from Smoldaris",
		bar_gout = "Gout of Flame",
		bar_goutCd = "Gout of Flame CD",
	}
end)

L:RegisterTranslations("zhCN", function()
	return {
		cmd = "TwinGolems",

		bulwark_cmd = "bulwark",
		bulwark_name = "熔火壁垒警报",
		bulwark_desc = "为熔火壁垒提供计时条和切换目标提示",

		trigger_bulwarkGain = "^(.+)获得了熔火壁垒的效果",
		trigger_bulwarkFade = "熔火壁垒效果从(.+)身上消失。",
		msg_switch = "切换攻击 %s",
		bar_bulwark = "%s 壁垒",
	}
end)

-- timer and icon variables
local timer = {
	-- OctoWoW: always 15 sec. Basalthar has it on the pull; Smoldaris gets it
	-- 0.2-0.3 after Basalthar's fades, Basalthar 1.3-1.5 after Smoldaris' fades.
	bulwark = 15,

	-- wrong target check: people need a moment to switch (most stray hits come in the first 2 sec)
	wrongGrace = 2,
	wrongRepeat = 3,
	wrongSign = 3,
	namesRepeat = 5,
	tankMemory = 20,

	-- Chronicle 10 kills (2026-12): first Slam 14.3-17.8, then 16.3-19.1 apart
	slamFirstCd = { 14, 18 },
	slamCd = { 16, 19 },
	slamDur = 5,

	-- Chronicle 10 kills (2026-12): first Gout 10.1-13.8, then 11.3-16.5 apart (p90 15.3)
	goutFirstCd = { 10, 14 },
	goutCd = { 11.5, 15.5 },
	goutDur = 8,
}

local icon = {
	bulwark = "ability_mage_moltenarmor",
	slam = "ability_warrior_shieldbash",
	gout = "spell_fire_flamebolt",
}

-- over the golem that has it (Plugins/WorldIcons.lua); height: just over its head (seen in
-- game), as its name hangs about 4 yards above it
local bulwarkIcon = { aura = "Molten Bulwark", spell = 47375, duration = timer.bulwark, size = 2.5, height = -3.5,
	texture = "Interface\\Icons\\" .. icon.bulwark, auraTexture = "Interface\\Icons\\" .. icon.bulwark }

local color = {
	bulwark = "Red",
	slamCd = "Black",
	slam = "White",
	gout = "Orange",
	goutCd = "Yellow",
}

local syncName = {
	bulwarkGain = "MCTwinGolemsBulwarkGain" .. module.revision,
	bulwarkFade = "MCTwinGolemsBulwarkFade" .. module.revision,
	slam = "MCTwinGolemsSlam" .. module.revision,
	slamMiss = "MCTwinGolemsSlamMiss" .. module.revision,
	gout = "MCTwinGolemsGout" .. module.revision,
}

-- bars that do not name the golem
module:MobText(L["bar_slamCd"], "Basalthar")
module:MobText(L["bar_gout"], "Smoldaris")
module:MobText(L["bar_goutCd"], "Smoldaris")

local golems = { "Basalthar", "Smoldaris" }
local targetCheckId = "TwinGolemsTargetCheck"

local bulwarkMob = nil -- golem that has Molten Bulwark right now
local bulwarkTime = 0
local lastWrongAlert = 0
local lastNamesAlert = 0
local tankSeen = {} -- golem -> player name -> last time that golem was targeting them
local wrongNames = {}

local function OtherGolem(mob)
	if mob == golems[1] then
		return golems[2]
	end
	return golems[1]
end

local function ResetState()
	bulwarkMob = nil
	bulwarkTime = 0
	lastWrongAlert = 0
	lastNamesAlert = 0
	for _, golem in ipairs(golems) do
		tankSeen[golem] = {}
	end
end
ResetState()

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS")
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER")
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --bulwarkIcon
	end

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "DamageEvent") --trigger_slamYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "DamageEvent") --trigger_slamOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "DamageEvent") --trigger_slamOther
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "DamageEvent") --trigger_goutHit
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "DamageEvent") --trigger_goutHit
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "DamageEvent") --trigger_goutHit

	self:ThrottleSync(4, syncName.bulwarkGain)
	self:ThrottleSync(4, syncName.bulwarkFade)
	self:ThrottleSync(8, syncName.slam)
	self:ThrottleSync(8, syncName.slamMiss)
	-- one sync per channel: the ticks keep coming for 8 sec
	self:ThrottleSync(9, syncName.gout)
end

-- Basalthar's Wide Backhand (47373): MC logs (32 casts, 77 hits) show it hits his
-- target in front and the players up to ~10 yd within 45 degrees of straight behind
-- him, so a 90 degree cone behind him is kept for the whole fight.
local backhandArea = { shape = "cone", radius = 10, angle = 90, rotation = 180, turn = true,
                       r = 1, g = 0.6, b = 0.2, fill = 0.15, edge = 0.8 }

function module:OnEngage()
	ResetState()
	self:ScheduleRepeatingEvent(targetCheckId, self.TargetCheck, 1, self)
	self:KeepArea("backhand", "Basalthar", backhandArea)

	if self.db.profile.slam then
		self:Ability("slam"):IntervalBar(L["bar_slamCd"], timer.slamFirstCd[1], timer.slamFirstCd[2], icon.slam, true, color.slamCd)
	end
	if self.db.profile.gout then
		self:Ability("gout"):IntervalBar(L["bar_goutCd"], timer.goutFirstCd[1], timer.goutFirstCd[2], icon.gout, true, color.goutCd)
	end
end

function module:OnDisengage()
	ResetState()
end

-- is `unit` (a player) the tank of the golem they target? True while the golem targets
-- them, and for a while after: a stunned tank loses the golem's attention for a moment
local function IsGolemTank(unit, name, golem, now)
	local seen = tankSeen[golem]
	if UnitIsUnit(unit .. "targettarget", unit) then
		seen[name] = now
		return true
	end
	return seen[name] and now - seen[name] <= timer.tankMemory
end

-- runs once a second while engaged
function module:TargetCheck()
	local now = GetTime()

	-- remember who tanks what, also while that golem is the one to attack
	local myTarget = UnitName("target")
	local myName = UnitName("player")
	local mine = myTarget and tankSeen[myTarget] and not UnitIsDead("target")
	local iTank = mine and IsGolemTank("player", myName, myTarget, now)

	if not bulwarkMob or now - bulwarkTime < timer.wrongGrace then
		return
	end

	if self.db.profile.wrongtarget and mine and myTarget == bulwarkMob and not iTank
		and now - lastWrongAlert >= timer.wrongRepeat then
		lastWrongAlert = now
		self:Ability("wrongtarget"):Message(string.format(L["msg_wrongTarget"], bulwarkMob, OtherGolem(bulwarkMob)), "Personal", true, nil, false)
		self:Ability("wrongtarget"):WarningSign(icon.bulwark, timer.wrongSign, true, L["warn_wrongTarget"])
		self:Ability("wrongtarget"):Sound("Alarm")
	end

	if self.db.profile.wrongnames and now - lastNamesAlert >= timer.namesRepeat then
		local count = 0
		for i = 1, GetNumRaidMembers() do
			local unit = "raid" .. i
			if BigWigs:IsMob(UnitName(unit .. "target"), bulwarkMob) then
				local name = UnitName(unit)
				if name and not IsGolemTank(unit, name, bulwarkMob, now) then
					count = count + 1
					wrongNames[count] = name
				end
			end
		end
		if count > 0 then
			lastNamesAlert = now
			local shown = count
			if shown > 6 then shown = 6 end
			local text = table.concat(wrongNames, ", ", 1, shown)
			if count > shown then
				text = text .. " +" .. (count - shown)
			end
			self:Ability("wrongnames"):Message(string.format(L["msg_wrongNames"], bulwarkMob, text), "Attention", false, nil, false)
		end
	end
end

function module:CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS(msg)
	-- Bulwark gain
	local _, _, mob = string.find(msg, L["trigger_bulwarkGain"])
	if mob then
		self:AuraIcon(bulwarkIcon, mob, "line") -- (each golem has its own name)
		self:Sync(syncName.bulwarkGain .. " " .. mob)
	elseif string.find(msg, L["trigger_goutGain"]) then
		self:Sync(syncName.gout)
	end
end

function module:DamageEvent(msg)
	if string.find(msg, L["trigger_goutHit"]) then
		self:Sync(syncName.gout)
	elseif string.find(msg, L["trigger_slamMiss"]) then
		self:Sync(syncName.slamMiss)
	elseif string.find(msg, L["trigger_slamYou"]) then
		self:Sync(syncName.slam .. " " .. UnitName("player"))
	else
		local _, _, player = string.find(msg, L["trigger_slamOther"])
		if player then
			self:Sync(syncName.slam .. " " .. player)
		end
	end
end

function module:CHAT_MSG_SPELL_AURA_GONE_OTHER(msg)
	-- Bulwark fade
	local _, _, mob = string.find(msg, L["trigger_bulwarkFade"])
	if mob then
		self:Sync(syncName.bulwarkFade .. " " .. mob)
	elseif string.find(msg, L["trigger_goutFade"]) then
		-- the channel stopped early (Bulwark cuts it off)
		self:RemoveBar(L["bar_gout"])
	end
end

-- the golem casts it on itself
function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell == bulwarkIcon.spell and action == "CAST" then
		self:AuraIcon(bulwarkIcon, caster, "cast")
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.bulwarkGain and rest then
		self:AuraIcon(bulwarkIcon, rest)
		self:BulwarkGain(rest)
	elseif sync == syncName.bulwarkFade and rest then
		self:BulwarkFade(rest)
	elseif sync == syncName.slam and rest and self.db.profile.slam then
		self:CrushingSlam(rest)
	elseif sync == syncName.slamMiss and self.db.profile.slam then
		self:CrushingSlamMiss()
	elseif sync == syncName.gout and self.db.profile.gout then
		self:GoutOfFlame()
	end
end

function module:CrushingSlam(player)
	self:Ability("slam"):IntervalBar(L["bar_slamCd"], timer.slamCd[1], timer.slamCd[2], icon.slam, true, color.slamCd)
	self:Ability("slam", player):DebuffBar("Crushing Slam", player, string.format(L["bar_slam"], player), timer.slamDur, icon.slam, true, color.slam)
	self:Ability("slam", player):Message(string.format(L["msg_slam"], player), "Urgent", false, nil, false)
end

-- the Slam was cast but did not land: only the cooldown restarts
function module:CrushingSlamMiss()
	self:Ability("slam"):IntervalBar(L["bar_slamCd"], timer.slamCd[1], timer.slamCd[2], icon.slam, true, color.slamCd)
end

function module:GoutOfFlame()
	self:Ability("gout"):Bar(L["bar_gout"], timer.goutDur, icon.gout, true, color.gout)
	self:Ability("gout"):IntervalBar(L["bar_goutCd"], timer.goutCd[1], timer.goutCd[2], icon.gout, true, color.goutCd)
end

function module:BulwarkGain(mob)
	local now = GetTime()
	bulwarkMob = mob
	bulwarkTime = now

	-- log 2026-12-13: Smoldaris gaining Bulwark ends his Gout channel at once
	if mob == "Smoldaris" then
		self:RemoveBar(L["bar_gout"])
	end

	-- display timer bar with mob name
	if self.db.profile.bulwark then
		self:Ability("bulwark"):Bar(string.format(L["bar_bulwark"], mob), timer.bulwark, icon.bulwark, true, color.bulwark)
		self:Ability("bulwark"):Countdown(string.format(L["bar_bulwark"], mob), timer.bulwark)
	end
end

function module:BulwarkFade(mob)
	if bulwarkMob == mob then
		bulwarkMob = nil
	end

	-- remove timer bar in case it's still up
	self:RemoveBar(string.format(L["bar_bulwark"], mob))

	-- tell people to switch targets: the other golem gets Bulwark within 1.5 sec
	if self.db.profile.bulwark then
		self:Ability("bulwark"):Message(string.format(L["msg_switch"], mob), "Attention", true, "Alert")
	end
end

function module:Test()
	-- Initialize module state
	self:Engage()

	local events = {
		-- based on actual log timestamps
		{ time = 0.252, func = function()
			local msg = "Basalthar gains Molten Bulwark."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS(msg)
		end },
		{ time = 15.259, func = function()
			local msg = "Molten Bulwark fades from Basalthar."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_AURA_GONE_OTHER(msg)
		end },
		{ time = 16.720, func = function()
			local msg = "Smoldaris gains Molten Bulwark."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS(msg)
		end },
		{ time = 31.649, func = function()
			local msg = "Molten Bulwark fades from Smoldaris."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_AURA_GONE_OTHER(msg)
		end },
		{ time = 35.733, func = function()
			local msg = "Basalthar gains Molten Bulwark."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS(msg)
		end },
		{ time = 50.587, func = function()
			local msg = "Molten Bulwark fades from Basalthar."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_AURA_GONE_OTHER(msg)
		end },
		{ time = 52.371, func = function()
			local msg = "Smoldaris gains Molten Bulwark."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS(msg)
		end },
		{ time = 67.290, func = function()
			local msg = "Molten Bulwark fades from Smoldaris."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_AURA_GONE_OTHER(msg)
		end },
		{ time = 71.250, func = function()
			local msg = "Basalthar gains Molten Bulwark."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS(msg)
		end },
		{ time = 86.199, func = function()
			local msg = "Molten Bulwark fades from Basalthar."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_AURA_GONE_OTHER(msg)
		end },
		{ time = 87.832, func = function()
			local msg = "Smoldaris gains Molten Bulwark."
			print("Test: " .. msg)
			module:CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS(msg)
		end },
		
		-- End of Test
		{ time = 90, func = function()
			print("Test: Disengage")
			module:Disengage()
		end },
	}

	-- Schedule each event at its absolute time
	for i, event in ipairs(events) do
		self:ScheduleEvent("TwinGolemsTest" .. i, event.func, event.time)
	end

	self:Message("Twin Golems test started", "Positive") -- no ability: the test
	return true
end

-- Test command:
-- /run local m=BigWigs:GetModule("Twin Golems"); BigWigs:SetupModule("Twin Golems");m:Test();

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	bulwarkMob = keep("bulwarkMob", bulwarkMob)
	bulwarkTime = keep("bulwarkTime", bulwarkTime, "time")
	lastWrongAlert = keep("lastWrongAlert", lastWrongAlert, "mine")
	lastNamesAlert = keep("lastNamesAlert", lastNamesAlert, "time")
	tankSeen = keep("tankSeen", tankSeen, "time")
	wrongNames = keep("wrongNames", wrongNames)
end)
