local storage = core.get_mod_storage()
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function cart_near(pos)
	for obj in core.objects_inside_radius(pos, 0.9) do
		local e = obj:get_luaentity()
		if e and e.name:find("minecart") then return obj, e end
	end
end

if storage:get_int("phase") == 1 then
	core.after(3, function()
		local base = core.string_to_pos(storage:get_string("base"))
		local st = vector.offset(base, 30, 1, 9)
		core.forceload_block(st, true)
		core.after(4, function()
			local obj, e = cart_near(st)
			local d = e and e._redalert_dir
			check("after a restart the waiting cart keeps its heading", d and d.x == -1, d and core.pos_to_string(d) or tostring(obj))
			redalert.set_battery(vector.offset(st, 0, 0, 1), 100, false)
			core.after(6, function()
				local left = obj and obj:get_pos()
				check("it then leaves that way", left and left.x < st.x - 1, left and string.format("x=%.2f", left.x - base.x))
				log("PERSIST_DONE"); core.request_shutdown()
			end)
		end)
	end)
	return
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 4, 0))
		core.after(1, function()
			for x = -3, 40 do for y = 0, 4 do for z = -3, 12 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z) return vector.offset(base, x, 1, z) end
			local function line(z) for x = 24, 36 do core.set_node(P(x, z), { name = "mcl_minecarts:rail" }) end
				core.set_node(P(30, z), { name = "redalert:station_rail" }); core.set_node(P(30, z + 1), { name = "redalert:battery_0" }) end
			-- yaw 0 looks north (+z), -pi/2 looks east (+x)
			local cases = {
				{ z = -2, yaw = -math.pi / 2, sign = 1, name = "placed facing east leaves east" },
				{ z = 1, yaw = math.pi / 2, sign = -1, name = "placed facing west leaves west" },
				{ z = 4, yaw = math.rad(1), sign = -1, name = "one degree west of straight across leaves west" },
				{ z = 7, yaw = 0, sign = 1, name = "exactly across takes the default (east)" },
			}
			for _, c in ipairs(cases) do line(c.z) end
			line(9)
			core.after(1, function()
				for _, c in ipairs(cases) do redalert.set_battery(P(30, c.z + 1), 100, false) end
				local function place(z, yaw)
					player:set_look_horizontal(yaw)
					mcl_minecarts.place_minecart(ItemStack("mcl_minecarts:minecart"), { type = "node", under = P(30, z), above = vector.offset(P(30, z), 0, 1, 0) }, player)
				end
				for _, c in ipairs(cases) do place(c.z, c.yaw); c.cart = cart_near(P(30, c.z)) end
				core.after(7, function()
					for _, c in ipairs(cases) do
						local x = c.cart and c.cart:get_pos().x - base.x
						check(c.name, x and (x - 30) * c.sign > 1, x and string.format("x=%.2f", x))
					end
					-- unpowered station (empty battery): place facing east, then turn it with the screwdriver on the held cart
					redalert.set_battery(P(30, 10), 100, false)
					place(9, -math.pi / 2)
					local obj, e = cart_near(P(30, 9))
					core.after(1, function()
						screwdriver.handler(ItemStack("screwdriver:screwdriver"), player, { type = "object", ref = obj }, screwdriver.ROTATE_FACE, 200)
						local d = e._redalert_dir
						check("screwdriver on the held cart turns it west", d and d.x == -1, d and core.pos_to_string(d))
						local def = core.registered_nodes["redalert:station_rail"]
						def.on_rotate(P(30, 9), nil, player); local d1 = e._redalert_dir
						def.on_rotate(P(30, 9), nil, player); local d2 = e._redalert_dir
						check("screwdriver on the rail turns it back and forth", d1.x == 1 and d2.x == -1)
						redalert.set_battery(P(30, 10), 0, false)
						storage:set_string("base", core.pos_to_string(base)); storage:set_int("phase", 1)
						core.after(1, function()
							check("without power the cart is still waiting", math.abs(obj:get_pos().x - base.x - 30) < 0.3, string.format("x=%.2f", obj:get_pos().x - base.x))
							log("SCENARIO_DONE"); core.request_shutdown()
						end)
					end)
				end)
			end)
		end)
	end)
end)
