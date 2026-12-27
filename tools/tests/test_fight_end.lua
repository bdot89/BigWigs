-- From the addon folder:
--   wowtest . Raids/MC Raids/BWL Raids/ZG Raids/Onyxia Raids/AQ40 Raids/Naxxramas tools/tests/test_fight_end.lua
-- The bugs of the 2.0.25 audit, fixed in 2.0.28: what a module shows is closed by its own
-- end only (proximity, Frost Blast window, warning sign, raid icon); raid marks put back or
-- taken off wrongly; Thaddius' polarity; Kel'Thuzad's client settings; plugins' texts and
-- timers; C'Thun's map.

local roster = { "Tester", "Alice", "Bob", "Carol" }
local marks, nsent = {}, 0
local target, targettarget
local inRaid = true
wow.advance(6) -- the version query has run, as after a login

local function idx(unit)
	local _, _, n = string.find(string.lower(unit), "^raid(%d+)$")
	return tonumber(n or "")
end
local function nameOf(unit)
	if type(unit) ~= "string" then return nil end
	local u = string.lower(unit)
	if u == "player" then return "Tester" end
	if u == "target" then return target end
	if u == "targettarget" then return targettarget end
	return inRaid and idx(u) and roster[idx(u)] or nil
end
UnitName = nameOf
UnitExists = function(u) if nameOf(u) then return 1, "0x0000000000000001" end end
UnitClass = function() return "Warrior", "WARRIOR" end
UnitIsDeadOrGhost = function() return nil end
UnitIsUnit = function(a, b) return nameOf(a) == nameOf(b) end
GetNumRaidMembers = function() return inRaid and table.getn(roster) or 0 end
GetNumPartyMembers = function() return 0 end
GetRaidRosterInfo = function(i) return roster[i], 0, 1, 60, "Warrior", "WARRIOR", "" end
IsRaidLeader = function() return inRaid end
IsRaidOfficer = function() return nil end
GetRaidTargetIndex = function(u) local m = marks[nameOf(u) or ""]; return m and m > 0 and m or nil end
SetRaidTarget = function(u, m)
	nsent = nsent + 1
	if m ~= 0 then for n, x in pairs(marks) do if x == m then marks[n] = nil end end end
	if nameOf(u) then marks[nameOf(u)] = m end
end
-- the client's own function: putting the same mark again takes it off
local function clientSetRaidTargetIcon(u, m)
	if GetRaidTargetIndex(u) == m then SetRaidTarget(u, 0) else SetRaidTarget(u, m) end
end
if BigWigsRaidIcon.hooks then BigWigsRaidIcon.hooks["SetRaidTargetIcon"] = clientSetRaidTargetIcon end
local function mark(name) return marks[name] or 0 end

local messages = {}
local spy = {}
AceLibrary("AceEvent-2.0"):embed(spy)
spy:RegisterEvent("BigWigs_Message", function(t) table.insert(messages, tostring(t)) end)
local syncs = {}
spy:RegisterEvent("BigWigs_SendSync", function(s) table.insert(syncs, s) end)
local function got(list, what)
	local n = 0
	for _, m in ipairs(list) do if string.find(m, what, 1, true) then n = n + 1 end end
	return n
end

local function on(name)
	local m = BigWigs:GetModule(name)
	wow.ok(m, "module " .. name)
	for k, v in pairs(m.db.profile) do if type(v) == "boolean" then m.db.profile[k] = true end end
	m.db.profile.proximity = true
	if not BigWigs:IsModuleActive(name) then BigWigs:EnableModule(name) end
	return m
end
local function off(...)
	for i = 1, table.getn(arg) do BigWigs:DisableModule(arg[i]) end
	BigWigsWarningSign:BigWigs_HideWarningSign("", true)
	BigWigsProximity:BigWigs_HideProximity()
	BigWigsFrostBlast:FBClose()
	BigWigsRaidIcon:BigWigs_RemoveRaidIcon(true)
	marks, nsent = {}, 0
end
local function proximity()
	return BigWigsProximityAnchor and BigWigsProximityAnchor:IsShown() and BigWigsProximity:IsEventScheduled("bwproximityupdate") and true or false
