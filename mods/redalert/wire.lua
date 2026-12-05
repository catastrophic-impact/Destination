-- Red Alert power wire: carries power only (redstone stays the signal wire). A ground-style wire like redstone: connects to the four sides, climbs
-- up/down one step. The shape code is a copy of mcl_redstone/wire.lua (names, own flags table, no signal logic); the network code in init.lua
-- does the power flow. Colour = palette in param2: 0 dead (dim orange), 1 alive (bright orange); init.lua paints it once a second.
-- Reads mcl_redstone._solid_opaque_tab (which nodes block a climbing wire).
local S = core.get_translator("redalert")
local opaque_tab = mcl_redstone._solid_opaque_tab
local wireflag_tab = {}
redalert_wire_flags = wireflag_tab

local nodebox_wire = {
	{-1/16, -.5, -8/16, 1/16, -.5+1/64, -1/16}, -- z negative
	{-8/16, -.5, -1/16, -1/16, -.5+1/64, 1/16}, -- x negative
	{-1/16, -.5, 1/16, 1/16, -.5+1/64, 8/16}, -- z positive
	{1/16, -.5, -1/16, 8/16, -.5+1/64, 1/16}, -- x positive
}
local connected_nodebox_wire = {
	{name = "connect_front", nodebox = {-1/16, -.5+1/16, -.5, 1/16, .4999+1/64, -.5+1/16}},
	{name = "connect_left", nodebox = {-.5, -.5+1/16, -1/16, -.5+1/16, .4999+1/64, 1/16}},
	{name = "connect_back", nodebox = {-1/16, -.5+1/16, .5-1/16, 1/16, .4999+1/64, .5}},
	{name = "connect_right", nodebox = {.5-1/16, -.5+1/16, -1/16, .5, .4999+1/64, 1/16}},
}
local box_center = {-1/16, -.5, -1/16, 1/16, -.5+1/64, 1/16}
local box_bump = { -2/16, -8/16, -2/16, 2/16, -.5+1/64, 2/16 }
local selectionbox = { type = "fixed", fixed = {-.5, -.5, -.5, .5, -.5+1/16, .5} }
local dot_tile = "redalert_wire_dot.png"
local line_tile = "redalert_wire_line.png"
local cross_tile = dot_tile .. "^" .. line_tile .. "^(" .. line_tile .. "^[transformR90)"

local function make_long(f)
	local conv = { [0x1] = 0x5, [0x4] = 0x5, [0x2] = 0xa, [0x8] = 0xa }
	for k, v in pairs(conv) do if bit.band(f, 0xf) == k then return bit.bor(f, v) end end
	return f
end
local function make_legal(f)
	f = make_long(f)
	local y0 = bit.band(f, 0xf)
	local y1 = bit.band(y0, bit.rshift(f, 4))
	return bit.bor(bit.lshift(y1, 4), y0)
end
local function flags_to_name(f) return f == 0 and "redalert:wire" or "redalert:wire_" .. bit.tohex(f, 2) end

local update_tab = {
	{ wire = vector.new(0, -1, -1), mask = 0x1 }, { wire = vector.new(-1, -1, 0), mask = 0x2 },
	{ wire = vector.new(0, -1, 1), mask = 0x4 }, { wire = vector.new(1, -1, 0), mask = 0x8 },
	{ wire = vector.new(0, 0, -1), mask = 0x1 }, { wire = vector.new(-1, 0, 0), mask = 0x2 },
	{ wire = vector.new(0, 0, 1), mask = 0x4 }, { wire = vector.new(1, 0, 0), mask = 0x8 },
	{ wire = vector.new(0, 1, -1), mask = 0x11 }, { wire = vector.new(-1, 1, 0), mask = 0x22 },
	{ wire = vector.new(0, 1, 1), mask = 0x44 }, { wire = vector.new(1, 1, 0), mask = 0x88 },
}
local fourdir_tab = {
	{ dir = vector.new(0, 0, -1), mask = 0x1 }, { dir = vector.new(-1, 0, 0), mask = 0x2 },
	{ dir = vector.new(0, 0, 1), mask = 0x4 }, { dir = vector.new(1, 0, 0), mask = 0x8 },
}

-- does this node take power from a wire touching it? (our blocks, and anything redstone-driven; never a redstone wire)
local function plugs_in(def)
	if not def then return false end
	if def._redalert then return true end
	return def._mcl_redstone ~= nil and (def.groups.redstone_wire or 0) == 0
end

function redalert.is_camera(name) return name == "redalert:camera" end
function redalert.is_floor_wire(name) return wireflag_tab[name] ~= nil end
-- may something climb one step from low? Not when a solid block sits right above the lower end.
function redalert.step_clear(low) return not opaque_tab[core.get_node(vector.offset(low, 0, 1, 0)).name] end

