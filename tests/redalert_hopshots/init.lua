local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		local base = vector.round(player:get_pos())
		-- stock hopper | power hopper tube down | power hopper tube sideways (east)
		core.set_node(vector.offset(base, -2, 0, 3), { name = "mcl_hoppers:hopper" })
		core.set_node(vector.offset(base, 0, 0, 3), { name = "redalert:power_hopper" })
		core.set_node(vector.offset(base, 2, 0, 3), { name = "redalert:power_hopper_side", param2 = 1 })
		core.set_node(vector.offset(base, -1, -1, 2), { name = "mcl_core:stone" }); core.set_node(vector.offset(base, 1, -1, 2), { name = "mcl_core:stone" })
		core.set_node(vector.offset(base, -1, 0, 2), { name = "redalert:power_hopper_flat", param2 = 1 })
		core.set_node(vector.offset(base, 1, 0, 2), { name = "redalert:power_hopper_flat", param2 = 0 })
		for x = -2, 2, 2 do core.set_node(vector.offset(base, x, -1, 3), { name = "mcl_core:stone" }) end
		player:set_look_horizontal(0); player:set_look_vertical(0.45)
		core.after(3, function() log("SHOT_READY redalert_powerhopper"); core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
