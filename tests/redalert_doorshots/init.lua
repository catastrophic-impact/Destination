local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		local base = vector.round(player:get_pos())
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		-- a brick wall 11 wide, 4 high at z=4 with a single door (x=-3) and a double door (x=1,2), seen from the front (player at z=0 looks +z)
		for x = -5, 5 do for y = 0, 3 do core.set_node(P(x, y, 4), { name = "mcl_core:stonebrick" }) end end
		for _, d in ipairs({ { -3, 1 }, { 1, 1 }, { 2, 3 } }) do
			core.set_node(P(d[1], 0, 4), { name = "air" }); core.set_node(P(d[1], 1, 4), { name = "air" })
		end
		core.set_node(P(-3, 0, 4), { name = "mcl_doors:iron_door_b_1", param2 = 0 }); core.set_node(P(-3, 1, 4), { name = "mcl_doors:iron_door_t_1", param2 = 0 })
		core.set_node(P(1, 0, 4), { name = "mcl_doors:iron_door_b_1", param2 = 0 }); core.set_node(P(1, 1, 4), { name = "mcl_doors:iron_door_t_1", param2 = 0 })
		core.set_node(P(2, 0, 4), { name = "mcl_doors:iron_door_b_2", param2 = 0 }); core.set_node(P(2, 1, 4), { name = "mcl_doors:iron_door_t_2", param2 = 0 })
		player:set_look_horizontal(0); player:set_look_vertical(0.1)
		core.after(3, function() log("SHOT_READY redalert_doors"); core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
