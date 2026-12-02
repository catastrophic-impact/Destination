local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function timed(label, n)
	local best, total = 0, 0
	for _ = 1, n do local t = core.get_us_time(); redalert.step(); local d = (core.get_us_time() - t) / 1000; total = total + d; best = math.max(best, d) end
	log(string.format("DIAG %s: avg %.1f ms, worst %.1f ms per 1 s step", label, total / n, best))
	return total / n
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 120 do for y = 0, 3 do for z = -3, 80 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z) return vector.offset(base, x, 1, z) end
			-- one big grid: 50 x 50 wires (2500 members) with a battery and 30 lamps
			for x = 0, 49 do for z = 0, 49 do core.set_node(P(x, z), { name = "redalert:wire" }) end end
			core.set_node(P(25, -1), { name = "redalert:battery_0" })
			for i = 1, 30 do core.set_node(P(i, 50), { name = "mcl_redstone_lamp:lamp_off" }) end
			redalert.set_battery(P(25, -1), 500, false)
			core.after(3, function()
				local ch, alive = redalert.charge_at(P(25, 25))
				log("DIAG big grid: charge " .. ch .. " alive " .. tostring(alive))
				timed("one network of ~2500 members", 5)
				-- 150 small independent networks (battery, 3 wires, lamp) spaced out
				for i = 0, 149 do
					local x, z = 60 + (i % 15) * 4, math.floor(i / 15) * 6
					core.set_node(P(x, z), { name = "redalert:battery_0" }); core.set_node(P(x + 1, z), { name = "redalert:wire" })
					core.set_node(P(x + 2, z), { name = "redalert:wire" }); core.set_node(P(x + 3, z), { name = "mcl_redstone_lamp:lamp_off" })
					redalert.set_battery(P(x, z), 500, false)
				end
				core.after(3, function()
					timed("plus 150 small networks", 5)
					log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
				end)
			end)
		end)
	end)
end)
