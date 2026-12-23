-- Sounds the modules ask for: each one must be declared in Plugins/Sound.lua with a file that
-- exists, or be "RaidWarning", the game's raid warning. An undeclared name plays the raid warning
-- without a word: nobody sees the mistake (issue #201).
-- From the addon folder:
-- wowtest --pre tools/tests/pre_warrior.lua . Raids/BWL Raids/MC Raids/ZG tools/tests/test_sounds.lua

local function read(path)
	local f = wow.io.open(path, "rb")
	if not f then return nil end
	local s = f:read("*a")
	f:close()
	return s
end
local function code(path)
	local s = string.gsub(read(path), "\r", "")
	s = string.gsub(s, "%-%-%[%[.-%]%]", "")
	return (string.gsub(s, "%-%-[^\n]*", ""))
end
local sources = {}
local function walk(dir)
	for _, entry in ipairs(wow.sys.dir(dir)) do
		local path = dir .. "/" .. entry.name
		if not string.find(entry.name, "^%.") and path ~= "./tools" and path ~= "./Libs" then
			if entry.dir then walk(path) elseif string.find(path, "%.lua$") then sources[path] = code(path) end
		end
	end
end
walk(".")

local declared, files = { RaidWarning = true }, {}
local _, _, list = string.find(sources["./Plugins/Sound.lua"], "local sounds = (%b{})")
for name, file in string.gfind(list, '([%w_]+)%s*=%s*"([^"]+)"') do
	declared[name] = true
	files[name] = file
end
for name, file in string.gfind(list, '%["([^"]+)"%]%s*=%s*"([^"]+)"') do
	declared[name] = true
	files[name] = file
end

-- the arguments of a call, "(...)" given with its brackets
local function arguments(call)
	local args, depth, quote, start = {}, 0, nil, 2
	local i, n = 2, string.len(call)
	while i <= n do
		local ch = string.sub(call, i, i)
		if quote then
			if ch == "\\" then i = i + 1 elseif ch == quote then quote = nil end
		elseif ch == '"' or ch == "'" then
			quote = ch
		elseif (ch == "," and depth == 0) or i == n then
			table.insert(args, (string.gsub(string.sub(call, start, i - 1), "^%s*(.-)%s*$", "%1")))
			start = i + 1
		elseif ch == "(" or ch == "{" or ch == "[" then
			depth = depth + 1
		elseif ch == ")" or ch == "}" or ch == "]" then
			depth = depth - 1
		end
		i = i + 1
	end
	return args
end

-- method = place of the sound in its arguments
local PLACE = { Sound = 1, DelayedSound = 2, CancelDelayedSound = 1, Message = 4, DelayedMessage = 5 }

local function undeclared(from)
	local bad, count = {}, 0
	for path, s in pairs(from) do
		for method, place in pairs(PLACE) do
			for call in string.gfind(s, "[%w_%]%)]:" .. method .. "%s*(%b())") do
				local arg = arguments(call)[place]
				-- a sound picked at run time ("a and X or Y"): every text of the expression
				for sound in string.gfind(arg or "", '"([^"]*)"') do
					count = count + 1
					if not declared[sound] then table.insert(bad, path .. ": " .. sound) end
				end
			end
		end
	end
	table.sort(bad)
	return bad, count
end

wow.test("every sound asked for is declared", function()
	local bad, count = undeclared(sources)
	wow.ok(count > 300, count .. " sounds read")
	wow.eq(table.concat(bad, "\n"), "")
end)

wow.test("the check sees a sound that is not declared", function()
	local bad = undeclared({ x = 'self:Message(string.format(L["a, b"], n), "Important", true, on and "Alarm" or "Nope")\nself:Sound("Nada")' })
	wow.eq(table.concat(bad, " "), "x: Nada x: Nope")
end)

wow.test("every declared sound has its file", function()
	local missing = {}
	for name, file in pairs(files) do
		local _, _, own = string.find(file, "^Interface\\\\AddOns\\\\BigWigs\\\\(.+)$")
		if own and not read((string.gsub(own, "\\\\", "/"))) then table.insert(missing, name) end
	end
	wow.eq(table.concat(missing, " "), "")
end)

local played
PlaySoundFile = function(file) played = file end
PlaySound = function(name) played = name end

wow.test("RaidWarning is the game's raid warning, not a file", function()
	BigWigsSound:BigWigs_Sound("Alarm")
	wow.eq(played, "Interface\\AddOns\\BigWigs\\Sounds\\Alarm.mp3")
	BigWigsSound:BigWigs_Sound("RaidWarning")
	wow.eq(played, "RaidWarning")
end)

-- the four alerts decided to keep the raid warning (issue #201)
GetNumRaidMembers = function() return 1 end
GetRaidRosterInfo = function() return UnitName("player"), 2, 1, 60, "Warrior", "WARRIOR", "", 1 end
wow.advance(12)
BigWigs:ToggleActive(true)
wow.advance(1)

-- when the modules ask for it (their messages without a sound name play it too: not counted)
local asked = {}
local original = BigWigsSound.BigWigs_Sound
function BigWigsSound:BigWigs_Sound(sound)
	if sound == "RaidWarning" then table.insert(asked, GetTime()) end
	return original(self, sound)
end

for name, method in pairs({ ["Bloodlord Mandokir"] = "Enrage", ["High Priestess Mar'li"] = "SpidersSpawn" }) do
	local boss, call = name, method
	wow.test(boss .. ": one raid warning", function()
		asked = {}
		local m = BigWigs:GetModule(boss)
		m[call](m)
		wow.eq(table.getn(asked), 1)
	end)
end

wow.test("Shazzrah's Counterspell: casters only", function()
	local class = UnitClass
	local m = BigWigs:GetModule("Shazzrah")
	for name, count in pairs({ Mage = 1, Warrior = 0, Rogue = 0, Hunter = 0 }) do
		asked = {}
		local n = name
		UnitClass = function() return n, string.upper(n) end
		m:Counterspell()
		wow.eq(table.getn(asked), count, n)
	end
	UnitClass = class
end)

wow.test("Nefarian's Fear: warriors, once, and not after a cancel", function()
	local m = BigWigs:GetModule("Nefarian")
	asked = {}
	m:Fear()
	wow.advance(5)
	m:Fear() -- the first one is cancelled
	local start = GetTime()
	wow.advance(60, .2)
	wow.eq(table.getn(asked), 1)
	wow.ok(asked[1] > start + 5, "before the next Fear, not now")
	asked = {}
	m:Fear()
	m:CancelDelayedSound("RaidWarning")
	wow.advance(60, .2)
	wow.eq(table.getn(asked), 0)
end)
