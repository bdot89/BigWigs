
local module, L = BigWigs:ModuleDeclaration("Firemaw", "Blackwing Lair")

module.revision = 30141
module.enabletrigger = module.translatedName
module.toggleoptions = {"wingbuffet", "shadowflame", "sfzonealert", "sfzonebar", "sfexplosion", "jetmarkers", "flamebuffet", "stacks", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	wingbuffet = "bar message sound countdown for:taunt",
	shadowflame = "bar message sound countdown",
	sfzonealert = "message sound",
	sfzonebar = "bar countdown",
	sfexplosion = "sound sign",
	flamebuffet = "bar",
	stacks = "message sound sign",
}

-- module defaults
module.defaultDB = {
	wingbuffet = true,
	shadowflame = true,
	sfzonealert = true,
	sfzonebar = true,
	sfexplosion = true,
	jetmarkers = true,
	flamebuffet = true,
	stacks = true,
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Firemaw",
	
	wingbuffet_cmd = "wingbuffet",
	wingbuffet_name = "Wing Buffet Alert",
	wingbuffet_desc = "Warn for Wing Buffet",

	shadowflame_cmd = "shadowflame",
	shadowflame_name = "Shadow Flame Alert",
	shadowflame_desc = "Warn for Shadow Flame casts (requires someone to have SuperWoW) and Shadow Flame CD",

	sfzonealert_cmd = "sfzonealert",
	sfzonealert_name = "Shadowflame Zone Alert",
	sfzonealert_desc = "Warns when new floor zones (Shadowflame Jet) spawn",

	sfzonebar_cmd = "sfzonebar",
	sfzonebar_name = "Shadowflame Zone Bar",
	sfzonebar_desc = "Shows timer bars for floor zones (Shadowflame Jet)",

	sfexplosion_cmd = "sfexplosion",
	sfexplosion_name = "Shadowflame Explosion Alert",
	sfexplosion_desc = "Warns when Shadowflame Explosions happen (unsoaked floor zones)",

	jetmarkers_cmd = "jetmarkers",
	jetmarkers_name = "World markers on floor zones",
	jetmarkers_desc = "Put a World Marker on each Shadowflame Jet (floor zone) as it appears and clear it when it is gone (they last ~8 s, at most 3 at a time). Placed by the raid leader (in a party, its leader). An assist places them too only if they set \"Who places markers\" to assist, in General settings, World Markers. Needs DucielPerf (its world markers, and to find the jets). With DucielPerf 0.9.59+ everyone sees the world markers through walls and the boss during this fight.",
	
	flamebuffet_cmd = "flamebuffet",
	flamebuffet_name = "Flame Buffet Alert",
	flamebuffet_desc = "Warn for Flame Buffet",
	
	stacks_cmd = "stacks",
	stacks_name = "High Flame Buffet Stacks Alert",
	stacks_desc = "Warn for High Flame Buffet Stacks",
	
	
	trigger_wingBuffet = "Firemaw begins to cast Wing Buffet.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_wingBuffetCast = "Casting Wing Buffet!",
	bar_wingBuffetCd = "Wing Buffet CD",
	msg_wingBuffetSoon = "Wing Buffet in 2 seconds - Taunt now!",
	
	trigger_shadowFlameCast = "Firemaw begins to cast Shadow Flame.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE - seems to no longer appear in logs since 1.18
	bar_shadowFlameCast = "Casting Shadow Flame!",
	msg_shadowFlameCast = "Casting Shadow Flame!",
	trigger_shadowFlameHit = "Firemaw's Shadow Flame hits", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_shadowFlameCd = "Shadow Flame CD",
	
	msg_sfzone = "Look for new Floor Zones!",
	bar_sfzoneFind = "find new Zone(s)",
	bar_sfzone = "soak Floor Zone(s)",
	trigger_sfexplosion = "Shadowflame Jet's Shadowflame Explosion", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // etc
	warn_sfexplosion = "Unsoaked Zone!",
	
	trigger_flameBuffet = "Firemaw's Flame Buffet", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
		--Firemaw's Flame Buffet fails. (.+) is immune.
		--Firemaw's Flame Buffet was resisted by (.+).
		--Firemaw's Flame Buffet was resisted.
		--Firemaw's Flame Buffet hits (.+) for (.+) Fire damage.
		--Firemaw's Flame Buffet is absorbed by (.+).
		--You absorb Firemaw's Flame Buffet.
	bar_flameBuffet = "Flame Buffet",
	
	trigger_flameBuffetYou = "You are afflicted by Flame Buffet %((.+)%).", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	msg_flameBuffetYou = " Flame Buffet Stacks - Consider losing your stacks",
} end)

