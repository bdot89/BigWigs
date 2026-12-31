-- From the addon folder: wowtest . Raids/MC tools/tests/test_ragnaros_tanks.lua
-- Ragnaros' tanks: who is hit is read from every sentence of the client, a false name sent by an older
-- version (before 2.0.100) changes nothing, and only "YOU are tanking" has a sound.

wow.advance(20)

local me = UnitName("player")
local OLD = "RagnarosNewTank30082"
local PET = "Barlou (Someone)" -- a pet of another player's

local messages, sounds, syncs, marks = {}, {}, {}, {}
local listener = {}
AceLibrary("AceEvent-2.0"):embed(listener)
listener:RegisterEvent("BigWigs_Sound", function(s) table.insert(sounds, tostring(s)) end)
listener:RegisterEvent("BigWigs_Message", function(text, _, _, s, others)
	if others then return end
	table.insert(messages, text)
	if s ~= false then table.insert(sounds, tostring(s)) end
end)

local function start()
	BigWigs:EnableModule("Ragnaros")
	local m = BigWigs:GetModule("Ragnaros")
	m.db.profile.abilitySettings = nil
	m.db.profile.tankalert, m.db.profile.tankmark = true, true
	m.db.profile.tankwrathhit, m.db.profile.tankwrathresist = true, true
	m:Engage()
	m.Sync = function(self, sync) table.insert(syncs, sync) end
	m.SetRaidTargetForPlayer = function(self, name) table.insert(marks, name) end
	m.RestorePreviousRaidTargetForPlayer = function() end
	messages, sounds, syncs, marks = {}, {}, {}, {}
	return m
end
local function stop(m)
	m.Sync, m.SetRaidTargetForPlayer, m.RestorePreviousRaidTargetForPlayer = nil, nil, nil
	BigWigs:DisableModule("Ragnaros")
end
local function newTanks()
	local t = {}
	for _, s in ipairs(syncs) do
		local _, _, name = string.find(s, "^RagnarosNewTank%d+ (.+)$")
		if name then table.insert(t, name) end
	end
	return table.concat(t, ",")
end
local function clear() messages, sounds, syncs, marks = {}, {}, {}, {} end

local AVOIDED = { "DODGE", "PARRY", "BLOCK", "DEFLECT", "EVADE", "ABSORB", "RESIST", "IMMUNE" }

if GetLocale() == "enUS" then
	wow.test("the name in each sentence of an avoided swing", function()
		local m = start()
		for _, kind in ipairs(AVOIDED) do
			for _, name in ipairs({ "Alice", PET }) do
				clear()
				wow.fire("CHAT_MSG_COMBAT_CREATURE_VS_CREATURE_MISSES", string.format(getglobal("VS" .. kind .. "OTHEROTHER"), "Ragnaros", name))
				wow.eq(newTanks(), name, kind)
			end
			clear()
			wow.fire("CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES", string.format(getglobal("VS" .. kind .. "OTHERSELF"), "Ragnaros"))
			wow.eq(newTanks(), me, kind .. " you")
		end
		stop(m)
	end)

	wow.test("the name in the hits and misses", function()
		local m = start()
		for _, name in ipairs({ "Alice", PET }) do
			for _, line in ipairs({
				string.format(COMBATHITOTHEROTHER, "Ragnaros", name, 862),
				string.format(COMBATHITCRITOTHEROTHER, "Ragnaros", name, 862),
				string.format(COMBATHITOTHEROTHER, "Ragnaros", name, 862) .. " (605 absorbed)",
				string.format(MISSEDOTHEROTHER, "Ragnaros", name),
			}) do
				clear()
				wow.fire("CHAT_MSG_COMBAT_CREATURE_VS_PARTY_HITS", line)
				wow.eq(newTanks(), name, line)
			end
		end
		clear()
		wow.fire("CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", string.format(COMBATHITOTHERSELF, "Ragnaros", 862))
		wow.fire("CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES", string.format(MISSEDOTHERSELF, "Ragnaros"))
		wow.eq(newTanks(), me .. "," .. me)
		stop(m)
	end)

	wow.test("a swing absorbed by the known tank is not a new tank, and Wrath still finds it", function()
		local m = start()
		m:BigWigs_RecvSync(OLD, "Alice")
		clear()
		wow.fire("CHAT_MSG_COMBAT_CREATURE_VS_CREATURE_MISSES", string.format(VSABSORBOTHEROTHER, "Ragnaros", "Alice"))
		wow.eq(newTanks(), "")
		wow.fire("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Ragnaros's Wrath of Ragnaros was resisted by Alice.")
		wow.ok(string.find(table.concat(syncs, ","), "RagnarosTankWrathResist%d+ Alice"))
		stop(m)
	end)
