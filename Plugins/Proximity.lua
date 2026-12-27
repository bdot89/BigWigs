--[[
Backport from later versions by Dorann
https://github.com/xorann/BigWigs

This is a small plugin to show which raid members are in close range. This is useful for encounters like C'Thun.
Boss modules can override the following properties:
module.proximityYards = 11.11
module.proximityFilter = function(unit) return UnitPowerType(unit) == 0 end
module.proximityCheck = function(unit) return BigWigs:CheckInteractDistance(unit, 3) end
module.proximitySilent = true

module.proximityYards is the distance, in yards and from edge to edge (combat reaches taken off, as UnitXP_SP3 measures it), at which a raid member is shown; 11.11 when the module gives neither this nor a proximityCheck. The whole raid is read in one call with DP_ScanPlayers (DucielPerf after 1.2), else member by member with BigWigs:IsUnitInRange(unit, yards): the exact distance with UnitXP_SP3, the closest CheckInteractDistance bracket without it.
module.proximityFilter (optional, with proximityYards) tells which raid members count.

module.proximityCheck (only used without proximityYards) defines a function of the module's own, called for each raid member. BigWigs:CheckInteractDistance(unit, index) measures the exact distance with the UnitXP_SP3 mod when it is loaded, and falls back on the client's CheckInteractDistance brackets: 1=10(?) yards; 2=11.11 yards; 3=9.9 yards; 4=28 yards. BigWigs:IsUnitInRange(unit, yards) checks any distance in yards.
module.proximitySilent allows you to configure whether a warning sound should be played, whenever a raid member is too close
--]]


assert(BigWigs, "BigWigs not found!")

-----------------------------------------------------------------------
--      Are you local?
-----------------------------------------------------------------------

local L = AceLibrary("AceLocale-2.2"):new("BigWigsProximity")

local active = false
local debuffActive = false
local activeModule = nil -- The module the window is for (its range check, and its owner); nil: none named.
---@type any
local anchor = nil
local lastplayed = 0 -- When we last played an alarm sound for proximity.
local closeCount = 0 -- how many players were too close at the last look
local hasDebuff = {} -- List of players who have the debuff.
local debuffTexture = nil

local hexColors = {}

for k, v in pairs(RAID_CLASS_COLORS) do
	hexColors[k] = string.format("|cff%02x%02x%02x ", v.r * 255, v.g * 255, v.b * 255)
	--BigWigs:Print(hexColors[k] .. k .. " " .. v.r .. " " .. v.g .. " " .. v.b)
	--hexColors[k] = ("|cff%02x%02x%02x"):format(v.r * 255, v.g * 255, v.b * 255)
end

-- The player's name in their class color, made once per name.
local coloredNames = {}
local function coloredName(unit)
	local name = UnitName(unit)
	if not name then return nil end
	if not coloredNames[name] then
		local _, class = UnitClass(unit)
		if not class then return name end
		coloredNames[name] = hexColors[class] .. name .. "|r"
	end
	return coloredNames[name]
end

-----------------------------------------------------------------------
--      Localization
-----------------------------------------------------------------------

L:RegisterTranslations("enUS", function()
	return {
		["Proximity"] = true,
		["Close Players"] = true,
		["Options for the Proximity Display."] = true,
		["|cff777777Nobody|r"] = true,
		["Lock frame"] = true,
		["Lock the proximity frame."] = true,
		["Sound"] = true,
		["Play sound on proximity."] = true,
		["Disabled"] = true,
		["Disable the proximity display for all modules that use it."] = true,
		["The proximity display has been disabled for %s, please use the boss modules options to enable it again."] = true,

		["Has Debuff"] = true,

		font = "Fonts\\FRIZQT__.TTF",

		["Test"] = true,
		["Perform a Proximity test."] = true,
		["Proximity: exact distances from DucielPerf."] = true,
		["Proximity: exact distances from UnitXP_SP3."] = true,
		["Proximity: UnitXP_SP3 not found, CheckInteractDistance brackets used."] = true,

		["Reset position"] = true,
		["Reset the anchor position, moving it to the center of your screen."] = true,
	}
end)

