-- Where does a held flashlight really put light? Open flat ground at midnight: artificial light 1 above ground, ahead/behind/left/right. Plus drain.
local function log(s) core.log("action", "[AIM_TEST] " .. s) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		player:set_pos(P(0, 3, 0))
		core.after(1, function()
			for x = -30, 30 do for z = -30, 30 do core.set_node(P(x, 0, z), { name = "mcl_core:stone" }) end end
			core.after(3, function() player:set_pos(P(0, 1, 0)) end)
			core.set_timeofday(0)
			player:get_inventory():set_stack("main", player:get_wield_index(), ItemStack("redalert:flashlight_iron"))
			local looks = { { "level", 0 }, { "20 degrees down", 20 }, { "45 degrees down", 45 } }
			local first = redalert.gear_charge(player:get_wielded_item())
			local started = core.get_us_time()
			local function step(i)
				local l = looks[i]
				if not l then
					core.after(4, function()
						log(("NOTE drain survival: %d -> %d in %.0f s, creative=%s"):format(first, redalert.gear_charge(player:get_wielded_item()), (core.get_us_time() - started) / 1e6, tostring(core.is_creative_enabled("tester"))))
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
					return
				end
				player:set_look_horizontal(math.pi * 1.5); player:set_look_vertical(math.rad(l[2])) -- facing +X
				core.after(3, function()
					local function row(label, dx, dz)
						local out = {}
						for _, d in ipairs({ 2, 4, 8, 12, 16, 20 }) do out[#out + 1] = ("%2d:%2d"):format(d, core.get_node_light(P(dx * d, 1, dz * d), 0) or -1) end
						return label .. " " .. table.concat(out, "  ")
					end
					local cells = {}
					for x = -30, 30 do for y = 1, 4 do for z = -3, 3 do local n = core.get_node(P(x, y, z)).name; if n:find("beam") then cells[#cells + 1] = ("%d,%d,%d=%s"):format(x, y, z, n:match("%d+$")) end end end end
					log("NOTE look " .. l[1] .. " | light nodes: " .. table.concat(cells, " "))
					local eye = vector.offset(player:get_pos(), 0, player:get_properties().eye_height or 1.5, 0)
					local t = {}
					for _, c in ipairs(redalert.beams.trace(eye, player:get_look_dir())) do local q = vector.subtract(c.pos, base); t[#t + 1] = ("%d,%d,%d=%d(%s)"):format(q.x, q.y, q.z, c.level, core.get_node(c.pos).name) end
					log("NOTE DIAG player " .. core.pos_to_string(vector.subtract(player:get_pos(), base), 1) .. " look " .. core.pos_to_string(player:get_look_dir(), 2) .. " trace " .. table.concat(t, " "))
					for _, r in ipairs({ { "ahead ", 1, 0 }, { "behind", -1, 0 }, { "left  ", 0, 1 }, { "right ", 0, -1 } }) do log("NOTE   " .. row(r[1], r[2], r[3])) end
					step(i + 1)
				end)
			end
			core.after(5, function() step(1) end)
		end)
	end)
end)
