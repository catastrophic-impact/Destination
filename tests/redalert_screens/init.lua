-- the two monitor sizes: placing and digging, no joining, one screen per camera, camera names, power
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function N(p, n, p2) core.set_node(p, { name = n, param2 = p2 }) end
local function dots(tex) return tonumber((tostring(tex):match("^%[livecam:[^:]*:[^:]*:[^:]*:[^:]*:(%d+):"))) or 0 end
local BIG = "redalert:monitor_big"

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(4, 1, -5))
		for x = -6, 18 do for y = 0, 8 do for z = -8, 18 do N(P(x, y, z), y == 0 and "mcl_core:stone" or "air") end end end
		local function cost(p) local _, _, _, c = redalert.charge_at(p); return c end
		local function chosen(mon, cam) local tex = redalert.monitor_picture(mon); return dots(tex) == 256, tostring(tex) end
		local function send(fields)
			for _, f in ipairs(core.registered_on_player_receive_fields) do
				if f(player, "redalert:monitor", fields) then return end
			end
		end
		core.after(2, function()
			-- two single monitors side by side on one shared wire with two cameras
			local a, b = P(0, 1, 0), P(1, 1, 0)
			N(a, "redalert:monitor", 0); N(b, "redalert:monitor", 0)
			local ba, bb = P(0, 1, 1), P(1, 1, 1)
			N(ba, "redalert:battery_0"); redalert.set_battery(ba, 500)
			N(bb, "redalert:battery_0"); redalert.set_battery(bb, 500)
			for x = 0, 4 do N(P(x, 2, 0), "redalert:wire") end
			local c1, c2 = P(5, 2, 0), P(4, 2, 1)
			N(P(5, 1, 0), "mcl_core:stone"); N(P(4, 1, 1), "mcl_core:stone")
			N(c1, "redalert:camera", 1); N(c2, "redalert:camera", 1)
			-- a large monitor, placed with the item by a player looking north
			local o = P(9, 1, 0)
			player:set_look_horizontal(0); player:set_look_vertical(0)
			local def = core.registered_nodes[BIG]
			local left = def.on_place(ItemStack(BIG), player, { type = "node", under = P(9, 0, 0), above = o })
			local names = { core.get_node(o).name, core.get_node(P(10, 1, 0)).name, core.get_node(P(9, 2, 0)).name, core.get_node(P(10, 2, 0)).name }
			check("the large monitor places four blocks to the right and up", table.concat(names, " ") == BIG .. " " .. BIG .. "_10 " .. BIG .. "_01 " .. BIG .. "_11", table.concat(names, " "))
			check("the item is used up", left:is_empty() or core.is_creative_enabled("tester"), left:to_string())
			local g = redalert.monitor_group(P(10, 2, 0))
			check("every block belongs to the one screen", g.n == 2 and vector.equals(g.origin, o), core.pos_to_string(g.origin))
			N(P(15, 2, 0), "mcl_core:stone")
			def.on_place(ItemStack(BIG), player, { type = "node", under = P(14, 0, 0), above = P(14, 1, 0) })
			check("it is not placed where one of the four spots is taken", core.get_node(P(14, 1, 0)).name == "air")
			local bg = P(10, 1, 1) -- behind a block that is not the screen's origin
			N(bg, "redalert:battery_0"); redalert.set_battery(bg, 500)
			for x = 11, 12 do N(P(x, 1, 0), "redalert:wire") end
			local c3 = P(13, 1, 0); N(c3, "redalert:camera", 1)
			core.after(5, function()
				check("a new screen picks no camera by itself", cost(ba) == 2 and cost(bg) == 4, tostring(cost(ba)) .. " / " .. tostring(cost(bg)))
				check("monitors side by side stay separate", redalert.monitor_group(a).n == 1 and #redalert.monitor_cameras(a) == 2 and #redalert.monitor_cameras(b) == 2)
				check("a screen shows the chosen camera", redalert.monitor_choose(a, c1))
				check("another screen cannot take it", not redalert.monitor_choose(b, c1))
				check("but can show the other one", redalert.monitor_choose(b, c2))
				check("the large screen shows its camera", redalert.monitor_choose(P(10, 2, 0), c3))
				core.after(5, function()
					check("the two single screens (one network) cost 2 each with a camera", cost(ba) == 4, tostring(cost(ba)))
					check("both single screens are live", chosen(a) and chosen(b))
					check("the large screen costs 5", cost(bg) == 5, tostring(cost(bg)))
					check("the large screen is live with 256 dots", chosen(o))
					local _, view = redalert.monitor_objects(o)
					local at = view and view:get_pos()
					check("its picture covers the four blocks", at ~= nil and math.abs(view:get_properties().visual_size.x - 1.875) < 0.01 and math.abs(at.x - (o.x + 0.5)) < 0.01 and math.abs(at.y - (o.y + 0.5)) < 0.01, at and core.pos_to_string(at, 2))
					redalert.monitor_set(a, false)
					check("switching a screen off frees its camera", redalert.monitor_choose(b, c1))
					redalert.monitor_set(a, true)
					check("the screen switched on again has no camera", core.get_meta(a):get_string("cam") == "")
					check("and the camera it had stays with the other screen", not redalert.monitor_choose(a, c1))
					core.registered_nodes["redalert:monitor"].on_rightclick(a, core.get_node(a), player)
					local list = redalert.monitor_cameras(a)
					local free = vector.equals(list[1], c2) and 1 or 2
					send({ cams = "CHG:" .. free })
					check("picking in the window works", core.get_meta(a):get_string("cam") == core.pos_to_string(c2))
					send({ camname = "  Front door  ", rename = "x" })
					check("the window names the camera", redalert.camera_name(c2) == "Front door", "'" .. redalert.camera_name(c2) .. "'")
					redalert.camera_rename(c1, string.rep("\195\169", 50))
					check("names are cut at 30 characters", #redalert.camera_name(c1) == 60, tostring(#redalert.camera_name(c1)))
					redalert.monitor_set(P(10, 2, 0), false)
					core.after(4, function()
						check("switching off from any block stops the large screen", redalert.monitor_picture(o) == nil and cost(bg) == 0, tostring(cost(bg)))
						for _, obj in ipairs(core.get_objects_inside_radius(o, 6)) do if not obj:is_player() and obj:get_luaentity().name == "__builtin:item" then obj:remove() end end
						core.dig_node(P(10, 2, 0))
						local gone = true
						for _, q in ipairs({ o, P(10, 1, 0), P(9, 2, 0), P(10, 2, 0) }) do gone = gone and core.get_node(q).name == "air" end
						local items = 0
						for _, obj in ipairs(core.get_objects_inside_radius(o, 6)) do
							local e = obj:get_luaentity()
							if e and e.name == "__builtin:item" and ItemStack(e.itemstring):get_name() == BIG then items = items + ItemStack(e.itemstring):get_count() end
						end
						check("digging one block takes the whole large monitor", gone)
						check("and gives one item back", items == 1, items .. " items")
						local grid = {}
						for i, v in ipairs({ "redalert:monitor", "redalert:monitor", "", "redalert:monitor", "redalert:monitor" }) do grid[i] = ItemStack(v) end
						local made = core.get_craft_result({ method = "normal", width = 3, items = grid }).item:get_name()
						check("four monitors craft a large one", made == BIG, made)
						log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
					end)
				end)
			end)
		end)
	end)
end)
