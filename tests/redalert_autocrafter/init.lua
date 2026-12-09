local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(pos, list, item)
	local inv, n = core.get_meta(pos):get_inventory(), 0
	for i = 1, inv:get_size(list) do local s = inv:get_stack(list, i); if item == nil or s:get_name() == item then n = n + s:get_count() end end
	return n
end
local function samples(pos, rows)
	local inv = core.get_meta(pos):get_inventory()
	for y = 1, 3 do for x = 1, 3 do inv:set_stack("filter", (y - 1) * 3 + x, ItemStack((rows[y] or {})[x] or "")) end end
end
local function put(pos, list, i, item) core.get_meta(pos):get_inventory():set_stack(list, i, ItemStack(item)) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 8, 0))
		core.after(1, function()
			for x = -3, 24 do for y = 0, 10 do for z = -3, 12 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local wheat, bread = "mcl_farming:wheat_item", "mcl_farming:bread"
			-- A: chest(in) y5, Power Hopper y4, crafter y3, hopper y2, chest(out) y1; battery beside the crafter
			core.set_node(P(5, 1, 5), { name = "mcl_chests:chest_small" }); core.set_node(P(5, 2, 5), { name = "mcl_hoppers:hopper" })
			core.set_node(P(5, 3, 5), { name = "redalert:autocrafter" }); core.set_node(P(5, 4, 5), { name = "redalert:power_hopper" })
			core.set_node(P(5, 5, 5), { name = "mcl_chests:chest_small" })
			core.set_node(P(6, 3, 5), { name = "redalert:battery_0" }); core.set_node(P(6, 4, 5), { name = "redalert:battery_0" })
			samples(P(5, 3, 5), { { wheat, wheat, wheat } })
			put(P(5, 5, 5), "main", 1, wheat .. " 9")
			-- B: cake: the empty buckets come back
			local B = P(10, 1, 5)
			core.set_node(B, { name = "redalert:autocrafter" }); core.set_node(P(11, 1, 5), { name = "redalert:battery_0" })
			local milk, sugar, egg = "mcl_mobitems:milk_bucket", "mcl_core:sugar", "mcl_throwing:egg"
			samples(B, { { milk, milk, milk }, { sugar, egg, sugar }, { wheat, wheat, wheat } })
			for i, item in ipairs({ milk, milk, milk, sugar .. " 2", egg, wheat .. " 3" }) do put(B, "src", i, item) end
			-- C: no power
			local C = P(16, 1, 5)
			core.set_node(C, { name = "redalert:autocrafter" })
			samples(C, { { wheat, wheat, wheat } }); put(C, "src", 1, wheat .. " 3")
			-- D: a named ingredient is left alone
			local D = P(10, 1, 10)
			core.set_node(D, { name = "redalert:autocrafter" }); core.set_node(P(11, 1, 10), { name = "redalert:battery_0" })
			samples(D, { { wheat, wheat, wheat } })
			local named = ItemStack(wheat .. " 3"); named:get_meta():set_string("description", "Keep me")
			put(D, "src", 1, named)
			-- E: a hopper keeps a slot free for the ingredient that is missing (torch = coal over stick)
			local E, H = P(16, 1, 10), P(16, 2, 10)
			core.set_node(E, { name = "redalert:autocrafter" }); core.set_node(H, { name = "mcl_chests:chest_small" })
			samples(E, { { "mcl_core:coal_lump" }, { "mcl_core:stick" } })
			for i = 1, 8 do put(E, "src", i, "mcl_core:stick 64") end
			local allow = core.registered_nodes["redalert:autocrafter"]._mcl_allow_hopper_in
			put(H, "main", 1, "mcl_core:stick")
			check("hopper: more sticks may not take the last slot while coal is missing", not allow(H, E))
			put(H, "main", 2, "mcl_core:coal_lump")
			check("hopper: coal may take the last slot", allow(H, E))
			local made = core.get_craft_result({ method = "normal", width = 3, items = {
				ItemStack("mcl_core:iron_ingot"), ItemStack("mcl_core:iron_ingot"), ItemStack("mcl_core:iron_ingot"),
				ItemStack("mcl_core:iron_ingot"), ItemStack("mcl_crafting_table:crafting_table"), ItemStack("mcl_core:iron_ingot"),
				ItemStack("mcl_redstone:redstone"), ItemStack("mcl_redstone:redstone"), ItemStack("mcl_redstone:redstone") } }).item
			check("the Auto Crafter can be crafted", made:get_name() == "redalert:autocrafter", made:to_string())
			core.after(1, function()
				for _, p in ipairs({ P(6, 3, 5), P(11, 1, 5), P(11, 1, 10) }) do redalert.set_battery(p, 500, false) end
				redalert.set_battery(P(6, 4, 5), 500, false)
				core.after(25, function()
					log(string.format("DIAG chain: top chest %d, crafter src %d dst %d, out bread %d", count(P(5, 5, 5), "main"), count(P(5, 3, 5), "src"), count(P(5, 3, 5), "dst"), count(P(5, 1, 5), "main", bread)))
					check("hoppers fed and emptied it: 9 wheat became 3 bread", count(P(5, 1, 5), "main", bread) == 3)
					check("samples are not used up", count(P(5, 3, 5), "filter") == 3)
					log(string.format("DIAG cake: src %d cake %d buckets %d", count(B, "src"), count(B, "dst", "mcl_cake:cake"), count(B, "dst", "mcl_buckets:bucket_empty")))
					check("cake made, 3 empty buckets returned", count(B, "dst", "mcl_cake:cake") == 1 and count(B, "dst", "mcl_buckets:bucket_empty") == 3 and count(B, "src") == 0)
					check("unpowered: nothing happens", count(C, "src") == 3 and count(C, "dst") == 0)
					check("named wheat is not used", count(D, "src") == 3 and count(D, "dst") == 0)
					log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
				end)
			end)
		end)
	end)
end)
