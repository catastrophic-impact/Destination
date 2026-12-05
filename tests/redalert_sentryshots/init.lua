local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_timeofday(0.5)
		local base = vector.offset(vector.round(player:get_pos()), 0, 20, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(0, 1, 0))
		for x = -8, 8 do for z = -4, 12 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }) end end
		core.after(0.5, function()
			player:set_pos(P(0, 0.6, 0)); player:set_look_horizontal(0); player:set_look_vertical(0.2)
			local s = P(2, 1, 5)
			core.set_node(s, { name = "redalert:bot_station", param2 = 0 }); core.set_node(P(2, 1, 6), { name = "redalert:battery_0" }); redalert.set_battery(P(2, 1, 6), 500)
			core.set_node(P(-2, 1, 4), { name = B.PAD })
			local e = B.deploy(ItemStack(B.ITEM), P(0, 1, 4), "tester"):get_luaentity()
			B.set_battery(e, redalert.cell_set(ItemStack("redalert:cell_iron"), 250))
			e._ra_targets["player:Griefer"] = true
			local inv = player:get_inventory()
			inv:set_list("main", {})
			for i, n in ipairs({ B.ITEM, B.BROKEN, B.PAD, "redalert:bot_station", "redalert:cell_diamond" }) do inv:set_stack("main", i, ItemStack(n)) end
			local g = core.get_meta(s):get_inventory()
			g:set_stack("grid", 1, ItemStack("mcl_core:snowblock 2")); g:set_stack("grid", 2, ItemStack("mcl_farming:pumpkin_face")); g:set_stack("grid", 3, ItemStack("mcl_core:iron_ingot 2"))
			core.after(1, function() e.object:set_yaw(math.pi) end)
			core.after(5, function()
				log("SHOT_READY redalert_sentry_world")
				core.after(12, function()
					B.show_window(e, player)
					core.after(2, function()
						log("SHOT_READY redalert_sentry_window")
						core.after(12, function()
							for _, f in ipairs(core.registered_on_player_receive_fields) do if f(player, "redalert:sentry", { adding = "x" }) then break end end
							core.after(2, function() log("SHOT_READY redalert_sentry_add"); core.after(12, function() core.close_formspec("tester", "redalert:sentry")
							core.after(1, function()
								core.show_formspec("tester", "redalert_sentryshots:s", (core.get_meta(s):get_string("formspec"):gsub("context", ("nodemeta:%d,%d,%d"):format(s.x, s.y, s.z))))
								core.after(2, function() log("SHOT_READY redalert_botstation_window"); core.after(12, function() log("SHOTS_DONE") end) end)
							end) end) end)
						end)
					end)
				end)
			end)
		end)
	end)
end)
