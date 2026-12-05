-- powered tools: made in the Power Station, charged there, used up one unit at a time
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local IRON, STICK, NETH, DIA = "mcl_core:iron_ingot", "mcl_core:stick", "mcl_nether:netherite_ingot", "mcl_core:diamond"
local function cell(tier, charge) return redalert.cell_set(ItemStack("redalert:cell_" .. tier), charge) end
local function tool(name, charge) return redalert.gear_set(ItemStack("redalert:powered_" .. name), charge) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 1, -3))
		core.after(1, function()
			for x = -3, 30 do for y = 0, 4 do for z = -5, 8 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z, y) return vector.offset(base, x, y or 1, z) end
			local function station(x, items, battery, powered)
				local p = P(x, 3)
				core.set_node(p, { name = "redalert:power_station" })
				if powered ~= false then core.set_node(P(x, 4), { name = "redalert:battery_0" }); redalert.set_battery(P(x, 4), 500) end
				local inv = core.get_meta(p):get_inventory()
				for i, n in pairs(items or {}) do inv:set_stack("grid", i, ItemStack(n)) end
				if battery then inv:set_stack("battery", 1, battery) end
				return p, inv
			end
			local pick = { IRON, IRON, IRON, "", STICK, "", "", STICK, "" }
			local _, a = station(0, pick, cell("iron", 120))
			local _, b = station(3, { "", NETH, "", "", NETH, "", "", STICK, "" }, cell("netherite", 700))
			local _, c = station(6, { "", NETH, "", "", DIA, "", "", STICK, "" }, cell("netherite", 700))
			local dp, d = station(9, pick, cell("copper", 100))
			local _, e = station(12, pick, cell("iron", 100), false)
			local _, f = station(15); f:set_stack("charge", 1, tool("pick_diamond", 0))
			local _, g = station(18); g:set_stack("charge", 1, cell("gold", 10))
			local _, h = station(21, { DIA, DIA, "", "", STICK, "", "", STICK, "" }, cell("diamond", 0))
			core.after(14, function()
				local o = a:get_stack("out", 1)
				check("iron shape + iron battery makes a powered iron pickaxe with its charge", o:get_name() == "redalert:powered_pick_iron" and redalert.gear_charge(o) == 120, o:get_name() .. " " .. redalert.gear_charge(o))
				check("it used one of each ingredient and the battery", a:is_empty("grid") and a:is_empty("battery"))
				check("netherite ingots in the sword shape", b:get_stack("out", 1):get_name() == "redalert:powered_sword_netherite", b:get_stack("out", 1):get_name())
				check("netherite mixed with diamond makes nothing", c:is_empty("out") and not c:is_empty("battery"))
				check("the wrong battery makes nothing and the window says which is needed", d:is_empty("out") and core.get_meta(dp):get_string("formspec"):find("Crafting needs", 1, true) ~= nil)
				check("no power, nothing is made", e:is_empty("out") and not e:is_empty("battery"))
				local t = f:get_stack("charge", 1)
				check("an empty powered tool charges and comes back to life", t:get_name() == "redalert:powered_pick_diamond" and redalert.gear_charge(t) >= 150, t:get_name() .. " " .. redalert.gear_charge(t))
				check("a cart battery charges too, up to its size", redalert.cell_charge(g:get_stack("charge", 1)) >= 150, tostring(redalert.cell_charge(g:get_stack("charge", 1))))
				check("an empty battery makes an empty tool", h:get_stack("out", 1):get_name() == "redalert:powered_hoe_diamond_empty", h:get_stack("out", 1):get_name())
				-- use
				local n = 0
				for name, info in pairs(redalert.powered.gear) do if core.registered_tools[name] and core.registered_tools[name].tool_capabilities and not name:find("_empty$") then n = n + 2 end end
				check("20 tools and their empty twins", n == 40, tostring(n))
				local full, normal = ItemStack("redalert:powered_pick_iron"):get_tool_capabilities(), ItemStack("mcl_tools:pick_iron"):get_tool_capabilities()
				local same, nouse = true, true
				for k, v in pairs(normal.groupcaps) do
					local w = full.groupcaps[k]
					same = same and w ~= nil and core.serialize(w.times) == core.serialize(v.times)
					nouse = nouse and w ~= nil and w.uses == 0
				end
				check("digs exactly as fast as the normal pickaxe, without wear", same and nouse)
				local function dig(p, node)
					core.set_node(p, { name = node })
					core.node_dig(p, core.get_node(p), player)
				end
				local inv = player:get_inventory()
				inv:set_list("main", {})
				player:set_wielded_item(tool("pick_iron", 3))
				dig(P(0, -1), "mcl_core:stone")
				local w = player:get_wielded_item()
				check("digging a block costs 1", redalert.gear_charge(w) == 2 and core.get_node(P(0, -1)).name == "air", redalert.gear_charge(w) .. " wear " .. w:get_wear())
				check("the bar shows the charge", math.abs(w:get_wear() - (65535 - math.floor(65535 * 2 / 300))) <= 1, tostring(w:get_wear()))
				dig(P(1, -1), "mcl_core:stone"); dig(P(2, -1), "mcl_core:stone")
				w = player:get_wielded_item()
				check("the last block leaves an empty tool, not a broken one", w:get_name() == "redalert:powered_pick_iron_empty" and w:get_count() == 1, w:to_string())
				check("empty, it harvests stone no better than a hand", not mcl_autogroup.can_harvest("mcl_core:stone", w:get_name(), player) and w:get_definition().tool_capabilities == nil)
				local function work(item, node)
					local p = P(5, -1)
					core.set_node(p, { name = node })
					player:set_wielded_item(item)
					local out = item:get_definition().on_place(ItemStack(item), player, { type = "node", under = p, above = vector.offset(p, 0, 1, 0) })
					return core.get_node(p).name, out
				end
				local got, out = work(tool("hoe_gold", 1), "mcl_core:dirt")
				check("tilling costs 1, and the last unit does not break the hoe", got == "mcl_farming:soil" and out ~= nil and out:get_name() == "redalert:powered_hoe_gold_empty" and out:get_count() == 1, got .. " " .. tostring(out and out:to_string()))
				got, out = work(tool("shovel_iron", 50), "mcl_core:dirt_with_grass")
				check("path making costs 1", got == "mcl_core:grass_path" and redalert.gear_charge(out) == 49, got .. " " .. tostring(out and redalert.gear_charge(out)))
				got, out = work(tool("axe_diamond", 50), "mcl_trees:tree_oak")
				check("stripping a log costs 1", got:find("stripped") ~= nil and redalert.gear_charge(out) == 49, got .. " " .. tostring(out and redalert.gear_charge(out)))
				check("cannot be enchanted", not mcl_enchanting.can_enchant(ItemStack("redalert:powered_pick_diamond"), "efficiency", 1) and not mcl_enchanting.can_enchant(ItemStack("redalert:powered_sword_iron"), "sharpness", 1))
				local rep = core.get_craft_result({ method = "normal", width = 2, items = { tool("pick_iron", 10), tool("pick_iron", 10) } })
				check("two cannot be repaired into one", rep.item:is_empty(), rep.item:to_string())
				player:set_wielded_item(tool("sword_iron", 20))
				local zpos = P(0, -3)
				local z = core.add_entity(zpos, "mobs_mc:zombie")
				core.after(1, function()
					local hp = z:get_luaentity().health
					z:punch(player, 2, player:get_wielded_item():get_tool_capabilities(), vector.new(0, 0, -1))
					core.after(0.5, function()
						local left = z:get_luaentity() and z:get_luaentity().health or 0
						local c1 = redalert.gear_charge(player:get_wielded_item())
						check("a hit costs 1 and hurts", c1 == 19 and left < hp, ("charge %d, health %s -> %s"):format(c1, tostring(hp), tostring(left)))
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
