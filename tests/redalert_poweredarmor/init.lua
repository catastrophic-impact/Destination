-- powered armour: made in the Power Station, protects while charged, 1 power per hit, nothing when empty
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local IRON, NETH, GOLD = "mcl_core:iron_ingot", "mcl_nether:netherite_ingot", "mcl_core:gold_ingot"
local function cell(tier, charge) return redalert.cell_set(ItemStack("redalert:cell_" .. tier), charge) end
local function piece(name, charge) return redalert.gear_set(ItemStack("redalert:powered_" .. name), charge) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 1, -3))
		core.after(1, function()
			for x = -3, 15 do for y = 0, 4 do for z = -5, 8 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function station(x, items, battery)
				local p = vector.offset(base, x, 1, 3)
				core.set_node(p, { name = "redalert:power_station" })
				local b = vector.offset(base, x, 1, 4)
				core.set_node(b, { name = "redalert:battery_0" }); redalert.set_battery(b, 500)
				local inv = core.get_meta(p):get_inventory()
				for i, n in pairs(items or {}) do inv:set_stack("grid", i, ItemStack(n)) end
				if battery then inv:set_stack("battery", 1, battery) end
				return p, inv
			end
			local _, a = station(0, { IRON, IRON, IRON, IRON, "", IRON }, cell("iron", 120))
			local _, b = station(3, { "", "", "", NETH, "", NETH, NETH, "", NETH }, cell("netherite", 700))
			local _, c = station(6, { GOLD, "", GOLD, GOLD, GOLD, GOLD, GOLD, GOLD, GOLD }, cell("gold", 0))
			local _, d = station(9); d:set_stack("charge", 1, piece("leggings_diamond", 0))
			core.after(14, function()
				local o = a:get_stack("out", 1)
				check("helmet shape + iron battery makes a powered iron helmet with its charge", o:get_name() == "redalert:powered_helmet_iron" and redalert.gear_charge(o) == 120, o:to_string())
				o = b:get_stack("out", 1)
				check("netherite ingots in the boots shape (lower rows)", o:get_name() == "redalert:powered_boots_netherite", o:get_name())
				o = c:get_stack("out", 1)
				check("an empty battery makes an empty chestplate", o:get_name() == "redalert:powered_chestplate_gold_empty", o:get_name())
				o = d:get_stack("charge", 1)
				check("empty leggings charge and come back", o:get_name() == "redalert:powered_leggings_diamond" and redalert.gear_charge(o) >= 150, o:to_string())
				local n, tex = 0, true
				for name, g in pairs(redalert.powered.gear) do
					if core.registered_tools[name] and name:find("_helmet_") or name:find("_chestplate_") or name:find("_leggings_") or name:find("_boots_") then
						n = n + 1
						local f = core.registered_tools[name]._mcl_armor_texture
						local ok, t = pcall(f, player, ItemStack(name))
						local _, want = pcall(core.registered_tools[g.base]._mcl_armor_texture, player, ItemStack(g.base))
						tex = tex and ok and t == want and t ~= nil
					end
				end
				check("16 pieces and their empty twins", n == 32, tostring(n))
				check("worn, each looks like the normal piece", tex)
				local inv = player:get_inventory()
				local SLOTS = { "helmet", "chestplate", "leggings", "boots" }
				local function wear(make)
					for i, s in ipairs(SLOTS) do inv:set_stack("armor", i + 1, make(s)) end
					mcl_armor.update(player)
				end
				local function points() return player:get_meta():get_int("mcl_armor:armor_points") end
				local function hit(kind, dmg)
					local r = { type = kind }; mcl_damage.finish_reason(r)
					return mcl_damage.run_modifiers(player, dmg or 10, r)
				end
				local function charges()
					local t = {}
					for i = 2, 5 do t[#t + 1] = redalert.gear_charge(inv:get_stack("armor", i)) end
					return table.concat(t, " ")
				end
				local bare = hit("cactus")
				for _, tier in ipairs({ "iron", "gold", "diamond", "netherite" }) do
					wear(function(s) return ItemStack("mcl_armor:" .. s .. "_" .. tier) end)
					local normal, np = hit("cactus"), points()
					wear(function(s) return piece(s .. "_" .. tier, 50) end)
					local got, gp = hit("cactus"), points()
					check(tier .. ": protects exactly like the normal set", math.abs(got - normal) < 0.001 and gp == np and got < bare, ("%.3f vs %.3f, points %d vs %d"):format(got, normal, gp, np))
					check(tier .. ": a hit costs each piece 1", charges() == "49 49 49 49", charges())
				end
				wear(function(s) return piece(s .. "_iron", 50) end)
				hit("fall"); hit("drown")
				check("damage that skips armour costs nothing", charges() == "50 50 50 50", charges())
				hit("cactus", 40)
				check("a heavy hit still costs only 1", charges() == "49 49 49 49", charges())
				wear(function(s) return ItemStack("mcl_armor:" .. s .. "_iron") end)
				local normal = hit("cactus")
				wear(function(s) return piece(s .. "_iron", 1) end)
				local last = hit("cactus")
				local names = {}
				for i = 2, 5 do local s = inv:get_stack("armor", i); names[#names + 1] = (s:get_name():find("_empty$") and s:get_count() == 1) and "e" or s:to_string() end
				check("the last unit still protects", math.abs(last - normal) < 0.001, ("%.3f vs %.3f"):format(last, normal))
				check("then all four are empty, still worn", table.concat(names) == "eeee", table.concat(names, " "))
				local after = hit("cactus")
				check("empty: no protection, no armour points, nothing breaks", math.abs(after - bare) < 0.001 and points() == 0 and not inv:get_stack("armor", 2):is_empty(), ("%.3f vs %.3f, points %d"):format(after, bare, points()))
				wear(function() return ItemStack() end)
				local left = mcl_armor.equip(piece("helmet_diamond", 5), player, true)
				check("right-click puts it on", inv:get_stack("armor", 2):get_name() == "redalert:powered_helmet_diamond" and left:is_empty())
				check("netherite groups only while charged", core.get_item_group("redalert:powered_boots_netherite", "armor_netherite") == 1 and core.get_item_group("redalert:powered_boots_netherite_empty", "armor_netherite") == 0)
				local bad = {}
				for _, e in ipairs({ { "chestplate_diamond", "protection" }, { "chestplate_iron", "thorns" }, { "boots_gold_empty", "curse_of_binding" }, { "helmet_netherite", "unbreaking" } }) do
					if mcl_enchanting.can_enchant(ItemStack("redalert:powered_" .. e[1]), e[2], 1) then bad[#bad + 1] = e[2] end
				end
				check("cannot be enchanted", #bad == 0, table.concat(bad, " "))
				local rep = core.get_craft_result({ method = "normal", width = 2, items = { piece("helmet_iron", 10), piece("helmet_iron", 10) } })
				check("two cannot be repaired into one", rep.item:is_empty(), rep.item:to_string())
				local z = core.add_entity(vector.offset(base, 12, 1, -2), "mobs_mc:zombie")
				core.after(1, function()
					local e = z:get_luaentity()
					e.armor_list.head = piece("helmet_iron", 5):to_string()
					local r = { type = "cactus" }; mcl_damage.finish_reason(r)
					mcl_damage.run_modifiers(z, 5, r)
					local s = ItemStack(e.armor_list.head)
					check("a mob wearing one pays too", redalert.gear_charge(s) == 4, s:to_string())
					log("SCENARIO_DONE"); core.request_shutdown()
				end)
			end)
		end)
	end)
end)
