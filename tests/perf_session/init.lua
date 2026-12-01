-- Probe: what costs time in a fresh world? Phases: spawn, jungle, village. Per phase: server step times + the Lua profiler's top consumers (per mod/function).
-- Needs profiler.load = true (set in dev.conf by the caller) and a real client "tester" (the client is part of the load).
local P = "[PERF_SESSION] "
local function log(s) core.log("action", P .. s) end
local PHASE_SECS = 30
local steps, sum, mx, over, measuring = 0, 0, 0, 0, false
core.register_globalstep(function(dtime)
	if not measuring then return end
	steps = steps + 1; sum = sum + dtime; if dtime > mx then mx = dtime end
	if dtime > 0.1 then over = over + 1 end
end)
local function counts()
	local n, kinds = 0, {}
	for _, e in pairs(core.luaentities) do n = n + 1; kinds[e.name] = (kinds[e.name] or 0) + 1 end
	local t = {}
	for k, v in pairs(kinds) do t[#t + 1] = { k, v } end
	table.sort(t, function(a, b) return a[2] > b[2] end)
	local s = {}
	for i = 1, math.min(6, #t) do s[#s + 1] = t[i][1] .. "=" .. t[i][2] end
	return n, table.concat(s, " ")
end
local function report(label)
	measuring = false
	local avg = steps > 0 and sum / steps or 0
	local n, kinds = counts()
	log(string.format("%s: %.1f steps/s avg_step_ms=%.1f max_step_ms=%.0f slow(>100ms)=%d entities=%d [%s]", label, steps / PHASE_SECS, avg * 1000, mx * 1000, over, n, kinds))
	local prof = core.registered_chatcommands["profiler"]
	local ok, msg = prof.func("perf", "save json")
	local path = type(msg) == "string" and msg:match("(/%S+%.json)") or nil
	local f = path and io.open(path, "r")
	if not f then log(label .. ": no profiler data (" .. tostring(msg) .. ")") return end
	local data = core.parse_json(f:read("*a")); f:close()
	local rows, total, bymod = {}, 0, {}
	for mod, st in pairs(data or {}) do
		if mod ~= "??" then
			for what, v in pairs(st.instruments or {}) do
				local t = v.time_all or 0
				rows[#rows + 1] = { k = mod .. " " .. what, t = t, c = v.samples }
				total = total + t; bymod[mod] = (bymod[mod] or 0) + t
			end
		end
	end
	table.sort(rows, function(a, b) return a.t > b.t end)
	local mods = {}
	for m, t in pairs(bymod) do mods[#mods + 1] = { m, t } end
	table.sort(mods, function(a, b) return a[2] > b[2] end)
	log(string.format("%s: Lua total %.0f ms of %d ms wall (%.1f%% of one thread)", label, total / 1000, PHASE_SECS * 1000, total / 1000 / (PHASE_SECS * 10)))
	for i = 1, math.min(6, #mods) do log(string.format("%s:  MOD %s %.0f ms", label, mods[i][1], mods[i][2] / 1000)) end
	for i = 1, math.min(10, #rows) do log(string.format("%s:  TOP %s %.0f ms calls=%s", label, rows[i].k, rows[i].t / 1000, tostring(rows[i].c))) end
end
local function measure(label, next)
	core.registered_chatcommands["profiler"].func("perf", "reset")
	steps, sum, mx, over, measuring = 0, 0, 0, 0, true
	core.after(PHASE_SECS, function() report(label); next() end)
end

local function teleport_and_wait(player, pos, then_)
	local p1, p2 = vector.offset(pos, -64, -48, -64), vector.offset(pos, 64, 48, 64)
	player:set_pos(vector.offset(pos, 0, 40, 0))
	core.emerge_area(p1, p2, function(_, _, remaining)
		if remaining ~= 0 then return end
		-- put the player on the ground
		local y = pos.y
		for yy = pos.y + 60, pos.y - 60, -1 do
			local nd = core.get_node({ x = pos.x, y = yy, z = pos.z })
			if nd.name ~= "air" and nd.name ~= "ignore" and not core.registered_nodes[nd.name].walkable == false then y = yy + 1; break end
		end
		player:set_pos({ x = pos.x, y = y, z = pos.z })
		log("arrived at " .. core.pos_to_string(vector.round(player:get_pos())))
		core.after(8, then_)   -- let things settle (chunks, mobs, client meshes)
	end)
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, maphack = true })
	core.after(10, function()
		log("start at " .. core.pos_to_string(vector.round(player:get_pos())))
		measure("A spawn", function()
			local here = player:get_pos()
			mcl_biome_dispatch.locate_biome_near(here, { "#is_jungle" }, 6400, 32, 64, function(v)
				log("jungle search: " .. tostring(v and core.pos_to_string(v)))
				if not v then return log("SCENARIO_ABORT no jungle") end
				teleport_and_wait(player, v, function()
					measure("B jungle", function()
						mcl_biome_dispatch.locate_structure_near(player:get_pos(), "mcl_villages:village_plains", 96, function(w)
							log("village search: " .. tostring(w and core.pos_to_string(w)))
							if not w then
								log("NOTE no plains village near the jungle; other kinds not tried")
								log("SCENARIO_DONE"); return core.request_shutdown("done")
							end
							teleport_and_wait(player, w, function()
								measure("C village", function() log("SCENARIO_DONE"); core.request_shutdown("done") end)
							end)
						end)
					end)
				end)
			end)
		end)
	end)
end)
