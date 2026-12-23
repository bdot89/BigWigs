-- From the addon folder:
--   wowtest . tools/tests/test_dll_versions.lua
-- The DLLs in the version query (issue #192): how each one is read, the BWDLL answer, the three
-- states (present, absent, unknown) and the record kept in the saved variables.

local ME = UnitName("player")
local raid = {} -- { name, online }
local sent, printed = {}, {}
GetNumRaidMembers = function() return table.getn(raid) end
GetRaidRosterInfo = function(i)
	local r = raid[i]
	if r then return r[1], 0, 1, 60, "Mage", "MAGE", r[2] and "Molten Core" or "Offline", r[2] and 1 or nil end
end
SendAddonMessage = function(prefix, msg, channel) table.insert(sent, { prefix, msg, channel }) end
local add = DEFAULT_CHAT_FRAME.AddMessage
DEFAULT_CHAT_FRAME.AddMessage = function(self, text, a, b, c, d) table.insert(printed, tostring(text)) return add(self, text, a, b, c, d) end

-- the fonts the window reads its sizes from (not in the mock)
local font = { GetFont = function() return "Fonts\FRIZQT__.TTF", 12, "" end }
GameTooltipText, GameTooltipHeaderText = GameTooltipText or font, GameTooltipHeaderText or font

local V = BigWigsVersionQuery
local tablet = AceLibrary("Tablet-2.0")

-- the five DLLs of the client: all there, then what a test changes
local function client(change)
	GetNampowerVersion = function() return 5, 0, 2 end
	SUPERWOW_VERSION = "2.2"
	CLASSIC_API_VERSION = 12502
	GetClassicExpansionLevel = function() return 0 end
	GetWeirdUtilsVersion = function(name) if name == "ducielperf" then return "1.4" end end
	DucielPerf_GetSetting = function() end
	DP_GetModelStats = nil
	UnitXP = function(what, arg)
		if what == "nop" then return true end
		if what == "version" and arg == "tag" then return "v94" end
		if what == "version" and arg == "coffTimeDateStamp" then return 1797017830 end
		return 0
	end
	if change then change() end
end
local function none()
	GetNampowerVersion, SUPERWOW_VERSION, CLASSIC_API_VERSION, GetClassicExpansionLevel = nil, nil, nil, nil
	GetWeirdUtilsVersion, DucielPerf_GetSetting, DP_GetModelStats, UnitXP = nil, nil, nil, nil
end
local function own() return table.concat(V:OwnDlls(), " ") end
local function hear(from, msg) wow.fire("CHAT_MSG_ADDON", "BigWigs", msg, "RAID", from) end
local function sentWith(part)
	local n, last = 0, nil
	for _, m in ipairs(sent) do if string.find(m[2], part, 1, true) then n = n + 1 last = m[2] end end
	return n, last
end
-- what the window shows: { left text = { text2.. } }, colors removed
local function rows()
	local found = {}
	local real = tablet.AddCategory
	local function plain(s) s = string.gsub(tostring(s), "|c%x%x%x%x%x%x%x%x", "") return (string.gsub(s, "|r", "")) end
	tablet.AddCategory = function() return { AddLine = function(_, ...)
		local line = {}
		for i = 1, table.getn(arg), 2 do line[arg[i]] = plain(arg[i + 1]) end
		found[line.text] = table.concat({ line.text2 or "", line.text3 or "", line.text4 or "", line.text5 or "", line.text6 or "" }, "|")
	end } end
	local hint = tablet.SetHint
	tablet.SetHint = function() end
	local ok, err = pcall(V.OnTooltipUpdate, V)
	tablet.AddCategory, tablet.SetHint = real, hint
	wow.ok(ok, err)
	return found
end
local function row(name)
	for text, cells in pairs(rows()) do if string.find(text, "^" .. name .. "  ") then return cells end end
end
local function record() return V.db.realm.dlls or {} end
local today = date("%Y%m%d")
local function start(members)
	wow.advance(10)
	raid = members or { { ME, true }, { "Anna", true }, { "Bert", true }, { "Cleo", true }, { "Dora", false } }
	V.db.realm.dlls = nil
	sent, printed = {}, {}
end

client()
wow.advance(12)
raid = { { ME, true } }
BigWigs:ToggleActive(true)
BigWigs:ToggleModuleActive(V, true)
wow.advance(12) -- the automatic query of the start is over

wow.test("reading: every DLL, then without each one", function()
	client()
	wow.eq(own(), "5.0.2 2.2 1.25.2 1.4 v94")
	client(function() GetNampowerVersion = nil end)
	wow.eq(own(), "- 2.2 1.25.2 1.4 v94")
	client(function() SUPERWOW_VERSION = nil end)
	wow.eq(own(), "5.0.2 - 1.25.2 1.4 v94")
	client(function() CLASSIC_API_VERSION, GetClassicExpansionLevel = nil, nil end)
	wow.eq(own(), "5.0.2 2.2 - 1.4 v94")
	client(function() GetWeirdUtilsVersion, DucielPerf_GetSetting = nil, nil end)
	wow.eq(own(), "5.0.2 2.2 1.25.2 - v94")
	client(function() UnitXP = nil end)
	wow.eq(own(), "5.0.2 2.2 1.25.2 1.4 -")
	none()
	wow.eq(own(), "- - - - -")
end)

wow.test("reading: there, version not readable", function()
	client(function()
		GetNampowerVersion = function() error("boom") end
		SUPERWOW_VERSION = true
		CLASSIC_API_VERSION = nil
		GetWeirdUtilsVersion = nil
		UnitXP = function(what) if what == "nop" then return true end return 0 end
	end)
	wow.eq(own(), "? true ? ? ?")
	client(function() GetNampowerVersion = function() end SUPERWOW_VERSION = "  " end)
	wow.eq(own(), "? ? 1.25.2 1.4 v94")
end)

wow.test("reading: WeirdUtils without DucielPerf; UnitXP_SP3 before the tag gives its date", function()
	client(function()
		GetWeirdUtilsVersion = function() return nil end
		DucielPerf_GetSetting = nil
		local all = UnitXP
		UnitXP = function(what, arg) if arg == "tag" then return 0 end return all(what, arg) end
	end)
	wow.eq(own(), "5.0.2 2.2 1.25.2 - " .. date("%Y-%m-%d", 1797017830))
end)

wow.test("answer: one short message, for all those who ask together", function()
	start()
	client()
	hear("Anna", "BWVQ Molten Core")
	hear("Bert", "BWVQ BigWigs")
	wow.eq(sentWith("BWDLL"), 0)
	wow.eq(sentWith("PEPO_BWVR"), 2)
	wow.advance(2.5)
	local n, msg = sentWith("BWDLL")
	wow.eq(n, 1)
	wow.eq(msg, "BWDLL 1 5.0.2 2.2 1.25.2 1.4 v94")
	wow.advance(20)
	wow.eq(sentWith("BWDLL"), 1)
	hear("Cleo", "BWVQ BigWigs")
	wow.advance(2.5)
	wow.eq(sentWith("BWDLL"), 2)
end)

wow.test("answer: PEPO_BWVR as before; the longest message fits", function()
	start()
	client(function() SUPERWOW_VERSION = string.rep("9 x|", 100) end)
	hear("Anna", "BWVQ BigWigs")
	wow.advance(2.5)
	local _, version = sentWith("PEPO_BWVR")
	wow.ok(string.find(version, "^PEPO_BWVR %d+ Anna$"), version)
	local _, msg = sentWith("BWDLL")
	wow.ok(string.len(msg) < 110, msg)
	wow.ok(string.find(msg, "^BWDLL 1 5.0.2 [9x]+ 1.25.2 1.4 v94$"), msg)
end)

wow.test("nothing is sent without a query; a query sends one message", function()
	start()
	client()
	wow.advance(60)
	wow.eq(table.getn(sent), 0)
	V:QueryVersion("BigWigs")
	wow.advance(10)
	wow.eq(table.getn(sent), 1)
	wow.eq(sent[1][2], "BWVQ BigWigs")
end)

wow.test("window: present, absent and unknown; the totals", function()
	start()
	client()
	V:QueryVersion("BigWigs")
	hear("Anna", "PEPO_BWVR 30300 " .. ME)
	hear("Anna", "BWDLL 1 5.0.2 - 1.25.2 ? v94")
	hear("Bert", "PEPO_BWVR 30147 " .. ME) -- an older version: no DLL answer
	wow.advance(6)
	wow.eq(row(ME), "5.0.2|2.2|1.25.2|1.4|v94")
	wow.eq(row("Anna"), "5.0.2|absent|1.25.2|present|v94")
	wow.eq(row("Bert"), "?|?|?|?|?")
	wow.eq(row("Cleo"), "?|?|?|?|?")
	wow.eq(row("Dora"), "?|?|?|?|?")
	local r = rows()
	wow.eq(r["nampower"], "2|0|3||")
	wow.eq(r["SuperWoW"], "1|1|3||")
	wow.eq(r["DucielPerf"], "2|0|3||")
	wow.ok(tablet:IsRegistered("BigWigs_VersionQuery"), "really drawn")
end)

wow.test("two players with the same DLLs in the same second: both are read", function()
	start()
	V:QueryVersion("BigWigs")
	hear("Anna", "BWDLL 1 - - - - -")
	hear("Bert", "BWDLL 1 - - - - -")
	wow.eq(rows()["nampower"], "1|2|2||")
	wow.advance(6)
end)

wow.test("malformed answers: unknown, no error", function()
	start()
	V:QueryVersion("BigWigs")
	for _, bad in ipairs({ "BWDLL", "BWDLL ", "BWDLL 1", "BWDLL x y z", "BWDLL 1 | %s ~ ~ ~", "BWDLL 5.0.2 2.2",
		"BWDLL 1 " .. string.rep("9", 200) }) do hear("Anna", bad) end
	wow.eq(row("Anna"), "?|?|?|?|?")
	hear("Bert", "BWDLL 1 5.0.2 |cff -") -- what can be read is kept, the rest is unknown
	wow.eq(row("Bert"), "5.0.2|?|absent|?|?")
	hear("Cleo", "BWDLL 2 5.0.2 2.2 1.25.2 1.4 v94 7.7") -- a later version, with one more DLL
	wow.eq(row("Cleo"), "5.0.2|2.2|1.25.2|1.4|v94")
	wow.advance(6)
	wow.eq(record().Anna, today)
	wow.eq(record().Bert, today .. " 5.0.2 ~ - ~ ~")
end)

wow.test("nobody answers: the window opens at the end and shows it", function()
	start()
	V:QueryVersion("BigWigs")
	wow.ok(not V.windowShown)
	wow.advance(6)
	wow.ok(V.windowShown)
	wow.eq(rows()["nampower"], "1|0|4||")
end)

wow.test("record: last state and date; silence never erases an answer; offline not counted", function()
	start()
	client()
	hear("Anna", "BWDLL 1 4.5.0 2.2 - - -") -- heard in the query of another player
	wow.eq(record().Anna, today .. " 4.5.0 2.2 - - -")
	V:QueryVersion("BigWigs")
	wow.advance(6)
	wow.eq(record().Anna, today .. " 4.5.0 2.2 - - -")
	wow.eq(record().Bert, today)
	wow.eq(record().Dora, nil)
	wow.eq(record()[ME], today .. " 5.0.2 2.2 1.25.2 1.4 v94")
	hear("Bert", "BWDLL 1 5.0.2 - - - -")
	wow.eq(record().Bert, today .. " 5.0.2 - - - -")
end)

wow.test("record: bounded, the oldest goes", function()
	start()
	local old = {}
	for i = 1, 500 do old["P" .. i] = "20260101 - - - - -" end
	old.P77 = "20250101 5.0.2 - - - -"
	V.db.realm.dlls = old
	hear("Anna", "BWDLL 1 - - - - -")
	local n = 0
	for _ in pairs(record()) do n = n + 1 end
	wow.eq(n, 500)
	wow.eq(record().P77, nil)
	wow.ok(record().Anna)
end)

wow.test("record: summary of the last 30 days", function()
	start()
	V:PrintDllRecord()
	wow.ok(string.find(printed[1], "No DLL recorded"), printed[1])
	V.db.realm.dlls = {
		A = today .. " 5.0.2 2.2 1.25.2 1.4 v94", B = today .. " 5.0.2 - ? - -", C = today .. " 4.5.0 2.2 - ~ -",
		D = today, E = "20250101 - - - - -",
	}
	printed = {}
	V:PrintDllRecord()
	wow.ok(string.find(printed[1], "DLLs of 4 raiders, last 30 days (1 never answered)", 1, true), printed[1])
	wow.ok(string.find(printed[2], "nampower: 3 present, 0 absent, 1 unknown (100% of the known ones). Versions: 5.0.2 x2, 4.5.0 x1", 1, true), printed[2])
	wow.ok(string.find(printed[3], "SuperWoW: 2 present, 1 absent, 1 unknown (66% of the known ones)", 1, true), printed[3])
	wow.ok(string.find(printed[5], "DucielPerf: 1 present, 1 absent, 2 unknown (50%", 1, true), printed[5])
end)

wow.test("test mode, no group: nothing sent, nothing recorded", function()
	start({})
	client()
	BigWigs:SetTestMode(true)
	sent = {}
	V:QueryVersion("BigWigs")
	hear("Anna", "BWVQ BigWigs")
	wow.advance(6)
	wow.eq(table.getn(sent), 0)
	wow.eq(next(record()), nil)
	wow.eq(row(ME), "5.0.2|2.2|1.25.2|1.4|v94")
	BigWigs:SetTestMode(false)
end)
