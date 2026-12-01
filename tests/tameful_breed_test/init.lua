local function log(s) core.log("action", "[BREED_TEST] " .. s) end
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
		local b = vector.round(player:get_pos())
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		core.load_area(vector.offset(b, -10, -10, -10), vector.offset(b, 10, 20, 10))
		local g = ground_at(b.x + 4, b.z, b.y) or ground_at(b.x, b.z + 4, b.y)
		if not g then log("ABORT no ground"); core.request_shutdown(); return end
		local cows = {}
		for i = 1, 2 do
			local o = core.add_entity(vector.offset(g, i * 1.0, 0.5, 0), "mobs_mc:cow")
			cows[i] = o and o:get_luaentity()
		end
		core.after(1, function()
			tameful.cfg.set("max_summoned", 0)
			for i = 1, 2 do tameful.adopt(cows[i], "tester", true) end
			check("both cows are Tameful pets", cows[1]._tameful_id and cows[2]._tameful_id)
			local stack = ItemStack("mcl_farming:wheat_item 2")
			player:get_inventory():set_stack("main", 1, stack)
			player:set_wielded_item(stack)
			local count0 = 0
			for _, o in ipairs(core.get_objects_inside_radius(g, 20)) do local e = o:get_luaentity(); if e and e.name == "mobs_mc:cow" then count0 = count0 + 1 end end
			for i = 1, 2 do
				player:set_wielded_item(ItemStack("mcl_farming:wheat_item 2"))
				cows[i]:on_rightclick(player)
				log("DIAG cow" .. i .. " is_breeding=" .. tostring(cows[i]:is_breeding()) .. " wheat left=" .. player:get_wielded_item():get_count())
			end
			check("a fed pet cow goes into breeding mode", cows[1]:is_breeding() and cows[2]:is_breeding())
			local t = 0
			local function poll()
				local n, child = 0, false
				for _, o in ipairs(core.get_objects_inside_radius(g, 25)) do local e = o:get_luaentity(); if e and e.name == "mobs_mc:cow" then n = n + 1; if e.child then child = true end end end
				if child or t >= 40 then
					log("NOTE cows " .. count0 .. " -> " .. n .. " after " .. t .. " s, baby=" .. tostring(child))
					check("two pets bred a baby", child)
					log("SCENARIO_DONE"); core.request_shutdown()
					return
				end
				t = t + 1; core.after(1, poll)
			end
			poll()
		end)
	end)
end)
