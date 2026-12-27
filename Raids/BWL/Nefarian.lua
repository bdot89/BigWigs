local module, L = BigWigs:ModuleDeclaration("Nefarian", "Blackwing Lair")

module.revision = 30142
module.enabletrigger = {"Nefarian", "Lord Victor Nefarius"}
module.toggleoptions = {
	"mc",
	"mcdamage",
	"mcworldicon",
	"icon",
	"drakonidcolor",
	"drakonidcounter",
	"landingparty",
	"volley",
	-1,
	"shadowflame",
	"fear",
	"curse",
	-1,
	"classcall",
	"totemmarks",
	"worldicons",
	"wildpolymorph",
	"corruptedhealing",
	-1,
	"boneconstructs",
	"taillash", 
	-1,
	"parry",
	"drawareas",
	"bosskill"
}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	mc = "bar message sound sign me",
	mcdamage = "message sound sign",
	drakonidcolor = "message sound",
	drakonidcounter = "bar",
	landingparty = "message sound sign",
	volley = "bar countdown",
	shadowflame = "bar message sound",
	fear = "bar message sound sign",
	curse = "bar message sound sign me for:curse",
	classcall = "bar message sound sign countdown",
	wildpolymorph = "bar message sound sign me for:magic",
	corruptedhealing = "message sound",
	boneconstructs = "message sound sign",
	taillash = "message sound sign",
	parry = "message sound sign",
}

local _, playerClass = UnitClass("player")

L:RegisterTranslations("enUS", function() return {
	cmd = "Nefarian",

--Phase 1
	mc_cmd = "mc",
	mc_name = "Mind Control Alert",
	mc_desc = "Warn for Mind Control",
	
	mcdamage_cmd = "mcdamage",
	mcdamage_name = "Hitting a Mind Controlled Player",
	mcdamage_desc = "Warn you when your own hits or damage over time land on a mind controlled raid member",
	msg_mcDamage = "STOP - you are hitting %s (mind controlled)!",
	sign_mcDamage = "STOP DPS",

	icon_cmd = "icon",
	icon_name = "Mind Control Raid Icon",
	icon_desc = "Raid Icon on Mind Control",
	
	drakonidcolor_cmd = "drakonidcolor",
	drakonidcolor_name = "Drakonid Color Alert",
	drakonidcolor_desc = "Warnings based on the Drakonids' Color",
	
	drakonidcounter_cmd = "drakonidcounter",
	drakonidcounter_name = "Drakonid Counter",
	drakonidcounter_desc = "Counter for Drakonids Killed",
	
	landingparty_cmd = "landingparty",
	landingparty_name = "Landing Party Alert",
	landingparty_desc = "Warn for Landing Party",

	volley_cmd = "volley",
	volley_name = "Shadow Bolt Volley Alert",
	volley_desc = "Bar for Lord Victor Nefarius' next Shadow Bolt Volley (phase 1)",
	
--Phase 2
	shadowflame_cmd = "shadowflame",
	shadowflame_name = "Shadow Flame Alert",
	shadowflame_desc = "Warn for Shadow Flame",

	fear_cmd = "fear",
	fear_name = "Warn for Fear",
	fear_desc = "Warn when Nefarian casts AoE Fear",

	drawareas_cmd = "drawareas",
	drawareas_name = "Draw Danger Areas",
	drawareas_desc = "Draw the Bellowing Roar (fear) range, 35 yd around Nefarian, from his landing: only for ranged and healers (see the role setting of the Areas plugin). Needs the DucielPerf DLL; does nothing without it.",
	
	curse_cmd = "curse",
	curse_name = "Veil Of Shadow",
	curse_desc = "Shows a timer bar for Veil Of Shadow.",
	
	classcall_cmd = "classcall",
	classcall_name = "Class Call Alert",
	classcall_desc = "Warn for Class Calls",

	totemmarks_cmd = "totemmarks",
	totemmarks_name = "Mark Corrupted Totems",
	totemmarks_desc = "During the Shaman class call, put raid marks on the Corrupted Totems: Fire Nova Skull, Healing Stream Cross, Windfury Square, Stoneskin Moon (more totems get the next free marks). Raid leader or assist only; totems are found through the DucielPerf DLL (all nearby), else through targets and nameplates (nameplates need SuperWoW).",

	mcworldicon_cmd = "mcworldicon",
	mcworldicon_name = "Shadow Command World Icon",
	mcworldicon_desc = "Show the Shadow Command icon over every mind-controlled player, with their name and the time left. No raid lead or assist needed. Needs the DucielPerf DLL 1.2 or newer, 1.4 for the time; does nothing without it.",

	worldicons_cmd = "worldicons",
	worldicons_name = "Corrupted Totem World Icons",
	worldicons_desc = "During the Shaman class call, show the icon of its kind over each Corrupted Totem, through walls and units. No raid lead or assist needed, works with or without the marks. Needs the DucielPerf DLL 1.2 or newer; does nothing without it.",

	wildpolymorph_cmd = "wildpolymorph",
	wildpolymorph_name = "Wild Polymorph Alert",
	wildpolymorph_desc = "Warn for Wild Polymorph",
	
	corruptedhealing_cmd = "corruptedhealing",
	corruptedhealing_name = "Corrupted Healing Alert",
	corruptedhealing_desc = "Warn for Corrupted Healing",
	
	boneconstructs_cmd = "boneconstructs",
	boneconstructs_name = "Bone Constructs Alert",
	boneconstructs_desc = "Warn for Bone Constructs",
	
	taillash_cmd = "taillash",
	taillash_name = "Tail Lash Alert",
	taillash_desc = "Warn when his Tail Lash hits you",
	
	parry_cmd = "parry",
	parry_name = "Parry Alert",
	parry_desc = "Warn for Parries",
	

--Phase 1
	trigger_engage = "Let the games begin!", --CHAT_MSG_MONSTER_YELL
	bar_mobsSpawn = "Drakonids Spawn",
	
	trigger_mcYou = "You are afflicted by Shadow Command", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_mcOther2 = "^(.+) %(.+%) is afflicted by Shadow Command", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
	trigger_mcOther = "^(.+) is afflicted by Shadow Command", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE
	trigger_mcFade = "Shadow Command fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_mc = (playerClass=="MAGE" and " MC >sheep<") or (playerClass=="WARLOCK" and " MC >fear<") or " MC >target<",
	msg_mc = " mind controlled!",
	spell_mc = (playerClass=="MAGE" and "Polymorph") or (playerClass=="WARLOCK" and "Fear") or false,
	trigger_deadOther = "^(.+) dies.", --CHAT_MSG_COMBAT_FRIENDLY_DEATH
	
	bar_addCounter = "Drakonids Left",
	msg_red = "Red Drakonids - Does: Cone Fire Stacking Dot - Resist: Fire",
	msg_blue = "Blue Drakonids - Does: Mana Drain & Slow Atk Speed - Resist: Frost & Arcane",
	msg_green = "Green Drakonids - Does: Stuns - Resist: Nature Resistant",
	msg_black = "Black Drakonids - Does: Fire Attack - Resist: Shadow & Fire",
	msg_bronze = "Bronze Drakonids - Does: Slow Atk & Cast Speed - Resist: Arcane",
	
	trigger_volley = "Lord Victor Nefarius begins to cast Shadow Bolt Volley.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_volley = "Next Shadow Bolt Volley",

	msg_landingParty = "Nefarian Lands very soon, Landing Party, get in position!", -- this is based on kills not time on twow/vmangos
	
--Phase 2
	--nefarion engages at 40 dead drakonids, summoning stops one loop after 42 die, ending typically with 44 drakonid summoned total
	trigger_landingStart = "Well done, my minions. The mortals' courage begins to wane! Now, let's see how they contend with the true Lord of Blackrock Spire!!!", --CHAT_MSG_MONSTER_YELL
	bar_landingStart = "Nefarian Lands",
	msg_landingStart = "Nefarian is landing!",
	
	--ShadowFlame 12.5sec after landingStart, lands 0.5-1sec after
	trigger_landingNow = "BURN! You wretches! BURN!", --CHAT_MSG_MONSTER_YELL 22:14:23.782
	
	trigger_shadowFlameCast = "Nefarian begins to cast Shadow Flame.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE - seems to no longer appear in logs since 1.18
	bar_shadowFlameCast = "Casting Shadow Flame",
	msg_shadowFlameCast = "Casting Shadow Flame!",
	trigger_shadowFlameHit = "Nefarian's Shadow Flame hits", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_shadowFlameCd = "Shadow Flame CD",
	
	trigger_fear = "Nefarian begins to cast Bellowing Roar.", --CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE
	bar_fearCd = "Fear CD",
	bar_fearSoon = "Fear Soon...",
	bar_fearCast = "Casting Fear!",
	msg_fearCast = "Casting Fear!",
	
	trigger_fearWard = "You gain Fear Ward.", --CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS
	trigger_fearWardFade = "Fear Ward fades from you.", --CHAT_MSG_SPELL_AURA_GONE_SELF
	msg_fearWard = "You have Fear Ward!",
	msg_fearWardFade = "Fear Ward faded",
	
	trigger_curseYou = "You are afflicted by Veil of Shadow.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_curseOther = "^(.+) is afflicted by Veil of Shadow.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
	trigger_curseFade = "Veil of Shadow fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER
	bar_curseCd = "Veil of Shadow CD",
	bar_curseDur = " Veil of Shadow",
	msg_curse = " Veil of Shadow - Decurse!",

	trigger_classCall_Druid = "Druids and your silly shapeshifting. Lets see it in action!", --CHAT_MSG_MONSTER_YELL
	trigger_classCall_Hunter = "Hunters, why rely on your weapons so much%?", --CHAT_MSG_MONSTER_YELL
	trigger_classCall_Mage = "Mages too%?", --CHAT_MSG_MONSTER_YELL
	trigger_classCall_Paladin = "Paladins, are you certain you are not a burden to your allies%?", --CHAT_MSG_MONSTER_YELL
	trigger_classCall_Priest = "Priests! If you're going to keep", --CHAT_MSG_MONSTER_YELL
	trigger_classCall_Rogue = "Rogues%? Stop hiding and face me!", --CHAT_MSG_MONSTER_YELL
	trigger_classCall_Shaman = "Shamans, show me", --CHAT_MSG_MONSTER_YELL
	trigger_classCall_Warlock = "Warlocks, you shouldn't be playing with magic you don't understand. See what happens%?", --CHAT_MSG_MONSTER_YELL
	trigger_classCall_Warrior = "Warriors, I know you can hit harder than that! Lets see it!", --CHAT_MSG_MONSTER_YELL
	
	bar_classCallSingle = "%s Class Call",
	bar_classCallPair = "%s & %s Class Call",
	bar_classCallFirst = "First Class Call",
	bar_classCallCd = "Next Class Call",
	
	DRUID = "Druid",
	HUNTER = "Hunter",
	MAGE = "Mage",
	PALADIN = "Paladin",
	PRIEST = "Priest",
	ROGUE = "Rogue",
	SHAMAN = "Shaman",
	WARLOCK = "Warlock",
	WARRIOR = "Warrior",
	
	msg_classCall_DRUID = "Druid Call - Stuck in Cat Form!",
	msg_classCall_HUNTER = "Hunter Call - All Weapons Broken!",
	msg_classCall_MAGE = "Mage Call - Random Polymorph in LoS!",
	msg_classCall_PALADIN = "Paladin Call - Harmful Blessings!",
	msg_classCall_PRIEST = "Priest Call - Direct Heals Hurt - Use Renew / Shield only!",
	msg_classCall_ROGUE = "Rogue Call - Rogues Teleported and Rooted!",
	msg_classCall_SHAMAN = "Shaman Call - Kill Totems!",
	msg_classCall_WARLOCK = "Warlock Call - Kill the Infernals!",
	msg_classCall_WARRIOR = "Warrior Call - Stuck in Berserker Stance!",
	
	msg_classCall_soon3 = "Class Call possible in 3 seconds",
	
	warn_classCall = "YOUR CLASS CALL",
	-- for the called class only: message, red bar for the whole call and warning sign
	you_classCall_PRIEST = "NO DIRECT HEALS - Renew / Shield only!",
	you_classCall_SHAMAN = "DON'T DROP TOTEMS - kill your corrupted ones!",
	you_classCall_MAGE = "YOU SHEEP THE RAID - Ice Block or get away!",
	you_classCall_WARRIOR = "BERSERKER STANCE - tanks, use defensives!",
	you_classCall_DRUID = "STUCK IN CAT FORM - no heals, no bear!",
	you_classCall_PALADIN = "SIPHON BLESSING - you curse random players every 5s!",
	you_classCall_ROGUE = "TELEPORTED + ROOTED - survive, Cloak/Evasion!",
	you_classCall_WARLOCK = "INFERNALS - help kill them!",
	you_classCall_HUNTER = "BOW BROKEN - swap ranged weapon!",
	bar_youClassCall = "YOU: %s",
	
	trigger_wildPolymorphYou = "You are afflicted by Wild Polymorph.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE -- spell 23603
	trigger_wildPolymorphOther = "^(.+) is afflicted by Wild Polymorph.", --CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE -- spell 23603
	trigger_wildPolymorphFade = "Wild Polymorph fades from (.+).", --CHAT_MSG_SPELL_AURA_GONE_SELF // CHAT_MSG_SPELL_AURA_GONE_PARTY // CHAT_MSG_SPELL_AURA_GONE_OTHER -- spell 23603
	bar_wildPolymorph = " Sheeped",
	msg_wildPolymorph = " Sheeped - Dispel!",
	
	trigger_corruptedHealing = "afflicted by Corrupted Healing", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE -- spell 23401
	msg_corruptedHealing = "Priest call: Corrupted Healing on priests, 30 s!",
	
	msg_lowHp = "Nefarian under 25% - Bone Constructs Soon (@ 20%)!",
	
	trigger_boneConstructs = "Impossible! Rise my minions! Serve your master once more!", --CHAT_MSG_MONSTER_YELL
	msg_boneConstructs = "Bone Constructs incoming - AOE!",
	
	trigger_tailLash = "Nefarian's Tail Lash hits you", --CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE
	msg_tailLash = "Tail Lash hits behind the boss for 30 yards.",
	
	trigger_parryYou = "You attack. Nefarian parries.", --CHAT_MSG_COMBAT_SELF_MISSES
	msg_parryYou = "Nefarian Parried your attack - Stop killing the tank you idiot!",
} end)

