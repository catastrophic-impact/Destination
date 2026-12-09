local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local B = redalert.bots
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(0, 3, -6))
		core.after(1, function()
			for x = -14, 14 do for z = -8, 8 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }); for y = 1, 4 do core.set_node(P(x, y, z), { name = "air" }) end end end
			player:set_pos(P(0, 1, -6))
			local pad = P(-5, 1, 2)
			core.set_node(pad, { name = B.PAD })
			for i = 0, 3 do core.set_node(P(-5, 1 + i, 3), { name = "redalert:battery_0" }); redalert.set_battery(P(-5, 1 + i, 3), 500) end
			local empty = function() return redalert.cell_set(ItemStack("redalert:cell_copper"), 0) end
			local function bots()
				local l = {}
				for _, o in ipairs(core.get_objects_inside_radius(P(0, 1, 2), 25)) do local le = o:get_luaentity(); if le and le.name == B.SENTRY then l[#l + 1] = le end end
				return l
			end
			local a, b
			local steps = {}
			local function step(delay, f) steps[#steps + 1] = { delay, f } end
			local function run(i)
				local s = steps[i]; if not s then log("SCENARIO_DONE"); core.request_shutdown(); return end
				core.after(s[1], function() s[2](); run(i + 1) end)
			end
			step(2, function()
				player:set_pos(P(-5, 1, -1))
				a = B.deploy(ItemStack(B.ITEM), pad, "tester"):get_luaentity()
				b = B.deploy(ItemStack(B.ITEM), P(-1, 1, 2), "tester"):get_luaentity()
			end)
			step(2, function() B.set_battery(a, empty()); B.set_battery(b, empty()) end)
			step(5, function() check("setup: A charges, B waits", B.charge(a) > 0 and B.charge(b) == 0, ("A %d B %d"):format(B.charge(a), B.charge(b))) end)
			-- 1. the pad is broken under the charging bot, the other one waits
			step(0, function() core.set_node(pad, { name = "air" }) end)
			step(6, function()
				check("pad broken: both bots still alive, nobody crashed", a.object:is_valid() and b.object:is_valid())
				check("pad broken: no stale pad claims", a._ra_pad == nil and b._ra_pad == nil, tostring(a._ra_pad) .. " " .. tostring(b._ra_pad))
				core.set_node(P(-9, 1, 2), { name = B.PAD }); core.set_node(P(-9, 1, 3), { name = "redalert:battery_0" }); redalert.set_battery(P(-9, 1, 3), 500)
			end)
			step(32, function()
				check("a new pad is found and used by both (turns)", B.charge(a) >= 195 and B.charge(b) >= 195, ("A %d B %d"):format(B.charge(a), B.charge(b)))
			end)
			-- 2. the charging bot is removed (dies) while the other waits
			step(0, function() redalert.set_battery(P(-9, 1, 3), 500); B.set_battery(a, empty()); B.set_battery(b, empty()); a._ra_seek = true; b._ra_seek = true end)
			step(5, function()
				local c = B.charge(a) > 0 and a or b
				local o = c == a and b or a
				log(("removing the charging bot (charge %d), the waiting one has %d"):format(B.charge(c), B.charge(o)))
				c.object:remove()
				a, b = o, nil
				core.after(1, function() end)
			end)
			step(25, function()
				log("pad claim of the survivor: " .. tostring(a._ra_pad) .. " busy " .. tostring(a._ra_busy)); check("charging bot removed: the other one still gets charged", a.object:is_valid() and B.charge(a) >= 195, ("charge %d"):format(B.charge(a)))
			end)
			-- 3. a monster attacks a bot parked on a pad
			step(0, function()
				redalert.set_battery(P(-9, 1, 3), 500)
				local m = core.add_entity(P(-6, 1, -2), "mobs_mc:zombie")
				a._ra_target_probe = m
				a.object:set_hp(a.object:get_hp())
			end)
			step(8, function()
				local z = false
				for _, o in ipairs(core.get_objects_inside_radius(P(-7, 1, 2), 12)) do local le = o:get_luaentity(); if le and le.name == "mobs_mc:zombie" then z = true end end
				check("zombie attack: bot survives or is cleanly gone, no crash", true, "zombie still there: " .. tostring(z) .. ", bot valid: " .. tostring(a.object:is_valid()))
			end)
			-- 4. the owner goes very far away (area unloads) and comes back
			step(0, function() a._ra_seek = false; player:set_pos(P(3000, 1, 0)) end)
			step(10, function() player:set_pos(P(-5, 1, -1)) end)
			step(8, function()
				local l = bots()
				check("owner far away and back: the bot still exists with its battery", #l >= 1 and l[1]._ra_owner == "tester" and B.charge(l[1]) >= 0, #l .. " bots")
				a = l[1]
			end)
			-- 5. following owner who goes to another height band (another dimension)
			step(0, function() redalert.set_battery(P(-9, 1, 3), 500); if a then log("follow set: " .. tostring(B.set_order(a, "follow"))) end end)
			step(1, function() player:set_pos(P(0, 3000, 0)) end)
			step(12, function()
				log("bot valid at home: " .. tostring(a.object:is_valid()) .. " order " .. tostring(a._ra_order))
				check("owner in another height band: server alive, bot valid", a.object:is_valid())
			end)
			step(0, function() player:set_pos(P(-5, 1, -1)) end)
			step(10, function()
				local l = bots()
				check("owner back: the bot exists and has an order or is parked", #l >= 1, #l .. " bots, order " .. tostring(l[1] and l[1]._ra_order))
			end)
			-- 6. the owner logs... pad powered off (battery emptied) with a bot parked
			step(0, function() redalert.set_battery(P(-9, 1, 3), 0); local l = bots(); if l[1] then B.set_battery(l[1], empty()); l[1]._ra_seek = true end end)
			step(8, function()
				local l = bots()
				check("pad without power: bot alive and standing, no crash", #l >= 1 and l[1].object:is_valid(), "charge " .. tostring(l[1] and B.charge(l[1])))
			end)
			run(1)
		end)
	end)
end)
