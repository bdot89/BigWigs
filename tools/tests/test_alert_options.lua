-- From the addon folder: wowtest . Raids/Naxxramas Raids/MC Raids/BWL Raids/ZG Raids/UBRS Raids/AQ20 Raids/AQ40 Raids/KarazhanUpper tools/tests/test_alert_options.lua
-- Each alert obeys its own option, and only this one (2.0.70).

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
UnitClass = function() return "Hunter", "HUNTER" end
-- (what this class learns: Roles.lua reads the spellbook)
table.insert(wow.spellTabs, { name = "Class", spells = { { name = "Tranquilizing Shot" } } })
GetRaidRosterInfo = function(i) return group[i], 0, 1, 60, "Hunter", "HUNTER", "" end
GetNumRaidMembers = function() return 3 end
IsRaidLeader = function() return 1 end
SendChatMessage = function() end
BigWigs:ToggleActive(true)

local CALLS = { "Bar", "DelayedBar", "IntervalBar", "DelayedIntervalBar", "RemoveBar", "Message", "WarningSign", "DebuffSign",
	"Sound", "DrawArea", "RemoveArea", "SetRaidTargetForPlayer", "Sync", "PlayerDebuff" }
local seen
local function saw(call, what)
	for _, c in ipairs(seen) do
		if c[1] == call and (not what or string.find(c[2], what, 1, true)) then return true end
	end
	return false
end

-- a module on, with only these options off; its alerts are written down instead of shown
local function with(name, off)
	wow.advance(30)
	local m = BigWigs:GetModule(name)
	for _, k in ipairs(m.toggleoptions) do if type(k) == "string" then m.db.profile[k] = true end end
	for _, k in ipairs(off) do m:SetOption(k, false) end -- (by hand: you lead the raid here)
	if not BigWigs:IsModuleActive(m) then BigWigs:EnableModule(name) end
	seen = {}
	for _, call in ipairs(CALLS) do
		local call = call
		m[call] = function(_, a, b, c)
			local text = tostring(a)
			if type(a) == "number" then text = tostring(b) end -- (a delay first)
			if call == "DelayedIntervalBar" or call == "DelayedBar" then text = tostring(b) end
			table.insert(seen, { call, text })
			return true
		end
	end
	m.OnYou = function(self, you, other) return self:Message(other or you) end -- (in large letters: Plugins/OnYou.lua)
	return m, AceLibrary("AceLocale-2.2"):new("BigWigs" .. name)
end

local function syncOf(m, part)
	-- the sync names carry the revision: BigWigs_RecvSync is given the full one
	return part .. m.revision
end

wow.test("Loatheb: Corrupted Mind and Remove Curse follow their options", function()
	local m, L = with("Loatheb", { "corruptedmind", "curse" }); m:OnEngage()
	wow.ok(saw("Bar", L["doomtimerbar"]), "doom shown")
	wow.ok(not saw("Bar", "Corrupted Mind"), "no Corrupted Mind")
	wow.ok(not saw("Bar", L["cursebar"]), "no Remove Curse")
	m, L = with("Loatheb", { "doom" }); m:OnEngage()
	wow.ok(saw("Bar", "Corrupted Mind") and saw("Bar", L["cursebar"]), "both without doom")
	m:OnDisengage()
end)

wow.test("Gothik: Teleport follows 'room'", function()
	local m, L = with("Gothik the Harvester", { "room" }); m:CHAT_MSG_MONSTER_YELL(L["trigger_inRoom"])
	wow.ok(saw("Sync"), "the raid is still told")
	wow.ok(not saw("Bar"), "no bar")
	m, L = with("Gothik the Harvester", {}); m:CHAT_MSG_MONSTER_YELL(L["trigger_inRoom"])
	wow.ok(saw("Bar", L["teleporttext"]), "bar")
end)

wow.test("Kel'Thuzad: the Frost Blast frame follows its option", function()
	local added = 0
	local real = BigWigsFrostBlast.AddFrostBlastTarget
	BigWigsFrostBlast.AddFrostBlastTarget = function() added = added + 1 end
	local m = with("Kel'Thuzad", { "frostblastframe" })
	m:FrostBlast("Alice")
	wow.eq(added, 0, "off")
	m = with("Kel'Thuzad", { "frostblast" })
	m:FrostBlast("Alice")
	wow.eq(added, 1, "on")
	wow.ok(not saw("Sync"), "no yell sent again with the bars off")
	BigWigsFrostBlast.AddFrostBlastTarget = real
end)

