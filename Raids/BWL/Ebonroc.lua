
local module, L = BigWigs:ModuleDeclaration("Ebonroc", "Blackwing Lair")

module.revision = 30146
module.enabletrigger = module.translatedName
module.toggleoptions = {"wingbuffet", "shadowflame", "curse", "sparks", "sparksyou", "sparkmarks", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	wingbuffet = "bar message sound countdown for:taunt",
	shadowflame = "bar message sound countdown",
	curse = "bar message sound sign countdown me for:taunt",
	sparks = "bar message sound countdown",
	sparksyou = "message sound sign",
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Ebonroc",

	wingbuffet_cmd = "wingbuffet",
	wingbuffet_name = "Wing Buffet Alert",
	wingbuffet_desc = "Warn for Wing Buffet",

	shadowflame_cmd = "shadowflame",
	shadowflame_name = "Shadow Flame Alert",
	shadowflame_desc = "Warn for Shadow Flame",

	curse_cmd = "curse",
	curse_name = "Shadow of Ebonroc Alert",
	curse_desc = "Warn for Shadow of Ebonroc",

	sparks_cmd = "sparks",
	sparks_name = "Shadowflame Sparks Bar",
	sparks_desc = "Warn for recurring Shadowflame Spark waves (16s after the pull, 10s later, then every 8s) with wave numbered countdown bars",

	sparksyou_cmd = "sparksyou",
	sparksyou_name = "Shadowflame Spark Aggro Alert",
	sparksyou_desc = "Warn with sound alarm and warning icon when a Shadowflame Spark attacks or casts on YOU",

	sparkmarks_cmd = "sparkmarks",
	sparkmarks_name = "Mark the Sparks' targets",
	sparkmarks_desc = "Each Shadowflame Spark gets a raid mark (Square, Moon, Triangle, Diamond, Circle or Star, whichever is free) that follows the player it targets, so that player knows to kite it. Raid leader or assist only; needs the DucielPerf DLL (or someone targeting the sparks).",
	
	
	trigger_wingBuffet = "Ebonroc begins to cast Wing Buffet.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_wingBuffetCast = "Casting Wing Buffet!",
	bar_wingBuffetCd = "Wing Buffet CD",
	msg_wingBuffetSoon = "Wing Buffet in 2 seconds - Taunt now!",
	
	trigger_shadowFlameCast = "Ebonroc begins to cast Shadow Flame.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE - seems to no longer appear in logs since 1.18
	bar_shadowFlameCast = "Casting Shadow Flame!",
	msg_shadowFlameCast = "Casting Shadow Flame!",
	trigger_shadowFlameHit = "Ebonroc's Shadow Flame hits", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_shadowFlameCd = "Shadow Flame CD",
	
	trigger_shadowOfEbonrocYou = "You are afflicted by Shadow of Ebonroc.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_shadowOfEbonrocOther = "^(.+) is afflicted by Shadow of Ebonroc.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_shadowOfEbonrocFade = "Shadow of Ebonroc fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	msg_shadowOfEbonroc = " has Shadow of Ebonroc - Taunt!",
	bar_shadowOfEbonrocDur = " Shadow of Ebonroc",
	bar_shadowOfEbonrocCd = "Shadow of Ebonroc CD",
	
	trigger_sparkHit = "Shadowflame Spark", --CHAT_MSG_COMBAT_CREATURE_VS_PARTY_HITS // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE
	bar_sparksCd = "Sparks",
	bar_sparksCdCount = "Sparks (%d)",
	msg_sparksSpawnCount = "Sparks (%d)!",
	msg_sparksYou = "SPARK ON YOU!",
	msg_sparks = "Sparks: Immune - Dodge!",
} end)