local timer = {
--Phase 1
	mobSpawn = 10, --ok
	-- Shadow Bolt Volley (2 s cast), 21 Chronicle logs of BWL: first cast start 14.8-15.4 s after the
	-- pull (18 of 21), then 15 s from one to the next, up to 18 when he is busy, sometimes one skipped
	volley = 15,
	mcDur = 15, --ok
	-- landingParty = 115, --guessing landing is time-based from engage, gives 20sec to get in position
						--if it is kill-based, will put it @ 37 kill
						--112 was missing 3 sec, adjusted to 115
--Phase 2	
	landing = 13, --ok, 1st hit from nef at 13.5
	
	shadowFlameFirstCd = 19.7, --saw 19.747
	shadowFlameCd = {16.5,25}, --9/4 calibration: observed 19.6-24.95s (minus 2sec cast); old max 23 was 2s too low
	shadowFlameCast = 2,
	
	fearFirstCd = 18.5, -- 9/4 log: first fear at 18.6s (pull1) / 20.0s (pull2) from landingNow yell; using conservative min
	fearCd = {25,30},   -- 9/4 log: intervals 25.17-30.03s (pull1), 26.00-29.98s (pull2)
	fearSoon = 3.5,
	fearCast = 1.5,
	
	curseFirstCd = 5.0, -- 9/4 log: first Veil 5.1s (pull1) / 6.2s (pull2) from landingNow yell; OLD: 16. May be class-call-tied, needs more data
	curseCd = {10,16}, --9/4 log: intervals 10.17-15.99s across both pulls; old max was 15
	curseDur = 6,
	
	classCallFirstCd = 26.5, --saw 26.545
	-- lebron fork: 11 Chronicle kills, 49 call-to-call gaps 23.8-34.8 s (median 30.3, 21 under 30 s);
	-- our 7 kills (Nov-Dec 2026): 25.2-35.0 s between the calls' debuffs
	classCallCd = {24,35},
	classCallDur = 30,
	
	wildPolymorph = 20,
	
	tailLash = 2,
}
local icon = {
--Phase 1
	phase = "inv_misc_head_dragon_01",
	mc = "Spell_Shadow_Charm",
	addCounter = "Inv_misc_head_dragon_black",
	volley = "Spell_Shadow_ShadowBolt",
	
	red = "Inv_misc_head_dragon_red",
	blue = "Inv_misc_head_dragon_blue",
	green = "Inv_misc_head_dragon_green",
	black = "Inv_misc_head_dragon_black",
	bronze = "Inv_misc_head_dragon_bronze",
	
--Phase 2
	shadowFlame = "Spell_Fire_Incinerate",
	
	fear = "Spell_Shadow_Possession",
	fearWard = "spell_holy_excorcism",
	
	berserker = "spell_nature_ancestralguardian",
	curse = "Spell_Shadow_GatherShadows",

	classCall = "Spell_Shadow_Charm",
	DRUID = "ability_druid_catformattack",
	HUNTER = "inv_ammo_arrow_01",
	MAGE = "spell_nature_polymorph",
	PALADIN = "spell_holy_sealofprotection",
	PRIEST = "spell_holy_renew",
	ROGUE = "spell_shadow_teleport",
	SHAMAN = "spell_totem_wardofdraining",
	WARLOCK = "spell_shadow_summoninfernal",
	WARRIOR = "ability_warrior_offensivestance",

	wildPolymorph = "spell_nature_polymorph",

	boneConstructs = "inv_misc_bone_02",

	tailLash = "inv_misc_monsterscales_05",

	parry = "ability_parry",
}
local color = {
--Phase 1
	phase = "White",
	mc = "Black",
	addCounter = "Cyan",
	volley = "Magenta",

--Phase 2
	shadowFlameCd = "Orange",
	shadowFlameCast = "Red",

	fearCd = "Yellow",
	fearSoon = "Green",
	fearCast = "Magenta",

	curseCd = "Cyan",
	curseDur = "Blue",

	classCallCd = "White",
	classCallDur = "Black",

	wildPolymorph = "Black",
}
local syncName = {
--Phase 1
	mc = "NefarianMc"..module.revision,
	mcFade = "NefarianMcFade"..module.revision,
	addDead = "NefarianDrakonidDead"..module.revision,
	drakonidColor = "NefarianDrakonidColor"..module.revision,
	landingParty = "NefarianLandingParty"..module.revision,
	volley = "NefarianVolley"..module.revision,

--Phase 2
	landingStart = "NefarianLandingStart"..module.revision,
	landingNow = "NefarianLandingNow2"..module.revision,
	landingCast = "NefarianLandingCast"..module.revision,

	shadowFlameCast = "NefarianShadowflame"..module.revision,
	shadowFlameHit = "NefarianShadowflameHit"..module.revision,

	fear = "NefarianFear"..module.revision,

	curse = "NefarianCurse"..module.revision,
	curseFade = "NefarianCurseFade"..module.revision,

	classCall = "NefarianClassCall"..module.revision,
	classCall_Druid = "NefCallDruid"..module.revision,
	classCall_Hunter = "NefCallHunter"..module.revision,
	classCall_Mage = "NefCallMage"..module.revision,
	classCall_Paladin = "NefCallPaladin"..module.revision,
	classCall_Priest = "NefCallPriest"..module.revision,
	classCall_Rogue = "NefCallRogue"..module.revision,
	classCall_Shaman = "NefCallShaman"..module.revision,
	classCall_Warlock = "NefCallWarlock"..module.revision,
	classCall_Warrior = "NefCallWarrior"..module.revision,

	wildPolymorph = "NefarianWildPolymorph"..module.revision,
	wildPolymorphFade = "NefarianWildPolymorphFade"..module.revision,

	corruptedHealing = "NefarianCorruptedHealing"..module.revision,

	lowHp = "NefarianLowHp"..module.revision,

	boneConstructs = "NefarianBoneConstructs"..module.revision,
}

