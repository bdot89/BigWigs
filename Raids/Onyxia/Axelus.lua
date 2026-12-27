local module, L = BigWigs:ModuleDeclaration("Broodcommander Axelus", "Onyxia's Lair")
local print = print or function(t) if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage(tostring(t)) end end

-- Allow both "Axelus" and "Broodcommander Axelus" lookups
if BigWigs and BigWigs.modules then
	-- (through the metatable: a second key would list the module twice)
	setmetatable(BigWigs.modules, { __index = { ["Axelus"] = module } })
end

-- module variables
module.revision = 30144
module.enabletrigger = { module.translatedName, "Broodcommander Axelus", "Axelus" }
module.toggleoptions = { "chains", "chainsmark", "chainsyou", "chainssay", "wipewarning", "warder", "wardermark", "tankdot", "shout", "drawareas", "worldicons", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	chains = "bar message sound countdown",
	chainsyou = "message sound sign",
	wipewarning = "message sound sign",
	warder = "bar message sound countdown",
	tankdot = "bar message sound sign me",
	shout = "bar message sound",
}

module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Onyxia's Lair"],
	AceLibrary("Babble-Zone-2.2")["Onyxia's Lair"],
}

-- module defaults
module.defaultDB = {
	chains = true,
	chainsmark = true,
	chainsyou = true,
	chainssay = true,
	wipewarning = true,
	warder = true,
	wardermark = true,
	tankdot = true,
	shout = true,
	drawareas = true,
	worldicons = true,
	bosskill = true,
}

-- localization
L:RegisterTranslations("enUS", function()
	return {
		cmd = "Axelus",

		chains_cmd = "chains",
		chains_name = "Chains Alert",
		chains_desc = "Warns for Chains cast (5s) and recurring cooldown (14.5s)",

		chainsmark_cmd = "chainsmark",
		chainsmark_name = "Chains Raid Target Marking",
		chainsmark_desc = "Automatically marks the 2 Searing Chains targets with Skull (8) and Cross (7), and removes marks on fade",

		chainsyou_cmd = "chainsyou",
		chainsyou_name = "Chains on YOU Alert",
		chainsyou_desc = "Warning sign and Alarm sound when you are chained",

		chainssay_cmd = "chainssay",
		chainssay_name = "Chains /say Chat Bubble",
		chainssay_desc = "Send a /say message when you are chained so nearby players see you immediately",

		wipewarning_cmd = "wipewarning",
		wipewarning_name = "Melted Chains Wipe Warning",
		wipewarning_desc = "Warns when Melted Chains (wipe mechanic) is cast or triggered",

		warder_cmd = "warder",
		warder_name = "Onyxian Warder Spawns",
		warder_desc = "Warns for Onyxian Warder add spawns and timers",

		wardermark_cmd = "wardermark",
		wardermark_name = "Mark Onyxian Warders",
		wardermark_desc = "Put a raid mark on each Onyxian Warder that spawns during the fight: Square, Moon, Triangle, Diamond, Circle, Star. Never Skull or Cross (Searing Chains), and never a mark already on a player or another Warder. Raid leader or assist only; Warders are found through the DucielPerf DLL (all nearby), else through targets and nameplates (nameplates need SuperWoW).",

		tankdot_cmd = "tankdot",
		tankdot_name = "Tank DoT Warnings",
		tankdot_desc = "Warns for Tank DoT (47403) afflictions and durations",

		shout_cmd = "shout",
		shout_name = "Commanding Shout",
		shout_desc = "Bar until the next Commanding Shout is possible (12 to 18s after the last one), exact when it comes right after the Chains cast. It interrupts every cast within 10 yards of Axelus: a healer or a caster damage dealer that close is told once when it becomes possible. Exact distance with DucielPerf or UnitXP_SP3.",

		drawareas_cmd = "drawareas",
		drawareas_name = "Draw Danger Areas",
		drawareas_desc = "Draw the Commanding Shout range (10 yd) around Axelus from the moment it is possible until he shouts: only for healers and caster damage dealers, close to him or not. Needs the DucielPerf DLL; does nothing without it.",

		worldicons_cmd = "worldicons",
		worldicons_name = "Searing Chains World Icon",
		worldicons_desc = "Show the Searing Chains icon over the 2 chained players, with their name and the time left. No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

		-- Triggers (Voice lines & Combat log)
		trigger_engage = "She must not be disturbed!",
		trigger_bossDeath = "Broodmother, they", -- "Broodmother, they're… coming…", with the one-character "…"

		trigger_chainsCast = "begins to cast Chains",
		trigger_chainsCast2 = "begins to cast Searing Chains",
		trigger_chainsCast3 = "begins to cast Casting Chains",
		trigger_searingChainsYou = "You are afflicted by Searing Chains",
		trigger_searingChainsOther = "^(.+) is afflicted by Searing Chains",
		trigger_searingChainsFadeYou = "Searing Chains fades from you",
		trigger_searingChainsFadeOther = "Searing Chains fades from (.+)%.",

		trigger_meltedChains = "Melted Chains",
		trigger_warderSpawn = "warders to me", -- "I will not fall, warders to me!"

		trigger_tankDotYou = "You are afflicted by Searing Wound",
		trigger_tankDotOther = "^(.+) is afflicted by Searing Wound",
		trigger_tankDotFadeYou = "Searing Wound fades from you",
		trigger_tankDotFadeOther = "Searing Wound fades from (.+)%.",

		trigger_shout = "Commanding Shout",

		-- Messages & Bars
		bar_chainsCast = "Casting Chains (5s)",
		msg_chainsCast = "Casting Chains - 5 sec cast!",
		bar_chainsCd = "Next Chains",
		msg_chainsSoon = "Chains soon - prepare to spread/break!",

		msg_chainsYou = "CHAINS ON YOU - BREAK THEM!",
		warn_chainsYou = "CHAINS ON YOU - BREAK THEM!",
		say_chains = "I AM CHAINED! RUN AWAY!",
		msg_chainsOther = "Chains on %s (Skull) & %s (Cross)!",
		msg_chainsSingle = "Chains on %s (%s)!",

		msg_meltedChains = "MELTED CHAINS! WIPE WARNING!",
		warn_meltedChains = "MELTED CHAINS - WIPE!",

		bar_warderSpawn = "Next Warder",
		msg_warderSoon = "Onyxian Warder spawning soon!",
		msg_warderSpawn = "Onyxian Warder spawned - Off-tank pick up!",

		bar_tankDot = "%s - Tank DoT",
		msg_tankDot = "Tank DoT on %s!",
		warn_tankDotYou = "TANK DOT - HEALS / DEFENSIVES!",

		bar_shoutPossible = "Possible Shout",
		bar_shoutChains = "Shout after Chains",
		msg_shoutPossible = "Commanding Shout possible - stop casting",
	}
end)

