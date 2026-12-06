local function log(s) core.log("action", "[EFFECTS_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, server = true })
		local b = vector.round(player:get_pos())
		core.load_area(vector.offset(b, -4, -4, 2), vector.offset(b, 4, 12, 13)) -- make sure the blocks are loaded before building
		-- ordinary water placed anywhere (no special region): a basin 3 deep
		for x = -3, 3 do for z = 5, 11 do for y = -3, 8 do
			local rim = (x == -3 or x == 3 or z == 5 or z == 11)
			local node = "air"
			if y == -3 then node = "mcl_core:stone" elseif rim and y <= 0 then node = "mcl_core:stone" elseif y <= -1 and not rim then node = "mcl_core:water_source" end
			core.set_node(vector.new(b.x + x, b.y + y, b.z + z), { name = node })
		end end end
		log("DIAG basin water node: " .. core.get_node(vector.new(b.x, b.y - 1, b.z + 8)).name .. ", player at " .. vector.to_string(player:get_pos()))
		local function press(fields) for _, f in ipairs(core.registered_on_player_receive_fields) do f(player, "effects:main", fields) end end
		check("all effects are off by default", not effects.enabled("splash") and not effects.enabled("waterfall"))
		check("the screen lists both effects", effects.screen.formspec("tester"):find("fx_splash", 1, true) and effects.screen.formspec("tester"):find("fx_waterfall", 1, true))
		local c0 = effects.splash.count
		core.add_item(vector.new(b.x, b.y + 9, b.z + 8), "mcl_core:stone")
		core.after(3, function()
			check("off: a dropped item does not splash", effects.splash.count == c0)
			core.set_player_privs("tester", { interact = true, shout = true }) -- no server priv: not allowed to change
			press({ fx_splash = "true" })
			check("a player without the server privilege cannot switch it on", not effects.enabled("splash"))
			core.set_player_privs("tester", { interact = true, shout = true, server = true })
			press({ fx_splash = "true" }); press({ fx_waterfall = "true" })
			check("the owner switches both on in the screen", effects.enabled("splash") and effects.enabled("waterfall"))
			c0 = effects.splash.count
			core.add_item(vector.new(b.x, b.y + 9, b.z + 8), "mcl_core:stone")
			core.after(3, function()
			check("a dropped item splashes once", effects.splash.count == c0 + 1, "count " .. (effects.splash.count - c0) .. ", speed " .. string.format("%.1f", effects.splash.last_speed))
			local c1 = effects.splash.count
			player:set_pos(vector.new(b.x, b.y + 7, b.z + 8))
			core.after(3, function()
				check("the player falling in splashes", effects.splash.count > c1, "count " .. (effects.splash.count - c1) .. ", speed " .. string.format("%.1f", effects.splash.last_speed))
				local c2 = effects.splash.count
				core.add_item(vector.new(b.x + 1, b.y - 1, b.z + 8), "mcl_core:stone") -- already in the water: no splash
				core.after(2, function()
					check("an item appearing inside the water does not splash", effects.splash.count == c2)
					local cm = effects.splash.count
					local cow = core.add_entity(vector.new(b.x, b.y + 8, b.z + 8), "mobs_mc:cow")
					log("DIAG cow spawned: " .. tostring(cow ~= nil))
					local last_y, ticks = nil, 0
					local function probe() ticks = ticks + 1
						if cow and cow:get_pos() then local y = cow:get_pos().y
							log(("DIAG cow y=%.2f dy/0.2s=%s node=%s"):format(y, last_y and string.format("%.2f", y - last_y) or "-", core.get_node(vector.round(cow:get_pos())).name))
							last_y = y end
						if ticks < 14 then core.after(0.2, probe) end end
					probe()
					core.after(3, function() check("a cow falling in splashes", effects.splash.count == cm + 1, "count " .. (effects.splash.count - cm)) end)
					-- sideways entry: a flat floor with a pool whose surface is level with it, far from the basin; the player is flung in horizontally (no drop)
					core.after(6, function()
						local o = vector.offset(b, 12, 0, 0)
						core.load_area(vector.offset(o, -4, -4, -4), vector.offset(o, 4, 4, 12))
						for x = -3, 3 do for z = -3, 10 do
							core.set_node(vector.new(o.x + x, o.y - 2, o.z + z), { name = "mcl_core:stone" })
							for y = 0, 3 do core.set_node(vector.new(o.x + x, o.y + y, o.z + z), { name = "air" }) end
							core.set_node(vector.new(o.x + x, o.y - 1, o.z + z), { name = z >= 3 and "mcl_core:water_source" or "mcl_core:stone" })
						end end
						player:set_pos(vector.new(o.x, o.y, o.z))
						core.after(2, function()
							local cs = effects.splash.count
							local t = 0
							local function push() -- repeated pushes: friction on the floor eats a single one
								t = t + 1
								player:add_velocity(vector.new(0, 0, 6))
								if t < 30 and player:get_pos().z < o.z + 5 then core.after(0.05, push) end
							end
							push()
							core.after(2.5, function()
								check("flung sideways into water at walking speed or more: no splash", effects.splash.count == cs and player:get_pos().z > o.z + 3,
									("z %.1f, count %d"):format(player:get_pos().z - o.z, effects.splash.count - cs))
							end)
						end)
					end)
					-- waterfall: a source on a shelf 8 up flows off the edge and falls into the basin
					local function N(x, y, z, name) core.set_node(vector.new(b.x + x, b.y + y, b.z + z), { name = name }) end
					for x = -1, 1 do for z = 3, 5 do N(x, 7, z, "mcl_core:stone") end end
					N(-1, 8, 5, "mcl_core:stone"); N(1, 8, 5, "mcl_core:stone"); N(0, 8, 4, "mcl_core:stone"); N(0, 8, 3, "mcl_core:stone")
					N(-1, 8, 6, "mcl_core:stone"); N(1, 8, 6, "mcl_core:stone")
					N(0, 8, 5, "mcl_core:water_source")
					local waited = 0
					local function wait()
						waited = waited + 1
						if effects.waterfall.points == 0 and waited < 40 then return core.after(1, wait) end
						check("waterfall landing in water makes spray", effects.waterfall.points >= 1 and effects.waterfall.last_height >= 5,
							("points %d, column height %d, after %ds"):format(effects.waterfall.points, effects.waterfall.last_height, waited))
						log("SCENARIO_DONE"); core.request_shutdown("done")
					end
					core.after(12, wait) -- the sideways phase above runs first (about 11 s)
				end)
			end)
			end)
		end)
	end)
end)
