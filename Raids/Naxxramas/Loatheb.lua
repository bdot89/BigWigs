
local module, L = BigWigs:ModuleDeclaration("Loatheb", "Naxxramas")
local buffName -- was an accidental global

module.revision = 30028 -- in the names of its syncs: a new number would cut it off from the older versions
module.enabletrigger = module.translatedName
module.toggleoptions = {"doom", "curse", "spore", "groups", "debuff", "corruptedmind", -1, "healers", "healturn", "healwhisper", "healchannel", -1, "consumable", "graphic", "sound", "bosskill"}
module.defaultDB = {
	healwhisper = false,
	healchannel = false,
}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	doom = "bar message sound countdown",
	curse = "bar message sound countdown",
	spore = "bar countdown",
	debuff = "sign",
	corruptedmind = "bar sign countdown",
	healturn = "message sound",
}

L:RegisterTranslations("enUS", function() return {
	cmd = "Loatheb",

	doom_cmd = "doom",
	doom_name = "Inevitable Doom Alert",
	doom_desc = "Warn for Inevitable Doom",

	curse_cmd = "curse",
	curse_name = "Remove Curse Alert",
	curse_desc = "Warn when curses are removed from Loatheb",

	spore_cmd = "spore",
	spore_name = "Spore Alert",
	spore_desc = "Warn for Spores",

	debuff_cmd = "debuff",
	debuff_name = "Spore Debuff",
	debuff_desc = "Show icon when your spore debuff is running out",

	groups_cmd = "groups",
	groups_name = "Spore groups",
	groups_desc = "Disable to show group numbers on spore timer (7 Group tactic)",
	
	corruptedmind_cmd = "corruptedmind",
	corruptedmind_name = "Your own Corrupted Mind Timer",
	corruptedmind_desc = "Timer for your own Corrupted Mind debuff",
	
	
	doombar = "Inevitable Doom %d",
	doomwarn = "Inevitable Doom %d! %d sec to next!",
	doomwarn5sec = "Inevitable Doom %d in 5 sec!",
	doomtrigger = "afflicted by Inevitable Doom.",

	cursewarn = "Curses removed! RENEW CURSES",
	cursebar = "Remove Curse",
	cursetrigger  = "Loatheb's Curse (.+) is removed.",

	doomtimerbar = "Doom every 15sec",
	doomtimerwarn = "Doom timerchange in %s seconds!",
	doomtimerwarnnow = "Inevitable Doom now happens every 15sec!",

	bar_corruptedMind = "Your Corrupted Mind",
	bar_corruptedMindFirst = "Corrupted Mind",

	healers_cmd = "healers",
	healers_name = "Healer rotation: list",
	healers_desc = "Show the list of the healers, whose turn it is and how long each one can't heal. For the healers of the rotation, the raid leader and the assistants. The raid leader or an assistant sets the order with /bwheal.",

	healturn_cmd = "healturn",
	healturn_name = "Healer rotation: your turn",
	healturn_desc = "Tell you when it is your turn to heal, and when you are the next one.",

	healwhisper_cmd = "healwhisper",
	healwhisper_name = "Healer rotation: whisper the healers (A)",
	healwhisper_desc = "Whisper to each healer when it is their turn and when they are the next one, for those without Big Wigs. Raid leader and assistants, only one of you should turn it on.",

	healchannel_cmd = "healchannel",
	healchannel_name = "Healer rotation: announce in a channel (A)",
	healchannel_desc = "Say who healed and who is next in a chat channel, chosen with /bwheal channel <name>. Raid leader and assistants, only one of you should turn it on.",

	heal_yourturn = "Your turn: heal!",
	heal_getready = "Get ready: you heal after %s",
	heal_whisperturn = "Loatheb: your turn, heal now!",
	heal_whispernext = "Loatheb: get ready, you heal after %s.",
	heal_said = "%s healed, next: %s",
	heal_neworder = "Healer rotation of %s: %s",
	heal_yournumber = "You are number %d of %d in the healer rotation",
	heal_cleared = "%s cleared the healer rotation.",
	heal_none = "No healer rotation yet.",
	heal_title = "Healer rotation",
	heal_now = "NOW",
	heal_next = "Next",
	heal_ready = "Ready",
	heal_dead = "Dead",
	heal_offline = "Offline",
	heal_absent = "Away",
	heal_closed = "The list of the healers is closed. /bwheal show brings it back.",
	heal_current = "Healer rotation: %s",
	heal_rights = "Only the raid leader and the assistants can change the healer rotation.",
	heal_notinraid = "Not in the raid, left out: %s",
	heal_toomany = "At most %d healers: the others are left out.",
	heal_channelis = "The healer rotation is announced in the channel %s.",
	heal_nochannel = "You are not in the channel %s. Join it, or choose another one with /bwheal channel <name>.",
	heal_usage = "/bwheal Name1 Name2 Name3 sets the order. /bwheal auto: every healer of the raid. /bwheal add <name>, remove <name> (or your target), clear, say (in raid chat), show, hide, channel <name>.",
	
	--sporewarn = "Spore spawned",
	sporebar = "Next Spore %d",
	sporebar_group = "Next Spore - Group %d",

	fungalBloom = "Fungal Bloom",

	--LoathebTactical
	graphic_cmd = "graphic",
	graphic_name = "Graphical Icons",
	graphic_desc = "When checked shows graphical icons",

	sound_cmd = "sound",
	sound_name = "Sound Effects",
	sound_desc = "When checked plays sound effects",

	consumable_cmd = "consumable",
	consumable_name = "Do NOT warn raid to use consumables (A)",
	consumable_desc = "When check does NOT warn raid to use consambles over raidwarn. Requires Assistance (A)",

	shadowpot = "-- Drink Shadow Protection Potion ! --",
	bandage = "-- Use your bandages ! --",
	wrtorhs = "-- Healthstone or Whipper Root Tuber ! --",
	shadowpotandbandage = "-- Drink Shadow Protection Potion and Bandage ! --",
	noconsumable = "-- No Consumable at this time ! --",

	soundshadowpot = "Interface\\Addons\\BigWigs\\Sounds\\potion.wav",
	soundbandage = "Interface\\Addons\\BigWigs\\Sounds\\bandage.wav",
	soundwrtorhs = "Interface\\Addons\\BigWigs\\Sounds\\healthstone.wav",
	soundshadowpotandbandage = "Interface\\Addons\\BigWigs\\Sounds\\potionandbandage.wav",

} end )

