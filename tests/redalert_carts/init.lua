local storage = core.get_mod_storage()
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ITEM, ENT = "redalert:chest_cart", "mcl_minecarts:redalert_chest_minecart"
local function find(pos, r)
	for obj in core.objects_inside_radius(pos, r) do
		local e = obj:get_luaentity()
		if e and e.name == ENT then return obj, e end
	end
end
local function slot_charge(stack) local t = core.deserialize(stack:get_meta():get_string("slots")); return t and redalert.cell_charge(ItemStack(t.battery)) or 0 end
local function cargo(e) local n = 0; for _, s in ipairs(mcl_entity_invs.load_inv(e, 27):get_list("main")) do n = n + s:get_count() end return n end
local function fill(e, n) mcl_entity_invs.load_inv(e, 27):add_item("main", "mcl_core:cobble " .. n); mcl_entity_invs.save_inv(e) end
local function inv_count(pos) local n = 0; for _, s in ipairs(core.get_meta(pos):get_inventory():get_list("main") or {}) do n = n + s:get_count() end return n end

if storage:get_int("phase") == 1 then
	core.after(3, function()
		local base = core.string_to_pos(storage:get_string("base"))
		local park = vector.offset(base, 30, 1, 8)
		core.forceload_block(park, true)
		core.after(4, function()
			local _, e = find(park, 2)
			check("after a restart the cart keeps charge and cargo", e and e._redalert_charge == 123 and cargo(e) == 7, e and (e._redalert_charge .. " / " .. cargo(e)) or "gone")
			log("PERSIST_DONE"); core.request_shutdown()
		end)
	end)
	return
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 5, 5, 5))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		core.after(1, function()
			for x = -2, 42 do for y = -1, 4 do for z = -3, 12 do core.set_node(P(x, y, z), { name = y <= 0 and "mcl_core:stone" or "air" }) end end end
			local function rail(x, z) core.set_node(P(x, 1, z), { name = "mcl_minecarts:rail" }) end
			local out = core.get_craft_result({ method = "normal", width = 3, items = { ItemStack("mcl_redstone:redstone"), ItemStack("mcl_chests:chest"), ItemStack("mcl_redstone:redstone"), ItemStack(""), ItemStack("mcl_minecarts:minecart") } })
			check("recipe: redstone, chest, redstone over a minecart", out.item:get_name() == ITEM, out.item:get_name())
			-- 1: loop with a charged cart, and an uncharged one on a long straight line
			for i = 0, 8 do rail(i, 0); rail(i, 8); rail(0, i); rail(8, i) end
			for x = 12, 40 do rail(x, 0) end
			-- 2: station with battery, power hopper under it into a chest; 3: stock hopper under a plain rail
			for x = 12, 40 do rail(x, 4) end
			core.set_node(P(20, 1, 4), { name = "redalert:station_rail" }); core.set_node(P(20, 1, 5), { name = "redalert:battery_0" })
			core.set_node(P(20, -1, 4), { name = "mcl_chests:chest_small" }); core.set_node(P(20, 0, 4), { name = "redalert:power_hopper" })
			core.set_node(P(21, 1, 4), { name = "redalert:station_rail" }); core.set_node(P(21, 1, 4), { name = "mcl_minecarts:rail" })
			rail(30, 8); rail(36, 8)
			core.set_node(P(36, 0, 8), { name = "mcl_hoppers:hopper" })
			core.after(1, function()
				redalert.set_battery(P(20, 1, 5), 300, false)
				local function place(pos, charge)
					local stack = ItemStack(ITEM); if charge > 0 then stack:get_meta():set_string("slots", core.serialize({ battery = redalert.cell_set(ItemStack("redalert:cell_copper"), charge):to_string() })) end
					player:set_look_horizontal(-math.pi / 2)
					core.registered_items[ITEM].on_place(stack, player, { type = "node", under = pos, above = vector.offset(pos, 0, 1, 0) })
					local obj, e = find(pos, 0.8)
					return obj, e, stack
				end
				local loop, le, stack = place(P(2, 1, 0), 50)
				check("placing the item makes the cart with the item's charge", le and le._redalert_charge == 50)
				check("the item is used up", stack:is_empty())
				local plain, pe = place(P(13, 1, 0), 0)
				local st, se = place(P(20, 1, 4), 170)
				fill(se, 5)
				local hop, he = place(P(36, 1, 8), 0)
				fill(he, 4)
				core.after(0.5, function()
					mcl_minecarts:set_velocity(le, vector.new(1, 0, 0), 3)
					mcl_minecarts:set_velocity(pe, vector.new(1, 0, 0), 3)
				end)
				core.after(1, function()
					check("station holds a cart that is not full", math.abs(st:get_pos().x - base.x - 20) < 0.3 and se._redalert_charge < 200, "charge " .. se._redalert_charge)
				end)
				core.after(14, function()
					local x = st:get_pos().x - base.x
					check("station charged it full and sent it on east", se._redalert_charge >= 195 and x > 22, string.format("charge %d x %.1f", se._redalert_charge, x))
					local left = core.get_meta(P(20, 1, 5)):get_int("charge")
					check("the charge came out of the station's battery", left <= 270 and left >= 240, tostring(left))
					check("the Power Hopper unloaded it into the chest", cargo(se) == 0 and inv_count(P(20, -1, 4)) + inv_count(P(20, 0, 4)) == 5, cargo(se) .. "")
					check("an ordinary hopper takes from a red cart", cargo(he) == 0 and inv_count(P(36, 0, 8)) == 4, cargo(he) .. "")
				end)
				core.after(25, function()
					local v = vector.length(loop:get_velocity())
					check("the motor keeps a charged cart going", v > 2, string.format("speed %.1f", v))
					check("driving uses power (about 1 per 5 blocks)", le._redalert_charge < 42 and le._redalert_charge > 28, tostring(le._redalert_charge))
					local pv = vector.length(plain:get_velocity())
					check("an empty cart rolls out and stops like a standard one", pv < 0.1, string.format("speed %.2f x %.1f", pv, plain:get_pos().x - base.x))
					local lines = le:_identifiable_lines()
					check("Identifiable shows charge and storage", #lines == 2 and lines[1].text:find(tostring(le._redalert_charge)) ~= nil)
					redalert.cart_give_battery(pe, "copper", 90)
					redalert.cart_pick_up(pe, player)
					local got
					for obj in core.objects_inside_radius(P(25, 1, 0), 30) do local e = obj:get_luaentity(); if e and e.name == "__builtin:item" and e.itemstring:find(ITEM, 1, true) then got = slot_charge(ItemStack(e.itemstring)) end end
					for _, s in ipairs(player:get_inventory():get_list("main")) do if s:get_name() == ITEM then got = got or slot_charge(s) end end
					check("picking it up keeps the charge in the item", got == 90, tostring(got))
					loop:remove()
					local _, park = place(P(30, 1, 8), 123)
					fill(park, 7)
					storage:set_string("base", core.pos_to_string(base)); storage:set_int("phase", 1)
					core.after(2, function() log("SCENARIO_DONE"); core.request_shutdown() end)
				end)
			end)
		end)
	end)
end)
