local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function ENT(id) return "mcl_minecarts:redalert_" .. id .. "_minecart" end
redalert.CHOP_SLOW, redalert.MINE_SLOW = 0.01, 0.01
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 12, 20, 20))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
		core.after(1, function()
			for x = -4, 30 do for z = -4, 68 do N(P(x, -1, z), "mcl_core:stone"); N(P(x, 0, z), "mcl_core:dirt"); for y = 1, 18 do N(P(x, y, z), "air") end end end
			local function track(z, x2) for x = 0, x2 do N(P(x, 1, z), "mcl_minecarts:rail") end end
			local function tree(z)
				for y = 1, 10 do N(P(12, y, z + 1), "mcl_trees:tree_oak") end
				for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 1, 1 }, { -1, 1 } }) do N(P(12 + d[1], 10, z + 1 + d[2]), "mcl_trees:leaves_oak") end
				N(P(12, 11, z + 1), "mcl_trees:leaves_oak")
			end
			local function logs(z) return #core.find_nodes_in_area(P(12, 1, z + 1), P(12, 11, z + 1), { "mcl_trees:tree_oak" }) end
			local function cart(id, z, charge, tool, list)
				local o = core.add_entity(P(1, 1, z), ENT(id)); local e = o:get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				redalert.cart_give_battery(e, "copper", charge); redalert.cart_give_tool(e, list, tool)
				return o, e
			end
			local function go(e) mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3) end
			-- 1: new Forester, no station. 2: new Forester, powered station at x=5. 3/4: far from its station, too little / enough charge
			track(0, 24); tree(0)
			track(8, 24); tree(8); N(P(5, 1, 8), "redalert:station_rail"); N(P(5, 1, 7), "redalert:battery_0")
			track(16, 24); tree(16)
			track(24, 24); tree(24)
			-- new Mining Cart at the end of a track facing stone; new Harvest Cart beside ripe wheat
			track(32, 6); N(P(7, 1, 32), "mcl_core:stone")
			track(40, 24); N(P(12, 0, 41), "mcl_farming:soil_wet"); N(P(12, 1, 41), "mcl_farming:wheat")
			-- the same two, with a powered station on the way
			track(56, 9); N(P(10, 1, 56), "mcl_core:stone"); N(P(4, 1, 56), "redalert:station_rail"); N(P(4, 1, 55), "redalert:battery_0")
			track(64, 24); N(P(12, 0, 65), "mcl_farming:soil_wet"); N(P(12, 1, 65), "mcl_farming:wheat"); N(P(5, 1, 64), "redalert:station_rail"); N(P(5, 1, 63), "redalert:battery_0")
			core.after(1, function()
				redalert.set_battery(P(5, 1, 7), 500, false); redalert.set_battery(P(4, 1, 55), 500, false); redalert.set_battery(P(5, 1, 63), 500, false)
				local oa, a = cart("forester", 0, 200, "mcl_tools:axe_netherite", "axe")
				local ob, b = cart("forester", 8, 200, "mcl_tools:axe_netherite", "axe")
				local oc, c = cart("forester", 16, 105, "mcl_tools:axe_netherite", "axe")
				local od, d = cart("forester", 24, 130, "mcl_tools:axe_netherite", "axe")
				local om, m = cart("miner", 32, 200, "mcl_tools:pick_netherite", "pick"); redalert.cart_give_tool(m, "track", "mcl_minecarts:rail 8")
				local oh, h = cart("harvest", 40, 200, "mcl_farming:hoe_netherite", "hoe")
				local om2, m2 = cart("miner", 56, 190, "mcl_tools:pick_netherite", "pick"); redalert.cart_give_tool(m2, "track", "mcl_minecarts:rail 8")
				local oh2, h2 = cart("harvest", 64, 190, "mcl_farming:hoe_netherite", "hoe")
				go(m2); go(h2)
				c._redalert_found, c._redalert_trip = true, 500 -- 101 held back, a 10 log tree leaves too little
				d._redalert_found, d._redalert_trip = true, 500
				for _, e in ipairs({ a, b, c, d, m, h }) do go(e) end
				core.after(25, function()
					local function x(o) return o:get_pos().x - base.x end
					check("a new Forester chops nothing and drives on", logs(0) == 10 and x(oa) > 15, "logs " .. logs(0) .. " x=" .. string.format("%.1f", x(oa)))
					check("after stopping at a Station Rail it chops", b._redalert_found == true and logs(8) == 0, "found " .. tostring(b._redalert_found) .. " logs " .. logs(8) .. " charge " .. b._redalert_charge)
					check("it leaves a tree that would eat the charge for the way back", logs(16) == 10 and x(oc) > 15, "logs " .. logs(16) .. " charge " .. c._redalert_charge)
					check("with enough charge it chops and still keeps the reserve", logs(24) == 0 and d._redalert_charge >= redalert.cart_reserve(d) - 1, "logs " .. logs(24) .. " charge " .. d._redalert_charge)
					check("a new Mining Cart digs nothing", core.get_node(P(7, 1, 32)).name == "mcl_core:stone")
					check("a new Harvest Cart harvests nothing", core.get_node(P(12, 1, 41)).name == "mcl_farming:wheat", core.get_node(P(12, 1, 41)).name)
					check("new Mining and Harvest Carts keep driving", om:get_pos().x - base.x > 4 and oh:get_pos().x - base.x > 15, string.format("miner x=%.1f harvest x=%.1f", om:get_pos().x - base.x, oh:get_pos().x - base.x))
					check("after a station stop the Mining Cart digs", m2._redalert_found == true and core.get_node(P(10, 1, 56)).name ~= "mcl_core:stone", "found " .. tostring(m2._redalert_found) .. " x=" .. string.format("%.1f", om2:get_pos().x - base.x) .. " " .. core.get_node(P(10, 1, 56)).name)
					check("after a station stop the Harvest Cart harvests", h2._redalert_found == true and core.get_node(P(12, 1, 65)).name ~= "mcl_farming:wheat", "found " .. tostring(h2._redalert_found) .. " " .. core.get_node(P(12, 1, 65)).name)
					local data = core.deserialize(core.registered_entities[ENT("forester")].get_staticdata(b))
					check("having found a station is saved with the cart", data._redalert_found == true)
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
