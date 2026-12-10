local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.round(player:get_pos())
		local function P(x, z) return vector.offset(base, x, 0, z) end
		for x = 0, 12 do core.set_node(P(x, 4), { name = "mcl_minecarts:rail" }); core.set_node(P(x, 7), { name = "mcl_minecarts:rail" }) end
		core.set_node(P(12, 5), { name = "mcl_minecarts:rail" }) -- a corner
		local function ride(name, z)
			local obj = core.add_entity(P(1, z), name)
			local e = obj:get_luaentity()
			e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
			core.after(1, function() mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3) end)
			return obj
		end
		local bot, cart = ride("mcl_minecarts:redalert_sentry_bot_minecart", 4), ride("mcl_minecarts:redalert_sentry_minecart", 7)
		local t, wrong, cart_set, far = 0, nil, false, 0
		core.register_globalstep(function(dtime)
			t = t + dtime
			if t > 8 or not bot:is_valid() then return end
			far = math.max(far, bot:get_pos().x - base.x)
			local range, speed = bot:get_animation()
			if t > 0.5 and not (range.x == 0 and range.y == 60 and speed == 20) then wrong = wrong or ("at %.1f s: %d..%d speed %d"):format(t, range.x, range.y, speed) end
			local r, sp = cart:get_animation()
			if r.y == 0 and sp == 1 then cart_set = true end
		end)
		core.after(9, function()
			check("the bot rode the track", far > 9, ("x %.1f"):format(far))
			check("the stock step does set the animation (seen on the cart)", cart_set)
			check("the bot keeps its float the whole time", wrong == nil, wrong)
			log("SCENARIO_DONE"); core.request_shutdown()
		end)
	end)
end)
