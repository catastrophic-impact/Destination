local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, -3))
		core.after(1, function()
			for x = -3, 12 do for y = 0, 8 do for z = -4, 5 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local function put(x, y, z, n) core.place_node(P(x, y, z), { name = n }) end
			core.set_timeofday(0.5)
			-- B--B--B--G with wire stubs up and down at the joints, solar panels on top and beside
			for x = 0, 9 do put(x, 1, 0, (x == 0 or x == 3 or x == 6) and "redalert:battery_0" or (x == 9 and "redalert:generator") or "redalert:wire") end
			for _, x in ipairs({ 1, 4 }) do put(x, 1, 1, "redalert:wire"); put(x, 1, -1, "redalert:wire") end
			for _, x in ipairs({ 0, 3, 6 }) do put(x, 2, 0, "redalert:solar"); put(x, 1, 1, "redalert:solar"); put(x, 1, -1, "redalert:solar") end
			redalert.set_battery(P(0, 1, 0), 400, false) -- one full-ish battery, two empty ones
			core.get_meta(P(9, 1, 0)):get_inventory():set_stack("src", 1, "mcl_core:coal_lump 64")
			local t, worst, last, drops = 0, 0, nil, 0
			local function tick()
				t = t + 1
				local c, sum = {}, 0
				for i, x in ipairs({ 0, 3, 6 }) do c[i] = core.get_meta(P(x, 1, 0)):get_int("charge"); sum = sum + c[i] end
				if t > 2 then worst = math.max(worst, math.max(unpack(c)) - math.min(unpack(c))) end
				if last and sum < last then drops = drops + 1 end
				last = sum
				if t <= 4 or t % 4 == 0 then log(string.format("DIAG t=%d batteries %d %d %d total %d", t, c[1], c[2], c[3], sum)) end
				-- force network rebuilds the way a player would: place and remove a wire elsewhere on the line
				if t == 14 then put(7, 1, 1, "redalert:wire") elseif t == 22 then core.dig_node(P(7, 1, 1)) end
				if t == 30 then log("DIAG cutting the wire between battery 2 and 3"); core.dig_node(P(5, 1, 0)) end
				if t == 40 then log("DIAG wire back"); put(5, 1, 0, "redalert:wire") end
				if t < 52 then core.after(1, tick) return end
				check("charge is never lost", drops == 0, "drops " .. drops)
				check("no battery ever empties into another", c[1] > 0 and c[2] > 0 and c[3] > 0)
				check("equal shares after the line is rejoined", math.max(unpack(c)) - math.min(unpack(c)) <= 1)
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end
			core.after(1, tick)
		end)
	end)
end)
