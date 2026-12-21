assert(BigWigs, "BigWigs not found!")

-- Taunt icons plugin
--
-- Shows the icon of the taunt over every mob that carries a taunt aura, for as long as the
-- aura lasts: tanks see which mob is taunted and when it is free again, the raid sees that
-- an AoE taunt or a target dummy has caught the adds. Trash and bosses alike, wherever
-- BigWigs is on. Through the world icons (Plugins/WorldIcons.lua, DucielPerf DLL 1.2):
-- without them nothing is shown and nothing errors.
--
-- Only an aura seen on the mob counts, never a cast (resisted, or an immune boss). With
-- SuperWoW or nampower auras have their spell id. Without, they only have a texture, that
-- other auras share (Piercing Howl has the one of Challenging Roar, Chastise the one of Hand
-- of Reckoning): a texture counts only for a mob the combat log has just named, afflicted
-- by that taunt, and not faded since.
--
-- What is read, to stay cheap among many mobs (taunts last 3 s):
--   - a single-target taunt cast (SuperWoW): that mob only;
--   - "<mob> is afflicted by <taunt>." in the combat log: the mobs of that name;
--   - an AoE taunt or a target dummy cast (SuperWoW): every hostile mob around, for as long
--     as its aura can last;
--   - and the mobs that have an icon, until it goes.
--
-- With DucielPerf 1.4 (iconVersion 2, text on icons): the taunt's name above, the time left
-- in the middle, who taunted below. The server never sends the time an aura has left on a
-- mob: it is counted from the taunt that hit, see "When it ends". Unknown, or in doubt: the
-- icon alone. The icon always goes with the aura, whatever the time said.
--
-- Not shown, no aura to read on the mob: Masterwork Target Dummy (threat only), pet Growl,
-- Torment, Suffering, Stoneclaw Totem.

local L = AceLibrary("AceLocale-2.2"):new("BigWigsTauntIcons")

L:RegisterTranslations("enUS", function()
	return {
		["Taunt Icons"] = true,
		["taunticons"] = true,
		["Show the icon of the taunt over every mob that is taunted, for as long as the taunt lasts (requires the world icons: DucielPerf DLL 1.2 or newer)."] = true,

		["show"] = true,
		["Show taunt icons"] = true,
		["Show the icon of the taunt over the taunted mobs, trash and bosses, with its name, the time left and who taunted (DucielPerf 1.4). Only a taunt seen on the mob counts, not a resisted one. Needs the world icons on."] = true,

		["single"] = true,
		["Single-target taunts"] = true,
		["Taunt, Growl, Hand of Reckoning, Earthshaker Slam, Mocking Blow."] = true,

		["aoe"] = true,
		["AoE taunts"] = true,
		["Challenging Shout, Challenging Roar."] = true,

		["Target Dummy"] = true,
		["Advanced Target Dummy"] = true,
		["Gizlock's Dummy"] = true,

		["dummy"] = true,
		["Target dummies"] = true,
		["Target Dummy, Advanced Target Dummy, Gizlock's Dummy (the Masterwork Target Dummy puts no taunt on the mobs)."] = true,
	}
end)

----------------------------------
--      Module Declaration      --
----------------------------------

BigWigsTauntIcons = BigWigs:NewModule(L["Taunt Icons"])
BigWigsTauntIcons.revision = 1
BigWigsTauntIcons.defaultDB = {
	show = true,
	single = true,
	aoe = true,
	dummy = true,
}

local function kindToggle(kind, name, desc, order)
	return {
		type = "toggle",
		name = name,
		desc = desc,
		order = order,
		get = function() return BigWigsTauntIcons.db.profile[kind] end,
		set = function(v)
			BigWigsTauntIcons.db.profile[kind] = v
			BigWigsTauntIcons:Refresh()
		end,
		disabled = function() return not BigWigsTauntIcons.db.profile.show end,
	}
