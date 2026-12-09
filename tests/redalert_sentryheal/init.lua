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
			player:set_pos(P(0, 1, -8)) -- onto the platform (redalert_bots.md: vanishing bot)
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
					local hits, away = 0, 0
					husk.projectile_knockback = function(self, factor, dir)
						mcl_mobs.mob_class.projectile_knockback(self, factor, dir)
						hits = hits + 1
						local v, out = self.object:get_velocity(), vector.subtract(self.object:get_pos(), e.object:get_pos())
						if v.x * out.x + v.z * out.z > 0 then away = away + 1 end
					end
					local shows, last, real = 0, "", core.show_formspec
					core.show_formspec = function(n, f, fs) if f == "redalert:sentry" then shows, last = shows + 1, core.get_translated_string("", fs) end; return real(n, f, fs) end
					player:set_pos(vector.offset(e.object:get_pos(), 0, 0, -3)); B.show_window(e, player)
					core.after(5, function()
						-- the husk walks up and knocks the bot about, so check where it wants to go, not where it is
						check("hurt but with an enemy in sight, it fights instead of going to the pad", e._ra_pad == nil and e._ra_target ~= nil and B.charge(e) < 295, state() .. " pad " .. tostring(e._ra_pad ~= nil) .. " target " .. tostring(e._ra_target ~= nil) .. (husk and (" dist " .. string.format("%.1f", vector.distance(e.object:get_pos(), husk.object:get_pos()))) or ""))
						check("rocks knock the target back, away from the bot", hits > 0 and away >= hits * 0.8, away .. " of " .. hits)
						check("the open window follows the draining battery", shows >= 3 and tonumber(last:match("Charge: .-(%d+)")) ~= nil and math.abs(tonumber(last:match("Charge: .-(%d+)")) - B.charge(e)) <= 3, shows .. " sends, " .. B.charge(e))
						husk.object:remove(); husk = nil
						B.set_charge(e, 300); e.health = 20
						core.after(8, function()
							check("with nothing to fight it walks to the pad", B.on_pad(e.object:get_pos(), pad), state())
							local at = e.object:get_pos()
							local off = math.max(math.abs(at.x - pad.x), math.abs(at.z - pad.z))
							check("it stands in the middle of the pad", off < 0.1, string.format("%.2f off", off))
							player:set_pos(vector.offset(at, 0, 0, -3)); B.show_window(e, player)
							local before = shows
							local h, p = e.health, redalert.charge_at(bat)
							core.after(5, function()
								local gained, used = e.health - h, p - redalert.charge_at(bat)
								check("the open window follows charging", shows > before + 1 and math.abs((tonumber(last:match("Health: .-(%d+)")) or -9) - math.ceil(e.health)) <= 2, (shows - before) .. " sends")
								B.open.tester = nil; core.close_formspec("tester", "redalert:sentry")
								check("the pad heals about 1 health per second", gained >= 4 and gained <= 6, gained .. " in 5 s, " .. state())
								check("healing costs the network about 1 power per second", used >= 4 and used <= 6, tostring(used))
								core.after(18, function()
									check("fully healed it stays on its pad", e.health == 40 and B.on_pad(e.object:get_pos(), pad), state())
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
