local module, L = BigWigs:ModuleDeclaration("Instructor Razuvious", "Naxxramas")

module.revision = 30067
module.enabletrigger = module.translatedName
module.toggleoptions = { "mc", "ready", "taunt", "shout", "unbalance", "shieldwall", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	mc = "bar sound sign countdown me",
	ready = "message sound for:mindcontrol",
	taunt = "bar countdown",
	shout = "bar message sound sign countdown",
	unbalance = "bar countdown",
	shieldwall = "bar sound sign countdown",
}

L:RegisterTranslations("enUS", function()
	return {
		cmd = "Razuvious",

		shout_cmd = "shout",
		shout_name = "Shout Alert",
		shout_desc = "Warn for disrupting shout",

		mc_cmd = "mc",
		mc_name = "MC timer bars",
		mc_desc = "Shows Mind Control timer bars",

		ready_cmd = "ready",
		ready_name = "Understudy Ready Alert",
		ready_desc = "Warn 5 seconds before a Deathknight Understudy can be mind controlled again. For priests and the raid leader",

		taunt_cmd = "taunt",
		taunt_name = "Understudy Taunt Timer",
		taunt_desc = "Show timer for the Taunt of the Deathknight Understudies on Razuvious",

		unbalance_cmd = "unbalancing",
		unbalance_name = "Unbalancing Strike Alert",
		unbalance_desc = "Warn for Unbalancing Strike",

		shieldwall_cmd = "shieldwall",
		shieldwall_name = "Shield Wall Timer",
		shieldwall_desc = "Show timer for Shield Wall",


		trigger_shout = "%s lets loose a triumphant shout.", --CHAT_MSG_RAID_BOSS_EMOTE
		bar_shout = "Disrupting Shout",
		msg_shout = "Disrupting Shout!",

		trigger_mcYou = "You gain Mind Control.", --CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS
		trigger_mcFadeYou = "Mind Control fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF
		mc_bar = " MC",
		mcLocked_bar = "Can't MC ",
		understudy = "Understudy", -- one without a raid mark: "Can't MC Understudy", then "Understudy 2"
		msg_ready = "%s can be controlled again in 5 seconds",

		bar_taunt = "Understudy Taunt",
		trigger_tauntFail = "Deathknight Understudy's Taunt", --a taunt has no line of its own unless it fails: CHAT_MSG_SPELL_PET_DAMAGE // PARTY_DAMAGE // FRIENDLYPLAYER_DAMAGE // CREATURE_VS_CREATURE_DAMAGE
		trigger_taunt = "Instructor Razuvious is afflicted by Taunt.", --CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE (also that of a warrior)
		trigger_tauntFade = "Taunt fades from Instructor Razuvious.", --CHAT_MSG_SPELL_AURA_GONE_OTHER

		trigger_unbalance = "afflicted by Unbalancing Strike.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
		trigger_unbalance2 = "Instructor Razuvious's Unbalancing Strike", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
		bar_unbalance = "Unbalancing Strike",

		trigger_shieldWall = "Deathknight Understudy gains Shield Wall.", --CHAT_MSG_SPELL_PERIODIC_PARTY_BUFFS // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_BUFFS
		bar_shieldWall = "Shield Wall",
	}
end)


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Razuvious",

    shout_cmd = "shout",
    shout_name = "怒吼警报",
    shout_desc = "瓦解怒吼时进行警告",

    mc_cmd = "mc",
    mc_name = "精神控制计时条",
    mc_desc = "显示精神控制计时条",

    ready_cmd = "ready",
    ready_name = "学员可控制警报",
    ready_desc = "死亡骑士学员可以再次被精神控制前5秒进行警告。仅提供给牧师和团队领袖",

    taunt_cmd = "taunt",
    taunt_name = "学员嘲讽计时器",
    taunt_desc = "显示死亡骑士学员对拉苏维奥斯的嘲讽计时器",

    unbalance_cmd = "unbalancing",
    unbalance_name = "重压打击警报",
    unbalance_desc = "重压打击出现时进行警告",

    shieldwall_cmd = "shieldwall",
    shieldwall_name = "盾墙计时器",
    shieldwall_desc = "显示盾墙计时器",


	trigger_shout = "%s发出胜利的呼喊。", --CHAT_MSG_RAID_BOSS_EMOTE
    bar_shout = "瓦解怒吼",
    msg_shout = "瓦解怒吼！",
	
	trigger_mcYou = "你获得了精神控制的效果。", --CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS
	trigger_mcFadeYou = "精神控制效果从你身上消失了。", --CHAT_MSG_SPELL_AURA_GONE_SELF
    mc_bar = " 精神控制",
    mcLocked_bar = "无法精神控制 ",
	understudy = "学员",
	msg_ready = "%s 5秒后可以再次控制",

	bar_taunt = "学员嘲讽",
	trigger_tauntFail = "死亡骑士学员的嘲讽",
	trigger_taunt = "教官拉苏维奥斯受到了嘲讽效果的影响。", --CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE
	trigger_tauntFade = "嘲讽效果从教官拉苏维奥斯身上消失了。", --CHAT_MSG_SPELL_AURA_GONE_OTHER
	
	trigger_unbalance = "受到了重压打击效果的影响。", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_unbalance2 = "教官拉苏维奥斯的重压打击", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE // CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
    bar_unbalance = "重压打击",
	
	trigger_shieldWall = "死亡骑士学员获得了盾墙的效果。", --CHAT_MSG_SPELL_PERIODIC_PARTY_BUFFS // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_BUFFS
    bar_shieldWall = "盾墙",
} end )
local timer = {
	firstShout = 14, -- 1 sec buffer to be safe
	shout = 25,

	mc = 60,
	mcLocked = 60,
	ready = 5, -- told this long before

	taunt = 20,

	unbalance = 30,

	shieldwall = 20,
}
local icon = {
	shout = "Ability_Warrior_WarCry",

	mc = "spell_shadow_shadowworddominate",
	mcLocked = "spell_shadow_sacrificialshield",
	taunt = "spell_nature_reincarnation",

	unbalance = "Ability_Warrior_DecisiveStrike",

	shieldwall = "Ability_Warrior_ShieldWall",
}
local color = {
	shout = "Red",

	mc = "White",
	mcLocked = "Black",

	taunt = "Orange",

	unbalance = "Blue",

	shieldwall = "Green",
}
local syncName = {
	shout = "RazuviousShout" .. module.revision,

	mc = "RazuviousMc" .. module.revision,
	mcEnd = "RazuviousMcEnd" .. module.revision,
	mcLocked = "RazuviousMcLocked" .. module.revision,

	-- since 2.0.86, unknown to older versions, which go on with those above
	exhausted = "RazuviousExhausted" .. module.revision, -- GUID of the Understudy, its mark as in MARKS
	taunt = "RazuviousTaunt" .. module.revision, -- GUID of the Understudy that taunts him

	unbalance = "RazuviousUnbalance" .. module.revision,

	shieldwall = "RazuviousShieldwall" .. module.revision,

	targetrazuvious = "RazuviousTarget" .. module.revision,
}

