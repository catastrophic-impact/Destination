local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ENT = "mcl_minecarts:redalert_bot_minecart"
redalert.MINE_SLOW = 0.01
local thrown = {} -- z of every experience throw
local throw = mcl_experience.throw_xp
mcl_experience.throw_xp = function(pos, n) thrown[#thrown + 1] = { pos = vector.copy(pos), n = n }; return throw(pos, n) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 12, 8, -6))
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		core.after(1, function()
			for x = -4, 50 do for z = -6, 30 do for y = -1, 6 do N(P(x, y, z), "mcl_core:stone") end end end
			for _, z in ipairs({ 0, 10, 15, 20, 26 }) do
				for x = -2, 5 do N(P(x, 1, z), "air"); N(P(x, 2, z), "air") end
				for x = 0, 5 do N(P(x, 1, z), "mcl_minecarts:rail") end
			end
			N(P(6, 1, 10), "mcl_core:obsidian"); N(P(6, 2, 10), "mcl_core:obsidian") -- B: too hard for a wooden pickaxe
			N(P(6, 1, 0), "mcl_core:stone_with_iron") -- A: ore in the tunnel
			for x = 6, 8 do for z = 14, 16 do for y = 1, 2 do N(P(x, y, z), "mcl_core:stone_with_diamond") end end end -- D: Fortune
			N(P(6, 1, 26), "mcl_core:stone_with_coal"); N(P(6, 1, 27), "mcl_core:stone") -- E: Silk Touch
			core.after(2, function()
				local function cart(z, pick, rails)
					local o = core.add_entity(P(1, 1, z), ENT); local e = o:get_luaentity()
					e._railtype = core.get_item_group("mcl_minecarts:rail", "connect_to_raillike")
					e._redalert_found = true; redalert.cart_give_battery(e, "copper", 200); redalert.cart_give_tool(e, "tool", pick)
					if rails > 0 then core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id }):add_item("track", "mcl_minecarts:rail " .. rails) end
					mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
					return o, e
				end
				local oa, ea = cart(0, "mcl_tools:pick_iron", 20)
				local ob, eb = cart(10, "mcl_tools:pick_wood", 20)
				local oc, ec = cart(20, "mcl_tools:pick_iron", 0)
				local function enchanted(name, ench, level) return mcl_enchanting.enchant(ItemStack(name), ench, level) end
				local od, ed = cart(15, enchanted("mcl_tools:pick_diamond", "fortune", 3), 3)
				local oe, ee = cart(26, enchanted("mcl_tools:pick_diamond", "silk_touch", 1), 3)
				local function have(e, item) local n = 0 for _, s in ipairs(mcl_entity_invs.load_inv(e, 27):get_list("main")) do if s:get_name() == item then n = n + s:get_count() end end return n end
				local hard = core.registered_nodes["mcl_core:obsidian"]
				local dpd = core.get_dig_params(hard.groups, ItemStack("mcl_tools:pick_diamond"):get_tool_capabilities())
				local dpw = core.get_dig_params(hard.groups, ItemStack("mcl_tools:pick_wood"):get_tool_capabilities())
				local dps = core.get_dig_params(core.registered_nodes["mcl_core:stone"].groups, ItemStack("mcl_tools:pick_wood"):get_tool_capabilities())
				log(string.format("DIAG obsidian: diamond pick %s %.1f s, wooden pick diggable %s | stone with wood %.2f s", tostring(dpd.diggable), dpd.time, tostring(dpw.diggable), dps.time))
				core.after(45, function()
					local ax = oa:get_pos().x - base.x
					log(string.format("DIAG A x=%.1f charge %d | B x=%.1f state %s | C x=%.1f", ax, ea._redalert_charge, ob:get_pos().x - base.x, tostring(eb._ra_mine and eb._ra_mine.state), oc:get_pos().x - base.x))
					check("the cart dug on from the end of its track", ax > 9, string.format("x=%.1f", ax))
					check("the tunnel is 3 wide and 2 high", core.get_node(P(8, 1, 1)).name == "air" and core.get_node(P(8, 1, -1)).name == "air" and core.get_node(P(8, 2, 1)).name == "air" and core.get_node(P(8, 2, -1)).name == "air" and core.get_node(P(8, 2, 0)).name == "air")
					check("not wider or higher", core.get_node(P(8, 3, 0)).name == "mcl_core:stone" and core.get_node(P(8, 1, 2)).name == "mcl_core:stone" and core.get_node(P(8, 1, -2)).name == "mcl_core:stone")
					check("it laid rails behind itself", core.get_node(P(7, 1, 0)).name == "mcl_minecarts:rail" and core.get_node(P(8, 1, 0)).name == "mcl_minecarts:rail")
					check("it paid for the digging (power = seconds)", ea._redalert_charge < 190 and ea._redalert_charge > 100, tostring(ea._redalert_charge))
					check("it took what it dug into its storage", (function() local n = 0 for _, s in ipairs(mcl_entity_invs.load_inv(ea, 27):get_list("main")) do n = n + s:get_count() end return n end)() > 10)
					check("a wooden pickaxe cannot break obsidian: the bot is finished and rides back", eb._ra_mine and (eb._ra_mine.state == "returning" or eb._ra_mine.state == "idle") and eb._ra_mine.why:find("tool too weak") ~= nil and core.get_node(P(7, 1, 10)).name == "mcl_core:stone", tostring(eb._ra_mine and eb._ra_mine.why))
					check("obsidian is untouched", core.get_node(P(6, 1, 10)).name == "mcl_core:obsidian")
					check("without rails it does not dig", core.get_node(P(6, 1, 20)).name == "mcl_core:stone")
					log(string.format("DIAG raw iron %d, diamonds from 18 ore %d, silk coal ore %d stone %d", have(ea, "mcl_raw_ores:raw_iron"), have(ed, "mcl_core:diamond"), have(ee, "mcl_core:stone_with_coal"), have(ee, "mcl_core:stone")))
					check("ore in the tunnel is mined and collected", have(ea, "mcl_raw_ores:raw_iron") >= 1)
					check("a Fortune pickaxe gets more than one diamond per ore", have(ed, "mcl_core:diamond") > 18, tostring(have(ed, "mcl_core:diamond")))
					check("a Silk Touch pickaxe collects the ore and stone blocks themselves", have(ee, "mcl_core:stone_with_coal") == 1 and have(ee, "mcl_core:stone") >= 1)
					local function xp_at(z0, z1) local n = 0 for _, t in ipairs(thrown) do local z = t.pos.z - base.z if z >= z0 and z <= z1 then n = n + t.n end end return n end
					log(string.format("DIAG xp: fortune row %d, silk row %d", xp_at(14, 16), xp_at(25, 27)))
					check("diamond ore leaves experience orbs", xp_at(14, 16) > 0)
					check("none when Silk Touch takes the ore block", xp_at(25, 27) == 0)
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
