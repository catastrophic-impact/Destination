local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_forester_minecart"
local kinds = { { "birch" }, { "spruce" }, { "acacia" }, { "cherry_blossom" }, { "jungle", true }, { "spruce", true }, { "dark_oak", true } }
redalert.CHOP_SLOW = 0.01
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 12, 40, 40))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		core.after(1, function()
			for x = -6, 30 do for z = -8, 104 do N(P(x, -1, z), "mcl_core:stone"); N(P(x, 0, z), "mcl_core:dirt"); for y = 1, 36 do core.set_node(P(x, y, z), { name = "air" }) end end end
			core.after(2, function()
				local lanes = {}
				for i, k in ipairs(kinds) do
					local z, kind, square = (i - 1) * 15, k[1], k[2]
					local sap = "mcl_trees:sapling_" .. kind
					local spots = square and { P(8, 1, z + 1), P(9, 1, z + 1), P(8, 1, z + 2), P(9, 1, z + 2) } or { P(8, 1, z + 1) }
					local grown = false
					for _ = 1, 30 do
						for _, p in ipairs(spots) do N(p, sap) end
						pcall(mcl_trees.grow_tree, spots[1], core.get_node(spots[1]))
						if core.get_node(spots[1]).name == "mcl_trees:tree_" .. kind then grown = true; break end
					end
					for x = 0, 24 do N(P(x, 1, z), "mcl_minecarts:rail") end -- after growing: a rail blocks a 2x2 square
					local function logs() return #core.find_nodes_in_area(P(0, 1, z - 6), P(18, 36, z + 8), { "mcl_trees:tree_" .. kind }) end
					lanes[i] = { label = kind .. (square and " 2x2" or ""), grown = grown, logs = logs, n = logs(), sap = sap }
					if grown then
						local obj = core.add_entity(P(1, 1, z), ENT); local e = obj:get_luaentity()
						e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
						e._redalert_found = true; redalert.cart_give_battery(e, "copper", 200); redalert.cart_give_tool(e, "axe", "mcl_tools:axe_netherite")
						mcl_entity_invs.load_inv(e, 27):add_item("main", sap .. " 4"); mcl_entity_invs.save_inv(e)
						core.after(10, function() mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3) end) -- growing the forest stalls the server
						lanes[i].obj, lanes[i].e = obj, e
					end
				end
				core.after(105, function()
					for _, l in ipairs(lanes) do
						local x = l.obj and l.obj:get_pos() and l.obj:get_pos().x - base.x or -1
						log(string.format("DIAG %s grown %s logs %d -> %d cart x=%.1f charge %d", l.label, tostring(l.grown), l.n, l.logs(), x, l.e and l.e._redalert_charge or -1))
						local stored = 0
						if l.e then for _, s in ipairs(mcl_entity_invs.load_inv(l.e, 27):get_list("main")) do if s:get_name():find("tree_") then stored = stored + s:get_count() end end end
						log(l.label .. " stored " .. stored .. " of " .. l.n)
						check(l.label .. " is felled completely", l.grown and l.n > 0 and stored >= l.n, stored .. " of " .. l.n)
					end
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