local function update_wire(pos)
	local node = core.get_node(pos)
	if not wireflag_tab[node.name] then return end
	local flags = 0
	for _, e in ipairs(update_tab) do
		local w = e.wire
		local obstruct = (w.y < 0 and vector.new(w.x, 0, w.z)) or (w.y > 0 and vector.new(0, 1, 0)) or nil
		if not obstruct or not opaque_tab[core.get_node(vector.add(pos, obstruct)).name] then
			if wireflag_tab[core.get_node(vector.add(pos, w)).name] then flags = bit.bor(flags, e.mask) end
		end
	end
	for _, e in ipairs(fourdir_tab) do
		if plugs_in(core.registered_nodes[core.get_node(vector.add(pos, e.dir)).name]) then flags = bit.bor(flags, e.mask) end
	end
	for _, e in ipairs(fourdir_tab) do -- a camera one step up: the wire climbs to it
		if redalert.is_camera(core.get_node(vector.offset(vector.add(pos, e.dir), 0, 1, 0)).name) and redalert.step_clear(pos) then
			flags = bit.bor(flags, e.mask * 0x11)
		end
	end
	-- a wire hanging on the wall right above: draw the riser up that side
	local above = redalert.wall_wires and redalert.wall_wires[core.get_node(vector.offset(pos, 0, 1, 0)).name]
	if above then
		for _, e in ipairs(fourdir_tab) do if vector.equals(e.dir, above) then flags = bit.bor(flags, e.mask * 0x11) end end
	end
	local name = flags_to_name(make_legal(flags))
	if name ~= node.name then core.swap_node(pos, { name = name, param2 = node.param2 }) end
end

local around = {
	vector.new(0, 0, 0), vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 0, 1), vector.new(0, 0, -1),
	vector.new(1, -1, 0), vector.new(-1, -1, 0), vector.new(0, -1, 1), vector.new(0, -1, -1),
	vector.new(1, 1, 0), vector.new(-1, 1, 0), vector.new(0, 1, 1), vector.new(0, 1, -1),
}
local function update_around(pos)
	for _, d in ipairs(around) do update_wire(vector.add(pos, d)) end
end
redalert_update_wires_around = update_around

local flagsets = {}
for y0 = 0, 15 do for y1 = 0, 15 do
	local f = bit.bor(bit.lshift(y1, 4), y0)
	if f == make_legal(make_long(f)) then flagsets[#flagsets + 1] = f end
end end

for _, f in ipairs(flagsets) do
	local tiles, nodebox
	if f == 0 then
		tiles = { dot_tile, dot_tile, "blank.png", "blank.png", "blank.png", "blank.png" }
		nodebox = { type = "fixed", fixed = { -8/16, -.5, -8/16, 8/16, -.5+1/64, 8/16 } }
	else
		tiles = { cross_tile, cross_tile, line_tile, line_tile, line_tile, line_tile }
		nodebox = { type = "connected", fixed = { box_center } }
		for i = 0, 3 do if bit.band(f, bit.lshift(1, i)) ~= 0 then table.insert(nodebox.fixed, nodebox_wire[i + 1]) end end
		for i = 4, 7 do
			if bit.band(f, bit.lshift(1, i)) ~= 0 then nodebox[connected_nodebox_wire[i - 3].name] = connected_nodebox_wire[i - 3].nodebox end
		end
		if bit.band(f, 0xA) ~= 0 and bit.band(f, 0x5) ~= 0 then table.insert(nodebox.fixed, box_bump) end
	end
	local name = flags_to_name(f)
	core.register_node(name, {
		description = S("Power Wire"),
		_tt_help = f == 0 and S("Carries power (not signals) to machines and powered blocks") or nil,
		_doc_items_create_entry = f == 0,
		_doc_items_longdesc = f == 0 and S("A copper wire that carries power from batteries and generators. It connects to what it touches and climbs up and down one step, like redstone, but it never carries a redstone signal. Clicked onto a wall or ceiling it lies flat on that face and connects in all directions. Orange when its network has power, dim when it has none.") or nil,
		drawtype = "nodebox",
		connects_to = { "group:solid" },
		paramtype = "light",
		paramtype2 = "color",
		palette = "redalert_wire_palette.png",
		use_texture_alpha = "clip",
		sunlight_propagates = true,
		selection_box = selectionbox,
		node_box = nodebox,
		tiles = tiles,
		walkable = false,
		drop = "redalert:wire",
		sounds = mcl_sounds.node_sound_defaults(),
		is_ground_content = false,
		groups = { redalert_wire = 1, dig_immediate = 3, attached_node = 1, dig_by_water = 1, destroy_by_lava_flow = 1, dig_by_piston = 1, unsticky = 1, craftitem = 1, not_in_creative_inventory = f ~= 0 and 1 or 0 },
		_redalert = "wire",
		inventory_image = f == 0 and "redstone_redstone_dust.png^[colorizehsl:28:95:28" or nil,
		wield_image = f == 0 and "redstone_redstone_dust.png^[colorizehsl:28:95:28" or nil,
		on_construct = function(pos) update_around(pos) end,
		after_destruct = function(pos) update_around(pos) end,
	})
	wireflag_tab[name] = f
end

-- other blocks placed or removed next to a wire change its stubs
core.register_on_placenode(function(pos, newnode) if not wireflag_tab[newnode.name] then update_around(pos) end end)
core.register_on_dignode(function(pos, oldnode) if not wireflag_tab[oldnode.name] then update_around(pos) end end)

core.register_craft({
	type = "shapeless",
	output = "redalert:wire 4",
	recipe = { "mcl_copper:copper_ingot", "mcl_redstone:redstone" },
})
