-- From the addon folder: wowtest . tools/tests/test_break_flash.lua
-- /break (Plugins/Break.lua) and the taskbar flash (Plugins/Flash.lua), issue #204.

local you = UnitName("player")
local rank = { [you] = 2, Assist = 1, Member = 0 }
local order = { you, "Assist", "Member" }
GetNumRaidMembers = function() return 3 end
GetRaidRosterInfo = function(i) local n = order[i] if n then return n, rank[n], 1, 60, "Warrior", "WARRIOR", "", 1 end end
IsRaidLeader = function() return rank[you] == 2 and 1 or nil end
IsRaidOfficer = function() return rank[you] == 1 and 1 or nil end
local epoch = 1000000
time = function() return epoch + math.floor(GetTime()) end

local sent, shown, printed, flashes = {}, {}, {}, 0
SendAddonMessage = function(prefix, msg) if string.find(msg, "^Break") then table.insert(sent, msg) end end
FlashClientIcon = function() flashes = flashes + 1 end
wow.advance(12)
BigWigs:ToggleActive(true)
wow.advance(3)

local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Message", function(text, _, noRaidSay) table.insert(shown, { text, noRaidSay }) end)
BigWigsBreak.Print = function(self, text) table.insert(printed, text) end

local function reset()
	BigWigsBreak:StopBreak()
	wow.advance(3)
	sent, shown, printed, flashes = {}, {}, {}, 0
end
local function receive(msg, from) wow.fire("CHAT_MSG_ADDON", "BigWigs", msg, "RAID", from) end
local function left() -- seconds left on the bar, nil without a bar
	local registered, total, elapsed, running = BigWigsBreak:BarStatus("Break")
	return registered and running and total - elapsed or nil
end
local function said(text)
	for _, m in ipairs(shown) do if string.find(m[1], text, 1, true) then return m end end
end

wow.test("/break 5: the raid is told, a bar and a message", function()
	reset()
	wow.slash("/break 5")
	wow.eq(table.concat(sent, "|"), "BreakSync 300")
	wow.ok(left() and math.abs(left() - 300) < 1, "bar")
	wow.ok(said("Break of 5 min (sent by " .. you .. ")"))
	receive("BreakSync 300", you) -- its own message comes back from the server
	wow.eq(table.getn(shown), 1, "told once")
end)

wow.test("one minute and ten seconds before the end, then the end", function()
	reset()
	wow.slash("/break 1m30s")
	wow.ok(said("Break of 1 min 30 s"))
	wow.advance(29)
	wow.eq(table.getn(shown), 1)
	wow.advance(2)
	wow.ok(said("1 minute")[2], "not said in the raid")
	wow.advance(50)
	wow.ok(said("10 seconds")[2], "not said in the raid")
	wow.ok(not said("over"))
	wow.eq(flashes, 0)
	wow.advance(10)
	wow.ok(said("The break is over!"))
	wow.eq(flashes, 1, "flash at the end")
	wow.eq(left(), nil)
	wow.eq(BigWigs.db.char.breakTimer, nil)
end)

wow.test("/break 0 cancels it", function()
	reset()
	wow.slash("/break 2")
	wow.advance(5)
	wow.slash("/break 0")
	wow.eq(sent[2], "BreakStopSync")
	wow.eq(left(), nil)
	wow.ok(said("Break cancelled"))
	shown = {}
	wow.advance(130)
	wow.eq(table.getn(shown), 0, "nothing at its end")
	wow.eq(flashes, 0)
	wow.slash("/break 0")
	wow.eq(table.getn(shown), 0, "nothing to cancel, nothing said")
end)

wow.test("a new break replaces the first", function()
	reset()
	wow.slash("/break 5")
	wow.advance(3)
	wow.slash("/break 0.5")
	wow.ok(left() < 31, "30 s left")
	wow.advance(35)
	wow.eq(left(), nil)
end)

wow.test("what is not a duration sends nothing", function()
	reset()
	for _, text in ipairs({ "", " soon", " -3", " 5x", " 0.001" }) do wow.slash("/break" .. text) end
	wow.eq(table.getn(sent), 0)
	wow.eq(table.getn(printed), 5)
	wow.slash("/break 500")
	wow.eq(sent[1], "BreakSync 3600", "an hour at most")
end)

wow.test("the raid leader and the assistants only, to send and to be heard", function()
	reset()
	rank[you] = 0
	wow.slash("/break 5")
	wow.eq(table.getn(sent), 0)
	wow.ok(string.find(printed[1], "raid leader"))
	receive("BreakSync 60", "Member")
	receive("BreakSync 60", "Stranger")
	wow.eq(left(), nil)
	receive("BreakSync 99999", "Assist")
	receive("BreakSync x", "Assist")
	wow.eq(left(), nil)
	receive("BreakSync 90", "Assist") -- (the same one again within 2 s is dropped)
	wow.ok(left())
	receive("BreakStopSync", "Member")
	wow.ok(left(), "a member does not cancel it")
	wow.advance(3)
	receive("BreakStopSync", "Assist")
	wow.eq(left(), nil)
	rank[you] = 2
end)

