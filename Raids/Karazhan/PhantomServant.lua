
local module, L = BigWigs:ModuleDeclaration("Phantom Servant", "Karazhan")

module.revision = 30023
module.enabletrigger = module.translatedName
module.toggleoptions = {"phantomscream"}
module.abilities = { -- their settings, beyond on and off (Abilities.lua)
	phantomscream = "bar",
}
module.trashMod = true
module.multipleMobs = true -- several at a time: only the last death ends the module (Core: CheckForBossDeath)
module.zonename = {
	AceLibrary("AceLocale-2.2"):new("BigWigs")["Tower of Karazhan"],
	AceLibrary("Babble-Zone-2.2")["Tower of Karazhan"],
}

L:RegisterTranslations("enUS", function() return {
	cmd = "phantomservant",

	phantomscream_cmd = "phantomscream",
	phantomscream_name = "Phantom Scream Alert",
	phantomscream_desc = "Warn for Phantom Scream",

	trigger_phantomScreamYou = "You are afflicted by Phantom Scream.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
	trigger_phantomScreamOther = "^(.+) is afflicted by Phantom Scream.",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE
	
	bar_phantomScreamCd = "Phantom Scream CD",
} end )

module.defaultDB = {
	bosskill = nil,
}


L:RegisterTranslations("zhCN", function() return {
	-- Wind汉化修复Turtle-WOW中文数据
	-- Last update: 2024-06-22
    cmd = "phantomservant",

    phantomscream_cmd = "phantomscream",
    phantomscream_name = "幻影尖叫警报",
    phantomscream_desc = "幻影尖叫出现时进行警告",

    trigger_phantomScreamYou = "You are afflicted by Phantom Scream.",--CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE
    trigger_phantomScreamOther = "^(.+) is afflicted by Phantom Scream.",--CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE // CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE

    bar_phantomScreamCd = "幻影尖叫冷却",

} end )
local timer = {
	phantomScream = 10,
}
local icon = {
	phantomScream = "Spell_Shadow_PsychicScream",
}
local color = {
	phantomScreamCd = "White",
}
local syncName = {
	phantomScream2 = "PhantomServantPhantomScream2"..module.revision,
}

-- each monster by its casts (BigWigs.modulePrototype:MobCasts): its own bars, with its mark
local casts = {
	phantomScream = { spell = 57062, show = "PhantomScream", option = "phantomscream", seconds = timer.phantomScream, window = 5 },
}

function module:OnEnable()
	--self:RegisterEvent("CHAT_MSG_SAY", "Event")--Debug
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "Event")--trigger_phantomScreamYou
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "Event")--trigger_phantomScreamOther
	self:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Event")--trigger_phantomScreamOther
	
	self:ThrottleSync(5, syncName.phantomScream2)
	self:MobCasts(casts, "Phantom Servant")
end

function module:OnEngage()
end

function module:OnDisengage()
end

function module:Event(msg)
	if msg == L["trigger_phantomScreamYou"] then
		self:Sync(syncName.phantomScream2)-- .. " " .. UnitName("Player"))
		
	elseif string.find(msg, L["trigger_phantomScreamOther"]) then
		local _,_, phantomScreamTarget, _ = string.find(msg, L["trigger_phantomScreamOther"])
		self:Sync(syncName.phantomScream2)-- .. " " .. phantomScreamTarget)
	end
end


function module:BigWigs_RecvSync(sync, rest, nick)
	if sync == syncName.phantomScream2 then
		self:MobSync(casts.phantomScream)
	end
end


function module:PhantomScream(guid, n)
	self:Ability("phantomscream"):Bar(self:MobLine(L["bar_phantomScreamCd"], guid, n), timer.phantomScream, icon.phantomScream, true, color.phantomScreamCd)
end
