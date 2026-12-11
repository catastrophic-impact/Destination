-- Mining job (a pickaxe): a charged, rolling bot that reaches the END of its track stops there and digs on. It breaks a tunnel 3 wide
-- and 2 high: the block ahead and the one above it, then the blocks to its left and right and the ones above them, lays a rail from its
-- one rail slot in the cell ahead and rolls into it, one block at a time at 1/4 of a player's speed. Power is the time it works: a block
-- costs as many power as the seconds it needs (at least 1).
-- A run is a MISSION (e._ra_mine = { start, front, state, laid }): start = the rail cell where the run began, front = the end of the
-- track it laid. The job is FINISHED when it is out of rail, its storage is full or something stops it (liquid, no floor, a block too hard
-- for the pickaxe, protected): it rides back to its start (state "returning"; with "Pick up track" on it takes up its own rails on the way,
-- as many as the rail slot holds) and waits there ("idle") until it is punched or any slot or the tick box changes. Running out of power is
-- not finished: the bot crawls to a charger (drive.lua) and, charged, rides to the front and digs on.
local B = ...
redalert.MINE_SLOW = 4 -- the bot works at 1/4 of a player's speed (tests lower it)
local hash = core.hash_node_position
local SETTLE = 0.4
local LOOK_PAUSE = 0.5 -- it looks at the empty cell before the rail goes down
local LAY_PAUSE = 0.7 -- the rail is down and the bot looks at it before it rolls on
local ROLL_SPEED = 1.2 -- blocks per second into the new cell
local sides = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
local UP = vector.new(0, 1, 0)

local function is_rail(pos) return core.get_item_group(core.get_node(pos).name, "rail") > 0 end
local function track_ahead(rail, dir)
	for dy = -1, 1 do if is_rail(vector.offset(rail, dir.x, dy, dir.z)) then return true end end
	return false
end

-- what a block drops when mined with this tool, Silk Touch and Fortune included (Mineclonia only works these out for players,
-- inside core.handle_node_drops, so this follows its rules)
local function table_drops(drop, tool)
	local tmp = "redalert:tmp_drops" -- core.get_node_drops only reads the drop table of a registered node
	rawset(core.registered_nodes, tmp, { name = tmp, drop = drop })
	local drops = core.get_node_drops(tmp, tool)
	rawset(core.registered_nodes, tmp, nil)
	return drops
