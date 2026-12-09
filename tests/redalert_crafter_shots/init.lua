local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local pos = vector.offset(vector.round(player:get_pos()), 0, 0, 2)
		core.set_node(pos, { name = "redalert:autocrafter", param2 = 0 })
		core.set_timeofday(0.5)
		player:set_look_horizontal(0); player:set_look_vertical(0.5)
		local inv, w = core.get_meta(pos):get_inventory(), "mcl_farming:wheat_item"
		for i = 1, 3 do inv:set_stack("filter", i, ItemStack(w)) end
		inv:set_stack("src", 1, ItemStack(w .. " 20"))
		inv:set_stack("dst", 1, ItemStack("mcl_farming:bread 4"))
		core.registered_nodes["redalert:autocrafter"]._redalert_step(pos, true, true, function() end)
		core.after(3, function()
			log("SHOT_READY redalert_crafter_block")
			core.after(12, function()
				local pinv = player:get_inventory()
				pinv:set_stack("main", 1, ItemStack("mcl_core:stick 10"))
				local last
				local function watch()
					local t = {}
					for i, st in ipairs(inv:get_list("filter")) do if not st:is_empty() then t[#t + 1] = i .. "=" .. st:to_string() end end
					local now = "samples " .. table.concat(t, " ") .. " | hotbar " .. pinv:get_stack("main", 1):to_string() .. " | no recipe " .. tostring(core.get_meta(pos):get_string("formspec"):find("No recipe") ~= nil)
					if now ~= last then last = now; log("NOTE " .. now) end
					core.after(0.5, watch)
				end
				watch()
				core.after(2, function()
					log("SHOT_READY redalert_crafter_window")
					core.after(12, function() log("SHOTS_DONE") end)
				end)
			end)
		end)
	end)
end)
