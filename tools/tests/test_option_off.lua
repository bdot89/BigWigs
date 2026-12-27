-- From the addon folder: wowtest . Raids/* tools/tests/test_option_off.lua
-- An option turned off shows nothing on your side, and only that: what is sent to the raid and
-- what the module follows stay the same. The alerts below did not look at their option.

UnitClass = function() return "Mage", "MAGE" end
wow.advance(20)
BigWigs:ToggleActive(true)
local BB = AceLibrary("Babble-Boss-2.2")

local log, synced = {}, {}
local watcher = {}
AceLibrary("AceEvent-2.0"):embed(watcher)
watcher:RegisterEvent("BigWigs_Message", function(t) table.insert(log, "message " .. t) end)
watcher:RegisterEvent("BigWigs_Sound", function(sound) table.insert(log, "sound " .. tostring(sound)) end)
watcher:RegisterEvent("BigWigs_StartBar", function(_, t) table.insert(log, "bar " .. t) end)
watcher:RegisterEvent("BigWigs_ShowWarningSign", function() table.insert(log, "sign") end)
local function drain(t)
	local s = table.concat(t, "; ")
	while table.getn(t) > 0 do table.remove(t) end
	return s
end

-- `play(m)` does what the fight does, twice: with the option on, `shown` is what you get; with it
-- off, nothing. `check(m, sent)` is run after both: what must not depend on the option.
local function option(raid, name, key, what, play, shown, check)
	-- (BigWigs alone: the raid folders are not loaded)
	if not BigWigs:HasModule(BB:HasTranslation(name) and BB[name] or name) then
		return wow.test(name .. ": " .. raid .. " is not loaded", function() end)
	end
	wow.test(name .. ": " .. what, function()
		local m = BigWigs:GetModule(BB:HasTranslation(name) and BB[name] or name)
		BigWigs:EnableModule(m:ToString())
		m.db.profile.abilitySettings = nil
		m.Sync = function(_, sync) table.insert(synced, sync) end
		for _, on in ipairs({ true, false }) do
			m.db.profile[key] = on
			m:CancelAllScheduledEvents()
			drain(log)
			drain(synced)
			play(m)
			wow.eq(drain(log), on and shown or "", on and "on" or "off")
			if check then check(m, drain(synced)) end
		end
		m.db.profile[key] = true
		m.Sync = nil
	end)
end
local function has(s, what) return string.find(s, what, 1, true) and true or false end

option("KarazhanUpper", "Ley-Watcher Incantagos", "cursewarning", "the curse coming at 38% of his health", function(m)
	m.curseWarned = nil
	m:BossHealth({ percent = 50 })
	m:BossHealth({ percent = 38 })
	m:BossHealth({ percent = 37 })
end, "message 38% - CURSE OF MANASCALE coming at 33%!", function(m)
	wow.eq(m.bossHealth, 37)
	wow.ok(m.curseWarned)
end)

option("AQ40", "Princess Huhuran", "noxiouspoison", "the icon of Noxious Poison on you", function(m)
	m:Event("You are afflicted by Noxious Poison.")
end, "sign")
option("AQ40", "Princess Huhuran", "wyvernsting", "the icon of Wyvern Sting on you", function(m)
	m:Event("You are afflicted by Wyvern Sting.")
end, "sign", function(_, sent) wow.ok(has(sent, "HuhuranWyvern"), sent) end)

option("Naxxramas", "Grobbulus", "cloud", "standing in a cloud", function(m)
	m:Event("Grobbulus Cloud's Poison hits you for 1000 Nature damage.")
end, "sign; sound Info")

option("Naxxramas", "Instructor Razuvious", "shout", "the first shout, from his first target", function(m)
	m.watchStopped = nil
	m.CancelWatchCreature = function(self) self.watchStopped = true end
	m:RazuviousTarget({ targetName = "Tester" })
	m.CancelWatchCreature = nil
	wow.advance(23)
end, "bar Disrupting Shout; sign", function(m) wow.ok(m.watchStopped) end)

option("EmeraldSanctum", "Sanctum Wyrm", "volley", "the volley that hits you", function(m)
	m:Event("Sanctum Wyrm's Poison Bolt Volley hits you for 500 Nature damage.")
end, "message Get max range to avoid Poison Volley!; sound Info", function(_, sent) wow.ok(has(sent, "Volley"), sent) end)

option("KarazhanUpper", "Kara Trash", "mana_buildup", "Mana Buildup gone from you", function(m)
	m:RemoveEvent("Your Mana Buildup is removed.")
end, "message Mana Buildup dispelled.")

option("AQ20", "Ayamiss the Hunter", "sacrifice", "the first larva", function(m)
	m:OnEngage()
end, "bar Larva/Sacrifice CD")

option("Karazhan", "Clawlord Howlfang", "dpsstacks", "your stacks gone, turned off during the fight", function(m)
	local on = m.db.profile.dpsstacks
	m.db.profile.dpsstacks = true
	for i = 1, 60 do m:MyStacks(i) end
	drain(log)
	m.db.profile.dpsstacks = on
	m:MyStacksGone()
	m.db.profile.dpsstacks = true
	m:MyStacksGone() -- (told once: gone is gone, whatever the option)
end, "message Stacks gone - back in!; sound Info")

if BigWigs:HasModule("Kara Trash") then
	wow.test("Kara Trash: the bar of Overflowing Arcana counts your stacks up to 5, red to green, with no icon", function()
		local m = BigWigs:GetModule("Kara Trash")
		BigWigs:EnableModule("Kara Trash")
		m.db.profile.abilitySettings = nil
		local bars = AceLibrary("CandyBar-2.2").var.handlers
		local function bar() return bars["BigWigsBar Overflowing Arcana dot stacks"] end
		local function stacks(n) -- the name of the sync has the revision of the module
			m.db.profile.overflowing_arcana = true
			m:BigWigs_RecvSync("OverflowingArcana" .. m.revision, UnitName("player") .. n)
		end
		for n = 1, 4 do
			stacks(n)
			wow.eq(bar().time - bar().elapsed, n)
			wow.eq(bar().time, 5)
			wow.eq(bar().icon, nil)
			wow.ok(bar().gradienttable, "red to green")
			local red, green = bar().gradienttable[1], bar().gradienttable[2]
			wow.ok(red[1] > red[2] and green[2] > green[1])
		end
		m:TriggerEvent("BigWigs_StopCounterBar", m, "Overflowing Arcana dot stacks")
		m.db.profile.overflowing_arcana = false
		m:BigWigs_RecvSync("OverflowingArcana" .. m.revision, UnitName("player") .. "1")
		wow.eq(bar(), nil)
		m.db.profile.overflowing_arcana = true
	end)
end