L:RegisterTranslations("esES", function() return {
	--cmd = "Loatheb",

	--doom_cmd = "doom",
	doom_name = "Alerta de Condena inevitable",
	doom_desc = "Avisa para Condena inevitable",

	--curse_cmd = "curse",
	curse_name = "Alerta de Deshacer maldición",
	curse_desc = "Avisa cuando las maldiciones son quitadas de Loatheb",

	--spore_cmd = "spore",
	spore_name = "Alerta de Espora",
	spore_desc = "Avisa para Esporas",

	--debuff_cmd = "debuff",
	debuff_name = "Debuff de Espora",
	debuff_desc = "Muestra cuando casi desaparezca el debuff de espora",

	--groups_cmd = "groups",
	groups_name = "Grupos de Espora",
	groups_desc = "Desactiva para mostrar el número del grupo con temporizadores para esporas (Táctica de 7 grupos)",


	doombar = "Condena inevitable %d",
	doomwarn = "¡Condena inevitable %d! %d segundos hasta la próxima!",
	doomwarn5sec = "¡Condena inevitable %d en 5 segundos!",
	doomtrigger = "afligido por Fatalidad inevitable.",

	cursewarn = "¡Maldiciones quitadas! RENOVA MALDICIÓNES!",
	cursebar = "Deshacer maldición",
	--cursetrigger = "Loatheb's Chains of Ice is removed.",
	cursetrigger  = "Maldición de Loatheb (.+) is removed.",


	doomtimerbar = "Condena cada 15 segundos",
	doomtimerwarn = "¡Cambio del Temporizador de Condena en %s segundos!",
	doomtimerwarnnow = "¡Condena inevitable pasa cada 15sec!",

	--sporewarn = "Spore spawned",
	sporebar = "Próxima Espora",

	corruptedmind_name = "Temporizador de tu Mente corrupta",
	corruptedmind_desc = "Temporizador de tu propio perjuicio Mente corrupta",
	bar_corruptedMind = "Tu Mente corrupta",
	bar_corruptedMindFirst = "Mente corrupta",

	healers_name = "Rotación de sanadores: lista",
	healers_desc = "Muestra la lista de los sanadores, a quién le toca y cuánto tiempo no puede sanar cada uno. Para los sanadores de la rotación, el líder de banda y los ayudantes. El líder de banda o un ayudante fija el orden con /bwheal.",
	healturn_name = "Rotación de sanadores: tu turno",
	healturn_desc = "Te avisa cuando te toca sanar y cuando eres el siguiente.",
	healwhisper_name = "Rotación de sanadores: susurrar a los sanadores (A)",
	healwhisper_desc = "Susurra a cada sanador cuando le toca y cuando es el siguiente, para los que no tienen Big Wigs. Líder de banda y ayudantes, solo uno debería activarlo.",
	healchannel_name = "Rotación de sanadores: anunciar en un canal (A)",
	healchannel_desc = "Dice quién ha sanado y quién es el siguiente en un canal de chat, elegido con /bwheal channel <nombre>. Líder de banda y ayudantes, solo uno debería activarlo.",

	heal_yourturn = "Tu turno: ¡sana!",
	heal_getready = "Prepárate: sanas después de %s",
	heal_whisperturn = "Loatheb: te toca, ¡sana ahora!",
	heal_whispernext = "Loatheb: prepárate, sanas después de %s.",
	heal_said = "%s ha sanado, siguiente: %s",
	heal_neworder = "Rotación de sanadores de %s: %s",
	heal_yournumber = "Eres el número %d de %d en la rotación de sanadores",
	heal_cleared = "%s ha borrado la rotación de sanadores.",
	heal_none = "Todavía no hay rotación de sanadores.",
	heal_title = "Rotación de sanadores",
	heal_now = "AHORA",
	heal_next = "Sigue",
	heal_ready = "Listo",
	heal_dead = "Muerto",
	heal_offline = "Desc.",
	heal_absent = "Ausente",
	heal_closed = "La lista de los sanadores está cerrada. /bwheal show la vuelve a mostrar.",
	heal_current = "Rotación de sanadores: %s",
	heal_rights = "Solo el líder de banda y los ayudantes pueden cambiar la rotación de sanadores.",
	heal_notinraid = "No están en la banda, omitidos: %s",
	heal_toomany = "Como máximo %d sanadores: los demás se omiten.",
	heal_channelis = "La rotación de sanadores se anuncia en el canal %s.",
	heal_nochannel = "No estás en el canal %s. Únete a él o elige otro con /bwheal channel <nombre>.",
	heal_usage = "/bwheal Nombre1 Nombre2 Nombre3 fija el orden. /bwheal auto: todos los sanadores de la banda. /bwheal add <nombre>, remove <nombre> (o tu objetivo), clear, say (en el chat de banda), show, hide, channel <nombre>.",

	-- Loatheb Tactical

	--graphic_cmd = "graphic",
	graphic_name = "Iconos Gráficos",
	graphic_desc = "Muestra los iconos gráficos cuando esté marcado",

	--sound_cmd = "sound",
	sound_name = "Efectos de Sonido",
	sound_desc = "Reproduce efectos de sonido cuando esté marcado",

	--consumable_cmd = "consumable",
	consumable_name = "No avisar la banda de usar consumibles (A)",
	consumable_desc = "No avisa la banda de usar consumibles por Advertencia de la Banda cuando esté marcado. Requiere Asistente (A)",

	shadowpot = "-- ¡ Toma Poción de Protección contra las Sombras ! --",
	bandage = "-- ¡ Usa las vendajes ! --",
	wrtorhs = "-- ¡ Piedra de Salud o Tubérculo de blancoria ! --",
	shadowpotandbandage = "-- ¡ Toma Poción de Protección contra las Sombras y Venda ! --",
	noconsumable = "-- ¡ No usa Consumibles por ahora ! --",

} end )

