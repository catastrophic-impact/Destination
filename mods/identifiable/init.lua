-- Identifiable (Luanti/Mineclonia port of the Fabric mod): a panel naming what you look at.
if destination_features and not destination_features.enabled("identifiable") then return end -- switched off for this world (launcher: world features)
identifiable = {}
local path = core.get_modpath("identifiable")
dofile(path .. "/settings.lua")
dofile(path .. "/info.lua")
dofile(path .. "/hud.lua")
dofile(path .. "/ui.lua")
dofile(path .. "/tags.lua")
dofile(path .. "/main.lua")
core.log("action", "[identifiable] loaded")
