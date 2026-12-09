-- Frame-time rig (singleplayer): the player is carried on the same circle through a forest while MangoHud records the client's frames.
-- The server side is timed here: step lengths and the time in every ABM, LBM, globalstep and entity step. Run with tools/perf_frames.sh.
local function log(s) core.log("action", "[PERF] " .. s) end
-- perf_fly_here = true: circle the spot the player is saved at (a copied village) instead of looking for a forest
local HERE = core.settings:get_bool("perf_fly_here")
local R, SPEED, SECS = HERE and 20 or 60, HERE and 4 or 6, 70
local measuring = false
local spent, calls, worst = {}, {}, {}
local function timed(label, fn)
	return function(...)
		if not measuring then return fn(...) end
		local t = core.get_us_time()
		local a, b, c = fn(...)
		t = core.get_us_time() - t
		spent[label] = (spent[label] or 0) + t
		calls[label] = (calls[label] or 0) + 1
		worst[label] = math.max(worst[label] or 0, t)
		return a, b, c
	end
end
core.register_on_mods_loaded(function()
	for _, abm in ipairs(core.registered_abms) do abm.action = timed("abm " .. (abm.label or abm.mod_origin or "?"), abm.action) end
	for _, lbm in ipairs(core.registered_lbms) do
		if lbm.action then lbm.action = timed("lbm " .. lbm.name, lbm.action) end
		if lbm.bulk_action then lbm.bulk_action = timed("lbm " .. lbm.name, lbm.bulk_action) end
	end
	for i, fn in ipairs(core.registered_globalsteps) do
		local src = debug.getinfo(fn, "S").short_src:match("mods[/\\](.*)$") or "?"
		core.registered_globalsteps[i] = timed("globalstep " .. src .. ":" .. debug.getinfo(fn, "S").linedefined, fn)
	end
	for name, def in pairs(core.registered_entities) do
		if def.on_step then def.on_step = timed("entity " .. name, def.on_step) end
	end
end)
core.register_entity("perf_fly:seat", {
	initial_properties = { visual = "cube", is_visible = false, static_save = false, pointable = false },
})
local steps = {}
core.register_globalstep(function(dtime) if measuring then steps[#steps + 1] = dtime end end)

local function forest()
	for r = 0, 40 do
		for dx = -r, r do for dz = -r, r do
			local p = { x = dx * 64, y = 16, z = dz * 64 }
			local d = core.get_biome_data(p)
			if d and core.get_biome_name(d.biome) == "Forest" then return p end
		end end
	end
	return { x = 0, y = 16, z = 0 }
end

-- perf_fly_still = true: no flight, two fixed views of the saved spot with a frozen sun and no mobs, for before/after pictures
local STILL = core.settings:get_bool("perf_fly_still")
local function stills(player)
	local c = player:get_pos()
	core.settings:set("time_speed", "0")
	local views = { { "street", 0, 0.5, 0.25 }, { "roofs", 2, 7, 0.55 } } -- name, turn, height, pitch
	local function view(i)
		local v = views[i]
		if not v then return log("DONE") end
		player:set_pos(vector.offset(c, 0, v[3], 0))
		player:set_look_horizontal(v[2]); player:set_look_vertical(v[4])
		core.set_timeofday(0.4)
		core.after(8, function()
			for obj in core.objects_inside_radius(c, 200) do
				if not obj:is_player() then obj:remove() end
			end
			core.after(2, function() log("SHOT_READY " .. v[1]) core.after(5, view, i + 1) end)
		end)
	end
	player:set_physics_override({ gravity = 0, speed = 0 })
	core.after(10, view, 1)
end

core.register_on_joinplayer(function(player)
	if STILL then core.set_player_privs(player:get_player_name(), { interact = true, shout = true, fly = true }) return stills(player) end
	core.set_player_privs(player:get_player_name(), { interact = true, shout = true, fly = true })
	local c = HERE and vector.round(player:get_pos()) or forest()
	if not HERE then player:set_pos(vector.new(c.x + R, 60, c.z)) end
	core.set_timeofday(0.4)
	core.emerge_area(vector.new(c.x - R - 60, -16, c.z - R - 60), vector.new(c.x + R + 60, 63, c.z + R + 60), function(_, _, left)
		if left ~= 0 then return end
		core.after(3, function()
			local top = 0
			for a = 0, 63 do
				local x, z = math.floor(c.x + R * math.cos(a / 10)), math.floor(c.z + R * math.sin(a / 10))
				for y = 60, 0, -1 do
					local n = core.get_node({ x = x, y = y, z = z }).name
					if n ~= "air" and n ~= "ignore" then top = math.max(top, y) break end
				end
			end
			if HERE then top = c.y + 3 end -- just over the village's houses, not over its highest block
			local seat = core.add_entity(vector.new(c.x + R, top + 2, c.z), "perf_fly:seat")
			player:set_pos(seat:get_pos())
			player:set_attach(seat, "", vector.zero(), vector.zero())
			player:set_look_vertical(0.2)
			local t = 0
			core.register_globalstep(function(dtime)
				if not seat:get_pos() or t > SECS then return end
				t = t + dtime
				local a = t * SPEED / R
				seat:set_velocity(vector.new(-math.sin(a) * SPEED, 0, math.cos(a) * SPEED))
				player:set_look_horizontal(a)
			end)
			measuring = true
			log("FLIGHT at " .. core.pos_to_string(c) .. " height " .. (top + 2))
			core.after(SECS, function()
				measuring = false
				table.sort(steps)
				local n = #steps
				log(string.format("server steps %d, median %.0f ms, p99 %.0f ms, max %.0f ms", n, steps[math.ceil(n / 2)] * 1000, steps[math.ceil(n * 0.99)] * 1000, steps[n] * 1000))
				local list = {}
				for k, v in pairs(spent) do list[#list + 1] = { k, v } end
				table.sort(list, function(a, b) return a[2] > b[2] end)
				for i = 1, math.min(10, #list) do
					local k = list[i][1]
					log(string.format("cost %6.2f ms/s  worst %5.1f ms  %6d calls  %s", list[i][2] / 1000 / SECS, worst[k] / 1000, calls[k], k))
				end
				log("DONE")
			end)
		end)
	end)
end)