-- timer, icon, and color variables (calibrated from Chronicle combat logs)
local timer = {
	chainsCast = 5,
	chainsCd = 14.5,     -- 14.5s interval start-to-start (12.5s - 17.0s in logs)
	chainsFirst = 12.5,   -- First Chains at exactly 12.5s on pull in logs
	warderFirst = 15,    -- First Onyxian Warder spawns at 15s in logs
	warderCd = 45,       -- then at 60s, 105s, 150s (logs, 23 fights); one more comes with his yell, in mid-fight
	chainsDur = 12,      -- Searing Chains (47406); broken after 5.3s in the median in logs
	tankDotDur = 5,      -- Searing Wound debuff duration is exactly 5s (ticks twice for 1575 dmg)
	-- Commanding Shout: 12.0 - 18.2 s after the pull and after each one (logs, 24 fights, 142 shouts). Never
	-- during the Chains cast (129 casts). When that ends 13 s or more after the last shout, the next one
	-- follows it: within 1.2 s in 66 cases out of 66, within 0.6 s in 57.
	shoutFirst = 12,
	shoutLast = 18,
	shoutAfterChains = 13,
	shoutWarning = 3,    -- before the end of the Chains cast
}
-- from his centre to the player's, neither one's size is added (logs, distance at the shout: 9.6-10.0 yd
-- 71 hit of 80, 10.0-10.2 yd 7 of 31, 10.2-11 yd 2 of 124): the circle and the check are the same 10 yd
local shoutRange = 10
local shoutArea = { shape = "circle", radius = shoutRange, r = 1, g = 0.2, b = 0.1, fill = 0.12, edge = 0.9 }
local notCasters = { WARRIOR = true, ROGUE = true, HUNTER = true }

local icon = {
	chainsCast = "Spell_Nature_ChainLightning",
	chainsCd = "Spell_Fire_FlameBlades",
	chains = "Spell_BurningChains",
	meltedChains = "Spell_Fire_SelfDestruct",
	warder = "Spell_Fire_Fire",
	tankDot = "Spell_Fire_Immolation",
	shout = "Ability_Warrior_WarCry",
}

local color = {
	chainsCast = "Orange",
	chainsCd = "Cyan",
	warder = "Yellow",
	tankDot = "Magenta",
	shout = "Red",
}

