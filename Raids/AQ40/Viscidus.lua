local module, L = BigWigs:ModuleDeclaration("Viscidus", "Ahn'Qiraj")
module.revision = 30067
module.enabletrigger = module.translatedName
module.toggleoptions = { "volley", "toxin", "freezestages", "freezecount", "pokecount", "glob", "bosskill" }
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	volley = "bar sign for:poison",
	toxin = "message sound sign",
	freezestages = "message sound sign",
	freezecount = "bar",
	pokecount = "bar",
	glob = "bar",
}

L:RegisterTranslations("enUS", function()
	return {
		cmd = "Viscidus",

		volley_cmd = "volley",
		volley_name = "Poison Volley Alert",
		volley_desc = "Warn for Poison Volley",

		toxin_cmd = "toxin",
		toxin_name = "Standing in Toxin Cloud Alert",
		toxin_desc = "Warn if you are standing in a toxin cloud",

		freezestages_cmd = "freezestages",
		freezestages_name = "Freezing States Alert",
		freezestages_desc = "Warn for the different frozen states",

		freezecount_cmd = "freezecount",
		freezecount_name = "Count Frost Damage",
		freezecount_desc = "Count the quantity of Frost hits to freeze Viscidus",

		pokecount_cmd = "pokecount",
		pokecount_name = "Count Poke Damage",
		pokecount_desc = "Count the quantity of physical hits to shatter Viscidus",

		glob_cmd = "glob",
		glob_name = "Glob Death Counter",
		glob_desc = "Counts the Globs as they die",


		trigger_volley = "afflicted by Poison Bolt Volley.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
		bar_volley = "Poison Bolt Volley",

		trigger_toxin = "You are afflicted by Toxin.", --CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
		msg_toxin = "Move from Toxin Cloud!",
		trigger_toxinFade = "Toxin fades from you.", --CHAT_MSG_SPELL_AURA_GONE_OTHER",

		trigger_frostDmg = "Frost damage", --CHAT_MSG_SPELL_SELF_DAMAGE // CHAT_MSG_SPELL_PARTY_DAMAGE // CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE
		trigger_chilledDmg = "gains Chilled", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
		trigger_wintersChill = "gains Winter's Chill", --CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
		bar_frostDmg = "Frost hits remaining",

		trigger_pokeYou = "hit Viscidus for", --CHAT_MSG_COMBAT_SELF_HITS
		trigger_pokeOther = "hits Viscidus for", --CHAT_MSG_COMBAT_PARTY_HITS // CHAT_MSG_COMBAT_FRIENDLYPLAYER_HITS
		trigger_pokeCritYou = "crit Viscidus for", --CHAT_MSG_COMBAT_SELF_HITS
		trigger_pokeCritOther = "crits Viscidus for", --CHAT_MSG_COMBAT_PARTY_HITS // CHAT_MSG_COMBAT_FRIENDLYPLAYER_HITS
		trigger_pokeSpell = " [hc]r?its? Viscidus for %d+%.", --CHAT_MSG_SPELL_SELF_DAMAGE // CHAT_MSG_SPELL_PARTY_DAMAGE // CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE, physical: no school after the number
		bar_poke = "Pokes remaining",

		trigger_slow = " begins to slow!", --CHAT_MSG_RAID_BOSS_EMOTE
		trigger_freezing = " is freezing up!", --CHAT_MSG_RAID_BOSS_EMOTE
		trigger_frozen = " is frozen solid!", --CHAT_MSG_RAID_BOSS_EMOTE
		trigger_crack = " begins to crack!", --CHAT_MSG_RAID_BOSS_EMOTE
		trigger_shatter = " looks ready to shatter!", --CHAT_MSG_RAID_BOSS_EMOTE

		msg_slow = "Freeze Count: 100 / 200",
		msg_freezing = "Freeze Count: 150 / 200",
		msg_frozen = "Freeze Count: 200 / 200 - Frozen, poke him!",
		msg_crack = "Poke Count: 50 / 150",
		msg_shatter = "Poke Count: 100 / 150",

		bar_glob = "Globs remaining",
	}
end)


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Viscidus",

    volley_cmd = "volley",
    volley_name = "毒箭齐射警报",
    volley_desc = "毒箭齐射出现时进行警告",

    toxin_cmd = "toxin",
    toxin_name = "站在毒云中警报",
    toxin_desc = "站在毒云中时进行警告",

    freezestages_cmd = "freezestages",
    freezestages_name = "冰冻状态警报",
    freezestages_desc = "不同冰冻状态时进行警告",
    
    freezecount_cmd = "freezecount",
    freezecount_name = "计算冰霜伤害",
    freezecount_desc = "计算冰霜伤害击中维希度斯的次数以冻结它",
    
    pokecount_cmd = "pokecount",
    pokecount_name = "计算戳击伤害",
    pokecount_desc = "计算物理伤害击中维希度斯的次数以使其粉碎",
    
    glob_cmd = "glob",
    glob_name = "水珠死亡计数器",
    glob_desc = "计数水珠的死亡次数",


    trigger_volley = "受到了毒箭之雨效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE // CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE
    bar_volley = "毒箭齐射",
    
    trigger_toxin = "你受到了剧毒效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    msg_toxin = "远离毒云！",
    trigger_toxinFade = "剧毒效果从你身上消失了。",--CHAT_MSG_SPELL_AURA_GONE_OTHER",

    trigger_frostDmg = "冰霜伤害",--CHAT_MSG_SPELL_SELF_DAMAGE // CHAT_MSG_SPELL_PARTY_DAMAGE // CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE
    trigger_chilledDmg = "获得冰冻",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    trigger_wintersChill = "获得深冬之寒",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
    bar_frostDmg = "剩余冰霜击中次数",
    
    trigger_pokeYou = "击中维希度斯",--CHAT_MSG_COMBAT_SELF_HITS
    trigger_pokeOther = "击中维希度斯",--CHAT_MSG_COMBAT_PARTY_HITS // CHAT_MSG_COMBAT_FRIENDLYPLAYER_HITS
    trigger_pokeCritYou = "击中维希度斯",--CHAT_MSG_COMBAT_SELF_HITS
    trigger_pokeCritOther = "击中维希度斯",--CHAT_MSG_COMBAT_PARTY_HITS // CHAT_MSG_COMBAT_FRIENDLYPLAYER_HITS
    trigger_pokeSpell = "维希度斯造成%d+点伤害",--CHAT_MSG_SPELL_SELF_DAMAGE // CHAT_MSG_SPELL_PARTY_DAMAGE // CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE
    bar_poke = "剩余戳击次数",
    
    trigger_slow = "开始变慢！",--CHAT_MSG_RAID_BOSS_EMOTE
    trigger_freezing = "冻僵了！",--CHAT_MSG_RAID_BOSS_EMOTE
    trigger_frozen = "冻成固体了！",--CHAT_MSG_RAID_BOSS_EMOTE
    trigger_crack = "开始破裂！",--CHAT_MSG_RAID_BOSS_EMOTE
    trigger_shatter = "看起来就要崩溃了！",--CHAT_MSG_RAID_BOSS_EMOTE
    
    msg_slow = "冻结计数：100 / 200",
    msg_freezing = "冻结计数：150 / 200",
    msg_frozen = "冻结计数：200 / 200 - 已冻结，赶快戳击它！",
    msg_crack = "戳击计数：50 / 150",
    msg_shatter = "戳击计数：100 / 150",
    
    bar_glob = "剩余水珠数量",
} end )
local timer = {
	frozen = 15,
	volley = { 10, 15 },
	toxin = 10,
}
local icon = {
	volley = "Spell_Nature_CorrosiveBreath",
	toxin = "Spell_Nature_AbolishMagic",
	frostDmg = "spell_frost_frostbolt02",
	poke = "inv_sword_04",
	glob = "Ability_creature_poison_06",
}
local color = {
	volley = "Green",
	frostDmg = "Cyan",
	poke = "Red",
	glob = "Black",
}
local syncName = {
	volley = "ViscidusVolley" .. module.revision,
	slow = "ViscidusSlow" .. module.revision,
	freezing = "ViscidusFreezing" .. module.revision,
	frozen = "ViscidusFrozen" .. module.revision,
	crack = "ViscidusCrack" .. module.revision,
	shatter = "ViscidusShatter" .. module.revision,
}

