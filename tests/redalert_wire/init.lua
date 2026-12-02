local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, -3))
		core.after(1, function()
			for x = -3, 14 do for y = 0, 6 do for z = -3, 12 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
			local W = "redalert:wire"
			-- row A (z=0): battery, 4 wires, grinder with one ore
			N(P(0, 1, 0), "redalert:battery_0")
			for x = 1, 4 do N(P(x, 1, 0), W) end
			N(P(5, 1, 0), "redalert:grinder"); core.get_meta(P(5, 1, 0)):get_inventory():set_stack("src", 1, ItemStack("mcl_core:stone_with_iron 1"))
			-- row B (z=4): battery, wires at y=1, a step, wires at y=2 (climbing)
			N(P(0, 1, 4), "redalert:battery_0"); N(P(1, 1, 4), W); N(P(2, 1, 4), W); N(P(3, 1, 4), "mcl_core:stone"); N(P(3, 2, 4), W); N(P(4, 2, 4), W)
			-- row C (z=8): a power wire next to a redstone wire, no battery
			N(P(0, 1, 8), W); N(P(1, 1, 8), "mcl_redstone:redstone")
			core.after(1, function()
				local function nm(p) return core.get_node(p).name end
				local function f(p) return redalert_wire_flags[nm(p)] end
				log(string.format("DIAG shapes: A1=%s A2=%s A4=%s B2=%s B3(up)=%s C0=%s", nm(P(1, 1, 0)), nm(P(2, 1, 0)), nm(P(4, 1, 0)), nm(P(2, 1, 4)), nm(P(3, 2, 4)), nm(P(0, 1, 8))))
				check("a wire in the middle of a line connects left and right (0xa)", f(P(2, 1, 0)) == 0xa)
				check("the wire end touching the battery and the end touching the grinder show a connection", f(P(1, 1, 0)) and bit.band(f(P(1, 1, 0)), 0xa) == 0xa and f(P(4, 1, 0)) and bit.band(f(P(4, 1, 0)), 0xa) == 0xa)
				check("a wire climbs a step (up bit toward +x)", f(P(2, 1, 4)) and bit.band(f(P(2, 1, 4)), 0x88) == 0x88, tostring(f(P(2, 1, 4))))
				check("a power wire does not connect to a redstone wire", f(P(0, 1, 8)) == 0, tostring(f(P(0, 1, 8))))
				check("dead network: wires dim (param2 0)", core.get_node(P(2, 1, 0)).param2 == 0)
				redalert.set_battery(P(0, 1, 0), 500, false); redalert.set_battery(P(0, 1, 4), 500, false)
				core.after(3, function()
					check("alive network: wires bright (param2 1), also the climbed ones", core.get_node(P(2, 1, 0)).param2 == 1 and core.get_node(P(4, 2, 4)).param2 == 1, core.get_node(P(2, 1, 0)).param2 .. "/" .. core.get_node(P(4, 2, 4)).param2)
					check("the unpowered wire next to redstone stays dim", core.get_node(P(0, 1, 8)).param2 == 0)
					local d = core.get_meta(P(5, 1, 0)):get_inventory()
					core.after(6, function()
						check("power travelled along the wire: the grinder ground its ore", d:get_stack("dst", 1):get_count() == 2, d:get_stack("dst", 1):to_string())
						-- place two wires next to each other, then dig one: the other goes back to a dot
						N(P(8, 1, 10), W); N(P(9, 1, 10), W)
						check("two neighbouring wires connect", f(P(8, 1, 10)) == 0xa and f(P(9, 1, 10)) == 0xa)
						core.dig_node(P(9, 1, 10))
						check("after digging the neighbour the wire is a dot again", f(P(8, 1, 10)) == 0, tostring(f(P(8, 1, 10))))
						check("digging a wire drops a power wire", core.get_node_drops("redalert:wire_0a", "")[1] == "redalert:wire")
						log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
					end)
				end)
			end)
		end)
	end)
end)