local spell = {
	exhaustion = 29051, -- Mind Exhaustion: can't be charmed for 60 s. No line in the chat tells of it
	taunt = 29060, -- the Taunt of the Understudies, 20 s. That of a warrior (355, 3 s) works on him too
}
local BOSS = 16061 -- his creature number
local MARKS = { "Star", "Circle", "Diamond", "Triangle", "Moon", "Square", "Cross", "Skull" } -- (what the syncs say)
local NO_MARK = "NoIcon"

local mcIcon = nil

local function normalGuid(guid)
	return BigWigsWorldIcons and BigWigsWorldIcons.NormalGuid(guid) or nil
end
local function isBoss(guid)
	guid = normalGuid(guid)
	if not guid then return false end
	if tonumber(string.sub(guid, 7, 12), 16) == BOSS then return true end
	local ok, name = pcall(UnitName, guid)
	return ok and BigWigs:IsMob(name, module.translatedName) or false
end
-- the mark this monster wears now, as in MARKS; nil: none, or no telling (a GUID is a unit with SuperWoW only)
local function markOf(guid)
	if not guid or not SUPERWOW_VERSION or not UnitExists(guid) then return nil end
	return MARKS[GetRaidTargetIndex(guid) or 0]
end

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE") --trigger_shout

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_unbalance2
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_unbalance2
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_unbalance2

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS", "Event")--trigger_mcYou
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_mcFadeYou

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_unbalance
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_unbalance

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_BUFFS", "Event") --trigger_shieldWall
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_BUFFS", "Event") --trigger_shieldWall


	-- Mind Exhaustion and the Taunt by their numbers, on the monster itself (its GUID): whoever controls it
	-- needs no BigWigs, and several without a raid mark are told apart
	local sees = false
	if SUPERWOW_VERSION then
		self:RegisterEvent("UNIT_CASTEVENT")
		sees = true
	end
	if GetUnitField then -- nampower
		pcall(self.RegisterEvent, self, "AURA_CAST_ON_OTHER", "AuraCast") -- (CVar NP_EnableAuraCastEvents)
		pcall(self.RegisterEvent, self, "SPELL_MISS_SELF", "SpellMissed")
		pcall(self.RegisterEvent, self, "SPELL_MISS_OTHER", "SpellMissed")
		pcall(self.RegisterEvent, self, "UNIT_DIED", "UnitDied")
		if not sees then pcall(self.RegisterEvent, self, "DEBUFF_ADDED_OTHER", "AuraAdded") end
		sees = true
	end
	self:RegisterEvent("CHAT_MSG_SPELL_PET_DAMAGE", "TauntLine") --trigger_tauntFail
	self:RegisterEvent("CHAT_MSG_SPELL_PARTY_DAMAGE", "TauntLine") --trigger_tauntFail
	self:RegisterEvent("CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "TauntLine") --trigger_tauntFail
	if not sees then
		self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE", "TauntLine") --trigger_taunt
		self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "TauntLine") --trigger_tauntFade
	end

	self:ThrottleSync(5, syncName.exhausted)
	self:ThrottleSync(5, syncName.taunt)
	self:ThrottleSync(5, syncName.shout)
	self:ThrottleSync(0, syncName.mc)
	self:ThrottleSync(0, syncName.mcEnd)
	self:ThrottleSync(0, syncName.mcLocked)
	self:ThrottleSync(5, syncName.unbalance)
	self:ThrottleSync(5, syncName.shieldwall)
	self:ThrottleSync(60, syncName.targetrazuvious)
