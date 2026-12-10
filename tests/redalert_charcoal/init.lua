local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(inv, list, item) local n = 0 for i = 1, inv:get_size(list) do local s = inv:get_stack(list, i); if item == nil or s:get_name():find(item, 1, true) then n = n + s:get_count() end end return n end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 14, 4))
		core.after(1, function()
			for x = -3, 6 do for y = 0, 14 do for z = -3, 4 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local function N(p, n) core.set_node(p, { name = n }) end
			-- column x=0: log chest y10, hopper y9, redstone furnace y8, hopper y7, generator y6; batteries beside all three (one network)
			N(P(0, 10, 0), "mcl_chests:chest_small"); N(P(0, 9, 0), "mcl_hoppers:hopper"); N(P(0, 8, 0), "redalert:rsfurnace"); N(P(0, 7, 0), "mcl_hoppers:hopper"); N(P(0, 6, 0), "redalert:generator")
			for y = 6, 8 do N(P(1, y, 0), "redalert:battery_0") end
			core.get_meta(P(0, 10, 0)):get_inventory():set_stack("main", 1, ItemStack("mcl_trees:tree_oak 4"))
			core.after(1, function() redalert.set_battery(P(1, 7, 0), 50, false) end)
			local t0 = core.get_us_time()
			local function stat(label)
				local f = core.get_meta(P(0, 8, 0)):get_inventory(); local g = core.get_meta(P(0, 6, 0)):get_inventory()
				local charge, alive = redalert.charge_at(P(0, 8, 0))
				log(string.format("DIAG %s t=%.0f: furnace src %d dst charcoal %d | generator src charcoal %d | net charge %s alive %s | gen node %s", label, (core.get_us_time() - t0) / 1e6, count(f, "src"), count(f, "dst", "charcoal"), count(g, "src", "charcoal"), tostring(charge), tostring(alive), core.get_node(P(0, 6, 0)).name))
			end
			for _, s in ipairs({ 10, 20, 30, 40, 50 }) do core.after(s, function() stat("tl") end) end
			core.after(55, function()
				local charge = redalert.charge_at(P(0, 8, 0))
				check("logs became charcoal and reached the generator (or already burned)", count(core.get_meta(P(0, 6, 0)):get_inventory(), "src", "charcoal") > 0 or charge > 50)
				check("the network charge rose above the starting 50 (generator burned it)", charge > 50, tostring(charge))
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
