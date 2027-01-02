-- From the addon folder: wowtest . tools/tests/test_file_limits.lua
-- Lua 5.0 refuses a function with more than 200 local variables at once, and a whole file is one
-- function: past it the file is not loaded at all. Plugins/Areas.lua had 189 before it was split
-- (2.0.105). No file of the addon may have more than MAX; the file named here has to be split, or
-- its variables put in a table.
-- And what the files of the Areas plugin share (BigWigsAreas.shared): all there, and not copied when
-- it changes.

local MAX = 120
local LIMIT = 200 -- (LUAI_MAXVARS of Lua 5.0)

local function read(path)
	local f = wow.io.open(path, "rb")
	if not f then return nil end
	local s = f:read("*a")
	f:close()
	return (string.gsub(s, "^\239\187\191", ""))
end

-- does the file still compile with `n` more variables in front of it?
local function compiles(src, n)
	return loadstring((n > 0 and "local _" .. string.rep(",_", n - 1) .. " " or "") .. src) and true or false
end

-- the most local variables this file has at once, as the parser itself counts them
local function locals(src)
	local low, high = 0, LIMIT
	while low < high do
		local n = math.floor((low + high + 1) / 2)
		if compiles(src, n) then low = n else high = n - 1 end
	end
	return LIMIT - low
end

-- the Lua files of a .toc
local function filesOf(folder, toc, files)
	local s = read(folder .. toc)
	if not s then return end
	for line in string.gfind(s, "[^\r\n]+") do
		local _, _, file = string.find(line, "^%s*([^#%s].-%.lua)%s*$")
		if file then table.insert(files, folder .. string.gsub(file, "\\", "/")) end
	end
end

wow.test("the count is the parser's", function()
	wow.eq(locals("local a, b, c = 1, 2, 3 do local d = a end local function e() local f end"), 4)
	wow.eq(locals("return 1"), 0)
	wow.ok(not loadstring("local _" .. string.rep(",_", LIMIT)), "201 variables are refused")
end)

wow.test("no file of the addon comes near the 200 local variables of Lua 5.0", function()
	local files = {}
	filesOf("", "BigWigs.toc", files)
	local core = table.getn(files)
	for _, dir in ipairs(wow.sys.dir("Raids")) do
		filesOf("Raids/" .. dir.name .. "/", "BigWigs_" .. dir.name .. ".toc", files)
	end
	wow.ok(core > 100 and table.getn(files) > core + 100, "files found: " .. core .. ", " .. table.getn(files))
	for _, file in ipairs(files) do
		local src = read(file)
		wow.ok(src and compiles(src, 0), file .. " does not compile")
		-- (one compilation is enough for a file under MAX)
		if src and not compiles(src, LIMIT - MAX) then
			wow.ok(false, file .. ": " .. locals(src) .. " local variables at once, " .. MAX .. " at most here")
		end
	end
end)

-- the code without its comments
local function code(file)
	return (string.gsub(read("Plugins/" .. file .. ".lua"), "%-%-[^\n]*", ""))
end
local PARTS = { "AreasModule", "AreasUnits", "AreasDrawing", "AreasCleaves", "AreasGround", "AreasCasts", "Areas" }

wow.test("what an Areas file takes from the others is there when it loads", function()
	local given, changing, taken = {}, {}, 0
	-- a value set inside a function, or to nil, changes: read in place, never copied
	for _, file in ipairs(PARTS) do
		for indent, name in string.gfind(code(file), "\n([ \t]*)shared%.([%w_]+)[^\n=]*=[^=]") do
			if indent ~= "" then changing[name] = true end
		end
	end
	for _, name in ipairs({ "scanZone", "frameSpent", "frameSpawns", "retrySoon", "groundScanAt" }) do
		wow.ok(changing[name], name .. " is seen as changing")
	end
	for _, file in ipairs(PARTS) do
		local src = code(file)
		for line in string.gfind(src, "\nlocal [^\n]*= (shared%.[^\n]*)") do
			for name in string.gfind(line, "shared%.([%w_]+)") do
				taken = taken + 1
				wow.ok(given[name], file .. ".lua takes " .. name .. " before it is given")
				wow.ok(not changing[name], file .. ".lua copies " .. name .. ", which changes")
				wow.ok(BigWigsAreas.shared[name] ~= nil, name .. " is nil")
			end
		end
		for name in string.gfind(src, "\nshared%.([%w_]+) = ") do given[name] = true end
		for name in string.gfind(src, "shared%.([%w_]+)") do
			wow.ok(given[name] or changing[name], file .. ".lua: shared." .. name .. " is given nowhere")
		end
	end
	wow.ok(taken > 50, taken .. " names taken")
end)

-- A game that goes on with the files it knew at its start, after an update and a /reload only, has the
-- new Areas.lua without the six others.
wow.test("Areas.lua alone: no area, a message, no error", function()
	local plugin, printed = BigWigsAreas, nil
	local run = assert(loadstring(read("Plugins/Areas.lua")))
	local print = BigWigs.Print
	BigWigs.Print = function(_, text) printed = text end
	BigWigsAreas = nil
	local ok, err = pcall(run)
	local after = BigWigsAreas
	BigWigsAreas, BigWigs.Print = plugin, print
	wow.ok(ok, tostring(err))
	wow.eq(after, nil)
	wow.ok(string.find(printed or "", "restart the game", 1, true), "the message")
end)
