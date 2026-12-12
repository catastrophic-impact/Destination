local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, z) return vector.offset(base, x, 1, z) end
		player:set_pos(vector.offset(base, 15, 8, -8))
		core.after(1, function()
			for x = -3, 60 do for z = -8, 20 do core.set_node(vector.offset(base, x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(vector.offset(base, x, y, z), { name = "air" }) end end end
			for x = 0, 50 do core.set_node(P(x, 0), { name = "mcl_minecarts:rail" }) end
			core.set_node(P(25, 0), { name = "redalert:charge_rail" })
			core.set_node(P(25, -1), { name = "redalert:battery_0" }); redalert.set_battery(P(25, -1), 3000, false)
			core.after(2, function()
				local e = core.add_entity(P(18, 0), "mcl_minecarts:redalert_bot_minecart"):get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_opts = { owner = "tester" }
				redalert.cart_give_battery(e, "diamond"); redalert.cart_set_charge(e, 600)
				local t, hold_t, charge_t, speed_at_charge, drew_early = 0, nil, nil, nil, false
				local start = 600
				local function tick()
					t = t + 0.05
					local h = redalert.station_holds(e)
					if h and not hold_t then hold_t = t end
					if h and not charge_t and e._redalert_charge > start then charge_t = t; speed_at_charge = vector.length(e.object:get_velocity()) end
					if not h and hold_t and not charge_t then drew_early = drew_early end
					if t < 12 then core.after(0.05, tick) else
						check("the bot was held", hold_t ~= nil, tostring(hold_t))
						check("charging started", charge_t ~= nil, tostring(charge_t))
						check("charging starts >= 0.45 s after it stopped", hold_t and charge_t and charge_t - hold_t >= 0.45, string.format("%.2f s", (charge_t or 0) - (hold_t or 0)))
						check("it stood still when charging started", speed_at_charge and speed_at_charge < 0.05, tostring(speed_at_charge))
						log("SCENARIO_DONE"); core.request_shutdown()
					end
				end
				tick()
			end)
		end)
	end)
end)
