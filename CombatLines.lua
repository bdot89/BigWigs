-- The combat log in the client's language, read in English.
--
-- A client in another language writes its combat log in that language, and nearly every sentence the
-- modules wait for exists in English only. Rather than translating each of them in each module, the line
-- itself is put back into English before a module gets it (Core.lua, registerEvent). Nothing is guessed:
-- the client builds those lines from its own sentences (its GlobalStrings: AURAADDEDOTHERHARMFUL,
-- SPELLCASTOTHERSTART...), the name of a spell (its Spell.dbc, see SpellNames.lua) and the name of a
-- creature (sent by the server, see MobNames.lua). So the line is read with the client's sentence, and
-- written again with the English one and the English names. A sentence, a spell or a name that is not
-- known is left as it is. Players' names never change.
--
-- An English client uses none of this: the file stops here, and BigWigs.EnglishLineFor does not exist.

if GetLocale() == "enUS" or GetLocale() == "enGB" then return end

-- The client's sentences in English, by kind of event. %u: a creature or a player, %s: a spell, %d: a
-- number, %e: a school of magic; %p (mana, rage...) and %i (an item) are left as the client writes them.
-- When the client has the same sentence for two of them, the first one here is the usual one.
local ENGLISH = {
	AURA = {
		{ "AURAADDEDSELFHARMFUL", "You are afflicted by %s." },
		{ "AURAADDEDOTHERHARMFUL", "%u is afflicted by %s." },
		{ "AURAADDEDSELFHELPFUL", "You gain %s." },
		{ "AURAADDEDOTHERHELPFUL", "%u gains %s." },
		{ "AURAAPPLICATIONADDEDSELFHARMFUL", "You are afflicted by %s (%d)." },
		{ "AURAAPPLICATIONADDEDOTHERHARMFUL", "%u is afflicted by %s (%d)." },
		{ "AURAAPPLICATIONADDEDSELFHELPFUL", "You gain %s (%d)." },
		{ "AURAAPPLICATIONADDEDOTHERHELPFUL", "%u gains %s (%d)." },
		{ "PERIODICAURADAMAGESELFSELF", "You suffer %d %e damage from your %s." },
		{ "PERIODICAURADAMAGESELFOTHER", "%u suffers %d %e damage from your %s." },
		{ "PERIODICAURADAMAGEOTHERSELF", "You suffer %d %e damage from %u's %s." },
		{ "PERIODICAURADAMAGEOTHEROTHER", "%u suffers %d %e damage from %u's %s." },
		{ "PERIODICAURAHEALSELFSELF", "You gain %d health from %s." },
		{ "PERIODICAURAHEALSELFOTHER", "%u gains %d health from your %s." },
		{ "PERIODICAURAHEALOTHERSELF", "You gain %d health from %u's %s." },
		{ "PERIODICAURAHEALOTHEROTHER", "%u gains %d health from %u's %s." },
		{ "POWERGAINSELFSELF", "You gain %d %p from %s." },
		{ "POWERGAINSELFOTHER", "%u gains %d %p from %s." },
		{ "POWERGAINOTHERSELF", "You gain %d %p from %u's %s." },
		{ "POWERGAINOTHEROTHER", "%u gains %d %p from %u's %s." },
		{ "SPELLLOGABSORBSELFSELF", "You absorb your %s." },
		{ "SPELLLOGABSORBSELFOTHER", "Your %s is absorbed by %u." },
		{ "SPELLLOGABSORBOTHERSELF", "You absorb %u's %s." },
		{ "SPELLLOGABSORBOTHEROTHER", "%u's %s is absorbed by %u." },
	},
	GONE = {
		{ "AURAREMOVEDSELF", "%s fades from you." },
		{ "AURAREMOVEDOTHER", "%s fades from %u." },
	},
	BREAK = {
		{ "AURADISPELSELF", "Your %s is removed." },
		{ "AURADISPELOTHER", "%u's %s is removed." },
	},
	HIT = {
		{ "COMBATHITSELFOTHER", "You hit %u for %d." },
		{ "COMBATHITOTHERSELF", "%u hits you for %d." },
		{ "COMBATHITOTHEROTHER", "%u hits %u for %d." },
		{ "COMBATHITCRITSELFOTHER", "You crit %u for %d." },
		{ "COMBATHITCRITOTHERSELF", "%u crits you for %d." },
		{ "COMBATHITCRITOTHEROTHER", "%u crits %u for %d." },
		{ "COMBATHITSCHOOLSELFOTHER", "You hit %u for %d %e damage." },
		{ "COMBATHITSCHOOLOTHERSELF", "%u hits you for %d %e damage." },
		{ "COMBATHITSCHOOLOTHEROTHER", "%u hits %u for %d %e damage." },
		{ "COMBATHITCRITSCHOOLSELFOTHER", "You crit %u for %d %e damage." },
		{ "COMBATHITCRITSCHOOLOTHERSELF", "%u crits you for %d %e damage." },
		{ "COMBATHITCRITSCHOOLOTHEROTHER", "%u crits %u for %d %e damage." },
		{ "MISSEDSELFOTHER", "You miss %u." },
		{ "MISSEDOTHERSELF", "%u misses you." },
		{ "MISSEDOTHEROTHER", "%u misses %u." },
		{ "VSENVIRONMENTALDAMAGE_FIRE_SELF", "You suffer %d points of fire damage." },
		{ "VSENVIRONMENTALDAMAGE_FIRE_OTHER", "%u suffers %d points of fire damage." },
		{ "VSENVIRONMENTALDAMAGE_LAVA_SELF", "You lose %d health for swimming in lava." },
		{ "VSENVIRONMENTALDAMAGE_LAVA_OTHER", "%u loses %d health for swimming in lava." },
		{ "VSABSORBSELFOTHER", "You attack. %u absorbs all the damage." },
		{ "VSABSORBOTHERSELF", "%u attacks. You absorb all the damage." },
		{ "VSABSORBOTHEROTHER", "%u attacks. %u absorbs all the damage." },
		{ "VSBLOCKSELFOTHER", "You attack. %u blocks." },
		{ "VSBLOCKOTHERSELF", "%u attacks. You block." },
		{ "VSBLOCKOTHEROTHER", "%u attacks. %u blocks." },
		{ "VSDEFLECTSELFOTHER", "You attack. %u deflects." },
		{ "VSDEFLECTOTHERSELF", "%u attacks. You deflect." },
		{ "VSDEFLECTOTHEROTHER", "%u attacks. %u deflects." },
		{ "VSDODGESELFOTHER", "You attack. %u dodges." },
		{ "VSDODGEOTHERSELF", "%u attacks. You dodge." },
		{ "VSDODGEOTHEROTHER", "%u attacks. %u dodges." },
		{ "VSEVADESELFOTHER", "You attack. %u evades." },
		{ "VSEVADEOTHERSELF", "%u attacks. You evade." },
		{ "VSEVADEOTHEROTHER", "%u attacks. %u evades." },
		{ "VSIMMUNESELFOTHER", "You attack but %u is immune." },
		{ "VSIMMUNEOTHERSELF", "%u attacks but you are immune." },
		{ "VSIMMUNEOTHEROTHER", "%u attacks but %u is immune." },
		{ "VSPARRYSELFOTHER", "You attack. %u parries." },
		{ "VSPARRYOTHERSELF", "%u attacks. You parry." },
		{ "VSPARRYOTHEROTHER", "%u attacks. %u parries." },
		{ "VSRESISTSELFOTHER", "You attack. %u resists all the damage." },
		{ "VSRESISTOTHERSELF", "%u attacks. You resist all the damage." },
		{ "VSRESISTOTHEROTHER", "%u attacks. %u resists all the damage." },
	},
	DEATH = {
		{ "UNITDIESSELF", "You die." },
		{ "UNITDIESOTHER", "%u dies." },
		{ "UNITDESTROYEDOTHER", "%u is destroyed." },
		{ "SELFKILLOTHER", "You have slain %u!" },
		{ "PARTYKILLOTHER", "%u is slain by %u!" },
	},
	SPELL = {
		{ "SPELLCASTSELFSTART", "You begin to cast %s." },
		{ "SPELLCASTOTHERSTART", "%u begins to cast %s." },
		{ "SPELLPERFORMSELFSTART", "You begin to perform %s." },
		{ "SPELLPERFORMOTHERSTART", "%u begins to perform %s." },
		{ "SPELLCASTGOSELF", "You cast %s." },
		{ "SPELLCASTGOOTHER", "%u casts %s." },
		{ "SPELLCASTGOSELFTARGETTED", "You cast %s on %u." },
		{ "SPELLCASTGOOTHERTARGETTED", "%u casts %s on %u." },
		{ "SPELLPERFORMGOSELF", "You perform %s." },
		{ "SPELLPERFORMGOOTHER", "%u performs %s." },
		{ "SPELLPERFORMGOSELFTARGETTED", "You perform %s on %u." },
		{ "SPELLPERFORMGOOTHERTARGETTED", "%u performs %s on %u." },
		{ "SIMPLECASTSELFSELF", "You cast %s." },
		{ "SIMPLECASTSELFOTHER", "You cast %s on %u." },
		{ "SIMPLECASTOTHERSELF", "%u casts %s on you." },
		{ "SIMPLECASTOTHEROTHER", "%u casts %s on %u." },
		{ "SIMPLEPERFORMSELFSELF", "You perform %s." },
		{ "SIMPLEPERFORMSELFOTHER", "You perform %s on %u." },
		{ "SIMPLEPERFORMOTHERSELF", "%u performs %s on you." },
		{ "SIMPLEPERFORMOTHEROTHER", "%u performs %s on %u." },
		{ "SPELLLOGSELFSELF", "Your %s hits you for %d." },
		{ "SPELLLOGSELFOTHER", "Your %s hits %u for %d." },
		{ "SPELLLOGOTHERSELF", "%u's %s hits you for %d." },
		{ "SPELLLOGOTHEROTHER", "%u's %s hits %u for %d." },
		{ "SPELLLOGCRITSELFSELF", "Your %s crits you for %d." },
		{ "SPELLLOGCRITSELFOTHER", "Your %s crits %u for %d." },
		{ "SPELLLOGCRITOTHERSELF", "%u's %s crits you for %d." },
		{ "SPELLLOGCRITOTHEROTHER", "%u's %s crits %u for %d." },
		{ "SPELLLOGSCHOOLSELFSELF", "Your %s hits you for %d %e damage." },
		{ "SPELLLOGSCHOOLSELFOTHER", "Your %s hits %u for %d %e damage." },
		{ "SPELLLOGSCHOOLOTHERSELF", "%u's %s hits you for %d %e damage." },
		{ "SPELLLOGSCHOOLOTHEROTHER", "%u's %s hits %u for %d %e damage." },
		{ "SPELLLOGCRITSCHOOLSELFSELF", "Your %s crits you for %d %e damage." },
		{ "SPELLLOGCRITSCHOOLSELFOTHER", "Your %s crits %u for %d %e damage." },
		{ "SPELLLOGCRITSCHOOLOTHERSELF", "%u's %s crits you for %d %e damage." },
		{ "SPELLLOGCRITSCHOOLOTHEROTHER", "%u's %s crits %u for %d %e damage." },
		{ "SPELLBLOCKEDSELFOTHER", "Your %s was blocked by %u." },
		{ "SPELLBLOCKEDOTHERSELF", "%u's %s was blocked." },
		{ "SPELLBLOCKEDOTHEROTHER", "%u's %s was blocked by %u." },
		{ "SPELLDEFLECTEDSELFSELF", "You deflected your %s." },
		{ "SPELLDEFLECTEDSELFOTHER", "Your %s was deflected by %u." },
		{ "SPELLDEFLECTEDOTHERSELF", "%u's %s was deflected." },
		{ "SPELLDEFLECTEDOTHEROTHER", "%u's %s was deflected by %u." },
		{ "SPELLDODGEDSELFSELF", "You dodged your %s." },
		{ "SPELLDODGEDSELFOTHER", "Your %s was dodged by %u." },
		{ "SPELLDODGEDOTHERSELF", "%u's %s was dodged." },
		{ "SPELLDODGEDOTHEROTHER", "%u's %s was dodged by %u." },
		{ "SPELLEVADEDSELFSELF", "You evaded your %s." },
		{ "SPELLEVADEDSELFOTHER", "Your %s was evaded by %u." },
		{ "SPELLEVADEDOTHERSELF", "%u's %s was evaded." },
		{ "SPELLEVADEDOTHEROTHER", "%u's %s was evaded by %u." },
		{ "SPELLIMMUNESELFSELF", "Your %s failed.  You are immune." },
		{ "SPELLIMMUNESELFOTHER", "Your %s failed. %u is immune." },
		{ "SPELLIMMUNEOTHERSELF", "%u's %s failed. You are immune." },
		{ "SPELLIMMUNEOTHEROTHER", "%u's %s fails. %u is immune." },
		{ "SPELLMISSSELFSELF", "Your %s misses you." },
		{ "SPELLMISSSELFOTHER", "Your %s missed %u." },
		{ "SPELLMISSOTHERSELF", "%u's %s misses you." },
		{ "SPELLMISSOTHEROTHER", "%u's %s missed %u." },
		{ "SPELLPARRIEDSELFSELF", "You parried your %s." },
		{ "SPELLPARRIEDSELFOTHER", "Your %s is parried by %u." },
		{ "SPELLPARRIEDOTHERSELF", "%u's %s was parried." },
		{ "SPELLPARRIEDOTHEROTHER", "%u's %s was parried by %u." },
		{ "SPELLREFLECTSELFSELF", "You reflected your %s." },
		{ "SPELLREFLECTSELFOTHER", "Your %s is reflected back by %u." },
		{ "SPELLREFLECTOTHERSELF", "You reflect %u's %s." },
		{ "SPELLREFLECTOTHEROTHER", "%u's %s is reflected back by %u." },
		{ "SPELLRESISTSELFSELF", "You resisted your %s." },
		{ "SPELLRESISTSELFOTHER", "Your %s was resisted by %u." },
		{ "SPELLRESISTOTHERSELF", "%u's %s was resisted." },
		{ "SPELLRESISTOTHEROTHER", "%u's %s was resisted by %u." },
		{ "PROCRESISTSELFSELF", "You resist your %s." },
		{ "PROCRESISTSELFOTHER", "%u resists your %s." },
		{ "PROCRESISTOTHERSELF", "You resist %u's %s." },
		{ "PROCRESISTOTHEROTHER", "%u resists %u's %s." },
		{ "HEALEDSELFSELF", "Your %s heals you for %d." },
		{ "HEALEDSELFOTHER", "Your %s heals %u for %d." },
		{ "HEALEDOTHERSELF", "%u's %s heals you for %d." },
		{ "HEALEDOTHEROTHER", "%u's %s heals %u for %d." },
		{ "HEALEDCRITSELFSELF", "Your %s critically heals you for %d." },
		{ "HEALEDCRITSELFOTHER", "Your %s critically heals %u for %d." },
		{ "HEALEDCRITOTHERSELF", "%u's %s critically heals you for %d." },
		{ "HEALEDCRITOTHEROTHER", "%u's %s critically heals %u for %d." },
		{ "SPELLINTERRUPTSELFOTHER", "You interrupt %u's %s." },
		{ "SPELLINTERRUPTOTHERSELF", "%u interrupts your %s." },
		{ "SPELLINTERRUPTOTHEROTHER", "%u interrupts %u's %s." },
		{ "SPELLPOWERDRAINSELFSELF", "Your %s drains %d %p from you." },
		{ "SPELLPOWERDRAINSELFOTHER", "Your %s drains %d %p from %u." },
		{ "SPELLPOWERDRAINOTHERSELF", "%u's %s drains %d %p from you." },
		{ "SPELLPOWERDRAINOTHEROTHER", "%u's %s drains %d %p from %u." },
		{ "SPELLSPLITDAMAGESELFOTHER", "Your %s causes %u %d damage." },
		{ "SPELLSPLITDAMAGEOTHERSELF", "%u's %s causes you %d damage." },
		{ "SPELLSPLITDAMAGEOTHEROTHER", "%u's %s causes %u %d damage." },
		{ "IMMUNESPELLSELFSELF", "You are immune to your %s." },
		{ "IMMUNESPELLSELFOTHER", "%u is immune to your %s." },
		{ "IMMUNESPELLOTHERSELF", "You are immune to %u's %s." },
		{ "IMMUNESPELLOTHEROTHER", "%u is immune to %u's %s." },
		{ "IMMUNEDAMAGECLASSSELFOTHER", "%u is immune to your %e damage." },
		{ "IMMUNEDAMAGECLASSOTHERSELF", "You are immune to %u's %e damage." },
		{ "IMMUNEDAMAGECLASSOTHEROTHER", "%u is immune to %u's %e damage." },
		{ "DISPELFAILEDSELFSELF", "You fail to dispel your %s." },
		{ "DISPELFAILEDSELFOTHER", "You fail to dispel %u's %s." },
		{ "DISPELFAILEDOTHERSELF", "%u fails to dispel your %s." },
		{ "DISPELFAILEDOTHEROTHER", "%u fails to dispel %u's %s." },
		{ "SPELLEXTRAATTACKSSELF", "You gain %d extra attacks through %s." },
		{ "SPELLEXTRAATTACKSOTHER", "%u gains %d extra attacks through %s." },
		{ "SPELLEXTRAATTACKSSELF_SINGULAR", "You gain %d extra attack through %s." },
		{ "SPELLEXTRAATTACKSOTHER_SINGULAR", "%u gains %d extra attack through %s." },
		{ "SPELLDURABILITYDAMAGESELFOTHER", "You cast %s on %u: %i damaged." },
		{ "SPELLDURABILITYDAMAGEOTHERSELF", "%u casts %s on you: %i damaged." },
		{ "SPELLDURABILITYDAMAGEOTHEROTHER", "%u casts %s on %u: %i damaged." },
		{ "INSTAKILLSELF", "You are killed by %s." },
		{ "INSTAKILLOTHER", "%u is killed by %s." },
	},}

