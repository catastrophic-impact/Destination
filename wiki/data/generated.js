WIKI.gen={
	"bees" : 
	{
		"anger_seconds" : 25,
		"hive_max" : 5,
		"sting_die_after" : 60
	},
	"commands" : 
	{
		"bees_hive" : 
		{
			"desc" : "Show the hive nearest to you (within 8 nodes)",
			"mod" : "bees",
			"params" : "",
			"privs" : null
		},
		"bees_in" : 
		{
			"desc" : "Make the nearest bee (within 12 nodes) go into the nearest hive",
			"mod" : "bees",
			"params" : "",
			"privs" : null
		},
		"bees_out" : 
		{
			"desc" : "Let one bee out of the nearest hive",
			"mod" : "bees",
			"params" : "",
			"privs" : null
		},
		"bees_why" : 
		{
			"desc" : "Explain the nearest bee (within 12 nodes): hive, homing state, entrance, anger",
			"mod" : "bees",
			"params" : "",
			"privs" : null
		},
		"cr" : 
		{
			"desc" : "Open the Conflict Resolution settings",
			"mod" : "conflictresolution",
			"params" : "",
			"privs" : null
		},
		"deop" : 
		{
			"desc" : "Remove operator status (server, kick, ban, password, rollback)",
			"mod" : "luanti_fixes",
			"params" : "<player name>",
			"privs" : 
			[
				"privs"
			]
		},
		"dungeon" : 
		{
			"desc" : "Dungeoneer: build, list, leave or remove dungeons",
			"mod" : "dungeoneer",
			"params" : "spawn <type> <tier 1-6> | list | leave | reset <id> | setting <name> <value> | settings",
			"privs" : null
		},
		"effects" : 
		{
			"desc" : "Open the Effects switches",
			"mod" : "effects",
			"params" : "",
			"privs" : null
		},
		"fovstate" : 
		{
			"desc" : "Shows why the zoom key (Z) works or not",
			"mod" : "luanti_fixes",
			"params" : "",
			"privs" : null
		},
		"hq" : 
		{
			"desc" : "Open HQ, or run / manage your shortcuts",
			"mod" : "hq",
			"params" : "[add <name> <command> | remove <name> | list | <name>]",
			"privs" : null
		},
		"idblacklist" : 
		{
			"desc" : "Hide (or show again) what you are looking at",
			"mod" : "identifiable",
			"params" : "",
			"privs" : null
		},
		"idconfig" : 
		{
			"desc" : "Identifiable settings",
			"mod" : "identifiable",
			"params" : "",
			"privs" : null
		},
		"idhide" : 
		{
			"desc" : "Hide or show the Identifiable panel",
			"mod" : "identifiable",
			"params" : "",
			"privs" : null
		},
		"idtags" : 
		{
			"desc" : "Colours of the name tags over mobs and pets",
			"mod" : "identifiable",
			"params" : "",
			"privs" : null
		},
		"legendary" : 
		{
			"desc" : "Make a legendary item (creative or server privilege)",
			"mod" : "legendary",
			"params" : "[god] | give <item> [god] | list",
			"privs" : null
		},
		"mobcrate" : 
		{
			"desc" : "Open the Mob Crate settings",
			"mod" : "mobcrate",
			"params" : "",
			"privs" : null
		},
		"nosleep" : 
		{
			"desc" : "Open the No Sleep settings",
			"mod" : "nosleep",
			"params" : "",
			"privs" : null
		},
		"op" : 
		{
			"desc" : "Make a player an operator (server, kick, ban, password, rollback)",
			"mod" : "luanti_fixes",
			"params" : "<player name>",
			"privs" : 
			[
				"privs"
			]
		},
		"peaceandquiet" : 
		{
			"desc" : "Open the Peace and Quiet settings",
			"mod" : "peaceandquiet",
			"params" : "",
			"privs" : null
		},
		"pop" : 
		{
			"desc" : "Open the Populations settings screen",
			"mod" : "populations",
			"params" : "",
			"privs" : null
		},
		"pvp" : 
		{
			"desc" : "Show or change the PvP and pet protection settings",
			"mod" : "conflictresolution",
			"params" : "[on|off | pets on|off | ownpets on|off]",
			"privs" : null
		},
		"skindependence" : 
		{
			"desc" : "Open the skin and cape screen",
			"mod" : "skindependence",
			"params" : "",
			"privs" : null
		},
		"tameful" : 
		{
			"desc" : "Show your pets",
			"mod" : "tameful",
			"params" : "",
			"privs" : null
		},
		"uikit" : 
		{
			"desc" : "Open the UI settings (background, panels, text color and size)",
			"mod" : "uikit",
			"params" : "",
			"privs" : null
		},
		"wm" : 
		{
			"desc" : "Open the music player",
			"mod" : "wavematrix",
			"params" : "",
			"privs" : null
		}
	},
	"conflictresolution" : 
	{
		"settings" : 
		{
			"protect_own" : true,
			"protect_pets" : true,
			"pvp" : false
		}
	},
	"dungeon_types" : 
	{
		"castle" : 
		{
			"gods" : 
			[
				"ares",
				"athena",
				"tyr",
				"odin"
			],
			"name" : "Castle"
		},
		"catacombs" : 
		{
			"gods" : 
			[
				"hades",
				"hel",
				"loki"
			],
			"name" : "Catacombs"
		},
		"forge" : 
		{
			"gods" : 
			[
				"hephaestus",
				"apollo",
				"hades"
			],
			"name" : "Forge"
		},
		"ice" : 
		{
			"gods" : 
			[
				"skadi",
				"odin",
				"thor"
			],
			"name" : "Ice Fortress"
		},
		"mine" : 
		{
			"gods" : 
			[
				"hephaestus",
				"hades",
				"demeter"
			],
			"name" : "Abandoned Mine"
		},
		"overgrown" : 
		{
			"gods" : 
			[
				"demeter",
				"artemis",
				"dionysus",
				"freya"
			],
			"name" : "Overgrown Ruin"
		},
		"sand" : 
		{
			"gods" : 
			[
				"apollo",
				"hermes",
				"tyr",
				"hel"
			],
			"name" : "Sand Tomb"
		},
		"storm" : 
		{
			"gods" : 
			[
				"zeus",
				"thor",
				"hermes",
				"apollo"
			],
			"name" : "Storm Citadel"
		},
		"sunken" : 
		{
			"gods" : 
			[
				"poseidon",
				"skadi",
				"hermes"
			],
			"name" : "Sunken Temple"
		}
	},
	"effects" : 
	{
		"list" : 
		[
			{
				"id" : "splash",
				"label" : "Water splashes",
				"tooltip" : "Players, mobs and items that fall or jump into water make a splash: droplets, a ripple and a sound."
			},
			{
				"id" : "waterfall",
				"label" : "Waterfall spray",
				"tooltip" : "Falling water makes spray where it lands in water, stronger for a taller fall."
			}
		]
	},
	"hq" : 
	{
		"shortcuts" : 
		[
			{
				"command" : "wm",
				"id" : "wavematrix",
				"name" : "Wave Matrix",
				"short" : "WM"
			},
			{
				"command" : "skindependence",
				"id" : "skindependence",
				"name" : "Skins",
				"short" : "SK"
			},
			{
				"command" : "pop",
				"id" : "populations",
				"name" : "Populations",
				"short" : "PO"
			},
			{
				"command" : "peaceandquiet",
				"id" : "peaceandquiet",
				"name" : "Peace and Quiet",
				"short" : "PQ"
			},
			{
				"command" : "nosleep",
				"id" : "nosleep",
				"name" : "No Sleep",
				"short" : "NS"
			},
			{
				"command" : "mobcrate",
				"id" : "mobcrate",
				"name" : "Mob Crate",
				"short" : "MC"
			},
			{
				"command" : "idconfig",
				"id" : "identifiable",
				"name" : "Identifiable",
				"short" : "ID"
			},
			{
				"command" : "tameful",
				"id" : "tameful",
				"name" : "Tameful",
				"short" : "TM"
			},
			{
				"command" : "effects",
				"id" : "effects",
				"name" : "Effects",
				"short" : "FX"
			},
			{
				"id" : "dungeoneer",
				"name" : "Dungeoneer",
				"short" : "DG"
			},
			{
				"command" : "cr",
				"id" : "conflictresolution",
				"name" : "Conflict Resolution",
				"short" : "CR"
			},
			{
				"command" : "uikit",
				"id" : "uikit",
				"name" : "UI settings",
				"short" : "UI"
			}
		]
	},
	"identifiable" : 
	{
		"settings" : 
		{
			"align" : "center",
			"background_style" : "dark",
			"enabled" : true,
			"hidden" : null,
			"hud_color" : "white",
			"hud_x" : 0.20000000000000001,
			"hud_y" : 0.01,
			"light_mode" : "off",
			"range" : 5,
			"show_armor" : true,
			"show_block_details" : true,
			"show_breaking" : true,
			"show_harvest" : true,
			"show_health" : true,
			"show_icon" : true,
			"show_id" : true,
			"show_items" : true,
			"show_mod_name" : true,
			"show_player_health" : false,
			"show_spawnable" : false,
			"show_spawner" : true,
			"show_villager" : true,
			"text_align" : "left",
			"text_size" : "normal"
		}
	},
	"items" : 
	{
		"bees:bee" : 
		{
			"desc" : "Bee",
			"groups" : 
			{
				"spawn_egg" : 1
			},
			"mod" : "bees",
			"texture" : "(spawn_egg.png^[multiply:#f2b822)^(spawn_egg_overlay.png^[multiply:#2b2b2b)",
			"type" : "craft"
		},
		"dungeoneer:bars" : 
		{
			"desc" : "Dungeon Bars",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "xpanes_top_iron.png",
			"type" : "node"
		},
		"dungeoneer:blue_ice" : 
		{
			"desc" : "Dungeon Blue Ice",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_core_ice_blue.png",
			"type" : "node"
		},
		"dungeoneer:bones" : 
		{
			"desc" : "Dungeon Bones",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_core_bone_block_top.png",
			"type" : "node"
		},
		"dungeoneer:bookshelf" : 
		{
			"desc" : "Dungeon Bookshelf",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_books_bookshelf_top.png",
			"type" : "node"
		},
		"dungeoneer:brick" : 
		{
			"desc" : "Dungeon Bricks",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_brick.png",
			"type" : "node"
		},
		"dungeoneer:brick_catacombs" : 
		{
			"desc" : "Dungeon Bricks",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_brick_catacombs.png",
			"type" : "node"
		},
		"dungeoneer:brick_forge" : 
		{
			"desc" : "Dungeon Bricks",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_brick_forge.png",
			"type" : "node"
		},
		"dungeoneer:brick_ice" : 
		{
			"desc" : "Dungeon Bricks",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_brick_ice.png",
			"type" : "node"
		},
		"dungeoneer:brick_mine" : 
		{
			"desc" : "Dungeon Bricks",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_brick_mine.png",
			"type" : "node"
		},
		"dungeoneer:brick_overgrown" : 
		{
			"desc" : "Dungeon Bricks",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_brick_overgrown.png",
			"type" : "node"
		},
		"dungeoneer:brick_sand" : 
		{
			"desc" : "Dungeon Bricks",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_brick_sand.png",
			"type" : "node"
		},
		"dungeoneer:brick_storm" : 
		{
			"desc" : "Dungeon Bricks",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_brick_storm.png",
			"type" : "node"
		},
		"dungeoneer:brick_sunken" : 
		{
			"desc" : "Dungeon Bricks",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_brick_sunken.png",
			"type" : "node"
		},
		"dungeoneer:bunk" : 
		{
			"desc" : "Dungeon Bunk",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "default_wood.png",
			"type" : "node"
		},
		"dungeoneer:carved" : 
		{
			"desc" : "Dungeon Carved Sandstone",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_core_sandstone_carved.png",
			"type" : "node"
		},
		"dungeoneer:chest" : 
		{
			"desc" : "Dungeon Chest",
			"groups" : 
			{
				"axey" : 1,
				"axey_dig" : 13,
				"creative_breakable" : 1,
				"deco_block" : 1,
				"handy" : 1,
				"handy_dig" : 17,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_chest_top.png",
			"type" : "node"
		},
		"dungeoneer:floor" : 
		{
			"desc" : "Dungeon Floor",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_floor.png",
			"type" : "node"
		},
		"dungeoneer:floor_catacombs" : 
		{
			"desc" : "Dungeon Floor",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_floor_catacombs.png",
			"type" : "node"
		},
		"dungeoneer:floor_forge" : 
		{
			"desc" : "Dungeon Floor",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_floor_forge.png",
			"type" : "node"
		},
		"dungeoneer:floor_ice" : 
		{
			"desc" : "Dungeon Floor",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_floor_ice.png",
			"type" : "node"
		},
		"dungeoneer:floor_mine" : 
		{
			"desc" : "Dungeon Floor",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_floor_mine.png",
			"type" : "node"
		},
		"dungeoneer:floor_overgrown" : 
		{
			"desc" : "Dungeon Floor",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_floor_overgrown.png",
			"type" : "node"
		},
		"dungeoneer:floor_sand" : 
		{
			"desc" : "Dungeon Floor",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_floor_sand.png",
			"type" : "node"
		},
		"dungeoneer:floor_storm" : 
		{
			"desc" : "Dungeon Floor",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_floor_storm.png",
			"type" : "node"
		},
		"dungeoneer:floor_sunken" : 
		{
			"desc" : "Dungeon Floor",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_floor_sunken.png",
			"type" : "node"
		},
		"dungeoneer:frame" : 
		{
			"desc" : "Dungeon Portal Frame",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"material_stone" : 1,
				"opaque" : 1,
				"pickaxey" : 5,
				"pickaxey_dig_default" : 22,
				"pickaxey_dig_diamond" : 22,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_frame.png",
			"type" : "node"
		},
		"dungeoneer:ice" : 
		{
			"desc" : "Dungeon Ice\nSlippery",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"slippery" : 3,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_core_ice_packed.png",
			"type" : "node"
		},
		"dungeoneer:key_1" : 
		{
			"desc" : "Dungeon Key (Tier I)",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_1.png",
			"type" : "craft"
		},
		"dungeoneer:key_1_catacombs" : 
		{
			"desc" : "Dungeon Key (Tier I) - Catacombs",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_1.png",
			"type" : "craft"
		},
		"dungeoneer:key_1_forge" : 
		{
			"desc" : "Dungeon Key (Tier I) - Forge",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_1.png",
			"type" : "craft"
		},
		"dungeoneer:key_1_ice" : 
		{
			"desc" : "Dungeon Key (Tier I) - Ice Fortress",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_1.png",
			"type" : "craft"
		},
		"dungeoneer:key_1_mine" : 
		{
			"desc" : "Dungeon Key (Tier I) - Abandoned Mine",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_1.png",
			"type" : "craft"
		},
		"dungeoneer:key_1_overgrown" : 
		{
			"desc" : "Dungeon Key (Tier I) - Overgrown Ruin",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_1.png",
			"type" : "craft"
		},
		"dungeoneer:key_1_sand" : 
		{
			"desc" : "Dungeon Key (Tier I) - Sand Tomb",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_1.png",
			"type" : "craft"
		},
		"dungeoneer:key_1_storm" : 
		{
			"desc" : "Dungeon Key (Tier I) - Storm Citadel",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_1.png",
			"type" : "craft"
		},
		"dungeoneer:key_1_sunken" : 
		{
			"desc" : "Dungeon Key (Tier I) - Sunken Temple",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_1.png",
			"type" : "craft"
		},
		"dungeoneer:key_2" : 
		{
			"desc" : "Dungeon Key (Tier II)",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_2.png",
			"type" : "craft"
		},
		"dungeoneer:key_2_catacombs" : 
		{
			"desc" : "Dungeon Key (Tier II) - Catacombs",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_2.png",
			"type" : "craft"
		},
		"dungeoneer:key_2_forge" : 
		{
			"desc" : "Dungeon Key (Tier II) - Forge",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_2.png",
			"type" : "craft"
		},
		"dungeoneer:key_2_ice" : 
		{
			"desc" : "Dungeon Key (Tier II) - Ice Fortress",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_2.png",
			"type" : "craft"
		},
		"dungeoneer:key_2_mine" : 
		{
			"desc" : "Dungeon Key (Tier II) - Abandoned Mine",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_2.png",
			"type" : "craft"
		},
		"dungeoneer:key_2_overgrown" : 
		{
			"desc" : "Dungeon Key (Tier II) - Overgrown Ruin",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_2.png",
			"type" : "craft"
		},
		"dungeoneer:key_2_sand" : 
		{
			"desc" : "Dungeon Key (Tier II) - Sand Tomb",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_2.png",
			"type" : "craft"
		},
		"dungeoneer:key_2_storm" : 
		{
			"desc" : "Dungeon Key (Tier II) - Storm Citadel",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_2.png",
			"type" : "craft"
		},
		"dungeoneer:key_2_sunken" : 
		{
			"desc" : "Dungeon Key (Tier II) - Sunken Temple",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_2.png",
			"type" : "craft"
		},
		"dungeoneer:key_3" : 
		{
			"desc" : "Dungeon Key (Tier III)",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_3.png",
			"type" : "craft"
		},
		"dungeoneer:key_3_catacombs" : 
		{
			"desc" : "Dungeon Key (Tier III) - Catacombs",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_3.png",
			"type" : "craft"
		},
		"dungeoneer:key_3_forge" : 
		{
			"desc" : "Dungeon Key (Tier III) - Forge",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_3.png",
			"type" : "craft"
		},
		"dungeoneer:key_3_ice" : 
		{
			"desc" : "Dungeon Key (Tier III) - Ice Fortress",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_3.png",
			"type" : "craft"
		},
		"dungeoneer:key_3_mine" : 
		{
			"desc" : "Dungeon Key (Tier III) - Abandoned Mine",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_3.png",
			"type" : "craft"
		},
		"dungeoneer:key_3_overgrown" : 
		{
			"desc" : "Dungeon Key (Tier III) - Overgrown Ruin",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_3.png",
			"type" : "craft"
		},
		"dungeoneer:key_3_sand" : 
		{
			"desc" : "Dungeon Key (Tier III) - Sand Tomb",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_3.png",
			"type" : "craft"
		},
		"dungeoneer:key_3_storm" : 
		{
			"desc" : "Dungeon Key (Tier III) - Storm Citadel",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_3.png",
			"type" : "craft"
		},
		"dungeoneer:key_3_sunken" : 
		{
			"desc" : "Dungeon Key (Tier III) - Sunken Temple",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_3.png",
			"type" : "craft"
		},
		"dungeoneer:key_4" : 
		{
			"desc" : "Dungeon Key (Tier IV)",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_4.png",
			"type" : "craft"
		},
		"dungeoneer:key_4_catacombs" : 
		{
			"desc" : "Dungeon Key (Tier IV) - Catacombs",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_4.png",
			"type" : "craft"
		},
		"dungeoneer:key_4_forge" : 
		{
			"desc" : "Dungeon Key (Tier IV) - Forge",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_4.png",
			"type" : "craft"
		},
		"dungeoneer:key_4_ice" : 
		{
			"desc" : "Dungeon Key (Tier IV) - Ice Fortress",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_4.png",
			"type" : "craft"
		},
		"dungeoneer:key_4_mine" : 
		{
			"desc" : "Dungeon Key (Tier IV) - Abandoned Mine",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_4.png",
			"type" : "craft"
		},
		"dungeoneer:key_4_overgrown" : 
		{
			"desc" : "Dungeon Key (Tier IV) - Overgrown Ruin",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_4.png",
			"type" : "craft"
		},
		"dungeoneer:key_4_sand" : 
		{
			"desc" : "Dungeon Key (Tier IV) - Sand Tomb",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_4.png",
			"type" : "craft"
		},
		"dungeoneer:key_4_storm" : 
		{
			"desc" : "Dungeon Key (Tier IV) - Storm Citadel",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_4.png",
			"type" : "craft"
		},
		"dungeoneer:key_4_sunken" : 
		{
			"desc" : "Dungeon Key (Tier IV) - Sunken Temple",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_4.png",
			"type" : "craft"
		},
		"dungeoneer:key_5" : 
		{
			"desc" : "Dungeon Key (Tier V)",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_5.png",
			"type" : "craft"
		},
		"dungeoneer:key_5_catacombs" : 
		{
			"desc" : "Dungeon Key (Tier V) - Catacombs",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_5.png",
			"type" : "craft"
		},
		"dungeoneer:key_5_forge" : 
		{
			"desc" : "Dungeon Key (Tier V) - Forge",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_5.png",
			"type" : "craft"
		},
		"dungeoneer:key_5_ice" : 
		{
			"desc" : "Dungeon Key (Tier V) - Ice Fortress",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_5.png",
			"type" : "craft"
		},
		"dungeoneer:key_5_mine" : 
		{
			"desc" : "Dungeon Key (Tier V) - Abandoned Mine",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_5.png",
			"type" : "craft"
		},
		"dungeoneer:key_5_overgrown" : 
		{
			"desc" : "Dungeon Key (Tier V) - Overgrown Ruin",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_5.png",
			"type" : "craft"
		},
		"dungeoneer:key_5_sand" : 
		{
			"desc" : "Dungeon Key (Tier V) - Sand Tomb",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_5.png",
			"type" : "craft"
		},
		"dungeoneer:key_5_storm" : 
		{
			"desc" : "Dungeon Key (Tier V) - Storm Citadel",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_5.png",
			"type" : "craft"
		},
		"dungeoneer:key_5_sunken" : 
		{
			"desc" : "Dungeon Key (Tier V) - Sunken Temple",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_5.png",
			"type" : "craft"
		},
		"dungeoneer:key_6" : 
		{
			"desc" : "Dungeon Key (Tier VI)",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_6.png",
			"type" : "craft"
		},
		"dungeoneer:key_6_catacombs" : 
		{
			"desc" : "Dungeon Key (Tier VI) - Catacombs",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_6.png",
			"type" : "craft"
		},
		"dungeoneer:key_6_forge" : 
		{
			"desc" : "Dungeon Key (Tier VI) - Forge",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_6.png",
			"type" : "craft"
		},
		"dungeoneer:key_6_ice" : 
		{
			"desc" : "Dungeon Key (Tier VI) - Ice Fortress",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_6.png",
			"type" : "craft"
		},
		"dungeoneer:key_6_mine" : 
		{
			"desc" : "Dungeon Key (Tier VI) - Abandoned Mine",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_6.png",
			"type" : "craft"
		},
		"dungeoneer:key_6_overgrown" : 
		{
			"desc" : "Dungeon Key (Tier VI) - Overgrown Ruin",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_6.png",
			"type" : "craft"
		},
		"dungeoneer:key_6_sand" : 
		{
			"desc" : "Dungeon Key (Tier VI) - Sand Tomb",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_6.png",
			"type" : "craft"
		},
		"dungeoneer:key_6_storm" : 
		{
			"desc" : "Dungeon Key (Tier VI) - Storm Citadel",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_6.png",
			"type" : "craft"
		},
		"dungeoneer:key_6_sunken" : 
		{
			"desc" : "Dungeon Key (Tier VI) - Sunken Temple",
			"groups" : null,
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_key_6.png",
			"type" : "craft"
		},
		"dungeoneer:lantern" : 
		{
			"desc" : "Dungeon Lantern\nLuminance: 14",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_lantern.png",
			"type" : "node"
		},
		"dungeoneer:lantern_catacombs" : 
		{
			"desc" : "Dungeon Lantern\nLuminance: 14",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_lantern_catacombs.png",
			"type" : "node"
		},
		"dungeoneer:lantern_forge" : 
		{
			"desc" : "Dungeon Lantern\nLuminance: 14",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_lantern_forge.png",
			"type" : "node"
		},
		"dungeoneer:lantern_ice" : 
		{
			"desc" : "Dungeon Lantern\nLuminance: 14",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_lantern_ice.png",
			"type" : "node"
		},
		"dungeoneer:lantern_mine" : 
		{
			"desc" : "Dungeon Lantern\nLuminance: 14",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_lantern_mine.png",
			"type" : "node"
		},
		"dungeoneer:lantern_overgrown" : 
		{
			"desc" : "Dungeon Lantern\nLuminance: 14",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_lantern_overgrown.png",
			"type" : "node"
		},
		"dungeoneer:lantern_sand" : 
		{
			"desc" : "Dungeon Lantern\nLuminance: 14",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_lantern_sand.png",
			"type" : "node"
		},
		"dungeoneer:lantern_storm" : 
		{
			"desc" : "Dungeon Lantern\nLuminance: 14",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_lantern_storm.png",
			"type" : "node"
		},
		"dungeoneer:lantern_sunken" : 
		{
			"desc" : "Dungeon Lantern\nLuminance: 14",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_lantern_sunken.png",
			"type" : "node"
		},
		"dungeoneer:moss" : 
		{
			"desc" : "Mossy Dungeon Stone",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_core_stonebrick_mossy.png",
			"type" : "node"
		},
		"dungeoneer:ore_coal" : 
		{
			"desc" : "Dungeon Ore",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_deepslate_coal_ore.png",
			"type" : "node"
		},
		"dungeoneer:ore_diamond" : 
		{
			"desc" : "Dungeon Ore",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_deepslate_diamond_ore.png",
			"type" : "node"
		},
		"dungeoneer:ore_gold" : 
		{
			"desc" : "Dungeon Ore",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_deepslate_gold_ore.png",
			"type" : "node"
		},
		"dungeoneer:ore_iron" : 
		{
			"desc" : "Dungeon Ore",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_deepslate_iron_ore.png",
			"type" : "node"
		},
		"dungeoneer:overgrowth" : 
		{
			"desc" : "Dungeon Overgrowth",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "default_jungleleaves.png",
			"type" : "node"
		},
		"dungeoneer:plank" : 
		{
			"desc" : "Dungeon Plank",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "default_wood.png",
			"type" : "node"
		},
		"dungeoneer:portal_x" : 
		{
			"desc" : "Dungeon Portal\nLuminance: 11",
			"groups" : 
			{
				"not_in_creative_inventory" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_portal.png",
			"type" : "node"
		},
		"dungeoneer:portal_z" : 
		{
			"desc" : "Dungeon Portal\nLuminance: 11",
			"groups" : 
			{
				"not_in_creative_inventory" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_portal.png",
			"type" : "node"
		},
		"dungeoneer:prismarine" : 
		{
			"desc" : "Dungeon Prismarine",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_prismarine.png",
			"type" : "node"
		},
		"dungeoneer:rail" : 
		{
			"desc" : "Dungeon Rail",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "default_rail.png",
			"type" : "node"
		},
		"dungeoneer:root" : 
		{
			"desc" : "Dungeon Root",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "default_jungletree_top.png",
			"type" : "node"
		},
		"dungeoneer:sand" : 
		{
			"desc" : "Dungeon Sand",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_core_sandstone_normal.png",
			"type" : "node"
		},
		"dungeoneer:sarcophagus" : 
		{
			"desc" : "Dungeon Sarcophagus",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_core_bone_block_top.png",
			"type" : "node"
		},
		"dungeoneer:seaweed" : 
		{
			"desc" : "Dungeon Seaweed",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_seaweed.png",
			"type" : "node"
		},
		"dungeoneer:side_chest" : 
		{
			"desc" : "Dungeon Side Chest",
			"groups" : 
			{
				"axey" : 1,
				"axey_dig" : 13,
				"creative_breakable" : 1,
				"deco_block" : 1,
				"handy" : 1,
				"handy_dig" : 17,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "dungeoneer_chest_top.png",
			"type" : "node"
		},
		"dungeoneer:snow" : 
		{
			"desc" : "Dungeon Snow",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "default_snow.png",
			"type" : "node"
		},
		"dungeoneer:spikes" : 
		{
			"desc" : "Dungeon Spikes\nContact damage: 3 per second",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "pointed_dripstone_tip.png",
			"type" : "node"
		},
		"dungeoneer:timber" : 
		{
			"desc" : "Dungeon Timber",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"opaque" : 1,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "default_tree_top.png",
			"type" : "node"
		},
		"dungeoneer:vines" : 
		{
			"desc" : "Dungeon Vines\nClimbable",
			"groups" : 
			{
				"building_block" : 1,
				"creative_breakable" : 1,
				"features_cannot_replace" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "dungeoneer",
			"texture" : "mcl_core_vine.png",
			"type" : "node"
		},
		"immersive_survival:light_1" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_10" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_11" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_12" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_13" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_14" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_2" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_3" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_4" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_5" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_6" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_7" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_8" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:light_9" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "immersive_survival",
			"texture" : "",
			"type" : "node"
		},
		"immersive_survival:river_light_1" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 1",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_10" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 10",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_11" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 11",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_12" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 12",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_13" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 13",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_14" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 14",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_2" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 2",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_3" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 3",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_4" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 4",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_5" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 5",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_6" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 6",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_7" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 7",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_8" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 8",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:river_light_9" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 9",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_1" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 1",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_10" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 10",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_11" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 11",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_12" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 12",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_13" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 13",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_14" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 14",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_2" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 2",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_3" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 3",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_4" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 4",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_5" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 5",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_6" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 6",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_7" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 7",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_8" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 8",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"immersive_survival:water_light_9" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 9",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "immersive_survival",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"medieval_weapons:mw_battle_axe_copper" : 
		{
			"desc" : "Copper Battle Axe\nSlower than a sword but hits harder, and cuts wood.\nDurability: 95.5 uses\nMining speed: Slow\nDamage: 7\nFull punch interval: 1s",
			"groups" : 
			{
				"axe" : 1,
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 13,
				"offhand_item" : 1,
				"tool" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_battle_axe_copper.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 7
				},
				"interval" : 1,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_battle_axe_diamond" : 
		{
			"desc" : "Diamond Battle Axe\nSlower than a sword but hits harder, and cuts wood.\nDurability: 781 uses\nMining speed: Very fast\nDamage: 9\nFull punch interval: 1s",
			"groups" : 
			{
				"axe" : 1,
				"dig_speed_class" : 5,
				"enchantability" : 10,
				"offhand_item" : 1,
				"tool" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_battle_axe_diamond.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 9
				},
				"interval" : 1,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_battle_axe_gold" : 
		{
			"desc" : "Golden Battle Axe\nSlower than a sword but hits harder, and cuts wood.\nDurability: 16.5 uses\nMining speed: Extremely fast\nDamage: 6\nFull punch interval: 1s",
			"groups" : 
			{
				"axe" : 1,
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 22,
				"offhand_item" : 1,
				"tool" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_battle_axe_gold.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 1,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_battle_axe_iron" : 
		{
			"desc" : "Iron Battle Axe\nSlower than a sword but hits harder, and cuts wood.\nDurability: 125.5 uses\nMining speed: Fast\nDamage: 8\nFull punch interval: 1s",
			"groups" : 
			{
				"axe" : 1,
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 4,
				"enchantability" : 14,
				"offhand_item" : 1,
				"tool" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_battle_axe_iron.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 8
				},
				"interval" : 1,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_battle_axe_netherite" : 
		{
			"desc" : "Netherite Battle Axe\nSlower than a sword but hits harder, and cuts wood.\nDurability: 1015.5 uses\nMining speed: Extremely fast\nDamage: 11\nFull punch interval: 1s",
			"groups" : 
			{
				"axe" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 10,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"tool" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_battle_axe_netherite.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 11
				},
				"interval" : 1,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_battle_axe_stone" : 
		{
			"desc" : "Stone Battle Axe\nSlower than a sword but hits harder, and cuts wood.\nDurability: 66 uses\nMining speed: Slow\nDamage: 7\nFull punch interval: 1s",
			"groups" : 
			{
				"axe" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 5,
				"offhand_item" : 1,
				"tool" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_battle_axe_stone.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 7
				},
				"interval" : 1,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_dagger_copper" : 
		{
			"desc" : "Copper Dagger\nThe fastest weapon, but short reach and little damage.\nDurability: 191 uses\nDamage: 2\nFull punch interval: 0.3s\nMining speed: Slow",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 13,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 3,
			"texture" : "medieval_dagger_copper.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 2
				},
				"interval" : 0.29999999999999999,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_dagger_diamond" : 
		{
			"desc" : "Diamond Dagger\nThe fastest weapon, but short reach and little damage.\nDurability: 1562 uses\nDamage: 4\nFull punch interval: 0.3s\nMining speed: Very fast",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"enchantability" : 10,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 3,
			"texture" : "medieval_dagger_diamond.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 0.29999999999999999,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_dagger_gold" : 
		{
			"desc" : "Golden Dagger\nThe fastest weapon, but short reach and little damage.\nDurability: 33 uses\nDamage: 1\nFull punch interval: 0.3s\nMining speed: Extremely fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 22,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 3,
			"texture" : "medieval_dagger_gold.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 1
				},
				"interval" : 0.29999999999999999,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_dagger_iron" : 
		{
			"desc" : "Iron Dagger\nThe fastest weapon, but short reach and little damage.\nDurability: 251 uses\nDamage: 3\nFull punch interval: 0.3s\nMining speed: Fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 4,
				"enchantability" : 14,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 3,
			"texture" : "medieval_dagger_iron.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 3
				},
				"interval" : 0.29999999999999999,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_dagger_netherite" : 
		{
			"desc" : "Netherite Dagger\nThe fastest weapon, but short reach and little damage.\nDurability: 2031 uses\nDamage: 6\nFull punch interval: 0.3s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"enchantability" : 10,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 3,
			"texture" : "medieval_dagger_netherite.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 0.29999999999999999,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_dagger_stone" : 
		{
			"desc" : "Stone Dagger\nThe fastest weapon, but short reach and little damage.\nDurability: 132 uses\nDamage: 2\nFull punch interval: 0.3s\nMining speed: Slow",
			"groups" : 
			{
				"dig_speed_class" : 3,
				"enchantability" : 5,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 3,
			"texture" : "medieval_dagger_stone.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 2
				},
				"interval" : 0.29999999999999999,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_great_sword_copper" : 
		{
			"desc" : "Copper Great Sword\nSlower and stronger than a sword, with more reach. Hits sweep around the target.\nDurability: 191 uses\nDamage: 7\nFull punch interval: 1.1s\nMining speed: Slow",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 13,
				"mw_sweep" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 4.7999999999999998,
			"texture" : "medieval_great_sword_copper.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 7
				},
				"interval" : 1.1000000000000001,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_great_sword_diamond" : 
		{
			"desc" : "Diamond Great Sword\nSlower and stronger than a sword, with more reach. Hits sweep around the target.\nDurability: 1562 uses\nDamage: 9\nFull punch interval: 1.1s\nMining speed: Very fast",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"enchantability" : 10,
				"mw_sweep" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 4.7999999999999998,
			"texture" : "medieval_great_sword_diamond.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 9
				},
				"interval" : 1.1000000000000001,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_great_sword_gold" : 
		{
			"desc" : "Golden Great Sword\nSlower and stronger than a sword, with more reach. Hits sweep around the target.\nDurability: 33 uses\nDamage: 6\nFull punch interval: 1.1s\nMining speed: Extremely fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 22,
				"mw_sweep" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 4.7999999999999998,
			"texture" : "medieval_great_sword_gold.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 1.1000000000000001,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_great_sword_iron" : 
		{
			"desc" : "Iron Great Sword\nSlower and stronger than a sword, with more reach. Hits sweep around the target.\nDurability: 251 uses\nDamage: 8\nFull punch interval: 1.1s\nMining speed: Fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 4,
				"enchantability" : 14,
				"mw_sweep" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 4.7999999999999998,
			"texture" : "medieval_great_sword_iron.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 8
				},
				"interval" : 1.1000000000000001,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_great_sword_netherite" : 
		{
			"desc" : "Netherite Great Sword\nSlower and stronger than a sword, with more reach. Hits sweep around the target.\nDurability: 2031 uses\nDamage: 11\nFull punch interval: 1.1s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"enchantability" : 10,
				"fire_immune" : 1,
				"mw_sweep" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 4.7999999999999998,
			"texture" : "medieval_great_sword_netherite.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 11
				},
				"interval" : 1.1000000000000001,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_great_sword_stone" : 
		{
			"desc" : "Stone Great Sword\nSlower and stronger than a sword, with more reach. Hits sweep around the target.\nDurability: 132 uses\nDamage: 7\nFull punch interval: 1.1s\nMining speed: Slow",
			"groups" : 
			{
				"dig_speed_class" : 3,
				"enchantability" : 5,
				"mw_sweep" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 4.7999999999999998,
			"texture" : "medieval_great_sword_stone.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 7
				},
				"interval" : 1.1000000000000001,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_halberd_copper" : 
		{
			"desc" : "Copper Halberd\nThe hardest hitter of all, with some reach, but very slow.\nDurability: 191 uses\nDamage: 9\nFull punch interval: 1.6s\nMining speed: Slow",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 13,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_halberd_copper.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 9
				},
				"interval" : 1.6000000000000001,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_halberd_diamond" : 
		{
			"desc" : "Diamond Halberd\nThe hardest hitter of all, with some reach, but very slow.\nDurability: 1562 uses\nDamage: 11\nFull punch interval: 1.6s\nMining speed: Very fast",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"enchantability" : 10,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_halberd_diamond.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 11
				},
				"interval" : 1.6000000000000001,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_halberd_gold" : 
		{
			"desc" : "Golden Halberd\nThe hardest hitter of all, with some reach, but very slow.\nDurability: 33 uses\nDamage: 8\nFull punch interval: 1.6s\nMining speed: Extremely fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 22,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_halberd_gold.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 8
				},
				"interval" : 1.6000000000000001,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_halberd_iron" : 
		{
			"desc" : "Iron Halberd\nThe hardest hitter of all, with some reach, but very slow.\nDurability: 251 uses\nDamage: 10\nFull punch interval: 1.6s\nMining speed: Fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 4,
				"enchantability" : 14,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_halberd_iron.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 10
				},
				"interval" : 1.6000000000000001,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_halberd_netherite" : 
		{
			"desc" : "Netherite Halberd\nThe hardest hitter of all, with some reach, but very slow.\nDurability: 2031 uses\nDamage: 13\nFull punch interval: 1.6s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"enchantability" : 10,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_halberd_netherite.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 13
				},
				"interval" : 1.6000000000000001,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_halberd_stone" : 
		{
			"desc" : "Stone Halberd\nThe hardest hitter of all, with some reach, but very slow.\nDurability: 132 uses\nDamage: 9\nFull punch interval: 1.6s\nMining speed: Slow",
			"groups" : 
			{
				"dig_speed_class" : 3,
				"enchantability" : 5,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_halberd_stone.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 9
				},
				"interval" : 1.6000000000000001,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_mace_copper" : 
		{
			"desc" : "Copper Mace\nSlow and heavy: a hit throws the target and everything around it back.\nDurability: 191 uses\nDamage: 6\nFull punch interval: 1.2s\nMining speed: Slow",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 13,
				"mw_mace" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_mace_copper.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 1.2,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_mace_diamond" : 
		{
			"desc" : "Diamond Mace\nSlow and heavy: a hit throws the target and everything around it back.\nDurability: 1562 uses\nDamage: 8\nFull punch interval: 1.2s\nMining speed: Very fast",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"enchantability" : 10,
				"mw_mace" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_mace_diamond.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 8
				},
				"interval" : 1.2,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_mace_gold" : 
		{
			"desc" : "Golden Mace\nSlow and heavy: a hit throws the target and everything around it back.\nDurability: 33 uses\nDamage: 5\nFull punch interval: 1.2s\nMining speed: Extremely fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 22,
				"mw_mace" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_mace_gold.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 5
				},
				"interval" : 1.2,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_mace_iron" : 
		{
			"desc" : "Iron Mace\nSlow and heavy: a hit throws the target and everything around it back.\nDurability: 251 uses\nDamage: 7\nFull punch interval: 1.2s\nMining speed: Fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 4,
				"enchantability" : 14,
				"mw_mace" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_mace_iron.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 7
				},
				"interval" : 1.2,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_mace_netherite" : 
		{
			"desc" : "Netherite Mace\nSlow and heavy: a hit throws the target and everything around it back.\nDurability: 2031 uses\nDamage: 10\nFull punch interval: 1.2s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"enchantability" : 10,
				"fire_immune" : 1,
				"mw_mace" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_mace_netherite.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 10
				},
				"interval" : 1.2,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_mace_stone" : 
		{
			"desc" : "Stone Mace\nSlow and heavy: a hit throws the target and everything around it back.\nDurability: 132 uses\nDamage: 6\nFull punch interval: 1.2s\nMining speed: Slow",
			"groups" : 
			{
				"dig_speed_class" : 3,
				"enchantability" : 5,
				"mw_mace" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_mace_stone.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 1.2,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_pike_copper" : 
		{
			"desc" : "Copper Pike\nSlower and weaker than a sword, with a lot more reach.\nDurability: 191 uses\nDamage: 3\nFull punch interval: 1s\nMining speed: Slow",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 13,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 6.5,
			"texture" : "medieval_pike_copper.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 3
				},
				"interval" : 1,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_pike_diamond" : 
		{
			"desc" : "Diamond Pike\nSlower and weaker than a sword, with a lot more reach.\nDurability: 1562 uses\nDamage: 5\nFull punch interval: 1s\nMining speed: Very fast",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"enchantability" : 10,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 6.5,
			"texture" : "medieval_pike_diamond.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 5
				},
				"interval" : 1,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_pike_gold" : 
		{
			"desc" : "Golden Pike\nSlower and weaker than a sword, with a lot more reach.\nDurability: 33 uses\nDamage: 2\nFull punch interval: 1s\nMining speed: Extremely fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 22,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 6.5,
			"texture" : "medieval_pike_gold.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 2
				},
				"interval" : 1,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_pike_iron" : 
		{
			"desc" : "Iron Pike\nSlower and weaker than a sword, with a lot more reach.\nDurability: 251 uses\nDamage: 4\nFull punch interval: 1s\nMining speed: Fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 4,
				"enchantability" : 14,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 6.5,
			"texture" : "medieval_pike_iron.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 1,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_pike_netherite" : 
		{
			"desc" : "Netherite Pike\nSlower and weaker than a sword, with a lot more reach.\nDurability: 2031 uses\nDamage: 7\nFull punch interval: 1s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"enchantability" : 10,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 6.5,
			"texture" : "medieval_pike_netherite.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 7
				},
				"interval" : 1,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_pike_stone" : 
		{
			"desc" : "Stone Pike\nSlower and weaker than a sword, with a lot more reach.\nDurability: 132 uses\nDamage: 3\nFull punch interval: 1s\nMining speed: Slow",
			"groups" : 
			{
				"dig_speed_class" : 3,
				"enchantability" : 5,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 6.5,
			"texture" : "medieval_pike_stone.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 3
				},
				"interval" : 1,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_rapier_copper" : 
		{
			"desc" : "Copper Rapier\nLighter and faster than a saber.\nDurability: 191 uses\nDamage: 3\nFull punch interval: 0.4s\nMining speed: Slow",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 13,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_rapier_copper.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 3
				},
				"interval" : 0.40000000000000002,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_rapier_diamond" : 
		{
			"desc" : "Diamond Rapier\nLighter and faster than a saber.\nDurability: 1562 uses\nDamage: 5\nFull punch interval: 0.4s\nMining speed: Very fast",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"enchantability" : 10,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_rapier_diamond.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 5
				},
				"interval" : 0.40000000000000002,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_rapier_gold" : 
		{
			"desc" : "Golden Rapier\nLighter and faster than a saber.\nDurability: 33 uses\nDamage: 2\nFull punch interval: 0.4s\nMining speed: Extremely fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 22,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_rapier_gold.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 2
				},
				"interval" : 0.40000000000000002,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_rapier_iron" : 
		{
			"desc" : "Iron Rapier\nLighter and faster than a saber.\nDurability: 251 uses\nDamage: 4\nFull punch interval: 0.4s\nMining speed: Fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 4,
				"enchantability" : 14,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_rapier_iron.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 0.40000000000000002,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_rapier_netherite" : 
		{
			"desc" : "Netherite Rapier\nLighter and faster than a saber.\nDurability: 2031 uses\nDamage: 7\nFull punch interval: 0.4s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"enchantability" : 10,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_rapier_netherite.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 7
				},
				"interval" : 0.40000000000000002,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_rapier_stone" : 
		{
			"desc" : "Stone Rapier\nLighter and faster than a saber.\nDurability: 132 uses\nDamage: 3\nFull punch interval: 0.4s\nMining speed: Slow",
			"groups" : 
			{
				"dig_speed_class" : 3,
				"enchantability" : 5,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_rapier_stone.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 3
				},
				"interval" : 0.40000000000000002,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_saber_copper" : 
		{
			"desc" : "Copper Saber\nLighter and faster than a sword.\nDurability: 191 uses\nDamage: 4\nFull punch interval: 0.5s\nMining speed: Slow",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 13,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_saber_copper.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 0.5,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_saber_diamond" : 
		{
			"desc" : "Diamond Saber\nLighter and faster than a sword.\nDurability: 1562 uses\nDamage: 6\nFull punch interval: 0.5s\nMining speed: Very fast",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"enchantability" : 10,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_saber_diamond.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 0.5,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_saber_gold" : 
		{
			"desc" : "Golden Saber\nLighter and faster than a sword.\nDurability: 33 uses\nDamage: 3\nFull punch interval: 0.5s\nMining speed: Extremely fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 22,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_saber_gold.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 3
				},
				"interval" : 0.5,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_saber_iron" : 
		{
			"desc" : "Iron Saber\nLighter and faster than a sword.\nDurability: 251 uses\nDamage: 5\nFull punch interval: 0.5s\nMining speed: Fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 4,
				"enchantability" : 14,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_saber_iron.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 5
				},
				"interval" : 0.5,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_saber_netherite" : 
		{
			"desc" : "Netherite Saber\nLighter and faster than a sword.\nDurability: 2031 uses\nDamage: 8\nFull punch interval: 0.5s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"enchantability" : 10,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_saber_netherite.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 8
				},
				"interval" : 0.5,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_saber_stone" : 
		{
			"desc" : "Stone Saber\nLighter and faster than a sword.\nDurability: 132 uses\nDamage: 4\nFull punch interval: 0.5s\nMining speed: Slow",
			"groups" : 
			{
				"dig_speed_class" : 3,
				"enchantability" : 5,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"texture" : "medieval_saber_stone.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 0.5,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_spear_copper" : 
		{
			"desc" : "Copper Spear\nA little slower and weaker than a sword, with more reach.\nDurability: 191 uses\nDamage: 4\nFull punch interval: 0.8s\nMining speed: Slow",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 3,
				"enchantability" : 13,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_spear_copper.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 0.80000000000000004,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_spear_diamond" : 
		{
			"desc" : "Diamond Spear\nA little slower and weaker than a sword, with more reach.\nDurability: 1562 uses\nDamage: 6\nFull punch interval: 0.8s\nMining speed: Very fast",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"enchantability" : 10,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_spear_diamond.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 0.80000000000000004,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_spear_gold" : 
		{
			"desc" : "Golden Spear\nA little slower and weaker than a sword, with more reach.\nDurability: 33 uses\nDamage: 3\nFull punch interval: 0.8s\nMining speed: Extremely fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 6,
				"enchantability" : 22,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_spear_gold.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 3
				},
				"interval" : 0.80000000000000004,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_spear_iron" : 
		{
			"desc" : "Iron Spear\nA little slower and weaker than a sword, with more reach.\nDurability: 251 uses\nDamage: 5\nFull punch interval: 0.8s\nMining speed: Fast",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"dig_speed_class" : 4,
				"enchantability" : 14,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_spear_iron.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 5
				},
				"interval" : 0.80000000000000004,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_spear_netherite" : 
		{
			"desc" : "Netherite Spear\nA little slower and weaker than a sword, with more reach.\nDurability: 2031 uses\nDamage: 8\nFull punch interval: 0.8s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"enchantability" : 10,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_spear_netherite.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 8
				},
				"interval" : 0.80000000000000004,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"medieval_weapons:mw_spear_stone" : 
		{
			"desc" : "Stone Spear\nA little slower and weaker than a sword, with more reach.\nDurability: 132 uses\nDamage: 4\nFull punch interval: 0.8s\nMining speed: Slow",
			"groups" : 
			{
				"dig_speed_class" : 3,
				"enchantability" : 5,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "medieval_weapons",
			"range" : 5,
			"texture" : "medieval_spear_stone.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 0.80000000000000004,
				"max_level" : 3
			},
			"type" : "tool"
		},
		"mobcrate:crate_empty" : 
		{
			"desc" : "Mob Crate",
			"groups" : null,
			"mod" : "mobcrate",
			"texture" : "crate_empty.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 0
				},
				"interval" : 1
			},
			"type" : "craft"
		},
		"mobcrate:crate_full" : 
		{
			"desc" : "Full Mob Crate",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "mobcrate",
			"texture" : "crate_full.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 0
				},
				"interval" : 1
			},
			"type" : "craft"
		},
		"redalert:autocrafter" : 
		{
			"desc" : "Auto Crafter\nCrafts the recipe you lay out, over and over (2 power per craft)",
			"groups" : 
			{
				"container" : 4,
				"creative_breakable" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_autocrafter_top.png",
			"type" : "node"
		},
		"redalert:autocrafter_on" : 
		{
			"desc" : "Auto Crafter\nCrafts the recipe you lay out, over and over (2 power per craft)\nLuminance: 6",
			"groups" : 
			{
				"container" : 4,
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_autocrafter_top.png",
			"type" : "node"
		},
		"redalert:battery_0" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 0,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_0_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_1" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_10" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_10_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_1_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_2" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_2_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_3" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_3_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_4" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_4_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_5" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_5_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_6" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_6_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_7" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_7_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_8" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_8_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:battery_9" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top.png",
			"type" : "node"
		},
		"redalert:battery_9_c" : 
		{
			"desc" : "Redstone Battery\nStores 500 power. Optional: keeps spare power for the night and for bursts.\nLuminance: 8",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 12,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 8,
				"pickaxey_dig_diamond" : 8,
				"pickaxey_dig_gold" : 8,
				"pickaxey_dig_iron" : 8,
				"pickaxey_dig_stone" : 8,
				"pickaxey_dig_wood" : 8,
				"solid" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_battery_top_c.png",
			"type" : "node"
		},
		"redalert:beam_13" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "",
			"type" : "node"
		},
		"redalert:beam_9" : 
		{
			"desc" : "",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "",
			"type" : "node"
		},
		"redalert:beam_river_13" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 13",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "redalert",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"redalert:beam_river_9" : 
		{
			"desc" : "River Water Source\nDrowning damage: 4\nLuminance: 9",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"river_water" : 3,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "redalert",
			"texture" : "default_river_water_source_animated.png",
			"type" : "node"
		},
		"redalert:beam_water_13" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 13",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "redalert",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"redalert:beam_water_9" : 
		{
			"desc" : "Water Source\nDrowning damage: 4\nLuminance: 9",
			"groups" : 
			{
				"dig_by_piston" : 1,
				"freezes" : 1,
				"liquid" : 3,
				"liquid_source" : 1,
				"not_in_creative_inventory" : 1,
				"puts_out_fire" : 1,
				"unsticky" : 1,
				"water" : 3
			},
			"mod" : "redalert",
			"texture" : "default_water_source_animated.png",
			"type" : "node"
		},
		"redalert:bot_station" : 
		{
			"desc" : "Bot Station\nBuilds bots",
			"groups" : 
			{
				"creative_breakable" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_botstation_top.png",
			"type" : "node"
		},
		"redalert:camera" : 
		{
			"desc" : "Security Camera\nWire it to a Security Monitor. Right-click to aim.",
			"groups" : 
			{
				"attached_node" : 1,
				"creative_breakable" : 1,
				"dig_by_piston" : 1,
				"handy" : 1,
				"handy_dig" : 7,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 4,
				"pickaxey_dig_diamond" : 4,
				"pickaxey_dig_gold" : 4,
				"pickaxey_dig_iron" : 4,
				"pickaxey_dig_stone" : 4,
				"pickaxey_dig_wood" : 4,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_camera_item.png",
			"type" : "node"
		},
		"redalert:cell_copper" : 
		{
			"desc" : "Copper Cart Battery\nGoes into the battery slot of a red cart. Stores 200 power.",
			"groups" : 
			{
				"redalert_cell" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cell_copper.png",
			"type" : "craft"
		},
		"redalert:cell_diamond" : 
		{
			"desc" : "Diamond Cart Battery\nGoes into the battery slot of a red cart. Stores 750 power.",
			"groups" : 
			{
				"redalert_cell" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cell_diamond.png",
			"type" : "craft"
		},
		"redalert:cell_gold" : 
		{
			"desc" : "Gold Cart Battery\nGoes into the battery slot of a red cart. Stores 500 power.",
			"groups" : 
			{
				"redalert_cell" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cell_gold.png",
			"type" : "craft"
		},
		"redalert:cell_iron" : 
		{
			"desc" : "Iron Cart Battery\nGoes into the battery slot of a red cart. Stores 300 power.",
			"groups" : 
			{
				"redalert_cell" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cell_iron.png",
			"type" : "craft"
		},
		"redalert:cell_netherite" : 
		{
			"desc" : "Netherite Cart Battery\nGoes into the battery slot of a red cart. Stores 1000 power.",
			"groups" : 
			{
				"redalert_cell" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cell_netherite.png",
			"type" : "craft"
		},
		"redalert:chest_cart" : 
		{
			"desc" : "Chest Cart\nRed cart with storage that picks up items beside the track",
			"groups" : 
			{
				"minecart" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cart_chest_item.png",
			"type" : "craft"
		},
		"redalert:dust_copper" : 
		{
			"desc" : "Copper Dust",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"craftitem" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_dust_copper.png",
			"type" : "craft"
		},
		"redalert:dust_gold" : 
		{
			"desc" : "Gold Dust",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"craftitem" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_dust_gold.png",
			"type" : "craft"
		},
		"redalert:dust_iron" : 
		{
			"desc" : "Iron Dust",
			"groups" : 
			{
				"blast_furnace_smeltable" : 1,
				"craftitem" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_dust_iron.png",
			"type" : "craft"
		},
		"redalert:farmer_bot" : 
		{
			"desc" : "Farmer Bot\nRides the rails and harvests and replants crops beside the track",
			"groups" : 
			{
				"minecart" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_farmer_bot_item.png",
			"type" : "craft"
		},
		"redalert:flashlight_copper" : 
		{
			"desc" : "Copper Flashlight\nLights where you look (200 power)",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_copper.png",
			"type" : "tool"
		},
		"redalert:flashlight_copper_body" : 
		{
			"desc" : "Copper Flashlight",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_copper.png",
			"type" : "craft"
		},
		"redalert:flashlight_copper_empty" : 
		{
			"desc" : "Copper Flashlight\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_copper.png",
			"type" : "tool"
		},
		"redalert:flashlight_diamond" : 
		{
			"desc" : "Diamond Flashlight\nLights where you look (750 power)",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_diamond.png",
			"type" : "tool"
		},
		"redalert:flashlight_diamond_body" : 
		{
			"desc" : "Diamond Flashlight",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_diamond.png",
			"type" : "craft"
		},
		"redalert:flashlight_diamond_empty" : 
		{
			"desc" : "Diamond Flashlight\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_diamond.png",
			"type" : "tool"
		},
		"redalert:flashlight_gold" : 
		{
			"desc" : "Golden Flashlight\nLights where you look (500 power)",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_gold.png",
			"type" : "tool"
		},
		"redalert:flashlight_gold_body" : 
		{
			"desc" : "Golden Flashlight",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_gold.png",
			"type" : "craft"
		},
		"redalert:flashlight_gold_empty" : 
		{
			"desc" : "Golden Flashlight\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_gold.png",
			"type" : "tool"
		},
		"redalert:flashlight_iron" : 
		{
			"desc" : "Iron Flashlight\nLights where you look (300 power)",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_iron.png",
			"type" : "tool"
		},
		"redalert:flashlight_iron_body" : 
		{
			"desc" : "Iron Flashlight",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_iron.png",
			"type" : "craft"
		},
		"redalert:flashlight_iron_empty" : 
		{
			"desc" : "Iron Flashlight\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_iron.png",
			"type" : "tool"
		},
		"redalert:flashlight_netherite" : 
		{
			"desc" : "Netherite Flashlight\nLights where you look (1000 power)",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_netherite.png",
			"type" : "tool"
		},
		"redalert:flashlight_netherite_body" : 
		{
			"desc" : "Netherite Flashlight",
			"groups" : 
			{
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_netherite.png",
			"type" : "craft"
		},
		"redalert:flashlight_netherite_empty" : 
		{
			"desc" : "Netherite Flashlight\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flashlight_netherite.png",
			"type" : "tool"
		},
		"redalert:flour" : 
		{
			"desc" : "Flour",
			"groups" : 
			{
				"craftitem" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_flour.png",
			"type" : "craft"
		},
		"redalert:forester_bot" : 
		{
			"desc" : "Forester Bot\nRides the rails, chops trees beside the track and replants them",
			"groups" : 
			{
				"minecart" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_forester_bot_item.png",
			"type" : "craft"
		},
		"redalert:forester_cart" : 
		{
			"desc" : "Forester Cart\nRed cart that chops trees beside the track and replants them",
			"groups" : 
			{
				"minecart" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cart_forester_item.png",
			"type" : "craft"
		},
		"redalert:frame" : 
		{
			"desc" : "Power Frame\nPowers every door, lamp or hopper touching it, and links to the power wires touching it",
			"groups" : 
			{
				"creative_breakable" : 1,
				"material_stone" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 11,
				"pickaxey_dig_diamond" : 11,
				"pickaxey_dig_gold" : 11,
				"pickaxey_dig_iron" : 11,
				"pickaxey_dig_stone" : 11,
				"pickaxey_dig_wood" : 11,
				"solid" : 1,
				"stone" : 1,
				"stonebrick" : 1
			},
			"mod" : "redalert",
			"texture" : "(redstone_redstone_block.png^[colorizehsl:24:90:22)^redalert_plug.png",
			"type" : "node"
		},
		"redalert:generator" : 
		{
			"desc" : "Redstone Generator\nBurns fuel for the network (up to 5 power per second, only as much as is needed)",
			"groups" : 
			{
				"container" : 4,
				"creative_breakable" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_generator_top.png",
			"type" : "node"
		},
		"redalert:generator_on" : 
		{
			"desc" : "Redstone Generator\nBurns fuel for the network (up to 5 power per second, only as much as is needed)\nLuminance: 9",
			"groups" : 
			{
				"container" : 4,
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_generator_top.png",
			"type" : "node"
		},
		"redalert:grinder" : 
		{
			"desc" : "Redstone Grinder\nGrinds ore into 2 dust and more (1 power per second)",
			"groups" : 
			{
				"container" : 4,
				"creative_breakable" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_grinder_top.png",
			"type" : "node"
		},
		"redalert:grinder_on" : 
		{
			"desc" : "Redstone Grinder\nGrinds ore into 2 dust and more (1 power per second)\nLuminance: 6",
			"groups" : 
			{
				"container" : 4,
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_grinder_top.png",
			"type" : "node"
		},
		"redalert:harvest_cart" : 
		{
			"desc" : "Harvest Cart\nRed cart that harvests and replants crops beside the track, and can till",
			"groups" : 
			{
				"minecart" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cart_harvest_item.png",
			"type" : "craft"
		},
		"redalert:junction" : 
		{
			"desc" : "Junction\nPower plus signal: takes a signal from redstone wire and gives it to the blocks touching it",
			"groups" : 
			{
				"building_block" : 0,
				"creative_breakable" : 1,
				"material_stone" : 1,
				"not_in_creative_inventory" : 0,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 11,
				"pickaxey_dig_diamond" : 11,
				"pickaxey_dig_gold" : 11,
				"pickaxey_dig_iron" : 11,
				"pickaxey_dig_stone" : 11,
				"pickaxey_dig_wood" : 11,
				"redstone_init" : 1,
				"solid" : 1,
				"stone" : 1,
				"stonebrick" : 1,
				"stonecuttable" : 0
			},
			"mod" : "redalert",
			"texture" : "(redstone_redstone_block.png^[colorizehsl:24:90:22)^redalert_plug.png^redalert_signal.png",
			"type" : "node"
		},
		"redalert:junction_on" : 
		{
			"desc" : "Junction\nPower plus signal: takes a signal from redstone wire and gives it to the blocks touching it",
			"groups" : 
			{
				"building_block" : 0,
				"creative_breakable" : 1,
				"material_stone" : 1,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 11,
				"pickaxey_dig_diamond" : 11,
				"pickaxey_dig_gold" : 11,
				"pickaxey_dig_iron" : 11,
				"pickaxey_dig_stone" : 11,
				"pickaxey_dig_wood" : 11,
				"redstone_get_power" : 1,
				"redstone_init" : 1,
				"solid" : 1,
				"stone" : 1,
				"stonebrick" : 1,
				"stonecuttable" : 0
			},
			"mod" : "redalert",
			"texture" : "(redstone_redstone_block.png^[colorizehsl:24:90:22)^redalert_plug.png^redalert_signal_on.png",
			"type" : "node"
		},
		"redalert:miner_cart" : 
		{
			"desc" : "Mining Cart\nRed cart that digs a tunnel at the end of its track and lays rails",
			"groups" : 
			{
				"minecart" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cart_miner_item.png",
			"type" : "craft"
		},
		"redalert:mining_bot" : 
		{
			"desc" : "Mining Bot\nRides the rails and digs a tunnel at the end of its track",
			"groups" : 
			{
				"minecart" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_mining_bot_item.png",
			"type" : "craft"
		},
		"redalert:monitor" : 
		{
			"desc" : "Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:monitor_big" : 
		{
			"desc" : "Large Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:monitor_big_01" : 
		{
			"desc" : "Large Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:monitor_big_01_signal" : 
		{
			"desc" : "Large Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"redstone_get_power" : 1,
				"redstone_init" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:monitor_big_10" : 
		{
			"desc" : "Large Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:monitor_big_10_signal" : 
		{
			"desc" : "Large Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"redstone_get_power" : 1,
				"redstone_init" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:monitor_big_11" : 
		{
			"desc" : "Large Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:monitor_big_11_signal" : 
		{
			"desc" : "Large Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"redstone_get_power" : 1,
				"redstone_init" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:monitor_big_signal" : 
		{
			"desc" : "Large Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"redstone_get_power" : 1,
				"redstone_init" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:monitor_signal" : 
		{
			"desc" : "Security Monitor\nPower in at the back, cameras on the other sides",
			"groups" : 
			{
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"redstone_get_power" : 1,
				"redstone_init" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_monitor_edge.png",
			"type" : "node"
		},
		"redalert:power_bow_copper" : 
		{
			"desc" : "Copper Power Bow\nShoots energy bolts (200 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_copper_0" : 
		{
			"desc" : "Copper Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_0.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_copper_1" : 
		{
			"desc" : "Copper Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_1.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_copper_2" : 
		{
			"desc" : "Copper Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_2.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_copper_empty" : 
		{
			"desc" : "Copper Power Bow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_diamond" : 
		{
			"desc" : "Diamond Power Bow\nShoots energy bolts (750 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_diamond_0" : 
		{
			"desc" : "Diamond Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_0.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_diamond_1" : 
		{
			"desc" : "Diamond Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_1.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_diamond_2" : 
		{
			"desc" : "Diamond Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_2.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_diamond_empty" : 
		{
			"desc" : "Diamond Power Bow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_gold" : 
		{
			"desc" : "Golden Power Bow\nShoots energy bolts (500 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_gold_0" : 
		{
			"desc" : "Golden Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_0.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_gold_1" : 
		{
			"desc" : "Golden Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_1.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_gold_2" : 
		{
			"desc" : "Golden Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_2.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_gold_empty" : 
		{
			"desc" : "Golden Power Bow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_iron" : 
		{
			"desc" : "Iron Power Bow\nShoots energy bolts (300 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_iron_0" : 
		{
			"desc" : "Iron Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_0.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_iron_1" : 
		{
			"desc" : "Iron Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_1.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_iron_2" : 
		{
			"desc" : "Iron Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_2.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_iron_empty" : 
		{
			"desc" : "Iron Power Bow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_netherite" : 
		{
			"desc" : "Netherite Power Bow\nShoots energy bolts (1000 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_netherite_0" : 
		{
			"desc" : "Netherite Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_0.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_netherite_1" : 
		{
			"desc" : "Netherite Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_1.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_netherite_2" : 
		{
			"desc" : "Netherite Power Bow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_bow_2.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_bow_netherite_empty" : 
		{
			"desc" : "Netherite Power Bow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_bow.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_copper" : 
		{
			"desc" : "Copper Power Crossbow\nShoots energy bolts (200 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_copper_0" : 
		{
			"desc" : "Copper Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_0.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_copper_1" : 
		{
			"desc" : "Copper Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_1.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_copper_2" : 
		{
			"desc" : "Copper Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_2.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_copper_empty" : 
		{
			"desc" : "Copper Power Crossbow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_copper_loaded" : 
		{
			"desc" : "Copper Power Crossbow\nLoaded: left click to shoot\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow_3.png^[colorize:#c4663a:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_diamond" : 
		{
			"desc" : "Diamond Power Crossbow\nShoots energy bolts (750 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_diamond_0" : 
		{
			"desc" : "Diamond Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_0.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_diamond_1" : 
		{
			"desc" : "Diamond Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_1.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_diamond_2" : 
		{
			"desc" : "Diamond Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_2.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_diamond_empty" : 
		{
			"desc" : "Diamond Power Crossbow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_diamond_loaded" : 
		{
			"desc" : "Diamond Power Crossbow\nLoaded: left click to shoot\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow_3.png^[colorize:#45dcd2:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_gold" : 
		{
			"desc" : "Golden Power Crossbow\nShoots energy bolts (500 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_gold_0" : 
		{
			"desc" : "Golden Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_0.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_gold_1" : 
		{
			"desc" : "Golden Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_1.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_gold_2" : 
		{
			"desc" : "Golden Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_2.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_gold_empty" : 
		{
			"desc" : "Golden Power Crossbow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_gold_loaded" : 
		{
			"desc" : "Golden Power Crossbow\nLoaded: left click to shoot\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow_3.png^[colorize:#f2c230:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_iron" : 
		{
			"desc" : "Iron Power Crossbow\nShoots energy bolts (300 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_iron_0" : 
		{
			"desc" : "Iron Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_0.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_iron_1" : 
		{
			"desc" : "Iron Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_1.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_iron_2" : 
		{
			"desc" : "Iron Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_2.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_iron_empty" : 
		{
			"desc" : "Iron Power Crossbow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_iron_loaded" : 
		{
			"desc" : "Iron Power Crossbow\nLoaded: left click to shoot\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow_3.png^[colorize:#d8d8d8:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_netherite" : 
		{
			"desc" : "Netherite Power Crossbow\nShoots energy bolts (1000 power), never breaks\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_netherite_0" : 
		{
			"desc" : "Netherite Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_0.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_netherite_1" : 
		{
			"desc" : "Netherite Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_1.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_netherite_2" : 
		{
			"desc" : "Netherite Power Crossbow\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 0,
			"texture" : "mcl_bows_crossbow_2.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_netherite_empty" : 
		{
			"desc" : "Netherite Power Crossbow\nEmpty: recharge it in a Power Station\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_crossbow_netherite_loaded" : 
		{
			"desc" : "Netherite Power Crossbow\nLoaded: left click to shoot\nDurability: 0 uses",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_craft_guide" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1,
				"weapon" : 2,
				"weapon_ranged" : 1
			},
			"mod" : "redalert",
			"range" : 4,
			"texture" : "mcl_bows_crossbow_3.png^[colorize:#453a42:110^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:power_hopper" : 
		{
			"desc" : "Power Hopper\nA hopper for a powered network: takes in from the top, puts out through its tube",
			"groups" : 
			{
				"container" : 2,
				"creative_breakable" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_powerhopper_item.png",
			"type" : "node"
		},
		"redalert:power_hopper_flat" : 
		{
			"desc" : "Horizontal Power Hopper\nTakes in at its mouth, puts out through the tube on the other end. Turn it with a screwdriver",
			"groups" : 
			{
				"container" : 2,
				"creative_breakable" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_powerhopper_item.png^[transformR90",
			"type" : "node"
		},
		"redalert:power_hopper_flat_on" : 
		{
			"desc" : "Horizontal Power Hopper\nTakes in at its mouth, puts out through the tube on the other end. Turn it with a screwdriver",
			"groups" : 
			{
				"container" : 2,
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"redstone_get_power" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_powerhopper_item.png^[transformR90",
			"type" : "node"
		},
		"redalert:power_hopper_on" : 
		{
			"desc" : "Power Hopper\nA hopper for a powered network: takes in from the top, puts out through its tube",
			"groups" : 
			{
				"container" : 2,
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"redstone_get_power" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_powerhopper_item.png",
			"type" : "node"
		},
		"redalert:power_hopper_side" : 
		{
			"desc" : "Power Hopper\nA hopper for a powered network: takes in from the top, puts out through its tube",
			"groups" : 
			{
				"container" : 2,
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_powerhopper_item.png",
			"type" : "node"
		},
		"redalert:power_hopper_side_on" : 
		{
			"desc" : "Power Hopper\nA hopper for a powered network: takes in from the top, puts out through its tube",
			"groups" : 
			{
				"container" : 2,
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"redstone_get_power" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_powerhopper_item.png",
			"type" : "node"
		},
		"redalert:power_station" : 
		{
			"desc" : "Power Station\nMakes and charges powered gear",
			"groups" : 
			{
				"creative_breakable" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_station_top.png",
			"type" : "node"
		},
		"redalert:powered_axe_diamond" : 
		{
			"desc" : "Powered Diamond Axe\nRuns on its battery (750 power), never breaks\nDurability: 1562 uses\nMining speed: Very fast\nDamage: 9\nFull punch interval: 1s",
			"groups" : 
			{
				"axe" : 1,
				"dig_speed_class" : 5,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_diamondaxe.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 9
				},
				"interval" : 1,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"redalert:powered_axe_diamond_empty" : 
		{
			"desc" : "Powered Diamond Axe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_diamondaxe.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_axe_gold" : 
		{
			"desc" : "Powered Golden Axe\nRuns on its battery (500 power), never breaks\nDurability: 33 uses\nMining speed: Extremely fast\nDamage: 7\nFull punch interval: 1s",
			"groups" : 
			{
				"axe" : 1,
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_goldaxe.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 7
				},
				"interval" : 1,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"redalert:powered_axe_gold_empty" : 
		{
			"desc" : "Powered Golden Axe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_goldaxe.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_axe_iron" : 
		{
			"desc" : "Powered Iron Axe\nRuns on its battery (300 power), never breaks\nDurability: 251 uses\nMining speed: Fast\nDamage: 9\nFull punch interval: 1.11s",
			"groups" : 
			{
				"axe" : 1,
				"dig_speed_class" : 4,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_steelaxe.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 9
				},
				"interval" : 1.11111111,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"redalert:powered_axe_iron_empty" : 
		{
			"desc" : "Powered Iron Axe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_steelaxe.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_axe_netherite" : 
		{
			"desc" : "Powered Netherite Axe\nRuns on its battery (1000 power), never breaks\nDurability: 2031 uses\nMining speed: Extremely fast\nDamage: 10\nFull punch interval: 1s",
			"groups" : 
			{
				"axe" : 1,
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_netheriteaxe.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 10
				},
				"interval" : 1,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"redalert:powered_axe_netherite_empty" : 
		{
			"desc" : "Powered Netherite Axe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_netheriteaxe.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_boots_diamond" : 
		{
			"desc" : "Powered Diamond Boots\nRuns on its battery (750 power), never breaks\nFeet armor\nArmor points: 3\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_diamond" : 1,
				"armor_feet" : 1,
				"combat_armor" : 1,
				"combat_armor_feet" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 3,
				"mcl_armor_toughness" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_boots_diamond.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_boots_diamond_empty" : 
		{
			"desc" : "Powered Diamond Boots\nEmpty: recharge it in a Power Station\nFeet armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_feet" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_boots_diamond.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_boots_gold" : 
		{
			"desc" : "Powered Golden Boots\nRuns on its battery (500 power), never breaks\nFeet armor\nArmor points: 1\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_feet" : 1,
				"armor_gold" : 1,
				"combat_armor" : 1,
				"combat_armor_feet" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"mcl_armor_points" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_boots_gold.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_boots_gold_empty" : 
		{
			"desc" : "Powered Golden Boots\nEmpty: recharge it in a Power Station\nFeet armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_feet" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_boots_gold.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_boots_iron" : 
		{
			"desc" : "Powered Iron Boots\nRuns on its battery (300 power), never breaks\nFeet armor\nArmor points: 2\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_feet" : 1,
				"armor_iron" : 1,
				"combat_armor" : 1,
				"combat_armor_feet" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_boots_iron.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_boots_iron_empty" : 
		{
			"desc" : "Powered Iron Boots\nEmpty: recharge it in a Power Station\nFeet armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_feet" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_boots_iron.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_boots_netherite" : 
		{
			"desc" : "Powered Netherite Boots\nRuns on its battery (1000 power), never breaks\nFeet armor\nArmor points: 3\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_feet" : 1,
				"armor_netherite" : 1,
				"combat_armor" : 1,
				"combat_armor_feet" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"mcl_armor_points" : 3,
				"mcl_armor_toughness" : 3
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_boots_netherite.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_boots_netherite_empty" : 
		{
			"desc" : "Powered Netherite Boots\nEmpty: recharge it in a Power Station\nFeet armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_feet" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_boots_netherite.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_chestplate_diamond" : 
		{
			"desc" : "Powered Diamond Chestplate\nRuns on its battery (750 power), never breaks\nTorso armor\nArmor points: 8\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_diamond" : 1,
				"armor_torso" : 1,
				"combat_armor" : 1,
				"combat_armor_torso" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 8,
				"mcl_armor_toughness" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_chestplate_diamond.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_chestplate_diamond_empty" : 
		{
			"desc" : "Powered Diamond Chestplate\nEmpty: recharge it in a Power Station\nTorso armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_torso" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_chestplate_diamond.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_chestplate_gold" : 
		{
			"desc" : "Powered Golden Chestplate\nRuns on its battery (500 power), never breaks\nTorso armor\nArmor points: 5\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_gold" : 1,
				"armor_torso" : 1,
				"combat_armor" : 1,
				"combat_armor_torso" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"mcl_armor_points" : 5
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_chestplate_gold.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_chestplate_gold_empty" : 
		{
			"desc" : "Powered Golden Chestplate\nEmpty: recharge it in a Power Station\nTorso armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_torso" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_chestplate_gold.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_chestplate_iron" : 
		{
			"desc" : "Powered Iron Chestplate\nRuns on its battery (300 power), never breaks\nTorso armor\nArmor points: 6\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_iron" : 1,
				"armor_torso" : 1,
				"combat_armor" : 1,
				"combat_armor_torso" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 6
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_chestplate_iron.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_chestplate_iron_empty" : 
		{
			"desc" : "Powered Iron Chestplate\nEmpty: recharge it in a Power Station\nTorso armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_torso" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_chestplate_iron.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_chestplate_netherite" : 
		{
			"desc" : "Powered Netherite Chestplate\nRuns on its battery (1000 power), never breaks\nTorso armor\nArmor points: 8\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_netherite" : 1,
				"armor_torso" : 1,
				"combat_armor" : 1,
				"combat_armor_torso" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"mcl_armor_points" : 8,
				"mcl_armor_toughness" : 3
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_chestplate_netherite.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_chestplate_netherite_empty" : 
		{
			"desc" : "Powered Netherite Chestplate\nEmpty: recharge it in a Power Station\nTorso armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_torso" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_chestplate_netherite.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_helmet_diamond" : 
		{
			"desc" : "Powered Diamond Helmet\nRuns on its battery (750 power), never breaks\nHead armor\nArmor points: 3\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_diamond" : 1,
				"armor_head" : 1,
				"combat_armor" : 1,
				"combat_armor_head" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 3,
				"mcl_armor_toughness" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_diamond.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_helmet_diamond_empty" : 
		{
			"desc" : "Powered Diamond Helmet\nEmpty: recharge it in a Power Station\nHead armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_diamond.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_helmet_gold" : 
		{
			"desc" : "Powered Golden Helmet\nRuns on its battery (500 power), never breaks\nHead armor\nArmor points: 2\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_gold" : 1,
				"armor_head" : 1,
				"combat_armor" : 1,
				"combat_armor_head" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"mcl_armor_points" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_gold.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_helmet_gold_empty" : 
		{
			"desc" : "Powered Golden Helmet\nEmpty: recharge it in a Power Station\nHead armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_gold.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_helmet_iron" : 
		{
			"desc" : "Powered Iron Helmet\nRuns on its battery (300 power), never breaks\nHead armor\nArmor points: 2\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"armor_iron" : 1,
				"combat_armor" : 1,
				"combat_armor_head" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_iron.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_helmet_iron_empty" : 
		{
			"desc" : "Powered Iron Helmet\nEmpty: recharge it in a Power Station\nHead armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_iron.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_helmet_netherite" : 
		{
			"desc" : "Powered Netherite Helmet\nRuns on its battery (1000 power), never breaks\nHead armor\nArmor points: 3\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"armor_netherite" : 1,
				"combat_armor" : 1,
				"combat_armor_head" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"mcl_armor_points" : 3,
				"mcl_armor_toughness" : 3
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_netherite.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_helmet_netherite_empty" : 
		{
			"desc" : "Powered Netherite Helmet\nEmpty: recharge it in a Power Station\nHead armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_netherite.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_hoe_diamond" : 
		{
			"desc" : "Powered Diamond Hoe\nRuns on its battery (750 power), never breaks\nDurability: 1562 uses\nMining speed: Very fast\nDamage: 1\nFull punch interval: 0.25s",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"disable_repair" : 1,
				"hoe" : 1,
				"offhand_item" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "farming_tool_diamondhoe.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 1
				},
				"interval" : 0.25,
				"max_level" : 0
			},
			"type" : "tool"
		},
		"redalert:powered_hoe_diamond_empty" : 
		{
			"desc" : "Powered Diamond Hoe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "farming_tool_diamondhoe.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_hoe_gold" : 
		{
			"desc" : "Powered Golden Hoe\nRuns on its battery (500 power), never breaks\nDurability: 33 uses\nMining speed: Extremely fast\nDamage: 1\nFull punch interval: 1s",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"hoe" : 1,
				"offhand_item" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "farming_tool_goldhoe.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 1
				},
				"interval" : 1,
				"max_level" : 0
			},
			"type" : "tool"
		},
		"redalert:powered_hoe_gold_empty" : 
		{
			"desc" : "Powered Golden Hoe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "farming_tool_goldhoe.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_hoe_iron" : 
		{
			"desc" : "Powered Iron Hoe\nRuns on its battery (300 power), never breaks\nDurability: 251 uses\nMining speed: Fast\nDamage: 1\nFull punch interval: 0.33s",
			"groups" : 
			{
				"dig_speed_class" : 4,
				"disable_repair" : 1,
				"hoe" : 1,
				"offhand_item" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "farming_tool_steelhoe.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 1
				},
				"interval" : 0.33333332999999998,
				"max_level" : 0
			},
			"type" : "tool"
		},
		"redalert:powered_hoe_iron_empty" : 
		{
			"desc" : "Powered Iron Hoe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "farming_tool_steelhoe.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_hoe_netherite" : 
		{
			"desc" : "Powered Netherite Hoe\nRuns on its battery (1000 power), never breaks\nDurability: 2031 uses\nMining speed: Extremely fast\nDamage: 4\nFull punch interval: 0.25s",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"hoe" : 1,
				"offhand_item" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "farming_tool_netheritehoe.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 0.25,
				"max_level" : 0
			},
			"type" : "tool"
		},
		"redalert:powered_hoe_netherite_empty" : 
		{
			"desc" : "Powered Netherite Hoe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "farming_tool_netheritehoe.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_leggings_diamond" : 
		{
			"desc" : "Powered Diamond Leggings\nRuns on its battery (750 power), never breaks\nLegs armor\nArmor points: 6\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_diamond" : 1,
				"armor_legs" : 1,
				"combat_armor" : 1,
				"combat_armor_legs" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 6,
				"mcl_armor_toughness" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_leggings_diamond.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_leggings_diamond_empty" : 
		{
			"desc" : "Powered Diamond Leggings\nEmpty: recharge it in a Power Station\nLegs armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_legs" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_leggings_diamond.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_leggings_gold" : 
		{
			"desc" : "Powered Golden Leggings\nRuns on its battery (500 power), never breaks\nLegs armor\nArmor points: 3\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_gold" : 1,
				"armor_legs" : 1,
				"combat_armor" : 1,
				"combat_armor_legs" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"mcl_armor_points" : 3
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_leggings_gold.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_leggings_gold_empty" : 
		{
			"desc" : "Powered Golden Leggings\nEmpty: recharge it in a Power Station\nLegs armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_legs" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_leggings_gold.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_leggings_iron" : 
		{
			"desc" : "Powered Iron Leggings\nRuns on its battery (300 power), never breaks\nLegs armor\nArmor points: 5\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_iron" : 1,
				"armor_legs" : 1,
				"combat_armor" : 1,
				"combat_armor_legs" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 5
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_leggings_iron.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_leggings_iron_empty" : 
		{
			"desc" : "Powered Iron Leggings\nEmpty: recharge it in a Power Station\nLegs armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_legs" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_leggings_iron.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_leggings_netherite" : 
		{
			"desc" : "Powered Netherite Leggings\nRuns on its battery (1000 power), never breaks\nLegs armor\nArmor points: 6\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_legs" : 1,
				"armor_netherite" : 1,
				"combat_armor" : 1,
				"combat_armor_legs" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"mcl_armor_points" : 6,
				"mcl_armor_toughness" : 3
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_leggings_netherite.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_leggings_netherite_empty" : 
		{
			"desc" : "Powered Netherite Leggings\nEmpty: recharge it in a Power Station\nLegs armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_legs" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_leggings_netherite.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_pick_diamond" : 
		{
			"desc" : "Powered Diamond Pickaxe\nRuns on its battery (750 power), never breaks\nDurability: 1562 uses\nMining speed: Very fast\nBlock breaking strength: 5\nDamage: 5\nFull punch interval: 0.83s",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"pickaxe" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_diamondpick.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 5
				},
				"interval" : 0.83333332999999998,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"redalert:powered_pick_diamond_empty" : 
		{
			"desc" : "Powered Diamond Pickaxe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_diamondpick.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_pick_gold" : 
		{
			"desc" : "Powered Golden Pickaxe\nRuns on its battery (500 power), never breaks\nDurability: 33 uses\nMining speed: Extremely fast\nBlock breaking strength: 2\nDamage: 2\nFull punch interval: 0.83s",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"pickaxe" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_goldpick.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 2
				},
				"interval" : 0.83333332999999998,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"redalert:powered_pick_gold_empty" : 
		{
			"desc" : "Powered Golden Pickaxe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_goldpick.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_pick_iron" : 
		{
			"desc" : "Powered Iron Pickaxe\nRuns on its battery (300 power), never breaks\nDurability: 251 uses\nMining speed: Fast\nBlock breaking strength: 4\nDamage: 4\nFull punch interval: 0.83s",
			"groups" : 
			{
				"dig_speed_class" : 4,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"pickaxe" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_steelpick.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 0.83333332999999998,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"redalert:powered_pick_iron_empty" : 
		{
			"desc" : "Powered Iron Pickaxe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_steelpick.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_pick_netherite" : 
		{
			"desc" : "Powered Netherite Pickaxe\nRuns on its battery (1000 power), never breaks\nDurability: 2031 uses\nMining speed: Extremely fast\nBlock breaking strength: 5\nDamage: 6\nFull punch interval: 0.83s",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"pickaxe" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_netheritepick.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 0.83333332999999998,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"redalert:powered_pick_netherite_empty" : 
		{
			"desc" : "Powered Netherite Pickaxe\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_netheritepick.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_shovel_diamond" : 
		{
			"desc" : "Powered Diamond Shovel\nRuns on its battery (750 power), never breaks\nDurability: 1562 uses\nMining speed: Very fast\nDamage: 5\nFull punch interval: 1s",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"shovel" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_diamondshovel.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 5
				},
				"interval" : 1,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"redalert:powered_shovel_diamond_empty" : 
		{
			"desc" : "Powered Diamond Shovel\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_diamondshovel.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_shovel_gold" : 
		{
			"desc" : "Powered Golden Shovel\nRuns on its battery (500 power), never breaks\nDurability: 33 uses\nMining speed: Extremely fast\nDamage: 2\nFull punch interval: 1s",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"shovel" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_goldshovel.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 2
				},
				"interval" : 1,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"redalert:powered_shovel_gold_empty" : 
		{
			"desc" : "Powered Golden Shovel\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_goldshovel.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_shovel_iron" : 
		{
			"desc" : "Powered Iron Shovel\nRuns on its battery (300 power), never breaks\nDurability: 251 uses\nMining speed: Fast\nDamage: 4\nFull punch interval: 1s",
			"groups" : 
			{
				"dig_speed_class" : 4,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"shovel" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_steelshovel.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 1,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"redalert:powered_shovel_iron_empty" : 
		{
			"desc" : "Powered Iron Shovel\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_steelshovel.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_shovel_netherite" : 
		{
			"desc" : "Powered Netherite Shovel\nRuns on its battery (1000 power), never breaks\nDurability: 2031 uses\nMining speed: Extremely fast\nDamage: 6\nFull punch interval: 1s",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"shovel" : 1,
				"tool" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_netheriteshovel.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 1,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"redalert:powered_shovel_netherite_empty" : 
		{
			"desc" : "Powered Netherite Shovel\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_netheriteshovel.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_sword_diamond" : 
		{
			"desc" : "Powered Diamond Sword\nRuns on its battery (750 power), never breaks\nDurability: 0 uses\nDamage: 7\nFull punch interval: 0.63s\nMining speed: Very fast",
			"groups" : 
			{
				"dig_speed_class" : 5,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_diamondsword.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 7
				},
				"interval" : 0.625,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"redalert:powered_sword_diamond_empty" : 
		{
			"desc" : "Powered Diamond Sword\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_diamondsword.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_sword_gold" : 
		{
			"desc" : "Powered Golden Sword\nRuns on its battery (500 power), never breaks\nDurability: 0 uses\nDamage: 4\nFull punch interval: 0.63s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_goldsword.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 4
				},
				"interval" : 0.625,
				"max_level" : 2
			},
			"type" : "tool"
		},
		"redalert:powered_sword_gold_empty" : 
		{
			"desc" : "Powered Golden Sword\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_goldsword.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_sword_iron" : 
		{
			"desc" : "Powered Iron Sword\nRuns on its battery (300 power), never breaks\nDurability: 0 uses\nDamage: 6\nFull punch interval: 0.63s\nMining speed: Fast",
			"groups" : 
			{
				"dig_speed_class" : 4,
				"disable_repair" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_steelsword.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 6
				},
				"interval" : 0.625,
				"max_level" : 4
			},
			"type" : "tool"
		},
		"redalert:powered_sword_iron_empty" : 
		{
			"desc" : "Powered Iron Sword\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_steelsword.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:powered_sword_netherite" : 
		{
			"desc" : "Powered Netherite Sword\nRuns on its battery (1000 power), never breaks\nDurability: 0 uses\nDamage: 9\nFull punch interval: 0.63s\nMining speed: Extremely fast",
			"groups" : 
			{
				"dig_speed_class" : 6,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"offhand_item" : 1,
				"sword" : 1,
				"weapon" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_netheritesword.png^redalert_powered_mark.png",
			"tool" : 
			{
				"damage" : 
				{
					"fleshy" : 9
				},
				"interval" : 0.625,
				"max_level" : 5
			},
			"type" : "tool"
		},
		"redalert:powered_sword_netherite_empty" : 
		{
			"desc" : "Powered Netherite Sword\nEmpty: recharge it in a Power Station",
			"groups" : 
			{
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1,
				"offhand_item" : 1
			},
			"mod" : "redalert",
			"texture" : "default_tool_netheritesword.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:rsfurnace" : 
		{
			"desc" : "Redstone Furnace\nSmelts twice as fast, no fuel (1 power per second)",
			"groups" : 
			{
				"container" : 4,
				"creative_breakable" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_rsfurnace_top.png",
			"type" : "node"
		},
		"redalert:rsfurnace_on" : 
		{
			"desc" : "Redstone Furnace\nSmelts twice as fast, no fuel (1 power per second)\nLuminance: 6",
			"groups" : 
			{
				"container" : 4,
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 16,
				"pickaxey_dig_diamond" : 16,
				"pickaxey_dig_gold" : 16,
				"pickaxey_dig_iron" : 16,
				"pickaxey_dig_stone" : 16,
				"pickaxey_dig_wood" : 16,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_rsfurnace_top.png",
			"type" : "node"
		},
		"redalert:scuba_copper" : 
		{
			"desc" : "Copper Scuba Helmet\nRuns on its battery (200 power), never breaks\nHead armor\nArmor points: 2\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_copper" : 1,
				"armor_head" : 1,
				"combat_armor" : 1,
				"combat_armor_head" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_copper.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:scuba_copper_empty" : 
		{
			"desc" : "Copper Scuba Helmet\nEmpty: recharge it in a Power Station\nHead armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_copper.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:scuba_diamond" : 
		{
			"desc" : "Diamond Scuba Helmet\nRuns on its battery (750 power), never breaks\nHead armor\nArmor points: 3\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_diamond" : 1,
				"armor_head" : 1,
				"combat_armor" : 1,
				"combat_armor_head" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 3,
				"mcl_armor_toughness" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_diamond.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:scuba_diamond_empty" : 
		{
			"desc" : "Diamond Scuba Helmet\nEmpty: recharge it in a Power Station\nHead armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_diamond.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:scuba_gold" : 
		{
			"desc" : "Golden Scuba Helmet\nRuns on its battery (500 power), never breaks\nHead armor\nArmor points: 2\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_gold" : 1,
				"armor_head" : 1,
				"combat_armor" : 1,
				"combat_armor_head" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"mcl_armor_points" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_gold.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:scuba_gold_empty" : 
		{
			"desc" : "Golden Scuba Helmet\nEmpty: recharge it in a Power Station\nHead armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"disable_repair" : 1,
				"golden" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_gold.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:scuba_iron" : 
		{
			"desc" : "Iron Scuba Helmet\nRuns on its battery (300 power), never breaks\nHead armor\nArmor points: 2\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"armor_iron" : 1,
				"combat_armor" : 1,
				"combat_armor_head" : 1,
				"disable_repair" : 1,
				"mcl_armor_points" : 2
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_iron.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:scuba_iron_empty" : 
		{
			"desc" : "Iron Scuba Helmet\nEmpty: recharge it in a Power Station\nHead armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"disable_repair" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_iron.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:scuba_netherite" : 
		{
			"desc" : "Netherite Scuba Helmet\nRuns on its battery (1000 power), never breaks\nHead armor\nArmor points: 3\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"armor_netherite" : 1,
				"combat_armor" : 1,
				"combat_armor_head" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"mcl_armor_points" : 3,
				"mcl_armor_toughness" : 3
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_netherite.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:scuba_netherite_empty" : 
		{
			"desc" : "Netherite Scuba Helmet\nEmpty: recharge it in a Power Station\nHead armor\n",
			"groups" : 
			{
				"armor" : 1,
				"armor_head" : 1,
				"disable_repair" : 1,
				"fire_immune" : 1,
				"not_in_creative_inventory" : 1
			},
			"mod" : "redalert",
			"texture" : "mcl_armor_inv_helmet_netherite.png^redalert_scuba_icon.png^redalert_powered_mark.png",
			"type" : "tool"
		},
		"redalert:sentry_bot" : 
		{
			"desc" : "Sentry Bot\nRides the rails and throws rocks at hostile mobs",
			"groups" : 
			{
				"minecart" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_sentry_item.png",
			"type" : "craft"
		},
		"redalert:sentry_cart" : 
		{
			"desc" : "Sentry Cart\nRides the rails and throws rocks at hostile mobs",
			"groups" : 
			{
				"minecart" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_cart_sentry_item.png",
			"type" : "craft"
		},
		"redalert:solar" : 
		{
			"desc" : "Solar Generator\nMakes 1 power per second in daylight",
			"groups" : 
			{
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 7,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 4,
				"pickaxey_dig_diamond" : 4,
				"pickaxey_dig_gold" : 4,
				"pickaxey_dig_iron" : 4,
				"pickaxey_dig_stone" : 4,
				"pickaxey_dig_wood" : 4
			},
			"mod" : "redalert",
			"texture" : "redalert_solar_top.png",
			"type" : "node"
		},
		"redalert:spotlight" : 
		{
			"desc" : "Spotlight\nA beam on a powered network (1 power per second)",
			"groups" : 
			{
				"creative_breakable" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_spotlight_side.png",
			"type" : "node"
		},
		"redalert:spotlight_on" : 
		{
			"desc" : "Spotlight\nA beam on a powered network (1 power per second)\nLuminance: 4",
			"groups" : 
			{
				"creative_breakable" : 1,
				"not_in_creative_inventory" : 1,
				"opaque" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 13,
				"pickaxey_dig_diamond" : 13,
				"pickaxey_dig_gold" : 13,
				"pickaxey_dig_iron" : 13,
				"pickaxey_dig_stone" : 13,
				"pickaxey_dig_wood" : 13,
				"solid" : 1,
				"unmovable_by_piston" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_spotlight_side.png",
			"type" : "node"
		},
		"redalert:station_rail" : 
		{
			"desc" : "Station Rail\nPowered stop: holds a cart until the Power Hoppers beside it are done, then sends it on",
			"groups" : 
			{
				"attached_node" : 1,
				"connect_to_raillike" : 1,
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 10,
				"no_spawning_inside" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 5,
				"pickaxey_dig_diamond" : 5,
				"pickaxey_dig_gold" : 5,
				"pickaxey_dig_iron" : 5,
				"pickaxey_dig_stone" : 5,
				"pickaxey_dig_wood" : 5,
				"rail" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_woodrail.png^redalert_plug.png",
			"type" : "node"
		},
		"redalert:wire" : 
		{
			"desc" : "Power Wire\nCarries power (not signals) to machines and powered blocks",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 0,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redstone_redstone_dust.png^[colorizehsl:28:95:28",
			"type" : "node"
		},
		"redalert:wire_03" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_05" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_06" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_07" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_09" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_0a" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_0b" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_0c" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_0d" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_0e" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_0f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_13" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_15" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_17" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_19" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_1b" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_1d" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_1f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_23" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_26" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_27" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_2a" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_2b" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_2e" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_2f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_33" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_37" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_3b" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_3f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_45" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_46" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_47" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_4c" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_4d" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_4e" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_4f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_55" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_57" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_5d" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_5f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_66" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_67" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_6e" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_6f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_77" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_7f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_89" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_8a" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_8b" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_8c" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_8d" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_8e" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_8f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_99" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_9b" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_9d" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_9f" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_aa" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_ab" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_ae" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_af" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_bb" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_bf" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_cc" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_cd" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_ce" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_cf" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_dd" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_df" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_ee" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_ef" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wire_face_up" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "[fill:16x16:#ffffff",
			"type" : "node"
		},
		"redalert:wire_face_xn" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "[fill:16x16:#ffffff",
			"type" : "node"
		},
		"redalert:wire_face_xp" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "[fill:16x16:#ffffff",
			"type" : "node"
		},
		"redalert:wire_face_zn" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "[fill:16x16:#ffffff",
			"type" : "node"
		},
		"redalert:wire_face_zp" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "[fill:16x16:#ffffff",
			"type" : "node"
		},
		"redalert:wire_ff" : 
		{
			"desc" : "Power Wire",
			"groups" : 
			{
				"attached_node" : 1,
				"craftitem" : 1,
				"creative_breakable" : 1,
				"destroy_by_lava_flow" : 1,
				"dig_by_piston" : 1,
				"dig_by_water" : 1,
				"dig_immediate" : 3,
				"not_in_creative_inventory" : 1,
				"redalert_wire" : 1,
				"unsticky" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_wire_dot.png^redalert_wire_line.png^(redalert_wire_line.png^[transformR90)",
			"type" : "node"
		},
		"redalert:wood_rail" : 
		{
			"desc" : "Wood Rail\nCheap track, slows minecarts down",
			"groups" : 
			{
				"attached_node" : 1,
				"connect_to_raillike" : 1,
				"creative_breakable" : 1,
				"handy" : 1,
				"handy_dig" : 10,
				"no_spawning_inside" : 1,
				"pickaxey" : 1,
				"pickaxey_dig_default" : 5,
				"pickaxey_dig_diamond" : 5,
				"pickaxey_dig_gold" : 5,
				"pickaxey_dig_iron" : 5,
				"pickaxey_dig_stone" : 5,
				"pickaxey_dig_wood" : 5,
				"rail" : 1,
				"transport" : 1
			},
			"mod" : "redalert",
			"texture" : "redalert_woodrail.png",
			"type" : "node"
		},
		"tameful:lead" : 
		{
			"desc" : "Lead",
			"groups" : 
			{
				"tool" : 1
			},
			"mod" : "tameful",
			"texture" : "tameful_lead.png",
			"type" : "craft"
		}
	},
	"legendary" : 
	{
		"bolt" : 
		{
			"base" : 4,
			"per_level" : 2,
			"radius" : 3
		},
		"chance" : 15,
		"cooldown_factor" : 3,
		"dur_base" : 10,
		"dur_per_level" : 5,
		"effect_names" : 
		{
			"conduit_power" : "Conduit Power",
			"dolphin_grace" : "Dolphin's Grace",
			"fire_resistance" : "Fire Resistance",
			"health_boost" : "Health Boost",
			"night_vision" : "Night Vision",
			"slow_falling" : "Slow Falling",
			"water_breathing" : "Water Breathing"
		},
		"lightning_chance" : 20,
		"order" : 
		[
			"apollo",
			"ares",
			"artemis",
			"athena",
			"demeter",
			"dionysus",
			"freya",
			"hades",
			"hel",
			"hephaestus",
			"hermes",
			"loki",
			"odin",
			"poseidon",
			"skadi",
			"thor",
			"tyr",
			"zeus"
		],
		"themes" : 
		{
			"apollo" : 
			{
				"armor" : 
				[
					[
						"hurt",
						"regeneration"
					],
					[
						"ench",
						"fire_protection"
					]
				],
				"desc" : "sun, healing, archery",
				"melee" : 
				[
					[
						"ench",
						"smite"
					],
					[
						"ench",
						"fire_aspect"
					]
				],
				"name" : "Apollo",
				"ranged" : 
				[
					[
						"ench",
						"flame"
					],
					[
						"ench",
						"power"
					],
					[
						"ench",
						"multishot"
					]
				],
				"tool" : 
				[
					[
						"on",
						"night_vision"
					],
					[
						"ench",
						"efficiency"
					]
				]
			},
			"ares" : 
			{
				"armor" : 
				[
					[
						"ench",
						"thorns"
					],
					[
						"ench",
						"protection"
					],
					[
						"hurt",
						"strength"
					]
				],
				"desc" : "war",
				"melee" : 
				[
					[
						"ench",
						"sharpness"
					],
					[
						"ench",
						"knockback"
					],
					[
						"hit",
						"weakness"
					]
				],
				"name" : "Ares",
				"ranged" : 
				[
					[
						"ench",
						"power"
					],
					[
						"ench",
						"punch"
					],
					[
						"hit",
						"weakness"
					]
				],
				"shield" : 
				[
					[
						"hurt",
						"strength"
					],
					[
						"hurt",
						"resistance"
					]
				],
				"tool" : 
				[
					[
						"ench",
						"efficiency"
					]
				]
			},
			"artemis" : 
			{
				"armor" : 
				[
					[
						"on",
						"night_vision"
					],
					[
						"on",
						"swiftness"
					]
				],
				"desc" : "the hunt",
				"name" : "Artemis",
				"ranged" : 
				[
					[
						"ench",
						"power"
					],
					[
						"ench",
						"punch"
					],
					[
						"ench",
						"flame"
					],
					[
						"hit",
						"slowness"
					],
					[
						"on",
						"night_vision"
					],
					[
						"ench",
						"piercing"
					]
				]
			},
			"athena" : 
			{
				"armor" : 
				[
					[
						"ench",
						"protection"
					],
					[
						"ench",
						"projectile_protection"
					],
					[
						"hurt",
						"resistance"
					],
					[
						"hurt",
						"absorption"
					]
				],
				"desc" : "wisdom and defense",
				"melee" : 
				[
					[
						"ench",
						"smite"
					],
					[
						"hit",
						"weakness"
					]
				],
				"name" : "Athena",
				"ranged" : 
				[
					[
						"ench",
						"power"
					],
					[
						"hit",
						"slowness"
					]
				],
				"shield" : 
				[
					[
						"hurt",
						"resistance"
					],
					[
						"hurt",
						"absorption"
					]
				],
				"tool" : 
				[
					[
						"ench",
						"efficiency"
					],
					[
						"ench",
						"silk_touch"
					]
				]
			},
			"demeter" : 
			{
				"armor" : 
				[
					[
						"hurt",
						"regeneration"
					],
					[
						"ench",
						"protection"
					]
				],
				"desc" : "the harvest",
				"melee" : 
				[
					[
						"ench",
						"sharpness"
					],
					[
						"hit",
						"poison"
					]
				],
				"name" : "Demeter",
				"shield" : 
				[
					[
						"hurt",
						"regeneration"
					]
				],
				"tool" : 
				[
					[
						"ench",
						"fortune"
					],
					[
						"ench",
						"efficiency"
					],
					[
						"on",
						"haste"
					]
				]
			},
			"dionysus" : 
			{
				"armor" : 
				[
					[
						"on",
						"leaping"
					],
					[
						"hurt",
						"absorption"
					],
					[
						"ench",
						"feather_falling"
					]
				],
				"desc" : "wine and revelry",
				"melee" : 
				[
					[
						"hit",
						"weakness"
					],
					[
						"hit",
						"slowness"
					],
					[
						"ench",
						"knockback"
					]
				],
				"name" : "Dionysus",
				"ranged" : 
				[
					[
						"hit",
						"slowness"
					],
					[
						"ench",
						"punch"
					]
				],
				"tool" : 
				[
					[
						"on",
						"luck"
					],
					[
						"ench",
						"fortune"
					]
				]
			},
			"freya" : 
			{
				"armor" : 
				[
					[
						"hurt",
						"regeneration"
					],
					[
						"hurt",
						"absorption"
					],
					[
						"hurt",
						"health_boost"
					],
					[
						"ench",
						"protection"
					]
				],
				"desc" : "love and seidr",
				"name" : "Freya",
				"shield" : 
				[
					[
						"hurt",
						"regeneration"
					],
					[
						"hurt",
						"absorption"
					]
				]
			},
			"hades" : 
			{
				"armor" : 
				[
					[
						"hurt",
						"invisibility"
					],
					[
						"ench",
						"soul_speed"
					],
					[
						"ench",
						"projectile_protection"
					]
				],
				"desc" : "the underworld",
				"melee" : 
				[
					[
						"ench",
						"bane_of_arthropods"
					],
					[
						"ench",
						"smite"
					],
					[
						"hit",
						"withering"
					]
				],
				"name" : "Hades",
				"ranged" : 
				[
					[
						"hit",
						"withering"
					],
					[
						"ench",
						"power"
					]
				],
				"shield" : 
				[
					[
						"hurt",
						"invisibility"
					],
					[
						"hurt",
						"resistance"
					]
				],
				"tool" : 
				[
					[
						"ench",
						"silk_touch"
					],
					[
						"on",
						"night_vision"
					]
				]
			},
			"hel" : 
			{
				"armor" : 
				[
					[
						"hurt",
						"resistance"
					],
					[
						"ench",
						"protection"
					]
				],
				"desc" : "the realm of the dead",
				"melee" : 
				[
					[
						"ench",
						"smite"
					],
					[
						"hit",
						"withering"
					],
					[
						"ench",
						"bane_of_arthropods"
					]
				],
				"name" : "Hel",
				"shield" : 
				[
					[
						"hurt",
						"resistance"
					]
				]
			},
			"hephaestus" : 
			{
				"armor" : 
				[
					[
						"ench",
						"fire_protection"
					],
					[
						"hurt",
						"fire_resistance"
					]
				],
				"desc" : "forge and fire",
				"melee" : 
				[
					[
						"ench",
						"fire_aspect"
					],
					[
						"ench",
						"sharpness"
					]
				],
				"name" : "Hephaestus",
				"ranged" : 
				[
					[
						"ench",
						"flame"
					],
					[
						"ench",
						"power"
					]
				],
				"shield" : 
				[
					[
						"hurt",
						"fire_resistance"
					]
				],
				"tool" : 
				[
					[
						"ench",
						"efficiency"
					],
					[
						"ench",
						"silk_touch"
					],
					[
						"on",
						"haste"
					]
				]
			},
			"hermes" : 
			{
				"armor" : 
				[
					[
						"ench",
						"feather_falling"
					],
					[
						"on",
						"swiftness"
					],
					[
						"on",
						"leaping"
					],
					[
						"on",
						"slow_falling"
					]
				],
				"desc" : "speed",
				"melee" : 
				[
					[
						"on",
						"swiftness"
					],
					[
						"ench",
						"knockback"
					]
				],
				"name" : "Hermes",
				"ranged" : 
				[
					[
						"ench",
						"quick_charge"
					],
					[
						"on",
						"swiftness"
					]
				],
				"tool" : 
				[
					[
						"ench",
						"efficiency"
					],
					[
						"on",
						"swiftness"
					]
				]
			},
			"loki" : 
			{
				"armor" : 
				[
					[
						"hurt",
						"invisibility"
					]
				],
				"desc" : "the trickster",
				"melee" : 
				[
					[
						"hit",
						"slowness"
					],
					[
						"hit",
						"weakness"
					],
					[
						"hit",
						"blindness"
					]
				],
				"name" : "Loki",
				"ranged" : 
				[
					[
						"hit",
						"blindness"
					],
					[
						"hit",
						"slowness"
					]
				],
				"shield" : 
				[
					[
						"hurt",
						"invisibility"
					]
				]
			},
			"odin" : 
			{
				"armor" : 
				[
					[
						"on",
						"night_vision"
					],
					[
						"hurt",
						"resistance"
					]
				],
				"desc" : "wisdom and war",
				"melee" : 
				[
					[
						"ench",
						"sharpness"
					],
					[
						"hit",
						"blindness"
					]
				],
				"name" : "Odin",
				"ranged" : 
				[
					[
						"ench",
						"power"
					],
					[
						"hit",
						"blindness"
					]
				],
				"tool" : 
				[
					[
						"on",
						"night_vision"
					],
					[
						"ench",
						"fortune"
					]
				]
			},
			"poseidon" : 
			{
				"armor" : 
				[
					[
						"ench",
						"respiration"
					],
					[
						"ench",
						"depth_strider"
					],
					[
						"on",
						"water_breathing"
					],
					[
						"on",
						"dolphin_grace"
					],
					[
						"on",
						"conduit_power"
					]
				],
				"desc" : "the sea",
				"melee" : 
				[
					[
						"ench",
						"impaling"
					],
					[
						"ench",
						"riptide"
					],
					[
						"ench",
						"loyalty"
					],
					[
						"hit",
						"slowness"
					]
				],
				"name" : "Poseidon",
				"ranged" : 
				[
					[
						"ench",
						"power"
					],
					[
						"on",
						"water_breathing"
					]
				],
				"tool" : 
				[
					[
						"ench",
						"efficiency"
					],
					[
						"on",
						"conduit_power"
					],
					[
						"on",
						"water_breathing"
					]
				]
			},
			"skadi" : 
			{
				"armor" : 
				[
					[
						"ench",
						"frost_walker"
					],
					[
						"ench",
						"depth_strider"
					],
					[
						"hurt",
						"resistance"
					]
				],
				"desc" : "winter and the hunt",
				"melee" : 
				[
					[
						"hit",
						"slowness"
					],
					[
						"hit",
						"fatigue"
					]
				],
				"name" : "Skadi",
				"ranged" : 
				[
					[
						"ench",
						"power"
					],
					[
						"hit",
						"slowness"
					],
					[
						"ench",
						"punch"
					]
				]
			},
			"thor" : 
			{
				"armor" : 
				[
					[
						"ench",
						"blast_protection"
					],
					[
						"ench",
						"thorns"
					]
				],
				"desc" : "thunder",
				"melee" : 
				[
					[
						"hit",
						"lightning"
					],
					[
						"ench",
						"density"
					],
					[
						"ench",
						"wind_burst"
					],
					[
						"ench",
						"knockback"
					]
				],
				"name" : "Thor",
				"tool" : 
				[
					[
						"ench",
						"efficiency"
					]
				]
			},
			"tyr" : 
			{
				"armor" : 
				[
					[
						"ench",
						"protection"
					],
					[
						"hurt",
						"resistance"
					]
				],
				"desc" : "justice and single combat",
				"melee" : 
				[
					[
						"ench",
						"sharpness"
					],
					[
						"ench",
						"breach"
					],
					[
						"ench",
						"knockback"
					]
				],
				"name" : "Tyr",
				"shield" : 
				[
					[
						"hurt",
						"resistance"
					]
				]
			},
			"zeus" : 
			{
				"armor" : 
				[
					[
						"ench",
						"blast_protection"
					],
					[
						"ench",
						"projectile_protection"
					]
				],
				"desc" : "the sky and lightning",
				"melee" : 
				[
					[
						"hit",
						"lightning"
					],
					[
						"ench",
						"sharpness"
					],
					[
						"ench",
						"channeling"
					],
					[
						"ench",
						"riptide"
					]
				],
				"name" : "Zeus",
				"ranged" : 
				[
					[
						"hit",
						"lightning"
					],
					[
						"ench",
						"power"
					]
				]
			}
		}
	},
	"loot" : 
	{
		"boss_legend" : 10,
		"drop" : 5,
		"ingot" : 5,
		"mob_legend" : 2,
		"mob_property" : 15,
		"side_legend" : 3,
		"side_property" : 25
	},
	"medieval" : 
	{
		"mace" : 
		{
			"push" : 6,
			"radius" : 3.5,
			"target_push" : 9
		},
		"sweep" : 
		{
			"factor" : 0.5,
			"radius" : 2.5
		}
	},
	"mobcrate" : 
	{
		"settings" : 
		{
			"allow_bosses" : false,
			"allow_other_players_pets" : false,
			"blacklist" : ""
		}
	},
	"multiversatile" : 
	{
		"dimensions" : 
		[
			{
				"build_height" : 128,
				"name" : "Nether",
				"slots" : 0
			},
			{
				"build_height" : 320,
				"name" : "End",
				"slots" : 0
			},
			{
				"build_height" : 79,
				"name" : "Dungeon",
				"slots" : 10
			},
			{
				"build_height" : 320,
				"name" : "Overworld",
				"slots" : 0
			}
		],
		"margin" : 64
	},
	"nosleep" : 
	{
		"settings" : 
		{
			"allow_sleeping" : false
		}
	},
	"peaceandquiet" : 
	{
		"settings" : 
		{
			"hide_advancements" : true
		}
	},
	"populations" : 
	{
		"armor_choices" : 
		[
			"none",
			"leather",
			"chain",
			"copper",
			"iron",
			"gold",
			"diamond",
			"netherite"
		],
		"combat" : 
		{
			"adult_hp" : 40,
			"call_range" : 32,
			"child_hp" : 20,
			"help_per_hit" : 0.10000000000000001,
			"max_help" : 0.59999999999999998,
			"memory" : 10,
			"range" : 32
		},
		"settings" : 
		{
			"stronger_golems" : true,
			"villager_armor" : "leather",
			"villager_sword" : "stone",
			"villagers_can_aid_others" : true,
			"villagers_defend_themselves" : true
		},
		"sword_choices" : 
		[
			"wood",
			"stone",
			"copper",
			"iron",
			"gold",
			"diamond",
			"netherite"
		]
	},
	"spawnmanager" : 
	{
		"settings" : 
		{
			"creature_cap" : 12,
			"creature_min" : 14,
			"rare_cap" : 1,
			"rare_min" : 3
		}
	},
	"tameful" : 
	{
		"animals" : 
		{
			"bees:bee" : 
			{
				"foods" : 
				[
					"any flower",
					"Sugar"
				],
				"name" : "Bee",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 4,
					"crit" : 5,
					"hp" : 40,
					"jump" : 1,
					"speed" : 8,
					"weapon" : "wood"
				}
			},
			"mobs_mc:bat" : 
			{
				"foods" : 
				[
					"Spider Eye",
					"Fermented Spider Eye"
				],
				"name" : "Bat",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 5,
					"crit" : 10,
					"hp" : 30,
					"jump" : "fly",
					"speed" : 8,
					"weapon" : "stone"
				}
			},
			"mobs_mc:chicken" : 
			{
				"foods" : 
				[
					"Wheat Seeds",
					"Melon Seeds",
					"Pumpkin Seeds",
					"Beetroot Seeds"
				],
				"name" : "Chicken",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 4,
					"crit" : 5,
					"hp" : 30,
					"jump" : 1,
					"speed" : 8,
					"weapon" : "wood"
				}
			},
			"mobs_mc:cow" : 
			{
				"foods" : 
				[
					"Wheat",
					"Potato",
					"Apple",
					"Carrot",
					"Pumpkin",
					"Sugar Canes"
				],
				"name" : "Cow",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 4,
					"crit" : 5,
					"hp" : 40,
					"jump" : 1,
					"speed" : 7,
					"weapon" : "wood"
				}
			},
			"mobs_mc:donkey" : 
			{
				"foods" : 
				[
					"Apple",
					"Golden Apple",
					"Wheat",
					"Carrot",
					"Sugar",
					"Hay Bale"
				],
				"name" : "Donkey",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 5,
					"crit" : 10,
					"hp" : 40,
					"jump" : 1,
					"speed" : 8,
					"weapon" : "stone"
				}
			},
			"mobs_mc:horse" : 
			{
				"foods" : 
				[
					"Apple",
					"Golden Apple",
					"Wheat",
					"Carrot",
					"Sugar",
					"Hay Bale"
				],
				"name" : "Horse",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 5,
					"crit" : 10,
					"hp" : 40,
					"jump" : 2,
					"speed" : 8,
					"weapon" : "stone"
				}
			},
			"mobs_mc:llama" : 
			{
				"foods" : 
				[
					"Wheat",
					"Hay Bale",
					"Apple",
					"Carrot"
				],
				"name" : "Llama",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 4,
					"crit" : 5,
					"hp" : 40,
					"jump" : 1,
					"speed" : 6,
					"weapon" : "wood"
				}
			},
			"mobs_mc:mooshroom" : 
			{
				"foods" : 
				[
					"Wheat",
					"Potato",
					"Apple",
					"Carrot",
					"Red Mushroom",
					"Brown Mushroom"
				],
				"name" : "Mooshroom",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 4,
					"crit" : 5,
					"hp" : 40,
					"jump" : 1,
					"speed" : 7,
					"weapon" : "wood"
				}
			},
			"mobs_mc:mule" : 
			{
				"foods" : 
				[
					"Apple",
					"Golden Apple",
					"Wheat",
					"Carrot",
					"Sugar",
					"Hay Bale"
				],
				"name" : "Mule",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 5,
					"crit" : 10,
					"hp" : 40,
					"jump" : 1,
					"speed" : 8,
					"weapon" : "stone"
				}
			},
			"mobs_mc:ocelot" : 
			{
				"foods" : 
				[
					"Raw Cod",
					"Raw Salmon",
					"Tropical Fish",
					"Pufferfish",
					"Cooked Cod",
					"Cooked Salmon",
					"Raw Chicken",
					"Cooked Chicken"
				],
				"name" : "Ocelot",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 6,
					"crit" : 20,
					"hp" : 40,
					"jump" : 2,
					"speed" : 8,
					"weapon" : "iron"
				}
			},
			"mobs_mc:parrot" : 
			{
				"foods" : 
				[
					"Wheat Seeds",
					"Melon Seeds",
					"Pumpkin Seeds",
					"Beetroot Seeds",
					"Apple",
					"Sweet Berry"
				],
				"name" : "Parrot",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 4,
					"crit" : 5,
					"hp" : 30,
					"jump" : "fly",
					"speed" : 8,
					"weapon" : "wood"
				}
			},
			"mobs_mc:pig" : 
			{
				"foods" : 
				[
					"Potato",
					"Carrot",
					"Beetroot",
					"Apple",
					"Red Mushroom",
					"Brown Mushroom"
				],
				"name" : "Pig",
				"stats" : 
				{
					"armor" : "chain",
					"armor_points" : 5,
					"attack" : 4,
					"crit" : 10,
					"hp" : 50,
					"jump" : 1,
					"speed" : 8,
					"weapon" : "wood"
				}
			},
			"mobs_mc:polar_bear" : 
			{
				"foods" : 
				[
					"Raw Cod",
					"Raw Salmon",
					"Tropical Fish",
					"Pufferfish",
					"Cooked Cod",
					"Cooked Salmon",
					"Raw Porkchop",
					"Cooked Porkchop",
					"Raw Beef",
					"Steak",
					"Raw Mutton",
					"Cooked Mutton",
					"Raw Chicken",
					"Cooked Chicken",
					"Raw Rabbit",
					"Cooked Rabbit"
				],
				"name" : "Polar Bear",
				"stats" : 
				{
					"armor" : "netherite",
					"armor_points" : 8,
					"attack" : 8,
					"crit" : 10,
					"hp" : 60,
					"jump" : 1,
					"speed" : 6,
					"weapon" : "netherite"
				}
			},
			"mobs_mc:rabbit" : 
			{
				"foods" : 
				[
					"Carrot",
					"Golden Carrot",
					"Dandelion",
					"Apple"
				],
				"name" : "Rabbit",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 4,
					"crit" : 5,
					"hp" : 30,
					"jump" : 2,
					"speed" : 8,
					"weapon" : "wood"
				}
			},
			"mobs_mc:sheep" : 
			{
				"foods" : 
				[
					"Wheat",
					"Potato",
					"Apple",
					"Carrot"
				],
				"name" : "Sheep",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 4,
					"crit" : 5,
					"hp" : 30,
					"jump" : 1,
					"speed" : 6,
					"weapon" : "wood"
				}
			},
			"mobs_mc:skeleton_horse" : 
			{
				"foods" : 
				[
					"Rotten Flesh",
					"Bone"
				],
				"name" : "Skeleton Horse",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 5,
					"crit" : 10,
					"hp" : 40,
					"jump" : 2,
					"speed" : 8,
					"weapon" : "stone"
				}
			},
			"mobs_mc:strider" : 
			{
				"foods" : 
				[
					"Warped Fungus"
				],
				"name" : "Strider",
				"stats" : 
				{
					"armor" : "chain",
					"armor_points" : 5,
					"attack" : 5,
					"crit" : 5,
					"hp" : 40,
					"jump" : 1,
					"speed" : 6,
					"weapon" : "stone"
				}
			},
			"mobs_mc:wolf" : 
			{
				"foods" : 
				[
					"Raw Porkchop",
					"Cooked Porkchop",
					"Raw Beef",
					"Steak",
					"Raw Mutton",
					"Cooked Mutton",
					"Raw Chicken",
					"Cooked Chicken",
					"Raw Rabbit",
					"Cooked Rabbit"
				],
				"name" : "Wolf",
				"stats" : 
				{
					"armor" : "chain",
					"armor_points" : 5,
					"attack" : 6,
					"crit" : 30,
					"hp" : 30,
					"jump" : 1,
					"speed" : 8,
					"weapon" : "iron"
				}
			},
			"mobs_mc:zombie_horse" : 
			{
				"foods" : 
				[
					"Rotten Flesh",
					"Bone"
				],
				"name" : "Zombie Horse",
				"stats" : 
				{
					"armor" : "leather",
					"armor_points" : 3,
					"attack" : 5,
					"crit" : 10,
					"hp" : 40,
					"jump" : 2,
					"speed" : 8,
					"weapon" : "stone"
				}
			}
		},
		"settings" : 
		{
			"consume_lead" : true,
			"downed_seconds" : 30,
			"follow_teleport" : 24,
			"immersive_taming" : true,
			"immortal" : true,
			"max_summoned" : 1,
			"max_tames" : 10,
			"regen_health" : true,
			"show_health" : false,
			"show_name" : true,
			"show_owner" : false
		},
		"walk_speed" : 6
	},
	"wavematrix" : 
	{
		"bundled" : 12,
		"discs" : 8,
		"settings" : 
		{
			"continuous" : false,
			"favorites_only" : false,
			"mode" : "shuffle",
			"show_name" : true,
			"volume" : 0.5
		}
	}
}
;
