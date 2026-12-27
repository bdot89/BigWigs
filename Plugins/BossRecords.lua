--[[
by LYQ(Virose / MOUZU)
https://github.com/MOUZU/BigWigs

This is a small plugin which is inspired by later Bossmod versions which included a module to record
the time in bossfights and displays the time after kill and also a small comparison to your fastest kill.

DB format:
self.db.profile[bossName] = {
numBosskills,
fastestKill,
lastKill,
}

The wipes are apart, so that an older version of the addon still reads the kills:
self.db.profile.attempts[bossName] = {
wipes,             attempts lost after SHORTEST seconds or more
best, bestTime,    the best one: health the boss had left (%), then how long it lasted
last, lastTime,    the last one
}

Health left: the module's own boss, seen on the targets of the raid. Some fights have several:
	module.recordMobs = { "A", "B" }	these mobs count (default: the boss of the module or,
										when it is none of enabletrigger, all of enabletrigger)
	module.sharedHealth = true			they share one health bar (Twin Emperors)
The health left is then the average of them all, 0% for a dead one and 100% for one not met yet.
At the same health the longest attempt is the best one: a wipe in a phase where the boss is
not hurt (Razorgore's eggs, Nefarian's drakonids) is told by its time.
--]]

------------------------------
--      Are you local?      --
------------------------------
local c = {
	name = "",
	startTime = 0,
	lastKill = 0,
}
-- shorter: a reset, not an attempt
local SHORTEST = 30
local prefix = "|cf75DE52f[BigWigs]|r - ";

----------------------------
--      Localization      --
----------------------------
local L = AceLibrary("AceLocale-2.2"):new("BigWigsBossRecords")
L:RegisterTranslations("enUS", function()
	return {
		BossRecords = "Boss Records",
		Enable = "Enable",
		BOSS_ENGAGED = "%s engaged. Good luck and have fun! :)",
		BOSS_DOWN = "%s down after %s!",
		BOSS_DOWN_L = "%s down after %s! Your last kill took %s and your fastest kill took %s. You have %d total victories.",
		BOSS_DOWN_NR = "%s down after %s! This is a new record! (Old record was %s). You have %d total victories.",
		WIPE = "Wipe on %s after %s, %s health left. Pull %d, %d wipes.",
		WIPE_FIRST = "Wipe on %s after %s, %s health left. Pull %d.",
		WIPE_BEST = "New best attempt! (Before: %s health left after %s.)",
		WIPE_OLD_BEST = "Your best attempt: %s health left after %s.",
		["Statistics"] = true,
		["No pull recorded yet."] = true,
		["Pulls: %d     Kills: %d     Wipes: %d"] = true,
		["Fastest kill: %s     Last kill: %s"] = true,
		["Best attempt: %s health left after %s"] = true,
		["Last wipe: %s health left after %s"] = true,
	}
end)

L:RegisterTranslations("zhCN", function()
	return {
		WIPE = "%s 团灭，用时 %s，首领剩余生命 %s。第 %d 次开怪，团灭 %d 次。",
		WIPE_FIRST = "%s 团灭，用时 %s，首领剩余生命 %s。第 %d 次开怪。",
		WIPE_BEST = "新的最佳尝试！（之前：剩余生命 %s，用时 %s。）",
		WIPE_OLD_BEST = "你的最佳尝试：剩余生命 %s，用时 %s。",
		["Statistics"] = "统计",
		["No pull recorded yet."] = "尚无开怪记录。",
		["Pulls: %d     Kills: %d     Wipes: %d"] = "开怪：%d     击杀：%d     团灭：%d",
		["Fastest kill: %s     Last kill: %s"] = "最快击杀：%s     上次击杀：%s",
		["Best attempt: %s health left after %s"] = "最佳尝试：剩余生命 %s，用时 %s",
		["Last wipe: %s health left after %s"] = "上次团灭：剩余生命 %s，用时 %s",
	}
end)