local spellId = {
	chainsCast = 41537,
	searingChains = 47406,
	tankDot = 47403,
	meltedChains = 48312,
	shout = 47404,
}

-- over each chained player (Plugins/WorldIcons.lua)
local chainsIcon = { aura = "Searing Chains", spell = spellId.searingChains, duration = timer.chainsDur, outlives = true,
	texture = "Interface\\Icons\\" .. icon.chains, auraTexture = "Interface\\Icons\\" .. icon.chains,
	size = 2, showName = true }

local syncName = {
	chainsCast = "AxelusChainsCast" .. module.revision,
	chainsHit = "AxelusChainsHit" .. module.revision,
	chainsFade = "AxelusChainsFade" .. module.revision,
	meltedChains = "AxelusMeltedChains" .. module.revision,
	warderSpawn = "AxelusWarderSpawn" .. module.revision,
	tankDot = "AxelusTankDot" .. module.revision,
	tankDotFade = "AxelusTankDotFade" .. module.revision,
	shout = "AxelusShout" .. module.revision,
}

-- Tracking state
local activeChainsTargets = {}
local activeChainsMarks = {}
local lastShout = nil -- GetTime() of the last Commanding Shout, or of the pull

local function ResolvePlayerName(guidOrName)
	if not guidOrName then return nil end
	local playerName = UnitName("player")
	if guidOrName == "player" or guidOrName == playerName then
		return playerName
	end
	if type(guidOrName) == "string" and string.sub(guidOrName, 1, 2) == "0x" then
		-- SuperWoW accepts GUID in UnitName directly
		local name = UnitName(guidOrName)
		if name and name ~= "Unknown" and name ~= "" then
			return name
		end
		-- Scan raid roster for matching GUID (SuperWoW UnitExists returns exists, guid)
		local numRaid = GetNumRaidMembers()
		if numRaid and numRaid > 0 then
			for i = 1, numRaid do
				local unit = "raid" .. i
				local _, uGuid = UnitExists(unit)
				if uGuid == guidOrName then
					return UnitName(unit)
				end
			end
		end
		-- Scan party roster
		local numParty = GetNumPartyMembers()
		if numParty and numParty > 0 then
			for i = 1, numParty do
				local unit = "party" .. i
				local _, uGuid = UnitExists(unit)
				if uGuid == guidOrName then
					return UnitName(unit)
				end
			end
		end
		-- Check player
		local _, pGuid = UnitExists("player")
		if pGuid == guidOrName then
			return UnitName("player")
		end
	end
	return guidOrName
end

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "CastEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_BUFF", "CastEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "CastEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "CastEvent")

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "AfflictionEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "AfflictionEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "AfflictionEvent")

	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "AuraGoneEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "AuraGoneEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "AuraGoneEvent")

	self:RegisterEvent("CHAT_MSG_MONSTER_YELL", "MonsterEvent")
	self:RegisterEvent("CHAT_MSG_MONSTER_EMOTE", "MonsterEvent")
	self:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE", "MonsterEvent")

	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT")
	end

	self:ThrottleSync(3, syncName.chainsCast)
	self:ThrottleSync(0.5, syncName.chainsHit)
	self:ThrottleSync(0.5, syncName.chainsFade)
	self:ThrottleSync(3, syncName.meltedChains)
	self:ThrottleSync(5, syncName.warderSpawn)
	self:ThrottleSync(1, syncName.tankDot)
	self:ThrottleSync(1, syncName.tankDotFade)
	self:ThrottleSync(6, syncName.shout)
end

function module:OnSetup()
	self.started = nil
	lastShout = nil
	activeChainsTargets = {}
	activeChainsMarks = {}
end

-- Onyxian Warder marks. In the logs one Warder comes per wave (15 s after the pull,
-- then every 45 s, and one with his yell) and earlier ones can still be up. The raid
-- leader or an assist marks each living, unmarked Warder with the first free mark
-- of this list as it appears (Core: MarkCreatures). Skull and Cross are left to the
-- Searing Chains marks, and a mark the chains marking will give back to a player is not
-- free, so neither marking takes a mark from the other.
local warderMarkOrder = { 6, 5, 4, 3, 2, 1 } -- Square, Moon, Triangle, Diamond, Circle, Star

