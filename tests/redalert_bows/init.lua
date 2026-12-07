-- power bows and crossbows: station shapes, damage per metal, cost per shot, drawing, loading, the bolt
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local TIERS = { "copper", "iron", "gold", "diamond", "netherite" }
local function cell(tier, charge) return redalert.cell_set(ItemStack("redalert:cell_" .. tier), charge) end
local function weapon(name, charge) return redalert.gear_set(ItemStack("redalert:power_" .. name), charge) end
local function control(list, player, key) for _, f in pairs(controls["registered_on_" .. list]) do f(player, key, 0) end end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, z, y) return vector.offset(base, x, y or 1, z) end
		player:set_pos(P(0, -3))
		core.after(1, function()
			for x = -4, 20 do for y = 0, 4 do for z = -5, 14 do core.set_node(P(x, z, y), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			player:set_pos(P(0, -3))
			local S, I, Ar = "mcl_mobitems:string", "mcl_core:iron_ingot", "mcl_bows:arrow"
			local function station(x, items, battery)
				local p = P(x, 8)
				core.set_node(p, { name = "redalert:power_station" })
				core.set_node(P(x, 9), { name = "redalert:battery_0" }); redalert.set_battery(P(x, 9), 500)
				local inv = core.get_meta(p):get_inventory()
				for i, n in pairs(items) do inv:set_stack("grid", i, ItemStack(n)) end
				inv:set_stack("battery", 1, battery)
				return inv
			end
			local function bow(m) return { "", m, S, m, "", S, "", m, S } end
			local function cross(m) return { m, I, m, S, Ar, S, "", m, "" } end
			local a = station(0, bow("mcl_copper:copper_ingot"), cell("copper", 150))
			local b = station(3, { S, "mcl_core:gold_ingot", "", S, "", "mcl_core:gold_ingot", S, "mcl_core:gold_ingot", "" }, cell("gold", 400))
			local c = station(6, cross("mcl_nether:netherite_ingot"), cell("netherite", 900))
			local d = station(9, cross(I), cell("iron", 300))
			local e = station(12, cross("mcl_core:diamond"), cell("iron", 300))
			core.after(14, function()
				local function made(inv) local o = inv:get_stack("out", 1); return o:get_name() .. " " .. redalert.gear_charge(o) end
				check("copper bow shape + battery makes a copper power bow", made(a) == "redalert:power_bow_copper 150" and a:is_empty("grid"), made(a))
				check("the mirrored shape works (gold)", made(b) == "redalert:power_bow_gold 400", made(b))
				check("netherite ingots in the crossbow shape", made(c) == "redalert:power_crossbow_netherite 900", made(c))
				check("iron crossbow", made(d) == "redalert:power_crossbow_iron 300", made(d))
				check("the wrong battery makes nothing", e:is_empty("out"))
				-- damage a full speed bolt can do, per metal
				local want = { copper = "6-10", iron = "7-11", gold = "8-12", diamond = "9-13", netherite = "10-14" }
				for i, tier in ipairs(TIERS) do
					for _, kind in ipairs({ "bow", "crossbow" }) do
						local g = redalert.powered.gear["redalert:power_" .. kind .. "_" .. tier]
						local obj = redalert.bows.shoot(player, g, 1, true)
						local le, lo, hi = obj:get_luaentity(), 99, 0
						for _ = 1, 400 do local n = le:calculate_damage(vector.new(0, 0, 60)); lo, hi = math.min(lo, n), math.max(hi, n) end
						obj:remove()
						check(tier .. " " .. kind .. " does " .. want[tier], lo .. "-" .. hi == want[tier], lo .. "-" .. hi)
					end
				end
				check("a bow never charged (creative menu) counts as full, an empty one as 0", redalert.gear_charge(ItemStack("redalert:power_bow_diamond")) == 750 and redalert.gear_charge(ItemStack("redalert:power_bow_diamond_empty")) == 0)
				check("cannot be enchanted", not mcl_enchanting.can_enchant(ItemStack("redalert:power_bow_iron"), "power", 1) and not mcl_enchanting.can_enchant(ItemStack("redalert:power_crossbow_iron"), "multishot", 1))
				-- drawing and shooting, through the control callbacks, at a husk 8 blocks ahead
				player:get_inventory():set_list("main", {})
				player:set_pos(P(0, -3, 0.6)); player:set_look_horizontal(0); player:set_look_vertical(0.02)
				local z = core.add_entity(P(0, 5), "mobs_mc:husk")
				local husk = z:get_luaentity(); husk.persistent = true
				local dealt = {}
				mcl_damage.register_on_damage(function(obj, n, reason) if obj == z then dealt[#dealt + 1] = reason.type .. " " .. n end end)
				core.after(2, function()
					check("the tester stands on the platform", math.abs(player:get_pos().y - base.y - 0.5) < 0.3, tostring(player:get_pos().y - base.y))
					husk.object:set_properties({ hp_max = 1000 }); husk.health = 1000
					husk.object:set_pos(P(0, 4, 0.5))
					player:set_wielded_item(weapon("bow_iron", 3))
					control("hold", player, "RMB")
					check("right click without the click flag does not draw", player:get_wielded_item():get_name() == "redalert:power_bow_iron")
					local w = player:get_wielded_item(); w:get_meta():set_string("active", "true"); player:set_wielded_item(w)
					control("hold", player, "RMB")
					check("holding draws the bow", player:get_wielded_item():get_name() == "redalert:power_bow_iron_0")
					core.after(0.7, function()
						control("hold", player, "RMB")
						check("fully drawn after half a second", player:get_wielded_item():get_name() == "redalert:power_bow_iron_2", player:get_wielded_item():get_name())
						local function rel(v) return core.pos_to_string(vector.subtract(v, base), 2) end
						control("release", player, "RMB")
						local after = player:get_wielded_item()
						check("a bow shot costs 2", after:get_name() == "redalert:power_bow_iron" and redalert.gear_charge(after) == 1, after:get_name() .. " " .. redalert.gear_charge(after))
						core.after(1, function()
							local function bolts() local n = 0; for _, le in pairs(core.luaentities) do if le.name == redalert.bows.BOLT then n = n + 1 end end; return n end
							check("the bolt hits and hurts, and is gone", #dealt == 1 and dealt[1]:find("arrow") ~= nil and bolts() == 0, table.concat(dealt, ",") .. " bolts " .. bolts())
							local w2 = player:get_wielded_item(); w2:get_meta():set_string("active", "true"); player:set_wielded_item(w2)
							control("hold", player, "RMB"); control("release", player, "RMB")
							local last = player:get_wielded_item()
							check("the last shot leaves an empty bow", last:get_name() == "redalert:power_bow_iron_empty" and last:get_count() == 1, last:to_string())
							control("hold", player, "zoom")
							check("an empty bow does not draw", player:get_wielded_item():get_name() == "redalert:power_bow_iron_empty")
							-- crossbow
							player:set_wielded_item(weapon("crossbow_diamond", 100))
							control("hold", player, "zoom")
							core.after(0.4, function()
								control("hold", player, "zoom"); control("release", player, "zoom")
								check("letting go early loads nothing", player:get_wielded_item():get_name() == "redalert:power_crossbow_diamond")
								control("hold", player, "zoom")
								core.after(1.1, function()
									control("hold", player, "zoom"); control("release", player, "zoom")
									local l = player:get_wielded_item()
									check("held long enough it is loaded, at no cost yet", l:get_name() == "redalert:power_crossbow_diamond_loaded" and redalert.gear_charge(l) == 100, l:get_name())
									husk.object:set_pos(P(0, 4, 0.5)); husk.health = 1000; dealt = {}
									control("press", player, "LMB")
									local f = player:get_wielded_item()
									check("left click shoots, costs 3", f:get_name() == "redalert:power_crossbow_diamond" and redalert.gear_charge(f) == 97, f:get_name() .. " " .. redalert.gear_charge(f))
									core.after(1, function()
										check("the crossbow bolt hurts", #dealt == 1, table.concat(dealt, ","))
										z:remove(); dealt = {}
										for x = -2, 2 do for y = 1, 3 do core.set_node(P(x, 4, y), { name = "mcl_core:stone" }) end end
										redalert.bows.shoot(player, redalert.powered.gear["redalert:power_bow_iron"], 1, true)
										core.after(1, function()
											check("a bolt into a wall leaves nothing behind", bolts() == 0, tostring(bolts()))
											w = weapon("bow_gold", 50); w:get_meta():set_string("active", "true"); player:set_wielded_item(w)
											control("hold", player, "RMB")
											player:get_inventory():set_stack("main", 5, player:get_wielded_item()); player:set_wielded_item(ItemStack())
											core.after(0.5, function()
												local moved = player:get_inventory():get_stack("main", 5)
												check("a bow moved while drawn is put back", moved:get_name() == "redalert:power_bow_gold" and redalert.gear_charge(moved) == 50, moved:to_string())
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
	end)
end)