local function reload(away)
	-- what a /reload keeps: the saved variables
	local saved = BigWigs.db.char.breakTimer
	BigWigs:ToggleModuleActive(BigWigsBreak, false)
	BigWigsBreak:StopBreak()
	epoch = epoch + away
	BigWigs.db.char.breakTimer = saved
	shown = {}
	BigWigs:ToggleModuleActive(BigWigsBreak, true)
	wow.advance(2)
end

wow.test("a /reload in the middle: the bar comes back with the time left, twice too", function()
	reset()
	receive("BreakSync 300", "Assist")
	wow.advance(10)
	reload(50)
	wow.ok(left() and math.abs(left() - 238) < 3, "left " .. tostring(left()))
	wow.eq(table.getn(shown), 0, "not announced again")
	reload(50)
	wow.ok(left() and math.abs(left() - 186) < 4, "left " .. tostring(left()))
	reload(500)
	wow.eq(left(), nil, "over meanwhile")
	wow.eq(BigWigs.db.char.breakTimer, nil)
end)

wow.test("in another raid the break of the first one does not come back", function()
	reset()
	receive("BreakSync 300", "Assist")
	order[2] = "Other"
	reload(5)
	wow.eq(left(), nil)
	wow.eq(BigWigs.db.char.breakTimer, nil)
	order[2] = "Assist"
end)

wow.test("option off: nothing shown, and what runs stops; the leader's /break still goes out", function()
	reset()
	wow.slash("/break 5")
	local set = BigWigsBreak.consoleOptions.args.enable.set
	set(false)
	wow.eq(left(), nil)
	wow.advance(3)
	wow.slash("/break 5")
	wow.eq(table.getn(sent), 2)
	wow.eq(left(), nil)
	set(true)
end)

wow.test("/break of another addon is left to it, /bwbreak always works", function()
	reset()
	wow.eq(SLASH_BIGWIGSBREAK2, "/break")
	SlashCmdList["OTHERADDON"] = function() end
	SLASH_OTHERADDON1, SLASH_OTHERADDON2 = "/other", "/Break"
	BigWigs:ToggleModuleActive(BigWigsBreak, false)
	BigWigs:ToggleModuleActive(BigWigsBreak, true)
	wow.eq(SLASH_BIGWIGSBREAK2, nil)
	wow.slash("/bwbreak 5")
	wow.eq(sent[1], "BreakSync 300")
	SlashCmdList["OTHERADDON"], SLASH_OTHERADDON1, SLASH_OTHERADDON2 = nil, nil, nil
	BigWigs:ToggleModuleActive(BigWigsBreak, false)
	BigWigs:ToggleModuleActive(BigWigsBreak, true)
	wow.eq(SLASH_BIGWIGSBREAK2, "/break")
end)

wow.test("test mode sends nothing", function()
	reset()
	GetNumRaidMembers = function() return 0 end
	BigWigs:SetTestMode(true)
	BigWigsBreak:Sync("BreakSync 300")
	wow.eq(table.getn(sent), 0)
	GetNumRaidMembers = function() return 3 end
	BigWigs:SetTestMode(false)
	BigWigs:ToggleActive(true)
end)

wow.test("flash: a pull timer and a ready check, one option for all", function()
	reset()
	BigWigsPulltimer:BigWigs_PullCommand(10)
	wow.eq(flashes, 1)
	BigWigsPulltimer:BigWigs_StopPulltimer()
	wow.fire("READY_CHECK", "Assist", 30)
	wow.eq(flashes, 2)
	BigWigsFlash.consoleOptions.args.enable.set(false)
	wow.fire("READY_CHECK", "Assist", 30)
	BigWigsBreak:EndBreak()
	wow.eq(flashes, 2)
	BigWigsFlash.consoleOptions.args.enable.set(true)
end)

wow.test("flash with UnitXP_SP3 only, then without any DLL", function()
	reset()
	FlashClientIcon = nil
	local calls = {}
	local hasUnitXP, unitXP = BigWigs.HasUnitXP, UnitXP
	BigWigs.HasUnitXP = function() return true end
	UnitXP = function(a, b) table.insert(calls, a .. " " .. b) end
	BigWigsFlash:Flash()
	wow.eq(table.concat(calls, "|"), "notify taskbarIcon")
	UnitXP = function() error("this version has no notify") end
	BigWigsFlash:Flash()
	BigWigs.HasUnitXP = function() return false end
	UnitXP = unitXP
	BigWigsFlash:Flash()
	wow.fire("READY_CHECK", "Assist", 30)
	BigWigs.HasUnitXP = hasUnitXP
	wow.eq(table.getn(calls), 1)
end)
