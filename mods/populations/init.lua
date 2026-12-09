-- Populations: villagers are people (Mineclonia port of the Fabric mod).
populations = {}
local modpath = core.get_modpath("populations")
populations.names = dofile(modpath .. "/names.lua")
dofile(modpath .. "/settings.lua")
dofile(modpath .. "/tags.lua")
dofile(modpath .. "/people.lua")
dofile(modpath .. "/arms.lua")
dofile(modpath .. "/combat.lua")
dofile(modpath .. "/zombie.lua")
dofile(modpath .. "/spacing.lua")
dofile(modpath .. "/social.lua") -- after spacing.lua: it works on the schedule that one extends
if core.get_modpath("hq") then
	hq.register_shortcut({ id = "populations", name = "Populations", command = "pop", icon = "mcl_core:emerald", short = "PO" })
end
dofile(modpath .. "/doors.lua")
dofile(modpath .. "/wander.lua")
