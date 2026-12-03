local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(inv, item) local n = 0; for i = 1, inv:get_size("main") do local s = inv:get_stack("main", i); if s:get_name() == item then n = n + s:get_count() end end return n end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, 0))
		core.after(1, function()
			for x = -3, 40 do for y = 0, 6 do for z = -3, 6 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local N = function(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
			-- rails x 0..20 on stone; Station Rail at x=10; Power Hopper beside it (z=1) pulls from a chest above?? simpler:
			-- hopper ABOVE the station cell pulls from the cart below? No: stock rule, a hopper above a rail pushes into the cart below.
			for x = 0, 20 do N(P(x, 1, 0), "mcl_minecarts:rail") end
			N(P(10, 1, 0), "redalert:station_rail")
			N(P(10, 2, 0), "redalert:power_hopper") -- above: pushes into the cart below (its own 5 slots are the source)
			N(P(10, 2, 1), "redalert:battery_0")
			core.get_meta(P(10, 2, 0)):get_inventory():set_stack("main", 1, ItemStack("mcl_core:cobble 10"))
			-- standing carts: pushed away from a stone at the west end (z=3), from a battery at the east end (z=5); nothing there (z=1... z=-2): stays
			local function line(x1, x2, z) for x = x1, x2 do N(P(x, 1, z), "mcl_minecarts:rail") end N(P(30, 1, z), "redalert:station_rail") end
			line(31, 36, 3); N(P(29, 1, 3), "mcl_core:stone"); N(P(30, 1, 4), "redalert:battery_0")
			line(24, 29, 6); N(P(31, 1, 6), "redalert:battery_0")
			line(25, 36, -2); N(P(30, 1, -3), "redalert:battery_0")
			local carts = {}
			core.after(1, function() for _, p in ipairs({ P(30, 1, 4), P(31, 1, 6), P(30, 1, -3) }) do redalert.set_battery(p, 100, false) end end)
			core.after(2, function() for i, z in ipairs({ 3, 6, -2 }) do carts[i] = core.add_entity(P(30, 1, z), "mcl_minecarts:chest_minecart") end end)
			core.after(9, function()
				local x = {}
				for i = 1, 3 do x[i] = carts[i]:get_pos().x - base.x end
				check("pushed away from a block at one end", x[1] > 31.5, string.format("x=%.2f", x[1]))
				check("pushed away from a power part at one end", x[2] < 28.5, string.format("x=%.2f", x[2]))
				check("nothing at either end: the cart stays", math.abs(x[3] - 30) < 0.3, string.format("x=%.2f", x[3]))
			end)
			local cart = core.add_entity(P(2, 1.2, 0), "mcl_minecarts:chest_minecart")
			local t0 = core.get_us_time()
			local function T() return (core.get_us_time() - t0) / 1e6 end
			local function cartn() return count(mcl_entity_invs.load_inv(cart:get_luaentity(), 27), "mcl_core:cobble") end
			core.after(1, function() redalert.set_battery(P(10, 2, 1), 100, false) end)
			core.after(3, function() mcl_minecarts:set_velocity(cart:get_luaentity(), vector.new(1, 0, 0), 5) end)
			local pos_log = {}
			for _, s in ipairs({ 5, 6, 7, 8, 9, 11, 13 }) do core.after(s, function() log(string.format("DIAG t=%d cart x=%.2f items %d hopper left %d", s, cart:get_pos().x - base.x, cartn(), count(core.get_meta(P(10, 2, 0)):get_inventory(), "mcl_core:cobble"))); pos_log[s] = { x = cart:get_pos().x - base.x, n = cartn() } end) end
			core.after(6, function() check("cart is held on the station rail", math.abs(cart:get_pos().x - base.x - 10) < 0.3, string.format("x=%.2f", cart:get_pos().x - base.x)) end)
			core.after(9.6, function() check("hopper loaded the held cart and the cart still waits", cartn() == 10 and math.abs(cart:get_pos().x - base.x - 10) < 0.3) end)
			core.after(14, function() check("cart was pushed on after the hopper finished", cart:get_pos().x - base.x > 12, string.format("x=%.2f", cart:get_pos().x - base.x)) end)
			core.after(15, function() log("SCENARIO_DONE"); core.request_shutdown() end)
		end)
	end)
end)