end
local function mine_drops(name, tool)
	local def, ench = core.registered_nodes[name], mcl_enchanting.get_enchantments(tool)
	local silk = ench.silk_touch and def._mcl_silk_touch_drop
	if silk then
		if silk == true then return { name } end
		return silk.items and table_drops(silk, tool:get_name()) or silk
	end
	local drops = core.get_node_drops(name, tool:get_name())
	local f, level = def._mcl_fortune_drop, ench.fortune
	if not (f and level) then return drops end
	if f.discrete_uniform_distribution then
		local chance = f.chance or f.get_chance and f.get_chance(level)
		if not chance or math.random() < chance then
			local list = {}
			for _, item in ipairs(f.multiply and drops or f.items) do
				local stack = ItemStack(item)
				local n = math.random(f.min_count, f.max_count + level * (f.factor or 1))
				stack:set_count(math.min(n, f.cap or n) * stack:get_count())
				list[#list + 1] = stack
			end
			drops = list
		elseif f.override then drops = {} end
	else
		local drop
		for i = level, 1, -1 do drop = f[i]; if drop then break end end
		drops = table_drops(drop or {}, tool:get_name())
	end
	for _, item in pairs(f.drop_without_fortune or {}) do drops[#drops + 1] = item end
	return drops
end

-- the pickaxe and the seconds it needs for a node; nil when it cannot break it. Blocks that are no pickaxe work (dirt, gravel, wood)
-- count as if they were: the same speed on their hardness.
local function best_tool(e, name, def)
	local tool = redalert.cart_tool(e, "tool")
	if not tool then return end
	local time
	if (def.groups.pickaxey or 0) > 0 then
		if not mcl_autogroup.can_harvest(name, tool:get_name()) then return end -- Mineclonia's own rule for which tool breaks what
		local dp = core.get_dig_params(def.groups, tool:get_tool_capabilities())
		time = dp.diggable and dp.time
	else
		local groups = tool:get_definition()._mcl_diggroups
		local speed, hard = groups and groups.pickaxey and groups.pickaxey.speed, def._mcl_hardness or 0
		time = speed and hard >= 0 and 1.5 * hard / speed
	end
	if time then return tool, math.max(0.2, time * redalert.MINE_SLOW) end
end

-- the cells to clear for one step forward from rail cell c heading dir (ahead first, then left and right, each with the one above)
local function targets(c, dir)
	local left, right = vector.new(-dir.z, 0, dir.x), vector.new(dir.z, 0, -dir.x)
	local list = {}
	for _, d in ipairs({ dir, left, right }) do
		local p = vector.add(c, d)
		list[#list + 1] = p
		list[#list + 1] = vector.add(p, UP)
	end
	return list
end

-- what to do next: { dig = {pos, time, cost, tool} } | { lay = pos } | { home = reason }
local function plan(e, c, dir)
	local inv = mcl_entity_invs.load_inv(e, e._inv_size)
	for _, p in ipairs(targets(c, dir)) do
		local node = core.get_node(p)
		if node.name ~= "air" then
			local def = core.registered_nodes[node.name]
			if not def then return { home = "unknown block" } end
			if def.liquidtype and def.liquidtype ~= "none" then return { home = "liquid" } end
			if core.is_protected(p, "") then return { home = "protected" } end
			local tool, time = best_tool(e, node.name, def)
			if not tool then return { home = "tool too weak: " .. node.name } end
			local cost = math.max(1, math.ceil(time))
			local drops = mine_drops(node.name, tool)
			for _, item in ipairs(drops) do
				if not inv:room_for_item("main", ItemStack(item)) then return { home = "storage full" } end
			end
			return { dig = { pos = p, name = node.name, time = time, cost = cost, tool = tool } }
		end
	end
	local ahead = vector.add(c, dir)
	local below = core.registered_nodes[core.get_node(vector.offset(ahead, 0, -1, 0)).name]
	if not (below and below.walkable and below.drawtype ~= "liquid") then return { home = "no floor" } end
	local slots = core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id })
	if not slots or not slots:contains_item("track", ItemStack("mcl_minecarts:rail")) then return { home = "no rails" } end
	return { lay = ahead }
end

local function mission(e) return e._ra_mine end
local function finish(e, dir, why)
	e._redalert_job = nil
	local m = mission(e)
	m.state, m.why = "returning", why
	mcl_minecarts:set_velocity(e, vector.multiply(dir, -1), 3)
end

-- the cell the bot should ride to (drive.lua): the front while digging, the start while returning, none when it waits
function B.mission_target(e)
	local m = mission(e)
	if not m then return end
	if m.state == "digging" then return m.front end
	if m.state == "returning" then return m.start end
end
function B.mission_waits(e) local m = mission(e); return m ~= nil and m.state == "idle" end -- parked until a new job
function B.mission_lost(e) e._ra_mine = nil end -- no way to its target any more: it is an ordinary bot again

local function stop_at(e, rail)
	local pos = e.object:get_pos()
	e._velocity = vector.zero(); e._old_pos = nil; e._punched = false
	e.object:set_velocity(vector.zero()); e.object:set_acceleration(vector.zero())
	e.object:set_pos(vector.new(rail.x, pos.y, rail.z))
end

local function dig(e, d)
	local node = core.get_node(d.pos)
	if node.name ~= d.name then return end -- changed meanwhile: plan again, nothing paid
	local def = core.registered_nodes[node.name]
	local inv = mcl_entity_invs.load_inv(e, e._inv_size)
	local drops = mine_drops(node.name, d.tool)
	if def.sounds and def.sounds.dug then core.sound_play(def.sounds.dug, { pos = d.pos, max_hear_distance = 16 }, true) end
	core.remove_node(d.pos)
	core.check_for_falling(d.pos)
	-- experience orbs as for a player: none when Silk Touch took the block itself
	local xp = core.get_item_group(node.name, "xp")
	if xp > 0 and not (def._mcl_silk_touch_drop and mcl_enchanting.get_enchantments(d.tool).silk_touch) then mcl_experience.throw_xp(d.pos, xp) end
	for _, item in ipairs(drops) do
		local left = inv:add_item("main", ItemStack(item))
		if not left:is_empty() then core.add_item(d.pos, left) end
	end
	mcl_entity_invs.save_inv(e)
	redalert.cart_set_charge(e, e._redalert_charge - d.cost)
end

-- "Pick up track": on the way back the rails it laid go back into the rail slot, each one once the bot has left it, until the slot is full
-- (the rest stays where it is)
local function pick_up_track(e, m, parked)
	local laid, pos, v = m.laid, e.object:get_pos(), e.object:get_velocity()
	local rail = ItemStack("mcl_minecarts:rail")
	while laid and laid[#laid] do
		local p = laid[#laid]
		local dx, dz = pos.x - p.x, pos.z - p.z
		if parked then
			if dx * dx + dz * dz <= 0.3 then return end -- parked: everything but the cell it stands on
		elseif dx * dx + dz * dz <= 1 or dx * v.x + dz * v.z <= 0 then return end -- still on it, or not moving away from it
		if core.get_node(p).name == "mcl_minecarts:rail" then
			local slots = core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id })
			if not (slots and slots:room_for_item("track", rail)) then return end
			core.remove_node(p)
			slots:add_item("track", rail)
			redalert.cart_slots_changed(e)
		end
		laid[#laid] = nil
	end
end

-- returns true while the cart is busy (the motor stays off then)
local function work(e, dtime)
	local pos = e.object:get_pos()
	local rail = vector.round(pos)
	local job = e._redalert_job
	if job then
		if e._punched then e._redalert_job = nil; return false end
		job.wait = (job.wait or 0) - dtime
		if job.moving then -- rolling into the cell it just laid
			if job.go then
				job.go = job.go - dtime
				if job.go <= 0 then job.go, job.wait = nil, 0; mcl_minecarts:set_velocity(e, job.dir, ROLL_SPEED) end
			elseif hash(rail) == job.moving and math.abs(pos.x - rail.x) + math.abs(pos.z - rail.z) <= 0.08 then -- at the middle of the cell, not just inside it (no snap)
				stop_at(e, rail); job.moving, job.at = nil, nil; job.wait = SETTLE
			elseif job.wait < -3 then job.moving = nil end -- never arrived: look again
			return true
		end
		if job.wait > 0 then return true end
		if not redalert.cart_tool(e, "tool") or e._redalert_charge <= 0 then return true end
		if job.dig then
			local d = job.dig
			job.dig = nil
			dig(e, d)
			job.wait = SETTLE
			return true
		end
		local step = plan(e, rail, job.dir)
		if step.home then finish(e, job.dir, step.home); return false end
		if step.dig then job.dig, job.wait, job.at = step.dig, step.dig.time, step.dig.pos; return true end
		-- lay the rail ahead (first it looks at the cell, then the rail goes down, then it pauses, then rolls into the cell)
		if not job.placing then job.placing, job.at, job.wait = step.lay, step.lay, LOOK_PAUSE; return true end
		job.placing = nil
		local slots = core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id })
		slots:remove_item("track", ItemStack("mcl_minecarts:rail"))
		core.set_node(step.lay, { name = "mcl_minecarts:rail" })
		local m = mission(e)
		table.insert(m.laid, step.lay); m.front = step.lay
		job.moving, job.wait, job.go = hash(step.lay), 0, LAY_PAUSE
		return true
	end
	local m = mission(e)
	if m and m.state == "returning" then
		if (e._redalert_opts or {}).pickup then pick_up_track(e, m) end
		local s = m.start
		if rail.x == s.x and rail.z == s.z and math.abs(pos.x - rail.x) + math.abs(pos.z - rail.z) <= 0.45 then
			stop_at(e, rail); m.state = "idle"
			if (e._redalert_opts or {}).pickup then pick_up_track(e, m, true) end
		end
		return false
	end
	if m and m.state == "idle" then return false end
	if e._redalert_charge <= 0 or not e._redalert_found then return false end
	e._redalert_look = (e._redalert_look or 0) + dtime
	if e._redalert_look < 0.3 then return false end
	e._redalert_look = 0
	local name = core.get_node(rail).name
	if core.get_item_group(name, "rail") == 0 or name == "redalert:station_rail" then return false end
	local v = e.object:get_velocity()
	local dir
	if math.sqrt(v.x * v.x + v.z * v.z) > 0.1 then
		dir = math.abs(v.x) >= math.abs(v.z) and vector.new(v.x > 0 and 1 or -1, 0, 0) or vector.new(0, 0, v.z > 0 and 1 or -1)
	else -- at rest: the end of a line is where track comes from exactly one side
		local from
		for _, sd in ipairs(sides) do if track_ahead(rail, sd) then if from then return false end from = sd end end
		dir = from and vector.multiply(from, -1)
	end
	if not dir or track_ahead(rail, dir) then return false end -- not the end of the track
	if math.abs(pos.x - rail.x) > 0.6 or math.abs(pos.z - rail.z) > 0.6 then return false end
	if not redalert.cart_tool(e, "tool") then return false end
	local slots = core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id })
	if not slots or not slots:contains_item("track", ItemStack("mcl_minecarts:rail")) then return false end
	local inv = mcl_entity_invs.load_inv(e, e._inv_size)
	if not inv:room_for_item("main", ItemStack("mcl_core:cobble")) then return false end -- a full bot does not start
	if m and not (m.front.x == rail.x and m.front.z == rail.z) then return false end -- a run in progress goes on at its own front
	if not m then
		m = { start = vector.copy(rail), front = vector.copy(rail), state = "digging", laid = {} }
		e._ra_mine = m
	end
	stop_at(e, rail)
	e._redalert_job = { dir = dir, wait = 0 }
	return true
end

B.add_job({
	id = "mining",
	name = B.S("Mining"),
	accepts = function(item) return core.get_item_group(item, "pickaxe") > 0 end,
	work = work,
	look_at = function(e) local job = e._redalert_job; return job and job.at end,
	swings = true,
	check = { key = "pickup", label = B.S("Pick up track on way back") },
	track = true,
	suspend = function(e) e._redalert_job = nil end, -- out of power: the mission stays, the job is taken up again at the front
	interrupt = function(e) e._redalert_job = nil; e._ra_mine = nil end, -- punched or the tool was swapped: forget the run
	restart = function(e) -- a slot or the tick box changed: a waiting bot digs on from the end of its track
		local m = mission(e)
		if m and m.state == "idle" then
			m.state = "digging"
			m.front = m.laid[#m.laid] or m.start
		end
	end,
	status = function(e)
		local m = mission(e)
		if m and m.state == "idle" then return B.S("Waiting for new job") end
		if m and m.state == "returning" then return B.S("Returning to the start") end
	end,
})
