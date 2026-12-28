-- From the addon folder:
--   wowtest . tools/tests/test_ducielperf_notice_reload.lua
-- The interface loaded with the character already there, as at a /reload: no line about DucielPerf
-- (the login: test_ducielperf_notice.lua).

local n = 0
local add = DEFAULT_CHAT_FRAME.AddMessage
DEFAULT_CHAT_FRAME.AddMessage = function(self, text, a, b, c, d)
	if string.find(tostring(text), "DucielPerf 1.0.1", 1, true) then n = n + 1 end
	return add(self, text, a, b, c, d)
end

wow.test("/reload: no line", function()
	CLASSIC_API_VERSION = nil
	GetWeirdUtilsVersion = function(name) if name == "ducielperf" then return "1.0.1" end end
	wow.ok(BigWigsVersionQuery:DucielPerfNotice())
	wow.fire("PLAYER_ENTERING_WORLD")
	wow.advance(30)
	wow.eq(n, 0)
end)

-- With ClassicAPI the character can exist before this file is run at a login too: the event tells.
wow.test("login told by the event of ClassicAPI only", function()
	local code = wow.io.open("Plugins/Version.lua", "rb")
	local source = string.gsub(code:read("*a"), "\r", "")
	code:close()
	local _, _, part = string.find(source, "\n(local loginFrame = .-\nend%)\n)")
	wow.ok(part, "the part of Version.lua")
	local run = assert(loadstring("local isLogin, NOTICE_DELAY = false, 12\n" .. part))
	local function world(classicApi, first)
		n = 0
		run()
		CLASSIC_API_VERSION = classicApi
		wow.fire("PLAYER_ENTERING_WORLD", first)
		wow.advance(14)
		return n
	end
	wow.eq(world(12701, 1), 1)
	wow.eq(world(12701, true), 1)
	wow.eq(world(12701, nil), 0)
	wow.eq(world(nil, nil), 0)
end)
