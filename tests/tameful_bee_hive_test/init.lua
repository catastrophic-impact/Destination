local function log(s) core.log("action", "[BEEHIVE_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		local P = "tester"
		core.set_player_privs(P, { interact = true, shout = true, server = true })
		local b = vector.round(player:get_pos())
		core.load_area(vector.offset(b, -12, -10, -12), vector.offset(b, 12, 20, 12))
		tameful.cfg.set("max_summoned", 0)
		local hive_pos = vector.offset(b, 5, 0, 0)
		core.set_node(hive_pos, { name = "mcl_beehives:beehive" })
		core.set_node(vector.offset(hive_pos, 0, 1, 0), { name = "mcl_flowers:dandelion" })
		local o = core.add_entity(vector.offset(b, 2, 1, 0), "bees:bee")
		local bee = o:get_luaentity()
		tameful.adopt(bee, P, true)
		local id = bee._tameful_id
		check("bee is a pet", id ~= nil)
		core.after(3, function()
			check("as a pet it has no hive", bee._hive == nil)
			tameful.release(P, id)
			local t = 0
			local function poll()
				t = t + 1
				local le = bee.object:is_valid() and bee.object:get_luaentity() or nil
				if le and le._hive then
					check("released bee finds the hive again", true, "after " .. t .. " s, hive " .. core.pos_to_string(le._hive))
					log("SCENARIO_DONE"); return core.request_shutdown()
				end
				if t >= 40 then
					check("released bee finds the hive again", false, "tamed=" .. tostring(le and le.tamed) .. " valid=" .. tostring(le ~= nil) .. " active=" .. tostring(bees.is_active_time and bees.is_active_time()))
					log("SCENARIO_DONE"); return core.request_shutdown()
				end
				core.after(1, poll)
			end
			poll()
		end)
	end)
end)
