
local module, L = BigWigs:ModuleDeclaration("Death Talon Wyrmguard", "Blackwing Lair")

module.revision = 20043
module.enabletrigger = {module.translatedName, "Death Talon Overseer"} -- Overseers carry the same vulnerability buffs
module.toggleoptions = {"vulnerability", "brood", "bronze", "warstomp", "worldicons"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	vulnerability = "bar",
	bronze = "bar message sound sign",
	warstomp = "bar countdown",
}
module.trashMod = true
module.plateEnable = true -- SuperWoW + nampower: enabled by a nameplate (Plugins/TargetMonitor.lua)

L:RegisterTranslations("enUS", function() return {
	cmd = "Wyrmguard",

	warstomp_cmd = "warstomp",
	warstomp_name = "War Stomp Alert",
	warstomp_desc = "Warn for War Stomp (with SuperWoW: one bar per Wyrmguard)",

	vulnerability_cmd = "vulnerability",
	vulnerability_name = "Vulnerability",
	vulnerability_desc = "A bar per Wyrmguard and Death Talon Overseer naming the school it is vulnerable to, read from its Elemental Shield as soon as someone targets, mouses over or sees its nameplate (SuperWoW and nampower; without them, guessed from the damage it takes). Click the bar to announce it in raid chat, Alt-click to target the mob.",

	brood_cmd = "brood",
	brood_name = "Brood Power color",
	brood_desc = "Add each Wyrmguard's Brood Power color (Red, Blue, Green, Black, Bronze) to its vulnerability bar",

	worldicons_cmd = "worldicons",
	worldicons_name = "Vulnerability World Icons",
	worldicons_desc = "Show over each Wyrmguard and Death Talon Overseer the school it is vulnerable to (fire, frost, shadow, nature or arcane icon). Needs SuperWoW or nampower to read the school. Needs the DucielPerf DLL 1.2 or newer; does nothing without it.",

	bronze_cmd = "bronze",
	bronze_name = "Bronze Wyrmguard",
	bronze_desc = "Warn which Wyrmguard has Brood Power: Bronze (it spins the tank): an orange bar, a warning sign and a sound",

	hit = "hits",
	crit = "crits",
	vuln_bar = "%s Vulnerability",
	brood_suffix = " - %s",
	bronze_prefix = "BRONZE ",
	bronze_message = "Bronze Wyrmguard: %s",
	bronze_sign = "BRONZE: %s",
	no_mark = "No mark",
	vuln_announce = "%s: %s vulnerability",
	vuln_announce_brood = "%s: %s vulnerability (Brood Power: %s)",

	warstomp_trigger = "Death Talon Wyrmguard's War Stomp",
	warstomp_bar = "War Stomp CD",
	warstomp_mob_bar = "%s War Stomp",

	vulnerability_direct_test = "^[%w]+[%s's]* ([%w%s:]+) ([%w]+) Death Talon Wyrmguard for ([%d]+) ([%w]+) damage%.[%s%(]*([%d]*)",
	vulnerability_dots_test = "^Death Talon Wyrmguard suffers ([%d]+) ([%w]+) damage from [%w]+[%s's]* ([%w%s:]+)%.[%s%(]*([%d]*)",

	fire = "Fire",
	frost = "Frost",
	shadow = "Shadow",
	nature = "Nature",
	arcane = "Arcane",

	curseofdoom = "Curse of Doom",
	ignite = "Ignite",
	starfire = "Starfire",
	thunderfury = "Thunderfury",
} end )

local timer = {
	-- Chronicle logs (BWL, Nov-Dec 2026): 114 stomps of one mob, 8.1-13.5 s apart (p95);
	-- the first one 7.8-8.0 s after the mob enters combat (42 of 42 pulls)
	warstomp = {8, 13.5},
	warstompFirst = 7.9,
	vulnerability = 599,
}

local icon = {
	warstomp = "Ability_WarStomp",
	vulnerability = "Spell_Shadow_BlackPlague",
	shadow = "spell_shadow_shadowbolt",
	fire = "Spell_Fire_Fire",
	frost = "Spell_Frost_ChillingBlast",
	nature = "spell_nature_healingtouch",
	arcane = "spell_nature_starfall",
	bronze = "INV_Misc_Head_Dragon_Bronze",
}

