local function log(s) core.log("action", "[DG_ROOMS_TEST] " .. s) end
local fails = 0
local function check(name, cond, extra) if not cond then fails = fails + 1 end; log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local mv = multiversatile
local function flood(minp, maxp, start)
	local vm = core.get_voxel_manip(minp, maxp)
	local e1, e2 = vm:read_from_map(minp, maxp)
	local va = VoxelArea:new{ MinEdge = e1, MaxEdge = e2 }
	local data = vm:get_data()
	local seen, q = {}, { start }
	seen[va:indexp(start)] = true
	while #q > 0 do
		local p = table.remove(q)
		for _, d in ipairs({ { 1, 0, 0 }, { -1, 0, 0 }, { 0, 0, 1 }, { 0, 0, -1 } }) do
			local n = { x = p.x + d[1], y = p.y, z = p.z + d[3] }
			if va:containsp(n) then
				local i = va:indexp(n)
				if not seen[i] and data[i] == core.CONTENT_AIR then seen[i] = true; q[#q + 1] = n end
			end
		end
	end
	return seen, va
end
local names = {}
for k in pairs(dungeoneer.room_types) do names[#names + 1] = k end
table.sort(names)
local function step(i)
	local tname = names[i]
	if not tname then log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")) .. " =="); log("SCENARIO_DONE"); return core.request_shutdown("done") end
	dungeoneer.force_type = tname
	dungeoneer.new_run(1, function(run, why)
		dungeoneer.force_type = nil
		check(tname .. ": built", run ~= nil, tostring(why))
		if not run then return step(i + 1) end
		local minp, maxp = mv.slot_area("dungeon", run.slot)
		local layout = dungeoneer.run_layout(run)
		local seen, va = flood(minp, maxp, dungeoneer.run_start_pos(run))
		local un = 0
		for _, r in ipairs(layout.rooms) do
			if not seen[va:indexp({ x = minp.x + r.cx, y = minp.y + r.y0, z = minp.z + r.cz })] then un = un + 1 end
		end
		check(tname .. ": all rooms reachable", un == 0, "unreachable=" .. un)
		local bad, n = 0, 0
		for _, ent in pairs(core.luaentities) do
			if ent._dg_run == run.id and ent.object then
				local p = ent.object:get_pos(); n = n + 1
				local def = core.registered_nodes[core.get_node(vector.round(p)).name]
				local up = core.registered_nodes[core.get_node(vector.offset(vector.round(p), 0, 1, 0)).name]
				if not def or not up or def.walkable or up.walkable then bad = bad + 1; log("  stuck mob " .. ent.name .. " at " .. core.pos_to_string(vector.round(p)) .. " y=" .. p.y .. " in " .. core.get_node(vector.round(p)).name .. " above " .. core.get_node(vector.offset(vector.round(p), 0, 1, 0)).name) end
			end
		end
		check(tname .. ": monsters not inside blocks", bad == 0 and n > 0, "mobs=" .. n .. " bad=" .. bad)
		dungeoneer.remove_run(run.id, function() core.after(1, function() step(i + 1) end) end)
	end)
end
core.after(3, function() step(1) end)