-- what the client adds after a line of damage
local TRAILERS = {
	ABSORB_TRAILER = " (%d absorbed)",
	BLOCK_TRAILER = " (%d blocked)",
	RESIST_TRAILER = " (%d resisted)",
	CRUSHING_TRAILER = " (crushing)",
	GLANCING_TRAILER = " (glancing)",
	VULNERABLE_TRAILER = " (+%d vulnerability bonus)",
}

local SCHOOLS = { [0] = "Physical", "Holy", "Fire", "Nature", "Frost", "Shadow", "Arcane" }
-- as the client writes them in its combat log: from its Resistances.dbc, not from its GlobalStrings
-- (seen in game: "Sombra", where SPELL_SCHOOL5_CAP is "Sombras")
local OWN_SCHOOLS = {
	koKR = { [0] = "물리", "신성", "화염", "자연", "냉기", "암흑", "비전" },
	frFR = { [0] = "Physique", "Sacré", "Feu", "Nature", "Givre", "Ombre", "Arcanes" },
	deDE = { [0] = "Körperlich", "Heilig", "Feuer", "Natur", "Frost", "Schatten", "Arkan" },
	zhCN = { [0] = "物理", "神圣", "火焰", "自然", "冰霜", "暗影", "奥术" },
	ruRU = { [0] = "Оружие", "Свет", "Огонь", "Природа", "Лед", "Тьма", "Тайная магия" },
	esES = { [0] = "Física", "Sagrado", "Fuego", "Naturaleza", "Hielo", "Sombra", "Arcano" },
	ptBR = { [0] = "Física", "Sagrado", "Fogo", "Natureza", "Gelo", "Sombra", "Arcano" },
}
OWN_SCHOOLS.esMX = OWN_SCHOOLS.esES