local classCallSyncs = {
	[syncName.classCall_Druid] = "DRUID",
	[syncName.classCall_Hunter] = "HUNTER",
	[syncName.classCall_Mage] = "MAGE",
	[syncName.classCall_Paladin] = "PALADIN",
	[syncName.classCall_Priest] = "PRIEST",
	[syncName.classCall_Rogue] = "ROGUE",
	[syncName.classCall_Shaman] = "SHAMAN",
	[syncName.classCall_Warlock] = "WARLOCK",
	[syncName.classCall_Warrior] = "WARRIOR",
}
local spellId = {
	shadowFlame = 22539,
	shadowCommand = 22667,
	volley = 22665,
}
-- over each player under it (Plugins/WorldIcons.lua); its own option, apart from the totems
local mcIcon = { aura = "Shadow Command", spell = spellId.shadowCommand, duration = timer.mcDur, size = 2, showName = true,
	texture = "Interface\\Icons\\" .. icon.mc, auraTexture = "Interface\\Icons\\Spell_Shadow_UnholyFrenzy",
	option = "mcworldicon" }

local drakonidsSelfCount = 0
local drakonidsDead = 0
local drakonidsDeadMax = 44 -- nef spawns at 40 dead, add stop summoning at 44
---@type boolean?
local lowHp = nil
local phase = "phase1"
local redFound = nil
local blueFound = nil
local greenFound = nil
local blackFound = nil
local bronzeFound = nil
local currentClassA = nil
local currentClassB = nil
local classCallTime = 0
local landedAt = 0 -- GetTime() of his landing cast (22985), 0 before it
local mcNames = {} -- name -> GetTime() when that player's mind control runs out

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event") --Debug

	self:RegisterEvent("CHAT_MSG_MONSTER_YELL") --trigger_engage, trigger_landingStart, trigger_landingNow, classCalls, trigger_boneConstructs

	self:RegisterEvent("UNIT_HEALTH") --lowHp

	self:RegisterEvent("PLAYER_TARGET_CHANGED") --drakonid color detection

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event") --trigger_mcYou, trigger_curseYou, trigger_wildPolymorphYou, trigger_corruptedHealing
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event") --trigger_mcOther, trigger_curseOther, trigger_wildPolymorphOther, trigger_corruptedHealing
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event") --trigger_mcOther, trigger_curseOther, trigger_wildPolymorphOther, trigger_corruptedHealing
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE", "Event") --trigger_mcOther

	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event") --trigger_mcFade, trigger_fearWardFade, trigger_curseFade, trigger_wildPolymorphFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_PARTY", "Event") --trigger_mcFade, trigger_curseFade, trigger_wildPolymorphFade
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_OTHER", "Event") --trigger_mcFade, trigger_curseFade, trigger_wildPolymorphFade

	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "Event") --trigger_tailLash, trigger_shadowFlameHit
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE", "Event") --trigger_shadowFlameHit
	self:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE", "Event") --trigger_shadowFlameCast, trigger_fear, trigger_shadowFlameHit

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS", "Event") --trigger_fearWard

	self:RegisterEvent("CHAT_MSG_COMBAT_SELF_MISSES", "Event") --trigger_parryYou
	self:RegisterEvent("CHAT_MSG_COMBAT_SELF_HITS", "McDamage") --hitting a mind-controlled player
	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "McDamage")
	
	if SUPERWOW_VERSION or SetAutoloot then
		self:RegisterEvent("UNIT_CASTEVENT")
	end


--Phase 1
	self:ThrottleSync(3, syncName.mc)
	self:ThrottleSync(3, syncName.mcFade)
	self:ThrottleSync(0, syncName.addDead)
	self:ThrottleSync(0.5, syncName.drakonidColor)
	self:ThrottleSync(120, syncName.landingParty)
	self:ThrottleSync(5, syncName.volley)

--Phase 2
	self:ThrottleSync(3, syncName.landingStart)
	self:ThrottleSync(3, syncName.landingNow)
	self:ThrottleSync(5, syncName.landingCast)

	self:ThrottleSync(3, syncName.shadowFlameCast)
	self:ThrottleSync(3, syncName.shadowFlameHit)

	self:ThrottleSync(3, syncName.fear)

	self:ThrottleSync(3, syncName.curse)
	self:ThrottleSync(3, syncName.curseFade)

	self:ThrottleSync(5, syncName.classCall_Druid)
	self:ThrottleSync(5, syncName.classCall_Hunter)
	self:ThrottleSync(5, syncName.classCall_Mage)
	self:ThrottleSync(5, syncName.classCall_Paladin)
	self:ThrottleSync(5, syncName.classCall_Priest)
	self:ThrottleSync(5, syncName.classCall_Rogue)
	self:ThrottleSync(5, syncName.classCall_Shaman)
	self:ThrottleSync(5, syncName.classCall_Warlock)
	self:ThrottleSync(5, syncName.classCall_Warrior)

	self:ThrottleSync(0, syncName.classCall)

	self:ThrottleSync(0.5, syncName.wildPolymorph)
	self:ThrottleSync(0.25, syncName.wildPolymorphFade)

	self:ThrottleSync(1, syncName.corruptedHealing)

	self:ThrottleSync(3, syncName.lowHp)

	self:ThrottleSync(3, syncName.boneConstructs)
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH") --bar_addCounter
end

