local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(10, function() player:hud_set_flags({ hotbar = false, healthbar = false, breathbar = false, crosshair = false, wielditem = false, minimap = false, basic_debug = false, chat = false }); if rawget(_G, "identifiable") and identifiable.get then identifiable.get(player).enabled = false end end)
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		local base = vector.round(player:get_pos())
		for x = -6, 6 do for z = -2, 10 do for y = 0, 5 do core.set_node(vector.offset(base, x, y, z), { name = "air" }) end end end
		for x = -6, 6 do core.set_node(vector.offset(base, x, 0, 4), { name = "mcl_minecarts:rail" }) end
		local obj = core.add_entity(vector.offset(base, 0, 0, 4), "mcl_minecarts:redalert_sentry_minecart")
		local e = obj:get_luaentity()
		e._redalert_opts = { owner = "tester" }
		redalert.cart_give_battery(e, "copper", 200)
		obj:set_yaw(math.rad(270)) -- along +x like a cart set on the rail
		player:set_pos(vector.offset(base, 0, 0.5, 0)); player:set_look_horizontal(0); player:set_look_vertical(0.25)
		core.after(4, function()
			log("SHOT_READY sentrycart_side")
			core.after(11, function()
				player:set_pos(vector.offset(base, -3, 0.5, 1.5)); player:set_look_horizontal(math.rad(-35)); player:set_look_vertical(0.2)
				core.after(3, function()
					log("SHOT_READY sentrycart_angle")
					core.after(11, function() log("SHOTS_DONE"); core.request_shutdown("done") end)
				end)
			end)
		end)
	end)
end)
