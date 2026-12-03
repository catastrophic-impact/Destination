-- Forester Cart work: a charged, rolling cart stops where a natural tree stands directly beside the track (any of the four sides),
-- chops for a few seconds, fells the whole tree at once (never leaves half a tree), stores logs and leaf drops, picks up items lying near, replants
-- from its own saplings and drives on. A tree counts as natural when at least MIN_LEAVES leaves that no player placed touch it.
local S = core.get_translator("redalert")
local COST, MIN_LEAVES, MAX_LOGS = 2, 4, 200
local MAX_COST = 180            -- a giant tree never asks for more than this, so a full cart can take it
local PER_LOG, MAX_TIME = 0.25, 8   -- seconds of chopping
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

local function cargo(e) return mcl_entity_invs.load_inv(e, e._inv_size) end

local function room_for(inv, item, count)
	local room, max = 0, ItemStack(item):get_stack_max()
	for _, stack in ipairs(inv:get_list("main")) do
		if stack:is_empty() then room = room + max elseif stack:get_name() == item then room = room + max - stack:get_count() end
	end
	return room >= count
end

local function cost_of(tree) return math.min(MAX_COST, COST * #tree.logs) end

-- the next tree beside the rail cell that the cart can pay for and store
local function next_tree(e, rail)
	for _, d in ipairs(sides) do
		local q = vector.add(rail, d)
		local tree = find_tree(q)
		if tree and e._redalert_charge >= cost_of(tree) and room_for(cargo(e), tree.log, #tree.logs) then tree.at = q; return tree end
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
	end
end

local function fell(e, tree)
	local lo, hi, spots = vector.copy(tree.at), vector.copy(tree.at), {}
	for _, p in ipairs(tree.logs) do
		lo, hi = vector.new(math.min(lo.x, p.x), math.min(lo.y, p.y), math.min(lo.z, p.z)), vector.new(math.max(hi.x, p.x), math.max(hi.y, p.y), math.max(hi.z, p.z))
		if core.get_item_group(core.get_node(vector.offset(p, 0, -1, 0)).name, "soil_sapling") > 1 then spots[#spots + 1] = p end
	end
	for _, p in ipairs(tree.logs) do
		core.remove_node(p)
		store(e, ItemStack(tree.log), tree.at)
	end
	redalert.cart_set_charge(e, e._redalert_charge - cost_of(tree))
	harvest_leaves(e, tree, lo, hi, tree.at)
	replant(e, tree.species, spots) -- after the leaves, so a sapling from this tree can go straight back in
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
		if e._punched or vector.length(e.object:get_velocity()) > 0.1 then e._redalert_job = nil; return false end -- pushed away
		if not job.tree then
			job.tree = next_tree(e, rail)
			if not job.tree then drive_on(e, job); return true end
			job.time = math.min(MAX_TIME, PER_LOG * #job.tree.logs)
			job.sound = 0
		end
		job.time, job.sound = job.time - dtime, job.sound - dtime
		if job.sound <= 0 then
			job.sound = 0.5
			local def = core.registered_nodes[job.tree.log]
			if def.sounds and def.sounds.dug then core.sound_play(def.sounds.dug, { pos = job.tree.at, max_hear_distance = 16 }, true) end
		end
		if job.time <= 0 then
			local tree = find_tree(job.tree.at) -- still there?
			if tree and e._redalert_charge >= cost_of(tree) then tree.at = job.tree.at; fell(e, tree) end
			job.tree = nil
		end
		return true
	end
	if e._redalert_charge <= 0 then return false end
	local cell = hash(rail)
	if cell == e._redalert_cell then return false end
	local v = e.object:get_velocity()
	if math.sqrt(v.x * v.x + v.z * v.z) <= 0.3 then return false end
	e._redalert_cell = cell
	local name = core.get_node(rail).name
	if core.get_item_group(name, "rail") == 0 or name == "redalert:station_rail" then return false end
	local tree = next_tree(e, rail)
	if not tree then return false end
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
redalert.register_cart({
	id = "forester",
	description = S("Forester Cart"),
	tt_help = S("Red cart that chops trees beside the track and replants them"),
	longdesc = S("A red cart that works as a forester. While it has charge and rolls, it stops at a tree standing directly beside the track, chops it, stores the logs and what the leaves drop, plants a new sapling from its storage and drives on. While charged and working it also picks up anything lying within 2 blocks of the track. It leaves wood you built alone: only trees with natural leaves are chopped. Chopping costs 2 power per log (180 at most), driving with its motor 1 power per 5 blocks. It skips a tree it cannot pay for or store. Hoppers leave it up to 16 saplings. A powered Station Rail charges its 200 battery and holds it until it is full and the Power Hoppers beside it are done. Empty, it is an ordinary cart you can punch along. Sneak and punch to pick it up."),
	mesh_of = "mcl_minecarts:tnt_minecart", -- the model that carries a block
	textures = { load_top, load_top, load_side, load_side, load_side, load_side },
	slots = 27,
	recipe = { "mcl_minecarts:minecart", "redalert:battery_0", "mcl_tools:axe_iron", "mcl_chests:chest" },
	work = work,
	keep = { group = "sapling", count = 16 }, -- hoppers leave these in the cart
})
