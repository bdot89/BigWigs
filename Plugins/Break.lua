assert(BigWigs, "BigWigs not found!")

--[[
A break for the whole raid, with a bar and a warning before the end.

Usage (raid leader and assistants, as for /pull):
/break 5		a break of 5 minutes. Also "/break 7.5" and "/break 1m30s".
/break 0		cancels it

/bwbreak does the same, for when another addon already uses /break.
The end of the break is kept with the character: the bar comes back after a /reload.
--]]

local L = AceLibrary("AceLocale-2.2"):new("BigWigsBreak")

local syncName = {
	start = "BreakSync",	-- <seconds>
	stop = "BreakStopSync",
}
local icon = "INV_Misc_Fork&Knife"
local LONGEST = 3600

L:RegisterTranslations("enUS", function() return {
	["Break"] = true,
	["Options for the break timer."] = true,
	["Enable"] = true,
	["Show the breaks started with /break (minutes) by the raid leader or an assistant."] = true,
	["You have to be the raid leader or an assistant"] = true,
	["Usage: /break <minutes>, for example /break 5. /break 0 cancels it."] = true,
	start_message = "Break of %s (sent by %s)",
	stop_message = "Break cancelled (sent by %s)",
	minute_message = "The break ends in 1 minute",
	seconds_message = "The break ends in 10 seconds",
	end_message = "The break is over!",
	minutes = "%d min",
	seconds = "%d s",
} end)

L:RegisterTranslations("esES", function() return {
	["Break"] = "Pausa",
	["Options for the break timer."] = "Opciones del temporizador de pausa.",
	["Enable"] = "Activar",
	["Show the breaks started with /break (minutes) by the raid leader or an assistant."] = "Muestra las pausas iniciadas con /break (minutos) por el líder de la banda o un asistente.",
	["You have to be the raid leader or an assistant"] = "Tienes que ser líder o asistente para hacerlo",
	["Usage: /break <minutes>, for example /break 5. /break 0 cancels it."] = "Uso: /break <minutos>, por ejemplo /break 5. /break 0 la cancela.",
	start_message = "Pausa de %s (enviado por %s)",
	stop_message = "Pausa cancelada (enviado por %s)",
	minute_message = "La pausa termina en 1 minuto",
	seconds_message = "La pausa termina en 10 segundos",
	end_message = "¡La pausa ha terminado!",
} end)

L:RegisterTranslations("zhCN", function() return {
	["Break"] = "休息",
	["Options for the break timer."] = "休息计时选项。",
	["Enable"] = "启用",
	["Show the breaks started with /break (minutes) by the raid leader or an assistant."] = "显示团长或助理用 /break（分钟）开始的休息。",
	["You have to be the raid leader or an assistant"] = "你必须是团长或助理",
	["Usage: /break <minutes>, for example /break 5. /break 0 cancels it."] = "用法：/break <分钟>，例如 /break 5。/break 0 取消。",
	start_message = "休息 %s（由 %s 发送）",
	stop_message = "休息已取消（由 %s 发送）",
	minute_message = "休息将在 1 分钟后结束",
	seconds_message = "休息将在 10 秒后结束",
	end_message = "休息结束！",
	minutes = "%d 分钟",
	seconds = "%d 秒",
} end)

BigWigsBreak = BigWigs:NewModule(L["Break"], "AceConsole-2.0")
BigWigsBreak.revision = 30212
BigWigsBreak.defaultDB = {
	enable = true,
}
BigWigsBreak.consoleCmd = "break"
BigWigsBreak.consoleOptions = {
	type = "group",
	name = L["Break"],
	desc = L["Options for the break timer."],
	args = {
		enable = {
			type = "toggle",
			name = L["Enable"],
			desc = L["Show the breaks started with /break (minutes) by the raid leader or an assistant."],
			order = 1,
			get = function() return BigWigsBreak.db.profile.enable end,
			set = function(v)
				BigWigsBreak.db.profile.enable = v
				if not v then BigWigsBreak:StopBreak() end
			end,
		},
	},
}

------------------------------
--         Command          --
------------------------------

-- seconds, nil when the text is not a duration
local function parse(text)
	text = string.lower(string.gsub(text or "", "%s", ""))
	local minutes = tonumber(text)
	if minutes then return minutes >= 0 and minutes * 60 or nil end
	local _, _, m, s = string.find(text, "^(%d+)m(%d+)s?$")
	if m then return m * 60 + s end
	_, _, m = string.find(text, "^(%d+)m$")
	if m then return m * 60 end
	_, _, s = string.find(text, "^(%d+)s$")
	return s and tonumber(s)
end

local function command(text)
	BigWigsBreak:Command(text)