end

wow.test("a false name sent by an older version: no alert, the same tank", function()
	local m = start()
	m:BigWigs_RecvSync(OLD, "Alice")
	wow.eq(table.concat(messages, ","), "Alice is tanking")
	for _, name in ipairs({ "Alice absorbs all the", "Alice resists all the", "You absorb all the", "You resist all the", PET .. " absorbs all the" }) do
		clear()
		m:BigWigs_RecvSync(OLD, name)
		m:BigWigs_RecvSync("RagnarosNewTank", name)
		m:BigWigs_RecvSync(OLD, "Alice") -- the real name comes back
		wow.eq(table.concat(messages, ","), "", name)
		wow.eq(table.concat(sounds, ","), "", name)
		wow.eq(table.concat(marks, ","), "", name)
	end
	m:BigWigs_RecvSync("RagnarosTankWrathHit30082", "Alice") -- still the known tank
	wow.eq(table.concat(messages, ","), "Knockback on Tank! Alice is flying.")
	wow.eq(table.concat(sounds, ","), "Beware")
	stop(m)
end)

wow.test("a false name as his first swing: he is pulled all the same", function()
	local m = start()
	local pulled, usual = 0, m.Pulled
	m.Pulled = function() pulled = pulled + 1 end
	m:BigWigs_RecvSync(OLD, "Alice absorbs all the")
	m.Pulled = usual
	wow.eq(pulled, 1)
	wow.eq(table.concat(messages, ","), "")
	stop(m)
end)

wow.test("someone else tanks: the message and the mark, no sound", function()
	local m = start()
	for _, name in ipairs({ "Alice", "Bob", PET }) do
		clear()
		m:BigWigs_RecvSync(OLD, name)
		wow.eq(table.concat(messages, ","), name .. " is tanking")
		wow.eq(table.concat(sounds, ","), "")
		wow.eq(table.concat(marks, ","), name)
	end
	stop(m)
end)

wow.test("the player tanks: the sound stays, with fire resistance or without", function()
	local m, resist = start(), UnitResistance
	for _, fr in ipairs({ 0, 315 }) do
		UnitResistance = function() return fr, fr end
		m:BigWigs_RecvSync(OLD, "Alice")
		clear()
		m:BigWigs_RecvSync(OLD, me)
		wow.eq(table.getn(sounds), 1, fr .. " fire resistance")
	end
	UnitResistance = resist
	stop(m)
end)

wow.test("a sound the player chose is heard for someone else too", function()
	local m = start()
	BigWigs:SetAbilitySetting(m, "tankalert", "sound", "Info")
	m:BigWigs_RecvSync(OLD, "Alice")
	wow.eq(table.concat(sounds, ","), "Info")
	-- the message off: the sound alone
	BigWigs:SetAbilitySetting(m, "tankalert", "message", false)
	wow.advance(1)
	clear()
	m:BigWigs_RecvSync(OLD, "Bob")
	wow.eq(table.concat(messages, ","), "")
	wow.eq(table.concat(sounds, ","), "Info")
	-- only when it is on me
	BigWigs:SetAbilitySetting(m, "tankalert", "message", true)
	BigWigs:SetAbilitySetting(m, "tankalert", "me", true)
	wow.advance(1)
	clear()
	m:BigWigs_RecvSync(OLD, "Alice")
	wow.eq(table.concat(messages, ",") .. table.concat(sounds, ","), "")
	-- no sound at all
	BigWigs:SetAbilitySetting(m, "tankalert", "me", false)
	BigWigs:SetAbilitySetting(m, "tankalert", "sound", false)
	wow.advance(1)
	clear()
	m:BigWigs_RecvSync(OLD, "Bob")
	wow.eq(table.concat(messages, ","), "Bob is tanking")
	wow.eq(table.concat(sounds, ","), "")
	stop(m)
end)

wow.done()