function module:OnEngage()
	drakonidsDead = 0
	drakonidsSelfCount = 0
	lowHp = nil
	phase = "phase1"
	redFound = nil
	blueFound = nil
	greenFound = nil
	blackFound = nil
	bronzeFound = nil
	currentClassA = nil
	currentClassB = nil
	classCallTime = 0
	landedAt = 0
	self:McDamageReset()
	self:WatchLandingCast(true)

	self:Bar(L["bar_mobsSpawn"], timer.mobSpawn, icon.phase, true, color.phase) -- no ability: it has no option
	self:VolleyBar()

	if self.db.profile.drakonidcounter then
		self:Ability("drakonidcounter"):StartBar("BigWigs_StartCounterBar", L["bar_addCounter"], drakonidsDeadMax, "Interface\\Icons\\"..icon.addCounter, true, color.addCounter)
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_addCounter"], drakonidsDead)
	end
end

function module:OnDisengage()
	if currentClassA then
		self:RemoveBar(string.format(L["bar_classCallSingle"], L[currentClassA]))
		if currentClassB then
			self:RemoveBar(string.format(L["bar_classCallPair"], L[currentClassA], L[currentClassB]))
		end
	end
	self:RemoveBar(L["bar_classCallFirst"])
	self:RemoveBar(L["bar_classCallCd"])
	if L["you_classCall_" .. playerClass] then
		self:RemoveBar(string.format(L["bar_youClassCall"], L["you_classCall_" .. playerClass]))
	end
	self:CancelDelayedMessage(L["msg_classCall_soon3"])
	self:WatchLandingCast(false)
	self:McDamageReset()
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)

	if string.find(msg, " Drakonid dies.") then
		drakonidsSelfCount = drakonidsSelfCount + 1
		if drakonidsSelfCount <= drakonidsDeadMax then
			self:Sync(syncName.addDead .. " " .. drakonidsSelfCount)
		end
		if drakonidsSelfCount >= drakonidsDeadMax - 8 then -- warn landing party 4 adds (2 per side) before nef begins to land
			self:Sync(syncName.landingParty)
		end
	end
end

function module:OnFriendlyDeath(msg)
	if string.find(msg, L["trigger_deadOther"]) then
		local _,_, deadPerson, _ = string.find(msg, L["trigger_deadOther"])
		self:Sync(syncName.mcFade .. " " .. deadPerson)
	end
end

function module:UNIT_HEALTH(msg)
	if BigWigs:IsMob(UnitName(msg), module.translatedName) then
		local healthPct = UnitHealth(msg) * 100 / UnitHealthMax(msg)
		if healthPct >= 26 and lowHp ~= nil then
			lowHp = nil
		elseif healthPct < 25 and lowHp == nil then
			self:Sync(syncName.lowHp)
		end
	end
end

function module:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L["trigger_engage"] then
		module:SendEngageSync()

	elseif string.find(msg, L["trigger_landingStart"]) then
		self:Sync(syncName.landingStart)

	elseif string.find(msg, L["trigger_landingNow"]) then
		self:Sync(syncName.landingNow)

	elseif string.find(msg, L["trigger_classCall_Druid"]) or string.find(msg, "Druids and your silly") then
		self:SyncClassCall("DRUID")
	elseif string.find(msg, L["trigger_classCall_Hunter"]) or string.find(msg, "Hunters") then
		self:SyncClassCall("HUNTER")
	elseif string.find(msg, L["trigger_classCall_Mage"]) or string.find(msg, "Mages too") then
		self:SyncClassCall("MAGE")
	elseif string.find(msg, L["trigger_classCall_Paladin"]) or string.find(msg, "Paladins") then
		self:SyncClassCall("PALADIN")
	elseif string.find(msg, L["trigger_classCall_Priest"]) or string.find(msg, "Priests!") then
		self:SyncClassCall("PRIEST")
	elseif string.find(msg, L["trigger_classCall_Rogue"]) or string.find(msg, "Rogues") then
		self:SyncClassCall("ROGUE")
	elseif string.find(msg, L["trigger_classCall_Shaman"]) or string.find(msg, "Shamans") then
		self:SyncClassCall("SHAMAN")
	elseif string.find(msg, L["trigger_classCall_Warlock"]) or string.find(msg, "Warlocks") then
		self:SyncClassCall("WARLOCK")
	elseif string.find(msg, L["trigger_classCall_Warrior"]) or string.find(msg, "Warriors") then
		self:SyncClassCall("WARRIOR")

	elseif msg == L["trigger_boneConstructs"] then
		self:Sync(syncName.boneConstructs)
	end
end

function module:SyncClassCall(class)
	if not class then return end
	if class == "DRUID" then
		self:Sync(syncName.classCall_Druid)
	elseif class == "HUNTER" then
		self:Sync(syncName.classCall_Hunter)
	elseif class == "MAGE" then
		self:Sync(syncName.classCall_Mage)
	elseif class == "PALADIN" then
		self:Sync(syncName.classCall_Paladin)
	elseif class == "PRIEST" then
		self:Sync(syncName.classCall_Priest)
	elseif class == "ROGUE" then
		self:Sync(syncName.classCall_Rogue)
	elseif class == "SHAMAN" then
		self:Sync(syncName.classCall_Shaman)
	elseif class == "WARLOCK" then
		self:Sync(syncName.classCall_Warlock)
	elseif class == "WARRIOR" then
		self:Sync(syncName.classCall_Warrior)
	else
		self:Sync(syncName.classCall .. " " .. class)
	end
end

function module:PLAYER_TARGET_CHANGED()
	local name = phase == "phase1" and UnitName("Target")
	if name then
		if BigWigs:IsMob(name, "Red Drakonid") and not redFound then
			self:Sync(syncName.drakonidColor .. " " .. "Red")
		elseif BigWigs:IsMob(name, "Blue Drakonid") and not blueFound then
			self:Sync(syncName.drakonidColor .. " " .. "Blue")
		elseif BigWigs:IsMob(name, "Green Drakonid") and not greenFound then
			self:Sync(syncName.drakonidColor .. " " .. "Green")
		elseif BigWigs:IsMob(name, "Black Drakonid") and not blackFound then
			self:Sync(syncName.drakonidColor .. " " .. "Black")
		elseif BigWigs:IsMob(name, "Bronze Drakonid") and not bronzeFound then
			self:Sync(syncName.drakonidColor .. " " .. "Bronze")
		end
	end
end

-- Hitting a mind-controlled raid member: tell the player doing it to stop.
local lastMcDamage = 0
local mcVictimPatterns = {
	"^You hit (.+) for ",
	"^You crit (.+) for ",
	"^Your .+ hits (.+) for ",
	"^Your .+ crits (.+) for ",
	"^(.+) suffers .+ from your ",
}

function module:McDamageReset()
	for name in pairs(mcNames) do
		mcNames[name] = nil
	end
	lastMcDamage = 0
end

function module:McDamage(msg)
	if not self.db.profile.mcdamage or not msg then return end
	-- an attackable raid member is a charmed one, so the target check also catches a
	-- mind control whose chat line was missed
	local targetInRaid = UnitInRaid("target") and UnitCanAttack("player", "target")
	if not targetInRaid and not next(mcNames) then return end

	local name
	for i = 1, table.getn(mcVictimPatterns) do
		local _, _, found = string.find(msg, mcVictimPatterns[i])
		if found then
			name = found
			break
		end
	end
	if not name then return end

	local now = GetTime()
	local ends = mcNames[name]
	if not (ends and now < ends) and not (targetInRaid and UnitName("target") == name) then return end
	if now - lastMcDamage < 3 then return end
	lastMcDamage = now

	self:Ability("mcdamage"):Say("stopattacking"):Message(string.format(L["msg_mcDamage"], name), "Personal", true, nil, false)
	self:Ability("mcdamage"):WarningSign(icon.mc, 2, true, L["sign_mcDamage"])
	self:Ability("mcdamage"):Say("stopattacking"):Sound("Beware")
end