function module:OnEngage()
	activeChainsTargets = {}
	activeChainsMarks = {}

	if self.db.profile.chains then
		self:Ability("chains"):Bar(L["bar_chainsCd"], timer.chainsFirst, icon.chainsCd, true, color.chainsCd)
		self:Ability("chains"):Countdown(L["bar_chainsCd"], timer.chainsFirst)
		self:Ability("chains"):DelayedMessage(timer.chainsFirst - 3, L["msg_chainsSoon"], "Attention", false, nil, false)
	end

	if self.db.profile.warder then
		self:Ability("warder"):Bar(L["bar_warderSpawn"], timer.warderFirst, icon.warder, true, color.warder)
		self:Ability("warder"):Countdown(L["bar_warderSpawn"], timer.warderFirst)
		self:Ability("warder"):DelayedMessage(timer.warderFirst - 5, L["msg_warderSoon"], "Attention", false, nil, false)
		self:ScheduleEvent("AxelusWarderStart", self.StartWarderLoop, timer.warderFirst, self)
	end

	self:WaitForShout()

	if self.db.profile.wardermark then
		self:MarkCreatures("warders", "Onyxian Warder", warderMarkOrder)
	end
end

function module:OnDisengage()
	self:CancelScheduledEvent("AxelusWarderStart")
	self:CancelScheduledEvent("AxelusWarderTimer")
	self:CancelScheduledEvent("AxelusShout")
	self:CancelScheduledEvent("AxelusShoutOver")
	self:RemoveArea("shout")
	for i = 1, 15 do
		self:CancelScheduledEvent("AxelusTest" .. i)
	end
	self:CancelDelayedMessage(L["msg_chainsSoon"])
	self:CancelDelayedMessage(L["msg_warderSoon"])
	self:RemoveBar(L["bar_chainsCast"])
	self:RemoveBar(L["bar_chainsCd"])
	self:RemoveBar(L["bar_warderSpawn"])
	self:RemoveBar(L["bar_shoutPossible"])
	self:RemoveBar(L["bar_shoutChains"])
	self:RemoveWarningSign(icon.chains)
	self:RemoveWarningSign(icon.meltedChains)

	-- in raid, Core's Disengage has already given the marks back; outside, they are ours to remove
	if GetNumRaidMembers() == 0 and self.db.profile.chainsmark then
		for player in pairs(activeChainsTargets) do
			self:RemoveChainsMark(player)
		end
	end
	activeChainsTargets = {}
	activeChainsMarks = {}
end

function module:CastEvent(msg)
	if not msg then return end

	-- Chains 5s cast trigger
	if string.find(msg, L["trigger_chainsCast"]) or string.find(msg, L["trigger_chainsCast2"]) or string.find(msg, L["trigger_chainsCast3"]) then
		self:Sync(syncName.chainsCast)
	end

	-- Melted Chains wipe ability
	if string.find(msg, L["trigger_meltedChains"]) then
		self:Sync(syncName.meltedChains)
	end

	-- Commanding Shout, a hit or a resist on anyone (without SuperWoW)
	if string.find(msg, L["trigger_shout"], 1, true) then
		self:Sync(syncName.shout)
	end
end

function module:AfflictionEvent(msg)
	if not msg then return end

	-- Searing Chains (47406) applied to self
	if string.find(msg, L["trigger_searingChainsYou"]) then
		self:AuraIcon(chainsIcon, UnitName("player"), "line")
		self:Sync(syncName.chainsHit .. " " .. UnitName("player"))
	else
		-- Searing Chains (47406) applied to others
		local _, _, target = string.find(msg, L["trigger_searingChainsOther"])
		if target then
			self:AuraIcon(chainsIcon, target, "line")
			self:Sync(syncName.chainsHit .. " " .. target)
		end
	end

	-- Melted Chains damage / wipe alert
	if string.find(msg, L["trigger_meltedChains"]) then
		self:Sync(syncName.meltedChains)
	end

	-- Tank DoT (47403)
	if string.find(msg, L["trigger_tankDotYou"]) then
		self:Sync(syncName.tankDot .. " " .. UnitName("player"))
	else
		local _, _, dotTarget = string.find(msg, L["trigger_tankDotOther"])
		if dotTarget then
			self:Sync(syncName.tankDot .. " " .. dotTarget)
		end
	end
end

function module:AuraGoneEvent(msg)
	if not msg then return end

	-- Searing Chains fade
	if string.find(msg, L["trigger_searingChainsFadeYou"]) then
		self:Sync(syncName.chainsFade .. " " .. UnitName("player"))
	else
		local _, _, target = string.find(msg, L["trigger_searingChainsFadeOther"])
		if target then
			self:Sync(syncName.chainsFade .. " " .. target)
		end
	end

	-- Tank DoT fade
	if string.find(msg, L["trigger_tankDotFadeYou"]) then
		self:Sync(syncName.tankDotFade .. " " .. UnitName("player"))
	else
		local _, _, dotTarget = string.find(msg, L["trigger_tankDotFadeOther"])
		if dotTarget then
			self:Sync(syncName.tankDotFade .. " " .. dotTarget)
		end
	end
