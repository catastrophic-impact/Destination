local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 30 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z) return vector.offset(base, x, 1, z) end
			local RB, W, L = "mcl_redstone_torch:redstoneblock", "mcl_redstone:wire_0f", "mcl_redstone_lamp:lamp_off"
			-- A (z=0): lever touching a lamp, no power anywhere: free
			core.set_node(P(0, 0), { name = "mcl_lever:lever_on", param2 = 1 }); core.set_node(P(1, 0), { name = L })
			-- B (z=4): block - wire - wire - lamp, no battery: paid, dead
			core.set_node(P(0, 4), { name = RB }); core.set_node(P(1, 4), { name = W }); core.set_node(P(2, 4), { name = W }); core.set_node(P(3, 4), { name = L })
			-- C (z=8): same plus a charged battery and a power wire touching the lamp: on
			core.set_node(P(0, 8), { name = RB }); core.set_node(P(1, 8), { name = W }); core.set_node(P(2, 8), { name = W }); core.set_node(P(3, 8), { name = L })
			core.set_node(P(3, 9), { name = "redalert:wire", param2 = 1 }); core.set_node(P(2, 9), { name = "redalert:battery_0" })
			redalert.set_battery(P(2, 9), 100, false)
			-- D (z=12): same, but the battery only touches the lamp through a stone block: no conduction through plain blocks, dead
			core.set_node(P(0, 12), { name = RB }); core.set_node(P(1, 12), { name = W }); core.set_node(P(2, 12), { name = W }); core.set_node(P(3, 12), { name = L })
			core.set_node(P(3, 13), { name = "mcl_core:stone" }); core.set_node(P(3, 14), { name = "redalert:battery_0" })
			redalert.set_battery(P(3, 14), 100, false)
			-- E (z=16): block - wire - wire - lamp with a charged battery touching a REDSTONE wire only: dead (redstone wire never conducts power)
			core.set_node(P(0, 16), { name = RB }); core.set_node(P(1, 16), { name = W }); core.set_node(P(2, 16), { name = W }); core.set_node(P(3, 16), { name = L })
			core.set_node(P(2, 17), { name = "redalert:battery_0" }); redalert.set_battery(P(2, 17), 100, false)
			core.after(4, function()
				local function on(p) return core.get_node(p).name == "mcl_redstone_lamp:lamp_on" end
				check("A a lever beside a lamp gives only a short light without a network", not on(P(1, 0)))
				check("B signal through redstone wire without power: dead", not on(P(3, 4)))
				check("C signal through wire + power wire + charged battery: lit", on(P(3, 8)))
				check("D a plain block does not conduct power: dead", not on(P(3, 12)))
				check("E a battery touching only redstone wire does not power: dead", not on(P(3, 16)))
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
