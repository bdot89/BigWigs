-- From the addon folder: wowtest . tools/tests/test_ability_links.lua
-- Which bars, messages, sounds and big icons of the raids name their ability (self:Ability, see
-- Abilities.lua, issue #209). An alert without one fails, unless its line says why
-- ("-- no ability: <reason>").
-- And what a module offers (module.abilities) is what its alerts really are, with what they call
-- for ("for:interrupt": the third argument of self:Ability and self:AbilityFor, issue #212).

-- the setting(s) an alert answers to. A message always has a sound: the usual one when none is named
local KINDS = {
	Bar = "bar", DelayedBar = "bar", IntervalBar = "bar", DelayedIntervalBar = "bar", ClickBar = "bar", DelayedClickBar = "bar",
	MonitorBar = "bar", DelayedMonitorBar = "bar", CounterBar = "bar", DebuffBar = "bar", StartBar = "bar",
	OnYou = "message sound", UnderYou = "message sound", HasOnYou = "",
	Message = "message sound", DelayedMessage = "message sound", MobCastMessage = "message sound",
	Sound = "sound", DelayedSound = "sound",
	WarningSign = "sign", DelayedWarningSign = "sign", DebuffSign = "sign",
	Countdown = "countdown",
}
local EVENTS = { "StartBar", "StartIntervalBar", "StartMonitorBar", "StartCounterBar", "StartHPBar", "Message", "Sound", "ShowWarningSign" }

local function read(path)
	local f = wow.io.open(path, "rb")
	local s = f:read("*a")
	f:close()
	return s
end

-- a module method named like one of BigWigs' own takes its place, also for the code of BigWigs that
-- calls it (Moam's CancelCountdown broke every RemoveBar of his). Those are meant to be replaced
-- (Inject: a method of Ace, for the classes only):
local MEANT = {}
for name in string.gfind("OnSetup OnEngage OnDisengage OnEnemyDeath OnFriendlyDeath CheckForWipe CheckForBossDeath Victory Test BigWigs_RecvSync CHAT_MSG_COMBAT_FRIENDLY_DEATH CHAT_MSG_COMBAT_HOSTILE_DEATH Inject", "%S+") do MEANT[name] = true end

local NEEDS = { interrupt = true, magic = true, curse = true, poison = true, disease = true, purge = true, tranq = true, mindcontrol = true, taunt = true }

local linked, wrong, reasons = {}, {}, 0
local replaced = {}
local byClass = 0
local function scan(raid, file, src)
	local number, offered, used = 0, {}, {}
	local _, _, block = string.find(src, "\nmodule%.abilities = (%b{})")
	for key, fields in string.gfind(block or "", '\n%s*([%w_]+) = "([^"]*)"') do offered[key] = fields end
	local _, _, options = string.find(src, "module%.toggleoptions%s*=%s*(%b{})")
	local function called(key, needs, where)
		used[key] = used[key] or {}
		for need in string.gfind(needs, "[^+]+") do
			used[key]["for:" .. need] = where
			if not NEEDS[need] then table.insert(wrong, where .. " unknown need " .. need) end
		end
	end
	-- an option whose default depends on the class (issue #212): on for the raid leader (module.leaderOn), or its
	-- line says "not in leaderOn" and why; read by self:IsOn(key), never in the profile
	local _, _, defaults = string.find(src, "\nmodule%.defaultDB = (%b{})")
	local _, _, leads = string.find(src, "\nmodule%.leaderOn = (%b{})")
	for line in string.gfind(defaults or "", "[^\n]+") do
		local _, _, key, value = string.find(line, "^%s*([%w_]+) = ([^,]+)")
		if key and value ~= "true" and value ~= "false" and value ~= "nil" and not tonumber(value) and not string.find(value, '^"') and not string.find(line, "not in leaderOn: %S") then
			byClass = byClass + 1
			if not string.find(leads or "", "[{ ]" .. key .. " = true") then table.insert(wrong, raid .. "/" .. file .. " " .. key .. ": default by class, not in leaderOn") end
		end
	end
	for key in string.gfind(leads or "", "([%w_]+) = true") do
		if string.find(src, "db%.profile%." .. key .. "[^%w_]") and not string.find(src, "not self%.db%.profile%." .. key .. " then BigWigsFrostBlast") then table.insert(wrong, raid .. "/" .. file .. " " .. key .. ": self:IsOn, not db.profile") end
	end
	for name in string.gfind(src, "\nfunction module:([%w_]+)") do
		if BigWigs.modulePrototype[name] and not MEANT[name] then table.insert(replaced, raid .. "/" .. file .. " " .. name) end
	end
	for line in string.gfind(src, "([^\n]*)\n") do
		number = number + 1
		local where = raid .. "/" .. file .. ":" .. number
		local code = string.gsub(line, "%-%-.*", "")
		-- the spoken word of an alert (issue #208): interrupt, dispel and taunt are only for who can answer
		for chain, word, wordNeed in string.gfind(code, '(self:Ability[For]*%b()):Say%("(%a+)"([^%)]*)%)') do
			if wordNeed == "" and (word == "interrupt" or word == "dispel" or word == "taunt")
				and not (string.find(chain, ', "[%a+]+"%)$')) then
				table.insert(wrong, raid .. "/" .. file .. " " .. word .. " without a need: " .. chain)
			end
		end
		code = string.gsub(code, ":Say%b()", "")
		local plain = 0
		for _, method in string.gfind(code, "([%w_]+):([%w_]+)%(") do
			if KINDS[method] and method ~= "Countdown" and not string.find(code, "^%s*function ") then plain = plain + 1 end
		end
		for _, event in ipairs(EVENTS) do
			if string.find(code, '"BigWigs_' .. event .. '"', 1, true) and string.find(code, "TriggerEvent%(") or string.find(code, 'ScheduleEvent%(.*"BigWigs_' .. event .. '"') then
				if not string.find(code, "BigWigs:AbilitySetting(", 1, true) and not string.find(line, "(Wants)", 1, true) then plain = plain + 1 end
			end
		end
		if plain > 0 then
			if string.find(line, "%-%- no ability: %S") then
				reasons = reasons + 1
			else
				table.insert(wrong, where)
			end
		end
		for keys, player, method, asked in string.gfind(code, 'self:Ability[For]*%("([^"]+)"([^%)]*)%):([%w_]+)%("?(%w*)') do
			if method == "Wants" then method = asked end
			linked[raid] = (linked[raid] or 0) + 1
			for key in string.gfind(keys, "[^+]+") do
				if not (options and string.find(options, '"' .. key .. '"', 1, true)) then table.insert(wrong, where .. " no option " .. key) end
				used[key] = used[key] or {}
				for kind in string.gfind(KINDS[method] or method, "%S+") do used[key][kind] = where end
				local _, _, need = string.find(player, '^,.*, "([^"]+)"$')
				if need then called(key, need, where) end
				if player ~= "" and not string.find(player, "^, nil,") and method ~= "Bar" and method ~= "DebuffBar" then used[key].me = where end
			end
		end
		-- (a whole block for some players only would keep it from the raid leader and from the raid warnings)
		if string.find(code, "self:IsFor(", 1, true) then table.insert(wrong, where .. " IsFor: name the need in self:AbilityFor") end
		-- an alert shown by the module's own means
		for key in string.gfind(code, 'self:Ability%("([^"]+)"%)%s*$') do used[key] = { bar = where } end
	end
	for key, fields in pairs(offered) do
		-- ("for:magic+curse" stands for "for:magic for:curse")
		local _, _, needs = string.find(fields, " for:(%S+)")
		if needs then fields = string.gsub(fields, " for:%S+", "") .. " for:" .. string.gsub(needs, "%+", " for:") end
		offered[key] = fields
	end
	for key, kinds in pairs(used) do
		for kind, where in pairs(kinds) do
			if not string.find(" " .. (offered[key] or "") .. " ", " " .. kind .. " ", 1, true) then table.insert(wrong, where .. " " .. key .. ": " .. kind .. " not offered") end
		end
	end
	for key, fields in pairs(offered) do
		for field in string.gfind(fields, "%S+") do
			if not (used[key] and used[key][field]) then table.insert(wrong, raid .. "/" .. file .. " " .. key .. ": " .. field .. " offered for nothing") end
		end
	end
end

for _, entry in ipairs(wow.sys.dir("Raids")) do
	local raid = entry.name
	if entry.dir and not string.find(raid, "^%.") then
		for _, lua in ipairs(wow.sys.dir("Raids/" .. raid)) do
			local file = lua.name
			if string.find(file, "%.lua$") then scan(raid, file, read("Raids/" .. raid .. "/" .. file) .. "\n") end
		end
	end
end

wow.test("no module replaces an alert method of BigWigs by accident", function()
	table.sort(replaced)
	wow.eq(table.concat(replaced, "\n"), "")
end)

wow.test("every alert names its ability or says why not", function()
	wow.ok(byClass > 10, "options by class: " .. byClass)
	wow.ok(reasons > 0 and linked.MC and linked.MC > 150 and linked.TMH, "the modules were read")
	table.sort(wrong)
	wow.eq(table.concat(wrong, "\n"), "")
end)
