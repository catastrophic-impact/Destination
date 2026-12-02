local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(inv, list, item) local n = 0 for i = 1, inv:get_size(list) do local s = inv:get_stack(list, i); if item == nil or s:get_name() == item then n = n + s:get_count() end end return n end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 8, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 10 do for z = -3, 12 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			-- A: powered chain, column x=5: chest(out) y1, hopper y2, grinder y3, hopper y4, chest(in) y5; battery beside the grinder
			core.set_node(P(5, 1, 5), { name = "mcl_chests:chest_small" }); core.set_node(P(5, 2, 5), { name = "mcl_hoppers:hopper" })
			core.set_node(P(5, 3, 5), { name = "redalert:grinder" }); core.set_node(P(5, 4, 5), { name = "mcl_hoppers:hopper" })
			core.set_node(P(5, 5, 5), { name = "mcl_chests:chest_small" })
			core.set_node(P(6, 3, 5), { name = "redalert:battery_0" })
			core.get_meta(P(5, 5, 5)):get_inventory():set_stack("main", 1, ItemStack("mcl_core:stone_with_iron 3"))
			-- B: redstone furnace with its own battery, dust put in by hand
			core.set_node(P(12, 1, 5), { name = "redalert:rsfurnace" }); core.set_node(P(13, 1, 5), { name = "redalert:battery_0" })
			core.get_meta(P(12, 1, 5)):get_inventory():set_stack("src", 1, ItemStack("redalert:dust_iron 2"))
			-- C: a grinder with no battery
			core.set_node(P(12, 1, 10), { name = "redalert:grinder" })
			core.get_meta(P(12, 1, 10)):get_inventory():set_stack("src", 1, ItemStack("mcl_core:stone_with_iron 1"))
			core.after(1, function()
				redalert.set_battery(P(6, 3, 5), 500, false); redalert.set_battery(P(13, 1, 5), 500, false)
				core.after(26, function()
					local out = core.get_meta(P(5, 1, 5)):get_inventory()
					local grinder = core.get_meta(P(5, 3, 5)):get_inventory()
					local fin = core.get_meta(P(5, 5, 5)):get_inventory()
					log(string.format("DIAG chain: ore left in top chest %d, grinder src %d dst %d, out chest dust %d, battery %d", count(fin, "main"), count(grinder, "src"), count(grinder, "dst"), count(out, "main", "redalert:dust_iron"), core.get_meta(P(6, 3, 5)):get_int("charge")))
					check("hoppers fed the grinder and emptied it: 3 ore became 6 dust in the chest", count(out, "main", "redalert:dust_iron") == 6)
					local ch = core.get_meta(P(6, 3, 5)):get_int("charge")
					check("the grinder cost power while working (about 12 s)", ch < 500 and ch >= 470, "charge " .. ch)
					local f = core.get_meta(P(12, 1, 5)):get_inventory()
					log(string.format("DIAG furnace: src %d ingots %d", count(f, "src"), count(f, "dst", "mcl_core:iron_ingot")))
					check("redstone furnace smelted 2 dust into 2 ingots", count(f, "dst", "mcl_core:iron_ingot") == 2)
					local g = core.get_meta(P(12, 1, 10)):get_inventory()
					check("an unpowered grinder does nothing", count(g, "src") == 1 and count(g, "dst") == 0)
					log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
				end)
			end)
		end)
	end)
end)
