local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local pos = vector.offset(vector.round(player:get_pos()), 0, 0, 2)
		core.set_node(pos, { name = "redalert:power_station" })
		core.set_node(vector.offset(pos, 1, 0, 0), { name = "redalert:battery_0" }); redalert.set_battery(vector.offset(pos, 1, 0, 0), 500)
		local s = core.get_meta(pos):get_inventory()
		for i, n in pairs({ "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot", "", "mcl_core:stick", "", "", "mcl_core:stick" }) do s:set_stack("grid", i, ItemStack(n)) end
		s:set_stack("battery", 1, redalert.cell_set(ItemStack("redalert:cell_iron"), 300))
		s:set_stack("charge", 1, redalert.gear_set(ItemStack("redalert:powered_sword_diamond"), 100))
		local inv = player:get_inventory()
		inv:set_list("main", {})
		for i, n in ipairs({ "pick_iron", "axe_gold", "shovel_diamond", "hoe_netherite", "sword_iron" }) do inv:set_stack("main", i, redalert.gear_set(ItemStack("redalert:powered_" .. n), 150)) end
		inv:set_stack("main", 6, redalert.gear_set(ItemStack("redalert:powered_pick_gold"), 0))
		local i = 9
		for _, tier in ipairs({ "iron", "gold", "diamond", "netherite" }) do
			for _, piece in ipairs({ "helmet", "chestplate", "leggings", "boots" }) do
				i = i + 1
				inv:set_stack("main", i, redalert.gear_set(ItemStack("redalert:powered_" .. piece .. "_" .. tier), tier == "gold" and 0 or 100))
			end
		end
		core.after(4, function()
			core.show_formspec("tester", "redalert_stationui:w", (core.get_meta(pos):get_string("formspec"):gsub("context", ("nodemeta:%d,%d,%d"):format(pos.x, pos.y, pos.z))))
			log("SHOT_READY redalert_station_window")
		end)
	end)
end)
