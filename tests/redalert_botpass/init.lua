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
			for x = 0, 50 do core.set_node(P(x, 0), { name = "mcl_minecarts:rail" }); core.set_node(P(x, 8), { name = "mcl_minecarts:rail" }) end
			core.set_node(P(25, 0), { name = "redalert:charge_rail" })
			core.set_node(P(25, -1), { name = "redalert:battery_0" }); redalert.set_battery(P(25, -1), 3000, false)
			core.after(2, function()
				local function bot(x, z, charge)
					local e = core.add_entity(P(x, z), "mcl_minecarts:redalert_bot_minecart"):get_luaentity()
					e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
					e._redalert_opts = { owner = "tester" }
					redalert.cart_give_battery(e, "diamond"); redalert.cart_set_charge(e, charge)
					return e
				end
				local a, b = bot(18, 0, 600), bot(8, 0, 600) -- b follows a to the Charging Rail while a holds it
				-- the busy-cell rule on its own: two bots in one cell, one of them working
				local c, d = bot(5, 8, 600), bot(5, 8, 600)
				local cell = P(5, 8)
				local idle = not redalert.bots.cell_busy(d, cell)
				c._redalert_job = {}
				local busy = redalert.bots.cell_busy(d, cell)
				c._redalert_job = nil
				check("a bot with no job does not take the cell", idle)
				check("a working bot takes its cell", busy)
				local t, passed, held_seen, wants_busy = 0, false, false, nil
				local function tick()
					t = t + 0.1
					local pa, pb = a.object:get_pos(), b.object:get_pos()
					if redalert.station_holds(a) then
						held_seen = true
						if wants_busy == nil and math.abs(pb.x - P(25, 0).x) < 6 then wants_busy = redalert.stop_wants(P(25, 0), b) end
						if pb.x - base.x > 27 and not redalert.station_holds(b) then passed = true end
					end
					if t % 10 < 0.05 then log(("t=%d a=%.1f b=%.1f held a %s b %s charge a %d b %d"):format(t, pa.x - base.x, pb.x - base.x, tostring(redalert.station_holds(a)), tostring(redalert.station_holds(b)), a._redalert_charge, b._redalert_charge)) end
					if t < 60 then core.after(0.1, tick) else
						check("a was held on the Charging Rail", held_seen)
						check("the rail does not want a second bot while it holds one", wants_busy == false, tostring(wants_busy))
						check("b rolled past the busy Charging Rail", passed)
						check("b was charged later", b._redalert_charge > 700, tostring(b._redalert_charge))
						log("SCENARIO_DONE"); core.request_shutdown()
					end
				end
				tick()
			end)
		end)
	end)
end)
