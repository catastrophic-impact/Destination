local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 6, -4))
		local function P(x, z, y) return vector.offset(base, x, y or 1, z) end
		local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 or 0 }) end
		core.after(1, function()
			for x = -3, 10 do for z = -3, 12 do N(P(x, z, 0), "mcl_core:stone"); for y = 1, 4 do N(P(x, z, y), "air") end end end
			local rp = core.dir_to_fourdir(vector.new(1, 0, 0))
			local function rig(z)
				N(P(0, z), "mcl_barrels:barrel_closed"); N(P(1, z), "mcl_comparators:comparator_off_comp", rp); N(P(2, z), "mcl_redstone:wire_0f")
				N(P(3, z), "mcl_doors:iron_door_b_1"); N(P(3, z, 2), "mcl_doors:iron_door_t_1")
			end
			rig(0); rig(6); N(P(4, 6), "redalert:battery_0"); redalert.set_battery(P(4, 6), 100, false)
			core.after(2, function()
				for _, z in ipairs({ 0, 6 }) do
					local inv = core.get_meta(P(0, z)):get_inventory(); inv:set_size("main", 27)
					for i = 1, 27 do inv:set_stack("main", i, "mcl_core:cobble 64") end
					mcl_redstone.update_comparators(P(0, z))
				end
				core.after(5, function()
					log("DIAG " .. core.get_node(P(1, 6)).name .. " wire " .. core.get_node(P(2, 6)).name .. " charge " .. core.get_meta(P(4, 6)):get_int("charge"))
					check("without power a comparator does not open the door", not mcl_doors.is_open(P(3, 0)))
					check("on a battery the comparator opens the door", mcl_doors.is_open(P(3, 6)))
					check("and it costs 1 once", core.get_meta(P(4, 6)):get_int("charge") == 99, core.get_meta(P(4, 6)):get_int("charge"))
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