local LoathebDebuff = CreateFrame( "GameTooltip", "LoathebDebuff", nil, "GameTooltipTemplate" );
LoathebDebuff:Hide()
LoathebDebuff:SetFrameStrata("TOOLTIP")
LoathebDebuff:SetOwner(WorldFrame, "ANCHOR_NONE")


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "Loatheb",

	doom_cmd = "doom",
    doom_name = "必然厄运警报",
    doom_desc = "必然厄运出现时进行警告",

    curse_cmd = "curse",
    curse_name = "厄运爆炸警报",
    curse_desc = "必然厄运爆炸时进行警告",

	spore_cmd = "spore",
    spore_name = "孢子警报",
    spore_desc = "孢子生成时进行警告",

	debuff_cmd = "debuff",
    debuff_name = "孢子效果",
    debuff_desc = "当你的孢子效果即将消失时显示图标",

	groups_cmd = "groups",
    groups_name = "孢子分组",
    groups_desc = "关闭以在孢子计时器上显示分组编号（7组战术）",
	
	corruptedmind_cmd = "堕落心灵开始",
    corruptedmind_name = "个人堕落心灵计时器",
    corruptedmind_desc = "你的堕落心灵减益效果的计时器",
	
	
    doombar = "必然厄运 %d",
    doomwarn = "必然厄运%d！距下一次%d秒！",
    doomwarn5sec = "5秒后必然厄运%d！",
    doomtrigger = "受到了必然的厄运效果的影响。",

	cursewarn = "下一次喷毒！",
    cursebar = "毒性光环",
    cursetrigger  = "受到了毒性光环效果的影响。",

	doomtimerbar = "每15秒一次厄运（狂暴）",
    doomtimerwarn = "厄运计时器在 %s 秒后改变！",
    doomtimerwarnnow = "必然厄运现在每15秒发生一次！",

    bar_corruptedMind = "你的堕落心灵倒计时",
	bar_corruptedMindFirst = "堕落心灵",

	healers_name = "治疗轮换：列表",
	healers_desc = "显示治疗者列表：轮到谁，以及每人还有多久不能治疗。只对轮换中的治疗者、团队领袖和助理显示。团队领袖或助理用 /bwheal 设定顺序。",
	healturn_name = "治疗轮换：轮到你",
	healturn_desc = "轮到你治疗时，以及你是下一个时提醒你。",
	healwhisper_name = "治疗轮换：密语治疗者（A）",
	healwhisper_desc = "轮到某位治疗者或其为下一个时发送密语，用于没有 Big Wigs 的玩家。需要团队领袖或助理，只应由一人开启。",
	healchannel_name = "治疗轮换：在频道中通报（A）",
	healchannel_desc = "在聊天频道中通报谁已治疗以及下一个是谁，用 /bwheal channel <名称> 选择频道。需要团队领袖或助理，只应由一人开启。",

	heal_yourturn = "轮到你了：快治疗！",
	heal_getready = "准备：%s 之后轮到你治疗",
	heal_whisperturn = "洛欧塞布：轮到你了，快治疗！",
	heal_whispernext = "洛欧塞布：准备，%s 之后轮到你治疗。",
	heal_said = "%s 已治疗，下一个：%s",
	heal_neworder = "%s 设定的治疗轮换：%s",
	heal_yournumber = "你在治疗轮换中是第 %d 位（共 %d 位）",
	heal_cleared = "%s 清除了治疗轮换。",
	heal_none = "还没有治疗轮换。",
	heal_title = "治疗轮换",
	heal_now = "现在",
	heal_next = "下一个",
	heal_ready = "就绪",
	heal_dead = "死亡",
	heal_offline = "离线",
	heal_absent = "不在",
	heal_closed = "治疗者列表已关闭。输入 /bwheal show 重新显示。",
	heal_current = "治疗轮换：%s",
	heal_rights = "只有团队领袖和助理可以更改治疗轮换。",
	heal_notinraid = "不在团队中，已忽略：%s",
	heal_toomany = "最多 %d 位治疗者：其余的已忽略。",
	heal_channelis = "治疗轮换将在频道 %s 中通报。",
	heal_nochannel = "你不在频道 %s 中。请加入该频道，或用 /bwheal channel <名称> 选择其他频道。",
	heal_usage = "/bwheal 名字1 名字2 名字3 设定顺序。/bwheal auto：团队中所有治疗者。/bwheal add <名字>、remove <名字>（或你的目标）、clear、say（团队聊天）、show、hide、channel <名称>。",
	
	--sporewarn = "Spore spawned",
    sporebar = "下一个孢子 %d",
    sporebar_group = "下一孢子 - 分组 %d",

	fungalBloom = "蘑菇花",

	--LoathebTactical
	graphic_cmd = "graphic",
    graphic_name = "图形标志",
    graphic_desc = "选中后显示图形标志",

	sound_cmd = "sound",
    sound_name = "声效",
    sound_desc = "选中后播放声效",

	consumable_cmd = "consumable",
    consumable_name = "不警告团队使用消耗品（A）",
    consumable_desc = "选中后不通过团队警告来提示使用消耗品。需要助理权限（A）",

    shadowpot = "-- 喝暗抗！ --",
    bandage = "-- 使用绷带！ --",
    wrtorhs = "-- 喝糖水茶/吃糖！ --",
    shadowpotandbandage = "-- 喝暗抗并用绷带！ --",
    noconsumable = "-- 现在不用消耗品！ --",

	soundshadowpot = "Interface\\Addons\\BigWigs\\Sounds\\potion.wav",
	soundbandage = "Interface\\Addons\\BigWigs\\Sounds\\bandage.wav",
	soundwrtorhs = "Interface\\Addons\\BigWigs\\Sounds\\healthstone.wav",
	soundshadowpotandbandage = "Interface\\Addons\\BigWigs\\Sounds\\potionandbandage.wav",

} end )
local timer = {
	softEnrage = 300,
	firstDoom = 120,
	doomLong = 30,
	doomShort = 15,
	doom = 0, -- this variable will be changed during the encounter
	spore = 13,
	firstCurse = 5,
	curse = 30,
	getNextSpore = 20,
	corruptedMindFirst = 5,
	corruptedMind = 60,
}
local icon = {
	softEnrage = "Spell_Shadow_UnholyFrenzy",
	doom = "Spell_Shadow_NightOfTheDead",
	spore = "Ability_TheBlackArrow",
	sieni = "Interface\\AddOns\\BigWigs\\Textures\\sieni",
	curse = "Spell_Holy_RemoveCurse",
	corruptedMind = "spell_shadow_auraofdarkness", -- the lock on heals
	corruptedMindFirst = "spell_shadow_curseoftounges", -- the aura that puts it
}
local color = {
	corruptedMind = "Cyan",
}
local syncName = {
	doom = "LoathebDoom"..module.revision,
	curse = "LoathebRemoveCurse"..module.revision,
}
local consumableslist = {L["shadowpot"],L["noconsumable"],L["bandage"],L["wrtorhs"],L["shadowpotandbandage"],L["noconsumable"],L["bandage"],L["noconsumable"],L["wrtorhs"]}

-- Corrupted Mind is two debuffs of the same name, so the sentences of the combat log can't tell them
-- apart. Loatheb puts the first on every healer 5 s after the pull and again every 10 s: harmless by
-- itself, it only waits for a heal (29185, 29194, 29196, 29198). The heal then puts the second: no
-- heal nor cure for 60 s. That one is the lock, known by its number, or by its icon without SuperWoW.
local LOCKS = { [29184] = true, [29195] = true, [29197] = true, [29199] = true }

