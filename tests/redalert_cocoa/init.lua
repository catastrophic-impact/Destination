local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(e, match) local n = 0; for _, s in ipairs(mcl_entity_invs.load_inv(e, 27):get_list("main")) do if s:get_name():find(match) then n = n + s:get_count() end end return n end
redalert.CHOP_SLOW = 0.01
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 8, 10, 6))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		core.after(1, function()
			for x = -4, 20 do for z = -4, 8 do N(P(x, -1, z), "mcl_core:stone"); N(P(x, 0, z), "mcl_core:dirt"); for y = 1, 20 do N(P(x, y, z), "air") end end end
			for x = 0, 20 do N(P(x, 1, 0), "mcl_minecarts:rail") end
			for y = 1, 8 do N(P(8, y, 1), "mcl_trees:tree_jungle") end
			for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, 1 } }) do N(P(8 + d[1], 8, 1 + d[2]), "mcl_trees:leaves_jungle") end
			N(P(8, 9, 1), "mcl_trees:leaves_jungle")
			N(P(9, 3, 1), "mcl_cocoas:cocoa_3"); N(P(7, 5, 1), "mcl_cocoas:cocoa_1"); N(P(8, 4, 2), "mcl_cocoas:cocoa_2")
			core.after(1, function()
				local o = core.add_entity(P(1, 1, 0), "mcl_minecarts:redalert_bot_minecart"); local e = o:get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_found = true; redalert.cart_give_battery(e, "copper", 200); redalert.cart_give_tool(e, "tool", "mcl_tools:axe_netherite")
				mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
				core.after(25, function()
					local logs = #core.find_nodes_in_area(P(8, 1, 1), P(8, 9, 1), { "mcl_trees:tree_jungle" })
					local pods = #core.find_nodes_in_area(P(5, 1, -1), P(11, 10, 4), { "group:cocoa" })
					local items = 0
					for _, ob in ipairs(core.get_objects_inside_radius(P(8, 4, 1), 8)) do local l = ob:get_luaentity(); if l and l.name == "__builtin:item" and l.itemstring:find("cocoa") then items = items + ItemStack(l.itemstring):get_count() end end
					log(string.format("DIAG logs left %d pods left %d beans in bot %d lying %d", logs, pods, count(e, "cocoa_beans"), items))
					check("the tree is felled", logs == 0)
					check("all 3 pods were picked (3 + 1 + 1 beans) and none lies about", count(e, "cocoa_beans") == 5 and pods == 0 and items == 0)
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