local syncName = {
	warstomp = "WyrmguardWarstomp"..module.revision,
	-- followed by the mob GUID (one throttle per mob); rest = "<school> <mark or 0> [<brood color>]"
	vuln = "WyrmguardVuln"..module.revision,
}

-- The vulnerability is an Elemental Shield aura the mob spawns with (Chronicle UNIT_INFO lists
-- it on every Wyrmguard and Overseer before the pull): read straight from the unit's aura field
-- (nampower GetUnitField), else from SuperWoW's UnitBuff spell id.
local vulnSpells = {
	[22277] = "Fire",
	[22278] = "Frost",
	[22279] = "Shadow",
	[22280] = "Nature",
	[22281] = "Arcane",
}
-- Brood Power: one per Wyrmguard (Overseers have none). Ids from Spell.dbc.
local broodAura = {
	[22283] = "Red", [22284] = "Red", [22558] = "Red",
	[22285] = "Blue", [22290] = "Blue", [22559] = "Blue",
	[22286] = "Bronze", [22291] = "Bronze", [22311] = "Bronze", [22642] = "Bronze",
	[22287] = "Black", [22312] = "Black", [22560] = "Black",
	[22288] = "Green", [22289] = "Green", [22561] = "Green",
}
local broodColors = {Red = true, Blue = true, Bronze = true, Black = true, Green = true}
local vulnMobs = {
	["Death Talon Wyrmguard"] = true,
	["Death Talon Overseer"] = true,
}
local vulnColor = {
	Nature = "green",
	Frost = "blue",
	Fire = "red",
	Arcane = "pink",
	Shadow = "black",
}
local WAR_STOMP = 24375
local trackedVulns = {} -- guid -> { school = , brood = , mark = , text = , dead = }
local wyrmguards = {}   -- guid -> true: Wyrmguards seen alive (for the first War Stomp bar)
local stompText = {}    -- guid -> text of that mob's War Stomp bar
local stompSeen = {}    -- guid -> GetTime() of its last stomp (START and CAST of one stomp)
local stompCount = 0    -- numbers the unmarked mobs' stomp bars
local bronzeShown = {}  -- guid -> true once the Bronze warning went off
local raidTargets = {}
for i = 1, 40 do raidTargets[i] = "raid" .. i .. "target" end

local raidMarkNames = {
	[1] = "Star",
	[2] = "Circle",
	[3] = "Diamond",
	[4] = "Triangle",
	[5] = "Moon",
	[6] = "Square",
	[7] = "Cross",
	[8] = "Skull",
}

local vulnerability = nil
local stompNumber = 1

-- "0x" + 16 upper-case hex digits, as SuperWoW and BigWigs:GetNameplateGuids() give them
local function normalGuid(guid)
	if type(guid) ~= "string" then return nil end
	local head = string.sub(guid, 1, 2)
	if head ~= "0x" and head ~= "0X" then return nil end
	local digits = string.upper(string.sub(guid, 3))
	local len = string.len(digits)
	if len < 16 then digits = string.rep("0", 16 - len) .. digits end
	return "0x" .. digits
end

local function UnitGuidOf(unit)
	if string.sub(unit, 1, 2) == "0x" then return normalGuid(unit) end
	local _, guid = UnitExists(unit)
	if not guid and UnitGUID then
		local ok, g = pcall(UnitGUID, unit)
		if ok then guid = g end
	end
	return normalGuid(guid)
end

local function LiveMark(guid)
	if not SUPERWOW_VERSION then return nil end
	local ok, mark = pcall(GetRaidTargetIndex, guid)
	if ok then return mark end
end

-- school, brood color of a unit (token or GUID); nil when its auras can't be read
local function ReadShield(unit)
	if GetUnitField then
		local ok, auras = pcall(GetUnitField, unit, "aura")
		if ok and type(auras) == "table" then
			local school, brood
			for _, id in pairs(auras) do
				if id and id > 0 then
					school = school or vulnSpells[id]
					brood = brood or broodAura[id]
				end
			end
			if school or brood then return school, brood end
		end
	end
	if SUPERWOW_VERSION then
		local school, brood
		for i = 1, 32 do
			local texture, _, id = UnitBuff(unit, i)
			if not texture then break end
			school = school or vulnSpells[id]
			brood = brood or broodAura[id]
		end
		return school, brood
	end
