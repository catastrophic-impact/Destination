-- Beams for the flashlights and the spotlight. The engine has no directed light, so a beam is made of invisible light nodes:
-- a bright one where it lands and dim ones along the way. Each source (a player's flashlight, a spotlight) hands in its cells
-- and a lifetime; what is not renewed goes dark by itself. Under water the same is done with glowing copies of the water source.
local SPOT, PATH = 13, 9
local RANGE, FIRST, EVERY = 24, 3, 4 -- blocks: reach, first dim light, distance between dim lights
local INTERVAL = 0.1

local restore = {} -- light node name -> what was there
local variant = { air = {} } -- base node -> level -> light node name
for _, level in ipairs({ SPOT, PATH }) do
	local name = "redalert:beam_" .. level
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
		for _, level in ipairs({ SPOT, PATH }) do
			local name = "redalert:beam_" .. prefix .. "_" .. level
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

local function stops(name)
	if name == "ignore" then return true end
	local def = core.registered_nodes[name]
	if not def or not def.walkable then return false end
	return not (def.drawtype or ""):find("^glasslike") and (def.groups.glass or 0) == 0
end

-- the cells a beam from `origin` along `dir` (length 1) lights: { { pos, level }, ... }
local function trace(origin, dir)
	local open, last = {}, nil -- cells a light can sit in, in order, with their distance
	for d = 0.5, RANGE, 0.5 do
		local pos = vector.round(vector.add(origin, vector.multiply(dir, d)))
		if not last or not vector.equals(pos, last) then
			last = pos
			local name = core.get_node(pos).name
			if stops(name) then break end
			if variant[restore[name] or name] then open[#open + 1] = { pos = pos, at = d } end
		end
	end
	local spot = open[#open]
	if not spot then return {} end
	local cells, due = { { pos = spot.pos, level = SPOT } }, FIRST
	for _, c in ipairs(open) do
		if c.at >= due and c.at <= spot.at - 2 then
			cells[#cells + 1] = { pos = c.pos, level = PATH }
			due = c.at + EVERY
		end
	end
	return cells
end

local sources = {} -- key -> { cells, till, gone }
local lit = {} -- position hash -> position of our light nodes in the world

local function put_out(pos)
	local was = restore[core.get_node(pos).name]
	if was then core.swap_node(pos, { name = was }) end
end

local function apply()
	local want = {}
	for _, s in pairs(sources) do
		for _, c in ipairs(s.cells) do
			local h = core.hash_node_position(c.pos)
			if not want[h] or c.level > want[h].level then want[h] = c end
		end
	end
	for h, c in pairs(want) do -- light the new places first, so turning does not flicker
		local name = core.get_node(c.pos).name
		local set = variant[restore[name] or name]
		if set then
			if name ~= set[c.level] then core.swap_node(c.pos, { name = set[c.level] }) end
			lit[h] = c.pos
		end
	end
	for h, pos in pairs(lit) do
		if not want[h] then put_out(pos); lit[h] = nil end
	end
end

local beams = { trace = trace }
function beams.set(key, cells, life, gone)
	sources[key] = { cells = cells, till = core.get_us_time() + life * 1e6, gone = gone }
end
function beams.clear(key) sources[key] = nil end
redalert.beams = beams

local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < INTERVAL then return end
	timer = 0
	local now = core.get_us_time()
	for key, s in pairs(sources) do
		if now > s.till then
			sources[key] = nil
			if s.gone then s.gone() end
		end
	end
	if next(sources) or next(lit) then apply() end
end)
core.register_on_shutdown(function()
	for _, pos in pairs(lit) do put_out(pos) end
end)
-- a crash or an unloaded area leaves light nodes behind: removed when their map block loads again
local names = {}
for name in pairs(restore) do names[#names + 1] = name end
core.register_lbm({
	name = "redalert:stray_beam", nodenames = names, run_at_every_load = true,
	action = function(pos) if not lit[core.hash_node_position(pos)] then put_out(pos) end end,
})
