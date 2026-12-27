-- From the addon folder: wowtest . tools/tests/test_reload_state.lua
-- What a /reload in a fight has to bring back can't be forgotten (Reload.lua, issue #206). In every
-- raid module, a variable of the file changed by one of its functions (phase, counter, list...) is
-- named in module:KeepOnReload, or has a line "-- not kept: name, reason"; and what is scheduled is
-- a method, which can be found again, not function() ... end. The tests of the modules are left out.

local function read(path)
	local f = wow.io.open(path, "rb")
	local s = f:read("*a")
	f:close()
	return (string.gsub(s, "\r\n", "\n"))
end

-- the names given a value by a line of code, or whose table is changed
local function changed(line, found)
	line = string.gsub(line, '\\"', "")
	line = string.gsub(line, '"[^"]*"', '""')
	line = string.gsub(line, "'[^']*'", '""')
	line = string.gsub(line, "%-%-.*", "")
	for how, name in string.gfind(line, "table%.(%a+)%(%s*([%a_][%w_]*)") do
		if how == "insert" or how == "remove" or how == "setn" then found[name] = true end
	end
	for name in string.gfind(line, "t%a+%(%s*([%a_][%w_]*)") do
		if string.find(line, "tinsert%(%s*" .. name) or string.find(line, "tremove%(%s*" .. name) then found[name] = true end
	end
	line = string.gsub(line, "%b{}", "")
	line = string.gsub(line, "%b[]", "")
	line = string.gsub(line, "[=~<>]=", " ? ")
	line = " " .. line .. " "
	for _, word in ipairs({ "then", "else", "do", "end", "repeat" }) do line = string.gsub(line, "[%s%)]" .. word .. "%s", "\n") end
	line = string.gsub(line, ";", "\n")
	if string.find(line, ",%s*$") then return end -- (a field of a table over several lines)
	for part in string.gfind(line, "[^\n]+") do
		if not string.find(part, "^%s*local%s") and not string.find(part, "^%s*for%s") then
			for names in string.gfind(part, "([%w_%.,%s]+)=") do
				for name in string.gfind(names, "[^,]+") do
					local _, _, first = string.find(name, "([%a_][%w_]*)[%w_%.]*%s*$")
					-- (the last word: x of "2 x", module of "module.x")
					_, _, name = string.find(name, "([^%s]+)%s*$")
					if name then _, _, first = string.find(name, "^([%a_][%w_]*)") end
					if first then found[first] = true end
				end
			end
		end
	end
end

local NEVER = { L = true, module = true, _ = true }
local function scan(src)
	local top, order, names, closures = {}, {}, {}, {}
	for list in string.gfind("\n" .. src, "\nlocal ([%w_, ]+)") do
		if not string.find(list, "^function ") then
			for name in string.gfind(list, "[%a_][%w_]*") do
				if not top[name] and not NEVER[name] then table.insert(order, name) end
				top[name] = true
			end
		end
	end
	local within, number = nil, 0
	for line in string.gfind(src, "([^\n]*)\n") do
		number = number + 1
		local _, _, name = string.find(line, "^function ([%w_%.:]+)")
		if not name then _, _, name = string.find(line, "^local function ([%w_]+)") end
		if not name then _, _, name = string.find(line, "^local ([%w_]+) = function") end
		if string.find(line, "^module:KeepOnReload") then
			within = nil
		elseif name then
			within = name
		elseif string.find(line, "^end") then
			within = nil
		end
		if within then
			changed(line, names)
			if string.find(line, "Schedule%a*Event%(.*function%s*%(") and not string.find(within, "[Tt]est") and not string.find(line, "%-%- not kept: %S") then
				table.insert(closures, number)
			end
		end
	end
	local out = {}
	for _, name in ipairs(order) do
		if names[name] then table.insert(out, name) end
	end
	return out, closures
end

local files, kept = 0, 0
local wrong = {}
for _, raid in ipairs({ "AQ20", "AQ40", "BWL", "BlackMorass", "DireMaul", "EmeraldSanctum", "Karazhan", "KarazhanUpper", "MC", "Naxxramas", "Onyxia", "Other", "TMH", "UBRS", "ZG" }) do
	local list
	if raid == "Other" then
		list = {}
		for file in string.gfind(read("BigWigs.toc"), "Raids\\Other\\([%w_]+%.lua)") do table.insert(list, file) end
	else
		list = {}
		for file in string.gfind(read("Raids/" .. raid .. "/BigWigs_" .. raid .. ".toc"), "\n([%w_]+%.lua)") do table.insert(list, file) end
	end
	for _, file in ipairs(list) do
		files = files + 1
		local src = read("Raids/" .. raid .. "/" .. file)
		local names, closures = scan(src)
		for _, name in ipairs(names) do
			if string.find(src, "\n\t" .. name .. ' = keep("' .. name .. '", ' .. name .. ")", 1, true) then
				kept = kept + 1
			elseif not string.find(src, "%-%- not kept: " .. name .. ", %S") then
				table.insert(wrong, raid .. "/" .. file .. ": " .. name .. " changes and is not in KeepOnReload")
			end
		end
		for _, line in ipairs(closures) do table.insert(wrong, raid .. "/" .. file .. ":" .. line .. ": schedule a method, not a function") end
	end
end

wow.test("the scan sees what it has to", function()
	local names = scan('local a, b = 1\nlocal list = {}\nlocal t = {}\nlocal quiet = 2\nlocal c, d, e\nfunction module:F(x)\n\tif x then a = 2 end\n\tlocal quiet = { b = 3 }\n\tlist[x] = true\n\ttable.insert(t, x)\n\tc, d = {}, 0\n\tif quiet == 1 then e = {} b = 0 end\nend\n')
	wow.eq(table.concat(names, " "), "a b list t c d e")
end)
wow.test("every variable of a fight is kept over a /reload", function()
	wow.ok(files > 140, "files " .. files)
	wow.ok(kept > 340, "variables " .. kept)
	wow.eq(table.concat(wrong, "\n"), "")
end)
wow.done()