local timer = {
	wingBuffetFirstCd = 30,
	wingBuffetCd = 29, --30sec - 1sec cast
	wingBuffetCast = 1,
	
	shadowFlameFirstCd = 16,
	shadowFlameCd = 14, --16 - 2sec cast
	shadowFlameCast = 2,
	
	-- logs (22 pulls, 201 casts): 7.8-7.9 s after the pull, then 9.9-10.5 s (Shadow Flame is
	-- being cast at 8 s), then 7.9-8.1 s, up to 9 s when Wing Buffet delays it
	shadowOfEbonrocCd = 8,
	shadowOfEbonrocSecondCd = 10,
	shadowOfEbonrocFirstEnd = 12, -- an application this soon after the pull is the first one
	shadowOfEbonrocDur = 8,

	-- Shadowflame Sparks, logs (22 fights, 169 waves): 15.9-16 s after the pull, 10-10.5 s later
	-- (Shadow Flame is being cast at 16 s), then every 8 s; a Wing Buffet cast over a wave
	-- (90 s) delays the next one by its 1 s
	sparksFirst = 16,
	sparksSecond = 10,
	sparksCd = 8,
	-- how far a Wing Buffet cast may start before or after a wave of the bar and still be over it
	sparksBuffetBefore = 1.5,
	sparksBuffetAfter = 0.5,
}
local icon = {
	wingBuffet = "INV_Misc_MonsterScales_14",
	shadowFlame = "Spell_Fire_Incinerate",
	shadowOfEbonroc = "Spell_Shadow_GatherShadows",
	sparks = "Spell_Fire_SelfDestruct",
}
local color = {
	wingBuffetCd = "Cyan",
	wingBuffetCast = "Blue",
	
	shadowFlameCd = "Orange",
	shadowFlameCast = "Red",
	
	shadowOfEbonrocCd = "Black",
	shadowOfEbonrocDur = "Magenta",

	sparks = "Orange",
}
local syncName = {
	wingBuffet = "EbonrocWingBuffet"..module.revision,
	shadowFlameCast = "EbonrocShadowflame"..module.revision,
	shadowFlameHit = "EbonrocShadowflameHit"..module.revision,
	shadowOfEbonroc = "EbonrocShadow"..module.revision,
	shadowOfEbonrocFade = "EbonrocShadowFade"..module.revision,
}
local spellId = {
	shadowFlame = 22539,
	sparkSpell = 30207,
}

local engageTime = nil

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug
	
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_shadowFlameHit, trigger_sparkHit
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_shadowFlameHit, trigger_sparkHit
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_wingBuffet, trigger_shadowFlameCast, trigger_shadowFlameHit, trigger_sparkHit
	
	self:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", "Event") --trigger_sparkHit
	self:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_PARTY_HITS", "Event") --trigger_sparkHit
	self:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_CREATURE_HITS", "Event") --trigger_sparkHit

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_shadowOfEbonrocYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_shadowOfEbonrocOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_shadowOfEbonrocOther
	-- a pet holding Ebonroc (Felguard, hunter pet) is reported as a creature; its own
	-- handler since every DoT tick on Ebonroc comes through this event
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "PetShadowEvent") --trigger_shadowOfEbonrocOther
	
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_shadowOfEbonrocFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_shadowOfEbonrocFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_shadowOfEbonrocFade
	
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT")
	end
	
	self:ThrottleSync(3, syncName.wingBuffet)
	self:ThrottleSync(3, syncName.shadowFlameCast)
	self:ThrottleSync(3, syncName.shadowFlameHit)
	self:ThrottleSync(3, syncName.shadowOfEbonroc)
	self:ThrottleSync(3, syncName.shadowOfEbonrocFade)
end

function module:OnSetup()
	engageTime = nil
	self.sparksWaveCount = 0
	self.sparksWaveAt, self.sparksNextAt, self.sparksBuffetAt = nil, nil, nil
end

function module:OnDisengage()
	self:CancelScheduledEvent("EbonrocSparks")
	if self.sparksWaveCount and self.sparksWaveCount > 0 then
		self:RemoveBar(string.format(L["bar_sparksCdCount"], self.sparksWaveCount + 1))
		self:RemoveBar(string.format(L["bar_sparksCdCount"], self.sparksWaveCount))
	end
	self:RemoveBar(string.format(L["bar_sparksCdCount"], 1))
	self:RemoveBar(L["bar_sparksCd"])
	self:RemoveWarningSign(icon.sparks)
	self.sparksWaveCount = 0
	self.sparksWaveAt, self.sparksNextAt, self.sparksBuffetAt = nil, nil, nil
end

function module:OnEngage()
	engageTime = GetTime()
	-- Shadowflame Sparks: 3 every 8 s (10 s between the first two waves), living 3-8 s,
	-- switching targets 1-7 times (logs)
	if self.db.profile.sparkmarks then
		self:StartTargetMarks("sparks", "Shadowflame Spark", { 6, 5, 4, 3, 2, 1 }, 0.3)
	end
	if self.db.profile.wingbuffet then
		self:Ability("wingbuffet"):Bar(L["bar_wingBuffetCd"], timer.wingBuffetFirstCd, icon.wingBuffet, true, color.wingBuffetCd)
		self:Ability("wingbuffet"):Countdown(L["bar_wingBuffetCd"], timer.wingBuffetFirstCd)
		self:Ability("wingbuffet", nil, "taunt"):Say("taunt"):DelayedMessage(timer.wingBuffetFirstCd - 2, L["msg_wingBuffetSoon"], "Attention", false, nil, false)
	end
	
	if self.db.profile.shadowflame then
		self:Ability("shadowflame"):Bar(L["bar_shadowFlameCd"], timer.shadowFlameFirstCd, icon.shadowFlame, true, color.shadowFlameCd)
		self:Ability("shadowflame"):Countdown(L["bar_shadowFlameCd"], timer.shadowFlameFirstCd)
	end
	
	if self.db.profile.curse then
		self:Ability("curse"):Bar(L["bar_shadowOfEbonrocCd"], timer.shadowOfEbonrocCd, icon.shadowOfEbonroc, true, color.shadowOfEbonrocCd)
		self:Ability("curse"):Countdown(L["bar_shadowOfEbonrocCd"], timer.shadowOfEbonrocCd)
	end
	
	self.sparksWaveCount = 0
	self.sparksWaveAt, self.sparksNextAt, self.sparksBuffetAt = nil, nil, nil
	if self.db.profile.sparks then
		self:Ability("sparks"):Message(L["msg_sparks"], "Attention")
		self:SparksNext(timer.sparksFirst)
	end
