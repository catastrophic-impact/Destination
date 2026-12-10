-- Forester Cart work: a charged, rolling cart stops where a natural tree stands directly beside the track (any of the four sides)
-- and breaks it log by log from the top down (never leaves half a tree: pushed or punched away, the rest falls at once), stores
-- logs and leaf drops, picks up items lying near, replants from its own saplings and drives on. A tree counts as natural when at
-- least MIN_LEAVES leaves that no player placed touch it.
local S = core.get_translator("redalert")
local MIN_LEAVES, MAX_LOGS = 4, 200
redalert.CHOP_SLOW = 4          -- the cart chops at 1/4 of a player's speed with the same axe (tests lower it)
local LEAF_REACH = 6
local sides = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
local touching = { sides[1], sides[2], sides[3], sides[4], vector.new(0, 1, 0), vector.new(0, -1, 0) }
local hash = core.hash_node_position

local function species_of(name) return name:match("^mcl_trees:tree_(.+)$") end
local function is_rail(pos) return core.get_item_group(core.get_node(pos).name, "rail") > 0 end

-- leaves a player placed carry distance field 1 in param2 (32..63)
local function natural_leaf(node, species)
	return (node.name == "mcl_trees:leaves_" .. species or node.name == "mcl_trees:leaves_" .. species .. "_orphan") and math.floor(node.param2 / 32) ~= 1
end

