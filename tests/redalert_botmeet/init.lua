-- Two bots driven at each other on one line of rail. Records x and direction once a second.
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, z) return vector.offset(base, x, 1, z) end
		player:set_pos(vector.offset(base, 15, 8, -8))
		core.after(1, function()
			for x = -3, 40 do for z = -8, 8 do core.set_node(vector.offset(base, x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(vector.offset(base, x, y, z), { name = "air" }) end end end
			for x = 0, 30 do core.set_node(P(x, 0), { name = "mcl_minecarts:rail" }) end
			core.after(2, function()
				player:set_pos(vector.offset(base, 15, 1, -4))
				local function bot(x, charge)
					local e = core.add_entity(P(x, 0), "mcl_minecarts:redalert_bot_minecart"):get_luaentity()
					e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
					e._redalert_opts = { owner = "tester" }
					redalert.cart_give_battery(e, "diamond"); redalert.cart_set_charge(e, charge)
					return e
				end
				local a, b = bot(2, 200), bot(28, 100)
				mcl_minecarts:set_velocity(a, vector.new(1, 0, 0), 3)
				mcl_minecarts:set_velocity(b, vector.new(-1, 0, 0), 3)
				local flips = { a = 0, b = 0 }
				local lastdir = { a = 1, b = -1 }
				for i = 1, 14 do core.after(i * 0.5, function()
					local function rec(n, e)
						local pa, v = e.object:get_pos(), e.object:get_velocity()
						local d = v.x > 0.3 and 1 or (v.x < -0.3 and -1 or 0)
						if d ~= 0 and d ~= lastdir[n] then flips[n] = flips[n] + 1; lastdir[n] = d end
						return ("%s x=%.1f vx=%.1f"):format(n, pa.x - base.x, v.x)
					end
					log(("t=%.1f %s | %s"):format(i * 0.5, rec("a", a), rec("b", b)))
				end) end
				core.after(8, function()
					check("nobody turned around", flips.a == 0 and flips.b == 0, ("a flips %d, b flips %d"):format(flips.a, flips.b))
					local xa, xb = a.object:get_pos().x - base.x, b.object:get_pos().x - base.x
					check("they passed through each other", xa > xb, ("a x=%.1f b x=%.1f"):format(xa, xb))
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