L:RegisterTranslations("esES", function()
	return {
		["Proximity"] = "Proximidad",
		["Close Players"] = "Jugadores cerca",
		["Options for the Proximity Display."] = "Opciones para la Muestra de Proximidad",
		["|cff777777Nobody|r"] = "|cff777777Nadie|r",
		["Lock frame"] = "Bloquear marco",
		["Lock the proximity frame."] = "Bloquea el marco de proximidad",
		["Sound"] = "Sonido",
		["Play sound on proximity."] = "Reproduce sonido en proximidad",
		["Disabled"] = "Desactivado",
		["Disable the proximity display for all modules that use it."] = "Desactiva la muestra de proximidad para todos los módulos que lo usan",
		["The proximity display has been disabled for %s, please use the boss modules options to enable it again."] = "La muestra de proximidad se ha desactivado para %s, por favor usa las opciones de módulos de jefes para activarlo de nuevo",

		["Has Debuff"] = "Tiene Debuff",

		font = "Fonts\\FRIZQT__.TTF",

		["Test"] = "Probar",
		["Perform a Proximity test."] = "Haz una prueba de Proximidad",

		["Reset position"] = "Restablecer posición",
		["Reset the anchor position, moving it to the center of your screen."] = "Restablece la posición de la ancla y muévela al centro de la pantalla",
	}
end)

L:RegisterTranslations("deDE", function()
	return {
		["Proximity"] = "Nähe",
		["Close Players"] = "Zu nahe Spieler",
		["Options for the Proximity Display."] = "Optionen für die Nähe Anzeige.",
		["|cff777777Nobody|r"] = "|cff777777Niemand|r",
		["Sound"] = "Sound",
		["Play sound on proximity."] = "Spielt einen Sound bei Nähe ab.",
		["Disabled"] = "Deaktivieren",
		["Disable the proximity display for all modules that use it."] = "Deaktiviert die Nähe Anzeige für alle Module die sie benutzen.",
		["The proximity display has been disabled for %s, please use the boss modules options to enable it again."] = "Die Nähe Anzeige wurde deaktiviert für %s, bitte benutze die Boss Modul Optionen um sie wieder zu aktivieren.",

		font = "Fonts\\FRIZQT__.TTF",

		["Test"] = "Test",
		["Perform a Proximity test."] = "Führe einen Nähe Test durch.",

		["Reset position"] = "Position zurücksetzen",
		["Reset the anchor position, moving it to the center of your screen."] = "Die Verankerungsposition zurücksetzen (bewegt das Fenster zur Ursprungsposition).",
	}
end)

-----------------------------------------------------------------------
--      Module Declaration
-----------------------------------------------------------------------

BigWigsProximity = BigWigs:NewModule("Proximity")
BigWigsProximity.revision = tonumber(string.sub("$Revision: 4744 $", 12, -3))
BigWigsProximity.defaultDB = {
	posx = nil,
	posy = nil,
	sound = true,
	disabled = nil,
	lock = false,
}
--BigWigsProximity.external = true

BigWigsProximity.consoleCmd = L["Proximity"]
BigWigsProximity.consoleOptions = {
	type = "group",
	name = L["Proximity"],
	desc = L["Options for the Proximity Display."],
	--[[handler = BigWigsProximity,
	pass = true,]]
	get = function(key)
		return BigWigsProximity.db.profile[key]
	end,
	set = function(key, value)
		BigWigsProximity.db.profile[key] = value
		if key == "disabled" then
			if value then
				BigWigsProximity:CloseProximity()
			else
				BigWigsProximity:OpenProximity()
			end
		end
	end,
	args = {
		lock = {
			type = "toggle",
			name = L["Lock frame"],
			desc = L["Lock the proximity frame."],
			order = 99,
			get = function()
				return BigWigsProximity.db.profile.lock
			end,
			set = function(v)
				BigWigsProximity.db.profile.lock = v
				if v then
					BigWigsProximity:Lock()
				else
					BigWigsProximity:Unlock()
				end
			end,
		},
		sound = {
			type = "toggle",
			name = L["Sound"],
			desc = L["Play sound on proximity."],
			order = 100,
			get = function()
				return BigWigsProximity.db.profile.sound
			end,
			set = function(v)
				BigWigsProximity.db.profile.sound = v
			end,
		},
		disabled = {
			type = "toggle",
			name = L["Disabled"],
			desc = L["Disable the proximity display for all modules that use it."],
			order = 101,
			get = function()
				return BigWigsProximity.db.profile.disabled
			end,
			set = function(v)
				BigWigsProximity.db.profile.disabled = v
				if BigWigsProximity.db.profile.disabled then
					BigWigsProximity:CloseAndDisableProximity()
				end
			end,
		},
		reset = {
			type = "execute",
			name = L["Reset position"],
			desc = L["Reset the anchor position, moving it to the center of your screen."],
			order = 102,
			func = function()
				BigWigsProximity:ResetAnchor()
			end,
		},
		spacer = {
			type = "header",
			name = " ",
			order = 103,
		},
		[L["Test"]] = {
			type = "execute",
			name = L["Test"],
			desc = L["Perform a Proximity test."],
			order = 104,
			handler = BigWigsProximity,
			func = "TestProximity",
		},
	}
}

