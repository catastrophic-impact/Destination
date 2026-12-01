-- Wiki screenshots for Dungeoneer: one "type_<id>" shot per dungeon type (the largest ordinary room, looking east, monsters kept), HUD hidden.
local TYPES = { "castle", "sunken", "storm" }
local TIER = 3
local function log(s) core.log("action", "[WDS] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, creative = true })
		player:set_armor_groups({ immortal = 1 })
		core.register_on_player_hpchange(function(p, hp_change) if p:get_player_name() == "tester" and hp_change < 0 then return 0, true end end, true)
		player:hud_set_flags({ hotbar = false, healthbar = false, breathbar = false, crosshair = false, wielditem = false, minimap = false, basic_debug = false, chat = false })
		local function nxt(i)
			local ty = TYPES[i]
			if not ty then log("SHOTS_DONE"); return core.request_shutdown("done") end
			dungeoneer.new_run(TIER, ty, function(run)
				local minp = multiversatile.slot_area("dungeon", run.slot)
				local l = dungeoneer.run_layout(run)
				local r
				for _, c in ipairs(l.rooms) do if c.kind == "room" and (not r or c.hs > r.hs) then r = c end end
				r = r or l.start
				multiversatile.go(player, vector.new(minp.x + r.cx - r.hs + 2, minp.y + r.y0, minp.z + r.cz), { yaw = -math.pi / 2, remember = false }, function()
					player:set_look_vertical(0.15)
					core.after(8, function() log("SHOT_READY type_" .. ty); core.after(10, function() nxt(i + 1) end) end)
				end)
			end)
		end
		nxt(1)
	end)
end)