end

-- bar and schedule of the wave after the last one announced, `delay` seconds from now
function module:SparksNext(delay)
	local text = string.format(L["bar_sparksCdCount"], self.sparksWaveCount + 1)
	self.sparksNextAt = GetTime() + delay
	self:CancelScheduledEvent("EbonrocSparks")
	self:RemoveBar(text)
	self:Ability("sparks"):Bar(text, delay, icon.sparks, true, color.sparks)
	self:Ability("sparks"):Countdown(text, delay)
	self:ScheduleEvent("EbonrocSparks", self.SparksSpawn, delay, self)
end

function module:SparksSpawn()
	if not self.db.profile.sparks then return end
	self.sparksWaveCount = (self.sparksWaveCount or 0) + 1

	self:CancelScheduledEvent("EbonrocSparks")
	self:RemoveBar(string.format(L["bar_sparksCdCount"], self.sparksWaveCount))
	self:RemoveBar(L["bar_sparksCd"])
	
	self:Ability("sparks"):Message(string.format(L["msg_sparksSpawnCount"], self.sparksWaveCount), "Attention", false, nil, false)

	local now = GetTime()
	-- counted from when this wave was due: a late frame must not add up wave after wave
	local due = self.sparksNextAt or now
	self.sparksWaveAt = due
	local delay = self.sparksWaveCount == 1 and timer.sparksSecond or timer.sparksCd
	if self.sparksBuffetAt and due - self.sparksBuffetAt <= timer.sparksBuffetBefore then
		delay = delay + timer.wingBuffetCast
	end
	self:SparksNext(due + delay - now)
end

-- a Wing Buffet cast starts: over a wave, it delays the next one (whether its sync arrives
-- just before the bar ends or just after)
function module:SparksWingBuffet()
	if not self.db.profile.sparks then return end
	local now = GetTime()
	self.sparksBuffetAt = now
	if self.sparksWaveAt and self.sparksNextAt and now - self.sparksWaveAt <= timer.sparksBuffetAfter then
		self:SparksNext(self.sparksNextAt - now + timer.wingBuffetCast)
	end
end

-- a pet afflicted by Shadow of Ebonroc: one plain search per creature DoT line
function module:PetShadowEvent(msg)
	if not msg or not string.find(msg, "afflicted by Shadow of Ebonroc", 1, true) then return end
	local _, _, pet = string.find(msg, L["trigger_shadowOfEbonrocOther"])
	if pet then
		self:Sync(syncName.shadowOfEbonroc .. " " .. pet)
	end
end

function module:Event(msg)
	if not msg then return end

	if msg == L["trigger_wingBuffet"] then
		self:Sync(syncName.wingBuffet)
	
	elseif msg == L["trigger_shadowFlameCast"] then
		self:Sync(syncName.shadowFlameCast)
	
	elseif string.find(msg, L["trigger_shadowFlameHit"]) then
		self:Sync(syncName.shadowFlameHit)
	
	elseif msg == L["trigger_shadowOfEbonrocYou"] then
		self:Sync(syncName.shadowOfEbonroc .. " " .. UnitName("Player"))
	
	elseif string.find(msg, L["trigger_shadowOfEbonrocOther"]) then
		local _,_,shadowOfEbonrocPlayer,_ = string.find(msg, L["trigger_shadowOfEbonrocOther"])
		self:Sync(syncName.shadowOfEbonroc .. " " .. shadowOfEbonrocPlayer)
		
	elseif string.find(msg, L["trigger_shadowOfEbonrocFade"]) then
		local _,_,shadowOfEbonrocFadePlayer,_ = string.find(msg, L["trigger_shadowOfEbonrocFade"])
		if shadowOfEbonrocFadePlayer == "you" then shadowOfEbonrocFadePlayer = UnitName("Player") end
		self:Sync(syncName.shadowOfEbonrocFade .. " " .. shadowOfEbonrocFadePlayer)

	elseif string.find(msg, L["trigger_sparkHit"]) then
		local warnYou = self.db.profile.sparksyou
		if warnYou == nil then warnYou = self.db.profile.sparks end
		if warnYou and (string.find(msg, " hits you") or string.find(msg, " crits you") or string.find(msg, " you for ") or string.find(msg, "attacks. You")) then
			self:Ability("sparksyou"):OnYou(L["msg_sparksYou"], nil, "Personal", true, "Alarm")
			self:Ability("sparksyou"):WarningSign(icon.sparks, 2)
		end
	end