end

BigWigsTauntIcons.consoleCmd = L["taunticons"]
BigWigsTauntIcons.consoleOptions = {
	type = "group",
	name = L["Taunt Icons"],
	desc = L["Show the icon of the taunt over every mob that is taunted, for as long as the taunt lasts (requires the world icons: DucielPerf DLL 1.2 or newer)."],
	args = {
		[L["show"]] = {
			type = "toggle",
			name = L["Show taunt icons"],
			desc = L["Show the icon of the taunt over the taunted mobs, trash and bosses, with its name, the time left and who taunted (DucielPerf 1.4). Only a taunt seen on the mob counts, not a resisted one. Needs the world icons on."],
			order = 1,
			get = function() return BigWigsTauntIcons.db.profile.show end,
			set = function(v)
				BigWigsTauntIcons.db.profile.show = v
				BigWigsTauntIcons:Refresh()
			end,
		},
		[L["single"]] = kindToggle("single", L["Single-target taunts"], L["Taunt, Growl, Hand of Reckoning, Earthshaker Slam, Mocking Blow."], 2),
		[L["aoe"]] = kindToggle("aoe", L["AoE taunts"], L["Challenging Shout, Challenging Roar."], 3),
		[L["dummy"]] = kindToggle("dummy", L["Target dummies"], L["Target Dummy, Advanced Target Dummy, Gizlock's Dummy (the Masterwork Target Dummy puts no taunt on the mobs)."], 4),
	}
}

------------------------------
--      The taunts          --
------------------------------