function module:Event(msg)
	if string.find(msg, " from your ", 1, true) then
		self:McDamage(msg) -- your DoT ticking on a mind-controlled player
	end
	if msg == L["trigger_mcYou"] then
		self:AuraIcon(mcIcon, UnitName("player"), "line")
		self:Sync(syncName.mc .. " " .. UnitName("Player"))

	elseif string.find(msg, L["trigger_mcOther2"]) then
		local _,_,mcPlayer,_ = string.find(msg, L["trigger_mcOther2"])
		self:AuraIcon(mcIcon, mcPlayer, "line")
		self:Sync(syncName.mc .. " " .. mcPlayer)
	elseif string.find(msg, L["trigger_mcOther"]) then
		local _,_,mcPlayer,_ = string.find(msg, L["trigger_mcOther"])
		self:AuraIcon(mcIcon, mcPlayer, "line")
		self:Sync(syncName.mc .. " " .. mcPlayer)

	elseif string.find(msg, L["trigger_mcFade"]) then
		local _,_,mcFadePlayer,_ = string.find(msg, L["trigger_mcFade"])
		if mcFadePlayer == "you" then mcFadePlayer = UnitName("Player") end
		self:Sync(syncName.mcFade .. " " .. mcFadePlayer)


	elseif msg == L["trigger_volley"] then
		self:Sync(syncName.volley)

	elseif msg == L["trigger_shadowFlameCast"] then
		self:Sync(syncName.shadowFlameCast)
	
	elseif string.find(msg, L["trigger_shadowFlameHit"]) then
		self:Sync(syncName.shadowFlameHit)

	elseif msg == L["trigger_fear"] then
		self:Sync(syncName.fear)

	elseif msg == L["trigger_fearWard"] then
		self:FearWard()
	elseif msg == L["trigger_fearWardFade"] then
		self:FearWardFade()

	elseif msg == L["trigger_curseYou"] then
		self:Sync(syncName.curse .. " " .. UnitName("Player"))

	elseif string.find(msg, L["trigger_curseOther"]) then
		local _,_,cursePlayer,_ = string.find(msg, L["trigger_curseOther"])
		self:Sync(syncName.curse .. " " .. cursePlayer)

	elseif string.find(msg, L["trigger_curseFade"]) then
		local _,_,curseFadePlayer,_ = string.find(msg, L["trigger_curseFade"])
		if curseFadePlayer == "you" then curseFadePlayer = UnitName("Player") end
		self:Sync(syncName.curseFade .. " " .. curseFadePlayer)


	elseif msg == L["trigger_wildPolymorphYou"] then
		self:Sync(syncName.wildPolymorph .. " " .. UnitName("Player"))

	elseif string.find(msg, L["trigger_wildPolymorphOther"]) then
		local _,_,wildPolymorphPlayer,_ = string.find(msg, L["trigger_wildPolymorphOther"])
		self:Sync(syncName.wildPolymorph .. " " .. wildPolymorphPlayer)

	elseif string.find(msg, L["trigger_wildPolymorphFade"]) then
		local _,_,wildPolymorphFadePlayer,_ = string.find(msg, L["trigger_wildPolymorphFade"])
		if wildPolymorphFadePlayer == "you" then wildPolymorphFadePlayer = UnitName("Player") end
		self:Sync(syncName.wildPolymorphFade .. " " .. wildPolymorphFadePlayer)


	elseif string.find(msg, L["trigger_corruptedHealing"]) then
		self:Sync(syncName.corruptedHealing)
		if phase == "phase2" and currentClassA ~= "PRIEST" and currentClassB ~= "PRIEST" then
			self:SyncClassCall("PRIEST")
		end

	elseif string.find(msg, "afflicted by Involuntary Transformation") then
		if phase == "phase2" and currentClassA ~= "DRUID" and currentClassB ~= "DRUID" then
			self:SyncClassCall("DRUID")
		end

	elseif string.find(msg, "is afflicted by Berserk") or string.find(msg, "You are afflicted by Berserk") then
		if phase == "phase2" and currentClassA ~= "WARRIOR" and currentClassB ~= "WARRIOR" then
			self:SyncClassCall("WARRIOR")
		end


	elseif string.find(msg, L["trigger_tailLash"]) and self.db.profile.taillash then
		self:TailLash()

	elseif string.find(msg, L["trigger_parryYou"]) and self.db.profile.parry then
		if UnitName("Target") ~= nil and UnitName("TargetTarget") ~= nil then
			if BigWigs:IsMob(UnitName("Target"), "Nefarian") and UnitName("TargetTarget") ~= UnitName("Player") then
				self:ParryYou()
			end
		end
	end
end

function module:UNIT_CASTEVENT(caster,target,action,spell,castTime)
	if spell == spellId.shadowFlame and action == "START" then
		self:Sync(syncName.shadowFlameCast)
		self:DelayedSync(castTime/1000, syncName.shadowFlameHit)
		return
	end
	if spell == spellId.volley and action == "START" then
		self:Sync(syncName.volley)
		return
	end
	if spell == spellId.shadowCommand and action == "CAST" then
		self:AuraIcon(mcIcon, target, "cast")
	end
end


-- The shamans drop a set of Corrupted Totems every 4 s or so, within a few yards of each
-- other. Spell ids: rank 1 of each totem, for its icon. The first four are those seen in
-- the logs. (Not the plain "Corrupted Totem", an invisible mob.)
local totemIcons = { pattern = "^Corrupted .+ Totem", icons = {} }
for _, totem in ipairs({
	{ "Fire Nova", 1535 }, { "Healing Stream", 5394 }, { "Windfury", 8512 }, { "Stoneskin", 8071 },
	{ "Searing", 3599 }, { "Magma", 8190 }, { "Flametongue", 8227 }, { "Frost Resistance", 8181 },
	{ "Strength of Earth", 8075 }, { "Earthbind", 2484 }, { "Stoneclaw", 5730 }, { "Tremor", 8143 },
	{ "Mana Spring", 5675 }, { "Mana Tide", 16190 }, { "Poison Cleansing", 8166 },
	{ "Disease Cleansing", 8170 }, { "Fire Resistance", 8184 }, { "Grounding", 8177 },
	{ "Windwall", 15107 }, { "Grace of Air", 8835 }, { "Nature Resistance", 10595 },
	{ "Sentry", 6495 }, { "Tranquil Air", 25908 },
}) do
	table.insert(totemIcons.icons, { totem[1], { spell = totem[2], size = 1.5 } })
end
totemIcons.other = { texture = "Interface\\Icons\\" .. icon.SHAMAN, size = 1.5 }

function module:BigWigs_RecvSync(sync, rest, nick)
	-- who is under MC, for the STOP DPS warning (whatever the MC bar option)
	if rest and sync == syncName.mc then
		mcNames[rest] = GetTime() + timer.mcDur + 1
		self:AuraIcon(mcIcon, rest)
	elseif rest and sync == syncName.mcFade then
		mcNames[rest] = nil
		self:McMarkFade(rest) -- whatever the options: they may have been turned off since
	end

	-- an icon over every Corrupted Totem (its own option)
	if classCallSyncs[sync] == "SHAMAN" or (rest and string.upper(rest) == "SHAMAN" and sync == syncName.classCall) then
		self:TrackMobIcons("totems", totemIcons, timer.classCallDur + 2)
	end

--Phase 1
	if sync == syncName.mc and rest and self.db.profile.mc then
		self:Mc(rest)
	elseif sync == syncName.mcFade and rest and self.db.profile.mc then
		self:McFade(rest)

	elseif sync == syncName.addDead and rest and self.db.profile.drakonidcounter then
		self:DrakonidCounter(rest)

	elseif sync == syncName.drakonidColor and rest and self.db.profile.drakonidcolor then
		self:DrakonidColor(rest)

	elseif sync == syncName.landingParty and self.db.profile.landingparty then
		self:LandingWarn()

--Phase 2
	elseif sync == syncName.volley then
		self:VolleyBar()

	elseif sync == syncName.landingStart then
		self:LandingStart()
	elseif sync == syncName.landingNow then
		self:LandingNow()
	elseif sync == syncName.landingCast then
		self:LandingCast()

	elseif sync == syncName.shadowFlameCast and self.db.profile.shadowflame then
		self:RemoveBar(L["bar_shadowFlameCd"])
		self:Ability("shadowflame"):Bar(L["bar_shadowFlameCast"], timer.shadowFlameCast, icon.shadowFlame, true, color.shadowFlameCast)
		self:Ability("shadowflame"):Message(L["msg_shadowFlameCast"], "Urgent", false, nil, false)
	elseif sync == syncName.shadowFlameHit and self.db.profile.shadowflame then
		self:RemoveBar(L["bar_shadowFlameCd"])
		self:Ability("shadowflame"):IntervalBar(L["bar_shadowFlameCd"], timer.shadowFlameCd[1], timer.shadowFlameCd[2], icon.shadowFlame, true, color.shadowFlameCd)

	elseif sync == syncName.fear and self.db.profile.fear then
		self:Fear()

	elseif sync == syncName.curse and rest and self.db.profile.curse then
		self:Curse(rest)
	elseif sync == syncName.curseFade and rest and self.db.profile.curse then
		self:CurseFade(rest)

	elseif self.db.profile.classcall and classCallSyncs[sync] then
		self:ClassCall(classCallSyncs[sync])
	elseif sync == syncName.classCall and rest and self.db.profile.classcall then
		self:ClassCall(rest)

	elseif sync == syncName.wildPolymorph and rest and self.db.profile.wildpolymorph then
		self:WildPolymorph(rest)
	elseif sync == syncName.wildPolymorphFade and rest and self.db.profile.wildpolymorph then
		self:WildPolymorphFade(rest)

	elseif sync == syncName.corruptedHealing and self.db.profile.corruptedhealing then
		self:CorruptedHealing()

	elseif sync == syncName.lowHp and self.db.profile.boneconstructs then
		self:LowHp()

	elseif sync == syncName.boneConstructs and self.db.profile.boneconstructs then
		self:BoneConstructs()
	end