local timer = {
	wingBuffetFirstCd = 30,
	wingBuffetCd = 29, --30sec - 1sec cast
	wingBuffetCast = 1,
	
	shadowFlameFirstCd = 16, --logs (22 pulls): 15.8-16.0 s after the pull
	shadowFlameCd = 14, --16 - 2sec cast
	shadowFlameCast = 2,
	
	sfzonePre = 4,
	sfzoneDur = 8,
	
	flameBuffet = {1.7,3.0}, --instant cast; logs (585 casts): 1.7-3.0s normally, up to 4.5s when Shadow Flame / Wing Buffet delays it
}
local icon = {
	wingBuffet = "INV_Misc_MonsterScales_14",
	shadowFlame = "Spell_Fire_Incinerate",
	flameBuffet = "Spell_Fire_Fireball",
	sfzone = "spell_shadow_antishadow",
	sfexplosion = "Spell_Fire_SelfDestruct",
}
local color = {
	wingBuffetCd = "Cyan",
	wingBuffetCast = "Blue",
	
	shadowFlameCd = "Orange",
	shadowFlameCast = "Red",
	sfzone = "Black",
	
	flameBuffet = "Black"
}
local syncName = {
	wingBuffet = "FiremawWingBuffet"..module.revision,
	shadowFlameCast = "FiremawShadowflame"..module.revision,
	shadowFlameHit = "FiremawShadowflameHit"..module.revision,
	sfexplosion = "FiremawShadowflameExplosion"..module.revision,
}
local spellId = {
	shadowFlame = 22539,
	flameBuffet = 23341,
}

local lastFlameBuffet = 0

local zoneWarned = false

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_flameBuffet, trigger_sfexplosion, trigger_shadowFlameHit
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_flameBuffet, trigger_sfexplosion, trigger_shadowFlameHit
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_wingBuffet, trigger_shadowFlameCast, trigger_flameBuffet, trigger_sfexplosion, trigger_shadowFlameHit
	
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_flameBuffetYou
	
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT")
	end
	
	self:ThrottleSync(3, syncName.wingBuffet)
	self:ThrottleSync(3, syncName.shadowFlameCast)
	self:ThrottleSync(3, syncName.shadowFlameHit)
	self:ThrottleSync(1.5, syncName.sfexplosion)
end

local JET_NAME = "Shadowflame Jet"

