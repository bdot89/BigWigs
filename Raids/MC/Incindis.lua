local module, L = BigWigs:ModuleDeclaration("Incindis", "Molten Core")

module.revision = 30001
module.enabletrigger = module.translatedName
module.toggleoptions = {"firenova", "eggs", "drawareas", "worldicons", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	firenova = "bar message sound sign countdown",
	eggs = "bar message sound countdown",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Molten Core"],
	AceLibrary("Babble-Zone-2.2")["Molten Core"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Incindis",

	firenova_cmd = "firenova",
	firenova_name = "Fire Nova Alert",
	firenova_desc = "Warn for incoming Fire Nova after Quaking Stomp",

	eggs_cmd = "eggs",
	eggs_name = "Incendic Eggs",
	eggs_desc = "Warn before the Incendic Eggs come at 50%, when they come and 3 s before they hatch (their explosion hits everyone within 10 yd), with a bar until they hatch",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Fire Nova range (15 yd) around Incindis from its Quaking Stomp until the nova goes off, and the explosion range (10 yd) around each Incendic Egg until it hatches or dies: yellow for the small ones, purple for the large one (also needs the Incendic Eggs option). Needs the DucielPerf DLL; does nothing without it.",

	worldicons_cmd = "worldicons",
	worldicons_name = "Egg and Fire Nova World Icons",
	worldicons_desc = "Show an icon with the time left over each Incendic Egg until it hatches (larger over the large one; also needs the Incendic Eggs option), and over Incindis while he casts Fire Nova (needs SuperWoW). Works with or without the areas. Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

	trigger_quakingStomp = "Incindis's Quaking Stomp hits (.+) for",
	bar_stompCd = "Next Stomp + Fire Nova",
	bar_fireNova = "Fire Nova!",
	msg_fireNova = "FIRE NOVA - RUN AWAY!",

	--any combat-log line naming an egg (AoE, DoTs or melee on it): backup for the 50% check
	trigger_egg = "Incendic Egg",
	msg_eggsSoon = "Incendic Eggs soon (50%)",
	bar_eggsHatch = "Eggs hatch",
	msg_eggs = "EGGS! Kill them or stay 10 yards away!",
	msg_eggsHatch = "Eggs hatch in 3 sec - GET AWAY!",
} end)