local frostDmgCount = 0
local pokeCount = 0
local globDeathCount = 0
local checkPhysical = nil
local checkFrost = nil
local globsSeen = nil

local maxFreezeCount = 200
local maxPokeCount = 150
-- The server makes one glob for each whole 5% of the health he has when he explodes (boss_viscidus.cpp:
-- uint32(GetHealthPercent() / 5)), 20 at most; below 5% he dies. The client is sent his health, or that percent
-- rounded down: the same number of globs. 18, as most logs have at the first explosion, if his health was never seen.
local UNKNOWN_GLOBS = 18
local bossPercent = nil -- the last one seen while he was alive
local globTotal = nil -- of this explosion

-- The server counts every physical hit, abilities too, and tells 50 (crack) and 100 (shatter): the
-- count goes to these numbers with the emotes, what the combat log doesn't show is caught up there.
--[[ Physical analysis
-- vMangos shows --
local crackCount = 50
local shatterCount = 100
local explodeCount = 150

-- Log analysis shows --
176	entries
109	hit / crit
132	hit / crit + abilities
117	hit / crit + deep wounds proc
140	hit / crit + abilities + deep wounds proc
	
109	hit / crit
23	abilities
8	deep wounds proc
4	wands
3	afflictions
15	frostbolt
3	lightning bolt
3	electric discharge
5	dream herald dot
1	life steal
1	dragonbreath chili
1	arcane shot
]]--