L:RegisterTranslations("esES", function()
	return {
		BossRecords = "Boss Records",
		Enable = "Enable",
		BOSS_ENGAGED = "Entrando en combate con %s. ¡Buena suerte!",
		BOSS_DOWN = "¡%s matado después de %s!",
		BOSS_DOWN_L = "¡%s matado después de %s! La última vez estuvo %s y tu muerte más rápida estuvo %s. Lo has matado %d veces.",
		BOSS_DOWN_NR = "%s matado después de %s! Es un nuevo récord! (El récord pasado estuvo %s). Lo has matado %d veces.",
		WIPE = "Derrota contra %s después de %s, %s de vida restante. Intento %d, %d derrotas.",
		WIPE_FIRST = "Derrota contra %s después de %s, %s de vida restante. Intento %d.",
		WIPE_BEST = "¡Nuevo mejor intento! (Antes: %s de vida restante después de %s.)",
		WIPE_OLD_BEST = "Tu mejor intento: %s de vida restante después de %s.",
		["Statistics"] = "Estadísticas",
		["No pull recorded yet."] = "Ningún intento registrado.",
		["Pulls: %d     Kills: %d     Wipes: %d"] = "Intentos: %d     Victorias: %d     Derrotas: %d",
		["Fastest kill: %s     Last kill: %s"] = "Victoria más rápida: %s     Última victoria: %s",
		["Best attempt: %s health left after %s"] = "Mejor intento: %s de vida restante después de %s",
		["Last wipe: %s health left after %s"] = "Última derrota: %s de vida restante después de %s",
	}
end)
----------------------------------
--      Module Declaration      --
----------------------------------

BigWigsBossRecords = BigWigs:NewModule(L["BossRecords"], "AceConsole-2.0")
BigWigsBossRecords.revision = 20003
BigWigsBossRecords.defaultDB = {
	enable = true,
}
BigWigsBossRecords.consoleCmd = "bossrecords"
BigWigsBossRecords.consoleOptions = {
	type = "group",
	name = L["BossRecords"],
	desc = L["BossRecords"],
	args = {
		enable = {
			type = "toggle",
			name = L["Enable"],
			desc = L["Enable"],
			order = 1,
			get = function()
				return BigWigsBossRecords.db.profile.enable
			end,
			set = function(v)
				BigWigsBossRecords.db.profile.enable = v
			end,
		},
	},
}

------------------------------
--      Initialization      --
------------------------------

function BigWigsBossRecords:OnEnable()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
end

------------------------------
--       Health left        --
------------------------------

-- The mobs whose health tells how far an attempt went, and their names on this client
local function followMobs(module)
	local own, trigger = module.translatedName, module.enabletrigger
	local mobs = module.recordMobs
	if not mobs then
		mobs = { own }
		if type(trigger) == "table" and trigger[1] then
			local listed
			for _, name in ipairs(trigger) do
				if name == own then listed = true end
			end
			if not listed then mobs = trigger end
		end
	end
	c.mobs, c.names, c.health = mobs, {}, {}
	for i, mob in ipairs(mobs) do
		c.health[i] = 100
		for _, name in ipairs(BigWigs:MobNames(mob)) do c.names[name] = i end
	end
end

local function healthLeft()
	local sum, lowest, n = 0, 100, table.getn(c.health)
	for _, health in ipairs(c.health) do
		sum = sum + health
		lowest = math.min(lowest, health)
	end
	return c.module.sharedHealth and lowest or n > 0 and sum / n or 100
end

-- One look at the targets of the raid. A boss out of combat (it went home after a wipe, with
-- all its health back) tells nothing.
local seen = {}
local function look(unit)
	local name = UnitName(unit)
	local i = name and c.names[name]
	if not i then return end
	local health
	if UnitIsDead(unit) then
		-- (one of several mobs of that name: the others go on)
		if c.module.multipleMobs then return end
		health = 0
	elseif UnitAffectingCombat(unit) then
		local max = UnitHealthMax(unit) or 0
		if max <= 0 then return end
		health = UnitHealth(unit) / max * 100
		c.lastFight = GetTime()
	else
		return
	end
	if not seen[i] or health > seen[i] then seen[i] = health end
end