-----------------------------------------------------------------------
--      Initialization
-----------------------------------------------------------------------

function BigWigsProximity:OnEnable()
	self:RegisterEvent("Ace2_AddonDisabled")
	self:RegisterEvent("BigWigs_ShowProximity")
	self:RegisterEvent("BigWigs_HideProximity")
	self:RegisterEvent("BigWigs_StartDebuffTrack")
	self:RegisterEvent("BigWigs_StopDebuffTrack")
	self:RegisterEvent("RAID_ROSTER_UPDATE")
end

function BigWigsProximity:OnDisable()
	self:CloseProximity()
end

-----------------------------------------------------------------------
--      Event Handlers
-----------------------------------------------------------------------
function BigWigsProximity:Lock()
	if anchor then
		anchor:EnableMouse(false)
		anchor:SetMovable(false)
	end
end

function BigWigsProximity:Unlock()
	if anchor then
		anchor:EnableMouse(true)
		anchor:SetMovable(true)
	end
end

-- (for Reload.lua)
function BigWigsProximity:IsOpenFor(module)
	return active and activeModule == module and true or false
end

function BigWigsProximity:BigWigs_ShowProximity(moduleName)
	--[[if active then
	error("The proximity module is already running for another boss module.")
	end]]
	if moduleName and BigWigs:HasModule(moduleName) then
		local module = BigWigs:GetModule(moduleName)
		self:OpenProximity(module)
	else
		self:OpenProximity()
	end
end

-- is the window another module's than this one? (`module`: its name or itself; nil: not told)
local function ownedByAnother(module)
	if type(module) == "string" then
		module = BigWigs:HasModule(module) and BigWigs:GetModule(module) or nil
	end
	return module and activeModule and activeModule ~= module
end

-- `moduleName`: who asks; a window opened by another module stays
function BigWigsProximity:BigWigs_HideProximity(moduleName)
	if ownedByAnother(moduleName) then
		return
	end
	self:CloseProximity()
	-- forget the module's own check (Ragnaros' mana users only), or the next boss
	-- opening the frame without naming its module would inherit it
	activeModule = nil
end

function BigWigsProximity:Ace2_AddonDisabled(module)
	if not ownedByAnother(module) then
		self:StopDebuffTrack()
		self:BigWigs_HideProximity()
	end
end

function BigWigsProximity:BigWigs_StartDebuffTrack(moduleName, debuff, title)
	if moduleName and debuff and BigWigs:HasModule(moduleName) then
		local module = BigWigs:GetModule(moduleName)
		self:StartDebuffTrack(module, debuff, title)
	end
end

function BigWigsProximity:BigWigs_StopDebuffTrack(moduleName)
	if not ownedByAnother(moduleName) then
		self:StopDebuffTrack()
	end
end

-----------------------------------------------------------------------
--      Util
-----------------------------------------------------------------------

function BigWigsProximity:CloseAndDisableProximity()
	self:CloseProximity()

	if activeModule then
		activeModule.db.profile.proximity = nil
		BigWigs:Print(string.format(L["The proximity display has been disabled for %s, please use the boss modules options to enable it again."], activeModule:ToString()))
	end
end

function BigWigsProximity:CloseProximity()
	active = false
	if anchor then
		anchor:Hide()
	end
	self:CancelScheduledEvent("bwproximityupdate")
	self:StopDebuffTrack() -- (the same window, the other list)
end

