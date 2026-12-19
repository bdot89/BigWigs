-- From the addon folder (every raid folder with a .toc):
--   wowtest . Raids/*/ tools/tests/test_aura_count.lua
--   wowtest --pre tools/tests/pre_zhCN_sentences.lua . tools/tests/test_aura_count.lua
-- Cursive changes the client's sentences for a first aura application: "You are afflicted by
-- Living Bomb (1)." instead of "... Living Bomb.", in English on any client. The modules get
-- the client's own line (BigWigs:AuraLineFor, Core.lua), and the real counts are left alone.

local SENTENCES = { "AURAADDEDSELFHARMFUL", "AURAADDEDSELFHELPFUL", "AURAADDEDOTHERHARMFUL", "AURAADDEDOTHERHELPFUL" }
local CURSIVE = {
	AURAADDEDOTHERHELPFUL = "%s gains %s (1).",
	AURAADDEDOTHERHARMFUL = "%s is afflicted by %s (1).",
	AURAADDEDSELFHARMFUL = "You are afflicted by %s (1).",
	AURAADDEDSELFHELPFUL = "You gain %s (1).",
}
local own = {}
for _, name in ipairs(SENTENCES) do own[name] = getglobal(name) end
local function cursive(on)
	for _, name in ipairs(SENTENCES) do setglobal(name, on and CURSIVE[name] or own[name]) end
end
local english = own.AURAADDEDSELFHARMFUL == "You are afflicted by %s."

-- what a handler receives for a line
local probe = BigWigs:NewModule("Aura Count Probe")
probe.translatedName = "Aura Count Probe"
local L = AceLibrary("AceLocale-2.2"):new("BigWigsAura Count Probe")
L:RegisterTranslations("enUS", function() return {
	trigger_exact = "You are afflicted by Living Bomb.",
	trigger_stack = "(.+) is afflicted by Mortal Wound %((.+)%).",
	trigger_digits = "Boss gains Might %((%d+)%)",
	trigger_one = "Boss gains Frenzy (1).",
	trigger_pet = "(.+) %(.+%) is afflicted by Dominate Mind.",
	bar_broken = "Wave (%",
} end)
local got
function probe:OnLine(msg) got = msg end
function probe:CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS(msg) got = msg end
BigWigs:ToggleActive(true)
BigWigs:ToggleModuleActive(probe, true)
local DAMAGE, BUFFS = "CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS"
probe:RegisterEvent(DAMAGE, "OnLine")
probe:RegisterEvent(BUFFS)
local function heard(line, event)
	got = nil
	wow.fire(event or DAMAGE, line)
	return got
end

if english then
	wow.test("with Cursive's sentences: the first application reaches the modules without (1)", function()
		cursive(true)
		wow.eq(heard("You are afflicted by Living Bomb (1)."), "You are afflicted by Living Bomb.")
		wow.eq(heard("Anna is afflicted by Living Bomb (1)."), "Anna is afflicted by Living Bomb.")
		wow.eq(heard("Shazzrah gains Deaden Magic (1)."), "Shazzrah gains Deaden Magic.")
		wow.eq(heard("You gain Power Infusion (1).", BUFFS), "You gain Power Infusion.", "registered without a method")
		wow.eq(heard("Anna (Boss) is afflicted by Dominate Mind (1)."), "Anna (Boss) is afflicted by Dominate Mind.")
		cursive(false)
	end)

	wow.test("real stacks and every other line are left alone", function()
		for _, on in ipairs({ true, false }) do
			cursive(on)
			for _, line in ipairs({ "You are afflicted by Living Bomb.", "You are afflicted by Flame Buffet (2).",
				"Anna is afflicted by Mortal Wound (11).", "Boss gains Might (5).", "Boss's Fireball hits you for 500. (100 resisted)",
				"Living Bomb fades from you.", "Boss begins to cast Fireball." }) do
				wow.eq(heard(line), line)
			end
		end
		cursive(false)
		wow.eq(heard("You are afflicted by Living Bomb (1)."), "You are afflicted by Living Bomb (1).", "client's own sentences: nothing done")
	end)

	wow.test("a trigger that reads the count still gets (1)", function()
		cursive(true)
		wow.eq(heard("Anna is afflicted by Mortal Wound (1)."), "Anna is afflicted by Mortal Wound (1).")
		wow.eq(heard("Boss gains Might (1)."), "Boss gains Might (1).")
		wow.eq(heard("Boss gains Frenzy (1)."), "Boss gains Frenzy (1).")
		wow.eq(heard("Boss gains Rage (1)."), "Boss gains Rage.")
		cursive(false)
	end)
end

if not english then
	wow.test("another language: Cursive's English line is put back in the client's", function()
		cursive(true)
		wow.eq(heard("You are afflicted by 活化炸弹 (1)."), "你受到了活化炸弹效果的影响。")
		wow.eq(heard("Anna is afflicted by 活化炸弹 (1)."), "Anna受到了活化炸弹效果的影响。")
		wow.eq(heard("You gain 能量灌注 (1)."), "你获得了能量灌注的效果。")
		wow.eq(heard("沙斯拉尔 gains 衰减魔法 (1)."), "沙斯拉尔获得了衰减魔法的效果。")
		wow.eq(heard("你受到了烈焰打击效果的影响（3）。"), "你受到了烈焰打击效果的影响（3）。", "a real stack")
		cursive(false)
		wow.eq(heard("你受到了活化炸弹效果的影响。"), "你受到了活化炸弹效果的影响。")
	end)
end

wow.test("functions, one-time and unregistered handlers work as before", function()
	local n, line = 0, nil
	probe:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", function(msg) n = n + 1; line = msg end, true)
	cursive(true)
	wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Anna is afflicted by Ignite (1).")
	wow.fire("CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "Anna is afflicted by Ignite (1).")
	cursive(false)
	wow.eq(n, 1); wow.eq(line, string.format(own.AURAADDEDOTHERHARMFUL, "Anna", "Ignite"))
	wow.ok(probe:IsEventRegistered(DAMAGE))
	probe:UnregisterEvent(DAMAGE)
	wow.eq(heard("You gain Rage."), nil)
	wow.ok(not pcall(probe.RegisterEvent, probe, DAMAGE, "NoSuchMethod"), "a missing method is still an error")
	probe:RegisterEvent(DAMAGE, "OnLine")
end)

-- every module's own triggers for a first application
if english then wow.test("every module's exact trigger gets its line from Cursive's", function()
	local checked, counted = 0, 0
	for name, module in BigWigs:IterateModules() do
		local locale = AceLibrary("AceLocale-2.2"):new("BigWigs" .. (module.translatedName or name))
		local ok, iterate, texts = pcall(locale.GetIterator, locale)
		if ok and module ~= probe then
			for key, text in iterate, texts do
				if type(text) == "string" and string.find(tostring(key), "trigger") and not string.find(text, "[%(%%]") then
					for _, sentence in ipairs(SENTENCES) do
						local pattern = "^" .. string.gsub(string.gsub(own[sentence], "%.", "%%."), "%%s", "(.+)") .. "$"
						local found, _, a, b = string.find(text, pattern)
						if found then
							cursive(true)
							local line = string.format(CURSIVE[sentence], a, b)
							local heardLine = BigWigs:AuraLineFor(module, line)
							if heardLine == line then
								-- (the module also reads the count of this debuff, and is given it)
								counted = counted + 1
							else
								wow.eq(heardLine, text, name .. " " .. key)
							end
							cursive(false)
							checked = checked + 1
							break
						end
					end
				end
			end
		end
	end
	print(string.format("%d first-application triggers checked, %d of them in modules that read the count", checked, counted))
	wow.ok(checked > 50, "found the triggers: " .. checked)
	wow.ok(counted < checked / 4)
end) end

local atiesh = BigWigs:HasModule("Atiesh") and english and BigWigs:GetModule("Atiesh")
if atiesh then
	wow.test("Atiesh: his aura starts the fight, with and without Cursive", function()
		for _, on in ipairs({ true, false }) do
			local started = 0
			atiesh.SendEngageSync = function() started = started + 1 end
			BigWigs:EnableModule("Atiesh", true)
			cursive(on)
			wow.fire("CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS", on and "Atiesh gains Unholy Aura (1)." or "Atiesh gains Unholy Aura.")
			cursive(false)
			wow.eq(started, 1)
		end
		atiesh.SendEngageSync = nil
	end)
end
