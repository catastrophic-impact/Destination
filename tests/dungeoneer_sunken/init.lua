local function log(s) core.log("action", "[DG_SUNKEN] " .. s) end
local fails = 0
local function check(name, cond, extra) if not cond then fails = fails + 1 end; log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local mv = multiversatile
core.after(2, function()
	dungeoneer.force_type = "waterfall"
	dungeoneer.new_run(3, "sunken", function(run, why)
		check("run built", run ~= nil, tostring(why))
		local minp, maxp = mv.slot_area("dungeon", run.slot)
		local l = dungeoneer.run_layout(run)
		local lv, types = {}, {}
		for _, r in ipairs(l.rooms) do lv[r.level or -1] = true; if r.type then types[r.type] = (types[r.type] or 0) + 1 end end
		local nl = 0; for _ in pairs(lv) do nl = nl + 1 end
		local tl = {}; for k, v in pairs(types) do tl[#tl + 1] = k .. "=" .. v end; table.sort(tl)
		check("5 levels with rooms", nl == 5 and l.start.y0 > l.boss.y0, nl .. " levels; " .. table.concat(tl, " "))
		local wet = (types.pool or 0) + (types.waterfall or 0) + (types.flooded or 0)
		check("wet rooms present", wet >= 3, tostring(wet))
		core.after(12, function() -- let the water settle, then count water nodes: sources and flowing must stay inside the rooms' pools
			local src = #core.find_nodes_in_area(minp, maxp, "mcl_core:water_source")
			local flow = #core.find_nodes_in_area(minp, maxp, "mcl_core:water_flowing")
			-- every flowing node must be in a waterfall column (x/z of a spout, above floor) : count those allowed
			local allowed = 0
			for _, r in ipairs(l.rooms) do if r.type == "waterfall" then allowed = allowed + 6 end end
			log("water sources " .. src .. " flowing " .. flow .. " allowed columns " .. allowed)
			check("flowing water stays in the waterfall columns", flow <= allowed, flow .. " > " .. allowed)
			local lak = 0
			for _, r in ipairs(l.rooms) do
				if r.type == "waterfall" then
					local n = #core.find_nodes_in_area(vector.new(minp.x + r.cx - r.hs, minp.y + r.y0, minp.z + r.cz - r.hs), vector.new(minp.x + r.cx + r.hs, minp.y + r.y0 + 5, minp.z + r.cz + r.hs), "mcl_core:water_flowing")
					log("waterfall room " .. r.index .. " flowing nodes y0..y0+6: " .. n)
					if r.index == 2 then
						for y = 6, -1, -1 do
							local row = {}
							for z = r.cz - r.hs, r.cz + r.hs do
								for x = r.cx - r.hs, r.cx + r.hs do
									local nm = core.get_node({ x = minp.x + x, y = minp.y + r.y0 + y, z = minp.z + z }).name
									if nm == "mcl_core:water_flowing" then row[#row + 1] = "(" .. (x - r.cx) .. "," .. (z - r.cz) .. ")" end
								end
							end
							log("  y" .. y .. " hs=" .. r.hs .. ": " .. table.concat(row, " "))
						end
					end
				end
			end
			log("== " .. (fails == 0 and "ALL PASS" or (fails .. " FAILED")))
			core.request_shutdown("done")
		end)
	end)
end)
