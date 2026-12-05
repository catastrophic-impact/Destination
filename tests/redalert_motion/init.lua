-- motion detection: what counts, where the outline sits, how long it stays
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end

-- a thing that is neither mob nor cart, moved by the test
core.register_entity("redalert_motion:thing", {
	initial_properties = { visual = "cube", visual_size = { x = 0.6, y = 0.6, z = 0.6 }, physical = false, static_save = false,
		collisionbox = { -0.3, -0.3, -0.3, 0.3, 0.3, 0.3 }, textures = { "blank.png", "blank.png", "blank.png", "blank.png", "blank.png", "blank.png" } },
})

local storage = core.get_mod_storage()
-- after the restart: the world was saved while a monitor was signalling
if storage:get_int("phase") == 1 then
	local mon, side, cam = vector.from_string(storage:get_string("mon")), vector.from_string(storage:get_string("side")), vector.from_string(storage:get_string("cam"))
	local function level() return core.get_node(side).param2 % 16 end
	local function state() return ("monitor %s dust %d"):format(core.get_node(mon).name, level()) end
	core.after(0, function()
		core.load_area(vector.offset(mon, -4, -2, -4), vector.offset(mon, 8, 4, 12))
		check("restart: the world was saved with the signal on", core.get_node(mon).name == "redalert:monitor_signal", state())
		for x = -1, 1 do for z = -1, 1 do core.forceload_block(vector.offset(mon, x * 16, 0, z * 16), true) end end
		core.after(8, function()
			check("restart: with nothing moving the signal is off again", core.get_node(mon).name == "redalert:monitor" and level() == 0, state())
			local at, phase = vector.offset(cam, 0, 0, 8), 0
			local obj = core.add_entity(at, "redalert_motion:thing")
			core.register_globalstep(function(dtime)
				phase = phase + dtime
				if obj and obj:get_pos() then obj:set_pos(vector.offset(at, math.sin(phase * 3) * 0.5, 0, 0)) end
			end)
			core.after(3, function()
				check("restart: new motion gives the signal again", level() == 15, state() .. " " .. tostring(core.get_meta(mon):get_string("redalert_state")))
				log("PERSIST_DONE"); core.request_shutdown()
			end)
		end)
	end)
	return
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(0, 1, -4))
		for x = -10, 10 do for y = 0, 7 do for z = -8, 20 do N(P(x, y, z), y == 0 and "mcl_core:stone" or "air") end end end
		core.set_timeofday(0)
		-- monitor facing -z, battery behind, wire to the right to a camera looking north (+z), level
		local mon, bat, cam = P(0, 1, 0), P(0, 1, 1), P(4, 2, 0)
		N(mon, "redalert:monitor", 0); N(bat, "redalert:battery_0"); redalert.set_battery(bat, 500)
		for x = 1, 3 do N(P(x, 1, 0), "redalert:wire") end
		N(P(4, 1, 0), "redalert:wire"); N(cam, "redalert:camera", 1)
		N(P(4, 1, 0), "mcl_core:stone"); N(P(3, 2, 0), "mcl_core:stone"); N(P(3, 1, 0), "redalert:wire"); N(P(3, 2, 0), "redalert:wire")
		N(P(3, 1, 0), "mcl_core:stone")
		redalert.monitor_choose(mon, cam)
		local movers = {} -- object -> { home, on }
		local phase = 0
		core.register_globalstep(function(dtime)
			phase = phase + dtime
			for obj, w in pairs(movers) do
				if not obj:get_pos() then movers[obj] = nil
				elseif w.on then obj:set_pos(vector.offset(w.home, math.sin(phase * 3) * 0.5, 0, 0)) end
			end
		end)
		local function mover(name, at, on)
			local obj = core.add_entity(at, name)
			movers[obj] = { home = at, on = on }
			return obj
		end
		local function outlined() return redalert.motion_box(mon) ~= nil end
		-- signal: dust on the left side and in front of the screen, a lamp (with its own battery) on top
		local side, front, lamp = P(-1, 1, 0), P(0, 1, -1), P(0, 2, 0)
		N(side, "mcl_redstone:redstone"); core.registered_nodes["mcl_redstone:redstone"].on_construct(side)
		N(front, "mcl_redstone:redstone"); core.registered_nodes["mcl_redstone:redstone"].on_construct(front)
		N(lamp, "mcl_redstone_lamp:lamp_off"); N(P(0, 3, 0), "redalert:battery_0"); redalert.set_battery(P(0, 3, 0), 500)
		local function level(p) return core.get_node(p).param2 % 16 end
		local function signals() return ("side %d front %d lamp %s monitor %s"):format(level(side), level(front), core.get_node(lamp).name, core.get_node(mon).name) end
		local steps, i = {}, 0
		local function step(wait, f) steps[#steps + 1] = { wait, f } end
		local function run()
			i = i + 1
			local s = steps[i]
			if not s then return end
			core.after(s[1], function() s[2](); run() end)
		end
		local thing
		step(5, function()
			check("the screen shows the camera", tostring(redalert.monitor_picture(mon)):sub(1, 9) == "[livecam:", core.get_meta(mon):get_string("redalert_state"))
			redalert.motion_set(cam, "all", true)
			thing = mover("redalert_motion:thing", P(4, 2, 8), true)
		end)
		step(2, function()
			check("detection is off until switched on", not outlined())
			check("and gives no signal", level(side) == 0 and core.get_node(lamp).name == "mcl_redstone_lamp:lamp_off", signals())
			redalert.motion_set(cam, "on", true)
			local set = redalert.motion_settings(cam)
			check("switched on the first time: monsters and players ticked", set.on and set.hostiles and set.players and not set.carts and not set.others)
		end)
		step(2, function()
			local box = redalert.motion_box(mon)
			check("something moving in front of the camera outlines the screen", box ~= nil)
			local o = box and box:get_pos()
			check("the outline sits on the screen and covers it", o ~= nil and vector.distance(o, vector.offset(mon, 0, 0, -0.51)) < 0.01 and math.abs(box:get_properties().visual_size.x - 0.875) < 0.01, o and core.pos_to_string(o, 2))
			local seen = box and box:get_observers()
			check("it is shown to the player who sees the picture", seen ~= nil and seen.tester == true)
			check("motion: dust beside the monitor gets the full signal", level(side) == 15, signals())
			check("dust in front of the screen gets none", level(front) == 0, signals())
			check("a lamp on the monitor lights", core.get_node(lamp).name == "mcl_redstone_lamp:lamp_on", signals())
			movers[thing].on = false
		end)
		step(2, function() check("the outline stays after the movement stopped", outlined()); check("and so does the signal", level(side) == 15, signals()) end)
		step(3, function()
			check("and goes about 4 seconds later", not outlined())
			check("the signal goes with it", level(side) == 0 and core.get_node(lamp).name == "mcl_redstone_lamp:lamp_off" and core.get_node(mon).name == "redalert:monitor", signals())
			redalert.motion_set(cam, "all", false)
			movers[thing].on = true
		end)
		step(1.5, function()
			check("without 'everything' a plain thing does not count", not outlined())
			for x = 1, 10 do for y = 1, 7 do N(P(x, y, 4), "mcl_core:stone") end end
			redalert.motion_set(cam, "all", true)
		end)
		step(1.5, function()
			check("nothing is noticed through a wall", not outlined())
			for x = 1, 10 do for y = 1, 7 do N(P(x, y, 4), "mcl_core:glass") end end
		end)
		step(1.5, function()
			check("but it is through glass", outlined())
			for x = 1, 10 do for y = 1, 7 do N(P(x, y, 4), "air") end end
			movers[thing] = { home = P(4, 2, -6), on = true }
		end)
		step(6, function()
			check("nothing behind the camera", not outlined())
			thing:remove()
			redalert.motion_set(cam, "all", false); redalert.motion_set(cam, "players", false)
		end)
		-- one kind at a time: a fresh mover of another kind must not count, one of the ticked kind must
		local homes = { hostiles = { "mobs_mc:zombie", P(4, 1, 9) }, others = { "mobs_mc:cow", P(2, 1, 7) }, carts = { "mcl_minecarts:minecart", P(6, 1, 7) } }
		local current
		local function swap(kind)
			if current and current:get_pos() then current:remove() end
			current = kind and mover(homes[kind][1], homes[kind][2], true)
		end
		local function cause() local _, c = redalert.motion_box(mon); return tostring(c) end
		for _, pair in ipairs({ { "hostiles", "others" }, { "others", "carts" }, { "carts", "hostiles" } }) do
			local kind, wrong = pair[1], pair[2]
			step(0.5, function()
				swap(nil)
				for _, k in ipairs({ "hostiles", "others", "carts" }) do redalert.motion_set(cam, k, k == kind) end
			end)
			step(5, function() swap(wrong) end)
			step(2, function() check(kind .. " ticked: another kind moving does not count", not outlined(), cause()); swap(kind) end)
			step(2, function() check(kind .. " ticked: its own kind does", outlined(), cause()) end)
		end
		step(0.5, function() redalert.motion_set(cam, "all", true) end)
		step(1.5, function() check("everything ticked: a cart counts", outlined(), cause()); redalert.monitor_set(mon, false) end)
		step(1, function()
			local left = 0
			for _, o in ipairs(core.get_objects_inside_radius(mon, 3)) do local e = o:get_luaentity(); if e and e.name == "redalert:motion_box" then left = left + 1 end end
			check("screen off: no outline left", left == 0, left .. " left")
			check("screen off: no signal left", level(side) == 0, signals())
		end)
		-- the large monitor: placed fresh, every block of it signals
		local big = P(-6, 1, 0)
		local parts = { P(-6, 1, 0), P(-5, 1, 0), P(-6, 2, 0), P(-5, 2, 0) }
		local dust = P(-7, 1, 0)
		step(0.5, function()
			swap(nil)
			N(dust, "mcl_redstone:redstone"); core.registered_nodes["mcl_redstone:redstone"].on_construct(dust)
			for i, s in ipairs({ "", "_10", "_01", "_11" }) do N(parts[i], "redalert:monitor_big" .. s, 0) end
			N(P(-6, 1, 1), "redalert:battery_0"); redalert.set_battery(P(-6, 1, 1), 500)
			for x = -4, 3 do N(P(x, 0, 1), "redalert:wire") end
			N(P(-4, 1, 0), "redalert:wire"); N(P(-4, 1, 1), "mcl_core:stone")
			-- behind it: a repeater leading away, then dust; on top: a door (next to its own battery)
			N(P(-5, 1, 1), "mcl_core:stone"); N(P(-5, 1, 2), "mcl_core:stone")
			N(P(-5, 2, 1), "mcl_repeaters:repeater_off_1", core.dir_to_fourdir(vector.new(0, 0, 1)))
			N(P(-5, 2, 2), "mcl_redstone:redstone"); core.registered_nodes["mcl_redstone:redstone"].on_construct(P(-5, 2, 2))
			N(P(-6, 3, 0), "mcl_doors:door_oak_b_1"); N(P(-6, 4, 0), "mcl_doors:door_oak_t_1")
			N(P(-6, 3, 1), "redalert:battery_0"); redalert.set_battery(P(-6, 3, 1), 500)
		end)
		step(4, function()
			local cams = redalert.monitor_cameras(big)
			check("large: the camera is on its lines", #cams > 0)
			redalert.monitor_choose(big, cam)
			swap("others"); redalert.motion_set(cam, "all", true); redalert.motion_set(cam, "on", true)
		end)
		local function names() local t = {}; for _, p in ipairs(parts) do t[#t + 1] = core.get_node(p).name:gsub("redalert:", "") end; return table.concat(t, " ") end
		step(3, function()
			local n = 0
			for _, p in ipairs(parts) do if core.get_node(p).name:find("_signal$") then n = n + 1 end end
			check("large: all four blocks signal", n == 4, names() .. " | " .. tostring(core.get_meta(big):get_string("redalert_state")))
			check("large: dust beside it gets the signal", level(dust) == 15, tostring(level(dust)))
			check("large: a repeater behind it passes the signal on", level(P(-5, 2, 2)) == 15, core.get_node(P(-5, 2, 1)).name .. " dust " .. level(P(-5, 2, 2)))
			check("large: a door on top opens", core.get_node(P(-6, 3, 0)).name ~= "mcl_doors:door_oak_b_1", core.get_node(P(-6, 3, 0)).name)
			core.dig_node(parts[4])
		end)
		step(1, function()
			local left = 0
			for _, p in ipairs(parts) do if core.get_node(p).name ~= "air" then left = left + 1 end end
			check("large: dug while signalling, all of it goes and the dust drops", left == 0 and level(dust) == 0, names() .. " dust " .. level(dust))
		end)
		step(5, function()
			check("large dug: the repeater is quiet and the door shut", level(P(-5, 2, 2)) == 0 and core.get_node(P(-6, 3, 0)).name == "mcl_doors:door_oak_b_1", level(P(-5, 2, 2)) .. " " .. core.get_node(P(-6, 3, 0)).name)
			swap(nil)
			redalert.monitor_set(mon, true); redalert.monitor_choose(mon, cam)
			current = mover("redalert_motion:thing", P(4, 2, 8), true)
		end)
		-- shut down while signalling, for the restart check
		step(4, function()
			check("signalling before the restart", level(side) == 15, signals())
			storage:set_string("mon", vector.to_string(mon)); storage:set_string("side", vector.to_string(side)); storage:set_string("cam", vector.to_string(cam))
			storage:set_int("phase", 1)
			swap(nil)
			log("SCENARIO_DONE"); core.request_shutdown()
		end)
		run()
	end)
end)
