local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(0, 3, -6))
		core.after(1, function()
			for x = -14, 14 do for z = -8, 8 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(P(x, y, z), { name = "air" }) end end end
			player:set_pos(P(0, 1, -6)) -- onto the platform (redalert_bots.md: vanishing bot)
			local pad = P(-5, 1, 2)
			core.set_node(pad, { name = B.PAD }); core.set_node(P(-5, 1, 3), { name = "redalert:battery_0" }); redalert.set_battery(P(-5, 1, 3), 500)
			local empty = function() return redalert.cell_set(ItemStack("redalert:cell_copper"), 0) end
			core.after(2, function()
				-- placed on the pad the way a player does it, then given an empty battery
				player:set_pos(P(-5, 1, -1))
				core.registered_items[B.ITEM].on_place(ItemStack(B.ITEM), player, { type = "node", under = pad, above = vector.offset(pad, 0, 1, 0) })
				local e
				for _, o in ipairs(core.get_objects_inside_radius(pad, 2)) do local le = o:get_luaentity(); if le and le.name == B.SENTRY then e = le end end
				local function state() return e and ("charge " .. B.charge(e) .. " pos " .. core.pos_to_string(vector.subtract(e.object:get_pos(), base), 1)) or "no bot" end
				core.after(2, function()
					B.set_battery(e, empty())
					core.after(6, function()
						check("placed on a pad, an empty bot charges", B.charge(e) >= 80, state())
						e.object:remove()
						e = B.deploy(ItemStack(B.ITEM), P(3, 1, 2), "tester"):get_luaentity()
						core.after(3, function()
							check("without a battery it stays where it is", vector.distance(e.object:get_pos(), P(3, 1, 2)) < 1, state())
							B.set_battery(e, empty())
							core.after(3, function()
								local gone = vector.distance(e.object:get_pos(), P(3, 1, 2))
								check("empty and away from the pad, it crawls toward it, slowly", gone > 0.3 and gone < 7 and B.charge(e) == 0, ("moved %.1f in 3 s, %s"):format(gone, state()))
								core.after(30, function()
									check("it reaches the pad and charges full", B.charge(e) >= 195, state())
									log("SCENARIO_DONE"); core.request_shutdown()
								end)
							end)
						end)
					end)
				end)
			end)
		end)
	end)
end)
