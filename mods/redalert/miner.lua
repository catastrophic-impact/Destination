-- Mining Cart: a charged, rolling cart that reaches the END of its track stops there and digs on. It breaks a tunnel 3 wide and 2 high: the block
-- ahead and the one above it, then the blocks to its left and right and the ones above them, lays a rail from its track slots in the cell ahead
-- and rolls into it. It does this one block at a time at 1/4 of a player's speed with the pickaxe or shovel in its slots (whichever is faster on
-- that block). Power is the time it works: a block costs as many power as the seconds the cart needs for it (at least 1). It digs only while its
-- charge also covers the trip back to the last Station Rail (1 power per 5 blocks); then it turns round and rolls back along its track.
-- It also turns back when a block is too hard for its tools, when the cell ahead has no floor or has liquid, when its storage is full or when it
-- has no more rails. Without a pickaxe/shovel, a battery or rails it does nothing.
local S = core.get_translator("redalert")
redalert.MINE_SLOW = 4 -- the cart works at 1/4 of a player's speed (tests lower it)
local hash = core.hash_node_position
local SETTLE = 0.4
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

-- the best tool for a node: its stack and the seconds it needs; nil when neither tool can break it
local function best_tool(e, name, def)
	local best, time
	for _, list in ipairs({ "pick", "shovel" }) do
		local tool = redalert.cart_tool(e, list)
		if tool and mcl_autogroup.can_harvest(name, tool:get_name()) then -- Mineclonia's own rule for which tool breaks what
			local dp = core.get_dig_params(def.groups, tool:get_tool_capabilities())
			if dp.diggable and (not time or dp.time < time) then best, time = tool, dp.time end
		end
	end
	if best then return best, math.max(0.2, time * redalert.MINE_SLOW) end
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
			if e._redalert_charge - cost < redalert.cart_reserve(e) then return { home = "charge" } end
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
	if e._redalert_charge < 1 + redalert.cart_reserve(e) then return { home = "charge" } end
	return { lay = ahead }
end

local function go_home(e, dir, why)
	e._redalert_job = nil
	e._redalert_home = true
	e._redalert_why = why
	mcl_minecarts:set_velocity(e, vector.multiply(dir, -1), 3)
end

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

-- "Pick up track": on the way home the rails it laid since the last station go back into the cart, each one once the cart has left it
local function pick_up_track(e)
	local laid, pos, v = e._redalert_laid, e.object:get_pos(), e.object:get_velocity()
	while laid and laid[#laid] do
		local p = laid[#laid]
		local dx, dz = pos.x - p.x, pos.z - p.z
		if dx * dx + dz * dz <= 1 or dx * v.x + dz * v.z <= 0 then return end -- still on it, or not moving away from it
		laid[#laid] = nil
		if core.get_node(p).name == "mcl_minecarts:rail" then
			core.remove_node(p)
			local slots = core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id })
			local left = slots and slots:add_item("track", ItemStack("mcl_minecarts:rail")) or ItemStack("mcl_minecarts:rail")
			if not left:is_empty() then
				left = mcl_entity_invs.load_inv(e, e._inv_size):add_item("main", left)
				mcl_entity_invs.save_inv(e)
				if not left:is_empty() then core.add_item(p, left) end
			end
			redalert.cart_slots_changed(e)
		end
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
			if hash(rail) == job.moving then
				stop_at(e, rail); job.moving = nil; job.wait = SETTLE
				e._redalert_trip = (e._redalert_trip or 0) + 1
			elseif job.wait < -3 then job.moving = nil end -- never arrived: look again
			return true
		end
		if job.wait > 0 then return true end
		if not (redalert.cart_tool(e, "pick") or redalert.cart_tool(e, "shovel")) or e._redalert_charge <= 0 then return true end
		if job.dig then
			local d = job.dig
			job.dig = nil
			dig(e, d)
			job.wait = SETTLE
			return true
		end
		local step = plan(e, rail, job.dir)
		if step.home then go_home(e, job.dir, step.home); return false end
		if step.dig then job.dig, job.wait, job.at = step.dig, step.dig.time, step.dig.pos; return true end
		-- lay the rail ahead and roll into it
		local slots = core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id })
		slots:remove_item("track", ItemStack("mcl_minecarts:rail"))
		core.set_node(step.lay, { name = "mcl_minecarts:rail" })
		e._redalert_laid = e._redalert_laid or {}
		table.insert(e._redalert_laid, step.lay)
		job.moving, job.wait, job.at = hash(step.lay), 0, nil
		mcl_minecarts:set_velocity(e, job.dir, 3)
		return true
	end
	if e._redalert_home and (e._redalert_opts or {}).pickup then pick_up_track(e) end
	if e._redalert_charge <= 0 or e._redalert_home or not e._redalert_found then return false end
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
	if not (redalert.cart_tool(e, "pick") or redalert.cart_tool(e, "shovel")) then return false end
	local slots = core.get_inventory({ type = "detached", name = "redalert_slots_" .. e._inv_id })
	if not slots or not slots:contains_item("track", ItemStack("mcl_minecarts:rail")) then return false end
	stop_at(e, rail)
	e._redalert_job = { dir = dir, wait = 0 }
	return true
