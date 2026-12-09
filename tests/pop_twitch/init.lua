-- Twitch recorder (flat world): villagers walk to a bell; every server step each villager's facts go to the log as
-- "[TW] t name x y z yaw tyaw vx vy vz anim act dt". Analyse with tests/pop_twitch/analyse.py.
-- settings: pop_twitch_n (villagers, default 1), pop_twitch_dist (start distance to bell, default 18), pop_twitch_secs (default 25),
-- pop_twitch_spacing (default true), pop_twitch_arms (default true)
local function log(s) core.log("action", "[TW] " .. s) end
local N = tonumber(core.settings:get("pop_twitch_n")) or 1
local DIST = tonumber(core.settings:get("pop_twitch_dist")) or 18
local SECS = tonumber(core.settings:get("pop_twitch_secs")) or 25
local SPACING = core.settings:get_bool("pop_twitch_spacing", true)
local function ground(x, z)
	for y = 60, -10, -1 do
		local n = core.get_node({ x = x, y = y, z = z }).name
		if n ~= "air" and n ~= "ignore" then return y end
	end
end
local vs, recording, t0 = {}, false, 0
core.register_globalstep(function(dtime)
	if not recording then return end
	local now = core.get_us_time() / 1e6 - t0
	for i, e in ipairs(vs) do
		local o = e.object
		local p = o and o:get_pos()
		if p then
			local v, r = o:get_velocity(), o:get_rotation()
			log(string.format("%.3f v%d %.3f %.3f %.3f %.4f %.4f %.3f %.3f %.3f %s %s %.3f", now, i, p.x, p.y, p.z, r.y, e._target_yaw or 0, v.x, v.y, v.z,
				tostring(e._current_animation), tostring(e._active_activity), dtime))
		end
	end
end)
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.set_player_privs("tester", { interact = true, shout = true, server = true, fly = true, noclip = true })
	core.after(8, function()
		populations.spacing_enabled = SPACING
		populations.social_pacing = core.settings:get_bool("pop_twitch_pace", true)
		populations.bell_hysteresis_enabled = core.settings:get_bool("pop_twitch_hyst", true)
		populations.talk_exempt = core.settings:get_bool("pop_twitch_exempt", true)
		populations.social_enabled = core.settings:get_bool("pop_twitch_social", true)
		core.emerge_area(vector.new(-40, -10, -40), vector.new(60, 40, 40), function(_, _, remaining)
			if remaining ~= 0 then return end
			local gy = ground(0, 0)
			player:set_pos(vector.new(DIST / 2, gy + 10, 14))
			core.after(2, function()
				for dy = 1, 3 do core.set_node(vector.new(0, gy + dy, 0), { name = "mcl_core:cobble" }) end
				core.set_node(vector.new(0, gy + 4, 0), { name = "mcl_bells:bell", param2 = 0 })
				core.set_timeofday(0.55)
				for i = 1, N do
					local e = core.add_entity(vector.new(DIST, gy + 1, (i - 1) * 2 - N), "mobs_mc:villager")
					vs[#vs + 1] = e:get_luaentity()
				end
				t0 = core.get_us_time() / 1e6
				recording = true
				core.after(SECS, function() recording = false; log("DONE"); core.log("action", "[POP_TWITCH_TEST] SCENARIO_DONE"); core.request_shutdown("done") end)
			end)
		end)
	end)
end)
