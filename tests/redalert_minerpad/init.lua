local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
redalert.MINE_SLOW = 0.01
local STATION = true -- false = a Charging Pad instead of a Station Rail
local docks = 0
local dk = B.dock
B.dock = function(e, pad) docks = docks + 1; return dk(e, pad) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(vector.offset(base, 12, 8, -8))
		core.after(1, function()
			for x = -4, 60 do for z = -6, 6 do for y = -1, 5 do core.set_node(P(x, y, z), { name = "mcl_core:stone" }) end end end
			for x = -2, 5 do for z = -1, 1 do for y = 1, 2 do core.set_node(P(x, y, z), { name = "air" }) end end end
			for x = 0, 5 do core.set_node(P(x, 1, 0), { name = "mcl_minecarts:rail" }) end
			if STATION then
				core.set_node(P(2, 1, 0), { name = "redalert:station_rail" })
				core.set_node(P(2, 1, -1), { name = "redalert:battery_0" }); redalert.set_battery(P(2, 1, -1), 1000, false)
			else
				core.set_node(P(2, 1, -1), { name = "redalert:charge_pad" })
				core.set_node(P(3, 1, -1), { name = "redalert:battery_0" }); redalert.set_battery(P(3, 1, -1), 1000, false)
			end
			core.after(2, function()
				local o = core.add_entity(P(3, 1, 0), "mcl_minecarts:redalert_bot_minecart"); local e = o:get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_opts = { owner = "tester" }; e._redalert_found = true
				redalert.cart_give_battery(e, "copper", 200); redalert.cart_give_tool(e, "tool", "mcl_tools:pick_iron")
				core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id }):add_item("track", "mcl_minecarts:rail 40")
				redalert.cart_set_charge(e, 24)
				mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
				local zero_laid, docked_after_zero, max_x = nil, false, 0
				for i = 1, 70 do core.after(i, function()
					local m = e._ra_mine
					local x = o:get_pos().x - base.x
					max_x = math.max(max_x, x)
					if e._redalert_charge == 0 and not zero_laid and m then zero_laid = #m.laid end
					if zero_laid and (e._ra_dock or redalert.station_holds(e)) then docked_after_zero = true end
					if i % 5 == 0 then log(string.format("DIAG t=%d x=%.1f charge %d state %s laid %d dock %s job %s status %s", i, x, e._redalert_charge, m and m.state or "-", m and #m.laid or -1, tostring(e._ra_dock ~= nil), tostring(e._redalert_job ~= nil), (B.status(e):gsub("\27.-\27E", "")))) end
				end) end
				core.after(71, function()
					local m = e._ra_mine
					check("it ran out of power in the tunnel (mission kept, not finished)", zero_laid ~= nil and zero_laid >= 1, tostring(zero_laid))
					check("it stopped at the charger and charged", docked_after_zero, tostring(docked_after_zero))
					check("charged, it dug on from its front", m and #m.laid > (zero_laid or 99) + 1 and m.state ~= "idle", m and (#m.laid .. " laid, was " .. tostring(zero_laid)))
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
