local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
local function head(pos)
	for obj in core.objects_inside_radius(pos, 0.3) do
		local e = obj:get_luaentity()
		if e and e.name == "redalert:camera_head" then return math.deg(obj:get_rotation().y) end
	end
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local ground = vector.round(player:get_pos())
		local base = vector.offset(ground, 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 16 do for y = 0, 6 do for z = -6, 16 do N(vector.offset(base, x, y, z), y == 0 and "mcl_core:stone" or "air") end end end
			local function P(x, z, y) return vector.offset(base, x, y or 1, z) end
			local mon, bat, cam = P(3, 0), P(3, 1), P(7, 0)
			N(mon, "redalert:monitor", 0); core.get_meta(mon):set_int("on", 1)
			N(bat, "redalert:battery_0"); redalert.set_battery(bat, 500)
			N(P(4, 0), "redalert:wire"); N(P(5, 0), "redalert:wire"); N(P(6, 0), "redalert:wire")
			N(cam, "redalert:camera", 1)
			redalert.monitor_choose(mon, cam)
			for x = 3, 11 do for y = 1, 3 do N(P(x, 6, y), x % 2 == 0 and "mcl_wool:red" or "mcl_wool:blue") end end
			local function send(fields)
				for _, f in ipairs(core.registered_on_player_receive_fields) do
					if f(player, "redalert:monitor", fields) then return end
				end
			end
			local function meta(k) return core.get_meta(cam):get_int(k) end
			core.after(4, function()
				core.registered_nodes["redalert:monitor"].on_rightclick(mon, core.get_node(mon), player)
				local yaw, pitch = meta("yaw"), meta("pitch")
				send({ left = "x" }); send({ down = "x" })
				check("the monitor window turns and tilts the camera", meta("yaw") == (yaw + 15) % 360 and meta("pitch") == pitch + 15, meta("yaw") .. " " .. meta("pitch"))
				send({ right = "x" }); send({ up = "x" })
				check("and back", meta("yaw") == yaw and meta("pitch") == pitch)
				local seen = {}
				for _ = 1, 5 do send({ swing = "x" }); seen[#seen + 1] = meta("swing") end
				check("the swivel button cycles 30, 45, 60, 90, off", table.concat(seen, " ") == "30 45 60 90 0", table.concat(seen, " "))
				local lo, hi = 0, 0
				for t = 0, 360 do local a = redalert.camera_sweep(45, t / 10); lo, hi = math.min(lo, a), math.max(hi, a) end
				check("a sweep goes exactly to both sides", lo == -45 and hi == 45 and redalert.camera_sweep(45, 0) == 0, lo .. " .. " .. hi)
				local function fov() return tonumber((tostring(redalert.monitor_picture(mon)):match("^%[livecam:[^:]*:[^:]*:[^:]*:(%d+):"))) end
				local angles = { fov() }
				local function next_view()
					if #angles < 4 then
						send({ view = "x" })
						return core.after(0.5, function() angles[#angles + 1] = fov(); next_view() end)
					end
					check("the view button gives 80, 110, 40, 80 degrees", table.concat(angles, " ") == "80 110 40 80", table.concat(angles, " "))
				send({ swing = "x" }); send({ swing = "x" }) -- 45
				local heads, a0 = {}, redalert.charge_at(bat)
				local _, sent0 = redalert.monitor_picture(mon)
				local n = 0
				local function sample()
					n = n + 1
					local h = head(cam)
					heads[#heads + 1] = math.floor((((h or 999) - yaw + 180) % 360) - 180 + 0.5)
					if n < 20 then return core.after(0.5, sample) end
					local min, max = math.min(unpack(heads)), math.max(unpack(heads))
					log("DIAG head " .. table.concat(heads, " "))
					check("the camera head swivels within 45 each side", max - min >= 40 and min >= -46 and max <= 46, min .. " .. " .. max)
					local _, sent = redalert.monitor_picture(mon)
					check("a swivelling camera sends new angles", sent - sent0 >= 40, sent0 .. " -> " .. sent)
					local v = redalert.camera_watching("tester")
					check("the watched view follows the swivel", v and v[1] and math.abs(((v[1].yaw - yaw + 180) % 360) - 180) <= 46, v and v[1] and tostring(v[1].yaw))
					local b, _, _, cost = redalert.charge_at(bat)
					check("swivelling costs nothing extra", cost == 2 and a0 - b >= 20 and a0 - b <= 26, "cost " .. tostring(cost) .. ", " .. a0 .. " -> " .. b)
					redalert.monitor_set(mon, false)
					core.after(4, function()
						check("an unfed camera rests where it was aimed", math.abs((((head(cam) or 999) - yaw + 180) % 360) - 180) < 0.1, tostring(head(cam)))
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end
				core.after(1.5, sample)
				end
				next_view()
			end)
		end)
	end)
end)
