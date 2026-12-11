local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(list, match) local n = 0; for _, s in ipairs(list or {}) do if s:get_name():find(match) then n = n + s:get_count() end end return n end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 12, 8, -6))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
		core.after(1, function()
			for x = -4, 30 do for z = -4, 6 do N(P(x, -1, z), "mcl_core:stone"); N(P(x, 0, z), "mcl_core:stone"); for y = 1, 4 do N(P(x, y, z), "air") end end end
			for x = 0, 20 do N(P(x, 0, 0), "mcl_core:dirt"); N(P(x, 1, 0), "mcl_minecarts:rail") end
			N(P(4, 0, 1), "mcl_nether:soul_sand"); N(P(4, 1, 1), "mcl_nether:nether_wart", 3)
			N(P(8, 0, 1), "mcl_core:dirt"); N(P(8, 1, 1), "mcl_farming:sweet_berry_bush_3", 3)
			N(P(12, 0, 1), "mcl_core:dirt"); N(P(12, 1, 1), "mcl_farming:sweet_berry_bush_2", 3)
			N(P(15, 0, 1), "mcl_nether:soul_sand"); N(P(15, 1, 1), "mcl_nether:nether_wart_1", 3)
			core.after(2, function()
				local o = core.add_entity(P(1, 1, 0), "mcl_minecarts:redalert_bot_minecart"); local e = o:get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_found = true; redalert.cart_give_battery(e, "copper", 200); redalert.cart_give_tool(e, "tool", "mcl_farming:hoe_netherite")
				mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
				core.after(30, function()
					local l = mcl_entity_invs.load_inv(e, 27):get_list("main")
					log(string.format("DIAG x=%.1f wart node %s bush1 %s bush2 %s young wart %s | inv wart %d berries %d", o:get_pos().x - base.x, core.get_node(P(4, 1, 1)).name, core.get_node(P(8, 1, 1)).name, core.get_node(P(12, 1, 1)).name, core.get_node(P(15, 1, 1)).name, count(l, "nether_wart_item"), count(l, "sweet_berry")))
					check("mature nether wart is harvested", count(l, "nether_wart_item") >= 1) -- 2-4 drop, one goes back into the soil
					check("and replanted on its soul sand from its own wart", core.get_node(P(4, 1, 1)).name:find("^mcl_nether:nether_wart_[0-2]$") ~= nil) -- it may have grown a stage since
					check("a ripe berry bush gives 2-3 berries and stays as stage 1", count(l, "sweet_berry") >= 2 and count(l, "sweet_berry") <= 3 and core.get_node(P(8, 1, 1)).name == "mcl_farming:sweet_berry_bush_1")
					check("an unripe bush is left alone", core.get_node(P(12, 1, 1)).name == "mcl_farming:sweet_berry_bush_2")
					check("young nether wart is left alone", core.get_node(P(15, 1, 1)).name == "mcl_nether:nether_wart_1")
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
