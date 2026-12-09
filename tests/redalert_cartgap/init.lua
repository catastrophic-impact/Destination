-- Two red carts on one rail: gap kept when one catches up, and the one with more charge wins a head-on meeting.
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 10, 8, -8))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		core.after(1, function()
			for x = -3, 40 do for z = -5, 14 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(P(x, y, z), { name = "air" }) end end end
			for x = 0, 36 do core.set_node(P(x, 1, 0), { name = "mcl_minecarts:rail" }); core.set_node(P(x, 1, 9), { name = "mcl_minecarts:rail" }) end
			core.after(2, function()
				local function cart(x, z, dir, speed, charge)
					local e = core.add_entity(P(x, 1, z), "mcl_minecarts:redalert_chest_minecart"):get_luaentity()
					e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
					redalert.cart_give_battery(e, "copper", charge or 100)
					mcl_minecarts:set_velocity(e, vector.new(dir, 0, 0), speed)
					return e
				end
				local function track(tag, a, b, secs, done)
					local t, mingap = 0, 99
					local function tick()
						t = t + 0.5
						local pa, pb = a.object:get_pos(), b.object:get_pos()
						if pa and pb then
							mingap = math.min(mingap, pb.x - pa.x)
							log(("%s t=%.1f A x=%.1f B x=%.1f gap=%.1f"):format(tag, t, pa.x - base.x, pb.x - base.x, pb.x - pa.x))
						else log(tag .. " t=" .. t .. " a cart is gone") end
						if t < secs then core.after(0.5, tick) else done(mingap) end
					end
					tick()
				end
				-- 1. a fast cart catches a slow one, same direction
				local a, b = cart(0, 0, 1, 6), cart(6, 0, 1, 1)
				track("CHASE", a, b, 14, function(mingap)
					check("a fast cart catching a slow one keeps a gap", mingap >= 1.8, ("closest %.1f"):format(mingap))
					a.object:remove(); b.object:remove()
					-- 2. head-on
					local c, d = cart(2, 9, 1, 3, 100), cart(30, 9, -1, 3, 40)
					track("HEADON", c, d, 14, function(mingap)
						check("head-on: they never pass through each other", mingap > 0.5, ("closest %.1f"):format(mingap))
						check("head-on: the cart with less charge turned, the other kept going", d.object:get_pos().x - base.x > c.object:get_pos().x - base.x)
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
