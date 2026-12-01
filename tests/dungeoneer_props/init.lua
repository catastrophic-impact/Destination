local function log(s) core.log("action", "[DG_PROPS] " .. s) end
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
	local PASS = {}
	for _, n in ipairs({ "dungeoneer:vines", "mcl_core:cobweb", "dungeoneer:rail", "dungeoneer:seaweed", "dungeoneer:spikes" }) do PASS[core.get_content_id(n)] = true end
	local function air(x, y, z) if not va:contains(x, y, z) then return false end local d = data[va:index(x, y, z)]; return d == AIR or PASS[d] end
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


local CASES = {
	{ "sunken", { ["dungeoneer:prismarine"] = 50, ["dungeoneer:seaweed"] = 1 } },
	{ "overgrown", { ["dungeoneer:root"] = 20, ["mcl_core:water_source"] = 9 } },
	{ "mine", { ["dungeoneer:rail"] = 50, ["dungeoneer:ore_coal"] = 20 } },
	{ "sand", { ["dungeoneer:spikes"] = 4 } },
}
local function run_case(i)
	local case = CASES[i]
	if not case then log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED"))); core.request_shutdown("done") return end
	dungeoneer.force_type = case[1] == "overgrown" and "plaza" or nil -- every room a plaza: the fountain must exist
	dungeoneer.new_run(3, case[1], function(run, why)
		dungeoneer.force_type = nil
		check(case[1] .. " built", run ~= nil, tostring(why))
		local minp, maxp = mv.slot_area("dungeon", run.slot)
		local l = dungeoneer.run_layout(run)
		for name, min in pairs(case[2]) do
			local n = #core.find_nodes_in_area(minp, maxp, name)
			check(case[1] .. " has " .. name, n >= min, n .. " (min " .. min .. ")")
		end
		local n, seen, va = walk(minp, maxp, dungeoneer.run_start_pos(run))
		local bad = 0
		for _, r in ipairs(l.rooms) do if not seen[va:index(minp.x + r.cx, minp.y + r.y0, minp.z + r.cz)] then bad = bad + 1 end end
		check(case[1] .. " every room reachable", bad == 0, n .. " spots, bad=" .. bad)
		run_case(i + 1)
	end)
end
core.after(2, function() run_case(1) end)
