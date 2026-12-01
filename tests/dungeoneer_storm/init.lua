local function log(s) core.log("action", "[DG_STORM] " .. s) end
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
	local function air(x, y, z) return va:contains(x, y, z) and data[va:index(x, y, z)] == AIR end
	local function stand(x, y, z) return air(x, y, z) and air(x, y + 1, z) and va:contains(x, y - 1, z) and data[va:index(x, y - 1, z)] ~= AIR end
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


local function check_run(label, run, up_expected)
	local minp, maxp = mv.slot_area("dungeon", run.slot)
	local layout = dungeoneer.run_layout(run)
	local ys, nys = {}, 0
	for _, c in ipairs(layout.path) do if not ys[c.y0] then ys[c.y0] = true; nys = nys + 1 end end
	check(label .. ": 5 levels, climbing (start below boss)", nys == 5 and layout.start.y0 < layout.boss.y0, nys .. " levels, start " .. layout.start.y0 .. " boss " .. layout.boss.y0)
	local sp = dungeoneer.run_start_pos(run)
	local n, seen, va = walk(minp, maxp, sp)
	local bad = 0
	for _, r in ipairs(layout.rooms) do if not seen[va:index(minp.x + r.cx, minp.y + r.y0, minp.z + r.cz)] then bad = bad + 1 end end
	for _, h in ipairs(layout.halls) do if not seen[va:index(minp.x + h.cx, minp.y + h.y0, minp.z + h.cz)] then bad = bad + 1 end end
	check(label .. ": every room and hall reachable by walking up", bad == 0, n .. " spots, bad=" .. bad)
	return minp, maxp, layout, va
end

core.after(2, function()
	dungeoneer.new_run(3, "storm", function(run, why)
		check("storm run built", run ~= nil, tostring(why))
		local _, _, l = check_run("storm", run)
		local types = {}
		for _, r in ipairs(l.rooms) do if r.type then types[r.type] = (types[r.type] or 0) + 1 end end
		local tl = {}; for k, v in pairs(types) do tl[#tl + 1] = k .. "=" .. v end; table.sort(tl)
		log("room types: " .. table.concat(tl, " "))
		-- second run: every ordinary room a chasm: still reachable over the bridges, and the way out of the pit exists
		dungeoneer.force_type = "chasm"
		dungeoneer.new_run(3, "storm", function(run2, why2)
			check("chasm run built", run2 ~= nil, tostring(why2))
			local minp, maxp, l2, va = check_run("chasm", run2)
			local r
			for _, rr in ipairs(l2.rooms) do if rr.type == "chasm" and rr.hs >= 6 then r = rr break end end
			if r then
				local d = math.min(5, r.hs - 2 - 1)
				local from = { x = minp.x + r.cx - 3, y = minp.y + r.y0 - d, z = minp.z + r.cz - 3 }
				local _, seen2, va2 = walk(minp, maxp, from)
				check("climb out of a chasm (hs " .. r.hs .. ", depth " .. d .. ") back to the room centre", seen2[va2:index(minp.x + r.cx, minp.y + r.y0, minp.z + r.cz)] == true)
			else log("no chasm room with hs >= 6") end
			log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")))
			core.request_shutdown("done")
		end)
	end)
end)