-- The healer rotation (issue #224).
-- The syncs have a name of their own, with the version of their format: older versions of Big Wigs do
-- nothing with a name they don't know.
local healSync = {
	order = "LoathebHealOrder1",	-- <"set" or "answer"> <number of the order> <name,name,name> ("-": none)
	ask = "LoathebHealAsk1",
	lock = "LoathebHealLock1",	-- <name>: this healer can't heal for 60 s from now
}
local MAX_HEALERS = 15 -- what fits in a sync
local ORDER_KEPT = 12 * 3600 -- seconds: an older order is that of another raid
local healOrder = {} -- names, in their order
local heal = { locks = {} } -- the fight: see ResetHealing
local healState, healUnit = {}, {} -- name -> what is read of them at each check
local healUnitsAt
local healFrame -- the list on the screen
local ear = {} -- hears the syncs of the order when the module is off, too (before the boss)
AceLibrary("AceEvent-2.0"):embed(ear)

local numSpore = 0 -- how many spores have been spawned
local numDoom = 0 -- how many dooms have been casted

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_BREAK_AURA", "CurseEvent")
	
	-- 2: Doom and SporeSpawn versioned up because of the sync including the
	-- doom/spore count now, so we don't hold back the counter.
	self:ThrottleSync(10, syncName.doom)
	self:ThrottleSync(5, syncName.curse)
	self:ThrottleSync(30, healSync.lock)
	ear:AskOrder()
	self:ShowHealers()

	self.consumableseq = 0

	self.frameIcon = CreateFrame("Frame",nil,UIParent)

	self.frameIcon:SetFrameStrata("MEDIUM")
	self.frameIcon:SetWidth(100)
	self.frameIcon:SetHeight(100)
	self.frameIcon:SetAlpha(0.6)

	self.frameTexture = self.frameIcon:CreateTexture(nil,"BACKGROUND")

	self.frameTexture:SetTexture(nil)
	self.frameTexture:SetAllPoints(self.frameIcon)

	self.frameIcon:Hide()

	self.frameIcon2 = CreateFrame("Frame",nil,UIParent)

	self.frameIcon2:SetFrameStrata("MEDIUM")
	self.frameIcon2:SetWidth(100)
	self.frameIcon2:SetHeight(100)
	self.frameIcon2:SetAlpha(0.6)

	self.frameTexture2 = self.frameIcon2:CreateTexture(nil,"BACKGROUND")

	self.frameTexture2:SetTexture(nil)
	self.frameTexture2:SetAllPoints(self.frameIcon2)

	self.frameIcon2:Hide()

end

function module:OnSetup()
	self.consumableseq = 0
	numSpore = 0 -- how many spores have been spawned
	numDoom = 0 -- how many dooms have been casted
	timer.doom = timer.firstDoom
	self:ResetHealing()

	self.frameIcon:Hide()
	self.frameIcon2:Hide()
end

function module:OnEngage()
	if self.db.profile.doom then
		self:Ability("doom"):Bar(L["doomtimerbar"], timer.softEnrage, icon.softEnrage, true, "White")
		self:Ability("doom"):Countdown(L["doomtimerbar"], timer.softEnrage)
		self:Ability("doom"):DelayedMessage(timer.softEnrage - 60, string.format(L["doomtimerwarn"], 60), "Attention")
		self:Ability("doom"):DelayedMessage(timer.softEnrage - 30, string.format(L["doomtimerwarn"], 30), "Attention")
		self:Ability("doom"):DelayedMessage(timer.softEnrage - 10, string.format(L["doomtimerwarn"], 10), "Urgent")
		self:Ability("doom"):DelayedMessage(timer.softEnrage - 5, string.format(L["doomtimerwarn"], 5), "Important")
		self:Ability("doom"):DelayedMessage(timer.softEnrage, L["doomtimerwarnnow"], "Important")

		self:Ability("doom"):Bar(string.format(L["doombar"], numDoom + 1), timer.doom, icon.doom, true, "Red")
		self:Ability("doom"):DelayedMessage(timer.doom - 5, string.format(L["doomwarn5sec"], numDoom + 1), "Urgent")
	end
	if self.db.profile.corruptedmind then
		self:Ability("corruptedmind"):Bar(L["bar_corruptedMindFirst"], timer.corruptedMindFirst, icon.corruptedMindFirst, true, "Black")
		self:Ability("corruptedmind"):Countdown(L["bar_corruptedMindFirst"], timer.corruptedMindFirst)
	end
	if self.db.profile.curse then
		self:Ability("curse"):Bar(L["cursebar"], timer.firstCurse, icon.curse, true, "Blue")
		self:Ability("curse"):Countdown(L["cursebar"], timer.firstCurse)
	end

	self:Spore()
	self:ScheduleRepeatingEvent("bwloathebspore", self.Spore, timer.spore, self)
	self:ScheduleRepeatingEvent("bwLoathebCheckDebuff", self.CheckDebuff, 0.5, self)
	self:ScheduleRepeatingEvent("bwLoathebHealing", self.CheckHealing, 0.1, self)
	self:ScheduleEvent("bwLoathebHealStart", self.StartHealing, timer.corruptedMindFirst, self)
end

function module:OnDisengage()
	self.frameIcon:Hide()
	self.frameIcon2:Hide()
end

function module:Event( msg )
	if string.find(msg, L["doomtrigger"]) then
		self:Sync(syncName.doom .. " " .. tostring(numDoom + 1))
	end
end

function module:CurseEvent( msg )
	if string.find(msg, L["cursetrigger"]) then
		self:Sync(syncName.curse)
	end
end

function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.doom and rest then
		self:Doom(rest)
		rest = tonumber(rest)
		if rest == (self.consumableseq + 1) then
			self:ScheduleEvent("bwloathebconsumable "..tostring(self.consumableseq), self.ConsumableWarning, 11, self)
			self.consumableseq = self.consumableseq + 1
		end
	elseif sync == syncName.curse then
		self:Curse()
	elseif sync == healSync.lock then
		self:HeardLock(nick)
	end
end

function module:Doom(syncNumDoom)
	syncNumDoom = tonumber(syncNumDoom)
	if syncNumDoom then
		if syncNumDoom == (numDoom + 1) then
			numDoom = numDoom + 1
			-- 30 s to the next one, 15 s from the 7th on (soft enrage, about 5 min after the pull)
			timer.doom = numDoom >= 7 and timer.doomShort or timer.doomLong
			if self.db.profile.doom then
				self:Ability("doom"):Message(string.format(L["doomwarn"], numDoom, timer.doom), "Important")
			end
			if self.db.profile.doom then
				self:Ability("doom"):Bar(string.format(L["doombar"], numDoom + 1), timer.doom, icon.doom, true, "Red")
				self:Ability("doom"):DelayedMessage(timer.doom - 5, string.format(L["doomwarn5sec"], numDoom + 1), "Urgent")
			end
		end
	end
end

function module:Curse()
	if self.db.profile.curse then
		self:Ability("curse"):Message(L["cursewarn"], "Important")
		self:Ability("curse"):Bar(L["cursebar"], timer.curse, icon.curse, true, "Blue")
		self:Ability("curse"):Countdown(L["cursebar"], timer.curse)
	end
end

function module:Spore()
	numSpore = numSpore + 1

	if self.db.profile.spore then
		--self:Message(string.format(L["sporewarn"], numSpore), "Important")
		if not self.db.profile.groups then
			self:Ability("spore"):Bar(string.format(L["sporebar_group"], numSpore), timer.spore, icon.spore, true, "Green")
			self:Ability("spore"):Countdown(string.format(L["sporebar_group"], numSpore), timer.spore)
			if numSpore == 7 then
				numSpore = 0
			end
		else
			self:Ability("spore"):Bar(string.format(L["sporebar"], numSpore), timer.spore, icon.spore, true, "Green")
			self:Ability("spore"):Countdown(string.format(L["sporebar"], numSpore), timer.spore)
		end
	end
end

function module:CheckDebuff()
	if self.db.profile.debuff then
		local debuff = strlower(L["fungalBloom"])
		local tooltip=LoathebDebuff;
		local textleft1=getglobal(tooltip:GetName().."TextLeft1");

		for i=0, 15 do
			local id = GetPlayerBuff(i,"HARMFUL")
			tooltip:SetOwner(UIParent, "ANCHOR_NONE");
			tooltip:SetPlayerBuff(id);
			buffName = textleft1:GetText();
			tooltip:Hide();
			if ( buffName and strfind(strlower(buffName), debuff )) then
				local timeleft = GetPlayerBuffTimeLeft(id)
				if timeleft < timer.getNextSpore then
					if self:Ability("debuff"):Wants("sign") then
						self:TriggerEvent("BigWigs_ShowWarningSign", icon.sieni, timer.getNextSpore, nil, nil, self) -- asked for just above (Wants)
					end
				elseif timeleft > timer.getNextSpore then
					self:TriggerEvent("BigWigs_HideWarningSign", icon.sieni, nil, self)
				end
			elseif ( buffName==nil ) then
				break;
			end
		end
	end
end

function module:ConsumableWarning()
	if consumableslist[self.consumableseq] then
		if not self.db.profile.consumable then
			BigWigs:SendChat(consumableslist[self.consumableseq], "RAID_WARNING")
			BigWigs:SendChat(consumableslist[self.consumableseq], "SAY")
		end
		if self.db.profile.graphic then
			if consumableslist[self.consumableseq] == L["shadowpot"] then
				self.frameTexture:SetTexture("Interface\\Icons\\INV_Potion_23") --greater shadow protection
				self.frameTexture2:SetTexture(nil)
			elseif consumableslist[self.consumableseq] == L["bandage"] then
				self.frameTexture:SetTexture("Interface\\Icons\\INV_Misc_Bandage_12") -- heavy runecloth
				self.frameTexture2:SetTexture(nil)
			elseif consumableslist[self.consumableseq] == L["wrtorhs"] then
				self.frameTexture:SetTexture("Interface\\Icons\\INV_Stone_04") -- healthstone
				--self.frameTexture2:SetTexture("Interface\\Icons\\INV_Misc_Food_55") -- whipper root
			elseif consumableslist[self.consumableseq] == L["shadowpotandbandage"] then
				self.frameTexture:SetTexture("Interface\\Icons\\INV_Potion_23") --greater shadow protection
				self.frameTexture2:SetTexture("Interface\\Icons\\INV_Misc_Bandage_12") -- heavy runecloth
			elseif consumableslist[self.consumableseq] == L["noconsumable"] then
				self.frameTexture:SetTexture(nil)
				self.frameTexture2:SetTexture(nil)
			end
			self.frameIcon.texture = self.frameTexture
			self.frameTexture:SetTexCoord(0.0,1.0,0.0,1.0)
			self.frameIcon:SetPoint("CENTER",200,100)
			self.frameIcon:Show()

			self.frameIcon2.texture = self.frameTexture2
			self.frameTexture2:SetTexCoord(0.0,1.0,0.0,1.0)
			self.frameIcon2:SetPoint("CENTER",200,0)
			self.frameIcon2:Show()

			self:ScheduleEvent(function() -- not kept: they hide its two icons, gone with the interface
				self.frameIcon:Hide()
				self.frameIcon2:Hide()
			end, 5)
		end
		if self.db.profile.sound then
			if consumableslist[self.consumableseq] == L["shadowpot"] then
				PlaySoundFile(L["soundshadowpot"])
			elseif consumableslist[self.consumableseq] == L["bandage"] then
				PlaySoundFile(L["soundbandage"])
			elseif consumableslist[self.consumableseq] == L["wrtorhs"] then
				PlaySoundFile(L["soundwrtorhs"])
			elseif consumableslist[self.consumableseq] == L["shadowpotandbandage"] then
				PlaySoundFile(L["soundshadowpotandbandage"])
			end
		end
	end
end

------------------------------
--   Corrupted Mind: locks  --
------------------------------

-- is this unit locked out of healing? Any unit in sight, at least 160 yards away (tried in game)
local function isLocked(unit)
	for i = 1, 16 do
		local texture, _, _, id = UnitDebuff(unit, i)
		if not texture then return false end
		if type(id) == "number" then
			if LOCKS[id] then return true end
		elseif string.find(string.lower(texture), icon.corruptedMind, 1, true) then
			return true
		end
	end
	return false
end

-- seconds left of the player's own lock; nil when the client doesn't tell
local function ownTimeLeft()
	for i = 0, 15 do
		local id = GetPlayerBuff(i, "HARMFUL")
		if not id or id < 0 then return nil end
		local texture = GetPlayerBuffTexture(id)
		if texture and string.find(string.lower(texture), icon.corruptedMind, 1, true) then
			local left = GetPlayerBuffTimeLeft(id)
			return left and left > 0 and left <= timer.corruptedMind and left or nil
		end
	end
end

-- the player's own lock: its bar, whatever the rotation
local function checkOwnLock(self, now)
	local locked = isLocked("player")
	-- (still there after its end: a new one, put at the very moment the last one ended)
	if locked and (not heal.ownEnds or now > heal.ownEnds + 1) then
		local left = ownTimeLeft() or timer.corruptedMind
		heal.ownEnds = now + left
		if self.db.profile.corruptedmind then
			self:Ability("corruptedmind"):Bar(L["bar_corruptedMind"], left, icon.corruptedMind, true, color.corruptedMind)
			self:Ability("corruptedmind"):Countdown(L["bar_corruptedMind"], left)
		end
		-- (for those who are too far to see it)
		if healOrder[1] and left > timer.corruptedMind - 5 then self:Sync(healSync.lock .. " " .. UnitName("player")) end
	elseif not locked and heal.ownEnds then
		heal.ownEnds = nil
		self:RemoveBar(L["bar_corruptedMind"])
		if self.db.profile.corruptedmind and not UnitIsDeadOrGhost("player") then
			self:Ability("corruptedmind"):WarningSign(icon.corruptedMind, 0.7)
		end
	end
end

------------------------------
--    The healer rotation   --
------------------------------
-- Everyone reads the same things on the healers of the list (dead, offline, locked), so everyone finds
-- the same turn without a word: also for the healers without Big Wigs. The syncs only carry the order,
-- and the locks of those too far to be seen.
--
-- heal.locks[name] = { ends, seen (read on them), unsure (there when we came: its end is not known) }
-- heal.last: the last one who healed in their turn. heal.cur: whose turn it is. heal.next: the one after

function module:ResetHealing()
	for key in pairs(heal) do heal[key] = nil end
	heal.locks = {}
end

local function indexOf(name)
	for i, other in ipairs(healOrder) do
		if other == name then return i end
	end
end

-- who heals after `after`: the first one able to, else the one who is able to the soonest. Never `but`.
local function pick(after, but)
	local count, start = table.getn(healOrder), after and indexOf(after) or 0
	local soonest, ends
	for i = 1, count do
		local name = healOrder[math.mod(start + i - 1, count) + 1]
		if name ~= but then
			if healState[name] == "ready" then return name end
			local lock = heal.locks[name]
			if healState[name] == "locked" and lock and not lock.unsure and (not ends or lock.ends < ends - .5) then
				soonest, ends = name, lock.ends
			end
		end
	end
	return soonest
end

local function findTurn()
	if not heal.cur or healState[heal.cur] ~= "ready" then heal.cur = pick(heal.last) end
	heal.next = heal.cur and pick(heal.cur, heal.cur)
end

-- One of them healed. In their turn, or the next one a little early (whose turn it was may well be
-- away): the turn goes on after them. Anyone else: the turn stays, and they are passed over if they
-- are still locked when theirs comes.
local function healed(self, name)
	if heal.cur and name ~= heal.cur and name ~= heal.next then return end
	heal.last, heal.cur = name, nil
	findTurn()
	if name == UnitName("player") then heal.told = nil end
	heal.whispered = nil
	self:AnnounceHeal(name)
end

local function findUnits(now)
	if healUnitsAt and now - healUnitsAt < 1 and now >= healUnitsAt then return end
	healUnitsAt = now
	for name in pairs(healUnit) do healUnit[name] = nil end
	for i = 1, GetNumRaidMembers() do
		local name = UnitName("raid" .. i)
		if name then healUnit[name] = "raid" .. i end
	end
	healUnit[UnitName("player")] = "player"
end

local function readHealer(name, now, first)
	local unit, lock = healUnit[name], heal.locks[name]
	if unit and UnitName(unit) ~= name then unit = nil end -- (the raid changed: found again within a second)
	local fresh
	if unit and UnitIsConnected(unit) and isLocked(unit) then
		if not lock or now > lock.ends + 1 and not lock.unsure then
			fresh = not first
			lock = { ends = now + timer.corruptedMind, unsure = first or nil }
			heal.locks[name] = lock
		end
		lock.seen = true
	-- (gone much too early: out of sight, for only death takes it off before its end)
	elseif lock and (now > lock.ends or lock.seen and (lock.unsure or now > lock.ends - 3) or unit and UnitIsDeadOrGhost(unit)) then
		heal.locks[name], lock = nil, nil
	end
	if not unit then healState[name] = "absent"
	elseif not UnitIsConnected(unit) then healState[name] = "offline"
	elseif UnitIsDeadOrGhost(unit) then healState[name] = "dead"
	else healState[name] = lock and "locked" or "ready" end
	return fresh
end

function module:CheckHealing()
	local now = GetTime()
	checkOwnLock(self, now)
	if not healOrder[1] then return end
	findUnits(now)
	local fresh
	for _, name in ipairs(healOrder) do
		if readHealer(name, now, not heal.read) or heal.heard and heal.heard[name] then
			fresh = fresh or {}
			fresh[name] = true
		end
	end
	heal.read, heal.heard = true, nil
	if fresh then
		-- (several at once: in the order of the rotation)
		local count, start = table.getn(healOrder), indexOf(heal.cur) or 1
		for i = 0, count - 1 do
			local name = healOrder[math.mod(start + i - 1, count) + 1]
			if fresh[name] then healed(self, name) end
		end
	end
	findTurn()
	if heal.started then
		self:TellTurn()
		self:WhisperTurn()
	end
end

-- a healer says they are locked: for who can't see it on them
function module:HeardLock(name)
	if name == UnitName("player") or not indexOf(name) or not self.engaged then return end
	local lock, now = heal.locks[name], GetTime()
	if lock and not lock.unsure and lock.ends - now > timer.corruptedMind / 2 then return end
	if not (lock and lock.unsure) then
		heal.heard = heal.heard or {}
		heal.heard[name] = true
	end
	heal.locks[name] = { ends = now + timer.corruptedMind }
end

-- Corrupted Mind is there: from now on a heal has a price
function module:StartHealing()
	heal.started = true
end

function module:TellTurn()
	local me = UnitName("player")
	if heal.cur == me then
		if heal.told ~= "turn" and healState[me] == "ready" then
			heal.told = "turn"
			if self.db.profile.healturn then
				self:Ability("healturn"):OnYou(L["heal_yourturn"], nil, "Positive", true)
			end
		end
	elseif heal.next == me and heal.cur then
		if not heal.told then
			heal.told = "next"
			if self.db.profile.healturn then
				self:Ability("healturn"):Message(string.format(L["heal_getready"], heal.cur), "Attention", true)
			end
		end
	else
		heal.told = nil -- (someone ahead of them is back, or they died)
	end
end

------------------------------
--    Said to the others    --
------------------------------
-- (off by default)

local function rankOf(player)
	if GetNumRaidMembers() == 0 then return BigWigs:InTestMode() and player == UnitName("player") and 2 or 0 end
	for i = 1, GetNumRaidMembers() do
		local name, rank = GetRaidRosterInfo(i)
		if name == player then return rank end
	end
	return 0
end
local function hasRights(player)
	return (rankOf(player or UnitName("player")) or 0) > 0
end

function module:WhisperTurn()
	if not self.db.profile.healwhisper or not heal.cur or healState[heal.cur] ~= "ready" then return end
	if heal.whispered == heal.cur or not hasRights() then return end
	heal.whispered = heal.cur
	local me = UnitName("player")
	if heal.cur ~= me then BigWigs:SendChat(L["heal_whisperturn"], "WHISPER", nil, heal.cur) end
	if heal.next and heal.next ~= me then BigWigs:SendChat(string.format(L["heal_whispernext"], heal.cur), "WHISPER", nil, heal.next) end
end

function module:AnnounceHeal(name)
	if not self.db.profile.healchannel or not heal.cur or not hasRights() then return end
	local channel = BigWigs.db.char.loathebChannel
	local number = channel and GetChannelName(channel) or 0
	if number > 0 then
		BigWigs:SendChat(string.format(L["heal_said"], name, heal.cur), "CHANNEL", nil, number)
	elseif not heal.noChannel then
		heal.noChannel = true
		BigWigs:Print(string.format(L["heal_nochannel"], channel or "?"))
	end
end

------------------------------
--         The list         --
------------------------------
-- For the healers of the rotation, the raid leader and the assistants: from the moment the module is on
-- (the boss is targeted) until it is off, and for who has just set the order.

local WIDTH, HEADER, ROW = 170, 20, 16
local GREEN, YELLOW, RED, SOFT, GREY = { .25, 1, .38 }, { 1, .82, 0 }, { 1, .35, .27 }, { .59, .86, .59 }, { .55, .55, .55 }

local function newText(frame, size, justify)
	local text = frame:CreateFontString(nil, "OVERLAY")
	text:SetFont((GameFontNormal:GetFont()), size)
	text:SetShadowColor(0, 0, 0, 1)
	text:SetShadowOffset(.8, -.8)
	text:SetJustifyH(justify)
	return text
end

local function newRow(frame, i)
	local row = {}
	local y = -HEADER - 3 - (i - .5) * ROW
	row.light = frame:CreateTexture(nil, "ARTWORK")
	row.light:SetTexture(.16, .75, .27, .35)
	row.light:SetWidth(WIDTH - 4)
	row.light:SetHeight(ROW)
	row.light:SetPoint("CENTER", frame, "TOP", 0, y)
	row.arrow = frame:CreateTexture(nil, "OVERLAY")
	row.arrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
	row.arrow:SetVertexColor(.25, 1, .38)
	row.arrow:SetWidth(14)
	row.arrow:SetHeight(14)
	row.arrow:SetPoint("CENTER", frame, "TOPLEFT", 8, y)
	row.number = newText(frame, 10, "RIGHT")
	row.number:SetPoint("RIGHT", frame, "TOPLEFT", 25, y)
	row.number:SetTextColor(GREY[1], GREY[2], GREY[3])
	row.name = newText(frame, 12, "LEFT")
	row.name:SetPoint("LEFT", frame, "TOPLEFT", 30, y)
	row.state = newText(frame, 12, "RIGHT")
	row.state:SetPoint("RIGHT", frame, "TOPRIGHT", -7, y)
	return row
end

local function placeList(self)
	local x, y = self.db.profile.healersX, self.db.profile.healersY
	healFrame:ClearAllPoints()
	if x and y then
		healFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
	else
		healFrame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 300, -230)
	end
