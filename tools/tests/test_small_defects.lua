-- From the addon folder: wowtest . Raids/ZG Raids/MC Raids/Naxxramas Raids/KarazhanUpper Raids/Onyxia tools/tests/test_small_defects.lua
-- The small defects of 2.0.70, plugins then bosses, one test each.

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
local class = "Warrior"
UnitClass = function() return class, string.upper(class) end
-- (what this class learns: Roles.lua reads the spellbook)
table.insert(wow.spellTabs, { name = "Class", spells = { { name = "Remove Lesser Curse" }, { name = "Dispel Magic" } } })
local zone = ""
GetRealZoneText = function() return zone end
GetZoneText = GetRealZoneText
SendChatMessage = function() end
BigWigs:ToggleActive(true)
local ME = "Leader"

-- calls of method `name` of `object` while `run` runs: a list of argument tables
local function calls(object, name, run)
	local list, real = {}, object[name]
	object[name] = function(self, a, b, c, d, e) table.insert(list, { a, b, c, d, e }) end
	run()
	object[name] = real
	return list
end

local function start(name, where)
	zone = where
	wow.advance(30)
	local m = BigWigs:GetModule(name)
	for _, k in ipairs(m.toggleoptions) do if type(k) == "string" then m.db.profile[k] = true end end
	if not BigWigs:IsModuleActive(m) then BigWigs:EnableModule(m:ToString()) end
	m:Engage()
	return m
end

wow.test("Warning sign: size and transparency can be set before the first sign", function()
	local args = BigWigsWarningSign.consoleOptions.args
	BigWigsWarningSign.frames = {} -- as when the game starts
	args.scale.set(1.5)
	args.alpha.set(0.5)
	wow.eq(BigWigsWarningSign.db.profile.scale, 1.5)
	args.reset.func()
	wow.eq(BigWigsWarningSign.db.profile.alpha, 0.8)
end)

wow.test("Tranq: the bar of a failed shot turns red", function()
	BigWigsTranq.db.profile.bars = true
	BigWigsTranq:BigWigs_TranqFired("Bob")
	local id = "BigWigsBar " .. string.format(AceLibrary("AceLocale-2.2"):new("BigWigsTranq")["Tranq - %s"], "Bob")
	local bar = AceLibrary("CandyBar-2.2").var.handlers[id]
	wow.ok(bar, "bar")
	BigWigsTranq:BigWigs_TranqFail("Bob")
	wow.eq(bar.color[1] .. "," .. bar.color[2] .. "," .. bar.color[3], "1,0,0")
end)

wow.test("Spell Requests: Forbearance is seen in any slot", function()
	for slot = 1, 3 do
		UnitDebuff = function(u, i)
			if i == slot then return "Interface\\Icons\\Spell_Holy_RemoveCurse" end
			if i < slot then return "Interface\\Icons\\Other" end
		end
		wow.ok(BigWigsSpellRequests:HasForbearance(), "slot " .. slot)
	end
	UnitDebuff = function() end
	wow.ok(not BigWigsSpellRequests:HasForbearance(), "none")
end)

wow.test("Spell Requests: unticked stays off after a /reload", function()
	local s = BigWigsSpellRequests
	local set = s.consoleOptions.args.enable.set
	set(false)
	s:OnEnable() -- what the /reload does
	wow.ok(not s:IsEventRegistered("BigWigs_RecvSync"), "off")
	set(true)
	wow.ok(s:IsEventRegistered("BigWigs_RecvSync"), "back on")
end)

wow.test("Spell Requests: an answer counts even with the requests of this spell hidden", function()
	local s = BigWigsSpellRequests
	s.db.profile.bop = false
	local sent
	local realSync = s.Sync
	s.Sync = function(self, text) sent = text end
	s:SendRequestCooldown("bop", ME)
	s:SendCooldownResponse("bop", ME, "Bob", 0)
	s.Sync = realSync
	local _, _, token, data = string.find(sent, "^(%S+)%s*(.*)$")
	local said = calls(s, "Message", function()
		s:BigWigs_RecvSync(token, data)
		wow.advance(3)
	end)
	wow.eq(table.getn(said), 1, "only the answer")
	wow.ok(string.find(said[1][1], "Bob", 1, true), said[1][1])
	s.db.profile.bop = true
end)

