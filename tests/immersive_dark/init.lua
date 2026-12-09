local function log(s) core.log("action", "[IMMD_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(p)
	if p:get_player_name() ~= "tester" then return end
	core.after(10, function()
		local c = p:get_lighting().static.light_curve
		check("curve has 16 entries, 0 .. 255", c and #c == 16 and c[1] == 0 and c[16] == 255, c and table.concat(c, ",") or "nil")
		local mono = true; for i = 2, 16 do if c[i] < c[i - 1] then mono = false end end
		check("curve is monotonic", mono)
		local d = immersive_survival.light_curve()
		check("weak levels are dark (1-3 <= 6, 4 <= 16), level 7+ default", c[2] <= 2 and c[4] <= 6 and c[5] <= 16 and c[8] >= 90, table.concat(c, ","))
		check("torch level 14 not dimmed (>= 230)", c[15] >= 230, tostring(c[15]))
		core.set_timeofday(0.0)
		core.after(2, function()
			check("midnight: near black (ratio 0.02)", p:get_day_night_ratio() ~= nil and math.abs(p:get_day_night_ratio() - 0.02) < 0.005, tostring(p:get_day_night_ratio()))
			p:override_day_night_ratio(nil)
			check("midnight: a plain 'natural' request is lowered too", p:get_day_night_ratio() ~= nil and math.abs(p:get_day_night_ratio() - 0.02) < 0.005, tostring(p:get_day_night_ratio()))
			p:override_day_night_ratio(0.2) -- what rain asks for at night
			check("midnight: a rainy night is not brighter", math.abs(p:get_day_night_ratio() - 0.02) < 0.005, tostring(p:get_day_night_ratio()))
			p:override_day_night_ratio(0) -- darkness effect
			check("explicit 0 (darkness effect) passes through", p:get_day_night_ratio() == 0, tostring(p:get_day_night_ratio()))
			core.after(2, function()
				-- (Mineclonia itself re-asks for its own ratio every sky update, so an explicit value only lasts until then: not asserted)
				p:override_day_night_ratio(1) -- thunder
				check("explicit 1 passes through", p:get_day_night_ratio() == 1)
				p:override_day_night_ratio(nil)
				core.set_timeofday(0.5)
				core.after(2, function()
					check("noon: natural (no override)", p:get_day_night_ratio() == nil, tostring(p:get_day_night_ratio()))
					core.set_timeofday(0.0)
					core.after(2, function()
						check("back to midnight: lowered again by the refresh", p:get_day_night_ratio() ~= nil and math.abs(p:get_day_night_ratio() - 0.02) < 0.005, tostring(p:get_day_night_ratio()))
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
