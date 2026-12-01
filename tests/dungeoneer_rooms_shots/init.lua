-- one screenshot per room type: each type is forced into every room of a fresh dungeon, the player stands inside a room at its west door
local function log(s) core.log("action", "[DGRS] " .. s) end
local names = {}
for k in pairs(dungeoneer.room_types) do names[#names + 1] = k end
table.sort(names)
local PART = 2 -- run twice (1, then 2): a shots run is limited to about 2 minutes
local sel = {}
for i, n in ipairs(names) do if (i <= 5) == (PART == 1) then sel[#sel + 1] = n end end
names = sel
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, creative = true })
		local function step(i)
			local t = names[i]
			if not t then log("SHOTS_DONE"); return core.request_shutdown("done") end
			dungeoneer.force_type = t
			dungeoneer.new_run(1, function(run)
				dungeoneer.force_type = nil
				local minp = multiversatile.slot_area("dungeon", run.slot)
				local l = dungeoneer.run_layout(run)
				local r
				for _, rr in ipairs(l.rooms) do if rr.kind == "room" and rr.col == 2 and rr.row == 2 then r = rr end end
				local pos = vector.new(minp.x + r.cx - r.hs + 1, minp.y + r.y0, minp.z + r.cz)
				multiversatile.go(player, pos, { yaw = -math.pi / 2, remember = false }, function()
					player:set_look_vertical(0.35)
					core.after(4, function() log("SHOT_READY room_" .. t)
						core.after(3, function() step(i + 1) end) -- no remove_run: the player is inside; the pool has 10 slots
					end)
				end)
			end)
		end
		step(1)
	end)
end)
