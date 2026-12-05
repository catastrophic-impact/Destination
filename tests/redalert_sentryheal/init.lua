local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(0, 3, -8))
		core.after(1, function()
			for x = -14, 14 do for z = -10, 10 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(P(x, y, z), { name = "air" }) end end end
			local post, pad, bat = P(0, 1, 0), P(-5, 1, 3), P(-5, 1, 4)
			core.set_node(pad, { name = B.PAD }); core.set_node(bat, { name = "redalert:battery_0" }); redalert.set_battery(bat, 500)
			local e = B.deploy(ItemStack(B.ITEM), post, "tester"):get_luaentity()
			B.set_battery(e, redalert.cell_set(ItemStack("redalert:cell_iron"), 300))
			local husk
			local function state() return ("health %s charge %d pos %s %s"):format(e.health, B.charge(e), core.pos_to_string(vector.round(vector.subtract(e.object:get_pos(), base))), husk and ("husk " .. tostring(husk.health)) or "") end
			core.after(2, function()
				local o = core.add_entity(P(6, 1, 0), "mobs_mc:husk"); husk = o:get_luaentity(); husk.persistent = true
				core.after(0.5, function()
					husk.object:set_properties({ hp_max = 1000 }); husk.health = 1000; e.health = 30
					core.after(5, function()
						-- the husk walks up and knocks the bot about, so check where it wants to go, not where it is
						check("hurt but with an enemy in sight, it fights instead of going to the pad", e._ra_pad == nil and e._ra_target ~= nil and B.charge(e) < 295, state())
						husk.object:remove(); husk = nil
						B.set_charge(e, 300); e.health = 20
						core.after(8, function()
							check("with nothing to fight it walks to the pad", B.on_pad(e.object:get_pos(), pad), state())
							local h, p = e.health, redalert.charge_at(bat)
							core.after(5, function()
								local gained, used = e.health - h, p - redalert.charge_at(bat)
								check("the pad heals about 1 health per second", gained >= 4 and gained <= 6, gained .. " in 5 s, " .. state())
								check("healing costs the network about 1 power per second", used >= 4 and used <= 6, tostring(used))
								core.after(18, function()
									check("fully healed it returns to its post", e.health == 40 and vector.distance(e.object:get_pos(), post) < 1.5, state())
									local c = redalert.charge_at(bat)
									core.after(3, function()
										check("then the pad costs nothing", redalert.charge_at(bat) == c, c .. " -> " .. redalert.charge_at(bat))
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