function BigWigsBossRecords:Follow()
	if not c.module then
		self:CancelScheduledEvent("BigWigsBossRecordsFollow")
		return
	end
	for i in pairs(seen) do seen[i] = nil end
	look("target")
	for i = 1, GetNumRaidMembers() do look("raid" .. i .. "target") end
	for i, health in pairs(seen) do c.health[i] = health end
	-- a phase without the boss: the player's own combat, as long as it does not stop
	local now = GetTime()
	if UnitAffectingCombat("player") and now - (c.lastFight or c.pullTime) < 5 then c.lastFight = now end
	-- the module was reset or stopped in the middle of the fight: the attempt ends with it
	if not c.module.engaged and not BigWigs:IsRaidFighting() then self:Wipe(c.module) end
end

function BigWigsBossRecords:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	if not c.module or c.module.multipleMobs then return end
	for i, mob in ipairs(c.mobs) do
		if BigWigs:IsMobDeath(msg, mob) then c.health[i] = 0 end
	end
end

------------------------------
--      Event Handlers      --
------------------------------

function BigWigsBossRecords:StartBossfight(module)
	-- checking if module is actually a bossmod
	if module and module.bossSync and not module.trashMod then
		c.name = module:ToString()
		c.startTime = GetTime()
		-- (a module reset in the middle of the fight starts again: still the same attempt)
		if c.module ~= module or c.lastFight and GetTime() - c.lastFight > 5 then
			c.module, c.pullTime, c.lastFight = module, GetTime(), nil
			followMobs(module)
		end
		self:ScheduleRepeatingEvent("BigWigsBossRecordsFollow", self.Follow, 1, self)
		if self.db.profile.enable then
			DEFAULT_CHAT_FRAME:AddMessage(prefix .. string.format(L["BOSS_ENGAGED"], c.name))
		end
	end
end

-- the fight being followed, and the same one after a /reload (Reload.lua): it goes on
local FIGHT = { "name", "startTime", "pullTime", "lastFight" }
function BigWigsBossRecords:GetFight(module)
	if c.name ~= module:ToString() or not c.startTime then return nil end
	local out = { health = {}, followed = c.module == module }
	for _, key in ipairs(FIGHT) do out[key] = c[key] end
	for i, health in ipairs(c.health or {}) do out.health[i] = health end
	return out
end
function BigWigsBossRecords:SetFight(module, saved)
	if type(saved) ~= "table" then return end
	for _, key in ipairs(FIGHT) do c[key] = saved[key] end
	if not saved.followed then return end
	c.module = module
	followMobs(module)
	for i in ipairs(c.health) do c.health[i] = saved.health[i] or 100 end
	self:ScheduleRepeatingEvent("BigWigsBossRecordsFollow", self.Follow, 1, self)
end

function BigWigsBossRecords:EndBossfight(module)
	if c.module == module then c.module = nil end
	if c.name == module:ToString() then
		local timeSpent = GetTime() - c.startTime
		c.lastKill = GetTime()

		if self.db.profile[c.name] then
			if self.db.profile[c.name][2] > timeSpent then
				-- It's a new record!
				if self.db.profile.enable then
					DEFAULT_CHAT_FRAME:AddMessage(prefix .. string.format(L["BOSS_DOWN_NR"], c.name, self:FormatTime(timeSpent), self:FormatTime(self.db.profile[c.name][2]), self.db.profile[c.name][1] + 1))
				end
				self.db.profile[c.name][1] = self.db.profile[c.name][1] + 1;
				self.db.profile[c.name][2] = timeSpent
				self.db.profile[c.name][3] = timeSpent
			else
				-- We found data but it's not a new record
				if self.db.profile.enable then
					DEFAULT_CHAT_FRAME:AddMessage(prefix .. string.format(L["BOSS_DOWN_L"], c.name, self:FormatTime(timeSpent), self:FormatTime(self.db.profile[c.name][3]), self:FormatTime(self.db.profile[c.name][2]), self.db.profile[c.name][1] + 1))
				end
				self.db.profile[c.name][1] = self.db.profile[c.name][1] + 1;
				self.db.profile[c.name][3] = timeSpent
			end
		else
			-- It's our first kill
			if self.db.profile.enable then
				DEFAULT_CHAT_FRAME:AddMessage(prefix .. string.format(L["BOSS_DOWN"], c.name, self:FormatTime(timeSpent)))
			end
			self.db.profile[c.name] = { 1, timeSpent, timeSpent }
		end
	end
