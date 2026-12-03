local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(inv, item) local n = 0 for i = 1, inv:get_size("main") do local s = inv:get_stack("main", i); if item == nil or s:get_name() == item then n = n + s:get_count() end end return n end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 8 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
			local function chest(p, n) N(p, "mcl_chests:chest_small"); if n then core.get_meta(p):get_inventory():set_stack("main", 1, ItemStack("mcl_core:cobble " .. n)) end end
			local east, west = core.dir_to_facedir(vector.new(1, 0, 0)), core.dir_to_facedir(vector.new(-1, 0, 0))
			local H = "redalert:power_hopper_side"
			-- 1: tube east: chest above -> hopper -> chest east; a chest on the other side is left alone
			chest(P(1, 2, 0), 10); N(P(1, 1, 0), H, east); chest(P(2, 1, 0)); N(P(1, 1, 1), "redalert:battery_0"); chest(P(0, 1, 0), 10)
			-- 2: tube down: chest above -> hopper -> chest below
			chest(P(5, 3, 0), 10); N(P(5, 2, 0), "redalert:power_hopper"); chest(P(5, 1, 0)); N(P(5, 2, 1), "redalert:battery_0")
			-- 3: no power
			chest(P(11, 2, 0), 10); N(P(11, 1, 0), H, east); chest(P(12, 1, 0))
			-- 4: tube west
			chest(P(16, 2, 4), 10); N(P(16, 1, 4), H, west); chest(P(15, 1, 4)); N(P(16, 1, 5), "redalert:battery_0")
			-- 5: placing: on the floor = tube down, against a block's side = tube into that block
			N(P(8, 1, 4), "mcl_core:stone")
			local def = core.registered_nodes["redalert:power_hopper"]
			def.on_place(ItemStack("redalert:power_hopper"), player, { type = "node", under = P(6, 0, 4), above = P(6, 1, 4) })
			def.on_place(ItemStack("redalert:power_hopper"), player, { type = "node", under = P(8, 1, 4), above = P(7, 1, 4) })
			-- 6: horizontal hopper, same level: chest at the mouth (west) -> chest at the tube (east)
			local F = "redalert:power_hopper_flat"
			chest(P(0, 1, 7), 10); N(P(1, 1, 7), F, east); chest(P(2, 1, 7)); N(P(1, 2, 7), "redalert:battery_0")
			-- 7: mouth down (as the screwdriver can turn it): lifts from the chest below into the chest above
			local up; for p2 = 0, 23 do if vector.equals(core.facedir_to_dir(p2), vector.new(0, 1, 0)) then up = up or p2 end end
			chest(P(5, 1, 7), 10); N(P(5, 2, 7), F, up); chest(P(5, 3, 7)); N(P(6, 2, 7), "redalert:battery_0")
			-- 8: a cart rolls onto a Station Rail (track along x, z=-2), the horizontal hopper beside it unloads it into the chest behind
			for x = 4, 20 do N(P(x, 1, -2), "mcl_minecarts:rail") end
			N(P(9, 1, -2), "redalert:station_rail"); N(P(9, 1, -1), F, core.dir_to_facedir(vector.new(0, 0, 1))); chest(P(9, 1, 0)); N(P(9, 2, -1), "redalert:battery_0")
			local cart = core.add_entity(P(5, 1.2, -2), "mcl_minecarts:chest_minecart")
			local cinv = mcl_entity_invs.load_inv(cart:get_luaentity(), 27); cinv:set_stack("main", 1, ItemStack("mcl_core:cobble 10")); mcl_entity_invs.save_inv(cart:get_luaentity())
			core.after(3, function() mcl_minecarts:set_velocity(cart:get_luaentity(), vector.new(1, 0, 0), 5) end)
			core.after(1, function()
				for _, b in ipairs({ P(1, 2, 7), P(6, 2, 7), P(9, 2, -1) }) do redalert.set_battery(b, 500, false) end
				for _, b in ipairs({ P(1, 1, 1), P(5, 2, 1), P(16, 1, 5) }) do redalert.set_battery(b, 500, false) end
				core.after(16, function()
					local function n(p) return count(core.get_meta(p):get_inventory()) end
					check("tube east: takes from above, puts east", n(P(2, 1, 0)) == 10 and n(P(1, 2, 0)) == 0, n(P(2, 1, 0)))
					check("nothing is taken from the side", n(P(0, 1, 0)) == 10, n(P(0, 1, 0)))
					check("tube down: takes from above, puts below", n(P(5, 1, 0)) == 10 and n(P(5, 3, 0)) == 0, n(P(5, 1, 0)))
					check("no power, nothing moves", n(P(12, 1, 0)) == 0 and n(P(11, 2, 0)) == 10)
					check("tube west puts west", n(P(15, 1, 4)) == 10, n(P(15, 1, 4)))
					local a, b = core.get_node(P(6, 1, 4)), core.get_node(P(7, 1, 4))
					check("placed on the floor: tube down", a.name == "redalert:power_hopper", a.name)
					check("placed against a side: tube into that block", b.name == "redalert:power_hopper_side" and vector.equals(core.facedir_to_dir(b.param2), vector.new(1, 0, 0)), b.name .. " " .. b.param2)
					local c = core.get_meta(P(1, 1, 1)):get_int("charge")
					check("moving items costs a little power", c < 500 and c >= 480, "charge " .. c)
					check("horizontal: takes at the mouth, puts out the other end", n(P(2, 1, 7)) == 10 and n(P(0, 1, 7)) == 0, n(P(2, 1, 7)))
					check("mouth down lifts items", n(P(5, 3, 7)) == 10 and n(P(5, 1, 7)) == 0, n(P(5, 3, 7)))
					check("cart unloaded on the same level into the chest behind", n(P(9, 1, 0)) == 10, n(P(9, 1, 0)))
					local x = cart:get_pos().x - base.x
					check("the station then sends the cart on", x > 11, string.format("x=%.2f", x))
					log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
				end)
			end)
		end)
	end)
end)
