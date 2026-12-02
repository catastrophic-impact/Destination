local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 10 do for y = 0, 12 do for z = -3, 10 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z) return vector.offset(base, x, 1, z) end
			core.set_node(P(1, 0), { name = "redalert:battery_0" })
			core.set_node(P(0, 0), { name = "redalert:solar" })
			core.set_timeofday(0.0) -- midnight
			core.after(14, function()
				local night = redalert.charge_at(P(1, 0))
				log("DIAG night: light " .. tostring(core.get_natural_light(P(0, 1))) .. " charge " .. night)
				check("no charge at night", night == 0)
				core.set_timeofday(0.5)
				core.after(14, function()
					local day = redalert.charge_at(P(1, 0))
					log("DIAG day: light " .. tostring(core.get_natural_light(P(0, 1))) .. " charge " .. day)
					check("solar charges in daylight (~1 per 5 s)", day >= 1 and day <= 4)
					log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
				end)
			end)
		end)
	end)
end)
