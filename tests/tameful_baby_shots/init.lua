local function log(s) core.log("action", "[BABY_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local b = vector.round(player:get_pos())
		core.load_area(vector.offset(b, -10, -4, -2), vector.offset(b, 10, 12, 14))
		local base = vector.new(b.x, b.y, b.z + 6)
		player:set_physics_override({ gravity = 0 })
		player:set_pos(vector.new(b.x, b.y + 2.2, b.z - 1)); player:set_look_horizontal(0); player:set_look_vertical(math.rad(8))
		local ents = {}
		local function put(name, x, child)
			local sd = child and core.serialize({ child = true }) or ""
			local o = core.add_entity(vector.new(base.x + x, base.y + 2.5, base.z), name, sd)
			local e = o and o:get_luaentity()
			if e then e.object:set_yaw(math.pi); ents[#ents + 1] = e end
		end
		put("mobs_mc:parrot", -4, false); put("mobs_mc:parrot", -2.5, true)
		put("mobs_mc:polar_bear", 0, false); put("mobs_mc:polar_bear", 2.5, true)
		put("mobs_mc:bat", 5, false); put("mobs_mc:bat", 6.5, true)
		-- freeze them so the picture is calm
		core.after(1, function()
			for _, e in ipairs(ents) do
				e.object:set_velocity(vector.zero()); e.object:set_acceleration(vector.zero())
				e.movement_step = function() end; e.run_ai = function() end; e.motion_step = function() end
				log("DIAG " .. e.name .. " child=" .. tostring(e.child) .. " size=" .. core.serialize(e.object:get_properties().visual_size))
			end
			core.after(2, function() log("SHOT_READY babies"); core.after(10, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
		end)
	end)
end)