end

local load_side, load_top = "redalert_cart_miner_side.png", "redalert_cart_miner_top.png"
local cart = {
	id = "miner",
	description = S("Mining Cart"),
	tt_help = S("Red cart that digs a tunnel at the end of its track and lays rails"),
	longdesc = S("A red cart that digs. When it rolls to the end of its track with charge, a pickaxe or shovel and rails, it stops and digs on: the block ahead and the one above it, then the blocks to its left and right and the ones above them (a tunnel 3 wide and 2 high), lays a rail from its track slots and rolls into the new cell. It works at a quarter of a player's speed with the tool in its slots, and power is the time it works: a block costs as many power as the seconds it takes. It keeps enough charge to roll back to the Station Rail it came from (1 power per 5 blocks) and turns back when its charge runs low, when a block is too hard for its tools, when there is no floor or liquid ahead, when its storage is full or when it has no rails. It digs nothing until it has stopped at a powered Station Rail once, and does nothing without a battery, a tool or rails. With the Pick up track on way back box ticked it takes up the rails it laid as it rolls home. Ore in the tunnel is collected as if you had mined it, Fortune and Silk Touch included, and experience orbs are left where it dug. It comes with a wooden pickaxe and shovel; better tools dig harder blocks and faster. Sneak and punch to pick it up."),
	mesh_of = "mcl_minecarts:tnt_minecart",
	textures = { load_top, load_top, load_side, load_side, load_side, load_side },
	slots = 27,
	recipe = { "mcl_minecarts:minecart", "mcl_chests:chest", "mcl_redstone:redstone", "mcl_tools:pick_wood", "mcl_tools:shovel_wood" },
	tools = {
		{ list = "pick", group = "pickaxe", label = S("Pickaxe"), start = "mcl_tools:pick_wood" },
		{ list = "shovel", group = "shovel", label = S("Shovel"), start = "mcl_tools:shovel_wood" },
		{ list = "track", item = "mcl_minecarts:rail", size = 3, label = S("Track") },
	},
	checks = { { key = "pickup", label = S("Pick up track on way back") } },
	work = work,
}
redalert.register_cart(cart)

redalert.register_bot(cart, {
	id = "mining_bot", item = "redalert:mining_bot",
	description = S("Mining Bot"),
	tt_help = S("Rides the rails and digs a tunnel at the end of its track"),
	longdesc = S("It does the same job as the Mining Cart, by the same rules, but as a hovering robot that turns to what it works on. Built at the Bot Station. Place it on a rail; it needs a cart battery and a pickaxe or shovel and rails in its window (it comes without). Sneak and punch to pick it up."),
	image = "redalert_mining_bot_item.png",
	look_at = function(e) local job = e._redalert_job; return job and job.at end,
	swings = true,
})
