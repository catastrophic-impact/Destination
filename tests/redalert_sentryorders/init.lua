-- sentry bot orders: hovers when full, guard, follow, teleport when left behind or stuck, limit from a pad, turns on a pad
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
local function cell(charge) return redalert.cell_set(ItemStack("redalert:cell_iron"), charge) end
local said = {}
local send = core.chat_send_player
core.chat_send_player = function(name, text) said[#said + 1] = core.get_translated_string("", text); return send(name, text) end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		player:set_pos(P(0, 4, -5))
		core.after(1, function()
			for x = -12, 70 do for z = -10, 10 do N(P(x, 0, z), "mcl_core:stone"); for y = 1, 5 do N(P(x, y, z), "air") end end end
			player:set_pos(P(0, 1, -5))
			local pad = P(0, 1, 0)
			N(pad, B.PAD); N(P(0, 1, 1), "redalert:battery_0"); redalert.set_battery(P(0, 1, 1), 2000)
			local e, e2
			local function deploy(x, z) local s = ItemStack(B.ITEM); local le = B.deploy(s, P(x, 1, z), "tester"):get_luaentity(); return le end
			local function rel(p) return core.pos_to_string(vector.round(vector.subtract(p, base))) end
			local function state(b) b = b or e; return "pos " .. rel(b.object:get_pos()) .. " charge " .. B.charge(b) .. " order " .. tostring(b._ra_order) .. " up " .. tostring(b._ra_up) .. " beam " .. tostring(b._ra_beam ~= nil) end
			local function on_pad(b) local p = b.object:get_pos(); return math.abs(p.x - pad.x) < 0.4 and math.abs(p.z - pad.z) < 0.4 end
			local function near(p, d) return vector.distance(e.object:get_pos(), p) < d end
			local steps = {}
			local function after(secs, fn) steps[#steps + 1] = { secs, fn } end
			local function run(i) local s = steps[i]; if s then core.after(s[1], function() s[2](); run(i + 1) end) end end

			after(2, function() e = deploy(4, 0); B.set_battery(e, cell(40)) end)
			after(4, function() check("low, it lands on the pad to charge", on_pad(e) and e._ra_up == false, state()) end)
			after(16, function()
				check("full, it hovers again and stays on the pad", on_pad(e) and e._ra_up == true and B.charge(e) >= 300, state())
				e.object:set_pos(P(6, 1, 4))
				B.set_order(e, "guard")
			end)
			after(3, function()
				check("Guard here: it stays where it was told", near(P(6, 1, 4), 1.5) and e._ra_order == "guard", state())
				e.object:set_pos(P(10, 1, 6))
			end)
			after(6, function()
				check("pushed away, it walks back to its guard spot", near(P(6, 1, 4), 1.8), state())
				player:set_pos(P(10, 1, -5))
				check("Follow can be switched on near a pad", B.set_order(e, "follow") == true and e._ra_guard == nil, state())
			end)
			after(7, function()
				check("it follows its owner", near(player:get_pos(), 5.5), state())
				player:set_pos(P(34, 1, 0))
			end)
			after(0.7, function()
				check("left far behind, it starts to teleport", e._ra_beam ~= nil, state())
				local hp = e.health
				mcl_util.deal_damage(e.object, 5, { type = "generic" })
				check("nothing hurts it while it fades", e.health == hp, hp .. " -> " .. e.health)
			end)
			after(4, function()
				check("it appears beside the owner and keeps following", near(player:get_pos(), 5.5) and e._ra_order == "follow" and not e._ra_beam, state())
				-- speed: the owner steps 11 blocks on (too near for a teleport)
				player:set_pos(vector.offset(e.object:get_pos(), 11, 0, 0))
				core.after(0.5, function()
					local from = e.object:get_pos()
					core.after(2, function() log(("NOTE speed %.1f nodes/s"):format(vector.distance(from, e.object:get_pos()) / 2)) end)
				end)
			end)
			after(4, function()
				said = {}
				player:set_pos(P(60, 1, 0))
			end)
			after(2, function()
				check("farther than 48 from any pad, Follow switches off with a message", e._ra_order == nil and table.concat(said, "|"):find("stopped following") ~= nil, state() .. " said " .. table.concat(said, "|"))
				check("and it cannot be switched on from there", B.set_order(e, "follow") == false)
				player:set_pos(P(8, 1, -6))
			end)
			after(26, function()
				check("with no order it returns to the pad", on_pad(e), state())
				-- a guard spot, then walled in away from it
				e.object:set_pos(P(12, 1, 6)); B.set_order(e, "guard")
			end)
			local function trap()
				e.object:set_pos(P(20, 1, -4))
				for x = -1, 1 do for z = -1, 1 do if x ~= 0 or z ~= 0 then for y = 1, 3 do N(P(20 + x, y, -4 + z), "mcl_core:stone") end end end end
			end
			after(2, trap)
			after(9, function()
				check("walled in, it teleports to its guard spot and keeps the order", near(P(12, 1, 6), 3) and e._ra_order == "guard", state())
				trap()
			end)
			after(9, function()
				check("the second time too", near(P(12, 1, 6), 3) and e._ra_order == "guard", state())
				said = {}
				trap()
			end)
			after(10, function()
				check("the third time within a minute it goes to the pad and drops the order", e._ra_order == nil and on_pad(e) and table.concat(said, "|"):find("stuck") ~= nil, state() .. " said " .. table.concat(said, "|"))
				-- two bots, one pad
				e2 = deploy(6, -3); B.set_battery(e2, cell(30))
				redalert.set_battery(P(0, 1, 1), 500)
				B.set_charge(e, 300)
			end)
			after(8, function() log("NOTE turns: first " .. state(e) .. " | second " .. state(e2)) end)
			after(1, function()
				check("the full bot gives its pad to the one that needs it", on_pad(e2) and not on_pad(e), "first " .. state(e) .. " | second " .. state(e2))
				steps.first = e.object:get_pos()
			end)
			after(20, function()
				local d = vector.distance(e.object:get_pos(), pad)
				check("the other waits beside the pad, hovering", B.charge(e2) >= 295 and d > 1.1 and d < 5 and e._ra_up == true, "dist " .. string.format("%.1f", d) .. " | first " .. state(e) .. " | second " .. state(e2))
				log("SCENARIO_DONE"); core.request_shutdown()
			end)
			run(1)
		end)
	end)
end)