end

function module:OnSetup()
	self:ForgetUnderstudies()
	self:Sync(syncName.targetrazuvious)
end

function module:OnEngage()
	-- mcIcon is kept: a Mind Control taken before the pull fades after it
	if self.db.profile.shout then
		-- his first target starts the shout timer
		self:WatchCreature("boss", "Instructor Razuvious", { target = "RazuviousTarget", every = 0.2 })
	end
end

function module:OnDisengage()
	self:ForgetUnderstudies()
end

function module:RazuviousTarget(razuvious)
	if razuvious.targetName then
		if self.db.profile.shout then -- (it can be turned off during the fight)
			self:Ability("shout"):Bar(L["bar_shout"], timer.firstShout, icon.shout, true, color.shout)
			self:Ability("shout"):Countdown(L["bar_shout"], timer.firstShout)
			self:Ability("shout"):DelayedWarningSign(timer.firstShout - 3, icon.shout, 0.7)
		end
		self:CancelWatchCreature("boss")
	end
end

function module:CHAT_MSG_RAID_BOSS_EMOTE(msg)
	if msg == L["trigger_shout"] then
		self:Sync(syncName.shout)
	end
end

function module:Event(msg)
	self:TauntLine(msg)
	if string.find(msg, L["trigger_unbalance"]) or string.find(msg, L["trigger_unbalance2"]) then
		self:Sync(syncName.unbalance)

	elseif string.find(msg, L["trigger_shieldWall"]) then
		self:Sync(syncName.shieldwall)

	elseif string.find(msg, L["trigger_mcYou"]) then
		if GetRaidTargetIndex("Target") == nil then
			mcIcon = "NoIcon"
		end
		if GetRaidTargetIndex("Target") == 1 then
			mcIcon = "Star"
		end
		if GetRaidTargetIndex("Target") == 2 then
			mcIcon = "Circle"
		end
		if GetRaidTargetIndex("Target") == 3 then
			mcIcon = "Diamond"
		end
		if GetRaidTargetIndex("Target") == 4 then
			mcIcon = "Triangle"
		end
		if GetRaidTargetIndex("Target") == 5 then
			mcIcon = "Moon"
		end
		if GetRaidTargetIndex("Target") == 6 then
			mcIcon = "Square"
		end
		if GetRaidTargetIndex("Target") == 7 then
			mcIcon = "Cross"
		end
		if GetRaidTargetIndex("Target") == 8 then
			mcIcon = "Skull"
		end
		self:Sync(syncName.mc .. " " .. UnitName("Player") .. " " .. mcIcon)
	end
	if string.find(msg, L["trigger_mcFadeYou"]) then
		if mcIcon == nil then
			mcIcon = "NoIcon"
		end
		self:Sync(syncName.mcEnd .. " " .. UnitName("Player") .. " " .. mcIcon)
		self:Sync(syncName.mcLocked .. " " .. mcIcon)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.shout and self.db.profile.shout then
		self:Shout()

	elseif sync == syncName.mc and self.db.profile.mc then
		self:Mc(rest)
	elseif sync == syncName.mcEnd and self.db.profile.mc then
		self:McEnd(rest)
	elseif sync == syncName.mcLocked then
		self:McLockedSync(rest)
	elseif sync == syncName.exhausted then
		local _, _, guid, mark = string.find(rest or "", "^(%S+) (%S+)$")
		if guid then self:Exhausted(guid, mark) end
	elseif sync == syncName.taunt and self.db.profile.taunt then
		self:Taunt()

	elseif sync == syncName.unbalance and self.db.profile.unbalance then
		self:Unbalance()

	elseif sync == syncName.shieldwall and self.db.profile.shieldwall then
		self:Shieldwall()
	elseif sync == syncName.targetrazuvious then
		self:Message("Target Razuvious before pull to help get accurate first shout timer!", "Attention") -- no ability: advice before the pull
	end
