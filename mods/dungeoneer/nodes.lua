-- Dungeon blocks: unbreakable like bedrock (only creative mode can break them), blast-proof, not movable by pistons, nothing replaces them.
local S = core.get_translator("dungeoneer")
local function unbreakable(def)
	def.groups = def.groups or {}
	def.groups.creative_breakable = 1; def.groups.unmovable_by_piston = 1; def.groups.features_cannot_replace = 1; def.groups.building_block = 1
	def.is_ground_content = false
	def.drop = ""
	def._mcl_blast_resistance = 3600000
	def._mcl_hardness = -1
	def.on_blast = function() end
	def.sounds = mcl_sounds.node_sound_stone_defaults()
	return def
end
core.register_node("dungeoneer:brick", unbreakable{ description = S("Dungeon Bricks"), tiles = { "dungeoneer_brick.png" } })
core.register_node("dungeoneer:floor", unbreakable{ description = S("Dungeon Floor"), tiles = { "dungeoneer_floor.png", "dungeoneer_brick.png", "dungeoneer_brick.png" } })
core.register_node("dungeoneer:lantern", unbreakable{ description = S("Dungeon Lantern"), tiles = { "dungeoneer_lantern.png" }, light_source = 14,
	sounds = mcl_sounds.node_sound_glass_defaults() })

-- Per-type looks: the same three blocks in another palette (textures from tools/make_dungeoneer_textures.py); dungeoneer.palette(type) -> names
for _, t in ipairs({ "catacombs", "forge", "sunken", "overgrown", "storm", "mine", "sand", "ice" }) do
	core.register_node("dungeoneer:brick_" .. t, unbreakable{ description = S("Dungeon Bricks"), tiles = { "dungeoneer_brick_" .. t .. ".png" } })
	core.register_node("dungeoneer:floor_" .. t, unbreakable{ description = S("Dungeon Floor"), tiles = { "dungeoneer_floor_" .. t .. ".png", "dungeoneer_brick_" .. t .. ".png", "dungeoneer_brick_" .. t .. ".png" } })
	core.register_node("dungeoneer:lantern_" .. t, unbreakable{ description = S("Dungeon Lantern"), tiles = { "dungeoneer_lantern_" .. t .. ".png" }, light_source = 14,
		sounds = mcl_sounds.node_sound_glass_defaults() })
end
function dungeoneer.palette(t)
	local sfx = (t and t ~= "castle" and dungeoneer.types[t]) and ("_" .. t) or ""
	return "dungeoneer:brick" .. sfx, "dungeoneer:floor" .. sfx, "dungeoneer:lantern" .. sfx
end

-- Room decoration blocks (original combinations of Mineclonia textures; unbreakable like the rest, so a room keeps its look)
core.register_node("dungeoneer:bookshelf", unbreakable{ description = S("Dungeon Bookshelf"), tiles = { "mcl_books_bookshelf_top.png", "mcl_books_bookshelf_top.png", "default_bookshelf.png" } })
core.register_node("dungeoneer:bunk", unbreakable{ description = S("Dungeon Bunk"), tiles = { "default_wood.png" },
	drawtype = "nodebox", paramtype = "light", node_box = { type = "fixed", fixed = { -0.5, -0.5, -0.5, 0.5, 0.1, 0.5 } } })
core.register_node("dungeoneer:bars", unbreakable{ description = S("Dungeon Bars"), tiles = { "xpanes_top_iron.png" }, drawtype = "glasslike", paramtype = "light",
	use_texture_alpha = "clip", sunlight_propagates = true, sounds = mcl_sounds.node_sound_metal_defaults() })
core.register_node("dungeoneer:sarcophagus", unbreakable{ description = S("Dungeon Sarcophagus"), tiles = { "mcl_core_bone_block_top.png", "mcl_core_bone_block_top.png", "mcl_core_bone_block_side.png" },
	drawtype = "nodebox", paramtype = "light", node_box = { type = "fixed", fixed = { -0.5, -0.5, -0.5, 0.5, 0.2, 0.5 } } })

-- Overgrown Ruin blocks
core.register_node("dungeoneer:moss", unbreakable{ description = S("Mossy Dungeon Stone"), tiles = { "mcl_core_stonebrick_mossy.png" } })
core.register_node("dungeoneer:overgrowth", unbreakable{ description = S("Dungeon Overgrowth"), tiles = { "default_jungleleaves.png" }, drawtype = "allfaces_optional", paramtype = "light",
	use_texture_alpha = "clip", sounds = mcl_sounds.node_sound_leaves_defaults and mcl_sounds.node_sound_leaves_defaults() or nil })
