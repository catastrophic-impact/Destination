-- Villager lab on the FLAT world: situations built by hand, measured, A/B with our spacing code on/off.
-- scenario (setting pop_lab_scen): crowd | cliff | house.   pop_lab_spacing = false switches populations/spacing.lua off.
local P = "[POP_LAB] "
local function log(s) core.log("action", P .. s) end
local SCEN = core.settings:get("pop_lab_scen") or "crowd"
local SPACING = core.settings:get_bool("pop_lab_spacing", true)
local SECS = tonumber(core.settings:get("pop_lab_secs")) or 60

local function ground(x, z)
	for y = 60, -10, -1 do
		local n = core.get_node({ x = x, y = y, z = z }).name
		if n ~= "air" and n ~= "ignore" then return y end
	end
end
local function fill(p1, p2, name, param2)
	for x = p1.x, p2.x do for y = p1.y, p2.y do for z = p1.z, p2.z do core.set_node({ x = x, y = y, z = z }, { name = name, param2 = param2 or 0 }) end end end
end
local function villagers()
	local out = {}
	for _, e in pairs(core.luaentities) do if e.name == "mobs_mc:villager" and e.object:get_pos() then out[#out + 1] = e end end
	return out
end

-- Recorder: per villager ring of samples; events with timeline. Same events as pop_sim but with a correct 'jumpy' (jumps while barely moving).
local rings, last, ev, dumps = {}, {}, {}, {}
local function dump(kind, e, why)
	ev[kind] = (ev[kind] or 0) + 1
	local key = kind .. tostring(e)
	dumps[key] = (dumps[key] or 0) + 1
	if dumps[key] > 1 then return end
	log("EVENT " .. kind .. " " .. (e.nametag or "?"):gsub("\n.*", "") .. " " .. (why or ""))
	for _, s in ipairs(rings[e] or {}) do log("   " .. s) end
end
mcl_damage.register_on_damage(function(obj, damage, reason)
	local e = obj:get_luaentity()
	if e and e.name == "mobs_mc:villager" then dump("DAMAGE", e, string.format("type=%s dmg=%.1f hp=%.1f", reason and reason.type or "?", damage, e.health or -1)) end
end)
local stat = { samples = 0, close_samples = 0, maxspeed = 0, jerk = 0, jerk_sum = 0 }
local t = 0
core.register_globalstep(function(dtime)
	t = t + dtime
	if t < 0.25 then return end
	local dt = t; t = 0
	local vs = villagers()
	for _, e in ipairs(vs) do
		local p, v = e.object:get_pos(), e.object:get_velocity()
		local hs = math.sqrt(v.x * v.x + v.z * v.z)
		local r = rings[e] or {}; rings[e] = r
		r[#r + 1] = string.format("%.2f,%.2f,%.2f v=%.1f,%.1f,%.1f hp=%d act=%s", p.x, p.y, p.z, v.x, v.y, v.z, e.health or -1, tostring(e._active_activity))
		if #r > 20 then table.remove(r, 1) end
		local s = last[e] or { hist = {} }; last[e] = s
		if hs > stat.maxspeed and hs < 50 then stat.maxspeed = hs end
		stat.acts = stat.acts or {}; local an = tostring(e._active_activity); stat.acts[an] = (stat.acts[an] or 0) + 1
		if s.p then
			local moved = math.sqrt((p.x - s.p.x) ^ 2 + (p.z - s.p.z) ^ 2)
			local explained = math.sqrt(s.v.x ^ 2 + s.v.z ^ 2) * dt + 0.15
			if moved > explained + 0.2 and moved < 3 then stat.jerk = stat.jerk + 1; stat.jerk_sum = stat.jerk_sum + (moved - explained) end
		end
		-- jumping on the spot: y goes up >3 m/s five times in 8 s while xz moved < 0.6 m
		s.hist[#s.hist + 1] = { t = core.get_gametime() + (os.clock() % 1), p = p, jump = (s.v and s.v.y < 1 and v.y > 3) and 1 or 0 }
		local now = os.clock()
		s.times = s.times or {}
		s.times[#s.times + 1] = { now, p, (s.v and s.v.y < 1 and v.y > 3) and 1 or 0 }
		while #s.times > 0 and now - s.times[1][1] > 8 do table.remove(s.times, 1) end
		local jumps, p0 = 0, s.times[1] and s.times[1][2]
		for _, x in ipairs(s.times) do jumps = jumps + x[3] end
		if jumps >= 5 and p0 and math.sqrt((p.x - p0.x) ^ 2 + (p.z - p0.z) ^ 2) < 0.6 and not s.jlog then s.jlog = true; dump("JUMP_ON_SPOT", e, "5 jumps in 8 s, moved < 0.6 m") end
		if jumps < 5 then s.jlog = nil end
		s.p, s.v = p, v
		while #s.hist > 0 do table.remove(s.hist) end
	end
	stat.samples = stat.samples + #vs
	for i = 1, #vs do for j = i + 1, #vs do
		local a, b = vs[i].object:get_pos(), vs[j].object:get_pos()
		if math.abs(a.y - b.y) < 1.2 and math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) < 1.0 then stat.close_samples = stat.close_samples + 1 end
	end end
end)

local function finish()
	local keys = {}
	for k, c in pairs(ev) do keys[#keys + 1] = k .. "=" .. c end
	table.sort(keys)
	local st = populations.spacing_stats
	log(string.format("RESULT scen=%s spacing=%s villagers=%d secs=%d close_pair_samples=%d (per villager-sample %.3f) jerk_events=%d jerk_total_m=%.1f nudges=%d max_hspeed=%.1f events: %s",
		SCEN, tostring(SPACING), #villagers(), SECS, stat.close_samples, stat.close_samples / math.max(1, stat.samples), stat.jerk, stat.jerk_sum, st.moved, stat.maxspeed, table.concat(keys, " ")))
	for _, e in ipairs(villagers()) do
		local p = e.object:get_pos()
		log(string.format("END %-16s pos=%.1f,%.1f,%.1f act=%s sched=%s bell=%s home=%s hp=%d", (e.nametag or "?"):gsub("\n.*", ""), p.x, p.y, p.z, tostring(e._active_activity), tostring(e._schedule_name),
			e._bell and core.pos_to_string(e._bell) or "-", e._bed and core.pos_to_string(e._bed) or (e._home and core.pos_to_string(e._home) or "-"), e.health or -1))
	end
	for _, e in ipairs(villagers()) do
		local w = e.waypoints
		local nw = w and w[#w]
		log(string.format("NAV %-16s waypoints=%s next=%s goal=%s stupid=%s", (e.nametag or "?"):gsub("\n.*", ""), w and #w or "nil", nw and string.format("%.1f,%.1f,%.1f %s", nw.x, nw.y, nw.z, tostring(nw.class)) or "-", tostring(e.movement_goal), e.stupid_target and "yes" or "-"))
	end
	for _, e in ipairs(villagers()) do
		log("DOORCAP can_open_doors=" .. tostring(e.can_open_doors) .. " gwp_penalties=" .. tostring(e.gwp_penalties and "yes") .. " levelgen=" .. tostring(mcl_levelgen and mcl_levelgen.levelgen_enabled)
			.. " doors_to_close=" .. tostring(e.doors_to_close and #e.doors_to_close))
		local w = e.waypoints
		local nw = w and w[#w]
		if nw and nw.class == "DOOR_WOOD_CLOSED" then
			local dn = vector.new(3, 9, 0)
			log("manual open: before open=" .. tostring(mcl_doors.is_open(dn)))
			local ok, err = pcall(e.gwp_open_and_memorize_door, e, nw, 0.1)
			log("manual open: pcall=" .. tostring(ok) .. " " .. tostring(err) .. " after open=" .. tostring(mcl_doors.is_open(dn)))
		end
	end
	for _, dp in ipairs({ { 2, 9, 0 }, { 3, 9, 0 }, { 3, 10, 0 }, { 4, 9, 0 } }) do
		local pos = vector.new(dp[1], dp[2], dp[3])
		local nn = core.get_node(pos)
		local boxes = core.get_node_boxes("collision_box", pos)
		local t = {}
		for _, b in ipairs(boxes) do t[#t + 1] = string.format("[%.2f %.2f %.2f | %.2f %.2f %.2f]", b[1], b[2], b[3], b[4], b[5], b[6]) end
		log("BOXES " .. core.pos_to_string(pos) .. " " .. nn.name .. " p2=" .. nn.param2 .. " " .. table.concat(t, " "))
	end
	for _, dp in ipairs({ { 3, 9, 0 }, { 3, 10, 0 } }) do
		local n = core.get_node(vector.new(dp[1], dp[2], dp[3]))
		log("NODE " .. core.pos_to_string(vector.new(dp[1], dp[2], dp[3])) .. " " .. n.name .. " param2=" .. n.param2 .. " open=" .. tostring(core.get_item_group(n.name, "door") > 0 and mcl_doors.is_open(vector.new(dp[1], dp[2], dp[3]))))
	end
	local acts = {}
	for k, c in pairs(stat.acts or {}) do acts[#acts + 1] = k .. "=" .. c end
	table.sort(acts); log("ACTIVITIES (samples) " .. table.concat(acts, " "))
	log("SCENARIO_DONE"); core.request_shutdown("done")
end

local scenarios = {}
function scenarios.crowd(player, c, gy)
	-- bell on a post in the middle, 12 villagers around it, social hours
	fill(vector.new(c.x, gy + 1, c.z), vector.new(c.x, gy + 3, c.z), "mcl_core:cobble")
	core.set_node(vector.new(c.x, gy + 4, c.z), { name = "mcl_bells:bell", param2 = 0 })
	if core.settings:get_bool("pop_lab_wall", false) then fill(vector.new(c.x + 2, gy + 1, c.z - 8), vector.new(c.x + 3, gy + 6, c.z + 8), "mcl_core:stone") end   -- a cliff face right beside the bell
	for i = 1, 12 do
		local a = i * 2.4
		local sp = vector.new(c.x + math.cos(a) * 4, gy + 1, c.z + math.sin(a) * 4)
		if core.get_node(sp).name == "air" and core.get_node(vector.offset(sp, 0, 1, 0)).name == "air" then core.add_entity(sp, "mobs_mc:villager") end
	end
	core.set_timeofday(0.55)
	core.after(SECS, finish)
end
function scenarios.cliff(player, c, gy)
	-- an 8 high plateau with a bell on top and NO way up; 6 villagers below, social hours: they want the bell, the route does not exist
	fill(vector.new(c.x + 8, gy + 1, c.z - 8), vector.new(c.x + 20, gy + 4, c.z + 8), "mcl_core:stone")
	core.set_node(vector.new(c.x + 14, gy + 5, c.z), { name = "mcl_bells:bell", param2 = 0 })
	for i = 1, 6 do core.add_entity(vector.new(c.x + 2 + i % 3, gy + 1, c.z - 3 + i), "mobs_mc:villager") end
	core.set_timeofday(0.55)
	core.after(SECS, finish)
end
function scenarios.house(player, c, gy)
	-- a closed 6x6 house (walls 3 high, flat roof, one door on the east side, one window) with 4 villagers inside; a bell outside; social hours
	fill(vector.new(c.x - 3, gy + 1, c.z - 3), vector.new(c.x + 3, gy + 3, c.z + 3), "mcl_core:cobble")
	fill(vector.new(c.x - 2, gy + 1, c.z - 2), vector.new(c.x + 2, gy + 2, c.z + 2), "air")
	core.set_node(vector.new(c.x - 3, gy + 2, c.z), { name = "mcl_core:glass" })
	core.set_node(vector.new(c.x + 3, gy + 1, c.z), { name = "air" }); core.set_node(vector.new(c.x + 3, gy + 2, c.z), { name = "air" })
	-- the door must close the opening (panel across the x axis) and open to the side: try both look directions, keep the one whose CLOSED box is thin in x
	local dpos = vector.new(c.x + 3, gy + 1, c.z)
	for _, yaw in ipairs({ -math.pi / 2, math.pi / 2 }) do
		core.set_node(dpos, { name = "air" }); core.set_node(vector.offset(dpos, 0, 1, 0), { name = "air" })
		player:set_look_horizontal(yaw)
		local door = ItemStack("mcl_doors:door_oak")
		door:get_definition().on_place(door, player, { type = "node", under = vector.offset(dpos, 0, -1, 0), above = dpos })
		local b = core.get_node_boxes("collision_box", dpos)[1]
		log(string.format("door try yaw=%.2f -> %s p2=%d closed box x %.2f..%.2f z %.2f..%.2f", yaw, core.get_node(dpos).name, core.get_node(dpos).param2, b[1], b[4], b[3], b[6]))
		if b[4] - b[1] < 0.3 and b[6] - b[3] > 0.9 then break end
	end
	core.set_node(vector.new(c.x + 10, gy + 1, c.z), { name = "mcl_bells:bell", param2 = 0 })
	for i = 1, tonumber(core.settings:get("pop_lab_n")) or 4 do core.add_entity(vector.new(c.x - 1 + i % 2, gy + 1, c.z - 1 + i % 3), "mobs_mc:villager") end
	core.set_timeofday(0.55)
	core.after(SECS, finish)
	if core.settings:get_bool("pop_lab_trace", false) then
		local k = 0
		local function trace()
			k = k + 1
			for _, e in ipairs(villagers()) do
				local p, v = e.object:get_pos(), e.object:get_velocity()
				local w = e.waypoints; local nw = w and w[#w]
				log(string.format("TRACE t=%.1f pos=%.2f,%.2f,%.2f v=%.2f,%.2f,%.2f goal=%s tgt=%s next=%s door=%s/%s act=%s", k * 0.5, p.x, p.y, p.z, v.x, v.y, v.z, tostring(e.movement_goal),
					e.movement_target and string.format("%.1f,%.1f,%.1f", e.movement_target.x, e.movement_target.y, e.movement_target.z) or "-",
					nw and (string.format("%.1f,%.1f,%.1f %s", nw.x, nw.y, nw.z, tostring(nw.class))) or "-", (core.get_node(vector.new(3, 9, 0)).name:gsub("mcl_doors:door_oak_", "")), (core.get_node(vector.new(3, 10, 0)).name:gsub("mcl_doors:door_oak_", "")), tostring(e._active_activity)))
			end
			if k < 40 then core.after(0.5, trace) end
		end
		trace()
	end
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, noclip = true })
	player:set_properties({ pointable = false })
	core.after(8, function()
		populations.spacing_enabled = SPACING
		local c = vector.new(0, 0, 0)
		core.emerge_area(vector.new(-40, -10, -40), vector.new(40, 40, 40), function(_, _, remaining)
			if remaining ~= 0 then return end
			local gy = ground(0, 0)
			log("ground y=" .. tostring(gy) .. " scenario=" .. SCEN .. " spacing=" .. tostring(SPACING))
			player:set_pos(vector.new(0, gy + 8, 12))
			core.after(2, function() scenarios[SCEN](player, c, gy) end)
		end)
	end)
end)
