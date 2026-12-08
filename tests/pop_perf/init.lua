-- ~45 s: N villagers on a flat stone plate, the profiler (perf.lua) logs [POP_PERF] every 10 s.
dofile(core.get_modpath("pop_perf") .. "/perf.lua")
core.register_on_joinplayer(function(p)
	if p:get_player_name() ~= "tester" then return end
	core.after(12, function()
		local n = tonumber(core.settings:get("pop_perf_n")) or 30
		core.set_timeofday(tonumber(core.settings:get("pop_perf_time")) or 0.55)
		local base = vector.offset(vector.round(p:get_pos()), 0, 20, 0)
		for x = -12, 12 do for z = -12, 12 do for y = 0, 4 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
		local far = tonumber(core.settings:get("pop_perf_far")) -- player this many blocks away from the villagers (0/nil = near)
		if far and far > 0 then core.load_area(vector.offset(base, -12, -3, -12 - far), vector.offset(base, 12, 8, 12)); p:set_pos(vector.offset(base, 0, 2, -12 - far)) else p:set_pos(vector.offset(base, 0, 2, -10)) end


		for i = 1, n do core.add_entity(vector.offset(base, (i % 10) - 5, 1, math.floor(i / 10) * 2 - 3), "mobs_mc:villager") end
		-- movement check: average horizontal distance walked per villager per 10 s (LOD must not make them stand still or race)
		local last, walked, t0 = {}, 0, 0
		core.register_globalstep(function(dt)
			t0 = t0 + dt
			for _, e in pairs(core.luaentities) do
				if e.name == "mobs_mc:villager" and e.object:get_pos() then
					local q = e.object:get_pos(); local o = last[e]
					if o then walked = walked + math.hypot(q.x - o.x, q.z - o.z) end
					last[e] = q
				end
			end
			if t0 >= 10 then core.log("action", ("[POP_PERF] moved %.1f blocks per villager in %.0f s"):format(walked / n, t0)); t0, walked = 0, 0 end
		end)
		core.after(48, function() core.log("action", "[POP_PERF] done"); core.request_shutdown() end)
	end)
end)
