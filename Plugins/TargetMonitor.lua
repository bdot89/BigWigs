
------------------------------
--      Are you local?      --
------------------------------

local enablezones, enablemobs = {}, {}
-- mob name -> module name, for the modules asking to be enabled from a nameplate
-- (module.plateEnable) in the current zone
local platemobs = {}


---------------------------------
--      Addon Declaration      --
---------------------------------

BigWigsTargetMonitor = BigWigs:NewModule("Target Monitor")


------------------------------
--      Initialization      --
------------------------------

function BigWigsTargetMonitor:OnEnable()
	-- the modules registered while this plugin was off (the core is, outside a raid group,
	-- while a raid's pack is loaded on entering it) sent their event to nobody: read them all
	for name,module in self.core:IterateModules() do
		self:BigWigs_RegisterForTargetting(module.zonename, module.enabletrigger)
	end
	self:RegisterEvent("BigWigs_RegisterForTargetting")
	self:RegisterEvent("BigWigs_ModulePackLoaded", "ZONE_CHANGED_NEW_AREA")
	self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
	-- (this plugin can be on before the core is, with no zone name to read yet at a login)
	self:RegisterEvent("BigWigs_CoreEnabled", "ZONE_CHANGED_NEW_AREA")
	self:ZONE_CHANGED_NEW_AREA()
end


------------------------------
--      Event Handlers      --
------------------------------

function BigWigsTargetMonitor:BigWigs_RegisterForTargetting(zone, mob)
	if type(zone) == "string" then enablezones[zone] = true
	elseif type(zone) == "table" then
		for _,z in pairs(zone) do enablezones[z] = true end
	end

	if type(mob) == "string" then mob = { mob } end
	if type(mob) == "table" then
		for _,m in pairs(mob) do
			for _,name in ipairs(self.core:MobNames(m)) do enablemobs[name] = true end
		end
	end
end


function BigWigsTargetMonitor:ZONE_CHANGED_NEW_AREA()
	if enablezones[self.core:ZoneName(GetRealZoneText())] then
		self.monitoring = true
		--~~ self:TriggerEvent("BigWigs_Message", L["Target monitoring enabled"], "LtBlue", true, false)
		self:RegisterEvent("PLAYER_TARGET_CHANGED")
		self:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
		self:StartPlateWatch()
	elseif self.monitoring then
		self:StopPlateWatch()
		self.monitoring = nil
		--~~ self:TriggerEvent("BigWigs_Message", L["Target monitoring disabled"], "LtBlue", true, false)
		if self:IsEventRegistered("PLAYER_TARGET_CHANGED") then
			self:UnregisterEvent("PLAYER_TARGET_CHANGED")
		end
		if self:IsEventRegistered("UPDATE_MOUSEOVER_UNIT") then
			self:UnregisterEvent("UPDATE_MOUSEOVER_UNIT")
		end
	end
end


-- SuperWoW + nampower: a module with plateEnable (Wyrmguards, whose bars read the
-- mobs' auras) is enabled as soon as one of its mobs has a nameplate, before anyone
-- targets or mouses over it
function BigWigsTargetMonitor:StartPlateWatch()
	self:StopPlateWatch()
	if not SUPERWOW_VERSION or not GetUnitField or not BigWigs.GetNameplateGuids then return end
	local zone, any = GetRealZoneText(), false
	for name, module in self.core:IterateModules() do
		if module.plateEnable and self.core:ZoneIsTrigger(module, zone) then
			local t = module.enabletrigger
			if type(t) == "string" then t = { t } end
			if type(t) == "table" then
				for _, mob in pairs(t) do
					for _, shown in ipairs(self.core:MobNames(mob)) do platemobs[shown] = name end
					any = true
				end
			end
		end
	end
	if any then
		self:ScheduleRepeatingEvent("BigWigsPlateWatch", self.PlateWatch, 1, self)
	end
end

function BigWigsTargetMonitor:StopPlateWatch()
	platemobs = {}
	if self:IsEventScheduled("BigWigsPlateWatch") then
		self:CancelScheduledEvent("BigWigsPlateWatch")
	end
end

function BigWigsTargetMonitor:PlateWatch()
	local guids, n = BigWigs:GetNameplateGuids()
	for i = 1, n or 0 do
		local guid = guids[i]
		local ok, name = pcall(UnitName, guid)
		local module = ok and name and platemobs[name]
		if module and not self.core:IsModuleActive(module) and not UnitIsDead(guid) then
			self:TriggerEvent("BigWigs_TargetSeen", name, guid)
		end
	end
end

function BigWigsTargetMonitor:UPDATE_MOUSEOVER_UNIT()
	self:TargetCheck("mouseover")
end


function BigWigsTargetMonitor:PLAYER_TARGET_CHANGED()
	self:TargetCheck("target")
end


function BigWigsTargetMonitor:TargetCheck(unit)
	local n = UnitName(unit)
	if not n or UnitIsCorpse(unit) or UnitIsDead(unit) or UnitPlayerControlled(unit) then return end
	if enablemobs[n] then self:TriggerEvent("BigWigs_TargetSeen", n, unit) end
end