end

function module:UNIT_CASTEVENT(caster,target,action,spell,castTime)
	if not spell then return end

	if spell == spellId.shadowFlame and action == "START" then
		self:Sync(syncName.shadowFlameCast)
		self:DelayedSync(castTime/1000, syncName.shadowFlameHit)
		return
	elseif spell == spellId.sparkSpell then
		local _, playerGuid = UnitExists("player")
		local warnYou = self.db.profile.sparksyou
		if warnYou == nil then warnYou = self.db.profile.sparks end
		if warnYou and target and (target == playerGuid or target == UnitName("player") or UnitIsUnit(target, "player")) then
			self:Ability("sparksyou"):OnYou(L["msg_sparksYou"], nil, "Personal", true, "Alarm")
			self:Ability("sparksyou"):WarningSign(icon.sparks, 2)
		end
		return
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.wingBuffet then
		self:SparksWingBuffet()
		if self.db.profile.wingbuffet then
			self:WingBuffet()
		end
	elseif sync == syncName.shadowFlameCast and self.db.profile.shadowflame then
		self:RemoveBar(L["bar_shadowFlameCd"])
		self:Ability("shadowflame"):Bar(L["bar_shadowFlameCast"], timer.shadowFlameCast, icon.shadowFlame, true, color.shadowFlameCast)
		self:Ability("shadowflame"):Message(L["msg_shadowFlameCast"], "Urgent", false, nil, false)
	elseif sync == syncName.shadowFlameHit and self.db.profile.shadowflame then
		self:RemoveBar(L["bar_shadowFlameCd"])
		self:Ability("shadowflame"):Bar(L["bar_shadowFlameCd"], timer.shadowFlameCd, icon.shadowFlame, true, color.shadowFlameCd)
		self:Ability("shadowflame"):Countdown(L["bar_shadowFlameCd"], timer.shadowFlameCd)
	elseif sync == syncName.shadowOfEbonroc and rest and self.db.profile.curse then
		self:ShadowOfEbonroc(rest)
	elseif sync == syncName.shadowOfEbonrocFade and rest and self.db.profile.curse then
		self:ShadowOfEbonrocFade(rest)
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

function module:ShadowOfEbonroc(rest)
	-- the first application is told by its time, not by a count: it can be resisted
	local cd = timer.shadowOfEbonrocCd
	if engageTime and GetTime() - engageTime < timer.shadowOfEbonrocFirstEnd then
		cd = timer.shadowOfEbonrocSecondCd
	end
	self:RemoveBar(L["bar_shadowOfEbonrocCd"])
	self:Ability("curse"):Bar(L["bar_shadowOfEbonrocCd"], cd, icon.shadowOfEbonroc, true, color.shadowOfEbonrocCd)
	self:Ability("curse", rest):Countdown(L["bar_shadowOfEbonrocCd"], cd)
	
	self:Ability("curse"):DebuffBar("Shadow of Ebonroc", rest, rest..L["bar_shadowOfEbonrocDur"], timer.shadowOfEbonrocDur, icon.shadowOfEbonroc, true, color.shadowOfEbonrocDur)
	self:Ability("curse", rest, "taunt"):Say("taunt"):Message(rest..L["msg_shadowOfEbonroc"], "Important", false, nil, false)
	
	if rest == UnitName("Player") then
		self:Ability("curse", rest):DebuffSign("Shadow of Ebonroc", rest, icon.shadowOfEbonroc, timer.shadowOfEbonrocDur)
	end
end

function module:ShadowOfEbonrocFade(rest)
	self:RemoveBar(rest..L["bar_shadowOfEbonrocDur"])
	
	if rest == UnitName("Player") then
		self:RemoveWarningSign(icon.shadowOfEbonroc)
	end
end

-- after a /reload in the fight (Reload.lua)
module.raidMarks = { sparksBuffetAt = "time", sparksNextAt = "time", sparksWaveAt = "time" }
module:KeepOnReload(function(keep)
	engageTime = keep("engageTime", engageTime, "time")
end)
