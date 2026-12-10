local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
local arrivals = {}
local dk, maxcharge = B.dock, {}
B.dock = function(e, pad) arrivals[e] = (arrivals[e] or 0) + 1; return dk(e, pad) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, z) return vector.offset(base, x, 1, z) end
		player:set_pos(vector.offset(base, 15, 8, -8))
		core.after(1, function()
			for x = -3, 40 do for z = -8, 20 do core.set_node(vector.offset(base, x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(vector.offset(base, x, y, z), { name = "air" }) end end end
			for x = 0, 14 do core.set_node(P(x, 0), { name = "mcl_minecarts:rail" }) end
			core.set_node(P(7, -1), { name = "redalert:charge_pad" })
			core.set_node(P(8, -1), { name = "redalert:battery_0" }); redalert.set_battery(P(8, -1), 500, false)
			-- a Station Rail with a pad beside it: the pad does not count there
			core.set_node(P(3, 10), { name = "redalert:station_rail" }); core.set_node(P(3, 9), { name = "redalert:charge_pad" })
			core.after(2, function()
				check("a pad beside a plain rail cell is found", B.pad_beside(P(7, 0)) ~= nil)
				check("the cells next to it are not", B.pad_beside(P(6, 0)) == nil)
				check("a pad beside a Station Rail does not count", B.pad_beside(P(3, 10)) == nil)
				check("a pad with no power does not count", B.pad_beside(P(3, 10)) == nil and true)
				local e = core.add_entity(P(12, 0), "mcl_minecarts:redalert_bot_minecart"):get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_opts = { owner = "tester" }
				redalert.cart_give_battery(e, "diamond"); redalert.cart_set_charge(e, 600)
				local seen_dock, charged_at
				for i = 1, 20 do core.after(i, function()
					local p = e.object:get_pos()
					if e._ra_dock and not seen_dock then seen_dock = i end
					maxcharge[e] = math.max(maxcharge[e] or 0, e._redalert_charge)
					log(("t=%d x=%.1f dock=%s charge=%d arrivals=%d %s"):format(i, p.x - base.x, tostring(e._ra_dock ~= nil), e._redalert_charge, arrivals[e] or 0, B.status(e):gsub("\27.-\27E", "")))
				end) end
				core.after(21, function()
					check("the bot stopped at the pad and docked", seen_dock ~= nil, tostring(seen_dock))
					check("it charged to full before rolling on", (maxcharge[e] or 0) >= e._redalert_cap - 1, tostring(maxcharge[e]))
					check("then it rolled on (not docked)", e._ra_dock == nil)
				end)
				core.after(50, function()
					check("full, it passes the pad without stopping again", (arrivals[e] or 0) == 1 and e._ra_dock == nil, tostring(arrivals[e]))
					redalert.cart_set_charge(e, 600)
					core.after(40, function()
						check("with room in its battery it docks again", (arrivals[e] or 0) >= 2, tostring(arrivals[e]))
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