end

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE")
	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "PlayerDamageEvents")
	self:RegisterEvent("CHAT_MSG_SPELL_PET_DAMAGE", "PlayerDamageEvents")
	self:RegisterEvent("CHAT_MSG_SPELL_PARTY_DAMAGE", "PlayerDamageEvents")
	self:RegisterEvent("CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "PlayerDamageEvents")
	if SUPERWOW_VERSION then
		-- each stomp names its caster: one bar per mob
		self:RegisterEvent("UNIT_CASTEVENT")
		self:RegisterEvent("PLAYER_TARGET_CHANGED")
		self:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
	end
	self:ThrottleSync(0.5, syncName.warstomp)
	self:StartVulnScan()
	-- the mob that enabled us (target, mouseover or nameplate) and the rest of the pack, now
	if SUPERWOW_VERSION then self:VulnScan() end
end

-- World icons: the school, read from each mob's own shield (the five shields share one
-- icon, so without their spell ids nothing is shown). The damage guess is never used: it
-- doesn't tell which mob was hit.
local schoolTexture = {
	Fire = "Spell_Fire_FlameBolt",
	Frost = "Spell_Frost_FrostShock",
	Shadow = "Spell_Shadow_AntiShadow",
	Nature = "Spell_Nature_ResistNature",
	Arcane = "Spell_Nature_StarFall",
}
local vulnIcons = { names = vulnMobs, auras = {} }
for id, school in pairs(vulnSpells) do
	table.insert(vulnIcons.auras, { spell = id, icon = { texture = "Interface\\Icons\\" .. schoolTexture[school], onTop = false } })
end

function module:StartVulnScan()
	self:TrackAuraIcons("vuln", vulnIcons)
	if not SUPERWOW_VERSION or self:IsEventScheduled("WyrmguardVulnScan") then return end
	if self.db.profile.vulnerability or self.db.profile.brood or self.db.profile.bronze or self.db.profile.warstomp then
		self:ScheduleRepeatingEvent("WyrmguardVulnScan", self.VulnScan, 0.5, self)
	end
end

function module:PLAYER_TARGET_CHANGED()
	self:ScanUnit("target")
end

function module:UPDATE_MOUSEOVER_UNIT()
	self:ScanUnit("mouseover")
end

function module:ScanUnit(unit)
	if not SUPERWOW_VERSION then return end
	local okName, name = pcall(UnitName, unit)
	if not okName then return end
	if not (BigWigs:IsMob(name, "Death Talon Wyrmguard") or BigWigs:IsMob(name, "Death Talon Overseer")) then return end
	local guid = UnitGuidOf(unit)
	if not guid then return end
	if UnitIsDead(unit) then
		self:MobDied(guid)
		return
	end
	if BigWigs:IsMob(name, module.translatedName) then wyrmguards[guid] = true end
	if trackedVulns[guid] then return end

	local school, brood = ReadShield(unit)
	if not school then return end
	local okMark, mark = pcall(GetRaidTargetIndex, unit)
	if not okMark then mark = nil end
	local rest = school .. " " .. (mark or 0)
	if brood then rest = rest .. " " .. brood end
	self:Sync(syncName.vuln .. guid .. " " .. rest)
	-- shown at once here, whatever the sync round trip
	self:GuidVulnerability(guid, school, mark, brood)
end

function module:VulnScan()
	self:ScanUnit("target")
	self:ScanUnit("mouseover")
	for i = 1, GetNumRaidMembers() do
		self:ScanUnit(raidTargets[i])
	end
	-- nameplates: the whole pack before anyone targets it
	if BigWigs.GetNameplateGuids then
		local guids, n = BigWigs:GetNameplateGuids()
		for i = 1, n or 0 do
			local guid = guids[i]
			if guid and not trackedVulns[guid] then
				self:ScanUnit(guid)
			end
		end
	end
	-- drop the bars of a mob once it's seen dead
	for guid, info in pairs(trackedVulns) do
		if not info.dead and UnitExists(guid) and UnitIsDead(guid) then
			self:MobDied(guid)
		end
	end
	for guid in pairs(stompText) do
		if UnitExists(guid) and UnitIsDead(guid) then
			self:MobDied(guid)
		end
	end
end

