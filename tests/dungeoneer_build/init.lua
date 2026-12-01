local function log(s) core.log("action", "[DG_BUILD_TEST] " .. s) end
local fails = 0
local function check(name, cond, extra) if not cond then fails = fails + 1 end; log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local mv = multiversatile

-- flood fill over walkable air (air nodes whose cell above is also air) from a start position inside the slot
local function flood(minp, maxp, start)
	local vm = core.get_voxel_manip(minp, maxp)
	local e1, e2 = vm:read_from_map(minp, maxp)
	local va = VoxelArea:new{ MinEdge = e1, MaxEdge = e2 }
	local data = vm:get_data()
	local AIR = core.CONTENT_AIR
	local seen, count, q = {}, 0, { start }
	seen[va:indexp(start)] = true
	local reach = {}
	while #q > 0 do
		local p = table.remove(q)
		count = count + 1; reach[#reach + 1] = p
		for _, d in ipairs({ { 1, 0, 0 }, { -1, 0, 0 }, { 0, 0, 1 }, { 0, 0, -1 } }) do
			local n = { x = p.x + d[1], y = p.y, z = p.z + d[3] }
			if va:containsp(n) then
				local i = va:indexp(n)
				if not seen[i] and data[i] == AIR then seen[i] = true; q[#q + 1] = n end
			end
		end
	end
	return count, seen, va
end

core.after(2, function()
	check("dungeon dimension registered", mv.get("dungeon") ~= nil and mv.get("dungeon").transient)
	local gaps_ok = mv.get("dungeon").ymax < mv.get("overworld").ymin
	check("band is under the Overworld", gaps_ok)
	-- layouts are deterministic and different per seed
	local l1, l2, l3 = dungeoneer.layout(123, 1), dungeoneer.layout(123, 1), dungeoneer.layout(124, 1)
	check("same seed -> same layout", core.write_json(l1.start_pos) == core.write_json(l2.start_pos) and #l1.edges == #l2.edges and l1.boss.row == l2.boss.row)
	local diff = #l1.path ~= #l3.path or l1.boss.row ~= l3.boss.row or l1.start.row ~= l3.start.row or l1.path[2].row ~= l3.path[2].row
	check("another seed -> another layout", diff)
	check("start on the west side, boss on the east side", l1.start.col == 0 and l1.boss.col == 5)
	-- linear path over many seeds: one corridor between consecutive cells only, no cell twice, neighbours adjacent, long enough
	local bad, minlen, maxlen, halls_total = 0, 99, 0, 0
	for sd = 1, 300 do
		local l = dungeoneer.layout(sd, 1)
		local seenc, ok = {}, #l.edges == #l.path - 1 and l.path[1].col == 0 and l.path[#l.path].col == 5 and l.boss == l.path[#l.path] and #l.rooms + #l.halls == #l.path
		for i, c in ipairs(l.path) do
			if seenc[c] then ok = false end
			seenc[c] = true
			if i > 1 and math.abs(c.col - l.path[i - 1].col) + math.abs(c.row - l.path[i - 1].row) ~= 1 then ok = false end
		end
		if not ok then bad = bad + 1 end
		minlen, maxlen = math.min(minlen, #l.path), math.max(maxlen, #l.path); halls_total = halls_total + #l.halls
	end
	check("300 seeds: every layout is one linear path", bad == 0, "bad=" .. bad)
	local avg = {}
	for t = 1, 6 do local sum = 0; for sd = 1, 100 do sum = sum + #dungeoneer.layout(sd, t).path end; avg[t] = math.floor(sum / 100 * 10) / 10 end
	check("paths get longer with the tier", avg[6] > avg[1] + 3, table.concat(avg, " "))
	check("path length 10+ cells", minlen >= 10, "min " .. minlen .. " max " .. maxlen .. " halls avg " .. halls_total / 300)

	-- find a seed whose path has a hallway bend (the case that leaked), and force the next run to use it
	local bend_seed
	for sd = 1, 500 do
		local l = dungeoneer.layout(sd, 2)
		for i = 2, #l.path - 1 do
			local a, b, c = l.path[i - 1], l.path[i], l.path[i + 1]
			if b.kind == "hall" and a.col ~= c.col and a.row ~= c.row then bend_seed = sd end
		end
		if bend_seed then break end
	end
	check("found a seed with a hallway bend", bend_seed ~= nil)
	local real_random = math.random
	math.random = function(...) local a, b = ...; if a == 1 and b == 2 ^ 30 then math.random = real_random; return bend_seed end return real_random(...) end
	dungeoneer.new_run(2, function(run, why)
		check("run built", run ~= nil, tostring(why))
		local minp, maxp = mv.slot_area("dungeon", run.slot)
		local layout = dungeoneer.run_layout(run)
		-- every room reachable from the start room by walking (flood fill over air at floor level)
		local sp = dungeoneer.run_start_pos(run)
		local count, seen, va = flood(minp, maxp, vector.offset(sp, 0, 0, 0))
		local unreachable = 0
		for _, r in ipairs(layout.rooms) do
			local p = { x = minp.x + r.cx, y = minp.y + r.y0, z = minp.z + r.cz }
			if not seen[va:indexp(p)] then unreachable = unreachable + 1; log("unreachable room " .. r.col .. "," .. r.row .. " type " .. tostring(r.type) .. " hs " .. r.hs) end
		end
		check("all rooms on the path reachable from the start room", unreachable == 0, "unreachable=" .. unreachable .. " air=" .. count)
		for _, h in ipairs(layout.halls) do
			local p = { x = minp.x + h.cx, y = minp.y + h.y0, z = minp.z + h.cz }
			if not seen[va:indexp(p)] then unreachable = unreachable + 1 end
		end
		check("all hall cells reachable", unreachable == 0)
		for _, h in ipairs(layout.halls) do
			local out = {}
			for _, d in ipairs({ { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 }, { 2, 2 }, { 2, -2 }, { -2, 2 }, { -2, -2 } }) do
				out[#out + 1] = d[1] .. "," .. d[2] .. "=" .. core.get_node({ x = minp.x + h.cx + d[1], y = minp.y + h.y0 + 1, z = minp.z + h.cz + d[2] }).name:gsub("dungeoneer:", "")
			end
			log("hall " .. h.col .. "," .. h.row .. " (" .. h.index .. "): " .. table.concat(out, " "))
		end
		-- sealed: a 3D flood fill from the start must stay inside the interior (a leak at a bend runs out into the empty slot)
		do
			local vm = core.get_voxel_manip(minp, maxp)
			local e1, e2 = vm:read_from_map(minp, maxp)
			local va2 = VoxelArea:new{ MinEdge = e1, MaxEdge = e2 }
			local dat = vm:get_data()
			local AIR = core.CONTENT_AIR
			local VOID = core.get_content_id("mcl_core:void") -- the slot is filled with void: an unclosed corner shows as void next to the interior
			local seen3, q, cnt, leak, voids = {}, { va2:indexp(sp) }, 0, false, 0
			seen3[q[1]] = true
			local dirs = { 1, -1, va2.ystride, -va2.ystride, va2.zstride, -va2.zstride }
			while #q > 0 and not leak do
				local i = table.remove(q); cnt = cnt + 1
				if cnt > 300000 then leak = true break end
				for _, d in ipairs(dirs) do
					local n = i + d
					if dat[n] == AIR and not seen3[n] then seen3[n] = true; q[#q + 1] = n
					elseif dat[n] == VOID then voids = voids + 1 end
				end
			end
			check("dungeon is sealed (no void next to any interior cell, no leak)", not leak and voids == 0, cnt .. " cells, " .. voids .. " void faces")
		end
		local bp = vector.new(minp.x + layout.boss_pos.x, minp.y + layout.boss_pos.y, minp.z + layout.boss_pos.z)
		check("boss room reachable", seen[va:indexp(bp)] == true)
		-- floor and walls are dungeon blocks, lanterns exist and give light
		check("floor under the start is Dungeon Floor", core.get_node(vector.offset(sp, 0, -1, 0)).name == "dungeoneer:floor", core.get_node(vector.offset(sp, 0, -1, 0)).name)
		local lanterns = #core.find_nodes_in_area(minp, maxp, "dungeoneer:lantern")
		check("lanterns placed", lanterns > 40, tostring(lanterns))
		local sc = core.find_nodes_in_area(minp, maxp, "dungeoneer:side_chest")
		local filled = 0
		for _, p in ipairs(sc) do if not core.get_meta(p):get_inventory():is_empty("main") and core.get_meta(p):get_int("dungeoneer_run") == run.id then filled = filled + 1 end end
		check("1-3 side chests, all filled and tagged with the run", #sc >= 1 and #sc <= 3 and #sc <= #layout.side_rooms and filled == #sc, #sc .. " chests, " .. #layout.side_rooms .. " planned, " .. filled .. " filled")
		local bricks = #core.find_nodes_in_area(minp, maxp, "dungeoneer:brick")
		check("bricks placed", bricks > 10000, tostring(bricks))
		check("nothing outside the slot area was written (above)", core.get_node(vector.new(minp.x + 10, maxp.y + 1, minp.z + 10)).name ~= "dungeoneer:brick")
		check("unbreakable: bedrock-like groups", core.get_item_group("dungeoneer:brick", "creative_breakable") == 1 and core.registered_nodes["dungeoneer:brick"]._mcl_blast_resistance >= 3600000)
		local cell = { x = minp.x + layout.start.cx, y = minp.y + layout.start.y0 + 2, z = minp.z + layout.start.cz }
		check("spawn spot has light", (core.get_node_light(cell) or 0) >= 8, tostring(core.get_node_light(cell)))
		-- remove: slot clean and free
		local ok, w = dungeoneer.remove_run(run.id, function()
		core.emerge_area(minp, maxp, function(_, _, rem)
			if rem > 0 then return end
			check("after remove: no bricks left", #core.find_nodes_in_area(minp, maxp, "dungeoneer:brick") == 0)
			check("slot free again", next(mv.slot_used("dungeon")) == nil)
			log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")) .. " ==")
			log("SCENARIO_DONE"); core.request_shutdown("done")
		end)
		end)
		check("remove_run ok", ok == true, tostring(w))
	end)
end)
