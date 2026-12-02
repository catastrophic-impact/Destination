local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(inv, list, item) local n = 0 for i = 1, inv:get_size(list) do local s = inv:get_stack(list, i); if item == nil or s:get_name() == item then n = n + s:get_count() end end return n end
local V = 4.9
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 14, 4))
		core.after(1, function()
			for x = -3, 30 do for y = 0, 14 do for z = -3, 4 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local function N(p, n) core.set_node(p, { name = n }) end
			-- column A (x=0): ore chest y10, hopper y9, grinder y8, hopper y7, rail y6 (support stone y5); battery beside the grinder
			N(P(0, 10, 0), "mcl_chests:chest_small"); N(P(0, 9, 0), "mcl_hoppers:hopper"); N(P(0, 8, 0), "redalert:grinder"); N(P(0, 7, 0), "mcl_hoppers:hopper")
			N(P(1, 8, 0), "redalert:battery_0")
			core.get_meta(P(0, 10, 0)):get_inventory():set_stack("main", 1, ItemStack("mcl_core:stone_with_iron 2"))
			-- rail 1 at y6, x 0..12 (stone below x 0..11; hopper below x=12)
			for x = 0, 12 do N(P(x, 6, 0), "redalert:wood_rail") end
			for x = 0, 11 do N(P(x, 5, 0), "mcl_core:stone") end
			-- column B (x=12): hopper y5 below the rail, redstone furnace y4, hopper y3, rail y2 (stone y1); battery beside the furnace
			N(P(12, 5, 0), "mcl_hoppers:hopper"); N(P(12, 4, 0), "redalert:rsfurnace"); N(P(12, 3, 0), "mcl_hoppers:hopper")
			N(P(13, 4, 0), "redalert:battery_0")
			-- rail 2 at y2, x 12..24; end: rail on a hopper over a chest
			for x = 12, 24 do N(P(x, 2, 0), "redalert:wood_rail") end
			for x = 12, 23 do N(P(x, 1, 0), "mcl_core:stone") end
			N(P(24, 1, 0), "mcl_hoppers:hopper"); N(P(24, 0, 0), "mcl_chests:chest_small")
			local t0 = core.get_us_time()
			local function T() return string.format("t=%.0f", (core.get_us_time() - t0) / 1e6) end
			local cart1 = core.add_entity(P(0, 6.2, 0), "mcl_minecarts:chest_minecart")
			local cart2 = core.add_entity(P(12, 2.2, 0), "mcl_minecarts:chest_minecart")
			local function cartcount(c, item) local inv = mcl_entity_invs.load_inv(c:get_luaentity(), 27); return count(inv, "main", item) end
			core.after(1, function() redalert.set_battery(P(1, 8, 0), 500, false); redalert.set_battery(P(13, 4, 0), 500, false) end)
			local function stat(label)
				local g = core.get_meta(P(0, 8, 0)):get_inventory()
				local f = core.get_meta(P(12, 4, 0)):get_inventory()
				log(string.format("DIAG %s %s: cart1 dust %d at x=%.1f | grinder src %d dst %d | furnace src %d dst %d | cart2 ingots %d at x=%.1f | end chest ingots %d", label, T(), cartcount(cart1, "redalert:dust_iron"), cart1:get_pos().x - base.x, count(g, "src"), count(g, "dst"), count(f, "src"), count(f, "dst"), cartcount(cart2, "mcl_core:iron_ingot"), cart2:get_pos().x - base.x, count(core.get_meta(P(24, 0, 0)):get_inventory(), "main", "mcl_core:iron_ingot")))
			end
			for _, s in ipairs({ 10, 18, 26, 34, 42, 50 }) do core.after(s, function() stat("tl") end) end
			core.after(14, function() check("grinder + hopper filled cart 1 with 4 dust", cartcount(cart1, "redalert:dust_iron") == 4); mcl_minecarts:set_velocity(cart1:get_luaentity(), vector.new(1, 0, 0), V) end)
			core.after(46, function()
				check("cart 1 unloaded into the redstone furnace, 4 ingots in cart 2", cartcount(cart2, "mcl_core:iron_ingot") == 4)
				mcl_minecarts:set_velocity(cart2:get_luaentity(), vector.new(1, 0, 0), V)
			end)
			core.after(60, function()
				stat("final")
				check("cart 2 unloaded 4 ingots into the end chest", count(core.get_meta(P(24, 0, 0)):get_inventory(), "main", "mcl_core:iron_ingot") == 4)
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
