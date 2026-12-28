-- From the addon folder:
--   wowtest . Raids/AQ20 Raids/BWL Raids/KarazhanUpper Raids/MC tools/tests/test_spell_names_in_code.lua
-- wowtest-locales: deDE esES frFR koKR ptBR ruRU zhCN
-- Some modules take the name of a spell out of a sentence ("begins to cast (.+)") and compare it in their code: that
-- name has to be in SpellNames.lua too, or nothing starts on a client that is not in English. The Russian lines are
-- those of two real raids of a Russian client (December 2026, with Cursive), the players' names replaced.

local locale = GetLocale()
wow.advance(6) -- the version query has run, as after a login

local NAMES = {
	"Fire Weakness", "Frost Weakness", "Nature Weakness", "Arcane Weakness", "Shadow Weakness", -- Ossirian
	"Ancient Dread", "Ancient Despair", "Ground Stomp", "Cauterizing Flames", "Withering Heat", "Ancient Hysteria", -- Ancient Core Hound
	"Corrosive Acid", "Frost Burn", "Ignite Flesh", "Incinerate", "Time Lapse", -- Chromaggus
	"Curse of Doom", "Starfire", "Thunderfury", "Ignite", -- Chromaggus, Wyrmguards
	"Ley-Line Disturbance", -- Incantagos
}

local function module(name)
	local BB = AceLibrary("Babble-Boss-2.2")
	return BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
end

-- the syncs a module sends for these lines
local function syncs(name, event, ...)
	local m = module(name)
	local sent = {}
	BigWigs:EnableModule(m:ToString())
	m.Sync = function(_, text) table.insert(sent, text) end
	for _, line in ipairs(arg) do wow.fire(event, line) end
	m.Sync = nil
	BigWigs:DisableModule(m:ToString())
	for i, text in ipairs(sent) do sent[i] = string.gsub(text, "^(%a+)%d+", "%1") end
	return table.concat(sent, ", ")
end

if locale ~= "enUS" then
	wow.test("the names compared in the code are known in the client's language", function()
		for _, english in ipairs(NAMES) do
			local own
			for name, list in pairs(BigWigs:EnglishSpells()) do
				for _, en in ipairs(type(list) == "table" and list or { list }) do
					if en == english and name ~= english then own = name end
				end
			end
			wow.ok(own, english)
			if own then
				local line = string.gsub(SPELLCASTOTHERSTART, "%%(%d*)%$?s", function(n) return n == "2" and "\2" or "\1" end)
				if not string.find(line, "\2") then line = string.gsub(line, "\1(.*)\1", "\1%1\2") end
				line = string.gsub(string.gsub(line, "\1", BigWigs:MobName("Chromaggus")), "\2", own)
				wow.eq(BigWigs:EnglishLineFor(module("Chromaggus"), "SPELL", line), "Chromaggus begins to cast " .. english .. ".")
			end
		end
	end)
end

if locale == "ruRU" then
	wow.test("Ossirian: the lines of the raid", function()
		wow.eq(syncs("Ossirian the Unscarred", "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE",
			"Оссириан Неуязвимый is afflicted by Огненная слабость (1).",
			"Оссириан Неуязвимый is afflicted by Морозная слабость (1).",
			"Оссириан Неуязвимый is afflicted by Природная слабость (1).",
			"Оссириан Неуязвимый is afflicted by Чародейская слабость (1).",
			"Оссириан Неуязвимый is afflicted by Теневая слабость (1).",
			"Оссириан Неуязвимый is afflicted by Выявление слабости (1)."),
			"OssirianWeakness Fire, OssirianWeakness Frost, OssirianWeakness Nature, OssirianWeakness Arcane, OssirianWeakness Shadow")
	end)

	wow.test("Ancient Core Hound: the lines of the raid", function()
		wow.eq(syncs("Ancient Core Hound", "CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE",
			"Raider is afflicted by Гул земли (1).",
			"Raider is afflicted by Древнее отчаяние (1).",
			"Raider is afflicted by Древняя истерия (1).",
			"Raider is afflicted by Иссушающий жар (1).",
			"Raider is afflicted by Прижигание пламенем (1).",
			"Raider is afflicted by Рваная рана (1)."), -- (its bite: not one of them)
			"CoreHoundDebuff Ground Stomp, CoreHoundDebuff Ancient Despair, CoreHoundDebuff Ancient Hysteria, CoreHoundDebuff Withering Heat, CoreHoundDebuff Cauterizing Flames")
		wow.eq(syncs("Ancient Core Hound", "CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE",
			'Raider сопротивляется заклинанию "Древнее отчаяние" Древняя гончая Недр.'), "CoreHoundDebuff Ancient Despair")
	end)

	wow.test("sentences of the raids that were read already", function()
		local function line(name, kind, text) return BigWigs:EnglishLineFor(module(name), kind, text) end
		wow.eq(line("Ossirian the Unscarred", "GONE", 'Действие эффекта "Теневая слабость", наложенного на Оссириан Неуязвимый, заканчивается.'),
			"Shadow Weakness fades from Ossirian the Unscarred.")
		wow.eq(line("Lucifron", "DEATH", "Люцифрон погибает."), "Lucifron dies.")
	end)
end

wow.test("Ossirian: only the weaknesses of the crystals count", function()
	if locale ~= "enUS" then return end
	wow.eq(syncs("Ossirian the Unscarred", "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE",
		"Ossirian the Unscarred is afflicted by Detect Weakness.",
		"Ossirian the Unscarred is afflicted by Expose Weakness.",
		"Ossirian the Unscarred is afflicted by Fire Weakness."), "OssirianWeakness Fire")
end)

wow.done()
