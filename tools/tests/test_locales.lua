-- From the addon folder: wowtest . Raids/* tools/tests/test_locales.lua
-- and once per client language: wowtest --locale frFR . Raids/* tools/tests/test_locales.lua
-- (frFR deDE esES ruRU koKR zhCN zhTW). wowtest itself fails on any error while loading.
--
-- AceLocale stops a file with an error when, in the client's language, a translation is `true`
-- or its key is not in enUS; our clients are English, where none of it shows. Every translation
-- table of the addon is read here, whatever the language of the test.

local LOCALES = { frFR = 1, deDE = 1, esES = 1, ruRU = 1, koKR = 1, zhCN = 1, zhTW = 1 }
local files = {}
local function walk(dir)
	for _, entry in ipairs(wow.sys.dir(dir)) do
		local name = entry.name
		local path = dir .. "/" .. name
		if name ~= "." and name ~= ".." and not string.find(name, "^%.") and path ~= "./tools" then
			if entry.dir then walk(path)
			elseif string.find(name, "%.lua$") then table.insert(files, path) end
		end
	end
end
walk(".")

local function read(path)
	local f = wow.io.open(path, "rb")
	local s = f:read("*a")
	f:close()
	return (string.gsub(s, "\r", ""))
end

-- anything a table may take from its file (locals, libraries) that is not a global here
local stub = {}
setmetatable(stub, { __index = function() return stub end, __call = function() return stub end, __concat = function() return "?" end })
local env = setmetatable({}, { __index = function(_, k)
	local v = getfenv(0)[k]
	if v == nil then return stub end
	return v
end })

-- the { object, locale, table } of a file's RegisterTranslations calls, in order
local function tablesOf(path, s)
	local found, pos = {}, 1
	while true do
		local a, b, object, locale = string.find(s, '([%w_]+):RegisterTranslations%(%s*["\'](%w+)["\']%s*,%s*', pos)
		if not a then break end
		local fn, stop, e = nil, b, b
		while not fn do
			local x, y = string.find(s, "end%s*%)", e + 1)
			if not x then error(path .. ": cannot read the " .. locale .. " table") end
			fn, e, stop = loadstring("return " .. string.sub(s, b + 1, x + 2)), y, y
		end
		setfenv(fn, env)
		table.insert(found, { object = object, locale = locale, t = fn()() })
		pos = stop + 1
	end
	return found
end

local sources, tables, total = {}, {}, 0
for _, path in ipairs(files) do
	sources[path] = read(path)
	tables[path] = tablesOf(path, sources[path])
	total = total + table.getn(tables[path])
end

local function report(list)
	table.sort(list)
	local n = table.getn(list)
	local text = n .. " found:"
	for i = 1, math.min(n, 12) do text = text .. "\n  " .. list[i] end
	wow.ok(n == 0, text)
end

-- fn(path, locale, key, value, enUS table) for each entry outside enUS
local function eachTranslation(fn)
	for path, found in pairs(tables) do
		local base = {}
		for _, r in ipairs(found) do if r.locale == "enUS" then base[r.object] = r.t end end
		for _, r in ipairs(found) do
			if r.locale ~= "enUS" and base[r.object] then
				for k, v in pairs(r.t) do fn(path, r.locale, k, v, base[r.object]) end
			end
		end
	end
end

wow.test("every RegisterTranslations call is read", function()
	local calls = 0
	for path, s in pairs(sources) do
		if not string.find(path, "/AceLocale%-2%.2%.lua$") then
			for _ in string.gfind(s, ":RegisterTranslations%(") do calls = calls + 1 end
		end
	end
	wow.ok(total > 300, total .. " tables")
	wow.eq(total, calls)
end)

wow.test("no `true` outside enUS", function()
	local bad = {}
	eachTranslation(function(path, locale, k, v)
		if type(v) ~= "string" then table.insert(bad, path .. " " .. locale .. ": " .. tostring(k)) end
	end)
	report(bad)
end)

wow.test("no key enUS does not have", function()
	local bad = {}
	eachTranslation(function(path, locale, k, _, base)
		if base[k] == nil then table.insert(bad, path .. " " .. locale .. ": " .. tostring(k)) end
	end)
	report(bad)
end)

-- the first table registered is the one every other language falls back to
wow.test("enUS comes first, each language once", function()
	local bad = {}
	for path, found in pairs(tables) do
		local seen = {}
		for _, r in ipairs(found) do
			local id = r.object .. r.locale
			if r.locale ~= "enUS" and not LOCALES[r.locale] then table.insert(bad, path .. ": unknown language " .. r.locale) end
			if seen[id] then table.insert(bad, path .. ": " .. r.locale .. " twice") end
			seen[id] = true
			if not seen[r.object .. "enUS"] then table.insert(bad, path .. ": " .. r.locale .. " before enUS") end
		end
	end
	report(bad)
end)

-- The Babble libraries are strict: a name missing in the client's language is an error.
wow.test("the Babble names the code asks for exist in every language", function()
	local bad, uses = {}, 0
	for _, lib in ipairs({ "Babble-Boss-2.2", "Babble-Spell-2.3", "Babble-Zone-2.2" }) do
		local byLocale = {}
		for _, r in ipairs(tables["./Libs/" .. lib .. "/" .. lib .. ".lua"]) do byLocale[r.locale] = r.t end
		local call = 'AceLibrary%("' .. string.gsub(lib, "(%p)", "%%%1") .. '"%)'
		local function use(path, name)
			uses = uses + 1
			for locale, t in pairs(byLocale) do
				if t[name] == nil then table.insert(bad, lib .. " " .. locale .. ": " .. name .. " (" .. path .. ")") end
			end
			for locale in pairs(LOCALES) do wow.ok(byLocale[locale], lib .. " " .. locale) end
		end
		for path, s in pairs(sources) do
			if not string.find(path, "/Libs/") then
				s = string.gsub(s, "%-%-[^\n]*", "")
				for name in string.gfind(s, call .. '%["([^"\n]+)"%]') do use(path, name) end
				for alias in string.gfind(s, "local%s+([%w_]+)%s*=%s*" .. call .. "%s") do
					for name in string.gfind(s, "[^%w_]" .. alias .. '%["([^"\n]+)"%]') do use(path, name) end
				end
				if lib == "Babble-Spell-2.3" and string.find(path, "/SpellRequests%.lua$") then
					for name in string.gfind(s, 'spellName = "([^"\n]+)"') do use(path, name) end
				end
			end
		end
	end
	wow.ok(uses > 100, uses .. " uses")
	report(bad)
end)

wow.test("every module can be enabled in this language", function()
	local n, bad = 0, {}
	for name, module in BigWigs:IterateModules() do
		if module:IsBossModule() then
			n = n + 1
			local ok, err = pcall(function()
				BigWigs:EnableModule(name, true)
				BigWigs:DisableModule(name)
			end)
			if not ok then table.insert(bad, name .. ": " .. tostring(err)) end
		end
	end
	wow.ok(n > 100, n .. " boss modules (load the packs: wowtest . Raids/* ...)")
	report(bad)
end)

wow.test("every plugin turns off and on, every options page opens, the test runs", function()
	BigWigs:ToggleActive(true)
	local n, pages, bad = 0, 0, {}
	local function try(what, fn, a1, a2, a3)
		local ok, err = pcall(fn, a1, a2, a3)
		if not ok then table.insert(bad, what .. ": " .. tostring(err)) end
	end
	for name, module in BigWigs:IterateModules() do
		if not module:IsBossModule() then
			n = n + 1
			try(name, BigWigs.ToggleModuleActive, BigWigs, module, false)
			try(name, BigWigs.ToggleModuleActive, BigWigs, module, true)
			if not BigWigs:IsModuleActive(module) then table.insert(bad, name .. ": off") end
		end
	end
	for _, global in ipairs({ "BigWigsWorldIcons", "BigWigsTauntIcons", "BigWigsAreas" }) do wow.ok(getglobal(global), global) end
	local W = BigWigsOptionsWindow
	try("options window", W.Open, W)
	for _, section in ipairs(W.sections) do
		for _, page in ipairs(section.pages) do
			pages = pages + 1
			try(page.name, W.SelectPage, W, page)
		end
	end
	for _, raid in ipairs(W.raids) do
		for _, boss in ipairs(raid.bosses) do
			pages = pages + 1
			try(boss.name, W.SelectBoss, W, boss)
		end
	end
	for _, command in ipairs({ "test", "preview" }) do
		BigWigs:ToggleModuleActive(BigWigsTest, false)
		try(command, BigWigs.cmdtable.args[command].func)
		wow.advance(5)
		if not BigWigs:IsModuleActive(BigWigsTest) then table.insert(bad, command .. ": the Test plugin is off") end
	end
	wow.ok(n > 30, n .. " plugins")
	wow.ok(pages > 100, pages .. " pages")
	report(bad)
end)

-- another addon's older copy that stopped on its translations leaves an unregistered instance
wow.test("our Babble copies load after a broken copy from another addon", function()
	local real = AceLibrary
	local AL = real("AceLocale-2.2")
	for _, lib in ipairs({ "Babble-Boss-2.2", "Babble-Spell-2.3", "Babble-Zone-2.2" }) do
		local kept, registered = AL.registry[lib], nil
		AL.registry[lib] = nil
		AL:new(lib):RegisterTranslations("enUS", function() return { ["Left over"] = true } end)
		AceLibrary = setmetatable({
			HasInstance = function() return true end,
			IsNewVersion = function() return true end,
			Register = function(_, instance) registered = instance end,
		}, { __call = function(_, name) return real(name) end })
		local ok, err = pcall(function() wow.runFile("Libs/" .. lib .. "/" .. lib .. ".lua") end)
		AceLibrary = real
		AL.registry[lib] = kept
		wow.ok(ok, tostring(err))
		wow.ok(registered and not registered:HasTranslation("Left over"), lib)
	end
end)

wow.done()
