-- lt shots heldlight_shots: midnight in the open with an empty hand, with a held torch, and a torch in the off-hand inside a closed stone room.
local function log(s) core.log("action", "[HL_SHOTS] " .. s) end
core.register_on_joinplayer(function(p)
	if p:get_player_name() ~= "tester" then return end
	core.after(16, function()
		core.set_player_privs("tester", { interact = true, shout = true, fly = true })
		core.set_timeofday(0.0)
		local b = vector.round(p:get_pos())
		core.load_area(vector.offset(b, -8, -4, -2), vector.offset(b, 8, 8, 34))
		local function N(x, y, z, name) core.set_node(vector.new(b.x + x, b.y + y, b.z + z), { name = name }) end
		for x = -8, 8 do for z = -2, 34 do for y = -1, 6 do N(x, y, z, y == -1 and "mcl_core:stone" or "air") end end end
		for _, d in ipairs({ { -3, 6 }, { 3, 9 }, { -2, 13 }, { 4, 16 } }) do for y = 0, 2 do N(d[1], y, d[2], "mcl_core:stone") end end
		p:set_pos(vector.new(b.x, b.y, b.z + 2)); p:set_look_horizontal(0); p:set_look_vertical(0.1)
		local scenes = {
			{ "night_empty", function() end },
			{ "night_torch", function() p:set_wielded_item(ItemStack("mcl_torches:torch")) end },
			{ "cave_offhand", function()
				p:set_wielded_item(ItemStack(""))
				p:get_inventory():set_stack("offhand", 1, ItemStack("mcl_torches:torch"))
				for x = -4, 4 do for z = 0, 24 do for y = 0, 4 do
					if x == -4 or x == 4 or y == 4 or z == 24 or z == 0 then N(x, y, z, "mcl_core:stone") else N(x, y, z, "air") end
				end end end
			end },
		}
		local i = 0
		local function nxt()
			i = i + 1
			local s = scenes[i]
			if not s then log("SHOTS_DONE"); return core.request_shutdown("done") end
			s[2]()
			local function back() p:set_pos(vector.new(b.x, b.y, b.z + 2)); p:set_look_horizontal(0); p:set_look_vertical(0.1) end
			back()
			core.after(3, back) -- something outside the test can move the character: put it back right before the picture
			core.after(5, function()
				local q = p:get_pos()
				local head = vector.round(vector.offset(q, 0, 1.6, 0))
				log("DIAG " .. s[1] .. " built at " .. core.pos_to_string(b) .. " player " .. core.pos_to_string(q, 1) .. " under " .. core.get_node(vector.offset(vector.round(q), 0, -1, 0)).name
					.. " head " .. core.get_node(head).name .. " pillar " .. core.get_node(vector.offset(b, -3, 1, 6)).name)
				log("SHOT_READY hl_" .. s[1]); core.after(11, nxt)
			end)
		end
		nxt()
	end)
end)
