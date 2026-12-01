local function log(s) core.log("action", "[RAMPUP] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true }); mcl_gamemode.set_gamemode(player, "survival")
		dungeoneer.force_levels = 3
		dungeoneer.new_run(1, "castle", function(run)
			local minp = multiversatile.slot_area("dungeon", run.slot)
			local l = dungeoneer.run_layout(run)
			local e
			for _, ed in ipairs(l.edges) do if ed[1].y0 ~= ed[2].y0 then e = ed break end end
			local a, b = e[1], e[2]
			local dx = (a.col ~= b.col) and (b.cx > a.cx and 1 or -1) or 0
			local dz = (a.col == b.col) and (b.cz > a.cz and 1 or -1) or 0
			local function at(t, y) return vector.new(minp.x + a.cx + dx * t, minp.y + y, minp.z + a.cz + dz * t) end
			-- player at the foot of the ramp (t = 16, lower level), mob at the top (t = 1)
			multiversatile.go(player, at(1, a.y0), { remember = false }, function()
				for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 40)) do if not o:is_player() then o:remove() end end
				core.after(2, function()
					local obj = core.add_entity(vector.offset(at(7, a.y0 - 4 - 1), 0, 0.5, 0), "mobs_mc:zombie")
					log("zombie spawned " .. tostring(obj ~= nil) .. " top y=" .. a.y0 .. " foot y=" .. b.y0)
					local n = 0
					local function tick()
						n = n + 1
						if obj and obj:get_pos() then
							local p = obj:get_pos(); local le = obj:get_luaentity(); if n == 1 then log("gamemode=" .. tostring(mcl_gamemode.get_gamemode(player)) .. " difficulty=" .. tostring(mcl_vars.difficulty) .. " allowed=" .. tostring(le and le:attack_player_allowed(player)) .. " view=" .. tostring(le and le.view_range) .. " dist=" .. vector.distance(obj:get_pos(), player:get_pos()) .. " dmg=" .. tostring(core.settings:get_bool("enable_damage"))) end  log(string.format("  state=%s attack=%s wps=%s pctx=%s hp=%s", tostring(le and le.state), tostring(le and le.attack and (le.attack.is_player and le.attack:is_player() and "player" or "obj")), tostring(le and le.waypoints and #le.waypoints), tostring(le and le.pathfinding_context ~= nil), tostring(le and le.health)))
							log(string.format("t=%d zombie dist along ramp=%.1f y=%.1f (player y=%.1f)", n, math.abs((p.x - minp.x - a.cx) * dx + (p.z - minp.z - a.cz) * dz), p.y, player:get_pos().y))
						else log("t=" .. n .. " zombie gone") end
						if n >= 8 then log("DONE"); core.request_shutdown("done") return end
						core.after(1, tick)
					end
					tick()
				end)
			end)
		end)
	end)
end)
