
assert( BigWigs, "BigWigs not found!")

--[[
	What a boss module shows for a debuff on a player lasts as long as the debuff, not as
	long as the fight: the debuff outlives the boss that put it (Living Bomb still goes off
	after Geddon's death).

	The module says which bar and which sign belong to a debuff (self:DebuffBar, DebuffSign
	or PlayerDebuff, see Core.lua). During the fight nothing changes: the module removes them itself. When its
	fight ends (boss killed, wipe, module turned off), its other bars and signs go at once,
	these stay, and are followed here, since a module that is off hears nothing more. They go
	with the first of:
	- "X fades from Y." in the combat log;
	- the debuff no longer on the player, when their debuffs can be read (spec.check);
	- the player's death;
	- the debuff's known duration, and at most BigWigs.DEBUFF_KEPT_MAX (30 s) after the fight
	  (a missed line, a player out of range or offline);
	- a loading screen.

	The areas (spec.aura, Plugins/Areas.lua) and the world icons (spec.debuff,
	Plugins/WorldIcons.lua) follow the same rules for themselves.
]]

local L = AceLibrary("AceLocale-2.2"):new("BigWigsPlayerDebuffs")

L:RegisterTranslations("enUS", function() return {
	["Player Debuffs"] = true,
} end)

BigWigsPlayerDebuffs = BigWigs:NewModule(L["Player Debuffs"])
BigWigsPlayerDebuffs.revision = 1

local POLL = 0.25
local MARGIN = 1        -- seconds added to the debuff's duration (a late start, lag)
local AURA_GRACE = 1.5  -- a debuff not seen yet on the player: wait this long for it
local AURA_LOST = 0.3   -- a debuff seen before and missing for this long is gone

-- owner -> key -> { player, aura, bar, sign, check, onFade, ends, orphan... }
local debuffs = {}
local poller = CreateFrame("Frame")
poller:Hide()
poller.elapsed = 0

function BigWigsPlayerDebuffs:Add(owner, key, player, spec, duration)
	if not key or type(player) ~= "string" or not spec then return end
	debuffs[owner] = debuffs[owner] or {}
	debuffs[owner][key] = {
		player = player, aura = spec.aura, bar = spec.bar, sign = spec.sign and "Interface\\Icons\\" .. spec.sign,
		check = spec.check, onFade = spec.onFade,
		ends = type(duration) == "number" and duration > 0 and GetTime() + duration + MARGIN or nil,
	}
	poller:Show()
end

-- the debuffs of a module, and one put back as it was (for Reload.lua)
function BigWigsPlayerDebuffs:Of(owner)
	return debuffs[owner] or {}
end
function BigWigsPlayerDebuffs:Put(owner, key, d)
	debuffs[owner] = debuffs[owner] or {}
	debuffs[owner][key] = d
	poller:Show()
end

-- The module saw it end and cleans up itself.
function BigWigsPlayerDebuffs:Forget(owner, key)
	local list = debuffs[owner]
	if not list then return end
	list[key] = nil -- (allowed while iterating)
	if not next(list) then debuffs[owner] = nil end
end

-- The module removed the bar `text` or the sign `texture`: the debuff it showed is forgotten
-- once nothing is left to follow for it.
local function forgetShown(owner, field, value)
	local list = debuffs[owner]
	if not list then return end
	for key, d in pairs(list) do
		if d[field] == value then
			d[field] = nil
			if not d.bar and not d.sign and not d.onFade then list[key] = nil end
		end
	end
	if not next(list) then debuffs[owner] = nil end
end
function BigWigsPlayerDebuffs:ForgetBar(owner, text)
	forgetShown(owner, "bar", text)
end
function BigWigsPlayerDebuffs:ForgetSign(owner, texture)
	forgetShown(owner, "sign", texture)
end

-- The fight of `owner` ends: its debuffs still running are followed here from now on.
function BigWigsPlayerDebuffs:OnFightEnd(owner)
	local now = GetTime()
	for key, d in pairs(debuffs[owner] or {}) do
		if not d.orphan then
			d.orphan, d.since = true, now
			d.ends = math.min(d.ends or now + BigWigs.DEBUFF_KEPT_MAX, now + BigWigs.DEBUFF_KEPT_MAX)
		end
	end
end

-- does this bar of `owner` stay after its fight?
function BigWigsPlayerDebuffs:KeepsBar(owner, text)
	for _, d in pairs(debuffs[owner] or {}) do
		if d.orphan and d.bar == text then return true end
	end
	return false
end

-- does this warning sign (texture) belong to a debuff that outlived its fight?
function BigWigsPlayerDebuffs:KeepsSign(texture)
	if not texture or texture == "" then return false end
	for _, list in pairs(debuffs) do
		for _, d in pairs(list) do
			if d.orphan and d.sign == texture then return true end
		end
	end
	return false
end

-- A debuff that outlived its fight is over. `faded`: it ended on a living player, so what
-- the module does then still applies (Grobbulus: the poison cloud appears under them).
local function finish(owner, key, faded)
	local d = debuffs[owner] and debuffs[owner][key]
	if not d then return end
	BigWigsPlayerDebuffs:Forget(owner, key)
	if d.bar then owner:RemoveBar(d.bar) end
	if d.sign and BigWigsWarningSign then BigWigsWarningSign:BigWigs_HideWarningSign(d.sign, nil, owner) end
	if faded and d.onFade then d.onFade(owner, d.player) end
end

function BigWigsPlayerDebuffs:RemoveAll()
	for owner, list in pairs(debuffs) do
		for key, d in pairs(list) do
			if d.orphan then finish(owner, key) else self:Forget(owner, key) end
		end
	end
end

function BigWigsPlayerDebuffs:OnDisable()
	self:RemoveAll()
end

------------------------------
--      End of a debuff     --
------------------------------

local function onAuraGone(msg)
	if not BigWigsAreas then return end -- (updated without restarting the game, see Areas.lua)
	if not next(debuffs) and not (BigWigsWorldIcons and BigWigsWorldIcons:WaitsForFade()) then return end
	local aura, player = BigWigsAreas.ParseAuraGone(msg)
	if not aura then return end
	if BigWigsWorldIcons then BigWigsWorldIcons:AuraGone(aura, player) end
	for owner, list in pairs(debuffs) do
		for key, d in pairs(list) do
			if d.orphan and d.aura == aura and d.player == player then finish(owner, key, true) end
		end
	end
end

-- nil: goes on; else over: "dead", "time", "faded"
local function ended(d, now)
	if now >= d.ends then return "time" end
	if not BigWigsAreas then return nil end
	local unit, state = BigWigsAreas.ResolveTarget(d.player)
	if state == "dead" then return "dead" end
	if not d.check or not unit or not BigWigsWorldIcons then return nil end
	local has = BigWigsWorldIcons.UnitHasAura(unit, d.check)
	if has then
		d.seen, d.missing = true, nil
	elseif has == false then
		d.missing = d.missing or now
		if now - d.missing >= (d.seen and AURA_LOST or AURA_GRACE) then return "faded" end
	end
	return nil
end

-- (hidden, so free, while no debuff is known)
poller:SetScript("OnUpdate", function()
	this.elapsed = this.elapsed + arg1
	if this.elapsed < POLL then return end
	this.elapsed = 0
	local now = GetTime()
	for owner, list in pairs(debuffs) do
		for key, d in pairs(list) do
			if d.orphan then
				local how = ended(d, now)
				if how then finish(owner, key, how == "faded") end
			elseif d.ends and now >= d.ends then
				BigWigsPlayerDebuffs:Forget(owner, key)
			end
		end
	end
	if not next(debuffs) then poller:Hide() end
end)

poller:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF")
poller:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY")
poller:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER")
poller:RegisterEvent("PLAYER_ENTERING_WORLD")
-- (the first loading screen of the session: what is there was just given back by Reload.lua, see Areas.lua)
local inWorld
poller:SetScript("OnEvent", function()
	if event == "PLAYER_ENTERING_WORLD" then
		if inWorld then BigWigsPlayerDebuffs:RemoveAll() end
		inWorld = true
	else
		onAuraGone(arg1)
	end
end)
