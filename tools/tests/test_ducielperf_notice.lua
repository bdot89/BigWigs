-- From the addon folder:
--   wowtest --pre tools/tests/pre_login.lua . tools/tests/test_ducielperf_notice.lua
-- The chat line for a DucielPerf older than 2.0: how versions compare, who gets which text, and once
-- per login. The /reload: test_ducielperf_notice_reload.lua.

local V = BigWigsVersionQuery
local printed, sounds = {}, 0
local add = DEFAULT_CHAT_FRAME.AddMessage
DEFAULT_CHAT_FRAME.AddMessage = function(self, text, a, b, c, d) table.insert(printed, tostring(text)) return add(self, text, a, b, c, d) end
PlaySound = function() sounds = sounds + 1 end
PlaySoundFile = PlaySound

-- ducielPerf: a version, "?" there but not readable, nil absent; classicApi: its number, nil absent
local function client(ducielPerf, classicApi)
	CLASSIC_API_VERSION = classicApi
	GetClassicExpansionLevel = classicApi and function() return 0 end or nil
	DP_GetModelStats = nil
	DucielPerf_GetSetting = ducielPerf and function() end or nil
	GetWeirdUtilsVersion = ducielPerf and function(name)
		if name == "ducielperf" and ducielPerf ~= "?" then return ducielPerf end
	end or nil
end
local function lines()
	local n, last = 0, nil
	for _, text in ipairs(printed) do
		if string.find(text, "DucielPerf", 1, true) then n = n + 1 last = text end
	end
	return n, last
end

-- first, as it needs the login itself
wow.test("login: one line, 12 s after the world, BigWigs off; not again at a loading screen", function()
	client("1.0.1", nil)
	BigWigs:ToggleActive(false)
	local popup = StaticPopup_Show
	local popups = 0
	StaticPopup_Show = function() popups = popups + 1 end
	wow.eq(lines(), 0)
	wow.advance(14)
	local n, text = lines()
	wow.eq(n, 1)
	wow.ok(string.find(text, "DucielPerf 1.0.1: its drawings on the ground can crash the game. Version 2.0 or newer fixes it: "
		.. "https://git.duciel.dev/duciel/DucielPerf/releases", 1, true), text)
	wow.fire("PLAYER_ENTERING_WORLD")
	wow.advance(30)
	wow.eq(lines(), 1)
	wow.eq(popups, 0)
	wow.eq(sounds, 0)
	StaticPopup_Show = popup
end)

wow.test("versions: number by number", function()
	local function older(a, b, expected) wow.eq(V:IsOlder(a, b), expected, tostring(a) .. " < " .. tostring(b)) end
	for _, old in ipairs({ "0.9.68", "1.0", "1.0.1", "1.4", "1.10", "v1.4", "1.99.99" }) do older(old, "2.0", true) end
	for _, good in ipairs({ "2.0-rc5", "2.0", "2", "2.0.0", "2.0.1", "2.1", "2.10", "10.0", "v2.0" }) do older(good, "2.0", false) end
	older("1.9", "1.10", true)
	older("1.10", "1.9", false)
	older("1.17.8", "1.17.9", true)
	older("1.17.9", "1.17.9", false)
	older("1.17.10", "1.17.9", false)
	for _, unread in ipairs({ "?", "-", "", "dev", false }) do older(unread, "2.0", nil) end
end)

wow.test("who gets a line, and which one", function()
	local RISK, PLAIN = "can crash the game", "is recommended"
	local function notice(ducielPerf, classicApi, expected)
		client(ducielPerf, classicApi)
		local text = V:DucielPerfNotice()
		local what = tostring(ducielPerf) .. " with ClassicAPI " .. tostring(classicApi) .. ": " .. tostring(text)
		if not expected then wow.eq(text, nil, what) return end
		wow.ok(text and string.find(text, expected, 1, true), what)
		wow.ok(not string.find(text, expected == RISK and PLAIN or RISK, 1, true), what)
		wow.ok(string.find(text, "DucielPerf " .. ducielPerf, 1, true), what)
		wow.ok(not string.find(text, "ClassicAPI", 1, true), what)
	end
	for _, version in ipairs({ "1.0.1", "1.4", "1.10" }) do
		notice(version, nil, RISK)
		notice(version, 11708, RISK) -- 1.17.8
		notice(version, 11709, PLAIN) -- 1.17.9
		notice(version, 11710, PLAIN)
		notice(version, 12602, PLAIN)
	end
	for _, classicApi in ipairs({ false, 11708, 11709 }) do
		for _, version in ipairs({ false, "?", "2.0-rc5", "2.0", "2.1" }) do
			notice(version or nil, classicApi or nil, nil)
		end
	end
	-- ClassicAPI there, its version not readable: nothing says there is a risk
	client("1.4", nil)
	GetClassicExpansionLevel = function() return 0 end
	wow.ok(string.find(V:DucielPerfNotice(), PLAIN, 1, true))
end)
