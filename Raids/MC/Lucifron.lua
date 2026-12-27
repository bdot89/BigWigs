
local module, L = BigWigs:ModuleDeclaration("Lucifron", "Molten Core")

module.revision = 30085
module.enabletrigger = module.translatedName
module.toggleoptions = {"curse", "doom", "mc", "mcdamage", "worldicons", -1, "shock", -1, "adds", "enrage", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	curse = "bar message sound sign countdown for:curse",
	doom = "bar message sound sign countdown for:magic",
	mc = "bar message sound sign me for:interrupt+magic",
	mcdamage = "message sound sign",
	shock = "bar",
	adds = "message sound",
	enrage = "message sound",
}
module.wipemobs = {"Flamewaker Protector"}

L:RegisterTranslations("enUS", function() return {
	cmd = "Lucifron",
	
	curse_cmd = "curse",
	curse_name = "Lucifron's Curse Alert",
	curse_desc = "Warn for Lucifron's Curse",

	doom_cmd = "doom",
	doom_name = "Impending Doom Alert",
	doom_desc = "Warn for Impending Doom",
	
	mc_cmd = "mc",
	mc_name = "Dominate Mind Alert",
	mc_desc = "Warn for Dominate Mind.",

	mcdamage_cmd = "mcdamage",
	mcdamage_name = "Hitting Mind Controlled Player Alert",
	mcdamage_desc = "Warn you when your damage lands on a mind-controlled raid member",
	msg_mcDamage = "STOP - you are hitting %s (mind controlled)!",
	sign_mcDamage = "STOP DPS",

	worldicons_cmd = "worldicons",
	worldicons_name = "Dominate Mind World Icon",
	worldicons_desc = "Show the Dominate Mind icon over every mind-controlled player, with their name and the time left. No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

	shock_cmd = "shock",
	shock_name = "Shadow Shock Alert",
	shock_desc  = "Warn for Shadow Shock",
	
	adds_cmd = "adds",
	adds_name = "Add Dies Alert",
	adds_desc = "Warn for Adds Deaths",

	enrage_cmd = "enrage",
	enrage_name = "Protector Enrage Alert",
	enrage_desc = "Warn when the remaining Flamewaker Protectors enrage (Lucifron at 20% health)",

	--OctoWoW: with Lucifron at 20% the Protectors still alive gain Enrage (spell 44057):
		--+25% damage done, -40% damage taken, no duration
	trigger_addEnrage = "Flamewaker Protector gains Enrage.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
	msg_addEnrageSoon = "Lucifron near 20% - Protectors still alive will Enrage!",
	msg_addEnrage = "Protectors Enraged - Damage +25%, Damage Taken -40%",

	trigger_curse = "afflicted by Lucifron's Curse.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_curse2 = "Lucifron's Curse was resisted", --CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_curseCd = "Next Lucifron's Curse",
	msg_curse = "Lucifron's Curse - Decurse!",
	
	trigger_doom = "afflicted by Impending Doom.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_doom2 = "Impending Doom was resisted", --CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_doomCd = "Next Impending Doom",
	bar_doomDmg = "Impending Doom!",
	msg_doom = "Impending Doom - Dispel!",
	
	trigger_shadowShock = "Lucifron's Shadow Shock", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_shadowShockCd = "Shadow Shock CD",
	
	trigger_mcYou = "You are afflicted by Dominate Mind", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_mcOther2 = "^(.+) %(.+%) is afflicted by Dominate Mind", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
	trigger_mcOther = "^(.+) is afflicted by Dominate Mind", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
	trigger_mcFade = "Dominate Mind fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_mcCd = "MC CD",
	bar_mc = " MC ",
	msg_mc = " MC - Dispel!",
	
	trigger_mcCast = "Flamewaker Protector begins to cast Dominate Mind.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_mcCast = "Casting MC!",
	msg_mcCast = "Casting MC - Interrupt!",
	
	msg_addDead = "/4 Flamewaker Protectors Dead", --OctoWoW: four Protectors, not two

	trigger_deadYou = "You die.", --CHAT_MSG_COMBAT_FRIENDLY_DEATH
	trigger_deadOther = "^(.+) dies.", --CHAT_MSG_COMBAT_FRIENDLY_DEATH
} end)

