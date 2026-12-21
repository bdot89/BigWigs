--[[
Gear Check
Puts a bar up while a boss module is enabled, the boss (not yet pulled) is targeted by you or
a raid member (or moused over within 80 yards of you), and somebody who needs a certain item for that fight
isn't wearing it, e.g. tanks without the Onyxia Scale Cloak on Firemaw. The bar goes away once
everyone has it on, on the pull, or a few seconds after nobody has the boss targeted.

Tanks are the players on this plugin's own list (/bwtank <name>, or the Gear Check menu),
plus anyone on Cursive's /cursivetank list, plus GudaPlates users who announced Tank Mode
this session (not GudaPlates' saved list, which keeps past raids' tanks forever). /bwtank
prints them all with where each comes from.

The raid leader's and assists' marks reach everyone running this plugin: whenever their
list changes (/bwtank, /cursivetank, GudaPlates' "Mark as Tank") or the roster does, they
send the tanks in the group on the "BWGCTank" addon channel, and each client takes it only
from a player who is leader or assist. Each sender's list replaces what that sender sent
before, and is kept 6 h. A raid member's own marks stay on their own client.

Other players' gear is read through nampower's
GetEquippedItem, so only players close enough to be seen are checked.

To cover another fight, add a line to `rules` below, keyed by the boss module's English name.
--]]

assert(BigWigs, "BigWigs not found!")

local L = AceLibrary("AceLocale-2.2"):new("BigWigsGearCheck")

L:RegisterTranslations("enUS", function()
	return {
		["Gear Check"] = true,
		["gearcheck"] = true,
		["Bars for missing fight gear when a boss module is enabled."] = true,
		["Enable"] = true,
		["Show a bar while someone who needs an item for the targeted boss isn't wearing it."] = true,
		["no_tanks"] = "Gear Check: no tanks are marked, so %s can't be checked. Mark them with /bwtank <name>.",
		["Tank"] = true,
		["Add a player to the tank list, or remove them if they are already on it."] = true,
		["<name>"] = true,
		["Tank: target"] = true,
		["Add your current target to the tank list, or remove them if they are already on it."] = true,
		["List tanks"] = true,
		["Print everyone counted as a tank (this list, Cursive, the raid leader's marks, GudaPlates Tank Mode) and why."] = true,
		["Clear tanks"] = true,
		["Remove everyone from the tank list, and the marks received from the raid leader or assists."] = true,
		["tank_added"] = "Gear Check: %s is now a tank.",
		["tank_removed"] = "Gear Check: %s is no longer a tank.",
		["tank_list"] = "Gear Check tanks: %s",
		["tank_none"] = "Gear Check: nobody counts as a tank. Add tanks with /bwtank <name> or /bwtank target.",
		["tank_cleared"] = "Gear Check: tank list cleared.",
		["tank_notarget"] = "Gear Check: target a player first.",
		["tank_localonly"] = "Gear Check: only on your client. Marks from the raid leader or an assist reach the whole raid.",
		["share_marked"] = "Gear Check: %s marked as tank: %s",
		["share_unmarked"] = "Gear Check: %s unmarked as tank: %s",
		["bar_onycloak"] = "No Ony Cloak",
	}
end)

local SLOT_BACK = 15
local SLOT_CHEST = 5
local SLOT_MAINHAND = 16

-- Onyxia Scale Cloak on OctoWoW. Checked in the client's WDB/itemcache.wdb and in the Chronicle
-- logs (2026-12): 15138 is the crafted cloak (all 7,800 BWL/MC/Ony gear snapshots that had it on
-- show 15138); 1015909 and 1026871 are the same item (same stats, Fire Resistance 16, spell 22683)
-- under OctoWoW's 1,0xx,xxx ids, the way Nightslayer pieces are 1030353 etc.
-- Not counted: 13472, a vanilla test item with the same name but no Fire Resistance and no effect,
-- and 118064 and 131994, which the client has never seen and no log shows on anyone.
local onyCloak = { [15138] = true, [1015909] = true, [1026871] = true }

-- who: "tanks" (players marked as tanks) or "raid" (everybody)
-- classes (optional, with who = "tanks"): class tokens that are checked as well as the tanks
local rules = {
	["Firemaw"] = { who = "tanks", slot = SLOT_BACK, items = onyCloak, label = "bar_onycloak", icon = "INV_Misc_Cape_05" },
	["Ebonroc"] = { who = "tanks", slot = SLOT_BACK, items = onyCloak, label = "bar_onycloak", icon = "INV_Misc_Cape_05" },
	["Flamegor"] = { who = "tanks", slot = SLOT_BACK, items = onyCloak, label = "bar_onycloak", icon = "INV_Misc_Cape_05" },
	-- the rogue class call teleports rogues in front of Nefarian, into Shadow Flame
	["Nefarian"] = { who = "tanks", classes = { ROGUE = true }, slot = SLOT_BACK, items = onyCloak, label = "bar_onycloak", icon = "INV_Misc_Cape_05" },
}

local BAR_TIME = 1800 -- bars count down; this one just has to outlast the wait before a pull
local MAX_NAMES = 3
local TICK = 2
-- A boss module turns on for the whole raid as soon as anyone targets or mouses over the
-- boss (a nameplate across the room is enough), so the bar also waits for the boss to be
-- targeted by you or a raid member (any distance), or moused over within NEAR yards
-- (SuperWoW; without it, within the client's view range). HOLD keeps the bar through brief
-- target changes.
local NEAR = 80 -- was 60; user asked for a bit more reach (2026-12-06)
local HOLD = 8

local active = {} -- boss module -> rule, while that module is enabled
local shown = {} -- boss module -> { text = bar text, expires = GetTime() when it runs out }
local hinted = {} -- boss module -> true once the "no tanks marked" hint was printed
local nearAt = {} -- boss module -> GetTime() the boss was last seen near you

BigWigsGearCheck = BigWigs:NewModule(L["Gear Check"])
BigWigsGearCheck.revision = 30151
BigWigsGearCheck.defaultDB = {
	enable = true,
}
BigWigsGearCheck.consoleCmd = L["gearcheck"]
BigWigsGearCheck.consoleOptions = {
	type = "group",
	name = L["Gear Check"],
	desc = L["Bars for missing fight gear when a boss module is enabled."],
	args = {
		enable = {
			type = "toggle",
			name = L["Enable"],
			desc = L["Show a bar while someone who needs an item for the targeted boss isn't wearing it."],
			order = 1,
			get = function()
				return BigWigsGearCheck.db.profile.enable
			end,
			set = function(v)
				BigWigsGearCheck.db.profile.enable = v
				BigWigsGearCheck:Tick()
			end,
		},
		tank = {
			type = "text",
			name = L["Tank"],
			desc = L["Add a player to the tank list, or remove them if they are already on it."],
			order = 2,
			get = false,
			set = function(v)
				BigWigsGearCheck:ToggleTank(v)
			end,
			usage = L["<name>"],
		},
		target = {
			type = "execute",
			name = L["Tank: target"],
			desc = L["Add your current target to the tank list, or remove them if they are already on it."],
			order = 3,
			func = function()
				BigWigsGearCheck:ToggleTarget()
			end,
		},
		list = {
			type = "execute",
			name = L["List tanks"],
			desc = L["Print everyone counted as a tank (this list, Cursive, the raid leader's marks, GudaPlates Tank Mode) and why."],
			order = 4,
			func = function()
				BigWigsGearCheck:PrintTanks()
			end,
		},
		clear = {
			type = "execute",
			name = L["Clear tanks"],
			desc = L["Remove everyone from the tank list, and the marks received from the raid leader or assists."],
			order = 5,
			func = function()
				BigWigsGearCheck:ClearTanks()
			end,
		},
	}
}
BigWigsGearCheck.rules = rules

------------------------------
--        Tank list         --
------------------------------

-- "  name " -> "Name", or nil when there is no name in it
local function CleanName(name)
	if type(name) ~= "string" then return end
	local _, _, word = string.find(name, "^%s*(%S+)")
	if not word then return end
	return string.upper(string.sub(word, 1, 1)) .. string.lower(string.sub(word, 2))
end

function BigWigsGearCheck:ToggleTank(name)
	name = CleanName(name)
	if not name then return end
	local tanks = self.db.profile.tanks
	if not tanks then
		tanks = {}
		self.db.profile.tanks = tanks
	end
	if tanks[name] then
		tanks[name] = nil
		self.core:Print(string.format(L["tank_removed"], name))
	else
		tanks[name] = true
		self.core:Print(string.format(L["tank_added"], name))
	end
	if self:ShareSoon(1) == false and tanks[name] then
		self.core:Print(L["tank_localonly"])
	end
	self:Tick()
end

function BigWigsGearCheck:ToggleTarget()
	if UnitExists("target") and UnitIsPlayer("target") then
		self:ToggleTank(UnitName("target"))
	else
		self.core:Print(L["tank_notarget"])
	end
end

-- Everyone Gear Check treats as a tank, with where it got them from, so a name on the bar
-- can always be traced (it used to print only this plugin's own list).
function BigWigsGearCheck:PrintTanks()
	local lines = self:TankLines()
	if table.getn(lines) == 0 then
		self.core:Print(L["tank_none"])
		return
	end
	self.core:Print(string.format(L["tank_list"], table.concat(lines, ", ")))
end

function BigWigsGearCheck:ClearTanks()
	self.db.profile.tanks = nil
	self.db.profile.sharedTanks = nil
	self:ResetShareReports()
	self.core:Print(L["tank_cleared"])
	self:ShareSoon(1)
	self:Tick()
end

SLASH_BWTANK1 = "/bwtank"
SlashCmdList["BWTANK"] = function(msg)
	local name = CleanName(msg)
	if not name then
		BigWigsGearCheck:PrintTanks()
	elseif name == "Target" then
		BigWigsGearCheck:ToggleTarget()
	elseif name == "Clear" then
		BigWigsGearCheck:ClearTanks()
	else
		BigWigsGearCheck:ToggleTank(name)
	end
end

------------------------------
--      Gear reading        --
------------------------------

-- GudaPlates Tank Mode, as announced ("TM=1"/"TM=0" on its addon channel, sent by every
-- GudaPlates user on each raid roster change), plus GudaPlates' manual "Mark as Tank".
-- GudaPlates' own lookup also returns names restored from an old saved snapshot, so
-- players who tanked once in some past raid were checked as tanks forever; Cursive's
-- IsTank asks GudaPlates too. So only what this plugin saw itself counts, and only for
-- GUDA_KEEP seconds: kept in the profile so a /reload mid-raid doesn't forget the tanks
-- (GudaPlates doesn't announce again until the roster changes).
local GUDA_KEEP = 6 * 3600

local function GudaSeen()
	local seen = BigWigsGearCheck.db.profile.gudaSeen
	if not seen then
		seen = {}
		BigWigsGearCheck.db.profile.gudaSeen = seen
	end
	return seen
end

local function SetGudaTank(name, isTank)
	if not name then return end
	GudaSeen()[name] = isTank and time() or nil
end

local function GudaTank(name)
	local t = GudaSeen()[name]
	return t ~= nil and time() - t <= GUDA_KEEP
end

local function GudaSelfTank()
	return GudaPlates and GudaPlates.playerRole == "TANK"
end

-- Tanks marked by the raid leader or an assist, as they sent them:
-- db.profile.sharedTanks[sender] = { at = time() of their last list, names = { [name] = true } }
local SHARE_PREFIX = "BWGCTank"
local SHARE_KEEP = GUDA_KEEP
local manualMarks = {} -- names marked this session with GudaPlates' "Mark as Tank" (or Cursive)

local function SharedTanks()
	local shared = BigWigsGearCheck.db.profile.sharedTanks
	if not shared then
		shared = {}
		BigWigsGearCheck.db.profile.sharedTanks = shared
	end
	return shared
end

-- The leader or assist who marked this player, or nil.
local function SharedBy(name)
	local now = time()
	for sender, entry in pairs(SharedTanks()) do
		if entry.names[name] and now - entry.at <= SHARE_KEEP then
			return sender
		end
	end
end

-- Marked on this client by you: what a leader or assist sends to the raid.
local function MarkedByMe(name)
	local own = BigWigsGearCheck.db.profile.tanks
	if own and own[name] then
		return true
	end
	local cdb = Cursive and Cursive.db and Cursive.db.profile
	if cdb and cdb.tanknames and cdb.tanknames[name] then
		return true
	end
	return manualMarks[name] and true or false
end

-- Why a player counts as a tank: "list" (this plugin's), "Cursive" (/cursivetank),
-- "shared" (marked by the raid leader or an assist) or "GudaPlates" (Tank Mode on);
-- nil when they don't.
local function TankSource(name)
	local own = BigWigsGearCheck.db.profile.tanks
	if own and own[name] then
		return "list"
	end
	local cdb = Cursive and Cursive.db and Cursive.db.profile
	if cdb and cdb.tanknames and cdb.tanknames[name] then
		return "Cursive"
	end
	if SharedBy(name) then
		return "shared"
	end
	if GudaTank(name) or (name == UnitName("player") and GudaSelfTank()) then
		return "GudaPlates"
	end
end

local function IsTank(name)
	return TankSource(name) ~= nil
end

-- Set of the names in your raid or party (you included), or nil when you're not in one.
local function GroupNames()
	local raid, party = GetNumRaidMembers(), GetNumPartyMembers()
	if raid == 0 and party == 0 then return nil end
	local set = {}
	local me = UnitName("player")
	if me then set[me] = true end
	for i = 1, raid do
		local n = UnitName("raid" .. i)
		if n then set[n] = true end
	end
	for i = 1, party do
		local n = UnitName("party" .. i)
		if n then set[n] = true end
	end
	return set
end

-- "Name (source)" for everyone who counts as a tank (just "Name" for the leader's marks):
-- only your raid or party while you are in one (Cursive's list keeps tanks from every past
-- raid), everyone otherwise.
function BigWigsGearCheck:TankLines()
	local candidates = {}
	local own = self.db.profile.tanks
	if own then for name in pairs(own) do candidates[name] = true end end
	local cdb = Cursive and Cursive.db and Cursive.db.profile
	if cdb and cdb.tanknames then for name in pairs(cdb.tanknames) do candidates[name] = true end end
	for _, entry in pairs(SharedTanks()) do
		for name in pairs(entry.names) do candidates[name] = true end
	end
	for name in pairs(GudaSeen()) do candidates[name] = true end
	local me = UnitName("player")
	if me and GudaSelfTank() then candidates[me] = true end

	local inGroup = GroupNames()
	local lines = {}
	for name in pairs(candidates) do
		local source = TankSource(name)
		if source == "shared" and (not inGroup or inGroup[name]) then
			table.insert(lines, name)
		elseif source and (not inGroup or inGroup[name]) then
			table.insert(lines, name .. " (" .. source .. ")")
		end
	end
	table.sort(lines)
	return lines
end

------------------------------
--   Sharing tank marks     --
------------------------------

local function Channel()
	if GetNumRaidMembers() > 0 then return "RAID" end
	if GetNumPartyMembers() > 0 and not BigWigs:InTestMode() then return "PARTY" end
end

-- You are the raid leader or an assist (in a party: the party leader).
local function IAmLead()
	if GetNumRaidMembers() > 0 then
		return (IsRaidLeader() or IsRaidOfficer()) and true or false
	end
	return IsPartyLeader() and true or false
end

-- The sender is the raid leader or an assist (in a party: the party leader).
local function IsLead(name)
	local raid = GetNumRaidMembers()
	if raid > 0 then
		for i = 1, raid do
			local rname, rank = GetRaidRosterInfo(i)
			if rname == name then
				return rank ~= nil and rank > 0
			end
		end
		return false
	end
	local idx = GetPartyLeaderIndex and GetPartyLeaderIndex()
	return idx ~= nil and idx > 0 and UnitName("party" .. idx) == name
end

-- Sends your list a moment from now (changes come in bursts). nil when you're not in a
-- group, false when you are but aren't leader or assist, true when it will be sent.
function BigWigsGearCheck:ShareSoon(delay)
	if not Channel() then return nil end
	if not IAmLead() then return false end
	if self:IsEventScheduled("BigWigsGearCheckShare") then
		self:CancelScheduledEvent("BigWigsGearCheckShare")
	end
	self:ScheduleEvent("BigWigsGearCheckShare", self.ShareTanks, delay or 1, self)
	return true
end

-- "TL a,b,c" (a new list, replacing what you sent before), then "TL+ d,e" for whatever
-- didn't fit in one message.
function BigWigsGearCheck:ShareTanks()
	local channel = Channel()
	if not channel or not IAmLead() then return end
	local list = {}
	for name in pairs(GroupNames() or {}) do
		if MarkedByMe(name) then table.insert(list, name) end
	end
	-- an empty list only matters once you have sent names (it takes them back)
	-- (saved, so a /reload between marking and unmarking still sends it)
	if table.getn(list) == 0 and not self.db.profile.sentTanks then return end
	self.db.profile.sentTanks = table.getn(list) > 0 or nil
	table.sort(list)
	local head, chunk = "TL ", ""
	for i = 1, table.getn(list) do
		if chunk ~= "" and string.len(head) + string.len(chunk) + string.len(list[i]) + 1 > 200 then
			SendAddonMessage(SHARE_PREFIX, head .. chunk, channel)
			head, chunk = "TL+ ", ""
		end
		if chunk == "" then chunk = list[i] else chunk = chunk .. "," .. list[i] end
	end
	SendAddonMessage(SHARE_PREFIX, head .. chunk, channel)
end

local before = {} -- sender -> names they had marked before the list now coming in

function BigWigsGearCheck:OnShare(msg, sender)
	if not msg or not sender or sender == UnitName("player") then return end
	if msg == "TQ" then
		-- someone just logged in or reloaded and asks for the lists
		self:ShareSoon(2)
		return
	end
	local _, _, kind, body = string.find(msg, "^(TL%+?) ?(.*)$")
	if not kind or not IsLead(sender) then return end
	local shared = SharedTanks()
	local entry = shared[sender]
	if kind == "TL" or not entry then
		if not before[sender] then
			before[sender] = entry and entry.names or {}
		end
		entry = { names = {} }
		shared[sender] = entry
	end
	entry.at = time()
	for name in string.gfind(body, "[^,]+") do
		entry.names[name] = true
	end
	-- report once the rest of a long list is in
	local id = "BigWigsGearCheckShareMsg" .. sender
	if self:IsEventScheduled(id) then self:CancelScheduledEvent(id) end
	self:ScheduleEvent(id, self.ReportShare, 1, self, sender)
	self:Tick()
end

-- Prints who the leader or assist added and dropped (nothing when the list didn't change).
function BigWigsGearCheck:ReportShare(sender)
	local old = before[sender] or {}
	before[sender] = nil
	local entry = SharedTanks()[sender]
	local new = entry and entry.names or {}
	local added, removed = {}, {}
	for name in pairs(new) do
		if not old[name] then table.insert(added, name) end
	end
	for name in pairs(old) do
		if not new[name] then table.insert(removed, name) end
	end
	table.sort(added)
	table.sort(removed)
	if table.getn(added) > 0 then
		self.core:Print(string.format(L["share_marked"], sender, table.concat(added, ", ")))
	end
	if table.getn(removed) > 0 then
		self.core:Print(string.format(L["share_unmarked"], sender, table.concat(removed, ", ")))
	end
end

function BigWigsGearCheck:CHAT_MSG_ADDON(prefix, msg, distribution, sender)
	if prefix == SHARE_PREFIX then
		self:OnShare(msg, sender)
		return
	end
	if prefix ~= "GudaPlates" or not sender or not msg or string.sub(msg, 1, 3) ~= "TM=" then return end
	SetGudaTank(sender, string.sub(msg, 4, 4) == "1")
end

-- Every raid member's name and rank is loaded (right after a login or a join some can be
-- missing for a moment: judging senders then would drop a real assist's list).
local function RosterReady()
	for i = 1, GetNumRaidMembers() do
		local rname = GetRaidRosterInfo(i)
		if not rname or rname == UNKNOWNOBJECT or rname == "Unknown" then return false end
	end
	return true
end

local lastGroup, wasLead

-- Roster changes (they also fire on deaths, logouts and zoning):
-- - marks from a sender who is no longer leader or assist, or has left, stop counting
--   (a demoted assist can't send the empty list that takes them back);
-- - your list goes out only when someone joined or you were just made leader or assist.
function BigWigsGearCheck:RosterChanged()
	local group = GroupNames()
	if group and RosterReady() then
		local shared = SharedTanks()
		local dropped
		for sender in pairs(shared) do
			if not IsLead(sender) then
				shared[sender] = nil
				before[sender] = nil
				dropped = true
			end
		end
		if dropped then self:Tick() end
	end

	local lead = group and IAmLead() or false
	local joined = false
	if group then
		for name in pairs(group) do
			if not lastGroup or not lastGroup[name] then joined = true break end
		end
	end
	if lead and (joined or not wasLead) then self:ShareSoon(3) end
	lastGroup, wasLead = group, lead
end

function BigWigsGearCheck:AskForTanks()
	local channel = Channel()
	if channel then SendAddonMessage(SHARE_PREFIX, "TQ", channel) end
end

-- GudaPlates' "Mark as Tank" popup (for tanks without GudaPlates) goes through SetPlayerTank,
-- and so does /cursivetank when GudaPlates is loaded.
local gudaHooked
local function HookGudaMarks()
	if gudaHooked or not GudaPlates_Threat or not GudaPlates_Threat.SetPlayerTank then return end
	gudaHooked = true
	local orig = GudaPlates_Threat.SetPlayerTank
	GudaPlates_Threat.SetPlayerTank = function(playerName, isTank)
		orig(playerName, isTank)
		SetGudaTank(playerName, isTank)
		if playerName then
			manualMarks[playerName] = isTank and true or nil
			BigWigsGearCheck:ShareSoon(1)
		end
	end
end

-- /cursivetank and Cursive's tank list window, for when GudaPlates isn't loaded.
local cursiveHooked
local function HookCursiveMarks()
	if cursiveHooked or not (Cursive and Cursive.tank and Cursive.tank.Set) then return end
	cursiveHooked = true
	local orig = Cursive.tank.Set
	Cursive.tank.Set = function(name, isTank)
		local r = orig(name, isTank)
		BigWigsGearCheck:ShareSoon(1)
		return r
	end
end

-- Item id in a unit's slot, or nil when the slot is empty or can't be read.
local function EquippedId(unit, slot)
	if GetEquippedItem then
		local ok, info = pcall(GetEquippedItem, unit, slot)
		if ok and type(info) == "table" and info.itemId and info.itemId > 0 then
			return info.itemId
		end
	end
	local link = GetInventoryItemLink(unit, slot)
	if link then
		local _, _, id = string.find(link, "item:(%d+)")
		return tonumber(id)
	end
end

-- true: wearing one of the rule's items; false: wearing something else or nothing;
-- nil: can't tell (out of sight, or the client can't read other players' gear).
local function Wearing(unit, rule)
	local id = EquippedId(unit, rule.slot)
	if id then
		return rule.items[id] and true or false
	end
	if UnitIsUnit(unit, "player") then
		return false
	end
	-- An empty slot and unreadable gear look the same, so only call the slot empty when
	-- the player is in sight and the rest of their gear reads fine.
	if UnitIsVisible(unit) and (EquippedId(unit, SLOT_CHEST) or EquippedId(unit, SLOT_MAINHAND)) then
		return false
	end
	return nil
end

local raidUnit, partyUnit = {}, {}
for i = 1, 40 do raidUnit[i] = "raid" .. i end
for i = 1, 4 do partyUnit[i] = "party" .. i end

local names = {} -- reused between checks
local tanks = 0

local function Look(unit, rule)
	local name = UnitName(unit)
	if not name or not UnitIsConnected(unit) then return end
	if rule.who == "tanks" then
		if IsTank(name) then
			tanks = tanks + 1
		else
			local _, class = UnitClass(unit)
			if not (rule.classes and class and rule.classes[class]) then return end
		end
	end
	if Wearing(unit, rule) == false then
		table.insert(names, name)
	end
end

-- Bar text naming the players the rule catches, or nil when there are none.
local function Missing(rule)
	for i = table.getn(names), 1, -1 do
		table.remove(names, i)
	end
	tanks = 0

	local raidSize = GetNumRaidMembers()
	if raidSize > 0 then
		for i = 1, raidSize do
			Look(raidUnit[i], rule)
		end
	else
		Look("player", rule)
		for i = 1, GetNumPartyMembers() do
			Look(partyUnit[i], rule)
		end
	end

	local count = table.getn(names)
	if count == 0 then
		return nil, tanks
	end
	table.sort(names)
	local text = L[rule.label] .. ": " .. names[1]
	for i = 2, math.min(count, MAX_NAMES) do
		text = text .. ", " .. names[i]
	end
	if count > MAX_NAMES then
		text = text .. " +" .. (count - MAX_NAMES)
	end
	return text, tanks
end

------------------------------
--      Boss nearby         --
------------------------------

local raidTarget, partyTarget = {}, {}
for i = 1, 40 do raidTarget[i] = "raid" .. i .. "target" end
for i = 1, 4 do partyTarget[i] = "party" .. i .. "target" end

local px, py -- your position for the current scan (SuperWoW), nil when unknown

-- x, y of a unit, or nil when SuperWoW is missing or can't place it (0, 0 counts as unknown)
local function Position(unit)
	if not UnitPosition then return end
	local ok, x, y = pcall(UnitPosition, unit)
	if ok and x and y and (x ~= 0 or y ~= 0) then return x, y end
end

-- true when the unit is one of the module's trigger mobs, alive, and close to you; with
-- anyDistance (a target, not a mouseover) the distance isn't checked, so in practice it counts
-- as far as the client can still resolve the raid member's target unit
local function NearBoss(unit, m, anyDistance)
	if not UnitExists(unit) or UnitIsDead(unit) or UnitPlayerControlled(unit) then return end
	local name = UnitName(unit)
	local trigger = m.enabletrigger or m.translatedName
	local match
	if type(trigger) == "table" then
		for _, v in pairs(trigger) do
			if BigWigs:IsMob(name, v) then match = true break end
		end
	else
		match = BigWigs:IsMob(name, trigger)
	end
	if not match then return end
	if anyDistance then return true end
	if px then
		local x, y = Position(unit)
		if x then
			local dx, dy = x - px, y - py
			return dx * dx + dy * dy <= NEAR * NEAR
		end
	end
	-- no SuperWoW position: fall back to the client's view range (about 100 yards)
	return UnitIsVisible(unit)
end

local function BossNear(m)
	-- anyone's target counts at any distance (2026-12-06, user request); only a mouseover,
	-- which a nameplate across the room can give, still has to be within NEAR yards
	if NearBoss("target", m, true) then return true end
	local raidSize = GetNumRaidMembers()
	if raidSize > 0 then
		for i = 1, raidSize do
			if NearBoss(raidTarget[i], m, true) then return true end
		end
	else
		for i = 1, GetNumPartyMembers() do
			if NearBoss(partyTarget[i], m, true) then return true end
		end
	end
	px, py = Position("player")
	return NearBoss("mouseover", m)
end

------------------------------
--      Initialization      --
------------------------------

function BigWigsGearCheck:OnEnable()
	self:RegisterEvent("Ace2_AddonEnabled")
	self:RegisterEvent("CHAT_MSG_ADDON")
	self:RegisterEvent("RAID_ROSTER_UPDATE", "RosterChanged")
	self:RegisterEvent("PARTY_MEMBERS_CHANGED", "RosterChanged")
	self:RegisterEvent("ADDON_LOADED", "HookMarkAddons")
	self:HookMarkAddons()
	-- drop expired GudaPlates entries and leader lists so the saved tables don't grow forever
	local seen = GudaSeen()
	for name in pairs(seen) do
		if not GudaTank(name) then seen[name] = nil end
	end
	local shared = SharedTanks()
	for sender, entry in pairs(shared) do
		if type(entry) ~= "table" or type(entry.names) ~= "table" or not entry.at
				or time() - entry.at > SHARE_KEEP then
			shared[sender] = nil
		end
	end
	-- after a login or /reload, ask the leader and assists for their lists
	self:ScheduleEvent("BigWigsGearCheckAsk", self.AskForTanks, 5, self)
end

-- GudaPlates and Cursive may load after BigWigs (or on demand): try again when an addon loads
-- and at every tick, the hooks being set once.
function BigWigsGearCheck:HookMarkAddons()
	HookGudaMarks()
	HookCursiveMarks()
end

-- Forget the lists still waiting to be reported (the 1 s report timer may not run any more).
function BigWigsGearCheck:ResetShareReports()
	for sender in pairs(before) do
		before[sender] = nil
	end
end

function BigWigsGearCheck:OnDisable()
	self:ResetShareReports()
	for m in pairs(active) do
		self:SetBar(m, nil)
		active[m] = nil
		nearAt[m] = nil
	end
end

-- A boss module was just enabled (the boss got targeted or moused over).
function BigWigsGearCheck:Ace2_AddonEnabled(m)
	if type(m) ~= "table" or not m.bossSync then return end
	local rule = rules[m.bossSync]
	if not rule then return end

	active[m] = rule
	hinted[m] = nil
	nearAt[m] = nil
	if not self:IsEventScheduled("BigWigsGearCheck") then
		self:ScheduleRepeatingEvent("BigWigsGearCheck", self.Tick, TICK, self)
	end
	self:Update(m, rule)
end

function BigWigsGearCheck:Tick()
	local any
	if not (gudaHooked and cursiveHooked) then
		self:HookMarkAddons()
	end
	for m, rule in pairs(active) do
		if BigWigs:IsModuleActive(m) then
			any = true
			-- during the fight there is nothing to read: only clear a bar left from the pull
			if not m.engaged or shown[m] then
				self:Update(m, rule)
			end
		else
			self:SetBar(m, nil)
			active[m] = nil
			nearAt[m] = nil
		end
	end
	if not any and self:IsEventScheduled("BigWigsGearCheck") then
		self:CancelScheduledEvent("BigWigsGearCheck")
	end
end

function BigWigsGearCheck:Update(m, rule)
	local text
	if self.db.profile.enable and not m.engaged and BossNear(m) then
		nearAt[m] = GetTime()
	end
	if self.db.profile.enable and not m.engaged and nearAt[m] and GetTime() - nearAt[m] <= HOLD then
		local tanks
		text, tanks = Missing(rule)
		if rule.who == "tanks" and tanks == 0 and not hinted[m] then
			hinted[m] = true
			self.core:Print(string.format(L["no_tanks"], m.translatedName or m.bossSync))
		end
	end
	self:SetBar(m, text, rule)
end

function BigWigsGearCheck:SetBar(m, text, rule)
	local bar = shown[m]
	if bar and bar.text == text and GetTime() < bar.expires then
		return
	end
	if bar then
		self:TriggerEvent("BigWigs_StopBar", self, bar.text)
		shown[m] = nil
	end
	if text then
		self:TriggerEvent("BigWigs_StartBar", self, text, BAR_TIME, "Interface\\Icons\\" .. rule.icon, true, "Red")
		shown[m] = { text = text, expires = GetTime() + BAR_TIME - TICK }
	end
end
