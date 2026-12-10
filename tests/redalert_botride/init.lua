local storage = core.get_mod_storage()
local function log(s) core.log("action", "[REDALERT_TEST] " .. s) end
local function check(name, cond, extra) log((cond and "PASS " or "FAIL ") .. name .. (extra and (" (" .. extra .. ")") or "")) end
local ITEM, ENT = "redalert:bot", "mcl_minecarts:redalert_bot_minecart"
local TAU = 2 * math.pi
local function find()
	for _, e in pairs(core.luaentities) do if e.name == ENT and e.object:get_pos() then return e.object, e end end
end

-- watches the bot for `secs` and reports laps, heights, facing and float
local function watch(base, secs, done)
	local r = { laps = 0, corners = {}, top = false, bottom = false, off = 0, off_max = 0, anim = nil, still = 0, path = {} }
	local t, last_x, mark = 0, nil, 0
	local finished = false
	core.register_globalstep(function(dtime)
		if finished then return end
		t = t + dtime
		local obj = find()
		if t >= secs or not obj then finished = true; r.gone = not obj; return done(r) end
		local p, v = vector.subtract(obj:get_pos(), base), obj:get_velocity()
		if p.y > 3.5 then r.top = true end
		if p.y < 1.3 then r.bottom = true end
		if last_x and p.z < 1 and last_x < 2 and p.x >= 2 then r.laps = r.laps + 1 end
		last_x = p.x
		for i, c in ipairs({ { 11, 0 }, { 11, 5 }, { 0, 5 }, { 0, 0 } }) do
			if math.abs(p.x - c[1]) < 0.8 and math.abs(p.z - c[2]) < 0.8 then r.corners[i] = true end
		end
		if t >= mark then mark = mark + 2; r.path[#r.path + 1] = ("%d,%d,%d"):format(math.floor(p.x + 0.5), math.floor(p.y + 0.5), math.floor(p.z + 0.5)) end
		if t < 2 then return end
		local range, speed = obj:get_animation()
		if not (range.x == 0 and range.y == 60 and speed == 20) then r.anim = r.anim or ("%d..%d speed %d at %.1f s"):format(range.x, range.y, speed, t) end
		if math.abs(v.x) + math.abs(v.z) < 0.5 then r.still = r.still + dtime; r.off = 0; return end
		local o = obj:get_bone_override("body")
		local turn = o and o.rotation and o.rotation.vec.y or 0
		local err = math.abs((obj:get_yaw() - turn - core.dir_to_yaw(vector.new(v.x, 0, v.z)) + math.pi) % TAU - math.pi)
		r.off = err > 0.2 and r.off + dtime or 0
		r.off_max = math.max(r.off_max, r.off)
	end)
end

local function report(when, r)
	log("NOTE " .. when .. " path every 2 s: " .. table.concat(r.path, "  "))
	local c = 0; for i = 1, 4 do if r.corners[i] then c = c + 1 end end
	check(when .. ": bot still there", not r.gone)
	check(when .. ": laps the loop", r.laps >= 2, "laps " .. r.laps)
	check(when .. ": passes all 4 corners", c == 4, c .. " of 4")
	check(when .. ": climbs and descends the slopes", r.top and r.bottom)
	check(when .. ": faces where it rides", r.off_max < 0.3, ("longest wrong facing %.2f s"):format(r.off_max))
	check(when .. ": keeps its float animation", r.anim == nil, r.anim)
	log("NOTE " .. when .. (": stood still %.1f s"):format(r.still))
end

local function slots(e) return (core.deserialize(e:get_staticdata()) or {})._redalert_slots or {} end

if storage:get_int("phase") == 1 then
	core.after(3, function()
		local b = core.string_to_pos(storage:get_string("base"))
		for _, x in ipairs({ 0, 11 }) do for _, y in ipairs({ 1, 4 }) do for _, z in ipairs({ 0, 5 }) do core.forceload_block(vector.offset(b, x, y, z), true) end end end
		core.after(6, function()
			local base = core.string_to_pos(storage:get_string("base"))
			local seen = {}
			for _, o in pairs(core.luaentities) do
				local p = o.object:get_pos()
				if p then seen[#seen + 1] = o.name .. " " .. (o.itemstring or "") .. " " .. core.pos_to_string(vector.round(vector.subtract(p, base))) end
			end
			log("DIAG saved at " .. storage:get_string("saved") .. "; rail node " .. core.get_node(vector.offset(base, 0, 1, 0)).name .. "; entities: " .. (table.concat(seen, " | ")))
			local _, e = find()
			check("after restart: the bot is on the track", e ~= nil)
			if e then
				check("after restart: battery charge kept", e._redalert_charge > 0 and e._redalert_charge <= storage:get_int("charge"), e._redalert_charge .. " of " .. storage:get_int("charge") .. " saved")
				check("after restart: axe kept", slots(e).tool == "mcl_tools:axe_wood", tostring(slots(e).tool))
			end
			watch(base, 20, function(r) report("after restart", r); log("PERSIST_DONE"); core.request_shutdown() end)
		end)
	end)
	return
end

core.register_on_joinplayer(function(player)
	if player:get_player_name() ~= "tester" then return end
	core.after(15, function()
		local base = vector.offset(vector.round(player:get_pos()), 0, 30, 0)
		local function P(x, y, z) return vector.offset(base, x, y, z) end
		for x = -3, 14 do for y = -1, 7 do for z = -3, 8 do core.set_node(P(x, y, z), { name = y <= 0 and "mcl_core:stone" or "air" }) end end end
		player:set_pos(P(5, 1, 2.5))
		for _, x in ipairs({ 0, 11 }) do for _, y in ipairs({ 1, 4 }) do for _, z in ipairs({ 0, 5 }) do core.forceload_block(P(x, y, z), false) end end end
		core.after(1, function()
			-- loop: low side x 0..4, slope x 5..6, high side x 7..11 (y 4), both along z = 0 and z = 5
			for x = 0, 11 do
				local y = math.max(1, math.min(4, x - 3))
				for _, z in ipairs({ 0, 5 }) do
					for fill = 1, y - 1 do core.set_node(P(x, fill, z), { name = "mcl_core:stone" }) end
					core.set_node(P(x, y, z), { name = "mcl_minecarts:rail" })
				end
			end
			for z = 1, 4 do
				core.set_node(P(0, 1, z), { name = "mcl_minecarts:rail" })
				for fill = 1, 3 do core.set_node(P(11, fill, z), { name = "mcl_core:stone" }) end
				core.set_node(P(11, 4, z), { name = "mcl_minecarts:rail" })
			end
			core.after(1, function()
				local stack = ItemStack(ITEM)
				stack:get_meta():set_string("slots", core.serialize({ battery = redalert.cell_set(ItemStack("redalert:cell_copper"), 100):to_string(), tool = "mcl_tools:axe_wood" }))
				player:set_look_horizontal(-math.pi / 2)
				core.registered_items[ITEM].on_place(stack, player, { type = "node", under = P(1, 1, 0), above = P(1, 2, 0) })
				core.after(1, function()
					local _, e = find()
					if not e then check("bot placed", false); log("SCENARIO_ABORT"); return core.request_shutdown() end
					mcl_minecarts:set_velocity(e, vector.new(1, 0, 0), 3)
					watch(base, 30, function(r)
						report("first run", r)
						local _, now = find()
						storage:set_int("charge", now and now._redalert_charge or 0)
						storage:set_string("base", core.pos_to_string(base))
						storage:set_int("phase", 1)
						storage:set_string("saved", now and core.pos_to_string(vector.round(vector.subtract(now.object:get_pos(), base))) or "none")
						log("SCENARIO_DONE"); core.request_shutdown()
					end)
				end)
			end)
		end)
	end)
end)
