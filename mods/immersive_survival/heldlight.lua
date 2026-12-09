-- Held light: whatever gives light as a block (and the lava bucket) lights the world while it is in the hand or off-hand. The engine has no
-- moving lights, so an invisible light node follows the player's head. Torches and other open flames go out under water; the rest keeps
-- shining there through a copy of the water source that glows (same liquid, so swimming, drowning and flow stay as they are).
local INTERVAL = 0.1

local restore = {} -- light node name -> what was there
local variant = { air = {} } -- base node -> level -> light node name

for level = 1, 14 do
	local name = "immersive_survival:light_" .. level
	core.register_node(name, {
		drawtype = "airlike", paramtype = "light", sunlight_propagates = true, light_source = level,
		walkable = false, pointable = false, diggable = false, buildable_to = true, floodable = true, drop = "",
		groups = { not_in_creative_inventory = 1 },
	})
	variant.air[level], restore[name] = name, "air"
end

for prefix, source in pairs({ water = "mcl_core:water_source", river = "mclx_core:river_water_source" }) do
	local def = core.registered_nodes[source]
	if def then
		variant[source] = {}
		for level = 1, 14 do
			local name = "immersive_survival:" .. prefix .. "_light_" .. level
			local copy = table.copy(def)
			copy.name, copy.type, copy.mod_origin = nil, nil, nil
			copy.light_source = level
			copy.groups.not_in_creative_inventory = 1
			copy._doc_items_create_entry = false
			core.register_node(name, copy)
			variant[source][level], restore[name] = name, source
		end
	end
end
immersive_survival.held_light_nodes = restore

local function level_of(item)
	if item == "mcl_buckets:bucket_lava" then return 14 end
	local def = core.registered_items[item]
	return math.min(14, def and def.light_source or 0)
end
local function open_flame(item)
	return item:find("torch") ~= nil or item:find("campfire") ~= nil
end

local function is_water(pos)
	return core.get_item_group(core.get_node(pos).name, "water") ~= 0
end

-- where the light goes: the head, else above it or at the feet (a head inside a slab or a flowing stream)
local function spot(player)
	local p = player:get_pos()
	local eye = player:get_properties().eye_height or 1.5
	local head = vector.round(vector.offset(p, 0, eye, 0))
	local wet = is_water(head)
	local level = 0
	for _, stack in ipairs({ player:get_wielded_item(), player:get_inventory():get_stack("offhand", 1) }) do
		local item = stack:get_name()
		if not (wet and open_flame(item)) then level = math.max(level, level_of(item)) end
	end
	if level == 0 or player:get_hp() <= 0 then return end
	for _, pos in ipairs({ head, vector.offset(head, 0, 1, 0), vector.round(vector.offset(p, 0, 0.5, 0)) }) do
		local node = core.get_node(pos)
		local base = restore[node.name] or node.name
		if variant[base] then return pos, variant[base][level], level end
	end
end

local lit = {} -- position hash -> position of the light nodes in the world
local function put_out(pos)
	local was = restore[core.get_node(pos).name]
	if was then core.swap_node(pos, { name = was }) end
end

local function update()
	local want = {}
	for _, player in ipairs(core.get_connected_players()) do
		local pos, name, level = spot(player)
		if pos then
			local key = core.hash_node_position(pos)
			if not want[key] or level > want[key].level then want[key] = { pos = pos, name = name, level = level } end
		end
	end
	for key, w in pairs(want) do -- light the new spot first, so walking does not flicker
		if core.get_node(w.pos).name ~= w.name then core.swap_node(w.pos, { name = w.name }) end
		lit[key] = w.pos
	end
	for key, pos in pairs(lit) do
		if not want[key] then
			put_out(pos)
			lit[key] = nil
		end
	end
end

local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < INTERVAL then return end
	timer = 0
	update()
end)
core.register_on_shutdown(function()
	for _, pos in pairs(lit) do put_out(pos) end
end)
-- a crash leaves a light node behind: removed when its map block loads again
local names = {}
for name in pairs(restore) do names[#names + 1] = name end
core.register_lbm({
	name = "immersive_survival:stray_light", nodenames = names, run_at_every_load = true,
	action = function(pos) if not lit[core.hash_node_position(pos)] then put_out(pos) end end,
})
