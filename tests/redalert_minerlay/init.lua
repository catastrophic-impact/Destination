local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_bot_minecart"
redalert.MINE_SLOW = 0.5
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 8, 8, -6))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		core.after(1, function()
			for x = -4, 30 do for z = -6, 6 do for y = -1, 6 do N(P(x, y, z), "mcl_core:stone") end end end
			for x = -2, 3 do N(P(x, 1, 0), "air"); N(P(x, 2, 0), "air") end
			for x = 0, 3 do N(P(x, 1, 0), "mcl_minecarts:rail") end
			core.after(2, function()
				local o = core.add_entity(P(3, 1, 0), ENT); local e = o:get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_found = true; redalert.cart_give_battery(e, "copper", 200); redalert.cart_give_tool(e, "tool", "mcl_tools:pick_iron")
				core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id }):add_item("track", "mcl_minecarts:rail 8")
				mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
				local t0, lastrail, lastx, maxjump, laidat, movedat = core.get_us_time(), {}, 3, 0, {}, {}
				local function tick()
					local t = (core.get_us_time() - t0) / 1e6
					local x = o:get_pos().x - base.x
					local j = e._redalert_job
					local ev = {}
					for rx = 4, 9 do if not lastrail[rx] and core.get_node(P(rx, 1, 0)).name == "mcl_minecarts:rail" then lastrail[rx] = true; laidat[rx] = t; ev[#ev + 1] = "RAIL@" .. rx end end
					if x - lastx > maxjump then maxjump = x - lastx end
					if x > lastx + 0.01 then local cell = math.floor(lastx) + 1; if not movedat[cell] then movedat[cell] = t end end
					lastx = x
					log(string.format("TL t=%.2f x=%.2f job=%s %s", t, x, j and (j.dig and "dig" or j.moving and "moving" or "wait") or "-", table.concat(ev, " ")))
					if t < 24 then core.after(0.1, tick) else
						local pause = (movedat[5] or 0) - (laidat[5] or 0)
						log(string.format("DIAG rail 5 laid %.2f, first moved %.2f, pause %.2f, biggest step in 0.1 s %.2f", laidat[5] or -1, movedat[5] or -1, pause, maxjump))
						check("it waits at least 0.5 s after laying before it rolls on", laidat[5] and movedat[5] and pause >= 0.5, string.format("%.2f", pause))
						check("it never jumps more than 0.3 blocks in 0.1 s (no snap or teleport)", maxjump <= 0.3, string.format("%.2f", maxjump))
						log("SCENARIO_DONE"); core.request_shutdown() end
				end
				tick()
			end)
		end)
	end)
end)
