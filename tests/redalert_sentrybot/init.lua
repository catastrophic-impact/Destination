local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(10, 8, -8))
		core.after(1, function()
			for x = -3, 40 do for z = -8, 14 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 6 do core.set_node(P(x, y, z), { name = "air" }) end end end
			for x = 0, 36 do core.set_node(P(x, 1, 0), { name = "mcl_minecarts:rail" }) end
			core.after(2, function()
				player:set_pos(P(10, 1, -5))
				local e = core.add_entity(P(1, 1, 0), "mcl_minecarts:redalert_bot_minecart"):get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_opts = { owner = "tester" }
				B.targets(e)
				redalert.cart_give_battery(e, "copper", 100)
				redalert.cart_give_tool(e, "tool", "mcl_bows:bow")
				core.after(1, function()
					check("the bot exists with a full battery", e.object:is_valid() and e._redalert_charge == 100, tostring(e._redalert_charge))
					local spider = core.add_entity(P(12, 1, 6), "mobs_mc:spider")
					local sl = spider:get_luaentity()
					mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
					core.after(2, function() if sl then sl.object:set_pos(P(12, 1, 6)) end end)
					core.after(14, function()
						local x = e.object:get_pos().x - base.x
						check("it rode along the track", x > 15, ("x %.1f"):format(x))
						local dead = not spider:is_valid() or (sl and (sl.dead or sl.health <= 0))
						check("it killed the spider beside the track while riding", dead, ("charge %d, spider %s"):format(e._redalert_charge, tostring(sl and sl.health)))
						check("bolts cost charge", e._redalert_charge < 95, tostring(e._redalert_charge))
						-- window
						player:set_pos(vector.offset(e.object:get_pos(), 0, 0, -2))
						local before = e._redalert_opts.targets
						redalert.carts[e.name].window(e, player)
						check("the window opens for its owner", B.sentry_open["tester"] and B.sentry_open["tester"].e == e)
						-- picking it up keeps list and battery, placing again keeps the owner
						local n = 0; for _ in pairs(before) do n = n + 1 end
						redalert.cart_pick_up(e, player)
						local stack
						for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 30)) do
							local le = o:get_luaentity()
							if le and le.name == "__builtin:item" and ItemStack(le.itemstring):get_name() == "redalert:bot" then stack = ItemStack(le.itemstring); o:remove() end
						end
						if core.is_creative_enabled("tester") then stack = stack or player:get_inventory():get_stack("main", 1) end
						check("pick up gives the bot item", stack ~= nil and not stack:is_empty())
						local item = core.registered_items["redalert:bot"]
						item.on_place(stack, player, { type = "node", under = P(20, 1, 0), above = P(20, 2, 0) })
						local e2
						for _, o in ipairs(core.get_objects_inside_radius(P(20, 1, 0), 3)) do local le = o:get_luaentity(); if le and le.name == "mcl_minecarts:redalert_bot_minecart" then e2 = le end end
						check("placed again it keeps its owner, list and charge", e2 and e2._redalert_opts.owner == "tester" and next(e2._redalert_opts.targets) ~= nil and e2._redalert_charge > 0, e2 and tostring(e2._redalert_charge))
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
