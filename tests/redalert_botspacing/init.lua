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
				local a, b = bot(18, 0, 600), bot(8, 0, 600) -- b follows a to the Charging Rail
				local c, d = bot(5, 8, 3000), bot(45, 8, 600) -- head on, no charger on this line
				redalert.cart_set_charge(c, c._redalert_cap)
				core.after(1, function()
					redalert.bots.set_speed(c, vector.new(1, 0, 0), 3); redalert.bots.set_speed(d, vector.new(-1, 0, 0), 3)
				end)
				local t, min_follow, min_head, b_held_wait, a_held = 0, 99, 99, nil, false
				local lastd, lasth = "x", nil
				local function fast()
					local d, h = tostring(a._redalert_dir), redalert.station_holds(a)
					if d ~= lastd or h ~= lasth then log(("TL %.2f dir %s held %s vel %.2f x %.2f"):format(t, d, tostring(h), vector.length(a.object:get_velocity()), a.object:get_pos().x - base.x)); lastd, lasth = d, h end
					if t < 12 then core.after(0.02, fast) end
				end
				fast()
				local function tick()
					t = t + 0.1
					local pa, pb, pc, pd = a.object:get_pos(), b.object:get_pos(), c.object:get_pos(), d.object:get_pos()
					min_follow = math.min(min_follow, math.abs(pa.x - pb.x))
					min_head = math.min(min_head, math.abs(pc.x - pd.x))
					if redalert.station_holds(a) then a_held = true end
					if a_held and not b_held_wait and redalert.station_holds(a) and not redalert.station_holds(b) and math.abs(pb.x - pa.x) < 4 then b_held_wait = pa.x - pb.x end
					if t < 12 and t % 0.5 < 0.05 or t % 3 < 0.05 then local ch, al = redalert.charge_at(P(25, 0)); log(("NET %s %s b settled %s bx %.2f ax %.2f"):format(tostring(ch), tostring(al), tostring(redalert.station_settled(b)), b.object:get_pos().x - base.x, a.object:get_pos().x - base.x)); log(("DIAG t=%d a held %s settled %s vel %.2f dir %s cap %s | b held %s punched %s ra_yield %s charge %d"):format(t, tostring(redalert.station_holds(a)), tostring(redalert.station_settled(a)), vector.length(a.object:get_velocity()), tostring(a._redalert_dir), tostring(a._redalert_cap), tostring(redalert.station_holds(b)), tostring(a._punched), tostring(a._ra_yield), a._redalert_charge)) end
					if t % 10 < 0.05 then log(("t=%d a=%.1f b=%.1f c=%.1f d=%.1f charge a %d b %d"):format(t, pa.x - base.x, pb.x - base.x, pc.x - base.x, pd.x - base.x, a._redalert_charge, b._redalert_charge)) end
					if t < 70 then core.after(0.1, tick) else
						check("follower never closer than 1.9 to the bot ahead", min_follow >= 1.9, string.format("%.2f", min_follow))
						check("follower waited behind the charging bot", b_held_wait ~= nil and b_held_wait >= 1.9, tostring(b_held_wait))
						check("head-on bots never closer than 1.9", min_head >= 1.9, string.format("%.2f", min_head))
						check("the follower charged in turn", b._redalert_charge > 700, tostring(b._redalert_charge))
						log("SCENARIO_DONE"); core.request_shutdown()
					end
				end
				tick()
			end)
		end)
	end)
end)