function module:MobDied(guid)
	local info = trackedVulns[guid]
	if info and not info.dead then
		info.dead = true
		self:RemoveBar(info.text)
	end
	if stompText[guid] then
		self:RemoveBar(stompText[guid])
		stompText[guid] = nil
	end
	wyrmguards[guid] = nil
end

-- smallest free number among the live bars of this school: "Nature Vulnerability", "... 2"
local function VulnText(school)
	local base = format(L["vuln_bar"], school)
	local index = 1
	local taken = true
	while taken do
		taken = false
		for _, info in pairs(trackedVulns) do
			if not info.dead and info.school == school and info.index == index then
				taken = true
				break
			end
		end
		if taken then index = index + 1 end
	end
	return index == 1 and base or (base .. " " .. index), index
end

function module:GuidVulnerability(guid, school, mark, brood)
	if trackedVulns[guid] or not vulnColor[school] then return end
	if brood and not broodColors[brood] then brood = nil end
	local text, index = VulnText(school)
	local isBronze = brood == "Bronze" and self.db.profile.bronze
	if isBronze then
		text = L["bronze_prefix"] .. text
	elseif brood and self.db.profile.brood then
		text = text .. format(L["brood_suffix"], brood)
	end
	trackedVulns[guid] = { school = school, brood = brood, mark = mark, text = text, index = index }

	-- the chat-damage guess would add a duplicate bar for this school
	if school == "Nature" then bwWyrmguardsNatureBar = true
	elseif school == "Frost" then bwWyrmguardsFrostBar = true
	elseif school == "Fire" then bwWyrmguardsFireBar = true
	elseif school == "Arcane" then bwWyrmguardsArcaneBar = true
	elseif school == "Shadow" then bwWyrmguardsShadowBar = true
	end

	if self.db.profile.vulnerability or isBronze then
		-- click: announce in raid chat (BarClicked); Alt-click: target that exact mob (SuperWoW)
		local target = SUPERWOW_VERSION and guid or nil
		if isBronze then
			self:Ability("vulnerability+bronze"):ClickBar(text, timer.vulnerability, icon.bronze, target, nil, true, "orange")
		else
			self:Ability("vulnerability"):ClickBar(text, timer.vulnerability, icon[string.lower(school)], target, nil, true, vulnColor[school])
		end
		-- live raid mark for SuperWoW users, mark at detection time for the others
		self:TriggerEvent("BigWigs_SetBarRaidMark", self, text, SUPERWOW_VERSION and guid or nil, mark)
	end

	if isBronze and not bronzeShown[guid] then
		bronzeShown[guid] = true
		local who = raidMarkNames[LiveMark(guid) or mark] or L["no_mark"]
		self:MobText(format(L["bronze_message"], who), guid, 1)
		self:Ability("bronze"):Message(format(L["bronze_message"], who), "Important", false, nil, false)
		self:Ability("bronze"):WarningSign(icon.bronze, 4, true, format(L["bronze_sign"], who))
		self:Ability("bronze"):Sound("Alarm")
	end
end

-- Bars plugin: a plain click on one of our bars. A vulnerability bar is announced in raid
-- chat (mark, school, Brood Power); anything else keeps the default click.
function module:BarClicked(text)
	local school, brood, mark
	for guid, info in pairs(trackedVulns) do
		if info.text == text then
			school, brood = info.school, info.brood
			mark = LiveMark(guid) or info.mark
			break
		end
	end
	local msg
	if school then
		local who = raidMarkNames[mark] or L["no_mark"]
		if brood then
			msg = format(L["vuln_announce_brood"], who, school, brood)
		else
			msg = format(L["vuln_announce"], who, school)
		end
	elseif string.find(text, "Vulnerability") then
		msg = text -- the damage-guess bars already carry the mark: "Skull Nature Vulnerability"
	else
		return false
	end
	if GetNumRaidMembers() > 0 then
		BigWigs:SendChat(msg, "RAID")
	elseif GetNumPartyMembers() > 0 then
		BigWigs:SendChat(msg, "PARTY")
	else
		DEFAULT_CHAT_FRAME:AddMessage("BigWigs: " .. msg)
	end
	return true
end

-- SuperWoW: UNIT_CASTEVENT fires for every cast and swing in range, out on the spell id first
function module:UNIT_CASTEVENT(caster, target, action, spell, castTime)
	if spell ~= WAR_STOMP or not caster then return end
	self:Stomp(normalGuid(caster))