local timer = {
	curseFirstCd = 20,
	curseCd = 15,

	impendingDoomCd = 10,
	impendingDoomDur = 10,
	
	--OctoWoW, Chronicle 10 kills (2026-12): first Dominate Mind lands 10.7-13.1, later ones are
		--irregular (10-25 sec apart), so only the first gets a bar
	mcFirstCd = {10.5,13},
	mcCast = 2,
	mc = 15,

	--OctoWoW: first at 4.9-6, then every 6 sec
	shadowShockFirstCd = {4.9,6},
	shadowShockCd = 6,
}
local icon = {
	curse = "Spell_Shadow_BlackPlague",
	impendingDoom = "Spell_Shadow_NightOfTheDead",
	mc = "Spell_Shadow_ShadowWordDominate",
	shadowShock = "spell_shadow_shadowbolt",
}
-- over each player under it (Plugins/WorldIcons.lua). It ends with the Protector that cast it.
local mcIcon = { aura = "Dominate Mind", spell = 20604, duration = timer.mc, size = 2, showName = true,
	texture = "Interface\\Icons\\" .. icon.mc, auraTexture = "Interface\\Icons\\" .. icon.mc }
local color = {
	curse = "Blue",
	
	impendingDoomCd = "White",
	impendingDoomDur = "Black",
	
	mcCd = "Orange",
	mcCast = "Cyan",
	mc = "Red",
	
	shadowShockCd = "Magenta",
}
local syncName = {
	curse = "LucifronCurseRep"..module.revision,
	impendingDoom = "LucifronDoomRep"..module.revision,
	
	mc = "LucifronMc"..module.revision,
	mcCast = "LucifronMcCast"..module.revision,
	mcFade = "LucifronMcFade"..module.revision,
	
	shock = "LucifronShock"..module.revision,
	
	addDead = "LucifronAddDead"..module.revision,

	addEnrageSoon = "LucifronAddEnrageSoon"..module.revision,
	addEnrage = "LucifronAddEnrage"..module.revision,
}

local addDead = 0
local addsTotal = 4
local enrageSoon = nil

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_curse, trigger_doom, trigger_mcYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_curse, trigger_doom, trigger_mcOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_curse, trigger_doom, trigger_mcOther
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE", "Event") --trigger_mcOther
	self:RegisterEvent("CHAT_MSG_COMBAT_SELF_HITS", "McDamage") --hitting a mind-controlled player
	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "McDamage")
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_mcFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_mcFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_mcFade
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_shadowShock
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_curse2, trigger_doom2, trigger_shadowShock
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_curse2, trigger_doom2, trigger_shadowShock, trigger_mcCast
	
	-- CHAT_MSG_COMBAT_FRIENDLY_DEATH (trigger_deadYou, trigger_deadOther) arrives via
	-- OnFriendlyDeath: Core's SetupModule re-registers that event after OnEnable,
	-- which replaced a handler registered here
	
	
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT") --mcIcon
	end
	self:ThrottleSync(5, syncName.curse)
	self:ThrottleSync(5, syncName.impendingDoom)
	
	self:ThrottleSync(0.1, syncName.mc)
	self:ThrottleSync(1, syncName.mcCast)
	self:ThrottleSync(0.1, syncName.mcFade)
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event") --trigger_addEnrage
	self:RegisterEvent("UNIT_HEALTH") --addEnrageSoon

	self:ThrottleSync(5, syncName.shock)
	self:ThrottleSync(0.5, syncName.addDead)
	self:ThrottleSync(30, syncName.addEnrageSoon)
	self:ThrottleSync(30, syncName.addEnrage)
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH") --addDead, mcFade
end

