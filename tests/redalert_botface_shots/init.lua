-- Which way does the robot look? Camera looks north (+z). Wanted, left to right: scene "move": face to camera, face to camera,
-- looking right (+x). Scene "target": a riding-direction +x robot turned left (-x) to a husk it shoots.
local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(10, function() player:hud_set_flags({ hotbar = false, healthbar = false, breathbar = false, crosshair = false, wielditem = false, minimap = false, basic_debug = false, chat = false }); if rawget(_G, "identifiable") and identifiable.get then identifiable.get(player).enabled = false end end)
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		local base = vector.round(player:get_pos())
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		for x = -9, 9 do for z = -2, 10 do for y = 0, 5 do core.set_node(P(x, y, z), { name = "air" }) end end end
		local function cart(x, yaw, face)
			core.set_node(P(x, 0, 4), { name = "mcl_minecarts:rail" })
			local obj = core.add_entity(P(x, 0, 4), "mcl_minecarts:redalert_sentry_bot_minecart")
			local e = obj:get_luaentity()
			e._redalert_opts = { owner = "tester", targets = {} }
			core.after(1, function() obj:set_yaw(math.rad(yaw)); e._ra_face = face end)
			return e
		end
		local carts = { cart(-3, 270, vector.new(0, 0, -1)), cart(0, 90, vector.new(0, 0, -1)), cart(3, 270, vector.new(1, 0, 0)) }
		player:set_pos(P(0, 0.5, -0.5)); player:set_look_horizontal(0); player:set_look_vertical(0.2)
		core.after(5, function()
			log("SHOT_READY botface_move")
			core.after(11, function()
				for _, e in ipairs(carts) do e.object:remove() end
				local e = cart(2, 270, vector.new(1, 0, 0))
				local husk = core.add_entity(P(-2, 0, 4), "mobs_mc:husk")
				core.after(1, function()
					local h = husk:get_luaentity()
					h.hp_max, h.health = 1000, 1000
					e._redalert_opts.targets = { [h.name] = true }
					redalert.cart_give_battery(e, "copper", 200)
					local function pin() if husk:is_valid() then h.health = 1000; husk:set_pos(P(-2, 0, 4)); husk:set_velocity(vector.zero()); core.after(0.2, pin) end end
					pin()
					core.after(4, function()
						log("SHOT_READY botface_target")
						core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end)
					end)
				end)
			end)
		end)
	end)
end)
