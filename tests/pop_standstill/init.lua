-- Probe: the villager pen of playtest test 11 (walled, no village, no bed, no bell). Every 10 s: how many villagers moved, activity names.
local function log(s) core.log("action", "[POPS_TEST] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(12, 3, -6))
		core.after(1, function()
			for x = -3, 30 do for z = -3, 26 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 6 do core.set_node(P(x, y, z), { name = "air" }) end end end
			for x = 0, 24 do for z = 0, 20 do
				if x == 0 or x == 24 or z == 0 or z == 20 then for y = 1, 3 do core.set_node(P(x, y, z), { name = "mcl_core:stonebrick" }) end end
			end end
			core.set_timeofday(tonumber(core.settings:get("pops_tod")) or 0.4)
			local vs = {}
			for i = 0, 15 do
				local o = core.add_entity(P(4 + (i % 4) * 5, 1, 4 + math.floor(i / 4) * 4), "mobs_mc:villager")
				vs[#vs + 1] = o
			end
			log("spawned " .. #vs .. " tod=" .. core.get_timeofday())
			local last, t = {}, 0
			local function tick()
				t = t + 10
				local moved, acts, n = 0, {}, 0
				for _, o in ipairs(vs) do
					local p = o:get_pos()
					if p then
						n = n + 1
						local e = o:get_luaentity()
						if last[o] and vector.distance(p, last[o]) > 1 then moved = moved + 1 end
						last[o] = p
						local a = e and (tostring(e._schedule_name) .. "/" .. tostring(e._active_activity) .. "/pace=" .. tostring(e._pacing_around_village)) or "?"
						acts[a] = (acts[a] or 0) + 1
					end
				end
				local parts = {}
				for k, c in pairs(acts) do parts[#parts + 1] = k .. "=" .. c end
				if t == 20 then
					local e = vs[1]:get_luaentity()
					local sp = e.object:get_pos()
					local tgt = e.pacing_target and e:pacing_target(sp, 10, 7, {"group:solid"}) or "no pacing_target fn"
					log("DIAG pacing_target=" .. tostring(tgt and (type(tgt) == "table" and core.pos_to_string(vector.round(tgt)) or tgt)) .. " pos=" .. core.pos_to_string(vector.round(sp)) .. " interacting=" .. tostring(e._interacting_with) .. " bouncing=" .. tostring(e._bouncing_on_bed) .. " nav_fin=" .. tostring(e.navigation_finished and e:navigation_finished()) .. " ai_n=" .. tostring(e.ai_functions and #e.ai_functions) .. " sleeping=" .. tostring(e._sleeping or e.sleeping) .. " physical=" .. tostring(e.object:get_properties().physical))
				end
				log(("t=%d alive=%d moved>1=%d tod=%.3f acts: %s"):format(t, n, moved, core.get_timeofday(), table.concat(parts, " ")))
				if t < 50 then core.after(10, tick) else log("SCENARIO_DONE"); core.request_shutdown() end
			end
			core.after(5, tick)
		end)
	end)
end)