end

function module:Shout()
	self:CancelDelayedWarningSign(icon.shout)

	self:Ability("shout"):Message(L["msg_shout"], "Attention", false, nil, false)
	self:Ability("shout"):Sound("Alarm")
	self:Ability("shout"):Bar(L["bar_shout"], timer.shout, icon.shout, true, color.shout)
	self:Ability("shout"):Countdown(L["bar_shout"], timer.shout)
	self:Ability("shout"):DelayedWarningSign(timer.shout - 3, icon.shout, 0.7)
end

function module:Unbalance()
	self:Ability("unbalance"):Bar(L["bar_unbalance"], timer.unbalance, icon.unbalance, true, color.unbalance)
	self:Ability("unbalance"):Countdown(L["bar_unbalance"], timer.unbalance)
end

function module:Shieldwall()
	self:Ability("shieldwall"):Bar(L["bar_shieldWall"], timer.shieldwall, icon.shieldwall, true, color.shieldwall)
	self:Ability("shieldwall"):Countdown(L["bar_shieldWall"], timer.shieldwall)
	if UnitClass("Player") == "Priest" then
		self:Ability("shieldwall"):DelayedWarningSign(timer.shieldwall, icon.taunt, 0.7)
		self:Ability("shieldwall"):DelayedSound(timer.shieldwall, "Info")
	end
end

function module:Mc(rest)
	self:Ability("mc"):Bar(rest .. L["mc_bar"], timer.mc, icon.mc, true, color.mc)
	self:Ability("mc", rest):Countdown(rest .. L["mc_bar"], timer.mc)
end

function module:McEnd(rest)
	self:RemoveBar(rest .. L["mc_bar"])
	if UnitClass("Player") == "Warrior" then
		self:Ability("mc"):WarningSign(icon.taunt, 0.7)
		self:Ability("mc"):Sound("Info")
	end
end

