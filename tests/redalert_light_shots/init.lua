local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_timeofday(0)
		local base = vector.round(player:get_pos())
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		-- a closed stone tunnel along +X, 5 wide, 4 high
		for x = -3, 20 do for y = -1, 4 do for z = -3, 3 do
			local wall = y == -1 or y == 4 or z == -3 or z == 3 or x == -3 or x == 20
			core.set_node(P(x, y, z), { name = wall and "mcl_core:stonebrick" or "air" })
		end end end
		local function face() player:set_look_horizontal(math.pi * 1.5); player:set_look_vertical(0.08) end
		face()
		player:get_inventory():set_stack("main", player:get_wield_index(), ItemStack("redalert:flashlight_iron"))
		core.after(4, function()
			face()
			core.after(1, function() log("SHOT_READY redalert_flashlight_tunnel") end)
		end)
		core.after(17, function()
			player:get_inventory():set_stack("main", player:get_wield_index(), ItemStack())
			local lamp, battery = P(4, 0, 1), P(3, 0, 1)
			core.set_node(lamp, { name = "redalert:spotlight", param2 = 3 })
			core.get_meta(lamp):set_string("aim", "(1,0,0)")
			core.set_node(battery, { name = "redalert:battery_0" })
			core.after(1, function() redalert.set_battery(battery, 500, false) end)
			player:set_look_horizontal(math.pi * 1.5); player:set_look_vertical(0.3)
			core.after(4, function()
				log("DIAG lamp " .. core.get_node(lamp).name)
				log("SHOT_READY redalert_spotlight_tunnel")
				core.after(12, function()
					local f = { "formspec_version[4]size[13,3]" }
					local items = { "redalert:flashlight_copper", "redalert:flashlight_iron", "redalert:flashlight_gold", "redalert:flashlight_diamond", "redalert:flashlight_netherite", "redalert:spotlight_on" }
					for i, item in ipairs(items) do f[#f + 1] = ("item_image[%f,0.5;2,2;%s]"):format((i - 1) * 2.1 + 0.2, item) end
					core.show_formspec("tester", "redalert_light_shots:i", table.concat(f))
					core.after(2, function()
						log("SHOT_READY redalert_light_icons")
						core.after(12, function() log("SHOTS_DONE") end)
					end)
				end)
			end)
		end)
	end)
end)
