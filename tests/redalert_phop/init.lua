local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function count(inv, item) local n = 0 for i = 1, inv:get_size("main") do local s = inv:get_stack("main", i); if item == nil or s:get_name() == item then n = n + s:get_count() end end return n end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 8 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, y, z) return vector.offset(base, x, y, z) end
			local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
			local function chest(p, n) N(p, "mcl_chests:chest_small"); if n then core.get_meta(p):get_inventory():set_stack("main", 1, ItemStack("mcl_core:cobble " .. n)) end end
			local east = core.dir_to_facedir(vector.new(1, 0, 0))
			-- 1: line east: chest A (front/behind) -> hopper -> chest B (back); battery beside
			chest(P(0, 1, 0), 10); N(P(1, 1, 0), "redalert:power_hopper", east); chest(P(2, 1, 0)); N(P(1, 1, 1), "redalert:battery_0")
			-- 2: pull from above: chest above the hopper, target east
			chest(P(5, 2, 0), 10); N(P(5, 1, 0), "redalert:power_hopper", east); chest(P(6, 1, 0)); N(P(5, 1, 1), "redalert:battery_0")
			-- 3: no power
			chest(P(10, 1, 0), 10); N(P(11, 1, 0), "redalert:power_hopper", east); chest(P(12, 1, 0))
			-- 4: facing west (screwdriver-like rotation): source on the east, target on the west
			local west = core.dir_to_facedir(vector.new(-1, 0, 0))
			chest(P(17, 1, 4), 10); N(P(16, 1, 4), "redalert:power_hopper", west); chest(P(15, 1, 4)); N(P(16, 1, 5), "redalert:battery_0")
			log("DIAG facedir east=" .. east .. " west=" .. west .. " dir(east)=" .. core.pos_to_string(core.facedir_to_dir(east)))
			core.after(1, function()
				for _, b in ipairs({ P(1, 1, 1), P(5, 1, 1), P(16, 1, 5) }) do redalert.set_battery(b, 500, false) end
				core.after(12, function()
					local function n(p) return count(core.get_meta(p):get_inventory()) end
					log(string.format("DIAG after 12 s: A=%d B=%d | above=%d target=%d | unpowered src=%d dst=%d | west src=%d dst=%d | batteries %d %d %d",
						n(P(0, 1, 0)), n(P(2, 1, 0)), n(P(5, 2, 0)), n(P(6, 1, 0)), n(P(10, 1, 0)), n(P(12, 1, 0)), n(P(17, 1, 4)), n(P(15, 1, 4)),
						core.get_meta(P(1, 1, 1)):get_int("charge"), core.get_meta(P(5, 1, 1)):get_int("charge"), core.get_meta(P(16, 1, 5)):get_int("charge")))
					check("pulls from the chest in front, pushes out of the back (10 items)", n(P(2, 1, 0)) == 10 and n(P(0, 1, 0)) == 0)
					check("pulls from a chest above (10 items)", n(P(6, 1, 0)) == 10 and n(P(5, 2, 0)) == 0)
					check("no power, nothing moves", n(P(12, 1, 0)) == 0 and n(P(10, 1, 0)) == 10)
					check("facing west moves items west", n(P(15, 1, 4)) == 10)
					local c = core.get_meta(P(1, 1, 1)):get_int("charge")
					check("moving items costs a little power", c < 500 and c >= 480, "charge " .. c)
					log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
				end)
			end)
		end)
	end)
end)
