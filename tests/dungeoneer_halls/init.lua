local function log(s) core.log("action", "[DGH] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, creative = true })
		local function hall(type, name, nextf)
			dungeoneer.new_run(3, type, function(run)
				local minp = multiversatile.slot_area("dungeon", run.slot)
				local b = dungeoneer.run_layout(run).boss
				local p = { x = minp.x + b.cx, y = minp.y + b.y0, z = minp.z + b.cz + b.hs - 2 }
				multiversatile.go(player, p, { yaw = math.pi, remember = false }, function()
					player:set_look_vertical(0.15)
					for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 80)) do if not o:is_player() then o:remove() end end
					core.after(7.5, function() for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 80)) do if not o:is_player() then o:remove() end end end)
					core.after(8, function() log("SHOT_READY " .. name); core.after(12, nextf) end)
				end)
			end)
		end
		hall("sand", "sand_boss", function() hall("ice", "ice_boss", function() log("SHOTS_DONE"); core.request_shutdown("done") end) end)
	end)
end)