local timer = {
	fireNova = 5.5,
	-- MC Chronicle logs (Nov 2026): Quaking Stomp, then the 4.5 s Fire Nova cast ~1 s
	-- later. First stomp 23.9-29.4 s after the pull in 7 of 9 fights (38.6 and 56.6 in
	-- the other two), then 24.9-29.1 s apart (only 4 seen: check in game)
	stompFirstCd = {24,30},
	stompCd = {25,29.5},
	--31 kills on Chronicle (2026-12-04..07): one wave per pull, 2 Small + 1 Large egg when Incindis
	--reaches 50% (local log: crossed 50% at 20.53 s, eggs seen 20.63 s); unkilled eggs hatch 10 s later
	eggsHatch = 10,
	eggsWarning = 3, -- last warning, before they hatch
	eggsSearchFor = 3, -- the eggs are looked for that long at most
}
local icon = {
	fireNova = "spell_fire_selfdestruct",
	eggs = "inv_egg_03",
}
local color = {
	fireNova = "Red",
	stompCd = "Orange",
	eggsHatch = "Orange",
}
local syncName = {
	quakingStomp = "IncindisQuakingStomp"..module.revision,
	eggsSoon = "IncindisEggsSoon"..module.revision,
	eggs = "IncindisEggs"..module.revision,
}
local spellId = {
	quakingStomp = 42036, -- instant, pulls everyone within 50 yd to Incindis
	fireNova = 42037, -- logs: 4.5s cast by Incindis; Spell.dbc damage radius 15 yd
	hatchSmall = 42042, -- 10 s cast of a Small Incendic Egg, then 42041: 2000 fire within 10 yd
	hatchLarge = 42044, -- same for the Large one, then 42043: 2750 fire within 10 yd
}
-- Fire Nova: 15 yd (Spell.dbc radius of its damage effect). MC Chronicle logs (11
-- fights, 25 novas, Nov-Dec 2026): players hit up to 15.8 yd from Incindis (95% within
-- 13.9), none further, though 37 stood 15-20 yd away. Its cast starts 0.93-1.04 s
-- after each Quaking Stomp, so the circle goes up with the stomp: ~1 s more to run.
local area = {
	fireNova = { shape = "circle", radius = 15, r = 1, g = 0.25, b = 0, fill = 0.2, edge = 0.9 },
	eggSmall = { shape = "circle", radius = 10, r = 1, g = 0.9, b = 0, fill = 0.2, edge = 0.9 },
	eggLarge = { shape = "circle", radius = 10, r = 0.75, g = 0.1, b = 1, fill = 0.3, edge = 1 },
}
-- Icons over their heads, with the icon of their bar and the time left (Plugins/WorldIcons.lua)
local worldIcon = {
	-- (his name hangs 12 yd over his back, out of the screen from 25 yd: seen in game)
	fireNova = { texture = "Interface\\Icons\\" .. icon.fireNova, size = 3, height = -12 },
	eggSmall = { texture = "Interface\\Icons\\" .. icon.eggs, size = 1.5 },
	eggLarge = { texture = "Interface\\Icons\\" .. icon.eggs, size = 2.2 },
}
-- one wave: 2 small eggs and 1 large
local eggs = {
	["Small Incendic Egg"] = { spec = area.eggSmall, icon = worldIcon.eggSmall },
	["Large Incendic Egg"] = { spec = area.eggLarge, icon = worldIcon.eggLarge },
}
local eggNames = { "Small Incendic Egg", "Large Incendic Egg" }
local eggCount = 3

local eggsSoonSent = nil  --soon warning sent or shown this pull
local eggsSeen = nil      --the wave started this pull (one wave per pull)
local eggsHatchAt = nil   --when the wave hatches (GetTime)
local eggsFound = {}      --GUIDs of the wave's eggs that got their circle and icon
local eggsFoundCount = 0

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")

	self:ThrottleSync(1, syncName.quakingStomp)
	self:ThrottleSync(10, syncName.eggsSoon)
	self:ThrottleSync(10, syncName.eggs)

	--lines that show an egg being hit: backup for clients that never see Incindis' health
	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "EggEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PARTY_DAMAGE", "EggEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "EggEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PET_DAMAGE", "EggEvent")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "EggEvent")
	self:RegisterEvent("CHAT_MSG_COMBAT_SELF_HITS", "EggEvent")
	self:RegisterEvent("CHAT_MSG_COMBAT_PARTY_HITS", "EggEvent")
	self:RegisterEvent("CHAT_MSG_COMBAT_FRIENDLYPLAYER_HITS", "EggEvent")
	self:RegisterEvent("CHAT_MSG_COMBAT_PET_HITS", "EggEvent")
	self:RegisterEvent("UNIT_HEALTH")

	-- SuperWoW: draw the nova from the stomp until its own cast ends, and its icon
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT")
	end
end

function module:UNIT_CASTEVENT(caster, target, action, spell, castTime)
	if spell == spellId.quakingStomp then
		-- the stomp pulls everyone in: the nova comes ~1 s later
		if (action == "START" or action == "CAST") and BigWigs:IsMob(UnitName(caster), module.translatedName) then
			self:DrawNova(caster, timer.fireNova + 0.5)
		end
	elseif spell == spellId.fireNova then
		if action == "START" then
			local seconds = (castTime or 4500) / 1000
			self:DrawNova(caster, seconds + 0.5)
			worldIcon.fireNova.countdown = seconds
			self:WorldIcon("fireNova", caster, worldIcon.fireNova, seconds + 0.5)
		elseif action == "CAST" or action == "FAIL" then
			self:RemoveArea("fireNova")
			self:RemoveWorldIcon("fireNova")
			self.novaDrawnAt = nil
		end
	elseif spell == spellId.hatchSmall or spell == spellId.hatchLarge then
		-- hatched (CAST), or killed before (FAIL). Their START can't be relied on: none
		-- in the raid recordings (6 waves), though the test server sends it. See EggAppears.
		if (action == "CAST" or action == "FAIL") and caster then
			self:RemoveArea("egg" .. caster)
			self:RemoveWorldIcon("egg" .. caster)
		end
	end