end

-- The raid lost: called when the module is reset, once nobody fights or lives any more
function BigWigsBossRecords:Wipe(module)
	if c.module ~= module then return end
	local health = healthLeft()
	if health > 0 then health = math.max(.1, math.floor(health * 10 + .5) / 10) end
	local time = c.lastFight and c.lastFight - c.pullTime or 0
	c.module = nil
	-- 0%: the boss died without its module knowing, not a wipe
	if time < SHORTEST or health <= 0 then return end

	local name = module:ToString()
	local profile = self.db.profile
	if type(profile.attempts) ~= "table" then profile.attempts = {} end
	local a = profile.attempts[name]
	if not a then
		a = { wipes = 0 }
		profile.attempts[name] = a
	end
	local best, bestTime = a.best, a.bestTime or 0
	a.wipes = (a.wipes or 0) + 1
	a.last, a.lastTime = health, time
	local better = not best or health < best or health == best and time > bestTime
	if better then a.best, a.bestTime = health, time end

	if profile.enable then
		local pulls = self:GetStatistics(module)
		local text = string.format(a.wipes > 1 and L["WIPE"] or L["WIPE_FIRST"], name, self:FormatTime(time), self:FormatHealth(health), pulls, a.wipes)
		if best then
			text = text .. " " .. string.format(better and L["WIPE_BEST"] or L["WIPE_OLD_BEST"], self:FormatHealth(best), self:FormatTime(bestTime))
		end
		DEFAULT_CHAT_FRAME:AddMessage(prefix .. text)
	end
end

-- pulls, kills, wipes, the kills' { number, fastest, last }, the wipes' table (see on top)
function BigWigsBossRecords:GetStatistics(module)
	local profile, name = self.db.profile, module:ToString()
	local kills = type(profile[name]) == "table" and profile[name] or nil
	local attempts = type(profile.attempts) == "table" and profile.attempts[name] or nil
	local killed, wipes = kills and kills[1] or 0, attempts and attempts.wipes or 0
	return killed + wipes, killed, wipes, kills, attempts
end

-- The title and the lines of a boss in the options window; nil when it is not a boss
function BigWigsBossRecords:GetLines(module)
	if not module or not module.bossSync or module.trashMod then return end
	local pulls, killed, wipes, kills, attempts = self:GetStatistics(module)
	if pulls == 0 then return L["Statistics"], { L["No pull recorded yet."] } end
	local lines = { string.format(L["Pulls: %d     Kills: %d     Wipes: %d"], pulls, killed, wipes) }
	if killed > 0 then
		table.insert(lines, string.format(L["Fastest kill: %s     Last kill: %s"], self:FormatTime(kills[2]) or "?", self:FormatTime(kills[3]) or "?"))
	end
	if wipes > 0 then
		table.insert(lines, string.format(L["Best attempt: %s health left after %s"], self:FormatHealth(attempts.best), self:FormatTime(attempts.bestTime) or "?"))
		table.insert(lines, string.format(L["Last wipe: %s health left after %s"], self:FormatHealth(attempts.last), self:FormatTime(attempts.lastTime) or "?"))
	end
	return L["Statistics"], lines
end

-- (0.3% left is not 0%)
function BigWigsBossRecords:FormatHealth(health)
	return math.ceil(tonumber(health) or 100) .. "%"
end

function BigWigsBossRecords:FormatTime(time)
	if type(time) ~= "number" then
		return
	end
	--[[
	input:  time in seconds
	output: time formated as string (eg. '2min 14s')
	--]]
	time = math.floor(time)

	if time < 60 then
		return tostring(time) .. "s";
	else
		local minutes = 0
		local seconds = 0
		while (time >= 60) do
			time = time - 60;
			minutes = minutes + 1;
		end
		if time > 0 then
			seconds = time
		end
		return tostring(minutes) .. "min " .. tostring(seconds) .. "s";
	end
end
