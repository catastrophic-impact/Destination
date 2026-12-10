local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_bot_minecart"
redalert.CHOP_SLOW, redalert.MINE_SLOW = 1, 0.5
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		player:set_pos(P(10, 12, -6))
		core.after(1, function()
			for x = -3, 30 do for z = -4, 28 do N(P(x, -1, z), "mcl_core:stone"); N(P(x, 0, z), "mcl_core:dirt"); for y = 1, 14 do N(P(x, y, z), "air") end end end
			local spec = redalert.carts[ENT]
			-- registration and the Bot Station
			check("the job carts are gone", not core.registered_items["redalert:forester_cart"] and not core.registered_items["redalert:sentry_cart"] and not core.registered_items["redalert:forester_bot"] and core.registered_items["redalert:chest_cart"] ~= nil)
			check("the bot has no crafting recipe", core.get_all_craft_recipes("redalert:bot") == nil)
			N(P(-2, 1, -2), "redalert:bot_station")
			local def, inv = core.registered_nodes["redalert:bot_station"], core.get_meta(P(-2, 1, -2)):get_inventory()
			local list = {}
			for i, name in ipairs({ "", "redalert:wire", "", "mcl_redstone:redstone", "mcl_core:diamond", "mcl_redstone:redstone", "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" }) do list[i] = ItemStack(name) end
			inv:set_list("grid", list)
			for _ = 1, 10 do def._redalert_step(P(-2, 1, -2), true, true, function() end) end
			check("the Bot Station builds the bot", inv:get_stack("out", 1):get_name() == "redalert:bot", inv:get_stack("out", 1):get_name())

			local function track(z, x2) for x = 0, x2 do N(P(x, 1, z), "mcl_minecarts:rail") end end
			local function bot(x, z, charge, item)
				local o = core.add_entity(P(x, 1, z), ENT); local e = o:get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				redalert.cart_give_battery(e, "copper", charge)
				if item then redalert.cart_give_tool(e, "tool", item) end
				return o, e
			end
			local function go(e) mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3) end
			local function cargo(e, name) local n = 0; for _, s in ipairs(mcl_entity_invs.load_inv(e, 27):get_list("main")) do if not name or s:get_name() == name then n = n + s:get_count() end end return n end
			-- z 0: loot bot over dropped items
			track(0, 24)
			-- z 6: station with a chest beside it
			track(6, 14); N(P(4, 1, 6), "redalert:station_rail"); N(P(4, 1, 5), "redalert:battery_0"); N(P(4, 1, 7), "mcl_chests:chest_small")
			core.registered_nodes["mcl_chests:chest_small"].on_construct(P(4, 1, 7))
			-- z 12: pickaxe at the end of a track facing dirt
			track(12, 6); for y = 1, 2 do for z = 11, 13 do N(P(7, y, z), "mcl_core:dirt") end end
			-- z 20: a tree, the axe is taken out while it chops
			track(20, 24)
			for y = 1, 6 do N(P(12, y, 21), "mcl_trees:tree_oak") end
			for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 1, 1 }, { -1, 1 } }) do N(P(12 + d[1], 6, 21 + d[2]), "mcl_trees:leaves_oak") end
			N(P(12, 7, 21), "mcl_trees:leaves_oak")
			core.after(1, function()
				redalert.set_battery(P(4, 1, 5), 500, false)
				local lo, le = bot(1, 0, 100)
				le._redalert_found = true
				track(-6, 24)
				local no, ne = bot(1, -6, 100)
				core.add_item(P(10, 1, -5), "mcl_core:cobble 5")
				core.add_item(P(10, 1, 1), "mcl_core:cobble 5")
				local so, se = bot(1, 6, 100)
				local cargo_inv = mcl_entity_invs.load_inv(se, 27)
				cargo_inv:add_item("main", "mcl_core:cobble 70"); cargo_inv:add_item("main", "mcl_trees:sapling_oak 20"); mcl_entity_invs.save_inv(se)
				local mo, me = bot(3, 12, 200, "mcl_tools:pick_wood")
				redalert.cart_give_tool(me, "track", "mcl_minecarts:rail 4"); me._redalert_found = true
				local fo, fe = bot(8, 20, 200, "mcl_tools:axe_wood")
				fe._redalert_found = true
				local function logs() return #core.find_nodes_in_area(P(12, 1, 21), P(12, 6, 21), { "mcl_trees:tree_oak" }) end
				core.after(0.5, function() go(le); go(se); go(me); go(fe); go(ne) end)
				local swapped, left_at_swap
				local function wait_chop()
					if fe._redalert_job and logs() < 6 and logs() > 0 then
						swapped, left_at_swap = true, logs()
						redalert.cart_slots_inv(fe):set_stack("tool", 1, ItemStack())
					elseif logs() > 0 then core.after(0.2, wait_chop) end
				end
				wait_chop()
				core.after(30, function()
					check("a loot bot that never saw a station collects nothing", no:get_pos().x - base.x > 11 and cargo(ne) == 0, ("x %.1f cargo %d"):format(no:get_pos().x - base.x, cargo(ne)))
					check("an empty bot is the loot bot and picks up items", cargo(le, "mcl_core:cobble") == 5, tostring(cargo(le, "mcl_core:cobble")))
					local chest = core.get_meta(P(4, 1, 7)):get_inventory()
					check("at a station it empties into the chest beside the rail", cargo(se, "mcl_core:cobble") == 0 and chest:contains_item("main", "mcl_core:cobble 70"), tostring(cargo(se, "mcl_core:cobble")))
					check("it keeps 16 saplings", cargo(se, "mcl_trees:sapling_oak") == 16 and chest:contains_item("main", "mcl_trees:sapling_oak 4"), tostring(cargo(se, "mcl_trees:sapling_oak")))
					check("and drives on", so:get_pos().x - base.x > 6, ("x %.1f"):format(so:get_pos().x - base.x))
					check("a pickaxe digs dirt", core.get_node(P(7, 1, 12)).name == "mcl_minecarts:rail" and cargo(me, "mcl_core:dirt") >= 2, core.get_node(P(7, 1, 12)).name .. " dirt " .. cargo(me, "mcl_core:dirt"))
					check("taking the axe out mid-tree leaves no half tree", swapped and logs() == 0, "swapped at " .. tostring(left_at_swap) .. ", logs left " .. logs())
					check("and the bot rides on as a loot bot", fo:get_pos().x - base.x > 13 and B.job(fe).id == "loot", ("x %.1f job %s"):format(fo:get_pos().x - base.x, B.job(fe).id))
					-- tool slot rules, asked as a player's drag would
					player:set_pos(lo:get_pos())
					local name = redalert.cart_slots_name(le)
					local slots, cb = core.get_inventory({ type = "detached", name = name }), core.detached_inventories[name]
					local function takes(item) return cb.allow_put(slots, "tool", 1, ItemStack(item), player) == 1 end
					for item, job in pairs({ ["mcl_tools:axe_iron"] = "forestry", ["mcl_farming:hoe_iron"] = "farming", ["mcl_tools:pick_iron"] = "mining", ["mcl_bows:bow"] = "sentry", ["mcl_bows:crossbow"] = "sentry" }) do
						local ok = takes(item)
						redalert.cart_give_tool(le, "tool", item)
						check(item .. " gives the " .. job .. " job", ok and B.job(le).id == job, B.job(le).id)
					end
					redalert.cart_give_tool(le, "tool", "")
					check("it refuses a sword, a shovel and a power bow", not takes("mcl_tools:sword_iron") and not takes("mcl_tools:shovel_iron") and not takes("redalert:power_bow_iron"))
					le._redalert_opts = { owner = "somebody" }
					check("an unarmed bot is open to others", spec.may(le, player))
					redalert.cart_give_tool(le, "tool", "mcl_bows:bow")
					check("an armed bot only to its owner", not spec.may(le, player))
					le._redalert_opts.owner = "tester"
					spec.window(le, player)
					check("an armed bot shows the attack list window", B.sentry_open.tester ~= nil)
					redalert.cart_give_tool(le, "tool", "mcl_tools:axe_iron")
					spec.window(le, player)
					check("with a tool it shows the storage window", B.sentry_open.tester == nil and le._inv_open == true)
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
