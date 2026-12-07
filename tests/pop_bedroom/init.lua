-- lt test pop_bedroom --no-restart : a villager spawned on a bed in a room with only 2 blocks of headroom. Control (unstick off): it stays on the bed.
-- With unstick on it is moved off the bed, onto the floor, and walks out of the room.
local function log(s) core.log("action", "[POP_BEDROOM_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 20, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		for x = -12, 8 do for y = 0, 6 do for z = -8, 8 do core.set_node(P(x, y, z), { name = y == 0 and "mcl_core:stone" or "air" }) end end end
		-- room: cells x -1..0, z 0..1; walls x=1, x=-2 (open at z=0), z=-1, z=2; ceiling at y=3 (headroom above the bed top: 1.44)
		for x = -2, 1 do for z = -1, 2 do core.set_node(P(x, 3, z), { name = "mcl_core:stone" }) end end
		for y = 1, 2 do
			for z = -1, 2 do core.set_node(P(1, y, z), { name = "mcl_core:stone" }) end
			for x = -2, 1 do core.set_node(P(x, y, -1), { name = "mcl_core:stone" }); core.set_node(P(x, y, 2), { name = "mcl_core:stone" }) end
			for z = 1, 2 do core.set_node(P(-2, y, z), { name = "mcl_core:stone" }) end -- x=-2 open at z=0 (and z=-1 is the wall row)
		end
		core.set_node(P(0, 1, 0), { name = "mcl_beds:bed_red_bottom", param2 = 0 })
		core.set_node(P(0, 1, 1), { name = "mcl_beds:bed_red_top", param2 = 0 })
		core.set_timeofday(0.45)
		player:set_pos(P(6, 1, 0))
		populations.unstick_enabled = false
		local v = core.add_entity(P(0, 1.07, 0.5), "mobs_mc:villager"):get_luaentity()
		core.after(12, function()
			local p = v.object:get_pos()
			local on_bed = core.get_item_group(core.get_node(vector.round(p)).name, "bed") ~= 0
			log("NOTE control pos " .. core.pos_to_string(vector.round(vector.subtract(p, base))) .. " on_bed " .. tostring(on_bed) .. " act " .. tostring(v._active_activity))
			log("NOTE control (random, it sometimes squeezes out by itself): on the bed = " .. tostring(on_bed))
			populations.unstick_enabled = true
			if not on_bed then v.object:set_pos(P(0, 1.07, 0.5)) end -- put it back on the bed for the fix
			core.after(6, function()
				local q = v.object:get_pos()
				local bed = core.get_item_group(core.get_node(vector.round(q)).name, "bed") ~= 0
				check("with the fix it was moved off the bed", not bed and populations.unstuck >= 1, core.pos_to_string(vector.round(vector.subtract(q, base))) .. " unstuck " .. populations.unstuck)
				check("and stands on the floor", q.y < base.y + 1.1, string.format("y %.2f", q.y - base.y))
				core.after(8, function()
					local r = v.object:get_pos()
					check("it stays on the floor and is no longer panicking", r.y < base.y + 1.1 and v._active_activity ~= "_panicking", string.format("y %.2f act %s", r.y - base.y, tostring(v._active_activity)))
					log("SCENARIO_DONE"); core.request_shutdown("done")
				end)
			end)
		end)
	end)
end)
