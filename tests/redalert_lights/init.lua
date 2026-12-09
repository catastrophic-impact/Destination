local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local function name_at(p) return core.get_node(p).name end
local function steps(list)
	local i = 0
	local function nxt()
		i = i + 1
		local s = list[i]
		if s then core.after(s[1], function() s[2](); nxt() end) end
	end
	nxt()
end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.round(player:get_pos())
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		for x = -3, 30 do for y = 0, 8 do for z = -3, 14 do core.set_node(P(x, y, z), { name = "air" }) end end end
		for x = -3, 30 do for z = -3, 14 do core.set_node(P(x, -1, z), { name = "mcl_core:stone" }) end end
		-- a wall 12 blocks ahead (+X) of the player
		for y = 0, 4 do for z = -2, 2 do core.set_node(P(12, y, z), { name = "mcl_core:stone" }) end end
		local inv = player:get_inventory()
		local function hold(item) inv:set_stack("main", player:get_wield_index(), ItemStack(item)) end
		local function charge() return redalert.gear_charge(player:get_wielded_item()) end
		local spot = P(11, 1, 0)
		local function face_wall() player:set_look_horizontal(math.pi * 1.5); player:set_look_vertical(0) end
		-- the station makes one, in any column
		local at = P(2, 0, 8)
		core.set_node(at, { name = "redalert:power_station" })
		local sinv, def = core.get_meta(at):get_inventory(), core.registered_nodes["redalert:power_station"]
		for column = 1, 3 do
			for i = 1, 9 do sinv:set_stack("grid", i, ItemStack()) end
			sinv:set_stack("out", 1, ItemStack())
			sinv:set_stack("grid", column, ItemStack("mcl_core:glass"))
			sinv:set_stack("grid", column + 3, ItemStack("mcl_core:iron_ingot")); sinv:set_stack("grid", column + 6, ItemStack("mcl_core:iron_ingot"))
			sinv:set_stack("battery", 1, redalert.cell_set(ItemStack("redalert:cell_iron"), 50))
			for _ = 1, 10 do def._redalert_step(at, true, true, function() end) end
			check("Power Station makes an iron flashlight, column " .. column, sinv:get_stack("out", 1):get_name() == "redalert:flashlight_iron", sinv:get_stack("out", 1):get_name())
		end
		local made = core.get_craft_result({ method = "normal", width = 3, items = {
			ItemStack("mcl_core:iron_ingot"), ItemStack("mcl_core:glass"), ItemStack("mcl_core:iron_ingot"),
			ItemStack("mcl_core:iron_ingot"), ItemStack("mcl_redstone_lamp:lamp_off"), ItemStack("mcl_core:iron_ingot"),
			ItemStack(""), ItemStack("mcl_core:iron_ingot"), ItemStack("") } }).item
		check("the spotlight can be crafted", made:get_name() == "redalert:spotlight", made:to_string())

		-- spotlight 6 blocks to the side, aimed at +X along z = 8, a battery behind it
		local lamp, battery, lever = P(14, 1, 8), P(13, 1, 8), P(14, 2, 8)
		core.set_node(lamp, { name = "redalert:spotlight", param2 = 3 })
		core.get_meta(lamp):set_string("aim", "(1,0,0)")
		core.set_node(battery, { name = "redalert:battery_0" })
		local far = P(26, 1, 8) -- open space: the end of the reach is the spot
		core.set_node(P(27, 1, 8), { name = "mcl_core:stone" })
		local before_charge
		steps({
			{ 1, function() hold("redalert:flashlight_iron"); face_wall(); redalert.set_battery(battery, 500, false) end },
			{ 3, function()
				check("flashlight: bright light on the wall you look at", name_at(spot) == "redalert:beam_13", name_at(spot))
				local dim = 0
				for x = 1, 10 do if name_at(P(x, 1, 0)) == "redalert:beam_9" or name_at(P(x, 2, 0)) == "redalert:beam_9" then dim = dim + 1 end end
				check("flashlight: dim lights on the way", dim >= 2, dim .. " dim")
				check("nothing behind the wall", name_at(P(13, 1, 0)) == "air" and name_at(P(14, 2, 0)) == "air")
				check("spotlight: lit on power", name_at(lamp) == "redalert:spotlight_on", name_at(lamp))
				check("spotlight: bright spot before the far block", name_at(far) == "redalert:beam_13", name_at(far))
				before_charge = charge()
			end },
			{ 10, function()
				local now = charge()
				check("flashlight: about 1 power every 2 s", before_charge - now >= 4 and before_charge - now <= 6, before_charge .. " -> " .. now)
				hold("")
			end },
			{ 1.5, function()
				check("put away: the beam goes out", name_at(spot) == "air", name_at(spot))
				inv:set_stack("offhand", 1, ItemStack("redalert:flashlight_copper"))
			end },
			{ 1.5, function()
				local o = inv:get_stack("offhand", 1)
				local lits = {}
				for x = 0, 14 do for y = 0, 4 do for z = -3, 3 do local n = name_at(P(x, y, z)); if n:find("beam") then lits[#lits + 1] = x .. "," .. y .. "," .. z end end end end
				log("DIAG offhand '" .. o:to_string() .. "' size " .. inv:get_size("offhand") .. " wield '" .. player:get_wielded_item():to_string() .. "' pos " .. core.pos_to_string(vector.subtract(player:get_pos(), base), 1) .. " look " .. core.pos_to_string(player:get_look_dir(), 2) .. " beams " .. table.concat(lits, " "))
				check("off-hand flashlight lights too", name_at(spot) == "redalert:beam_13", name_at(spot))
				inv:set_stack("offhand", 1, redalert.gear_set(inv:get_stack("offhand", 1), 0))
			end },
			{ 1.5, function()
				check("empty flashlight is dark", name_at(spot) == "air" and inv:get_stack("offhand", 1):get_name() == "redalert:flashlight_copper_empty", name_at(spot))
				core.set_node(lever, { name = "mcl_lever:lever_on", param2 = 0 })
				mcl_redstone.update_node(lever)
			end },
			{ 4, function()
				log("DIAG lever: signal " .. tostring(redalert.signal_at(lamp)) .. " lamp " .. name_at(lamp))
				check("a redstone signal switches the spotlight off", name_at(lamp) == "redalert:spotlight" and name_at(far) == "air", name_at(lamp) .. " " .. name_at(far))
				core.set_node(lever, { name = "air" })
			end },
			{ 4, function()
				check("lever gone: lit again", name_at(lamp) == "redalert:spotlight_on" and name_at(far) == "redalert:beam_13", name_at(lamp))
				core.dig_node(battery)
			end },
			{ 5, function()
				check("power cut off: dark", name_at(lamp) == "redalert:spotlight" and name_at(far) == "air", name_at(lamp) .. " " .. name_at(far))
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end },
		})
	end)
end)
