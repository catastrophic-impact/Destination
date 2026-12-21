-- Farming job (a hoe): a charged, rolling bot stops at a rail cell when there is work directly left or right of the track and does it
-- one task at a time, with a pause after every task that depends on the hoe (wood 10 s ... netherite 1 s):
--   harvest a full-grown crop (wheat, carrots, potatoes, beetroot, nether wart) and replant that spot from its own seeds if it has them,
--   pick the berries of a ripe sweet berry bush (the bush stays and goes back to its second stage, as when a player picks them),
--   cut sugar cane and cactus from the second block up (nothing is replanted), break a melon or pumpkin that grows beside its stem,
--   till dirt, grass and path into farmland (only when the Tilling switch is on, and only where water is close enough to keep it wet).
-- It never plants on land it did not just harvest. Power is the time it works: every task costs as many power as the seconds of its pause.
local B = ...
local REACH = 1 -- only the block directly left and right of the track
local DELAYS = { wood = 10, stone = 7, copper = 5, iron = 4, gold = 3, diamond = 2, netherite = 1 }
local hash = core.hash_node_position
local sides = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
local function is_rail(pos) return core.get_item_group(core.get_node(pos).name, "rail") > 0 end

local ripe -- node name of a full-grown crop -> { seed = item, plant = first stage node }
local function ripe_crops()
	if ripe then return ripe end
	ripe = {}
	for _, id in ipairs({ "plant_wheat", "plant_carrot", "plant_potato", "plant_beetroot" }) do
		local list = mcl_farming.plant_lists[id]
		local def = list and core.registered_nodes[list.full_grown]
		local seed = def and def._mcl_baseitem
		local plant = seed and core.registered_items[seed] and core.registered_items[seed]._mcl_places_plant
		if plant then ripe[list.full_grown] = { seed = seed, plant = plant } end
	end
	if core.registered_nodes["mcl_nether:nether_wart"] and core.registered_nodes["mcl_nether:nether_wart_0"] then -- replanted on its soul sand
		ripe["mcl_nether:nether_wart"] = { seed = "mcl_nether:nether_wart_item", plant = "mcl_nether:nether_wart_0" }
	end
	return ripe
end

local BUSH, BUSH_PICKED = "mcl_farming:sweet_berry_bush_3", "mcl_farming:sweet_berry_bush_1"
local FRUIT = { ["mcl_farming:melon"] = "mcl_farming:melontige_linked", ["mcl_farming:pumpkin"] = "mcl_farming:pumpkintige_linked" }
local STACKED = { ["mcl_core:reeds"] = true, ["mcl_core:cactus"] = true } -- cut from the second block up
local TILLABLE = { ["mcl_core:dirt"] = true, ["mcl_core:dirt_with_grass"] = true, ["mcl_core:grass_path"] = true, ["mcl_lush_caves:rooted_dirt"] = true }

local function delay_of(hoe) return DELAYS[hoe:get_name():gsub("_enchanted$", ""):match("hoe_(.+)$") or ""] or 10 end -- also the power a task costs (1 per second)