end

function module:StompText(guid)
	if stompText[guid] then return stompText[guid] end
	local markName = raidMarkNames[LiveMark(guid) or (trackedVulns[guid] and trackedVulns[guid].mark)]
	if not markName then
		stompCount = stompCount + 1
		markName = "#" .. stompCount
	end
	local text = format(L["warstomp_mob_bar"], markName)
	stompText[guid] = text
	return text
end

function module:Stomp(guid)
	if not guid or not self.db.profile.warstomp then return end
	if not BigWigs:IsMob(UnitName(guid), module.translatedName) then return end
	local now = GetTime()
	if stompSeen[guid] and now - stompSeen[guid] < 3 then return end
	stompSeen[guid] = now
	local text = self:StompText(guid)
	self:Ability("warstomp"):IntervalBar(text, timer.warstomp[1], timer.warstomp[2], icon.warstomp)
	self:TriggerEvent("BigWigs_SetBarRaidMark", self, text, guid)
end

function module:ResetState()
	for _, info in pairs(trackedVulns) do
		self:RemoveBar(info.text)
	end
	for _, text in pairs(stompText) do
		self:RemoveBar(text)
	end
	trackedVulns = {}
	wyrmguards = {}
	stompText = {}
	stompSeen = {}
	stompCount = 0
	bronzeShown = {}
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
	stompNumber = 1
	-- a reboot (wipe, or the pack is dead) starts clean; the scan finds the live mobs again
	self:ResetState()
	self:StartVulnScan()
end

function module:OnEngage()
	bwWyrmguardsNatureBar = false
	bwWyrmguardsFrostBar = false
	bwWyrmguardsFireBar = false
	bwWyrmguardsArcaneBar = false
	bwWyrmguardsShadowBar = false

	vulnerability = nil
	-- bars read before the pull stay: the mobs and their shields are the same
	self:StartVulnScan() -- Disengage cancels scheduled events

	-- every Wyrmguard seen before the pull: a bar for its first stomp
	if SUPERWOW_VERSION and self.db.profile.warstomp then
		for guid in pairs(wyrmguards) do
			if not stompText[guid] then
				local text = self:StompText(guid)
				self:Ability("warstomp"):Bar(text, timer.warstompFirst, icon.warstomp)
				self:Ability("warstomp"):Countdown(text, timer.warstompFirst)
				self:TriggerEvent("BigWigs_SetBarRaidMark", self, text, guid)
			end
		end
	end
end

function module:OnDisengage()
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	if BigWigs:IsMobDeath(msg, module.translatedName) or BigWigs:IsMobDeath(msg, "Death Talon Overseer") then
		-- the line doesn't say which one: clear the bars of every tracked mob now dead
		if SUPERWOW_VERSION then
			for guid, info in pairs(trackedVulns) do
				if not info.dead and UnitExists(guid) and UnitIsDead(guid) then self:MobDied(guid) end
			end
			for guid in pairs(stompText) do
				if UnitExists(guid) and UnitIsDead(guid) then self:MobDied(guid) end
			end
		end
		-- Trash: no kill check. The old "3 Wyrmguards dead = victory" disabled the module
		-- in the middle of a pack, with the remaining mobs' bars.
	end
end

-- Older builds still send BossDeath after 3 Wyrmguard deaths; receiving it ran Victory, which
-- disabled the module on every client. Trash has no victory.
function module:Victory()
end

