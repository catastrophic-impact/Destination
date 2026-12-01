local function log(s) core.log("action", "[DG_CATA] " .. s) end
local fails = 0
local function check(name, cond, extra) if not cond then fails = fails + 1 end; log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local mv = multiversatile

-- walker flood: feet node + head node air, solid (non-air) below; steps: same height, up 1 (needs headroom above the current spot), down 1..2
local function walk(minp, maxp, start)
	local vm = core.get_voxel_manip(minp, maxp)
	local e1, e2 = vm:read_from_map(minp, maxp)
	local va = VoxelArea:new{ MinEdge = e1, MaxEdge = e2 }
	local data = vm:get_data()
	local AIR = core.CONTENT_AIR
	local VINES, WEB = core.get_content_id("dungeoneer:vines"), core.get_content_id("mcl_core:cobweb")
	local function air(x, y, z) if not va:contains(x, y, z) then return false end local d = data[va:index(x, y, z)]; return d == AIR or d == VINES or d == WEB end
	local function stand(x, y, z) return air(x, y, z) and air(x, y + 1, z) and va:contains(x, y - 1, z) and not air(x, y - 1, z) end
	local seen, q, n = {}, { start }, 0
	seen[va:indexp(start)] = true
	while #q > 0 do
		local p = table.remove(q); n = n + 1
		for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
			for _, dy in ipairs({ 0, 1, -1, -2 }) do
				local x, y, z = p.x + d[1], p.y + dy, p.z + d[2]
				if (dy <= 0 or air(p.x, p.y + 2, p.z)) and stand(x, y, z) and not seen[va:index(x, y, z)] then
					seen[va:index(x, y, z)] = true; q[#q + 1] = { x = x, y = y, z = z }
				end
			end
		end
	end
	return n, seen, va
end


core.after(2, function()
	-- pure layout checks over 100 seeds: a spanning tree of 30 cells (29 edges), no cycles, boss = a deepest cell, dead ends exist
	local bad, minde, mindepth = 0, 99, 99
	for sd = 1, 100 do
		local l = dungeoneer.layout(sd, 3, "catacombs")
		local deg, de = {}, 0
		for _, e in ipairs(l.edges) do deg[e[1]] = (deg[e[1]] or 0) + 1; deg[e[2]] = (deg[e[2]] or 0) + 1 end
		for _, r in ipairs(l.rooms) do if deg[r] == 1 and r ~= l.start and r ~= l.boss then de = de + 1 end end
		if #l.rooms ~= 30 or #l.edges ~= 29 or l.start.col ~= 0 then bad = bad + 1 end
		for _, sr in ipairs(l.side_rooms) do if deg[sr] ~= 1 then bad = bad + 1 end end
		minde = math.min(minde, de); mindepth = math.min(mindepth, #l.path)
	end
	check("100 seeds: 30 chambers, 29 corridors (a tree), start in the west, side chests in dead ends", bad == 0, "bad=" .. bad)
	check("dead ends: at least 3 per maze; the way to the boss is long", minde >= 3 and mindepth >= 8, "min dead ends " .. minde .. ", shortest solution " .. mindepth .. " cells")
	dungeoneer.new_run(3, "catacombs", function(run, why)
		check("catacombs run built", run ~= nil, tostring(why))
		local minp, maxp = mv.slot_area("dungeon", run.slot)
		local l = dungeoneer.run_layout(run)
		local sp = dungeoneer.run_start_pos(run)
		local n, seen, va = walk(minp, maxp, sp)
		local badr = 0
		for _, r in ipairs(l.rooms) do if not seen[va:index(minp.x + r.cx, minp.y + r.y0, minp.z + r.cz)] then badr = badr + 1; log("unreachable room " .. r.index .. " " .. tostring(r.type)) end end
		check("every chamber reachable on foot (incl. the boss hall)", badr == 0, n .. " spots, bad=" .. badr)
		local vm = core.get_voxel_manip(minp, maxp)
		local e1, e2 = vm:read_from_map(minp, maxp)
		local va2 = VoxelArea:new{ MinEdge = e1, MaxEdge = e2 }
		local dat = vm:get_data()
		local AIR, VOID, WEB = core.CONTENT_AIR, core.get_content_id("mcl_core:void"), core.get_content_id("mcl_core:cobweb")
		local s3, q, cnt, voids = {}, { va2:indexp(sp) }, 0, 0
		s3[q[1]] = true
		local dirs = { 1, -1, va2.ystride, -va2.ystride, va2.zstride, -va2.zstride }
		while #q > 0 and cnt < 600000 do
			local i = table.remove(q); cnt = cnt + 1
			for _, d in ipairs(dirs) do
				local nn = i + d
				if (dat[nn] == AIR or dat[nn] == WEB) and not s3[nn] then s3[nn] = true; q[#q + 1] = nn elseif dat[nn] == VOID then voids = voids + 1 end
			end
		end
		check("sealed", voids == 0 and cnt < 600000, cnt .. " cells, " .. voids .. " void faces")
		local sc = #core.find_nodes_in_area(minp, maxp, "dungeoneer:side_chest")
		local bones = #core.find_nodes_in_area(minp, maxp, "dungeoneer:bones")
		check("side chests and bones placed", sc >= 1 and bones > 100, sc .. " side chests, " .. bones .. " bones")
		local mobs = 0
		for _, o in ipairs(core.get_objects_inside_radius(vector.new(minp.x + 80, minp.y + 20, minp.z + 80), 140)) do local e = o:get_luaentity(); if e and e._dg_run == run.id then mobs = mobs + 1 end end
		log("monsters in the maze: " .. mobs)
		log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")))
		core.request_shutdown("done")
	end)
end)
