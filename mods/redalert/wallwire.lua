-- Power wire on walls and ceilings: the same item, clicked onto the side or underside of a solid block, lies flat on that face and
-- connects in all six directions. One node name per face (the engine cannot turn a connected nodebox).
local S = core.get_translator("redalert")
local T, W = 1 / 64, 1 / 16
local faces = { -- the direction of the block the wire hangs on
	xp = vector.new(1, 0, 0), xn = vector.new(-1, 0, 0), zp = vector.new(0, 0, 1), zn = vector.new(0, 0, -1), up = vector.new(0, 1, 0),
}
local sidenames = { { "connect_right", "x", 1 }, { "connect_left", "x", -1 }, { "connect_top", "y", 1 }, { "connect_bottom", "y", -1 }, { "connect_back", "z", 1 }, { "connect_front", "z", -1 } }
local axis = { x = 1, y = 2, z = 3 }

-- a box lying on the face `dir`: `half` wide around the middle, optionally reaching along axis `a` to the side `s`
local function on_face(dir, half, a, s)
	local lo, hi = { -half, -half, -half }, { half, half, half }
	for name, i in pairs(axis) do
		if dir[name] > 0 then lo[i], hi[i] = 0.5 - T, 0.5 elseif dir[name] < 0 then lo[i], hi[i] = -0.5, -0.5 + T end
	end
	if a then
		local i = axis[a]
		if dir[a] ~= 0 then -- the arm that leaves the wall: a thin cable from the face across the node
			lo[i], hi[i] = -0.5, 0.5
			for _, j in pairs(axis) do if j ~= i then lo[j], hi[j] = -W, W end end
		elseif s > 0 then hi[i] = 0.5 else lo[i] = -0.5 end
	end
	return { lo[1], lo[2], lo[3], hi[1], hi[2], hi[3] }
end

local hang = {} -- node name -> support direction
redalert.wall_wires = hang
local names = {}
for id, dir in pairs(faces) do
	local name = "redalert:wire_face_" .. id
	local box = { type = "connected", fixed = { on_face(dir, 2 / 16) } }
	for _, c in ipairs(sidenames) do
		if not (dir[c[2]] == c[3]) then box[c[1]] = { on_face(dir, W, c[2], c[3]) } end
	end
	local sel = on_face(dir, 0.5)
	for _, i in pairs(axis) do if math.abs(sel[i + 3] - sel[i]) <= T then if sel[i] > 0 then sel[i] = 0.5 - W else sel[i + 3] = -0.5 + W end end end
	core.register_node(name, {
		description = S("Power Wire"),
		_doc_items_create_entry = false,
		drawtype = "nodebox",
		node_box = box,
		connects_to = {}, -- filled when all mods are loaded
		selection_box = { type = "fixed", fixed = sel },
		tiles = { "[fill:16x16:#ffffff" },
		paramtype = "light",
		paramtype2 = "color",
		palette = "redalert_wire_palette.png",
		sunlight_propagates = true,
		walkable = false,
		drop = "redalert:wire",
		sounds = mcl_sounds.node_sound_defaults(),
		is_ground_content = false,
		groups = { redalert_wire = 1, dig_immediate = 3, dig_by_water = 1, destroy_by_lava_flow = 1, dig_by_piston = 1, unsticky = 1, not_in_creative_inventory = 1 },
		_redalert = "wire",
		_redalert_face = true,
		on_construct = function(pos) redalert_update_wires_around(pos) end,
		after_destruct = function(pos) redalert_update_wires_around(pos) end,
	})
	hang[name] = dir
	names[#names + 1] = name
end

core.register_on_mods_loaded(function()
	local list = {}
	for name, def in pairs(core.registered_nodes) do
		if def._redalert or (def._mcl_redstone and def._mcl_redstone.update and (def.groups.redstone_wire or 0) == 0) then list[#list + 1] = name end
	end
	for _, name in ipairs(names) do core.override_item(name, { connects_to = list }) end
end)

local function holds(name)
	return core.get_item_group(name, "solid") == 1 and core.get_item_group(name, "opaque") == 1
end

local place = core.registered_nodes["redalert:wire"].on_place or core.item_place
core.override_item("redalert:wire", {
	on_place = function(itemstack, placer, pointed_thing)
		if pointed_thing.type == "node" then
			local rc = mcl_util.call_on_rightclick(itemstack, placer, pointed_thing)
			if rc then return rc end
			local dir = vector.subtract(pointed_thing.under, pointed_thing.above) -- towards the clicked block
			local there = core.registered_nodes[core.get_node(pointed_thing.above).name]
			if dir.y >= 0 and holds(core.get_node(pointed_thing.under).name) and there and there.buildable_to then
				for name, d in pairs(hang) do
					if vector.equals(d, dir) then
						local _, pos = core.item_place_node(ItemStack(name), placer, pointed_thing)
						if pos and not core.is_creative_enabled(placer and placer:get_player_name() or "") then itemstack:take_item() end
						return itemstack
					end
				end
			end
		end
		return place(itemstack, placer, pointed_thing)
	end,
})

-- a wire falls off when the block it hangs on is dug
core.register_on_dignode(function(pos)
	for _, d in pairs(faces) do
		local q = vector.subtract(pos, d)
		local support = hang[core.get_node(q).name]
		if support and vector.equals(support, d) then
			core.remove_node(q)
			core.add_item(q, "redalert:wire")
		end
	end
end)