-- the whole trunk and branches connected to start; nil when it is no natural tree (or too big, or protected)
local function find_tree(start)
	local name = core.get_node(start).name
	local species = species_of(name)
	if not species then return nil end
	local logs, seen, i = { start }, { [hash(start)] = true }, 1
	local leaves, counted = 0, {}
	while i <= #logs do
		local p = logs[i]; i = i + 1
		if core.is_protected(p, "") then return nil end
		for _, d in ipairs(touching) do
			local q = vector.add(p, d)
			if not counted[hash(q)] and natural_leaf(core.get_node(q), species) then counted[hash(q)] = true; leaves = leaves + 1 end
		end
		for x = -1, 1 do for y = -1, 1 do for z = -1, 1 do
			local q = vector.offset(p, x, y, z)
			if not seen[hash(q)] and core.get_node(q).name == name and math.abs(q.x - start.x) <= 8 and math.abs(q.z - start.z) <= 8 then
				seen[hash(q)] = true; logs[#logs + 1] = q
				if #logs > MAX_LOGS then return nil end
			end
		end end end
	end
	if leaves < MIN_LEAVES then return nil end
	return { species = species, log = name, logs = logs }
end

-- seconds per log with the axe in the cart (nil: no axe, or it cannot break this log)
local function log_time(e, log)
	local tool = redalert.cart_tool(e, "axe")
	if not tool then return nil end
	local dp = core.get_dig_params(core.registered_nodes[log].groups, tool:get_tool_capabilities())
	if not dp.diggable then return nil end
	return math.max(0.2, dp.time * redalert.CHOP_SLOW)
end

local function cargo(e) return mcl_entity_invs.load_inv(e, e._inv_size) end

local function room_for(inv, item, count)
	local room, max = 0, ItemStack(item):get_stack_max()
	for _, stack in ipairs(inv:get_list("main")) do
		if stack:is_empty() then room = room + max elseif stack:get_name() == item then room = room + max - stack:get_count() end
	end
	return room >= count
end

-- power = seconds of work: every log costs as many power as the seconds the cart needs for it (at least 1)
local function log_cost(e, log) local t = log_time(e, log); return t and math.max(1, math.ceil(t)) end
local function cost_of(e, tree) local c = log_cost(e, tree.log); return c and c * #tree.logs or math.huge end

-- the next tree beside the rail cell that the cart can store and pay for with charge left over for the way to its station
local function next_tree(e, rail)
	for _, d in ipairs(sides) do
		local q = vector.add(rail, d)
		local tree = find_tree(q)
		if tree and e._redalert_charge - cost_of(e, tree) >= redalert.cart_reserve(e) and room_for(cargo(e), tree.log, #tree.logs) then tree.at = q; return tree end
	end
end

local function sapling_of(species)
	local def = core.registered_nodes["mcl_trees:leaves_" .. species]
	for _, entry in ipairs(def and type(def.drop) == "table" and def.drop.items or {}) do
		local item = ItemStack(entry.items[1]):get_name()
		if core.get_item_group(item, "sapling") > 0 then return item end
	end
end

local function take_one(inv, item)
	return not inv:remove_item("main", ItemStack(item)):is_empty()
end

local function any_sapling(inv)
	for _, stack in ipairs(inv:get_list("main")) do
		if core.get_item_group(stack:get_name(), "sapling") > 0 then return stack:get_name() end
	end
end

-- one sapling on every spot where a trunk stood on soil; its own kind first, else any it holds
local function replant(e, species, spots)
	local inv, own = cargo(e), sapling_of(species)
	if (species == "dark_oak" or species == "pale_oak") and own then -- only grows as a square of four: all or nothing
		local have = 0
		for _, stack in ipairs(inv:get_list("main")) do if stack:get_name() == own then have = have + stack:get_count() end end
		if have < #spots then return end
	end
	for _, p in ipairs(spots) do
		if core.get_node(p).name == "air" then
			local item = (own and inv:contains_item("main", own) and own) or any_sapling(inv)
			if item and core.registered_nodes[item] and take_one(inv, item) then core.set_node(p, { name = item }) end
		end
	end
	mcl_entity_invs.save_inv(e)
end

local function store(e, stack, pos)
	local left = cargo(e):add_item("main", stack)
	if not left:is_empty() then core.add_item(pos, left) end
	mcl_entity_invs.save_inv(e)
end

-- the leaves that lost their trunk: harvest them now instead of waiting for them to decay
local function harvest_leaves(e, tree, lo, hi, at)
	local found = core.find_nodes_in_area(vector.offset(lo, -LEAF_REACH, -2, -LEAF_REACH), vector.offset(hi, LEAF_REACH, LEAF_REACH, LEAF_REACH),
		{ "mcl_trees:leaves_" .. tree.species .. "_orphan" })
	for _, p in ipairs(found) do
		for _, item in ipairs(core.get_node_drops(core.get_node(p).name)) do store(e, ItemStack(item), at) end
		core.remove_node(p)
		core.check_for_falling(p)
	end
end

-- remember what the felling needs: logs from the top down, where trunks stood on soil (for replanting) and the tree's bounds
local function begin(tree)
	local lo, hi, spots = vector.copy(tree.at), vector.copy(tree.at), {}
	for _, p in ipairs(tree.logs) do
		lo, hi = vector.new(math.min(lo.x, p.x), math.min(lo.y, p.y), math.min(lo.z, p.z)), vector.new(math.max(hi.x, p.x), math.max(hi.y, p.y), math.max(hi.z, p.z))
		if core.get_item_group(core.get_node(vector.offset(p, 0, -1, 0)).name, "soil_sapling") > 1 then spots[#spots + 1] = p end
	end
	table.sort(tree.logs, function(a, b) return a.y > b.y end)
	tree.lo, tree.hi, tree.spots, tree.next, tree.paid = lo, hi, spots, 1, 0
	return tree
end

-- break the next log that is still there (one a player took is skipped and costs nothing); false when none is left
local function break_log(e, tree, show)
	while tree.next <= #tree.logs do
		local p = tree.logs[tree.next]
		tree.next = tree.next + 1
		local node = core.get_node(p)
		if node.name == tree.log and not core.is_protected(p, "") then
			if show then
				local def = core.registered_nodes[tree.log]
				if def.sounds and def.sounds.dug then core.sound_play(def.sounds.dug, { pos = p, max_hear_distance = 16 }, true) end
				core.add_particlespawner({ amount = 16, time = 0.1, minpos = vector.offset(p, -0.4, -0.4, -0.4), maxpos = vector.offset(p, 0.4, 0.4, 0.4),
					minvel = vector.new(-1, 0, -1), maxvel = vector.new(1, 2, 1), minacc = vector.new(0, -9, 0), maxacc = vector.new(0, -9, 0),
					minexptime = 0.3, maxexptime = 0.8, minsize = 0.7, maxsize = 1.4, node = node, collisiondetection = true })
			end
			core.remove_node(p)
			core.check_for_falling(p) -- vines and other things that hung on this log let go, as when a player digs it
			store(e, ItemStack(tree.log), tree.at)
			redalert.cart_set_charge(e, e._redalert_charge - (log_cost(e, tree.log) or 1))
			return true
		end
	end
	return false
end

local function finish(e, tree)
	harvest_leaves(e, tree, tree.lo, tree.hi, tree.at)
	replant(e, tree.species, tree.spots) -- after the leaves, so a sapling from this tree can go straight back in
end

-- pushed or punched away in the middle of a tree: the rest falls at once, so no half trees stay behind
local function interrupt(e)
	local job = e._redalert_job
	e._redalert_job = nil
	if job and job.tree then
		while break_log(e, job.tree) do end
		finish(e, job.tree)
	end
end

local function drive_on(e, job)
	e._redalert_job = nil
	local rail = vector.round(e.object:get_pos())
	local d = job.dir
	local function track(dir) for dy = -1, 1 do if is_rail(vector.offset(rail, dir.x, dy, dir.z)) then return true end end return false end
	if not track(d) then -- a corner: take the side that has track
		for _, s in ipairs(sides) do if not vector.equals(s, vector.multiply(job.dir, -1)) and track(s) then d = s end end
	end
	mcl_minecarts:set_velocity(e, d, 3)
end

-- dropped items within PICK blocks to either side (sticks from decaying leaves, anything else lying there); what does not fit stays.
-- Shared by every red cart that sweeps (Forester, Chest Cart).
local PICK = 2
function redalert.cart_sweep(e, pos)
	local inv, took
	for obj in core.objects_inside_radius(pos, PICK * 2) do
		local item = obj:get_luaentity()
		if item and item.name == "__builtin:item" and not item._removed and item.itemstring and item.itemstring ~= "" then
			local p = obj:get_pos()
			if math.abs(p.x - pos.x) <= PICK and math.abs(p.z - pos.z) <= PICK and p.y - pos.y > -1 and p.y - pos.y < 2.5 then
				local stack = ItemStack(item.itemstring)
				inv = inv or cargo(e)
				local left = inv:add_item("main", stack)
				if left:get_count() < stack:get_count() then
					took = true
					if left:is_empty() then item.itemstring = ""; item._removed = true; obj:remove()
					else item.itemstring = left:to_string() end
				end
			end
		end
	end
	if took then mcl_entity_invs.save_inv(e) end
end

-- returns true while the cart is busy (the motor stays off then)
local function chop(e, dtime)
	local pos = e.object:get_pos()
	local rail = vector.round(pos)
	local job = e._redalert_job
	if job then
		if e._punched or vector.length(e.object:get_velocity()) > 0.1 then interrupt(e); return false end -- pushed away
		if not job.tree then
			local tree = next_tree(e, rail)
			if not tree then drive_on(e, job); return true end
			job.tree, job.time = begin(tree), log_time(e, tree.log) or 1
		end
		job.time = job.time - dtime
		local per = log_time(e, job.tree.log)
		if job.time <= 0 and per then -- without its axe the cart waits
			job.time = per
			if not break_log(e, job.tree, true) or job.tree.next > #job.tree.logs then finish(e, job.tree); job.tree = nil end
		end
		return true
	end
	if e._redalert_charge <= 0 or not e._redalert_found then return false end
	local cell = hash(rail)
	if cell == e._redalert_cell then return false end
	local v = e.object:get_velocity()
	if math.sqrt(v.x * v.x + v.z * v.z) <= 0.3 then return false end
	e._redalert_cell = cell
	local name = core.get_node(rail).name
	if core.get_item_group(name, "rail") == 0 or name == "redalert:station_rail" then return false end
	local tree = next_tree(e, rail)
	if not tree or not log_time(e, tree.log) then return false end
	local dir = math.abs(v.x) >= math.abs(v.z) and vector.new(v.x > 0 and 1 or -1, 0, 0) or vector.new(0, 0, v.z > 0 and 1 or -1)
	e._velocity = vector.zero(); e._old_pos = nil; e._punched = false
	e.object:set_velocity(vector.zero()); e.object:set_acceleration(vector.zero())
	e.object:set_pos(vector.new(rail.x, pos.y, rail.z))
	e._redalert_job = { dir = dir }
	return true
end

local function work(e, dtime)
	e._redalert_look = (e._redalert_look or 0) + dtime
	if e._redalert_look >= 0.2 then
		e._redalert_look = 0
		if e._redalert_charge > 0 and (e._redalert_job or vector.length(e.object:get_velocity()) > 0.3) then redalert.cart_sweep(e, e.object:get_pos()) end
	end
	return chop(e, dtime)
end

local load_side, load_top = "redalert_cart_forester_side.png", "redalert_cart_forester_top.png"
local cart = {
	id = "forester",
	description = S("Forester Cart"),
	tt_help = S("Red cart that chops trees beside the track and replants them"),
	longdesc = S("A red cart that works as a forester. While it has charge and rolls, it stops at a tree standing directly beside the track, chops it down log by log, stores the logs and what the leaves drop, plants a new sapling from its storage and drives on. While charged and working it also picks up anything lying within 2 blocks of the track. It leaves wood you built alone: only trees with natural leaves are chopped. It needs a cart battery in its battery slot and an axe in its axe slot (it comes with a wooden one; swap in a better axe to chop faster). It chops at a quarter of the speed a player would have with that axe. Power is the time it works: a log costs as many power as the seconds the cart needs to chop it, so a better axe is cheaper to run. Driving with its motor 1 power per 5 blocks. It chops nothing until it has stopped at a powered Station Rail once. It skips a tree it cannot store, or cannot pay for and still keep enough charge to get back to a station (1 power per 5 blocks driven since the last one). Hoppers leave it up to 16 saplings. A powered Station Rail charges the battery and holds the cart until it is full and the Power Hoppers beside it are done. Without charge it is an ordinary cart you can punch along. Sneak and punch to pick it up."),
	mesh_of = "mcl_minecarts:tnt_minecart", -- the model that carries a block
	textures = { load_top, load_top, load_side, load_side, load_side, load_side },
	slots = 27,
	recipe = { "mcl_minecarts:minecart", "mcl_chests:chest", "mcl_redstone:redstone", "mcl_tools:axe_wood" },
	tools = { { list = "axe", group = "axe", label = S("Axe"), start = "mcl_tools:axe_wood" } },
	work = work,
	interrupt = interrupt,
	keep = { group = "sapling", count = 16 }, -- hoppers leave these in the cart
}
redalert.register_cart(cart)

redalert.register_bot(cart, {
	id = "forester_bot", item = "redalert:forester_bot",
	description = S("Forester Bot"),
	tt_help = S("Rides the rails, chops trees beside the track and replants them"),
	longdesc = S("It does the same job as the Forester Cart, by the same rules, but as a hovering robot that turns to what it works on. Built at the Bot Station. Place it on a rail; it needs a cart battery and an axe in its window (it comes without). Sneak and punch to pick it up."),
	image = "redalert_forester_bot_item.png",
	look_at = function(e) local job = e._redalert_job; return job and job.tree and job.tree.at end,
	swings = true,
})
