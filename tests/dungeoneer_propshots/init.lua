local function log(s) core.log("action", "[DGP] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, creative = true })
		local function scene(type, rtype, name, force, nextf)
			dungeoneer.force_type = force
			dungeoneer.new_run(3, type, function(run)
				dungeoneer.force_type = nil
				local minp = multiversatile.slot_area("dungeon", run.slot)
				local l = dungeoneer.run_layout(run)
				local room
				for _, r in ipairs(l.rooms) do if r.type == rtype and r.kind == "room" and (not room or r.hs > room.hs) then room = r end end
				room = room or l.rooms[2]
				local p = { x = minp.x + room.cx, y = minp.y + room.y0, z = minp.z + room.cz - room.hs + 1 }
				multiversatile.go(player, p, { yaw = 0, remember = false }, function()
					player:set_look_vertical(0.25)
					core.after(7.5, function() for _, o in ipairs(core.get_objects_inside_radius(player:get_pos(), 80)) do if not o:is_player() then o:remove() end end end)
					core.after(8, function() log("SHOT_READY " .. name); core.after(12, nextf) end)
				end)
			end)
		end
		scene("sunken", "pool", "sunken_pool", nil, function()
			scene("sand", "trap_hall", "sand_trap", nil, function()
				scene("overgrown", "plaza", "overgrown_plaza", "plaza", function() log("SHOTS_DONE"); core.request_shutdown("done") end)
			end)
		end)
	end)
end)
