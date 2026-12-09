-- Villager CPU profiler (setting pop_sim_perf = 1: on_step only = true cost; 2: every own villager function wrapped = breakdown, inclusive times).
-- Every 10 s logs [POP_PERF]: villagers, schedules, on_step calls/s, us per call, share of one 50 ms server step per second of villager work, top functions.
local mode = tonumber(core.settings:get("pop_sim_perf")) or 0
if mode == 0 then return end
local now = core.get_us_time
local stat = {}
local function wrap(def, name, key)
	local f = def[name]
	if type(f) ~= "function" then return end
	def[name] = function(...)
		local t = now()
		local a, b, c, d = f(...)
		local s = stat[key or name]
		if not s then s = { us = 0, n = 0 }; stat[key or name] = s end
		s.us = s.us + (now() - t); s.n = s.n + 1
		return a, b, c, d
	end
end
core.register_on_mods_loaded(function()
	local def = core.registered_entities["mobs_mc:villager"]
	wrap(def, "on_step")
	if mode == 3 then -- the generic mob step only (parts of mcl_mobs on_step)
		for _, k in ipairs({ "check_despawn", "update_mob_caps", "check_proto_chunk", "should_drive", "check_jockey_status", "check_fall_damage", "check_dying",
			"ai_step", "run_ai", "check_head_swivel", "check_item_pickup", "check_particlespawners", "check_standin", "drive", "expel_underwater_drivers",
			"halt_in_tracks", "motion_step", "movement_step", "navigation_step", "post_motion_step", "pre_motion_step", "rotate_step", "run_targeting_rules",
			"set_animation_speed", "update_timers", "mob_sound" }) do wrap(def, k) end
	end
	if mode == 2 then
		local names = {}
		for k, v in pairs(def) do if type(v) == "function" and k ~= "on_step" and k ~= "get_staticdata" then names[#names + 1] = k end end
		for _, k in ipairs({ "run_ai", "ai_step", "schedule", "run_sensor", "step_sensing", "do_custom", "do_navigate", "gopath", "check_timer", "target_visible" }) do
			if def[k] then names[#names + 1] = k end
		end
		local seen = {}
		for _, k in ipairs(names) do if not seen[k] then seen[k] = true; wrap(def, k) end end
	end
end)
local t0, last_step, maxstep, steps = now(), now(), 0, 0
core.register_globalstep(function()
	local t = now(); local d = t - last_step; last_step = t; steps = steps + 1
	if d > maxstep then maxstep = d end
	if t - t0 < 10e6 then return end
	local secs = (t - t0) / 1e6
	local n, sched = 0, {}
	for _, e in pairs(core.luaentities) do
		if e.name == "mobs_mc:villager" and e.object:get_pos() then n = n + 1; sched[e._schedule_name or "?"] = (sched[e._schedule_name or "?"] or 0) + 1 end
	end
	local st = stat.on_step or { us = 0, n = 0 }
	local sl = {}
	for k, v in pairs(sched) do sl[#sl + 1] = k .. "=" .. v end
	table.sort(sl)
	core.log("action", ("[POP_PERF] mode=%d villagers=%d (%s): on_step %.0f calls/s, %.0f us/call = %.2f ms of villager work per server step (server step avg %.1f ms, max %.1f ms)")
		:format(mode, n, table.concat(sl, " "), st.n / secs, st.n > 0 and st.us / st.n or 0, st.us / 1000 / math.max(steps, 1), 1000 * secs / math.max(steps, 1), maxstep / 1000))
	if mode >= 2 then
		local rows = {}
		for k, v in pairs(stat) do if k ~= "on_step" then rows[#rows + 1] = { k, v } end end
		table.sort(rows, function(a, b) return a[2].us > b[2].us end)
		local out = {}
		for i = 1, math.min(10, #rows) do out[#out + 1] = ("%s %.1fms/s n=%d/s %.0fus"):format(rows[i][1], rows[i][2].us / 1000 / secs, rows[i][2].n / secs, rows[i][2].us / rows[i][2].n) end
		core.log("action", "[POP_PERF] top: " .. table.concat(out, " | "))
	end
	stat = {}; t0 = t; steps = 0; maxstep = 0
end)