--[[Frost analysis
-- vMangos shows --
local slowCount = 100
local freezingCount = 150
local frozenCount = 200

-- Log analysis shows --
5	"gains Winter's Chill",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
1	"gains Chilled",--CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS
193 "Frost damage",--CHAT_MSG_SPELL_XXX_DAMAGE

199 total, close enough, wonder what is the 1 missing...
]]--

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug

	self:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE")--trigger_slow...

	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_volley, trigger_toxin
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--trigger_volley
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_volley

	self:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE", "Event")--trigger_frostDmg, trigger_pokeSpell
	self:RegisterEvent("CHAT_MSG_SPELL_PARTY_DAMAGE", "Event")--trigger_frostDmg, trigger_pokeSpell
	self:RegisterEvent("CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_frostDmg, trigger_pokeSpell
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", "Event")--trigger_chilledDmg, trigger_wintersChill

	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_toxinFade

	self:RegisterEvent("CHAT_MSG_COMBAT_SELF_HITS", "CheckPhysical")--trigger_pokeYou trigger_pokeCritYou
	self:RegisterEvent("CHAT_MSG_COMBAT_PARTY_HITS", "CheckPhysical")--trigger_pokeOther, trigger_pokeCritOther
	self:RegisterEvent("CHAT_MSG_COMBAT_FRIENDLYPLAYER_HITS", "CheckPhysical")--trigger_pokeOther, trigger_pokeCritOther

	self:ThrottleSync(8, syncName.volley)
	self:ThrottleSync(5, syncName.slow)
	self:ThrottleSync(5, syncName.freezing)
	self:ThrottleSync(5, syncName.frozen)
	self:ThrottleSync(5, syncName.crack)
	self:ThrottleSync(5, syncName.shatter)
end

function module:OnSetup()
	self:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
end

function module:OnEngage()
	frostDmgCount = 0
	pokeCount = 0
	globDeathCount = 0
	checkPhysical = nil
	checkFrost = true
	globsSeen = nil
	bossPercent = nil
	globTotal = nil

	self:WatchCreature("ViscidusHealth", module.translatedName, { health = "BossHealth" })

	if self.db.profile.freezecount then
		self:Ability("freezecount"):StartBar("BigWigs_StartCounterBar", L["bar_frostDmg"], maxFreezeCount, "Interface\\Icons\\" .. icon.frostDmg, true, color.frostDmg)
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_frostDmg"], frostDmgCount)
	end

	if self.db.profile.volley then
		self:Volley()
	end
end

function module:OnDisengage()
end

--(the server shows him dead when he explodes: not his health)
function module:BossHealth(boss)
	if not boss.dead and boss.percent and boss.percent > 0 then
		bossPercent = boss.percent
	end
end

--how many globs this explosion makes: known with the first glob, before one that dies takes 5% of his health
function module:CountGlobs()
	if not globTotal then
		globTotal = bossPercent and math.max(1, math.floor(bossPercent / 5)) or UNKNOWN_GLOBS
	end
	return globTotal
end

function module:CHAT_MSG_COMBAT_HOSTILE_DEATH(msg)
	BigWigs:CheckForBossDeath(msg, self)

	if (BigWigs:IsMobDeath(msg, "Glob of Viscidus")) then
		self:Glob()
	end
end

function module:CHAT_MSG_RAID_BOSS_EMOTE(msg, sender)
	if string.find(msg, L["trigger_slow"]) then
		self:Sync(syncName.slow)
	elseif string.find(msg, L["trigger_freezing"]) then
		self:Sync(syncName.freezing)
	elseif string.find(msg, L["trigger_frozen"]) then
		self:Sync(syncName.frozen)
	elseif string.find(msg, L["trigger_crack"]) then
		self:Sync(syncName.crack)
	elseif string.find(msg, L["trigger_shatter"]) then
		self:Sync(syncName.shatter)
	end
end

function module:Event(msg)
	if string.find(msg, L["trigger_volley"]) then
		self:Sync(syncName.volley)

	elseif msg == L["trigger_toxin"] and self.db.profile.toxin then
		self:Toxin()
	elseif msg == L["trigger_toxinFade"] then
		self:ToxinFade()

	elseif string.find(msg, L["trigger_frostDmg"]) or string.find(msg, L["trigger_chilledDmg"]) or string.find(msg, L["trigger_wintersChill"]) then
		if checkFrost == true then
			self:FrostDmg()
		end

	elseif checkPhysical == true and string.find(msg, L["trigger_pokeSpell"]) then
		self:Poke(pokeCount + 1)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.volley and self.db.profile.volley then
		self:Volley()
	elseif sync == syncName.slow then
		self:Slow()
	elseif sync == syncName.freezing then
		self:Freezing()
	elseif sync == syncName.frozen then
		self:Frozen()
	elseif sync == syncName.crack then
		self:Crack()
	elseif sync == syncName.shatter then
		self:Shatter()
	end
end


function module:Volley()
	self:Ability("volley"):IntervalBar(L["bar_volley"], timer.volley[1], timer.volley[2], icon.volley, true, color.volley)

	self:AbilityFor("volley", nil, "poison"):WarningSign(icon.volley, 0.7)
end

function module:Toxin()
	self:Ability("toxin"):Say("move"):UnderYou(L["msg_toxin"], nil, "Personal")
	self:Ability("toxin"):Say("move"):Sound("Info")
	self:Ability("toxin"):DebuffSign("Toxin", UnitName("player"), icon.toxin, timer.toxin)
end

function module:ToxinFade()
	self:RemoveWarningSign(icon.toxin)
end



function module:Slow()
	pokeCount = 0
	globDeathCount = 0

	if self.db.profile.freezestages then
		self:Ability("freezestages"):Message(L["msg_slow"], "Attention", false, nil, false)
	end
end

function module:Freezing()
	if self.db.profile.freezestages then
		self:Ability("freezestages"):Message(L["msg_freezing"], "Attention", false, nil, false)
	end
end

function module:Frozen()
	checkPhysical = true
	checkFrost = false
	globsSeen = nil
	globTotal = nil

	frostDmgCount = 0

	self:ScheduleEvent("ViscidusThaw", self.Thaw, timer.frozen, self)

	self:TriggerEvent("BigWigs_StopCounterBar", self, L["bar_frostDmg"])

	if self.db.profile.pokecount then
		self:Ability("pokecount"):StartBar("BigWigs_StartCounterBar", L["bar_poke"], maxPokeCount, "Interface\\Icons\\" .. icon.poke, true, color.poke)
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_poke"], pokeCount)
	end

	if self.db.profile.freezestages then
		self:Ability("freezestages"):Message(L["msg_frozen"], "Attention", false, nil, false)
		self:Ability("freezestages"):WarningSign(icon.poke, 0.7)
	end
end

--He thaws after 15 s when he wasn't shattered: the server counts the frost hits from 0 again.
function module:Thaw()
	if globsSeen then return end

	checkPhysical = false
	checkFrost = true
	frostDmgCount = 0
	pokeCount = 0

	self:TriggerEvent("BigWigs_StopCounterBar", self, L["bar_poke"])
	self:StartFostDmgBar()
end

function module:Crack()
	if checkPhysical == true then
		self:Poke(50)
	end

	if self.db.profile.freezestages then
		self:Ability("freezestages"):Message(L["msg_crack"], "Attention", false, nil, false)
	end
end

--on shatter emote, start looking for the globs, then for Viscidus coming back
function module:Shatter()
	if checkPhysical == true then
		self:Poke(100)
	end

	if self.db.profile.freezestages then
		self:Ability("freezestages"):Message(L["msg_shatter"], "Attention", false, nil, false)
	end

	if self:IsWatchingCreatures("ViscidusShattered") then return end -- (told twice)
	globsSeen = nil
	self:OnCreatureAppear("ViscidusShattered", { "Glob of Viscidus", "Viscidus" }, "Appears")
end

--After the shatter emote: the first living glob that comes starts the glob section (no more
--physical hits counted). Viscidus himself, gone while the globs live (the server hides him),
--then back, starts the frost section. He is still there for a while when the globs come: only
--his coming back counts.
function module:Appears(guid, name)
	if name == "Glob of Viscidus" then
		if not globsSeen then
			globsSeen = true
			checkPhysical = false
			checkFrost = false -- (shattered in the last moment, after Thaw)
			self:CancelScheduledEvent("ViscidusThaw")
			self:StartGlobBar()
		end
	elseif globsSeen then
		self:CancelCreatureAppear("ViscidusShattered")
		self:StartFostDmgBar()
		checkFrost = true
	end
end

--glob section, remove the poke bar, start the glob bar
function module:StartGlobBar()
	self:TriggerEvent("BigWigs_StopCounterBar", self, L["bar_poke"])
	self:TriggerEvent("BigWigs_StopCounterBar", self, L["bar_frostDmg"])

	if self.db.profile.glob then
		self:Ability("glob"):StartBar("BigWigs_StartCounterBar", L["bar_glob"], self:CountGlobs(), "Interface\\Icons\\"..icon.glob, true, color.glob)
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_glob"], globDeathCount)
	end
end

--frost section, remove glob bar, start frost bar
function module:StartFostDmgBar()
	self:TriggerEvent("BigWigs_StopCounterBar", self, L["bar_glob"])

	if self.db.profile.freezecount then
		self:Ability("freezecount"):StartBar("BigWigs_StartCounterBar", L["bar_frostDmg"], maxFreezeCount, "Interface\\Icons\\" .. icon.frostDmg, true, color.frostDmg)
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_frostDmg"], frostDmgCount)
	end
end



--update frost bar on frost dmg
function module:FrostDmg()
	frostDmgCount = frostDmgCount + 1
	
	if self.db.profile.freezecount then
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_frostDmg"], frostDmgCount)
	end
end

--update poke bar on poke damage
function module:CheckPhysical(msg)
	if checkPhysical == true then
		if string.find(msg, L["trigger_pokeYou"]) or string.find(msg, L["trigger_pokeCritYou"]) or string.find(msg, L["trigger_pokeOther"]) or string.find(msg, L["trigger_pokeCritOther"]) then
			self:Poke(pokeCount + 1)
		end
	end
end

function module:Poke(count)
	pokeCount = count
	if self.db.profile.pokecount then
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_poke"], pokeCount)
	end
end

--update glob bar on glob death
function module:Glob()
	self:CountGlobs()
	globDeathCount = globDeathCount + 1
	
	if self.db.profile.glob then
		self:TriggerEvent("BigWigs_SetCounterBar", self, L["bar_glob"], globDeathCount)
	end
end

-- after a /reload in the fight (Reload.lua)
module:KeepOnReload(function(keep)
	frostDmgCount = keep("frostDmgCount", frostDmgCount)
	pokeCount = keep("pokeCount", pokeCount)
	globDeathCount = keep("globDeathCount", globDeathCount)
	checkPhysical = keep("checkPhysical", checkPhysical)
	checkFrost = keep("checkFrost", checkFrost)
	globsSeen = keep("globsSeen", globsSeen)
	bossPercent = keep("bossPercent", bossPercent)
	globTotal = keep("globTotal", globTotal)
end)
