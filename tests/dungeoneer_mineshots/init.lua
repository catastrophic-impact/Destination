local function log(s) core.log("action", "[DGM] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, creative = true })
		dungeoneer.new_run(3, "mine", function(run)
			local minp = multiversatile.slot_area("dungeon", run.slot)
			local l = dungeoneer.run_layout(run)
			local function shot(name, pos, yaw, pitch, nextf)
				multiversatile.go(player, vector.new(minp.x + pos.x, minp.y + pos.y, minp.z + pos.z), { yaw = yaw, remember = false }, function()
					player:set_look_vertical(pitch)
					for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 80)) do if not o:is_player() then o:remove() end end
					core.after(8, function() log("SHOT_READY " .. name); core.after(12, nextf) end)
				end)
			end
			local e
			for _, ed in ipairs(l.edges) do if ed[1].y0 == ed[2].y0 then e = ed break end end
			local a, b = e[1], e[2]
			local dx = (a.col ~= b.col) and (b.cx > a.cx and 1 or -1) or 0
			local dz = (a.col == b.col) and (b.cz > a.cz and 1 or -1) or 0
			local yaw = dx == 1 and -math.pi / 2 or dx == -1 and math.pi / 2 or dz == 1 and 0 or math.pi
			local x1, z1, x2, z2, y = dungeoneer.edge_col(e, 6, 0)
			local cav
			for _, r in ipairs(l.rooms) do if r.type == "cavern" then cav = r break end end
			cav = cav or l.rooms[2]
			shot("mine_tunnel", { x = x1, y = y, z = z1 }, yaw, 0.05, function()
				shot("mine_cavern", { x = cav.cx - cav.hs + 1, y = cav.y0, z = cav.cz - cav.hs + 1 }, 3 * math.pi / 4 + math.pi, 0.1, function() log("SHOTS_DONE"); core.request_shutdown("done") end)
			end)
		end)
	end)
end)