core.register_node("dungeoneer:root", unbreakable{ description = S("Dungeon Root"), tiles = { "default_jungletree_top.png", "default_jungletree_top.png", "default_jungletree.png" } })
core.register_node("dungeoneer:vines", unbreakable{ description = S("Dungeon Vines"), tiles = { "mcl_core_vine.png" }, drawtype = "plantlike", paramtype = "light", walkable = false, climbable = true,
	use_texture_alpha = "clip", sunlight_propagates = true, selection_box = { type = "fixed", fixed = { -0.3, -0.5, -0.3, 0.3, 0.5, 0.3 } } })
core.register_node("dungeoneer:bones", unbreakable{ description = S("Dungeon Bones"), tiles = { "mcl_core_bone_block_top.png", "mcl_core_bone_block_top.png", "mcl_core_bone_block_side.png" } })

-- Abandoned Mine blocks: ore veins in the walls, timber supports (unbreakable decoration)
for _, o in ipairs({ "coal", "iron", "gold", "diamond" }) do
	core.register_node("dungeoneer:ore_" .. o, unbreakable{ description = S("Dungeon Ore"), tiles = { "mcl_deepslate_" .. o .. "_ore.png" } })
end
core.register_node("dungeoneer:timber", unbreakable{ description = S("Dungeon Timber"), tiles = { "default_tree_top.png", "default_tree_top.png", "default_tree.png" } })
core.register_node("dungeoneer:plank", unbreakable{ description = S("Dungeon Plank"), tiles = { "default_wood.png" } })

-- Sand Tomb blocks: drifted sand, carved sandstone (hieroglyph walls)
core.register_node("dungeoneer:sand", unbreakable{ description = S("Dungeon Sand"), tiles = { "mcl_core_sandstone_normal.png" } })
core.register_node("dungeoneer:carved", unbreakable{ description = S("Dungeon Carved Sandstone"), tiles = { "mcl_core_sandstone_carved.png" } })
-- Ice Fortress blocks: slippery ice floor, packed ice pillars, snow drifts
core.register_node("dungeoneer:ice", unbreakable{ description = S("Dungeon Ice"), tiles = { "mcl_core_ice_packed.png" }, sounds = mcl_sounds.node_sound_glass_defaults(), groups = { slippery = 3 } })
core.register_node("dungeoneer:blue_ice", unbreakable{ description = S("Dungeon Blue Ice"), tiles = { "mcl_core_ice_blue.png" }, sounds = mcl_sounds.node_sound_glass_defaults() })
core.register_node("dungeoneer:snow", unbreakable{ description = S("Dungeon Snow"), tiles = { "default_snow.png" } })

-- Props: Sunken (prismarine-like wall blocks, seaweed), Mine (rails), Sand Tomb (floor spikes; they hurt)
core.register_node("dungeoneer:prismarine", unbreakable{ description = S("Dungeon Prismarine"), tiles = { "dungeoneer_prismarine.png" } })
core.register_node("dungeoneer:seaweed", unbreakable{ description = S("Dungeon Seaweed"), tiles = { "dungeoneer_seaweed.png" }, drawtype = "plantlike", paramtype = "light", walkable = false,
	use_texture_alpha = "clip", sunlight_propagates = true, selection_box = { type = "fixed", fixed = { -0.3, -0.5, -0.3, 0.3, 0.4, 0.3 } } })
core.register_node("dungeoneer:rail", unbreakable{ description = S("Dungeon Rail"), tiles = { "default_rail.png" }, drawtype = "raillike", paramtype = "light", walkable = false,
	use_texture_alpha = "clip", sunlight_propagates = true, selection_box = { type = "fixed", fixed = { -0.5, -0.5, -0.5, 0.5, -0.4, 0.5 } } })
core.register_node("dungeoneer:spikes", unbreakable{ description = S("Dungeon Spikes"), tiles = { "pointed_dripstone_tip.png" }, drawtype = "plantlike", paramtype = "light", walkable = false,
	use_texture_alpha = "clip", sunlight_propagates = true, damage_per_second = 3, selection_box = { type = "fixed", fixed = { -0.4, -0.5, -0.4, 0.4, 0.3, 0.4 } } })
