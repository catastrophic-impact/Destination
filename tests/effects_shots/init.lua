local function log(s) core.log("action", "[EFFECTS_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local b = vector.round(player:get_pos())
		core.load_area(vector.offset(b, -6, -4, -2), vector.offset(b, 6, 12, 14))
		local function N(x, y, z, name) core.set_node(vector.new(b.x + x, b.y + y, b.z + z), { name = name }) end
		for x = -4, 4 do for z = 4, 12 do for y = -3, 9 do
			local rim = (x == -4 or x == 4 or z == 4 or z == 12)
			local node = "air"
			if y == -3 then node = "mcl_core:stone" elseif rim and y <= 0 then node = "mcl_core:stone" elseif y <= -1 and not rim then node = "mcl_core:water_source" end
			N(x, y, z, node)
		end end end
		for x = -1, 1 do for z = 2, 4 do for y = 0, 7 do N(x, y, z, "mcl_core:stone") end end end -- a cliff behind the pool wall
		N(-1, 8, 4, "mcl_core:stone"); N(1, 8, 4, "mcl_core:stone"); N(0, 8, 3, "mcl_core:stone"); N(-1, 8, 5, "mcl_core:stone"); N(1, 8, 5, "mcl_core:stone")
		N(0, 8, 4, "mcl_core:water_source")
		player:set_pos(vector.new(b.x + 1, b.y + 3, b.z + 17)); player:set_look_horizontal(math.pi); player:set_look_vertical(math.rad(-12))
		player:set_physics_override({ gravity = 0 })
		local waited = 0
		local function wait() waited = waited + 1
			if effects.waterfall.points == 0 and waited < 40 then return core.after(1, wait) end
			log(("DIAG points=%d height=%d after %ds"):format(effects.waterfall.points, effects.waterfall.last_height, waited))
			core.after(3, function() log("SHOT_READY waterfall_spray"); core.after(8, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
		end
		wait()
	end)
end)