end

function module:MonsterEvent(msg)
	if not msg then return end

	if msg == L["trigger_engage"] then
		module:SendEngageSync()
	elseif string.find(msg, L["trigger_bossDeath"], 1, true) then
		module:SendBossDeathSync()
	elseif string.find(msg, L["trigger_warderSpawn"], 1, true) then
		self:Sync(syncName.warderSpawn)
	end
end

function module:UNIT_CASTEVENT(caster, target, action, spell, castTime)
	if not spell then return end

	-- Spell 41537: Chains 5s cast
	if spell == spellId.chainsCast and action == "START" then
		self:Sync(syncName.chainsCast)
		return
	end

	-- Spell 47406: Searing Chains debuff
	if spell == spellId.searingChains then
		if action == "CAST" then self:AuraIcon(chainsIcon, target, "cast") end
		if action == "CAST" or action == "START" then
			if target then
				local targetName = ResolvePlayerName(target)
				if targetName then
					self:Sync(syncName.chainsHit .. " " .. targetName)
				end
			end
		end
		return
	end

	-- Spell 48312: Melted Chains
	if spell == spellId.meltedChains then
		self:Sync(syncName.meltedChains)
		return
	end

	-- Spell 47404: Commanding Shout, also when it hits nobody
	if spell == spellId.shout then
		if action == "CAST" then self:Sync(syncName.shout) end
		return
	end

	-- Spell 47403: Tank DoT
	if spell == spellId.tankDot then
		if target then
			local targetName = ResolvePlayerName(target)
			if targetName then
				self:Sync(syncName.tankDot .. " " .. targetName)
			end
		end
		return
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.chainsCast then
		self:ChainsCast()
	elseif sync == syncName.chainsHit and rest then
		self:AuraIcon(chainsIcon, rest)
		self:ChainsHit(rest)
	elseif sync == syncName.chainsFade and rest then
		self:ChainsFade(rest)
	elseif sync == syncName.meltedChains then
		self:MeltedChains()
	elseif sync == syncName.warderSpawn then
		self:WarderSpawned()
	elseif sync == syncName.tankDot and rest then
		self:TankDot(rest)
	elseif sync == syncName.tankDotFade and rest then
		self:TankDotFade(rest)
	elseif sync == syncName.shout then
		self:WaitForShout()
	end
end

-- 1. Chains 5s Warning Bar & 4. Recurring Chains Cooldown Bar (14.5s)
function module:ChainsCast()
	if self.db.profile.chains then
		self:RemoveBar(L["bar_chainsCd"])
		self:Ability("chains"):Bar(L["bar_chainsCast"], timer.chainsCast, icon.chainsCast, true, color.chainsCast)
		self:Ability("chains"):Message(L["msg_chainsCast"], "Urgent", false, nil, false)

		-- Start recurring 14.5s cooldown for next Chains (measured start-to-start in logs)
		self:Ability("chains"):Bar(L["bar_chainsCd"], timer.chainsCd, icon.chainsCd, true, color.chainsCd)
		self:Ability("chains"):Countdown(L["bar_chainsCd"], timer.chainsCd)
		self:Ability("chains"):DelayedMessage(timer.chainsCd - 3, L["msg_chainsSoon"], "Attention", false, nil, false)
	end

	-- Clean up any lingering marks from prior wave before reassigning
	for p, _ in pairs(activeChainsTargets) do
		if self.db.profile.chainsmark then
			self:RemoveChainsMark(p)
		end
	end
	activeChainsTargets = {}
	activeChainsMarks = {}

	self:ShoutAfterChains()
end

