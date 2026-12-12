-- Probe: speed of a bot (blocks/s from position deltas every 0.1 s) before, on and after a Charging Rail; also a full bot as baseline
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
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
				local watch = false
				local osv = mcl_minecarts.set_velocity
				mcl_minecarts.set_velocity = function(self, obj, dir, f) if watch then log("set_velocity f=" .. tostring(f) .. " " .. debug.traceback("", 2):gsub("\n", " | ")) end return osv(self, obj, dir, f) end
				local oso = e.object
				local last, peak = e.object:get_pos().x, {}
				local t = 0
				local function tick()
					t = t + 0.1
					local o = e.object; local p = o:get_pos()
					if not p then return end
					local sp = (p.x - last) / 0.1; last = p.x
					local zone = p.x - base.x < 24 and "before" or (p.x - base.x < 26 and "rail") or "after"
					peak[zone] = math.max(peak[zone] or 0, math.abs(sp))
					watch = false
					if t % 2 < 0.05 then local a = o:get_acceleration(); log(("t=%.1f x=%.2f speed=%.2f vel=%.2f acc=%.2f held=%s node=%s dir=%s"):format(t, p.x - base.x, sp, o:get_velocity().x, a and a.x or 0, tostring(redalert.station_holds(e)), core.get_node(vector.round(p)).name, tostring(e._redalert_dir))) end
					if t < 40 then core.after(0.1, tick) else
						log(("PEAK before %.2f rail %.2f after %.2f"):format(peak.before or 0, peak.rail or 0, peak.after or 0)); log("SCENARIO_DONE"); core.request_shutdown()
					end
				end
				tick()
			end)
		end)
	end)
end)
