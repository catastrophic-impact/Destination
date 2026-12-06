local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_timeofday(0.5)
		player:set_look_horizontal(0); player:set_look_vertical(0)
		local inv = player:get_inventory(); inv:set_list("main", {})
		core.after(1, function()
			local eye = vector.offset(player:get_pos(), 0, 1.5, 0)
			-- one held still side on, close by; one flying away, seen from behind
			local side = core.add_entity(vector.offset(eye, -0.22, 0, 1.1), redalert.bows.BOLT)
			side:set_yaw(0)
			local flying = core.add_entity(vector.offset(eye, 0.25, -0.05, 1.1), redalert.bows.BOLT)
			flying:set_velocity(vector.new(0, 0, 0.3)); flying:set_yaw(-math.pi / 2)
			for _, o in ipairs({ side, flying }) do o:get_luaentity()._startpos = o:get_pos(); o:get_luaentity():do_particle() end
			core.after(1, function() log("SHOT_READY redalert_bolt"); core.after(12, function() log("SHOTS_DONE") end) end)
		end)
	end)
end)
