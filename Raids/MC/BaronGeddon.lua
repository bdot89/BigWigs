
local module, L = BigWigs:ModuleDeclaration("Baron Geddon", "Molten Core")

module.revision = 30075
module.enabletrigger = module.translatedName
module.toggleoptions = {"bomb", "inferno", "armageddon", "ignite", "icon", "drawareas", "worldicons", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	bomb = "bar message sound sign countdown me",
	inferno = "bar message sound sign countdown",
	armageddon = "bar message sound",
	ignite = "bar message sound sign for:magic",
}
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Molten Core"],
	AceLibrary("Babble-Zone-2.2")["Molten Core"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Baron",
	
	bomb_cmd = "bomb",
	bomb_name = "Living Bomb Alert",
	bomb_desc = "Warn for Living Bomb. With the bomb on you, /say tells it, then counts its last three seconds.",
	
	inferno_cmd = "inferno",
	inferno_name = "Inferno Alert",
	inferno_desc = "Warn for Inferno",
	
	armageddon_cmd = "armageddon",
	armageddon_name = "Armageddon Alert",
	armageddon_desc = "Warn for Armageddon",

	ignite_cmd = "ignite",
	ignite_name = "Ignite Mana Alert",
	ignite_desc = "Warn for Ignite Mana",

	icon_cmd = "icon",
	icon_name = "Raid Icon on Bomb",
	icon_desc = "Put a Raid Icon on the person who's the bomb. (Requires assistant or higher)",

	worldicons_cmd = "worldicons",
	worldicons_name = "Living Bomb and Inferno World Icons",
	worldicons_desc = "Show the Living Bomb icon over the player who is the bomb, with their name and the time before it goes off, and the Inferno icon over Geddon with the time it still lasts (DucielPerf 1.4 for the time). No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer; does nothing without it.",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Living Bomb explosion (18 yd) around the bomb and Inferno (20 yd) around Geddon. Needs the DucielPerf DLL; does nothing without it.",
	
	
	trigger_bombYou = "You are afflicted by Living Bomb.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_bombOther = "^(.+) is afflicted by Living Bomb.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_bombFade = "Living Bomb fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_bomb = " Bomb!",
	bar_bombCd = "Next Living Bomb",
	msg_bomb = " is the Bomb!",
	msg_bombYou = "You are the bomb - RUN AWAY!",
	
	trigger_inferno = "Baron Geddon gains Inferno.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	trigger_infernoFade = "Inferno fades from Baron Geddon.", --CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_infernoCd = "Inferno CD",
	bar_infernoSoon = "Inferno Soon...",
	bar_infernoChannel = "Inferno!",
	
	trigger_infernoYou = "Baron Geddon's Inferno hits you for", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_infernoYou = "Get out of Inferno!",
	
	trigger_armageddon = "Baron Geddon is afflicted by Armageddon.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE
	bar_armageddon = "Armageddon!",
	msg_armageddon = "Armageddon - Kill Baron Geddon!",
	
	trigger_ignite = "afflicted by Ignite Mana", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_ignite2 = "Ignite Mana was resisted", --CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_igniteCd = "Ignite Mana CD",
	msg_ignite = "Ignite Mana - Dispel! (Classes with Mana only)",
} end)

