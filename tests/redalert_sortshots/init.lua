local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		local pos = vector.offset(vector.round(player:get_pos()), 0, 0, 2)
		core.set_node(pos, { name = "redalert:power_hopper" })
		local inv = player:get_inventory()
		inv:set_list("main", {})
		inv:set_stack("main", 1, ItemStack("mcl_core:cobble 10"))
		inv:set_stack("main", 2, ItemStack("mcl_tools:pick_iron 1 30000"))
		local at = ("nodemeta:%d,%d,%d"):format(pos.x, pos.y, pos.z)
		core.show_formspec("tester", "redalert_sortshots:w", (core.get_meta(pos):get_string("formspec"):gsub("context", at)))
		log("SHOT_READY redalert_hopper_window")
		local last
		local function watch()
			local m, t = core.get_meta(pos):get_inventory(), {}
			for _, s in ipairs(m:get_list("filter")) do t[#t + 1] = s:to_string() end
			local now = "filter [" .. table.concat(t, " | ") .. "] hotbar [" .. inv:get_stack("main", 1):to_string() .. " | " .. inv:get_stack("main", 2):to_string() .. "] hopper empty " .. tostring(m:is_empty("main"))
			if now ~= last then last = now; log("NOTE " .. now) end
			core.after(0.5, watch)
		end
		watch()
	end)
end)
