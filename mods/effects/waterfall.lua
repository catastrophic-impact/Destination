-- Waterfall spray: where a falling column of flowing water ends in water, spray rises from the landing point, stronger for a taller fall.
-- Only water near players is scanned (every SCAN_EVERY seconds); nothing about the water itself changes.
effects.waterfall = { points = 0, last_height = 0 }
effects.register({ id = "waterfall", label = core.get_translator("effects")("Waterfall spray"),
	tooltip = core.get_translator("effects")("Falling water makes spray where it lands in water, stronger for a taller fall.") })

local SCAN_EVERY = 1.0
local RANGE_XZ, RANGE_Y = 24, 14
local MAX_POINTS = 24 -- spray points handled per scan (nearest first), keeps the cost bounded
local MIN_HEIGHT = 2 -- falls shorter than this are just flowing water
local FLOW_DOWN = 8 -- param2 bit that marks flowing liquid as falling
local MIST = "default_stone.png^[colorize:#e8f6ff:255"

local function water_kind(node)
	local def = core.registered_nodes[node.name]
	if not def or core.get_item_group(node.name, "water") == 0 then return nil end
	if def.liquidtype == "flowing" then return (node.param2 % 16 >= FLOW_DOWN) and "falling" or "flow" end
	return "still"
end

local function spray(pos, height)
	local h = math.min(height, 12)
	core.add_particlespawner({
		amount = math.floor(6 + h * 3), time = SCAN_EVERY * 1.05,
		minpos = vector.offset(pos, -0.4, 0, -0.4), maxpos = vector.offset(pos, 0.4, 0.2, 0.4),
		minvel = { x = -0.5 - h * 0.05, y = 0.6, z = -0.5 - h * 0.05 }, maxvel = { x = 0.5 + h * 0.05, y = 1.2 + h * 0.18, z = 0.5 + h * 0.05 },
		acc = { x = 0, y = -4, z = 0 }, minexptime = 0.5, maxexptime = 1.1, minsize = 0.8, maxsize = 1.8,
		texture = MIST, glow = 3,
	})
end

-- Only FLOWING water can be a falling column: look for those node names only (an ocean is millions of source nodes that would all be listed and tested)
local flowing
local function flowing_names()
	if flowing then return flowing end
	flowing = {}
	for name, def in pairs(core.registered_nodes) do
		if def.liquidtype == "flowing" and core.get_item_group(name, "water") > 0 then flowing[#flowing + 1] = name end
	end
	return flowing
end

local acc = 0
core.register_globalstep(function(dt)
	if not effects.enabled("waterfall") then effects.waterfall.points = 0; return end
	acc = acc + dt
	if acc < SCAN_EVERY then return end
	acc = 0
	local found = {}
	for _, player in ipairs(core.get_connected_players()) do
		local pp = player:get_pos()
		local nodes = core.find_nodes_in_area(vector.offset(pp, -RANGE_XZ, -RANGE_Y, -RANGE_XZ), vector.offset(pp, RANGE_XZ, RANGE_Y, RANGE_XZ), flowing_names())
		for _, p in ipairs(nodes) do
			local n = core.get_node(p)
			if water_kind(n) == "falling" then
				-- the bottom of a falling column: the node below is not falling water, and it is water (still or flowing)
				local below = water_kind(core.get_node(vector.offset(p, 0, -1, 0)))
				if below == "still" or below == "flow" then
					local height = 1
					while height < 40 and water_kind(core.get_node(vector.offset(p, 0, height, 0))) == "falling" do height = height + 1 end
					if height >= MIN_HEIGHT then
						found[#found + 1] = { pos = p, height = height, d = vector.distance(p, pp) }
					end
				end
			end
		end
	end
	table.sort(found, function(a, b) return a.d < b.d end)
	local seen, shown = {}, 0
	effects.waterfall.points = 0
	for _, f in ipairs(found) do -- two players near one fall list it twice: count each landing once, then apply the cap
		local key = core.hash_node_position(f.pos)
		if not seen[key] then
			seen[key] = true
			shown = shown + 1
			effects.waterfall.points = shown
			effects.waterfall.last_height = f.height
			-- spray at the water surface where the column lands (the bottom node of the column sits just above it)
			spray(vector.new(f.pos.x, f.pos.y - 0.4, f.pos.z), f.height)
			if shown >= MAX_POINTS then break end
		end
	end
end)
