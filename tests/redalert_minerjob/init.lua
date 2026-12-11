local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_bot_minecart"
redalert.MINE_SLOW = 0.01
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 12, 8, -6))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		core.after(1, function()
			for x = -4, 60 do for z = -6, 20 do for y = -1, 6 do N(P(x, y, z), "mcl_core:stone") end end end
			for _, z in ipairs({ 0, 10 }) do
				for x = -2, 5 do N(P(x, 1, z), "air"); N(P(x, 2, z), "air") end
				for x = 0, 5 do N(P(x, 1, z), "mcl_minecarts:rail") end
			end
			core.after(2, function()
				local function bot(z, rails, charge)
					local o = core.add_entity(P(1, 1, z), ENT); local e = o:get_luaentity()
					e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
					e._redalert_found = true; redalert.cart_give_battery(e, "copper", 200); redalert.cart_give_tool(e, "tool", "mcl_tools:pick_iron")
					core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id }):add_item("track", "mcl_minecarts:rail " .. rails)
					if charge then redalert.cart_set_charge(e, charge) end
					mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
					return o, e
				end
				local function slot_rails(e) return core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id }):get_stack("track", 1):get_count() end
				local function rails_in_row(z) return #core.find_nodes_in_area(P(0, 1, z), P(60, 1, z), { "mcl_minecarts:rail" }) end
				local oa, ea = bot(0, 5)
				ea._redalert_opts.pickup = true
				local ob, eb = bot(10, 20, 3)
				local sa = redalert.bots.status
				core.after(42, function()
					local m = ea._ra_mine
					log(string.format("DIAG A charge %d job %s x11 %s |", ea._redalert_charge, tostring(ea._redalert_job and (ea._redalert_job.dig and "dig" or ea._redalert_job.moving and "moving" or "wait")), core.get_node(P(12, 1, 0)).name) .. string.format(" x=%.1f state %s why %s slot %d rails %d | B charge %d state %s job %s slot %d rails %d x=%.1f", oa:get_pos().x - base.x, m and m.state or "-", tostring(m and m.why), slot_rails(ea), rails_in_row(0), eb._redalert_charge, eb._ra_mine and eb._ra_mine.state or "-", tostring(eb._redalert_job), slot_rails(eb), rails_in_row(10), ob:get_pos().x - base.x))
					check("A: out of rail = finished, back at its start, waiting", m and m.state == "idle" and m.why == "no rails" and math.abs(oa:get_pos().x - base.x - 5) < 0.6, m and m.state)
					check("A: status says Waiting for new job", sa(ea) == redalert.bots.S("Waiting for new job"), sa(ea))
					check("A: it dug 5 blocks (tunnel past the old end)", core.get_node(P(10, 2, 0)).name == "air" and core.get_node(P(12, 1, 0)).name == "mcl_core:stone")
					check("A: Pick up track took its 5 rails back and left the old track", slot_rails(ea) == 5 and rails_in_row(0) == 6, slot_rails(ea) .. " in slot, " .. rails_in_row(0) .. " on the ground")
					check("B: zero charge is not finished: job paused, mission stays digging", eb._redalert_charge == 0 and eb._redalert_job == nil and eb._ra_mine and eb._ra_mine.state == "digging", tostring(eb._ra_mine and eb._ra_mine.state))
					local laid_before = #eb._ra_mine.laid
					redalert.cart_set_charge(eb, 100)
					redalert.carts[ENT].on_slots(ea, nil) -- A: a slot changed
					local resumed
					for t = 1, 24 do core.after(t, function() local m2 = ea._ra_mine; if m2 and m2.state ~= "idle" and #m2.laid > 0 then resumed = true end end) end
					core.after(28, function()
						check("A: restarted by a slot change, it laid rails again and, out of rail, came back and waits", resumed and ea._ra_mine.state == "idle" and slot_rails(ea) == 5, tostring(resumed) .. " " .. ea._ra_mine.state)
												check("B: charged again it digs on from its front", #eb._ra_mine.laid > laid_before, laid_before .. " -> " .. #eb._ra_mine.laid)
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
