-- Power Hopper sorting: only the sampled items are taken in
local storage = core.get_mod_storage()
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
local function inv(p) return core.get_meta(p):get_inventory() end
local function has(p, list, item) local n = 0; for _, s in ipairs(inv(p):get_list(list or "main") or {}) do if s:get_name() == item then n = n + s:get_count() end end return n end
local ORE, COB = "mcl_core:stone_with_iron", "mcl_core:cobble"

if storage:get_int("phase") == 1 then
	local old, kept = vector.from_string(storage:get_string("old")), vector.from_string(storage:get_string("kept"))
	core.after(3, function()
		core.forceload_block(old, true); core.forceload_block(kept, true)
		core.after(5, function()
			check("restart: a hopper from before sorting gets the sample slots", inv(old):get_size("filter") == 5 and core.get_meta(old):get_string("formspec"):find("list[context;filter", 1, true) ~= nil, tostring(inv(old):get_size("filter")))
			check("restart: samples are kept", inv(kept):get_stack("filter", 1):get_name() == ORE, inv(kept):get_stack("filter", 1):to_string())
			log("PERSIST_DONE"); core.request_shutdown()
		end)
	end)
	return
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 8, 0))
		core.after(1, function()
			for x = -3, 30 do for y = 0, 6 do for z = -4, 10 do N(vector.offset(base, x, y, z), y == 0 and "mcl_core:stone" or "air") end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local east = core.dir_to_facedir(vector.new(1, 0, 0))
			local H, DOWN, FLAT = "redalert:power_hopper_side", "redalert:power_hopper", "redalert:power_hopper_flat"
			local function power(p) N(p, "redalert:battery_0"); redalert.set_battery(p, 500) end
			local function chest(p, ...) N(p, "mcl_chests:chest_small"); for i, s in ipairs({ ... }) do inv(p):set_stack("main", i, ItemStack(s)) end end
			local def = core.registered_nodes[DOWN]
			local function sample(p, i, item) return def.allow_metadata_inventory_put(p, "filter", i, ItemStack(item), player) end

			-- 1: chest of cobble then ore above a hopper sampling ore, chest to the east
			local a, ah, ao = P(1, 2, 0), P(1, 1, 0), P(2, 1, 0)
			chest(a, COB .. " 10", ORE .. " 5"); N(ah, H, east); chest(ao); power(P(1, 1, 1))
			local r = sample(ah, 1, ORE .. " 7")
			check("a sample is a mark of one, nothing is used up", r == 0 and inv(ah):get_stack("filter", 1):to_string() == ORE, tostring(r) .. " " .. inv(ah):get_stack("filter", 1):to_string())
			-- 2: no samples: everything, as before
			local b, bh, bo = P(5, 2, 0), P(5, 1, 0), P(6, 1, 0)
			chest(b, COB .. " 3", ORE .. " 3"); N(bh, H, east); chest(bo); power(P(5, 1, 1))
			-- 3: a worn pickaxe matches a new sample; the other tool stays
			local c, ch, co = P(9, 2, 0), P(9, 1, 0), P(10, 1, 0)
			chest(c, "mcl_tools:shovel_iron", "mcl_tools:pick_iron 1 30000"); N(ch, H, east); chest(co); power(P(9, 1, 1)); sample(ch, 3, "mcl_tools:pick_iron")
			-- 4: furnace above: only a matching result is taken
			local f, fh, fo = P(13, 2, 0), P(13, 1, 0), P(14, 1, 0)
			N(f, "mcl_furnaces:furnace"); inv(f):set_stack("dst", 1, ItemStack("mcl_core:iron_ingot 3")); N(fh, H, east); chest(fo); power(P(13, 1, 1)); sample(fh, 1, "mcl_core:iron_ingot")
			local f2, f2h, f2o = P(17, 2, 0), P(17, 1, 0), P(18, 1, 0)
			N(f2, "mcl_furnaces:furnace"); inv(f2):set_stack("dst", 1, ItemStack("mcl_core:gold_ingot 3")); N(f2h, H, east); chest(f2o); power(P(17, 1, 1)); sample(f2h, 1, "mcl_core:iron_ingot")
			-- 5: a stock hopper pushing down into a sorting hopper
			local s, sh, so = P(21, 3, 0), P(21, 2, 0), P(22, 2, 0)
			N(sh, H, east); chest(so); power(P(21, 2, 1)); sample(sh, 1, ORE)
			N(s, "mcl_hoppers:hopper"); inv(s):set_stack("main", 1, ItemStack(COB .. " 4")); inv(s):set_stack("main", 2, ItemStack(ORE .. " 4")); core.get_node_timer(s):start(1)
			-- 6: a Power Hopper pushing into a sorting Power Hopper
			local u, v, w = P(25, 1, 4), P(26, 1, 4), P(27, 1, 4)
			N(u, H, east); N(v, H, east); chest(w); power(P(25, 1, 5)); power(P(26, 1, 5)); sample(v, 1, ORE)
			inv(u):set_stack("main", 1, ItemStack(COB .. " 4")); inv(u):set_stack("main", 2, ItemStack(ORE .. " 4"))
			-- 7: an item put in by hand moves on although it is no sample
			local m, mo = P(1, 1, 4), P(2, 1, 4)
			N(m, H, east); chest(mo); power(P(1, 1, 5)); sample(m, 1, ORE); inv(m):set_stack("main", 1, ItemStack(COB .. " 2"))
			-- 8: large chest, the sampled item only in its other half
			local l, lh, lo = P(5, 2, 4), P(5, 1, 4), P(6, 1, 4)
			-- swapped in as a pair: a lone half turns itself back into a small chest
			core.swap_node(P(4, 2, 4), { name = "mcl_chests:chest_left", param2 = 0 }); core.swap_node(l, { name = "mcl_chests:chest_right", param2 = 0 })
			inv(P(4, 2, 4)):set_size("main", 27); inv(l):set_size("main", 27)
			N(lh, H, east); chest(lo); power(P(5, 1, 5)); sample(lh, 1, ORE)
			-- 9: chest cart on a rail, a horizontal hopper unloads only the ore into the chest behind
			for x = 8, 14 do N(P(x, 1, 7), "mcl_minecarts:rail") end
			local k, ko = P(11, 1, 8), P(11, 1, 9)
			N(k, FLAT, core.dir_to_facedir(vector.new(0, 0, 1))); chest(ko); power(P(11, 2, 8)); sample(k, 1, ORE)
			local cart = core.add_entity(P(11, 1, 7), "mcl_minecarts:chest_minecart")
			local cinv = mcl_entity_invs.load_inv(cart:get_luaentity(), 27)
			cinv:set_stack("main", 1, ItemStack(COB .. " 5")); cinv:set_stack("main", 2, ItemStack(ORE .. " 5")); mcl_entity_invs.save_inv(cart:get_luaentity())
			-- 10: ready composter above a hopper sampling bone meal
			local q, qh, qo = P(17, 2, 7), P(17, 1, 7), P(18, 1, 7)
			N(q, "mcl_composters:composter_ready"); N(qh, H, east); chest(qo); power(P(17, 1, 8)); sample(qh, 1, "mcl_bone_meal:bone_meal")

			core.after(16, function()
				check("only the sample is pulled", has(ao, "main", ORE) == 5 and has(ao, "main", COB) == 0, has(ao, "main", ORE) .. " ore, " .. has(ao, "main", COB) .. " cobble")
				check("the rest stays in the chest", has(a, "main", COB) == 10)
				check("without samples everything moves", has(bo, "main", ORE) == 3 and has(bo, "main", COB) == 3)
				check("a worn pickaxe matches a new sample", has(co, "main", "mcl_tools:pick_iron") == 1 and has(c, "main", "mcl_tools:shovel_iron") == 1)
				check("a matching furnace result is taken", has(fo, "main", "mcl_core:iron_ingot") == 3)
				check("another furnace result stays", has(f2, "dst", "mcl_core:gold_ingot") == 3 and has(f2o, "main", "mcl_core:gold_ingot") == 0)
				check("a stock hopper pushes only the sample in", has(so, "main", ORE) == 4 and has(s, "main", COB) == 4 and has(sh, "main", COB) == 0, ("%d ore through, %d cobble held"):format(has(so, "main", ORE), has(s, "main", COB)))
				check("a Power Hopper pushes only the sample in", has(w, "main", ORE) == 4 and has(u, "main", COB) == 4 and has(v, "main", COB) == 0, ("%d ore through, %d cobble held"):format(has(w, "main", ORE), has(u, "main", COB)))
				check("an item put in by hand moves on", has(mo, "main", COB) == 2)
				check("large chest: both halves are there", core.get_node(l).name == "mcl_chests:chest_right" and core.get_node(P(4, 2, 4)).name == "mcl_chests:chest_left", core.get_node(l).name .. " " .. core.get_node(P(4, 2, 4)).name)
				-- fill the half away from the hopper
				inv(P(4, 2, 4)):set_stack("main", 1, ItemStack(COB .. " 3")); inv(P(4, 2, 4)):set_stack("main", 2, ItemStack(ORE .. " 3"))
				local ci = mcl_entity_invs.load_inv(cart:get_luaentity(), 27)
				check("a cart gives only the sample", has(ko, "main", ORE) == 5 and ci:contains_item("main", COB .. " 5"), has(ko, "main", ORE) .. " ore, " .. has(ko, "main", COB) .. " cobble")
				check("a composter gives bone meal to its sample", has(qo, "main", "mcl_bone_meal:bone_meal") == 1, tostring(has(qo, "main", "mcl_bone_meal:bone_meal")))
				core.after(6, function()
					check("large chest: the sample is found in the other half", has(lo, "main", ORE) == 3 and has(lo, "main", COB) == 0, has(lo, "main", ORE) .. " ore")
					local take = def.allow_metadata_inventory_take(ah, "filter", 1, inv(ah):get_stack("filter", 1), player)
					check("taking a sample clears it and hands out nothing", take == 0 and inv(ah):is_empty("filter"))
					core.after(8, function()
						check("with the sample gone the rest moves", has(ao, "main", COB) == 10, tostring(has(ao, "main", COB)))
						inv(bh):set_size("filter", 0); core.get_meta(bh):set_string("formspec", "")
						sample(ch, 1, ORE)
						storage:set_string("old", vector.to_string(bh)); storage:set_string("kept", vector.to_string(ch)); storage:set_int("phase", 1)
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
