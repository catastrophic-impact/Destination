-- Deterministic: village of seed 4242 (plains village near (65,53,467), v7). Put a villager into the house at (35,47,519) and send it out through
-- the door at (36,47,520) with gopath. Logs every 0.5 s: position, speed, next waypoint + class, door state, until it is out or 40 s passed.
local P = "[POP_DOOR] "
local function log(s) core.log("action", P .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, noclip = true })
	player:set_properties({ pointable = false })
	core.after(8, function()
		local w = vector.new(65, 53, 467)
		player:set_pos(vector.offset(w, -20, 30, 40))
		core.emerge_area(vector.offset(w, -70, -48, -40), vector.offset(w, 40, 48, 100), function(_, _, remaining)
			if remaining ~= 0 then return end
			core.after(4, function()
				local inside = vector.new(34.5, 46.5, 519.5)
				local out = vector.new(31, 46.5, 521)
				for dy = 3, -1, -1 do local n = core.get_node(vector.new(35, 47 + dy, 520)).name; log("column x35 z520 y" .. (47 + dy) .. " = " .. n) end
				for dx = -1, 3 do log("row z520 y47 x" .. (35 + dx) .. " = " .. core.get_node(vector.new(35 + dx, 47, 520)).name .. " / y48 " .. core.get_node(vector.new(35 + dx, 48, 520)).name) end
				local o = core.add_entity(inside, "mobs_mc:villager")
				if not o then return log("SCENARIO_ABORT no villager") end
				local e = o:get_luaentity()
				core.after(1, function()
					local door = vector.new(36, 47, 520)
					log("levelgen_enabled=" .. tostring(mcl_levelgen and mcl_levelgen.levelgen_enabled))
					if mcl_doors.is_open(door) then   -- close it the way a mob does
						local nd = core.get_node(door); core.registered_nodes[nd.name].on_rightclick(door, nd, e)
					end
					log("door " .. core.get_node(door).name .. " open=" .. tostring(mcl_doors.is_open(door)))
					log("door now " .. core.get_node(door).name .. " open=" .. tostring(mcl_doors.is_open(door)))
					local ok = e:gopath(vector.new(30, 47, 520), 1)
					log("gopath returned " .. tostring(ok) .. " waypoints=" .. tostring(e.waypoints and #e.waypoints))
					if e.waypoints then for i = #e.waypoints, 1, -1 do local wp = e.waypoints[i]; log(string.format("  wp%d %.1f,%.1f,%.1f class=%s", #e.waypoints - i + 1, wp.x, wp.y, wp.z, tostring(wp.class))) end end
					local t = 0
					local function tick()
						t = t + 0.5
						if not o:get_pos() then return log("villager gone") end
						local p, v = o:get_pos(), o:get_velocity()
						local nw = e.waypoints and e.waypoints[#e.waypoints]
						log(string.format("t=%.1f pos=%.2f,%.2f,%.2f v=%.2f,%.2f,%.2f nav=%s goal=%s next=%s door_open=%s", t, p.x, p.y, p.z, v.x, v.y, v.z, tostring(e:is_navigating() and true or false), tostring(e.movement_goal),
							nw and (string.format("%.1f,%.1f,%.1f %s", nw.x, nw.y, nw.z, tostring(nw.class))) or "-", tostring(mcl_doors.is_open(door))))
						if p.x < 33.3 or t >= 25 then
							log(p.x < 33.3 and "RESULT out of the house" or "RESULT still inside after 25 s")
							log("SCENARIO_DONE"); return core.request_shutdown("done")
						end
						core.after(0.5, tick)
					end
					tick()
				end)
			end)
		end)
	end)
end)