end

-- Draw the nova's range on Incindis for `duration` s; if it is already up (from the
-- stomp), only its end moves: no new shape for the same circle.
function module:DrawNova(who, duration)
	local now = GetTime()
	if self.novaDrawnAt and now - self.novaDrawnAt < timer.fireNova + 1
			and BigWigsAreas and BigWigsAreas.Extend and BigWigsAreas:Extend(self, "fireNova", duration) then
		return
	end
	if self:DrawArea("fireNova", who, area.fireNova, duration) then
		self.novaDrawnAt = now
	end
end

function module:OnSetup()
	self.novaDrawnAt = nil
end

function module:OnEngage()
	eggsSoonSent = nil
	eggsSeen = nil
	if self.db.profile.firenova then
		self:Ability("firenova"):IntervalBar(L["bar_stompCd"], timer.stompFirstCd[1], timer.stompFirstCd[2], icon.fireNova, true, color.stompCd)
	end
end

function module:OnDisengage()
	self:RemoveBar(L["bar_eggsHatch"])
	eggsSoonSent = nil
	eggsSeen = nil
end

-- only during the fight: after a wipe he still reads under 50% until he resets
function module:UNIT_HEALTH(unit)
	if eggsSeen or not self.engaged or not BigWigs:IsMob(UnitName(unit), module.translatedName) then return end
	local healthMax = UnitHealthMax(unit)
	if not healthMax or healthMax == 0 then return end
	local healthPct = UnitHealth(unit) * 100 / healthMax
	if healthPct <= 0 then return end
	if healthPct <= 50 then
		self:Sync(syncName.eggs)
	elseif healthPct <= 56 and not eggsSoonSent then
		eggsSoonSent = true
		self:Sync(syncName.eggsSoon)
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_quakingStomp"]) then
		self:Sync(syncName.quakingStomp)
	end
end

function module:EggEvent(msg)
	if eggsSeen or not self.engaged or not string.find(msg, L["trigger_egg"], 1, true) then return end
	self:Sync(syncName.eggs)
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.quakingStomp and self.db.profile.firenova then
		self:QuakingStomp()
	elseif sync == syncName.eggsSoon then
		self:EggsSoon()
	elseif sync == syncName.eggs then
		self:Eggs()
	end
end

function module:QuakingStomp()
	self:RemoveBar(L["bar_fireNova"])
	self:Ability("firenova"):IntervalBar(L["bar_stompCd"], timer.stompCd[1], timer.stompCd[2], icon.fireNova, true, color.stompCd)

	self:Ability("firenova"):Say("runaway"):Message(L["msg_fireNova"], "Urgent", false, nil, false)
	self:Ability("firenova"):Bar(L["bar_fireNova"], timer.fireNova, icon.fireNova, true, color.fireNova)
	self:Ability("firenova"):Countdown(L["bar_fireNova"], timer.fireNova)
	-- from the stomp until the nova should have gone off, unless the cast events
	-- (SuperWoW) already drew it
	if not (self.novaDrawnAt and GetTime() - self.novaDrawnAt < timer.fireNova) then
		self:DrawNova(module.translatedName, timer.fireNova)
	end
	self:Ability("firenova"):Say("runaway"):Sound("RunAway")
	self:Ability("firenova"):WarningSign(icon.fireNova, timer.fireNova)
end

function module:EggsSoon()
	if eggsSeen then return end
	eggsSoonSent = true
	if self.db.profile.eggs then
		self:Ability("eggs"):Message(L["msg_eggsSoon"], "Attention", false, nil, false)
	end
end