end


--Phase 1
function module:Mc(rest)
	self:Ability("mc"):ClickBar(rest..L["bar_mc"], timer.mcDur, icon.mc, rest, L["spell_mc"], true, color.mc)
	self:Ability("mc", rest):Message(rest..L["msg_mc"], "Urgent", false, nil, false)

	if playerClass == "MAGE" or playerClass == "WARLOCK" then
		self:Ability("mc", rest):WarningSign(icon.mc, 1)
		self:Ability("mc", rest):Sound("Info")
	end

	if self.db.profile.icon and self:SetRaidTargetForPlayer(rest, 4) then
		-- in case the fade is missed
		self:ScheduleEvent("NefarianMcMark" .. rest, self.McMarkFade, timer.mcDur + 1, self, rest)
	end
end

-- the player's own mark comes back. Also called for every death in the raid: nothing
-- happens for a player this module did not mark.
function module:McMarkFade(player)
	self:CancelScheduledEvent("NefarianMcMark" .. player)
	self:RestorePreviousRaidTargetForPlayer(player)
end

function module:McFade(rest)
	self:RemoveBar(rest..L["bar_mc"])
	self:RemoveWarningSign(icon.mc)
end

function module:DrakonidCounter(rest)
	local dead = tonumber(rest)
	if not dead then return end

	dead = math.floor(dead)
	if dead > drakonidsDead then
		drakonidsDead = dead
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_addCounter"], drakonidsDead)
	end
	if dead >= drakonidsDeadMax then
		self:TriggerEvent("BigWigs_StopCounterBar", self, L["bar_addCounter"])
	end
end

function module:DrakonidColor(rest)
	if rest == "Red" and not redFound then
		redFound = true
		self:Ability("drakonidcolor"):Message(L["msg_red"], "Red", false, nil, false)

	elseif rest == "Blue" and not blueFound then
		blueFound = true
		self:Ability("drakonidcolor"):Message(L["msg_blue"], "Blue", false, nil, false)

	elseif rest == "Green" and not greenFound then
		greenFound = true
		self:Ability("drakonidcolor"):Message(L["msg_green"], "Green", false, nil, false)

	elseif rest == "Black" and not blackFound then
		blackFound = true
		self:Ability("drakonidcolor"):Message(L["msg_black"], "Magenta", false, nil, false)

	elseif rest == "Bronze" and not bronzeFound then
		bronzeFound = true
		self:Ability("drakonidcolor"):Message(L["msg_bronze"], "Yellow", false, nil, false)
	end
end

function module:LandingWarn(rest)
	self:Ability("landingparty"):Message(L["msg_landingParty"], "Important", false, nil, false)
	self:Ability("landingparty"):WarningSign(icon.phase, 1)
	self:Ability("landingparty"):Sound("Beware")
end

--Phase 2
-- from the start of a cast (or the pull) to the start of the next one
function module:VolleyBar()
	if phase ~= "phase1" or not self.db.profile.volley then return end
	self:Ability("volley"):Bar(L["bar_volley"], timer.volley, icon.volley, true, color.volley)
	self:Ability("volley"):Countdown(L["bar_volley"], timer.volley)
end

function module:LandingStart()
	phase = "phase2"
	self:RemoveBar(L["bar_volley"])
	self:Bar(L["bar_landingStart"], timer.landing, icon.phase, true, color.phase) -- no ability: it has no option
	self:Message(L["msg_landingStart"], "Important", false, nil, false) -- no ability: it has no option
	self:WarningSign(icon.phase, 1) -- no ability: it has no option
	self:Sound("Beware") -- no ability: it has no option
end

