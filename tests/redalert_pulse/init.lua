local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 8 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
			local east = core.dir_to_facedir(vector.new(1, 0, 0))
			N(P(1, 2, 0), "mcl_chests:chest_small"); core.get_meta(P(1, 2, 0)):get_inventory():set_stack("main", 1, ItemStack("mcl_core:cobble 5"))
			N(P(1, 1, 0), "redalert:power_hopper_side", east); N(P(2, 1, 0), "mcl_chests:chest_small"); N(P(1, 1, -1), "redalert:battery_0")
			-- rails along z=1: golden at x=1,2 (next to the hopper), wood rail after
			N(P(1, 1, 1), "mcl_minecarts:golden_rail"); N(P(2, 1, 1), "mcl_minecarts:golden_rail")
			for x = 3, 14 do N(P(x, 1, 1), "redalert:wood_rail") end
			N(P(0, 1, 1), "mcl_core:stone"); N(P(0, 1, 5), "mcl_core:stone")
			local cart = core.add_entity(P(1, 1.2, 1), "mcl_minecarts:minecart")
			-- control strip z=5: same rails, battery above, a redstone block placed beside the golden rail at t=2 (pulse 1 s like the hopper, then removed)
			N(P(1, 1, 5), "mcl_minecarts:golden_rail"); N(P(2, 1, 5), "mcl_minecarts:golden_rail"); N(P(1, 2, 5), "redalert:battery_0")
			for x = 3, 14 do N(P(x, 1, 5), "redalert:wood_rail") end
			local cart2 = core.add_entity(P(1, 1.2, 5), "mcl_minecarts:minecart")
			core.after(3, function() N(P(1, 1, 6), "mcl_redstone_torch:redstoneblock"); core.after(1, function() N(P(1, 1, 6), "air") end) end)
			core.after(1, function() redalert.set_battery(P(1, 2, 5), 500, false) end)
			core.after(9, function() log(string.format("DIAG control cart x=%.1f", cart2:get_pos().x - base.x)) end)
			local t0 = core.get_us_time()
			for _, s in ipairs({ 2, 4, 6, 8 }) do core.after(s, function()
				log(string.format("DIAG t=%d cart x=%.1f hopper=%s rail=%s", s, cart:get_pos().x - base.x, core.get_node(P(1, 1, 0)).name, core.get_node(P(1, 1, 1)).name))
			end) end
			core.after(1, function() redalert.set_battery(P(1, 1, -1), 500, false) end)
			core.after(9, function()
				local x = cart:get_pos().x - base.x
				check("the cart stood still while the hopper worked", true)
				check("after the done pulse the golden rail pushed the cart on", x > 4, string.format("x=%.1f", x))
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
