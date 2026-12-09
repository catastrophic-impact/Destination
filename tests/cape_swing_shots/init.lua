local function log(s) core.log("action", "[CAPESWING] " .. s) end
core.register_entity("cape_swing_shots:dummy", { initial_properties = { visual = "mesh", mesh = "cape_swing_live.b3d", textures = { "character.png", "blank.png", "cape_swing_test.png" },
	visual_size = { x = 1, y = 1 }, physical = false, pointable = false, static_save = false } })
local ANGLES = { -10, -25, -50 }   -- degrees, relative rotation of the Cape bone about X
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(8, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local base = vector.round(player:get_pos())
		core.load_area(vector.offset(base, -8, -4, -2), vector.offset(base, 8, 8, 14))
		player:set_physics_override({ gravity = 0 })
		player:set_pos(vector.new(base.x, base.y + 1, base.z - 1)); player:set_look_horizontal(0); player:set_look_vertical(0)
		local dummies = {}
		local function spawn(yaw)
			for _, d in ipairs(dummies) do d:remove() end
			dummies = {}
			for i, a in ipairs(ANGLES) do
				local o = core.add_entity(vector.new(base.x + (i - 2) * 2.2, base.y + 0.5, base.z + 4), "cape_swing_shots:dummy")
				o:set_yaw(yaw); o:set_animation({ x = 0, y = 79 }, 30, 0)
				o:set_bone_override("Cape", { rotation = { vec = vector.new(math.rad(a), 0, 0), absolute = false, interpolation = 0 } })
				dummies[i] = o
				log("DIAG dummy " .. i .. " angle " .. a)
			end
		end
		core.after(3, function()
			spawn(0)
			core.after(3, function() log("SHOT_READY cape_back")
			core.after(11, function()
				spawn(math.pi / 2)
				core.after(3, function() log("SHOT_READY cape_side")
				core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
			end) end)
		end)
	end)
end)
