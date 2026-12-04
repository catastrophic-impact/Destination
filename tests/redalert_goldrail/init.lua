local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 20 do for y = 0, 6 do for z = -3, 20 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z) return vector.offset(base, x, 1, z) end
			local N = function(p, n) core.set_node(p, { name = n }) end
			local RB, W, G = "mcl_redstone_torch:redstoneblock", "mcl_redstone:wire_0f", "mcl_minecarts:golden_rail"
			-- A: signal over redstone wire, no power: rail stays off
			N(P(0, 0), RB); N(P(1, 0), W); N(P(2, 0), G)
			-- B: same, plus a power wire from a charged battery touching the rail
			N(P(0, 4), RB); N(P(1, 4), W); N(P(2, 4), G); N(P(2, 5), "redalert:wire"); N(P(1, 5), "redalert:battery_0"); redalert.set_battery(P(1, 5), 50, false)
			-- C: redstone block directly beside the rail, no power at all: signal only
			N(P(0, 8), RB); N(P(1, 8), G)
			core.after(4, function()
				local function on(p) return core.get_node(p).name == "mcl_minecarts:golden_rail_on" end
				check("A golden rail fed by redstone wire without power stays off", not on(P(2, 0)))
				check("B with a power wire and a charged battery it switches on", on(P(2, 4)))
				check("C a redstone block beside it gives no power", not on(P(1, 8)))
				log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
			end)
		end)
	end)
end)
