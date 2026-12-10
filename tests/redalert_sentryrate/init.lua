-- Sentry shoot rate: a standing bot, one high-health target; records the time between bolts for bow and crossbow.
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
local times = {}
local shoot = B.shoot
B.shoot = function(...) times[#times + 1] = core.get_us_time() / 1e6; return shoot(...) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(10, 8, -8))
		core.after(1, function()
			for x = -3, 40 do for z = -8, 14 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 6 do core.set_node(P(x, y, z), { name = "air" }) end end end
			for x = 0, 36 do core.set_node(P(x, 1, 0), { name = "mcl_minecarts:rail" }) end
			core.after(2, function()
				player:set_pos(P(10, 1, -5))
				local e = core.add_entity(P(5, 1, 0), "mcl_minecarts:redalert_bot_minecart"):get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_opts = { owner = "tester" }
				B.targets(e)
				redalert.cart_give_battery(e, "diamond")
				local spider = core.add_entity(P(9, 1, 3), "mobs_mc:spider"):get_luaentity()
				local keep = core.after(0, function() end)
				local function pin() if spider.object:is_valid() then spider.health = 1000; spider.object:set_pos(P(9, 1, 3)) end end
				for i = 1, 400 do core.after(i * 0.1, pin) end
				local function phase(tool, secs, after)
					redalert.cart_give_tool(e, "tool", tool)
					times = {}
					core.after(secs, function()
						local gaps = {}
						for i = 2, #times do gaps[#gaps + 1] = times[i] - times[i - 1] end
						local sum = 0; for _, g in ipairs(gaps) do sum = sum + g end
						log(("%s: %d bolts in %d s, mean gap %.2f s"):format(tool, #times, secs, #gaps > 0 and sum / #gaps or 0))
						after(#gaps > 0 and sum / #gaps or 0)
					end)
				end
				core.after(1, function()
					phase("mcl_bows:bow", 12, function(g)
						check("bow gap is 1.0 s", math.abs(g - B.WEAPONS.bow.gap) < 0.15, ("%.2f"):format(g))
						phase("mcl_bows:crossbow", 14, function(g2)
							check("crossbow gap is 1.8 s", math.abs(g2 - B.WEAPONS.crossbow.gap) < 0.15, ("%.2f"):format(g2))
							log("SCENARIO_DONE"); core.request_shutdown()
						end)
					end)
				end)
			end)
		end)
	end)
end)
