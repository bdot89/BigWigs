-- From the addon folder:
--   wowtest . Raids/UBRS Raids/ZG tools/tests/test_yell_texts.lua
-- wowtest-locales: deDE esES frFR koKR ruRU zhCN zhTW
-- Yells and emotes in the client's language, up to what the module does with them. The Russian ones are those of
-- the chat logs of two real raids of a Russian client (Zul'Gurub and Upper Blackrock Spire, December 2026, another
-- server than OctoWoW), the players' names replaced. The others are in the server's published database.

local locale = GetLocale()
wow.advance(6) -- the version query has run, as after a login

local function module(name)
	local BB = AceLibrary("Babble-Boss-2.2")
	return BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
end

-- the syncs a module sends for these lines ("Engage" for the start of the fight)
local function syncs(name, event, ...)
	local m = module(name)
	local sent = {}
	BigWigs:EnableModule(m:ToString())
	m.Sync = function(_, text) table.insert(sent, (string.gsub(text, "^(%a+)%d+", "%1"))) end
	m.SendEngageSync = function() table.insert(sent, "Engage") end
	for _, line in ipairs(arg) do wow.fire(event, line) end
	m.Sync, m.SendEngageSync = nil, nil
	BigWigs:DisableModule(m:ToString())
	return table.concat(sent, ", ")
end

local function found(line, text) wow.ok(string.find(line, text, 1, true), line) end

local YELL, SAY, EMOTE = "CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_SAY", "CHAT_MSG_MONSTER_EMOTE"
local HIT = "CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE"

if locale == "ruRU" then
	wow.test("the yells of the Zul'Gurub raid", function()
		wow.eq(syncs("High Priestess Jeklik", YELL, "Лорд Хайрик, даруй мне крылья ненависти!"), "Engage")
		wow.eq(syncs("High Priest Venoxis", YELL, "Кольца сссмерти сожмутся вокруг вассс!"), "VenoxisPhaseTwo")
		wow.eq(syncs("Bloodlord Mandokir", YELL, "Я скормлю ваши души Хаккару!", "Raider! Я за тобой слежу!"), "Engage, MandokirGaze Raider")
		wow.eq(syncs("High Priestess Mar'li", YELL, "Вплети меня в узор своей паутины, госпожа Шандра. Выплесни свой яд!",
			"Шадра, сделай меня своим аватаром!"), "Engage, MarliSpiderPhase")
		wow.eq(syncs("High Priestess Arlokk", YELL, "Бетекк, твоя жрица взывает к тебе!"), "Engage")
		wow.eq(syncs("Hakkar", YELL, "ГОРДОСТЬ ПРЕДВЕЩАЕТ ГИБЕЛЬ ВАШЕГО МИРА. ПРИДИТЕ, СМЕРТНЫЕ! ВЗГЛЯНИТЕ НА ГНЕВ СВЕЖЕВАТЕЛЯ ДУШ!"), "Engage")
		wow.eq(syncs("Jin'do the Hexxer", YELL, "Добро пожаловать на представление, друзья мои! Встречайте свою смерть!"), "Engage")
	end)

	wow.test("the yells no module waits for stay silent", function()
		wow.eq(syncs("High Priestess Jeklik", YELL, "Я приказываю тебе пламя, спустись с небес и сожги этих захватчиков!"), "")
		wow.eq(syncs("High Priestess Mar'li", YELL, "Помогите мне, дети мои!", "Спасибо вам смертные. Я больше не подвластна Хаккару..."), "")
	end)

	wow.test("the lines of the Upper Blackrock Spire raid", function()
		wow.eq(syncs("Pyroguard Emberseer", SAY,
			"Ха! Ха! Ха! Спасибо, что освободили меня, глупцы. А теперь я отблагодарю вас, содрав мясо с ваших костей."), "Engage")
		-- said there, yelled on OctoWoW
		wow.ok(string.find(syncs("Warchief Rend Blackhand", SAY, "ЭТОГО НЕ МОЖЕТ БЫТЬ! Ренд, расправься с этими ничтожествами!"), "Waves"))
		wow.ok(string.find(syncs("Warchief Rend Blackhand", YELL, "ЭТОГО НЕ МОЖЕТ БЫТЬ! Ренд, расправься с этими ничтожествами!"), "Waves"))
		wow.eq(syncs("Warchief Rend Blackhand", SAY, "Главное – убить целителя!"), "")
	end)

	wow.test("Jeklik: a bat's Throw Liquid Fire", function()
		found(BigWigs:EnglishLineFor(module("High Priestess Jeklik"), "SPELL",
			'"Бросок жидкого огня" Бесноватый кровососущий нетопырь наносит вам 360 ед. урона (Огонь).'),
			"Throw Liquid Fire hits you for 360 Fire damage.")
	end)