local timer = {
	bomb = 8,
	-- MC Chronicle logs (Nov 2026): the first bomb 15.5-19.5 s after the pull (11),
	-- then 11.9-14.8 s apart (21)
	bombFirstCd = {15.5,19.5},
	bombCd = {11.9,14.8},

	infernoFirstCd = 18, --{18,24}, saw 21, 23.679
	infernoFirstSoon = 6,
	infernoChannel = 8,
	infernoCd = 10, --{10,16}, saw 11.766, 13.2
	infernoSoon = 6,
	
	
	armageddon = 8,
	
	firstIgniteCd = {10,15}, --saw 12.918
	igniteCd = {20,30}, --saw 27.381
}
local icon = {
	bomb = "inv_enchant_essenceastralsmall",
	inferno = "Spell_Fire_Incinerate",
	armageddon = "Spell_Fire_SelfDestruct",
	ignite = "Spell_Fire_Incinerate",
}
-- Inferno (19695) over Geddon, with the time it still lasts: 8 s (Spell.dbc; 7.92-8.02 s from
-- the aura's gain to its loss, 18 whole ones in 14 Chronicle logs). Gone when it fades, at his
-- death or the end of the fight (Plugins/WorldIcons.lua). Ignite Mana shares the image, but
-- only on players. height: the default (his name point) puts it just over his head, seen in game.
local infernoIcon = { aura = "Inferno", spell = 19695, duration = timer.infernoChannel, size = 2.5, height = nil,
	texture = "Interface\\Icons\\" .. icon.inferno, auraTexture = "Interface\\Icons\\" .. icon.inferno }
local color = {
	bomb = "Cyan",
	bombCd = "Cyan",
	
	infernoCd = "Black",
	infernoSoon = "Orange",
	infernoChannel = "Red",
	
	armageddon = "White",
	ignite = "Blue",
}
local syncName = {
	bomb = "GeddonBomb"..module.revision,
	bombFade = "GeddonBombStop"..module.revision,
	
	inferno = "GeddonInferno"..module.revision,
	infernoFade = "GeddonInfernoFade"..module.revision,
	
	armageddon = "Geddonarmageddon"..module.revision,
	ignite = "Geddonignite"..module.revision,
}

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
		
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_bombYou, trigger_ignite
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_bombOther, trigger_ignite
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_bombOther, trigger_ignite
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_inferno
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_bombFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_bombFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_bombFade, trigger_infernoFade

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_infernoYou
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "Event") --trigger_armageddon
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_ignite2
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_ignite2


	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --Living Bomb and Inferno world icons
	end

	self:ThrottleSync(5, syncName.bomb)
	self:ThrottleSync(3, syncName.bombFade)
	
	self:ThrottleSync(5, syncName.inferno)
	self:ThrottleSync(5, syncName.infernoFade)
	
	self:ThrottleSync(4, syncName.armageddon)
	self:ThrottleSync(4, syncName.ignite)
end

function module:OnEngage()
	if self.db.profile.inferno then
		self:Ability("inferno"):Bar(L["bar_infernoCd"], timer.infernoFirstCd, icon.inferno, true, color.infernoCd)
		self:Ability("inferno"):Countdown(L["bar_infernoCd"], timer.infernoFirstCd)
		self:Ability("inferno"):DelayedBar(timer.infernoFirstCd, L["bar_infernoSoon"], timer.infernoFirstSoon, icon.inferno, true, color.infernoSoon)
	end
	self:ScheduleInfernoSoonArea(timer.infernoFirstCd, timer.infernoFirstSoon)

	if self.db.profile.ignite then
		self:Ability("ignite"):IntervalBar(L["bar_igniteCd"], timer.firstIgniteCd[1], timer.firstIgniteCd[2], icon.ignite, true, color.ignite)
	end

	if self.db.profile.bomb then
		self:Ability("bomb"):IntervalBar(L["bar_bombCd"], timer.bombFirstCd[1], timer.bombFirstCd[2], icon.bomb, true, color.bombCd)
	end
end