-- are the eggs worth looking for: circles or icons wanted and possible
function module:WantsEggs()
	return (self:CanDrawAreas() and self.db.profile.drawareas ~= false)
		or (self:CanShowWorldIcons() and self.db.profile.worldicons ~= false)
end

-- A circle and an icon on each egg, each with its own option. No event tells for sure that
-- they came: they are looked for (self:OnCreatureAppear) for 3 s at most, until the 3 are
-- found. An egg that dies or is gone loses its circle (Plugins/Areas.lua) and its icon
-- (Plugins/WorldIcons.lua).
function module:EggAppears(guid, name)
	if not guid or eggsFound[guid] then return end
	if not self:WantsEggs() then
		self:CancelCreatureAppear("IncindisEggs")
		return
	end
	local egg = eggs[name]
	local left = eggsHatchAt and eggsHatchAt - GetTime() or 0
	if not egg or left <= 0 then return end
	eggsFound[guid] = true
	eggsFoundCount = eggsFoundCount + 1
	self:DrawArea("egg" .. guid, guid, egg.spec, left + 0.5)
	-- same end as the bar, however late it was found
	egg.icon.countdown, egg.icon.countdownTotal = left, timer.eggsHatch
	self:WorldIcon("egg" .. guid, guid, egg.icon, left + 0.5)
	if eggsFoundCount >= eggCount then self:CancelCreatureAppear("IncindisEggs") end
end

function module:Eggs()
	if eggsSeen then return end
	eggsSeen = true
	eggsSoonSent = true
	if self.db.profile.eggs then
		self:Ability("eggs"):Bar(L["bar_eggsHatch"], timer.eggsHatch, icon.eggs, true, color.eggsHatch)
		self:Ability("eggs"):Countdown(L["bar_eggsHatch"], timer.eggsHatch)
		self:Ability("eggs"):Say("runaway"):Message(L["msg_eggs"], "Important", false, nil, false)
		self:Ability("eggs"):Say("runaway"):Sound("Alarm")
		self:Ability("eggs"):Say("runaway"):DelayedMessage(timer.eggsHatch - timer.eggsWarning, L["msg_eggsHatch"], "Urgent", false, nil, false)
		self:Ability("eggs"):Say("runaway"):DelayedSound(timer.eggsHatch - timer.eggsWarning, "RunAway", "eggs")

		eggsHatchAt = GetTime() + timer.eggsHatch
		eggsFound, eggsFoundCount = {}, 0
		if self:WantsEggs() then
			self:OnCreatureAppear("IncindisEggs", eggNames, "EggAppears", timer.eggsSearchFor)
		end
	end
end

function module:Test()
	BigWigs:ToggleActive(true)
	BigWigs:EnableModule(self:ToString())
	self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Incindis's Quaking Stomp hits Pookers for 975.")
end
-- /run BigWigs:GetModule("Incindis"):Test()

function module:TestEggs()
	BigWigs:ToggleActive(true)
	BigWigs:EnableModule(self:ToString())
	-- local only: no raid syncs, so it's safe to run in a raid
	eggsSoonSent = nil
	eggsSeen = nil
	self:EggsSoon()
	self:ScheduleEvent("IncindisTestEggs", function()
		self:Eggs()
		-- don't leave a live pull's state armed after the test
		if not self.engaged then
			eggsSoonSent = nil
			eggsSeen = nil
		end
	end, 3)
end
-- /run BigWigs:GetModule("Incindis"):TestEggs()

-- after a /reload in the fight (Reload.lua)
-- not kept: worldIcon, set for each icon
module.raidMarks = { novaDrawnAt = "mine" }
module:KeepOnReload(function(keep)
	eggsSoonSent = keep("eggsSoonSent", eggsSoonSent)
	eggsSeen = keep("eggsSeen", eggsSeen)
	eggsHatchAt = keep("eggsHatchAt", eggsHatchAt, "time")
	eggsFound = keep("eggsFound", eggsFound)
	eggsFoundCount = keep("eggsFoundCount", eggsFoundCount)
end)
