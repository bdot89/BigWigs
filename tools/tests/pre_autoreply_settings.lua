-- wowtest --pre: saved variables written by BigWigs 2.0.28 or older, with the settings of the
-- AutoReply plugin (removed in 2.0.29): its options, and the plugin turned off by the player
BigWigsDB = {
	namespaces = {
		AutoReply = {
			profiles = {
				Default = { statusRequest = true, healthStatus = true, playersAlive = false },
			},
		},
		Bars = {
			profiles = { Default = { scale = 1.3 } },
		},
	},
	disabledModules = {
		Default = { AutoReply = true, Threat = true },
	},
}
