local function log(s) core.log("action", "[DG_FORGE] " .. s) end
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
	dungeoneer.new_run(3, "forge", function(run, why)
		check("forge run built", run ~= nil, tostring(why))
		local minp, maxp = mv.slot_area("dungeon", run.slot)
		local l = dungeoneer.run_layout(run)
		local ys, nys = {}, 0
		for _, c in ipairs(l.path) do if not ys[c.y0] then ys[c.y0] = true; nys = nys + 1 end end
		check("3 levels going down, hexagonal rooms", nys == 3 and l.start.y0 > l.boss.y0 and l.rooms[1].hex == true, nys .. " levels")
		local wound, lavae = 0, 0
		for _, e in ipairs(l.edges) do if e.wind then wound = wound + 1 end; if e.lava then lavae = lavae + 1 end end
		check("every corridor winds, some carry lava", wound == #l.edges and lavae >= 1, wound .. "/" .. #l.edges .. " wind, " .. lavae .. " lava")
		local sp = dungeoneer.run_start_pos(run)
		local n, seen, va = walk(minp, maxp, sp)
		local bad = 0
		for _, r in ipairs(l.rooms) do if not seen[va:index(minp.x + r.cx, minp.y + r.y0, minp.z + r.cz)] then bad = bad + 1; log("unreachable room " .. r.index .. " " .. tostring(r.type)) end end
		for _, h in ipairs(l.halls) do if not seen[va:index(minp.x + h.cx, minp.y + h.y0, minp.z + h.cz)] then bad = bad + 1 end end
		check("every room and hall reachable on foot", bad == 0, n .. " spots, bad=" .. bad)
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
				if (dat[nn] == AIR or dat[nn] == WEB) and not s3[nn] then s3[nn] = true; q[#q + 1] = nn elseif dat[nn] == VOID then voids = voids + 1; if voids <= 12 then local pp = va2:position(i); log(string.format('void next to air at rel %d,%d,%d (dir %d)', pp.x - minp.x, pp.y - minp.y, pp.z - minp.z, d)) end end
			end
		end
		check("sealed", voids == 0 and cnt < 600000, cnt .. " cells, " .. voids .. " void faces")
		local ch = l.chest
		check("boss chest stands inside the hexagon (a chest node)", core.get_node(vector.new(minp.x + ch.x, minp.y + ch.y, minp.z + ch.z)).name == "dungeoneer:chest", core.get_node(vector.new(minp.x + ch.x, minp.y + ch.y, minp.z + ch.z)).name)
		local ex = l.exits.boss
		check("boss exit ring stands inside the room", core.get_node(vector.new(minp.x + ex.x - 1, minp.y + ex.y, minp.z + ex.z)).name == "dungeoneer:brick_forge", core.get_node(vector.new(minp.x + ex.x - 1, minp.y + ex.y, minp.z + ex.z)).name)
		-- corners really solid: a room's square corner cell is brick, the room centre is air
		local r2 = l.rooms[2]
		local corner = core.get_node(vector.new(minp.x + r2.cx + r2.hs, minp.y + r2.y0, minp.z + r2.cz + r2.hs)).name
		check("room corner is solid (hexagon)", corner == "dungeoneer:brick_forge", corner)
		local lava = #core.find_nodes_in_area(minp, maxp, "mcl_core:lava_source")
		local lflow = #core.find_nodes_in_area(minp, maxp, "mcl_core:lava_flowing")
		check("lava placed and contained (no flowing lava)", lava > 20 and lflow == 0, lava .. " sources, " .. lflow .. " flowing")
		local mobs = 0
		for _, o in ipairs(core.get_objects_inside_radius(vector.new(minp.x + 80, minp.y + 20, minp.z + 80), 140)) do local e = o:get_luaentity(); if e and e._dg_run == run.id then mobs = mobs + 1 end end
		log("monsters: " .. mobs)
		log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")))
		core.request_shutdown("done")
	end)
end)