function module:OnEngage()
	addDead = 0
	self:McDamageReset()
	enrageSoon = nil

	if self.db.profile.curse then
		self:Ability("curse"):Bar(L["bar_curseCd"], timer.curseFirstCd, icon.curse, true, color.curse)
		self:Ability("curse"):Countdown(L["bar_curseCd"], timer.curseFirstCd)
	end
	
	if self.db.profile.doom then
		self:Ability("doom"):Bar(L["bar_doomCd"], timer.impendingDoomCd, icon.impendingDoom, true, color.impendingDoomCd)
	end
	
	if self.db.profile.mc then
		self:Ability("mc"):IntervalBar(L["bar_mcCd"], timer.mcFirstCd[1], timer.mcFirstCd[2], icon.mc, true, color.mcCd)
	end
	
	if self.db.profile.shock then
		self:Ability("shock"):IntervalBar(L["bar_shadowShockCd"], timer.shadowShockFirstCd[1], timer.shadowShockFirstCd[2], icon.shadowShock, true, color.shadowShockCd)
	end
end

function module:OnDisengage()
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)

	if (BigWigs:IsMobDeath(msg, "Flamewaker Protector")) then
		addDead = addDead + 1
		if addDead <= addsTotal then
			self:Sync(syncName.addDead .. " " .. addDead)
		end
	
	elseif string.find(msg, L["trigger_deadOther"]) then
		local _,_, deadPerson, _ = string.find(msg, L["trigger_deadOther"])
		if deadPerson ~= "Flamewaker Protector" and deadPerson ~= "Lucifron" then
			self:Sync(syncName.mcFade .. " " .. deadPerson)
		end
	end
end

function module:OnFriendlyDeath(msg)
	self:Event(msg)
end

function module:UNIT_HEALTH(msg)
	if enrageSoon or not BigWigs:IsMob(UnitName(msg), module.translatedName) then return end

	local healthMax = UnitHealthMax(msg)
	if not healthMax or healthMax == 0 then return end

	local healthPct = UnitHealth(msg) * 100 / healthMax
	if healthPct > 20 and healthPct <= 26 then
		enrageSoon = true
		--nothing left to enrage once all four Protectors are dead
		if addDead < addsTotal then
			self:Sync(syncName.addEnrageSoon)
		end
	end
end

-- Hitting a mind-controlled raid member: tell the player doing it to stop.
local mcNames = {} -- name -> GetTime() when the mind control runs out
local lastMcDamage = 0
local mcVictimPatterns = {
	"^You hit (.+) for ",
	"^You crit (.+) for ",
	"^Your .+ hits (.+) for ",
	"^Your .+ crits (.+) for ",
	"^(.+) suffers .+ from your ",
}

function module:McDamageReset()
	for name in pairs(mcNames) do
		mcNames[name] = nil
	end
	lastMcDamage = 0
end

function module:McDamage(msg)
	if not self.db.profile.mcdamage then return end
	-- an attackable raid member is a charmed one, so the target check also catches a
	-- mind control whose chat line was missed
	local targetInRaid = UnitInRaid("target") and UnitCanAttack("player", "target")
	if not targetInRaid and not next(mcNames) then return end

	local name
	for i = 1, table.getn(mcVictimPatterns) do
		_, _, name = string.find(msg, mcVictimPatterns[i])
		if name then break end
	end
	if not name then return end

	local now = GetTime()
	local ends = mcNames[name]
	if not (ends and now < ends) and not (targetInRaid and UnitName("target") == name) then return end
	if now - lastMcDamage < 3 then return end
	lastMcDamage = now

	self:Ability("mcdamage"):Say("stopattacking"):Message(string.format(L["msg_mcDamage"], name), "Personal", true, nil, false)
	self:Ability("mcdamage"):WarningSign(icon.mc, 2, true, L["sign_mcDamage"])
	self:Ability("mcdamage"):Say("stopattacking"):Sound("Beware")
end

