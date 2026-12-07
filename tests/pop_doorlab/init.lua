-- Door lab (flat world, deterministic). Cells of a wall with one oak door: 4 facings x 2 hinges x 2 directions x 2 start offsets (+ start open).
-- One villager per cell goes through the door with gopath (AI held by a dummy function so only the path steering acts). Per cell result:
-- crossed in N s, jumps, longest stall, blocked-by-door. Log: [DL] lines; RESULT table at the end.
local function log(s) core.log("action", "[DL] " .. s) end
local SECS = tonumber(core.settings:get("pop_doorlab_secs")) or 25
local PAIR = core.settings:get_bool("pop_doorlab_pair", false)
local ONLY = core.settings:get("pop_doorlab_only") -- e.g. "f0h1" substring filter for cell names
local function ground(x, z)
	for y = 60, -10, -1 do
		local n = core.get_node({ x = x, y = y, z = z }).name
		if n ~= "air" and n ~= "ignore" then return y end
	end
end
local function fill(p1, p2, name)
	for x = p1.x, p2.x do for y = p1.y, p2.y do for z = p1.z, p2.z do core.set_node({ x = x, y = y, z = z }, { name = name }) end end end
end
local cells = {}
local function build(idx, cx, cz, gy, facing, hinge, dir, off, start_open)
	local name = string.format("f%dh%dd%do%s%s", facing, hinge, dir, off > 0 and "+" or off < 0 and "-" or "0", start_open and "O" or "C")
	if ONLY and not name:find(ONLY, 1, true) then return end
	fill(vector.new(cx - 6, gy + 1, cz - 6), vector.new(cx + 6, gy + 4, cz + 6), "air")
	local dp = vector.new(cx, gy + 1, cz)
	core.set_node(dp, { name = "mcl_doors:door_oak_b_" .. hinge, param2 = facing })
	core.set_node(vector.offset(dp, 0, 1, 0), { name = "mcl_doors:door_oak_t_" .. hinge, param2 = facing })
	for _, p in ipairs({ dp, vector.offset(dp, 0, 1, 0) }) do local m = core.get_meta(p); m:set_int("is_open", 0); m:set_int("is_mirrored", hinge == 2 and 1 or 0) end
	local b = core.get_node_boxes("collision_box", dp)[1]
	local thin_z = (b[6] - b[3]) < 0.5   -- closed leaf thin in z -> passage along z, wall along x
	local ax, az = thin_z and 1 or 0, thin_z and 0 or 1   -- wall direction
	local px, pz = az, ax                                   -- passage direction
	for k = -6, 6 do if k ~= 0 then fill(vector.new(cx + ax * k, gy + 1, cz + az * k), vector.new(cx + ax * k, gy + 3, cz + az * k), "mcl_core:cobble") end end
	fill(vector.offset(dp, 0, 2, 0), vector.offset(dp, 0, 2, 0), "mcl_core:cobble")
	local function spawn(nm, dir, off)
		local sp = vector.new(cx - px * 5 * dir + ax * off, gy + 1, cz - pz * 5 * dir + az * off)
		local goal = vector.new(cx + px * 6 * dir, gy + 1, cz + pz * 6 * dir)
		local o = core.add_entity(sp, "mobs_mc:villager")
		local e = o:get_luaentity()
		e.ai_functions = { function() return true end }
		e.schedule = function() end
		cells[#cells + 1] = { name = nm, e = e, o = o, dp = dp, sp = sp, goal = goal, px = px, pz = pz, dir = dir, jumps = 0, vy = 0, last_move = 0, stall = 0, lastp = sp, wall = vector.new(cx, gy + 1, cz) }
		return e
	end
	local e = spawn(name, dir, off)
	if PAIR then spawn(name .. "B", -dir, -off) end   -- second villager from the other side at the same moment
	if start_open then local nd = core.get_node(dp); core.registered_nodes[nd.name].on_rightclick(vector.new(dp), nd, e) end
end
local rec = false
local acc = 0
core.register_globalstep(function(dtime)
	if not rec then return end
	acc = acc + dtime
	if acc < 0.1 then return end
	local dt = acc; acc = 0
	local now = core.get_us_time() / 1e6
	for _, c in ipairs(cells) do
		local p, v = c.o:get_pos(), c.o:get_velocity()
		if p and c.t0 then
			if c.vy < 1 and v.y > 3 then c.jumps = c.jumps + 1 end
			c.vy = v.y
			if vector.distance(p, c.lastp) > 0.15 then c.lastp = p; c.last_move = now - c.t0 end
			if not c.t_cross then c.stall = math.max(c.stall, now - c.t0 - c.last_move) end
			local along = ((p.x - c.wall.x) * c.px + (p.z - c.wall.z) * c.pz) * c.dir
			if not c.t_cross and along > 1.5 then c.t_cross = now - c.t0 end
			if c.t_cross and not c.done then c.done = true end
			if not c.done then c.maxstall_at = c.stall > 2 and string.format("%.1f,%.1f,%.1f", p.x, p.y, p.z) or c.maxstall_at end
			c.final = p
			if ONLY and c.name == ONLY then log(string.format("T %.2f pos %.2f,%.2f,%.2f v %.2f,%.2f,%.2f along %.2f", now - c.t0, p.x, p.y, p.z, v.x, v.y, v.z, along)) end
		end
	end
end)
local function finish()
	rec = false
	local ok, bad = 0, 0
	for _, c in ipairs(cells) do
		local lp = c.final or c.lastp
		local dn = core.get_node(c.dp).name:gsub("mcl_doors:door_oak_", "")
		log(string.format("  start %s final %s px,pz=%d,%d", core.pos_to_string(c.sp, 1), core.pos_to_string(lp, 1), c.px, c.pz))
		log(string.format("CELL %-12s gopath=%s crossed=%s jumps=%d stall=%.1fs door=%s open=%s %s", c.name, tostring(c.ok ~= nil and c.ok ~= false), c.t_cross and string.format("%.1fs", c.t_cross) or "NO", c.jumps, c.stall, dn,
			tostring(mcl_doors.is_open(c.dp)), c.t_cross and "" or ("stuck at " .. string.format("%.2f,%.2f,%.2f", lp.x, lp.y, lp.z) .. " wall " .. core.pos_to_string(c.wall) .. " goal " .. core.pos_to_string(c.goal))))
		if c.t_cross then ok = ok + 1 else bad = bad + 1 end
	end
	log(string.format("RESULT cells=%d crossed=%d failed=%d jumpy(>=2)=%d", #cells, ok, bad, (function() local n = 0 for _, c in ipairs(cells) do if c.jumps >= 2 then n = n + 1 end end return n end)()))
	core.log("action", "[POP_DOORLAB_TEST] SCENARIO_DONE"); core.request_shutdown("done")
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, noclip = true })
	core.after(8, function()
		core.emerge_area(vector.new(-20, -10, -20), vector.new(150, 40, 60), function(_, _, remaining)
			if remaining ~= 0 then return end
			local gy = ground(0, 0)
			player:set_pos(vector.new(60, gy + 15, 10))
			core.after(2, function()
				core.set_timeofday(0.3)
				local i = 0
				for facing = 0, 3 do for hinge = 1, 2 do for dir = -1, 1, 2 do for _, off in ipairs({ 0, 0.35 }) do
					build(i, (i % 8) * 14 + 2, math.floor(i / 8) * 14 + 2, gy, facing, hinge, dir, off, false); i = i + 1
				end end end end
				build(i, (i % 8) * 14 + 2, math.floor(i / 8) * 14 + 2, gy, 0, 1, 1, 0, true)
				core.after(2, function()
					for _, c in ipairs(cells) do c.ok = c.e:gopath(c.goal, 0.5); c.t0 = core.get_us_time() / 1e6 end
					rec = true; core.after(SECS, finish)
				end)
			end)
		end)
	end)
end)
