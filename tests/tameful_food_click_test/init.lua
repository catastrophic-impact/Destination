local function log(s) core.log("action", "[FOODCLICK_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function ground_at(x, z, y0)
	for y = y0 + 60, y0 - 30, -1 do
		local n = core.get_node_or_nil({ x = x, y = y, z = z })
		if not n then return nil end
		local def = core.registered_nodes[n.name]
		if n.name ~= "air" and def and def.walkable then
			local a1, a2 = core.get_node_or_nil({ x = x, y = y + 1, z = z }), core.get_node_or_nil({ x = x, y = y + 2, z = z })
			if a1 and a2 and a1.name == "air" and a2.name == "air" then return { x = x, y = y + 1.5, z = z } end
			return nil
		end
	end
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(16, function()
		local P = "tester"
		local b = vector.round(player:get_pos())
		core.set_player_privs(P, { interact = true, shout = true, server = true })
		core.load_area(vector.offset(b, -12, -10, -12), vector.offset(b, 12, 20, 12))
		local g = ground_at(b.x + 4, b.z, b.y) or ground_at(b.x, b.z + 4, b.y)
		if not g then log("ABORT no ground"); core.request_shutdown(); return end
		local n = 0
		local function spawn(name)
			n = n + 1
			local o = core.add_entity(vector.offset(g, (n % 6) * 1.2, 0.5, math.floor(n / 6) * 1.2), name)
			return o and o:get_luaentity()
		end
		local function hold(item) player:set_wielded_item(ItemStack(item)) end
		local function wheat_left() return player:get_wielded_item():get_count() end
		local function click(ent) ent:on_rightclick(player) end
		local function popup() local o = tameful._pending_food[P]; tameful._pending_food[P] = nil; return o ~= nil end
		tameful.cfg.set("max_summoned", 0)

		core.after(1, function()
			-- 1. wild cow, full health: popup, Tame answer makes a pet and uses one wheat
			local c1 = spawn("mobs_mc:cow")
			hold("mcl_farming:wheat_item 5")
			click(c1)
			check("full-health wild cow + wheat opens the popup", popup())
			tameful._pending_food[P] = c1.object
			tameful.food_answer(player, { tame = true })
			check("Tame in the popup makes a pet", c1._tameful_id ~= nil)
			check("and uses one wheat", wheat_left() == 4, "left " .. wheat_left())

			-- 2. hurt wild cow: heals without a popup
			local c2 = spawn("mobs_mc:cow")
			c2.object:set_hp(3); c2.health = 3
			hold("mcl_farming:wheat_item 5")
			click(c2)
			check("hurt wild cow is healed, no popup", c2.health > 3 and not popup() and wheat_left() == 4, "hp " .. c2.health)

			-- 3. pet: food heals only, never breeds
			c1.health = 4
			hold("mcl_farming:wheat_item 5")
			click(c1)
			check("hurt pet is healed by food", c1.health > 4, "hp " .. c1.health)
			click(c1)
			click(c1)
			check("a healthy pet is not fed (nothing used up, no breeding mode)", not c1:is_breeding() and not popup())
			check("pets cannot breed (breeding_possible false)", c1:breeding_possible() == false)

			-- 4. wild cow Breed answer: breeding mode
			local c3 = spawn("mobs_mc:cow")
			hold("mcl_farming:wheat_item 5")
			tameful._pending_food[P] = c3.object
			tameful.food_answer(player, { breed = true })
			check("Breed in the popup puts the wild cow in love", c3:is_breeding())

			-- 5. slots full: no tame question, plain breeding
			tameful.cfg.set("max_tames", 1)
			local c4 = spawn("mobs_mc:cow")
			hold("mcl_farming:wheat_item 5")
			click(c4)
			check("no pet slot free: no popup, the cow just breeds", not popup() and c4:is_breeding())
			tameful.cfg.set("max_tames", 10)

			-- 6. wild horse breeds without being tamed first; mule never
			local h = spawn("mobs_mc:horse")
			local m = spawn("mobs_mc:mule")
			check("a wild horse can breed", h:breeding_possible() == true)
			check("a mule cannot", m:breeding_possible() == false)

			-- 7. Simple mode: no popup, wild cow breeds directly, the lead still opens the tame question
			tameful.cfg.set("immersive_taming", false)
			local c5 = spawn("mobs_mc:cow")
			hold("mcl_farming:wheat_item 5")
			click(c5)
			check("Simple mode: wheat just breeds a wild cow", not popup() and c5:is_breeding())
			local c6 = spawn("mobs_mc:cow")
			hold("tameful:lead 2")
			click(c6)
			check("Simple mode: the lead opens the tame question", tameful._pending[P] ~= nil)
			tameful._pending[P] = nil
			tameful.cfg.set("immersive_taming", true)

			-- 8. wolf: a bone does not tame; meat opens the popup
			local w = spawn("mobs_mc:wolf")
			hold("mcl_mobitems:bone 3")
			click(w)
			check("a bone does not tame a wild wolf", not w.tamed and wheat_left() == 3)
			hold("mcl_mobitems:beef 3")
			click(w)
			check("beef opens the question for a wolf", popup())
			log("SCENARIO_DONE"); core.request_shutdown()
		end)
	end)
end)
