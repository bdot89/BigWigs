-- From the addon folder: wowtest . Raids/Naxxramas tools/tests/test_loatheb_healers.lua
-- Loatheb (issue #224): Corrupted Mind is two debuffs of the same name, only the lock on heals has a bar;
-- the healer rotation: the order and who may set it, the turn, the dead, the offline, who heals out of turn.
-- Icons, numbers and lines as read in game on two test clients (27 Dec 2026).

local me = UnitName("player")
local PASSIVE, LOCK = "Interface\\Icons\\Spell_Shadow_CurseOfTounges", "Interface\\Icons\\Spell_Shadow_AuraOfDarkness"
local withIds = true -- SuperWoW: UnitDebuff gives the number of the spell, too

local people, order = {}, {}
local function person(name, rank, class)
	people[name] = { rank = rank or 0, class = class or "PRIEST", online = true, auras = {} }
	table.insert(order, name)
end
person("Boss", 2, "WARRIOR"); person("Helper", 1, "MAGE"); person("Anna"); person("Bert", 0, "DRUID"); person("Cleo", 0, "PALADIN"); person("Dora", 0, "SHAMAN"); person(me)
local function whoIs(unit)
	unit = string.lower(unit or "")
	if unit == "player" then return people[me] end
	local _, _, i = string.find(unit, "^raid(%d+)$")
	return i and people[order[tonumber(i)] or ""]
end
local realName, realDebuff = UnitName, UnitDebuff
UnitName = function(unit)
	if string.lower(unit or "") == "player" then return me end
	local _, _, i = string.find(string.lower(unit or ""), "^raid(%d+)$")
	if i then return order[tonumber(i)] end
end
GetNumRaidMembers = function() return table.getn(order) end
GetRaidRosterInfo = function(i) local p = people[order[i] or ""] if p then return order[i], p.rank, 1, 60, p.class, p.class, "" end end
IsRaidLeader = function() return people[me].rank == 2 and 1 or nil end
IsRaidOfficer = function() return people[me].rank == 1 and 1 or nil end
UnitClass = function(unit) local p = whoIs(unit) if p then return p.class, p.class end end
UnitExists = function(unit) return whoIs(unit) and 1 or nil end
UnitIsConnected = function(unit) local p = whoIs(unit) return p and p.online and 1 or nil end
UnitIsDeadOrGhost = function(unit) local p = whoIs(unit) return p and p.dead and 1 or nil end
UnitAffectingCombat = function() return 1 end
-- (an aura: { icon, number, when it ends }; one that is over is gone)
local function live(p)
	local out = {}
	for _, a in ipairs(p and p.auras or {}) do if a[3] > GetTime() then table.insert(out, a) end end
	if p then p.auras = out end
	return out
end
UnitDebuff = function(unit, i)
	local p = whoIs(unit)
	if p and (p.far or not p.online) then return nil end
	local a = live(p)[i]
	if a then return a[1], 1, nil, withIds and a[2] or nil end
end
GetPlayerBuff = function(i, filter) return filter == "HARMFUL" and live(people[me])[i + 1] and i or -1 end
GetPlayerBuffTexture = function(i) local a = live(people[me])[i + 1] return a and a[1] end
GetPlayerBuffTimeLeft = function(i) local a = live(people[me])[i + 1] return a and a[3] - GetTime() or 0 end
local channels = {}
GetChannelName = function(name) return channels[name] or 0, name end
time = function() return 1700000000 + math.floor(GetTime()) end

local sent, chat, printed = {}, {}, {}
SendAddonMessage = function(prefix, msg) table.insert(sent, msg) end
SendChatMessage = function(msg, kind, _, target) table.insert(chat, kind .. "|" .. tostring(target or "") .. "|" .. msg) end
wow.advance(12)
BigWigs:ToggleActive(true)
wow.advance(3)
BigWigs.Print = function(_, text) table.insert(printed, text) end

local L = AceLibrary("AceLocale-2.2"):new("BigWigsLoatheb")
local m = BigWigs:GetModule("Loatheb")
local seen = {}
for _, call in ipairs({ "Bar", "Message", "WarningSign", "OnYou", "Countdown", "RemoveBar" }) do
	local call, real = call, m[call]
	m[call] = function(self, a, b, c, d, e, f, g, h, i, j, k, l)
		table.insert(seen, { call, a, b, GetTime() })
		return real(self, a, b, c, d, e, f, g, h, i, j, k, l)
	end
end
local function saw(call, text)
	local n, last = 0, nil
	for _, s in ipairs(seen) do if s[1] == call and (not text or s[2] == text) then n, last = n + 1, s end end
	return n, last
end
local function said(list, text)
	local n = 0
	for _, line in ipairs(list) do if string.find(line, text, 1, true) then n = n + 1 end end
	return n
end
local function forget() seen, sent, chat, printed = {}, {}, {}, {} end
local function receive(msg, from) wow.fire("CHAT_MSG_ADDON", "BigWigs", msg, "RAID", from) end
local function slash(text) SlashCmdList["BIGWIGSHEAL"](text) end
local function isOrder(names) return wow.eq(table.concat(BigWigs.db.char.loathebOrder and BigWigs.db.char.loathebOrder.names or {}, ","), names) end

-- the two debuffs, as the server gives them
local passives = { PRIEST = 29194, DRUID = 29194, PALADIN = 29196, SHAMAN = 29198 }
local function corrupt() -- the boss, every 10 s: a new aura says its line, one renewed says nothing
	for name, p in pairs(people) do
		local id = passives[p.class]
		if id and not p.dead and p.online then
			local has
			for _, a in ipairs(live(p)) do if a[1] == PASSIVE then a[3], has = GetTime() + 120, true end end
			if not has then
				table.insert(p.auras, { PASSIVE, id, GetTime() + 120 })
				if name == me then wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Corrupted Mind.") end
			end
		end
	end
end
local function heals(name)
	local p = people[name]
	table.insert(live(p), { LOCK, passives[p.class] + 1, GetTime() + 60 })
	if name == me then wow.fire("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "You are afflicted by Corrupted Mind.") end
	wow.advance(1)
end
local function start(names, by)
	if BigWigs:IsModuleActive(m) then BigWigs:DisableModule("Loatheb") end
	for _, p in pairs(people) do p.auras, p.dead, p.online, p.far = {}, nil, true, nil end
	BigWigs:EnableModule("Loatheb", true)
	wow.advance(35) -- (the throttles of the syncs)
	if names then receive("LoathebHealOrder1 set 1 " .. names, by or "Boss") end
	forget()
	m:Engage()
	wow.advance(5.2)
	corrupt()
	wow.advance(.5)
end
local function turn() return m:HealTurn() end
local function turnIs(cur, nxt)
	local a, b = turn()
	wow.eq(a, cur, "whose turn it is")
	if nxt then wow.eq(b, nxt, "the next one") end
end

for _, ids in ipairs({ true, false }) do
	local ids = ids
	wow.test("the bar of 60 s starts with a heal, not with the aura that waits for one" .. (ids and "" or " (no DLL)"), function()
		withIds = ids
		start()
		wow.eq(saw("Bar", L["bar_corruptedMind"]), 0, "bar without a heal")
		heals(me)
		local n, bar = saw("Bar", L["bar_corruptedMind"])
		wow.eq(n, 1)
		wow.ok(bar[3] > 59.5 and bar[3] <= 60, "its time: " .. bar[3])
		for i = 1, 5 do wow.advance(9.6); corrupt() end
		wow.eq(saw("Bar", L["bar_corruptedMind"]), 1, "one bar, not started again")
		wow.eq(saw("WarningSign"), 0)
		wow.advance(12)
		wow.eq(saw("WarningSign"), 1, "told once, when the lock is over")
		heals(me)
		wow.eq(saw("Bar", L["bar_corruptedMind"]), 2)
		withIds = true
	end)
	wow.test("the turn goes round" .. (ids and "" or " (no DLL)"), function()
		withIds = ids
		start("Anna,Bert,Cleo,Dora")
		turnIs("Anna", "Bert")
		heals("Anna"); turnIs("Bert", "Cleo")
		heals("Bert"); turnIs("Cleo", "Dora")
		heals("Cleo"); turnIs("Dora", "Anna")
		wow.advance(20)
		heals("Dora"); turnIs("Anna", "Bert") -- nobody can: the one who can the soonest
		wow.advance(45)
		turnIs("Anna", "Bert")
		heals("Anna"); turnIs("Bert")
		withIds = true
	end)
end

wow.test("a heal at the very moment the lock ends is a new one", function()
	start("Anna,Bert")
	heals("Anna"); heals("Bert")
	for _, a in ipairs(people.Anna.auras) do if a[1] == LOCK then a[3] = a[3] + 60 end end
	wow.advance(62)
	turnIs("Bert", "Anna")
	wow.eq(saw("OnYou"), 0)
end)

wow.test("the dead and the offline are passed over, and come back in their place", function()
	start("Anna,Bert,Cleo,Dora")
	heals("Anna"); turnIs("Bert", "Cleo")
	people.Bert.dead, people.Bert.auras = true, {}
	wow.advance(.3); turnIs("Cleo", "Dora")
	people.Cleo.online = false
	wow.advance(.3); turnIs("Dora", "Anna")
	people.Bert.dead = nil -- (back while it is Dora's turn: she keeps it)
	wow.advance(.3); turnIs("Dora", "Bert")
	heals("Dora"); turnIs("Bert", "Anna")
	heals("Bert"); turnIs("Anna", "Dora")
	people.Cleo.online = true
	wow.advance(.3); turnIs("Cleo", "Anna")
end)

wow.test("nobody left: no turn, no error, and it starts again with the first one back", function()
	start("Anna,Bert")
	people.Anna.dead, people.Bert.online = true, false
	wow.advance(1); turnIs(nil)
	people.Bert.online = true
	wow.advance(.3); turnIs("Bert")
end)

wow.test("someone who left the raid does not hold the rotation", function()
	start("Anna,Bert,Gone,Dora")
	heals("Anna"); heals("Bert"); turnIs("Dora", "Anna")
end)

wow.test("a heal out of turn: the turn stays, and that healer is passed over while locked", function()
	start("Anna,Bert,Cleo,Dora")
	heals("Anna"); turnIs("Bert", "Cleo")
	heals("Dora"); turnIs("Bert", "Cleo")
	heals("Bert"); turnIs("Cleo", "Anna")
	heals("Cleo"); turnIs("Anna")
end)

wow.test("the next one heals in the place of who does nothing: the turn goes on after them", function()
	start("Anna,Bert,Cleo,Dora")
	heals("Bert"); turnIs("Cleo", "Dora")
	heals("Anna"); turnIs("Cleo", "Dora") -- (late: nothing changes)
end)

wow.test("you are told: get ready, then your turn, once each", function()
	start("Anna," .. me .. ",Cleo")
	wow.eq(saw("Message", string.format(L["heal_getready"], "Anna")), 1)
	wow.eq(saw("OnYou"), 0)
	heals("Anna"); wow.advance(5)
	wow.eq(saw("OnYou", L["heal_yourturn"]), 1)
	heals(me)
	forget(); wow.advance(5)
	heals("Cleo"); wow.advance(20)
	wow.eq(saw("OnYou"), 0, "Anna is the first able to")
	wow.advance(40)
	turnIs("Anna", me)
	wow.eq(saw("Message", string.format(L["heal_getready"], "Anna")), 1)
	heals("Anna"); wow.advance(1)
	wow.eq(saw("OnYou", L["heal_yourturn"]), 1)
	wow.eq(table.getn(chat), 0, "nothing in the chat by default")
end)

wow.test("your turn while you are still locked: told when you can heal, not before", function()
	start(me .. ",Bert")
	heals(me); wow.advance(5); heals("Bert")
	forget(); wow.advance(50)
	turnIs(me); wow.eq(saw("OnYou"), 0)
	wow.advance(6)
	wow.eq(saw("OnYou", L["heal_yourturn"]), 1)
end)

wow.test("option off: no alert, the rotation goes on", function()
	m.db.profile.healturn = false
	start(me .. ",Bert")
	wow.eq(saw("OnYou"), 0); turnIs(me, "Bert")
	m.db.profile.healturn = true
end)

wow.test("only the raid leader and the assistants set the order", function()
	start("Anna,Bert")
	receive("LoathebHealOrder1 set 9 Cleo,Dora", "Dora"); isOrder("Anna,Bert")
	receive("LoathebHealOrder1 answer 9 Cleo,Dora", "Dora"); isOrder("Anna,Bert")
	wow.advance(1.1); receive("LoathebHealOrder1 set 9 Cleo,Dora", "Stranger"); isOrder("Anna,Bert"); wow.advance(1.1)
	receive("LoathebHealOrder1 set 9 Cleo,Dora", "Helper"); isOrder("Cleo,Dora")
	receive("LoathebHealOrder1 rubbish", "Boss"); receive("LoathebHealOrder1 set x y", "Boss"); isOrder("Cleo,Dora")
	forget(); slash("Anna Bert")
	wow.eq(said(sent, "LoathebHealOrder1"), 0, "a member sends nothing"); isOrder("Cleo,Dora")
	wow.eq(said(printed, L["heal_rights"]), 1)
end)

wow.test("the order is set by hand: names in any case, unknown ones left out, add, remove, auto, clear", function()
	start("Dora,Anna")
	people[me].rank = 1; forget()
	slash("anna, BERT  nobody anna"); isOrder("Anna,Bert")
	wow.eq(said(printed, "nobody"), 1)
	wow.eq(said(sent, "LoathebHealOrder1 set"), 1)
	wow.advance(2); slash("add cleo"); isOrder("Anna,Bert,Cleo")
	wow.advance(2); slash("remove anna"); isOrder("Bert,Cleo")
	wow.advance(2); slash("auto"); isOrder("Anna,Bert,Cleo,Dora," .. me)
	wow.advance(2); slash("say"); wow.eq(said(chat, "RAID||"), 1)
	wow.advance(2); slash("clear"); isOrder("")
	slash(""); slash("add"); slash("remove"); slash("channel")
	people[me].rank = 0
end)

wow.test("an order changed in the fight: the turn goes on in the new one", function()
	start("Anna,Bert,Cleo")
	heals("Anna"); turnIs("Bert", "Cleo")
	receive("LoathebHealOrder1 set 2 Anna,Dora,Bert", "Helper"); wow.advance(.3)
	turnIs("Dora", "Bert")
end)

wow.test("who comes later asks, and the assistants answer; an older answer changes nothing", function()
	start("Anna,Bert"); people[me].rank = 1; BigWigs.db.char.loathebOrder.number = 1
	receive("LoathebHealOrder1 set 7 Bert,Anna", "Boss"); forget()
	receive("LoathebHealAsk1", "Dora"); wow.advance(3)
	wow.eq(said(sent, "LoathebHealOrder1 answer"), 1)
	wow.advance(6); forget(); receive("LoathebHealAsk1", "Dora"); receive("LoathebHealOrder1 answer 7 Bert,Anna", "Boss"); wow.advance(3)
	wow.eq(said(sent, "LoathebHealOrder1 answer"), 0, "someone else already did")
	receive("LoathebHealOrder1 answer 3 Cleo", "Boss"); isOrder("Bert,Anna")
	receive("LoathebHealOrder1 answer 8 Cleo", "Boss"); isOrder("Cleo")
	people[me].rank = 0; wow.advance(6); forget()
	receive("LoathebHealAsk1", "Dora"); wow.advance(3); wow.eq(said(sent, "LoathebHealOrder1"), 0, "a member does not answer")
end)

wow.test("the order is heard while the module is off, and asked for when it is turned on", function()
	start("Anna,Bert"); BigWigs:DisableModule("Loatheb"); wow.advance(6)
	receive("LoathebHealOrder1 set 8 Dora,Cleo", "Boss"); isOrder("Dora,Cleo")
	forget(); BigWigs:EnableModule("Loatheb", true); wow.advance(4)
	wow.eq(said(sent, "LoathebHealAsk1"), 1)
end)

wow.test("a healer out of sight is followed by what they say; only they can say it", function()
	start("Anna,Bert,Cleo")
	people.Anna.far = true
	receive("LoathebHealLock1 Anna", "Dora"); wow.advance(.3); turnIs("Anna", "Bert")
	receive("LoathebHealLock1 Anna.", "Anna"); wow.advance(.3); turnIs("Bert", "Cleo")
	people.Anna.far = nil -- (back: what was put meanwhile is not shown, she is locked all the same)
	heals("Bert"); heals("Cleo"); turnIs("Anna", "Bert")
	local _, state = m:HealerState("Anna"); wow.eq(state, "locked")
end)

wow.test("a lock seen, then out of sight: it lasts to its end; death takes it off", function()
	start("Anna,Bert,Cleo")
	heals("Anna"); heals("Bert"); people.Anna.far = true; wow.advance(20)
	local left, state = m:HealerState("Anna"); wow.eq(state, "locked"); wow.ok(left > 35 and left < 40, left)
	wow.advance(40); left, state = m:HealerState("Anna"); wow.eq(state, "ready")
	people.Anna.far = nil; heals("Cleo"); people.Cleo.dead, people.Cleo.auras = true, {}; wow.advance(1)
	people.Cleo.dead = nil; wow.advance(1); left, state = m:HealerState("Cleo"); wow.eq(state, "ready", "raised: able to heal")
end)

wow.test("your own lock is told once to the others", function()
	start("Anna," .. me); heals(me); wow.advance(10)
	wow.eq(said(sent, "LoathebHealLock1 " .. me), 1)
	start(); receive("LoathebHealOrder1 set 9 -", "Boss"); forget(); heals(me)
	wow.eq(said(sent, "LoathebHealLock1"), 0, "no rotation: nothing to say")
end)

wow.test("come in the middle of the fight: a lock already there has no known end", function()
	start("Anna,Bert"); heals("Anna")
	BigWigs:DisableModule("Loatheb"); wow.advance(20)
	BigWigs:EnableModule("Loatheb", true); m:Engage(); wow.advance(1)
	local left, state = m:HealerState("Anna")
	wow.eq(state, "locked"); wow.eq(left, nil); turnIs("Bert")
end)

wow.test("whispers and channel: an option, for the leader and the assistants", function()
	m.db.profile.healwhisper, m.db.profile.healchannel = true, true
	start("Anna,Bert," .. me); heals("Anna")
	wow.eq(table.getn(chat), 0, "a member says nothing")
	people[me].rank = 1; channels.heal = 5; BigWigs.db.char.loathebChannel = "heal"
	start("Anna,Bert," .. me)
	wow.eq(said(chat, "WHISPER|Anna|" .. L["heal_whisperturn"]), 1)
	wow.eq(said(chat, "WHISPER|Bert|" .. string.format(L["heal_whispernext"], "Anna")), 1)
	forget(); heals("Anna"); wow.advance(3)
	wow.eq(said(chat, "CHANNEL|5|" .. string.format(L["heal_said"], "Anna", "Bert")), 1)
	wow.eq(said(chat, "WHISPER|"), 1, "Bert only: you don't whisper to yourself")
	m.db.profile.healwhisper, m.db.profile.healchannel = false, false
	people[me].rank = 0
end)

wow.test("a wipe: the order stays, the turn starts again", function()
	start("Anna,Bert,Cleo"); heals("Anna"); heals("Bert"); turnIs("Cleo")
	BigWigs:BigWigs_RebootModule("Loatheb")
	for _, p in pairs(people) do p.auras = {} end
	m:Engage(); wow.advance(6); isOrder("Anna,Bert,Cleo"); turnIs("Anna", "Bert")
	BigWigs:DisableModule("Loatheb")
end)

local function frame() return getglobal("BigWigsLoathebHealers") end
local function line(i)
	local row = frame().rows[i]
	return row.number:GetText() .. " " .. row.name:GetText() .. " " .. row.state:GetText(), row.light:IsShown() and true or false
end
local function shown() return frame() and frame():IsShown() and true or false end

wow.test("the list: the turn, the seconds left, the dead, the offline", function()
	start("Anna,Bert,Cleo,Dora," .. me)
	heals("Anna"); people.Cleo.dead = true; people.Dora.online = false; wow.advance(9.5)
	wow.ok(shown(), "shown to a healer of the rotation")
	wow.eq(line(1), "1 Anna 50")
	local text, light = line(2); wow.eq(text, "2 Bert " .. L["heal_now"]); wow.eq(light, true)
	wow.eq(line(3), "3 Cleo " .. L["heal_dead"]); wow.eq(line(4), "4 Dora " .. L["heal_offline"])
	text, light = line(5); wow.eq(text, "5 " .. me .. " " .. L["heal_next"]); wow.eq(light, false)
	receive("LoathebHealOrder1 set 50 Bert," .. me, "Boss"); wow.advance(.5)
	wow.eq(frame().rows[3].name:GetText(), "", "a shorter order leaves no old line")
	BigWigs:DisableModule("Loatheb"); wow.eq(shown(), false, "gone with the boss")
end)

wow.test("the list: for the healers of the rotation, the leader and the assistants; closed by hand; its option", function()
	start("Anna,Bert"); wow.eq(shown(), false, "not one of them")
	people[me].rank = 1; start("Anna,Bert"); wow.eq(shown(), true, "assistant")
	slash("hide"); wow.advance(1); wow.eq(shown(), false)
	slash("show"); wow.eq(shown(), true)
	m:SetOption("healers", false); wow.eq(shown(), false); m:SetOption("healers", true); wow.eq(shown(), true)
	BigWigs:DisableModule("Loatheb"); wow.eq(shown(), false)
	wow.advance(2); slash("Dora Cleo"); wow.advance(.5); wow.eq(shown(), true, "who sets the order sees it at once, before the boss")
	wow.eq(line(1), "1 Dora " .. L["heal_ready"])
	wow.advance(2); slash("clear"); wow.eq(shown(), false)
	people[me].rank = 0
end)
