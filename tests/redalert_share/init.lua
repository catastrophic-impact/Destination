local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, 0))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		core.after(1, function()
			for x = -3, 6 do for y = 0, 3 do for z = -3, 4 do core.set_node(P(x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			for x = -2, 2 do core.set_node(P(x, 1, 0), { name = "mcl_minecarts:rail" }) end
			local station, batt, g1, g2 = P(0, 1, 0), P(0, 1, 1), P(-1, 1, 1), P(1, 1, 1)
			core.set_node(station, { name = "redalert:station_rail" }); core.set_node(batt, { name = "redalert:battery_0" })
			core.set_node(g1, { name = "redalert:grinder" }); core.set_node(g2, { name = "redalert:grinder" })
			local obj
			core.after(1, function() redalert.set_battery(batt, 1, false); obj = core.add_entity(station, "mcl_minecarts:redalert_forester_minecart") end)
			core.after(5, function()
				local e = obj:get_luaentity()
				for _, g in ipairs({ g1, g2 }) do core.get_meta(g):get_inventory():set_stack("src", 1, ItemStack("mcl_raw_ores:raw_iron 60")) end
				local function progress() return core.get_meta(g1):get_float("progress"), core.get_meta(g2):get_float("progress") end
				-- one network step with exactly `power` in the battery
				local function one(power)
					redalert.cart_give_battery(e, "copper", 0)
					redalert.set_battery(batt, power, false)
					local a, b = progress(); redalert.step(); local c, d = progress()
					return e._redalert_charge, (c ~= a and 1 or 0), (d ~= b and 1 or 0), core.get_meta(batt):get_int("charge")
				end
				for _, c in ipairs({ { 25, 20, "plenty spare: both grinders run, cart charges at 20", 2 }, { 11, 8, "10 spare: both grinders run, cart gets 8", 0 }, { 5, 2, "4 spare: both grinders run, cart gets 2", 0 }, { 4, 1, "3 spare: one each", 0 } }) do
					local cart, a, b, rest = one(c[1])
					check(c[3], cart == c[2] and a == 1 and b == 1 and rest == c[4], string.format("cart %d grinders %d %d left %d", cart, a, b, rest))
				end
				local sum, ga, gb, each = 0, 0, 0, true
				for _ = 1, 3 do local cart, a, b = one(2); sum = sum + cart; ga = ga + a; gb = gb + b; each = each and (cart + a + b == 1) end
				check("1 spare: they take turns", each and sum == 1 and ga == 1 and gb == 1, string.format("cart %d grinders %d %d", sum, ga, gb))
				log("SCENARIO_DONE"); core.request_shutdown()
			end)
		end)
	end)
end)
