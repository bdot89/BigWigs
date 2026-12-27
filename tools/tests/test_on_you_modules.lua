-- From the addon folder: wowtest . Raids/* tools/tests/test_on_you_modules.lua
-- The modules that make the player say something use the "on you" alert (issue #210): on me the large
-- text once and not the usual message; on someone else no large text; turned off, the usual message.

UnitClass = function() return "Mage", "MAGE" end
local you = UnitName("player")
wow.advance(20)
BigWigs:ToggleActive(true)
local BB = AceLibrary("Babble-Boss-2.2")
BigWigs.SendChat = function() end

local messages = {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Message", function(t, _, _, _, others) if not others then table.insert(messages, t) end end)
local P = BigWigsOnYou

local function call(name) return function(m, who) m[name](m, who) end end
-- { module, what puts it on `who`, option(s), only me: nothing to call for someone else }
local CASES = {
	{ "Buru the Gorger", call("Watch") },
	{ "General Rajaxx", call("AttackOrder") },
	{ "Anubisath Guardian", call("Plague") },
	{ "Anubisath Defender", call("Plague") },
	{ "C'Thun", function(m, who)
		local real = UnitName
		UnitName = function(u)
			u = string.lower(u)
			if u == "target" then return "Eye of C'Thun" elseif u == "targettarget" then return who end
			return real(u)
		end
		m:DelayedEyeBeamCheck()
		UnitName = real
	end },
	{ "Blackwing Alchemist", call("AlchemistsFire") },
	{ "Ezzel Darkbrewer", call("Charge") },
	{ "Vaelastrasz the Corrupt", function(m, who) m:AdrenalinePlayerFade(who) m:AdrenalinePlayer(who) end },
	{ "Captain Kromcrush", function(m) m.toldOfHurt = nil m:RetaliationHurt() end, true },
	{ "King", call("VoidZoneAlert") },
	{ "Echo of Medivh", call("CorruptionOfMedivh") },
	{ "Ley-Watcher Incantagos", call("LeyBeamStarted") },
	{ "Rupturan the Broken", call("DirtMoundSpawn") },
	{ "Baron Geddon", call("Bomb") },
	{ "Grobbulus", call("Inject") },
	{ "The Four Horsemen", function(m, who) m.CheckTarget = function() return who end m:DelayedVoidZoneEvent() end },
	{ "Kel'Thuzad", call("Detonate") },
	{ "Sapphiron", call("IceBlock") },
	{ "Broodcommander Axelus", call("ChainsHit") },
	{ "Ostarius", function(m) m:Event("You are afflicted by Conflagration.") end, true },
	{ "Twilight Corrupter", call("CreatureOfNightmare") },
	{ "Timbermaw Trash", call("WitheredDefiling") },
	{ "Bloodlord Mandokir", call("Gaze") },
}

local function run(m, alert, who)
	P:Hide()
	messages = {}
	alert(m, who)
	local said = {}
	for _, row in ipairs(P.shown or {}) do table.insert(said, row.text:GetText()) end
	return table.getn(said), table.concat(said, "; "), table.concat(messages, "; ")
end

for _, case in ipairs(CASES) do
	local name, alert, onlyMe = case[1], case[2], case[3]
	local function setup()
		local m = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
		BigWigs:EnableModule(m:ToString())
		for _, key in ipairs(m.toggleoptions) do
			if type(key) == "string" then m.db.profile[key] = true end
		end
		if m.OnSetup then m:OnSetup() end
		m:CancelAllScheduledEvents()
		return m
	end
	wow.test(name, function()
		P.db.profile.enable = true
		local n, text, usual = run(setup(), alert, you)
		wow.eq(n, 1, "one large text: " .. text)
		wow.ok(not string.find(text, you, 1, true) and string.len(text) > 8, text)
		wow.ok(not string.find(usual, you, 1, true) and not string.find(usual, text, 1, true), "said twice: " .. usual)
		wow.ok(P.flash:IsShown(), "frame")
		wow.advance(12)
		if not onlyMe then
			local m = setup()
			n, text = run(m, alert, "Someone")
			wow.eq(n, 0, "someone else's: " .. text)
			wow.ok(not P.flash:IsShown(), "no frame")
			wow.advance(12)
		end
		P.db.profile.enable = false
		n, text, usual = run(setup(), alert, you)
		wow.eq(n, 0, text)
		wow.ok(usual ~= "", "the usual message is back")
		P.db.profile.enable = true
		wow.advance(12)
	end)
end

-- The second lot: with the real lines of the game where there is one, `who` being me or someone else,
-- and with its option turned off (nothing at all is then said to me).
local function line(mine, other, handler)
	return function(m, who) m[handler or "Event"](m, who == you and mine or other) end
end
-- UnitName and the size of the raid while f runs
local function units(names, f)
	local name, exists, number = UnitName, UnitExists, GetNumRaidMembers
	UnitName = function(u)
		local n = names[string.lower(u)]
		if n ~= nil then return n end
		return name(u)
	end
	GetNumRaidMembers = function() return 1 end
	local ok, err = pcall(f)
	UnitName, UnitExists, GetNumRaidMembers = name, exists, number
	if not ok then error(err) end
end
-- by the message of the raid (the module looks at its option when it gets it); clear: the table of who is known to have it
local function sync(name, clear)
	return function(m, who)
		if clear then m[clear] = {} end
		m:BigWigs_RecvSync(name .. m.revision, who)
	end
end
-- hit by the breath of a dragon that looks at the tank
local function breath(boss)
	return function(m, who)
		units({ raid1target = boss, raid1targettarget = "Tank" }, function() m:BigWigs_RecvSync(boss .. "NoxiousBreath" .. m.revision, who) end)
	end
end
local hitCharmed = function(m, who) -- on someone else: a player who is not charmed
	m:BigWigs_RecvSync(m:ToString() .. "Mc" .. m.revision, who == you and "Charmed" or "Other")
	wow.advance(4)
	messages = {}
	m:McDamage("You hit Charmed for 100.")
end
local function afflicted(spell, other) return line("You are afflicted by " .. spell .. ".", "Someone is afflicted by " .. (other or spell) .. ".") end

local SECOND = {
	{ "General Rajaxx", "lightningcloud", afflicted("Lightning Cloud") },
	{ "Anubisath Guardian", "reflect", line("Your Fireball is reflected back by Anubisath Guardian.", "Someone's Fireball is reflected back by Anubisath Guardian.") },
	{ "Hive'Zara Soldier", "retaliationhityou", line("Hive'Zara Soldier's Retaliation hits you for 500.", "Hive'Zara Soldier's Retaliation hits Someone for 500.") },
	{ "The Bug Family", "vapors", afflicted("Toxic Vapors") },
	{ "Anubisath Defender", "reflect", line("Your Fireball is reflected back by Anubisath Defender.", "Someone's Fireball is reflected back by Anubisath Defender.") },
	{ "Anubisath Sentinel", "selfreflect", line("Your Fireball is reflected back by Anubisath Sentinel.", "Someone's Fireball is reflected back by Anubisath Sentinel.") },
	{ "The Twin Emperors", "blizzard", afflicted("Blizzard") },
	{ "Viscidus", "toxin", afflicted("Toxin") },
	{ "Chromaggus", "affliction", afflicted("Brood Affliction: Bronze") },
	{ "Ebonroc", "sparksyou", line("Shadowflame Spark hits you for 300.", "Shadowflame Spark hits Someone for 300.") },
	{ "Nefarian", "mcdamage", hitCharmed },
	{ "Nefarian", nil, function(m) m:YourClassCall(30) end, true },
	{ "Razorgore the Untamed", "conflagration", line("Someone's Conflagration hits you for 200.", "Someone's Conflagration hits Other for 200.") },
	{ "Clawlord Howlfang", "dpsstacks", function(m) wow.advance(6) m:MyStacks(20) end, true },
	{ "Grizikil", "rainoffire", line("You suffer 200 Fire damage from Grizikil's Grellkin Rain of Fire.", "Someone suffers 200 Fire damage from Grizikil's Grellkin Rain of Fire.") },
	{ "Anomalus", "arcaneoverload", call("ArcaneOverload") },
	{ "King", "subservience", function(m, who) m.lastSubservience = -100 m:Subservience(who) end },
	{ "Kara Trash", "mana_buildup", sync("ManaBuildup") },
	{ "Kara Trash", "unstable_mana", sync("UnstableMana") },
	{ "Kruul", "markofthelord", call("MarkOfTheLord") },
	{ "Sanv Tas'dal", "phaseshifted", call("PhaseShifted") },
	{ "Lucifron", "mcdamage", hitCharmed },
	{ "Ragnaros", "lava", line("You lose 600 health for swimming in lava.", "Someone loses 600 health for swimming in lava.") },
	{ "Ragnaros", "tankalert", function(m, who) 
		local resist = UnitResistance
		UnitResistance = function() return 0, 0 end -- (no fire resistance: not a tank)
		m:ClearKnownTank()
		m:NewTank(who)
		UnitResistance = resist
	end },
	{ "Lava Surger", "surge", call("Surge") },
	{ "Sorcerer-Thane Thaurissan", "runeofdetonation", afflicted("Rune of Detonation") },
	{ "Sorcerer-Thane Thaurissan", "runeofcombustion", afflicted("Rune of Combustion") },
	{ "Sorcerer-Thane Thaurissan", "runeofdetonation", function(m, who) -- in the zone, with the rune or without
		m:Event("Rune of Detonation fades from you.")
		if who == you then m:Event("You are afflicted by Rune of Detonation.") end
		P:Hide()
		messages = {}
		m:Event("You are afflicted by Rune of Power.")
	end },
	{ "Sorcerer-Thane Thaurissan", "runeofcombustion", function(m, who) -- out of it
		m:Event("Rune of Combustion fades from you.")
		if who == you then m:Event("You are afflicted by Rune of Combustion.") end
		P:Hide()
		messages = {}
		m:Event("Rune of Power fades from you.")
	end },
	{ "Twin Golems", "wrongtarget", function(m, who) -- on the golem with Bulwark, or on the one to hit
		m:BigWigs_RecvSync("MCTwinGolemsBulwarkGain" .. m.revision, "Smoldaris")
		wow.advance(4)
		messages = {}
		units({ target = who == you and "Smoldaris" or "Basalthar" }, function() m:TargetCheck() end)
	end },
	{ "Anub'Rekhan", "locust", afflicted("Locust Swarm") },
	{ "Heigan the Unclean", "manaBurn", line("Heigan the Unclean's Mana Burn hits you for 1.", "Heigan the Unclean's Mana Burn hits Someone for 1.") },
	{ "Thaddius", "manaburn", line("Feugen's Static Field hits you for 1.", "Feugen's Static Field hits Someone for 1.") },
	{ "Venom Stalker", "charge", afflicted("Poison Charge") },
	{ "Azuregos", "selfreflect", line("Your Fireball is reflected back by Azuregos.", "Someone's Fireball is reflected back by Azuregos.") },
	{ "Azuregos", "manastorm", afflicted("Manastorm") },
	{ "Azuregos", "frostbreath", line("Azuregos's Frost Breath hits you for 1.", "Azuregos's Frost Breath hits Someone for 1.") },
	{ "Emeriss", "sporecloud", afflicted("Spore Cloud") },
	{ "Emeriss", "noxiousbreath", breath("Emeriss") },
	{ "Lethon", "noxiousbreath", breath("Lethon") },
	{ "Taerar", "noxiousbreath", breath("Taerar") },
	{ "Taerar", "poisoncloud", afflicted("Poison Cloud") },
	{ "Ysondre", "noxiousbreath", breath("Ysondre") },
	{ "Lord Kazzak", "markofkazzak", sync("LordKazzakMarkStart") },
	{ "Karrsh the Sentinel", "seed", sync("KarrshSeedGain", "seedTargets") },
	{ "Archdruid Kronn", "dreamfever", sync("KronnFeverGain", "feverTargets") },
	{ "Ormanos the Cracked", "charge", sync("OrmanosCharge") },
	{ "Rotgrowl", "flamingbolt", sync("RotgrowlFlamingBolt") },
	{ "General Drakkisath", "flamestrike", afflicted("Flamestrike") },
	{ "General Drakkisath", "conflagproxy", line("Someone's Conflagration hits you for 200.", "Someone's Conflagration hits Other for 200.") },
	{ "Gahz'ranka", "frostbreath", line("Gahz'ranka's Frost Breath hits you for 1.", "Gahz'ranka's Frost Breath hits Someone for 1.") },
	{ "High Priestess Jeklik", "fire", line("Liquid Fire hits you for 300.", "Liquid Fire hits Someone for 300.") },
	{ "Jin'do the Hexxer", "curse", sync("JindoCurse") },
	{ "Jin'do the Hexxer", "banish", function(m, who) wow.advance(4) m:BigWigs_RecvSync("JindoBanish" .. m.revision, who) end },
	{ "High Priest Venoxis", "poisoncloud", afflicted("Poison Cloud") },
	{ "High Priestess Arlokk", "mark", sync("ArlokkMark") },
	{ "Wushoolay", "lightningcloud", afflicted("Lightning Cloud") },
	-- the stacks: at the first one that counts, and each time as many more (`other`: the next one)
	{ "Firemaw", "stacks", line("You are afflicted by Flame Buffet (8).", "You are afflicted by Flame Buffet (9)."), "next" },
	{ "Golemagg the Incinerator", "magma", line("You are afflicted by Magma Splash (12).", "You are afflicted by Magma Splash (13)."), "next" },
	{ "C'Thun", "acid", line("You are afflicted by Digestive Acid (5).", "You are afflicted by Digestive Acid (6)."), "next" },
	{ "Bloodlord Mandokir", "sunder", function(m, who) m:BigWigs_RecvSync("MandokirSunder" .. m.revision, you .. (who == you and " 5" or " 6")) end, "next" },
}

for _, case in ipairs(SECOND) do
	local name, key, alert, kind = case[1], case[2], case[3], case[4]
	local function setup()
		local m = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
		BigWigs:EnableModule(m:ToString())
		m.db.profile.abilitySettings = nil
		for _, k in ipairs(m.toggleoptions) do
			if type(k) == "string" then m.db.profile[k] = true end
		end
		if m.OnSetup then m:OnSetup() end
		m:CancelAllScheduledEvents()
		return m
	end
	wow.test(name .. ": " .. (key or "its class call"), function()
		P.db.profile.enable = true
		local n, text, usual = run(setup(), alert, you)
		wow.eq(n, 1, "one large text: " .. text .. " / " .. usual)
		wow.ok(not string.find(text, you, 1, true) and string.len(text) > 8, text)
		wow.ok(not string.find(usual, text, 1, true), "said twice: " .. usual)
		wow.ok(P.flash:IsShown(), "frame")
		wow.advance(12)
		if kind ~= true then
			n, text, usual = run(setup(), alert, "Someone")
			wow.eq(n, 0, (kind and "at each stack: " or "someone else's: ") .. text)
			wow.ok(not P.flash:IsShown(), "no frame")
			if kind then wow.ok(usual ~= "", "the usual message for the other stacks") end
			wow.advance(12)
		end
		P.db.profile.enable = false
		n, text, usual = run(setup(), alert, you)
		wow.eq(n, 0, text)
		wow.ok(usual ~= "", "the usual message is back")
		P.db.profile.enable = true
		wow.advance(12)
		if key then
			local m = setup()
			m.db.profile.abilitySettings = nil
			m.db.profile[key] = false
			n, text, usual = run(m, alert, you)
			wow.eq(n, 0, "option off: " .. text)
			wow.ok(not P.flash:IsShown(), "option off: no frame")
			m.db.profile[key] = true
			wow.advance(12)
		end
	end)
end

wow.test("Ragnaros: a tank with fire resistance keeps the usual message", function()
	local m, resist = BigWigs:GetModule(BB["Ragnaros"]), UnitResistance
	UnitResistance = function() return 315, 315 end
	m.db.profile.tankalert = true
	local n, text, usual = run(m, function() m:ClearKnownTank() m:NewTank(you) end, you)
	UnitResistance = resist
	wow.eq(n, 0, text)
	wow.ok(usual ~= "")
end)

wow.test("C'Thun: \"Only when it is on me\" does not hide the acid (its stacks are not a player)", function()
	local m = BigWigs:GetModule(BB["C'Thun"])
	m.db.profile.acid = true
	m.db.profile.abilitySettings = { acid = { me = true } }
	local n, _, usual = run(m, function() m:Event("You are afflicted by Digestive Acid (6).") end, you)
	m.db.profile.abilitySettings = nil
	wow.eq(n, 0)
	wow.ok(usual ~= "")
end)

-- "Their own sound" off: what was heard before the large text, no more. A voice that was the sound of the
-- usual message is alone; an alert without another sound is not silent.
wow.test("their own sound off: a voice comes alone, and no alert is silent", function()
	local sounds, listener = {}, {}
	AceLibrary("AceEvent-2.0"):embed(listener)
	listener:RegisterEvent("BigWigs_Sound", function(s) table.insert(sounds, tostring(s)) end)
	listener:RegisterEvent("BigWigs_Message", function(_, _, _, s, others) if not others and s ~= false then table.insert(sounds, tostring(s)) end end)
	local function heard(name, alert)
		local m = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
		BigWigs:EnableModule(m:ToString())
		wow.advance(12)
		sounds = {}
		alert(m, you)
		return table.concat(sounds, " ")
	end
	local fire, defiling = call("AlchemistsFire"), call("WitheredDefiling")
	local poison, mark = afflicted("Poison Charge"), sync("ArlokkMark")
	P.db.profile.enable = true
	for _, own in ipairs({ true, false }) do
		P.db.profile.sound = own
		local ping = own and "OnYou " or ""
		wow.eq(heard("Blackwing Alchemist", fire), ping .. "RunAway")
		wow.eq(heard("Timbermaw Trash", defiling), ping .. "RunAway")
		wow.eq(heard("Venom Stalker", poison), ping .. "DispelPoison")
		wow.eq(heard("High Priestess Arlokk", mark), own and "OnYou" or "nil", "the usual sound of a message")
	end
	-- the message of the ability turned off: the voice alone as well
	P.db.profile.sound = true
	local m = BigWigs:GetModule("Venom Stalker")
	BigWigs:SetAbilitySetting(m, "charge", "message", false)
	wow.eq(heard("Venom Stalker", poison), "DispelPoison")
	m.db.profile.abilitySettings = nil
	listener:UnregisterAllEvents()
end)

-- Thaddius: in large letters when the player has to move (the first charge, another one), with the voice
-- and no other sound; the usual message when they stay.
wow.test("Thaddius: the charge, first, changed, kept", function()
	local m = BigWigs:GetModule("Thaddius")
	local POS, NEG = "Interface\\Icons\\Spell_ChargePositive", "Interface\\Icons\\Spell_ChargeNegative"
	local real, aura, sounds, listener = UnitDebuff, nil, {}, {}
	UnitDebuff = function(u, i) if u == "player" and i == 1 then return aura, 1 end end
	AceLibrary("AceEvent-2.0"):embed(listener)
	listener:RegisterEvent("BigWigs_Sound", function(s) table.insert(sounds, tostring(s)) end)
	listener:RegisterEvent("BigWigs_Message", function(_, _, _, s, others) if not others and s ~= false then table.insert(sounds, tostring(s)) end end)
	local function start()
		if BigWigs:IsModuleActive(m) then BigWigs:DisableModule("Thaddius") end
		aura = nil
		BigWigs:EnableModule("Thaddius")
		m.db.profile.abilitySettings = nil
		m.db.profile.selfcharge = true
		m:Engage()
		wow.advance(12)
	end
	-- the shift, then the charge given; what is read in large letters, in a usual message, heard
	local function shift(charge)
		wow.advance(12)
		m:ExpectCharge(0)
		aura = charge
		sounds = {}
		local n, large, usual = run(m, function()
			m:UNIT_AURA("player")
			wow.advance(2)
		end)
		wow.ok(n < 2)
		wow.eq(P.flash and P.flash:IsShown() and true or false, large ~= "" , "the frame with the large text only")
		return large, usual, table.concat(sounds, " ")
	end
	local function is(charge, large, usual, heard, what)
		local a, b, c = shift(charge)
		wow.eq(a, large, what .. ": large")
		wow.eq(b, usual, what .. ": usual")
		wow.eq(c, heard, what .. ": sounds")
	end
	P.db.profile.enable, P.db.profile.sound, P.db.profile.flash = true, true, true
	start()
	is(POS, "You are Positive - take your side!", "", "Positive", "first")
	is(NEG, "You changed to a Negative Charge!", "", "NegativeSwitchSides", "changed")
	is(NEG, "", "You stayed Negative, don't move!", "nil Negative", "kept")
	is(POS, "You changed to a Positive Charge!", "", "PositiveSwitchSides", "changed back")
	is(POS, "", "You stayed Positive, don't move!", "nil Positive", "kept again")
	start()
	is(NEG, "You are Negative - take your side!", "", "Negative", "first, the other one")
	-- the large text turned off: the usual message, and still one sound only
	P.db.profile.enable, P.db.profile.flash = false, false
	start()
	is(POS, "", "You are Positive - take your side!", "Positive", "large text off, first")
	is(NEG, "", "You changed to a Negative Charge!", "NegativeSwitchSides", "large text off, changed")
	P.db.profile.enable, P.db.profile.flash = true, true
	-- the option turned off: nothing
	start()
	is(POS, "You are Positive - take your side!", "", "Positive", "before")
	m.db.profile.selfcharge = false
	is(NEG, "", "", "", "option off")
	m.db.profile.selfcharge = true
	UnitDebuff = real
	listener:UnregisterAllEvents()
	BigWigs:DisableModule("Thaddius")
end)
