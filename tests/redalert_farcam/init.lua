-- a camera far outside the loaded world: listed, drawn, kept loaded while watched, released after; run with
-- --conf "server_unload_unused_data_timeout = 5"
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
local function loaded(p) return core.get_node_or_nil(p) ~= nil end
local function active(p) return core.compare_block_status(p, "active") == true end
local function watching(cam) for _, v in ipairs(redalert.camera_watching("tester") or {}) do if vector.distance(v.pos, cam) < 0.3 then return v end end end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(1, 3, -4))
		local FAR = 150
		local mon, cam, toofar = P(0, 1, 0), P(FAR, 1, 0), P(230, 1, 0)
		core.emerge_area(P(-20, -2, -20), P(260, 10, 50), function(_, _, left)
			if left > 0 then return end
			core.after(0.5, function()
				for x = -3, 240 do N(P(x, 0, 0), "mcl_core:stone"); N(P(x, 1, 0), "air") end
				for x = -3, 3 do for y = 0, 3 do for z = -6, 2 do N(P(x, y, z), y == 0 and "mcl_core:stone" or "air") end end end
				N(mon, "redalert:monitor", 0); core.get_meta(mon):set_int("on", 0)
				N(P(0, 1, 1), "redalert:battery_0"); redalert.set_battery(P(0, 1, 1), 500)
				for x = 1, FAR - 1 do N(P(x, 1, 0), "redalert:wire") end
				N(cam, "redalert:camera", 1)
				for y = 1, 3 do N(P(FAR, y, 8), "mcl_wool:red") end
				player:set_pos(P(1, 3, -4))
				core.after(25, function()
					check("with the screen off the far camera is not in memory", not loaded(cam), core.compare_block_status(cam, "loaded") and "still loaded" or "unloaded")
					redalert.monitor_set(mon, true)
					redalert.monitor_choose(mon, cam)
					core.after(5, function()
						local cams = redalert.monitor_cameras(mon)
						check("a camera 150 blocks away is listed", #cams == 1 and vector.equals(cams[1], cam), #cams .. " listed")
						check("the monitor shows its picture", tostring(redalert.monitor_picture(mon)):sub(1, 9) == "[livecam:")
						check("the engine is told to watch the far camera", watching(cam) ~= nil)
						check("the watched place is active", active(cam) and active(P(FAR, 1, 8)), redalert.camera_held() .. " blocks held")
						core.after(15, function()
							check("it stays active while watched", active(cam) and redalert.camera_held() > 0 and redalert.camera_held() <= 27, redalert.camera_held() .. " blocks held")
							player:set_pos(P(1, 3, -45))
							core.after(2, function()
								check("nobody at the screen: released, not watched", redalert.camera_held() == 0 and not watching(cam), redalert.camera_held() .. " held")
								player:set_pos(P(1, 3, -4))
								core.after(3, function()
									check("back at the screen: held and watched again", redalert.camera_held() > 0 and watching(cam) ~= nil)
									redalert.monitor_set(mon, false)
									core.after(40, function()
										check("screen off: released and unloaded", redalert.camera_held() == 0 and not active(cam) and not loaded(cam), redalert.camera_held() .. " held, loaded " .. tostring(loaded(cam)))
										-- 230 blocks is beyond reach
										core.load_area(cam, toofar)
										N(cam, "redalert:wire")
										for x = FAR, 229 do core.load_area(P(x, 1, 0)); N(P(x, 1, 0), "redalert:wire") end
										N(toofar, "redalert:camera", 1)
										check("a camera 230 blocks away is out of reach", #redalert.monitor_cameras(mon) == 0)
										log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
									end)
								end)
							end)
						end)
					end)
				end)
			end)
		end)
	end)
end)