end
local function frostBlast()
	return BigWigsFrostBlastAnchor and BigWigsFrostBlastAnchor:IsShown() and true or false
end
local SIGN = "Interface\\Icons\\Spell_Frost_Frostbolt"

-- The end of a module closes only its own displays ---------------------------------

local ends = {
	killed = function(m) m.engaged = true; m:Victory() end,
	wiped = function(m) BigWigs:BigWigs_RebootModule(m:ToString()) end,
	disabled = function(m) BigWigs:DisableModule(m:ToString()) end,
	["turned off"] = function(m) BigWigs:ToggleModuleActive(m, false) end,
}
for how, finish in pairs(ends) do
	local finish = finish
	wow.test("proximity of Sapphiron: stays when Firemaw is " .. how .. ", goes with Sapphiron", function()
		local a, b = on("Sapphiron"), on("Firemaw")
		a:EnableProximity()
		wow.ok(proximity(), "shown")
		finish(b)
		wow.ok(proximity(), "still shown")
		finish(a)
		wow.ok(not proximity(), "gone")
		off("Sapphiron", "Firemaw")
	end)
	wow.test("Frost Blast window: stays when Firemaw is " .. how .. ", goes with Kel'Thuzad", function()
		local a, b = on("Kel'Thuzad"), on("Firemaw")
		a.engaged = true
		a:Phase2(); wow.advance(20)
		wow.ok(frostBlast(), "shown"); wow.ok(proximity(), "proximity shown")
		finish(b)
		wow.ok(frostBlast(), "still shown"); wow.ok(proximity(), "proximity still shown")
		finish(a)
		wow.ok(not frostBlast(), "gone"); wow.ok(not proximity(), "proximity gone")
		off("Kel'Thuzad", "Firemaw")
	end)
	if how ~= "turned off" then -- (nothing but the signs' own duration ends them then)
		wow.test("warning sign of Sapphiron: stays when Firemaw is " .. how .. ", goes with Sapphiron", function()
			local a, b = on("Sapphiron"), on("Firemaw")
			a:WarningSign("Spell_Frost_Frostbolt", 10, true)
			wow.eq(BigWigsWarningSign:GetShown(), SIGN)
			finish(b)
			wow.eq(BigWigsWarningSign:GetShown(), SIGN)
			finish(a)
			wow.eq(BigWigsWarningSign:GetShown(), "")
			off("Sapphiron", "Firemaw")
		end)
		wow.test("raid icon of Onyxia: stays when Firemaw is " .. how .. ", goes with Onyxia", function()
			local a, b = on("Onyxia"), on("Firemaw")
			marks.Alice = 2
			b:Engage() -- (the pull: everybody's marks are remembered)
			a:Icon("Alice", 8); a:SetRaidTargetForPlayer("Bob", 7)
			wow.eq(mark("Alice"), 8); wow.eq(mark("Bob"), 7)
			finish(b)
			wow.eq(mark("Alice"), 8); wow.eq(mark("Bob"), 7)
			finish(a)
			wow.eq(mark("Alice"), 2); wow.eq(mark("Bob"), 0)
			off("Onyxia", "Firemaw")
		end)
	end
end

wow.test("a delayed sign belongs to its module too", function()
	local a, b = on("Sapphiron"), on("Firemaw")
	a:DelayedWarningSign(1, "Spell_Frost_Frostbolt", 10)
	wow.advance(2); wow.eq(BigWigsWarningSign:GetShown(), SIGN)
	b:Disengage(); wow.eq(BigWigsWarningSign:GetShown(), SIGN)
	a:Disengage(); wow.eq(BigWigsWarningSign:GetShown(), "")
	off("Sapphiron", "Firemaw")
end)
wow.test("the same sign wanted by two modules: the end of the first leaves the second's", function()
	local a, b = on("Sapphiron"), on("Firemaw")
	b:WarningSign("Spell_Frost_Frostbolt", 10); a:WarningSign("Spell_Frost_Frostbolt", 10)
	b:RemoveWarningSign("Spell_Frost_Frostbolt"); wow.eq(BigWigsWarningSign:GetShown(), SIGN)
	a:RemoveWarningSign("Spell_Frost_Frostbolt"); wow.eq(BigWigsWarningSign:GetShown(), "")
	off("Sapphiron", "Firemaw")
end)
wow.test("calls that name no module work as before", function()
	local b = on("Firemaw")
	spy:TriggerEvent("BigWigs_ShowProximity"); wow.ok(proximity())
	spy:TriggerEvent("BigWigs_HideProximity"); wow.ok(not proximity())
	spy:TriggerEvent("BigWigs_ShowProximity"); b:Disengage(); wow.ok(not proximity(), "closed by any end")
	spy:TriggerEvent("BigWigs_ShowWarningSign", SIGN, 10); wow.eq(BigWigsWarningSign:GetShown(), SIGN)
	b:Disengage(); wow.eq(BigWigsWarningSign:GetShown(), "")
	spy:TriggerEvent("BigWigs_SetRaidIcon", "Alice", 8); wow.eq(mark("Alice"), 8)
	b:Disengage(); wow.eq(mark("Alice"), 0)
	BigWigsFrostBlast:FBShow(); wow.ok(frostBlast()); b:Disable(); wow.ok(not frostBlast())
	-- a module's window, closed by a call without a name
	local a = on("Sapphiron"); a:EnableProximity(); wow.ok(proximity())
	spy:TriggerEvent("BigWigs_HideProximity"); wow.ok(not proximity())
	off("Sapphiron", "Firemaw")
end)
wow.test("C'Thun's stomach list: closed by his end only, and its updates stop", function()
	local a, b = on("C'Thun"), on("Firemaw")
	a:TriggerEvent("BigWigs_StartDebuffTrack", a:ToString(), "x", "Stomach")
	wow.ok(BigWigsProximityAnchor:IsShown() and BigWigsProximity:IsEventScheduled("bwdebuffupdate"))
	b:Disengage(); BigWigs:DisableModule("Firemaw")
	wow.ok(BigWigsProximityAnchor:IsShown() and BigWigsProximity:IsEventScheduled("bwdebuffupdate"))
	a:SetupMap(); a:Disengage()
	wow.ok(not BigWigsProximityAnchor:IsShown() and not BigWigsProximity:IsEventScheduled("bwdebuffupdate"))
	-- another module takes the window over: the list must not write in it any more
	a:TriggerEvent("BigWigs_StartDebuffTrack", a:ToString(), "x", "Stomach")
	local s = on("Sapphiron"); s:EnableProximity()
	wow.ok(not BigWigsProximity:IsEventScheduled("bwdebuffupdate"))
	a:Disengage(); wow.ok(proximity())
	s:Disengage(); wow.ok(not proximity())
	off("C'Thun", "Sapphiron", "Firemaw")
end)

-- Raid marks -----------------------------------------------------------------------

for _, case in ipairs({ { true }, { false }, { true, 5 } }) do
	local option, other = case[1], case[2]
	wow.test("Axelus: the mark of a chained player after the fight, option " .. tostring(option) .. (other and ", another mark put meanwhile" or ""), function()
		local m = on("Axelus")
		marks.Alice = 1
		m.db.profile.chainsmark = option
		m:Engage()
		m:ChainsHit("Alice")
		wow.eq(mark("Alice") ~= 1, option)
		if other then marks.Alice = other end
		m:Disengage()
		wow.eq(mark("Alice"), other or 1)
		off("Axelus")
	end)
end
wow.test("Axelus: in raid, the end of the chains does not take off a mark that is not his", function()
	local m = on("Axelus")
	m:Engage(); m:ChainsHit("Alice"); marks.Alice = 5
	m:ChainsFade("Alice"); wow.eq(mark("Alice"), 5)
	off("Axelus")
end)
wow.test("Axelus: outside a raid, his mark goes at the end", function()
	inRaid = false
	local m = on("Axelus")
	m.engaged = true; m:OnEngage(); m:ChainsHit("Tester")
	local during = mark("Tester"); m:Disengage()
	local after = mark("Tester"); inRaid = true
	wow.ok(during ~= 0); wow.eq(after, 0)
	off("Axelus")
end)
for _, sticky in ipairs({ true, false }) do
	local sticky = sticky
	wow.test("Gri'lek: the skull stays on his target, sent once, sticky " .. tostring(sticky), function()
		BigWigsRaidIcon.db.profile.sticky = sticky
		local m = on("Gri'lek")
		m.db.profile.puticon = true
		target, targettarget, syncs, nsent = "Gri'lek", "Alice", {}, 0
		m:Engage()
		for i = 1, 6 do wow.advance(0.6); wow.eq(mark("Alice"), 8) end
		wow.eq(nsent, 1); wow.eq(got(syncs, "BWCAAF"), 0)
		targettarget = "Bob"; wow.advance(0.6); wow.eq(mark("Bob"), 8)
		target, targettarget = nil, nil
		off("Gri'lek")
	end)
	wow.test("Mandokir: a Gaze on a player already marked keeps the skull until it ends, sticky " .. tostring(sticky), function()
		BigWigsRaidIcon.db.profile.sticky = sticky
		local m = on("Bloodlord Mandokir")
		marks.Alice, syncs = 8, {}
		m:Gaze("Alice"); wow.eq(mark("Alice"), 8); wow.eq(got(syncs, "BWCAAF"), 0)
		m:GazeFade("Alice"); wow.eq(mark("Alice"), 0)
		off("Bloodlord Mandokir")
	end)
end
wow.test("Lucifron: the mind control's mark goes, sent once", function()
	local m = on("Lucifron")
	m:Mc("Alice"); wow.eq(mark("Alice"), 4); nsent = 0
	m:McFade("Alice"); wow.eq(mark("Alice"), 0); wow.eq(nsent, 1)
	off("Lucifron")
end)

-- Plugins --------------------------------------------------------------------------

wow.test("Version: the packs loaded after the login are answered for", function()
	local V = BigWigsVersionQuery
	BigWigs:ToggleModuleActive(V, true)
	V:PopulateRevisions(); V.zoneRevisions["Blackwing Lair"] = nil -- as before the pack is loaded
	local function ask() syncs = {}; V:BigWigs_RecvSync("BWVQ", "Blackwing Lair", "Other"); return syncs[1] end
	wow.eq(ask(), "PEPO_BWVR -1 Other")
	spy:TriggerEvent("BigWigs_ModulePackLoaded", "Blackwing Lair")
	wow.ok(string.find(ask(), "^PEPO_BWVR %d+ Other$"), "answer " .. tostring(syncs[1]))
	wow.ok(V.zoneRevisions, "the list stays there for its other readers")
end)
wow.test("wormhole: a text for every destination, never the previous one", function()
	local C = BigWigsCommonAuras
	C.db.profile.wormhole = true
	local function open(to) messages = {}; C:BigWigs_RecvSync("BWCAWH", to, "Bob"); return messages[1] end
	wow.eq(open("Bob"), "Bob Wormhole")
	wow.eq(open("Orgrimmar"), "--HORDE-- wormhole to Orgrimmar")
	wow.eq(open("Bob"), "Bob Wormhole")
	wow.eq(open("Stormwind"), "--ALLIANCE-- wormhole to Stormwind")
end)
wow.test("respawn timers: two groups killed, four messages; a third one too", function()
	local R = BigWigsRespawnTimers
	R.db.profile.messages, R.db.profile.bars = true, false
	BigWigs:ToggleModuleActive(R, true)
	messages = {}
	R:CHAT_MSG_COMBAT_HOSTILE_DEATH(string.format(UNITDIESOTHER, "Death Talon Hatcher")); wow.advance(5)
	R:CHAT_MSG_COMBAT_HOSTILE_DEATH(string.format(UNITDIESOTHER, "Blackwing Taskmaster")); wow.advance(70)
	R:CHAT_MSG_COMBAT_HOSTILE_DEATH(string.format(UNITDIESOTHER, "Blackwing Taskmaster")); wow.advance(740)
	wow.eq(got(messages, "respawn"), 6)
	BigWigs:ToggleModuleActive(R, false)
end)

-- Kel'Thuzad's client settings -------------------------------------------------------

local ranges = { "CombatDeathLogRange", "CombatLogRangeParty", "CombatLogRangePartyPet", "CombatLogRangeFriendlyPlayers",
	"CombatLogRangeFriendlyPlayersPets", "CombatLogRangeHostilePlayers", "CombatLogRangeHostilePlayersPets", "CombatLogRangeCreature" }
local function setRanges() for i, n in ipairs(ranges) do SetCVar(n, 30 + i) end; SetCVar("spellEffectLevel", 2) end
local function checkRanges(wanted) for i, n in ipairs(ranges) do wow.eq(GetCVar(n), tostring(wanted or 30 + i)) end end
for _, how in ipairs({ "killed", "wiped", "disabled", "logged out" }) do
	local how = how
	wow.test("Kel'Thuzad: the combat log ranges come back, " .. how, function()
		setRanges()
		local m = on("Kel'Thuzad")
		for pull = 1, 2 do -- the second pull of the same evening too
			m:Engage(); checkRanges(200)
			if how == "logged out" then
				m:PLAYER_LOGOUT(); checkRanges()
				m:Disengage()
			else
				ends[how](m)
			end
			checkRanges()
			m = on("Kel'Thuzad")
		end
		-- a range changed by the player during the fight is theirs
		m:Engage(); SetCVar("CombatLogRangeParty", 77); m:Disengage()
		wow.eq(GetCVar("CombatLogRangeParty"), "77"); wow.eq(GetCVar("CombatLogRangeCreature"), "38")
		off("Kel'Thuzad")
	end)
end
wow.test("Kel'Thuzad: the view distance after his death", function()
	local P = BigWigsFarclip.db.profile
	local function kill(farclip, option)
		P.naxx, P.lowFarClip, P.notify = option, 250, false
		SetCVar("farclip", farclip)
		local m = on("Kel'Thuzad"); m:Engage(); m:Victory()
		return GetCVar("farclip")
	end
	P.defaultFarclip = 777
	wow.eq(kill(500, false), "500") -- never touched by BigWigs
	wow.eq(kill(250, false), "250") -- the player's own low value
	P.defaultFarclip = 600
	wow.eq(kill(250, true), "600") -- lowered by the Farclip plugin
	wow.eq(kill(400, true), "400") -- changed by the player since
	off()
end)

-- Thaddius ---------------------------------------------------------------------------

local thad = on("Thaddius")
local POS, NEG = "Interface\\Icons\\Spell_ChargePositive", "Interface\\Icons\\Spell_ChargeNegative"
local auras = {}
UnitDebuff = function(u, i) if string.lower(u) == "player" and auras[i] then return auras[i][1], auras[i][2] or 1 end end
local function charge(tex, stacks) auras = tex and { { "other" }, { tex, stacks } } or { { "other" } } end
local said -- the alerts: { time since the start, text }
thad.Message = function(_, t) if string.find(t, "itive") or string.find(t, "egative") then table.insert(said, { GetTime(), t }) end end
thad.OnYou = thad.Message -- (in large letters: Plugins/OnYou.lua)
local function cast() thad:BigWigs_RecvSync("ThaddiusPolarityShiftCast" .. thad.revision) end
local function yell() thad:BigWigs_RecvSync("ThaddiusPolarity" .. thad.revision) end
local function aura() thad:UNIT_AURA("player"); thad:PLAYER_AURAS_CHANGED() end
local function noisy(t) for i = 1, t * 10 do wow.advance(0.1); aura() end end -- auras change all the time
local function begin() thad:Disengage(); charge(nil); thad.engaged = false; thad:Engage(); wow.advance(60); said = {}; syncs = {} end
local function texts() local t = {}; for _, s in ipairs(said) do table.insert(t, s[2]) end; return table.concat(t, " / ") end
local FIRSTPOS = "You are Positive - take your side!"
local TOPOS, TONEG, STAYPOS, STAYNEG = "You changed to a Positive Charge!", "You changed to a Negative Charge!",
	"You stayed Positive, don't move!", "You stayed Negative, don't move!"

-- `late`: seconds between the yell and the player's new charge; `early`: the yell comes at
-- the start of the cast; `quiet`: no aura event but the one of the new charge
local function shift(new, stacks, opt)
	opt = opt or {}
	cast(); if opt.early then yell() end
	if opt.quiet then wow.advance(3) else noisy(3) end
	if not opt.early then yell() end
	if opt.late then noisy(opt.late) end
	charge(new, stacks); local t = GetTime(); aura()
	if opt.quiet then wow.advance(24) else noisy(24) end
	return t
end
for label, opt in pairs({ ["auras change all the time"] = {}, ["no other aura"] = { quiet = true },
	["charge 0.5 s after the yell"] = { late = 0.5 }, ["yell at the start of the cast"] = { early = true } }) do
	local opt = opt
	wow.test("Thaddius: every change and stay told once, " .. label, function()
		begin()
		shift(POS, 1, opt); wow.eq(texts(), FIRSTPOS); said = {}
		local t = shift(NEG, 1, opt); wow.eq(texts(), TONEG); wow.eq(said[1][1], t, "at once"); said = {}
		t = shift(NEG, 1, opt); wow.eq(texts(), STAYNEG); wow.ok(said[1][1] - t <= 1.2, "stay within 1.2 s"); said = {}
		t = shift(POS, 3, opt); wow.eq(texts(), TOPOS); wow.eq(said[1][1], t, "at once, stacks or not"); said = {}
		shift(POS, 4, opt); wow.eq(texts(), STAYPOS)
		wow.eq(got(syncs, "ThaddiusCheckAuras"), 0, "nothing sent to the raid")
	end)
end
wow.test("Thaddius: the old and the new charge seen together", function()
	begin(); shift(POS); said = {}
	cast(); noisy(3); yell(); auras = { { NEG }, { POS } }; aura(); wow.eq(texts(), TONEG)
	charge(NEG); noisy(10); wow.eq(texts(), TONEG)
end)
wow.test("Thaddius: a change is told with the polarity timers option off", function()
	thad.db.profile.polarity = false
	begin(); shift(POS); shift(NEG); shift(NEG)
	thad.db.profile.polarity = true
	wow.eq(texts(), FIRSTPOS .. " / " .. TONEG .. " / " .. STAYNEG)
end)
wow.test("Thaddius: a charge left from a wipe is not announced at the next pull", function()
	begin(); shift(POS); thad:Disengage(); thad:Engage(); said = {}
	noisy(10); wow.eq(texts(), "")
	thad:Disengage(); BigWigs:DisableModule("Thaddius")
end)

-- C'Thun's map -------------------------------------------------------------------------

wow.test("C'Thun's map: 10 updates a second, textures only when they change", function()
	local m = on("C'Thun")
	GetPlayerMapPosition = function() return 0.33, 0.4 end
	MouseIsOver = function() return nil end
	local chain = false
	BigWigsProximity.PlayerCanChain = function() return chain end
	m:SetupMap(); BigWigsCThunMap:Show()
	local dots, tex, size = 0, 0, 0
	for i = 1, 40 do
		local u = getglobal("CthunMapUnit" .. i)
		local p, w, s = u.SetPoint, u.SetWidth, u.texture.SetTexture
		u.SetPoint = function(self, a, b, c, d, e) dots = dots + 1; return p(self, a, b, c, d, e) end
		u.SetWidth = function(self, v) size = size + 1; return w(self, v) end
		u.texture.SetTexture = function(self, v) tex = tex + 1; return s(self, v) end
	end
	local update = BigWigsCThunMap:GetScript("OnUpdate")
	local function run(seconds, fps)
		dots, tex, size = 0, 0, 0
		for i = 1, seconds * fps do this, arg1 = BigWigsCThunMap, 1 / fps; update() end
	end
	run(1, 5)
	run(10, 64)
	wow.ok(dots >= 40 * 90 and dots <= 40 * 101, "dots moved " .. dots .. " times")
	wow.eq(tex, 0); wow.eq(size, 0)
	chain = true; run(1, 64); wow.eq(tex, 1)
	roster[1], roster[2] = roster[2], roster[1] -- the player moves to another raid slot
	run(1, 64); wow.eq(tex, 2); wow.eq(size, 2)
	roster[1], roster[2] = roster[2], roster[1]
	-- shown again: up to date at once
	BigWigsCThunMap:Hide(); run(1, 64); BigWigsCThunMap:Show(); dots = 0
	this, arg1 = BigWigsCThunMap, 0.01; update(); wow.eq(dots, 40)
	off("C'Thun")
end)
