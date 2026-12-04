local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 10, 8, -8))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		core.after(1, function()
			for x = -3, 30 do for z = -5, 14 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(P(x, y, z), { name = "air" }) end end end
			for x = 0, 24 do core.set_node(P(x, 1, 0), { name = "mcl_minecarts:rail" }); core.set_node(P(x, 1, 9), { name = "mcl_minecarts:rail" }) end
			core.after(1, function()
				local function drop(p, item) local o = core.add_item(p, item); o:set_velocity(vector.zero()); return o end
				local near1, near2 = drop(P(8, 1, 1), "mcl_core:stick 3"), drop(vector.offset(P(14, 1, -2), 0, 0, 0.2), "mcl_core:cobble 5")
				local far, idle = drop(P(10, 1, 4), "mcl_core:stick 1"), drop(P(10, 1, 10), "mcl_core:stick 1")
				local function cart(z, charge)
					local obj = core.add_entity(P(1, 1, z), "mcl_minecarts:redalert_chest_minecart"); local e = obj:get_luaentity()
					e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
					redalert.cart_give_battery(e, "copper", charge); mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
					return obj, e
				end
				local _, e = cart(0, 100)
				local _, empty = cart(9, 0)
				-- a full cart: 26 slots of cobble and one stick stack with room for 1
				for x = 0, 24 do core.set_node(P(x, 1, 13), { name = "mcl_minecarts:rail" }) end
				local over, nofit = drop(P(8, 1, 12), "mcl_core:stick 3"), drop(P(14, 1, 12), "mcl_core:dirt 4")
				local _, full = cart(13, 100)
				local inv = mcl_entity_invs.load_inv(full, 27)
				for i = 1, 26 do inv:set_stack("main", i, "mcl_core:cobble 64") end
				inv:set_stack("main", 27, "mcl_core:stick 63"); mcl_entity_invs.save_inv(full)
				core.after(10, function()
					local function n(ent, item) local c = 0; for _, s in ipairs(mcl_entity_invs.load_inv(ent, 27):get_list("main")) do if s:get_name() == item then c = c + s:get_count() end end return c end
					log(string.format("DIAG cart x=%.1f charge %d v=%.1f", e.object:get_pos().x - base.x, e._redalert_charge, vector.length(e.object:get_velocity()))); check("a charged cart takes items beside the track", n(e, "mcl_core:stick") == 3 and n(e, "mcl_core:cobble") == 5 and not near1:get_pos() and not near2:get_pos(), n(e, "mcl_core:stick") .. " sticks, " .. n(e, "mcl_core:cobble") .. " cobble")
					check("an item 4 blocks away stays", far:get_pos() ~= nil)
					check("an empty cart takes nothing", n(empty, "mcl_core:stick") == 0 and idle:get_pos() ~= nil)
					local left = over:get_pos() and ItemStack(over:get_luaentity().itemstring):get_count() or 0
					check("a nearly full cart takes only what fits", inv:get_list("main")[27]:get_count() == 64 and left == 2, "left on ground " .. left)
					check("what does not fit stays on the ground", nofit:get_pos() ~= nil and ItemStack(nofit:get_luaentity().itemstring):get_count() == 4)
					check("a full cart keeps rolling", full.object:get_pos() and full.object:get_pos().x - base.x > 16, full.object:get_pos() and string.format("x=%.1f", full.object:get_pos().x - base.x) or "gone")
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
