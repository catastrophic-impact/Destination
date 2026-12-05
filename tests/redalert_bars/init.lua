-- the battery picture: one bar per 50 power, and it follows a real drain
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local p = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(p, 0, 1, -3))
		core.after(1, function()
			for x = -3, 5 do for z = -5, 5 do core.set_node(vector.offset(p, x, -1, z), { name = "mcl_core:stone" }); core.set_node(vector.offset(p, x, 0, z), { name = "air" }) end end
			core.set_node(p, { name = "redalert:battery_0" })
			local bad = {}
			for charge, level in pairs({ [0] = 0, [1] = 1, [50] = 1, [51] = 2, [250] = 5, [251] = 6, [450] = 9, [451] = 10, [500] = 10 }) do
				redalert.set_battery(p, charge)
				local name = core.get_node(p).name
				if name ~= "redalert:battery_" .. level then bad[#bad + 1] = charge .. "->" .. name end
				local tile = core.registered_nodes[name].tiles[3]
				if tile ~= "redalert_battery_side_" .. level .. ".png" then bad[#bad + 1] = tile end
			end
			check("one bar per 50 power", #bad == 0, table.concat(bad, " "))
			-- a grinder draws 1 per second from a battery just above a step
			redalert.set_battery(p, 252)
			local g = vector.offset(p, 1, 0, 0)
			core.set_node(g, { name = "redalert:grinder" })
			core.get_meta(g):get_inventory():set_stack("src", 1, ItemStack("mcl_core:cobble 20"))
			core.after(6, function()
				local c, name = core.get_meta(p):get_int("charge"), core.get_node(p).name
				check("the picture follows a drain across a step", c <= 250 and c > 200 and name:find("^redalert:battery_5") ~= nil, c .. " " .. name)
				log("SCENARIO_DONE"); core.request_shutdown()
			end)
		end)
	end)
end)