end

local function createList(self)
	healFrame = CreateFrame("Frame", "BigWigsLoathebHealers", UIParent)
	healFrame:Hide()
	healFrame:SetWidth(WIDTH)
	healFrame:SetFrameStrata("MEDIUM")
	healFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
	healFrame:SetBackdropColor(.07, .07, .07, .8)
	healFrame:SetBackdropBorderColor(.35, .35, .35, 1)
	local header = healFrame:CreateTexture(nil, "ARTWORK")
	header:SetTexture(.18, .18, .18, .92)
	header:SetPoint("TOPLEFT", healFrame, "TOPLEFT", 1, -1)
	header:SetPoint("TOPRIGHT", healFrame, "TOPRIGHT", -1, -1)
	header:SetHeight(HEADER - 2)
	local title = newText(healFrame, 12, "LEFT")
	title:SetPoint("LEFT", healFrame, "TOPLEFT", 7, -HEADER / 2)
	title:SetTextColor(YELLOW[1], YELLOW[2], YELLOW[3])
	title:SetText(L["heal_title"])
	local close = CreateFrame("Button", nil, healFrame)
	close:SetWidth(20)
	close:SetHeight(14)
	close:SetPoint("RIGHT", healFrame, "TOPRIGHT", -3, -HEADER / 2)
	local cross = newText(close, 16, "CENTER")
	cross:SetPoint("CENTER", close, "CENTER", 0, 0)
	cross:SetTextColor(.78, .78, .78)
	cross:SetText("\195\151") -- a multiplication sign
	close:SetScript("OnEnter", function() cross:SetTextColor(1, 1, 1) end)
	close:SetScript("OnLeave", function() cross:SetTextColor(.78, .78, .78) end)
	close:SetScript("OnClick", function()
		self:HideHealers()
		BigWigs:Print(L["heal_closed"])
	end)
	healFrame.rows = {}
	healFrame:SetClampedToScreen(true)
	healFrame:SetMovable(true)
	healFrame:EnableMouse(true)
	healFrame:RegisterForDrag("LeftButton")
	healFrame:SetScript("OnDragStart", function() this:StartMoving() end)
	healFrame:SetScript("OnDragStop", function()
		this:StopMovingOrSizing()
		self.db.profile.healersX, self.db.profile.healersY = this:GetLeft(), this:GetTop()
		placeList(self)
	end)
	healFrame.elapsed = 0
	healFrame:SetScript("OnUpdate", function()
		this.elapsed = this.elapsed + arg1
		if this.elapsed < .1 then return end
		this.elapsed = 0
		self:DrawHealers()
	end)
	placeList(self)
