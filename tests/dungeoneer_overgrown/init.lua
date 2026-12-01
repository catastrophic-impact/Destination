local function log(s) core.log("action", "[DG_OVER] " .. s) end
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
	local VINES = core.get_content_id("dungeoneer:vines")
	local function air(x, y, z) if not va:contains(x, y, z) then return false end local d = data[va:index(x, y, z)]; return d == AIR or d == VINES end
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
	dungeoneer.new_run(3, "overgrown", function(run, why)
		check("overgrown run built", run ~= nil, tostring(why))
		local minp, maxp = mv.slot_area("dungeon", run.slot)
		local l = dungeoneer.run_layout(run)
		check("long path (tier 3 castle = 16 cells)", #l.path >= 18, #l.path .. " cells")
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
		local AIR, VOID, VINES = core.CONTENT_AIR, core.get_content_id("mcl_core:void"), core.get_content_id("dungeoneer:vines")
		local s3, q, cnt, voids = {}, { va2:indexp(sp) }, 0, 0
		s3[q[1]] = true
		local dirs = { 1, -1, va2.ystride, -va2.ystride, va2.zstride, -va2.zstride }
		while #q > 0 and cnt < 600000 do
			local i = table.remove(q); cnt = cnt + 1
			for _, d in ipairs(dirs) do
				local nn = i + d
				if (dat[nn] == AIR or dat[nn] == VINES) and not s3[nn] then s3[nn] = true; q[#q + 1] = nn elseif dat[nn] == VOID then voids = voids + 1 end
			end
		end
		check("sealed", voids == 0 and cnt < 600000, cnt .. " cells, " .. voids .. " void faces")
		local vines = #core.find_nodes_in_area(minp, maxp, "dungeoneer:vines")
		local moss = #core.find_nodes_in_area(minp, maxp, "dungeoneer:moss")
		check("vines and moss placed", vines > 50 and moss > 100, vines .. " vines, " .. moss .. " moss")
		local types = {}
		for _, r in ipairs(l.rooms) do if r.type then types[r.type] = (types[r.type] or 0) + 1 end end
		local tl = {}; for k, v in pairs(types) do tl[#tl + 1] = k .. "=" .. v end; table.sort(tl)
		log("room types: " .. table.concat(tl, " "))
		log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")))
		core.request_shutdown("done")
	end)
end)
