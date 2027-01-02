assert(BigWigs and BigWigsReload, "BigWigs not found!")

-- The bars of the fight after a disconnection (issue #206, part 2).
--
-- What this client saved is of no use then: the fight went on without it. The record Reload.lua would
-- have made is asked to the raid, and restored by the same code. One raider gives it, and a wrong bar is
-- still worse than none: in doubt nothing is restored.
--
-- The messages, on a prefix of their own (the older versions and the other forks drop it unread):
--   Q <format> <revision> <number> <locale>     who can tell? (number: tells this question from the others)
--   O <number> <boss>:<seconds>:<bars>;...      I can: the fights I am in, for how long, with how many bars
--   G <number> <raider>                         you, tell us
--   D <number> <part> <parts> <text>            the record
-- Everyone of the same revision with a fight they saw begin may offer it. They do so after a time drawn
-- at random, and not at all once two others have offered the same: 2 to 6 offers in a raid of 40. The
-- one who asks takes what most of them agree on. The others who came back meanwhile send no question of
-- their own: they hear the same record. Of two questions at the same moment, the one the server passed on
-- first counts. No answer from that raider: the next one.
--
-- No text of the client's language is sent: a bar is the name of its text in the translations of its
-- module, and what is in it (a player, a number). Times are counted from the moment the record is sent; the
-- way it takes is half the time from the G to the first D. Nothing received is run: a scheduled event is
-- the name of a method, looked for in a list.

local R = BigWigsReload
local parts = R.parts
local REF, pack, bossState = parts.REF, parts.pack, parts.bossState
local AceEvent = AceLibrary("AceEvent-2.0")
local L = AceLibrary("AceLocale-2.2"):new("BigWigs")

local PREFIX = "BWState"
local FORMAT = 1
local LOOK = 8 -- seconds after the login to see the raid fighting
local START = 1 -- the question leaves within this: those who come back together ask once
local OFFERS = 2 -- seconds during which the offers come
local LISTEN = 2.6 -- seconds they are waited for
local FIRST_PART, NEXT_PART = 3, 2 -- seconds without the record, or its next part: another raider is asked
local TRIES = 3 -- raiders asked for the record
local QUESTIONS = 2 -- when nobody answers
local ONE_QUESTION = 2 -- seconds after a question during which another one is not answered
local MAX_ASK = 25 -- seconds in all
local BOSS_NEAR = 5 -- seconds to see the boss in combat, with the record that has just come
-- Then he is far: nobody in sight targets him, and he is more than 100 yards away. He is waited for as long as it
-- takes to run back from the entrance of a raid to most bosses (840 yards at 7 yards per second). The record is
-- dropped, as it grows old unheard: a new one is asked once he is seen, and only of the fight the first one told of.
local BOSS_FAR = 120
local FAR_EVERY = .5 -- seconds between two looks
local FAR_ASKS = 3 -- records asked after the first: he may be seen, then lost again while it comes
local OUT_OF_COMBAT = 2 -- seconds without anyone fighting while he is waited for: it is over
local SAME_FIGHT = 5 -- seconds between the starts two raiders saw
local PART = 225 -- characters of the record in a message (255 at most with the prefix and the rest)
local PART_EVERY = .15 -- seconds between two parts
local MAX_PARTS = 40
local MAX_NODES, MAX_DEPTH = 4000, 10
local MAX_FIGHT = 7200 -- seconds
local GIVE_EVERY = 3 -- seconds between two records given by this client

local J = { sent = 0, bytes = 0 }
R.rejoin = J

local function split(words)
	local out = {}
	for word in string.gfind(words, "%S+") do out[word] = true end
	return out
end

------------------------------
--          The raid        --
------------------------------

local function inRaid(name)
	for i = 1, GetNumRaidMembers() do
		if UnitName("raid" .. i) == name then return true end
	end
	return false
end

local function send(text)
	J.sent, J.bytes = J.sent + 1, J.bytes + string.len(text) + string.len(PREFIX) + 1
	SendAddonMessage(PREFIX, text, "RAID")
end

-- From 0 to 1, not the same for two players even if their games, started together after a server cut, draw
-- the same numbers.
local function chance(salt)
	local name, sum = (UnitName("player") or "") .. (salt or ""), 7
	for i = 1, string.len(name) do sum = math.mod(sum * 131 + string.byte(name, i), 65521) end
	return math.mod(math.random() + math.mod(sum * 7919, 65521) / 65521, 1)
end

-- there and back to the server, in seconds
local function latency()
	local _, _, ms = GetNetStats()
	return math.min(math.max((tonumber(ms) or 0) / 1000, 0), 2)
end

local function bossModule(token)
	for _, module in BigWigs:IterateModules() do
		if module.bossSync == token and module:IsBossModule() then return module end
	end
end

local function hereAndNow(module)
	return BigWigs:ZoneIsTrigger(module, GetRealZoneText())
end

------------------------------
--    Texts to their names  --
------------------------------

-- The dictionary of a module: exact[text] = { which translations, key }; words: the same, by first letter,
-- for the texts made of several; formats: those with %s or %d in them.
local books = {}
local SPEC = "%%(%d*)(%$?)[%-%+ #0]*%d*%.?%d*([sdifg%%])"

local function source(module, which)
	if which == "L" then return AceLibrary("AceLocale-2.2"):new("BigWigs" .. module:ToString()) end
	if which == "C" then return L end
	if which == "B" then return AceLibrary("Babble-Boss-2.2") end
	if which == "Z" then return AceLibrary("Babble-Zone-2.2") end
	if which == "S" then return AceLibrary("Babble-Spell-2.3") end
end

-- its texts: the translated ones, and those in English for what is not
local function textsOf(from)
	local _, texts = from:GetIterator()
	local mt = getmetatable(texts)
	return texts, mt and mt.__index or {}
end

-- the names of the marks, given by the client
local MARKS = { "Star", "Circle", "Diamond", "Triangle", "Moon", "Square", "Cross", "Skull" }

-- the text of a key, nil: there is none
local function textOf(module, which, key)
	if which == "G" then return MARKS[tonumber(key)] and (getglobal("RAID_TARGET_" .. key) or MARKS[tonumber(key)]) or nil end
	local from = source(module, which)
	if not from then return nil end
	local texts, english = textsOf(from)
	local text = rawget(texts, key) or rawget(english, key)
	return type(text) == "string" and text or nil
end

-- "x%d: +%d%%" as a pattern, its number of values, how much of it is text, and the order of the values
local function patternOf(text)
	local out, at, n, order = "^", 1, 0, {}
	local plain = 0
	while true do
		local first, last, place, dollar, kind = string.find(text, SPEC, at)
		local piece = string.sub(text, at, (first or 0) - 1)
		plain = plain + string.len(piece)
		out = out .. string.gsub(piece, "(%p)", "%%%1")
		if not first then break end
		if kind == "%" then
			out = out .. "%%"
		else
			n = n + 1
			order[n] = dollar == "$" and tonumber(place) or n
			out = out .. (kind == "s" and "(.+)" or "(%-?[%d%.]+)")
		end
		at = last + 1
	end
	return out .. "$", n, plain, order
end

-- the same text may have several keys: a bar's own first, what is shown before what is read or set
local function rank(key)
	if string.find(key, "bar") then return 1 end
	if string.find(key, "^trigger") or string.find(key, "_name$") or string.find(key, "_desc$") or string.find(key, "_cmd$") or key == "cmd" then return 3 end
	return 2
end

local function book(module)
	local name = module:ToString()
	local b = books[name]
	if b then return b end
	b = { exact = {}, words = {}, formats = {}, code = {} }
	books[name] = b
	-- (the monsters it names in its file, in English for everyone)
	for _, list in ipairs({ module.wipemobs or "", module.markedMobs or "", module.enabletrigger or "" }) do
		if type(list) == "string" then list = { list } end
		for _, mob in pairs(list) do b.code[mob] = true end
	end
	for _, which in ipairs({ "L", "C", "B", "Z", "S" }) do
		local from = source(module, which)
		local keys, texts, english = {}, textsOf(from)
		for _, some in ipairs({ texts, english }) do
			for key, text in pairs(some) do
				if type(key) == "string" and type(text) == "string" and text ~= "" and (some == texts or rawget(texts, key) == nil) then table.insert(keys, key) end
			end
		end
		table.sort(keys, function(x, y)
			local a, c = rank(x), rank(y)
			if a ~= c then return a < c end
			return x < y
		end)
		for _, key in ipairs(keys) do
			local text = rawget(texts, key) or rawget(english, key)
			if not b.exact[text] then
				b.exact[text] = { which, key }
				if which == "L" and string.find(text, "%%[%d%.%$]*[sdifg]") and rank(key) < 3 then
					local pattern, n, plain, order = patternOf(text)
					if plain > 0 then table.insert(b.formats, { key = key, pattern = pattern, n = n, plain = plain, order = order }) end
				elseif (which == "L" and rank(key) < 3 or which == "B") and string.len(text) > 2 then
					local c = string.sub(text, 1, 1)
					b.words[c] = b.words[c] or {}
					table.insert(b.words[c], text)
				end
			end
		end
	end
	for i in ipairs(MARKS) do
		local text = textOf(module, "G", tostring(i))
		if not b.exact[text] then
			b.exact[text] = { "G", tostring(i) }
			local c = string.sub(text, 1, 1)
			b.words[c] = b.words[c] or {}
			table.insert(b.words[c], text)
		end
	end
	for _, list in pairs(b.words) do
		table.sort(list, function(x, y)
			if string.len(x) ~= string.len(y) then return string.len(x) > string.len(y) end
			return x < y
		end)
	end
	table.sort(b.formats, function(x, y)
		if x.plain ~= y.plain then return x.plain > y.plain end
		return x.key < y.key
	end)
	return b
end

local function isPlain(s) return not string.find(s, "[^\32-\126]") end

-- the names of the players of the raid, the longest first
local function rosterOf()
	local list, known = {}, {}
	for i = 1, GetNumRaidMembers() do
		local name = UnitName("raid" .. i)
		if name and not known[name] then
			known[name] = true
			table.insert(list, name)
		end
	end
	table.sort(list, function(a, c) return string.len(a) > string.len(c) end)
	return list, known
end

------------------------------
--         Writing          --
------------------------------

-- w: { out (list of texts), seen, nodes, module, now, roster, names, strict }. Each write* returns false when the
-- value can't be sent; what it wrote until then is taken back by the caller (mark, rewind).
local W = {}
local wmeta = { __index = W }

local function writer(module, now, strict)
	local roster, names = rosterOf()
	return setmetatable({ out = {}, seen = {}, count = 0, module = module, now = now, strict = strict, roster = roster, names = names }, wmeta)
end

function W:put(s) table.insert(self.out, s) end
function W:mark() return table.getn(self.out), self.count end
function W:rewind(n, count)
	for i = table.getn(self.out), n + 1, -1 do table.remove(self.out, i) end
	for token, at in pairs(self.seen) do
		if at > count then self.seen[token] = nil end
	end
	self.count = count
end

-- a piece with its length, or where it was written before
function W:piece(kind, s)
	local token = kind .. string.len(s) .. ":" .. s
	if string.len(token) > 6 then
		local at = self.seen[token]
		if at then return self:put("~" .. at .. ";") end
		self.count = self.count + 1
		self.seen[token] = self.count
	end
	self:put(token)
end

local function short(v)
	local s = string.format("%.2f", v)
	s = string.gsub(s, "%.?0+$", "")
	return s
end
function W:number(v)
	if v ~= v or math.abs(v) > 1e12 then return false end
	self:put("#" .. (v == math.floor(v) and string.format("%.0f", v) or short(v)) .. ";")
	return true
end
-- a GetTime(): from now. Zero and below is "never" in the modules.
function W:time(v)
	if v <= 0 then return self:number(v) end
	self:put("@" .. string.format("%.2f", math.max(v - self.now, -MAX_FIGHT)) .. ";")
	return true
end

-- a word of the code: the same for everyone
function W:code(s)
	if string.len(s) > 150 then return false end
	if self.names[s] then
		self:piece("n", s)
	elseif not isPlain(s) then
		return false
	elseif string.find(s, "^Interface\\Icons\\") then
		self:piece("I", string.sub(s, 17))
	else
		self:piece("\"", s)
	end
	return true
end

-- what is written on a bar or in a message
function W:text(s, depth)
	depth = depth or 0
	if string.len(s) > 200 or depth > 4 then return false end
	local b = book(self.module)
	local e = b.exact[s]
	if e then
		self:piece(e[1], e[2])
		return true
	end
	if self.names[s] or b.code[s] and isPlain(s) or string.find(s, "^0x%x+$") or not string.find(s, "[^%d%p%s]") and isPlain(s) then return self:code(s) end
	local n, count = self:mark()
	for _, f in ipairs(b.formats) do
		local found = { string.find(s, f.pattern) }
		if found[1] then
			local args, ok = {}, true
			for i = 1, f.n do args[f.order[i]] = found[i + 2] end
			self:piece("f", f.key)
			self:put(f.n .. "(")
			for i = 1, f.n do ok = ok and args[i] and self:text(args[i], depth + 1) end
			if ok then return true end
			self:rewind(n, count)
		end
	end
	-- several, one after the other
	local pieces, at, other, unknown = {}, 1, "", false
	local function rest()
		if other ~= "" then table.insert(pieces, { other, not string.find(other, "[^%d%p%s]") and "\"" or "'" }) end
		if string.find(other, "[^%d%p%s]") then unknown = true end
		other = ""
	end
	while at <= string.len(s) do
		local c, found, kind = string.sub(s, at, at), nil, nil
		-- (a word begins where another ends)
		if at == 1 or string.find(string.sub(s, at - 1, at - 1), "[%s%p%d]") or string.find(c, "[%s%p]") or other == "" then
			for _, name in ipairs(self.roster) do
				if string.sub(s, at, at + string.len(name) - 1) == name then found, kind = name, "n" break end
			end
			for _, word in ipairs(not found and b.words[c] or {}) do
				if string.sub(s, at, at + string.len(word) - 1) == word then found, kind = word, "L" break end
			end
		end
		if found then
			rest()
			table.insert(pieces, { found, kind })
			at = at + string.len(found)
		else
			other = other .. c
			at = at + 1
		end
	end
	rest()
	-- Not from the translations of Big Wigs: a word of the code, or one of the game's (a monster), which only
	-- a client of the same language reads.
	if unknown and self.strict or not isPlain(s) and unknown then return false end
	self:put("&" .. table.getn(pieces) .. "(")
	for _, p in ipairs(pieces) do
		if p[2] == "L" then
			self:piece(b.exact[p[1]][1], b.exact[p[1]][2])
		else
			self:piece(p[2], p[1])
		end
	end
	return true
end

-- how: { time = true or the name of a field, text = true }
local NONE = {}
function W:value(v, how, key, depth)
	how, depth = how or NONE, depth or 0
	local kind = type(v)
	if kind == "nil" then self:put("N") return true end
	if kind == "boolean" then self:put(v and "T" or "F") return true end
	if kind == "number" then
		if how.time == true or how.time and how.time == key then return self:time(v) end
		return self:number(v)
	end
	if kind == "string" then
		if how.text then return self:text(v) end
		return self:code(v)
	end
	if kind ~= "table" or depth > MAX_DEPTH - 2 then return false end
	local ref = v[REF]
	if ref == "module" then
		self:put("m")
		return true
	elseif ref == "ability" then
		self:put("a")
		return self:code(v.key) and self:value(v.need) and self:value(v.own) and self:value(v.me) and self:value(v.word) and self:value(v.wordNeed)
	elseif ref == "cast" then
		self:put("c")
		return self:code(v.key)
	elseif ref == "method" then
		self:put("M")
		return self:code(v.f)
	elseif ref == "global" then
		self:put("g")
		return self:code(v.o)
	elseif ref then
		return false
	end
	local n = table.getn(v)
	local whole = 0
	for _ in pairs(v) do whole = whole + 1 end
	while n > 0 and v[n] == nil do n = n - 1 end
	if whole == n and n > 0 then
		self:put("[")
		for i = 1, n do
			if not self:value(v[i], how, i, depth + 1) then return false end
		end
		self:put("]")
		return true
	end
	self:put("{")
	for k, x in pairs(v) do
		if how.without and how.without[k] then
			x = nil -- (the player's own)
		elseif type(k) == "number" then
			if not self:number(k) then return false end
		elseif how.text and (type(how.time) ~= "string" or v[how.time] == nil) then
			if not self:text(k) then return false end
		elseif not self:code(k) then
			return false
		end
		if x ~= nil and not self:value(x, how, k, depth + 1) then return false end
	end
	self:put("}")
	return true
end

local function hows(mark)
	if not mark or mark == "" then return NONE end
	local how = {}
	for word in string.gfind(mark, "%S+") do
		local _, _, field = string.find(word, "^time:(.+)$")
		local _, _, own = string.find(word, "^mine:(.+)$")
		if own then
			how.without = how.without or {}
			how.without[own] = true
		elseif field then how.time = field elseif word == "time" then how.time = true else how[word] = true end
	end
	return how
end

------------------------------
--   A fight, for another   --
------------------------------

-- the player's own, or worked out again by each client
local OWN_FIELDS = split("toldOnYou toldOnYouAt shownOnYou shelterWatch storedPlayerMarks initialPlayerMarks recentlyUsedMarks mobTexts mobTextsUntil countdowns sayCountdowns")
local OWN_EVENTS = split("CountdownTick SayCountdownTick PutCreatureMarks CheckForEngage CheckForWipe CheckForLastMobDeath")
-- What a scheduled event may call, besides the methods of the module's own file. Received ones are looked
-- for here too. The place of the text among the arguments, 0: none.
local METHODS = { Message = 2, Sound = 0, Bar = 2, IntervalBar = 2, ClickBar = 2, WarningSign = 0, MobSyncShow = 0, OnYou = 2,
	RemoveArea = 0, RemoveIcon = 0, Proximity = 0, RemoveProximity = 0, CancelScheduledEvent = 0,
	RestorePreviousRaidTargetForPlayer = 0, RestoreInitialRaidTargetForPlayer = 0 }
local EVENTS = { BigWigs_Message = 1, BigWigs_Sound = 0, BigWigs_StartBar = 2, BigWigs_StartIntervalBar = 2, BigWigs_StartCounterBar = 2,
	BigWigs_StartMonitorBar = 2, BigWigs_ShowWarningSign = 0, BigWigs_SendSync = 0, BigWigs_StopBar = 2 }
local ID_PREFIX = "ScheduledEventPrefix"
local ID_KINDS = { "Bar", "Message", "Sound", "Sync", "WarningSign", "MobSync" } -- (Core.lua)

local function ownMethod(module, name)
	return type(rawget(module, name)) == "function" and type(BigWigs.modulePrototype[name]) ~= "function" and type(AceEvent[name]) ~= "function"
		and not string.find(name, "[Tt]est") and name ~= "RegisterEvent"
end

local function fieldMark(module, name)
	return OWN_FIELDS[name] and "mine" or module.raidMarks and module.raidMarks[name] or nil
end

-- the same value as at the start of the session, for every player with this version?
local function same(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then return a == b end
	for k, v in pairs(a) do if not same(v, b[k]) then return false end end
	for k in pairs(b) do if a[k] == nil then return false end end
	return true
end

-- a list or table: only what changed since the file was loaded
function W:variable(v, how, first)
	if type(v) == "table" and not v[REF] and type(first) == "table" and next(first) ~= nil then
		local gone = {}
		for k in pairs(first) do if v[k] == nil then table.insert(gone, k) end end
		local changed = {}
		for k, x in pairs(v) do if how.time or not same(x, first[k]) then changed[k] = x end end
		self:put("d")
		return self:value(changed, how) and self:value(gone)
	end
	return self:value(v, how)
end

-- "RazuviousReady" of "RazuviousReadyUnderstudy 2", with raidMarks = { RazuviousReady = "text" }
local function idWithText(module, id)
	for name, mark in pairs(module.raidMarks or {}) do
		if hows(mark).text and string.len(id) > string.len(name) and string.sub(id, 1, string.len(name)) == name then return name end
	end
end

-- the prefix of a delayed alert's id has the name of the module and its text in it
function W:id(module, id)
	if not id then return self:value(nil) end
	for _, kind in ipairs(ID_KINDS) do
		local start = ID_PREFIX .. kind .. module:ToString()
		if string.sub(id, 1, string.len(start)) == start then
			local rest = string.sub(id, string.len(start) + 1)
			self:put("i")
			self:code(kind)
			if kind == "Bar" or kind == "Message" then return self:text(rest) end
			return self:code(rest)
		end
	end
	-- a name of the module's, then a text
	local start = idWithText(module, id)
	if start then
		self:put("j")
		return self:code(start) and self:text(string.sub(id, string.len(start) + 1))
	end
	return self:code(id)
end

local BAR_KINDS = { "BigWigs_StartBar", "BigWigs_StartIntervalBar", "BigWigs_StartCounterBar", "BigWigs_StartMonitorBar", "BigWigs_StartHPBar" }
local BAR_KIND = {}
for i, kind in ipairs(BAR_KINDS) do BAR_KIND[kind] = i end
-- the arguments after the text: where the color begins, and the text shown on a health bar
local COLOR_AT = { 3, 4, 3, 7, 3 }
local BAR_ARGS = 19

function W:bar(module, b)
	local kind = BAR_KIND[b.kind]
	if not kind or b.ability and (b.ability.me or fieldMark(module, b.ability.key) == "mine") then return false end
	self:put(tostring(kind))
	if not self:text(b.text) then return false end
	local color = COLOR_AT[kind]
	-- (the color this player chose is theirs)
	local ability = b.ability and parts.unpackValue(module, b.ability)
	local mine = ability and BigWigs:AbilitySetting(ability, "color")
	if not b.args[color] then mine = true end -- (the usual colors of this player)
	local none = 0
	for i = 1, BAR_ARGS + 1 do
		local v = b.args[i]
		if mine and i >= color and i <= color + 10 or i > BAR_ARGS then v = nil end
		if v == nil and i <= BAR_ARGS then
			none = none + 1
		else
			-- (most of them are nil: how many)
			if none > 0 then self:put("z" .. none .. ";") end
			none = 0
			if kind == 4 and i == 4 and type(v) == "string" then
				if not self:text(v) then return false end
			elseif i <= BAR_ARGS and not self:value(v) then
				return false
			end
		end
	end
	if not self:value(b.ability) or not self:value(b.click) or not self:value(b.shown, { text = true }) or not self:value(b.format)
		or not self:value(b.color) or not self:value(b.background) or not self:value(b.counted) then return false end
	if not self:value(b.time) or not self:value(b.starts, { time = true }) or not self:value(b.ends, { time = true })
		or not self:value(b.paused and true or nil) or not self:value(b.elapsed) then return false end
	local who = module.mobTexts and module.mobTexts[b.text]
	local ends = who and module.mobTextsUntil and module.mobTextsUntil[b.text]
	if who and (not string.find(who, "^0x%x+$") or ends and ends < self.now) then who, ends = nil, nil end
	return self:value(who) and self:value(ends, { time = true })
end

function W:event(module, e)
	local ref = e.event
	local text
	if type(ref) == "string" then
		text = EVENTS[ref]
	elseif ref[REF] == "method" and not OWN_EVENTS[ref.f] then
		text = METHODS[ref.f] or ownMethod(module, ref.f) and 0
	end
	if not text or e.id and (fieldMark(module, e.id) or fieldMark(module, string.gsub(e.id, "%d+$", ""))) == "mine" then return false end
	for i = 1, e.n do
		-- (told to this player, about them)
		if type(e.args[i]) == "table" and e.args[i][REF] == "ability" and (e.args[i].me or fieldMark(module, e.args[i].key) == "mine") then return false end
	end
	if not self:id(module, e.id) or not self:value(ref) or not self:time(e.time) or not self:value(e.again) then return false end
	self:number(e.n)
	-- (a method of the module's own may be given the text of a bar)
	local textual = { text = true }
	for i = 1, e.n do
		local v = e.args[i]
		local asText = type(v) == "string" and i == text
		if type(v) == "string" and type(ref) == "table" and not METHODS[ref.f] and not self.names[v] then
			local known = book(module).exact[v]
			asText = known and known[1] == "L" or e.id and idWithText(module, e.id)
		end
		if not self:value(v, asText and textual or nil) then return false end
	end
	return true
end

-- what differs from the start of the fight
local function changesOf(now, before)
	local gone, new = {}, {}
	for id in pairs(before or {}) do if now[id] == nil then table.insert(gone, id) end end
	for id, v in pairs(now) do if before and before[id] == nil then new[id] = v end end
	return gone, new
end

-- one fight; false and why: something that counts can't be told, and a fight half told is wrong
function W:fight(module, fight)
	self.module = module
	if not (self:code(module.bossSync) and self:value(fight.started) and self:code(fight.boss) and self:time(fight.engagedAt)) then return false, "head" end
	-- (a value that could not be saved, a player's own: each keeps theirs)
	for _, name in ipairs(fight.lost) do
		if not hows(fight.marks[name]).mine then return false, name end
	end
	self:put("{")
	for name, mark in pairs(fight.marks) do
		local how, v, first = hows(mark), fight.variables[name], module.variablesAtLoad[name]
		if not how.mine and (how.time or not same(v, first)) then
			self:code(name)
			if not self:variable(v, how, first) then return false, name end
		end
	end
	self:put("}{")
	for name, v in pairs(fight.fields) do
		local mark = fieldMark(module, name)
		if mark ~= "mine" then
			self:code(name)
			if not self:value(v, hows(mark)) then return false, name end
		end
	end
	self:put("}")
	if not self:value(fight.casts, { time = true }) then return false, "casts" end

	local at = module.atEngage or {}
	local function changes(now, before, how)
		local gone, new = changesOf(now, before)
		self:value(gone)
		self:put("{")
		for id, v in pairs(new) do
			local n, count = self:mark()
			if not v or not self:code(id) or not self:value(v, how) then self:rewind(n, count) end
		end
		self:put("}")
	end
	changes(fight.heard, at.heard)
	changes(fight.services.watch, at.watch)
	changes(fight.services.appear, at.appear, { time = "ends" })
	changes(fight.services.areas, at.areas)
	changes(fight.services.mobAreas, at.mobAreas)
	self:value((fight.services.proximity or false) ~= (at.proximity or false) and (fight.services.proximity or false) or nil)
	local records = fight.records or {}
	self:value(records.startTime, { time = true })
	self:value(records.pullTime, { time = true })

	-- what can't be told of these is only missing
	self:put("[")
	for _, b in ipairs(fight.bars) do
		local n, count = self:mark()
		if self:bar(module, b) then self.bars = (self.bars or 0) + 1 else
			self:rewind(n, count)
			table.insert(J.missing, "bar " .. b.text)
		end
	end
	self:put("][")
	for _, e in ipairs(fight.events) do
		local n, count = self:mark()
		if not self:event(module, e) then
			self:rewind(n, count)
			if not (type(e.event) == "table" and OWN_EVENTS[e.event.f]) then table.insert(J.missing, "event " .. tostring(e.id)) end
		end
	end
	self:put("]")
	return true
end

local function checksum(s)
	local a, b = 1, 0
	for i = 1, string.len(s) do
		a = math.mod(a + string.byte(s, i), 65521)
		b = math.mod(b + a, 65521)
	end
	return string.format("%04x%04x", b, a)
end

-- the modules of this client whose fight can be told, and since when
local function mine()
	local out = {}
	if not BigWigs:IsActive() or BigWigs:InTestMode() or not BigWigs:IsRaidFighting() then return out end
	for _, module in BigWigs:IterateModules() do
		if module.engaged and module.witness and module.engagedAt and module.bossSync and module:IsBossModule() and BigWigs:IsModuleActive(module)
			and hereAndNow(module) and not R:Holds(module) then
			local state = bossState(module)
			if state == "combat" or state == "none" then table.insert(out, module) end
		end
	end
	table.sort(out, function(a, b) return a.bossSync < b.bossSync end)
	return out
end

-- The record of these modules, nil: one can't be told. strict: for a client of another language.
function J:Write(modules, strict)
	self.missing = {}
	local now = GetTime()
	local w = writer(nil, now, strict)
	w:number(FORMAT)
	w:number(BigWigs.revision)
	w:code(GetLocale())
	w:number(math.floor(latency() * 1000))
	w:number(table.getn(modules))
	for _, module in ipairs(modules) do
		local ok, told, why = pcall(function() return w:fight(module, parts.saveFight(module)) end)
		if not ok or not told then
			self.why = module.bossSync .. ": " .. tostring(ok and why or told)
			BigWigs:DebugMessage("state: " .. self.why)
			return nil
		end
	end
	local text = table.concat(w.out)
	return text .. checksum(text), w.bars or 0
end

------------------------------
--         Reading          --
------------------------------

-- Every read* raises a text when what it finds is not what it should be; J:Read catches it.
local Rd = {}
local rmeta = { __index = Rd }
local BAD = {} -- well written, but unknown here: what it is in is dropped

function Rd:peek() return string.sub(self.s, self.at, self.at) end
function Rd:take(c)
	if string.sub(self.s, self.at, self.at) ~= c then error("expected " .. c, 0) end
	self.at = self.at + 1
end
function Rd:digits(stop)
	local _, last, n = string.find(self.s, "^(%-?%d*%.?%d*)" .. stop, self.at)
	n = tonumber(n)
	if not n then error("number", 0) end
	self.at = last + 1
	return n
end

function Rd:piece()
	local kind = self:peek()
	self.at = self.at + 1
	if kind == "~" then
		local p = self.seen[self:digits(";")]
		if not p then error("piece", 0) end
		return p[1], p[2]
	end
	local start = self.at - 1
	local n = self:digits(":")
	if n < 0 or n > 200 or n ~= math.floor(n) or self.at + n - 1 > string.len(self.s) then error("length", 0) end
	local s = string.sub(self.s, self.at, self.at + n - 1)
	self.at = self.at + n
	if self.at - start > 6 then table.insert(self.seen, { kind, s }) end
	return kind, s
end

local TEXTS = split("L C B Z S G")
function Rd:string(depth)
	local c = self:peek()
	if depth > MAX_DEPTH then error("depth", 0) end
	self.nodes = self.nodes + 1
	if self.nodes > MAX_NODES then error("too long", 0) end
	if c == "&" then
		self.at = self.at + 1
		local n, out, bad = self:digits("%("), "", nil
		if n < 0 or n > 40 then error("pieces", 0) end
		for i = 1, n do
			local s = self:string(depth + 1)
			if s == BAD then bad = true else out = out .. s end
		end
		return bad and BAD or out
	end
	local kind, s = self:piece()
	if kind == "\"" then
		return s
	elseif kind == "n" then
		return inRaid(s) and s or BAD
	elseif kind == "I" then
		return "Interface\\Icons\\" .. s
	elseif kind == "'" then
		return self.locale == GetLocale() and s or BAD
	elseif TEXTS[kind] then
		return textOf(self.module, kind, s) or BAD
	elseif kind == "f" then
		local n, args, bad = self:digits("%("), {}, nil
		if n < 1 or n > 6 then error("format", 0) end
		for i = 1, n do
			args[i] = self:string(depth + 1)
			bad = bad or args[i] == BAD
		end
		local format = textOf(self.module, "L", s)
		if bad or not format then return BAD end
		for i = 1, n do args[i] = tonumber(args[i]) or args[i] end
		local ok, text = pcall(string.format, format, args[1], args[2], args[3], args[4], args[5], args[6])
		return ok and text or BAD
	end
	error("kind " .. kind, 0)
end

local GLOBALS = split("BigWigs BigWigsBars BigWigsFrostBlast BigWigsProximity BigWigsThreat BigWigsAreas BigWigsWorldIcons")
function Rd:value(depth)
	depth = depth or 0
	self.nodes = self.nodes + 1
	if depth > MAX_DEPTH or self.nodes > MAX_NODES then error("too long", 0) end
	local c = self:peek()
	if c == "N" or c == "T" or c == "F" then
		self.at = self.at + 1
		if c == "T" then return true elseif c == "F" then return false end
		return nil
	elseif c == "#" or c == "@" then
		self.at = self.at + 1
		local n = self:digits(";")
		if math.abs(n) > 1e12 then error("number", 0) end
		if c == "#" then return n end
		if math.abs(n) > MAX_FIGHT then error("time", 0) end
		return self.base + n
	elseif c == "m" then
		self.at = self.at + 1
		return { [REF] = "module" }
	elseif c == "a" then
		self.at = self.at + 1
		local key, need, own, me, word, wordNeed = self:value(depth + 1), self:value(depth + 1), self:value(depth + 1), self:value(depth + 1), self:value(depth + 1), self:value(depth + 1)
		if type(key) ~= "string" then error("ability", 0) end
		for k in string.gfind(key, "[^+]+") do
			-- (an ability of this module: one of its options)
			if self.module.db.profile[k] == nil and not (self.module.abilities and self.module.abilities[k]) then return BAD end
		end
		-- (about a raider: not this player, as far as can be told)
		if me then return BAD end
		return { [REF] = "ability", key = key, need = need, own = own, me = me, word = word, wordNeed = wordNeed }
	elseif c == "c" then
		self.at = self.at + 1
		return { [REF] = "cast", key = self:string(depth + 1) }
	elseif c == "g" then
		self.at = self.at + 1
		local name = self:string(depth + 1)
		return GLOBALS[name] and { [REF] = "global", o = name } or BAD
	elseif c == "M" then
		self.at = self.at + 1
		local name = self:string(depth + 1)
		return (METHODS[name] or ownMethod(self.module, name)) and { [REF] = "method", f = name } or BAD
	elseif c == "[" then
		self.at = self.at + 1
		local out, n, bad = {}, 0, nil
		while self:peek() ~= "]" do
			n = n + 1
			local v = self:value(depth + 1)
			if v == BAD then bad = true end
			out[n] = v
		end
		self.at = self.at + 1
		return bad and BAD or out
	elseif c == "{" then
		self.at = self.at + 1
		local out, bad = {}, nil
		while self:peek() ~= "}" do
			local k = self:value(depth + 1)
			local v = self:value(depth + 1)
			if k == BAD or v == BAD then
				bad = true
			elseif type(k) ~= "string" and type(k) ~= "number" or k == REF then
				error("key", 0)
			else
				out[k] = v
			end
		end
		self.at = self.at + 1
		return bad and BAD or out
	end
	return self:string(depth)
end

function Rd:need(kind, optional)
	local v = self:value()
	if v == BAD or type(v) ~= kind and not (optional and v == nil) then error("a " .. kind, 0) end
	return v
end

-- names -> values, and for the variables what changed in a table. raw: what BAD stands for is left out
function Rd:named(raw)
	local out, changes = {}, {}
	self:take("{")
	while self:peek() ~= "}" do
		local name = self:value()
		if type(name) ~= "string" then error("name", 0) end
		local v
		if self:peek() == "d" then
			self.at = self.at + 1
			changes[name] = { set = self:need("table"), gone = self:need("table") }
		else
			v = self:value()
		end
		if v == BAD then
			if not raw then error("unknown: " .. name, 0) end
		else
			out[name] = v
			if v == nil then changes[name] = changes[name] or false end
		end
	end
	self.at = self.at + 1
	return out, changes
end

function Rd:bar()
	local kind = tonumber(self:peek())
	if not BAR_KINDS[kind or 0] then error("bar", 0) end
	self.at = self.at + 1
	local b, bad = { kind = BAR_KINDS[kind], args = {} }, nil
	local function read()
		local v = self:value()
		if v == BAD then bad = true return nil end
		return v
	end
	b.text = read()
	local i = 1
	while i <= BAR_ARGS do
		if self:peek() == "z" then
			self.at = self.at + 1
			local none = self:digits(";")
			if none < 1 or none > BAR_ARGS or none ~= math.floor(none) then error("arguments", 0) end
			i = i + none
		else
			b.args[i] = read()
			i = i + 1
		end
	end
	b.ability, b.click, b.shown, b.format, b.color, b.background, b.counted = read(), read(), read(), read(), read(), read(), read()
	b.time, b.starts, b.ends, b.paused, b.elapsed = read(), read(), read(), read(), read()
	b.who, b.whoUntil = read(), read()
	if bad then return nil end
	if type(b.text) ~= "string" or b.text == "" or b.ability ~= nil and (type(b.ability) ~= "table" or b.ability[REF] ~= "ability") then return nil end
	for i = 1, BAR_ARGS do if type(b.args[i]) == "table" then return nil end end
	for _, key in ipairs({ "click", "shown", "format", "color", "background", "who" }) do
		if b[key] ~= nil and type(b[key]) ~= "string" then return nil end
	end
	for _, key in ipairs({ "time", "starts", "ends", "elapsed", "whoUntil" }) do
		if b[key] ~= nil and type(b[key]) ~= "number" then return nil end
	end
	if not b.time or b.time <= 0 or b.time > MAX_FIGHT then return nil end
	-- the times and the icon, by kind
	local a = b.args
	local icon = kind == 2 and a[3] or kind == 4 and a[1] or a[2]
	if type(icon) ~= "string" or not string.find(icon, "^Interface\\") then return nil end
	if kind ~= 4 and (type(a[1]) ~= "number" or a[1] <= 0 or a[1] > 1e7) then return nil end
	if kind == 2 and type(a[2]) ~= "number" then return nil end
	if kind == 4 and (type(a[2]) ~= "string" or a[3] ~= nil and type(a[3]) ~= "string") then return nil end
	if b.paused then
		if not b.elapsed then return nil end
	elseif kind ~= 4 and (not b.starts or not b.ends or math.abs(b.ends - b.starts - b.time) > .1 or b.starts > self.base + 1) then
		return nil
	end
	return b
end

function Rd:event()
	local e, bad = { args = {} }, nil
	local function read()
		local v = self:value()
		if v == BAD then bad = true return nil end
		return v
	end
	if self:peek() == "i" then
		self.at = self.at + 1
		local kind, rest = read(), read()
		if type(kind) == "string" and type(rest) == "string" then
			e.id = ID_PREFIX .. kind .. self.module:ToString() .. rest
		else
			bad = true
		end
	elseif self:peek() == "j" then
		self.at = self.at + 1
		local start, rest = read(), read()
		if type(start) == "string" and type(rest) == "string" then e.id = start .. rest else bad = true end
	else
		e.id = read()
	end
	e.event, e.time, e.again = read(), read(), read()
	e.n = self:need("number")
	if e.n < 0 or e.n > 20 or e.n ~= math.floor(e.n) then error("arguments", 0) end
	for i = 1, e.n do e.args[i] = read() end
	if bad or e.id ~= nil and type(e.id) ~= "string" or type(e.time) ~= "number" then return nil end
	if type(e.event) == "string" then
		if not EVENTS[e.event] then return nil end
	elseif type(e.event) ~= "table" or e.event[REF] ~= "method" then
		return nil
	end
	if e.again ~= nil and (type(e.again) ~= "number" or e.again < .05 or e.again > MAX_FIGHT) then return nil end
	return e
end

local STATES = split("combat none")
function Rd:fight()
	local token = self:need("string")
	local module = bossModule(token)
	if not module then error("module", 0) end
	self.module = module
	local f = { module = module, lost = {} }
	f.started = self:value()
	f.boss = self:need("string")
	f.engagedAt = self:need("number")
	if not STATES[f.boss] or f.engagedAt > self.base + 1 or type(f.started) == "table" then error("head", 0) end
	f.variables, f.changes = self:named()
	f.fields = self:named()
	f.casts = self:need("table")
	for _, name in ipairs({ "heard", "watch", "appear", "areas", "mobAreas" }) do
		local gone = self:need("table")
		f[name] = { gone = gone, new = self:named(true) }
	end
	f.proximity = self:need("boolean", true)
	f.startTime, f.pullTime = self:need("number", true), self:need("number", true)
	f.bars, f.events = {}, {}
	self:take("[")
	while self:peek() ~= "]" do table.insert(f.bars, (self:bar() or false)) end
	self:take("]")
	self:take("[")
	while self:peek() ~= "]" do table.insert(f.events, (self:event() or false)) end
	self:take("]")
	return f
end

-- The fights of a record sent `base` ago on this client's clock; nil and why: it is not one.
function J:Read(text, base)
	local n = string.len(text)
	if n < 12 or checksum(string.sub(text, 1, n - 8)) ~= string.sub(text, n - 7) then return nil, "checksum" end
	local r = setmetatable({ s = string.sub(text, 1, n - 8), at = 1, seen = {}, nodes = 0, base = base }, rmeta)
	local fights = {}
	local ok, why = pcall(function()
		if r:need("number") ~= FORMAT or r:need("number") ~= BigWigs.revision then error("version", 0) end
		r.locale = r:need("string")
		fights.latency = r:need("number") / 1000
		local count = r:need("number")
		if count < 1 or count > 6 then error("fights", 0) end
		for i = 1, count do fights[i] = r:fight() end
		if r.at ~= n - 7 then error("end", 0) end
	end)
	if not ok then return nil, tostring(why) end
	return fights
end

------------------------------
--   As a record of our own --
------------------------------

local function copy(t)
	if type(t) ~= "table" then return t end
	local out = {}
	for k, v in pairs(t) do out[k] = copy(v) end
	return out
end

-- does this player want the bars and alerts of this ability?
local function isOn(module, ref)
	local known
	for key in string.gfind(ref.key, "[^+]+") do
		if module:IsOn(key) then return true end
		known = known or module.db.profile[key] ~= nil
	end
	return not known
end

-- Put together once OnEngage has run here: what is this player's own stays as it left it.
local function complete(module, f)
	local fight = { started = f.started, casts = f.casts, engagedAt = f.engagedAt, boss = f.boss, lost = {}, variables = {}, fields = {}, lostFields = {}, lostEvents = {} }

	local marks = {}
	for _, keep in ipairs(module.keptOnReload or {}) do
		keep(function(name, value, mark) marks[name] = mark or "" return value end)
	end
	for name in pairs(f.variables) do if marks[name] == nil then error("variable " .. name, 0) end end
	for name in pairs(f.changes) do if marks[name] == nil then error("variable " .. name, 0) end end
	for name, mark in pairs(marks) do
		local first, v = module.variablesAtLoad[name], f.variables[name]
		if hows(mark).mine then
			table.insert(fight.lost, name)
		elseif f.changes[name] then
			local t = copy(first)
			if type(t) ~= "table" then error("variable " .. name, 0) end
			for _, k in ipairs(f.changes[name].gone) do t[k] = nil end
			for k, x in pairs(f.changes[name].set) do t[k] = x end
			fight.variables[name] = t
		elseif v == nil and f.changes[name] == nil then
			fight.variables[name] = copy(first)
		else
			local kind = type(first)
			if (kind == "table" or kind == "number") and type(v) ~= kind and v ~= nil then error("variable " .. name, 0) end
			fight.variables[name] = v
		end
		for own in pairs(type(fight.variables[name]) == "table" and hows(mark).without or {}) do fight.variables[name][own] = nil end
	end

	for name, v in pairs(f.fields) do
		if fieldMark(module, name) == "mine" or not parts.isState(module, name, BAD) or BigWigs.modulePrototype[name] ~= nil
			or type(module[name]) == "function" or type(module[name]) == "table" and type(v) ~= "table" then error("field " .. name, 0) end
		fight.fields[name] = v
	end
	for name in pairs(OWN_FIELDS) do fight.lostFields[name] = true end
	for name, mark in pairs(module.raidMarks or {}) do
		if mark == "mine" then fight.lostFields[name] = true end
	end

	local at = module.atEngage
	local function changed(now, change)
		local out = {}
		for id, v in pairs(now) do out[id] = v end
		for _, id in ipairs(change.gone) do out[id] = nil end
		for id, v in pairs(change.new) do if out[id] == nil then out[id] = v end end
		return out
	end
	for event, handler in pairs(f.heard.new) do
		if type(handler) ~= "string" or handler ~= event and not ownMethod(module, handler) then f.heard.new[event] = nil end
	end
	fight.heard = changed(at.heard, f.heard)
	fight.services = { watch = changed(at.watch, f.watch), appear = changed(at.appear, f.appear), areas = changed(at.areas, f.areas),
		mobAreas = changed(at.mobAreas, f.mobAreas), debuffs = {}, marks = {} }
	fight.services.proximity = at.proximity
	if f.proximity ~= nil then fight.services.proximity = f.proximity or nil end

	fight.bars, fight.events = {}, {}
	for _, b in ipairs(f.bars) do
		if b and (not b.ability or isOn(module, b.ability)) then table.insert(fight.bars, b) end
	end
	for _, e in ipairs(f.events) do
		local wanted = e
		for i = 1, e and e.n or 0 do
			local a = e.args[i]
			if type(a) == "table" and a[REF] == "ability" and not isOn(module, a) then wanted = false end
		end
		if wanted then table.insert(fight.events, e) end
	end
	if f.startTime then
		fight.records = { name = module:ToString(), startTime = f.startTime, pullTime = f.pullTime or f.startTime, followed = true, health = {} }
	end
	return fight
end

-- once the bars and the events are there: the marks of the monsters, the countdowns this player asked for
local function after(module, fight, now)
	for _, b in ipairs(fight.bars) do
		if b.who then module:MobText(b.text, b.who, b.whoUntil and b.whoUntil - now) end
		if b.counted and b.ability and not b.paused and b.ends > now then
			local ability, ok = parts.unpackValue(module, b.ability)
			if ok then module:Countdown(b.text, b.ends - now, ability, type(b.counted) == "number" and b.counted or nil) end
		end
	end
end
local GIVER = { complete = complete, after = after }

------------------------------
--      Giving a record     --
------------------------------

local questions = {} -- number -> { by, at, due, heard = offers like mine, strict }
local giving -- the record being sent: { number, parts, next, at }
local gaveAt = -100

local function offerText(number, modules, bars)
	local list = {}
	for _, module in ipairs(modules) do
		table.insert(list, module.bossSync .. ":" .. math.floor(GetTime() - module.engagedAt) .. ":" .. bars)
	end
	return "O " .. number .. " " .. table.concat(list, ";")
end

local function parseOffer(text)
	local fights, n = {}, 0
	for part in string.gfind(text, "[^;]+") do
		local _, _, token, age, bars = string.find(part, "^([^:]+):(%d+):(%d+)$")
		age, bars = tonumber(age), tonumber(bars)
		if not age or age > MAX_FIGHT or n >= 6 then return nil end
		n = n + 1
		fights[token] = { age = age, bars = bars }
	end
	return n > 0 and fights or nil
end

-- does the offer tell of the same fights as these?
local function agrees(a, b)
	for token, f in pairs(a) do
		if not b[token] or math.abs(b[token].age - f.age) > SAME_FIGHT then return false end
	end
	for token in pairs(b) do if not a[token] then return false end end
	return true
end

-- Later is more likely than sooner, the more so the more they are: among 40, the first two are heard
-- before most of the others have spoken.
local function offerDelay(reloaded, number)
	local u = chance(number)
	local delay = OFFERS * math.log(1 + u * 31) / math.log(32)
	return reloaded and OFFERS / 2 + delay / 2 or delay
end

function J:HearQuestion(sender, rest)
	local _, _, format, revision, number, locale = string.find(rest, "^(%d+) (%d+) (%d+) (%a+)$")
	if tonumber(format) ~= FORMAT or tonumber(revision) ~= BigWigs.revision then return end
	self.heardAt = GetTime()
	if self.ask then self:HearOtherQuestion(number) end
	if questions[number] or giving then return end
	-- Of the questions of those who are back together, the first is answered. All hear them in the order the
	-- server passed them on: it is the first for them too.
	for _, q in pairs(questions) do
		if GetTime() - q.at < ONE_QUESTION then return end
	end
	local modules = mine()
	if not modules[1] then return end
	local reloaded = false
	for _, module in ipairs(modules) do reloaded = reloaded or module.witness == "reload" end
	questions[number] = { by = sender, at = GetTime(), due = GetTime() + offerDelay(reloaded, number), heard = 0, strict = locale ~= GetLocale() }
	self:Wake()
end

function J:HearOffer(sender, number, rest)
	self.heardAt = GetTime()
	local fights = parseOffer(rest)
	if not fights then return end
	local q = questions[number]
	if q and not q.offered then
		local own = {}
		for _, module in ipairs(mine()) do own[module.bossSync] = { age = GetTime() - module.engagedAt } end
		if agrees(fights, own) then q.heard = q.heard + 1 end
	end
	local a = self.ask
	if a and a.number == number and a.state == "listen" then a.offers[sender], a.offeredAt[sender] = fights, GetTime() end
end

local function offer(number, q)
	q.offered = true
	if q.heard >= 2 then return end
	local modules = mine()
	if not modules[1] then return end
	-- (written now to be sure that it can be, and with how many bars)
	local text, bars = J:Write(modules, q.strict)
	if not text or string.len(text) > PART * MAX_PARTS then return end
	send(offerText(number, modules, bars))
end

function J:Give(number, q)
	local now = GetTime()
	if giving or now - gaveAt < GIVE_EVERY then return end
	local text = self:Write(mine(), q.strict)
	if not text then return end
	gaveAt = now
	local list, at = {}, 1
	while at <= string.len(text) do
		local last = math.min(at + PART - 1, string.len(text))
		-- (not in the middle of a letter written on several bytes)
		while last < string.len(text) and string.byte(text, last + 1) >= 128 and string.byte(text, last + 1) < 192 do last = last - 1 end
		table.insert(list, string.sub(text, at, last))
		at = last + 1
	end
	giving = { number = number, parts = list, next = 1, at = now }
	self:GiveNext(now)
	self:Wake()
end

function J:GiveNext(now)
	while giving and now >= giving.at do
		local n = table.getn(giving.parts)
		send("D " .. giving.number .. " " .. giving.next .. " " .. n .. " " .. giving.parts[giving.next])
		giving.next, giving.at = giving.next + 1, giving.at + PART_EVERY
		if giving.next > n then giving = nil end
	end
end

------------------------------
--    Asking for a record   --
------------------------------

-- J.ask: { state, since (of the state), number, offers, asked = raiders already asked, tries }
--   look    is the raid fighting?
--   wait    the question leaves in a moment (due), once nobody else is being answered
--   listen  the offers come
--   chosen  a raider was asked; parts come
--   check   the record is there: is the boss still fought?
--   far     he was not seen: he is waited for, without a record. Seen: wait, listen, chosen, check again.
-- Kept from the first record then: J.ask.starts (boss -> when its fight began), farUntil, farAsks.

function J:EnterWorld()
	if self.entered then return end
	self.entered = true
	self.ask = { state = "look", since = GetTime(), start = GetTime(), asked = {}, tries = 0, questions = 0, pulls = {} }
	self:Wake()
end

-- A module does not start its fight while the raid is asked: those seen fighting have been at it for some
-- time. Nor, when the raid is in a fight that could not be restored, until it is over.
function J:Holds(module)
	local a = self.ask
	if a and a.restoring then return false end
	if self.kept and self.kept[module] then return true end
	if not a then return false end
	if a.state == "look" then return not R:IsBusy() and GetNumRaidMembers() > 0 and BigWigs:IsRaidFighting() or false end
	return true
end

function J:NotePull(module)
	local a = self.ask
	if a and not a.pulls[module] then a.pulls[module] = GetTime() end
end

function J:Forget(module, why)
	if self.kept then self.kept[module] = nil end
	local a = self.ask
	if not a then return end
	a.over = a.over or {}
	a.over[module] = true
end

-- The question is over. release: nobody knows of a fight: the modules start as before this file.
function J:Stop(why, release)
	local a = self.ask
	if not a then return end
	self.ask = nil
	self:StopRecorder()
	-- (the raid had told of a fight before: it is not one that begins)
	if a.starts then release = false end
	R.last = why
	BigWigs:DebugMessage("state: " .. why)
	if not release then
		-- (those told of by the raid only)
		self.kept = {}
		for module in pairs(a.fights or {}) do
			if not module.engaged and not (a.over and a.over[module]) then self.kept[module] = true end
		end
	else
		-- a pull heard while the question was open, and nobody could tell of it: started as far as it is
		for module, at in pairs(a.pulls) do
			if not module.engaged and GetTime() - at < 15 and BigWigs:IsRaidFighting() and hereAndNow(module) and not (a.over and a.over[module]) then
				parts.runLate(module, { { time = at, event = function() module:Engage() end, args = {} } }, GetTime(), true)
				if module.engaged then module.engagedAt = at end
			end
		end
	end
end

local function newNumber() return tostring(1 + math.floor(chance() * 99998)) end

function J:HearOtherQuestion(number)
	local a = self.ask
	-- one of those who came back with this player: the answer is for all. Two at the same time: the one the
	-- server passed on first (this player's own comes back to them too)
	if a.state == "wait" and a.fighting or a.state == "listen" and a.leads and not a.passedOn and a.tries == 0 then
		self:Listen(number, false)
	end
end

function J:Listen(number, leads)
	local a = self.ask
	a.number, a.offers, a.offeredAt, a.state, a.since = number, {}, {}, "listen", GetTime()
	-- (who only listens gives the other one the time to choose)
	a.leads, a.passedOn, a.patience = leads, nil, leads and 0 or 1 + chance()
end

-- what most of the raiders who offered agree on; the one with the most bars among them. nil: no majority
function J:Choose()
	local a = self.ask
	local best, bestVotes, bestBars, all = nil, 0, -1, 0
	for sender, fights in pairs(a.offers) do
		if inRaid(sender) then
			all = all + 1
			local votes, bars = 0, 0
			for _, others in pairs(a.offers) do if agrees(fights, others) then votes = votes + 1 end end
			for _, f in pairs(fights) do bars = bars + f.bars end
			if not a.asked[sender] and (votes > bestVotes or votes == bestVotes and (bars > bestBars or bars == bestBars and sender < best)) then
				best, bestVotes, bestBars = sender, votes, bars
			end
		end
	end
	if not best or bestVotes * 2 <= all then return nil, all end
	return best, all
end

local function knownFights(offers)
	local out = {}
	for _, fights in pairs(offers) do
		for token in pairs(fights) do
			local module = bossModule(token)
			if module and hereAndNow(module) then out[module] = true end
		end
	end
	return out
end

function J:NextRaider(now)
	local a = self.ask
	if not a.leads and not now then
		-- the one who asked for all has seen it too
		a.state, a.since = "listen", GetTime() - LISTEN
		return
	end
	local best = a.tries < TRIES and self:Choose() or nil
	if not best then return self:Stop(a.tries > 0 and "no record" or "no agreement") end
	a.tries, a.leads = a.tries + 1, true
	a.asked[best] = true
	a.giver, a.state, a.since, a.got, a.askedAt = best, "chosen", GetTime(), nil, GetTime()
	self:StartRecorder(a.fights)
	send("G " .. a.number .. " " .. best)
end

function J:HearChoice(sender, number, name)
	self.heardAt = GetTime()
	local q = questions[number]
	if q and name == UnitName("player") then
		if q.offered then self:Give(number, q) end
		questions[number] = nil
	end
	local a = self.ask
	-- (another who came back speaks for all: their choice is good if the offers heard here agree with it)
	if a and a.number == number and sender ~= UnitName("player") and (a.state == "listen" or a.state == "chosen" and not a.got) and a.offers[name] then
		a.fights = knownFights(a.offers)
		local best = self:Choose()
		if best and agrees(a.offers[name], a.offers[best]) then
			a.giver, a.state, a.since, a.got, a.askedAt = name, "chosen", GetTime(), nil, nil
			a.asked[name] = true
			self:StartRecorder(a.fights)
		end
	end
end

function J:HearPart(sender, number, rest)
	self.heardAt = GetTime()
	local a = self.ask
	if not a or a.number ~= number or a.state ~= "chosen" or sender ~= a.giver then return end
	local _, last, i, n = string.find(rest, "^(%d+) (%d+) ")
	i, n = tonumber(i), tonumber(n)
	if not i or n < 1 or n > MAX_PARTS or i > n then return self:NextRaider() end
	local now = GetTime()
	if i == 1 then
		-- on its way for half the time since the question; for who only listens, half of each one's delay
		local way
		if a.askedAt then way = (now - a.askedAt) / 2 else way = latency() end
		a.got = { n = n, count = 0, base = now - math.min(way, 2), first = now }
	end
	local got = a.got
	if not got or got.n ~= n or i ~= got.count + 1 then return self:NextRaider() end
	got.count, got[i], a.since = i, string.sub(rest, last + 1), now
	if i < n then return end
	local fights, why = self:Read(table.concat(got), got.base)
	-- (the giver heard until then what the server sent it: later lines are heard again here, see Restore)
	if not fights then
		BigWigs:DebugMessage("state: from " .. sender .. ": " .. why)
		self.refused = why
		return self:NextRaider()
	end
	-- the same fights as the raid agreed on (since when: at the time of the offer)
	local told = {}
	for _, f in ipairs(fights) do
		told[f.module.bossSync] = { age = a.offeredAt[sender] - f.engagedAt }
		if not hereAndNow(f.module) then return self:NextRaider() end
	end
	if not agrees(a.offers[sender], told) then return self:NextRaider() end
	-- asked again once the boss is in sight: not another try, nor another boss
	if a.starts then
		for _, f in ipairs(fights) do
			local start = a.starts[f.module]
			if not start or math.abs(start - f.engagedAt) > SAME_FIGHT then return self:Stop("another fight") end
		end
	end
	a.told = {}
	for i, f in ipairs(fights) do a.told[i] = f end
	a.read, a.state, a.since, a.cut = fights, "check", now, got.first - math.min(math.max(fights.latency, 0), 2)
	self:Check()
end

local function tell(module, giver)
	module:Message(string.format(L["%s: timers back, given by %s"], module.translatedName or module:ToString(), giver), "Core", true, false)
end

-- Is the boss still fought here? As after a /reload.
function J:Check()
	local a = self.ask
	local fighting, left = BigWigs:IsRaidFighting(), nil
	for i, f in ipairs(a.read) do
		if f then
			local state = fighting and bossState(f.module)
			if a.over and a.over[f.module] then
				a.read[i], a.why = false, "dead"
			elseif a.restored and a.restored[f.module] then
				a.read[i] = false -- (by the first record)
			elseif fighting and (state == "combat" or state ~= "dead" and f.boss == "none") then
				a.read[i] = false
				self:Restore(f)
			else
				a.why = not fighting and "over" or state == "dead" and "dead" or "boss"
				left = true
			end
		end
	end
	if not left then self:Stop(a.done and "given" or a.why or "error", false) end
end

-- The boss was not seen in time: wait for him.
function J:WaitFar(now)
	local a = self.ask
	if not a.starts then
		a.starts, a.farUntil, a.farAsks = {}, now + BOSS_FAR, 0
		for _, f in ipairs(a.told) do a.starts[f.module] = f.engagedAt end
	end
	self:StopRecorder()
	a.read, a.got, a.state, a.since, a.lookAt, a.quietSince, a.deadSince = nil, nil, "far", now, now, nil, nil
end

function J:LookFar(now)
	local a = self.ask
	if now < a.lookAt then return end
	a.lookAt = now + FAR_EVERY
	if not BigWigs:IsRaidFighting() then
		a.quietSince = a.quietSince or now
		if now - a.quietSince >= OUT_OF_COMBAT then self:Stop("over") end
		return
	end
	a.quietSince = nil
	local left, seen, dead = false, false, false
	for module in pairs(a.starts) do
		if not (a.over and a.over[module]) and not (a.restored and a.restored[module]) then
			local state = bossState(module)
			if not hereAndNow(module) then return self:Stop("zone") end
			left, seen, dead = true, seen or state == "combat", dead or state == "dead"
		end
	end
	-- (a dead add someone still targets is soon left)
	a.deadSince = dead and (a.deadSince or now) or nil
	if dead and now - a.deadSince >= BOSS_NEAR then return self:Stop("dead") end
	if not left then return self:Stop(a.done and "given" or "dead") end
	if now >= a.farUntil or a.farAsks >= FAR_ASKS then return self:Stop(a.done and "given" or "boss") end
	if not seen then return end
	a.farAsks = a.farAsks + 1
	a.start, a.asked, a.tries, a.questions = now, {}, 0, 0
	a.state, a.since, a.due = "wait", now, now + chance() * START
end

function J:Restore(f)
	local a, module = self.ask, f.module
	local started = debugprofilestop and debugprofilestop()
	a.restoring = true
	local ok, err = pcall(parts.restore, module, f, GIVER)
	a.restoring = nil
	if not ok then
		self.refused = tostring(err)
		BigWigs:DebugMessage("state: " .. module.bossSync .. ": " .. self.refused)
		if BigWigs:IsModuleActive(module) then
			module:Disengage()
			BigWigs:SetupModule(module:ToString())
		end
		return
	end
	self:Replay(module, a.cut)
	if started then R.cost = debugprofilestop() - started end
	if module.engaged then
		a.done = true
		a.restored = a.restored or {}
		a.restored[module] = true
		tell(module, a.giver)
	end
end

------------------------------
--  What came meanwhile     --
------------------------------

-- From the time the giver wrote the record to the time it is restored, what the modules hear would be lost:
-- a dead add not counted. It is noted, and heard again once restored, as late as it is.
local recorder
function J:StartRecorder(modules)
	for module in pairs(modules or {}) do
		if not BigWigs:IsModuleActive(module) then BigWigs:EnableModule(module:ToString(), true) end
	end
	if recorder then return end
	recorder = { heard = {}, n = 0 }
	local events = {}
	for module in pairs(modules or {}) do
		for event in pairs(parts.eventsOf(module)) do events[event] = true end
	end
	for event in pairs(events) do
		local name = event
		AceEvent.RegisterEvent(recorder, name, function(a1, a2, a3, a4, a5, a6, a7, a8, a9)
			if not recorder or recorder.n >= 3000 then return end
			recorder.n = recorder.n + 1
			recorder.heard[recorder.n] = { GetTime(), name, a1, a2, a3, a4, a5, a6, a7, a8, a9 }
		end)
	end
end

function J:StopRecorder()
	if not recorder then return end
	AceEvent.UnregisterAllEvents(recorder)
	recorder = nil
end

function J:Replay(module, from)
	local late = {}
	for i = 1, recorder and recorder.n or 0 do
		local entry = recorder.heard[i]
		if entry[1] > from then
			table.insert(late, { time = entry[1], args = {}, event = function()
				local objects = AceEvent.registry[entry[2]]
				local handler = objects and objects[module]
				if not module.engaged or not handler then return end
				if type(handler) == "string" then
					module[handler](module, entry[3], entry[4], entry[5], entry[6], entry[7], entry[8], entry[9], entry[10], entry[11])
				elseif type(handler) == "function" then
					handler(entry[3], entry[4], entry[5], entry[6], entry[7], entry[8], entry[9], entry[10], entry[11])
				end
			end })
		end
	end
	-- (runLate stops at 200)
	for first = 1, table.getn(late), 150 do
		local some = {}
		for i = first, math.min(first + 149, table.getn(late)) do table.insert(some, late[i]) end
		local ok, err = pcall(parts.runLate, module, some, GetTime(), true)
		if not ok then geterrorhandler()(err) end
	end
end

------------------------------
--         The clock        --
------------------------------

function J:Look(now)
	local a = self.ask
	if R:IsBusy() then
		a.since = now
		return
	end
	-- (the record of a /reload was good, or tells that the fight is over)
	if R.last and split("restored over dead zone raid off error")[R.last] then
		self.ask = nil
		return
	end
	if now - a.since > LOOK then return self:Stop("calm", true) end
	local zone = GetRealZoneText()
	if not zone or zone == "" or GetNumRaidMembers() == 0 or not BigWigs:IsRaidFighting() then return end
	if not parts.wake(zone) then return self:Stop("off", true) end
	local known
	for _, module in BigWigs:IterateModules() do
		if module:IsBossModule() and module.bossSync and hereAndNow(module) then known = true break end
	end
	if not known or BigWigs:InTestMode() then return self:Stop("zone", true) end
	-- this client has not seen the fight begin: it won't tell the others about it
	R.cameLate = true
	a.fighting, a.state, a.since, a.due = true, "wait", now, now + chance() * START
end

local cameLateAt = 0
function J:Update(now)
	for number, q in pairs(questions) do
		if not q.offered and now >= q.due then offer(number, q) end
		if now - q.at > 20 then questions[number] = nil end
	end
	if giving then self:GiveNext(now) end

	local a = self.ask
	if a and a.state == "look" then
		self:Look(now)
	elseif a then
		if a.state == "far" then
			self:LookFar(now)
		elseif now - a.start > MAX_ASK then
			self:Stop("too long")
		elseif not BigWigs:IsRaidFighting() and a.state ~= "check" then
			self:Stop("over", true)
		elseif a.state == "wait" then
			-- (someone is being answered: after them)
			if self.heardAt and now - self.heardAt < 1 then
				a.due = math.max(a.due, self.heardAt + 1 + chance() * START)
			elseif now >= a.due then
				self:Listen(newNumber(), true)
				a.questions = a.questions + 1
				send("Q " .. FORMAT .. " " .. BigWigs.revision .. " " .. a.number .. " " .. GetLocale())
			end
		elseif a.state == "listen" then
			if now - a.since >= LISTEN + a.patience then
				if next(a.offers) then
					a.fights = knownFights(a.offers)
					self:NextRaider(true)
				elseif a.questions < QUESTIONS then
					a.questions = a.questions + (a.leads and 0 or 1)
					a.state, a.since, a.due = "wait", now, now + chance() * START
				else
					self:Stop("nobody", true)
				end
			end
		elseif a.state == "chosen" then
			if now - a.since > (a.got and NEXT_PART or FIRST_PART) then self:NextRaider() end
		elseif a.state == "check" then
			self:Check()
			if self.ask and now - a.since > BOSS_NEAR then
				if a.why == "boss" then self:WaitFar(now) else self:Stop(a.why or "boss") end
			end
		end
	end

	if (R.cameLate or self.kept) and now - cameLateAt > 1 then
		cameLateAt = now
		if not self.ask and not BigWigs:IsRaidFighting() then R.cameLate, self.kept = nil, nil end
	end
	if not self.ask and not giving and not next(questions) and not R.cameLate and not self.kept then self.frame:Hide() end
end

local HEAR = {
	Q = function(sender, rest) J:HearQuestion(sender, rest) end,
	O = function(sender, rest)
		local _, _, number, text = string.find(rest, "^(%d+) (.+)$")
		if number then J:HearOffer(sender, number, text) end
	end,
	G = function(sender, rest)
		local _, _, number, name = string.find(rest, "^(%d+) (%S+)$")
		if number then J:HearChoice(sender, number, name) end
	end,
	D = function(sender, rest)
		local _, _, number, text = string.find(rest, "^(%d+) (.+)$")
		if number then J:HearPart(sender, number, text) end
	end,
}

function J:Hear(prefix, message, channel, sender)
	if prefix ~= PREFIX or channel ~= "RAID" or type(message) ~= "string" or type(sender) ~= "string" then return end
	if sender == UnitName("player") then
		if self.ask and self.ask.state == "listen" and string.find(message, "^Q .* " .. self.ask.number .. " %a+$") then self.ask.passedOn = true end
		return
	end
	if not inRaid(sender) then return end
	local hear = HEAR[string.sub(message, 1, 1)]
	if hear and string.sub(message, 2, 2) == " " then hear(sender, string.sub(message, 3)) end
end

function J:Wake() self.frame:Show() end

J.frame = CreateFrame("Frame")
J.frame:Hide()
J.frame:RegisterEvent("CHAT_MSG_ADDON")
J.frame:SetScript("OnEvent", function()
	if arg1 == PREFIX then
		J:Hear(arg1, arg2, arg3, arg4)
	elseif J.ask and arg1 == "BigWigs" and string.sub(arg2 or "", 1, 12) == "BossEngaged " then
		-- a pull told by another raider while this one asks
		local module = bossModule(string.sub(arg2, 13))
		if module and arg4 ~= UnitName("player") then J:NotePull(module) end
	end
end)
J.frame:SetScript("OnUpdate", function()
	this.since = (this.since or 0) + arg1
	if this.since < .05 then return end
	this.since = 0
	J:Update(GetTime())
end)