function module:CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE(msg)
	if self.db.profile.vulnerability then
		local _, _, dmg, school, userspell, partial = string.find(msg, L["vulnerability_dots_test"])
		if dmg and school and userspell then
			if school == L["arcane"] then
				if partial and partial ~= "" then
					if tonumber(dmg)+tonumber(partial) >= 250 then
						self:IdentifyVulnerability(school)
					end
				else
					if tonumber(dmg) >= 250 then
						self:IdentifyVulnerability(school)
					end
				end
			elseif school == L["fire"] and not string.find(userspell, L["ignite"]) then
				if partial and partial ~= "" then
					if tonumber(dmg)+tonumber(partial) >= 400 then
						self:IdentifyVulnerability(school)
					end
				else
					if tonumber(dmg) >= 400 then
						self:IdentifyVulnerability(school)
					end
				end
			elseif school == L["nature"] then
				if partial and partial ~= "" then
					if tonumber(dmg)+tonumber(partial) >= 300 then
						self:IdentifyVulnerability(school)
					end
				else
					if tonumber(dmg) >= 300 then
						self:IdentifyVulnerability(school)
					end
				end
			elseif school == L["shadow"] then
				if string.find(userspell, L["curseofdoom"]) then
					if partial and partial ~= "" then
						if tonumber(dmg)+tonumber(partial) >= 3000 then
							self:IdentifyVulnerability(school)
						end
					else
						if tonumber(dmg) >= 3000 then
							self:IdentifyVulnerability(school)
						end
					end
				else
					if partial and partial ~= "" then
						if tonumber(dmg)+tonumber(partial) >= 500 then
							self:IdentifyVulnerability(school)
						end
					else
						if tonumber(dmg) >= 500 then
							self:IdentifyVulnerability(school)
						end
					end
				end
			end
		end
	end
end

function module:PlayerDamageEvents(msg)
	if self.db.profile.vulnerability then
		local _, _, userspell, stype, dmg, school, partial = string.find(msg, L["vulnerability_direct_test"])
		if stype and dmg and school then
			if school == L["arcane"] then
				if string.find(userspell, L["starfire"]) then
					if partial and partial ~= "" then
						if (tonumber(dmg)+tonumber(partial) >= 800 and stype == L["hit"]) or (tonumber(dmg)+tonumber(partial) >= 1200 and stype == L["crit"]) then
							self:IdentifyVulnerability(school)
						end
					else
						if (tonumber(dmg) >= 800 and stype == L["hit"]) or (tonumber(dmg) >= 1200 and stype == L["crit"]) then
							self:IdentifyVulnerability(school)
						end
					end
				else
					if partial and partial ~= "" then
						if (tonumber(dmg)+tonumber(partial) >= 600 and stype == L["hit"]) or (tonumber(dmg)+tonumber(partial) >= 1200 and stype == L["crit"]) then
							self:IdentifyVulnerability(school)
						end
					else
						if (tonumber(dmg) >= 600 and stype == L["hit"]) or (tonumber(dmg) >= 1200 and stype == L["crit"]) then
							self:IdentifyVulnerability(school)
						end
					end
				end
			elseif school == L["fire"] then
				if partial and partial ~= "" then
					if (tonumber(dmg)+tonumber(partial) >= 1300 and stype == L["hit"]) or (tonumber(dmg)+tonumber(partial) >= 2600 and stype == L["crit"]) then
						self:IdentifyVulnerability(school)
					end
				else
					if (tonumber(dmg) >= 1300 and stype == L["hit"]) or (tonumber(dmg) >= 2600 and stype == L["crit"]) then
						self:IdentifyVulnerability(school)
					end
				end
			elseif school == L["frost"] then
				if partial and partial ~= "" then
					if (tonumber(dmg)+tonumber(partial) >= 800 and stype == L["hit"])	or (tonumber(dmg)+tonumber(partial) >= 1600 and stype == L["crit"]) then
						self:IdentifyVulnerability(school)
					end
				else
					if (tonumber(dmg) >= 800 and stype == L["hit"]) or (tonumber(dmg) >= 1600 and stype == L["crit"]) then
						self:IdentifyVulnerability(school)
					end
				end
			elseif school == L["nature"] then
				if string.find(userspell, L["thunderfury"]) then
					if partial and partial ~= "" then
						if (tonumber(dmg)+tonumber(partial) >= 800 and stype == L["hit"]) or (tonumber(dmg)+tonumber(partial) >= 1200 and stype == L["crit"]) then
							self:IdentifyVulnerability(school)
						end
					else
						if (tonumber(dmg) >= 800 and stype == L["hit"]) or (tonumber(dmg) >= 1200 and stype == L["crit"]) then
							self:IdentifyVulnerability(school)
						end
					end
				else
					if partial and partial ~= "" then
						if (tonumber(dmg)+tonumber(partial) >= 900 and stype == L["hit"]) or (tonumber(dmg)+tonumber(partial) >= 1800 and stype == L["crit"]) then
							self:IdentifyVulnerability(school)
						end
					else
						if (tonumber(dmg) >= 900 and stype == L["hit"]) or (tonumber(dmg)>= 1800 and stype == L["crit"]) then
							self:IdentifyVulnerability(school)
						end
					end
				end
			elseif school == L["shadow"] then
				if partial and partial ~= "" then
					if (tonumber(dmg)+tonumber(partial) >= 1700 and stype == L["hit"]) or (tonumber(dmg)+tonumber(partial) >= 3400 and stype == L["crit"]) then
						self:IdentifyVulnerability(school)
					end
				else
					if (tonumber(dmg) >= 1700 and stype == L["hit"]) or (tonumber(dmg) >= 3400 and stype == L["crit"]) then
						self:IdentifyVulnerability(school)
					end
				end
			end
		end
	end
