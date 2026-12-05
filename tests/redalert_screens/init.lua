-- joined monitor screens (at most 2x2): shape, power, live picture
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
local function dots(tex) return tonumber((tostring(tex):match("^%[livecam:[^:]*:[^:]*:[^:]*:[^:]*:(%d+):"))) or 0 end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(1, 3, -4))
		local function clear() for x = -6, 14 do for y = 0, 8 do for z = -8, 18 do N(P(x, y, z), y == 0 and "mcl_core:stone" or "air") end end end end
		local function wall(w, h) for x = 0, w - 1 do for y = 1, h do core.set_node(P(x, y, 0), { name = "redalert:monitor", param2 = 0 }) end end end
		local run
		local sizes = { 1, 2 }
		local function size_case(i)
			local n = sizes[i]
			if not n then return run() end
			clear()
			core.after(3, function()
				wall(n, n)
				local bat = P(n - 1, 1, 1) -- behind a block that is not the screen's corner
				N(bat, "redalert:battery_0"); redalert.set_battery(bat, 500)
				for x = n, 6 do N(P(x, 1, 0), "redalert:wire") end
				local cam = P(7, 1, 0); N(cam, "redalert:camera", 1)
				local ok = true
				for x = 0, n - 1 do for y = 1, n do local g = redalert.monitor_group(P(x, y, 0)); ok = ok and g.n == n and vector.equals(g.origin, P(0, 1, 0)) end end
				check(n .. "x" .. n .. ": all blocks are one screen", ok)
				core.after(5, function()
					local a = redalert.charge_at(bat)
					core.after(10, function()
						local b, _, _, cost = redalert.charge_at(bat)
						check(n .. "x" .. n .. ": costs " .. (n * n + 1) .. " per second", cost == n * n + 1, "cost " .. tostring(cost) .. ", " .. a .. " -> " .. b)
						local tex = redalert.monitor_picture(P(n - 1, n, 0))
						check(n .. "x" .. n .. ": live picture of 256 dots", dots(tex) == 256, tostring(tex))
						local _, view = redalert.monitor_objects(P(0, 1, 0))
						check(n .. "x" .. n .. ": the live screen covers it", view ~= nil and math.abs(view:get_properties().visual_size.x - (n - 0.125)) < 0.01)
						size_case(i + 1)
					end)
				end)
			end)
		end
		run = function()
			clear(); wall(3, 2)
			core.after(1, function()
				local g, s = redalert.monitor_group(P(0, 1, 0)), redalert.monitor_group(P(2, 2, 0))
				check("a 3x2 wall is one 2x2 and single blocks", g.n == 2 and s.n == 1, g.n .. " / " .. s.n)
				N(P(0, 3, 0), "redalert:monitor", 0); N(P(1, 3, 0), "redalert:monitor", 0); N(P(2, 3, 0), "redalert:monitor", 0)
				check("a 3x3 wall stays a 2x2 and single blocks", redalert.monitor_group(P(1, 2, 0)).n == 2 and redalert.monitor_group(P(2, 3, 0)).n == 1)
				wall(4, 4)
				local a, b, c, d = redalert.monitor_group(P(0, 1, 0)), redalert.monitor_group(P(3, 1, 0)), redalert.monitor_group(P(0, 4, 0)), redalert.monitor_group(P(3, 4, 0))
				check("a 4x4 wall is four 2x2 screens", a.n == 2 and b.n == 2 and c.n == 2 and d.n == 2 and not vector.equals(a.origin, b.origin) and not vector.equals(a.origin, c.origin) and not vector.equals(c.origin, d.origin))
				N(P(0, 1, 0), "redalert:monitor", 1)
				check("a block facing another way does not join", redalert.monitor_group(P(0, 1, 0)).n == 1)
				clear(); wall(2, 2)
				core.set_timeofday(0.5); N(P(0, 1, 1), "redalert:solar")
				core.after(5, function()
					check("too little power: a 2x2 stays dark", redalert.monitor_picture(P(0, 1, 0)) == nil, core.get_meta(P(0, 1, 0)):get_string("redalert_state"))
					N(P(1, 2, 1), "redalert:battery_0"); redalert.set_battery(P(1, 2, 1), 300)
					core.after(5, function()
						check("power into another back lights it", redalert.monitor_picture(P(0, 1, 0)) ~= nil)
						redalert.monitor_set(P(1, 2, 0), false)
						core.after(4, function()
							local _, _, _, cost = redalert.charge_at(P(1, 2, 1))
							check("switching off from any block stops the whole screen", redalert.monitor_picture(P(0, 1, 0)) == nil and cost == 0, "cost " .. tostring(cost))
							log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
						end)
					end)
				end)
			end)
		end
		size_case(1)
	end)
end)