end

-- what a line says: text, color
local function lineOf(name)
	local left, state = module:HealerState(name)
	if state == "locked" then return left and math.ceil(left) or "?", RED end
	if state == "ready" then
		if heal.started and name == heal.cur then return L["heal_now"], GREEN end
		if heal.started and name == heal.next then return L["heal_next"], YELLOW end
		return L["heal_ready"], SOFT
	end
	return L["heal_" .. (state or "absent")], GREY
end

function module:DrawHealers()
	-- (before the fight nothing else reads them)
	if not self.engaged then
		local now = GetTime()
		findUnits(now)
		for _, name in ipairs(healOrder) do readHealer(name, now, true) end
	end
	local count = table.getn(healOrder)
	healFrame:SetHeight(HEADER + 6 + count * ROW)
	for i = 1, math.max(count, table.getn(healFrame.rows)) do
		local row, name = healFrame.rows[i], healOrder[i]
		if not row then
			row = newRow(healFrame, i)
			table.insert(healFrame.rows, row)
		end
		local turn = name and heal.started and name == heal.cur
		if turn then row.light:Show() row.arrow:Show() else row.light:Hide() row.arrow:Hide() end
		if name then
			local text, color = lineOf(name)
			local state = healState[name]
			local _, class = UnitClass(healUnit[name] or "none")
			local shade = RAID_CLASS_COLORS[class or ""] or { r = .55, g = .55, b = .55 }
			local dim = (state == "dead" or state == "offline" or state == "absent") and .5 or 1
			row.number:SetText(i)
			row.name:SetText(name)
			row.name:SetTextColor(shade.r * dim, shade.g * dim, shade.b * dim)
			row.state:SetText(text)
			row.state:SetTextColor(color[1], color[2], color[3])
		else
			row.number:SetText("")
			row.name:SetText("")
			row.state:SetText("")
		end
	end