end

-- another addon's command stays its own
local function isTaken(slash)
	for name, handler in pairs(SlashCmdList) do
		local i = 1
		local text = getglobal("SLASH_" .. name .. i)
		while text and handler ~= command do
			if type(text) == "string" and string.lower(text) == slash then return true end
			i = i + 1
			text = getglobal("SLASH_" .. name .. i)
		end
	end
	return false
end

function BigWigsBreak:Command(text)
	if not (IsRaidLeader() or IsRaidOfficer()) then
		self:Print(L["You have to be the raid leader or an assistant"])
		return
	end
	local seconds = parse(text)
	if not seconds or seconds > 0 and seconds < 1 then
		self:Print(L["Usage: /break <minutes>, for example /break 5. /break 0 cancels it."])
	elseif seconds == 0 then
		self:Sync(syncName.stop)
	else
		self:Sync(syncName.start .. " " .. math.floor(math.min(seconds, LONGEST) + .5))
	end
end

------------------------------
--      Initialization      --
------------------------------

function BigWigsBreak:OnEnable()
	self:RegisterEvent("BigWigs_RecvSync")
	-- (the sender hears their own message twice, the second time from the server)
	self:ThrottleSync(2, syncName.start)
	self:ThrottleSync(2, syncName.stop)

	if SlashCmdList then
		SlashCmdList["BIGWIGSBREAK"] = command
		setglobal("SLASH_BIGWIGSBREAK1", "/bwbreak")
		setglobal("SLASH_BIGWIGSBREAK2", not isTaken("/break") and "/break" or nil)
	end

	-- after a /reload; the raid's list may come a moment after the login
	self:ScheduleEvent("BigWigsBreakRestore", self.Restore, 1, self)
end

------------------------------
--         The raid         --
------------------------------

-- rank in the raid (0 member, 1 assistant, 2 leader); nil: not in it
local function rankOf(player)
	for i = 1, GetNumRaidMembers() do
		local name, rank = GetRaidRosterInfo(i)
		if name == player then return rank end
	end
end

function BigWigsBreak:BigWigs_RecvSync(sync, rest, nick)
	if sync ~= syncName.start and sync ~= syncName.stop then return end
	if not self.db.profile.enable then return end
	if (rankOf(nick) or 0) == 0 then return end
	if sync == syncName.stop then
		if self:StopBreak() then
			self:Message(string.format(L["stop_message"], nick), "Attention", false)
		end
		return
	end
	local seconds = tonumber(rest)
	if not seconds or seconds < 1 or seconds > LONGEST then return end
	self:StartBreak(seconds, nick)
	self:Message(string.format(L["start_message"], self:FormatTime(seconds), nick), "Attention", false)
end

function BigWigsBreak:FormatTime(seconds)
	local m, s = math.floor(seconds / 60), math.mod(seconds, 60)
	local text = m > 0 and string.format(L["minutes"], m) or ""
	if s > 0 then text = text .. (m > 0 and " " or "") .. string.format(L["seconds"], s) end
	return text
end

function BigWigsBreak:Restore()
	local saved = BigWigs.db.char.breakTimer
	if type(saved) ~= "table" then return end
	local left = (tonumber(saved.ends) or 0) - time()
	if left < 1 or left > LONGEST or not rankOf(saved.by) then
		BigWigs.db.char.breakTimer = nil
	elseif self.db.profile.enable then
		self:StartBreak(left, saved.by)
	end
end

function BigWigsBreak:StartBreak(seconds, by)
	self:StopBreak()
	BigWigs.db.char.breakTimer = { ends = time() + seconds, by = by }
	self.running = true
	self:Bar(L["Break"], seconds, icon, true, "White")
	-- (said in the raid at the start and at the end only)
	if seconds > 75 then self:DelayedMessage(seconds - 60, L["minute_message"], "Attention", true, false) end
	if seconds > 15 then self:DelayedMessage(seconds - 10, L["seconds_message"], "Attention", true) end
	self:ScheduleEvent("BigWigsBreakEnd", self.EndBreak, seconds, self)
end

function BigWigsBreak:EndBreak()
	self:StopBreak()
	self:Message(L["end_message"], "Important", false, "Long")
	BigWigsFlash:Flash()
end

-- true when there was one
function BigWigsBreak:StopBreak()
	local was = self.running
	self.running = nil
	BigWigs.db.char.breakTimer = nil
	self:RemoveBar(L["Break"])
	self:CancelDelayedMessage(L["minute_message"])
	self:CancelDelayedMessage(L["seconds_message"])
	self:CancelScheduledEvent("BigWigsBreakEnd")
	return was
end
