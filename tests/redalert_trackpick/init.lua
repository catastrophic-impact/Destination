local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_miner_minecart"
redalert.MINE_SLOW = 0.01
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 8, 8, -8))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		core.after(1, function()
			for x = -3, 24 do for z = -3, 12 do N(P(x, 0, z), "mcl_core:stone"); for y = 1, 4 do N(P(x, y, z), "air") end end end
			-- powered station at x=2, player track x=0..5; the cart has 4 rails, lays x=6..9, runs out and goes home
			for _, z in ipairs({ 0, 8 }) do
				for x = 0, 5 do N(P(x, 1, z), "mcl_minecarts:rail") end
				N(P(2, 1, z), "redalert:station_rail"); N(P(2, 1, z + 1), "redalert:battery_0")
			end
			core.after(1, function()
				local function cart(z, pickup)
					redalert.set_battery(P(2, 1, z + 1), 500, false)
					local o = core.add_entity(P(3, 1, z), ENT); local e = o:get_luaentity()
					e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
					e._redalert_found = true; e._redalert_opts = { pickup = pickup }
					redalert.cart_give_battery(e, "copper", 200); redalert.cart_give_tool(e, "pick", "mcl_tools:pick_netherite")
					redalert.cart_give_tool(e, "track", "mcl_minecarts:rail 4")
					mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
					return o, e
				end
				local oa, a = cart(0, true)
				local ob, b = cart(8, nil)
				local most = { 0, 0 }
				local function rails(z) return #core.find_nodes_in_area(P(6, 1, z), P(20, 1, z), { "mcl_minecarts:rail" }) end
				local back, timeline, ticks = nil, {}, 0
				local function watch()
					most[1], most[2] = math.max(most[1], rails(0)), math.max(most[2], rails(8))
					local ax = oa:get_pos().x - base.x
					ticks = ticks + 1
					if ticks % 5 == 0 then timeline[#timeline + 1] = string.format("%.1f/%d", ax, rails(0)) end
					local slots = core.get_inventory({ type = "detached", name = "redalert_slots_" .. a._inv_id })
					if not back and most[1] == 4 and ax < 3.5 then back = { rails = rails(0), slot = slots:get_stack("track", 1):get_count() } end
					core.after(0.2, watch)
				end
				watch()
				local function slot(e) local n = 0; for _, s in ipairs(core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id }):get_list("track")) do n = n + s:get_count() end return n end
				core.after(20, function()
					local function x(o) return o:get_pos().x - base.x end
					log("DIAG A timeline x/rails: " .. table.concat(timeline, " "))
					back = back or { rails = -1, slot = -1 }
					log(string.format("DIAG A rails %d/%d slot %d x %.1f | B rails %d/%d slot %d x %.1f", rails(0), most[1], slot(a), x(oa), rails(8), most[2], slot(b), x(ob)))
					check("ticked: it laid 4 rails and has none left beyond the player's track", most[1] == 4 and back.rails == 0, most[1] .. " laid, " .. back.rails .. " left when back")
					check("ticked: all 4 are back in the track slots", back.slot == 4, tostring(back.slot))
					check("ticked: the player's own track stays", #core.find_nodes_in_area(P(0, 1, 0), P(5, 1, 0), { "group:rail" }) == 6)
					check("not ticked: the rails stay", most[2] == 4 and rails(8) == 4 and slot(b) == 0, rails(8) .. " left, slot " .. slot(b))
					local fs_ok = core.registered_entities[ENT] ~= nil
					local data = core.deserialize(core.registered_entities[ENT].get_staticdata(a))
					check("the switch is saved with the cart", fs_ok and data._redalert_opts.pickup == true)
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
