local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local HEAD = 2
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		-- at ground level: a client dropped into freshly built nodes high up falls through them
		local base = vector.offset(vector.round(player:get_pos()), 6, 0, 0)
		core.after(1, function()
			-- a stone tank (x,z -2..2 inside), water 5 deep; a dry platform at x 8
			for x = -3, 12 do for y = 0, 7 do for z = -3, 6 do
				local name = y == 0 and "mcl_core:stone" or "air"
				if y >= 1 and y <= 5 and x <= 3 and z <= 3 then
					name = (x > -3 and x < 3 and z > -3 and z < 3) and "mcl_core:water_source" or "mcl_core:stone"
				end
				core.set_node(vector.offset(base, x, y, z), { name = name })
			end end end
			local inv = mcl_util.get_inventory(player)
			local function head(item) inv:set_stack("armor", HEAD, ItemStack(item)); mcl_armor.update(player) end
			local function worn() return inv:get_stack("armor", HEAD) end
			local function dive() player:set_pos(vector.offset(base, 0, 1, 0)); player:set_breath(10) end
			for _, t in ipairs({ "copper", "iron", "gold", "diamond", "netherite" }) do
				local a = core.get_item_group("redalert:scuba_" .. t, "mcl_armor_points")
				local b = core.get_item_group("mcl_armor:helmet_" .. t, "mcl_armor_points")
				check(t .. " scuba helmet protects like the normal one", a == b and a > 0, a .. " / " .. b)
			end
			-- the Power Station makes it, from the upper and the lower rows
			local at = vector.offset(base, 9, 1, 0)
			core.set_node(at, { name = "redalert:power_station" })
			local sinv = core.get_meta(at):get_inventory()
			local def = core.registered_nodes["redalert:power_station"]
			local function station(offset, metal, tier)
				for i = 1, 9 do sinv:set_stack("grid", i, ItemStack()) end
				sinv:set_stack("out", 1, ItemStack())
				for _, i in ipairs({ 1, 2, 3, 4, 6 }) do sinv:set_stack("grid", i + offset, ItemStack(metal)) end
				sinv:set_stack("grid", 5 + offset, ItemStack("mcl_core:glass"))
				sinv:set_stack("battery", 1, redalert.cell_set(ItemStack("redalert:cell_" .. tier), 100))
				for _ = 1, 10 do def._redalert_step(at, true, true, function() end) end
				return sinv:get_stack("out", 1)
			end
			local made = station(0, "mcl_copper:copper_ingot", "copper")
			check("Power Station makes a copper scuba helmet", made:get_name() == "redalert:scuba_copper" and redalert.gear_charge(made) == 100, made:get_name())
			made = station(3, "mcl_nether:netherite_ingot", "netherite")
			check("lower rows, netherite", made:get_name() == "redalert:scuba_netherite", made:get_name())
			head("")
			core.after(3, dive)
			core.after(13, function()
				local pp = player:get_pos()
				local eye = vector.round(vector.offset(pp, 0, player:get_properties().eye_height, 0))
				log("DIAG pos " .. core.pos_to_string(pp, 1) .. " base " .. core.pos_to_string(base) .. " eye node " .. core.get_node(eye).name .. " enable_damage " .. tostring(core.settings:get("enable_damage")) .. " groups " .. core.serialize(player:get_armor_groups()))
				check("no helmet: air runs down", player:get_breath() < 10, "breath " .. player:get_breath())
				head("redalert:scuba_iron"); dive()
				core.after(20, function()
					local left = redalert.gear_charge(worn())
					check("scuba helmet: air stays full", player:get_breath() == 10, "breath " .. player:get_breath())
					check("about 1 power per second underwater", left >= 276 and left <= 283, "300 -> " .. left)
					player:set_pos(vector.offset(base, 9, 1, 3))
					core.after(1, function()
						local before = redalert.gear_charge(worn())
						core.after(6, function()
							local now = redalert.gear_charge(worn())
							check("on land it uses nothing", before == now, before .. " -> " .. now)
							inv:set_stack("armor", HEAD, redalert.gear_set(worn(), 3)); dive()
							core.after(12, function()
								check("empty: swaps to the empty twin", worn():get_name() == "redalert:scuba_iron_empty", worn():get_name())
								check("empty: air runs down again", player:get_breath() < 10, "breath " .. player:get_breath())
								log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
							end)
						end)
					end)
				end)
			end)
		end)
	end)
end)