function BigWigsProximity:OpenProximity(module)
	--if self.db.profile.disabled or not active or type(active.proximityCheck) ~= "function" or not active.db.profile.proximity then return end
	if self.db.profile.disabled then
		return
	end
	if module and not module.db.profile.proximity then
		return
	end

	self:StopDebuffTrack() -- one list at a time in the window
	active = true
	activeModule = module

	self:SetupFrames()

	closeCount = 0
	anchor.text:SetText(L["|cff777777Nobody|r"])
	anchor.text2:SetText("")
	anchor.cheader:SetText(L["Close Players"])
	anchor:Show()
	if not self:IsEventScheduled("bwproximityupdate") then
		self:ScheduleRepeatingEvent("bwproximityupdate", self.UpdateProximity, .1, self)
	end
end

-----------------------------------------------------------------------
--      The raid's distances in one call
-----------------------------------------------------------------------

local DEFAULT_YARDS = 11.11 -- the trade distance (CheckInteractDistance 2)
-- DP_ScanPlayers's range is from centre to centre, ours from edge to edge: ask for this
-- much more, to have the players of the longest combat reach (3 yards for two players of
-- the usual size, 6.6 the most seen)
local REACH_MARGIN = 20

local raidIndex = {}  -- [player name or "0X..." GUID] = raid index: DP_ScanPlayers's filter
local rosterSize = nil -- members raidIndex was made for; nil: to make again
local scanned = {}    -- filled by DP_ScanPlayers, entries reused
local edgeYards = {}  -- [raid index] = yards from edge to edge, the living in range only

function BigWigsProximity:RAID_ROSTER_UPDATE()
	rosterSize = nil
end

local function readRoster(num)
	for k in pairs(raidIndex) do
		raidIndex[k] = nil
	end
	rosterSize = num
	for i = 1, num do
		local name = GetRaidRosterInfo(i)
		if name then
			raidIndex[name] = i
		else
			rosterSize = nil -- not known yet: look again next time
		end
		-- the GUID too (SuperWoW): the client may not know the name of a player in sight yet
		local exists, guid = UnitExists("raid" .. i)
		if exists and type(guid) == "string" then
			raidIndex[string.upper(guid)] = i
		end
	end
end

-- edgeYards for the living raid members within `yards`, or nil when DP_ScanPlayers is
-- missing or fails
local function scanRaid(yards, num)
	if type(DP_ScanPlayers) ~= "function" then
		return nil
	end
	if rosterSize ~= num then
		readRoster(num)
	end
	for i in pairs(edgeYards) do
		edgeYards[i] = nil
	end
	local ok, n = pcall(DP_ScanPlayers, scanned, yards + REACH_MARGIN, raidIndex)
	if not ok or type(n) ~= "number" then
		return nil
	end
	for j = 1, n do
		local p = scanned[j]
		if type(p) ~= "table" or type(p.dist) ~= "number" or type(p.reach) ~= "number" then
			return nil
		end
		-- what UnitXP_SP3's distanceBetween gives: `dist` alone would warn 3 yards too late
		local distance = math.max(0, p.dist - p.reach)
		if distance <= yards and not p.dead then
			local i = raidIndex[p.name or ""] or raidIndex[string.upper(p.guid or "")]
			if i then
				edgeYards[i] = distance
			end
		end
	end
	return edgeYards
end

function BigWigsProximity:TestProximity()
	--[[self:SetupFrames()

	anchor.text:SetText(L["|cff777777Nobody|r"])
	anchor.cheader:SetText(L["Close Players"])
	anchor:Show()]]
	if type(DP_ScanPlayers) == "function" then
		BigWigs:Print(L["Proximity: exact distances from DucielPerf."])
	elseif BigWigs:HasUnitXP() then
		BigWigs:Print(L["Proximity: exact distances from UnitXP_SP3."])
	else
		BigWigs:Print(L["Proximity: UnitXP_SP3 not found, CheckInteractDistance brackets used."])
	end
	self:BigWigs_ShowProximity()
end

local function tablelength(T)
	local count = 0
	for _ in pairs(T) do
		count = count + 1
	end
	return count
end

function BigWigsProximity:PlayerCanChain()
	if closeCount > 0 then
		return true
	end
end

