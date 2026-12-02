local function log(s) core.log("action", "[REDALERT_PROBE] " .. s) end
local dead = false
local nget, nsched = 0, 0
local orig_get = mcl_redstone.get_power
mcl_redstone.get_power = function(...) nget = nget + 1; if dead then return 0 end return orig_get(...) end
local orig_sched = mcl_redstone._schedule_update
mcl_redstone._schedule_update = function(...) nsched = nsched + 1; return orig_sched(...) end

local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		player:set_pos(vector.offset(base, 0, 3, 0))
		core.after(1, function()
			for x = -3, 10 do for y = 0, 6 do for z = -3, 10 do core.set_node(vector.offset(base, x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
			local function P(x, z) return vector.offset(base, x, 1, z) end
			-- A: block, 3 wires, lamp
			core.set_node(P(1, 0), { name = "mcl_redstone:wire_0f" }); core.set_node(P(2, 0), { name = "mcl_redstone:wire_0f" }); core.set_node(P(3, 0), { name = "mcl_redstone:wire_0f" })
			core.set_node(P(4, 0), { name = "mcl_redstone_lamp:lamp_off" })
			-- B: block, wire, iron door
			core.set_node(P(1, 4), { name = "mcl_redstone:wire_0f" })
			core.set_node(P(2, 4), { name = "mcl_doors:iron_door_b_1" }); core.set_node(vector.offset(P(2, 4), 0, 1, 0), { name = "mcl_doors:iron_door_t_1" })
			-- C: block directly beside hopper
			core.set_node(P(2, 8), { name = "mcl_hoppers:hopper" })
			core.after(1, function()
				for _, z in ipairs({ 0, 4, 8 }) do core.set_node(P(z == 8 and 1 or 0, z), { name = "mcl_redstone_torch:redstoneblock" }) end
				core.after(2, function()
					local function state(tag)
						local lamp = core.get_node(P(4, 0)).name
						local w3 = core.get_node(P(3, 0))
						local door = P(2, 4)
						local ok, open = pcall(mcl_doors.is_open, door)
						local hop = core.get_node(P(2, 8)).name
						log(string.format("DIAG %s lamp=%s wire3=%s/p2=%d door_open=%s hopper=%s get_calls=%d sched_calls=%d", tag, lamp, w3.name, w3.param2, tostring(ok and open or ("err:" .. tostring(open))), hop, nget, nsched))
						return lamp, ok and open, hop
					end
					local l1, d1, h1 = state("powered")
					check("lamp lights with power", l1 == "mcl_redstone_lamp:lamp_on")
					check("door opens with power", d1 == true)
					check("hopper disabled with power", h1:find("disabled") ~= nil)
					dead = true
					for _, p in ipairs({ P(4, 0), P(2, 4), P(2, 8) }) do mcl_redstone.update_node(p) end
					core.after(2, function()
						local l2, d2, h2 = state("gated-dead")
						check("lamp goes off when gated", l2 == "mcl_redstone_lamp:lamp_off")
						check("door closes when gated", d2 == false)
						check("hopper re-enabled when gated", h2:find("disabled") == nil)
						dead = false
						for _, p in ipairs({ P(4, 0), P(2, 4), P(2, 8) }) do mcl_redstone.update_node(p) end
						core.after(2, function()
							local l3, d3, h3 = state("revived")
							check("lamp relights when revived", l3 == "mcl_redstone_lamp:lamp_on")
							check("door reopens when revived", d3 == true)
							check("hopper disabled again when revived", h3:find("disabled") ~= nil)
							log("SCENARIO_DONE"); core.after(1, core.request_shutdown)
						end)
					end)
				end)
			end)
		end)
	end)
end)
