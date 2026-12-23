-- From the addon folder:
-- wowtest . Raids/MC Raids/Naxxramas Raids/BWL tools/tests/test_say_countdown.lua
-- The /say countdown of a debuff on the player (Core.lua, SayCountdown, issue #203): the last
-- three seconds, and nothing more once it faded, the player died or the fight is over.

local you = UnitName("player")
-- (in steps of a fifth of a second: twice as fast as the default)
local function advance(seconds) wow.advance(seconds, .2) end
local said, dead, hasAura = {}, nil, nil
SendChatMessage = function(text, kind) if kind == "SAY" then table.insert(said, text) end end
UnitIsDeadOrGhost = function(u) return u == "player" and dead or nil end
BigWigsWorldIcons.UnitHasAura = function() return hasAura end
-- (once logged in: out of a raid BigWigs turns itself off then)
advance(15)
BigWigs:ToggleActive(true)

-- module, option, sync that puts it, sync that ends it, seconds, first /say, countdown
local LIST = {
	{ "Baron Geddon", "bomb", "Bomb", "BombFade", 8, " is the Bomb!", "Bomb " },
	{ "Grobbulus", "inject", "Inject", "InjectFade", 10, "Inject on ", "Cloud in " },
	{ "Vaelastrasz the Corrupt", "adrenaline", "AdrenalinePlayer", "AdrenalinePlayerFade", 20, " has Burning Adrenaline!", "Explosion in " },
}
local function start(e)
	local m = BigWigs:GetModule(e[1])
	BigWigs:EnableModule(m:ToString())
	m.engaged = nil
	m:Engage()
	said, dead, hasAura = {}, nil, nil
	m[e[3]](m, you)
	wow.eq(table.getn(said), 1, "the /say of the debuff")
	wow.ok(string.find(said[1], e[6], 1, true), said[1])
	return m
end
local function stop(m)
	BigWigs:DisableModule(m:ToString())
	BigWigsPlayerDebuffs:RemoveAll()
	advance(.5)
end
local function counted(e) -- the countdown said so far, as "321"
	local t = ""
	for i = 1, table.getn(said) do
		if string.sub(said[i], 1, string.len(e[7])) == e[7] then t = t .. string.sub(said[i], string.len(e[7]) + 1) end
	end
	return t
end

for _, entry in ipairs(LIST) do
	local e = entry
	local name = e[1] .. ": "

	wow.test(name .. "3, 2, 1, and only over the last three seconds", function()
		local m = start(e)
		advance(e[5] - 3.5)
		wow.eq(counted(e), "")
		advance(.8)
		wow.eq(counted(e), "3")
		advance(1)
		wow.eq(counted(e), "32")
		advance(1)
		wow.eq(counted(e), "321")
		advance(5)
		wow.eq(counted(e), "321")
		stop(m)
	end)

	wow.test(name .. "another raider's late sync does not start it again", function()
		local m = start(e)
		advance(e[5] - 5)
		m[e[3]](m, you)
		advance(8)
		wow.eq(counted(e), "321")
		stop(m)
	end)

	wow.test(name .. "stops at the fade", function()
		local m = start(e)
		advance(e[5] - 2.5)
		wow.eq(counted(e), "3")
		m[e[4]](m, you)
		advance(4)
		wow.eq(counted(e), "3")
		stop(m)
	end)

	wow.test(name .. "stops at the player's own fade line", function()
		local m = start(e)
		advance(e[5] - 2.5)
		local aura = ({ bomb = "Living Bomb", inject = "Mutating Injection", adrenaline = "Burning Adrenaline" })[e[2]]
		wow.fire("CHAT_MSG_SPELL_AURA_GONE_SELF", aura .. " fades from you.")
		advance(4)
		wow.eq(counted(e), "3")
		stop(m)
	end)

	wow.test(name .. "stops at the player's death", function()
		local m = start(e)
		advance(e[5] - 2.5)
		dead = 1
		advance(1)
		dead = nil
		advance(4)
		wow.eq(counted(e), "3")
		stop(m)
	end)

	wow.test(name .. "stops when the fight is over", function()
		local m = start(e)
		advance(e[5] - 2.5)
		m:Disengage()
		advance(4)
		wow.eq(counted(e), "3")
		stop(m)
	end)

	wow.test(name .. "nothing out of the fight, nor with the option off", function()
		local m = start(e)
		m.db.profile[e[2]] = false
		advance(25)
		wow.eq(counted(e), "")
		m.db.profile[e[2]] = true
		m.engaged = false
		said = {}
		m:SayCountdown(e[2], e[7], 5)
		advance(4)
		wow.eq(table.getn(said), 0)
		stop(m)
	end)

	wow.test(name .. "nobody else hears it in test mode", function()
		BigWigs:SetTestMode(true)
		said = {}
		local m = BigWigs:GetModule(e[1])
		BigWigs:EnableModule(m:ToString())
		m:Engage()
		m[e[3]](m, you)
		advance(25)
		wow.eq(table.getn(said), 0)
		stop(m)
		BigWigs:SetTestMode(false)
		BigWigs:ToggleActive(true)
	end)
end

wow.test("dispelled without a fade line: the aura itself is read", function()
	for i = 1, 2 do
		local e = LIST[i]
		local m = start(e)
		hasAura = true
		advance(e[5] - 2.5)
		wow.eq(counted(e), "3")
		hasAura = false
		advance(4)
		wow.eq(counted(e), "3")
		stop(m)
	end
end)

wow.test("Vaelastrasz: cast again while it is there, the countdown starts again", function()
	local e = LIST[3]
	local m = start(e)
	advance(17.5)
	wow.eq(counted(e), "3")
	m:UNIT_CASTEVENT("player", nil, "CAST", 23620)
	advance(16)
	wow.eq(counted(e), "3")
	advance(4)
	wow.eq(counted(e), "3321")
	stop(m)
end)
