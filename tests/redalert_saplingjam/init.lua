-- Probe: chest (saplings first, then logs) > Power Hopper > furnace. Logs every 5 s what the chest, furnace src/fuel/dst hold.
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function dump(pos, list)
	local out = {}
	for i, s in ipairs(core.get_meta(pos):get_inventory():get_list(list) or {}) do if not s:is_empty() then out[#out + 1] = i .. "=" .. s:to_string() end end
	return table.concat(out, ",")
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 8, 0))
		core.after(1, function()
			for x = -3, 12 do for y = 0, 10 do for z = -3, 12 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local chest, furn = P(5, 5, 5), P(5, 3, 5)
			core.set_node(P(5, 1, 5), { name = "mcl_chests:chest_small" })
			core.set_node(P(5, 2, 5), { name = "mcl_hoppers:hopper" })
			core.set_node(furn, { name = "mcl_furnaces:furnace" })
			core.set_node(P(5, 4, 5), { name = "redalert:power_hopper" })
			core.set_node(chest, { name = "mcl_chests:chest_small" })
			core.set_node(P(6, 3, 5), { name = "redalert:battery_0" }); core.set_node(P(6, 4, 5), { name = "redalert:battery_0" }); redalert.set_battery(P(6, 3, 5), 400, false); redalert.set_battery(P(6, 4, 5), 400, false)
			local inv = core.get_meta(chest):get_inventory()
			inv:add_item("main", "mcl_trees:sapling_oak 20")
			inv:add_item("main", "mcl_trees:tree_oak 16")
			local t = 0
			local function tick()
				t = t + 5
				log(("t=%d hop[%s] chest[%s] src[%s] fuel[%s] dst[%s] below[%s]"):format(t, dump(P(5, 4, 5), "main"), dump(chest, "main"), dump(furn, "src"), dump(furn, "fuel"), dump(furn, "dst"), dump(P(5, 1, 5), "main")))
				if t < 90 then core.after(5, tick) else log("SCENARIO_DONE"); core.request_shutdown() end
			end
			core.after(2, tick)
		end)
	end)
end)
