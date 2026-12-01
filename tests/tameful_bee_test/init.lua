local function log(s) core.log("action", "[TBEE_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function ground_at(x, z, y0)
	for y = y0 + 60, y0 - 30, -1 do
		local n = core.get_node_or_nil({ x = x, y = y, z = z })
		if not n then return nil end
		local def = core.registered_nodes[n.name]
		if n.name ~= "air" and def and def.walkable then
			local a1, a2 = core.get_node_or_nil({ x = x, y = y + 1, z = z }), core.get_node_or_nil({ x = x, y = y + 2, z = z })
			if a1 and a2 and a1.name == "air" and a2.name == "air" then return { x = x, y = y + 1.5, z = z } end
			return nil
		end
	end
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		local P = "tester"
		local b = vector.round(player:get_pos())
		core.set_player_privs(P, { interact = true, shout = true, server = true })
		core.load_area(vector.offset(b, -12, -10, -12), vector.offset(b, 12, 20, 12))
		local g = ground_at(b.x + 3, b.z, b.y) or ground_at(b.x, b.z + 3, b.y)
		if not g then log("ABORT no ground"); core.request_shutdown(); return end
		tameful.cfg.set("max_summoned", 0)
		local function spawn(name, dx) local o = core.add_entity(vector.offset(g, dx or 0, 0.5, 0), name); return o and o:get_luaentity() end
		player:set_pos(vector.offset(g, 0, 1, 2))
		core.after(1, function()
			-- bee: tame with a flower through the popup, it forgets a hive it knew
			local bee = spawn("bees:bee")
			bee._hive = vector.offset(g, 5, 0, 5)
			player:set_wielded_item(ItemStack("mcl_flowers:dandelion 3"))
			bee:on_rightclick(player)
			check("flower on a healthy wild bee opens the popup", tameful._pending_food[P] ~= nil)
			tameful.food_answer(player, { tame = true })
			check("the bee becomes a pet", bee._tameful_id ~= nil)
			local pid = bee._tameful_id
			core.after(4, function()
				check("a pet bee forgets its hive", bee._hive == nil and not bee.heading_home)
				-- follows the player when he walks away
				player:set_pos(vector.offset(g, 12, 1, 0))
				core.after(10, function()
					local d = vector.distance(bee.object:get_pos(), player:get_pos())
					check("a pet bee stays with the player", d < 7, string.format("%.1f blocks", d))
					tameful.release(P, pid)
					core.after(1, function()
						local le = bee.object:is_valid() and bee.object:get_luaentity()
						check("a released bee is wild again", not le or not le.tamed, le and ("tamed=" .. tostring(le.tamed)) or "entity gone")
						-- parrot + cookie: nothing happens, the cookie stays, no poison
						player:set_pos(vector.offset(g, 0, 1, 2))
						local par = spawn("mobs_mc:parrot", 1)
						player:set_wielded_item(ItemStack("mcl_farming:cookie 2"))
						par:on_rightclick(player)
						check("a cookie does not poison a parrot", par.object:get_hp() > 0 and player:get_wielded_item():get_count() == 2)
						-- the lead is Simple only
						local cow = spawn("mobs_mc:cow", 2)
						player:set_wielded_item(ItemStack("tameful:lead 2"))
						cow:on_rightclick(player)
						check("Immersive: the lead opens nothing", tameful._pending[P] == nil)
						tameful.cfg.set("immersive_taming", false)
						cow:on_rightclick(player)
						check("Simple: the lead opens the tame question", tameful._pending[P] ~= nil)
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