function module:Event(msg)
	if string.find(msg, " from your ", 1, true) then
		self:McDamage(msg) -- your DoT ticking on a mind-controlled player
	end
	if msg == L["trigger_addEnrage"] then
		self:Sync(syncName.addEnrage)

	elseif string.find(msg, L["trigger_curse"]) or string.find(msg, L["trigger_curse2"]) then
		self:Sync(syncName.curse)
	
	elseif string.find(msg, L["trigger_doom"]) or string.find(msg, L["trigger_doom2"]) then
		self:Sync(syncName.impendingDoom)
	
	
	elseif msg == L["trigger_mcCast"] then
		self:Sync(syncName.mcCast)
	
	elseif msg == L["trigger_mcYou"] then
		self:AuraIcon(mcIcon, UnitName("player"), "line")
		self:Sync(syncName.mc .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_mcOther2"]) then
		local _,_, mcPerson, _ = string.find(msg, L["trigger_mcOther2"])
		self:AuraIcon(mcIcon, mcPerson, "line")
		self:Sync(syncName.mc .. " " .. mcPerson)

	elseif string.find(msg, L["trigger_mcOther"]) then
		local _,_, mcPerson, _ = string.find(msg, L["trigger_mcOther"])
		self:AuraIcon(mcIcon, mcPerson, "line")
		self:Sync(syncName.mc .. " " .. mcPerson)
	
	elseif string.find(msg, L["trigger_mcFade"]) then
		local _,_, mcFadePerson, _ = string.find(msg, L["trigger_mcFade"])
		if mcFadePerson == "you" then mcFadePerson = UnitName("Player") end
		self:Sync(syncName.mcFade .. " " .. mcFadePerson)

	elseif msg == L["trigger_deadYou"] then
		self:Sync(syncName.mcFade .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_deadOther"]) then
		local _,_, mcFadePerson, _ = string.find(msg, L["trigger_deadOther"])
		self:Sync(syncName.mcFade .. " " .. mcFadePerson)
		
		
	elseif string.find(msg, L["trigger_shadowShock"]) then
		self:Sync(syncName.shock)
	end
end


function module:UNIT_CASTEVENT(caster, target, action, spell, castTime)
	if spell ~= mcIcon.spell then return end
	if action == "START" then -- (raid mark of the Protector that casts)
		local seconds = castTime and castTime > 0 and castTime / 1000 or timer.mcCast
		self:MobCast(caster, seconds, L["bar_mcCast"], L["msg_mcCast"])
	elseif action == "CAST" then
		self:AuraIcon(mcIcon, target, "cast")
	end
	if action == "CAST" or action == "FAIL" then self:MobCastOver(caster, L["bar_mcCast"]) end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if rest and sync == syncName.mc then
		self:AuraIcon(mcIcon, rest)
		mcNames[rest] = GetTime() + timer.mc + 1
	elseif rest and sync == syncName.mcFade then
		mcNames[rest] = nil
	end

	if sync == syncName.curse and self.db.profile.curse then
		self:Curse()
	
	elseif sync == syncName.impendingDoom and self.db.profile.doom then
		self:ImpendingDoom()
	
	elseif sync == syncName.mcCast and self.db.profile.mc then
		self:McCast()
	elseif sync == syncName.mc and rest and self.db.profile.mc then
		self:Mc(rest)
	elseif sync == syncName.mcFade and rest then -- also with the option turned off meanwhile
		self:McFade(rest)
	
	elseif sync == syncName.shock and self.db.profile.shock then
		self:ShadowShock()
		
	elseif sync == syncName.addDead and rest and self.db.profile.adds then
		self:AddDead(rest)

	elseif sync == syncName.addEnrageSoon and self.db.profile.enrage then
		self:AddEnrageSoon()
	elseif sync == syncName.addEnrage and self.db.profile.enrage then
		self:AddEnrage()
	end
end


function module:Curse()
	self:Ability("curse"):Bar(L["bar_curseCd"], timer.curseCd, icon.curse, true, color.curse)
	self:Ability("curse"):Countdown(L["bar_curseCd"], timer.curseCd)
	self:AbilityFor("curse", nil, "curse"):Say("dispel"):Message(L["msg_curse"], "Urgent", false, nil, false)
	self:AbilityFor("curse", nil, "curse"):Say("dispel"):Sound("Info")
	self:AbilityFor("curse", nil, "curse"):WarningSign(icon.curse, 1)
end

function module:ImpendingDoom()
	self:RemoveBar(L["bar_doomCd"])
	
	self:Ability("doom"):Bar(L["bar_doomDmg"], timer.impendingDoomDur, icon.impendingDoom, true, color.impendingDoomDur)
	self:Ability("doom"):Countdown(L["bar_doomDmg"], timer.impendingDoomDur)
	self:AbilityFor("doom", nil, "magic"):Say("dispel"):Message(L["msg_doom"], "Urgent", false, nil, false)
	self:AbilityFor("doom", nil, "magic"):Say("dispel"):Sound("Info")
	self:AbilityFor("doom", nil, "magic"):WarningSign(icon.impendingDoom, 1)
	
	self:Ability("doom"):DelayedBar(timer.impendingDoomDur, L["bar_doomCd"], timer.impendingDoomCd, icon.impendingDoom, true, color.impendingDoomCd)
end

function module:McCast()
	self:RemoveBar(L["bar_mcCd"])
	
	self:Ability("mc"):Bar(L["bar_mcCast"], timer.mcCast, icon.mc, true, color.mcCast)
	self:AbilityFor("mc", nil, "interrupt"):Say("interrupt"):MobCastMessage(L["msg_mcCast"], "Important", false, nil, false)
	self:AbilityFor("mc", nil, "interrupt"):WarningSign(icon.mc, 0.7)
end

function module:Mc(rest)
	self:RemoveBar(L["bar_mcCast"])
	
	if self:SetRaidTargetForPlayer(rest, 4) then
		-- in case the fade is missed
		self:ScheduleEvent("LucifronMcMark" .. rest, self.McMarkFade, timer.mc + 1, self, rest)
	end

	self:Ability("mc", rest):Bar(rest..L["bar_mc"].. ">Click Me<", timer.mc, icon.mc, true, color.mc)
	self:SetCandyBarOnClick("BigWigsBar "..rest..L["bar_mc"].. ">Click Me<", function(name, button, extra) TargetByName(extra, true) end, rest)
	
	self:AbilityFor("mc", rest, "magic"):Say("dispel"):Message(rest..L["msg_mc"], "Attention", false, nil, false)
	self:AbilityFor("mc", rest, "magic"):Say("dispel"):Sound("Beware")
	self:AbilityFor("mc", rest, "magic"):WarningSign(icon.mc, 0.7)
end

function module:McFade(rest)
	self:RemoveBar(rest..L["bar_mc"].. ">Click Me<")
	self:McMarkFade(rest)
end

-- the player's own mark comes back. Also called for every death in the raid: nothing
-- happens for a player this module did not mark.
function module:McMarkFade(player)
	self:CancelScheduledEvent("LucifronMcMark" .. player)
	self:RestorePreviousRaidTargetForPlayer(player)
end

function module:ShadowShock()
	self:Ability("shock"):Bar(L["bar_shadowShockCd"], timer.shadowShockCd, icon.shadowShock, true, color.shadowShockCd)
end

function module:AddDead(rest)
	self:Ability("adds"):Message(rest..L["msg_addDead"], "Positive", false, nil, false)
end

function module:AddEnrageSoon()
	enrageSoon = true
	self:Ability("enrage"):Message(L["msg_addEnrageSoon"], "Attention", false, nil, false)
end

function module:AddEnrage()
	enrageSoon = true
	self:Ability("enrage"):Message(L["msg_addEnrage"], "Urgent", false, nil, false)
	self:Ability("enrage"):Sound("Beware")
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	addDead = keep("addDead", addDead)
	enrageSoon = keep("enrageSoon", enrageSoon)
	mcNames = keep("mcNames", mcNames, "time")
	lastMcDamage = keep("lastMcDamage", lastMcDamage, "time")
end)