-- event -> kind of its lines (the first that fits)
local KINDS = {
	{ "_AURA_GONE_", "GONE" },
	{ "_BREAK_AURA", "BREAK" },
	{ "^CHAT_MSG_SPELL_PERIODIC_", "AURA" },
	{ "^CHAT_MSG_SPELL_", "SPELL" },
	{ "^CHAT_MSG_COMBAT_.+_DEATH$", "DEATH" },
	{ "^CHAT_MSG_COMBAT_.+_HITS$", "HIT" },
	{ "^CHAT_MSG_COMBAT_.+_MISSES$", "HIT" },
	{ "^CHAT_MSG_MONSTER_", "YELL" }, -- (the server's own texts: YellTexts.lua)
	{ "^CHAT_MSG_RAID_BOSS_", "YELL" },
}

local function plain(text)
	return (string.gsub(text, "([%(%)%.%+%-%*%?%[%]%^%$%%])", "%%%1"))
end

-- "%2$s frappe %1$s." -> { "", " frappe ", "." } and the number of the argument between each
local function cut(sentence)
	local texts, args, from = {}, {}, 1
	while true do
		local s, e, number = string.find(sentence, "%%(%d*)%$?[a-z]", from)
		if not s then break end
		table.insert(texts, string.sub(sentence, from, s - 1))
		table.insert(args, tonumber(number) or table.getn(args) + 1)
		from = e + 1
	end
	table.insert(texts, string.sub(sentence, from))
	return texts, args
end

-- The client's sentences are taken when BigWigs loads: Cursive changes some of them afterwards.
local own = {}
for _, sentences in pairs(ENGLISH) do
	for _, sentence in ipairs(sentences) do own[sentence[1]] = getglobal(sentence[1]) end
end

-- One way the client writes a line, and what it says in English (several, when the client has the same
-- sentence for "begins to cast" and "begins to perform").
local function newForm(sentence, english)
	local form = { english = {}, roles = {}, length = 0 }
	-- (a client without sentences of its own: the English ones, with translated names)
	form.native = string.gsub(sentence, "%%%d*%$?[a-z]", "%%") == string.gsub(english, "%%[a-z]", "%%")
	form.texts, form.args = cut(sentence)
	local count = table.getn(form.args)
	local englishTexts = cut(english)
	if table.getn(englishTexts) ~= count + 1 then return nil end -- (not the sentence we know)
	local n, seen = 0, {}
	for role in string.gfind(english, "%%([a-z])") do
		n = n + 1
		form.roles[n] = role
		if role == "s" then form.spell = n end
	end
	local pattern, names = "^", 0
	local shortest = "^" -- (its first names as short as they can be)
	for i = 1, count do
		local role = form.roles[form.args[i]]
		if not role or seen[form.args[i]] then return nil end
		seen[form.args[i]] = true
		if role ~= "d" then names = names + 1 end
		if i > 1 and form.texts[i] == "" and role ~= "d" and form.roles[form.args[i - 1]] ~= "d" then
			form.joined = i - 1 -- (two names with nothing between them: read as one, then parted)
		else
			pattern = pattern .. plain(form.texts[i]) .. (role == "d" and "(%d+)" or "(.+)")
			shortest = shortest .. plain(form.texts[i]) .. (role == "d" and "(%d+)" or i < count and "(..-)" or "(.+)")
		end
		form.length = form.length + string.len(form.texts[i])
	end
	local last = form.texts[count + 1]
	form.length = form.length + string.len(last)
	form.pattern = pattern .. plain(last)
	-- its longest words: looked for first, a line without them is not this sentence
	form.words = ""
	for _, text in ipairs(form.texts) do
		if string.len(text) > string.len(form.words) then form.words = text end
	end
	if last == "" and form.roles[form.args[count]] ~= "d" then form.pattern = form.pattern .. "$" end
	if names > 1 and form.spell and not form.joined then form.shortest = shortest .. string.sub(form.pattern, string.len(pattern) + 1) end
	return form
end

local spells, units, schools, trailers -- the client's names -> the English ones
local forms = {}                       -- kind -> its forms, the most precise sentence first

local function prepare()
	spells, units, schools, trailers = BigWigs:EnglishSpells(), BigWigs:EnglishMobs(), {}, {}
	-- a creature whose name the client does not have yet (Renataki's Ambush out of Vanish)
	for _, name in ipairs({ "UNKNOWN", "UNKNOWNOBJECT" }) do
		local unknown = getglobal(name)
		if unknown and not units[unknown] then units[unknown] = "Unknown" end
	end
	for i, school in pairs(SCHOOLS) do
		for _, kind in ipairs({ "_CAP", "_NAME" }) do
			local name = getglobal("SPELL_SCHOOL" .. i .. kind)
			if name then schools[name] = school end
		end
		local own = OWN_SCHOOLS[GetLocale()]
		if own then schools[own[i]] = school end
	end
	for name, english in pairs(TRAILERS) do
		local trailer = getglobal(name)
		if type(trailer) == "string" then
			table.insert(trailers, { "^" .. string.gsub(plain(trailer), "%%%%d", "(%%d+)"), english })
		end
	end
	for kind, sentences in pairs(ENGLISH) do
		local list, same = {}, {}
		local function add(sentence, english)
			local form = type(sentence) == "string" and newForm(sentence, english)
			if not form then return end
			-- (the same sentence may give its arguments in another order)
			local id = form.pattern .. table.concat(form.args, ",") .. table.concat(form.roles)
			if not same[id] then
				same[id] = form
				table.insert(list, form)
				form.order = table.getn(list)
			end
			for _, other in ipairs(same[id].english) do
				if other == english then return end
			end
			table.insert(same[id].english, english)
		end
		for _, sentence in ipairs(sentences) do
			local name, english = sentence[1], sentence[2]
			add(own[name], english)
			-- Cursive's own sentences are in English in every language
			if string.find(name, "^AURAAPPLICATIONADDED") then add(string.gsub(english, "%%[us]", "%%s"), english) end
		end
		table.sort(list, function(a, b)
			if a.length ~= b.length then return a.length > b.length end
			return a.order < b.order
		end)
		forms[kind] = list
	end
end

local function rest(line)
	local out = ""
	while line ~= "" do
		local found
		for _, trailer in ipairs(trailers) do
			local s, e, number = string.find(line, trailer[1])
			if s then
				out = out .. (number and string.format(trailer[2], number) or trailer[2])
				line = string.sub(line, e + 1)
				found = true
				break
			end
		end
		if not found then return nil end
	end
	return out
end

-- How sure is this reading of a line? What is known in it counts first (1000 each), then the length of
-- the spell's name. The second result: is everything known?
local function fit(form, values)
	local score, all = 0, true
	for n, role in ipairs(form.roles) do
		local value = values[n]
		if role == "s" then
			if spells[value] then score = score + 1000 + string.len(value) else all = false end
		elseif role == "u" or role == "e" then
			if role == "u" and units[value] or role == "e" and schools[value] then score = score + 1000 else all = false end
		end
	end
	return score, all
end

-- Some German sentences have nothing between a creature and its spell. Parts them where the spell is
-- known (the longest one, and with a creature that is known, if possible).
local function part(both, role1)
	local first, second
	for at = 2, string.len(both) do
		local byte = string.byte(both, at)
		if byte < 128 or byte >= 192 then -- (not inside a character: UTF-8)
			local a, b = string.sub(both, 1, at - 1), string.sub(both, at)
			if spells[role1 == "s" and a or b] then
				if units[role1 == "s" and b or a] then return a, b end
				if not first or role1 == "s" then first, second = a, b end
			end
		end
	end
	return first or both, second or ""
end

-- Two names can be cut in more than one way: "Maldición de Shazzrah de Shazzrah". Tries every way, and
-- keeps the one with a known spell, the most known creatures, and the longest name of a spell ("Chuva
-- de Fogo", not "Fogo").
local function cutAgain(form, msg)
	local texts, args, count = form.texts, form.args, table.getn(form.args)
	local values, best, bestScore, bestRest = {}, nil, 0, nil
	local function try(i, from)
		if i > count then
			local tail = rest(string.sub(msg, from))
			if not tail or not spells[values[form.spell]] then return end
			local score = fit(form, values)
			if score > bestScore then
				best, bestScore, bestRest = {}, score, tail
				for n = 1, count do best[n] = values[n] end
			end
			return
		end
		local n, text = args[i], texts[i + 1]
		if form.roles[n] == "d" then
			local _, e, number = string.find(msg, "^(%d+)", from)
			if e and string.sub(msg, e + 1, e + string.len(text)) == text then
				values[n] = number
				try(i + 1, e + 1 + string.len(text))
			end
		elseif text == "" and i == count then
			values[n] = string.sub(msg, from)
			try(i + 1, string.len(msg) + 1)
		else
			local at = from + 1
			while true do
				local s, e = string.find(msg, text, at, true)
				if not s then break end
				values[n] = string.sub(msg, from, s - 1)
				try(i + 1, e + 1)
				at = s + 1
			end
		end
	end
	if string.sub(msg, 1, string.len(texts[1])) == texts[1] then try(1, string.len(texts[1]) + 1) end
	return best, bestRest
end

local function namesOf(role, value)
	local names = value
	if role == "u" then
		names = units[value] or value
	elseif role == "s" then
		names = spells[value] or value
	elseif role == "e" then
		names = schools[value] or value
	end
	return type(names) == "table" and names or { names }
end

local function write(form, values, tail)
	local lines = {}
	for _, english in ipairs(form.english) do
		local texts = cut(english)
		local starts = { texts[1] }
		for n, role in ipairs(form.roles) do
			local longer = {}
			for _, start in ipairs(starts) do
				for _, name in ipairs(namesOf(role, values[n])) do table.insert(longer, start .. name .. texts[n + 1]) end
			end
			starts = longer
		end
		for _, line in ipairs(starts) do table.insert(lines, line .. tail) end
	end
	return lines
end

-- the line in English: a list, with several lines when a name or a sentence of the client stands for
-- several English ones; nil when it is not one of the client's sentences
local function read(kind, msg)
	local best, bestScore, bestAll, lines
	for _, form in ipairs(forms[kind]) do
		-- (once found, only the other meanings of the same sentence are looked for)
		if not bestAll or form.pattern == best.pattern then
			local s, e, a, b, c, d, f
			if string.find(msg, form.words, 1, true) then s, e, a, b, c, d, f = string.find(msg, form.pattern) end
			local tail = s and rest(string.sub(msg, e + 1))
			if tail then
				local values, got = {}, { a, b, c, d, f }
				if form.joined then
					local i = form.joined
					local one, two = part(got[i], form.roles[form.args[i]])
					got[i] = one
					table.insert(got, i + 1, two)
				end
				for i, n in ipairs(form.args) do values[n] = got[i] end
				-- are the names cut in the only possible way?
				if form.shortest then
					local _, _, a2, b2, c2, d2, f2 = string.find(msg, form.shortest)
					if a2 ~= a or b2 ~= b or c2 ~= c or d2 ~= d or f2 ~= f then
						local again, againTail = cutAgain(form, msg)
						if again then values, tail = again, againTail end
					end
				end
				local score, all = fit(form, values)
				if best and form.pattern == best.pattern then
					if score >= bestScore then
						for _, line in ipairs(write(form, values, tail)) do table.insert(lines, line) end
					end
				elseif not best or score > bestScore then
					best, bestScore, bestAll = form, score, all
					lines = write(form, values, tail)
				end
			end
		end
	end
	if lines and best.native then lines.native = true end
	return lines
end

-- The English line, from the last one read (several modules get the same).
local lastMsg, lastKind, lastLines
local function linesOf(kind, msg)
	if not spells then prepare() end
	if msg == lastMsg and kind == lastKind then return lastLines end
	lastMsg, lastKind = msg, kind
	lastLines = read(kind, msg) or false
	return lastLines
end

-- The texts a module looks for, in English. Those it has in the client's language for lines of the combat log
-- are dropped, now that these lines come in English: most were not what the client writes. Its
-- translated yells and emotes stay.
local COMBAT_WORDS = { "afflicted by", "gains? ", "gain%.%? ", " fade", "begins? to cast ", "begins? to perform ",
	" casts? ", " performs? ", "hits? ", "hits?$", "You lose ", "its%? ", "crits? ", "crits$", " miss", " was [a-z]+ed", "resist", "suffers? ", "immune",
	" fails", " failed", " fail$", "interrupt", "absorb", "reflect", " dies", "You die", " heals", "is removed", "'s [A-Z]", "damage", "attack" }
local texts, ownTexts = {}, {}
local function textsOf(module)
	local english = texts[module]
	if english == nil then
		english = false
		local L = AceLibrary("AceLocale-2.2"):new("BigWigs" .. (module.translatedName or module:ToString()))
		local ok, _, now = pcall(L.GetIterator, L)
		if ok then
			english = now
			-- (without a translation, what is behind is the library itself)
			local behind = getmetatable(now) and getmetatable(now).__index
			if type(behind) == "table" and not rawget(behind, "GetIterator") then
				english = behind
				ownTexts[module] = {}
				for key, text in pairs(behind) do
					if type(text) == "string" and rawget(now, key) and BigWigs:IsCombatText(key, text) then
						now[key] = nil
						rawset(L, key, nil)
					elseif type(rawget(now, key)) == "string" and string.find(string.lower(key), "trigger") then
						ownTexts[module][key] = now[key]
					end
				end
			end
		end
		-- (only what it looks for: its bars and messages would match anything)
		texts[module] = {}
		for key, text in pairs(english or {}) do
			if type(text) == "string" and string.find(string.lower(key), "trigger") then texts[module][key] = text end
		end
	end
	return texts[module]
end

-- Is this English text of a module (its key, the text) one that is looked for in the combat log?
function BigWigs:IsCombatText(key, text)
	if not string.find(string.lower(key), "trigger") and not string.find(key, "^subString") then return false end
	if string.find(text, "!", 1, true) then return false end -- (a yell)
	if BigWigs:EnglishSpells()[text] then return true end -- (a spell's name alone)
	for _, word in ipairs(COMBAT_WORDS) do
		if string.find(text, word) then return true end
	end
	return false
end

local function matches(list, line)
	for _, text in pairs(list or {}) do
		if type(text) == "string" and text ~= "" then
			if line == text then return true end
			-- (pcall: a bar's text is not always a valid pattern)
			local ok, found = pcall(string.find, line, text)
			if ok and found then return true end
		end
	end
	return false
end

-- A yell or an emote, in English; nil when it is not one of those a module waits for.
local yells, namedYells
local function yellOf(msg)
	if not yells then
		yells, namedYells = BigWigs:EnglishYells(), {}
		for text, english in pairs(yells) do
			local s, e = string.find(text, "%$[nN]")
			if s then
				local pattern = "^" .. plain(string.sub(text, 1, s - 1)) .. "(.+)" .. plain(string.sub(text, e + 1)) .. "$"
				table.insert(namedYells, { pattern, english })
			end
		end
	end
	if yells[msg] then return yells[msg] end
	for _, yell in ipairs(namedYells) do
		local _, _, name = string.find(msg, yell[1])
		if name then return (string.gsub(yell[2], "%$[nN]", function() return name end)) end
	end
end

-- What a module gets for this line of the combat log: the English one. A plugin, which may look for a
-- name in the client's language, gets the client's own line first, then the English one.
function BigWigs:EnglishLineFor(module, kind, msg)
	local english = textsOf(module)
	if kind == "YELL" then
		local yell = type(msg) == "string" and yellOf(msg)
		local own = ownTexts[module]
		if not yell or matches(own, msg) then return msg end
		-- (the module has its own translation of this yell, and it is not what the server says: it gets
		-- the words it waits for)
		for key, text in pairs(own or {}) do
			if matches({ english[key] }, yell) and not string.find(text, "(", 1, true) then
				return (string.gsub(text, "%%(%W)", "%1"))
			end
		end
		return yell
	end
	local lines = type(msg) == "string" and linesOf(kind, msg)
	if not lines then return msg end
	local line = lines[1]
	-- a name or a sentence with several meanings: the one this module knows
	if lines[2] then
		for _, other in ipairs(lines) do
			if matches(english, other) then
				line = other
				break
			end
		end
	end
	if line == msg then return msg end
	if kind ~= "DEATH" and not module:IsBossModule() then
		-- (a sentence that is in English on this client: only a name differs, it would be read twice)
		if lines.native then return msg end
		return msg, line
	end
	return line
end

-- the kind of lines of an event, nil when it is not one of the combat log
function BigWigs:CombatLineKind(event)
	for _, kind in ipairs(KINDS) do
		if string.find(event, kind[1]) then return kind[2] end
	end
end
