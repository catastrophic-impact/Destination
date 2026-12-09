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
			player:set_pos(P(0, 1, -6))
			local pad = P(-5, 1, 2)
			core.set_node(pad, { name = B.PAD })
			for i = 0, 1 do core.set_node(P(-5, 1 + i, 3), { name = "redalert:battery_0" }); redalert.set_battery(P(-5, 1 + i, 3), 500) end
			local empty = function() return redalert.cell_set(ItemStack("redalert:cell_copper"), 0) end
			core.after(2, function()
				player:set_pos(P(-5, 1, -1))
				local a = B.deploy(ItemStack(B.ITEM), pad, "tester"):get_luaentity()
				local b = B.deploy(ItemStack(B.ITEM), P(-1, 1, 2), "tester"):get_luaentity()
				local c = B.deploy(ItemStack(B.ITEM), P(-1, 1, 4), "tester"):get_luaentity()
				core.after(2, function()
					B.set_battery(a, empty()); B.set_battery(b, empty()); B.set_battery(c, empty())
					local t, a_full, b_full, c_full = 0, nil, nil, nil
					local function poll()
						t = t + 2
						local ca, cb, cc = B.charge(a), B.charge(b), B.charge(c)
						log(("t=%d A %d B %d C %d"):format(t, ca, cb, cc))
						a_full = a_full or (ca >= 195 and t); b_full = b_full or (cb >= 195 and t); c_full = c_full or (cc >= 195 and t)
						if (a_full and b_full and c_full) or t >= 80 then
							check("bot on the pad charges full", a_full ~= nil, tostring(a_full))
							check("second bot gets the pad and charges full", b_full ~= nil, tostring(b_full))
							check("third bot gets the pad and charges full", c_full ~= nil, tostring(c_full))
							log("SCENARIO_DONE"); core.request_shutdown()
						else core.after(2, poll) end
					end
					poll()
				end)
			end)
		end)
	end)
end)
