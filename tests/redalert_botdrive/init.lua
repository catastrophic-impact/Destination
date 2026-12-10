local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
local arrivals = {}
local at = redalert.cart_at_station
redalert.cart_at_station = function(e) arrivals[e] = (arrivals[e] or 0) + 1; return at(e) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, z) return vector.offset(base, x, 1, z) end
		player:set_pos(vector.offset(base, 15, 8, -8))
		core.after(1, function()
			for x = -3, 40 do for z = -8, 60 do core.set_node(vector.offset(base, x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(vector.offset(base, x, y, z), { name = "air" }) end end end
			local function line(x1, x2, z) for x = x1, x2 do core.set_node(P(x, z), { name = "mcl_minecarts:rail" }) end end
			local function station(x, z)
				core.set_node(P(x, z), { name = "redalert:station_rail" })
				core.set_node(P(x, z + 1), { name = "redalert:battery_0" }); redalert.set_battery(P(x, z + 1), 500, false)
			end
			local item = core.registered_items["redalert:bot"]
			local function place(x, z)
				local before = #core.get_objects_inside_radius(P(x, z), 1)
				local stack = ItemStack("redalert:bot")
				local left = item.on_place(stack, player, { type = "node", under = P(x, z), above = vector.offset(P(x, z), 0, 1, 0) })
				for _, o in ipairs(core.get_objects_inside_radius(P(x, z), 1.5)) do
					local le = o:get_luaentity()
					if le and le.name == B.ENTITY then return le end
				end
			end
			line(0, 14, 0); station(0, 0)      -- A: shuttle line
			line(0, 14, 6)                      -- B: second line, one gap away from A (z 1 is the battery row)
			line(0, 5, 12); core.set_node(P(6, 12), { name = "mcl_hoppers:hopper" }); line(7, 12, 12) -- C: broken by a hopper
			line(0, 14, 20); station(0, 20)    -- D: route-break line
			core.after(2, function()
				local a = place(10, 0)
				check("a bot can be placed on a path without one", a ~= nil)
				redalert.cart_give_battery(a, "diamond"); redalert.cart_set_charge(a, 100)
				local a2 = place(6, 0)
				check("a second bot on the same path is refused", a2 == nil)
				local b = place(6, 6)
				check("a bot on a separate path is allowed", b ~= nil)
				local cartstack = ItemStack("redalert:chest_cart")
				check("a red cart is refused where a bot is", redalert.can_place_vehicle(P(3, 0), player, false) == false)
				local c1, c2 = place(2, 12), place(10, 12)
				check("a hopper in the line makes two paths", c1 ~= nil and c2 ~= nil)
				for _, e in ipairs({ b, c1, c2 }) do if e then e.object:remove() end end
				-- shuttle
				log("A start " .. B.status(a))
				core.after(10, function()
					log(("after 10 s: x=%.1f held=%s arrivals=%d charge=%d | %s"):format(a.object:get_pos().x - base.x, tostring(redalert.station_holds(a)), arrivals[a] or 0, a._redalert_charge, B.status(a)))
					check("it drove to the Station Rail by itself and was charged", (arrivals[a] or 0) >= 1 and a._redalert_charge > 100, tostring(arrivals[a]) .. " / " .. tostring(a._redalert_charge))
				end)
				core.after(45, function()
					check("it keeps shuttling: charger visited again after the dead end", (arrivals[a] or 0) >= 3, tostring(arrivals[a]))
					a.object:remove()
					core.after(1, function()
					-- empty crawl (the shuttle emptied the 500 power station battery: refill it)
					redalert.set_battery(P(0, 1), 500, false)
					local d = place(10, 0)
					redalert.cart_give_battery(d, "diamond"); redalert.cart_set_charge(d, 0)
					core.after(2, function()
						local v = d.object:get_velocity()
						local sc = B.scan(d)
						log(("D debug: cap=%s charge=%s look=%s scan=%s pos=%s v=%.2f valid=%s"):format(tostring(d._redalert_cap), tostring(d._redalert_charge), tostring(d._ra_look), sc and sc.dist or "nil", core.pos_to_string(vector.round(d.object:get_pos())), vector.length(v), tostring(d.object:is_valid())))
						check("empty it crawls at about half speed", math.abs(v.x) > 0.8 and math.abs(v.x) < 2, ("vx %.2f"):format(v.x))
						log("D status " .. B.status(d))
						core.after(16, function()
							log(("D end: x=%.1f held=%s arrivals=%s charge=%s v=%.2f status=%s"):format(d.object:get_pos().x - base.x, tostring(redalert.station_holds(d)), tostring(arrivals[d]), tostring(d._redalert_charge), vector.length(d.object:get_velocity()), B.status(d)))
							check("empty it reaches the charger and gets charge", d._redalert_charge > 0 and (arrivals[d] or 0) >= 1, tostring(d._redalert_charge))
							d.object:remove()
							-- route broken
							local r = place(8, 20)
							redalert.cart_give_battery(r, "diamond"); redalert.cart_set_charge(r, 100)
							core.after(1.5, function()
								core.set_node(P(0, 20), { name = "air" }) -- the charger goes while it rolls to it
								core.after(6, function()
									log(("R status %s broken=%s goal=%s x=%.1f v=%.2f"):format(B.status(r), tostring(r._ra_broken), tostring(r._ra_goal), r.object:get_pos().x - base.x, vector.length(r.object:get_velocity())))
									check("a lost charger = Route broken and it stands still", B.status(r):find("Route broken") ~= nil and vector.length(r.object:get_velocity()) < 0.3, B.status(r))
									station(0, 20)
									core.after(4, function()
										check("mended, it drives again", r._ra_broken == nil, B.status(r))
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
	end)
end)
