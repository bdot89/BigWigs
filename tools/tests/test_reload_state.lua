-- From the addon folder: wowtest . tools/tests/test_reload_state.lua
-- What a /reload in a fight has to bring back can't be forgotten (Reload.lua, issue #206). In every
-- raid module, a variable of the file changed by one of its functions (phase, counter, list...) is
-- named in module:KeepOnReload, or has a line "-- not kept: name, reason"; and what is scheduled is
-- a method, which can be found again, not function() ... end. The tests of the modules are left out.
-- What goes to a raider who is back after a disconnection (Rejoin.lua) has a mark: a variable that holds a
-- GetTime() is "time" (each computer has its own clock), or "mine" when it is about the player only.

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

-- the variables and the fields of the module that hold a moment: x = GetTime(), x[a] = GetTime() + 5, x = { at = GetTime() }
local function moments(src)
	local found = {}
	for line in string.gfind(src, "([^\n]*)\n") do
		line = string.gsub(line, "%-%-.*", "")
		-- (local now = GetTime())
		if not string.find(line, "%f[%w]local%f[%W]") then line = string.gsub(line, "([=(]%s*)now%f[%W]", "%1GetTime()") end
		if string.find(line, "GetTime%(%)") and not string.find(line, "^%s*local ") then
			line = string.gsub(line, "%b[]", "")
			for name, value in string.gfind(line, "([%a_][%w_%.]*)%s*=%s*([^=][^\n]*)") do
				-- (not how long since: GetTime() - x)
				if string.find(value, "^GetTime%(%)") and not string.find(value, "^GetTime%(%)%s*%-") or string.find(value, "^{.*= GetTime%(%)") then found[name] = true end
			end
		end
	end
	return found
end

local files, kept, timed = 0, 0, 0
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
		local at = moments(src)
		for name in pairs(at) do
			local _, _, field = string.find(name, "^self%.([%w_]+)$")
			if field and not string.find(src, "module%.raidMarks = {[^\n]*" .. field .. ' = "[%a ]*[tm]i[mn]e') then
				table.insert(wrong, raid .. "/" .. file .. ": self." .. field .. " holds a GetTime(): module.raidMarks = { " .. field .. ' = "time" }')
			end
		end
		for _, name in ipairs(names) do
			local _, _, mark = string.find(src, "\n\t" .. name .. ' = keep%("' .. name .. '", ' .. name .. "([^\n]*)%)")
			local _, _, how = string.find(mark or "", '^, "([%a: ]+)"$')
			if mark == "" or how then
				kept = kept + 1
				for word in string.gfind(how or "", "%S+") do
					if not string.find(word, "^time$") and not string.find(word, "^time:%a+$") and not string.find(word, "^mine:%a+$") and word ~= "mine" and word ~= "text" then
						table.insert(wrong, raid .. "/" .. file .. ": " .. name .. " has an unknown mark: " .. word)
					end
				end
				if at[name] then
					timed = timed + 1
					if not string.find(how or "", "time") and not string.find(how or "", "mine") then
						table.insert(wrong, raid .. "/" .. file .. ": " .. name .. ' holds a GetTime(): keep("' .. name .. '", ' .. name .. ', "time")')
					end
				end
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
wow.test("the moments are found", function()
	local at = moments('\ta = GetTime()\n\tlocal b = GetTime()\n\tc[x] = GetTime() + 5\n\tself.d = GetTime()\n\tif x then e = GetTime() end\n\tf = GetTime() - a\n\tif g == GetTime() then\n\th[x] = { at = GetTime() }\n')
	local list = {}
	for name in pairs(at) do table.insert(list, name) end
	table.sort(list)
	wow.eq(table.concat(list, " "), "a c e h self.d")
end)
wow.test("every variable of a fight is kept over a /reload", function()
	wow.ok(files > 140, "files " .. files)
	wow.ok(kept > 340, "variables " .. kept)
	wow.ok(timed > 50, "moments " .. timed)
	wow.eq(table.concat(wrong, "\n"), "")
end)
wow.done()