-- 2. Automatic 2-Player Raid Target Marking & 3. Personal Alert
function module:ChainsHit(player)
	player = ResolvePlayerName(player)
	if not player then return end

	if not activeChainsTargets[player] then
		-- Assign Skull (8) to first player, Cross (7) to second player
		local mark = 8
		local markName = "Skull"
		if activeChainsMarks[8] then
			mark = 7
			markName = "Cross"
		end

		activeChainsTargets[player] = mark
		activeChainsMarks[mark] = player

		if self.db.profile.chainsmark then
			self:SetChainsMark(player, mark)
		end

		-- Announce chained players (established BigWigs pattern like Geddon/Vaelastrasz/Hakkar)
		if self.db.profile.chains then
			if activeChainsMarks[8] and activeChainsMarks[7] then
				self:Ability("chains"):Message(string.format(L["msg_chainsOther"], activeChainsMarks[8], activeChainsMarks[7]), "Important", false, nil, false)
			else
				-- (about you alone: the large text below says it, the raid is still told)
				local mine = player == UnitName("player") and self.db.profile.chainsyou and self:Ability("chainsyou"):HasOnYou()
				self:Ability("chains"):Message(string.format(L["msg_chainsSingle"], player, markName), "Urgent", false, nil, mine)
			end
		end
	end

	-- Personal Alert: Screen warning sign + alarm sound + /say bubble
	if player == UnitName("player") then
		if self.db.profile.chainsyou then
			self:Ability("chainsyou"):OnYou(L["msg_chainsYou"], nil, "Personal", true, "Alarm")
			self:Ability("chainsyou"):WarningSign(icon.chains, 5, true, L["warn_chainsYou"])
			self:Ability("chainsyou"):Sound("Alarm")
		end
		if self.db.profile.chainssay then
			BigWigs:SendChat(L["say_chains"], "SAY")
		end
	end
end

function module:ChainsFade(player)
	player = ResolvePlayerName(player)
	if not player then return end

	if activeChainsTargets[player] then
		local mark = activeChainsTargets[player]
		activeChainsMarks[mark] = nil
		activeChainsTargets[player] = nil

		if self.db.profile.chainsmark then
			self:RemoveChainsMark(player)
		end
	end

	if player == UnitName("player") then
		self:RemoveWarningSign(icon.chains)
	end
end

function module:SetChainsMark(player, mark)
	local canMark = IsRaidLeader() or IsRaidOfficer() or BigWigs.markUnitsWhenNotRaidLeader or (GetNumRaidMembers() == 0 and GetNumPartyMembers() == 0)
	if not canMark then return end

	local success = self:SetRaidTargetForPlayer(player, mark)

	-- Fallback if SetRaidTargetForPlayer was raid leader only, or for party/solo
	if not success then
		local numRaid = GetNumRaidMembers()
		if numRaid and numRaid > 0 then
			for i = 1, numRaid do
				local unit = "raid" .. i
				if UnitName(unit) == player then
					SetRaidTarget(unit, mark)
					break
				end
			end
		elseif UnitName("player") == player then
			SetRaidTarget("player", mark)
		else
			for i = 1, GetNumPartyMembers() do
				local unit = "party" .. i
				if UnitName(unit) == player then
					SetRaidTarget(unit, mark)
					break
				end
			end
		end
	end
end

function module:RemoveChainsMark(player)
	local canMark = IsRaidLeader() or IsRaidOfficer() or BigWigs.markUnitsWhenNotRaidLeader or (GetNumRaidMembers() == 0 and GetNumPartyMembers() == 0)
	if not canMark then return end

	local success = self:RestorePreviousRaidTargetForPlayer(player)

	-- Fallback for party/solo, where nothing is remembered. In raid, false also means there is
	-- nothing to give back: the mark worn now is not ours.
	if not success and GetNumRaidMembers() == 0 then
		if UnitName("player") == player then
			SetRaidTarget("player", 0)
		else
			for i = 1, GetNumPartyMembers() do
				local unit = "party" .. i
				if UnitName(unit) == player then
					SetRaidTarget(unit, 0)
					break
				end
			end
		end
	end
end

-- 5. Wipe Warning: Alert for 48312 (Melted Chains)
function module:MeltedChains()
	if not self.db.profile.wipewarning then return end

	self:Ability("wipewarning"):Message(L["msg_meltedChains"], "Important", false, nil, false)
	self:Ability("wipewarning"):WarningSign(icon.meltedChains, 4, true, L["warn_meltedChains"])
	self:Ability("wipewarning"):Sound("Beware")
end

-- 6. Warder Spawn Timers
-- called when the first Warder bar ends
function module:StartWarderLoop()
	self:WarderSpawnLoop()
	self:ScheduleRepeatingEvent("AxelusWarderTimer", self.WarderSpawnLoop, timer.warderCd, self)
end

function module:WarderSpawnLoop()
	if not self.db.profile.warder then return end
	self:Ability("warder"):Bar(L["bar_warderSpawn"], timer.warderCd, icon.warder, true, color.warder)
	self:Ability("warder"):Countdown(L["bar_warderSpawn"], timer.warderCd)
	self:Ability("warder"):DelayedMessage(timer.warderCd - 5, L["msg_warderSoon"], "Attention", false, nil, false)