wow.test("string.split is not BigWigs' own any more", function()
	wow.ok(not string.split or type(string.split("a,b", ",")) ~= "table", "not the table version")
end)

wow.test("Proximity: closing the window stops the search of a debuff too", function()
	local p = BigWigsProximity
	p.db.profile.disabled = false
	p:StartDebuffTrack(nil, "Interface\\Icons\\X", "Title")
	wow.ok(p:IsEventScheduled("bwdebuffupdate"), "running")
	wow.ok(debuffActive == nil, "no global left")
	p:CloseProximity()
	wow.ok(not p:IsEventScheduled("bwdebuffupdate"), "stopped")
end)

wow.test("Colours: Reset registers the colours again", function()
	local n = table.getn(calls(BigWigsColors, "RegHex", function() BigWigsColors:ResetDB() end))
	wow.eq(n, 1)
end)

wow.test("Farclip: given back on leaving even when the raid value was changed inside", function()
	local f = BigWigsFarclip
	local cvar = { farclip = "777", spellEffectLevel = "2" }
	local realGet, realSet = GetCVar, SetCVar
	GetCVar = function(k) return cvar[k] or realGet(k) end
	SetCVar = function(k, v) cvar[k] = tostring(v) end
	f.db.profile.naxx, f.db.profile.lowFarClip = true, 200
	zone = "Naxxramas"
	f:ZONE_CHANGED_NEW_AREA()
	wow.eq(cvar.farclip, "200", "lowered")
	f.consoleOptions.args.raidfarclip.set(300)
	wow.eq(cvar.farclip, "300", "applied at once")
	zone = "Stormwind City"
	f:ZONE_CHANGED_NEW_AREA()
	wow.eq(cvar.farclip, "777", "given back")
	f.consoleOptions.args.raidfarclip.set(250)
	wow.eq(cvar.farclip, "777", "outside: untouched")
	GetCVar, SetCVar = realGet, realSet
end)

wow.test("Kel'Thuzad: the first shackle of a new try is not 'broken'", function()
	local m = start("Kel'Thuzad", "Naxxramas")
	local L = AceLibrary("AceLocale-2.2"):new("BigWigsKel'Thuzad")
	local function shackle() m:Event(string.gsub(string.gsub(L["trigger_shackle"], "%(%.%+%)", "Foe"), "%%", "")) end
	local realSync = m.Sync
	m.Sync = function(self, text)
		local _, _, n = string.find(text, " (%-?%d+)$")
		if n then self:Shackle(n) end
	end
	shackle(); shackle()
	m:OnEngage()
	local said = calls(m, "Sound", shackle)
	wow.eq(said[1] and said[1][1], "ShackleOne")
	m.Sync = realSync
end)

wow.test("Thaddius: the position reminder comes once, the tank tracking stops with the fight", function()
	local m = start("Thaddius", "Naxxramas")
	wow.ok(BigWigsThreat.tankNotify, "tracking")
	m:Phase2()
	local said = calls(m, "Message", function() m:ThreeSec() end)
	wow.eq(table.getn(said), 1)
	m.db.profile.phase = false
	said = calls(m, "Message", function() m:ThreeSec() end)
	wow.eq(table.getn(said), 1, "with 'phase' off too")
	m:Disengage()
	wow.ok(not BigWigsThreat.tankNotify, "stopped")
end)