end

-- shown or hidden, as it has to be now
function module:ShowHealers()
	local wanted = self.db.profile.healers and healOrder[1] and not self.healersClosed
		and (self.healersAsked or BigWigs:IsModuleActive(self) and (indexOf(UnitName("player")) or hasRights()))
	if wanted then
		if not healFrame then createList(self) end
		if not healFrame:IsShown() then
			self:DrawHealers()
			healFrame:Show()
		end
	elseif healFrame and healFrame:IsShown() then
		healFrame:Hide()
	end
end

-- by hand: until the next time the boss is there
function module:HideHealers()
	self.healersClosed, self.healersAsked = true, nil
	self:ShowHealers()
end
function module:AskHealers()
	self.healersClosed, self.healersAsked = nil, true
	self:ShowHealers()
end

function module:OnDisable()
	self.healersClosed, self.healersAsked = nil, nil
	if healFrame then healFrame:Hide() end
end
function module:OnOptionSet(key)
	if key == "healers" then self:ShowHealers() end
end

------------------------------
--         The order        --
------------------------------
-- Kept with the character (BigWigs.db.char.loathebOrder), for a /reload before the fight; who comes later
-- asks for it, and the raid leader or an assistant answers by themselves. The number of the order tells
-- an answer that is older than what one has.

local function fillOrder(names)
	for i = table.getn(healOrder), 1, -1 do table.remove(healOrder) end
	for _, name in ipairs(names) do table.insert(healOrder, name) end
end

local function savedOrder()
	local saved = BigWigs.db.char.loathebOrder
	return type(saved) == "table" and type(saved.names) == "table" and saved or nil
end

function module:LoadOrder()
	local saved = savedOrder()
	local age = saved and time() - (tonumber(saved.at) or 0)
	if age and age >= 0 and age < ORDER_KEPT then
		fillOrder(saved.names)
	else
		BigWigs.db.char.loathebOrder = nil
	end
end

function module:TakeOrder(names, number, by)
	fillOrder(names)
	local saved = { names = {}, number = number, by = by, at = time() }
	for i, name in ipairs(names) do saved.names[i] = name end
	BigWigs.db.char.loathebOrder = saved
	heal.cur, heal.told, heal.whispered = nil, nil, nil
	if by == UnitName("player") and names[1] then self.healersClosed, self.healersAsked = nil, true end
	self:ShowHealers()
end

local function names(text)
	local list, seen = {}, {}
	for name in string.gfind(text, "[^,%s]+") do
		if not seen[name] and table.getn(list) < MAX_HEALERS then
			seen[name] = true
			table.insert(list, name)
		end
	end
	return list
end

