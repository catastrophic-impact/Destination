local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(0, 3, -3))
		core.after(1, function()
			for x = -6, 6 do for z = -6, 6 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(P(x, y, z), { name = "air" }) end end end
			player:set_pos(P(0, 1, -3))
			core.after(1, function()
				local function recipe(items)
					local list = {}
					for i, n in ipairs(items) do list[i] = ItemStack(n) end
					return core.get_craft_result({ method = "normal", width = 3, items = list }).item:get_name()
				end
				local I, R, W, T, St = "mcl_core:iron_ingot", "mcl_redstone:redstone", "redalert:wire", "mcl_crafting_table:crafting_table", "mcl_core:stone"
				check("Bot Station recipe", recipe({ I, R, I, W, T, W, I, R, I }) == "redalert:bot_station")
				check("Charging Pad recipe", recipe({ I, I, I, W, W, W, St, St, St }) == B.PAD)
				local def = core.registered_items[B.ITEM]
				local left = def.on_place(ItemStack(B.ITEM), player, { type = "node", under = P(0, 0, 1), above = P(0, 1, 1) })
				local e
				for _, o in ipairs(core.get_objects_inside_radius(P(0, 1, 1), 2)) do local le = o:get_luaentity(); if le and le.name == B.SENTRY then e = le end end
				check("right-click on the ground places the bot for the placer", e ~= nil and e._ra_owner == "tester" and left:is_empty(), left:to_string())
				local function press(fields)
					for _, f in ipairs(core.registered_on_player_receive_fields) do if f(player, "redalert:sentry", fields) then return end end
				end
				core.after(1, function()
					B.show_window(e, player)
					local o = B.open.tester
					local names = {}
					for i, r in ipairs(o.rows) do names[i] = core.get_translated_string("", r.text) end
					local sorted = table.copy(names); table.sort(sorted)
					check("the list is in alphabetical order", table.concat(names, ",") == table.concat(sorted, ","), names[1] .. " .. " .. names[#names])
					local row; for i, n in ipairs(names) do if n == "Creeper" then row = i end end
					press({ list = "CHG:" .. row })
					press({ remove = "x" })
					check("Remove selected takes the creeper off", e._ra_targets["mobs_mc:creeper"] == nil and e._ra_targets["mobs_mc:zombie"] == true)
					check("and it can be added again from the dropdown", #o.add == 1)
					press({ adding = "x" })
					press({ addmob = "+", monster = "1" })
					check("+ puts it back", e._ra_targets["mobs_mc:creeper"] == true)
					press({ adding = "x" })
					press({ addplayer = "+", player = "Griefer" })
					press({ adding = "x" })
					press({ addplayer = "+", player = "tester" })
					press({ back = "x" })
					check("a player name is added, the owner's is not", e._ra_targets["player:Griefer"] == true and e._ra_targets["player:tester"] == nil)
					press({ mode = "x" })
					press({ radius = "x" })
					check("the mode button and the radius work", e._ra_mode == "patrol" and e._ra_radius == 16, e._ra_mode .. " " .. e._ra_radius)
					local inv = core.get_inventory({ type = "detached", name = "redalert_bot_" .. e._ra_id })
					check("the battery slot exists", inv ~= nil and inv:get_size("battery") == 1)
					local shown, real = nil, core.show_formspec
					core.show_formspec = function(n, f, fs) shown = fs; return real(n, f, fs) end
					inv:set_stack("battery", 1, redalert.cell_set(ItemStack("redalert:cell_iron"), 42))
					B.slot_callbacks.on_put(inv, "battery", 1, inv:get_stack("battery", 1), player)
					local ok = shown and core.get_translated_string("", shown):find("Charge: 42 / 300", 1, true)
					check("a battery put in shows in the open window at once", ok ~= nil and B.charge(e) == 42)
					core.show_formspec = real
					e._ra_mode = "stay"
					B.set_battery(e, redalert.cell_set(ItemStack("redalert:cell_copper"), 150))
					check("the slot shows the bot's battery", inv:get_stack("battery", 1):get_name() == "redalert:cell_copper")
					player:get_inventory():set_list("main", {})
					press({ pickup = "x" })
					local got = player:get_inventory():get_stack("main", 1)
					check("Pick up gives the bot item and removes the bot", got:get_name() == B.ITEM and not e.object:is_valid(), got:get_name())
					local e2 = B.deploy(got, P(0, 1, 1), "tester"):get_luaentity()
					check("placed again it keeps battery, list and radius", B.charge(e2) == 150 and e2._ra_targets["player:Griefer"] and e2._ra_radius == 16, B.charge(e2) .. " " .. e2._ra_radius)
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
