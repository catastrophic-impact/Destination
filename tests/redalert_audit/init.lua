local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 30 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z) return vector.offset(base, x, 1, z) end
			local RB, W, L = "mcl_redstone_torch:redstoneblock", "mcl_redstone:wire_0f", "mcl_redstone_lamp:lamp_off"
			local R = { name = "mcl_repeaters:repeater_off_1", param2 = core.dir_to_fourdir(vector.new(1, 0, 0)) }
			local function nm(x, z) return core.get_node(P(x, z)).name end
			-- 1: block touching the repeater (orientation control), no power
			core.set_node(P(2, 0), { name = L }); core.set_node(P(1, 0), R); core.set_node(P(0, 0), { name = RB })
			-- 2: block - wire - repeater - wire - lamp, no power wire anywhere (design: repeater free, the lamp pays)
			core.set_node(P(4, 4), { name = L }); core.set_node(P(3, 4), { name = W }); core.set_node(P(2, 4), R); core.set_node(P(1, 4), { name = W }); core.set_node(P(0, 4), { name = RB })
			-- 3: same, power only at the lamp
			core.set_node(P(4, 8), { name = L }); core.set_node(P(3, 8), { name = W }); core.set_node(P(2, 8), R); core.set_node(P(1, 8), { name = W }); core.set_node(P(0, 8), { name = RB })
			core.set_node(P(4, 9), { name = "redalert:battery_0" }); redalert.set_battery(P(4, 9), 100, false)
			-- 4: block - wire - repeater - lamp (repeater output touches the lamp), power only at the repeater
			core.set_node(P(3, 14), { name = L }); core.set_node(P(2, 14), R); core.set_node(P(1, 14), { name = W }); core.set_node(P(0, 14), { name = RB })
			core.set_node(P(2, 15), { name = "redalert:battery_0" }); redalert.set_battery(P(2, 15), 100, false)
			core.after(6, function()
				log("DIAG 1 direct: repeater " .. nm(1, 0) .. " lamp " .. nm(2, 0))
				log("DIAG 2 no power: repeater " .. nm(2, 4) .. " lamp " .. nm(4, 4))
				log("DIAG 3 power at lamp: repeater " .. nm(2, 8) .. " lamp " .. nm(4, 8))
				log("DIAG 4 power at repeater: repeater " .. nm(2, 14) .. " lamp " .. nm(3, 14) .. " charge " .. core.get_meta(P(2, 15)):get_int("charge"))
				check("control: repeater fed directly works", nm(2, 0):find("lamp_on") ~= nil)
				check("repeater mid-line needs no power of its own (lamp powered)", nm(4, 8):find("lamp_on") ~= nil)
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
