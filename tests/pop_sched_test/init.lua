-- lt test pop_sched_test --no-restart : in the social hours a villager's AI list holds our pace entry once (it used to gain ~20 copies a second), and the fight entry is still first.
local function log(s) core.log("action", "[POP_SCHED_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 20, 0)
		for x = -6, 6 do for y = 0, 5 do for z = -6, 6 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
		core.set_timeofday(0.55) -- social hours
		local v = core.add_entity(vector.offset(base, 0, 1, 0), "mobs_mc:villager"):get_luaentity()
		local child = core.add_entity(vector.offset(base, 2, 1, 0), "mobs_mc:villager", core.serialize({ child = true })):get_luaentity()
		local pace = core.registered_entities["mobs_mc:villager"].pace_around_village
		local function copies(e) local n = 0; for _, f in ipairs(e.ai_functions or {}) do if f == pace then n = n + 1 end end return n end
		core.after(12, function()
			check("social hours: the adult has the pace entry exactly once", v._schedule_name == "SOCIALIZE" and copies(v) == 1, v._schedule_name .. " " .. copies(v) .. " of " .. #v.ai_functions)
			check("social hours: the fight entry is still first", v.ai_functions[1] == populations.defend)
			check("social hours: a child (its own play schedule holds pace) has at most one", copies(child) <= 1, tostring(copies(child)))
			core.after(8, function()
				check("still once 8 s later", copies(v) == 1, tostring(copies(v)))
				log("SCENARIO_DONE"); core.request_shutdown("done")
			end)
		end)
	end)
end)
