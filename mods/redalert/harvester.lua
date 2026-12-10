-- Harvest Cart: a charged, rolling cart stops at a rail cell when there is work directly left or right of the track
-- and does it one task at a time, with a pause after every task that depends on its hoe (wood 10 s ... netherite 1 s):
--   harvest a full-grown crop (wheat, carrots, potatoes, beetroot) and replant that spot from the cart's own seeds if it has them,
--   cut sugar cane and cactus from the second block up (nothing is replanted), break a melon or pumpkin that grows beside its stem,
--   till dirt, grass and path into farmland (only when the Tilling switch is on, and only where water is close enough to keep it wet).
-- It never plants on land it did not just harvest. Power is the time it works: every task costs as many power as the seconds of its pause. Without a hoe or battery it does nothing.
local S = core.get_translator("redalert")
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
	return ripe
end

local FRUIT = { ["mcl_farming:melon"] = "mcl_farming:melontige_linked", ["mcl_farming:pumpkin"] = "mcl_farming:pumpkintige_linked" }
local STACKED = { ["mcl_core:reeds"] = true, ["mcl_core:cactus"] = true } -- cut from the second block up
local TILLABLE = { ["mcl_core:dirt"] = true, ["mcl_core:dirt_with_grass"] = true, ["mcl_core:grass_path"] = true, ["mcl_lush_caves:rooted_dirt"] = true }

local function delay_of(hoe) return DELAYS[hoe:get_name():match("hoe_(.+)$") or ""] or 10 end -- also the power a task costs (1 per second)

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
				local kind = (ripe_crops()[name] and "crop") or (FRUIT[name] and "fruit") or (STACKED[name] and "stack")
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

-- returns true while the cart is busy (the motor stays off then)
local function work(e, dtime)
	local pos = e.object:get_pos()
	local rail = vector.round(pos)
	local job = e._redalert_job
	if job then
		if e._punched or vector.length(e.object:get_velocity()) > 0.1 then e._redalert_job = nil; return false end -- pushed away
		job.wait = (job.wait or 0) - dtime
		if job.wait > 0 then return true end
		local hoe = redalert.cart_tool(e, "hoe")
		if not hoe then return true end -- without its hoe the cart waits
		job.tasks = job.tasks or build(e, rail, job.dir, hoe)
		while job.tasks[1] do
			local t = table.remove(job.tasks, 1)
			if perform(e, t, hoe) then job.at = t.pos; job.wait = delay_of(hoe); return true end
		end
		drive_on(e, job)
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
	local hoe = redalert.cart_tool(e, "hoe")
	if not hoe then return false end
	local dir = math.abs(v.x) >= math.abs(v.z) and vector.new(v.x > 0 and 1 or -1, 0, 0) or vector.new(0, 0, v.z > 0 and 1 or -1)
	local tasks = build(e, rail, dir, hoe)
	if #tasks == 0 then return false end
	e._velocity = vector.zero(); e._old_pos = nil; e._punched = false
	e.object:set_velocity(vector.zero()); e.object:set_acceleration(vector.zero())
	e.object:set_pos(vector.new(rail.x, pos.y, rail.z))
	e._redalert_job = { dir = dir, tasks = tasks, wait = 0 }
	return true
end

local load_side, load_top = "redalert_cart_harvest_side.png", "redalert_cart_harvest_top.png"
local cart = {
	id = "harvest",
	description = S("Harvest Cart"),
	tt_help = S("Red cart that harvests and replants crops beside the track, and can till"),
	longdesc = S("A red cart that works as a farmer. While it has charge and rolls, it stops where there is work directly to the left or right of the track and does it one task at a time: it harvests full-grown wheat, carrots, potatoes and beetroot and replants the same spot from its own seeds, cuts sugar cane and cactus from the second block up (they regrow by themselves), and breaks melons and pumpkins that grow beside their stem. With the Tilling switch on it also turns dirt, grass and path into farmland, but only where water is close enough to keep it wet. It never plants on land it did not just harvest. It does no work until it has stopped at a powered Station Rail once. The hoe in its hoe slot sets how long it pauses after each task: wood 10 s, stone 7, copper 5, iron 4, gold 3, diamond 2, netherite 1. Power is the time it works: each task costs as many power as the seconds of its pause, driving with its motor 1 power per 5 blocks. It needs a cart battery and a hoe; it comes with a wooden hoe. Without charge it is an ordinary cart you can punch along. Sneak and punch to pick it up."),
	mesh_of = "mcl_minecarts:tnt_minecart",
	textures = { load_top, load_top, load_side, load_side, load_side, load_side },
	slots = 27,
	recipe = { "mcl_minecarts:minecart", "mcl_chests:chest", "mcl_redstone:redstone", "mcl_farming:hoe_wood" },
	tools = { { list = "hoe", group = "hoe", label = S("Hoe"), start = "mcl_farming:hoe_wood" } },
	checks = { { key = "till", label = S("Tilling") } },
	work = work,
}
redalert.register_cart(cart)

redalert.register_bot(cart, {
	id = "farmer_bot", item = "redalert:farmer_bot",
	description = S("Farmer Bot"),
	tt_help = S("Rides the rails and harvests and replants crops beside the track"),
	longdesc = S("It does the same job as the Harvest Cart, by the same rules, but as a hovering robot that turns to what it works on. Built at the Bot Station. Place it on a rail; it needs a cart battery and a hoe in its window (it comes without). Sneak and punch to pick it up."),
	image = "redalert_farmer_bot_item.png",
	look_at = function(e) local job = e._redalert_job; return job and job.at end,
	swings = true,
})
