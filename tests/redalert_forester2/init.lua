local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_forester_minecart"
local store = core.get_mod_storage()
local function count(e, match) local n = 0; for _, s in ipairs(mcl_entity_invs.load_inv(e, 27):get_list("main")) do if s:get_name():find(match) then n = n + s:get_count() end end return n end
redalert.CHOP_SLOW = 0.01
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	local saved = core.deserialize(store:get_string("base"))
	if saved then -- after the restart
		player:set_pos(vector.offset(saved, 12, 25, 20))
		core.after(40, function()
			local logs = #core.find_nodes_in_area(vector.offset(saved, 6, 1, 59), vector.offset(saved, 10, 45, 63), { "mcl_trees:tree_oak" })
			local e
			for _, o in pairs(core.luaentities) do if o.name == ENT and o.object:get_pos() and math.abs(o.object:get_pos().z - saved.z - 60) < 1 then e = o end end
			check("after a restart the cart finishes its tree", logs == 0 and e ~= nil and count(e, "tree_oak$") == 40, "left " .. logs .. " stored " .. (e and count(e, "tree_oak$") or -1))
			check("it paid for the whole tree and drove on", e ~= nil and e._redalert_charge <= 165 and e.object:get_pos().x - saved.x > 12, e and (e._redalert_charge .. " x=" .. string.format("%.1f", e.object:get_pos().x - saved.x)) or "gone")
			log("PERSIST_DONE"); core.request_shutdown()
		end)
		return
	end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 12, 25, 20))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		core.after(1, function()
			for x = -4, 30 do for z = -4, 66 do N(P(x, -1, z), "mcl_core:stone"); N(P(x, 0, z), "mcl_core:dirt"); for y = 1, 45 do if y < 22 or z > 56 then N(P(x, y, z), "air") end end end end
			-- a straight oak of h logs beside lane z, with natural leaves around its top
			local function lane(z, h, charge, fill)
				for x = 0, 24 do N(P(x, 1, z), "mcl_minecarts:rail") end
				for y = 1, h do N(P(8, y, z + 1), "mcl_trees:tree_oak") end
				for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, 1 } }) do N(P(8 + d[1], h, z + 1 + d[2]), "mcl_trees:leaves_oak") end
				N(P(8, h + 1, z + 1), "mcl_trees:leaves_oak")
				local obj = core.add_entity(P(1, 1, z), ENT); local e = obj:get_luaentity()
				e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
				e._redalert_found = true; redalert.cart_give_battery(e, "copper", charge); redalert.cart_give_tool(e, "axe", "mcl_tools:axe_netherite")
				if fill then local inv = mcl_entity_invs.load_inv(e, 27); for i = 1, 27 do inv:set_stack("main", i, "mcl_core:cobble 64") end; mcl_entity_invs.save_inv(e) end
				mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
				return obj, e
			end
			local function logs(z) return #core.find_nodes_in_area(P(8, 1, z + 1), P(8, 45, z + 1), { "mcl_trees:tree_oak" }) end
			core.after(1, function()
				local oa, a = lane(0, 15, 200)       -- a player takes a log
				local ob, b = lane(12, 15, 200)      -- pushed away
				local oc, c = lane(24, 15, 10)       -- too little charge
				local od, d = lane(36, 6, 200, true) -- full storage
				local oe, em = lane(48, 6, 0)        -- empty cart
				local took
				core.after(4, function()
					took = a._redalert_job ~= nil and a._redalert_job.tree ~= nil
					core.remove_node(P(8, 2, 1))
					local before = logs(12)
					check("it breaks the tree log by log from the top", before > 0 and before < 15 and core.get_node(P(8, 1, 13)).name == "mcl_trees:tree_oak", "left " .. before)
					mcl_minecarts:set_velocity(b, vector.new(1, 0, 0), 3)
					core.after(0.5, function()
						check("pushed away: the rest falls at once", logs(12) == 0 and count(b, "tree_oak$") == 15, "left " .. logs(12) .. " stored " .. count(b, "tree_oak$"))
					end)
				end)
				core.after(14, function()
					check("a log a player took is skipped and not paid", took and logs(0) == 0 and count(a, "tree_oak$") == 14 and a._redalert_charge >= 200 - 14 - 6 and a._redalert_charge <= 200 - 14, "stored " .. count(a, "tree_oak$") .. " charge " .. a._redalert_charge)
					check("too little charge: the tree stays and the cart drives past", logs(24) == 15 and oc:get_pos().x - base.x > 12, "left " .. logs(24))
					check("full storage: the tree stays and the cart drives past", logs(36) == 6 and od:get_pos().x - base.x > 12, "left " .. logs(36))
					check("an empty cart passes a tree", logs(48) == 6, "left " .. logs(48))
					lane(60, 40, 200)
					core.after(8, function()
						log("DIAG before restart: logs left " .. logs(60))
						check("restart rig is mid-tree", logs(60) > 0 and logs(60) < 40, tostring(logs(60)))
						store:set_string("base", core.serialize(base))
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
