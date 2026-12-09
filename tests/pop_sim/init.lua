-- Villager simulation: a real generated village, the schedule driven through day phases, every villager sampled 4x/s.
-- Events logged with the villager's last seconds (timeline): DAMAGE (with reason), STUCK (wants to move, does not), JUMPY (many jumps on the spot),
-- JERK (moved more than its speed explains = teleports, e.g. our spacing nudge), TRAPPED (roofed spot for a long time).
-- Needs dev.conf mg_name = v7 (temporary). No client interaction: the tester only keeps the area loaded.
dofile(core.get_modpath(core.get_current_modname()) .. "/perf.lua")
dofile(core.get_modpath(core.get_current_modname()) .. "/hops.lua")
local P = "[POP_SIM] "
local function log(s) core.log("action", P .. s) end
local SAMPLE = 0.25
local RING = 24
local ALL = { { 0.40, "work" }, { 0.55, "social" }, { 0.70, "idle" }, { 0.85, "sleep" }, { 0.40, "work2" }, { 0.55, "social2" } }
local PHASES = {}
for i = 1, tonumber(core.settings:get("pop_sim_n")) or #ALL do PHASES[i] = ALL[i] end   -- pop_sim_first = start index
-- pop_sim_phases = 1,4,5 : only these entries of ALL (e.g. a day to claim jobs, the night, the morning)
local pick = core.settings:get("pop_sim_phases")
if pick then PHASES = {}; for i in pick:gmatch("%d+") do PHASES[#PHASES + 1] = ALL[tonumber(i)] end end
local PHASE_SECS = tonumber(core.settings:get("pop_sim_phase_secs")) or 45
local rings, last, ev, dumps = {}, {}, {}, {}
local function villagers()
	local out = {}
	for _, e in pairs(core.luaentities) do
		if e.name == "mobs_mc:villager" and e.object:get_pos() then out[#out + 1] = e end
	end
	return out
end
local function id(e) return (e.nametag or "?"):gsub("\n.*", "") end
local function count(kind, e)
	ev[kind] = (ev[kind] or 0) + 1
end
local function detail(e)
	local p = e.object:get_pos()
	local out = {}
	local w = e.waypoints
	out[#out + 1] = string.format("waypoints=%s first=%s stupid=%s goal=%s", w and #w or "nil", w and w[1] and core.pos_to_string(vector.new(w[1].x or 0, w[1].y or 0, w[1].z or 0)) or "-",
		e.stupid_target and core.pos_to_string(e.stupid_target) or "-", e.movement_goal and tostring(e.movement_goal) or "-")
	local nw = w and w[#w]
	out[#out + 1] = string.format("NEXT waypoint=%s class=%s goal=%s target=%s", nw and core.pos_to_string(vector.new(nw.x, nw.y, nw.z), 2) or "-", nw and tostring(nw.class) or "-", tostring(e.movement_goal),
		e.movement_target and core.pos_to_string(vector.new(e.movement_target.x, e.movement_target.y, e.movement_target.z), 2) or "-")
	local c0 = vector.round(p)
	for dx = -2, 2 do for dz = -2, 2 do for dy = -1, 2 do
		local np = vector.new(c0.x + dx, c0.y + dy, c0.z + dz)
		local nn = core.get_node(np).name
		if core.get_item_group(nn, "door") ~= 0 then
			local rp
			if mcl_levelgen and mcl_levelgen.levelgen_enabled and mcl_levelgen.is_regeneration_possible then
				local x, y, z, dim = mcl_levelgen.conv_pos_dimension(np)
				rp = mcl_levelgen.is_regeneration_possible(dim, x, y, z)
			end
			local dm = core.get_meta(np)
			out[#out + 1] = string.format("DOOR %s %s param2=%d is_open=%d is_mirrored=%d open=%s", core.pos_to_string(np), nn, core.get_node(np).param2, dm:get_int("is_open"), dm:get_int("is_mirrored"), tostring(mcl_doors.is_open(np)))
		end
	end end end
	out[#out + 1] = string.format("collisionbox=%s", core.serialize(e.object:get_properties().collisionbox))
	local c = vector.round(p)
	for dy = 2, 0, -1 do
		local row = {}
		for dz = -1, 1 do
			for dx = -1, 1 do
				local n = core.get_node(vector.new(c.x + dx, c.y + dy, c.z + dz)).name:gsub("^mcl_[%w]+:", "")
				row[#row + 1] = n
			end
			row[#row + 1] = "|"
		end
		out[#out + 1] = string.format("y%+d (x-1..x+1 per z-1,0,+1): %s", dy, table.concat(row, " "))
	end
	out[#out + 1] = string.format("cell=%s", core.pos_to_string(c))
	return out
end
local function dump(kind, e, why)
	count(kind, e)
	local key = kind .. id(e)
	dumps[key] = (dumps[key] or 0) + 1
	if dumps[key] > 2 then return end
	log(string.format("EVENT %s %s %s", kind, id(e), why or ""))
	for _, s in ipairs(rings[e] or {}) do log("   " .. s) end
	if kind == "STUCK" and e._active_activity == "_wandering_to_job_site" and e._job_site then -- why does the hop toward a far job site not start?
		local p, j = e.object:get_pos(), e._job_site
		local dir = vector.direction(p, j)
		local hits, restr, walk = 0, 0, 0
		for _ = 1, 100 do
			local d = e:random_node_direction(15, 7, dir, math.pi / 2)
			if d then
				local q = vector.add(p, d)
				if e:node_in_restriction(q) then restr = restr + 1; if e:gwp_classify_for_movement(q) == "WALKABLE" then walk = walk + 1 end end
			end
		end
		local sess = e._navigation_session
		log(string.format("   PROBE hop targets (100 draws): in restriction %d, walkable %d | session=%s pathfinding_context=%s waypoints=%s path_requested=%s | restriction=%s | speed=%s",
			restr, walk, tostring(sess ~= nil), tostring(e.pathfinding_context ~= nil), tostring(e.waypoints and #e.waypoints), tostring(sess and sess.path_requested), tostring(e.restriction ~= nil), tostring(e.movement_speed)))
		local real = e:target_in_direction(p, 15, 7, dir, math.pi / 2)
		log("   PROBE target_in_direction now = " .. tostring(real and core.pos_to_string(real)))
	end
	if kind == "JUMPY" or kind == "STUCK" or kind == "TRAPPED" or kind == "DAMAGE" then for _, s in ipairs(detail(e)) do log("   DETAIL " .. s) end end
end
-- JAM: third jump in 6 s without getting 1 block away. Logged at that moment: route, destination, doors, and the blocks the body touches.
local jam_state, jams = {}, {}
local function fmt(p) return p and string.format("%.2f,%.2f,%.2f", p.x, p.y, p.z) or "-" end
local function jam(e, p)
	local n = jams[e] or 0
	if n >= 2 then return end
	jams[e] = n + 1
	count("JAM", e)
	log(string.format("JAM %s pos=%s act=%s goal=%s target=%s yaw=%.2f", id(e), fmt(p), tostring(e._active_activity), tostring(e.movement_goal), fmt(e.movement_target), e.object:get_yaw()))
	local w = e.waypoints or {}
	for i = #w, math.max(1, #w - 5), -1 do log(string.format("   JAM route %s class=%s", fmt(w[i]), tostring(w[i].class))) end
	log(string.format("   JAM route length %d, last (destination) %s, job=%s bed=%s", #w, fmt(w[1]), fmt(e._jobsite), fmt(e._bed)))
	local b = e.object:get_properties().collisionbox
	local lo, hi = vector.offset(p, b[1] - 0.06, b[2] + 0.05, b[3] - 0.06), vector.offset(p, b[4] + 0.06, b[5], b[6] + 0.06)
	for x = math.floor(lo.x + 0.5), math.floor(hi.x + 0.5) do for y = math.floor(lo.y + 0.5), math.floor(hi.y + 0.5) do for z = math.floor(lo.z + 0.5), math.floor(hi.z + 0.5) do
		local q = vector.new(x, y, z)
		local node = core.get_node(q)
		for _, bx in ipairs(core.get_node_boxes("collision_box", q) or {}) do
			if core.registered_nodes[node.name].walkable and x + bx[1] < hi.x and x + bx[4] > lo.x and y + bx[2] < hi.y and y + bx[5] > lo.y and z + bx[3] < hi.z and z + bx[6] > lo.z then
				local extra = core.get_item_group(node.name, "door") ~= 0 and (" is_open=" .. core.get_meta(q):get_int("is_open")) or ""
				log(string.format("   JAM touches %s %s p2=%d box x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f%s", core.pos_to_string(q), node.name, node.param2,
					x + bx[1], x + bx[4], y + bx[2], y + bx[5], z + bx[3], z + bx[6], extra))
			end
		end
	end end end
end
core.register_globalstep(function()
	local now = core.get_us_time() / 1e6
	for _, e in ipairs(villagers()) do
		local p, v = e.object:get_pos(), e.object:get_velocity()
		local s = jam_state[e] or { n = 0 }; jam_state[e] = s
		if v.y > 3 and not s.up then
			if s.n == 0 or now - s.t > 6 or vector.distance(p, s.p) > 1 then s.n, s.t, s.p = 0, now, p end
			s.n = s.n + 1
			if s.n == 3 then jam(e, p); s.n = 0 end
		end
		s.up = v.y > 3
	end
end)

mcl_damage.register_on_damage(function(obj, damage, reason)
	local e = obj:get_luaentity()
	if e and e.name == "mobs_mc:villager" then
		local src = reason and (reason.type or "?") or "?"
		dump("DAMAGE", e, string.format("type=%s dmg=%.1f hp=%.1f src=%s", src, damage, e.health or -1, tostring(reason and reason.source and reason.source.name)))
	end
end)

local function roofed(pos)
	for dy = 2, 4 do
		local n = core.get_node_or_nil(vector.offset(pos, 0, dy, 0))
		local d = n and core.registered_nodes[n.name]
		if d and d.walkable then return true end
	end
	return false
end

local phase_name = "start"
local t = 0
core.register_globalstep(function(dtime)
	t = t + dtime
	if t < SAMPLE then return end
	local dt = t; t = 0
	for _, e in ipairs(villagers()) do
		local p, v = e.object:get_pos(), e.object:get_velocity()
		local prev = last[e]
		local hspeed = math.sqrt(v.x * v.x + v.z * v.z)
		local nav = (e.is_navigating and e:is_navigating()) and true or false
		local line = string.format("t=%.1f %s pos=%.2f,%.2f,%.2f v=%.2f,%.2f,%.2f hp=%d act=%s nav=%s roof=%s", core.get_gametime() % 10000, phase_name, p.x, p.y, p.z, v.x, v.y, v.z,
			e.health or -1, tostring(e._active_activity), tostring(nav), tostring(roofed(p)))
		do -- the job site facts that decide a "wandering to job site" stall: distance, phase value, session state, route length
			local j = e._job_site
			line = line .. string.format(" job=%s jd=%s phase=%s wt=%s route=%s", j and string.format("%d,%d,%d", j.x, j.y, j.z) or "-", j and string.format("%.1f/%.1f", math.sqrt((j.x - p.x) ^ 2 + (j.z - p.z) ^ 2), j.y - p.y) or "-",
				tostring(e._wandering_to_job_site), tostring(e._wander_time and math.floor(e._wander_time)), tostring(e.waypoints and #e.waypoints))
		end
		local r = rings[e] or {}; rings[e] = r
		r[#r + 1] = line; if #r > RING then table.remove(r, 1) end
		local s = prev or { stuck = 0, jumps = 0, jt = 0, roof = 0, spawn = p }
		last[e] = s
		if prev and prev.p then
			local moved = math.sqrt((p.x - prev.p.x) ^ 2 + (p.z - prev.p.z) ^ 2)
			local expect = math.sqrt(prev.v.x ^ 2 + prev.v.z ^ 2) * dt + 0.15
			if moved > expect + 0.25 and moved < 3 then dump("JERK", e, string.format("moved %.2f, speed explains %.2f", moved, expect)) end
		end
		local wants = nav or (e._active_activity and e._active_activity ~= "_villager_sleeping" and e._active_activity ~= "stand")
		if wants and not e.driver and not e._villager_sleeping and hspeed < 0.1 then s.stuck = s.stuck + dt else s.stuck = 0 end
		if s.stuck >= 6 and not s.stuck_logged then s.stuck_logged = true; dump("STUCK", e, "6 s without moving while active") end
		if s.stuck == 0 then s.stuck_logged = nil end
		if prev and prev.v.y < 1 and v.y > 3 then s.jumps = s.jumps + 1; if s.jumps == 1 then s.jt = 0; s.jp = p end end
		s.jt = s.jt + dt
		if s.jt > 8 then s.jumps = 0 end
		if s.jumps >= 5 then
			local moved = s.jp and math.sqrt((p.x - s.jp.x) ^ 2 + (p.z - s.jp.z) ^ 2) or 99
			if moved < 0.6 then dump("JUMPY", e, "5 jumps in 8 s while moving < 0.6 m") end
			s.jumps = 0
		end
		if roofed(p) and not e._villager_sleeping then s.roof = s.roof + dt else s.roof = 0 end
		if s.roof >= 40 and not s.roof_logged then s.roof_logged = true; dump("TRAPPED", e, "40 s under a roof while awake") end
		s.p, s.v = p, v
	end
end)

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, noclip = true, maphack = true })
	player:set_properties({ pointable = false })
	core.after(10, function()
		if core.settings:get("pop_sim_bellcheck") == "false" then populations.bell_check_enabled = false end
		local here = player:get_pos()
		local function go(w)
			log("village at " .. core.pos_to_string(w))
			local p1, p2 = vector.offset(w, -112, -48, -112), vector.offset(w, 112, 48, 112)
			player:set_pos(vector.offset(w, 0, core.settings:get("pop_sim_pos") and 2 or 30, 0))
			log("after set_pos: " .. core.pos_to_string(vector.round(player:get_pos())))
			core.after(1, function() log("1 s later: " .. core.pos_to_string(vector.round(player:get_pos()))) end)
			core.after(4, function() log("4 s later: " .. core.pos_to_string(vector.round(player:get_pos()))) end)
			core.emerge_area(p1, p2, function(_, _, remaining)
				if remaining ~= 0 then return end
				if core.settings:get("pop_sim_forceload") then
					local n = 0
					for dx = -96, 96, 16 do for dz = -96, 96, 16 do for dy = -16, 16, 16 do
						if core.forceload_block(vector.offset(w, dx, dy, dz), true) then n = n + 1 end
					end end end
					log("forceloaded blocks: " .. n)
				end
				core.after(8, function()
					local vs = villagers()
					do
						local beds = core.find_nodes_in_area(vector.subtract(w, 150), vector.add(w, 150), { "group:bed" })
						log("beds within 150: " .. #beds .. " (a bed node is one half: villagers expected ~" .. math.floor(#beds / 2) .. ")")
						local kinds, n = {}, 0
						for _, o in ipairs(core.get_objects_inside_radius(w, 150)) do local en = o:get_luaentity(); local k = en and en.name or (o:is_player() and "player" or "?"); kinds[k] = (kinds[k] or 0) + 1; n = n + 1 end
						local ks = {} for k, c in pairs(kinds) do ks[#ks + 1] = k .. "=" .. c end table.sort(ks)
						log("objects within 150 of the target: " .. n .. " " .. table.concat(ks, " "):sub(1, 400))
						log("node at target: " .. core.get_node(w).name .. ", player at " .. core.pos_to_string(vector.round(player:get_pos())))
						local bells = core.find_nodes_in_area(vector.subtract(w, 80), vector.add(w, 80), { "group:bell" })
						log("bells within 80: " .. #bells .. (bells[1] and (" first " .. core.pos_to_string(bells[1])) or ""))
					end
					if core.settings:get("pop_sim_slice") then
						-- vertical slice along z at the target x: rows = y (top down), columns = z from -12 to +12 around the target; # solid, . air, ~ liquid, B bell, D door
						local bx = math.floor(w.x + 0.5)
						for y = math.floor(w.y) + 24, math.floor(w.y) - 8, -1 do
							local row = {}
							for dz = -12, 12 do
								local nn = core.get_node({ x = bx, y = y, z = math.floor(w.z + 0.5) + dz }).name
								local d = core.registered_nodes[nn]
								row[#row + 1] = nn == "air" and "." or (nn:find("bell") and "B" or (core.get_item_group(nn, "door") ~= 0 and "D" or (d and d.liquidtype ~= "none" and "~" or (d and d.walkable and "#" or "+"))))
							end
							log(string.format("SLICE y=%3d %s", y, table.concat(row)))
						end
					end
					do
						local n = tonumber(core.settings:get("pop_sim_spawn")) or 0
						for k = 1, n do core.add_entity(vector.offset(w, (k - 2) * 1.2, 0.5, 0), "mobs_mc:villager") end
					end
					local bells0 = core.find_nodes_in_area(vector.subtract(w, 80), vector.add(w, 80), { "group:bell" })
					log("villagers: " .. #vs)
					for _, e in ipairs(vs) do
						local p = e.object:get_pos()
						local bell = bells0[1]
						local reach = "no bell"
						if bell then
							local from = vector.round(p)
							local path = core.find_path(from, vector.offset(bell, 0, 0, 1), 250, 1, 3, "A*_noprefetch") or core.find_path(from, vector.offset(bell, 1, 0, 0), 250, 1, 3, "A*_noprefetch") or core.find_path(from, vector.offset(bell, 0, 0, -1), 250, 1, 3, "A*_noprefetch")
							reach = path and ("path " .. #path) or "NO PATH to bell (jump 1, drop 3)"
						end
						log(string.format("START %-18s pos=%.1f,%.1f,%.1f bell=%s act=%s hp=%d kid=%s reach=%s", id(e), p.x, p.y, p.z, e._bell and core.pos_to_string(e._bell) or "-", tostring(e._active_activity), e.health or -1, tostring(e.child), reach))
					end
					if #vs == 0 then log("NOTE no villagers (not spawned yet?)") end
					local i = (tonumber(core.settings:get("pop_sim_first")) or 1) - 1
					local function nextphase()
						i = i + 1
						local ph = PHASES[i]
						if not ph then
							local keys = {}
							for k, c in pairs(ev) do keys[#keys + 1] = k .. "=" .. c end
							table.sort(keys)
							local trapped, wanderers = 0, 0
							for _, e in ipairs(villagers()) do
								local b, p = e._bell, e.object:get_pos()
								if e._active_activity == "_wander_to_bell" then wanderers = wanderers + 1 end
								if b and e._active_activity == "_wander_to_bell" and b.y - p.y > 8 and math.sqrt((b.x - p.x) ^ 2 + (b.z - p.z) ^ 2) < 14 then trapped = trapped + 1 end
								log(string.format("AT_END %-16s dy_to_bell=%s act=%s", id(e), b and string.format("%.0f", b.y - p.y) or "-", tostring(e._active_activity)))
							end
							log("BELL_TRAP wandering_to_bell=" .. wanderers .. " at_cliff_foot=" .. trapped)
							log("SUMMARY hops_dropped=" .. tostring(populations.hops_dropped) .. " villagers=" .. #villagers() .. " events: " .. table.concat(keys, " "))
							local st = populations.spacing_stats
							log("SPACING tried=" .. st.tried .. " moved=" .. st.moved)
				log("FIXES unstuck=" .. populations.unstuck)
							log("SCENARIO_DONE"); return core.request_shutdown("done")
						end
						phase_name = ph[2]; core.set_timeofday(ph[1])
						log(string.format("PHASE %s tod=%.2f villagers=%d", ph[2], ph[1], #villagers()))
						core.after(PHASE_SECS, nextphase)
					end
					nextphase()
				end)
			end)
		end
		local fixed = core.settings:get("pop_sim_pos")
		if fixed then
			local x, y, z = fixed:match("([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)")
			return go(vector.new(tonumber(x), tonumber(y), tonumber(z)))
		end
		mcl_biome_dispatch.locate_structure_near(here, "mcl_villages:village_" .. (core.settings:get("pop_sim_type") or "plains"), tonumber(core.settings:get("pop_sim_range")) or 96, function(w)
			if w then return go(w) end
			log("NOTE no village of that type near spawn"); log("SCENARIO_ABORT")
		end)
	end)
end)
