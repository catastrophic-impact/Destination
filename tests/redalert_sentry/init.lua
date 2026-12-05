-- sentry bot: built at the Bot Station, throws at listed targets only, runs on its battery, charges on a pad, patrols, breaks, persists
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
local store = core.get_mod_storage()
local function cell(tier, charge) return redalert.cell_set(ItemStack("redalert:cell_" .. tier), charge) end
local function bots(pos, r)
	local t = {}
	for _, o in ipairs(core.get_objects_inside_radius(pos, r or 40)) do
		local e = o:get_luaentity()
		if e and e.name == B.SENTRY and not e.dead then t[#t + 1] = e end
	end
	return t
end

if store:get_string("post") ~= "" then
	core.register_on_joinplayer(function(player)
		if player:get_player_name() ~= "tester" then return end
		core.after(8, function()
			local post = core.string_to_pos(store:get_string("post"))
			player:set_pos(vector.offset(post, 0, 3, -6))
			core.after(6, function()
				local e = bots(post, 6)[1]
				check("after a restart the bot keeps owner, list, mode and battery",
					e and e._ra_owner == "tester" and e._ra_mode == "stay" and e._ra_targets["mobs_mc:husk"] == nil and e._ra_targets["mobs_mc:zombie"] and B.charge(e) == 111,
					e and (tostring(e._ra_owner) .. " " .. tostring(e._ra_mode) .. " " .. B.charge(e)) or "gone")
				log("PERSIST_DONE"); core.request_shutdown()
			end)
		end)
	end)
	return
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		local function N(p, n) core.set_node(p, { name = n }) end
		player:set_pos(P(0, 4, -8))
		core.after(1, function()
			for x = -20, 40 do for z = -20, 20 do N(P(x, 0, z), "mcl_core:stone"); for y = 1, 5 do N(P(x, y, z), "air") end end end
			-- Bot Station on a battery
			local s = P(30, 1, 0)
			N(s, "redalert:bot_station"); N(P(30, 1, 1), "redalert:battery_0"); redalert.set_battery(P(30, 1, 1), 500)
			local inv = core.get_meta(s):get_inventory()
			for i, v in ipairs({ "mcl_core:snowblock 2", "mcl_farming:pumpkin_face", "mcl_core:iron_ingot 3", "mcl_redstone:redstone 2", "mcl_core:cobble 4" }) do inv:set_stack("grid", i, ItemStack(v)) end
			local post = P(0, 1, 0)
			local e, husk, cow
			local steps = {}
			local function after(secs, fn) steps[#steps + 1] = { secs, fn } end
			local function run(i) local s2 = steps[i]; if s2 then core.after(s2[1], function() s2[2](); run(i + 1) end) end end
			local function spawn(name, x, z) local o = core.add_entity(P(x, 1, z), name); local le = o:get_luaentity(); le.persistent = true; return o, le end
			local function state() return e and ("pos " .. core.pos_to_string(vector.round(vector.subtract(e.object:get_pos(), base))) .. " charge " .. B.charge(e) .. " " .. tostring(e._active_activity)) or "no bot" end

			after(14, function()
				local out = inv:get_stack("out", 1)
				check("Bot Station builds a sentry bot from its parts", out:get_name() == B.ITEM, out:to_string())
				check("it takes only what the recipe needs", inv:get_stack("grid", 3):to_string() == "mcl_core:iron_ingot", inv:get_stack("grid", 3):to_string())
				local o = B.deploy(out, post, "tester")
				e = o and o:get_luaentity()
				e._ra_targets["mobs_mc:husk"] = true
				local m = {}
				for name in pairs(e._ra_targets) do m[#m + 1] = name:gsub("^mobs_mc:", "") end
				table.sort(m)
				log("NOTE default list: " .. table.concat(m, " "))
				check("a new bot lists monsters, endermen and zombified piglins too, no villagers or cows", e._ra_targets["mobs_mc:zombie"] and e._ra_targets["mobs_mc:enderman"] and e._ra_targets["mobs_mc:zombified_piglin"] and not e._ra_targets["mobs_mc:villager"] and not e._ra_targets["mobs_mc:cow"])
			end)
			after(3, function()
				check("without a battery it holds 0 power", B.charge(e) == 0)
				B.set_battery(e, cell("iron", 300))
				local o; o, husk = spawn("mobs_mc:husk", 6, 0)
				husk.health = 20
				o, cow = spawn("mobs_mc:cow", 3, 0)
				core.after(0.5, function() steps.cow = cow.health end)
			end)
			after(2, function() log("NOTE husk " .. tostring(husk.health) .. " cow " .. tostring(cow.health) .. " bot " .. e.health .. " " .. state()) end)
			after(10, function()
				local spent = 300 - B.charge(e)
				check("it kills a husk with rocks", husk.dead or (husk.health or 0) <= 0, "husk " .. tostring(husk.health) .. ", " .. state())
				check("each rock costs 1 power (20 health = at least 10 rocks)", spent >= 8 and spent <= 30, tostring(spent))
				check("the cow in between is unhurt", not cow.dead and cow.health >= (steps.cow or 1), tostring(cow.health) .. " / " .. tostring(steps.cow))
				check("stationary, it is still at its post", vector.distance(e.object:get_pos(), post) < 1.5, state())
				cow.object:remove()
				-- off the list: ignored
				e._ra_targets["mobs_mc:husk"] = nil
				B.set_charge(e, 200)
				local o; o, husk = spawn("mobs_mc:husk", 6, 0)
				core.after(0.5, function() steps.husk = husk.health end)
			end)
			after(5, function()
				check("a mob taken off the list is left alone", husk.health == steps.husk and B.charge(e) == 200, tostring(husk.health) .. ", " .. state())
				husk.object:remove()
				e._ra_mode, e._ra_radius = "patrol", 8
				steps.far, steps.out = 0, 0
				local function watch(n)
					local p = e.object:get_pos()
					local d = math.sqrt((p.x - post.x) ^ 2 + (p.z - post.z) ^ 2)
					steps.far = math.max(steps.far, d)
					if n > 0 then core.after(0.5, watch, n - 1) end
				end
				watch(50)
			end)
			after(27, function()
				check("patrolling, it walks around its post and stays within 8", steps.far > 2 and steps.far <= 9.5, ("farthest %.1f, %s"):format(steps.far, state()))
				check("walking costs power", B.charge(e) < 200, state())
				-- low: to the pad and back
				e._ra_mode = "stay"
				N(P(-7, 1, 4), B.PAD); N(P(-7, 1, 5), "redalert:battery_0"); redalert.set_battery(P(-7, 1, 5), 500)
				B.set_charge(e, 40)
			end)
			after(8, function() log("NOTE to pad: " .. state() .. " pad " .. core.pos_to_string(e._ra_pad and vector.subtract(e._ra_pad, base) or vector.zero())) end)
			after(14, function()
				check("low, it walks to the pad and charges full", B.charge(e) >= 295, state())
			end)
			after(10, function()
				check("then it goes back to its post", vector.distance(e.object:get_pos(), post) < 1.5, state())
				-- empty, no pad: stands
				N(P(-7, 1, 4), "air")
				e.object:set_pos(P(5, 1, 5)); B.set_charge(e, 0)
				steps.at = e.object:get_pos()
			end)
			after(5, function()
				check("empty and without a pad it stands still", vector.distance(e.object:get_pos(), steps.at) < 0.6, state())
				-- break and repair
				B.set_battery(e, cell("gold", 77))
				mcl_util.deal_damage(e.object, 100, { type = "generic" })
			end)
			after(2, function()
				local broken
				for _, o in ipairs(core.get_objects_inside_radius(P(5, 1, 5), 5)) do
					local le = o:get_luaentity()
					if le and le.name == "__builtin:item" and ItemStack(le.itemstring):get_name() == B.BROKEN then broken = ItemStack(le.itemstring); o:remove() end
				end
				check("at 0 health it drops as a broken bot", broken ~= nil and #bots(base) == 0, tostring(#bots(base)))
				inv:set_stack("out", 1, ItemStack()); inv:set_list("grid", {})
				inv:set_size("grid", 9)
				inv:set_stack("grid", 1, broken or ItemStack()); inv:set_stack("grid", 5, ItemStack("mcl_core:iron_ingot 2"))
				redalert.set_battery(P(30, 1, 1), 500)
			end)
			after(14, function()
				local out = inv:get_stack("out", 1)
				check("Bot Station repairs it with 2 iron ingots", out:get_name() == B.ITEM and inv:get_stack("grid", 1):is_empty() and inv:get_stack("grid", 5):is_empty(), out:to_string():sub(1, 40))
				e = B.deploy(out, post, "tester"):get_luaentity()
				check("repaired: full health, same battery and list", e.health == 40 and B.charge(e) == 77 and e._ra_targets["mobs_mc:husk"] == nil and e._ra_targets["mobs_mc:zombie"], e.health .. " " .. B.charge(e))
				player:set_pos(P(0, 1, -3))
				log("NOTE window: dist " .. vector.distance(e.object:get_pos(), player:get_pos()) .. " owner " .. tostring(e._ra_owner) .. " gone " .. tostring(e._ra_gone))
				B.show_window(e, player)
				check("the owner gets the window", B.open.tester ~= nil and B.open.tester.e == e)
				B.open.tester = nil; core.close_formspec("tester", "redalert:sentry")
				e._ra_owner = "someone"; B.show_window(e, player)
				check("another player does not (without protection_bypass)", B.open.tester == nil or core.check_player_privs("tester", "protection_bypass"))
				e._ra_owner = "tester"; e._ra_targets["mobs_mc:husk"] = nil
				B.set_charge(e, 111)
				store:set_string("post", core.pos_to_string(post))
				log("SCENARIO_DONE"); core.request_shutdown()
			end)
			run(1)
		end)
	end)
end)
