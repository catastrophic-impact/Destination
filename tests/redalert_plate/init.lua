local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local actions = 0
local orig = redalert.hand_action
redalert.hand_action = function(pos) actions = actions + 1; return orig(pos) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, z, y) return vector.offset(base, x, y or 1, z) end
		for x = -4, 6 do for z = -4, 6 do
			core.set_node(P(x, z, 0), { name = "mcl_core:stone" }); for y = 1, 3 do core.set_node(P(x, z, y), { name = "air" }) end
		end end
		core.set_node(P(0, 0), { name = "mcl_pressureplates:pressure_plate_stone_off" })
		local on, off = vector.offset(P(0, 0), 0, -0.45, 0), vector.offset(P(3, 0), 0, -0.45, 0)
		player:set_pos(off)
		local function step(t, f) core.after(t, f) end
		step(2, function() actions = 0; player:set_pos(on) end)
		step(7, function()
			check("stepping on and standing 5 s is one action", actions == 1, tostring(actions))
			player:set_pos(off)
		end)
		step(7.5, function() player:set_pos(on) end)
		step(10, function()
			check("stepping back on after 0.5 s is a new action", actions == 2, tostring(actions) .. " " .. core.get_node(P(0, 0)).name)
			player:set_pos(off)
		end)
		step(15, function()
			check("stepping off does nothing", actions == 2, tostring(actions))
			player:set_pos(on)
		end)
		step(18, function()
			check("and the next step counts again", actions == 3, tostring(actions))
			log("SCENARIO_DONE"); core.request_shutdown()
		end)
	end)
end)
