local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 6, -4))
		local function P(x, z, y) return vector.offset(base, x, y or 1, z) end
		local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
		local RB, W, L = "mcl_redstone_torch:redstoneblock", "mcl_redstone:wire_0f", "mcl_redstone_lamp:lamp_off"
		local LON, LOFF = "mcl_lever:lever_on", "mcl_lever:lever_off"
		core.after(1, function()
			for x = -3, 24 do for z = -3, 36 do N(P(x, z, 0), "mcl_core:stone"); for y = 1, 4 do N(P(x, z, y), "air") end end end
			local function door(x, z) N(P(x, z), "mcl_doors:iron_door_b_1"); N(P(x, z, 2), "mcl_doors:iron_door_t_1") end
			local function open(x, z) return mcl_doors.is_open(P(x, z)) end
			local function name(x, z) return core.get_node(P(x, z)).name end
			-- A lamp beside a lever, no network
			N(P(1, 0), L); N(P(0, 0), LOFF, 1)
			-- B double door, one lever between them
			door(0, 5); door(2, 5); N(P(1, 5), LOFF, 1)
			-- C redstone block beside a door, no network
			door(1, 10)
			-- D lever at the end of 4 redstone wires, door at the other end
			for x = 1, 4 do N(P(x, 15), W) end
			door(5, 15); N(P(0, 15), LOFF, 1)
			-- E door held by a redstone block on a battery net
			door(1, 20); N(P(2, 20), "redalert:battery_0"); redalert.set_battery(P(2, 20), 100, false)
			-- F lamp held by a redstone block on a battery net
			N(P(1, 25), L); N(P(2, 25), "redalert:battery_0"); redalert.set_battery(P(2, 25), 100, false)
			-- G piston with a lever beside it
			N(P(1, 30), "mcl_pistons:piston_off", 0); N(P(0, 30), LOFF, 1)
			core.after(2, function()
				N(P(0, 0), LON, 1); N(P(1, 5), LON, 1); N(P(0, 15), LON, 1); N(P(0, 30), LON, 1)
				N(P(0, 10), RB); N(P(0, 20), RB); N(P(0, 25), RB)
				local piston_on
				core.after(0.8, function()
					check("A a lever lights a lamp without a network", name(1, 0) == "mcl_redstone_lamp:lamp_on", name(1, 0))
					check("B one lever opens a double door", open(0, 5) and open(2, 5), tostring(open(0, 5)) .. " " .. tostring(open(2, 5)))
					check("C a redstone block gives no power", not open(1, 10))
					check("D hand power travels along redstone wire", open(5, 15))
					piston_on = name(1, 30)
					check("G a lever extends a piston", piston_on ~= "mcl_pistons:piston_off", piston_on)
				end)
				core.after(12, function()
					check("A the lamp goes dark when the hand power is used up", name(1, 0) == L, name(1, 0))
					check("B the doors stay open without further power", open(0, 5) and open(2, 5))
					check("G the piston stays extended", name(1, 30) == piston_on, name(1, 30))
					local door_left, lamp_left = core.get_meta(P(2, 20)):get_int("charge"), core.get_meta(P(2, 25)):get_int("charge")
					check("E a held door pays 1 once", open(1, 20) and door_left == 99, "charge " .. door_left)
					check("F a held lamp pays every second", name(1, 25) == "mcl_redstone_lamp:lamp_on" and lamp_left <= 91 and lamp_left >= 84, "charge " .. lamp_left)
					N(P(1, 5), LOFF, 1); N(P(0, 30), LOFF, 1); N(P(0, 20), "air"); mcl_redstone.swap_node(P(0, 20), { name = "air" })
					core.set_node(P(0, 30), { name = LOFF, param2 = 1 })
					core.after(3, function()
						check("B switching off closes both doors for free", not open(0, 5) and not open(2, 5))
						check("G the piston retracts for free", name(1, 30) == "mcl_pistons:piston_off", name(1, 30))
						check("E the door closes when the signal goes", not open(1, 20))
						log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
					end)
				end)
			end)
		end)
	end)
end)
