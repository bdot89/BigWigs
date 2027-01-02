assert(BigWigs, "BigWigs not found!")

-- World icons plugin
--
-- Shows a spell icon in the world over the mob or player a mechanic is on, through
-- the DucielPerf DLL 1.2 (https://git.duciel.dev/duciel/DucielPerf/wiki/World-icons).
-- Unlike a raid mark it needs no raid lead or assist and takes no mark from anyone.
--
-- An icon on the wrong mob is worse than none: several mobs often share one name
-- (Majordomo's adds, Wyrmguards), so mobs are told apart by GUID and what they carry is
-- read from their own auras, never guessed from the combat log. When the unit or its
-- auras can't be read for certain, nothing is shown.
--
-- Nothing is shown, and nothing errors, without the DLL, with one older than 1.2 or with
-- its models module off: the DLL is checked first and every call is protected.
--
-- Module API (see Core.lua). A module with a "worldicons" option shows none when it is off.
--   self:WorldIcon(key, unitOrGuidOrName, spec [, duration])   -- same key again: updates it
--   self:AuraIcon(spec, who, how [, at])       -- over who has an aura, with its time left
--   self:TrackAuraIcons(key, spec [, window])  -- on every mob that carries an aura
--   self:TrackMobIcons(key, spec [, window])   -- on every mob of some names
--   self:WatchAuraMobs(key, spec, who, seconds)  -- a hostile tracking also reads this mob
--   self:RemoveWorldIcon(key)                  -- an icon, or a tracking and its icons
--   self:RemoveWorldIcons()                    -- all of this module's (also done on disengage)
--   self:CanShowWorldIcons()
--
-- Icon spec: { spell = id | texture = path, size, height, float, alpha, onTop }
--   as in the DLL's wiki; onTop (through walls and units) is on unless false.
-- Text on the icon (iconVersion 2, DucielPerf 1.4; an older one shows the icon alone):
--   text (large, in the middle), topText, bottomText (small), textColor, textSize,
--   textOutline: as in the wiki.
--   countdown: the time left in the middle, kept by the DLL, with a clock over the icon.
--   WorldIcon: seconds from now, or true for the `duration` given; the same key again
--   starts it again. At zero only the text goes. Also countdownTotal (its whole length, when
--   it did not start now), countdownDecimals, clock (false: none).
--   keepCountdown: a countdown already running on that icon goes on, whatever this spec says
--   (what tells of an aura late, like another raider's sync, must not start it again).
--   e.g. self:WorldIcon("bomb", name, { spell = 20475, topText = "Bomb", countdown = true }, 8)
--   WorldIcon only: aura = { spell = id, texture = path }, the aura the icon stands for:
--   the icon goes when the unit, in sight, no longer has it. confirm = true: not shown
--   before that aura is seen on the unit (a cast can be resisted).
--   confirm = "wait": also waits, until `duration`, while the unit is out of sight.
--   option: the module option that turns this icon off, instead of "worldicons" (a module
--   whose icons show two different things).
-- AuraIcon spec: an icon spec, and aura = "Name" as in "X fades from Y.", spell = its id,
--   auraTexture = its own icon (to find it without SuperWoW; `texture` is the image shown),
--   duration, showName (a player: their name under the icon, which stands over their raid
--   mark unless `height` says otherwise), outlives = true (a debuff
--   that stays after its caster's death: its icon too, see HideOwner). One icon per name.
--   how: what tells that `who` has it, so whether its time is known:
--     "cast": the cast that puts it has just landed on `who` (their GUID). The time starts,
--             or starts again. Nothing is shown before the aura is seen (resisted, immune).
--     "line": "X is afflicted by" in the combat log. at: when a cast that hits several
--             players at once was seen (their lines follow it); else the time is only known
--             without SuperWoW, which shows the cast first.
--     nil:    another raider says it: no time, as it may have started earlier, and nothing
--             before the aura is seen (it may be over).
--   The module has nothing to remove: the icon goes when the aura fades or is dispelled, at
--   death, after `duration`, and with the fight unless `outlives`.
-- TrackAuraIcons spec: { names = { [mob name] = true }, auras = { { spell = id,
--   texture = path, icon = icon spec }, ... } }. `texture` is only used without SuperWoW,
--   where auras have no id: leave it out when other auras share it.
-- TrackAuraIcons spec for any hostile mob nearby, not some names: { hostile = true, auras =
--   as above, debuffs = true (read the harmful auras only), above = true (over the icons
--   others show on that mob), confirm = function(aura, mob name, now) (auras matched by
--   texture only: does this one count) }. One icon per mob, for the aura seen on it last.
--   So that crowded rooms cost little, the mobs read are: every hostile mob around while
--   `window` is open (0: none), those watched (WatchAuraMobs: a GUID or a name, for
--   `seconds`), and those with an icon. The window is never shortened by a later call.
-- Time left on tracked auras: the server never sends it for a mob. timing = function(aura, guid,
--   unit, since, now) in a TrackAuraIcons spec returns when this aura ends (GetTime), its whole
--   length and the bottom text (who cast it), each nil when unknown: no time rather than a
--   wrong one. `since`: when the aura was first seen (hostile trackings only). Asked at each
--   check, so a renewed aura starts again; the icon still goes with the aura, never with the
--   time. BigWigsWorldIcons.AuraTime reads what ClassicAPI knows.
-- TrackMobIcons spec: { pattern = Lua pattern of the names, icons = { { "text in the name",
--   icon spec }, ... }, other = icon spec for the rest, or nil }.
-- window: how long new icons are added (nil: until removed). Those shown stay until the
--   aura ends, the mob dies or the fight ends.
--
-- The DLL drops an icon when its unit dies or leaves the client's range; it is put back
-- here when the unit returns.

local L = AceLibrary("AceLocale-2.2"):new("BigWigsWorldIcons")

L:RegisterTranslations("enUS", function()
	return {
		["World Icons"] = true,
		["worldicons"] = true,
		["Show spell icons in the world, over the mobs and players a mechanic is on (requires the DucielPerf DLL 1.2 or newer)."] = true,

		["show"] = true,
		["Show world icons"] = true,
		["Let boss modules show a spell icon over a mob or a player. Needs no raid lead or assist. Each boss module also has its own option."] = true,

		["size"] = true,
		["Icon size"] = true,
		["Size of the icons, compared with the size each module asks for. Takes effect for icons shown from then on."] = true,

		["test"] = true,
		["Test"] = true,
		["Show a test icon over your target (over yourself without one) for 8 seconds."] = true,

		["World icons need the DucielPerf DLL 1.2 or newer with its models module on: nothing will be shown."] = true,
	}
end)

----------------------------------
--      Module Declaration      --
----------------------------------

BigWigsWorldIcons = BigWigs:NewModule(L["World Icons"])
BigWigsWorldIcons.revision = 1
BigWigsWorldIcons.defaultDB = {
	show = true,
	size = 1,
}
BigWigsWorldIcons.consoleCmd = L["worldicons"]
BigWigsWorldIcons.consoleOptions = {
	type = "group",
	name = L["World Icons"],
	desc = L["Show spell icons in the world, over the mobs and players a mechanic is on (requires the DucielPerf DLL 1.2 or newer)."],
	args = {
		[L["show"]] = {
			type = "toggle",
			name = L["Show world icons"],
			desc = L["Let boss modules show a spell icon over a mob or a player. Needs no raid lead or assist. Each boss module also has its own option."],
			order = 1,
			get = function() return BigWigsWorldIcons.db.profile.show end,
			set = function(v)
				BigWigsWorldIcons.db.profile.show = v
				if not v then BigWigsWorldIcons:HideAll() end
			end,
		},
		[L["size"]] = {
			type = "range",
			name = L["Icon size"],
			desc = L["Size of the icons, compared with the size each module asks for. Takes effect for icons shown from then on."],
			order = 2,
			min = 0.5,
			max = 2,
			step = 0.1,
			isPercent = true,
			get = function() return BigWigsWorldIcons.db.profile.size or 1 end,
			set = function(v) BigWigsWorldIcons.db.profile.size = v end,
		},
		[L["test"]] = {
			type = "execute",
			name = L["Test"],
			desc = L["Show a test icon over your target (over yourself without one) for 8 seconds."],
			order = 3,
			func = function() BigWigsWorldIcons:Test() end,
		},
	}
}

local POLL = 0.25        -- seconds between two checks of the icons shown
local RETRY = 0.5        -- seconds before asking again for an icon the DLL refused
local AURA_GRACE = 1.5   -- an aura not seen yet on the unit: wait this long for it
local AURA_LOST = 0.3    -- an aura seen before and missing for this long is gone
local LANDING = 1.5      -- the lines of a cast's victims come at most this long after it
local RECAST = 0.5       -- a fade this soon after a cast is the end of the aura it renews
local UNSEEN = 1         -- a mob whose auras can't be read any more keeps its icon this long
local DEFAULT_SIZE, DEFAULT_HEIGHT = 1.5, 0.25 -- yards
local OVER_MARK = 1.1 -- yards: just over the raid mark of a player (seen in game)

------------------------------
--      DLL access          --
------------------------------

-- DucielPerf 1.2: the icon functions, and the version of their API in the statistics.
-- Looked at once per set of functions (the statistics are a new table each call).
local checkedAttach, checkedStats, dllOk = nil, nil, false
local textOk = false -- iconVersion 2: text, countdown and clock
local function hasDll()
	if not BigWigsAreas then return false end -- (updated without restarting the game, see Areas.lua)
	if type(DP_AttachIcon) ~= "function" or type(DP_GetModelStats) ~= "function"
		or type(DP_UpdateIcon) ~= "function" or type(DP_RemoveModel) ~= "function"
		or type(DP_ModelExists) ~= "function" then
		return false
	end
	if checkedAttach ~= DP_AttachIcon or checkedStats ~= DP_GetModelStats then
		local ok, stats = pcall(DP_GetModelStats)
		-- (no table: asked again at the next icon)
		if not ok or type(stats) ~= "table" then return false end
		checkedAttach, checkedStats = DP_AttachIcon, DP_GetModelStats
		dllOk = type(stats.iconVersion) == "number" and stats.iconVersion >= 1
		textOk = dllOk and stats.iconVersion >= 2
	end
	return dllOk
end

local function removeModel(id)
	if id and type(DP_RemoveModel) == "function" then pcall(DP_RemoveModel, id) end
end

local function modelExists(id)
	if type(DP_ModelExists) ~= "function" then return false end
	local ok, exists = pcall(DP_ModelExists, id)
	return ok and exists and true or false
end

-- the DLL's table for an icon (one table, filled again for every call: the DLL copies it).
-- icon.lift: how many icons are under this one. `duration`: nil, or 0 to end a limit.
local dllSpec = {}
local TEXT_FIELDS = { "text", "topText", "bottomText", "textColor", "textSize", "textOutline",
                      "countdown", "countdownTotal", "countdownDecimals", "clock" }
local WHITE = { 1, 1, 1 }

-- The text of the icon. Every field is given, as an update keeps what is left out; none at
-- all for an icon that never had text, or a DLL that has none.
local function fillText(icon, now)
	local spec = icon.spec
	for i = 1, table.getn(TEXT_FIELDS) do dllSpec[TEXT_FIELDS[i]] = nil end
	if not textOk then return end
	local bottom = icon.bottomText or spec.bottomText
	if spec.text or spec.topText or bottom or icon.timeEnds then icon.texted = true end
	if not icon.texted then return end
	dllSpec.topText = spec.topText or false
	dllSpec.bottomText = bottom or false
	dllSpec.textColor = spec.textColor or WHITE
	dllSpec.textSize = spec.textSize or 1
	dllSpec.textOutline = spec.textOutline ~= false
	dllSpec.countdownDecimals = spec.countdownDecimals or -1
	dllSpec.clock = spec.clock ~= false
	local left = icon.timeEnds and icon.timeEnds - now or 0
	if left > 0 then
		dllSpec.countdown = left
		dllSpec.countdownTotal = math.max(icon.timeTotal or left, left)
	else
		dllSpec.countdown = false
		dllSpec.text = spec.text or false
	end
end

local function fillSpec(icon, duration, now)
	local spec = icon.spec
	local size = (spec.size or DEFAULT_SIZE) * (BigWigsWorldIcons.db.profile.size or 1)
	dllSpec.spell = spec.spell
	dllSpec.texture = spec.texture
	dllSpec.size = size
	dllSpec.height = (spec.height or DEFAULT_HEIGHT) + (icon.lift or 0) * (size + 0.1)
	dllSpec.alpha = spec.alpha or 1
	dllSpec.float = spec.float or false
	dllSpec.onTop = spec.onTop ~= false
	dllSpec.untilDeath = true
	dllSpec.duration = duration
	fillText(icon, now)
	return dllSpec
end

------------------------------
--      Units and auras     --
------------------------------

local function isGuid(unit)
	return type(unit) == "string" and string.sub(unit, 1, 2) == "0x"
end

-- "0x" + 16 upper-case digits, the form of SuperWoW and DucielPerf
local function normalGuid(guid)
	if type(guid) ~= "string" then return nil end
	local head = string.sub(guid, 1, 2)
	if head ~= "0x" and head ~= "0X" then return nil end
	local digits = string.upper(string.sub(guid, 3))
	local len = string.len(digits)
	if len < 16 then digits = string.rep("0", 16 - len) .. digits end
	return "0x" .. digits
end

-- GUID of the unit a token shows: SuperWoW, else ClassicAPI, else (the target of `holder`)
-- DucielPerf. nil when none of them tells.
local function guidOf(token, holder)
	local ok, exists, guid = pcall(UnitExists, token)
	guid = ok and exists and normalGuid(guid) or nil
	if not guid and type(UnitGUID) == "function" then
		local okGuid, g = pcall(UnitGUID, token)
		guid = okGuid and normalGuid(g) or nil
	end
	if not guid and holder and type(DP_UnitTarget) == "function" then
		local okTarget, g = pcall(DP_UnitTarget, holder)
		guid = okTarget and normalGuid(g) or nil
	end
	return guid
end

-- Reads the auras of a unit into `auras`: spell ids ("id": nampower's GetUnitField, or
-- SuperWoW's UnitBuff/UnitDebuff), else lower-case icon paths ("texture"). Returns which,
-- or nil when this unit's auras can't be read (a GUID without SuperWoW nor nampower).
local auras = {}
local function readAuras(unit, debuffsOnly)
	for k in pairs(auras) do auras[k] = nil end
	if type(GetUnitField) == "function" then
		local ok, field = pcall(GetUnitField, unit, "aura")
		if ok and type(field) == "table" then
			for _, id in pairs(field) do
				if type(id) == "number" and id > 0 then auras[id] = true end
			end
			return "id"
		end
	end
	if isGuid(unit) and not SUPERWOW_VERSION then return nil end
	local ok, exists = pcall(UnitExists, unit)
	if not ok or not exists then return nil end
	for i = 1, debuffsOnly and 0 or 32 do
		local okBuff, texture, _, id = pcall(UnitBuff, unit, i)
		if not okBuff then return nil end
		if not texture then break end
		if not SUPERWOW_VERSION then
			auras[string.lower(texture)] = true
		elseif type(id) == "number" then
			auras[id] = true
		end
	end
	for i = 1, 32 do
		local okDebuff, texture, _, _, id = pcall(UnitDebuff, unit, i)
		if not okDebuff then return nil end
		if not texture then break end
		if not SUPERWOW_VERSION then
			auras[string.lower(texture)] = true
		elseif type(id) == "number" then
			auras[id] = true
		end
	end
	return SUPERWOW_VERSION and "id" or "texture"
end

-- is this aura among those readAuras just read?
local function hasAura(kind, aura)
	if kind == "id" then return auras[aura.spell] or false end
	return aura.texture and auras[string.lower(aura.texture)] or false
end

local function isDead(unit)
	return BigWigsAreas.UnitState(unit) == "dead"
end

-- Is `aura` ({ spell, texture }) on this unit? nil when it can't be told: out of sight, or
-- auras that can't be read. (also for PlayerDebuffs.lua)
local function unitHasAura(unit, aura)
	if BigWigsAreas.UnitState(unit) == "gone" then return nil end
	-- a raid member too far away: the token is there, not the auras
	if not isGuid(unit) and type(UnitIsVisible) == "function" and not UnitIsVisible(unit) then return nil end
	local kind = readAuras(unit)
	if not kind then return nil end
	return hasAura(kind, aura)
end
BigWigsWorldIcons.UnitHasAura = unitHasAura
BigWigsWorldIcons.NormalGuid = normalGuid

-- What ClassicAPI knows of the time of a debuff on `unit` (token or GUID). `ids`: a set of
-- spell ids. Returns when it ends (GetTime), its whole length, its caster's GUID and unit
-- token; nil when unknown. An aura whose cast was not seen has no caster and only a guess for
-- its end (the mob may just have come into view): not believed.
-- To know: an aura renewed by another caster keeps the time of the first one here.
local apiAuras = {}
function BigWigsWorldIcons.AuraTime(unit, ids)
	if type(C_UnitAuras) ~= "table" or type(C_UnitAuras.GetUnitAuras) ~= "function" then return nil end
	local ok, list = pcall(C_UnitAuras.GetUnitAuras, unit, "HARMFUL", nil, nil, nil, apiAuras)
	if not ok or type(list) ~= "table" then return nil end
	local now, best = GetTime(), nil
	for i = 1, table.getn(list) do
		local a = list[i]
		if type(a) == "table" and ids[a.spellId] and a.sourceGUID and type(a.expirationTime) == "number"
			and a.expirationTime > now and (not best or a.expirationTime > best.expirationTime) then
			best = a
		end
	end
	if not best then return nil end
	return best.expirationTime, best.duration, normalGuid(best.sourceGUID), best.sourceUnit
end

------------------------------
--      Icons               --
------------------------------

-- owner -> key -> icon: { spec, who, unit, id, ends, lift, aura state... }, and for its text
-- timeEnds, timeTotal (countdown), bottomText (over the spec's)
local icons = {}
-- owner -> key -> { kind = "aura" | "mob", spec, ends, keys = { icon key -> true } }
local trackers = {}
local poller = CreateFrame("Frame")
poller:Hide()
poller.elapsed = 0

-- may `owner` (a boss module, or this plugin for its test) show icons? `option`: the one of
-- its options that turns them off ("worldicons" when not given)
local function wanted(owner, option)
	local self = BigWigsWorldIcons
	if not (self.db and self.db.profile.show) or not hasDll() then return false end
	if owner ~= self and owner.db and owner.db.profile and owner.db.profile[option or "worldicons"] == false then return false end
	return true
end

-- the unit (GUID if possible, else token) to hang an icon on: nil when not found, and
-- nil, "dead" for a dead one
local function resolve(who)
	if isGuid(who) then
		if isDead(who) then return nil, "dead" end
		return who -- in sight or not, the DLL knows
	end
	return BigWigsAreas.ResolveTarget(who)
end

-- Asks the DLL for the icon. Returns false when it can never be shown.
local function attach(icon, now)
	local left = icon.ends and icon.ends - now or nil
	if left and left <= 0 then return false end
	icon.retryAt = now + RETRY
	local ok, id, reason = pcall(DP_AttachIcon, fillSpec(icon, left, now), icon.unit)
	if not ok then return false end
	if id then
		icon.id = id
		return true
	end
	return reason ~= "no texture" and reason ~= "bad spec"
end

-- new look for an icon shown; refused, it is put back by the next check
local function update(icon, duration)
	local ok, done = pcall(DP_UpdateIcon, icon.id, fillSpec(icon, duration, GetTime()))
	if not ok or not done then
		removeModel(icon.id)
		icon.id, icon.retryAt = nil, nil
	end
end

local function dropIcon(owner, key)
	local list = icons[owner]
	local icon = list and list[key]
	if not icon then return end
	removeModel(icon.id)
	list[key] = nil -- (allowed while iterating)
	if not next(list) then icons[owner] = nil end
end

local function putIcon(owner, key, icon)
	icons[owner] = icons[owner] or {}
	icons[owner][key] = icon
	poller:Show()
end

-- (kept as an end time: the icon may be shown, or put back, later)
local function setCountdown(icon, spec, duration, now)
	if spec.keepCountdown and icon.timeEnds and icon.timeEnds > now then return end
	local seconds = spec.countdown
	if seconds == true then seconds = duration end
	if type(seconds) == "number" and seconds > 0 then
		icon.timeEnds, icon.timeTotal = now + seconds, spec.countdownTotal or seconds
	else
		icon.timeEnds, icon.timeTotal = nil, nil
	end
end

-- Shows an icon over a unit: token, GUID or name (a raid member, a boss). Not found yet, or
-- out of sight: shown when it is, until `duration` is over.
function BigWigsWorldIcons:ShowIcon(owner, key, who, spec, duration)
	if not key or not who or not spec or not wanted(owner, spec.option) then return end
	local now = GetTime()
	local ends = type(duration) == "number" and duration > 0 and now + duration or nil
	local unit, state = resolve(who)
	local old = icons[owner] and icons[owner][key]
	-- (asked by GUID, then by name while out of sight: the same one)
	if old and state ~= "dead" and (old.who == who or (unit and old.unit == unit) or (not unit and old.name == who)) then
		-- the same unit again: its icon stays, with the new look and end
		old.spec, old.ends = spec, ends
		setCountdown(old, spec, duration, now)
		old.confirmed = old.confirmed or not spec.confirm
		if old.id then update(old, ends and ends - now or 0) end
		return
	end
	dropIcon(owner, key)
	if state == "dead" then return end
	local icon = { spec = spec, who = who, unit = unit, ends = ends, since = now, confirmed = not spec.confirm,
	               name = isGuid(who) and UnitName(who) or who }
	setCountdown(icon, spec, duration, now)
	if unit and icon.confirmed and not attach(icon, now) then return end
	putIcon(owner, key, icon)
end

-- An icon over who has an aura, with its time left (see AuraIcon above).
function BigWigsWorldIcons:ShowAura(owner, aura, who, how, at)
	if type(who) ~= "string" or not wanted(owner, aura.option) then return end
	local name = who
	if isGuid(who) then name = UnitName(who) end
	if not name or name == "" or name == UNKNOWNOBJECT then return end
	local now = GetTime()
	local key = aura.aura .. " " .. name
	local left
	if how == "cast" then
		left = aura.duration
	elseif how == "line" then
		if at and now - at < LANDING then
			left = aura.duration - (now - at)
		elseif not SUPERWOW_VERSION then
			left = aura.duration
		end
	end
	if not left and icons[owner] and icons[owner][key] then return end -- (nothing new)

	local spec = {}
	for k, v in pairs(aura) do spec[k] = v end
	spec.aura = { spell = aura.spell, texture = aura.auraTexture }
	spec.spell = nil -- (the aura's: the image is `texture`)
	spec.fades = aura.aura
	spec.debuff = aura.outlives and aura.aura or nil
	spec.countdown, spec.countdownTotal = left, aura.duration
	spec.confirm = how ~= "line" and "wait" -- (the line itself is a proof)
	if aura.showName then
		spec.bottomText = name
		spec.height = spec.height or OVER_MARK
	end
	self:ShowIcon(owner, key, who, spec, (left or aura.duration) + 0.5)
	local icon = icons[owner] and icons[owner][key]
	if icon and how == "cast" then icon.castAt = now end
end

-- an icon, or a tracking with all its icons
function BigWigsWorldIcons:HideIcon(owner, key)
	local list = trackers[owner]
	local t = list and list[key]
	if t then
		for iconKey in pairs(t.keys) do dropIcon(owner, iconKey) end
		list[key] = nil
		if not next(list) then trackers[owner] = nil end
	end
	dropIcon(owner, key)
end

-- Every icon of `owner` goes. With `keepDebuffs` (the end of its fight), the icons of a
-- debuff on a player (spec.debuff) stay until it is over, as checkIcon and AuraGone see it:
-- the debuff outlives the mob that put it.
function BigWigsWorldIcons:HideOwner(owner, keepDebuffs)
	trackers[owner] = nil
	local list = icons[owner]
	if not list then return end
	for key, icon in pairs(list) do
		if keepDebuffs and icon.spec.debuff and not icon.tracked then
			if not icon.kept then
				local last = GetTime() + BigWigs.DEBUFF_KEPT_MAX
				icon.kept, icon.ends = true, math.min(icon.ends or last, last)
			end
		else
			dropIcon(owner, key)
		end
	end
end

-- is an icon shown that a fade line ends? (ShowAura, or left after its fight)
function BigWigsWorldIcons:WaitsForFade()
	for _, list in pairs(icons) do
		for _, icon in pairs(list) do
			if icon.kept or icon.spec.fades then return true end
		end
	end
	return false
end

-- "`aura` fades from `name`." (from PlayerDebuffs.lua): the icons of ShowAura for it go, and
-- the ones kept after their fight. (While its fight runs, a module removes its others.)
function BigWigsWorldIcons:AuraGone(aura, name)
	local now = GetTime()
	for owner, list in pairs(icons) do
		for key, icon in pairs(list) do
			if icon.name == name and (icon.spec.fades == aura or (icon.kept and icon.spec.debuff == aura))
				-- (just cast again: the old one ends, checkIcon looks at the new one)
				and not (icon.castAt and now - icon.castAt < RECAST) then
				dropIcon(owner, key)
			end
		end
	end
end

function BigWigsWorldIcons:HideAll()
	for owner in pairs(trackers) do trackers[owner] = nil end
	for owner in pairs(icons) do self:HideOwner(owner) end
end

-- what is shown and what is followed for a module (nil: nothing)
function BigWigsWorldIcons:Of(owner)
	return icons[owner], trackers[owner]
end

function BigWigsWorldIcons:OnDisable()
	self:HideAll()
end

function BigWigsWorldIcons:CanShow()
	return self.db and self.db.profile.show and hasDll() or false
end

-- One check of an icon shown by ShowIcon. Returns false when it is over.
local function checkIcon(icon, now)
	if icon.ends and now >= icon.ends then return false end
	-- a unit token ("raid7") follows the roster, not the player: look it up again
	if icon.unit and not isGuid(icon.unit) and icon.unit ~= icon.who and not BigWigs:IsMob(UnitName(icon.unit), icon.who) then
		icon.unit = nil
	end
	if not icon.unit then
		local unit, state = resolve(icon.who)
		if state == "dead" then return false end
		icon.unit, icon.missing = unit, nil
		if not unit then return true end
	elseif isDead(icon.unit) then
		return false
	end
	if icon.id and not modelExists(icon.id) then icon.id = nil end -- dead or out of range

	local aura, has = icon.spec.aura, nil
	if aura then
		has = unitHasAura(icon.unit, aura)
		if has then
			icon.confirmed, icon.seen, icon.missing = true, true, nil
		elseif has == false then
			icon.missing = icon.missing or now
			if now - icon.missing >= (icon.seen and AURA_LOST or AURA_GRACE) then return false end
		end
	end
	if not icon.confirmed then
		return (has == nil and icon.spec.confirm == "wait") or now - icon.since < AURA_GRACE
	end
	if not icon.id and now >= (icon.retryAt or 0) then return attach(icon, now) end
	return true
end

------------------------------
--      Tracked mobs        --
------------------------------

-- Mobs found by an aura or by name. Their icons live in `icons` too (removed with the
-- rest), marked `tracked`, and are only followed here.
-- (t.watch, t.iconKeys and t.since: hostile trackings only)
local function getTracker(owner, key, kind, spec)
	trackers[owner] = trackers[owner] or {}
	local t = trackers[owner][key]
	local fresh = not t
	if fresh then
		t = { keys = {}, watch = {}, iconKeys = {}, since = {} }
		trackers[owner][key] = t
	end
	t.kind, t.spec = kind, spec
	return t, fresh
end

function BigWigsWorldIcons:Track(owner, key, kind, spec, window)
	if not key or not spec or not wanted(owner) then return end
	local t, fresh = getTracker(owner, key, kind, spec)
	local now = GetTime()
	local ends = type(window) == "number" and window > 0 and now + window or nil
	if spec.hostile then
		-- (0: no scan; a scan running is not shortened)
		if type(window) == "number" then ends = now + math.max(window, 0) end
		if not fresh and (not t.ends or (ends and t.ends > ends)) then ends = t.ends end
	end
	t.ends = ends
	poller:Show()
end

-- a hostile tracking also reads `who` (a GUID, or the mobs of that name) for `seconds`
function BigWigsWorldIcons:WatchAuraMobs(owner, key, spec, who, seconds)
	if not key or not spec or not spec.hostile or type(who) ~= "string" or who == "" or not wanted(owner) then return end
	local t, fresh = getTracker(owner, key, "aura", spec)
	local now = GetTime()
	if fresh then t.ends = now end
	who = normalGuid(who) or who
	local ends = now + (tonumber(seconds) or 0)
	if not t.watch[who] or t.watch[who] < ends then t.watch[who] = ends end
	poller:Show()
end

local function dropTracked(owner, t, iconKey)
	dropIcon(owner, iconKey)
	t.keys[iconKey] = nil
end

-- when a tracked aura ends, its length and the bottom text (spec.timing), if they can be shown
local function timeOf(spec, aura, guid, unit, since, now)
	if not spec.timing or not textOk then return nil end
	return spec.timing(aura, guid, unit, since, now)
end

local function sameTime(a, b)
	if not a or not b then return a == b end
	return math.abs(a - b) < 0.1
end

-- the icon `iconKey` of a tracker, over `guid`: shown, or put back (the mob was out of
-- range). A mob the DLL refuses (dead, or out of sight) gets nothing until the next check.
-- ends, total, bottom: see timeOf.
local function showTracked(owner, t, iconKey, guid, spec, lift, now, ends, total, bottom)
	local icon = icons[owner] and icons[owner][iconKey]
	if icon and icon.id and modelExists(icon.id) then
		icon.seenAt = now
		if icon.lift ~= lift or icon.spec ~= spec or icon.bottomText ~= bottom or not sameTime(icon.timeEnds, ends) then
			icon.lift, icon.spec, icon.bottomText, icon.timeEnds, icon.timeTotal = lift, spec, bottom, ends, total
			update(icon)
		end
		if icon.id then return end
	end
	icon = { spec = spec, unit = guid, lift = lift, tracked = true, seenAt = now,
	         timeEnds = ends, timeTotal = total, bottomText = bottom }
	if attach(icon, now) and icon.id then
		putIcon(owner, iconKey, icon)
		t.keys[iconKey] = true
	else
		dropTracked(owner, t, iconKey)
	end
end

-- One mob: an icon for each aura it carries, one above the other. Returns false when its
-- auras can't be read through `unit`.
local function checkAuraMob(owner, key, t, guid, unit, now)
	local kind = not isDead(unit) and readAuras(unit)
	if kind == nil then return false end
	local lift = 0
	for i = 1, table.getn(t.spec.auras) do
		local aura = t.spec.auras[i]
		local iconKey = key .. i .. guid
		if not kind or not hasAura(kind, aura) then
			dropTracked(owner, t, iconKey)
		elseif t.keys[iconKey] or t.open then
			showTracked(owner, t, iconKey, guid, aura.icon, lift, now, timeOf(t.spec, aura, guid, unit, nil, now))
			lift = lift + 1
		end
	end
	return true
end

-- one of these names (name -> anything): its value; the game may give the mob another one
local function named(names, shown)
	if names[shown] then return names[shown] end
	for name, value in pairs(names) do
		if BigWigs:IsMob(shown, name) then return value end
	end
end

local checked = {} -- scratch: guids read in this check
local function checkToken(owner, key, t, token, holder, now)
	local ok, name = pcall(UnitName, token)
	if not ok or not name or not named(t.spec.names, name) then return end
	local guid = guidOf(token, holder)
	if not guid or checked[guid] then return end
	checked[guid] = true
	checkAuraMob(owner, key, t, guid, token, now)
end

local RAID, RAID_TARGET, PARTY, PARTY_TARGET = {}, {}, {}, {}
for i = 1, 40 do RAID[i], RAID_TARGET[i] = "raid" .. i, "raid" .. i .. "target" end
for i = 1, 4 do PARTY[i], PARTY_TARGET[i] = "party" .. i, "party" .. i .. "target" end

local function checkAuraTracker(owner, key, t, now)
	for guid in pairs(checked) do checked[guid] = nil end
	-- every mob around, by GUID
	local byName = BigWigsAreas.NearbyCreatures(0.9)
	for name in pairs(t.spec.names) do
		for _, shown in ipairs(BigWigs:MobNames(name)) do
			local list = byName[shown]
			for i = 1, list and table.getn(list) or 0 do
				if not checked[list[i]] and checkAuraMob(owner, key, t, list[i], list[i], now) then
					checked[list[i]] = true
				end
			end
		end
	end
	-- without SuperWoW nor nampower a GUID's auras can't be read: the mobs someone targets
	if not SUPERWOW_VERSION then
		checkToken(owner, key, t, "target", nil, now)
		checkToken(owner, key, t, "mouseover", nil, now)
		for i = 1, GetNumPartyMembers() do checkToken(owner, key, t, PARTY_TARGET[i], PARTY[i], now) end
		for i = 1, GetNumRaidMembers() do checkToken(owner, key, t, RAID_TARGET[i], RAID[i], now) end
	end
	-- nobody can tell for this one any more: gone rather than wrong
	for iconKey in pairs(t.keys) do
		local icon = icons[owner] and icons[owner][iconKey]
		if not icon or now - icon.seenAt > UNSEEN then dropTracked(owner, t, iconKey) end
	end
end

------------------------------
--      Hostile mobs        --
------------------------------

local function dropHostile(owner, t, guid)
	local iconKey = t.iconKeys[guid]
	if iconKey then dropTracked(owner, t, iconKey) end
	t.iconKeys[guid], t.since[guid] = nil, nil
end

-- how many icons others show over this unit (the icon `iconKey` of `owner` goes over them)
local function iconsUnder(owner, iconKey, guid)
	local n = 0
	for o, list in pairs(icons) do
		for k, icon in pairs(list) do
			if icon.id and icon.unit == guid and not (o == owner and k == iconKey) then n = n + 1 end
		end
	end
	return n
end

-- One mob of a hostile tracking, read through `unit`: an icon for the aura seen on it last.
-- `scan`: found by the scan of every mob around, so only an enemy counts. Returns false when
-- its auras can't be read through `unit`.
local function checkHostileMob(owner, key, t, guid, unit, scan, now)
	local spec = t.spec
	local okExists, exists = pcall(UnitExists, unit)
	if okExists and exists then
		if isDead(unit) then
			dropHostile(owner, t, guid)
			return true
		end
		if scan and not t.iconKeys[guid] then
			local ok, enemy = pcall(UnitCanAttack, "player", unit)
			if ok and not enemy then return true end
		end
	end
	local kind = readAuras(unit, spec.debuffs)
	if kind == nil then return false end
	local since = t.since[guid]
	local best, bestAt, name
	local ends, total, bottom -- of the best one
	for i = 1, table.getn(spec.auras) do
		local aura = spec.auras[i]
		local has = hasAura(kind, aura)
		if has and kind ~= "id" and spec.confirm then
			if name == nil then
				local okName, n = pcall(UnitName, unit)
				name = okName and n or false
			end
			has = name and spec.confirm(aura, name, now) or false
		end
		if has then
			if not since then
				since = {}
				t.since[guid] = since
			end
			since[i] = since[i] or now
			local e, whole, text = timeOf(spec, aura, guid, unit, since[i], now)
			-- (renewed: the newest again)
			if e and whole and e - whole > since[i] then since[i] = e - whole end
			if not bestAt or since[i] >= bestAt then
				best, bestAt, ends, total, bottom = i, since[i], e, whole, text
			end
		elseif since then
			since[i] = nil
		end
	end
	if not best then
		dropHostile(owner, t, guid)
		return true
	end
	local iconKey = t.iconKeys[guid]
	if not iconKey then
		iconKey = key .. guid
		t.iconKeys[guid] = iconKey
	end
	local lift = spec.above and iconsUnder(owner, iconKey, guid) or 0
	showTracked(owner, t, iconKey, guid, spec.auras[best].icon, lift, now, ends, total, bottom)
	return true
end

local function checkHostileGuid(owner, key, t, guid, scan, now)
	if checked[guid] ~= nil then return end
	checked[guid] = checkHostileMob(owner, key, t, guid, guid, scan, now)
end

-- (a token's mob: without SuperWoW, the only way to read its auras)
local function checkHostileToken(owner, key, t, token, holder, now)
	local ok, name = pcall(UnitName, token)
	if not ok or not name then return end
	local watched = named(t.watch, name)
	if not t.open and not watched and not next(t.iconKeys) then return end
	local guid = guidOf(token, holder)
	if not guid or checked[guid] then return end
	if not t.open and not watched and not t.iconKeys[guid] then return end
	checked[guid] = true
	checkHostileMob(owner, key, t, guid, token, not watched and not t.iconKeys[guid], now)
end

local function checkHostileTracker(owner, key, t, now)
	for guid in pairs(checked) do checked[guid] = nil end
	for who, ends in pairs(t.watch) do
		if now >= ends then t.watch[who] = nil end
	end
	-- the mobs with an icon and those watched, then (open) every other one around
	for guid, iconKey in pairs(t.iconKeys) do
		if t.keys[iconKey] then checkHostileGuid(owner, key, t, guid, false, now) end
	end
	local byName
	for who in pairs(t.watch) do
		if isGuid(who) then
			checkHostileGuid(owner, key, t, who, false, now)
		else
			byName = byName or BigWigsAreas.NearbyCreatures(0.9)
			local list
			for _, shown in ipairs(BigWigs:MobNames(who)) do list = list and list[1] and list or byName[shown] end
			for i = 1, list and table.getn(list) or 0 do checkHostileGuid(owner, key, t, list[i], false, now) end
		end
	end
	if t.open then
		byName = byName or BigWigsAreas.NearbyCreatures(0.9)
		for _, list in pairs(byName) do
			for i = 1, table.getn(list) do checkHostileGuid(owner, key, t, list[i], true, now) end
		end
	end
	if not SUPERWOW_VERSION then
		checkHostileToken(owner, key, t, "target", nil, now)
		checkHostileToken(owner, key, t, "mouseover", nil, now)
		for i = 1, GetNumPartyMembers() do checkHostileToken(owner, key, t, PARTY_TARGET[i], PARTY[i], now) end
		for i = 1, GetNumRaidMembers() do checkHostileToken(owner, key, t, RAID_TARGET[i], RAID[i], now) end
	end
	-- nobody can tell for this one any more: gone rather than wrong
	for guid, iconKey in pairs(t.iconKeys) do
		local icon = t.keys[iconKey] and icons[owner] and icons[owner][iconKey]
		if not icon or now - icon.seenAt > UNSEEN then dropHostile(owner, t, guid) end
	end
end

local function specForName(spec, name)
	for i = 1, table.getn(spec.icons) do
		if string.find(name, spec.icons[i][1], 1, true) then return spec.icons[i][2] end
	end
	return spec.other
end

-- (the DLL itself removes the icon of a dead mob and refuses one on a corpse: this works
-- without SuperWoW)
local function checkMobTracker(owner, key, t, now)
	for iconKey in pairs(t.keys) do
		local icon = icons[owner] and icons[owner][iconKey]
		if not icon or not modelExists(icon.id) then dropTracked(owner, t, iconKey) end
	end
	if not t.open then return end
	for name, list in pairs(BigWigsAreas.NearbyCreatures(0.2)) do
		if list[1] and string.find(name, t.spec.pattern) then
			local spec = specForName(t.spec, name)
			for i = 1, spec and table.getn(list) or 0 do
				local iconKey = key .. list[i]
				if not t.keys[iconKey] then showTracked(owner, t, iconKey, list[i], spec, 0, now) end
			end
		end
	end
end

------------------------------
--      Polling             --
------------------------------

local function check()
	local now = GetTime()
	for owner, list in pairs(trackers) do
		if not wanted(owner) then
			for key in pairs(list) do BigWigsWorldIcons:HideIcon(owner, key) end
		else
			for key, t in pairs(list) do
				t.open = not t.ends or now < t.ends
				if t.kind == "aura" and t.spec.hostile then
					checkHostileTracker(owner, key, t, now)
				elseif t.kind == "aura" then
					checkAuraTracker(owner, key, t, now)
				else
					checkMobTracker(owner, key, t, now)
				end
				if not t.open and not next(t.keys) and not next(t.watch) then list[key] = nil end
			end
			if not next(list) then trackers[owner] = nil end
		end
	end
	for owner, list in pairs(icons) do
		for key, icon in pairs(list) do
			if not wanted(owner, icon.spec.option) or (not icon.tracked and not checkIcon(icon, now)) then
				dropIcon(owner, key)
			end
		end
	end
	if not next(trackers) and not next(icons) then poller:Hide() end
end

-- (hidden, so free, while there is nothing to follow)
poller:SetScript("OnUpdate", function()
	this.elapsed = this.elapsed + arg1
	if this.elapsed < POLL then return end
	this.elapsed = 0
	check()
end)

-- loading screen: nobody is where they were. Not the first one of the session: after a /reload the DLL
-- has removed the icons, and what is there was just set up again by Reload.lua (see Areas.lua)
local inWorld
poller:RegisterEvent("PLAYER_ENTERING_WORLD")
poller:SetScript("OnEvent", function()
	if inWorld then BigWigsWorldIcons:HideAll() end
	inWorld = true
end)

------------------------------
--      Test                --
------------------------------

function BigWigsWorldIcons:Test()
	if not hasDll() then
		BigWigs:Print(L["World icons need the DucielPerf DLL 1.2 or newer with its models module on: nothing will be shown."])
		return
	end
	self:HideIcon(self, "test")
	self:ShowIcon(self, "test", UnitExists("target") and "target" or "player",
		{ spell = 133, float = true, topText = L["Test"], bottomText = UnitName("player"), countdown = true }, 8)
end
