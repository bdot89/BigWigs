
local module, L = BigWigs:ModuleDeclaration("Loatheb", "Naxxramas")
local buffName -- was an accidental global

module.revision = 30028
module.enabletrigger = module.translatedName
module.toggleoptions = {"doom", "curse", "spore", "groups", "debuff", "corruptedmind", -1, "consumable", "graphic", "sound", "bosskill"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	doom = "bar message sound countdown",
	curse = "bar message sound countdown",
	spore = "bar countdown",
	debuff = "sign",
	corruptedmind = "bar sign countdown",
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

	trigger_corruptedMind = "You are afflicted by Corrupted Mind.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	bar_corruptedMind = "Your Corrupted Mind",
	trigger_corruptedMindFade = "Corrupted Mind fades from you.",--CHAT_MSG_SPELL_AURA_GONE_SELF
	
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

	trigger_corruptedMind = "你受到了堕落心灵效果的影响。",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    bar_corruptedMind = "你的堕落心灵倒计时",
	trigger_corruptedMindFade = "堕落心灵效果从你身上消失了。",--CHAT_MSG_SPELL_AURA_GONE_SELF
	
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
	corruptedMind = 60,
}
local icon = {
	softEnrage = "Spell_Shadow_UnholyFrenzy",
	doom = "Spell_Shadow_NightOfTheDead",
	spore = "Ability_TheBlackArrow",
	sieni = "Interface\\AddOns\\BigWigs\\Textures\\sieni",
	curse = "Spell_Holy_RemoveCurse",
	corruptedMind = "spell_shadow_auraofdarkness",
}
local color = {
	corruptedMind = "Cyan",
}
local syncName = {
	doom = "LoathebDoom"..module.revision,
	curse = "LoathebRemoveCurse"..module.revision,
}
local consumableslist = {L["shadowpot"],L["noconsumable"],L["bandage"],L["wrtorhs"],L["shadowpotandbandage"],L["noconsumable"],L["bandage"],L["noconsumable"],L["wrtorhs"]}
local numSpore = 0 -- how many spores have been spawned
local numDoom = 0 -- how many dooms have been casted

function module:OnEnable()
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_corruptedMind
	self:RegisterEvent("CHAT_MSG_SPELL_AURA_GONE_SELF", "Event")--trigger_corruptedMindFade
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")
	self:RegisterEvent("CHAT_MSG_SPELL_BREAK_AURA", "CurseEvent")
	
	-- 2: Doom and SporeSpawn versioned up because of the sync including the
	-- doom/spore count now, so we don't hold back the counter.
	self:ThrottleSync(10, syncName.doom)
	self:ThrottleSync(5, syncName.curse)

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
		self:Ability("corruptedmind"):Bar("Corrupted Mind", 5, "spell_shadow_curseoftounges", true, "Black")
		self:Ability("corruptedmind"):Countdown("Corrupted Mind", 5)
	end
	if self.db.profile.curse then
		self:Ability("curse"):Bar(L["cursebar"], timer.firstCurse, icon.curse, true, "Blue")
		self:Ability("curse"):Countdown(L["cursebar"], timer.firstCurse)
	end

	self:Spore()
	self:ScheduleRepeatingEvent("bwloathebspore", self.Spore, timer.spore, self)
	self:ScheduleRepeatingEvent("bwLoathebCheckDebuff", self.CheckDebuff, 0.5, self)
end

function module:OnDisengage()
	self.frameIcon:Hide()
	self.frameIcon2:Hide()
end

function module:Event( msg )
	if string.find(msg, L["doomtrigger"]) then
		self:Sync(syncName.doom .. " " .. tostring(numDoom + 1))
	elseif msg == L["trigger_corruptedMind"] and self.db.profile.corruptedmind then
		self:Ability("corruptedmind"):Bar(L["bar_corruptedMind"], timer.corruptedMind, icon.corruptedMind, true, color.corruptedMind)
		self:Ability("corruptedmind"):Countdown(L["bar_corruptedMind"], timer.corruptedMind)
	elseif msg == L["trigger_corruptedMindFade"] and self.db.profile.corruptedmind then
		self:RemoveBar(L["bar_corruptedMind"])
		self:Ability("corruptedmind"):WarningSign(icon.corruptedMind, 0.7)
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

-- after a /reload in the fight (Reload.lua)
-- not kept: buffName, used within a call
module:KeepOnReload(function(keep)
	timer = keep("timer", timer)
	numSpore = keep("numSpore", numSpore)
	numDoom = keep("numDoom", numDoom)
end)
