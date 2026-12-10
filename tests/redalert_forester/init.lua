local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_bot_minecart"
local function count(list, match) local n = 0; for _, s in ipairs(list or {}) do if s:get_name():find(match) then n = n + s:get_count() end end return n end
redalert.CHOP_SLOW = 0.01
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 12, 8, -6))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
		core.after(1, function()
			for x = -4, 50 do for z = -8, 20 do N(P(x, -1, z), "mcl_core:stone"); N(P(x, 0, z), "mcl_core:dirt"); for y = 1, 12 do N(P(x, y, z), "air") end end end
			for x = 0, 44 do N(P(x, 1, 0), "mcl_minecarts:rail") end
			-- two real oaks grown from saplings, facing each other across the track at x=8
			local function grow(p)
				for _ = 1, 20 do
					N(p, "mcl_trees:sapling_oak"); mcl_trees.grow_tree(p, core.get_node(p))
					if core.get_node(p).name == "mcl_trees:tree_oak" then return true end
				end
				return false
			end
			local north, south = P(8, 1, 1), P(8, 1, -1)
			local grown = grow(north) and grow(south)
			check("two oaks grew beside the track", grown, core.get_node(north).name .. " " .. core.get_node(south).name)
			for y = 2, 4 do local p = P(9, y, 1); if core.get_node(p).name == "air" then N(p, "mcl_core:vine", 3) end end -- vines hanging on the north trunk
			local vines_put = #core.find_nodes_in_area(P(3, 1, -7), P(13, 14, 7), { "mcl_core:vine" })
			-- built wood: a log post without leaves, and one with player-placed leaves
			for y = 1, 3 do N(P(20, y, 1), "mcl_trees:tree_oak"); N(P(26, y, 1), "mcl_trees:tree_birch") end
			for _, d in ipairs({ { 1, 3, 1 }, { -1, 3, 1 }, { 0, 3, 2 }, { 0, 4, 1 }, { 1, 2, 1 } }) do
				local p = P(26 + d[1], d[2], d[3]); core.set_node(p, { name = "mcl_trees:leaves_birch" }); core.registered_nodes["mcl_trees:leaves_birch"].after_place_node(p)
			end
			local function logs_near(x, z) return #core.find_nodes_in_area(P(x - 3, 1, z - 3), P(x + 3, 11, z + 3), { "group:tree" }) end
			core.after(2, function()
				local before = #core.find_nodes_in_area(P(3, 1, -7), P(13, 12, 7), { "mcl_trees:tree_oak" })
				local obj = core.add_entity(P(1, 1, 0), ENT)
				local e = obj:get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_found = true; redalert.cart_give_battery(e, "copper", 200); redalert.cart_give_tool(e, "tool", "mcl_tools:axe_netherite"); print("[REDALERT_TEST] NOTE log time " .. tostring(core.get_dig_params(core.registered_nodes["mcl_trees:tree_oak"].groups, ItemStack("mcl_tools:axe_wood"):get_tool_capabilities()).time))
				mcl_entity_invs.load_inv(e, 27):add_item("main", "mcl_trees:sapling_oak 3"); mcl_entity_invs.save_inv(e)
				mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
				-- judge the felling the moment the cart drives off (a fresh sapling may grow at any time after)
				local done
				local function watch()
					if e._redalert_job == nil and count(mcl_entity_invs.load_inv(e, 27):get_list("main"), "tree_oak$") > 0 and obj:get_pos().x - base.x > 8.05 then
						done = {
							logs = #core.find_nodes_in_area(P(3, 1, -7), P(13, 12, 7), { "mcl_trees:tree_oak" }),
							leaves = #core.find_nodes_in_area(P(4, 1, -6), P(12, 12, 6), { "group:leaves" }),
							spots = core.get_node(north).name .. " " .. core.get_node(south).name,
							stored = count(mcl_entity_invs.load_inv(e, 27):get_list("main"), "tree_oak$"),
							saps = count(mcl_entity_invs.load_inv(e, 27):get_list("main"), "sapling"),
						}
						return
					end
					core.after(0.1, watch)
				end
				watch()
				-- wait (up to 12 s) until it works at the trees; a big tree takes longer than a small one
				local waited = 0
				local function stopped()
					local x = obj:get_pos().x - base.x
					if (math.abs(x - 8) < 0.3 and e._redalert_job ~= nil) or waited >= 12 then
						check("it stops at the trees", math.abs(x - 8) < 0.3 and e._redalert_job ~= nil, string.format("x=%.2f", x))
						return
					end
					waited = waited + 0.2
					core.after(0.2, stopped)
				end
				stopped()
				core.after(30, function()
					done = done or { logs = -1, leaves = -1, spots = "never drove off", stored = 0, saps = 0 }
					log(string.format("DIAG logs before %d left %d stored %d saplings %d leaves %d charge %d | %s", before, done.logs, done.stored, done.saps, done.leaves, e._redalert_charge, done.spots))
					local vines = #core.find_nodes_in_area(P(3, 1, -7), P(13, 14, 7), { "mcl_core:vine" })
					check("vines that hung on the felled trunk are gone", vines_put > 0 and vines == 0, vines_put .. " before, " .. vines .. " after")
					check("both trees are felled and their logs stored", before > 6 and done.logs == 0 and done.stored == before)
					check("it replanted both spots", done.spots == "mcl_trees:sapling_oak mcl_trees:sapling_oak", done.spots)
					check("their leaves are cleared", done.leaves == 0, tostring(done.leaves))
					check("a log post without leaves is left alone", logs_near(20, 1) >= 3)
					check("wood with player-placed leaves is left alone", #core.find_nodes_in_area(P(26, 1, 1), P(26, 3, 1), { "mcl_trees:tree_birch" }) == 3)
					check("it drove on past them", obj:get_pos().x - base.x > 28, string.format("x=%.2f", obj:get_pos().x - base.x))
					check("it paid 1 per log plus driving", e._redalert_charge <= 200 - before and e._redalert_charge >= 200 - before - 14, tostring(e._redalert_charge))
					-- hoppers leave 16 saplings
					obj:remove()
					N(P(40, 0, 10), "mcl_chests:chest_small"); N(P(40, 1, 10), "redalert:power_hopper"); N(P(40, 2, 10), "mcl_minecarts:rail"); N(P(40, 1, 11), "redalert:battery_0")
					redalert.set_battery(P(40, 1, 11), 200, false)
					local o2 = core.add_entity(P(40, 2, 10), ENT); local e2 = o2:get_luaentity()
					local i2 = mcl_entity_invs.load_inv(e2, 27); i2:add_item("main", "mcl_trees:sapling_oak 20"); i2:add_item("main", "mcl_trees:tree_oak 3"); mcl_entity_invs.save_inv(e2)
					core.after(8, function()
						local l = mcl_entity_invs.load_inv(e2, 27):get_list("main")
						check("the Power Hopper takes the logs and leaves 16 saplings", count(l, "sapling") == 16 and count(l, "tree_oak$") == 0, count(l, "sapling") .. " saplings, " .. count(l, "tree_oak$") .. " logs")
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
