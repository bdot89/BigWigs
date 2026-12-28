assert(BigWigs, "BigWigs not found!")

local BWL = nil
local BZ = AceLibrary("Babble-Zone-2.2")
local L = AceLibrary("AceLocale-2.2"):new("BigWigsVersionQuery")
local tablet = AceLibrary("Tablet-2.0")
local dewdrop = AceLibrary("Dewdrop-2.0")

local COLOR_GREEN = "00ff00"
local COLOR_RED = "ff0000"
local COLOR_WHITE = "ffffff"
local COLOR_GREY = "808080"

-- The DLLs each player has, asked along with the versions (issue #192). A sync of its own: PEPO_BWVR
-- keeps its format for the older versions and the other forks, which ignore a sync they don't know.
--   BWDLL <format> <nampower> <SuperWoW> <ClassicAPI> <DucielPerf> <UnitXP_SP3>
-- each one a version, ABSENT, or NO_VERSION (there, but its version can't be read). A player who
-- doesn't answer, or an entry that can't be read, is unknown (nil): never counted as absent.
local DLL_SYNC = "BWDLL"
local DLL_FORMAT = 1
local DLLS = { "nampower", "SuperWoW", "ClassicAPI", "DucielPerf", "UnitXP_SP3" }
local ABSENT = "-"
local NO_VERSION = "?"
local UNREAD = "~" -- in the record only
local VERSION_LENGTH = 16 -- 5 of them stay far below the 255 characters of an addon message
-- The record: db.realm.dlls[player] = "<yyyymmdd> <the five entries>", or the date alone for a
-- player who was asked and never answered. The oldest goes when there are too many.
local RECORD_MAX = 500
local RECORD_DAYS = 30 -- what the summary covers

-- The DucielPerf that is recommended, and the ClassicAPI from which an older one is safe: before it, or
-- without it, the client refuses the 64x4 textures of the ground drawings, which can crash it later.
local DUCIELPERF_RECOMMENDED = "2.0"
local CLASSICAPI_SAFE = "1.17.9"
local DUCIELPERF_RELEASES = "https://git.duciel.dev/duciel/DucielPerf/releases"
local NOTICE_DELAY = 12 -- seconds in the world: after what the addons write at login (DucielPerf's own warnings: 10)

-- At a login the client runs this file before the character exists, at a /reload after. (Not always with
-- ClassicAPI and DucielPerf: PLAYER_ENTERING_WORLD tells there, see below.)
local isLogin = (UnitLevel("player") or 0) == 0

local isInitialQuery = true

local fork = GetAddOnMetadata("BigWigs", "X-Fork")
local website = GetAddOnMetadata("BigWigs", "X-Website")

---------------------------------
--      Localization           --
---------------------------------

L:RegisterTranslations("enUS", function()
	return {
		["versionquery"] = true,
		["Version Query"] = true,
		["Commands for querying the raid for Big Wigs versions."] = true,
		["Query already running, please wait 5 seconds before trying again."] = true,
		["Querying versions for "] = true,
		["Big Wigs Version Query"] = true,
		["Close window"] = true, -- I know, it's really a Tablet.
		["Green versions are newer than yours, red are older, and white are the same."] = true,
		["Player"] = true,
		["Version"] = true,
		["Current zone"] = true,
		["<zone>"] = true,
		["The given zone is invalid."] = true,
		["Version query done."] = true,
		["Runs a version query on your current zone."] = true,
		["Closes the version query window."] = true,
		["current"] = true,
		["Runs a version query on the given zone."] = true,
		["Zone"] = true,
		["zone"] = true,
		["missing module"] = true,
		["offline"] = true,
		["no response"] = true,
		["unknown"] = true,
		["Legacy"] = true,
		["BigWigs"] = true,
		["Runs a version query on the BigWigs core."] = true,
		["Nr Replies"] = true,

		["DLL record"] = true,
		["Prints how many raiders have each DLL, from the version queries of the last 30 days."] = true,
		["No DLL recorded in the last 30 days: run a version query in a raid."] = true,
		["DLLs of %d raiders, last 30 days (%d never answered):"] = true,
		["%s: %d present, %d absent, %d unknown"] = true,
		[" (%d%% of the known ones)"] = true,
		["Versions: "] = true,
		["DLL"] = true,
		["Present"] = true,
		["Absent"] = true,
		["Unknown"] = true,
		["present"] = true,
		["absent"] = true,
		["DLLs: \"present\" = version not readable, \"?\" = unknown (no answer, or a Big Wigs too old to tell)."] = true,

		["DucielPerf %s: its drawings on the ground can crash the game. Version %s or newer fixes it: %s"] = true,
		["DucielPerf %s is installed, version %s or newer is recommended: %s"] = true,

		["OutOfDate"] = "Your "..fork.." Big Wigs might be out of date!\nPlease visit "..website.." to get the latest version.",
		["Close"] = true,
		["Cancel"] = true,

		["People with outdated [fork] BigWigs:"] = "People with outdated "..fork.." BigWigs:",
		["Notify old versions"] = true,
		["List people with old versions to raid chat."] = true,
		["Download newest version from [website]"] = "Download newest version from "..website,

		["Show popup"] = true,
		["Show popup warning on out of date version"] = true,
	}
end)

---------------------------------
--      Addon Declaration      --
---------------------------------

BigWigsVersionQuery = BigWigs:NewModule("Version Query")

BigWigsVersionQuery.defaultDB = {
	versionpopup = false,
}
BigWigsVersionQuery.consoleCmd = L["versionquery"]
BigWigsVersionQuery.consoleOptions = {
	type = "group",
	name = L["Version Query"],
	desc = L["Commands for querying the raid for Big Wigs versions."],
	args = {
		[L["BigWigs"]] = {
			type = "execute",
			name = L["BigWigs"],
			order = 1,
			desc = L["Runs a version query on the BigWigs core."],
			func = function()
				BigWigsVersionQuery:QueryVersion("BigWigs")
			end,
		},
		[L["current"]] = {
			type = "execute",
			name = L["Current zone"],
			order = 2,
			desc = L["Runs a version query on your current zone."],
			func = function()
				BigWigsVersionQuery:QueryVersion()
			end,
		},
		[L["zone"]] = {
			type = "text",
			name = L["Zone"],
			order = 3,
			desc = L["Runs a version query on the given zone."],
			usage = L["<zone>"],
			get = false,
			set = function(zone)
				BigWigsVersionQuery:QueryVersion(zone)
			end,
		},
		dlls = {
			type = "execute",
			name = L["DLL record"],
			order = 4,
			desc = L["Prints how many raiders have each DLL, from the version queries of the last 30 days."],
			func = function()
				BigWigsVersionQuery:PrintDllRecord()
			end,
		},
		spacer = {
			type = "header",
			name = " ",
			order = 10,
		},
		versionpopup = {
			type = "toggle",
			name = L["Show popup"],
			desc = L["Show popup warning on out of date version"],
			order = 12,
			get = function()
				return BigWigsVersionQuery.db.profile.versionpopup
			end,
			set = function(v)
				BigWigsVersionQuery.db.profile.versionpopup = v
			end,
		},
	}
}

------------------------------
--      Initialization      --
------------------------------

function BigWigsVersionQuery:Test()
	BigWigsVersionQuery:QueryVersion("BigWigs")
end

function BigWigsVersionQuery:OnEnable()
	self.queryRunning = nil
	self.responseTable = {}
	self.dllTable = {}
	self.zoneRevisions = nil
	self.currentZone = ""
	self.OutOfDateShown = false
	isInitialQuery = true -- reset after /console reloadui

	BWL = AceLibrary("AceLocale-2.2"):new("BigWigs")

	self:RegisterEvent("BigWigs_RecvSync")
	self:RegisterEvent("BigWigs_ModulePackLoaded")
	self:TriggerEvent("BigWigs_ThrottleSync", "BWVQ", 0)
	self:TriggerEvent("BigWigs_ThrottleSync", "BWVR", 0)
	self:TriggerEvent("BigWigs_ThrottleSync", "PEPO_BWVR", 0)
	self:TriggerEvent("BigWigs_ThrottleSync", DLL_SYNC, 0) -- (many players send the same text)

	self:ScheduleEvent("versionquerytest", BigWigsVersionQuery.Test, 3, self) -- automatically check version after joining a raid, 3s delay to populate raid information after a relog
end

function BigWigsVersionQuery:PopulateRevisions()
	self.zoneRevisions = {}
	for name, module in self.core:IterateModules() do
		if module:IsBossModule() and module.zonename and type(module.zonename) == "string" then
			-- Make sure to get the enUS zone name.
			local zone = BZ:HasReverseTranslation(module.zonename) and BZ:GetReverseTranslation(module.zonename) or module.zonename
			-- Get the abbreviated name from BW Core.
			local zoneAbbr = BWL:HasTranslation(zone) and BWL:GetTranslation(zone) or nil
			if not self.zoneRevisions[zone] or module.revision > self.zoneRevisions[zone] then
				self.zoneRevisions[zone] = module.revision
			end
			if zoneAbbr and (not self.zoneRevisions[zoneAbbr] or module.revision > self.zoneRevisions[zoneAbbr]) then
				self.zoneRevisions[zoneAbbr] = module.revision
			end
		end
	end
	self.zoneRevisions["BigWigs"] = self.core.revision
end

-- the raid's modules are loaded on entering it, after the first list was made
function BigWigsVersionQuery:BigWigs_ModulePackLoaded()
	if self.zoneRevisions then
		self:PopulateRevisions()
	end
end

------------------------------
--      DLLs                --
------------------------------

-- A version as one word of the sync, NO_VERSION when nothing readable is left.
local function versionWord(version)
	local word = string.sub(string.gsub(tostring(version or ""), "[^%w%.%-_]", ""), 1, VERSION_LENGTH)
	return string.find(word, "%w") and word or NO_VERSION
end

-- How each DLL tells its version (checked in game and in their sources)
local readDll = {
	-- major, minor, patch
	function()
		if type(GetNampowerVersion) ~= "function" then return ABSENT end
		local ok, major, minor, patch = pcall(GetNampowerVersion)
		if not ok or not major then return NO_VERSION end
		return versionWord(major .. "." .. (minor or 0) .. "." .. (patch or 0))
	end,
	function()
		if not SUPERWOW_VERSION then return ABSENT end
		return versionWord(SUPERWOW_VERSION)
	end,
	-- a number: 12502 is 1.25.2
	function()
		local version = tonumber(CLASSIC_API_VERSION)
		if version then
			return versionWord(math.floor(version / 10000) .. "." .. math.floor(math.mod(version, 10000) / 100)
				.. "." .. math.mod(version, 100))
		end
		return type(GetClassicExpansionLevel) == "function" and NO_VERSION or ABSENT
	end,
	-- DucielPerf_GetVersion is not for Lua: the version is in the table it shares with WeirdUtils,
	-- whose own DLL has the function too, without this entry
	function()
		if type(GetWeirdUtilsVersion) == "function" then
			local ok, version = pcall(GetWeirdUtilsVersion, "ducielperf")
			if ok and version then return versionWord(version) end
		end
		return (type(DucielPerf_GetSetting) == "function" or type(DP_GetModelStats) == "function") and NO_VERSION or ABSENT
	end,
	-- the tag of the release; before it had one, the date it was built
	function()
		if not pcall(UnitXP, "nop", "nop") then return ABSENT end
		local ok, tag = pcall(UnitXP, "version", "tag")
		if ok and type(tag) == "string" and versionWord(tag) ~= NO_VERSION then return versionWord(tag) end
		local built
		ok, built = pcall(UnitXP, "version", "coffTimeDateStamp")
		if ok and type(built) == "number" and built > 0 then return versionWord(date("%Y-%m-%d", built)) end
		return NO_VERSION
	end,
}

function BigWigsVersionQuery:OwnDlls()
	local dlls = {}
	for i = 1, table.getn(DLLS) do dlls[i] = readDll[i]() end
	return dlls
end

-- Whether a version comes before another: number by number (1.10 is after 1.9, 2.0-rc5 counts as 2.0).
-- nil if one of them has no number to read.
function BigWigsVersionQuery:IsOlder(version, than)
	local function numbers(text)
		local _, _, digits = string.find(tostring(text or ""), "^[vV]?(%d[%d%.]*)")
		if not digits then return end
		local list = {}
		for n in string.gfind(digits, "%d+") do table.insert(list, tonumber(n)) end
		return list
	end
	local a, b = numbers(version), numbers(than)
	if not a or not b then return end
	for i = 1, math.max(table.getn(a), table.getn(b)) do
		local x, y = a[i] or 0, b[i] or 0
		if x ~= y then return x < y end
	end
	return false
end

-- The line for a player whose DucielPerf is older than the recommended one, else nil. Nothing without
-- the DLL, nor when its version can't be read: all its releases tell it, so nothing says it is an old one.
function BigWigsVersionQuery:DucielPerfNotice()
	local dlls = self:OwnDlls()
	local classicApi, ducielPerf = dlls[3], dlls[4]
	if not self:IsOlder(ducielPerf, DUCIELPERF_RECOMMENDED) then return end
	local risk = classicApi == ABSENT or self:IsOlder(classicApi, CLASSICAPI_SAFE)
	return string.format(risk and L["DucielPerf %s: its drawings on the ground can crash the game. Version %s or newer fixes it: %s"]
		or L["DucielPerf %s is installed, version %s or newer is recommended: %s"],
		ducielPerf, DUCIELPERF_RECOMMENDED, DUCIELPERF_RELEASES)
end

-- Once per login, whether BigWigs is on or not (it is off outside a raid): a frame of its own.
local loginFrame = CreateFrame("Frame")
loginFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
loginFrame:SetScript("OnEvent", function()
	loginFrame:UnregisterAllEvents()
	-- (a recent ClassicAPI gives this event a first argument: true at a login)
	if not isLogin and not (CLASSIC_API_VERSION and (arg1 == 1 or arg1 == true)) then return end
	local left = NOTICE_DELAY
	loginFrame:SetScript("OnUpdate", function()
		left = left - arg1
		if left > 0 then return end
		loginFrame:SetScript("OnUpdate", nil)
		local notice = BigWigsVersionQuery:DucielPerfNotice()
		if notice then BigWigs:Print("%s", notice) end
	end)
end)

-- The five entries of a text, nil for one that is missing or can't be read; nil if none can.
local function parseDlls(text)
	local dlls, i, read = {}, 0, nil
	for word in string.gfind(text, "%S+") do
		i = i + 1
		if i > table.getn(DLLS) then break end -- (a DLL added by a later version)
		if word == ABSENT or word == NO_VERSION or (word ~= UNREAD and versionWord(word) == word) then
			dlls[i] = word
			read = true
		end
	end
	return read and dlls or nil
end

function BigWigsVersionQuery:SendDlls()
	self:TriggerEvent("BigWigs_SendSync", DLL_SYNC .. " " .. DLL_FORMAT .. " " .. table.concat(self:OwnDlls(), " "))
end

function BigWigsVersionQuery:ReceiveDlls(rest, nick)
	local _, _, version, text = string.find(rest or "", "^(%d+)%s+(.+)$")
	local dlls = version and parseDlls(text)
	if not dlls or not nick then return end
	self.dllTable[nick] = dlls
	self:RecordDlls(nick, dlls)
	-- 40 answers in a second: the window is drawn again once for all of them
	if self.windowShown and not self:IsEventScheduled("BigWigsVersionQueryDraw") then
		self:ScheduleEvent("BigWigsVersionQueryDraw", self.RefreshTablet, 0.5, self)
	end
end

-- dlls nil: asked, no answer. What the player answered before is kept then.
function BigWigsVersionQuery:RecordDlls(name, dlls)
	if GetNumRaidMembers() == 0 then return end
	local realm = self.db.realm
	if type(realm.dlls) ~= "table" then realm.dlls = {} end
	local record = realm.dlls
	local known = record[name]
	if not dlls and known and string.find(known, " ") then return end

	local line = date("%Y%m%d")
	if dlls then
		for i = 1, table.getn(DLLS) do line = line .. " " .. (dlls[i] or UNREAD) end
	end
	record[name] = line
	if known then return end

	local count, oldest = 0, nil
	for player, text in pairs(record) do
		count = count + 1
		if player ~= name and (not oldest or text < record[oldest]) then oldest = player end
	end
	if count > RECORD_MAX and oldest then record[oldest] = nil end
end

-- The players of the raid who were online and didn't answer.
function BigWigsVersionQuery:RecordSilent()
	for i = 1, GetNumRaidMembers() do
		local name, _, _, _, _, _, _, online = GetRaidRosterInfo(i)
		if name and online and not self.dllTable[name] then
			self:RecordDlls(name, nil)
		end
	end
end

-- Adds a player to the totals: totals[i] = { present, absent, unknown, versions }.
local function newTotals()
	local totals = {}
	for i = 1, table.getn(DLLS) do totals[i] = { present = 0, absent = 0, unknown = 0, versions = {} } end
	return totals
end

local function addDlls(totals, dlls)
	for i = 1, table.getn(DLLS) do
		local entry, total = dlls and dlls[i], totals[i]
		if not entry then
			total.unknown = total.unknown + 1
		elseif entry == ABSENT then
			total.absent = total.absent + 1
		else
			total.present = total.present + 1
			total.versions[entry] = (total.versions[entry] or 0) + 1
		end
	end
end

function BigWigsVersionQuery:PrintDllRecord()
	local since = date("%Y%m%d", time() - RECORD_DAYS * 86400)
	local totals, players, silent = newTotals(), 0, 0
	for _, line in pairs(self.db.realm.dlls or {}) do
		local _, _, day, text = string.find(line, "^(%d+)%s*(.*)$")
		if day and day >= since then
			local dlls = parseDlls(text)
			players = players + 1
			if not dlls then silent = silent + 1 end
			addDlls(totals, dlls)
		end
	end
	if players == 0 then
		self.core:Print(L["No DLL recorded in the last 30 days: run a version query in a raid."])
		return
	end
	self.core:Print(string.format(L["DLLs of %d raiders, last 30 days (%d never answered):"], players, silent))
	for i, name in ipairs(DLLS) do
		local total = totals[i]
		local text = string.format(L["%s: %d present, %d absent, %d unknown"], name, total.present, total.absent, total.unknown)
		local known = total.present + total.absent
		if known > 0 then
			-- (rounded down: 94.9% must not read as 95%)
			text = text .. string.format(L[" (%d%% of the known ones)"], math.floor(total.present * 100 / known))
		end
		local versions = {}
		for version, count in pairs(total.versions) do table.insert(versions, { version, count }) end
		table.sort(versions, function(a, b)
			if a[2] ~= b[2] then return a[2] > b[2] end
			return a[1] > b[1]
		end)
		for n, version in ipairs(versions) do
			text = text .. (n == 1 and ". " .. L["Versions: "] or ", ") .. version[1] .. " x" .. version[2]
		end
		self.core:Print("%s", text) -- (Print formats a text that has a "%")
	end
end

------------------------------
--      Event Handlers      --
------------------------------

function BigWigsVersionQuery:RefreshTablet()
	if tablet:IsRegistered("BigWigs_VersionQuery") and not tablet:IsAttached("BigWigs_VersionQuery") then
		tablet:Refresh("BigWigs_VersionQuery")
	end
end

function BigWigsVersionQuery:UpdateTablet()
	self.windowShown = true
	if not tablet:IsRegistered("BigWigs_VersionQuery") then
		tablet:Register("BigWigs_VersionQuery",
				"children", function()
					tablet:SetTitle(L["Big Wigs Version Query"])
					self:OnTooltipUpdate()
				end,
				"clickable", true,
				"showTitleWhenDetached", true,
				"showHintWhenDetached", true,
				"cantAttach", true,
				"menu", function()
					dewdrop:AddLine(
							"text", L["BigWigs"],
							"tooltipTitle", L["BigWigs"],
							"tooltipText", L["Runs a version query on the BigWigs core."],
							"func", function()
								self:QueryVersion("BigWigs")
							end)
					dewdrop:AddLine(
							"text", L["Current zone"],
							"tooltipTitle", L["Current zone"],
							"tooltipText", L["Runs a version query on your current zone."],
							"func", function()
								self:QueryVersion()
							end)
					dewdrop:AddLine(
							"text", L["Notify old versions"],
							"tooltipTitle", L["Notify old versions"],
							"tooltipText", L["List people with old versions to raid chat."],
							"func", function()
								self:NotifyOldVersions()
							end)
					dewdrop:AddLine(
							"text", L["Close window"],
							"tooltipTitle", L["Close window"],
							"tooltipText", L["Closes the version query window."],
							"func", function()
								tablet:Attach("BigWigs_VersionQuery");
								dewdrop:Close()
							end)
				end
		)
	end
	if tablet:IsAttached("BigWigs_VersionQuery") then
		tablet:Detach("BigWigs_VersionQuery")
	else
		tablet:Refresh("BigWigs_VersionQuery")
	end
end

function BigWigsVersionQuery:UpdateVersions()
	for name, entry in pairs(self.responseTable) do
		if not self.zoneRevisions then
			return
		end
		if entry[2] == fork then
			if self.zoneRevisions[self.currentZone] and entry[1] > self.zoneRevisions[self.currentZone] then
				self:IsOutOfDate()
			end
		end
	end

	if not isInitialQuery then
		self:UpdateTablet()
	end
end

function BigWigsVersionQuery:IsOutOfDate()
	if not self.OutOfDateShown then
		self.OutOfDateShown = true
		BigWigs:Print(L["OutOfDate"])

		if self.db.profile.versionpopup then
			local dialog = nil
			StaticPopupDialogs["BigWigsOutOfDateDialog"] = {
				text = L["OutOfDate"],
				button1 = L["Close"],
				button2 = L["Cancel"],
				OnAccept = function()
					StaticPopup_Hide("BigWigsOutOfDateDialog")
				end,
				OnCancel = function()
					StaticPopup_Hide("BigWigsOutOfDateDialog")
				end,
				OnShow = function(self, data)
					local editbox = getglobal(this:GetName() .. "WideEditBox")
					editbox:SetText(website)
					editbox:SetWidth(250)
					editbox:ClearFocus()
					editbox:HighlightText()
					getglobal(this:GetName() .. "Button2"):Hide()
				end,
				hasEditBox = true,
				hasWideEditBox = true,
				maxLetters = 42,
				timeout = 0,
				whileDead = true,
				hideOnEscape = true,
				preferredIndex = 3, -- avoid some UI taint, see http://www.wowace.com/announcements/how-to-avoid-some-ui-taint/
			}
			local dialog = StaticPopup_Show("BigWigsOutOfDateDialog")
		end
	end
end

function BigWigsVersionQuery:NotifyOldVersions()
	local line = ""
	for name, entry in pairs(self.responseTable) do
		if entry[2] == fork and self.zoneRevisions[self.currentZone] and entry[1] < self.zoneRevisions[self.currentZone] then
			if line == "" then
				line = name
			else
				line = line .. " " .. name
			end
		end
	end
	BigWigs:SendChat(L["People with outdated [fork] BigWigs:"], "RAID")
	BigWigs:SendChat(line, "RAID")
	BigWigs:SendChat(L["Download newest version from [website]"], "RAID")
end

function BigWigsVersionQuery:OnTooltipUpdate()
	local zoneCat = tablet:AddCategory(
			"columns", 1,
			"text", L["Zone"],
			"child_justify1", "LEFT"
	)
	zoneCat:AddLine("text", self.currentZone)
	local playerscat = tablet:AddCategory(
			"columns", 1,
			"text", L["Nr Replies"],
			"child_justify1", "LEFT"
	)
	playerscat:AddLine("text", self.responses)
	local totals = newTotals()
	local names = {}
	for name in pairs(self.responseTable) do
		table.insert(names, name)
		addDlls(totals, self.dllTable[name])
	end
	table.sort(names)

	local dllcat = tablet:AddCategory(
			"columns", 4,
			"text", L["DLL"],
			"text2", L["Present"],
			"text3", L["Absent"],
			"text4", L["Unknown"],
			"child_justify1", "LEFT"
	)
	for i, dll in ipairs(DLLS) do
		dllcat:AddLine("text", dll, "text2", "|cff" .. COLOR_GREEN .. totals[i].present .. "|r",
				"text3", "|cff" .. COLOR_RED .. totals[i].absent .. "|r",
				"text4", "|cff" .. COLOR_GREY .. totals[i].unknown .. "|r")
	end

	-- (a Tablet has 6 columns at most: the version is next to the name)
	local cat = tablet:AddCategory(
			"columns", 6,
			"text", L["Player"] .. " / " .. L["Version"],
			"text2", DLLS[1], "text3", DLLS[2], "text4", DLLS[3], "text5", DLLS[4], "text6", DLLS[5],
			"child_justify1", "LEFT"
	)
	for _, name in ipairs(names) do
		local entry = self.responseTable[name]
		local version
		if entry[1] == -1 then
			version = "|cff" .. COLOR_RED .. entry[2] .. " " ..  L["missing module"] .. "|r"
		else
			local color = COLOR_GREY

			-- if they are using the same fork as us, compare revisions
			if entry[2] == fork then
				color = COLOR_WHITE
				if not self.zoneRevisions then
					self:PopulateRevisions()
				end
				if self.zoneRevisions[self.currentZone] and entry[1] > self.zoneRevisions[self.currentZone] then
					self:IsOutOfDate()
					color = COLOR_GREEN
				elseif self.zoneRevisions[self.currentZone] and entry[1] < self.zoneRevisions[self.currentZone] then
					color = COLOR_RED
				end
			elseif entry[1] == -3 then -- no response
				color = COLOR_RED
			end

			-- (-2 offline, -3 no response: the text says it)
			version = "|cff" .. color .. entry[2] .. (entry[1] and entry[1] >= 0 and " " .. entry[1] or "") .. "|r"
		end

		local dlls, cell = self.dllTable[name], {}
		for i = 1, table.getn(DLLS) do
			local dll = dlls and dlls[i]
			if not dll then
				cell[i] = "|cff" .. COLOR_GREY .. "?|r"
			elseif dll == ABSENT then
				cell[i] = "|cff" .. COLOR_RED .. L["absent"] .. "|r"
			else
				cell[i] = "|cff" .. COLOR_WHITE .. (dll == NO_VERSION and L["present"] or dll) .. "|r"
			end
		end
		cat:AddLine("text", name .. "  " .. version, "text2", cell[1], "text3", cell[2], "text4", cell[3],
				"text5", cell[4], "text6", cell[5])
	end

	tablet:SetHint(L["Green versions are newer than yours, red are older, and white are the same."] .. "\n"
			.. L["DLLs: \"present\" = version not readable, \"?\" = unknown (no answer, or a Big Wigs too old to tell)."])
end

function BigWigsVersionQuery:QueryVersion(zone)
	if self.queryRunning then
		self.core:Print(L["Query already running, please wait 5 seconds before trying again."])
		return
	end
	if not zone or zone == "" or type(zone) ~= "string" then
		zone = BigWigs:ZoneName(GetRealZoneText())
	end
	-- If this is a shorthand zone, convert it to enUS full.
	-- Also, if this is a shorthand, we can't really know if the user is enUS or not.

	if not BWL then
		BWL = AceLibrary("AceLocale-2.2"):new("BigWigs")
	end
	if BWL ~= nil and zone ~= nil and type(zone) == "string" and BWL:HasReverseTranslation(zone) then
		zone = BWL:GetReverseTranslation(zone)
		-- If there is a translation for this to GetLocale(), get it, so we can
		-- print the zone name in the correct locale.
		if BZ:HasTranslation(zone) then
			zone = BZ:GetTranslation(zone)
		end
	end

	if not zone then
		error(L["The given zone is invalid."])
		return
	end

	-- ZZZ |zone| should be translated here.
	if not isInitialQuery then
		self.core:Print(L["Querying versions for "] .. "|cff" .. COLOR_GREEN .. zone .. "|r.")
	end

	-- If this is a non-enUS zone, convert it to enUS.
	zone = BigWigs:EnglishZone(zone)

	self.currentZone = zone

	self.queryRunning = true
	self.windowShown = nil
	self:ScheduleEvent(function()
		self.queryRunning = nil
		self:RecordSilent()
		if not isInitialQuery then
			-- nobody answered: who didn't is worth showing too
			if not self.windowShown then self:UpdateTablet() end
			self.core:Print(L["Version query done."])
		end
		isInitialQuery = false
	end, 5)

	self.responseTable = {}
	self.dllTable = {}

	if GetNumRaidMembers() > 0 then
		for i = 1, GetNumRaidMembers() do
			if GetRaidRosterInfo(i) then
				local n, _, _, _, _, _, z = GetRaidRosterInfo(i);

				if z == 'Offline' then
					self.responseTable[n] = {-2, L["offline"]}
				else
					self.responseTable[n] = {-3, L["no response"]}
				end
			end
		end
	end

	if not self.zoneRevisions then
		self:PopulateRevisions()
	end
	-- (the player's own name can be missing from the raid's list: it is still being filled)
	self.responseTable[UnitName("player")] = { self.zoneRevisions[zone] or -1, fork }
	self.dllTable[UnitName("player")] = self:OwnDlls()
	self:RecordDlls(UnitName("player"), self.dllTable[UnitName("player")])
	self.responses = 1
	self:TriggerEvent("BigWigs_SendSync", "BWVQ " .. zone)
end

--[[ Parses new style ("<rev> <nick>") with arbitrary additional payload ]]
function BigWigsVersionQuery:SplitReply(reply) --adapted from TWLC2 by CosminPOP
    local output = {}
    local from = 1
    local delim_from, delim_to = string.find(reply, " ", from)
    while delim_from do
        table.insert(output, string.sub(reply, from, delim_from - 1))
        from = delim_to + 1
        delim_from, delim_to = string.find(reply, " ", from)
    end
    table.insert(output, string.sub(reply, from))
    return unpack(output)
end

--[[ Parses the old style reply, which was MC:REV BWL:REV, etc. ]]
function BigWigsVersionQuery:ParseReply(reply)
	if not string.find(reply, ":") then
		return -1
	end
	local zone = BWL:HasTranslation(self.currentZone) and BWL:GetTranslation(self.currentZone) or self.currentZone

	local zoneIndex, zoneEnd = string.find(reply, zone)
	if not zoneIndex then
		return -1
	end

	local revision = string.sub(reply, zoneEnd + 2, zoneEnd + 6)
	local convertedRev = tonumber(revision)
	if revision and convertedRev ~= nil then
		return convertedRev
	end

	return -1
end

--[[
-- Version reply syntax history:
--  Old Style:           MC:REV BWL:REV ZG:REV
--  First Working Style: REV
--  New Style:           REV QuereeNick
--  Fork Style:          REV QuereeNick Fork
--]]

function BigWigsVersionQuery:BigWigs_RecvSync(sync, rest, nick)
	if sync == "BWVQ" and nick ~= UnitName("player") and rest then
		if not self.zoneRevisions then
			self:PopulateRevisions()
		end
		if not self.zoneRevisions[rest] then
			self:TriggerEvent("BigWigs_SendSync", "PEPO_BWVR -1 " .. nick)
		else
			self:TriggerEvent("BigWigs_SendSync", "PEPO_BWVR " .. self.zoneRevisions[rest] .. " " .. nick)
		end
		-- One answer for all the players who ask within the same second or two (a raid that forms):
		-- everybody hears it. The query waits for 5 seconds.
		if not self:IsEventScheduled("BigWigsVersionQueryDlls") then
			self:ScheduleEvent("BigWigsVersionQueryDlls", self.SendDlls, 1 + math.random(), self)
		end
	elseif sync == DLL_SYNC then
		self:ReceiveDlls(rest, nick)
	elseif string.find(sync, "BWVR") and self.queryRunning and nick and rest then
		-- Means it's either a old style or new style reply.
		-- The "working style" is just the number, which was the second type of
		-- version reply we had.
		local revision, queryNick, remoteFork = nil, nil, nil

		if string.find(rest, ":") then -- old style
			revision = BigWigsVersionQuery:ParseReply(rest)
			remoteFork = L["Legacy"]
		elseif tonumber(rest) then -- first working style
			revision = tonumber(rest)
			remoteFork = L["Legacy"]
		else -- new style & fork style & future payloads
			revision, queryNick, remoteFork = self:SplitReply(rest)
			if remoteFork == nil then -- backwards compatibility
				if sync == "PEPO_BWVR" then
					remoteFork = "Pepo"
				else
					remoteFork = L["unknown"]
				end				
			end
		end

		if queryNick == nil or queryNick == UnitName("player") then
			if not self.responseTable[nick] then
          self.responseTable[nick] = {}
      end

			self.responseTable[nick][1] = tonumber(revision)
			self.responseTable[nick][2] = remoteFork

			self.responses = self.responses + 1
			self:UpdateVersions()
		end
	end
end

