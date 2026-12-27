-- From the addon folder:
--   wowtest --pre tools/tests/pre_combat_sentences.lua . Raids/* tools/tests/test_combat_lines.lua
-- wowtest-locales: deDE esES frFR koKR ptBR ruRU zhCN zhTW
-- On a client that is not in English, the combat log is put into English before the modules get it
-- (CombatLines.lua). Every sentence the boss modules look for is written here as the client would, with
-- its own sentences and names, and must be found by the module. An English client uses none of it.

local locale = GetLocale()
local english = locale == "enUS"

if english then
	wow.test("an English client: nothing is translated, nothing is added", function()
		wow.eq(BigWigs.EnglishLineFor, nil)
		wow.eq(BigWigs.CombatLineKind, nil)
		wow.eq(BigWigs.EnglishSpells, nil)
	end)
	wow.done()
	return
end

wow.advance(6) -- the version query has run, as after a login

local function hit(line, text)
	if not line or not text then return false end
	if line == text then return true end
	local ok, found = pcall(string.find, line, text)
	return ok and found and true or false
end

-- English name of a spell -> the client's names for it
local spells = {}
for name, list in pairs(BigWigs:EnglishSpells()) do
	for i, en in ipairs(type(list) == "table" and list or { list }) do
		spells[en] = spells[en] or {}
		-- (first: a name whose usual meaning is this spell; last: the English name)
		if name ~= en and i == 1 then table.insert(spells[en], 1, name)
		elseif name ~= en then table.insert(spells[en], math.min(2, table.getn(spells[en]) + 1), name)
		else table.insert(spells[en], name) end
	end
end

-- the client's sentence with its arguments
local function say(sentence, args)
	local text = getglobal(sentence)
	if type(text) ~= "string" then return nil end
	local n = 0
	return (string.gsub(text, "%%(%d*)%$?[sd]", function(number)
		n = n + 1
		return args[tonumber(number) or n]
	end))
end

local KIND = { "^AURAREMOVED", "GONE", "^AURADISPEL", "BREAK", "^AURA", "AURA", "^PERIODIC", "AURA", "^POWERGAIN", "AURA",
	"^SPELLLOGABSORB", "AURA", "^UNIT", "DEATH", "KILLOTHER$", "DEATH", "^VS", "HIT", "^COMBATHIT", "HIT", "^MISSED", "HIT", "", "SPELL" }
local function kindOf(sentence)
	for i = 1, table.getn(KIND), 2 do
		if string.find(sentence, KIND[i]) then return KIND[i + 1] end
	end
end

local SCHOOL = { Fire = "SPELL_SCHOOL2_NAME", Shadow = "SPELL_SCHOOL5_NAME" }
wow.test("every combat sentence of the boss modules is found in the client's language", function()
	local total, found = 0, 0
	for name, list in pairs(COMBAT_SENTENCES) do
		local BB = AceLibrary("Babble-Boss-2.2")
		local module = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
		local L = AceLibrary("AceLocale-2.2"):new("BigWigs" .. module.translatedName)
		for _, s in ipairs(list) do
			local key, sentence = s[1], s[2]
			-- each argument in the client's language: a school, a creature or a spell (both are tried when
			-- a creature and a spell have the same name)
			local lines = { {} }
			for i = 3, table.getn(s) do
				local names = {}
				local value = s[i]
				if SCHOOL[value] and getglobal(sentence) and string.find(sentence, "SCHOOL") or (SCHOOL[value] and string.find(sentence, "^PERIODIC")) then
					names = { getglobal(SCHOOL[value]) }
				else
					names[1] = BigWigs:MobName(value)
					if spells[value] and kindOf(sentence) ~= "DEATH" then names[2] = spells[value][1] end
				end
				local more = {}
				for _, args in ipairs(lines) do
					for _, n in ipairs(names) do
						local copy = {}
						for _, a in ipairs(args) do table.insert(copy, a) end
						table.insert(copy, n)
						table.insert(more, copy)
					end
				end
				lines = more
			end
			total = total + 1
			local ok, shown
			for _, args in ipairs(lines) do
				local line = say(sentence, args)
				shown = tostring(line) .. " => " .. tostring(line and BigWigs:EnglishLineFor(module, kindOf(sentence), line))
				if line and hit(BigWigs:EnglishLineFor(module, kindOf(sentence), line), L[key]) then ok = true end
			end
			if ok then found = found + 1 end
			wow.ok(ok, name .. ":" .. key .. " [" .. tostring(L[key]) .. "] " .. shown)
		end
	end
	print(string.format("%s: %d combat sentences of %d", locale, found, total))
end)

-- a module as a boss module, with its handler replaced by a recorder
local function heard(name, event, ...)
	local BB = AceLibrary("Babble-Boss-2.2")
	local module = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
	local got = {}
	module.TestLine = function(_, msg) table.insert(got, msg) end
	module:RegisterEvent(event, "TestLine")
	for _, line in ipairs(arg) do wow.fire(event, line) end
	module:UnregisterEvent(event)
	return got
end
local mob = function(name) return BigWigs:MobName(name) end
local spell = function(name) return spells[name][1] end

wow.test("through the events of a module", function()
	local got = heard("Shazzrah", "CHAT_MSG_SPELL_AURA_GONE_OTHER", say("AURAREMOVEDOTHER", { spell("Deaden Magic"), mob("Shazzrah") }))
	wow.eq(got[1], "Deaden Magic fades from Shazzrah.")
	wow.eq(table.getn(got), 1)
	got = heard("Shazzrah", "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", say("AURAADDEDOTHERHELPFUL", { mob("Shazzrah"), spell("Deaden Magic") }))
	wow.eq(got[1], "Shazzrah gains Deaden Magic.")
	got = heard("Shazzrah", "CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", say("SPELLLOGSCHOOLOTHERSELF", { mob("Shazzrah"), spell("Shazzrah's Curse"), "12", SPELL_SCHOOL5_NAME }) .. string.gsub(RESIST_TRAILER, "%%d", "34"))
	wow.ok(got[1] == "Shazzrah's Shazzrah's Curse hits you for 12 Shadow damage. (34 resisted)"
		or got[1] == "Shazzrah's Shazzrah's Curse hits you for 12 Shadow damage. (34 absorbed)", got[1]) -- (one text for both in Russian)
end)

-- the client's Resistances.dbc
local SHADOW = { koKR = "암흑", frFR = "Ombre", deDE = "Schatten", zhCN = "暗影", ruRU = "Тьма", esES = "Sombra", ptBR = "Sombra" }
wow.test("the school of the damage, as the client writes it in its combat log", function()
	if not SHADOW[locale] then return end
	local got = heard("Shazzrah", "CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", say("SPELLLOGSCHOOLOTHERSELF", { mob("Shazzrah"), spell("Shazzrah's Curse"), "12", SHADOW[locale] }))
	wow.ok(string.find(got[1], "^Shazzrah's Shazzrah's Curse hits you for 12 Shadow damage%."), got[1])
end)

wow.test("a plugin gets the client's line and the English one, only once when they say the same", function()
	local plugin
	for _, module in BigWigs:IterateModules() do
		if not module:IsBossModule() and module.RegisterEvent then plugin = module break end
	end
	local got = {}
	plugin.TestLine = function(_, msg) table.insert(got, msg) end
	plugin:RegisterEvent("CHAT_MSG_SPELL_BREAK_AURA", "TestLine")
	local line = say("AURADISPELOTHER", { mob("Razorgore the Untamed"), spell("Shazzrah's Curse") })
	wow.fire("CHAT_MSG_SPELL_BREAK_AURA", line)
	plugin:UnregisterEvent("CHAT_MSG_SPELL_BREAK_AURA")
	wow.eq(got[1], line)
	-- (when the client's sentences are the English ones, only the name of the creature differs)
	local english = string.gsub(AURADISPELOTHER, "%%%d*%$?s", "%%s") == "%s's %s is removed."
	wow.eq(table.getn(got), english and 1 or 2)
end)

wow.test("a player's name is never changed, an unknown line is left alone", function()
	local got = heard("Shazzrah", "CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", say("AURAADDEDOTHERHARMFUL", { "Élise", spell("Shazzrah's Curse") }),
		"123 ???", say("AURAADDEDOTHERHARMFUL", { "Élise", "Zzz" }))
	wow.eq(got[1], "Élise is afflicted by Shazzrah's Curse.")
	wow.eq(got[2], "123 ???")
	wow.eq(got[3], "Élise is afflicted by Zzz.")
end)

wow.test("a death is told once, and known in both languages", function()
	local got = heard("Shazzrah", "CHAT_MSG_COMBAT_HOSTILE_DEATH", string.format(UNITDIESOTHER, mob("Shazzrah")))
	wow.eq(table.getn(got), 1)
	wow.eq(got[1], "Shazzrah dies.")
	wow.ok(BigWigs:IsMobDeath(got[1], "Shazzrah"))
	wow.ok(BigWigs:IsMobDeath(string.format(UNITDIESOTHER, mob("Shazzrah")), "Shazzrah"))
	wow.ok(not BigWigs:IsMobDeath(got[1], "Lucifron"))
end)

wow.test("Cursive's sentences, in English on any client", function()
	local old = AURAADDEDOTHERHARMFUL
	AURAADDEDOTHERHARMFUL = "%s is afflicted by %s (1)."
	local got = heard("Shazzrah", "CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", string.format(AURAADDEDOTHERHARMFUL, "Bob", spell("Shazzrah's Curse")))
	AURAADDEDOTHERHARMFUL = old
	wow.eq(got[1], "Bob is afflicted by Shazzrah's Curse.")
end)

wow.test("a yell of the server is found by the module, in its own words or in English", function()
	local count = 0
	for text, en in pairs(BigWigs:EnglishYells()) do
		if string.find(en, "^TOO SOON! YOU HAVE AWAKENED ME TOO SOON") then
			count = count + 1
			local got = heard("Ragnaros", "CHAT_MSG_MONSTER_YELL", text)
			wow.ok(string.find(got[1], "^TOO SOON!") or got[1] == text, got[1])
		end
	end
	if locale ~= "ptBR" then wow.ok(count > 0) end -- (the server answers a Portuguese client in English)
	wow.eq(heard("Ragnaros", "CHAT_MSG_MONSTER_YELL", "Zzz !")[1], "Zzz !")
end)

wow.test("the translated yells of the modules are kept, their combat sentences are not", function()
	wow.ok(BigWigs:IsCombatText("trigger_a", "Shazzrah gains Deaden Magic."))
	wow.ok(BigWigs:IsCombatText("trigger_a", "Bellowing Roar"))
	wow.ok(not BigWigs:IsCombatText("trigger_a", "NO! I will not fail again!"))
	wow.ok(not BigWigs:IsCombatText("trigger_a", "So it was you I smelled! Such a foul taint."))
	wow.ok(not BigWigs:IsCombatText("bar_a", "Shazzrah gains Deaden Magic."))
end)

wow.done()
