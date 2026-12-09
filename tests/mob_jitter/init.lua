-- Jitter lab (flat world): how smoothly do mobs push apart and come to a stop? Every server step is sampled; one result line per case.
-- Cases: pair (two mobs 0.2 apart, AI off), crowd (6 villagers on one spot), headon (two walk through each other), stop (walk 8 blocks, then stand).
-- Numbers: left = worst remaining distance to the walk target; snaps = set_pos calls from outside the mob step (the client draws these as teleports); rev = movement direction reversals;
-- dv = largest horizontal velocity change in one step; anim = animation switches; settle = last time it moved; gap = closest neighbour at the end.
-- settings: mob_jitter_spacing (default true = villager spacing on), mob_jitter_trace = <case name> (one line per step)
local SECS = 28
local SPACING = core.settings:get_bool("mob_jitter_spacing", true)
local TRACE = core.settings:get("mob_jitter_trace")
local function log(s) core.log("action", "[MOB_JITTER_TEST] " .. s) end
local V, COW, CHICK, ZOMB = "mobs_mc:villager", "mobs_mc:cow", "mobs_mc:chicken", "mobs_mc:zombie"
local cases = {
	{ "pair_villager", V, { { 0, 0 }, { 0.2, 0 } } },
	{ "pair_cow", COW, { { 0, 0 }, { 0.2, 0 } } },
	{ "pair_chicken", CHICK, { { 0, 0 }, { 0.1, 0 } } },
	{ "pair_zombie", ZOMB, { { 0, 0 }, { 0.2, 0 } } },
	{ "crowd_villager", V, { { 0, 0 }, { 0.05, 0 }, { 0, 0.05 }, { -0.05, 0 }, { 0, -0.05 }, { 0.05, 0.05 } } },
	{ "headon_villager", V, { { -4, 0 }, { 4, 0 } }, { { 4, 0 }, { -4, 0 } } },
	{ "headon_cow", COW, { { -4, 0 }, { 4, 0 } }, { { 4, 0 }, { -4, 0 } } },
	{ "stop_villager", V, { { -4, 0 } }, { { 4, 0 } } },
	{ "stop_cow", COW, { { -4, 0 } }, { { 4, 0 } } },
	{ "stop_chicken", CHICK, { { -4, 0 } }, { { 4, 0 } } },
	{ "stop_zombie", ZOMB, { { -4, 0 } }, { { 4, 0 } } },
}
local mobs, running, t = {}, false, 0
local snapping = {} -- object -> set_pos count since the last sample
local function ground(x, z)
	for y = 60, -10, -1 do
		local n = core.get_node({ x = x, y = y, z = z }).name
		if n ~= "air" and n ~= "ignore" then return y end
	end
end
-- count set_pos on our mobs (ObjectRef methods are shared by all objects, so wrap them once on the metatable)
local hooked
local function hook(obj)
	if hooked then return end
	hooked = true
	local methods = getmetatable(obj) -- Luanti exposes the method table itself
	local set_pos = methods.set_pos
	methods.set_pos = function(o, p)
		if running then snapping[o] = (snapping[o] or 0) + 1 end
		return set_pos(o, p)
	end
end
core.register_globalstep(function(dtime)
	if not running then return end
	t = t + dtime
	for _, m in ipairs(mobs) do
		local o = m.ent.object
		local p = o:get_pos()
		if p then
			local v = o:get_velocity()
			if m.last then
				local dx, dz = p.x - m.last.x, p.z - m.last.z
				local d = math.sqrt(dx * dx + dz * dz)
				if d > 0.01 then
					if m.dir and dx * m.dir[1] + dz * m.dir[2] < 0 then m.rev = m.rev + 1 end
					m.dir = { dx / d, dz / d }
					m.settle = t
				end
				m.dv = math.max(m.dv, math.sqrt((v.x - m.v.x) ^ 2 + (v.z - m.v.z) ^ 2))
				if m.ent._current_animation ~= m.anim then m.sw = m.sw + 1 end
			end
			m.last, m.v, m.anim = p, v, m.ent._current_animation
			m.snaps = m.snaps + (snapping[o] or 0)
			if TRACE == m.case then
				log(string.format("NOTE %s#%d t=%.2f x=%.3f z=%.3f vx=%.2f vz=%.2f anim=%s snap=%d", m.case, m.i, t, p.x, p.z, v.x, v.z, tostring(m.anim), snapping[o] or 0))
			end
		end
	end
	snapping = {}
end)
local function report()
	running = false
	for _, c in ipairs(cases) do
		local snaps, rev, dv, sw, settle, gap, n = 0, 0, 0, 0, 0, 99, 0
		local list, left = {}, 0
		for _, m in ipairs(mobs) do if m.case == c[1] then list[#list + 1] = m end end
		for i, m in ipairs(list) do
			n = n + 1
			if m.target then left = math.max(left, math.sqrt((m.last.x - m.target.x) ^ 2 + (m.last.z - m.target.z) ^ 2)) end
			snaps, rev, sw = snaps + m.snaps, rev + m.rev, sw + m.sw
			dv, settle = math.max(dv, m.dv), math.max(settle, m.settle)
			for j = i + 1, #list do
				local a, b = m.last, list[j].last
				gap = math.min(gap, math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2))
			end
		end
		log(string.format("NOTE %-16s mobs=%d snaps=%d rev=%d dv=%.2f anim=%d settle=%.1f gap=%.2f left=%.1f", c[1], n, snaps, rev, dv, sw, settle, gap, left))
	end
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, noclip = true })
	core.after(8, function()
		populations.spacing_enabled = SPACING
		core.emerge_area(vector.new(-40, -10, -40), vector.new(40, 30, 40), function(_, _, remaining)
			if remaining ~= 0 then return end
			local gy = ground(0, 0)
			player:set_pos(vector.new(0, gy + 14, 0))
			core.set_timeofday(0.0) -- zombies do not burn
			core.after(3, function()
				for ci, c in ipairs(cases) do
					local cx, cz = ((ci - 1) % 2) * 14 - 7, (math.floor((ci - 1) / 2)) * 5 - 12
					for i, off in ipairs(c[3]) do
						local obj = core.add_entity(vector.new(cx + off[1], gy + 0.51, cz + off[2]), c[2])
						hook(obj)
						local e = obj:get_luaentity()
						-- AI off except the walk order (an empty list would cancel navigation every step)
						e.ai_functions = { function() return true end }
						e.schedule = function() end
						e._targeting_rules = {}
						local m = { case = c[1], i = i, ent = e, snaps = 0, rev = 0, dv = 0, sw = 0, settle = 0 }
						if c[4] then m.target = vector.new(cx + c[4][i][1], gy + 1, cz + c[4][i][2]) end
						mobs[#mobs + 1] = m
					end
				end
				running = true
				core.after(0.5, function()
					for _, m in ipairs(mobs) do
						if m.target then m.ent:gopath(m.target, 0.5) end
					end
				end)
				core.after(SECS, function()
					report()
					log("SCENARIO_DONE")
					core.request_shutdown("done")
				end)
			end)
		end)
	end)
end)
