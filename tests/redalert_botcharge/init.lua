local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, z) return vector.offset(base, x, 1, z) end
		player:set_pos(vector.offset(base, 15, 8, -8))
		core.after(1, function()
			for x = -3, 40 do for z = -8, 20 do core.set_node(vector.offset(base, x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(vector.offset(base, x, y, z), { name = "air" }) end end end
			for x = 0, 14 do core.set_node(P(x, 0), { name = "mcl_minecarts:rail" }) end
			core.set_node(P(7, 0), { name = "redalert:charge_rail" })
			core.set_node(P(7, -1), { name = "redalert:battery_0" }); redalert.set_battery(P(7, -1), 3000, false)
			core.after(2, function()
				check("the Charging Rail counts as a charger", redalert.bots.charger_at(P(7, 0)) == true)
				local e = core.add_entity(P(12, 0), "mcl_minecarts:redalert_bot_minecart"):get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_opts = { owner = "tester" }
				redalert.cart_give_battery(e, "diamond"); redalert.cart_set_charge(e, 600)
				local holds, was, seen_hold, best_rate, last, top = 0, false, nil, 0, 600, 0
				for i = 1, 25 do core.after(i, function()
					local h = redalert.station_holds(e)
					if h and not was then holds = holds + 1; seen_hold = seen_hold or i end
					was = h
					if h then best_rate = math.max(best_rate, e._redalert_charge - last) end
					last = e._redalert_charge; top = math.max(top, last)
					log(("t=%d x=%.1f held=%s charge=%d holds=%d"):format(i, e.object:get_pos().x - base.x, tostring(h), e._redalert_charge, holds))
				end) end
				core.after(26, function()
					check("the bot rolled onto the rail and was held", seen_hold ~= nil, tostring(seen_hold))
					check("it charges at about 40 a second (twice a Station Rail)", best_rate >= 35, tostring(best_rate))
					check("it charged to full", top >= e._redalert_cap - 1, top .. " of " .. e._redalert_cap)
					check("then it rolled on (not held)", not redalert.station_holds(e))
					redalert.cart_set_charge(e, e._redalert_cap)
				end)
				core.after(60, function()
					check("full, it rolls over the rail without stopping again", holds == 1, tostring(holds))
					redalert.set_battery(P(7, -1), 0, false)
					redalert.cart_set_charge(e, 600)
					core.after(45, function()
						check("an unpowered rail is passed, not used", holds == 1, tostring(holds))
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
				core.after(46, function() end)
				-- keep counting holds after the first check
				for i = 26, 110 do core.after(i, function()
					local h = redalert.station_holds(e)
					if h and not was then holds = holds + 1 end
					was = h
				end) end
			end)
		end)
	end)
end)