end

if locale == "enUS" then
	wow.test("Rend: the end of the waves, yelled or said", function()
		for _, event in ipairs({ YELL, SAY }) do
			wow.ok(string.find(syncs("Warchief Rend Blackhand", event, "THIS CANNOT BE!!! Rend, deal with these insects."), "Waves"), event)
		end
	end)
	wow.done()
	return
end

-- the server's two tables of texts, and a text for a man besides the one for a woman
local PHASE = {
	frFR = { "Que se dÃ©roulent les anneaux de la haineÂ\194\160!", "Shadra, fais de moi ton avatarÂ\194\160!" },
	zhCN = { "让仇恨的漩涡展开吧！", "沙德拉，让我成为你的头像吧！" },
}
local WINGS = { frFR = "Seigneur Hir’eek, accorde-moi les ailes de la vengeance\194\160!", deDE = "Lord Hir'eek, verleiht mir die Flügel der Rache!",
	esES = "¡Dios Hir'eek, concédeme alas de venganza!", ruRU = "Великий Хир'ик, даруй мне крылья возмездия!",
	koKR = "히르이크시여, 저에게 복수의 날개를 달아주소서!", zhCN = "希里克，赐予我复仇的翅膀！", zhTW = "希爾雷克吾主，賦予我復仇之翼的力量吧!" }
local REZ = { frFR = "%s est ressuscité par un allié proche\194\160!", ruRU = "%s воскрешен союзником!" }

wow.test("the server's other texts are known", function()
	wow.eq(syncs("High Priestess Jeklik", YELL, WINGS[locale]), "Engage")
	if PHASE[locale] then
		wow.eq(syncs("High Priest Venoxis", YELL, PHASE[locale][1]), "VenoxisPhaseTwo")
		wow.eq(syncs("High Priestess Mar'li", YELL, PHASE[locale][2]), "MarliSpiderPhase")
	end
	if REZ[locale] then
		wow.eq(BigWigs:EnglishLineFor(module("High Priest Thekal"), "YELL", REZ[locale]), "%s is resurrected by a nearby ally!")
	end
end)

wow.test("no yell of the client is in the table twice, or empty", function()
	for text, english in pairs(BigWigs:EnglishYells()) do wow.ok(text ~= "" and english ~= "", text) end
end)

wow.test("Renataki out of Vanish: a name the client does not know yet", function()
	local ambush
	for name, list in pairs(BigWigs:EnglishSpells()) do
		if (type(list) == "table" and list[1] or list) == "Ambush" and name ~= "Ambush" then ambush = name end
	end
	if not ambush then return end -- (Traditional Chinese: no name in the client's Spell.dbc)
	for _, unknown in ipairs({ UNKNOWN, UNKNOWNOBJECT }) do
		local n = 0
		local args = { unknown, ambush, "1234" }
		local line = string.gsub(SPELLLOGOTHERSELF, "%%(%d*)%$?[sd]", function(number) n = n + 1 return args[tonumber(number) or n] end)
		wow.eq(BigWigs:EnglishLineFor(module("Renataki"), "SPELL", line), "Unknown's Ambush hits you for 1234.")
		wow.ok(syncs("Renataki", HIT, line) ~= "", line)
	end
end)

wow.done()
