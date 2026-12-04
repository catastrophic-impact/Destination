local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 6, -4))
		local function P(x, z, y) return vector.offset(base, x, y or 1, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		local function name(p) return core.get_node(p).name end
		core.after(1, function()
			for x = -3, 10 do for z = -3, 12 do N(P(x, z, 0), "mcl_core:stone"); for y = 1, 3 do N(P(x, z, y), "air") end end end
			-- z=0: no power; z=6: next to a charged battery
			N(P(0, 0), "mcl_hoppers:hopper"); N(P(0, 6), "mcl_hoppers:hopper")
			N(P(0, 7), "redalert:battery_0"); redalert.set_battery(P(0, 7), 100, false)
			core.after(2, function()
				for _, z in ipairs({ 0, 6 }) do N(P(1, z), "mcl_redstone_torch:redstoneblock"); mcl_redstone.update_node(P(0, z)) end
				core.after(4, function()
					check("without power a signal switches the hopper off", name(P(0, 0)) == "mcl_hoppers:hopper_disabled", name(P(0, 0)))
					check("on a battery it switches off too", name(P(0, 6)) == "mcl_hoppers:hopper_disabled", name(P(0, 6)))
					local c = core.get_meta(P(0, 7)):get_int("charge")
					check("and that costs nothing", c == 100, tostring(c))
					for _, z in ipairs({ 0, 6 }) do N(P(1, z), "air"); mcl_redstone.update_node(P(0, z)) end
					core.after(4, function()
						check("removing the signal switches it on again", name(P(0, 0)) == "mcl_hoppers:hopper" and name(P(0, 6)) == "mcl_hoppers:hopper", name(P(0, 0)) .. " " .. name(P(0, 6)))
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
