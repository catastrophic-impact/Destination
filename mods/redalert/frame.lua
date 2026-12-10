-- Power Frame: an opaque dark orange block with a plug mark on every side. It conducts power: every
-- consumer touching it (a door beside it ...) is powered, and it joins the power wires/batteries it touches.
-- Junction: the same block with a plug and a signal mark. It conducts power like a frame AND acts as a signal relay: when a
-- redstone wire (or any source) powers it, it powers its neighbours like a redstone block, so a door beside it gets power + signal
-- without a visible wire in front of it (a door ignores signals through blocks).
local S = core.get_translator("redalert")
-- our own look for both blocks: the redstone block in dark orange
local BODY = "(redstone_redstone_block.png^[colorizehsl:24:90:22)"

local sb = core.registered_nodes["mcl_core:stonebrick"]
if sb then
	local groups = table.copy(sb.groups)
	groups.stonecuttable, groups.building_block = nil, nil
	core.register_node("redalert:frame", {
		description = S("Power Frame"),
		_tt_help = S("Powers every door, lamp or hopper touching it, and links to the power wires touching it"),
		_doc_items_longdesc = S("A solid block with a plug mark on every side. Power flows through it into everything that touches it, so doors and lamps can be powered without a visible wire."),
		tiles = { BODY .. "^redalert_plug.png" },
		is_ground_content = false,
		groups = groups,
		sounds = sb.sounds,
		_mcl_blast_resistance = sb._mcl_blast_resistance,
		_mcl_hardness = sb._mcl_hardness,
		_redalert = "frame",
	})
	core.register_craft({ output = "redalert:frame 2", recipe = { { "", "redalert:wire", "" }, { "mcl_core:stone", "", "mcl_core:stone" }, { "", "mcl_redstone:redstone", "" } } })
	-- the three earlier frames (cobblestone, stone bricks, oak planks) became this one
	for _, old in ipairs({ "cobble", "stonebrick", "planks" }) do core.register_alias("redalert:frame_" .. old, "redalert:frame") end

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
			tiles = { BODY .. "^redalert_plug.png^redalert_signal" .. (on and "_on" or "") .. ".png" },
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
	core.register_craft({ output = "redalert:junction", recipe = { { "redalert:wire" }, { "mcl_core:stonebrick" }, { "mcl_redstone:redstone" } } })
end
