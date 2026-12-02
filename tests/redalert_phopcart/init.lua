local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(inv, item) local n = 0; for i = 1, inv:get_size("main") do local s = inv:get_stack("main", i); if s:get_name() == item then n = n + s:get_count() end end return n end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 6 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local N = function(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
			local function cart(p) return core.add_entity(p, "mcl_minecarts:chest_minecart") end
			local function fill(c, n) local e = c:get_luaentity(); local inv = mcl_entity_invs.load_inv(e, 27); inv:set_stack("main", 1, ItemStack("mcl_core:cobble " .. n)); mcl_entity_invs.save_inv(e) end
			local function cinv(c) return mcl_entity_invs.load_inv(c:get_luaentity(), 27) end
			-- A: cart above the hopper is pulled from, chest behind (east) receives
			N(P(0, 1, 0), "redalert:power_hopper", 1); N(P(0, 2, 0), "mcl_minecarts:rail"); N(P(1, 1, 0), "mcl_chests:chest_small"); N(P(0, 1, 1), "redalert:battery_0")
			-- B: hopper above a rail pushes into the cart below it
			N(P(6, 1, 0), "mcl_minecarts:rail"); N(P(6, 2, 0), "redalert:power_hopper", 1); N(P(6, 2, 1), "redalert:battery_0")
			core.get_meta(P(6, 2, 0)):get_inventory():set_stack("main", 1, ItemStack("mcl_core:cobble 8"))
			-- C: carts in front (west) and behind (east) of a hopper facing east, same level
			N(P(11, 1, 0), "mcl_minecarts:rail"); N(P(12, 1, 0), "redalert:power_hopper", 1); N(P(13, 1, 0), "mcl_minecarts:rail"); N(P(12, 1, 1), "redalert:battery_0")
			local a, b, c1, c2 = cart(P(0, 2.2, 0)), cart(P(6, 1.2, 0)), cart(P(11, 1.2, 0)), cart(P(13, 1.2, 0))
			fill(a, 8); fill(c1, 8)
			core.after(1, function() for _, p in ipairs({ P(0, 1, 1), P(6, 2, 1), P(12, 1, 1) }) do redalert.set_battery(p, 100, false) end end)
			core.after(12, function()
				log(string.format("DIAG A chest %d cart %d | B cart %d hopper %d | C c1 %d c2 %d", count(core.get_meta(P(1, 1, 0)):get_inventory(), "mcl_core:cobble"), count(cinv(a), "mcl_core:cobble"), count(cinv(b), "mcl_core:cobble"), count(core.get_meta(P(6, 2, 0)):get_inventory(), "mcl_core:cobble"), count(cinv(c1), "mcl_core:cobble"), count(cinv(c2), "mcl_core:cobble")))
				check("A hopper pulls from the cart above, chest behind gets all 8", count(core.get_meta(P(1, 1, 0)):get_inventory(), "mcl_core:cobble") == 8)
				check("B hopper pushes into the cart below", count(cinv(b), "mcl_core:cobble") == 8)
				check("C hopper moves from the cart in front into the cart behind", count(cinv(c2), "mcl_core:cobble") == 8 and count(cinv(c1), "mcl_core:cobble") == 0)
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
