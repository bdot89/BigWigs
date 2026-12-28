-- From the addon folder: wowtest . Raids/KarazhanUpper Raids/TMH tools/tests/test_stale_alerts.lua
-- Alerts that came after what they announce was over, or never (2.0.70): Keeper Gnarlmoon's owls,
-- Karrsh's roar, Mephistroth's Doom mark, Incantagos' ley-beam.

wow.advance(6)
local group = { "Leader", "Alice", "Bob" }
UnitName = function(u)
	u = string.lower(u or "")
	if u == "player" then return "Leader" end
	local _, _, n = string.find(u, "^raid(%d+)$")
	return n and group[tonumber(n)] or nil
end
UnitExists = function(u) if UnitName(u) then return 1 end end
UnitAffectingCombat = function() return 1 end
UnitIsDeadOrGhost = function() end
GetRaidRosterInfo = function(i) return group[i], 0, 1, 60, "Warrior", "WARRIOR", "" end
GetNumRaidMembers = function() return 3 end
IsRaidLeader = function() return 1 end
local zone = ""
GetRealZoneText = function() return zone end
SendChatMessage = function() end
BigWigs:ToggleActive(true)

local shown = {}
local realMessage = BigWigsMessages.BigWigs_Message
BigWigsMessages.BigWigs_Message = function(self, text, a, b, c, d)
	table.insert(shown, tostring(text))
	return realMessage(self, text, a, b, c, d)
end
local function saw(text)
	for _, t in ipairs(shown) do if string.find(t, text, 1, true) then return true end end
	return false
end
local function start(name, where)
	zone = where
	wow.advance(30)
	local m = BigWigs:GetModule(name)
	for _, k in ipairs(m.toggleoptions) do if type(k) == "string" then m.db.profile[k] = true end end
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule(name) end
	BigWigs:EnableModule(name)
	m:Engage()
	shown = {}
	return m, AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
end

wow.test("Keeper Gnarlmoon: no enrage announced once the owls are gone", function()
	local m, L = start("Keeper Gnarlmoon", "Tower of Karazhan")
	m:OwlPhaseStart()
	wow.advance(6)
	m:OwlPhaseEnd()
	wow.advance(80)
	wow.ok(saw(L["msg_owlPhaseEnd"]), "end of the phase told")
	wow.ok(not saw(L["msg_owlEnrage"]), "no 'will enrage'")
	wow.ok(not saw(L["msg_owlsEnraged"]), "no 'enraged'")
end)

wow.test("Keeper Gnarlmoon: the enrage is announced while the owls live", function()
	local m, L = start("Keeper Gnarlmoon", "Tower of Karazhan")
	m:OwlPhaseStart()
	wow.advance(80)
	wow.ok(saw(L["msg_owlEnrage"]), "will enrage")
	wow.ok(saw(L["msg_owlsEnraged"]), "enraged")
end)

wow.test("Keeper Gnarlmoon: no Lunar Shift bar in the owl phase", function()
	local m, L = start("Keeper Gnarlmoon", "Tower of Karazhan")
	m:LunarShift()
	wow.advance(1)
	m:OwlPhaseStart()
	wow.advance(6)
	wow.ok(not BigWigsBars:GetBarStatus(m, L["bar_lunarShiftCD"]), "no bar")
end)

wow.test("Karrsh: no roar announced once the spear is gone", function()
	local m, L = start("Karrsh the Sentinel", "Timbermaw Hold")
	m:StartRoarBar()
	wow.advance(2)
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", L["trigger_spearFade"])
	wow.advance(15)
	wow.ok(not saw(L["msg_roarSoon"]), "no message")
	m:StartRoarBar()
	wow.advance(15)
	wow.ok(saw(L["msg_roarSoon"]), "still told with the spear")
end)

wow.test("Mephistroth: the mark of Doom goes with it", function()
	local m = start("Mephistroth", "Tower of Karazhan")
	local log = {}
	m.SetRaidTargetForPlayer = function(_, player) table.insert(log, "+" .. player) end
	m.RestorePreviousRaidTargetForPlayer = function(_, player) table.insert(log, "-" .. player) end
	m.db.profile.shacklesdebuff = false
	wow.fire("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Alice is afflicted by Doom of Outland (1).")
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Doom of Outland fades from Alice.")
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Doom of Outland (1).")
	wow.fire("CHAT_MSG_SPELL_AURA_GONE_SELF", "Doom of Outland fades from you.")
	wow.eq(table.concat(log, " "), "+Alice -Alice +Leader -Leader")
	m.db.profile.shacklesdebuff = true
	m.SetRaidTargetForPlayer, m.RestorePreviousRaidTargetForPlayer = nil, nil
end)

wow.test("Incantagos: the ley-beam is told, and its option turns all of it off", function()
	local m, L = start("Ley-Watcher Incantagos", "Tower of Karazhan")
	local signs = 0
	m.WarningSign = function() signs = signs + 1 end
	wow.fire("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Alice is afflicted by Guided Ley-Beam.")
	wow.advance(1)
	wow.ok(saw(string.format(L["msg_leyBeam"], "Alice")), "beam on Alice")
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Guided Ley-Beam.")
	wow.eq(signs, 1)
	m.db.profile.beam = false
	wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Guided Ley-Beam.")
	wow.eq(signs, 1)
	m.db.profile.beam = true
	m.WarningSign = nil
end)