-- The spells that put the taunt aura (aura 11) on a mob, from Spell.dbc: the ids of the
-- aura (also the ids cast, but for the dummies), its longest duration, its texture and
-- its name in the combat log (label: the one on the icon, if not the spell's).
local TAUNTS = {
	{ kind = "single", ids = { 355 }, duration = 3, texture = "Spell_Nature_Reincarnation", name = "Taunt" },
	{ kind = "single", ids = { 6795 }, duration = 3, texture = "Ability_Physical_Taunt", name = "Growl" },
	{ kind = "single", ids = { 45806 }, duration = 3, texture = "Spell_Holy_UnyieldingFaith", name = "Hand of Reckoning" },
	{ kind = "single", ids = { 51302 }, duration = 3, texture = "Spell_Holy_Redemption", name = "Hand of Reckoning" },
	{ kind = "single", ids = { 51365 }, duration = 3, texture = "earthshaker_slam_11", name = "Earthshaker Slam" },
	{ kind = "single", ids = { 694, 7400, 7402, 20559, 20560 }, duration = 6, texture = "Ability_Warrior_PunishingBlow", name = "Mocking Blow" },
	{ kind = "aoe", ids = { 1161 }, duration = 6, texture = "Ability_BullRush", name = "Challenging Shout" },
	{ kind = "aoe", ids = { 5209 }, duration = 6, texture = "Ability_Druid_ChallangingRoar", name = "Challenging Roar" },
	{ kind = "dummy", ids = { 4507 }, duration = 5, texture = "Spell_Shadow_Teleport", name = "Target Dummy Spawn Effect", label = L["Target Dummy"] },
	{ kind = "dummy", ids = { 4092 }, duration = 10, texture = "Spell_Shadow_Teleport", name = "Advanced Target Dummy Spawn Effect", label = L["Advanced Target Dummy"] },
	{ kind = "dummy", ids = { 21860 }, duration = 5, texture = "Ability_Warrior_BattleShout", name = "Gizlock's Dummy Taunt Effect", label = L["Gizlock's Dummy"] },
}

-- dummies put down by a player (Target Dummy, Advanced, the event ones, Gizlock's): their
-- taunt comes from the dummy, around it, for up to 15 s
local DUMMY_SUMMONS = { [4071] = true, [4072] = true, [18634] = true, [18907] = true, [19723] = true, [21834] = true }
local DUMMY_SCAN = 16
-- how long after a cast or a combat log line the aura is looked for, past its duration
local WAIT = 1.5
local ICON_SIZE = 1.2
local KEY = "taunt"

local byId, byName = {}, {}
for _, taunt in ipairs(TAUNTS) do
	taunt.set = {}
	for _, id in ipairs(taunt.ids) do byId[id], taunt.set[id] = taunt, true end
	byName[taunt.name] = byName[taunt.name] or {}
	table.insert(byName[taunt.name], taunt)
end

-- mob name -> taunt name -> when the combat log said it was afflicted
local afflicted = {}

-- (auras matched by their texture only, without SuperWoW nor nampower)
local function confirm(aura, name, now)
	local seen = afflicted[name]
	local at = seen and seen[aura.taunt.name]
	return at and now - at <= aura.taunt.duration + WAIT or false
end

------------------------------
--      When it ends        --
------------------------------

-- What tells when a taunt aura was put on, surest first:
--   1. nampower's AURA_CAST_ON_OTHER (CVar NP_EnableAuraCastEvents, that Chronicle Companion
--      turns on): each mob hit, by whom. In raid logs (December 2026) the aura follows within a
--      few ms and lasts 2.95 s of the 3 s, counted again from a taunt by another tank.
--   2. ClassicAPI's estimate, also from the hits, but a taunt by another tank over the same
--      taunt is not counted (the aura keeps its slot);
--   3. SuperWoW's casts. A resisted one is a cast too: nampower's SPELL_MISS_* tells those
--      (no CVar; found for each of the 136 resisted taunts in these logs, though not always
--      with the right target: matched by caster and spell). Without it, only a cast before the
--      aura was first seen counts. An AoE taunt doesn't tell which mobs it hit;
--   4. the "afflicted by" line: a name only, so nothing when it came twice.
local SETTLE = 0.5 -- the events of one cast come within this
local PAST = 0.3   -- how long past its expected end an aura may still be the same one
local MISS_NAMPOWER = 5 -- the major version of nampower these SPELL_MISS_* were checked on

local hits = {}   -- mob GUID -> taunt -> { ends, total, who }
local casts = {}  -- { taunt, at, target (GUID, or nil), caster (GUID), who }
local misses = {} -- caster GUID -> taunt -> when
local lines = {}  -- mob name -> taunt name -> { when, ... }

local function wipe(t) for k in pairs(t) do t[k] = nil end end
local function forgetTimes()
	wipe(hits); wipe(misses); wipe(lines)
	casts = {} -- (not emptied: Lua 5.0 remembers the size of a list)
end

-- drops what is too old to matter (the longest taunt lasts 10 s)
local purgeAt = 0
local function purge(now)
	if now < purgeAt then return end
	purgeAt = now + 10
	for guid, list in pairs(hits) do
		for taunt, hit in pairs(list) do
			if now > hit.ends + PAST then list[taunt] = nil end
		end
		if not next(list) then hits[guid] = nil end
	end
	for caster, list in pairs(misses) do
		for taunt, at in pairs(list) do
			if now - at > 10 + PAST then list[taunt] = nil end
		end
		if not next(list) then misses[caster] = nil end
	end
	for i = table.getn(casts), 1, -1 do
		if now - casts[i].at > 10 + PAST then table.remove(casts, i) end
	end
	for name, list in pairs(lines) do
		for spell, times in pairs(list) do
			while times[1] and now - times[1] > 10 + PAST do table.remove(times, 1) end
			if not times[1] then list[spell] = nil end
		end
		if not next(list) then lines[name] = nil end
	end
end

local function missesTold()
	if type(GetNampowerVersion) ~= "function" then return false end
	local ok, major = pcall(GetNampowerVersion)
	return ok and (tonumber(major) or 0) >= MISS_NAMPOWER
end

-- the caster's name, for the kinds where it is a player
local function casterName(taunt, unit)
	if taunt.kind == "dummy" or type(unit) ~= "string" then return nil end
	local ok, name = pcall(UnitName, unit)
	if not ok or not name or name == "" or name == UNKNOWNOBJECT or name == UKNOWNBEING then return nil end
	return name
end

-- from the casts: when it was put on, by whom. `start`: a hit already known (ClassicAPI).
-- Returns nil, nil, true when it can't be told.
local function startFromCasts(taunt, guid, start, since, now)
	local single = taunt.kind == "single"
	local told = single and missesTold()
	local newest, oldest, sameWho = nil, nil, true
	for i = 1, table.getn(casts) do
		local c = casts[i]
		if c.taunt == taunt and now - c.at <= taunt.duration + PAST and (not start or c.at > start + SETTLE)
			and (c.target == guid or not (single or c.target)) then
			local missed = single and misses[c.caster] and misses[c.caster][taunt]
			if not (missed and math.abs(missed - c.at) <= SETTLE) then
				if newest and newest.who ~= c.who then sameWho = false end
				if not newest or c.at >= newest.at then newest = c end
				if not oldest or c.at < oldest.at then oldest = c end
			end
		end
	end
	if not newest then return nil end
	if single then
		if told then return newest.at, newest.who end -- not resisted: it hit
		if start or (since and newest.at > since) then return nil, nil, true end
		return newest.at, newest.who
	end
	if start or newest.at - oldest.at > SETTLE then return nil, nil, true end
	return newest.at, sameWho and newest.who or nil
end

-- the lines of that name, when they all came together
local function startFromLines(taunt, name, now)
	local times = lines[name] and lines[name][taunt.name]
	if not times then return nil end
	local first, last
	for i = 1, table.getn(times) do
		if now - times[i] <= taunt.duration + PAST then
			first, last = first or times[i], times[i]
		end
	end
	if not first or last - first > SETTLE then return nil end
	return last
end

-- (WorldIcons.lua, spec.timing) when this aura of `guid` ends, its length, who cast it
local function timing(aura, guid, unit, since, now)
	local taunt = aura.taunt
	guid = BigWigsWorldIcons.NormalGuid(guid) or guid
	local hit = hits[guid] and hits[guid][taunt]
	if hit and now <= hit.ends + PAST then return hit.ends, hit.total, hit.who end

	local ends, total, caster, token = BigWigsWorldIcons.AuraTime(unit, taunt.set)
	if not ends or not total or total <= 0 then ends, total = nil, nil end
	local start, who, doubt = startFromCasts(taunt, guid, ends and ends - total, since, now)
	if doubt then return nil end
	if start then return start + taunt.duration, taunt.duration, who end
	if ends then return ends, total, casterName(taunt, caster) or casterName(taunt, token) end

	local ok, name = pcall(UnitName, unit)
	start = ok and name and startFromLines(taunt, name, now)
	if start then return start + taunt.duration, taunt.duration end
	return nil
end

-- the name written over the icon: the spell's, in the client's language
local function labelOf(taunt, id)
	if taunt.label then return taunt.label end
	for _, info in ipairs({ SpellInfo or false, GetSpellInfo or false }) do
		if type(info) == "function" then
			local ok, name = pcall(info, id)
			if ok and type(name) == "string" and name ~= "" then return name end
		end
	end
	return taunt.name
end

-- the tracking's spec, for the kinds that are on
local spec
local function buildSpec(profile)
	spec = { hostile = true, debuffs = true, above = true, confirm = confirm, timing = timing, auras = {} }
	for _, taunt in ipairs(TAUNTS) do
		if profile[taunt.kind] then
			for _, id in ipairs(taunt.ids) do
				table.insert(spec.auras, { spell = id, texture = "Interface\\Icons\\" .. taunt.texture, taunt = taunt,
				                           icon = { spell = id, size = ICON_SIZE, topText = labelOf(taunt, id) } })
			end
		end
	end
end

------------------------------
--      Events              --
------------------------------

local castFrame = CreateFrame("Frame")
local logFrame = CreateFrame("Frame")
local hitFrame = CreateFrame("Frame")

-- "%s is afflicted by %s." and "%s fades from %s." of the client, without the "(1)" some
-- addons add
local afflictedPattern, fadePattern
local function patternOf(sentence)
	if type(sentence) ~= "string" then return nil end
	sentence = string.gsub(sentence, " ?%(1%)", "")
	local _, args = string.gsub(sentence, "%%", "")
	local _, plain = string.gsub(sentence, "%%s", "")
	if args ~= 2 or plain ~= 2 then return nil end
	return "^" .. string.gsub(string.gsub(sentence, "([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"), "%%s", "(.+)") .. "$"
end

local function active()
	local self = BigWigsTauntIcons
	return self.db and self.db.profile.show and spec and table.getn(spec.auras) > 0
end

local function scanAll(seconds)
	BigWigsWorldIcons:Track(BigWigsTauntIcons, KEY, "aura", spec, seconds)
end

local function watch(who, seconds)
	BigWigsWorldIcons:WatchAuraMobs(BigWigsTauntIcons, KEY, spec, who, seconds)
end

-- SuperWoW: a spell cast by anyone around, with its target's GUID
function BigWigsTauntIcons:CastEvent(caster, target, action, spellId)
	if action ~= "CAST" or not active() then return end
	local taunt = byId[spellId]
	if taunt then
		if not self.db.profile[taunt.kind] then return end
		local now = GetTime()
		purge(now)
		local guid = BigWigsWorldIcons.NormalGuid(target)
		if guid == "0x0000000000000000" then guid = nil end
		table.insert(casts, { taunt = taunt, at = now, target = guid, who = casterName(taunt, caster),
		                      caster = BigWigsWorldIcons.NormalGuid(caster) or "" })
		if taunt.kind == "single" and type(target) == "string" and string.sub(target, 1, 2) == "0x"
			and target ~= "0x0000000000000000" then
			watch(target, taunt.duration + WAIT)
		else
			scanAll(taunt.duration + WAIT)
		end
	elseif DUMMY_SUMMONS[spellId] and self.db.profile.dummy then
		scanAll(DUMMY_SCAN)
	end
end

-- nampower: a mob hit by a spell that puts an aura (resisted: no target)
function BigWigsTauntIcons:HitEvent(spellId, caster, target, durationMs)
	local taunt = byId[spellId]
	local guid = taunt and BigWigsWorldIcons.NormalGuid(target)
	if not guid or not active() then return end
	local now = GetTime()
	purge(now)
	local total = type(durationMs) == "number" and durationMs > 0 and durationMs / 1000 or taunt.duration
	hits[guid] = hits[guid] or {}
	hits[guid][taunt] = { ends = now + total, total = total, who = casterName(taunt, caster) }
end

-- nampower: a spell resisted, dodged...
function BigWigsTauntIcons:MissEvent(caster, spellId)
	local taunt = byId[spellId]
	caster = taunt and BigWigsWorldIcons.NormalGuid(caster)
	if not caster or not active() then return end
	misses[caster] = misses[caster] or {}
	misses[caster][taunt] = GetTime()
end

-- "<mob> is afflicted by <taunt>."
function BigWigsTauntIcons:AuraLine(msg)
	if type(msg) ~= "string" or not active() then return end
	msg = BigWigs:OriginalAuraLine(msg) or msg
	afflictedPattern = afflictedPattern or patternOf(AURAADDEDOTHERHARMFUL) or false
	if not afflictedPattern then return end
	local _, _, mob, spell = string.find(msg, afflictedPattern)
	local list = mob and byName[spell]
	if not list then return end
	local longest = 0
	for _, taunt in ipairs(list) do
		if self.db.profile[taunt.kind] then longest = math.max(longest, taunt.duration) end
	end
	if longest == 0 then return end
	local now = GetTime()
	-- (forget the old lines)
	for name, seen in pairs(afflicted) do
		for t, at in pairs(seen) do
			if now - at > 30 then seen[t] = nil end
		end
		if not next(seen) then afflicted[name] = nil end
	end
	afflicted[mob] = afflicted[mob] or {}
	afflicted[mob][spell] = now
	purge(now)
	lines[mob] = lines[mob] or {}
	lines[mob][spell] = lines[mob][spell] or {}
	table.insert(lines[mob][spell], now)
	watch(mob, longest + WAIT)
end

castFrame:SetScript("OnEvent", function()
	BigWigsTauntIcons:CastEvent(arg1, arg2, arg3, arg4)
end)
-- AURA_CAST_ON_OTHER: spell, caster, target, effect, aura, amplitude, misc value, duration (ms)
-- SPELL_MISS_*: caster, target, spell, reason
hitFrame:SetScript("OnEvent", function()
	if event == "AURA_CAST_ON_OTHER" then
		if byId[arg1] then BigWigsTauntIcons:HitEvent(arg1, arg2, arg3, arg8) end
	elseif byId[arg3] then
		BigWigsTauntIcons:MissEvent(arg1, arg3)
	end
end)
logFrame:SetScript("OnEvent", function()
	if event == "CHAT_MSG_SPELL_AURA_GONE_OTHER" then
		BigWigsTauntIcons:FadeLine(arg1)
	else
		BigWigsTauntIcons:AuraLine(arg1)
	end
end)

------------------------------
--      Enable              --
------------------------------

-- "<taunt> fades from <mob>.": without aura ids, the texture no longer counts for it (another
-- aura of that texture may stay)
function BigWigsTauntIcons:FadeLine(msg)
	if type(msg) ~= "string" or not next(afflicted) then return end
	fadePattern = fadePattern or patternOf(AURAREMOVEDOTHER) or false
	if not fadePattern then return end
	local _, _, spell, mob = string.find(msg, fadePattern)
	local seen = mob and afflicted[mob]
	if seen and seen[spell] then
		seen[spell] = nil
		if not next(seen) then afflicted[mob] = nil end
	end
end

-- the options changed: start again. `enabled`: nil to ask the core
function BigWigsTauntIcons:Refresh(enabled)
	if enabled == nil then enabled = BigWigs:IsModuleActive(self) end
	if BigWigsWorldIcons then BigWigsWorldIcons:HideIcon(self, KEY) end
	wipe(afflicted)
	forgetTimes()
	buildSpec(self.db.profile)
	local on = enabled and self.db.profile.show and BigWigsWorldIcons and true or false
	if on and (SUPERWOW_VERSION or SetAutoloot) then
		castFrame:RegisterEvent("UNIT_CASTEVENT")
	else
		castFrame:UnregisterAllEvents()
	end
	if on and type(GetNampowerVersion) == "function" then
		hitFrame:RegisterEvent("AURA_CAST_ON_OTHER")
		hitFrame:RegisterEvent("SPELL_MISS_SELF")
		hitFrame:RegisterEvent("SPELL_MISS_OTHER")
	else
		hitFrame:UnregisterAllEvents()
	end
	if on then
		logFrame:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE")
		logFrame:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER")
	else
		logFrame:UnregisterAllEvents()
	end
end

function BigWigsTauntIcons:OnEnable()
	self:Refresh(true)
end

function BigWigsTauntIcons:OnDisable()
	castFrame:UnregisterAllEvents()
	logFrame:UnregisterAllEvents()
	hitFrame:UnregisterAllEvents()
	if BigWigsWorldIcons then BigWigsWorldIcons:HideOwner(self) end
	wipe(afflicted)
	forgetTimes()
end
