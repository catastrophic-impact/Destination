-- Power Frame: an opaque block (cobble, stone bricks, planks) with an orange plug mark on every side. It conducts power: every
-- consumer touching it (a door beside it ...) is powered, and it joins the power wires/batteries it touches.
-- Junction: a stone-brick block with a plug and a signal mark. It conducts power like a frame AND acts as a signal relay: when a
-- redstone wire (or any source) powers it, it powers its neighbours like a redstone block, so a door beside it gets power + signal
-- without a visible wire in front of it (a door ignores signals through blocks).
local S = core.get_translator("redalert")

local bases = {
	{ id = "cobble", item = "mcl_core:cobble", name = S("Power Frame (Cobblestone)") },
	{ id = "stonebrick", item = "mcl_core:stonebrick", name = S("Power Frame (Stone Bricks)") },
	{ id = "planks", item = "mcl_core:wood", name = S("Power Frame (Oak Planks)") },
}
for _, b in ipairs(bases) do
	local bdef = core.registered_nodes[b.item]
	if bdef then
		local tile = type(bdef.tiles[1]) == "table" and bdef.tiles[1].name or bdef.tiles[1]
		local groups = table.copy(bdef.groups)
		groups.stonecuttable, groups.building_block = nil, nil
		core.register_node("redalert:frame_" .. b.id, {
			description = b.name,
			_tt_help = S("Powers every door, lamp or hopper touching it, and links to the power wires touching it"),
			_doc_items_longdesc = S("A solid block with a plug mark on every side. Power flows through it into everything that touches it, so doors and lamps can be powered without a visible wire."),
			tiles = { tile .. "^redalert_plug.png" },
			is_ground_content = false,
			groups = groups,
			sounds = bdef.sounds,
			_mcl_blast_resistance = bdef._mcl_blast_resistance,
			_mcl_hardness = bdef._mcl_hardness,
			_redalert = "frame",
		})
		core.register_craft({ type = "shapeless", output = "redalert:frame_" .. b.id .. " 2", recipe = { b.item, b.item, "redalert:wire" } })
	end
end

local sb = core.registered_nodes["mcl_core:stonebrick"]
if sb then
	local tile = type(sb.tiles[1]) == "table" and sb.tiles[1].name or sb.tiles[1]
	-- sides with redstone wire only take the signal in (the junction would otherwise power its own input and stay on for ever);
	-- they are kept as bits in param2
	local sides = { vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 1, 0), vector.new(0, -1, 0), vector.new(0, 0, 1), vector.new(0, 0, -1) }
	local function wire_sides(pos)
		local mask = 0
		for i, d in ipairs(sides) do
			if core.get_item_group(core.get_node(vector.add(pos, d)).name, "redstone_wire") > 0 then mask = mask + 2 ^ (i - 1) end
		end
		return mask
	end
	local function output(node, dir)
		for i, d in ipairs(sides) do
			if vector.equals(d, dir) and math.floor(node.param2 / 2 ^ (i - 1)) % 2 == 1 then return 0, false end
		end
		return 15, false
	end
	local function def(on)
		return {
			description = S("Junction"),
			_tt_help = S("Power plus signal: takes a signal from redstone wire and gives it to the blocks touching it"),
			_doc_items_create_entry = not on,
			_doc_items_longdesc = not on and S("A power frame that also relays a redstone signal: when a redstone wire runs into it, it signals everything it touches, so a door beside it gets power and the signal without a visible wire in front.") or nil,
			tiles = { tile .. "^redalert_plug.png^redalert_signal" .. (on and "_on" or "") .. ".png" },
			is_ground_content = false,
			groups = table.merge(table.copy(sb.groups), { stonecuttable = 0, building_block = 0, not_in_creative_inventory = on and 1 or 0 }),
			sounds = sb.sounds,
			_mcl_blast_resistance = sb._mcl_blast_resistance,
			_mcl_hardness = sb._mcl_hardness,
			drop = "redalert:junction",
			_redalert = "junction",
			_mcl_redstone = {
				connects_to = function() return true end,
				update = function(pos, node)
					local mask = wire_sides(pos)
					if mcl_redstone.get_power(pos) ~= 0 then
						return { priority = 1, name = "redalert:junction_on", param2 = mask }
					end
					return { delay = 2, name = "redalert:junction", param2 = mask }
				end,
				get_power = on and output or nil,
			},
		}
	end
	core.register_node("redalert:junction", def(false))
	core.register_node("redalert:junction_on", def(true))
	core.register_craft({ type = "shapeless", output = "redalert:junction", recipe = { "mcl_core:stonebrick", "redalert:wire", "mcl_redstone:redstone" } })
end
