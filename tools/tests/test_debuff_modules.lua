-- From the addon folder:
--   wowtest . Raids/*/ tools/tests/test_debuff_modules.lua      (every raid folder with a .toc)
-- Every module that shows a debuff on a player with DebuffBar, DebuffSign or PlayerDebuff:
-- from the real combat log line, what it shows stays after the fight and goes at the fade
-- (the rules themselves: test_player_debuffs.lua). The same lines with Cursive's sentences,
-- "(1)" at a first application, show the same things.

-- you are in a raid of one, tanking the boss
local class, bossName = "Mage", nil
GetNumRaidMembers = function() return 1 end
UnitClass = function() return class, string.upper(class) end
-- (the big icon of a curse is for who can remove it: test_roles.lua. Not Viscidus' volleys, whose icon would replace the other)
BigWigs.CanAnswer = function(_, needs) return needs ~= "poison" end
UnitName = function(unit)
	unit = string.lower(unit or "")
	if unit == "player" or unit == "raid1" then return "Tester" end
	if unit == "raid1targettarget" or unit == "targettarget" then return "Tester" end
	if unit == "raid1target" or unit == "target" then return bossName end
	return nil
end
UnitExists = function(unit) return UnitName(unit) and 1 or nil end
GetRaidRosterInfo = function(i) if i == 1 then return "Tester", 0, 1, 60, "Mage", "MAGE", "" end end
SendChatMessage = function() end

-- module, debuff; stack: its count in the line; sign: the module shows no bar for it;
-- line: when it is not "You are afflicted by"; class, option: needed to be shown it
local LIST = {
	{ "Buru the Gorger", "Dismember", stack = 3 },
	{ "Flesh Hunter", "Consume", line = "Tester is afflicted by Consume." },
	{ "General Rajaxx", "Attack Order" },
	{ "Anubisath Guardian", "Plague" },
	{ "Kurinnaxx", "Mortal Wound", stack = 3 },
	{ "Kurinnaxx", "Sand Trap", line = "Kurinnaxx's Sand Trap hits you for 500." },
	{ "The Bug Family", "Toxic Vapors", sign = true },
	{ "Anubisath Defender", "Plague" },
	{ "Fankriss the Unyielding", "Entangle" },
	{ "Fankriss the Unyielding", "Mortal Wound", stack = 3 },
	{ "Princess Huhuran", "Noxious Poison", sign = true },
	{ "Princess Huhuran", "Wyvern Sting", sign = true },
	{ "Viscidus", "Toxin", sign = true },
	{ "Blackwing Alchemist", "Alchemist's Fire" },
	{ "Broodlord Lashlayer", "Mortal Strike" },
	{ "Broodlord Lashlayer", "Serrated Wound" },
	{ "Ebonroc", "Shadow of Ebonroc" },
	{ "Nefarian", "Veil of Shadow" },
	{ "Nefarian", "Wild Polymorph" },
	{ "Razorgore the Untamed", "Greater Polymorph" },
	{ "Razorgore the Untamed", "Mind Exhaustion" },
	{ "Razorgore the Untamed", "Conflagration" },
	{ "Vaelastrasz the Corrupt", "Burning Adrenaline" },
	{ "Vaelastrasz the Corrupt", "Flame Breath", stack = 3 },
	{ "Chronar", "Mortal Strike" },
	{ "Drifting Avatar of Sand", "Blinding Sand" },
	{ "Epidamu", "Temporal Conflux" },
	{ "Mossheart", "Moss Covered Hands" },
	{ "Rotmaw", "Contagion of Rot" },
	{ "Rotmaw", "Consume" },
	{ "Time-Lord Epochronos", "Devouring Plague" },
	{ "Time-Lord Epochronos", "Death Coil" },
	{ "Sanctum Supressor", "Emerald Supression" },
	{ "Sanctum Wyrmkin", "Wyrmkins Venom" },
	{ "Anomalus", "Arcane Overload" },
	{ "Anomalus", "Manabound Strikes", line = "Tester is afflicted by Manabound Strikes (3)." },
	{ "King", "Dark Subservience" },
	{ "Echo of Medivh", "Corruption of Medivh" },
	{ "Kara Trash", "Astral Insight" },
	{ "Kara Trash", "Mana Buildup" },
	{ "Kara Trash", "Unstable Mana" },
	{ "Kara Trash", "Overflowing Arcana", stack = 4 },
	{ "Kruul", "Mark of the Highlord" },
	{ "Mephistroth", "Shackles of the Legion" },
	{ "Sanv Tas'dal", "Phase Shifted" },
	{ "Brood Queen Araxxna", "Leeching Bite" },
	{ "Clawlord Howlfang", "Terrifying Presence", stack = 3 },
	{ "Lord Blackwald II", "Empowered Soul" },
	{ "Moroes", "Shuffle Kick" },
	{ "Moroes", "Glittering Dust" },
	{ "Ragnaros", "Elemental Fire", option = "elementalfire" },
	{ "Sorcerer-Thane Thaurissan", "Rune of Detonation", sign = true },
	{ "Sorcerer-Thane Thaurissan", "Rune of Combustion", sign = true },
	{ "Twin Golems", "Crushing Slam" },
	{ "Deathknight Cavalier", "Death Coil" },
	{ "Gluth", "Mortal Wound", stack = 3 },
	{ "Kel'Thuzad", "Detonate Mana" },
	{ "Maexxna", "Web Wrap" },
	{ "Broodcommander Axelus", "Searing Wound" },
	{ "Atiesh", "Breath of Sargeras", class = "Rogue" },
	{ "Azuregos", "Chill" },
	{ "Concavius", "Veil of Shadow" },
	{ "Concavius", "Piercing Shadow" },
	{ "Dark Reaver of Karazhan", "Unbalancing Strike" },
	{ "Dark Reaver of Karazhan", "Pierce Armor" },
	{ "Emeriss", "Sleep", sign = true },
	{ "Emeriss", "Noxious Breath", stack = 3 },
	{ "Emeriss", "Volatile Infection" },
	{ "Lord Kazzak", "Mark of Kazzak" },
	{ "Lord Kazzak", "Twisted Reflection" },
	{ "Lethon", "Sleep", sign = true },
	{ "Lethon", "Noxious Breath", stack = 3 },
	{ "Nerubian Overseer", "Poison Cloud", sign = true },
	{ "Nerubian Overseer", "Corrosive Poison" },
	{ "Nerubian Overseer", "Necrotic Poison" },
	{ "Nerubian Overseer", "Web Spray" },
	{ "Ostarius", "Conflagration" },
	{ "Ostarius", "Stomp" },
	{ "Taerar", "Sleep", sign = true },
	{ "Taerar", "Noxious Breath", stack = 3 },
	{ "Taerar", "Poison Cloud", sign = true },
	{ "Ysondre", "Sleep", sign = true },
	{ "Ysondre", "Noxious Breath", stack = 3 },
	{ "Ysondre", "Curse of Thorns" },
	{ "Ysondre", "Silence" },
	{ "General Drakkisath", "Conflagration" },
	{ "High Priestess Arlokk", "Mark of Arlokk" },
	{ "High Priestess Arlokk", "Ravage" },
	{ "High Priestess Arlokk", "Gouge" },
	{ "High Priestess Arlokk", "Shadow Word: Pain" },
	{ "Gri'lek", "Entangling Roots" },
	{ "Hakkar", "Aspect of Mar'li" },
	{ "Hakkar", "Aspect of Arlokk" },
	{ "Jin'do the Hexxer", "Delusions of Jin'do" },
	{ "Jin'do the Hexxer", "Hex" },
	{ "Bloodlord Mandokir", "Sunder Armor", stack = 3 },
	{ "High Priest Thekal", "Silence" },
	{ "High Priest Thekal", "Disarm" },
	{ "High Priest Thekal", "Blind" },
	{ "High Priest Thekal", "Gouge" },
	{ "High Priest Thekal", "Mortal Cleave" },
	{ "High Priest Venoxis", "Holy Fire" },
	{ "High Priest Venoxis", "Poison Cloud", sign = true },
	{ "High Priest Venoxis", "Venom Spit", line = "High Priest Venoxis's Venom Spit hits you for 500." },
	{ "Baron Geddon", "Living Bomb" },
	{ "Grobbulus", "Mutating Injection" },
}

local function bar(m, text) return BigWigsBars:GetBarStatus(m, text) and true or false end

-- the bars and the signs the module gives for this debuff
local kept
local proto = BigWigs.modulePrototype
local realPlayerDebuff = proto.PlayerDebuff
local function spy(self, key, player, spec, duration)
	if kept then table.insert(kept, { player = player, aura = spec.aura, bar = spec.bar, sign = spec.sign, duration = duration }) end
	return realPlayerDebuff(self, key, player, spec, duration)
end

local function start(o)
	local name = o[1]
	BigWigs:ToggleActive(true)
	local m = BigWigs:GetModule(name)
	wow.ok(m, "module " .. name)
	class, bossName = o.class or "Mage", name
	if o.option then m.db.profile[o.option] = true end
	m.Sync = function(self, s)
		local _, _, sync, rest = string.find(s, "^(%S+)%s*(.*)$")
		if BigWigs:IsModuleActive(self) then self:BigWigs_RecvSync(sync, rest ~= "" and rest or nil, "Tester") end
	end
	m.PlayerDebuff = spy
	BigWigs:EnableModule(m:ToString(), true)
	if not m.engaged then m:Engage() end
	wow.ok(BigWigs:IsModuleActive(m), "on")
	return m
end

local SENTENCES = { "AURAADDEDSELFHARMFUL", "AURAADDEDSELFHELPFUL", "AURAADDEDOTHERHARMFUL", "AURAADDEDOTHERHELPFUL" }
local own = {}
for _, name in ipairs(SENTENCES) do own[name] = getglobal(name) end
local function cursive(on)
	for _, name in ipairs(SENTENCES) do
		setglobal(name, on and string.gsub(own[name], "%.$", " (1).") or own[name])
	end
end

local function hit(m, o, withCursive)
	kept = {}
	local line = o.line or "You are afflicted by " .. o[2] .. (o.stack and " (" .. o.stack .. ")" or "") .. "."
	local _, _, other = string.find(line, "^(%a+) is afflicted")
	if withCursive and string.find(line, " afflicted by [^%(]+%.$") then line = string.gsub(line, "%.$", " (1).") end
	wow.fire(string.find(line, " hits you ") and "CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE"
		or other and "CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE" or "CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", line)
	local got = kept
	kept = nil
	return got
end

for _, entry in ipairs(LIST) do
	local o = entry
	wow.test(o[1] .. ": " .. o[2], function()
		for _, how in ipairs({ "fade", "time", "cursive" }) do
			local m = start(o)
			wow.advance(0.5, 0.05)
			cursive(how == "cursive")
			local got = hit(m, o, how == "cursive")
			cursive(false)
			wow.ok(table.getn(got) > 0, "the module follows it")
			local bars, signs = 0, 0
			for _, d in ipairs(got) do
				wow.eq(d.aura, o[2]); wow.eq(d.player, "Tester")
				wow.ok(d.duration and d.duration > 0, "duration")
				if d.bar then bars = bars + 1; wow.ok(bar(m, d.bar), "up: " .. d.bar) end
				if d.sign then signs = signs + 1 end
			end
			if o.sign then wow.ok(signs > 0, "sign") else wow.ok(bars > 0, "bar") end
			wow.advance(0.4, 0.05)
			m:Disengage() -- the boss dies, or the raid
			local longest = 0
			for _, d in ipairs(got) do
				if d.bar then wow.ok(bar(m, d.bar), "kept: " .. d.bar) end
				if d.sign then wow.eq(string.lower(BigWigsWarningSign:GetShown()), string.lower("Interface\\Icons\\" .. d.sign)) end
				longest = math.max(longest, d.duration)
			end
			if how ~= "time" then
				wow.fire("CHAT_MSG_SPELL_AURA_GONE_SELF", o[2] .. " fades from you.")
			else
				wow.advance(math.min(longest, 30) + 2, 0.25)
			end
			for _, d in ipairs(got) do
				if d.bar then wow.ok(not bar(m, d.bar), how .. ", gone: " .. d.bar); wow.ok(not BigWigsPlayerDebuffs:KeepsBar(m, d.bar)) end
			end
			-- (what the module itself says at the fade, e.g. Grobbulus's cloud, may be up)
			for _, d in ipairs(got) do
				if d.sign then wow.ok(string.lower(BigWigsWarningSign:GetShown()) ~= string.lower("Interface\\Icons\\" .. d.sign), how .. ", sign gone") end
			end
			wow.fire("PLAYER_ENTERING_WORLD")
			BigWigsWarningSign:BigWigs_HideWarningSign("", true)
			BigWigs:ToggleModuleActive(m, false)
		end
	end)
end
