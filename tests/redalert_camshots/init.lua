local function log(s) core.log("action", "[REDALERT_SHOTS] " .. s) end
local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
-- a large monitor facing -z, from its bottom left block
local function big(p)
	for _, b in ipairs({ { "", 0, 0 }, { "_10", 1, 0 }, { "_01", 0, 1 }, { "_11", 1, 1 } }) do
		core.set_node(vector.offset(p, b[2], b[3], 0), { name = "redalert:monitor_big" .. b[1], param2 = 0 })
	end
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true })
		core.set_timeofday(0.5)
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		for x = -10, 10 do for z = -8, 20 do N(P(x, 0, z), "mcl_core:stone"); for y = 1, 8 do N(P(x, y, z), "air") end end end
		-- a monitor facing the viewer (-z), battery behind, wire to the side towards a camera on a post
		local mon = P(0, 2, 0)
		N(P(0, 1, 0), "mcl_core:stonebrick")
		N(mon, "redalert:monitor", 0); core.get_meta(mon):set_int("on", 1)
		N(P(0, 2, 1), "redalert:battery_0"); redalert.set_battery(P(0, 2, 1), 500)
		N(P(1, 1, 0), "mcl_core:stonebrick"); N(P(1, 2, 0), "redalert:wire"); N(P(2, 1, 0), "mcl_core:stonebrick"); N(P(2, 2, 0), "redalert:wire")
		-- camera beside the wire, looking north (+z) over the scene, tilted a little down
		local cam = P(3, 2, 0)
		N(P(3, 1, 0), "mcl_core:stonebrick"); N(cam, "redalert:camera", 1)
		redalert.camera_turn(cam, 0, 15)
		redalert.monitor_choose(mon, cam)
		-- the watched scene: red wool left, blue wool right of the camera's view, a tree and a cow
		for y = 1, 3 do N(P(0, y, 7), "mcl_wool:red"); N(P(1, y, 7), "mcl_wool:red") end
		N(P(6, 1, 7), "mcl_wool:blue"); N(P(6, 2, 7), "mcl_wool:blue")
		for y = 1, 4 do N(P(4, y, 11), "mcl_trees:tree_oak") end
		for x = 2, 6 do for y = 4, 5 do for z = 10, 12 do if core.get_node(P(x, y, z)).name == "air" then N(P(x, y, z), "mcl_trees:leaves_oak") end end end end
		core.add_entity(P(3, 1, 5), "mobs_mc:cow")
		local function view(at, yaw, pitch) player:set_pos(at); player:set_look_horizontal(math.rad(yaw)); player:set_look_vertical(math.rad(pitch)) end
		local function hud(on) player:hud_set_flags({ hotbar = on, healthbar = on, breathbar = false, crosshair = false, wielditem = false, minimap = false, chat = on, basic_debug = false }) end
		hud(false)
		if rawget(_G, "identifiable") and identifiable.get then identifiable.get(player).enabled = false end
		view(P(1.5, 0.5, -3), 0, 8)
		local function shot(name, next_step) log("SHOT_READY " .. name); core.after(11, next_step) end
		if core.settings:get_bool("redalert_camwall") then
			for x = -12, 14 do for z = -12, 24 do N(P(x, 0, z), "mcl_core:dirt_with_grass"); for y = 1, 9 do N(P(x, y, z), "air") end end end
			-- a single screen and a 2x2, each with a battery behind and a camera standing on top
			for _, s in ipairs({ { -5, 1 }, { 1, 2 } }) do
				local x0, n = s[1], s[2]
				if n == 1 then N(P(x0, 1, 0), "redalert:monitor", 0) else big(P(x0, 1, 0)) end
				N(P(x0, 1, 1), "redalert:battery_0"); redalert.set_battery(P(x0, 1, 1), 500)
				N(P(x0, n + 1, 0), "redalert:camera", 1); redalert.camera_turn(P(x0, n + 1, 0), 0, 15)
				redalert.monitor_choose(P(x0, 1, 0), P(x0, n + 1, 0))
				for y = 1, 3 do N(P(x0 - 1, y, 8), "mcl_wool:red") end
				for y = 1, 2 do N(P(x0 + 3, y, 7), "mcl_wool:yellow") end
				for y = 1, 5 do N(P(x0 + 1, y, 11), "mcl_trees:tree_oak") end
				for x = x0, x0 + 2 do for y = 5, 6 do for z = 10, 12 do if core.get_node(P(x, y, z)).name == "air" then N(P(x, y, z), "mcl_trees:leaves_oak") end end end end
				core.add_entity(P(x0 + 1, 1, 5), "mobs_mc:sheep")
				-- shapes: fence, slab, torch, glass pane, water
				N(P(x0, 1, 6), "mcl_fences:fence"); N(P(x0 + 1, 1, 6), "mcl_fences:fence")
				N(P(x0 + 2, 1, 5), "mcl_stairs:slab_wood"); N(P(x0, 1, 4), "mcl_torches:torch", 1)
				N(P(x0 + 2, 1, 3), "mcl_stairs:stair_cobble", 0)
				core.add_entity(P(x0, 1, 4), "mobs_mc:pig"); core.add_entity(P(x0 + 2, 1, 6), "mobs_mc:cow")
				N(P(x0 - 1, 1, 5), "mcl_core:goldblock"); N(P(x0 - 1, 1, 4), "mcl_trees:wood_oak"); N(P(x0 + 3, 1, 5), "mcl_core:brick_block")
				N(P(x0 + 3, 1, 4), "mcl_flowers:poppy"); N(P(x0 + 2, 0, 4), "mcl_core:water_source"); N(P(x0, 1, 3), "mcl_furnaces:furnace")
			end
			core.after(10, function()
				view(P(-1, 0.5, -4.5), 0, -2)
				local function refill() for _, x in ipairs({ -5, 1 }) do redalert.set_battery(P(x, 1, 1), 500) end end
				refill()
				core.after(4, function() shot("redalert_screens", function()
					core.set_timeofday(0); refill()
					core.after(5, function() shot("redalert_screens_night", function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
				end) end)
			end)
			return
		end
		if core.settings:get_bool("redalert_camwire") then
			for x = -10, 10 do for z = -8, 20 do for y = 1, 8 do N(P(x, y, z), "air") end end end
			-- left: camera one step below the end wire; middle: monitor from behind and above; right: camera one step above
			local m = P(0, 1, 0)
			N(m, "redalert:monitor", 0)
			N(P(-1, 1, 0), "mcl_core:stonebrick"); N(P(-2, 1, 0), "mcl_core:stonebrick"); N(P(-1, 2, 0), "redalert:wire"); N(P(-2, 2, 0), "redalert:wire")
			N(P(-3, 1, 0), "redalert:camera", core.dir_to_wallmounted(vector.new(1, 0, 0)))
			N(P(1, 1, 0), "redalert:wire"); N(P(2, 1, 0), "mcl_core:stonebrick"); N(P(2, 2, 0), "redalert:camera", 1)
			N(P(0, 1, 1), "redalert:wire"); N(P(0, 1, 2), "redalert:solar")
			redalert_update_wires_around(P(1, 1, 0))
			core.after(6, function()
				view(P(-0.3, 2.2, -3), 0, 30)
				core.after(4, function() shot("redalert_wire_front", function()
					view(P(-3.5, 2.2, 2.6), 232, 32)
					core.after(3, function() shot("redalert_wire_back", function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
				end) end)
			end)
			return
		end
		if core.settings:get_bool("redalert_camwin") then
			core.after(4, function()
				core.registered_nodes["redalert:camera"].on_rightclick(cam, core.get_node(cam), player)
				core.after(2, function() shot("redalert_cam_camerawin", function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
			end)
			return
		end
		core.after(6, function()
			log("DIAG state " .. core.get_meta(mon):get_string("redalert_state") .. " tex " .. tostring(redalert.monitor_picture(mon)))
			shot("redalert_cam_scene", function()
				redalert.camera_turn(cam, 0, 30)
				view(P(6, 1, 0), 90, 12)
				core.after(3, function() shot("redalert_cam_side", function()
					redalert.set_battery(P(0, 2, 1), 500)
					redalert.camera_turn(cam, 0, -15); redalert.camera_cycle_swing(cam)
					view(P(0, 0.5, -2.5), 0, -4)
					core.registered_nodes["redalert:monitor"].on_rightclick(mon, core.get_node(mon), player)
					core.after(2, function() shot("redalert_cam_monitorwin", function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
				end) end)
			end)
		end)
	end)
end)