end

function module:Event(msg)
	if string.find(msg, L["warstomp_trigger"]) then
		self:Sync(syncName.warstomp)
	end
end

function module:BigWigs_RecvSync( sync, rest, nick )
	local _, _, vulnGuid = string.find(sync, "^" .. syncName.vuln .. "(0x%x+)$")
	if vulnGuid then
		if rest and (self.db.profile.vulnerability or self.db.profile.bronze) then
			local _, _, school, mark, brood = string.find(rest, "^(%a+)%s*(%d*)%s*(%a*)")
			mark = tonumber(mark)
			if mark == 0 then mark = nil end
			if brood == "" then brood = nil end
			if school then
				self:GuidVulnerability(normalGuid(vulnGuid), school, mark, brood)
			end
		end
		return
	end

	-- with SuperWoW every client sees each mob's stomps itself (per-mob bars)
	if sync == syncName.warstomp and self.db.profile.warstomp and not SUPERWOW_VERSION then
		self:WarStomp(stompNumber)
		stompNumber = stompNumber + 1
		if stompNumber >= 4 then
			stompNumber = 1
		end
	end
end
			
function module:WarStomp(number)
	self:Ability("warstomp"):IntervalBar(L["warstomp_bar"]..number, timer.warstomp[1], timer.warstomp[2], icon.warstomp)
end


function module:IdentifyVulnerability(school)
	if not self.db.profile.vulnerability or type(school) ~= "string" then return end
	-- SuperWoW + nampower read the shield aura directly (VulnScan): skip the damage guess
	if SUPERWOW_VERSION and GetUnitField then return end
	vulnerability = school

	local markIndex = GetRaidTargetIndex("Target")
	local markName = raidMarkNames[markIndex] or "No Icon"

	if vulnerability == "Nature" and bwWyrmguardsNatureBar == false then
		self:Ability("vulnerability"):Bar(markName .. " " .. format(L["vuln_bar"], school), timer.vulnerability, icon.nature, true, "green")
		bwWyrmguardsNatureBar = true
	end
	if vulnerability == "Frost" and bwWyrmguardsFrostBar == false then
		self:Ability("vulnerability"):Bar(markName .. " " .. format(L["vuln_bar"], school), timer.vulnerability, icon.frost, true, "blue")
		bwWyrmguardsFrostBar = true
	end
	if vulnerability == "Fire" and bwWyrmguardsFireBar == false then
		self:Ability("vulnerability"):Bar(markName .. " " .. format(L["vuln_bar"], school), timer.vulnerability, icon.fire, true, "red")
		bwWyrmguardsFireBar = true
	end
	if vulnerability == "Arcane" and bwWyrmguardsArcaneBar == false then
		self:Ability("vulnerability"):Bar(markName .. " " .. format(L["vuln_bar"], school), timer.vulnerability, icon.arcane, true, "pink")
		bwWyrmguardsArcaneBar = true
	end
	if vulnerability == "Shadow" and bwWyrmguardsShadowBar == false then
		self:Ability("vulnerability"):Bar(markName .. " " .. format(L["vuln_bar"], school), timer.vulnerability, icon.shadow, true, "black")
		bwWyrmguardsShadowBar = true
	end
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	trackedVulns = keep("trackedVulns", trackedVulns, "text")
	wyrmguards = keep("wyrmguards", wyrmguards)
	stompText = keep("stompText", stompText, "text")
	stompSeen = keep("stompSeen", stompSeen, "time")
	stompCount = keep("stompCount", stompCount)
	bronzeShown = keep("bronzeShown", bronzeShown)
	vulnerability = keep("vulnerability", vulnerability)
	stompNumber = keep("stompNumber", stompNumber)
end)