function BigWigsProximity:UpdateProximity()
	if not active then
		return
	end

	closeCount = 0
	local text, text2 = "", "" -- the first five players, the next five
	local num = GetNumRaidMembers()
	local yards = activeModule and activeModule.proximityYards
	local filter = activeModule and activeModule.proximityFilter
	local check = activeModule and activeModule.proximityCheck
	if not yards and type(check) ~= "function" then
		yards = DEFAULT_YARDS
	end
	local near = yards and num > 0 and scanRaid(yards, num)

	for i = 1, num do
		local unit = "raid" .. i
		local close, distance
		if near then
			distance = near[i]
			close = distance and (not filter or filter(unit))
		elseif UnitExists(unit) and not UnitIsDeadOrGhost(unit) and not UnitIsUnit(unit, "player") then
			if yards then
				close = (not filter or filter(unit)) and BigWigs:IsUnitInRange(unit, yards)
			else
				close = check(unit)
			end
			-- the exact distance when UnitXP_SP3 measures it
			distance = close and BigWigs:GetUnitDistance(unit)
		end
		if close then
			closeCount = closeCount + 1
			if closeCount <= 10 then
				local _, _, subgroup = GetRaidRosterInfo(i)
				local entry = string.sub(tostring(coloredName(unit)), 1, 20) .. "|r" .. (distance and string.format(" %dy", math.floor(distance + 0.5)) or "") .. " G" .. subgroup
				if closeCount <= 5 then
					text = closeCount == 1 and entry or text .. "\n" .. entry
				else
					text2 = closeCount == 6 and entry or text2 .. "\n" .. entry
				end
			end
		end
	end

	if closeCount == 0 then
		anchor:SetBackdropBorderColor(0.0, 1.0, 0.0)
		--- green
		anchor.text:SetText(L["|cff777777Nobody|r"])
		anchor.text2:SetText("")
	else
		anchor:SetBackdropBorderColor(1.0, 0.0, 0.0)
		--- red
		anchor.text:SetText(text)
		anchor.text2:SetText(text2)

		local t = time()
		if t > lastplayed + 1 then
			lastplayed = t
			if self.db.profile.sound and UnitAffectingCombat("player") then
				if activeModule then
					if not activeModule.proximitySilent then
						self:TriggerEvent("BigWigs_Sound", "Alarm")
					end
				else
					self:TriggerEvent("BigWigs_Sound", "Alarm")
				end
			end
		end
	end
end

------------------------------
--    Create the Anchor     --
------------------------------

function BigWigsProximity:SetupFrames()
	if anchor then
		return
	end

	local frame = CreateFrame("Frame", "BigWigsProximityAnchor", UIParent)
	frame:Hide()

	frame:SetWidth(200)
	frame:SetHeight(100)

	frame:SetBackdrop({
		bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", tile = true, tileSize = 16,
		edgeFile = "Interface\\AddOns\\BigWigs\\Textures\\otravi-semi-full-border", edgeSize = 32,
		--edgeFile = "", edgeSize = 32,
		insets = { left = 1, right = 1, top = 20, bottom = 1 },
	})
	frame:SetBackdropBorderColor(1.0, 1.0, 1.0)
	frame:SetBackdropColor(24 / 255, 24 / 255, 24 / 255)
	frame:ClearAllPoints()
	frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
	frame:EnableMouse(true)
	frame:SetClampedToScreen(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetMovable(true)
	if self.db.profile.lock then
		frame:EnableMouse(false)
		frame:SetMovable(false)
	end
	frame:SetScript("OnDragStart", function()
		this:StartMoving()
	end)
	frame:SetScript("OnDragStop", function()
		this:StopMovingOrSizing()
		self:SavePosition()
	end)

	local cheader = frame:CreateFontString(nil, "OVERLAY")
	cheader:ClearAllPoints()
	cheader:SetWidth(190)
	cheader:SetHeight(15)
	cheader:SetPoint("TOP", frame, "TOP", 0, -14)
	cheader:SetFont(L["font"], 12)
	cheader:SetJustifyH("LEFT")
	cheader:SetText(L["Proximity"])
	cheader:SetShadowOffset(.8, -.8)
	cheader:SetShadowColor(0, 0, 0, 1)
	frame.cheader = cheader

	local text = frame:CreateFontString(nil, "OVERLAY")
	text:ClearAllPoints()
	text:SetWidth(190)
	text:SetHeight(80)
	text:SetPoint("TOP", frame, "TOP", 0, -35)
	text:SetJustifyH("LEFT")
	text:SetJustifyV("TOP")
	text:SetFont(L["font"], 12)
	frame.text = text

	local text2 = frame:CreateFontString(nil, "OVERLAY")
	text2:ClearAllPoints()
	text2:SetWidth(95)
	text2:SetHeight(80)
	text2:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, -35)
	text2:SetJustifyH("LEFT")
	text2:SetJustifyV("TOP")
	text2:SetFont(L["font"], 12)
	frame.text2 = text2

	local close = frame:CreateTexture(nil, "ARTWORK")
	close:SetTexture("Interface\\AddOns\\BigWigs\\Textures\\otravi-close")
	close:SetTexCoord(0, .625, 0, .9333)

	close:SetWidth(20)
	close:SetHeight(14)
	close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -7, -15)

	local closebutton = CreateFrame("Button", nil)
	closebutton:SetParent(frame)
	closebutton:SetWidth(20)
	closebutton:SetHeight(14)
	closebutton:SetPoint("CENTER", close, "CENTER")
	closebutton:SetScript("OnClick", function()
		self:CloseAndDisableProximity()
	end)

	anchor = frame

	local x = self.db.profile.posx
	local y = self.db.profile.posy
	if x and y then
		local s = anchor:GetEffectiveScale()
		anchor:ClearAllPoints()
		anchor:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / s, y / s)
	else
		self:ResetAnchor()
	end