------------------------------
--      Mind Exhaustion     --
------------------------------
-- The server puts it on an Understudy when the control ends. Two ways to know:
--   syncName.exhausted: whoever sees it (SuperWoW or nampower), with the GUID;
--   syncName.mcLocked: the priest whose control ends, when they have BigWigs, any version: a mark, no GUID.
-- Both tell of the same monster: the second one waits a little for the first, and is dropped if it comes.
local SAME = 3 -- seconds within which the two are about the same monster
local LATE = 1 -- how long the second one waits
local AGAIN = 30 -- the same monster can't be exhausted again sooner

-- (fields of the module: they come back after a /reload)
function module:ForgetUnderstudies()
	self.locks = {} -- the bars: name -> { guid, ends }
	self.exhaustedAt = {} -- GUID -> when
	self.heardLocks = {} -- told by a GUID, and not yet by the priest: { mark, at }
	self.waitingLocks = {} -- the other way round: { mark, id }
	self.lockCount = 0
	self.tauntMissed = nil
	self.tauntLines = {}
	self.tauntCount = 0
end

-- takes the entry about this mark out of the list, else the oldest one
local function take(list, mark)
	local found = list[1] and 1
	for i = 1, table.getn(list) do
		if list[i].mark == mark then found = i break end
	end
	return found and table.remove(list, found)
end

-- "Skull"; "Understudy", "Understudy 2"... without a mark. An exhausted one can't be controlled: if the
-- first is still exhausted, this is another one.
function module:LockName(mark)
	for i, word in ipairs(MARKS) do
		if word == mark then return getglobal("RAID_TARGET_" .. i) or word end
	end
	local n, name = 1, L["understudy"]
	while self.locks[name] and self.locks[name].ends > GetTime() do
		n = n + 1
		name = L["understudy"] .. " " .. n
	end
	return name
end

function module:SeesExhaustion(guid)
	guid = normalGuid(guid)
	if guid then self:Sync(syncName.exhausted .. " " .. guid .. " " .. (markOf(guid) or NO_MARK)) end
end

function module:Exhausted(guid, mark)
	guid = normalGuid(guid)
	local now = GetTime()
	if not guid or self.exhaustedAt[guid] and now - self.exhaustedAt[guid] < AGAIN then return end
	self.exhaustedAt[guid] = now
	mark = markOf(guid) or mark
	local waiting = take(self.waitingLocks, mark)
	if waiting then
		self:CancelScheduledEvent(waiting.id)
	else
		table.insert(self.heardLocks, { mark = mark, at = now })
	end
	self:McLocked(mark, guid, timer.mcLocked)
end

function module:McLockedSync(mark)
	while self.heardLocks[1] and GetTime() - self.heardLocks[1].at > SAME do table.remove(self.heardLocks, 1) end
	if take(self.heardLocks, mark) then return end
	self.lockCount = self.lockCount + 1
	local id = "RazuviousLock" .. self.lockCount
	table.insert(self.waitingLocks, { mark = mark, id = id })
	self:ScheduleEvent(id, self.McLockedAlone, LATE, self, id, mark)
end
function module:McLockedAlone(id, mark)
	for i = table.getn(self.waitingLocks), 1, -1 do
		if self.waitingLocks[i].id == id then table.remove(self.waitingLocks, i) end
	end
	self:McLocked(mark, nil, timer.mcLocked - LATE)
end

function module:McLocked(mark, guid, seconds)
	local name = self:LockName(mark)
	self.locks[name] = { guid = guid, ends = GetTime() + seconds }
	if self.db.profile.mc then
		local text = L["mcLocked_bar"] .. name
		self:MobText(text, guid)
		self:Ability("mc"):Bar(text, seconds, icon.mcLocked, true, color.mcLocked)
		self:Ability("mc", name):Countdown(text, seconds)
	end
	self:ScheduleEvent("RazuviousReady" .. name, self.UnderstudyReady, seconds - timer.ready, self, name, guid)
end

function module:UnderstudyReady(name, guid)
	if not self.db.profile.ready then return end
	if guid and SUPERWOW_VERSION and UnitExists(guid) and UnitIsDead(guid) then return end
	local mark = markOf(guid) -- (it may have been put or changed since)
	local text = string.format(L["msg_ready"], mark and self:LockName(mark) or name)
	self:MobText(text, guid)
	self:Ability("ready", nil, "mindcontrol"):Message(text, "Positive")
