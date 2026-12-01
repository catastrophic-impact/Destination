local function log(s) core.log("action", "[BEES_SHOTS] " .. s) end
local WINGS = "bees_bee_wings.png"
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		player:set_physics_override({ gravity = 0 })
		local pp = vector.offset(player:get_pos(), 0, 6, 0)
		player:set_pos(pp)
		local o = vector.offset(pp, 0, 1.4, 1.6)
		player:set_look_horizontal(0); player:set_look_vertical(0)
		local b = core.add_entity(o, "bees:bee")
		local le = b:get_luaentity()
		le.ai_functions = {}; le.movement_goal = nil
		le.ai_step = function() end
		b:set_properties({ physical = false })
		local function hold() b:set_pos(o); b:set_velocity(vector.zero()); core.after(0.1, hold) end hold()
		b:set_yaw(math.pi / 4)
		local function frame(i)
			b:set_properties({ textures = { "bees_bee_torso.png^[multiply:#f2b822", "bees_bee_features.png", WINGS .. "^[verticalframe:2:" .. i } })
			b:set_pos(o); b:set_velocity(vector.zero())
		end
		frame(0)
		core.after(2, function() log("SHOT_READY wing_f0")
			core.after(6, function()
				frame(1)
				core.after(2, function() log("SHOT_READY wing_f1")
					core.after(6, function() log("SHOTS_DONE"); core.request_shutdown("done") end)
				end)
			end)
		end)
	end)
end)