end

function module:WarderSpawned()
	if not self.db.profile.warder then return end
	-- (one more than the others: their bar goes on)
	self:Ability("warder"):Message(L["msg_warderSpawn"], "Important", false, nil, false)
end

-- 6. Tank DoT (47403) Warnings
function module:TankDot(player)
	if not self.db.profile.tankdot then return end

	local barText = string.format(L["bar_tankDot"], player)
	self:RemoveBar(barText)
	self:Ability("tankdot"):DebuffBar("Searing Wound", player, barText, timer.tankDotDur, icon.tankDot, true, color.tankDot)
	self:Ability("tankdot", player):Message(string.format(L["msg_tankDot"], player), "Important", false, nil, false)

	if player == UnitName("player") then
		self:Ability("tankdot", player):DebuffSign("Searing Wound", player, icon.tankDot, 3, false, L["warn_tankDotYou"])
		self:Ability("tankdot", player):Sound("Info")
	end
end

function module:TankDotFade(player)
	if not self.db.profile.tankdot then return end

	local barText = string.format(L["bar_tankDot"], player)
	self:RemoveBar(barText)

	if player == UnitName("player") then
		self:RemoveWarningSign(icon.tankDot)
	end
end

-- 7. Commanding Shout (47404): it goes off in 0.05 s, so it is told ahead
-- from the pull, then from each shout
function module:WaitForShout()
	lastShout = GetTime()
	self:RemoveBar(L["bar_shoutChains"])
	self:RemoveArea("shout")
	self:ScheduleEvent("AxelusShout", self.WarnOfShout, timer.shoutFirst, self)
	-- (a shout nobody saw: the circle does not stay)
	self:ScheduleEvent("AxelusShoutOver", self.RemoveArea, timer.shoutLast + timer.chainsCast + 1, self, "shout")
	if not self.db.profile.shout then return end
	self:Ability("shout"):IntervalBar(L["bar_shoutPossible"], timer.shoutFirst, timer.shoutLast, icon.shout, true, color.shout)
end

-- the Chains cast starts: he can't shout before its end, and does then if a shout is due
function module:ShoutAfterChains()
	if not lastShout then return end
	local wait = GetTime() + timer.chainsCast - lastShout
	-- (longer than ever seen: a shout was missed)
	if wait < timer.shoutAfterChains or wait > timer.shoutLast + timer.chainsCast + 1 then return end
	if self.db.profile.shout then
		self:RemoveBar(L["bar_shoutPossible"])
		self:Ability("shout"):Bar(L["bar_shoutChains"], timer.chainsCast, icon.shout, true, color.shout)
	end
	-- one warning for each shout: at the better time if it was still to come
	if self:IsEventScheduled("AxelusShout") then
		self:ScheduleEvent("AxelusShout", self.WarnOfShout, timer.chainsCast - timer.shoutWarning, self)
	end
end

local function isAxelus(unit)
	local name = UnitName(unit)
	return name and BigWigs:IsMob(name, "Broodcommander Axelus") and not UnitIsDead(unit)
end
local function findAxelus()
	local guid = BigWigsAreas and BigWigsAreas:FindNearbyCreature("Broodcommander Axelus")
	if guid then return guid end
	if isAxelus("target") then return "target" end
	for i = 1, GetNumRaidMembers() do
		if isAxelus("raid" .. i .. "target") then return "raid" .. i .. "target" end
	end
	for i = 1, GetNumPartyMembers() do
		if isAxelus("party" .. i .. "target") then return "party" .. i .. "target" end
	end
end

-- is the player close enough for his shout? Without DucielPerf nor UnitXP_SP3: the client's own 9.9 yd
-- check. He can't be found: no, the bar is enough.
function module:IsInShoutRange()
	local unit = findAxelus()
	if not unit then return false end
	local distance = BigWigs:GetCenterDistance(unit)
	if distance then return distance <= shoutRange end
	return BigWigs:CheckInteractDistance(unit, 3)
end

-- healers and caster damage dealers, casting right now or not: a long cast is not to be started either
function module:PlaysCaster()
	local _, class = UnitClass("player")
	if notCasters[class] then return false end
	local role = BigWigs:PlayerRole()
	return role ~= "melee" and role ~= "tank" -- (not known: yes)
end

