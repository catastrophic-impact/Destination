-- Small fixes for upstream Mineclonia behaviour that need no game patch. This file: the boy start and the list of parts; the rest is in the files below.

luanti_fixes = luanti_fixes or {} -- shared table of the parts below (gamemode, hardcore, ...)

-- New players always start as the boy (Mineclonia picks the boy or the girl at random). Players who already have a saved skin keep it.
if core.get_modpath("mcl_skins") then
	core.register_on_newplayer(function(player)
		if mcl_skins.steve and mcl_skins.steve.base_color then
			player:get_meta():set_string("mcl_skins:skin", core.serialize(table.copy(mcl_skins.steve)))
		end
	end)
end

dofile(core.get_modpath("luanti_fixes") .. "/features.lua") -- first: other mods ask it whether they are switched on
dofile(core.get_modpath("luanti_fixes") .. "/flood.lua")
dofile(core.get_modpath("luanti_fixes") .. "/gamemode.lua")
dofile(core.get_modpath("luanti_fixes") .. "/gamemode_commands.lua")
dofile(core.get_modpath("luanti_fixes") .. "/hardcore.lua")
dofile(core.get_modpath("luanti_fixes") .. "/op.lua")
dofile(core.get_modpath("luanti_fixes") .. "/creative_swap.lua")
dofile(core.get_modpath("luanti_fixes") .. "/fovfix.lua")
dofile(core.get_modpath("luanti_fixes") .. "/player_damage.lua") -- damage callbacks for player victims too
if core.get_modpath("mcl_craftguide") then dofile(core.get_modpath("luanti_fixes") .. "/recipebook.lua") end
dofile(core.get_modpath("luanti_fixes") .. "/mending.lua")
dofile(core.get_modpath("luanti_fixes") .. "/mobpush.lua") -- mobs push each other without jitter
