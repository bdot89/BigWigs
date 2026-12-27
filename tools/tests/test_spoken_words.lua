-- From the addon folder: wowtest . Raids/MC tools/tests/test_spoken_words.lua
-- The spoken words (issue #208, Abilities.lua): off by default, the word in the place of the sound,
-- for who has to act, once per alert; a sound the player chose comes first.

local you = UnitName("player")
wow.advance(20)
BigWigs:ToggleActive(true)

local m, L = BigWigs:ModuleDeclaration("Word Dummy", "Molten Core")
m.revision = 1
m.enabletrigger = "Word Dummy"
m.toggleoptions = { "bomb", "curse", "bosskill" }
m.abilities = { bomb = "bar message sound sign me", curse = "message sound for:curse" }
L:RegisterTranslations("enUS", function() return {
	cmd = "WordDummy",
	bomb_cmd = "bomb", bomb_name = "Bomb", bomb_desc = "Bomb",
	curse_cmd = "curse", curse_name = "Curse", curse_desc = "Curse",
} end)
if not m.db then BigWigs:RegisterModule("Word Dummy", m) end
BigWigs:EnableModule("Word Dummy")

-- what is really played
local played = {}
PlaySoundFile = function(file) local _, _, name = string.find(file, "([^\\]+)$") table.insert(played, name) end
PlaySound = function(name) table.insert(played, name) end
local function heard()
	local s = table.concat(played, ", ")
	played = {}
	return s
end
local can -- what the player can answer
local canAnswer = BigWigs.CanAnswer
BigWigs.CanAnswer = function() return can end
local function reset(words)
	m.db.profile.abilitySettings = nil
	BigWigsSound.db.profile.words = words
	BigWigsSound.db.profile.defaultonly = false
	BigWigs.db.profile.allalerts = true
	can = true
	wow.advance(5)
	played = {}
end
local function bomb(player)
	m:Ability("bomb", player):Say("runaway"):Message("m", "Personal", true, "Alarm")
	m:Ability("bomb", player):Say("runaway"):Sound("RunAway")
end
local function curse(player)
	m:Ability("curse", player, "curse"):Say("dispel"):Message("c", "Urgent", false, nil, false)
	m:Ability("curse", player, "curse"):Say("dispel"):Sound("Info")
end

wow.test("off by default: the usual sounds", function()
	wow.eq(BigWigsSound.defaultDB.words, false)
	reset(false)
	bomb(you)
	wow.eq(heard(), "Alarm.mp3, RunAway.wav")
	curse("Someone")
	wow.eq(heard(), "RaidWarning, Info.ogg")
end)

wow.test("on: the word, once, in the place of both sounds", function()
	reset(true)
	bomb(you)
	wow.eq(heard(), "SayRunAway.wav")
	wow.advance(2)
	bomb() -- (no player named: about this one)
	wow.eq(heard(), "SayRunAway.wav")
	curse("Someone")
	wow.eq(heard(), "SayDispel.wav")
end)

wow.test("run away is not said about someone else", function()
	reset(true)
	bomb("Someone")
	wow.eq(heard(), "Alarm.mp3, RunAway.wav")
end)

wow.test("dispel is only said to who can, even with every alert shown", function()
	reset(true)
	can = false
	curse("Someone")
	wow.eq(heard(), "RaidWarning, Info.ogg")
	BigWigs.db.profile.allalerts = false
	curse("Someone")
	wow.eq(heard(), "", "and nothing at all when the alert is hidden")
end)

wow.test("an alert for everyone: the word only for who can, the message stays", function()
	reset(true)
	local need
	BigWigs.CanAnswer = function(_, n) need = n return can end
	m:Ability("bomb"):Say("dispel", "purge"):Sound("Info")
	wow.eq(heard(), "SayDispel.wav")
	wow.eq(need, "purge")
	wow.advance(2)
	can = false
	m:Ability("bomb"):Say("dispel", "purge"):Sound("Info")
	wow.eq(heard(), "Info.ogg")
	BigWigs.CanAnswer = function() return can end
end)

wow.test("taunt is not said to who it is on", function()
	reset(true)
	m:Ability("curse", you, "taunt"):Say("taunt"):Sound("Alarm")
	wow.eq(heard(), "Alarm.mp3")
	m:Ability("curse", "Someone", "taunt"):Say("taunt"):Sound("Alarm")
	wow.eq(heard(), "SayTaunt.wav")
end)

wow.test("the player's choice comes first", function()
	reset(true)
	BigWigs:SetAbilitySetting(m, "bomb", "sound", "Beware")
	bomb(you)
	wow.eq(heard(), "Beware.wav")
	wow.advance(2)
	BigWigs:SetAbilitySetting(m, "bomb", "sound", false)
	bomb(you)
	wow.eq(heard(), "")
	reset(true)
	BigWigsSound.db.profile.defaultonly = true
	bomb(you)
	wow.eq(heard(), "RaidWarning, RaidWarning")
end)

wow.test("an alert about you: the word in the place of its sound, delayed calls too", function()
	reset(true)
	m:Ability("bomb", you):Say("move"):OnYou("Move!")
	wow.eq(heard(), "SayMove.wav")
	wow.advance(2)
	m:Ability("bomb"):Say("runaway"):DelayedSound(1, "RunAway")
	m:Ability("bomb"):Say("runaway"):DelayedMessage(1, "later", "Urgent")
	wow.advance(1.2)
	wow.eq(heard(), "SayRunAway.wav")
end)

wow.test("a real boss: Lucifron's curse says dispel", function()
	reset(true)
	local boss = BigWigs:GetModule("Lucifron")
	BigWigs:EnableModule("Lucifron")
	boss.db.profile.curse = true
	wow.advance(2)
	played = {}
	boss:Curse()
	wow.eq(heard(), "SayDispel.wav")
end)

BigWigs.CanAnswer = canAnswer