function module:OnEngage()
	-- DucielPerf 0.9.59+: the world markers on the floor zones show through walls
	-- and the boss for this fight (each player's own view), off again at its end
	if type(SetWorldMarkersOnTop) == "function" then pcall(SetWorldMarkersOnTop, true) end
	if self.db.profile.jetmarkers then
		self:ResetJetMarkers()
		if type(DP_UnitWorldPosition) == "function" then
			self:OnCreatureAppear("jets", JET_NAME, "JetAppears", nil, "JetGone")
		end
	end
	zoneWarned = false

	if self.db.profile.wingbuffet then
		self:Ability("wingbuffet"):Bar(L["bar_wingBuffetCd"], timer.wingBuffetFirstCd, icon.wingBuffet, true, color.wingBuffetCd)
		self:Ability("wingbuffet"):Countdown(L["bar_wingBuffetCd"], timer.wingBuffetFirstCd)
		self:Ability("wingbuffet", nil, "taunt"):Say("taunt"):DelayedMessage(timer.wingBuffetFirstCd - 2, L["msg_wingBuffetSoon"], "Attention", false, nil, false)
	end
	
	if self.db.profile.shadowflame then
		self:Ability("shadowflame"):Bar(L["bar_shadowFlameCd"], timer.shadowFlameFirstCd, icon.shadowFlame, true, color.shadowFlameCd)
		self:Ability("shadowflame"):Countdown(L["bar_shadowFlameCd"], timer.shadowFlameFirstCd)
	end
	
	if self.db.profile.flamebuffet then
		self:Ability("flamebuffet"):IntervalBar(L["bar_flameBuffet"], timer.flameBuffet[1], timer.flameBuffet[2], icon.flameBuffet, true, color.flameBuffet)
	end
end

function module:OnDisengage()
	if type(SetWorldMarkersOnTop) == "function" then pcall(SetWorldMarkersOnTop, false) end
end

function module:Event(msg)
	if msg == L["trigger_wingBuffet"] then
		self:Sync(syncName.wingBuffet)
	
	elseif msg == L["trigger_shadowFlameCast"] then
		self:Sync(syncName.shadowFlameCast)
	
	elseif string.find(msg, L["trigger_shadowFlameHit"]) then
		self:Sync(syncName.shadowFlameHit)
	
	elseif string.find(msg, L["trigger_sfexplosion"]) then
		self:Sync(syncName.sfexplosion)
	
	elseif string.find(msg, L["trigger_flameBuffet"]) then
		-- one cast produces one chat line per player hit: only react to the first
		if self.db.profile.flamebuffet and GetTime() - lastFlameBuffet > 1 then
			self:FlameBuffet()
		end
	
	elseif string.find(msg, L["trigger_flameBuffetYou"]) and self.db.profile.stacks then
		local _,_,stacks,_ = string.find(msg, L["trigger_flameBuffetYou"])
		local stacksNum = tonumber(stacks)
		if stacksNum >= 8 then
			self:FlameBuffetStacks(stacksNum)
		end
	end
end

function module:UNIT_CASTEVENT(caster,target,action,spell,castTime)
	if spell == spellId.shadowFlame and action == "START" then
		self:Sync(syncName.shadowFlameCast)
		self:DelayedSync(castTime/1000, syncName.shadowFlameHit)
		return
	end
	if spell == spellId.flameBuffet and action == "CAST" and self.db.profile.flamebuffet then
		self:FlameBuffet()
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.wingBuffet and self.db.profile.wingbuffet then
		self:WingBuffet()
	elseif sync == syncName.shadowFlameCast and self.db.profile.shadowflame then
		self:RemoveBar(L["bar_shadowFlameCd"])
		self:Ability("shadowflame"):Bar(L["bar_shadowFlameCast"], timer.shadowFlameCast, icon.shadowFlame, true, color.shadowFlameCast)
		self:Ability("shadowflame"):Message(L["msg_shadowFlameCast"], "Urgent", false, nil, false)
	elseif sync == syncName.shadowFlameHit then
		self:ShadowFlameHit()
	elseif sync == syncName.sfexplosion then
		self:ShadowflameExplosion()
	end
end


function module:WingBuffet()
	self:CancelDelayedMessage(L["msg_wingBuffetSoon"])
	self:RemoveBar(L["bar_wingBuffetCd"])
	
	self:Ability("wingbuffet"):Bar(L["bar_wingBuffetCast"], timer.wingBuffetCast, icon.wingBuffet, true, color.wingBuffetCast)
	
	self:Ability("wingbuffet"):DelayedBar(timer.wingBuffetCast, L["bar_wingBuffetCd"], timer.wingBuffetCd, icon.wingBuffet, true, color.wingBuffetCd)
	self:Ability("wingbuffet"):Countdown(L["bar_wingBuffetCd"], timer.wingBuffetCast + timer.wingBuffetCd)
	self:Ability("wingbuffet", nil, "taunt"):Say("taunt"):DelayedMessage(timer.wingBuffetCast + timer.wingBuffetCd - 2, L["msg_wingBuffetSoon"], "Attention", false, nil, false)
end

function module:ShadowFlameHit()
	if self.db.profile.shadowflame then
		self:RemoveBar(L["bar_shadowFlameCd"])

		self:Ability("shadowflame"):Bar(L["bar_shadowFlameCd"], timer.shadowFlameCd, icon.shadowFlame, true, color.shadowFlameCd)
		self:Ability("shadowflame"):Countdown(L["bar_shadowFlameCd"], timer.shadowFlameCd)
	end

	if self.db.profile.sfzonealert then
		self:Ability("sfzonealert"):Message(L["msg_sfzone"], "Core")
	end
	if self.db.profile.sfzonebar then
		self:Ability("sfzonebar"):Bar(L["bar_sfzoneFind"], timer.sfzonePre, icon.sfzone, true, color.sfzone)
		self:Ability("sfzonebar"):DelayedBar(timer.sfzonePre, L["bar_sfzone"], timer.sfzoneDur, icon.sfzone, true, color.sfzone)
		self:Ability("sfzonebar"):Countdown(L["bar_sfzone"], timer.sfzonePre + timer.sfzoneDur)
	end
	zoneWarned = false
end

-- handled locally (every raider sees the raid-wide hit), no sync: a raid sync every ~2.5s is wasteful
-- and the 1.5s sync throttle would lag the bar
function module:FlameBuffet()
	lastFlameBuffet = GetTime()
	self:RemoveBar(L["bar_flameBuffet"])
	self:Ability("flamebuffet"):IntervalBar(L["bar_flameBuffet"], timer.flameBuffet[1], timer.flameBuffet[2], icon.flameBuffet, true, color.flameBuffet)
end

function module:FlameBuffetStacks(stacksNum)
	--don't bother if you are tanking
	if BigWigs:IsMob(UnitName("Target"), "Firemaw") and UnitName("TargetTarget") == UnitName("Player") then return end
	
	if math.mod(stacksNum, 8) == 0 then -- in large letters at 8 stacks and every 8 more, not at each one
		self:Ability("stacks"):OnYou(stacksNum..L["msg_flameBuffetYou"], nil, "Personal")
	else
		self:Ability("stacks"):Message(stacksNum..L["msg_flameBuffetYou"], "Personal", false, nil, false)
	end
	self:Ability("stacks"):WarningSign(icon.flameBuffet, 0.7)
	self:Ability("stacks"):Sound("Info")
end

function module:ShadowflameExplosion()
	if self.db.profile.sfexplosion then	 
		self:Ability("sfexplosion"):WarningSign(icon.sfexplosion, 1, false, L["warn_sfexplosion"])
		if zoneWarned then
			self:Ability("sfexplosion"):Sound("Alarm")
		else
			self:Ability("sfexplosion"):Sound("Beware")
			zoneWarned = true
		end
	end
end

function module:Test() -- missing Wing Buffet and Flame Buffet
	self:Engage()
	
	-- test characters
	local player = UnitName("player")
	local raid1 = UnitName("raid1") or "Raid1"
	local raid2 = UnitName("raid2") or "Raid2"
	
	local events = {
		-- First Cast Event
		{ time = 16, func = function()
			--[[ defunct
			local msg = "Firemaw begins to cast Shadow Flame."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", msg)
			]]--
		end },

		-- First Hit
		{ time = 18, func = function()
			local msg = "Firemaw's Shadow Flame hits "..raid1.." for 3319 Shadow damage."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", msg)
		end },

		-- First Explosion
		{ time = 22, func = function()
			local msg = "Shadowflame Jet's Shadowflame Explosion hits "..raid2.." for 601 Fire damage. (200 resisted)"
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", msg)
		end },

		-- Second Explosion
		{ time = 24, func = function()
			local msg = "Shadowflame Jet's Shadowflame Explosion hits you for 374 Fire damage. (325 absorbed)"
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", msg)
		end },

		-- Third Explosion
		{ time = 30, func = function()
			local msg = "Shadowflame Jet's Shadowflame Explosion hits "..raid1.." for 739 Fire damage."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", msg)
		end },

		-- Second Cast Event
		{ time = 31.8, func = function()
			print("Test: Shadow Flame cast event")
			self:UNIT_CASTEVENT("Firemaw","Tester","START",22539,2000)
		end },

		-- Second Hit
		{ time = 33.5, func = function()
			local msg = "Firemaw's Shadow Flame hits you for 3319 Shadow damage."
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", msg)
		end },

		-- First Explosion
		{ time = 37.5, func = function()
			local msg = "Shadowflame Jet's Shadowflame Explosion hits "..raid2.." for 186 Fire damage. (556 resisted)"
			print("Test: " .. msg)
			self:TriggerEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", msg)
		end },

		-- End of Test
		{ time = 40, func = function()
			print("Test: Disengage")
			module:Disengage()
		end },
	}
	
	-- Schedule each event
	for i, event in ipairs(events) do
		self:ScheduleEvent("FiremawTest" .. i, event.func, event.time)
	end

	self:Message(module.translatedName .. " test started", "Positive") -- no ability: the test
	return true
end

-- Test command: /run BigWigs:GetModule("Firemaw"):Test()

-- World Markers on the Shadowflame Jets (floor zones). BWL logs: the jets never
-- move, live ~8 s (5 pulses) and come 1 or 3 at a time every ~16 s, so the 5
-- markers are enough. Each new jet gets a free marker at its position; the marker
-- is cleared when the jet is gone.
local jetMarker = {}     -- jet guid -> marker index
local jetIndexUsed = {}  -- marker index -> jet guid

function module:ResetJetMarkers()
	jetMarker, jetIndexUsed = {}, {}
end

function module:JetAppears(jet)
	if not jet or jetMarker[jet] or not self:CanPlaceWorldMarkers() then return end
	for index = 1, 5 do
		if not jetIndexUsed[index] then
			local ok, x, y, z = pcall(DP_UnitWorldPosition, jet)
			if ok and x and y and z and self:WorldMarker(index, x, y, z) then
				jetMarker[jet] = index
				jetIndexUsed[index] = jet
			end
			return
		end
	end
end

function module:JetGone(jet)
	local index = jet and jetMarker[jet]
	if not index then return end
	self:ClearWorldMarker(index)
	jetMarker[jet] = nil
	jetIndexUsed[index] = nil
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	lastFlameBuffet = keep("lastFlameBuffet", lastFlameBuffet, "time")
	zoneWarned = keep("zoneWarned", zoneWarned, "mine")
	jetMarker = keep("jetMarker", jetMarker)
	jetIndexUsed = keep("jetIndexUsed", jetIndexUsed)
end)