-- Bellowing Roar (22686): Spell.dbc 35 yd; BWL logs (802 feared) fear players up to
-- 34-36 yd from him. Kept on him from the landing, for ranged and healers only (like
-- Magmadar's fear): tanks and melee are always in it.
local roarArea = { shape = "circle", radius = 35, r = 0.6, g = 0.2, b = 0.8, fill = 0.05, edge = 0.7,
                   roles = { ranged = true, healer = true } }

-- OctoWoW: timed from his landing cast (22985, seen through nampower's SPELL_GO_OTHER), the
-- openers are steady. Our Chronicle logs (7 landings, Nov-Dec 2026) match the lebron fork's 11:
-- Veil of Shadow 18.4-18.6 s, Shadow Flame cast start 22.7-28.1 s, Bellowing Roar cast start
-- 30.5-33.2 s, first class call debuff 28.9-36.7 s.
local LANDING_CAST = 22985
local landing = { curse = {18.5, 18.5}, shadowFlame = {22.5, 28.3}, fear = {30.5, 33.2}, classCall = {28.5, 37} }

-- Listened for from the pull until he lands (it fires for every cast in range, out on the spell id first).
function module:WatchLandingCast(on)
	if not GetUnitField then return end
	if on then
		pcall(self.RegisterEvent, self, "SPELL_GO_OTHER", "LandingSpellGo")
	elseif self:IsEventRegistered("SPELL_GO_OTHER") then
		self:UnregisterEvent("SPELL_GO_OTHER")
	end
end

function module:LandingSpellGo(itemId, spellId, casterGuid)
	if spellId ~= LANDING_CAST then return end
	-- Nefarian by his GUID's creature entry (11583 = 0x2D3F)
	if type(casterGuid) ~= "string" or not string.find(string.upper(casterGuid), "^0XF130002D3F") then return end
	self:WatchLandingCast(false)
	-- shared, so raiders without nampower get the same timers
	self:Sync(syncName.landingCast)
end

function module:LandingCast()
	if landedAt > 0 and GetTime() - landedAt < 60 then return end
	landedAt = GetTime()
	phase = "phase2"
	self:RemoveBar(L["bar_volley"])
	-- replace whatever the yell may have started
	self:RemoveBar(L["bar_shadowFlameCd"])
	self:RemoveBar(L["bar_fearCd"])
	self:CancelDelayedBar(L["bar_fearSoon"])
	self:RemoveBar(L["bar_fearSoon"])
	self:CancelDelayedWarningSign(icon.berserker)
	self:CancelDelayedSound("RaidWarning")
	self:RemoveBar(L["bar_curseCd"])
	self:RemoveBar(L["bar_classCallFirst"])
	self:CancelDelayedMessage(L["msg_classCall_soon3"])
	self:LandingTimers(landing.shadowFlame, landing.fear, landing.curse, landing.classCall)
end

function module:LandingNow()
	self:KeepArea("roar", "Nefarian", roarArea)

	-- the landing cast already set the timers, more precisely than this yell can
	if landedAt > 0 and GetTime() - landedAt < 60 then return end

	local fearFirst = timer.fearFirstCd
	local classCallFirst = timer.classCallFirstCd
	self:LandingTimers({timer.shadowFlameFirstCd, timer.shadowFlameFirstCd}, {fearFirst, fearFirst},
		{timer.curseFirstCd, timer.curseFirstCd}, {classCallFirst, classCallFirst})
end

-- an interval bar for a range, a plain bar for an exact time
function module:RangeBar(key, text, range, ico, c)
	if range[1] == range[2] then
		self:Ability(key):Bar(text, range[1], ico, true, c)
	else
		self:Ability(key):IntervalBar(text, range[1], range[2], ico, true, c)
	end
end

-- each argument is {min, max} seconds from now
function module:LandingTimers(shadowFlame, fear, curse, classCall)
	if self.db.profile.shadowflame then
		self:RangeBar("shadowflame", L["bar_shadowFlameCd"], shadowFlame, icon.shadowFlame, color.shadowFlameCd)
	end

	if self.db.profile.fear then
		self:RangeBar("fear", L["bar_fearCd"], fear, icon.fear, color.fearCd)
		if fear[1] == fear[2] then
			self:Ability("fear"):DelayedBar(math.max(0, fear[1] - timer.fearSoon), L["bar_fearSoon"], timer.fearSoon, icon.fear, true, color.fearSoon)
		end

		if playerClass == "WARRIOR" then
			self:Ability("fear"):DelayedWarningSign(math.max(0, fear[1] - 3.5), icon.berserker, 1)
			self:Ability("fear"):DelayedSound(math.max(0, fear[1] - 3.5), "RaidWarning")
		end
	end

	if self.db.profile.curse then
		self:RangeBar("curse", L["bar_curseCd"], curse, icon.curse, color.curseCd)
	end

	if self.db.profile.classcall then
		self:RangeBar("classcall", L["bar_classCallFirst"], classCall, icon.classCall, color.classCallCd)
		self:Ability("classcall"):DelayedMessage(classCall[1] - 3, L["msg_classCall_soon3"], "Personal", false, nil, false)
	end
end

function module:FearWard()
	if phase == "phase2" then
		self:CancelDelayedWarningSign(icon.berserker)
		self:CancelDelayedSound("RaidWarning")

		self:Message(L["msg_fearWard"], "Positive", false, nil, false) -- no ability: it has no option
		self:WarningSign(icon.fearWard, 1) -- no ability: it has no option
	end
end
function module:FearWardFade()
	self:Message(L["msg_fearWardFade"]) -- no ability: it has no option
end

function module:Fear()
	self:RemoveBar(L["bar_fearCd"])
	self:CancelDelayedBar(L["bar_fearSoon"])
	self:RemoveBar(L["bar_fearSoon"])

	self:CancelDelayedWarningSign(icon.berserker)
	self:CancelDelayedSound("RaidWarning")

	self:Ability("fear"):Bar(L["bar_fearCast"], timer.fearCast, icon.fear, true, color.fearCast)
	self:Ability("fear"):Message(L["msg_fearCast"], "Urgent", false, nil, false)
	self:Ability("fear"):WarningSign(icon.fear, 0.7)
	self:Ability("fear"):Sound("Alarm")

	-- 9/4 calibration: fearCd is now a {min,max} range; use IntervalBar for the CD
	self:Ability("fear"):DelayedIntervalBar(timer.fearCast, L["bar_fearCd"], timer.fearCd[1], timer.fearCd[2], icon.fear, true, color.fearCd)
	self:Ability("fear"):DelayedBar(timer.fearCast + timer.fearCd[2], L["bar_fearSoon"], timer.fearSoon, icon.fear, true, color.fearSoon)

	if playerClass == "WARRIOR" then
		self:Ability("fear"):DelayedWarningSign(timer.fearCast + timer.fearCd[2] - 3.5, icon.berserker, 1)
		self:Ability("fear"):DelayedSound(timer.fearCast + timer.fearCd[2] - 3.5, "RaidWarning")
	end
end

function module:Curse(rest)
	self:RemoveBar(L["bar_curseCd"])

	self:Ability("curse"):DebuffBar("Veil of Shadow", rest, rest..L["bar_curseDur"], timer.curseDur, icon.curse, true, color.curseDur)

	self:AbilityFor("curse", rest, "curse"):Say("dispel"):Message(rest..L["msg_curse"], "Urgent", false, nil, false)
	self:AbilityFor("curse", rest, "curse"):Say("dispel"):Sound("Info")
	self:AbilityFor("curse", rest, "curse"):DebuffSign("Veil of Shadow", rest, icon.curse, timer.curseDur)

	--just delay the bar by 5sec to not clutter the screen
	self:Ability("curse"):DelayedIntervalBar(5, L["bar_curseCd"], timer.curseCd[1] - 5, timer.curseCd[2] - 5, icon.curse, true, color.curseCd)
end
function module:CurseFade(rest)
	self:RemoveBar(rest..L["bar_curseDur"])
	self:RemoveWarningSign(icon.curse)
end

-- Shaman class call: the shamans' totems turn into hostile "Corrupted <totem>" units
-- (logs: Corrupted Fire Nova Totem V, Healing Stream Totem V, Stoneskin Totem VI,
-- Windfury Totem III). They cast nothing visible, so they are marked as they appear.
local totemMarkOrder = {
	{ "Fire Nova", 8 },      -- Skull
	{ "Healing Stream", 7 }, -- Cross
	{ "Windfury", 6 },       -- Square
	{ "Stoneskin", 5 },      -- Moon
}
local spareTotemMarks = { 4, 3, 2, 1 }
local markedTotems = {} -- guid (or unit without one) -> true
local usedTotemMarks = {} -- mark -> true

local corruptedTotems = {
	"Corrupted Fire Nova Totem V", "Corrupted Healing Stream Totem V", "Corrupted Windfury Totem III",
	"Corrupted Stoneskin Totem VI", "Corrupted Totem",
}

function module:MarkTotem(guid, name, unit)
	local key = guid or unit
	if markedTotems[key] or not (IsRaidLeader() or IsRaidOfficer()) then return end
	local mark
	for _, entry in ipairs(totemMarkOrder) do
		if string.find(name, entry[1], 1, true) and not usedTotemMarks[entry[2]] then
			mark = entry[2]
			break
		end
	end
	if not mark then
		for _, m in ipairs(spareTotemMarks) do
			if not usedTotemMarks[m] then mark = m break end
		end
	end
	if not mark then return end
	local ok = pcall(SetRaidTarget, unit, mark)
	if ok then
		markedTotems[key] = true
		usedTotemMarks[mark] = true
	end
end

function module:StartTotemMarks()
	if not self.db.profile.totemmarks then return end
	markedTotems = {}
	usedTotemMarks = {}
	self:OnCreatureAppear("totems", corruptedTotems, "MarkTotem", timer.classCallDur + 2)
end

function module:ClassCall(class)
	if not class then return end
	class = string.upper(class)
	if not L[class] then return end
	if class == "SHAMAN" then
		self:StartTotemMarks()
	end

	local now = GetTime()

	if currentClassA and (now - classCallTime < 4) then
		-- Within 4 seconds of first class call: handle dual class call
		if class == currentClassA or class == currentClassB then
			return
		end

		currentClassB = class

		if L["msg_classCall_" .. currentClassB] then
			self:Ability("classcall"):Message(L["msg_classCall_" .. currentClassB], "Positive", false, nil, false)
		end

		self:RemoveBar(string.format(L["bar_classCallSingle"], L[currentClassA]))
		self:RemoveBar(string.format(L["bar_classCallPair"], L[currentClassA], L[currentClassB]))

		local elapsed = now - classCallTime
		local remaining = timer.classCallDur - elapsed
		if remaining < 1 then remaining = 1 end

		if playerClass == currentClassB then
			self:YourClassCall(remaining)
		end

		self:Ability("classcall"):Bar(string.format(L["bar_classCallPair"], L[currentClassA], L[currentClassB]), remaining, icon.classCall, true, color.classCallDur)
		self:Ability("classcall"):Countdown(string.format(L["bar_classCallPair"], L[currentClassA], L[currentClassB]), remaining)
	else
		-- If previous call was still active, clean up its bars
		if currentClassA then
			self:RemoveBar(string.format(L["bar_classCallSingle"], L[currentClassA]))
			if currentClassB then
				self:RemoveBar(string.format(L["bar_classCallPair"], L[currentClassA], L[currentClassB]))
			end
		end

		currentClassA = class
		currentClassB = nil
		classCallTime = now

		self:RemoveBar(L["bar_classCallFirst"])
		self:CancelDelayedMessage(L["msg_classCall_soon3"])

		if L["msg_classCall_" .. currentClassA] then
			self:Ability("classcall"):Message(L["msg_classCall_" .. currentClassA], "Positive", false, nil, false)
		end

		if playerClass == currentClassA then
			self:YourClassCall(timer.classCallDur)
		end

		self:Ability("classcall"):Bar(string.format(L["bar_classCallSingle"], L[currentClassA]), timer.classCallDur, icon.classCall, true, color.classCallDur)
		self:Ability("classcall"):Countdown(string.format(L["bar_classCallSingle"], L[currentClassA]), timer.classCallDur)

		-- The next call comes 24-35 s after this one, before this one's 30 s are over in 40 % of
		-- the gaps: its window bar starts now (a "Soon" bar from +30 s came too late).
		self:RemoveBar(L["bar_classCallCd"])
		self:Ability("classcall"):IntervalBar(L["bar_classCallCd"], timer.classCallCd[1], timer.classCallCd[2], icon.classCall, true, color.classCallCd)
		self:Ability("classcall"):DelayedMessage(timer.classCallCd[1] - 3, L["msg_classCall_soon3"], "Personal", false, nil, false)
	end
end

-- Only for the called class: what to do, as a message, a red bar for the rest of the call
-- and a warning sign (long and loud when your own actions hurt the raid or you).
local dangerousClassCall = { PRIEST = true, SHAMAN = true, MAGE = true, WARRIOR = true, DRUID = true }

function module:YourClassCall(duration)
	local you = L["you_classCall_" .. playerClass]
	if not you then
		self:Ability("classcall"):Sound("Beware")
		self:Ability("classcall"):WarningSign(icon[playerClass] or icon.classCall, 2, true, L["warn_classCall"])
		return
	end
	self:Ability("classcall"):Message(you, "Personal", false, nil, false)
	self:Ability("classcall"):Bar(string.format(L["bar_youClassCall"], you), duration, icon[playerClass] or icon.classCall, true, "Red")
	if dangerousClassCall[playerClass] then
		self:Ability("classcall"):WarningSign(icon[playerClass] or icon.classCall, 6, true, you)
		self:Ability("classcall"):Sound("Alarm")
	else
		self:Ability("classcall"):WarningSign(icon[playerClass] or icon.classCall, 3, true, you)
		self:Ability("classcall"):Sound("Beware")
	end
end

function module:WildPolymorph(rest)
	self:Ability("wildpolymorph"):DebuffBar("Wild Polymorph", rest, rest..L["bar_wildPolymorph"], timer.wildPolymorph, icon.wildPolymorph, true, color.wildPolymorph)
	
	self:AbilityFor("wildpolymorph", rest, "magic"):Say("dispel"):Message(rest..L["msg_wildPolymorph"], "Urgent", false, nil, false)
	self:AbilityFor("wildpolymorph", rest, "magic"):Say("dispel"):Sound("Info")
	self:AbilityFor("wildpolymorph", rest, "magic"):WarningSign(icon.wildPolymorph, 0.7)
end
function module:WildPolymorphFade(rest)
	self:RemoveBar(rest..L["bar_wildPolymorph"])
end

function module:CorruptedHealing()
	self:Ability("corruptedhealing"):Message(L["msg_corruptedHealing"])
end

function module:LowHp()
	lowHp = true
	
	self:Ability("boneconstructs"):Message(L["msg_lowHp"], "Attention", false, nil, false)
	self:Ability("boneconstructs"):Sound("Alert")
end

function module:BoneConstructs()
	self:Ability("boneconstructs"):Message(L["msg_boneConstructs"], "Attention", false, nil, false)
	self:Ability("boneconstructs"):WarningSign(icon.boneConstructs, 1)
	self:Ability("boneconstructs"):Sound("Beware")
end

function module:TailLash()
	self:Ability("taillash"):Message(L["msg_tailLash"], "Personal", false, nil, false)
	self:Ability("taillash"):WarningSign(icon.tailLash, timer.tailLash)
end

function module:ParryYou()
	self:Ability("parry"):WarningSign(icon.parry, 0.7)
	self:Ability("parry"):Message(L["msg_parryYou"], "Personal", false, nil, false)
	self:Ability("parry"):Sound("Info")
end

function module:Test()
	BigWigs:ToggleActive(true)
	self:Engage()

	local player = UnitName("player")
	local raid1 = UnitName("raid1") or "Raid1"
	local classTrigger = L["trigger_classCall_Priest"]
	if playerClass == "WARRIOR" then
		classTrigger = L["trigger_classCall_Warrior"]
	elseif playerClass == "MAGE" then
		classTrigger = L["trigger_classCall_Mage"]
	elseif playerClass == "WARLOCK" then
		classTrigger = L["trigger_classCall_Warlock"]
	elseif playerClass == "HUNTER" then
		classTrigger = L["trigger_classCall_Hunter"]
	elseif playerClass == "ROGUE" then
		classTrigger = L["trigger_classCall_Rogue"]
	elseif playerClass == "DRUID" then
		classTrigger = L["trigger_classCall_Druid"]
	elseif playerClass == "PALADIN" then
		classTrigger = L["trigger_classCall_Paladin"]
	elseif playerClass == "SHAMAN" then
		classTrigger = L["trigger_classCall_Shaman"]
	end

	local events = {
		-- Phase 1 Engage & Drakonids
		{ time = 1, func = function()
			local msg = "Let the games begin!"
			print("Test: " .. msg)
			self:CHAT_MSG_MONSTER_YELL(msg)
		end },
		{ time = 3, func = function()
			local msg = "Chromatic Drakonid dies."
			print("Test: Drakonid kill (1/42)")
			self:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
		end },
		{ time = 5, func = function()
			local msg = raid1 .. " is afflicted by Shadow Command"
			print("Test: MC - " .. msg)
			self:Event(msg)
		end },
		{ time = 8, func = function()
			local msg = "Shadow Command fades from " .. raid1 .. "."
			print("Test: MC fade - " .. msg)
			self:Event(msg)
		end },

		-- Phase 2 Landing
		{ time = 10, func = function()
			local msg = "Well done, my minions. The mortals' courage begins to wane! Now, let's see how they contend with the true Lord of Blackrock Spire!!!"
			print("Test: Nefarian Landing - " .. msg)
			self:CHAT_MSG_MONSTER_YELL(msg)
		end },
		{ time = 14, func = function()
			local msg = "BURN! You wretches! BURN!"
			print("Test: Nefarian Landing Breath - " .. msg)
			self:CHAT_MSG_MONSTER_YELL(msg)
		end },

		-- Shadow Flame & Fear
		{ time = 17, func = function()
			local msg = "Nefarian begins to cast Shadow Flame."
			print("Test: Shadow Flame cast - " .. msg)
			self:Event(msg)
		end },
		{ time = 19, func = function()
			local msg = "Nefarian's Shadow Flame hits " .. raid1 .. " for 4200 Fire damage."
			print("Test: Shadow Flame hit - " .. msg)
			self:Event(msg)
		end },
		{ time = 22, func = function()
			local msg = "Nefarian begins to cast Bellowing Roar."
			print("Test: Bellowing Roar - " .. msg)
			self:Event(msg)
		end },
		{ time = 26, func = function()
			local msg = player .. " is afflicted by Veil of Shadow."
			print("Test: Veil of Shadow - " .. msg)
			self:Event(msg)
		end },

		-- Class Call (calls player's own class!)
		{ time = 29, func = function()
			print("Test: Class Call - " .. classTrigger)
			self:CHAT_MSG_MONSTER_YELL(classTrigger)
		end },
		{ time = 31, func = function()
			local dualTrigger = (playerClass == "PRIEST" and L["trigger_classCall_Druid"]) or L["trigger_classCall_Priest"]
			print("Test: Dual Class Call (2nd class) - " .. dualTrigger)
			self:CHAT_MSG_MONSTER_YELL(dualTrigger)
		end },

		-- Phase 3 Bone Constructs
		{ time = 35, func = function()
			local msg = "Impossible! Rise my minions! Serve your master once more!"
			print("Test: Bone Constructs (Phase 3) - " .. msg)
			self:CHAT_MSG_MONSTER_YELL(msg)
		end },

		-- End of Test
		{ time = 40, func = function()
			print("Test: Disengage")
			module:Disengage()
		end },
	}

	for i, event in ipairs(events) do
		self:ScheduleEvent("NefarianTest" .. i, event.func, event.time)
	end

	self:Message(module.translatedName .. " test started", "Positive") -- no ability: the test
	return true
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	drakonidsSelfCount = keep("drakonidsSelfCount", drakonidsSelfCount)
	drakonidsDead = keep("drakonidsDead", drakonidsDead)
	lowHp = keep("lowHp", lowHp)
	phase = keep("phase", phase)
	redFound = keep("redFound", redFound)
	blueFound = keep("blueFound", blueFound)
	greenFound = keep("greenFound", greenFound)
	blackFound = keep("blackFound", blackFound)
	bronzeFound = keep("bronzeFound", bronzeFound)
	currentClassA = keep("currentClassA", currentClassA)
	currentClassB = keep("currentClassB", currentClassB)
	classCallTime = keep("classCallTime", classCallTime, "time")
	landedAt = keep("landedAt", landedAt, "time")
	mcNames = keep("mcNames", mcNames, "time")
	lastMcDamage = keep("lastMcDamage", lastMcDamage, "time")
	markedTotems = keep("markedTotems", markedTotems)
	usedTotemMarks = keep("usedTotemMarks", usedTotemMarks)
end)
