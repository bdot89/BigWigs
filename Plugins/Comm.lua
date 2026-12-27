assert(BigWigs, "BigWigs not found!")

------------------------------
--      Are you local?      --
------------------------------

-- throt[sync]: throttle in seconds (1 by default, 0 = none)
-- times[key]: when that key last went through (sent or received)
-- byName[sync]: throttled by sync name only, whatever its argument
--
-- The throttle key is the sync name plus its argument ("Sync Player"), so two
-- players afflicted in the same window both get through, while the same sync
-- with the same argument (sent by the 40 raiders who saw it) is still dropped.
-- Syncs without an argument are keyed by name, as before. Syncs whose argument
-- is a value that changes all the time (health, threat, absorbed damage) keep
-- the old per-name throttle: ThrottleSync(time, sync, true).
local throt, times, byName = {}, {}, {}
local playerName = nil

-- the longest throttle set so far: a key older than that has expired
local maxThrottle = 1
-- keys with an argument added since the last purge of expired keys
local newArgKeys = 0
local PURGE_EVERY = 200

local coreSyncs = {
	["BossEngaged"] = 5,
}

----------------------------------
--      Module Declaration      --
----------------------------------

BigWigsComm = BigWigs:NewModule("Comm")

------------------------------
--      Initialization      --
------------------------------

function BigWigsComm:OnRegister()
	playerName = UnitName("player")

	for k, v in pairs(coreSyncs) do
		self:BigWigs_ThrottleSync(k, v)
	end
end

function BigWigsComm:OnEnable()
	self:RegisterEvent("CHAT_MSG_ADDON")
	self:RegisterEvent("BigWigs_SendSync")
	self:RegisterEvent("BigWigs_ThrottleSync")
end


------------------------------
--      Throttle            --
------------------------------

-- Returns the sync name, its argument ("" if none) and the throttle key.
local function SplitSync(message)
	local _, _, sync, restStart = string.find(message, "(%S+)%s*()")
	if not sync then return end

	if restStart > string.len(message) then
		return sync, "", sync
	end
	local rest = string.sub(message, restStart)
	if byName[sync] or throt[sync] == 0 then
		return sync, rest, sync
	end
	return sync, rest, sync .. " " .. rest
end

local function Passes(sync, key, now)
	local throttle = throt[sync]
	if throttle == nil then
		throttle = 1
		throt[sync] = 1
	end
	if throttle == 0 then return true end

	local last = times[key]
	return not last or (last + throttle) <= now
end

local function Remember(sync, key, now)
	if key ~= sync and not times[key] then
		newArgKeys = newArgKeys + 1
		if newArgKeys >= PURGE_EVERY then
			-- player names, counters... would pile up over a session
			newArgKeys = 0
			for k, t in pairs(times) do
				if (t + maxThrottle) < now then
					times[k] = nil
				end
			end
		end
	end
	times[key] = now
end


------------------------------
--      Event Handlers      --
------------------------------

function BigWigsComm:CHAT_MSG_ADDON(prefix, message, type, sender)
	if prefix ~= "BigWigs" or type ~= "RAID" then return end

	local sync, rest, key = SplitSync(message)
	if not sync then return end

	local now = GetTime()
	if Passes(sync, key, now) then
		Remember(sync, key, now)
		self:TriggerEvent("BigWigs_RecvSync", sync, rest, sender)
	end
end


function BigWigsComm:BigWigs_SendSync(msg)
	local sync, _, key = SplitSync(msg)
	if not sync then return end

	-- the key is shared with the reception: a sync already received from
	-- another raider in the window is not sent again
	if Passes(sync, key, GetTime()) then
		-- (outside a raid group the client sends "RAID" to the party: not in test mode)
		if not BigWigs:InTestMode() then SendAddonMessage("BigWigs", msg, "RAID") end
		self:CHAT_MSG_ADDON("BigWigs", msg, "RAID", playerName)
	end
end


-- when the syncs still held back went through (for Reload.lua)
function BigWigsComm:GetTimes()
	local out, now = {}, GetTime()
	for key, t in pairs(times) do
		if t + maxThrottle > now then out[key] = t end
	end
	return out
end
function BigWigsComm:SetTimes(saved)
	for key, t in pairs(saved or {}) do
		if not times[key] then times[key] = t end
	end
end

-- nameOnly: throttle this sync by its name only, whatever its argument
-- (for an argument that changes all the time: health, threat...)
function BigWigsComm:BigWigs_ThrottleSync(msg, time, nameOnly)
	assert(msg, "No message passed")
	throt[msg] = time
	byName[msg] = nameOnly and true or nil
	if time and time > maxThrottle then
		maxThrottle = time
	end
end