function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_bombYou"] then
		self:BombIcon(UnitName("Player"), UnitName("Player"), "line")
		self:Sync(syncName.bomb .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_bombOther"]) then
		local _,_, bombPlayer,_ = string.find(msg, L["trigger_bombOther"])
		self:BombIcon(bombPlayer, bombPlayer, "line")
		self:Sync(syncName.bomb .. " " .. bombPlayer)
		
	elseif string.find(msg, L["trigger_bombFade"]) then
		local _,_, bombFadePlayer,_ = string.find(msg, L["trigger_bombFade"])
		if bombFadePlayer == "you" then bombFadePlayer = UnitName("Player") end
		if bombFadePlayer == UnitName("Player") then self:CancelSayCountdown("bomb") end
		self:Sync(syncName.bombFade .. " " .. bombFadePlayer)
		
		
	elseif msg == L["trigger_inferno"] then
		self:AuraIcon(infernoIcon, module.translatedName, "line")
		self:Sync(syncName.inferno)
	
	elseif msg == L["trigger_infernoFade"] then
		self:Sync(syncName.infernoFade)
	
	elseif string.find(msg, L["trigger_infernoYou"]) and self.db.profile.inferno then
		self:InfernoYou()
		
	elseif msg == L["trigger_armageddon"] then
		self:Sync(syncName.armageddon)
		
	elseif string.find(msg, L["trigger_ignite"]) or string.find(msg, L["trigger_ignite2"]) then
		self:Sync(syncName.ignite)
	end
end


-- Living Bomb (20475). With SuperWoW the cast gives the player's GUID; the icon then waits
-- for the debuff to show on them (it can be resisted).
local LIVING_BOMB = 20475
local bombAura = { spell = LIVING_BOMB, texture = "Interface\\Icons\\" .. icon.bomb }
-- (debuff: kept on the bomb until it goes off, also when Geddon dies first)
-- Under it the player's name, in the middle the time left (DucielPerf 1.4). `from`:
--   "cast": seen with SuperWoW, the aura starts now;
--   "line": this client's own combat log. With SuperWoW the cast would have been seen: without
--     it the start isn't known (the player has just come into view), so no time;
--   "sync": another raider's, maybe late: no time.
-- A countdown running is only started again by a cast.
function module:BombIcon(player, who, from)
	local known = from == "cast" or (from == "line" and not (SUPERWOW_VERSION or SetAutoloot))
	self:WorldIcon("bomb" .. player, who, { spell = LIVING_BOMB, size = 2, float = true, aura = bombAura, debuff = "Living Bomb",
		confirm = from == "cast", bottomText = player,
		countdown = known and timer.bomb or nil, keepCountdown = from ~= "cast" }, timer.bomb + 1)
end

function module:UNIT_CASTEVENT(caster, target, action, spell)
	if spell == infernoIcon.spell then
		if action == "CAST" then self:AuraIcon(infernoIcon, caster, "cast") end -- (instant, on himself)
		return
	end
	if spell ~= LIVING_BOMB or action ~= "CAST" or not target then return end
	local name = UnitName(target)
	if name then self:BombIcon(name, target, "cast") end
end

-- Spell.dbc: Explosion (20476) radius 18 yd; Inferno damage (19698) radius 20 yd
local area = {
	-- aura: kept on the bomb until it goes off, also when Geddon dies first
	bomb = { shape = "circle", radius = 18, r = 1, g = 0.1, b = 0, fill = 0.15, edge = 0.9, aura = "Living Bomb" },
	inferno = { shape = "circle", radius = 20, r = 1, g = 0.45, b = 0, fill = 0.2, edge = 0.9 },
	-- the same range, faded, from "Inferno Soon" until it starts, to get out in time
	infernoSoon = { shape = "circle", radius = 20, r = 1, g = 0.45, b = 0, fill = 0.06, edge = 0.4 },
}

function module:BigWigs_RecvSync(sync, rest, nick)
	-- the world icon, the circles (drawareas) and the raid mark have their own options
	if sync == syncName.bomb and rest then
		self:BombIcon(rest, rest, "sync")
	elseif sync == syncName.bombFade and rest then
		self:RemoveWorldIcon("bomb" .. rest)
	end

	if sync == syncName.bomb and rest then
		self:DrawArea("bomb" .. rest, rest, area.bomb, timer.bomb + 1)
		self:BombMark(rest)
		if self.db.profile.bomb then self:Bomb(rest) end
	elseif sync == syncName.bombFade and rest then -- also with the options turned off meanwhile
		self:BombFade(rest)
	
	elseif sync == syncName.inferno then
		self:AuraIcon(infernoIcon, module.translatedName) -- (its own option; no time: maybe late)
		self:CancelScheduledEvent("GeddonInfernoSoonArea")
		self:RemoveArea("infernoSoon")
		self:DrawArea("inferno", module.translatedName, area.inferno, timer.infernoChannel + 1)
		if self.db.profile.inferno then self:Inferno() end
	elseif sync == syncName.infernoFade then
		self:RemoveArea("inferno")
		self:ScheduleInfernoSoonArea(timer.infernoCd, timer.infernoSoon)
		if self.db.profile.inferno then self:InfernoFade() end
	
	elseif sync == syncName.armageddon and self.db.profile.armageddon then
		self:Armageddon()
	
	elseif sync == syncName.ignite and self.db.profile.ignite then
		self:Ignite()
	end
end

-- after `delay` s, the faded Inferno range for the "soon" window (+2 s margin;
-- removed when Inferno starts)
function module:ScheduleInfernoSoonArea(delay, window)
	self:CancelScheduledEvent("GeddonInfernoSoonArea")
	self:ScheduleEvent("GeddonInfernoSoonArea", self.InfernoSoonArea, delay, self, window)
end
function module:InfernoSoonArea(window)
	self:DrawArea("infernoSoon", module.translatedName, area.infernoSoon, window + 2)
end

function module:Bomb(rest)
	self:Ability("bomb"):IntervalBar(L["bar_bombCd"], timer.bombCd[1], timer.bombCd[2], icon.bomb, true, color.bombCd)
	self:Ability("bomb", rest):Bar(rest..L["bar_bomb"], timer.bomb, icon.bomb, true, color.bomb)
	self:Ability("bomb", rest):Countdown(rest..L["bar_bomb"], timer.bomb)
	self:Ability("bomb", rest):Say("runaway"):OnYou(L["msg_bombYou"], rest..L["msg_bomb"], "Urgent")
	
	if rest == UnitName("Player") then
		BigWigs:SendChat(UnitName("Player").." is the Bomb!","SAY")
		self:SayCountdown("bomb", "Bomb", timer.bomb, bombAura)
		self:Ability("bomb", rest):WarningSign(icon.bomb, timer.bomb)
		self:Ability("bomb", rest):Say("runaway"):Sound("RunAway")
	end
	-- its bar and the sign on you last as long as it does, also when Geddon dies first
	self:PlayerDebuff("bomb" .. rest, rest, { aura = "Living Bomb", check = bombAura,
		bar = rest..L["bar_bomb"], sign = rest == UnitName("Player") and icon.bomb or nil }, timer.bomb)
end

function module:BombMark(rest)
	if self.db.profile.icon and self:SetRaidTargetForPlayer(rest, 8) then
		-- in case the fade is missed
		self:ScheduleEvent("GeddonBombMark" .. rest, self.BombMarkFade, timer.bomb + 1, self, rest)
	end
end

-- the player's own mark comes back
function module:BombMarkFade(player)
	self:CancelScheduledEvent("GeddonBombMark" .. player)
	self:RestorePreviousRaidTargetForPlayer(player)
end

function module:BombFade(rest)
	self:PlayerDebuffOver("bomb" .. rest)
	self:RemoveArea("bomb" .. rest)
	self:RemoveBar(rest..L["bar_bomb"])
	if rest == UnitName("Player") then
		self:CancelSayCountdown("bomb")
		self:RemoveWarningSign(icon.bomb)
	end
	self:BombMarkFade(rest)
end

function module:Inferno()
	self:RemoveBar(L["bar_infernoCd"])
	self:CancelDelayedBar(L["bar_infernoSoon"])
	self:RemoveBar(L["bar_infernoSoon"])
	
	self:Ability("inferno"):Bar(L["bar_infernoChannel"], timer.infernoChannel, icon.inferno, true, color.infernoChannel)
end

function module:InfernoFade()
	self:RemoveBar(L["bar_infernoChannel"])

	self:Ability("inferno"):Bar(L["bar_infernoCd"], timer.infernoCd, icon.inferno, true, color.infernoCd)
	self:Ability("inferno"):Countdown(L["bar_infernoCd"], timer.infernoCd)
	self:Ability("inferno"):DelayedBar(timer.infernoCd, L["bar_infernoSoon"], timer.infernoSoon, icon.inferno, true, color.infernoSoon)
end

function module:InfernoYou()
	if BigWigs:IsMob(UnitName("Target"), "Baron Geddon") and UnitName("TargetTarget") == UnitName("Player") then return end
	
	self:Ability("inferno"):Say("move"):UnderYou(L["msg_infernoYou"], nil, "Personal")
	self:Ability("inferno"):Say("move"):Sound("Info")
	self:Ability("inferno"):WarningSign(icon.inferno, 0.7)
end

function module:Armageddon()
	self:RemoveBar(L["bar_infernoCd"])
	self:CancelDelayedBar(L["bar_infernoSoon"])
	self:RemoveBar(L["bar_infernoSoon"])
	self:RemoveBar(L["bar_infernoChannel"])
	self:CancelScheduledEvent("GeddonInfernoSoonArea")
	self:RemoveArea("infernoSoon")
	self:RemoveArea("inferno")
	self:RemoveBar(L["bar_igniteCd"])
	
	self:Ability("armageddon"):Bar(L["bar_armageddon"], timer.armageddon, icon.armageddon, true, color.armageddon)
	self:Ability("armageddon"):Message(L["msg_armageddon"], "Important", false, nil, false)
	self:Ability("armageddon"):Sound("Beware")
end

function module:Ignite()
	self:Ability("ignite"):IntervalBar(L["bar_igniteCd"], timer.igniteCd[1], timer.igniteCd[2], icon.ignite, true, color.ignite)

	self:AbilityFor("ignite", nil, "magic"):WarningSign(icon.ignite, 0.7)
	self:AbilityFor("ignite", nil, "magic"):Say("dispel"):Sound("Info")
	self:AbilityFor("ignite", nil, "magic"):Say("dispel"):Message(L["msg_ignite"], "Important", false, nil, false)
end