end

function module:UnitDied(guid)
	guid = normalGuid(guid)
	for name, lock in pairs(self.locks) do
		if guid and lock.guid == guid then
			self.locks[name] = nil
			self:RemoveBar(L["mcLocked_bar"] .. name)
			self:CancelScheduledEvent("RazuviousReady" .. name)
			return
		end
	end
end

------------------------------
--   Taunt on Razuvious     --
------------------------------
local HIT = 0.2 -- the events of one cast come within this
local PLAYER_TAUNT = 4 -- a line still true after this is not about the 3 s of a player's taunt

function module:UNIT_CASTEVENT(caster, target, action, id)
	if action ~= "CAST" then return end
	if id == spell.exhaustion then
		self:SeesExhaustion(caster)
	elseif id == spell.taunt and isBoss(target) then
		-- a cast that fails comes here too
		self:ScheduleEvent("RazuviousTaunt" .. caster, self.TauntCast, HIT, self, normalGuid(caster), normalGuid(target))
	end
end
function module:AuraCast(id, caster, target)
	if id == spell.exhaustion then
		self:SeesExhaustion(caster) -- (it is on itself)
	elseif id == spell.taunt and isBoss(target) then
		self:SeesTaunt(normalGuid(caster))
	end
end
function module:AuraAdded(guid, slot, id)
	if id == spell.exhaustion then
		self:SeesExhaustion(guid)
	elseif id == spell.taunt and isBoss(guid) then
		self:SeesTaunt()
	end
end
function module:SpellMissed(caster, target, id)
	if id == spell.taunt then self.tauntMissed = { at = GetTime(), caster = normalGuid(caster) } end
end

function module:TauntCast(caster, boss)
	local missed = self.tauntMissed
	if missed and GetTime() - missed.at < 2 * HIT and (not missed.caster or missed.caster == caster) then return end
	if BigWigs:HasAura(boss, spell.taunt) == false then return end
	self:SeesTaunt(caster)
end

function module:SeesTaunt(caster)
	self:Sync(syncName.taunt .. " " .. (caster or "0"))
end

-- the lines of the chat: a failure; and without any of the events above, the taunt itself. A warrior's has the
-- same words: only one that does not fade in 3 s is that of an Understudy.
function module:TauntLine(msg)
	if string.find(msg, L["trigger_tauntFail"], 1, true) then
		self.tauntMissed = { at = GetTime() }
	elseif string.find(msg, L["trigger_taunt"], 1, true) then
		self.tauntCount = self.tauntCount + 1
		local id = "RazuviousTauntLine" .. self.tauntCount
		table.insert(self.tauntLines, id)
		self:ScheduleEvent(id, self.TauntStays, PLAYER_TAUNT, self, id, GetTime())
	elseif string.find(msg, L["trigger_tauntFade"], 1, true) then
		local id = table.remove(self.tauntLines)
		if id then self:CancelScheduledEvent(id) end
	end
end
function module:TauntStays(id, at)
	for i = table.getn(self.tauntLines), 1, -1 do
		if self.tauntLines[i] == id then table.remove(self.tauntLines, i) end
	end
	-- (told meanwhile by someone who sees more)
	if self.tauntedAt and self.tauntedAt > at - 1 or not self.db.profile.taunt then return end
	self:Taunt(PLAYER_TAUNT)
end

-- no alert at its end: that of the Shield Wall, used with it, already calls for the next one
function module:Taunt(elapsed)
	self.tauntedAt = GetTime() - (elapsed or 0)
	local seconds = timer.taunt - (elapsed or 0)
	self:Ability("taunt"):Bar(L["bar_taunt"], seconds, icon.taunt, true, color.taunt)
	self:Ability("taunt"):Countdown(L["bar_taunt"], seconds)
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	mcIcon = keep("mcIcon", mcIcon)
end)
module.raidMarks = { locks = "time:ends text", exhaustedAt = "time", heardLocks = "time:at", tauntMissed = "time:at", tauntedAt = "time", tauntLines = "mine", RazuviousTauntLine = "mine", RazuviousReady = "text" }