end

function BigWigsProximity:ResetAnchor()
	if not anchor then
		self:SetupFrames()
	end
	anchor:ClearAllPoints()
	--anchor:SetPoint("CENTER", UIParent, "CENTER")
	anchor:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 300, 500)
	self.db.profile.posx = nil
	self.db.profile.posy = nil
end

function BigWigsProximity:SavePosition()
	if not anchor then
		self:SetupFrames()
	end

	local s = anchor:GetEffectiveScale()
	self.db.profile.posx = anchor:GetLeft() * s
	self.db.profile.posy = anchor:GetTop() * s
end

function BigWigsProximity:StopDebuffTrack()
	debuffActive = false
	debuffTexture = nil
	if anchor then
		anchor:Hide()
	end
	self:CancelScheduledEvent("bwdebuffupdate")
end

function BigWigsProximity:StartDebuffTrack(module, debuff, title)
	if self.db.profile.disabled then
		return
	end
	if module and not module.db.profile.proximity then
		return
	end

	if module then
		activeModule = module
	end

	if not title then
		title = L["Has Debuff"]
	end

	active = false
	debuffActive = true
	debuffTexture = debuff
	self:CancelScheduledEvent("bwproximityupdate")

	self:SetupFrames()

	for k in pairs(hasDebuff) do
		hasDebuff[k] = nil
	end
	anchor.text:SetText(L["|cff777777Nobody|r"])
	anchor.text2:SetText("")

	anchor.cheader:SetText(title)
	anchor:SetBackdropBorderColor(1.0, 1.0, 1.0)
	anchor:Show()

	if not self:IsEventScheduled("bwdebuffupdate") then
		self:ScheduleRepeatingEvent("bwdebuffupdate", self.UpdateDebuff, .1, self)
	end
end

function BigWigsProximity:UpdateDebuff()
	--mod.proximityCheck = function( unit ) return CheckInteractDistance( unit, 3 ) end

	if not debuffActive then
		return
	end

	for k in pairs(hasDebuff) do
		hasDebuff[k] = nil
	end
	hasDebuff = {}

	local num = GetNumRaidMembers()

	for i = 1, num do
		local name = GetRaidRosterInfo(i)
		local unit = "raid" .. i
		if UnitExists(unit) and not UnitIsDeadOrGhost(unit) then
			for a = 1, 16 do
				local t, c = UnitDebuff(unit, a);
				if (t == nil) then
					break ;
				end ;
				if (t == debuffTexture)
				then
					table.insert(hasDebuff, tostring(coloredName(unit)) .. "|r (" .. c .. " stacks)")
					break ;
				end
			end
		end
		if tablelength(hasDebuff) > 4 then
			break
		end
	end

	if tablelength(hasDebuff) == 0 then
		anchor.text:SetText(L["|cff777777Nobody|r"])
	else
		local test = table.concat(hasDebuff, "\n");
		anchor.text:SetText(table.concat(hasDebuff, "\n"))
		local t = time()
	end
end
