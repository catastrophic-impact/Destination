local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_harvest_minecart"
local function count(list, match) local n = 0; for _, s in ipairs(list or {}) do if s:get_name():find(match) then n = n + s:get_count() end end return n end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 12, 8, -6))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
		core.after(1, function()
			for x = -4, 40 do for z = -8, 30 do N(P(x, -1, z), "mcl_core:stone"); N(P(x, 0, z), "mcl_core:stone"); for y = 1, 6 do N(P(x, y, z), "air") end end end
			-- A: iron hoe, tilling off. Rail along z=0
			for x = 0, 34 do N(P(x, 0, 0), "mcl_core:dirt"); N(P(x, 1, 0), "mcl_minecarts:rail") end
			N(P(5, 0, 1), "mcl_farming:soil_wet"); N(P(5, 1, 1), "mcl_farming:wheat")
			N(P(6, 0, 1), "mcl_farming:soil_wet"); N(P(6, 1, 1), "mcl_farming:wheat_3")
			N(P(7, 0, 1), "mcl_farming:soil_wet"); N(P(7, 1, 1), "mcl_farming:carrot")
			N(P(10, 0, -1), "mcl_core:sand"); for y = 1, 3 do N(P(10, y, -1), "mcl_core:reeds") end
			N(P(12, 1, -1), "mcl_core:sand"); for y = 2, 4 do N(P(12, y, -1), "mcl_core:cactus") end -- one up: a cactus level with the rail breaks carts
			N(P(15, 0, 1), "mcl_core:dirt"); N(P(15, 1, 1), "mcl_farming:melon"); N(P(15, 0, 2), "mcl_farming:soil_wet"); N(P(15, 1, 2), "mcl_farming:melontige_linked_b")
			N(P(18, 1, 1), "mcl_farming:melon") -- decoration, no stem
			N(P(20, 0, 1), "mcl_core:dirt"); N(P(20, 0, 3), "mcl_core:water_source")
			N(P(25, 0, 2), "mcl_farming:soil_wet"); N(P(25, 1, 2), "mcl_farming:wheat") -- two blocks out: not the cart's business -- dirt beside water, tilling is off
			N(P(23, 0, -1), "mcl_farming:soil_wet"); N(P(23, 1, -1), "mcl_farming:wheat") -- no seed in the cart? it has some from earlier wheat
			-- B: netherite hoe, tilling on. Rail along z=20; dirt in water range at x=6,7 (z=21), out of range at x=0 and x=14
			for x = 0, 16 do N(P(x, 1, 20), "mcl_minecarts:rail") end
			for _, x in ipairs({ 0, 6, 7, 14 }) do N(P(x, 0, 21), "mcl_core:dirt") end
			N(P(8, 0, 22), "mcl_core:water_source")
			-- C: a cactus level with the rail, directly beside it
			for x = 0, 16 do N(P(x, 1, 26), "mcl_minecarts:rail") end
			N(P(8, 0, 27), "mcl_core:sand"); N(P(8, 1, 27), "mcl_core:cactus"); N(P(8, 2, 27), "mcl_core:cactus")
			-- D: a bend with a cactus on its outside; E: a track that ends at a cactus
			for x = 0, 8 do N(P(x, 1, 10), "mcl_minecarts:rail") end
			for z = 11, 16 do N(P(8, 1, z), "mcl_minecarts:rail") end
			N(P(9, 0, 10), "mcl_core:sand"); N(P(9, 1, 10), "mcl_core:cactus")
			for x = 20, 28 do N(P(x, 1, 10), "mcl_minecarts:rail") end
			N(P(29, 0, 10), "mcl_core:sand"); N(P(29, 1, 10), "mcl_core:cactus")
			core.after(2, function()
				local function roll(x)
					local o = core.add_entity(P(x, 1, 10), ENT); local e = o:get_luaentity()
					e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
					core.after(0.3, function() mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3) end)
					return o
				end
				local obend, oend = roll(2), roll(22)
				-- F: an ordinary Mineclonia cart beside a cactus
				for x = 0, 16 do N(P(x, 1, -6), "mcl_minecarts:rail") end
				N(P(8, 0, -5), "mcl_core:sand"); N(P(8, 1, -5), "mcl_core:cactus")
				local ostock = core.add_entity(P(1, 1, -6), "mcl_minecarts:minecart")
				ostock:get_luaentity()._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				core.after(0.3, function() mcl_minecarts:set_velocity(ostock:get_luaentity(), vector.new(1, 0, 0), 3) end)
				core.after(20, function()
					local p = obend:get_pos()
					check("a cart takes a bend with a cactus outside it", p and p.z - base.z > 11, p and string.format("x=%.1f z=%.1f", p.x - base.x, p.z - base.z) or "cart is gone")
					check("running head-on into a cactus still breaks a cart", oend:get_pos() == nil)
					local q = ostock:get_pos()
					check("an ordinary cart drives past a cactus too", q and q.x - base.x > 9, q and string.format("x=%.1f", q.x - base.x) or "cart is gone")
				end)
				local od = core.add_entity(P(1, 1, 26), ENT); local ed = od:get_luaentity()
				ed._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				ed._redalert_found = true; redalert.cart_give_battery(ed, "copper", 200); redalert.cart_give_tool(ed, "hoe", "mcl_farming:hoe_netherite")
				mcl_minecarts:set_velocity(ed, vector.new(1, 0, 0), 3)
				local oa = core.add_entity(P(1, 1, 0), ENT); local ea = oa:get_luaentity()
				ea._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				ea._redalert_found = true; redalert.cart_give_battery(ea, "copper", 200); redalert.cart_give_tool(ea, "hoe", "mcl_farming:hoe_iron")
				local ob = core.add_entity(P(1, 1, 20), ENT); local eb = ob:get_luaentity()
				eb._railtype = ea._railtype
				eb._redalert_found = true; redalert.cart_give_battery(eb, "diamond", 750); redalert.cart_give_tool(eb, "hoe", "mcl_farming:hoe_netherite"); eb._redalert_opts = { till = true }
				local oc = core.add_entity(P(36, 1, 10), ENT); local ec = oc:get_luaentity()
				core.after(0.5, function()
					local t = ec and redalert.cart_tool(ec, "hoe")
					check("a new cart starts with a wooden hoe and no battery", t and t:get_name() == "mcl_farming:hoe_wood" and ec._redalert_cap == 0)
					oc:remove()
				end)
				mcl_minecarts:set_velocity(ea, vector.new(1, 0, 0), 3)
				mcl_minecarts:set_velocity(eb, vector.new(1, 0, 0), 3)
				local t0, t_wheat, t_carrot = core.get_us_time() / 1e6
				local function watch()
					local now = core.get_us_time() / 1e6 - t0
					if not t_wheat and core.get_node(P(5, 1, 1)).name == "mcl_farming:wheat_1" then t_wheat = now end
					if not t_carrot and core.get_node(P(7, 1, 1)).name == "mcl_farming:carrot_1" then t_carrot = now end
					core.after(0.1, watch)
				end
				watch()
				core.after(60, function()
					local inv = mcl_entity_invs.load_inv(ea, 27):get_list("main")
					log(string.format("DIAG wheat at %s carrot at %s x=%.1f charge %d | inv wheat %d carrot %d reeds %d cactus %d melon %d seeds %d", tostring(t_wheat), tostring(t_carrot), oa:get_pos().x - base.x, ea._redalert_charge,
						count(inv, "wheat_item"), count(inv, "carrot_item"), count(inv, "reeds"), count(inv, "cactus"), count(inv, "melon_item"), count(inv, "seeds")))
					check("ripe wheat was harvested and replanted", core.get_node(P(5, 1, 1)).name == "mcl_farming:wheat_1", core.get_node(P(5, 1, 1)).name)
					check("unripe wheat is left alone", core.get_node(P(6, 1, 1)).name == "mcl_farming:wheat_3")
					check("a carrot was harvested and replanted", core.get_node(P(7, 1, 1)).name == "mcl_farming:carrot_1", core.get_node(P(7, 1, 1)).name)
					check("the iron hoe pauses about 4 s between tasks", t_wheat and t_carrot and t_carrot - t_wheat >= 3.5 and t_carrot - t_wheat <= 8, tostring(t_carrot and t_wheat and t_carrot - t_wheat))
					check("sugar cane keeps its first block only", core.get_node(P(10, 1, -1)).name == "mcl_core:reeds" and core.get_node(P(10, 2, -1)).name == "air" and core.get_node(P(10, 3, -1)).name == "air")
					check("cactus keeps its first block only", core.get_node(P(12, 2, -1)).name == "mcl_core:cactus" and core.get_node(P(12, 3, -1)).name == "air" and core.get_node(P(12, 4, -1)).name == "air")
					check("a melon beside its stem is broken, the stem stays", core.get_node(P(15, 1, 1)).name == "air" and core.get_node(P(15, 1, 2)).name:find("melontige") ~= nil, core.get_node(P(15, 1, 1)).name)
					check("a melon without a stem is left alone", core.get_node(P(18, 1, 1)).name == "mcl_farming:melon")
					check("ripe wheat two blocks from the track is left alone", core.get_node(P(25, 1, 2)).name == "mcl_farming:wheat")
					check("dirt beside water stays dirt when tilling is off", core.get_node(P(20, 0, 1)).name == "mcl_core:dirt")
					check("the cart drove on past everything", oa:get_pos().x - base.x > 30, string.format("x=%.1f", oa:get_pos().x - base.x))
					check("tilling: dirt in water range became farmland", core.get_node(P(7, 0, 21)).name:find("^mcl_farming:soil") ~= nil, core.get_node(P(7, 0, 21)).name)
					check("tilling: dirt out of water range stays dirt", core.get_node(P(0, 0, 21)).name == "mcl_core:dirt" and core.get_node(P(14, 0, 21)).name == "mcl_core:dirt")
					check("tilling plants nothing", core.get_node(P(7, 1, 21)).name == "air")
					local p = od:get_pos()
					check("a cart drives past a cactus level with the rail", p and p.x - base.x > 12, p and string.format("x=%.1f", p.x - base.x) or "cart is gone")
					check("it cuts that cactus above the first block", core.get_node(P(8, 1, 27)).name == "mcl_core:cactus" and core.get_node(P(8, 2, 27)).name == "air", core.get_node(P(8, 1, 27)).name .. " / " .. core.get_node(P(8, 2, 27)).name)
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
