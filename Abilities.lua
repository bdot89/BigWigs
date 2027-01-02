assert(BigWigs, "BigWigs not found!")

-- What the player wants of each ability of a boss (issue #209), beyond its yes/no option.
--
-- A module names the ability an alert is about, by the key of its option (toggleoptions):
--   self:Ability("curse"):Bar(L["bar_curseCd"], timer.curseCd, icon.curse, true, color.curse)
--   self:Ability("bomb", player):Message(...)         -- it is about this player
--   self:Ability("magicreflect+physicalreflect"):Bar(...) -- about either: shown while one of the
--                                                     -- two that are on wants it
-- The same methods with the same arguments as the module's own. An alert not named this way is
-- never touched. An alert under several options that must all be on is named after the one it
-- tells about. The option itself is still checked by the module: nothing here turns it on or off.
--
-- An alert that calls for an answer (interrupt, dispel, taunt: the needs of Roles.lua) is only for
-- those who can give it (issue #212):
--   self:Ability("heal", nil, "interrupt"):Message(...)   -- the third argument: the need. For the
--      others no message, no sound, no big icon, no countdown; the bar stays, and so does what the
--      raid is told (Plugins/RaidWarn.lua). It is always shown to who it is on (the player given).
--   self:AbilityFor("curse", player, "curse"):Message(...)  -- the same, but who it is on is told only
--      if they can answer it. The need may also be the module's own answer, true or false: a class
--      (casters, for a spell reflection)
-- An alert that asks for something to be done right now can name it (issue #208):
--   self:Ability("bomb", player):Say("runaway"):Sound("RunAway")
-- "runaway", "move", "interrupt", "dispel", "stopattacking" or "taunt". Only for who turned the
-- spoken words on (Sounds plugin, off by default): the word is then heard in the place of the sound
-- of the alert, once even when the alert plays two. Without it, nothing changes.
--   "runaway", "move", "stopattacking": for who has to do it. Not said when the alert is about
--      someone else.
--   "interrupt", "dispel", "taunt": the alert needs a need (for:..., above), and the word is for who
--      can answer it now. "taunt" is not for who it is on.
-- A sound the player chose for the ability (or "no sound") comes first.
--
-- The raid leader sees and hears all of them, to call them out to the others. Not the big icon,
-- which means "it is up to you": only for what they can answer themselves.
--
--   module.abilities = { bomb = "bar message sound sign countdown me", curse = "bar message for:curse" }
-- what the options window offers for each: only what the module really shows. "me": the module
-- knows who it is on (it gives the player to self:Ability). "for:interrupt": the need of some of its
-- alerts; "for:interrupt+magic": either.
--   module.countdownOn = { counterspell = true }      -- its countdown is on unless turned off
--   module.everyoneOn = { frostbolt = true }          -- shown even to who can't answer, unless
--                                                     -- turned off (an option they turned on themselves)
--   module.leaderOn = { frostbolt = true }            -- its option is off by default because of the class
--                                                     -- (defaultDB): on for the raid leader. The module asks
--                                                     -- self:IsOn("frostbolt"), not self.db.profile.frostbolt
--
-- The settings are on this client only, beside the options, in the profile of the module:
--   db.profile.abilitySettings[key] = { bar = false, message = false, sound = false or "Alarm",
--                                 sign = false, color = "red", countdown = true, me = true, everyone = true }
-- Only what differs from the default is written: no entry, no change. Syncs, raid marks, /say
-- and the raid warnings sent to the others (Plugins/RaidWarn.lua) never depend on them.

------------------------------
--        The option        --
------------------------------
-- The raid leader calls out the alerts of the others: an option that is off by default only because of
-- the class is on for them (module.leaderOn), as long as they lead, unless they turned it off.
-- Nothing is saved for that. But a value like the default is not saved either (AceDB), so an option
-- turned off by hand would look the same as one never touched: that is kept apart, in
--   db.profile.offByHand[key] = true
-- each time the player turns one of them off, leading or not.
function BigWigs.modulePrototype:IsOn(key)
	local profile = self.db.profile
	return profile[key] or self:IsOnToLead(key) or false
end

-- on only because the player leads the raid
function BigWigs.modulePrototype:IsOnToLead(key)
	local profile = self.db.profile
	-- (off for a class that has it on: turned off by hand)
	return self.leaderOn and self.leaderOn[key] and not profile[key] and not self.defaultDB[key]
		and not (profile.offByHand and profile.offByHand[key]) and BigWigs:LeadsRaid() or false
end

-- the player sets an option (its box, the menu, the command)
function BigWigs.modulePrototype:SetOption(key, value)
	local profile = self.db.profile
	if self.leaderOn and self.leaderOn[key] then
		local off = profile.offByHand
		if not value then
			if not off then
				off = {}
				profile.offByHand = off
			end
			off[key] = true
		elseif off then
			off[key] = nil
			if not next(off) then profile.offByHand = nil end
		end
		-- turned on again by the leader: as before, not saved, or it would stay on when they lead no more
		if value and self:IsOnToLead(key) then return end
	end
	profile[key] = value
	-- (optional: what the module has to take off or show at once)
	if self.OnOptionSet then self:OnOptionSet(key) end
end

------------------------------
--        The choice        --
------------------------------

-- the one place that decides about an alert. nil: nothing chosen, as the module says; false: not
-- wanted; else the player's choice.
local KEPT = { bar = true, color = true } -- "only when it is on me" and "for:" keep the bar
local function settingOf(ability, key, kind)
	local all = ability.module.db.profile.abilitySettings
	local set = all and all[key]
	if set and set.me and ability.me == false and not KEPT[kind] then return false end
	local v = set and set[kind]
	local need = ability.need
	-- (the big icon is for who is to act: not for an option on only to lead)
	if kind == "sign" and need == nil and ability.module:IsOnToLead(key) then return false end
	if need == nil or v == false or KEPT[kind] or ability.me and not ability.own
		or kind == "countdown" and v -- (a countdown asked for is another choice of the player's)
		or need and ability.module:IsFor(key, need) then
		return v
	end
	-- not for this player, but for the raid leader to call out (unless they unchecked "everyone")
	if kind ~= "sign" and not (set and set.everyone == false) and BigWigs:LeadsRaid() then return v end
	return false
end

function BigWigs:AbilitySetting(ability, kind)
	local keys = ability.keys
	if not keys then return settingOf(ability, ability.key, kind) end
	local choice, asked
	for i = 1, table.getn(keys) do
		if ability.module:IsOn(keys[i]) then
			local v = settingOf(ability, keys[i], kind)
			if v then return v end
			if v == nil then return nil end
			asked, choice = true, false
		end
	end
	if asked then return choice end
	return nil
end

-- The sound to play for `sound`, false for none. A chosen sound stands for all those of the
-- ability: an alert often plays two at once (its message's and its own), it is heard once.
local SAME_ALERT = .2
function BigWigs:AbilitySound(ability, sound)
	if sound == false then return false end
	local choice = self:AbilitySetting(ability, "sound")
	if choice == nil then
		if ability.word then return self:SpokenWord(ability, sound) end
		return sound
	end
	if not choice then return false end
	local now, base = GetTime(), ability.base
	if base.playedAt and now >= base.playedAt and now - base.playedAt < SAME_ALERT then return false end
	base.playedAt = now
	return choice
end

------------------------------
--     The spoken words     --
------------------------------

local WORDS = {
	runaway = "SayRunAway", move = "SayMove", stopattacking = "SayStopAttacking",
	interrupt = "SayInterrupt", dispel = "SayDispel", taunt = "SayTaunt",
}
-- (the others are done by who the alert is about)
local ANSWERS = { interrupt = true, dispel = true, taunt = true }
-- the same word asked for again this soon is the same order: it is heard once
local SAME_WORD = 1
local saidAt = {}

-- The sound of an alert that names a word: the word, or the usual `sound` when it is not for this
-- player or the words are off; false when it has just been said.
function BigWigs:SpokenWord(ability, sound)
	local word = ability.word
	local plugin = BigWigsSound
	if not plugin or not plugin.db.profile.words or plugin.db.profile.defaultonly then return sound end
	if ANSWERS[word] then
		-- (asked whatever "Only the alerts I can answer" says: a word is an order)
		local need = ability.wordNeed or ability.need
		if not need or not self:CanAnswer(need) then return sound end
		if word == "taunt" and ability.me then return sound end
	elseif ability.me == false then
		return sound
	end
	local now = GetTime()
	if saidAt[word] and now >= saidAt[word] and now - saidAt[word] < SAME_WORD then return false end
	saidAt[word] = now
	return WORDS[word]
end

------------------------------
--       The settings       --
------------------------------

-- does the options window offer this for the ability?
function BigWigs:HasAbilitySetting(module, key, field)
	local offered = module.abilities and module.abilities[key]
	if not offered then return false end
	if field == "everyone" then return self:AbilityNeed(module, key) and true or false end
	if field == "color" then return self:HasAbilitySetting(module, key, "bar") or self:HasAbilitySetting(module, key, "message") end
	return string.find(" " .. offered .. " ", " " .. field .. " ", 1, true) and true or false
end

-- what its alerts call for ("interrupt", "interrupt+magic"), nil: nothing
function BigWigs:AbilityNeed(module, key)
	local _, _, need = string.find(module.abilities and module.abilities[key] or "", "for:(%S+)")
	return need
end

local function defaultOf(module, key, field)
	-- (they turned it on themselves: not when it is on only to lead)
	if field == "everyone" then return module.everyoneOn and module.everyoneOn[key] and not module:IsOnToLead(key) or false end
	if field == "countdown" then return module.countdownOn and module.countdownOn[key] or false end
	if field == "me" then return false end
	if field == "color" then return nil end
	return true
end

-- bar, message, sign, countdown, me, everyone: true or false; sound: true (as the module says), false or a
-- name; color: nil (as the module says) or a name
function BigWigs:GetAbilitySetting(module, key, field)
	local set = module.db.profile.abilitySettings and module.db.profile.abilitySettings[key]
	local v = set and set[field]
	if v == nil then return defaultOf(module, key, field) end
	return v
end

-- Can this player answer it, or did they ask for all of these alerts? (Roles.lua; an alert goes by
-- self:Ability or self:AbilityFor, which know about the raid leader)
function BigWigs.modulePrototype:IsFor(key, need)
	return BigWigs:GetAbilitySetting(self, key, "everyone") or BigWigs:IsAlertFor(need)
end

function BigWigs:SetAbilitySetting(module, key, field, value)
	local profile = module.db.profile
	if value == defaultOf(module, key, field) then value = nil end
	local all = profile.abilitySettings
	if value == nil and not (all and all[key]) then return end
	if not all then
		all = {}
		profile.abilitySettings = all
	end
	all[key] = all[key] or {}
	all[key][field] = value
	if not next(all[key]) then all[key] = nil end
	if not next(all) then profile.abilitySettings = nil end
end

function BigWigs:IsAbilityChanged(module, key)
	local all = module.db.profile.abilitySettings
	return all and all[key] and true or false
end

-- key: one ability, nil: all those of the module
function BigWigs:ResetAbility(module, key)
	local all = module.db.profile.abilitySettings
	if not all then return end
	if key then all[key] = nil end
	if not key or not next(all) then module.db.profile.abilitySettings = nil end
end

------------------------------
--    The named alerts      --
------------------------------

local Ability = {}
local meta = { __index = Ability }

local function create(module, key, need, base, own)
	local keys
	if string.find(key, "+", 1, true) then
		keys = {}
		for k in string.gfind(key, "[^+]+") do table.insert(keys, k) end
	end
	local a = setmetatable({ module = module, key = key, keys = keys, need = need, own = own }, meta)
	a.base = base or a
	a.mine = setmetatable({ module = module, key = key, keys = keys, need = need, own = own, base = a.base, me = true }, meta)
	a.others = setmetatable({ module = module, key = key, keys = keys, need = need, own = own, base = a.base, me = false }, meta)
	return a
end

-- (made once per ability: an alert creates nothing). player: the name of who it is on; not known:
-- never held back by "only when it is on me" (which holds back the message, the sounds, the big
-- icon and the countdown of someone else's; its bar stays). need: what it calls for, see the top.
function BigWigs.modulePrototype:Ability(key, player, need)
	local known = self.knownAbilities
	if not known then
		known = {}
		self.knownAbilities = known
	end
	local a = known[key]
	if not a then
		a = create(self, key)
		known[key] = a
	end
	if need then
		a.needs = a.needs or {}
		if not a.needs[need] then a.needs[need] = create(self, key, need, a) end
		a = a.needs[need]
	end
	if not player then return a end
	return player == UnitName("player") and a.mine or a.others
end
function BigWigs.modulePrototype:AbilityFor(key, player, need)
	local a = self:Ability(key)
	if need ~= true then
		need = need or false
		a.owns = a.owns or {}
		if not a.owns[need] then a.owns[need] = create(self, key, need, a, true) end
		a = a.owns[need]
	end
	if not player then return a end
	return player == UnitName("player") and a.mine or a.others
end

-- the same ability, for an alert that asks for `word` to be done (see the top)
-- wordNeed: for an alert shown to everyone of which only some can do what the word says (it hides nothing)
function Ability:Say(word, wordNeed)
	local said = self.said
	if not said then
		said = {}
		self.said = said
	end
	local id = wordNeed and word .. " " .. wordNeed or word
	local a = said[id]
	if not a then
		a = setmetatable({ module = self.module, key = self.key, keys = self.keys, need = self.need, own = self.own,
			base = self.base, me = self.me, word = word, wordNeed = wordNeed }, meta)
		said[id] = a
	end
	return a
end

-- for an alert a module shows by its own means
function Ability:Wants(kind)
	local v = BigWigs:AbilitySetting(self, kind)
	if v == nil then return defaultOf(self.module, self.key, kind) ~= false end
	return v ~= false
end

function Ability:Message(text, priority, noRaidSay, sound, broadcastOnly)
	self.module:Message(text, priority, noRaidSay, sound, broadcastOnly, self)
end
function Ability:DelayedMessage(delay, text, priority, noRaidSay, sound, broadcastOnly)
	return self.module:DelayedMessage(delay, text, priority, noRaidSay, sound, broadcastOnly, self)
end
function Ability:MobCastMessage(text, priority, noRaidSay, sound, broadcastOnly)
	self.module:MobCastMessage(text, priority, noRaidSay, sound, broadcastOnly, self)
end
-- about the player themselves: large text in the place of the message (Core.lua, OnYou)
function Ability:OnYou(you, other, priority, noRaidSay, sound)
	self.module:OnYou(you, other, priority, noRaidSay, sound, self)
end
function Ability:UnderYou(you, other, priority, noRaidSay, sound)
	self.module:OnYou(you, other, priority, noRaidSay, sound, self, true)
end
-- does OnYou take the place of the messages? For a module that tells the same thing in another one too
function Ability:HasOnYou()
	return BigWigsOnYou and BigWigsOnYou:HasZone() and BigWigs:AbilitySetting(self, "message") ~= false or false
end
function Ability:Sound(sound)
	self.module:Sound(sound, self)
end
function Ability:DelayedSound(delay, sound, id)
	return self.module:DelayedSound(delay, sound, id, self)
end
function Ability:WarningSign(icon, duration, force, text)
	self.module:WarningSign(icon, duration, force, text, self)
end
function Ability:DelayedWarningSign(delay, icon, duration, id, force, text)
	self.module:DelayedWarningSign(delay, icon, duration, id, force, text, self)
end
function Ability:DebuffSign(aura, player, icon, duration, force, text)
	self.module:DebuffSign(aura, player, icon, duration, force, text, self)
end
-- "3, 2, 1" before the end of the bar `text`, in `time` seconds: beside the bars whose end is known
-- early: a number also said alone before (Core.lua)
function Ability:Countdown(text, time, early)
	self.module:Countdown(text, time, self, early)
end
function Ability:Bar(text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell)
	self.module:Bar(text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, self)
end
function Ability:DelayedBar(delay, text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell)
	return self.module:DelayedBar(delay, text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, self)
end
function Ability:IntervalBar(text, intervalMin, intervalMax, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	self.module:IntervalBar(text, intervalMin, intervalMax, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, self)
end
function Ability:DelayedIntervalBar(delay, text, intervalMin, intervalMax, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	return self.module:DelayedIntervalBar(delay, text, intervalMin, intervalMax, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, self)
end
function Ability:ClickBar(text, time, icon, target, spell, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize)
	self.module:ClickBar(text, time, icon, target, spell, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, self)
end
function Ability:DelayedClickBar(delay, text, time, icon, target, spell, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize)
	return self.module:DelayedClickBar(delay, text, time, icon, target, spell, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, self)
end
function Ability:DebuffBar(aura, player, text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell)
	self.module:DebuffBar(aura, player, text, time, icon, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, emphasize, target, spell, self)
end
function Ability:MonitorBar(barName, icon, guid, type, displayText, insertMark, emphasize, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	self.module:MonitorBar(barName, icon, guid, type, displayText, insertMark, emphasize, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, self)
end
function Ability:CounterBar(barName, max, icon, target, spell, emphasize, timeFormat, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	self.module:CounterBar(barName, max, icon, target, spell, emphasize, timeFormat, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, self)
end
-- a bar started by its event (a counter, a health bar): "BigWigs_StartCounterBar", text, max, texture, ...
function Ability:StartBar(event, text, max, texture, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	if BigWigs:AbilitySetting(self, "bar") == false then return end
	local color = BigWigs:AbilitySetting(self, "color")
	if color then otherColor, c1, c2 = true, color, nil end
	self.module:TriggerEvent(event, self.module, text, max, texture, otherColor, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10)
	self.module:NoteBarAbility(text, self)
end
