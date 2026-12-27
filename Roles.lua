assert(BigWigs, "BigWigs not found!")

-- Who the player is in the group, and what their spells can do (issue #212): the same questions
-- for every module, in the place of tests of the class.
--
--   BigWigs:PlayerRole()        "tank", "healer", "melee", "ranged" or nil (not known), and where it
--                               comes from: "setting", "group", "talents" or "unknown"
--   BigWigs:Can("interrupt")    true, false, or nil when there is no telling
--   self:Ability("heal", nil, "interrupt"):Message(...)   in a module: an alert for those who can
--                               interrupt, and for the raid leader (Abilities.lua)
--
-- The needs: interrupt, magic, curse, poison, disease (on a friend), purge (magic of an enemy),
-- tranq (an enraged enemy), mindcontrol (of a humanoid), taunt (who tanks). "interrupt+magic": either.
--
-- Hiding an alert from someone who needed it is worse than showing one too many: when in doubt
-- (no spell or talent to be read yet, a function missing, an error) the answer is yes.

local L = AceLibrary("AceLocale-2.2"):new("BigWigsRoles")

L:RegisterTranslations("enUS", function() return {
	["Your role"] = true,
	["Taunt alerts are for tanks, and some big ranges are only drawn for the players they matter to (Magmadar's fear for ranged and healers, Ragnaros' knockback for melee and tanks). Auto: the role set for the group with DucielPerf, else your class and the talent tree with the most points (a Feral druid counts as a tank in Bear Form, else melee). Set it by hand if that is wrong."] = true,
	["Now: %s."] = true,
	["Now: %s (set for the group)."] = true,
	["Now: %s (from your talents)."] = true,
	["Now: not known, every alert is shown."] = true,
	["Only the alerts I can answer"] = true,
	["Interrupt, dispel and taunt alerts: no message, no sound and no big icon when you can't do it (your spells, an interrupt on cooldown, your role). The bars stay. When in doubt the alert is shown. The raid leader sees and hears all of them, without the big icon. Off: every alert, for everyone. An ability can also be set on its own: Customize, in the options of its boss."] = true,
} end)

L:RegisterTranslations("zhCN", function() return {
	["Your role"] = "你的职责",
	["Taunt alerts are for tanks, and some big ranges are only drawn for the players they matter to (Magmadar's fear for ranged and healers, Ragnaros' knockback for melee and tanks). Auto: the role set for the group with DucielPerf, else your class and the talent tree with the most points (a Feral druid counts as a tank in Bear Form, else melee). Set it by hand if that is wrong."] = "嘲讽警报仅提供给坦克，某些大范围区域也只为相关玩家绘制（玛格曼达的恐惧：远程和治疗；拉格纳罗斯的击退：近战和坦克）。auto：使用 DucielPerf 为队伍设置的职责，否则根据你的职业和点数最多的天赋树判断（野性德鲁伊在熊形态下算作坦克，否则为近战）。如果判断有误，请手动设置。",
	["Now: %s."] = "当前：%s。",
	["Now: %s (set for the group)."] = "当前：%s（队伍设置）。",
	["Now: %s (from your talents)."] = "当前：%s（根据天赋）。",
	["Now: not known, every alert is shown."] = "当前：未知，显示所有警报。",
	["Only the alerts I can answer"] = "仅显示我能应对的警报",
	["Interrupt, dispel and taunt alerts: no message, no sound and no big icon when you can't do it (your spells, an interrupt on cooldown, your role). The bars stay. When in doubt the alert is shown. The raid leader sees and hears all of them, without the big icon. Off: every alert, for everyone. An ability can also be set on its own: Customize, in the options of its boss."] = "打断、驱散和嘲讽警报：当你无法应对时（法术、打断技能冷却中、职责）不显示信息、声音和大图标。计时条保留。无法确定时仍会显示。团队领袖会看到并听到所有这些警报，但不显示大图标。关闭：向所有人显示所有警报。也可以在首领选项的“自定义”中单独设置某个技能。",
} end)

------------------------------
--         The role         --
------------------------------

local ROLES = { tank = true, healer = true, melee = true, ranged = true }

-- 1. the player's own choice. Until 2.0.77 it was kept with the options of the areas: that value
-- is still used, until another one is chosen.
function BigWigs:GetRoleSetting()
	local role = self.db and self.db.profile.role
	if role == nil and BigWigsAreas and BigWigsAreas.db then role = BigWigsAreas.db.profile.role end
	return ROLES[role] and role or "auto"
end

function BigWigs:SetRoleSetting(role)
	self.db.profile.role = ROLES[role] and role or "auto"
end

-- 2. the roles set for the group with DucielPerf (DucielRoles, docs/group-roles.md there). Its
-- functions are looked for at each call: older versions don't have them, and the setting "roles"
-- of DucielPerf removes them. Returns the player's role, or nil and what the others' tell: someone
-- else is set as a tank (so this player isn't one), as a healer. Nobody has a role: they are not used
-- in this group, and tell nothing.
-- UnitGroupRolesAssigned alone may be another addon's, which knows no roles: its "NONE" is not
-- an answer.
local names = {}
local function someone(role)
	local ok, list = pcall(DP_GetRolePlayers, role, names)
	return ok and type(list) == "table" and list[1] ~= nil
end
local function has(role)
	local ok, set = pcall(DP_PlayerHasRole, UnitName("player"), role)
	return ok and (set == 1 or set == true)
end
local function groupRole()
	if GetNumRaidMembers() == 0 and GetNumPartyMembers() == 0 then return nil end
	if type(DP_PlayerHasRole) == "function" and type(DP_GetRolePlayers) == "function" then
		if has("tank") then return "tank" end
		if has("healer") then return "healer" end
		return nil, someone("tank"), someone("healer")
	end
	if type(UnitGroupRolesAssigned) == "function" then
		local ok, role = pcall(UnitGroupRolesAssigned, "player")
		if ok and role == "TANK" then return "tank" end
		if ok and role == "HEALER" then return "healer" end
	end
	return nil
end

-- 3. the class, and the talent tree with the most points (talent tabs in their 1.12 order)
local classRoles = { ROGUE = "melee", HUNTER = "ranged", MAGE = "ranged", WARLOCK = "ranged" }
local talentRoles = {
	WARRIOR = { "melee", "melee", "tank" },            -- Arms, Fury, Protection
	PALADIN = { "healer", "tank", "melee" },           -- Holy, Protection, Retribution
	PRIEST  = { "healer", "healer", "ranged" },        -- Discipline, Holy, Shadow
	SHAMAN  = { "ranged", "melee", "healer" },         -- Elemental, Enhancement, Restoration
	DRUID   = { "ranged", "melee", "healer" },         -- Balance, Feral (tank in Bear Form), Restoration
}
local guessedRole, guessedDamage, guessedAt = nil, nil, nil

-- the role (nil: the talents can't be read), and the one of this player as a damage dealer: the
-- tree of that kind with the most points
local function readTalents()
	local _, class = UnitClass("player")
	if classRoles[class] then return classRoles[class], classRoles[class] end
	local roles = talentRoles[class]
	if not roles then return nil end
	local best, bestPoints, damage, damagePoints = nil, 0, nil, -1
	for tab = 1, 3 do
		local ok, _, _, points = pcall(GetTalentTabInfo, tab)
		if not ok or type(points) ~= "number" then points = 0 end
		if points > bestPoints then best, bestPoints = tab, points end
		if (roles[tab] == "melee" or roles[tab] == "ranged") and points > damagePoints then damage, damagePoints = roles[tab], points end
	end
	local role = best and roles[best]
	if class == "DRUID" and best == 2 then
		local ok, form = pcall(GetShapeshiftForm)
		if ok and form == 1 then role = "tank" end -- Bear Form
	end
	return role, damage
end

local function talentRole()
	local now = GetTime()
	if not guessedRole or now < guessedAt or now - guessedAt > 10 then -- talents or form may change
		guessedRole, guessedDamage = readTalents()
		guessedAt = now
	end
	return guessedRole, guessedDamage
end

-- the third value: the roles of the group say that this player is no tank
function BigWigs:PlayerRole()
	local set = self:GetRoleSetting()
	if set ~= "auto" then return set, "setting", set ~= "tank" end
	local role, tanks, healers = groupRole()
	if role then return role, "group", role ~= "tank" end
	local guess, damage = talentRole()
	-- (without a role where both are used: a damage dealer. Only tanks are set: perhaps a healer.)
	if tanks and healers or tanks and guess == "tank" or healers and guess == "healer" then
		return damage, damage and "group" or "unknown", tanks
	end
	return guess, guess and "talents" or "unknown", tanks
end

BigWigs.cmdtable.args["role"] = {
	type = "text",
	name = L["Your role"],
	desc = L["Taunt alerts are for tanks, and some big ranges are only drawn for the players they matter to (Magmadar's fear for ranged and healers, Ragnaros' knockback for melee and tanks). Auto: the role set for the group with DucielPerf, else your class and the talent tree with the most points (a Feral druid counts as a tank in Bear Form, else melee). Set it by hand if that is wrong."],
	order = 9,
	validate = { "auto", "tank", "melee", "ranged", "healer" },
	get = function() return BigWigs:GetRoleSetting() end,
	set = function(v) BigWigs:SetRoleSetting(v) end,
	-- (added to the description by the options window)
	now = function()
		local role, source = BigWigs:PlayerRole()
		if not role then return L["Now: not known, every alert is shown."] end
		if source == "group" then return string.format(L["Now: %s (set for the group)."], role) end
		if source == "talents" then return string.format(L["Now: %s (from your talents)."], role) end
		return string.format(L["Now: %s."], role)
	end,
}
BigWigs.cmdtable.args["rolefilter"] = {
	type = "toggle",
	name = L["Only the alerts I can answer"],
	desc = L["Interrupt, dispel and taunt alerts: no message, no sound and no big icon when you can't do it (your spells, an interrupt on cooldown, your role). The bars stay. When in doubt the alert is shown. The raid leader sees and hears all of them, without the big icon. Off: every alert, for everyone. An ability can also be set on its own: Customize, in the options of its boss."],
	order = 10,
	get = function() return not BigWigs.db.profile.allalerts end,
	set = function(v) BigWigs.db.profile.allalerts = not v and true or nil end,
}

------------------------------
--        The spells        --
------------------------------
-- By class: what answers each need, as { English name, icon }. The icons are the same in every
-- language, and no other spell of the class has them. (From the client's Spell.dbc: every spell a
-- class can learn that interrupts, silences, dispels or taunts. A stun is not counted: bosses are
-- immune. Nor is Shield Slam, which removes magic one time out of two.)
local CLEANSE = { "Cleanse", "Spell_Holy_Renew" }
local PURIFY = { "Purify", "Spell_Holy_Purify" }
local DISPEL = { "Dispel Magic", "Spell_Holy_DispelMagic" }
local DEVOUR = { "Devour Magic", "Spell_Nature_Purge", pet = true }
local CURE_POISON = { "Cure Poison", "Spell_Nature_NullifyPoison" }
local SPELLS = {
	interrupt = {
		WARRIOR = { { "Pummel", "INV_Gauntlets_04" }, { "Shield Bash", "Ability_Warrior_ShieldBash" } },
		ROGUE = { { "Kick", "Ability_Kick" }, { "Deadly Throw" } }, -- (Shiv has the icon of Deadly Throw)
		MAGE = { { "Counterspell", "Spell_Frost_IceShock" } },
		SHAMAN = { { "Earth Shock", "Spell_Nature_EarthShock" } },
		PRIEST = { { "Silence", "Spell_Shadow_ImpPhaseShift" } },
		DRUID = { { "Feral Charge", "Ability_Hunter_Pet_Bear" } },
		WARLOCK = { { "Spell Lock", "Spell_Shadow_MindRot", pet = true } },
	},
	magic = { PRIEST = { DISPEL }, PALADIN = { CLEANSE }, WARLOCK = { DEVOUR } },
	curse = {
		MAGE = { { "Remove Lesser Curse", "Spell_Nature_RemoveCurse" } },
		DRUID = { { "Remove Curse", "Spell_Holy_RemoveCurse" } },
	},
	poison = {
		DRUID = { CURE_POISON, { "Abolish Poison", "Spell_Nature_NullifyPoison_02" } },
		PALADIN = { CLEANSE, PURIFY },
		SHAMAN = { CURE_POISON, { "Poison Cleansing Totem", "Spell_Nature_PoisonCleansingTotem" } },
	},
	disease = {
		PRIEST = { { "Cure Disease", "Spell_Holy_NullifyDisease" }, { "Abolish Disease", "Spell_Nature_NullifyDisease" } },
		PALADIN = { CLEANSE, PURIFY },
		SHAMAN = { { "Cure Disease", "Spell_Nature_RemoveDisease" }, { "Disease Cleansing Totem", "Spell_Nature_DiseaseCleansingTotem" } },
	},
	purge = { SHAMAN = { { "Purge", "Spell_Nature_Purge" } }, PRIEST = { DISPEL }, WARLOCK = { DEVOUR } },
	tranq = { HUNTER = { { "Tranquilizing Shot", "Spell_Nature_Drowsy" } } },
	mindcontrol = { PRIEST = { { "Mind Control", "Spell_Shadow_ShadowWordDominate" } } },
	taunt = {
		WARRIOR = { { "Taunt", "Spell_Nature_Reincarnation" } },
		DRUID = { { "Growl", "Ability_Physical_Taunt" } },
		PALADIN = { { "Hand of Reckoning", "Spell_Holy_Redemption" } },
		SHAMAN = { { "Earthshaker Slam", "earthshaker_slam_11" } },
	},
}
-- needs whose answer must be ready. (A dispel is always worth knowing about, the shots of the
-- hunters go in turns, and a taunt is told ahead of time.)
local READY = { interrupt = true }
-- "not ready": for longer than this. The global cooldown (1.5 s) is not one, and a spell almost
-- ready can still stop a cast.
local SOON = 2

-- The spellbook is read again only after it has changed, at the next question
local books = {
	player = { type = BOOKTYPE_SPELL or "spell", changed = true },
	pet = { type = BOOKTYPE_PET or "pet", changed = true },
}
local function readBook(book)
	local slots, icons, count = {}, {}, 0
	for slot = 1, 1024 do
		local name = GetSpellName(slot, book.type)
		if not name then break end
		local icon = GetSpellTexture(slot, book.type)
		-- (the last one stays: the highest rank)
		if name ~= "" then slots[name] = slot end
		if type(icon) == "string" then
			local _, _, file = string.find(string.lower(icon), "([^\\/]+)$")
			if file then icons[file] = slot end
		end
		count = count + 1
	end
	if count == 0 then return false end -- (not there yet: asked again next time)
	book.slots, book.icons, book.changed = slots, icons, false
	return true
end

-- its slot in the book, false when the player doesn't have it, nil when the book can't be read
local function slotOf(spell, book)
	if book.changed and not readBook(book) then return nil end
	local slot = book.slots[spell[1]] or spell[2] and book.icons[string.lower(spell[2])]
	return slot or false
end

local function isReady(slot, book)
	local ok, start, duration = pcall(GetSpellCooldown, slot, book.type)
	if not ok or type(start) ~= "number" or type(duration) ~= "number" or start == 0 then return true end
	local left = start + duration - GetTime()
	return left <= SOON or left > duration + 1 -- (that would be no cooldown)
end

function BigWigs:Can(need)
	local _, class = UnitClass("player")
	local spells = SPELLS[need]
	if not class or not spells then return nil end
	local answer = false
	for _, spell in ipairs(spells[class] or {}) do
		local book = spell.pet and books.pet or books.player
		if not spell.pet or UnitExists("pet") and not UnitIsDead("pet") then
			local slot = slotOf(spell, book)
			if slot == nil then
				answer = nil
			elseif slot and (not READY[need] or isReady(slot, book)) then
				return true
			end
		end
	end
	return answer
end

-- Who tanks: known when the player or the group said it. Else the talents, which don't tell who
-- of the melee with a taunt will be asked to tank: those are told too.
local function mayTank()
	local role, _, notTank = BigWigs:PlayerRole()
	if role == "tank" then return true end
	if notTank or role == "healer" or role == "ranged" then return false end
	return BigWigs:Can("taunt") ~= false
end

local wants = {} -- "interrupt+magic" -> { "interrupt", "magic" }
local function answers(needs)
	local list = wants[needs]
	if not list then
		list = {}
		for need in string.gfind(needs, "[^+]+") do table.insert(list, need) end
		wants[needs] = list
	end
	for i = 1, table.getn(list) do
		if list[i] == "taunt" then
			if mayTank() then return true end
		elseif BigWigs:Can(list[i]) ~= false then
			return true
		end
	end
	return false
end

-- Is an alert that calls for this answer for this player? (what each ability was set to is looked
-- at before: Abilities.lua)
function BigWigs:CanAnswer(needs)
	local ok, yes = pcall(answers, needs)
	return not ok or yes
end
function BigWigs:IsAlertFor(needs)
	return self.db.profile.allalerts and true or self:CanAnswer(needs)
end

-- The raid leader calls out the alerts of the others: none is hidden from them (asked for at each
-- alert: it may change in the middle of a raid). Not the assistants.
function BigWigs:LeadsRaid()
	return GetNumRaidMembers() > 0 and IsRaidLeader() and true or false
end

local watch = CreateFrame("Frame")
for _, event in ipairs({ "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB", "PLAYER_ENTERING_WORLD", "UNIT_PET", "PET_BAR_UPDATE", "PLAYER_ROLES_ASSIGNED" }) do
	watch:RegisterEvent(event)
end
watch:SetScript("OnEvent", function()
	if event == "PLAYER_ROLES_ASSIGNED" then
		-- (the role is asked for at each alert; only the options window shows it)
		if BigWigsOptionsWindow then BigWigsOptionsWindow:Refresh() end
		return
	end
	books.player.changed, books.pet.changed = true, true
end)