-- a melon or pumpkin counts only while a stem of its kind is connected to it (decoration blocks stay)
local function has_stem(pos, prefix)
	for _, d in ipairs(sides) do
		if core.get_node(vector.add(pos, d)).name:sub(1, #prefix) == prefix then return true end
	end
	return false
end

-- dirt that stays wet: water within 4 blocks on its level or one above (the rule of Mineclonia's own farmland)
local function wet_enough(pos)
	return #core.find_nodes_in_area(vector.offset(pos, -4, 0, -4), vector.offset(pos, 4, 1, 4), { "group:water" }) > 0
end

-- what a task would do right now: nil when nothing (any more) or it cannot be done; for harvests the drops
local function check(e, t, hoe)
	local node = core.get_node(t.pos)
	if core.is_protected(t.pos, "") then return nil end
	if t.kind == "till" then
		if TILLABLE[node.name] and core.get_node(vector.offset(t.pos, 0, 1, 0)).name == "air" and wet_enough(t.pos) then return {} end
		return nil
	end
	if t.kind == "berry" then
		if node.name ~= BUSH or not core.registered_nodes[BUSH_PICKED] then return nil end
		local inv = mcl_entity_invs.load_inv(e, e._inv_size)
		if not inv:room_for_item("main", ItemStack("mcl_farming:sweet_berry 3")) then return nil end
		return { "mcl_farming:sweet_berry 3" }
	end
	local ok = (t.kind == "crop" and ripe_crops()[node.name])
		or (t.kind == "fruit" and FRUIT[node.name] and has_stem(t.pos, FRUIT[node.name]))
		or (t.kind == "stack" and STACKED[node.name] and core.get_node(vector.offset(t.pos, 0, -1, 0)).name == node.name)
	if not ok then return nil end
	local inv = mcl_entity_invs.load_inv(e, e._inv_size)
	local drops = core.get_node_drops(node.name, hoe:get_name())
	for _, item in ipairs(drops) do if not inv:room_for_item("main", ItemStack(item)) then return nil end end
	return drops
end

-- the work in the two cells beside the rail (what the cart could do now), cane and cactus from the top down
local function build(e, rail, dir, hoe)
	local tasks = {}
	local lateral = { vector.new(dir.z, 0, dir.x), vector.new(-dir.z, 0, -dir.x) }
	local till = e._redalert_opts and e._redalert_opts.till
	for _, s in ipairs(lateral) do
		for d = 1, REACH do
			local base = vector.add(rail, vector.multiply(s, d))
			local list = {}
			for dy = 3, 0, -1 do
				local pos = vector.offset(base, 0, dy, 0)
				local name = core.get_node(pos).name
				local kind = (name == BUSH and "berry") or (ripe_crops()[name] and "crop") or (FRUIT[name] and "fruit") or (STACKED[name] and "stack")
				if kind then list[#list + 1] = { kind = kind, pos = pos } end
			end
			if till then list[#list + 1] = { kind = "till", pos = vector.offset(base, 0, -1, 0) } end
			for _, t in ipairs(list) do if check(e, t, hoe) then tasks[#tasks + 1] = t end end
		end
	end
	return tasks
end

local function sound(pos, node)
	local def = core.registered_nodes[node.name]
	if def and def.sounds and def.sounds.dug then core.sound_play(def.sounds.dug, { pos = pos, max_hear_distance = 16 }, true) end
end

local function take_seed(inv, item)
	return not inv:remove_item("main", ItemStack(item)):is_empty()
end

-- does the task; true when it did something (and the cart now waits)
local function perform(e, t, hoe)
	local drops = check(e, t, hoe)
	if not drops or e._redalert_charge < delay_of(hoe) then return false end
	local node = core.get_node(t.pos)
	sound(t.pos, node)
	if t.kind == "till" then
		core.set_node(t.pos, { name = "mcl_farming:soil" })
	elseif t.kind == "berry" then
		local inv = mcl_entity_invs.load_inv(e, e._inv_size)
		inv:add_item("main", ItemStack("mcl_farming:sweet_berry " .. math.random(2, 3)))
		core.swap_node(t.pos, { name = BUSH_PICKED, param2 = node.param2 })
		mcl_entity_invs.save_inv(e)
	else
		local inv = mcl_entity_invs.load_inv(e, e._inv_size)
		core.remove_node(t.pos)
		for _, item in ipairs(drops) do inv:add_item("main", ItemStack(item)) end
		local crop = t.kind == "crop" and ripe_crops()[node.name]
		if crop and core.get_node(t.pos).name == "air" and take_seed(inv, crop.seed) then -- the same spot, from the cart's own seeds
			core.set_node(t.pos, { name = crop.plant, param2 = core.registered_nodes[crop.plant].place_param2 or 0 })
		end
		mcl_entity_invs.save_inv(e)
	end
	redalert.cart_set_charge(e, e._redalert_charge - delay_of(hoe))
	return true
end

-- returns true while the cart is busy (the motor stays off then)
local function work(e, dtime)
	local pos = e.object:get_pos()
	local rail = vector.round(pos)
	local job = e._redalert_job
	if job and not job.tasks and not job.arriving then e._redalert_job = nil; job = nil end -- a job restored from a save has no task list: look again
	if job then
		job.wait = (job.wait or 0) - dtime
		if job.arriving then -- rolling to the middle of the cell
			if B.arrived(e, job.cell, job.dir) then B.stop_at(e, job.cell); job.arriving = nil; job.wait = 0
			elseif job.wait < -3 then e._redalert_job = nil; return false end
			return true
		end
		if e._punched or vector.length(e.object:get_velocity()) > 0.1 then e._redalert_job = nil; return false end -- pushed away
		if job.wait > 0 then return true end
		local hoe = redalert.cart_tool(e, "tool")
		if not hoe then return true end -- without its hoe the cart waits
		local t = job.tasks[1]
		while t and not check(e, t, hoe) do table.remove(job.tasks, 1); t = job.tasks[1] end -- gone meanwhile
		if t then
			if not (job.at and vector.equals(job.at, t.pos)) then job.at, job.wait = t.pos, B.TURN; return true end -- first it turns to it
			table.remove(job.tasks, 1)
			if perform(e, t, hoe) then job.wait = delay_of(hoe) end
			return true
		end
		if job.at then job.at, job.wait = nil, B.TURN; return true end -- all done: it turns forward again
		e._redalert_job = nil
		redalert.cart_drive_on(e, job.dir)
		return true
	end
	if e._redalert_charge <= 0 or not e._redalert_found then return false end
	local cell = hash(rail)
	if cell == e._redalert_cell then return false end
	local v = e.object:get_velocity()
	if math.sqrt(v.x * v.x + v.z * v.z) <= 0.3 then return false end
	e._redalert_cell = cell
	local name = core.get_node(rail).name
	if core.get_item_group(name, "rail") == 0 or redalert.is_stop(name) then return false end
	if B.cell_busy(e, rail) then return false end -- another bot works here: this one rolls on
	local hoe = redalert.cart_tool(e, "tool")
	if not hoe then return false end
	local dir = math.abs(v.x) >= math.abs(v.z) and vector.new(v.x > 0 and 1 or -1, 0, 0) or vector.new(0, 0, v.z > 0 and 1 or -1)
	local tasks = build(e, rail, dir, hoe)
	if #tasks == 0 then return false end
	e._redalert_job = { dir = dir, tasks = tasks, wait = 0, cell = rail, arriving = true }
	B.roll(e, dir)
	return true
end

B.add_job({
	id = "farming",
	name = B.S("Farming"),
	accepts = function(item) return core.get_item_group(item, "hoe") > 0 end,
	work = work,
	look_at = function(e) local job = e._redalert_job; return job and job.at end,
	swings = true,
	check = { key = "till", label = B.S("Tilling") },
})