-- the shout can come: the circle for every caster, so that those outside stay there; the alert for those in it
function module:WarnOfShout()
	if not self:PlaysCaster() then return end
	self:KeepArea("shout", module.translatedName, shoutArea)
	if not self.db.profile.shout or UnitIsDeadOrGhost("player") or not self:IsInShoutRange() then return end
	-- (about where this player stands: not for the raid warnings)
	self:Ability("shout"):OnYou(L["msg_shoutPossible"], nil, "Urgent", true, "Info")
end

-- the circle goes, or comes back, with its option
function module:OnOptionSet(key)
	if key ~= "drawareas" then return end
	if not self.db.profile.drawareas then
		self:RemoveArea("shout")
	elseif self.engaged and lastShout and not self:IsEventScheduled("AxelusShout") and self:IsEventScheduled("AxelusShoutOver")
		and self:PlaysCaster() then
		self:KeepArea("shout", module.translatedName, shoutArea)
	end
end

-- Test Harness (In-Game / Simulation)
function module:Test()
	BigWigs:ToggleActive(true)
	self:Engage()

	local player = UnitName("player") or "Player"
	local friend = UnitName("party1") or UnitName("raid1") or "RaidMember1"
	local tank = "TankOne"

	print("--- BigWigs Broodcommander Axelus Encounter Test Started ---")

	local events = {
		-- 1s: Engage Yell
		{ time = 1, func = function()
			print("Test [1s]: Engage yell")
			self:TriggerEvent("CHAT_MSG_MONSTER_YELL", "She must not be disturbed!")
		end },

		-- 3s: Chains 5s Cast Begins (Warning Bar: "Casting Chains (5s)")
		{ time = 3, func = function()
			print("Test [3s]: Axelus begins casting Chains (5s)")
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Broodcommander Axelus begins to cast Chains.")
		end },

		-- 8s: Chains Hits (Player + Friend) -> Skull (8) on Player, Cross (7) on Friend + Personal Alert
		{ time = 8, func = function()
			print("Test [8s]: Searing Chains hits " .. player .. " and " .. friend)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Searing Chains.")
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", friend .. " is afflicted by Searing Chains.")
		end },

		-- 13s: Commanding Shout
		{ time = 13, func = function()
			print("Test [13s]: Commanding Shout")
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Broodcommander Axelus's Commanding Shout hits you for 1500.")
		end },

		-- 14s: Chains Fade -> Raid markers removed, Warning sign cleared
		{ time = 14, func = function()
			print("Test [14s]: Searing Chains fades from players")
			self:TriggerEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Searing Chains fades from you.")
			self:TriggerEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Searing Chains fades from " .. friend .. ".")
		end },

		-- 16s: Tank DoT on Main Tank
		{ time = 16, func = function()
			print("Test [16s]: Tank DoT applied to " .. tank)
			self:TriggerEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", tank .. " is afflicted by Searing Wound.")
		end },

		-- 20s: Onyxian Warder Add Spawns
		{ time = 20, func = function()
			print("Test [20s]: Onyxian Warder spawned")
			self:TriggerEvent("CHAT_MSG_MONSTER_YELL", "I will not fall, warders to me!")
		end },

		-- 23s: Next Chains Cast Begins (recurring cooldown)
		{ time = 23, func = function()
			print("Test [23s]: Next Chains cast begins")
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Broodcommander Axelus begins to cast Chains.")
		end },

		-- 28s: Melted Chains Wipe Warning (Spell 48312)
		{ time = 28, func = function()
			print("Test [28s]: Melted Chains wipe warning")
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Broodcommander Axelus's Melted Chains hits Raid for 5000 Fire damage.")
		end },

		-- 32s: Death Yell / Kill
		{ time = 32, func = function()
			print("Test [32s]: Boss defeated")
			self:TriggerEvent("CHAT_MSG_MONSTER_YELL", "Broodmother, they're… coming…")
		end },

		-- 35s: Disengage Cleanup
		{ time = 35, func = function()
			print("Test [35s]: End of Axelus simulation")
			module:Disengage()
		end },
	}

	-- Schedule each event spaced out across time
	for i, event in ipairs(events) do
		self:ScheduleEvent("AxelusTest" .. i, event.func, event.time)
	end

	self:Message(module.translatedName .. " simulation test started (35s sequence)", "Positive") -- no ability: the test
	return true
end
-- /run BigWigs:GetModule("Axelus"):Test()
-- /run BigWigs:GetModule("Broodcommander Axelus"):Test()

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	activeChainsTargets = keep("activeChainsTargets", activeChainsTargets)
	activeChainsMarks = keep("activeChainsMarks", activeChainsMarks)
	lastShout = keep("lastShout", lastShout, "time")
end)
