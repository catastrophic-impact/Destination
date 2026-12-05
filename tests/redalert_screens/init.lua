-- joined monitor screens 2x2 / 3x3 / 4x4: shape, power, picture size, time per picture
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
local function width(tex) if type(tex) ~= "string" or tex:sub(1, 5) ~= "[png:" then return 0 end return core.decode_base64(tex:sub(6)):byte(20) end

local steps, step_time, step_max = 0, 0, 0
core.register_globalstep(function(dt) steps = steps + 1; step_time = step_time + dt; step_max = math.max(step_max, dt) end)

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(1, 3, -4))
		local function clear() for x = -6, 14 do for y = 0, 8 do for z = -8, 18 do N(P(x, y, z), y == 0 and "mcl_core:stone" or "air") end end end end
		local function scene()
			for y = 1, 3 do N(P(5, y, 7), "mcl_wool:red"); N(P(9, y, 7), "mcl_wool:blue") end
			for y = 1, 4 do N(P(8, y, 11), "mcl_trees:tree_oak") end
			for x = 6, 10 do for y = 4, 5 do for z = 10, 12 do if core.get_node(P(x, y, z)).name == "air" then N(P(x, y, z), "mcl_trees:leaves_oak") end end end end
		end
		local function wall(w, h) for x = 0, w - 1 do for y = 1, h do core.set_node(P(x, y, 0), { name = "redalert:monitor", param2 = 0 }) end end end
		local run, shapes_case
		local sizes = { 1, 2, 3, 4 }
		local function size_case(i)
			local n = sizes[i]
			if not n then return shapes_case() end
			clear()
			core.after(3, function()
				scene(); wall(n, n)
				local bat = P(n - 1, 1, 1) -- behind a block that is not the screen's corner
				N(bat, "redalert:battery_0"); redalert.set_battery(bat, 500)
				for x = n, 6 do N(P(x, 1, 0), "redalert:wire") end
				local cam = P(7, 1, 0); N(cam, "redalert:camera", 1)
				local ok = true
				for x = 0, n - 1 do for y = 1, n do local g = redalert.monitor_group(P(x, y, 0)); ok = ok and g.n == n and vector.equals(g.origin, P(0, 1, 0)) end end
				check(n .. "x" .. n .. ": all blocks are one screen", ok)
				core.after(5, function()
					local a = redalert.charge_at(bat)
					steps, step_time, step_max = 0, 0, 0
					core.after(10, function()
						local b, _, _, cost = redalert.charge_at(bat)
						check(n .. "x" .. n .. ": costs " .. (n * n + 1) .. " per second", cost == n * n + 1, "cost " .. tostring(cost) .. ", " .. a .. " -> " .. b)
						local tex, _, took = redalert.monitor_picture(P(n - 1, n, 0))
						check(n .. "x" .. n .. ": picture is " .. math.max(64, 32 * n) .. " dots wide", width(tex) == math.max(64, 32 * n), "width " .. width(tex))
						log(string.format("NOTE %dx%d: last picture took %.2f s, %d characters, server step avg %.0f ms max %.0f ms", n, n, took or -1, tex and #tex or 0, step_time / steps * 1000, step_max * 1000))
						local _, s1 = redalert.monitor_picture(P(0, 1, 0))
						local k = 0
						local function move() -- keep the scene changing and count the pictures sent in 5 s
							N(P(4 + (k - 1) % 7, 2 + math.floor((k - 1) / 7) % 3, 5), "air"); N(P(4 + k % 7, 2 + math.floor(k / 7) % 3, 5), "mcl_wool:red"); k = k + 1 -- never the same twice in a row
							if k < 50 then return core.after(0.1, move) end
							local _, s2 = redalert.monitor_picture(P(0, 1, 0))
							check(n .. "x" .. n .. ": several pictures a second", (s2 or 0) - (s1 or 0) >= 12, ((s2 or 0) - (s1 or 0)) .. " in 5 s")
							size_case(i + 1)
						end
						move()
					end)
				end)
			end)
		end
		function shapes_case()
			clear()
			local cam = P(0, 2, 0)
			N(cam, "redalert:camera", 1)
			core.after(1, function()
				local empty = redalert.draw_now(cam, 64)
				local function differs(name, node)
					N(P(0, 2, 3), node)
					local tex = redalert.draw_now(cam, 64)
					N(P(0, 2, 3), "mcl_core:stone")
					local full = redalert.draw_now(cam, 64)
					N(P(0, 2, 3), "air")
					check("a camera sees the shape of " .. name, tex ~= empty and tex ~= full)
				end
				differs("a slab", "mcl_stairs:slab_wood")
				differs("a fence", "mcl_fences:fence")
				differs("a pane", "mcl_panes:pane_natural_flat")
				differs("a torch", "mcl_torches:torch")
				N(P(0, 2, 3), "mcl_core:water_source")
				check("a camera sees water", redalert.draw_now(cam, 64) ~= empty)
				N(P(0, 2, 3), "air")
				local function rgb(name, face) local c = redalert_camcolour(core.registered_nodes[name].tiles[face or 1]); return c and string.format("%d,%d,%d", c[1], c[2], c[3]), c end
				local text, c = rgb("mcl_wool:red")
				check("red wool is red from its texture", c and c[1] > 2 * c[2] and c[1] > 2 * c[3], text)
				core.set_timeofday(0.5)
				check("day: no night vision", not redalert.camera_dark(cam))
				local day = redalert.draw_now(cam, 64)
				core.set_timeofday(0)
				core.after(3, function()
					check("midnight: night vision", redalert.camera_dark(cam), tostring(core.get_node_light(cam)))
					check("night picture differs", redalert.draw_now(cam, 64) ~= day)
					N(P(1, 2, 0), "mcl_torches:torch", 1)
					core.after(2, function()
						check("a torch beside the camera: colour again", not redalert.camera_dark(cam), tostring(core.get_node_light(cam)))
						core.set_timeofday(0.5)
						run()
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
				check("completing it makes a 3x3", redalert.monitor_group(P(1, 2, 0)).n == 3)
				core.remove_node(P(2, 3, 0))
				check("breaking a corner falls back to 2x2", redalert.monitor_group(P(0, 1, 0)).n == 2 and redalert.monitor_group(P(0, 3, 0)).n == 1)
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
