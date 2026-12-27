-- From the addon folder: wowtest . Raids/MC Raids/BWL Raids/ZG Raids/Naxxramas tools/tests/test_roles.lua
-- Who an interrupt, a dispel or a taunt alert is for (Roles.lua, Abilities.lua, issue #212): each
-- class, a spell not learned, on cooldown, the three sources of the role and their order, groups
-- where nobody or only the tanks have a role, a change in the middle of a raid, the option off,
-- the raid leader, who hears all of them, and the raid warnings.

local you = UnitName("player")
wow.advance(20)
BigWigs:ToggleActive(true)

-- the player: class, spellbook, pet, talents, group
local TOKENS = { Warrior = "WARRIOR", Rogue = "ROGUE", Mage = "MAGE", Shaman = "SHAMAN", Priest = "PRIEST", Druid = "DRUID", Paladin = "PALADIN", Hunter = "HUNTER", Warlock = "WARLOCK" }
-- what each class learns (name, icon)
local LEARNED = {
	Warrior = { { "Pummel", "INV_Gauntlets_04" }, { "Shield Bash", "Ability_Warrior_ShieldBash" }, { "Taunt", "Spell_Nature_Reincarnation" } },
	Rogue = { { "Kick", "Ability_Kick" }, { "Shiv", "INV_ThrowingKnife_03" } },
	Mage = { { "Counterspell", "Spell_Frost_IceShock" }, { "Remove Lesser Curse", "Spell_Nature_RemoveCurse" } },
	Shaman = { { "Earth Shock", "Spell_Nature_EarthShock" }, { "Purge", "Spell_Nature_Purge" }, { "Cure Poison", "Spell_Nature_NullifyPoison" }, { "Cure Disease", "Spell_Nature_RemoveDisease" } },
	Priest = { { "Dispel Magic", "Spell_Holy_DispelMagic" }, { "Abolish Disease", "Spell_Nature_NullifyDisease" }, { "Mind Control", "Spell_Shadow_ShadowWordDominate" } }, -- no Silence: a talent
	Druid = { { "Remove Curse", "Spell_Holy_RemoveCurse" }, { "Abolish Poison", "Spell_Nature_NullifyPoison_02" }, { "Growl", "Ability_Physical_Taunt" } },
	Paladin = { { "Cleanse", "Spell_Holy_Renew" }, { "Hand of Reckoning", "Spell_Holy_Redemption" } },
	Hunter = { { "Tranquilizing Shot", "Spell_Nature_Drowsy" }, { "Growl of another", "x" } },
	Warlock = { { "Shadow Bolt", "Spell_Shadow_ShadowBolt" } },
}
local FELHUNTER = { { "Spell Lock", "Spell_Shadow_MindRot" }, { "Devour Magic", "Spell_Nature_Purge" } }

local class, book, petBook, talents, cooldowns, reads
UnitClass = function(u) if u == "target" then return nil end return class, TOKENS[class] end
GetSpellName = function(i, kind)
	if kind == "spell" and i == 1 then reads = reads + 1 end
	local b = kind == "pet" and petBook or kind ~= "pet" and book or {}
	if b[i] then return b[i][1], "" end
end
GetSpellTexture = function(i, kind)
	local b = kind == "pet" and petBook or kind ~= "pet" and book or {}
	return b[i] and "Interface\\Icons\\" .. b[i][2]
end
GetSpellCooldown = function(i, kind)
	local b = kind == "pet" and petBook or book
	local cd = cooldowns[b[i][1]]
	if cd then return cd[1], cd[2], 1 end
	return 0, 0, 1
end
GetTalentTabInfo = function(tab) return "tab" .. tab, "icon", talents and talents[tab] or 0, "file" end
local unitExists, unitIsDead = UnitExists, UnitIsDead
local petDead
UnitExists = function(u) if u == "pet" then return petBook and 1 or nil end return unitExists(u) end
UnitIsDead = function(u) if u == "pet" then return petDead end return unitIsDead(u) end

local function player(name, points, spells)
	class, talents, cooldowns, petBook, petDead = name, points, {}, nil, nil
	book = spells or LEARNED[name]
	BigWigs.db.profile.role = nil
	BigWigsAreas.db.profile.role = nil
	BigWigs.db.profile.allalerts = nil
	wow.fire("SPELLS_CHANGED")
	wow.advance(11) -- (the talents are read again)
end
reads = 0

-- DucielPerf's roles (DucielRoles)
local marks
local function ducielperf(on)
	marks = {}
	DP_PlayerHasRole = on and function(name, role) return marks[name] == role and 1 or nil end or nil
	DP_GetRolePlayers = on and function(role, t)
		for i = table.getn(t), 1, -1 do table.remove(t, i) end
		for name, r in pairs(marks) do if r == role then table.insert(t, name) end end
		return t
	end or nil
	UnitGroupRolesAssigned = on and function(u)
		local r = marks[UnitName(u)]
		return r and string.upper(r) or "NONE"
	end or nil
end
local leader, officer
IsRaidLeader = function() return leader end
IsRaidOfficer = function() return officer end
local grouped = 40
GetNumRaidMembers = function() return grouped end
GetNumPartyMembers = function() return 0 end
local function role() local r, source = BigWigs:PlayerRole() return tostring(r) .. " " .. source end

-- a boss module of its own
local m, L = BigWigs:ModuleDeclaration("Test Dummy", "Molten Core")
m.revision = 1
m.enabletrigger = "Test Dummy"
m.toggleoptions = { "heal", "curse", "swap", "opted", "never", "bosskill" }
m.defaultDB = { opted = false, never = false } -- (opted: off because of the class. never: for everyone)
m.abilities = { heal = "bar message sound sign countdown for:interrupt", curse = "message sound for:curse", swap = "bar message sound sign me for:taunt", opted = "message for:interrupt" }
m.everyoneOn = { opted = true }
m.leaderOn = { opted = true }
L:RegisterTranslations("enUS", function() return {
	cmd = "TestDummy",
	heal_cmd = "heal", heal_name = "Heal", heal_desc = "Heal", curse_cmd = "curse", curse_name = "Curse", curse_desc = "Curse",
	swap_cmd = "swap", swap_name = "Swap", swap_desc = "Swap", opted_cmd = "opted", opted_name = "Opted", opted_desc = "Opted", never_cmd = "never", never_name = "Never", never_desc = "Never",
} end)
if not m.db then BigWigs:RegisterModule("Test Dummy", m) end
BigWigs:EnableModule("Test Dummy")

local log = {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Message", function(t, _, _, sound, broadcastOnly)
	table.insert(log, (broadcastOnly and "raid " or "message ") .. t .. (sound == false and " silent" or ""))
end)
watcher:RegisterEvent("BigWigs_Sound", function(sound) table.insert(log, "sound " .. tostring(sound)) end)
watcher:RegisterEvent("BigWigs_StartBar", function(_, t) table.insert(log, "bar " .. t) end)
watcher:RegisterEvent("BigWigs_ShowWarningSign", function() table.insert(log, "sign") end)
local function said()
	local s = table.concat(log, "; ")
	log = {}
	return s
end
local function all(a)
	log = {}
	a:Bar("b", 8, "icon", true, "White")
	a:Message("m", "Urgent", false, nil, false)
	a:Sound("Info")
	a:WarningSign("icon", 2)
	return said()
end
local SHOWN, HIDDEN = "bar b; message m; sound Info; sign", "bar b; raid m silent"
local function heal() return all(m:Ability("heal", nil, "interrupt")) end
local function set(field, value, key) BigWigs:SetAbilitySetting(m, key or "heal", field, value) end
local function on(module, option) module.db.profile[option] = true return module end

ducielperf(nil)

wow.test("each class: what its spells answer", function()
	local EXPECTED = {
		Warrior = "interrupt taunt", Rogue = "interrupt", Mage = "curse interrupt", Shaman = "disease interrupt poison purge",
		Priest = "disease magic mindcontrol purge", Druid = "curse poison taunt", Paladin = "disease magic poison taunt", Hunter = "tranq", Warlock = "",
	}
	local NEEDS = { "curse", "disease", "interrupt", "magic", "mindcontrol", "poison", "purge", "taunt", "tranq" }
	for name, expected in pairs(EXPECTED) do
		player(name)
		local can = {}
		for _, need in ipairs(NEEDS) do
			local v = BigWigs:Can(need)
			wow.ok(v ~= nil, name .. " " .. need .. " is known")
			if v then table.insert(can, need) end
		end
		wow.eq(table.concat(can, " "), expected, name)
		-- nothing learned yet
		player(name, nil, { { "Attack", "x" } })
		for _, need in ipairs(NEEDS) do wow.eq(BigWigs:Can(need), false, name .. " without " .. need) end
	end
end)

wow.test("an interrupt alert: only for who can do it, the bar and the raid's message for all", function()
	player("Rogue")
	wow.eq(heal(), SHOWN)
	player("Hunter")
	wow.eq(heal(), HIDDEN)
	wow.eq(all(m:Ability("heal")), SHOWN, "an alert that calls for nothing: as before")
	player("Rogue", nil, { { "Attack", "x" } })
	wow.eq(heal(), HIDDEN, "not learned yet")
	book = LEARNED.Rogue
	wow.fire("LEARNED_SPELL_IN_TAB")
	wow.eq(heal(), SHOWN, "just learned")
end)

wow.test("on cooldown: not for this player, but for the global one", function()
	player("Rogue")
	cooldowns.Kick = { GetTime(), 10 }
	wow.eq(heal(), HIDDEN)
	wow.advance(8.5)
	wow.eq(heal(), SHOWN, "ready in 1.5 s")
	cooldowns.Kick = { GetTime(), 1.5 }
	wow.eq(heal(), SHOWN, "the global cooldown")
	player("Warrior")
	cooldowns.Pummel = { GetTime(), 10 }
	wow.eq(heal(), SHOWN, "another one is ready")
	cooldowns["Shield Bash"] = { GetTime(), 12 }
	wow.eq(heal(), HIDDEN)
	-- a dispel doesn't look at it
	player("Shaman")
	cooldowns.Purge = { GetTime(), 8 }
	wow.ok(BigWigs:Can("purge"))
end)

wow.test("the spellbook is read once for many alerts", function()
	player("Mage")
	heal()
	reads = 0
	for i = 1, 50 do heal() end
	wow.eq(reads, 0)
	wow.fire("SPELLS_CHANGED")
	for i = 1, 50 do heal() end
	wow.eq(reads, 1)
end)

wow.test("a warlock: with the felhunter alive", function()
	player("Warlock")
	wow.eq(heal(), HIDDEN)
	petBook = FELHUNTER
	wow.fire("UNIT_PET", "player")
	wow.eq(heal(), SHOWN)
	wow.ok(BigWigs:Can("magic") and BigWigs:Can("purge"))
	cooldowns["Spell Lock"] = { GetTime(), 30 }
	wow.eq(heal(), HIDDEN)
	petDead = 1
	wow.eq(BigWigs:Can("magic"), false)
	petDead, petBook = nil, {}
	wow.fire("UNIT_PET", "player")
	wow.eq(BigWigs:Can("magic"), nil, "its spells are not there yet: no telling")
end)

wow.test("when in doubt the alert is shown", function()
	player("Rogue", nil, {})
	wow.eq(BigWigs:Can("interrupt"), nil)
	wow.eq(heal(), SHOWN, "no spellbook yet")
	player("Rogue")
	local own = GetSpellName
	GetSpellName = function() error("broken") end
	wow.fire("SPELLS_CHANGED")
	wow.eq(heal(), SHOWN, "an error")
	GetSpellName = nil
	wow.eq(heal(), SHOWN, "no function")
	GetSpellName = own
	own = GetSpellCooldown
	GetSpellCooldown = nil
	wow.eq(heal(), SHOWN, "no cooldown to be read")
	GetSpellCooldown = own
	class = nil
	wow.eq(heal(), SHOWN, "no class")
	-- a client in another language: by the icon
	player("Rogue", nil, { { "Coup de pied", "Ability_Kick" } })
	wow.eq(heal(), SHOWN)
	cooldowns["Coup de pied"] = { GetTime(), 10 }
	wow.eq(heal(), HIDDEN)
end)

wow.test("the role: the setting, then the group, then the talents", function()
	ducielperf(true)
	player("Paladin", { 0, 5, 40 })
	wow.eq(role(), "melee talents")
	marks[you] = "healer"
	wow.eq(role(), "healer group")
	BigWigs:SetRoleSetting("tank")
	wow.eq(role(), "tank setting")
	BigWigs:SetRoleSetting("auto")
	wow.eq(role(), "healer group")
	marks[you] = "tank"
	wow.eq(role(), "tank group", "changed in the middle of the raid: at once")
	marks[you] = nil
	wow.eq(role(), "melee talents")
	for name, t in pairs({ Warrior = { "melee", "melee", "tank" }, Paladin = { "healer", "tank", "melee" }, Priest = { "healer", "healer", "ranged" },
		Shaman = { "ranged", "melee", "healer" }, Druid = { "ranged", "melee", "healer" }, Rogue = { "melee", "melee", "melee" },
		Hunter = { "ranged", "ranged", "ranged" }, Mage = { "ranged", "ranged", "ranged" }, Warlock = { "ranged", "ranged", "ranged" } }) do
		for tab = 1, 3 do
			local points = { 5, 5, 5 }
			points[tab] = 41
			player(name, points)
			wow.eq(role(), t[tab] .. " talents", name .. " " .. tab)
		end
	end
	player("Warrior")
	wow.eq(role(), "nil unknown", "no talent to be read")
end)

wow.test("the role set in the options of the areas until 2.0.77 is kept", function()
	ducielperf(nil)
	player("Warrior", { 5, 41, 5 })
	BigWigsAreas.db.profile.role = "tank"
	wow.eq(role(), "tank setting")
	wow.eq(BigWigs.cmdtable.args.role.get(), "tank")
	BigWigs.cmdtable.args.role.set("auto")
	wow.eq(role(), "melee talents", "put back to auto: the old value is forgotten")
	wow.eq(BigWigsAreas.consoleOptions.args.role, nil, "one place to set it")
	wow.ok(not BigWigsAreas.defaultDB.role)
end)

wow.test("a group where nobody, only tanks or only healers have a role", function()
	ducielperf(true)
	player("Warrior", { 5, 5, 41 })
	wow.eq(role(), "tank talents", "nobody: the roles are not used")
	marks.Other = "tank"
	wow.eq(role(), "melee group", "tanks are set, not this one")
	marks = { Other = "healer" }
	wow.eq(role(), "tank talents", "only healers: perhaps a tank")
	marks = { Other = "tank" }
	player("Priest", { 5, 41, 5 })
	wow.eq(role(), "healer talents", "only tanks: perhaps a healer")
	marks.Another = "healer"
	wow.eq(role(), "ranged group", "both: a damage dealer")
	player("Shaman", { 5, 10, 41 })
	wow.eq(role(), "melee group", "melee or ranged: the talents")
	player("Shaman", { 11, 10, 41 })
	wow.eq(role(), "ranged group")
	grouped = 0
	wow.eq(role(), "healer talents", "out of a group: the talents")
	grouped = 40
	-- a function of another addon, that knows no roles
	ducielperf(nil)
	UnitGroupRolesAssigned = function() return "NONE" end
	player("Warrior", { 5, 5, 41 })
	wow.eq(role(), "tank talents")
	UnitGroupRolesAssigned = function() return "HEALER" end
	wow.eq(role(), "healer group")
	UnitGroupRolesAssigned = nil
	DP_PlayerHasRole = function() error("broken") end
	DP_GetRolePlayers = DP_PlayerHasRole
	wow.eq(role(), "tank talents", "an error: as without it")
	ducielperf(nil)
end)

wow.test("a taunt alert: for who tanks", function()
	local function taunt(name) return all(m:Ability("swap", name or "Other", "taunt")) end
	ducielperf(true)
	player("Warrior", { 5, 5, 41 })
	wow.eq(taunt(), SHOWN)
	player("Warrior", { 5, 41, 5 })
	wow.eq(taunt(), SHOWN, "talents don't tell who will tank")
	player("Warrior", { 5, 41, 5 }, { { "Pummel", "INV_Gauntlets_04" } })
	wow.eq(taunt(), HIDDEN, "no taunt")
	player("Warrior", { 5, 41, 5 })
	marks.Other = "tank"
	wow.eq(taunt(), HIDDEN, "the tanks are set, not this one")
	marks[you] = "tank"
	wow.eq(taunt(), SHOWN, "now this one is")
	marks[you] = nil
	wow.eq(taunt(), HIDDEN, "not any more")
	wow.eq(taunt(you), SHOWN, "the boss is on this player")
	marks = {}
	for name, points in pairs({ Mage = { 5, 41, 5 }, Rogue = { 5, 41, 5 }, Paladin = { 41, 5, 5 }, Druid = { 5, 5, 41 } }) do
		player(name, points)
		wow.eq(taunt(), HIDDEN, name)
	end
	player("Druid", { 5, 41, 5 })
	wow.eq(taunt(), SHOWN, "a feral druid")
	player("Druid")
	wow.eq(taunt(), SHOWN, "talents not known")
	BigWigs:SetRoleSetting("healer")
	wow.eq(taunt(), HIDDEN)
	ducielperf(nil)
end)

wow.test("the option off: every alert for everyone; it is on by default", function()
	player("Hunter")
	local option = BigWigs.cmdtable.args.rolefilter
	wow.eq(option.get(), true)
	option.set(false)
	wow.eq(heal(), SHOWN)
	wow.ok(m:IsFor("curse", "curse"))
	option.set(true)
	wow.eq(heal(), HIDDEN)
	wow.ok(not m:IsFor("curse", "curse"))
	wow.eq(BigWigs.db.profile.allalerts, nil, "nothing kept for the default")
end)

wow.test("what the player chose for the ability comes first", function()
	player("Hunter")
	set("everyone", true)
	wow.eq(heal(), SHOWN)
	wow.ok(m:IsFor("heal", "interrupt") and not m:IsFor("curse", "curse"))
	set("everyone", false)
	wow.eq(m.db.profile.abilitySettings, nil)
	-- a sound chosen changes nothing to who it is for
	set("sound", "Alarm")
	wow.ok(not BigWigs:GetAbilitySetting(m, "heal", "everyone"), "its box stays unchecked")
	wow.eq(heal(), HIDDEN)
	set("everyone", true)
	wow.advance(1)
	wow.eq(heal(), "bar b; message m; sign", "its message has the sound, heard once")
	wow.advance(1)
	log = {}
	m:Ability("heal", nil, "interrupt"):Sound("Info")
	wow.eq(said(), "sound Alarm")
	set("everyone", false)
	set("sound", true)
	wow.eq(m.db.profile.abilitySettings, nil, "nothing left behind")
	-- what is off stays off for who can do it
	player("Rogue")
	set("message", false)
	set("sign", false)
	wow.eq(heal(), "bar b; sound nil; raid m; sound Info")
	set("message", true)
	set("sign", true)
	-- the countdown they asked for
	player("Hunter")
	wow.ok(not m:Ability("heal", nil, "interrupt"):Wants("countdown"))
	set("countdown", true)
	wow.ok(m:Ability("heal", nil, "interrupt"):Wants("countdown"))
	set("countdown", false)
	-- an option off by default for them, that they turned on
	m:SetOption("opted", true)
	log = {}
	m:Ability("opted", nil, "interrupt"):Message("m", "Urgent")
	wow.eq(said(), "message m")
	set("everyone", false, "opted")
	m:Ability("opted", nil, "interrupt"):Message("m", "Urgent")
	wow.eq(said(), "raid m silent")
	BigWigs:ResetAbility(m)
	m:SetOption("opted", nil)
	m.db.profile.offByHand = nil
end)

wow.test("an alert sent later: judged when it comes; an alert creates nothing", function()
	player("Rogue")
	m:Ability("heal", nil, "interrupt"):DelayedMessage(5, "later", "Urgent")
	cooldowns.Kick = { GetTime(), 60 }
	log = {}
	wow.advance(6)
	wow.eq(said(), "raid later silent")
	local a = m:Ability("heal", nil, "interrupt")
	wow.ok(a == m:Ability("heal", nil, "interrupt") and a ~= m:Ability("heal") and a.base == m:Ability("heal"))
	wow.ok(m:Ability("swap", "A", "taunt") == m:Ability("swap", "B", "taunt") and m:Ability("swap", you, "taunt") ~= m:Ability("swap", "A", "taunt"))
end)

local LEADS = "bar b; message m; sound Info" -- all but the big icon
wow.test("the raid leader sees and hears all of them, but the big icon", function()
	player("Hunter")
	wow.eq(heal(), HIDDEN)
	leader = 1
	wow.eq(heal(), LEADS, "without the spell")
	wow.eq(all(m:AbilityFor("curse", "Other", "curse")), LEADS)
	wow.eq(all(m:AbilityFor("heal", nil, false)), LEADS, "another class")
	wow.eq(all(m:AbilityFor("heal", nil, true)), SHOWN, "the right one")
	player("Rogue")
	wow.eq(heal(), SHOWN, "who can do it: the big icon too")
	cooldowns.Kick = { GetTime(), 10 }
	wow.eq(heal(), LEADS, "on cooldown")
	-- judged at each alert
	leader = nil
	wow.eq(heal(), HIDDEN, "not the leader any more")
	leader = 1
	wow.eq(heal(), LEADS, "again")
	leader = nil
	m:Ability("heal", nil, "interrupt"):DelayedMessage(5, "later", "Urgent")
	leader = 1
	log = {}
	wow.advance(6)
	wow.eq(said(), "message later")
	leader, officer = nil, 1
	cooldowns.Kick = { GetTime(), 10 }
	wow.eq(heal(), HIDDEN, "an assistant")
	officer = nil
	-- the leader of a party, not of a raid
	leader, grouped = 1, 0
	wow.eq(heal(), HIDDEN)
	grouped = 40
	-- a role: a leader who doesn't tank
	player("Mage")
	wow.eq(all(m:Ability("swap", "Other", "taunt")), LEADS)
	leader = nil
	wow.eq(all(m:Ability("swap", "Other", "taunt")), HIDDEN)
end)

wow.test("the raid leader: what they chose comes first", function()
	player("Hunter")
	leader = 1
	set("message", false)
	wow.eq(heal(), "bar b; sound nil; raid m; sound Info")
	set("message", true)
	set("sound", false)
	wow.eq(heal(), "bar b; message m silent")
	set("sound", true)
	set("me", true, "swap")
	wow.eq(all(m:Ability("swap", "Other", "taunt")), HIDDEN, "only when it is on me")
	set("me", false, "swap")
	set("everyone", true)
	wow.eq(heal(), SHOWN, "everyone: the big icon too")
	set("everyone", false)
	m.db.profile.opted = true -- (turned on by hand)
	set("everyone", false, "opted")
	wow.eq(all(m:Ability("opted", nil, "interrupt")), HIDDEN, "unchecked by hand")
	BigWigs:ResetAbility(m)
	BigWigsOptionsWindow:ResetBoss(m)
	BigWigs.db.profile.allalerts = true
	wow.eq(heal(), SHOWN, "the filter off")
	BigWigs.db.profile.allalerts = nil
	leader = nil
end)

-- its box in the options (window, menu or command)
local function box(module, key)
	local L2 = module.L or AceLibrary("AceLocale-2.2"):new("BigWigs" .. module:ToString())
	for _, zone in pairs(BigWigs.cmdtable.args.boss.args) do
		local boss = zone.args and zone.args[L2["cmd"]]
		if boss then return boss.args[L2[key .. "_cmd"]] end
	end
end

local function kept() -- what is saved at the logout, once AceDB took the defaults off
	local db = m.db.profile
	local out = {}
	for k, v in pairs(db) do if v ~= (k ~= "opted" and k ~= "never") then table.insert(out, k .. "=" .. (type(v) == "table" and "{" .. tostring(next(v)) .. "}" or tostring(v))) end end
	table.sort(out)
	return table.concat(out, " ")
end

wow.test("an option off by default for the class: on for the raid leader", function()
	local opted, never = box(m, "opted"), box(m, "never")
	wow.ok(opted and never, "in the options")
	player("Hunter")
	wow.ok(not m:IsOn("opted") and not opted.get() and not opted.now(), "a member")
	leader = 1
	wow.ok(m:IsOn("opted") and opted.get(), "the leader")
	wow.eq(opted.now(), "Now on: you lead the raid.")
	wow.eq(all(m:Ability("opted", nil, "interrupt")), LEADS)
	wow.eq(all(m:Ability("opted")), LEADS, "no need: no big icon either")
	wow.eq(kept(), "", "nothing saved")
	wow.ok(not m:IsOn("never") and not never.get() and not never.now, "off for everyone: stays off")
	grouped = 0
	wow.ok(not m:IsOn("opted"), "out of a raid")
	grouped = 40
	leader, officer = nil, 1
	wow.ok(not m:IsOn("opted") and not opted.get(), "an assistant, or the lead lost")
	officer = nil
	wow.eq(kept(), "")
	-- who can answer it has the big icon
	player("Rogue")
	leader = 1
	wow.eq(all(m:Ability("opted", nil, "interrupt")), SHOWN)
	-- turned off by the leader
	opted.set(false)
	wow.ok(not m:IsOn("opted") and not opted.get(), "off by hand")
	wow.eq(kept(), "offByHand={opted}")
	leader = nil
	wow.ok(not m:IsOn("opted"))
	leader = 1
	wow.ok(not m:IsOn("opted"), "leads again: still off")
	-- turned on again by the leader: not saved
	opted.set(true)
	wow.ok(m:IsOn("opted"))
	wow.eq(kept(), "")
	leader = nil
	wow.ok(not m:IsOn("opted"), "the lead lost: as their class")
	-- turned on by a member: saved, as before
	opted.set(true)
	wow.ok(m:IsOn("opted") and not opted.now())
	wow.eq(kept(), "opted=true")
	leader = 1
	wow.ok(m:IsOn("opted") and not opted.now())
	leader = nil
	-- and off by a member: also when they lead
	opted.set(false)
	wow.eq(kept(), "offByHand={opted}")
	leader = 1
	wow.ok(not m:IsOn("opted"))
	leader = nil
	-- another option leaves no trace
	never.set(true)
	never.set(false)
	wow.eq(kept(), "offByHand={opted}")
	-- the button "Default options"
	leader = 1
	BigWigsOptionsWindow:ResetBoss(m)
	wow.eq(kept(), "")
	wow.ok(m:IsOn("opted"))
	leader = nil
end)

wow.test("an option on by default for the class, turned off: off for the leader too", function()
	player("Hunter")
	m.defaultDB.opted = true
	m.db.profile.opted = false -- (as saved by the versions before)
	leader = 1
	wow.ok(not m:IsOn("opted"))
	leader = nil
	m.defaultDB.opted = false
	wow.eq(kept(), "")
end)

wow.test("on whom it is: told by Ability, not by AbilityFor", function()
	player("Hunter")
	wow.eq(all(m:Ability("curse", you, "curse")), SHOWN)
	wow.eq(all(m:AbilityFor("curse", you, "curse")), HIDDEN)
	wow.eq(all(m:AbilityFor("curse", you, false)), HIDDEN)
	player("Mage")
	wow.eq(all(m:AbilityFor("curse", you, "curse")), SHOWN)
	wow.eq(all(m:AbilityFor("curse", "Other", "curse")), SHOWN)
	wow.ok(m:AbilityFor("curse", nil, "curse") == m:AbilityFor("curse", nil, "curse") and m:AbilityFor("curse", nil, "curse") ~= m:Ability("curse", nil, "curse"))
	wow.ok(m:AbilityFor("curse", nil, true) == m:Ability("curse") and m:AbilityFor("curse", nil, nil) == m:AbilityFor("curse", nil, false))
	-- the voice of a countdown
	player("Hunter")
	set("countdown", true)
	wow.ok(m:AbilityFor("heal", nil, "interrupt"):Wants("countdown"))
	BigWigs:ResetAbility(m)
end)

-- real modules
local BB = AceLibrary("Babble-Boss-2.2")
local function boss(name)
	local module = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
	if not BigWigs:IsModuleActive(module) then BigWigs:EnableModule(module:ToString()) end
	return module
end
local function quiet(fn)
	log = {}
	fn()
	local s = said()
	return not string.find(s, "message ", 1, true) and not string.find(s, "sign", 1, true) and not string.find(s, "sound ", 1, true), string.find(s, "bar ", 1, true) and true or false, s
end

wow.test("Lucifron, Ebonroc, Jeklik, Kel'Thuzad: who hears of what", function()
	local lucifron, ebonroc, jeklik, kt = boss("Lucifron"), boss("Ebonroc"), boss("High Priestess Jeklik"), boss("Kel'Thuzad")
	local function check(name, points, expected)
		player(name, points)
		local got = ""
		for word, fn in pairs({ curse = function() lucifron:Curse() end, doom = function() lucifron:ImpendingDoom() end,
			taunt = function() ebonroc:ShadowOfEbonroc("Other") end, heal = function() jeklik:Heal() end }) do
			local silent, bar = quiet(fn)
			wow.ok(bar, name .. " " .. word .. ": the bar for all")
			expected[word] = expected[word] or false
			wow.eq(not silent, expected[word], name .. " " .. word)
		end
	end
	check("Mage", { 5, 41, 5 }, { curse = true, heal = true })
	check("Priest", { 5, 41, 5 }, { doom = true })
	check("Warrior", { 5, 5, 41 }, { taunt = true, heal = true })
	check("Hunter", { 5, 5, 41 }, {})
	check("Druid", { 5, 5, 41 }, { curse = true })
	check("Shaman", { 5, 5, 41 }, { heal = true })
	-- an option turned on by who doesn't have it by default is never held back
	kt.db.profile.frostbolt = true
	wow.eq(kt.everyoneOn.frostbolt, not kt.defaultDB.frostbolt)
	kt.everyoneOn.frostbolt = true
	player("Hunter")
	wow.ok(not quiet(function() kt:Frostbolt() end))
end)

wow.test("Lucifron, Majordomo, Chromaggus: the raid leader and the raid warnings", function()
	local lucifron, domo, chrom = boss("Lucifron"), boss("Majordomo Executus"), boss("Chromaggus")
	local chat = {}
	local send = BigWigs.SendChat
	BigWigs.SendChat = function(_, text, channel) if channel == "RAID_WARNING" then table.insert(chat, text) end end
	local raidwarn = BigWigsRaidWarn.db.profile
	local ALERTS = {
		curse = function() lucifron:Curse() end, mc = function() lucifron:Mc("Other") end, reflect = function() domo:MagicReflect() end,
		physical = function() domo:PhysicalReflect() end,
		tranq = function() chrom.db.profile.frenzy, chrom.db.profile.tranq = true, true chrom:Frenzy() end,
	}
	local function check(expected, warnings, why)
		for word, fn in pairs(ALERTS) do
			log, chat = {}, {}
			fn()
			wow.advance(1)
			local s = said()
			local got = (string.find(s, "message ", 1, true) and "message " or "") .. (string.find(s, "sound ", 1, true) and "sound " or "") .. (string.find(s, "sign", 1, true) and "sign" or "")
			local wanted = expected
			if type(expected) == "table" then wanted = expected[word] or expected.other end
			wow.eq(got, wanted, why .. ": " .. word)
			wow.eq(table.getn(chat) > 0, warnings, why .. ", raid warning: " .. word .. " " .. table.concat(chat, "; "))
		end
	end
	raidwarn.broadcast = false
	player("Warrior", { 5, 41, 5 }, { { "Attack", "x" } })
	check({ physical = "message sound sign", other = "" }, false, "a warrior")
	leader = 1
	check({ physical = "message sound sign", other = "message sound " }, false, "who leads the raid")
	raidwarn.broadcast = true
	check({ physical = "message sound sign", other = "message sound " }, true, "and broadcasts")
	leader, officer = nil, 1
	check({ physical = "message sound sign", other = "" }, true, "an assistant who broadcasts")
	officer = nil
	check({ physical = "message sound sign", other = "" }, false, "neither: nothing is sent")
	-- the option of the ability off: nothing at all
	leader = 1
	local sync = "LucifronCurseRep" .. lucifron.revision
	log, chat = {}, {}
	lucifron:BigWigs_RecvSync(sync)
	wow.ok(string.find(said(), "message ", 1, true) and chat[1], "its option on")
	lucifron.db.profile.curse = false
	log, chat = {}, {}
	lucifron:BigWigs_RecvSync(sync)
	wow.eq(said() .. table.concat(chat), "", "its option off")
	lucifron.db.profile.curse = true
	leader = nil
	raidwarn.broadcast = false
	BigWigs.SendChat = send
end)

wow.test("the roles are DucielPerf's: nothing of pfUI is asked", function()
	wow.eq(pfUI, nil, "pfUI is not there")
	ducielperf(true)
	player("Warrior", { 5, 5, 41 })
	marks[you] = "healer"
	wow.eq(role(), "healer group")
	-- pfUI there: not looked at
	pfUI = setmetatable({}, { __index = function(_, k) error("asked for pfUI." .. tostring(k)) end })
	marks[you] = "tank"
	wow.eq(role(), "tank group")
	wow.eq(all(m:Ability("swap", "Other", "taunt")), SHOWN)
	pfUI = nil
	ducielperf(nil)
end)

wow.test("Kel'Thuzad, Gluth: off by default for a hunter or a mage, on when they lead", function()
	local kt, gluth = boss("Kel'Thuzad"), boss("Gluth")
	kt.everyoneOn.frostbolt = nil
	for _, one in ipairs({ { kt, "frostbolt", "KelFrostbolt" }, { gluth, "frenzy", "GluthFrenzyStart" } }) do
		local module, key, sync = one[1], one[2], one[3] .. one[1].revision
		module.defaultDB[key], module.db.profile[key], module.db.profile.offByHand = false, false, nil
		player("Hunter", nil, { { "Attack", "x" } })
		leader = nil
		log = {}
		module:BigWigs_RecvSync(sync)
		wow.eq(said(), "", key .. ": a member")
		leader = 1
		module:BigWigs_RecvSync(sync)
		local s = said()
		wow.ok(string.find(s, "message ", 1, true) and string.find(s, "sound ", 1, true) and string.find(s, "bar ", 1, true) and not string.find(s, "sign", 1, true), key .. ", the leader: " .. s)
		module:SetOption(key, false)
		module:BigWigs_RecvSync(sync)
		wow.eq(said(), "", key .. ": turned off by the leader")
		module.db.profile.offByHand = nil
		leader = nil
	end
	-- the frame of the Frost Blast: up for the leader, away with the lead
	kt.defaultDB.frostblastframe, kt.db.profile.frostblastframe = false, false
	local shown, targets = nil, 0
	local fb = BigWigsFrostBlast
	local show, close, add = fb.FBShow, fb.FBClose, fb.AddFrostBlastTarget
	fb.FBShow, fb.FBClose, fb.AddFrostBlastTarget = function() shown = true end, function() shown = nil end, function() targets = targets + 1 end
	leader = 1
	log = {}
	kt:FrostBlastYell()
	wow.ok(not string.find(said(), "sign", 1, true), "no big icon")
	kt:FrostBlast("Other")
	wow.ok(shown and targets == 1)
	leader = nil
	kt:FrostBlast("Other")
	wow.ok(not shown and targets == 1)
	fb.FBShow, fb.FBClose, fb.AddFrostBlastTarget = show, close, add
end)