wow.test("Baron Geddon: circles and mark without the warnings", function()
	local m, L = with("Baron Geddon", { "bomb", "inferno" })
	m:BigWigs_RecvSync(syncOf(m, "GeddonBomb"), "Alice", "Bob")
	wow.ok(saw("DrawArea", "bombAlice"), "circle of the bomb")
	wow.ok(saw("SetRaidTargetForPlayer", "Alice"), "mark")
	wow.ok(not saw("Bar") and not saw("Message") and not saw("IntervalBar"), "no warning")
	m:BigWigs_RecvSync(syncOf(m, "GeddonInferno"), "", "Bob")
	wow.ok(saw("DrawArea", "inferno"), "circle of Inferno")
	wow.ok(not saw("Bar"), "no bar")
	m:BigWigs_RecvSync(syncOf(m, "GeddonInfernoFade"), "", "Bob")
	wow.ok(saw("RemoveArea", "inferno"), "and gone")
	m = with("Baron Geddon", {})
	m:BigWigs_RecvSync(syncOf(m, "GeddonBomb"), "Alice", "Bob")
	m:BigWigs_RecvSync(syncOf(m, "GeddonInferno"), "", "Bob")
	wow.ok(saw("DrawArea", "bombAlice") and saw("DrawArea", "inferno") and saw("SetRaidTargetForPlayer", "Alice"), "all of them")
	wow.ok(saw("Message", "Alice") and saw("Bar", L["bar_infernoChannel"]), "with the warnings")
end)

wow.test("Thaurissan: the rune on you follows its own option", function()
	local m, L = with("Sorcerer-Thane Thaurissan", { "runeofdetonation" })
	m:Event("You are afflicted by Rune of Detonation.")
	wow.ok(not saw("Message") and not saw("DebuffSign"), "off")
	m = with("Sorcerer-Thane Thaurissan", { "runeofcombustion" })
	m:Event("You are afflicted by Rune of Detonation.")
	wow.ok(saw("Message", L["msg_detonation"]) and saw("DebuffSign"), "on")
end)

wow.test("Defender and Guardian: STOP KILLING YOURSELF follows 'reflect'", function()
	for _, b in ipairs({ "Anubisath Defender", "Anubisath Guardian" }) do
		local m, L = with(b, { "reflect" }); m:Event("Your Fireball is reflected back by " .. b .. ".")
		wow.ok(not saw("Message"), b .. " off")
		m = with(b, {}); m:Event("Your Fireball is reflected back by " .. b .. ".")
		wow.ok(saw("Message", L["msg_selfReflect"]), b .. " on")
	end
end)

wow.test("Jeklik: the bars of phase 1 end with it, 'phase' off too", function()
	local m, L = with("High Priestess Jeklik", { "phase" }); m:Phase()
	wow.ok(saw("RemoveBar", L["bar_fearCd"]) and saw("RemoveBar", L["bar_swam"]), "bars gone")
	wow.ok(not saw("Message"), "nothing told")
end)

wow.test("Mandokir: Whirlwind circles without the warning", function()
	local m, L = with("Bloodlord Mandokir", { "whirlwind" })
	m:BigWigs_RecvSync(syncOf(m, "MandokirWWStart"), "", "Bob")
	wow.ok(saw("DrawArea", "whirlwind"), "circle")
	wow.ok(not saw("Bar"), "no bar")
end)

wow.test("Rend: Flamebreath and the waves each follow their option", function()
	local m, L = with("Warchief Rend Blackhand", { "waves" })
	m:CHAT_MSG_MONSTER_YELL(L["trigger_bossNext"])
	local sync = seen[1][2]
	m:BigWigs_RecvSync(sync, "", "Bob")
	wow.ok(saw("DelayedBar", L["bar_flamebreathCd"]) and not saw("Bar"), "Flamebreath only")
	m = with("Warchief Rend Blackhand", { "flamebreath" })
	m:BigWigs_RecvSync(sync, "", "Bob")
	wow.ok(saw("Bar", L["bar_beforeWaveBoss"]) and not saw("DelayedBar"), "waves only")
end)

wow.test("Chromaggus: TRANQ NOW without the frenzy warning", function()
	local m, L = with("Chromaggus", { "frenzy" })
	m:BigWigs_RecvSync(syncOf(m, "ChromaggusFrenzyStart"), "", "Bob")
	wow.ok(saw("WarningSign"), "sign")
	wow.ok(not saw("Message", L["msg_frenzy"]) and not saw("Bar", L["bar_frenzyDur"]), "no frenzy message or bar")
	m:BigWigs_RecvSync(syncOf(m, "ChromaggusFrenzyStop"), "", "Bob")
	m = with("Chromaggus", {})
	m:BigWigs_RecvSync(syncOf(m, "ChromaggusFrenzyStart"), "", "Bob")
	wow.ok(saw("WarningSign") and saw("Message", L["msg_frenzy"]) and saw("Bar", L["bar_frenzyDur"]), "both")
end)

wow.test("Chess, Rupturan: the mark without the alert", function()
	local m, L = with("King", { "subservience" }); m:Subservience("Alice")
	wow.ok(saw("SetRaidTargetForPlayer", "Alice") and not saw("Message"), "Subservience")
	m, L = with("Rupturan the Broken", { "dirtmound" })
	m:DirtMoundSpawn("Alice")
	wow.ok(saw("SetRaidTargetForPlayer", "Alice") and not saw("Message"), "mound")
end)