-- sent by the raid leader and the assistants only: the others' are not believed
function ear:BigWigs_RecvSync(sync, rest, nick)
	if sync == healSync.ask then
		if nick ~= UnitName("player") and savedOrder() and hasRights() then
			-- (not all of them at once: the first answer is enough)
			self:ScheduleEvent("bwLoathebHealAnswer", self.Answer, .5 + math.random() * 2, self)
		end
		return
	end
	if sync ~= healSync.order or not nick or not hasRights(nick) then return end
	local _, _, kind, number, text = string.find(rest or "", "^(%a+) (%d+) (%S+)$")
	number = tonumber(number)
	if not number then return end
	local saved = savedOrder()
	local mine = saved and tonumber(saved.number) or 0
	if kind == "answer" then
		if number >= mine then self:CancelScheduledEvent("bwLoathebHealAnswer") end
		if number <= mine then return end
	elseif kind ~= "set" then
		return
	end
	local list = text == "-" and {} or names(text)
	local new = table.concat(healOrder, ",") ~= table.concat(list, ",")
	module:TakeOrder(list, kind == "set" and math.max(number, mine) or number, nick)
	-- (the sender hears their own twice, the second time from the server)
	if new then module:TellOrder(nick) end
end

local function sendOrder(kind, number, list)
	module:Sync(healSync.order .. " " .. kind .. " " .. number .. " " .. (list[1] and table.concat(list, ",") or "-"))
end

function ear:Answer()
	local saved = savedOrder()
	if saved and hasRights() then sendOrder("answer", tonumber(saved.number) or 1, saved.names) end
end

function ear:AskOrder()
	self:ScheduleEvent("bwLoathebHealAsk", self.Ask, 1 + math.random() * 2, self)
end
function ear:Ask()
	if GetNumRaidMembers() > 0 then module:Sync(healSync.ask) end
end

function module:TellOrder(by)
	if not healOrder[1] then
		BigWigs:Print(string.format(L["heal_cleared"], by))
		return
	end
	local mine = indexOf(UnitName("player"))
	if not mine and not hasRights() then return end
	BigWigs:Print(string.format(L["heal_neworder"], by, table.concat(healOrder, ", ")))
	if mine then BigWigs:Print(string.format(L["heal_yournumber"], mine, table.getn(healOrder))) end
end

function module:OnRegister()
	self:LoadOrder()
	ear:RegisterEvent("BigWigs_RecvSync")
	self:ThrottleSync(5, healSync.ask)
end

------------------------------
--          /bwheal         --
------------------------------

-- the names of the raid, by their name in lower case
local function raiders()
	local out = {}
	for i = 1, GetNumRaidMembers() do
		local name = UnitName("raid" .. i)
		if name then out[string.lower(name)] = name end
	end
	if not next(out) then out[string.lower(UnitName("player"))] = UnitName("player") end
	return out
end

-- every healer of the raid: those with that role when roles are set for the group (DucielPerf), else the
-- healing classes. By name: the raid leader puts them in the order they want.
local HEALERS = { PRIEST = true, DRUID = true, PALADIN = true, SHAMAN = true }
local function everyHealer()
	local list, byRole = {}, {}
	if type(DP_GetRolePlayers) == "function" then
		local ok, found = pcall(DP_GetRolePlayers, "healer", {})
		for _, name in ipairs(ok and type(found) == "table" and found or {}) do byRole[name] = true end
	end
	for i = 1, GetNumRaidMembers() do
		local name = UnitName("raid" .. i)
		local _, class = UnitClass("raid" .. i)
		if name and (next(byRole) and byRole[name] or not next(byRole) and HEALERS[class or ""]) then table.insert(list, name) end
	end
	table.sort(list)
	return list
end

function module:SetOrder(list)
	if not hasRights() then
		BigWigs:Print(L["heal_rights"])
		return false
	end
	while table.getn(list) > MAX_HEALERS do
		if table.getn(list) == MAX_HEALERS + 1 then BigWigs:Print(string.format(L["heal_toomany"], MAX_HEALERS)) end
		table.remove(list)
	end
	local saved = savedOrder()
	sendOrder("set", (saved and tonumber(saved.number) or 0) + 1, list)
	return true
end

local function command(text)
	local _, _, word, rest = string.find(text or "", "^%s*(%S*)%s*(.-)%s*$")
	local low = string.lower(word)
	local list = {}
	for i, name in ipairs(healOrder) do list[i] = name end
	if low == "" then
		BigWigs:Print(healOrder[1] and string.format(L["heal_current"], table.concat(healOrder, ", ")) or L["heal_none"])
		BigWigs:Print(L["heal_usage"])
	elseif low == "auto" then
		module:SetOrder(everyHealer())
	elseif low == "clear" then
		module:SetOrder({})
	elseif low == "show" then
		if healOrder[1] then module:AskHealers() else BigWigs:Print(L["heal_none"]) end
	elseif low == "hide" then
		module:HideHealers()
	elseif low == "say" then
		if healOrder[1] then BigWigs:SendChat(string.format(L["heal_current"], table.concat(healOrder, ", ")), "RAID") else BigWigs:Print(L["heal_none"]) end
	elseif low == "channel" then
		if rest ~= "" then BigWigs.db.char.loathebChannel = rest end
		rest = BigWigs.db.char.loathebChannel or "?"
		BigWigs:Print(string.format(GetChannelName(rest) > 0 and L["heal_channelis"] or L["heal_nochannel"], rest))
	elseif low == "add" or low == "remove" then
		if rest == "" then rest = UnitName("target") or "" end
		local name = raiders()[string.lower(rest)]
		local at = indexOf(name)
		if low == "remove" then
			for i, other in ipairs(list) do
				if string.lower(other) == string.lower(rest) then at = i end
			end
			if at then
				table.remove(list, at)
				module:SetOrder(list)
			end
		elseif not name then
			BigWigs:Print(string.format(L["heal_notinraid"], rest))
		elseif not at then
			table.insert(list, name)
			module:SetOrder(list)
		end
	else
		local known, unknown = raiders(), {}
		list = {}
		local seen = {}
		for name in string.gfind(text, "[^,%s]+") do
			local found = known[string.lower(name)]
			if not found then
				table.insert(unknown, name)
			elseif not seen[found] then
				seen[found] = true
				table.insert(list, found)
			end
		end
		if unknown[1] then BigWigs:Print(string.format(L["heal_notinraid"], table.concat(unknown, ", "))) end
		if list[1] then module:SetOrder(list) end
	end
end
SlashCmdList["BIGWIGSHEAL"] = command
SLASH_BIGWIGSHEAL1 = "/bwheal"

-- whose turn it is, who is the next one
function module:HealTurn()
	return heal.cur, heal.next
end
-- seconds of lock left (nil: not known), and "ready", "locked", "dead", "offline" or "absent"
function module:HealerState(name)
	local lock = heal.locks[name]
	return healState[name] == "locked" and lock and not lock.unsure and math.max(lock.ends - GetTime(), 0) or nil, healState[name]
end

-- after a /reload in the fight (Reload.lua)
-- not kept: buffName, used within a call
-- not kept: healOrder, in the saved variables (LoadOrder)
-- not kept: healState, read again at each check
-- not kept: healUnit, read again at each check
-- not kept: healUnitsAt, read again at each check
-- not kept: healFrame, made again when it has to be shown
module:KeepOnReload(function(keep)
	timer = keep("timer", timer)
	numSpore = keep("numSpore", numSpore)
	numDoom = keep("numDoom", numDoom)
	heal = keep("heal", heal, "time:ends mine:ownEnds mine:told mine:whispered mine:noChannel")
end)
module.raidMarks = { corruptedmind = "mine" } -- (its bar is that of the player's own lock)