wow.test("Kazzak: the sign stays when someone else dies", function()
	class = "Mage"
	local m = start("Lord Kazzak", "Blasted Lands")
	m:MarkOfKazzak("Alice")
	local gone = calls(m, "RemoveWarningSign", function() m:RandomDeath("Bob") end)
	wow.eq(table.getn(gone), 0, "Bob died")
	gone = calls(m, "RemoveWarningSign", function() m:MarkOfKazzakFade("Alice") end)
	wow.eq(table.getn(gone), 1, "Alice's mark faded")
	class = "Priest"
	m:TwistedReflection("Alice")
	gone = calls(m, "RemoveWarningSign", function() m:RandomDeath("Bob") end)
	wow.eq(table.getn(gone), 0, "Bob died")
	gone = calls(m, "RemoveWarningSign", function() m:RandomDeath("Alice") end)
	wow.eq(table.getn(gone), 1, "Alice died")
	class = "Warrior"
end)

wow.test("Jin'do: my own curse and hex end under my name", function()
	local m = start("Jin'do the Hexxer", "Zul'Gurub")
	local sent = calls(m, "Sync", function()
		m:Event("Delusions of Jin'do fades from you.")
		m:Event("Hex fades from you.")
	end)
	wow.eq(table.getn(sent), 2)
	for i = 1, 2 do wow.ok(string.find(sent[i][1], " Leader$"), sent[i][1]) end
end)

wow.test("Hazza'rah: a new wave starts the count again", function()
	local m = start("Hazza'rah", "Zul'Gurub")
	m:AddsSpawn(); m:OneAddDead(); m:OneAddDead()
	m:AddsSpawn()
	local sent = calls(m, "Sync", function() m:OneAddDead(); m:OneAddDead() end)
	wow.eq(table.getn(sent), 0, "two of the new wave")
	sent = calls(m, "Sync", function() m:OneAddDead() end)
	wow.eq(table.getn(sent), 1, "all three")
end)

wow.test("Sulfuron and Anomalus: my own debuffs are read", function()
	local m = start("Sulfuron Harbinger", "Molten Core")
	local sent = calls(m, "Sync", function()
		m:Event("You are afflicted by Shadow Word: Pain.")
		m:Event("You are afflicted by Immolate.")
	end)
	wow.eq(table.getn(sent), 2, "Sulfuron")
	m = start("Anomalus", "Tower of Karazhan")
	sent = calls(m, "Sync", function()
		m:AfflictionEvent("You are afflicted by Arcane Prison.")
		m:AfflictionEvent("You are afflicted by Manabound Strikes (3).")
		m:AfflictionEvent("You are afflicted by Arcane Dampening.")
	end)
	wow.eq(table.getn(sent), 3, "Anomalus")
	wow.ok(string.find(sent[2][1], " Leader 3$"), sent[2][1])
	sent = calls(m, "Sync", function() m:AfflictionEvent("Bob is afflicted by Manabound Strikes (2).") end)
	wow.ok(string.find(sent[1][1], " Bob 2$"), sent[1][1])
end)

wow.test("Chess fight: my own charm is marked, and my mark given back", function()
	local m
	for name, module in BigWigs:IterateModules() do
		if module.toggleoptions and module.db and string.find(table.concat(module.toggleoptions, " "), "markmindcontrol") then m = name end
	end
	m = start(m, "Tower of Karazhan")
	local set = calls(m, "SetRaidTargetForPlayer", function() m:AfflictionEvent("You are afflicted by Charming Presence.") end)
	wow.eq(set[1] and set[1][1], ME)
	set = calls(m, "RestorePreviousRaidTargetForPlayer", function() m:CHAT_MSG_SPELL_AURA_GONE_SELF("Charming Presence fades from you.") end)
	wow.eq(set[1] and set[1][1], ME)
end)

wow.test("Axelus is listed once, and found under both names", function()
	local n, full = 0, BigWigs:GetModule("Broodcommander Axelus")
	for _, module in BigWigs:IterateModules() do if module == full then n = n + 1 end end
	wow.eq(n, 1)
	wow.ok(BigWigs:HasModule("Axelus") and BigWigs:GetModule("Axelus") == full, "short name")
end)
