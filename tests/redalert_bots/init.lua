local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local PAIRS = { { "sentry", "sentry_bot" }, { "forester", "forester_bot" }, { "harvest", "farmer_bot" }, { "miner", "mining_bot" } }
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		for _, p in ipairs(PAIRS) do
			local cart, bot = "redalert:" .. p[1] .. "_cart", "redalert:" .. p[2]
			check(cart .. " has a crafting recipe, " .. bot .. " has none", core.get_all_craft_recipes(cart) ~= nil and core.get_all_craft_recipes(bot) == nil)
		end
		check("old items are gone", not core.registered_items["redalert:charge_pad"] and not core.registered_items["redalert:sentry_bot_broken"] and not core.registered_entities["redalert:sentry"])
		local pos = vector.offset(vector.round(player:get_pos()), 3, 0, 0)
		core.set_node(pos, { name = "redalert:bot_station" })
		local def, meta = core.registered_nodes["redalert:bot_station"], core.get_meta(pos)
		local inv = meta:get_inventory()
		check("the station lists four bots", #redalert.bots.bots == 4, tostring(#redalert.bots.bots))
		local function lay(list)
			inv:set_stack("out", 1, ItemStack()); inv:set_list("grid", list)
			for _ = 1, 10 do def._redalert_step(pos, true, true, function() end) end
			local left = 0
			for _, st in ipairs(inv:get_list("grid")) do left = left + st:get_count() end
			return inv:get_stack("out", 1):get_name(), left
		end
		local function shape(n)
			local l = {}
			for i, name in ipairs({ "", "redalert:wire", "", "mcl_redstone:redstone", "mcl_core:diamond", "mcl_redstone:redstone", "mcl_core:iron_ingot", "mcl_core:iron_ingot", "mcl_core:iron_ingot" }) do
				l[i] = ItemStack(name == "" and "" or name .. " " .. n)
			end
			return l
		end
		for i, bot in ipairs(redalert.bots.bots) do
			meta:set_int("choice", i)
			local out, left = lay(shape(2))
			check("the station builds " .. bot.item .. " from the laid-out recipe, one of each slot", out == bot.item and left == 7, out .. " left " .. left)
		end
		local wrong = shape(1)
		wrong[1], wrong[2] = wrong[2], wrong[1]
		local out, left = lay(wrong)
		check("a part in the wrong slot builds nothing", out == "" and left == 7, out .. " left " .. left)
		local other
		for name, d in pairs(core.registered_tools) do if (d.groups.axe or 0) > 0 and not name:find("^mcl_") then other = name; break end end
		local base = vector.offset(vector.round(player:get_pos()), 0, 0, 4)
		local function spawn(id, x)
			local p = vector.offset(base, x, 0, 0)
			core.set_node(p, { name = "mcl_minecarts:rail" })
			local e = core.add_entity(p, "mcl_minecarts:redalert_" .. id .. "_minecart"):get_luaentity()
			redalert.cart_slots_inv(e)
			return e
		end
		core.after(1, function()
			local cart, bot = spawn("forester", 0), spawn("forester_bot", 3)
			core.after(1, function()
				check("a cart comes with its wooden axe, a bot without", redalert.cart_tool(cart, "axe") ~= nil and redalert.cart_tool(bot, "axe") == nil)
				check("a cart looks like a cart, a bot like a robot", cart.object:get_properties().mesh ~= "redalert_bot.b3d" and bot.object:get_properties().mesh == "redalert_bot.b3d")
				local name = redalert.cart_slots_name(bot)
				local slots = core.get_inventory({ type = "detached", name = name })
				player:set_pos(bot.object:get_pos())
				-- ask the slot's own permission rule, as a player's drag would
				local cb = core.detached_inventories[name]
				check("a bot takes a game axe", cb.allow_put(slots, "axe", 1, ItemStack("mcl_tools:axe_iron"), player) == 1)
				if other then check("a bot refuses an axe from a mod", cb.allow_put(slots, "axe", 1, ItemStack(other), player) == 0, other)
				else log("NOTE no non-game axe registered, refusal not tested") end
				log("SCENARIO_DONE"); core.request_shutdown()
			end)
		end)
	end)
end)
