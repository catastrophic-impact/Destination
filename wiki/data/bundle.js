window.WIKI={mods:[],pages:[],mod:function(m){this.mods.push(m)},page:function(p){this.pages.push(p)}};
WIKI.site = {
  project: "Destination",
  tagline: "Tame pets, live among villagers, delve into dungeons and wield legendary gear: Mineclonia on Luanti, made bigger.",
  repo: "https://github.com/catastrophic-impact/Destination",
  version: "1.1.2",
  engine: "Luanti 5.x (bundled)",
  base: "Mineclonia a7cfd9e"
};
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
WIKI.mod({
  id: "bees", name: "Bees", group: "Mobs", icon: "B", hue: 55,
  summary: "Bees with real hives: they live in them, come out to forage, sting when angry, and can be bred.",
  page: {
    requires: "Mineclonia (uses its beehives and honey)",
    install: "Server (works in single player too)",
    modid: "bees",
    intro: "A bee mob for Mineclonia that really lives in hives. Bees fly out in the day, find their way home, can be bred with flowers, and get angry when you hurt them or take their honey without smoke.",
    sections: [
      { id: "hives", title: "Hives", blocks: [
        { ul: [
          "A bee nest or beehive holds up to **{{gen.bees.hive_max}}** bees. The hive itself keeps the count, so bees inside are always accounted for.",
          "Natural nests start with 2 to 4 bees. A beehive you build starts empty.",
          "Bees come out on their own in the daytime, in clear weather, when there is a flower within 16 blocks, one at a time. A bee that just went in stays in for about 2 minutes.",
          "A bee finds its hive again, flies in when it touches the hive's face, and leaves a trail of crumbs back when the direct way is blocked. A bee never goes more than 22 blocks from its hive.",
          "Breaking a hive with **Silk Touch** keeps the bees inside. Without it the bees come out angry, unless there is a lit campfire below."
        ] },
        { shots: [ { img: "img/shots/bees/nest.jpg", cap: "A bee at its nest, among the flowers" } ] }
      ] },
      { id: "anger", title: "Angry bees", blocks: [
        { ul: [
          "Hurt a bee, break its hive, or take honey without smoke, and the bees come out angry. They get red eyes, move twice as fast and chase you.",
          "Anger lasts **{{gen.bees.anger_seconds}} seconds**. Smoke calms them.",
          "A sting does 2 damage and gives 10 seconds of poison. The bee that stung dies about **{{gen.bees.sting_die_after}} seconds** later.",
          "Bees never sting creative players."
        ] }
      ] },
      { id: "breeding", title: "Breeding and wild bees", blocks: [
        { ul: [
          "Feed two adult bees any flower and they make a baby. The baby is wild, and uses hives like an adult. With Tameful's Immersive taming (the default) a flower first asks whether to breed or tame the bee.",
          "Wild bees spawn rarely, in groups of 2 to 3, on grass in flowery biomes (Plains, Sunflower Plains, Flower Forest and Meadow). They have their own small spawn limit, so they do not compete with cows and sheep (see Spawn Manager).",
          "You can tame a bee with Tameful: a pet bee stays with you and ignores hives. A released bee looks for a hive again."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { p: "These are debugging helpers. They need Creative mode." },
        { gencmd: "bees_hive" },
        { gencmd: "bees_in" },
        { gencmd: "bees_out" },
        { gencmd: "bees_why" }
      ] }
    ]
  }
});
WIKI.mod({
  id: "conflictresolution", name: "Conflict Resolution", group: "Utility", icon: "R", hue: 330,
  summary: "Turn player-versus-player damage on or off and protect tamed animals.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "conflictresolution",
    intro: "Keep the peace on a shared world: turn player-versus-player damage on or off, and protect tamed animals from other players.",
    sections: [
      { id: "rules", title: "The rules", blocks: [
        { table: { head: ["Rule", "What it does"], rows: [
          ["PvP", "When off, players can't hurt each other. Off by default."],
          ["Protect pets", "Other players can't hurt your tamed animals. On by default."],
          ["Protect own pets", "You can't hurt your own tamed animals either. On by default."]
        ] } },
        { shots: [ { img: "img/shots/conflictresolution/screen.jpg", cap: "The Conflict Resolution screen" } ] }
      ] },
      { id: "attacks", title: "What counts as a player's attack", blocks: [
        { ul: [
          "Punches and weapons, arrows, tridents, snowballs and thrown potions of the player.",
          "Hits by the player's tamed animals and Red Alert sentry bots (counted as their owner).",
          "TNT the player lit with flint and steel, a fire charge or a flaming arrow.",
          "Chain-reaction TNT, and TNT set off by redstone or fire, is not attributed to anyone.",
          "Harm with no player behind it (lava, fire, wild mobs) is never blocked."
        ] }
      ] },
      { id: "blocked", title: "What a blocked attack does", blocks: [
        { ul: [
          "Nothing happens to the target: no damage, knockback or fire, and the animal doesn't turn on you or run away.",
          "Arrows and tridents fly through a protected target.",
          "Harmful potion effects (poison, withering, slowness and so on) and instant harming don't take hold, from splash potions, lingering clouds or tipped arrows.",
          "Tamed animals and sentry bots don't go after a target they may not hurt.",
          "A blocked attacker sees a short message in the action bar.",
          "Exception: a protected target caught in a TNT blast takes no damage but is still pushed."
        ] },
        { p: "Changes to the rules are announced in chat." }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "pvp" },
        { cmds: [
          ["/pvp", "Show the current settings (everyone)."],
          ["/pvp on | off", "Turn PvP on or off (world owner or server privilege)."],
          ["/pvp pets on | off", "Protect other players' pets on or off (same)."],
          ["/pvp ownpets on | off", "Protect your own pets from you on or off (same)."]
        ] },
        { gencmd: "cr" },
        { p: "Opens the settings screen. Everyone can look; only the owner or a player with the server privilege can change them." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Saved in the mod's storage in the world." },
        { gensettings: "conflictresolution", desc: {
          pvp: "Players can hurt each other.",
          protect_pets: "Other players' pets are protected.",
          protect_own: "Owners can't hurt their own pets."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "Works with Tameful pets and any tamed animal that has an owner.",
          "With HQ installed, a Conflict Resolution button in the HQ list runs `/cr`."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "dungeoneer", name: "Dungeoneer", group: "World", icon: "D", hue: 18, featured: true,
  summary: "Linear dungeons in their own dimension: tiers 1-6, nine types, keys, bosses and loot.",
  page: {
    requires: "Mineclonia, Multiversatile (included), uikit (included)",
    install: "Server (works in single player too)",
    modid: "dungeoneer",
    hero: { img: "img/shots/dungeoneer/hero.jpg" },
    intro: "Random dungeons that are built when you ask for one, in a dimension of their own. Every run is different, every monster is placed by hand (nothing spawns on its own), and a boss waits at the far end. A dungeon is taken away again when nobody has been inside for a while. You enter through a small portal that you light with a key.",
    sections: [
      { id: "types", title: "The nine dungeon types", blocks: [
        { p: "Each type has its own shape, look, props and monsters. A key always opens a dungeon of its own type. Rooms differ in size and every run has a different layout." },
        { cards: [
          { title: "Castle", img: "img/shots/dungeoneer/type_castle.jpg", text: "One winding path of rooms and hallways across a 6 x 5 grid. Start room in the west, boss room at the far end." },
          { title: "Sunken Temple", img: "img/shots/dungeoneer/type_sunken.jpg", text: "A descent down five levels by ramps. Wading pools and waterfalls in closed alcoves, never flooded levels." },
          { title: "Storm Citadel", img: "img/shots/dungeoneer/type_storm.jpg", text: "A climb up five levels. Chasm rooms with stairs, a boss hall with lightning rods, and lightning with thunder while you are in." },
          { title: "Overgrown Ruin", img: "img/shots/dungeoneer/type_overgrown.jpg", text: "Long wide streets of a buried jungle city: moss, roots and hanging vines, gardens and skylights." },
          { title: "Catacombs", img: "img/shots/dungeoneer/type_catacombs.jpg", text: "A dim maze of tombs with dead ends (side chests wait in them), bones and cobwebs, an ossuary and a tomb-hall boss room. Fewer monsters per room." },
          { title: "Forge", img: "img/shots/dungeoneer/type_forge.jpg", text: "Hexagonal chambers and winding corridors, some with a lava river in the middle lane. Three levels down, boss hall with lava wells." },
          { title: "Abandoned Mine", img: "img/shots/dungeoneer/type_mine.jpg", text: "Four levels down by ramps. Winding tunnels with timber supports, ore veins in the walls, cavern rooms with rock spikes." },
          { title: "Sand Tomb", img: "img/shots/dungeoneer/type_sand.jpg", text: "A climb up four levels through sandstone halls of carved columns and sarcophagi. The burial chamber is on top." },
          { title: "Ice Fortress", img: "img/shots/dungeoneer/type_ice.jpg", text: "Wide frozen halls, two levels down, ice-spike caverns and slippery ice rinks. A boss hall with blue ice pillars." }
        ] },
        { p: "Rooms come in many kinds: pillars, pit, flooded, lava, library, barracks, prison, crypt, throne, spiders. Dungeons are dark and closed in: no sky, sun, moon, stars, clouds or weather." }
      ] },
      { id: "tiers", title: "Tiers 1 to 6", blocks: [
        { p: "Tier N is built for gear of material N. Higher tiers mean longer dungeons, more monsters, monsters that hit harder and take less damage, and a tougher boss." },
        { table: { head: ["Tier", "Built for", "Boss abilities"], rows: [
          ["1", "Leather / stone", "Calls zombie helpers (at most 4 alive)"],
          ["2", "Copper", "Helpers, plus a telegraphed ground slam with a ring of flames"],
          ["3", "Gold", "All of the above, plus teleports to players who keep their distance"],
          ["4", "Iron", "All abilities, faster, more helpers"],
          ["5", "Diamond", "All abilities, faster, more helpers"],
          ["6", "Netherite", "All abilities, faster, more helpers"]
        ] } },
        { note: "Monster counts rise from 2-3 per room at tier 1 to 6-8 at tier 6." }
      ] },
      { id: "portal", title: "The portal and keys", blocks: [
        { p: "You enter through a portal that you build from Dungeon Portal Frames and light with a Dungeon Key. Operators can also use a command." },
        { h: "Building the portal" },
        { ul: [
          "Dungeon Portal Frame: craft 8 with stone bricks in the four corners and obsidian in the four edges of the crafting grid, centre empty. Mined with a diamond pickaxe.",
          "Build a 4x4 ring of frames standing up, in either direction, around a 2x2 opening. The four corners are not needed.",
          "Every lit portal has its own dungeon."
        ] },
        { h: "Keys" },
        { p: "There is one key per tier and type. Keys cannot be crafted." },
        { ul: [
          "**Tier I** drops (1%) from any hostile mob that a player kills, in any dimension. Mobs inside dungeons never drop keys.",
          "**The boss chest** of a tier N dungeon holds the tier N+1 key of the same type. A tier VI chest holds no key.",
          "You can carry only one key, of any tier.",
          "Use a key on the frame: a new dungeon of that tier is built, the opening lights up teal and the key is used up (in creative mode too).",
          "A key is lost if the run is lost: you start again from a tier I drop."
        ] },
        { h: "Where tier I keys come from" },
        { p: "The place where the mob dies decides the dungeon type." },
        { table: { head: ["Type", "Where the mob dies"], rows: [
          ["Forge", "The Nether"],
          ["Sunken Temple", "Drowned, guardians, or in water"],
          ["Storm Citadel", "Pillagers, or during a thunderstorm"],
          ["Overgrown Ruin", "Spiders, or jungle and lush biomes"],
          ["Abandoned Mine", "Deep underground (below y -20): cave spiders or creepers"],
          ["Sand Tomb", "Husks, or desert and mesa"],
          ["Ice Fortress", "Strays, or snowy biomes"],
          ["Catacombs", "Below y 0"],
          ["Castle", "Anywhere else"]
        ] } },
        { h: "Entering and leaving" },
        { ul: [
          "Step into the portal and a window asks what to do: **Enter** (you arrive at the start of that run, and everyone who enters goes to the same run), **Reset** (removes the dungeon after one more question; greyed out while anybody is inside), or **Cancel**.",
          "The window shows the tier, who is inside, how long until an empty dungeon closes, and whether the boss has been defeated.",
          "The way out is a portal in the start room and another in the boss room. Stepping into one asks Leave or Stay. Leave takes you back to just outside the portal you came in by.",
          "A key used on a lit portal while nobody is inside replaces that dungeon with a new one of the key's tier. With somebody inside it does nothing and you keep the key.",
          "No new dungeons from inside a dungeon: a key does nothing in the Dungeon dimension."
        ] },
        { shots: [
          { img: "img/shots/dungeoneer/portal_frame.jpg", cap: "A lit dungeon portal" },
          { img: "img/shots/dungeoneer/portal_window.jpg", cap: "The Enter / Reset / Cancel window" }
        ] }
      ] },
      { id: "items", title: "Items", blocks: [
        { p: "The keys and the portal frame. The names come from the game." },
        { items: ["dungeoneer:key_1", "dungeoneer:key_2", "dungeoneer:key_3", "dungeoneer:key_4", "dungeoneer:key_5", "dungeoneer:key_6", "dungeoneer:frame"] }
      ] },
      { id: "walls", title: "Unbreakable walls", blocks: [
        { p: "The walls, floor and lanterns are Dungeon Bricks, Dungeon Floor and Dungeon Lantern: unbreakable like bedrock (only creative mode can break them) and immune to explosions and pistons. Anything you place yourself in a dungeon is an ordinary block and can be broken as usual." }
      ] },
      { id: "monsters", title: "Monsters and the boss", blocks: [
        { p: "Packs of monsters wait in the rooms. The kinds depend on the type and tier (castle: zombies and skeletons, then husks, spiders, strays, vindicators, wither skeletons, pillagers, evokers and creepers). Nothing else ever spawns, and they never go away for being far from players." },
        { p: "Dungeon monsters never hurt each other. They still hurt you, your pets and anything else, and you can hurt them." },
        { h: "The boss" },
        { ul: [
          "One boss at the end: a zombie twice the normal size, with a random name, a boss bar, lots of health and armor.",
          "It notices anybody within 24 blocks, even through walls.",
          "Beating the boss marks the dungeon as cleared."
        ] },
        { shots: [ { img: "img/shots/dungeoneer/boss.jpg", cap: "The boss in its hall" } ] }
      ] },
      { id: "loot", title: "Loot", blocks: [
        { ul: [
          "A chest waits in a corner of the boss room. It is sealed until the boss is dead. At the boss's death it is filled for every player inside: armor and a weapon or tool of the tier's material (with a special property, sometimes a legendary), an enchanted book, bars of that material, and the next key.",
          "When the boss dies, every player who is inside at that moment (a player who has died but not yet respawned still counts) is owed one key of the next tier. Only they can take theirs, and only one each.",
          "1-3 side chests (up to 4 in the Catacombs, in dead ends) wait in ordinary rooms with food, arrows, bars, books and gear.",
          "Dungeon monsters rarely drop gear or bars (5% each), and legendary gear can drop. Nothing lies around in rooms."
        ] }
      ] },
      { id: "resets", title: "Resets", blocks: [
        { ul: [
          "Up to 10 dungeons can exist at once, each in its own area. When one is removed its area is cleaned completely and used again.",
          "A dungeon is removed after 10 minutes with nobody inside (a setting). Everything in it is removed, blocks, monsters and whatever you left behind, and its portal goes out. The frame stays.",
          "Optional: remove it as soon as it is empty after a player died in it.",
          "A chest, grave or other block with items left in a dungeon keeps it alive a while longer (60 minutes extra by default).",
          "Break a frame block and the portal closes: anybody inside walks out by the exit portals, and the dungeon is removed as soon as it is empty.",
          "Log in while standing in the Dungeon dimension (you logged out inside, or the dungeon was removed while you were away) and you are put outside: at the place you came in from, or your spawn."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { p: "For operators. The syntax line comes straight from the game." },
        { gencmd: "dungeon" },
        { cmds: [
          ["/dungeon spawn <type> <1-6>", "Build a new dungeon (castle, catacombs, forge, sunken, overgrown, storm, mine, sand, ice) and enter it"],
          ["/dungeon list", "The dungeons that exist"],
          ["/dungeon leave", "Go back to where you came from"],
          ["/dungeon reset <id>", "Take a dungeon away (refused while somebody is inside)"],
          ["/dungeon setting reset_minutes <1-1440>", "How long an empty dungeon lives"],
          ["/dungeon setting reset_on_death <true|false>", "Remove it as soon as it is empty after a player died"],
          ["/dungeon setting grave_grace_minutes <0-10080>", "Extra time for a dungeon that still holds a chest or grave"],
          ["/dungeon settings", "Open the settings screen"]
        ] }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Per world. Open the screen with /dungeon settings, or with the Dungeoneer button in HQ (only operators, and the owner of a single-player world, can change them)." },
        { settings: [
          ["reset_minutes", "10", "How long an empty dungeon lives."],
          ["reset_on_death", "off", "Remove it as soon as it is empty after a player died."],
          ["grave_grace_minutes", "60", "Extra time for a dungeon that still holds a chest or grave."]
        ] },
        { shots: [ { img: "img/shots/dungeoneer/settings.jpg", cap: "The settings screen" } ] }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "Players who join a dungeon don't need anything but the mod.",
          "Peaceful difficulty removes hostile monsters, including the dungeon's.",
          "The dungeon is a band of heights in the one Luanti map, below the Overworld (see Multiversatile). It is not a separate world file.",
          "Dungeon monsters are Mineclonia's own mobs."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "effects", name: "Effects", group: "World", icon: "E", hue: 310,
  summary: "Small visual and sound effects, each with its own switch, such as water splashes.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "effects",
    intro: "Small visual and sound effects. Each effect has its own switch, and every one is off until you turn it on. The switches are per world, and the screen is for the world owner or players with the server privilege.",
    sections: [
      { id: "list", title: "The effects", blocks: [
        { gentable: { path: "gen.effects.list", cols: [["label", "Effect"], ["tooltip", "What it does"]] } },
        { p: "The list comes from the game. A new effect adds its own switch to the screen." },
        { shots: [ { img: "img/shots/effects/screen.jpg", cap: "The Effects switches" } ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "effects" },
        { p: "Opens the switches. With HQ installed there is an Effects button in the HQ list." }
      ] }
    ]
  }
});
WIKI.mod({
  id: "hq", name: "HQ", group: "Interface", icon: "H", hue: 260,
  summary: "Your headquarters: shortcuts, game mode, village search and more.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "hq",
    hero: { img: "img/shots/hq/hero.jpg" },
    intro: "One place for every mod screen: a list of buttons that open the other mods, your own command shortcuts, quick time and weather buttons, and small buttons in your inventory.",
    sections: [
      { id: "screen", title: "The HQ screen", blocks: [
        { ul: [
          "The left side is a set of titled cards (Game mode, Time, Weather, Effects, village finder); the right side has two tabs, **Mods** and **Your shortcuts**.",
          "**Mods** tab: a list of the mods that registered a shortcut. Each one has a **star** that puts a mini button for it in your inventory.",
          "A **Game mode** button at the top: click it to switch between Creative and Survival (the mode's privileges such as fly and fast come and go with it). In a world made as Survival or Hardcore it reads \"(fixed)\" and Creative is not available.",
          "**Quick buttons**, shown only if you have the privilege the command needs: time (Day, Noon, Dusk, Night), weather (Clear, Rain, Thunder), night vision and speed.",
          "**Your shortcuts** tab: add, edit, delete and run any command with a name. They only work with the privileges that command needs, exactly as if you typed it.",
          "**Village finder**: go to the nearest village of each kind. Needs the teleport privilege.",
          "**Mini buttons shown**: how many mini buttons appear (0 to 10, default 4). Each mini button can show a picture; the picture button cycles through the mod's own picture, its short name and nine standard pictures."
        ] },
        { shots: [ { img: "img/shots/hq/screen.jpg", cap: "The Your shortcuts tab next to the quick buttons" } ] }
      ] },
      { id: "inventory", title: "In your inventory", blocks: [
        { p: "An HQ button and your mini buttons appear above the survival inventory and beside the creative inventory." },
        { shots: [ { img: "img/shots/hq/inventory.jpg", cap: "The HQ button and mini buttons beside the inventory" } ] }
      ] },
      { id: "mods", title: "Mods in the list", blocks: [
        { p: "These mods have registered a shortcut. The list comes from the game." },
        { hqmods: true }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "hq" },
        { ul: [
          "`/hq` opens the HQ screen (everyone).",
          "`/hq list` lists all shortcuts.",
          "`/hq add <name> <command>` adds a shortcut of your own, and `/hq remove <name>` removes it.",
          "`/hq <name>` runs a shortcut by name (yours, or a mod's)."
        ] }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Everything is per player and saved on the player. Change it in the HQ screen." }
      ] },
      { id: "notes", title: "For mod makers", blocks: [
        { ul: [
          "Other mods register a shortcut with `hq.register_shortcut{id, name, command or func, icon, short}`, and only if HQ is installed. Without HQ every mod works exactly the same.",
          "Shortcuts run commands with your own privileges, so HQ gives nobody anything they could not type.",
          "The inventory buttons depend on Mineclonia's inventory screens."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "identifiable", name: "Identifiable", group: "Interface", icon: "I", hue: 170,
  summary: "A small panel names the block, creature, player or item you look at.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "identifiable",
    intro: "A small panel names the block, creature, player or item you look at, with health, harvest info, crop growth, light level and more. The panel is drawn by the server, so it needs no client mod.",
    sections: [
      { id: "panel", title: "The panel", blocks: [
        { ul: [
          "Name, picture and id of what you are looking at (through water too).",
          "**Creatures**: health and armor. **Players**: name, optionally health.",
          "**Blocks**: harvest line (which tool and level), crop growth, villager job and tier, the mob inside a spawner, light level (several modes) and whether mobs could spawn there.",
          "**Breaking bar**: a bar at the bottom of the panel shows how far the block you are digging has come (survival).",
          "Long lines wrap to half the window width, up to 8 lines.",
          "Five backgrounds (Dark, Button, Advancement, Tooltip, None), nine text colors and four text sizes."
        ] },
        { shots: [ { img: "img/shots/identifiable/config.jpg", cap: "The settings screen, with a live preview of the panel" } ] }
      ] },
      { id: "zoom", title: "Zoom and position", blocks: [
        { ul: [
          "Hold the zoom key (**Z**) to zoom. The panel reaches farther while zoomed.",
          "Place the panel anywhere: **Position** mode in the settings, then click where it should go, or align left, center or right."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "idconfig" },
        { p: "Open your settings with a live preview (everyone)." },
        { gencmd: "idhide" },
        { p: "Hide or show the panel." },
        { gencmd: "idblacklist" },
        { p: "Hide (or show again) the thing you are looking at." },
        { gencmd: "idtags" }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Per player, in the settings screen, and saved on the player. **Reset** restores the defaults but keeps your hidden list." },
        { gensettings: "identifiable", desc: {
          enabled: "The panel is shown.",
          show_id: "Show the technical id of the thing.",
          show_mod_name: "Show the name of the mod it comes from.",
          show_icon: "Show a picture.",
          show_health: "Show creature health.",
          show_armor: "Show creature armor.",
          show_player_health: "Also show other players' health.",
          show_block_details: "Show details of blocks (crops, light, and so on).",
          show_harvest: "Show which tool and level harvests a block.",
          show_villager: "Show a villager's job and tier.",
          show_items: "Show dropped items and their count.",
          show_spawner: "Show the mob inside a spawner.",
          show_breaking: "Show the breaking bar.",
          show_spawnable: "Show whether mobs can spawn on the block.",
          light_mode: "Light level display: off, light, sky, both or combined.",
          range: "How far the panel reaches: 5, 10, 16 or 32 blocks.",
          text_align: "Alignment of the text inside the panel.",
          text_size: "small, normal, large or huge.",
          hud_color: "Text color (nine colors).",
          background_style: "dark, button, advancement, tooltip or none.",
          align: "Where the panel sits: manual, left, center or right.",
          hud_x: "Horizontal position when placed manually (0 to 1).",
          hud_y: "Vertical position when placed manually (0 to 1)."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "With HQ installed there is one Identifiable button, which opens the settings. In the settings, **Panel hidden for now** (same as `/idhide`) and **Hide / show the last thing I looked at** (same as `/idblacklist`) are buttons in the list.",
          "Text width is estimated, so very long names may wrap slightly early or late."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "immersive_survival", name: "Immersive Survival", group: "World", icon: "I", hue: 20,
  summary: "Very dark nights and caves, held torches that light your way, no bone meal growth, healing that depends on hunger, and a few new recipes.",
  page: {
    requires: "Mineclonia",
    install: "Server (works in single player too)",
    modid: "immersive_survival",
    intro: "A set of survival rules that make the world feel harsher and more hands-on. It is a world feature that is chosen when the world is created.",
    sections: [
      { id: "dark", title: "Darkness", blocks: [
        { ul: [
          "Nights outdoors are nearly black, in rain too. Caves are almost completely dark, and daylight reaches only a short way into them.",
          "Placed torches and lamps are as bright as before. Only the faint outer edge of their light is darker.",
          "Lightning, night vision, the darkness effect, the Nether and the End keep their own light."
        ] }
      ] },
      { id: "held", title: "Held light", blocks: [
        { ul: [
          "Anything that gives light as a block lights your way while you hold it: torches, lanterns, glowstone, jack o'lanterns and so on. A bucket of lava does too.",
          "It works in your main hand and your off-hand.",
          "Torches and campfires go out under water. Other light sources keep shining there."
        ] }
      ] },
      { id: "health", title: "Health and hunger", blocks: [
        { ul: [
          "You heal slowly (1 health every 4 seconds) at any hunger above zero. Each heal costs hunger as usual.",
          "At hunger zero you do not heal and you walk at half speed. You cannot sprint or swim fast.",
          "Starvation no longer damages you.",
          "Peaceful difficulty and creative mode are not changed."
        ] }
      ] },
      { id: "bonemeal", title: "Bone meal", blocks: [
        { ul: [
          "Bone meal no longer makes plants, crops or grass grow. It is still a white dye and still turns a sheep's wool white.",
          "Sand and bone meal together make **1 quartz** (see Recipes and drops).",
          "Farmer villagers no longer use bone meal on crops."
        ] }
      ] },
      { id: "recipes", title: "Recipes and drops", blocks: [
        { p: "These recipes are added by this feature. All the normal recipes still work." },
        { table: { head: ["You get", "You need", "How to place it"], rows: [
          ["**3 string**", "1 wool of any colour", "Anywhere in the grid"],
          ["**1 white wool**", "3 string", "Anywhere in the grid"],
          ["**1 leather**", "1 rotten flesh", "Anywhere in the grid"],
          ["**4 arrows**", "1 cobblestone, 1 stick, 1 paper", "In one column: cobblestone on top, stick in the middle, paper at the bottom"],
          ["**1 quartz**", "1 sand (either colour) and 1 bone meal", "Anywhere in the grid"]
        ] } },
        { ul: [
          "Adult chickens also drop a feather every 5 to 10 minutes, as often as they lay an egg."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "legendary", name: "Legendary", group: "Combat", icon: "L", hue: 45, featured: true,
  summary: "God-themed legendary gear with procs, found in dungeons and hit by lightning.",
  page: {
    requires: "Mineclonia",
    install: "Server (works in single player too)",
    modid: "legendary",
    hero: { img: "img/shots/legendary/hero.jpg" },
    intro: "A legendary is any item that carries the blessing of a god. There is no fixed list of named weapons: a god can bless a leather helmet or a netherite sword, a bow, a shield or a pickaxe. Each legendary has a gold name, three properties, and its god's character.",
    sections: [
      { id: "what", title: "What a legendary is", blocks: [
        { ul: [
          "**Any item** that belongs to a class can become legendary: armor (all four slots), shields, melee weapons (swords, axes, maces, tridents and the medieval weapons), ranged weapons (bow, crossbow) and tools (pickaxe, shovel, hoe, axe).",
          "The name turns gold and reads **\"<item> of <god>\"**, for example Diamond Sword of Zeus. The tooltip names the god and lists every effect.",
          "It carries **three properties**: two chosen from the god's list for that kind of item, and always **Unbreaking** (level 1 to 3).",
          "Mending is inert in this game, so Unbreaking is the way a legendary lasts. Legendaries keep their wear like any gear."
        ] },
        { shots: [ { img: "img/shots/legendary/tooltip.jpg", cap: "The tooltip of a legendary sword" } ] }
      ] },
      { id: "properties", title: "The properties", blocks: [
        { p: "A property is either an enchantment or a potion effect, and the effects come in four kinds." },
        { table: { head: ["Kind", "What it does"], rows: [
          ["Enchantment", "A normal enchantment at level 1 up to its maximum. The same enchantment never appears twice, and there is no cap on levels beyond each enchantment's own maximum."],
          ["On hit", "When the weapon or tool hits something, there is a **{{gen.legendary.chance}}%** chance to put a potion effect on the enemy."],
          ["When hit", "When the armor or shield wearer is hit, there is a **{{gen.legendary.chance}}%** chance to give the wearer a potion effect."],
          ["While held or worn", "A potion effect that is always on while the item is held or worn (such as Swiftness or Night Vision). No chance, no cooldown."],
          ["Lightning", "On hit, **{{gen.legendary.lightning_chance}}%** chance to call a lightning bolt on the target. It deals **{{gen.legendary.bolt.base}} + {{gen.legendary.bolt.per_level}} x level** damage to every monster and player within **{{gen.legendary.bolt.radius}} blocks**, but never to you or your pets. Cooldown 10 s."]
        ] } },
        { h: "Effect timing" },
        { ul: [
          "Effect level is 1 to 5. An effect lasts **{{gen.legendary.dur_base}} s**, plus **{{gen.legendary.dur_per_level}} s** for each level above 1.",
          "After a property triggers it needs to rest for **{{gen.legendary.cooldown_factor}} times** the effect duration before it can trigger again. A longer effect costs a longer cooldown, which is what keeps strong effects balanced.",
          "Harmful effects (slowness, weakness, poison, withering, blindness, fatigue) never land on creative players or on a dungeon boss."
        ] }
      ] },
      { id: "gods", title: "The gods", blocks: [
        { p: "Every god has a short list of properties for each kind of item. A legendary of that god picks two of them. A god only blesses an item when it has at least two properties that fit it, so not every god suits every item. Use the buttons to see one kind of item." },
        { gods: true }
      ] },
      { id: "find", title: "How to find one", blocks: [
        { p: "Legendaries come from dungeons (see Dungeoneer). Any dungeon of tier N can drop gear of any material up to N, so a tier 6 dungeon can drop a leather helmet of Ares." },
        { table: { head: ["Where", "What happens"], rows: [
          ["A dungeon monster", "{{gen.loot.drop}}% chance to drop one gear piece. That piece is legendary with a **{{gen.loot.mob_legend}}%** chance, or else carries one random property with a {{gen.loot.mob_property}}% chance."],
          ["A side chest", "Gear is legendary with a **{{gen.loot.side_legend}}%** chance, or carries one property with a {{gen.loot.side_property}}% chance."],
          ["The boss chest", "Each armor piece and each weapon or tool carries a property, and **{{gen.loot.boss_legend}}%** of them are legendary instead. There is one set per player inside."]
        ] } },
        { h: "Each dungeon favours some gods" },
        { p: "The gods of a dungeon's type are drawn five times as often as the others." },
        { godtypes: true },
        { p: "In creative mode, operators and creative players can also make one directly with the command below." }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "legendary" },
        { ul: [
          "`/legendary` turns the item in your hand into a legendary (a random god that fits it).",
          "`/legendary <god>` uses the god you name. `/legendary give <item> [god]` gives a new legendary item. `/legendary list` shows the gods.",
          "Only in creative mode or with the server privilege."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "luanti_fixes", name: "Luanti Fixes", group: "Utility", icon: "F", hue: 120,
  summary: "Fixes for upstream Mineclonia problems, the Creative, Survival and Hardcore world modes, and the world feature switches.",
  page: {
    requires: "Mineclonia",
    install: "Server (part of the game)",
    modid: "luanti_fixes",
    intro: "A small mod that fixes things in upstream Mineclonia and holds the rules every other mod relies on: the world's game mode and the list of features a world can switch.",
    sections: [
      { id: "fixes", title: "Fixes", blocks: [
        { ul: [
          "**No item rain from flooding.** When water floods plants in a freshly generated cave, they no longer all drop as items (that used to cause a flood of items and a duplicate-id error).",
          "**New players start as the boy character** instead of a random skin.",
          "**Creative inventory swap.** Dropping a catalog item onto a filled slot now swaps: the old item waits in the catalog until you place it. Anything else dropped on the catalog is destroyed, and the catalog never changes.",
          "**Damage reaches players.** Effects that react to being hurt (Legendary \"when hurt\" gear, pets defending their owner) now also work when the victim or owner is a player.",
          "**Zoom key works again** after sprinting or a speed effect (upstream left the game in control of the field of view).",
          "**Mending is inert**, so Unbreaking is how gear lasts (see Legendary)."
        ] }
      ] },
      { id: "recipes", title: "Recipe book", blocks: [
        { p: "The recipe book lists every recipe from the start, nothing has to be unlocked. The button in its lower left corner switches between **All recipes** and **Can craft**, which lists only what you can craft right now from the items in your inventory." },
        { p: "When you look at an item, **Used in** shows what it is an ingredient of and **Recipes** switches back (not while **Can craft** is on). The tabs along the bottom narrow the list to the categories of the Creative inventory, from Building Blocks to Miscellaneous; the compass shows everything. Redstone Grinder recipes are listed too." }
      ] },
      { id: "mode", title: "Game modes", blocks: [
        { ul: [
          "A world's mode (Creative, Survival or Hardcore) is chosen when it is created and is fixed (`game_mode` in the world's world.mt). A Survival or Hardcore world can never become Creative: HQ, `/gamemode` and old saved player data are refused. A Creative world is different: every player can still switch between Creative and Survival inside the game (HQ screen or `/gamemode`). A world without the setting counts as Creative if its creative_mode setting is on, otherwise as Survival.",
          "In a Creative world every player has their own mode and can switch. Creative is Mineclonia's creative rules plus the privileges fly, fast, noclip, teleport, bring, give, maphack, settime, weather_manager and debug. Survival removes them.",
          "`/grant` and `/revoke` cannot change those ten privileges, so the mode always tells the truth.",
          "Gameplay commands such as `/xp`, `/effect` and `/kill` need Creative mode instead of the server privilege. Maintenance commands still need the server privilege.",
          "In a Creative world in single player the world decides your mode every time you join. On a multiplayer server your stored mode is kept."
        ] }
      ] },
      { id: "hardcore", title: "Hardcore", blocks: [
        { ul: [
          "Hardcore is Survival with permanent death. The death is saved at once in `hardcore_dead.json` in the world folder. The death screen has one way on: **Become a spectator**. You come back where you died. A spectator flies and passes through blocks, is invisible, takes no damage, cannot dig, place, hit, use, pick up items or gain experience, and mobs never target them. It lasts across restarts.",
          "Single player only: the death screen also has **Delete world**, which asks to confirm. Confirming writes a marker file (`hardcore_delete`), closes the game and refuses any join. The launcher then deletes the world once Luanti has closed it, and checks at every start, so closing the launcher in between does not matter. The marker only counts in a Hardcore world."
        ] }
      ] },
      { id: "features", title: "World features", blocks: [
        { p: "The mods you can switch on or off for a world are listed in the game's feature list, which the launcher reads when you create a world. **Free** features can be changed later while the world is not running. **Locked** features are chosen when the world is created. Each mod page says which kind it is." }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "op" },
        { gencmd: "deop" },
        { p: "Hand out or take back the moderator privileges: server, kick, ban, password and rollback. They need the privs privilege, which the world owner has." },
        { gencmd: "fovstate" },
        { p: "For troubleshooting: it says why the zoom key (Z) works or not." }
      ] }
    ]
  }
});
WIKI.mod({
  id: "medieval_weapons", name: "Medieval Weapons", group: "Combat", icon: "M", hue: 0, featured: false,
  summary: "Nine weapon types in six materials, found as loot.",
  page: {
    requires: "Mineclonia",
    install: "Server (works in single player too)",
    modid: "medieval_weapons",
    hero: { img: "img/shots/medieval_weapons/hero.jpg" },
    intro: "Nine weapons, each in the six tool materials: 54 items. They cannot be crafted. You find them as loot in dungeons, where a dungeon of tier N drops weapons of material 1 up to N.",
    sections: [
      { id: "weapons", title: "The nine weapons", blocks: [
        { p: "Each weapon is described relative to a sword of the same material. The number under each icon is its damage. Attack interval is the time between full-strength hits (a sword is 0.625 s) and reach is in blocks (the normal reach is 4)." },
        { mwcards: true }
      ] },
      { id: "abilities", title: "Special abilities", blocks: [
        { ul: [
          "**Great Sword** sweeps: a hit also hurts everything within **{{gen.medieval.sweep.radius}} blocks** of the target for **{{gen.medieval.sweep.factor}}** times the damage.",
          "**Mace**: a fully recharged hit (wait about a second between swings; spam clicking does nothing extra) throws the target back hard and pushes everything within **{{gen.medieval.mace.radius}} blocks** of it away.",
          "**Battle Axe** counts as an axe: it cuts wood and strips logs.",
          "**Spear, Pike, Halberd and Great Sword** reach farther than a sword. The **Dagger** reaches less, and is the fastest weapon.",
          "Both area abilities spare you and your pets, and any tamed animal.",
          "Both start only on your own melee hit, a killing blow included.",
          "With PvP off, the mace never throws other players around."
        ] }
      ] },
      { id: "using", title: "Using them", blocks: [
        { ul: [
          "They can be enchanted, repaired and used as the melee weapon of a **legendary** (see Legendary).",
          "In fights they last as long as a sword of the same material (the battle axe as long as an axe).",
          "There are no critical hit rules and no armor bonuses on them.",
          "Dungeons are the only source. Monsters can drop weapons of any material up to the dungeon's tier; the boss chest gives gear of the dungeon's own material. See Dungeoneer."
        ] }
      ] },
      { id: "credits", title: "Credits", blocks: [
        { p: "The idea and the textures come from Medival Combat by jawmer (code MIT, textures CC BY 4.0). The textures are recoloured for each material, and the game code is our own." }
      ] }
    ]
  }
});
WIKI.mod({
  id: "mobcrate", name: "Mob Crate", group: "Mobs", icon: "C", hue: 30,
  summary: "Pack up a mob, carry it in your inventory, let it out somewhere else.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "mobcrate",
    intro: "Pack up a mob, carry it in your inventory, let it out somewhere else: the same mob comes back, with its health, name and everything else.",
    sections: [
      { id: "using", title: "Using a crate", blocks: [
        { items: ["mobcrate:crate_empty", "mobcrate:crate_full"] },
        { ul: [
          "Craft a Mob Crate with **9 wood planks** (any kind). It stacks to 16.",
          "**Right-click or left-click a mob** with an empty crate to pack it. You get a Full Mob Crate (one per stack) named after the mob.",
          "**Right-click a block** with a full crate to let the mob out. It faces you. You get the empty crate back.",
          "A player riding the mob is lifted off first.",
          "The mob needs room: its height, and for wide mobs such as an iron golem the free nodes around it. If there is none, the crate stays full and nothing is lost. If your inventory is full the crate drops at your feet."
        ] }
      ] },
      { id: "limits", title: "What can't be crated", blocks: [
        { ul: [
          "Players, items and vehicles.",
          "Bosses (a setting), and another player's tamed animal (a setting).",
          "Dead mobs, and mobs riding or carrying another mob.",
          "Mobs on your blacklist, and anything inside a protected area."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "mobcrate" },
        { p: "Opens the settings (world owner or players with the server privilege)." },
        { shots: [ { img: "img/shots/mobcrate/screen.jpg", cap: "The Mob Crate settings" } ] }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Change them with `/mobcrate`. They are saved in the mod's storage in the world." },
        { gensettings: "mobcrate", desc: {
          allow_bosses: "Bosses can be put in a crate.",
          allow_other_players_pets: "Other players' tamed animals can be put in a crate.",
          blacklist: "Mob ids that never go in a crate, separated by commas, for example `mobs_mc:villager`."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "Works with Tameful: a crated pet can still be stabled.",
          "Works with Populations: the person's name and family come back with them.",
          "A crate lost in lava or the void takes the mob with it.",
          "With HQ installed, a Mob Crate button in the HQ list runs `/mobcrate`."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "multiversatile", name: "Multiversatile", group: "World", icon: "V", hue: 230,
  summary: "Extra dimensions as bands of heights: building limits, area slots and per-player sky.",
  page: {
    requires: "Mineclonia",
    install: "Server (works in single player too)",
    modid: "multiversatile",
    intro: "Mineclonia stacks the Overworld, Nether and End as bands of heights in one map. Multiversatile adds more bands the same way. Dungeoneer's dungeon dimension is one. It is a maker's toolkit more than something you notice, but it enforces the building limits you meet in every dimension.",
    sections: [
      { id: "dimensions", title: "Dimensions", blocks: [
        { p: "Every dimension is a band of heights in the one map. The three Mineclonia dimensions are registered here too, so everything treats them the same." },
        { gentable: { path: "gen.multiversatile.dimensions", cols: [["name", "Dimension"], ["build_height", "Building height (blocks)"], ["slots", "Area slots"]] } },
        { p: "Area slots are separate areas inside a dimension that can be handed out and cleaned: Dungeoneer uses 10 of them for its dungeons." }
      ] },
      { id: "limits", title: "Height limits", blocks: [
        { ul: [
          "You can't place blocks above a dimension's building limit. The item stays in your hand and the action bar says \"Height limit for building is N blocks\".",
          "Digging and flying above the limit are not stopped.",
          "More than **{{gen.multiversatile.margin}}** blocks beyond a limit is lethal, even in creative mode. With damage switched off nobody can die, so the player is put back at the last position inside the limits."
        ] }
      ] },
      { id: "look", title: "Sky and light", blocks: [
        { p: "A dimension can carry its own sky, sun, moon, stars, clouds and light. They are applied when you change dimension, after you join and after you respawn, and your normal sky comes back when you leave." }
      ] },
      { id: "travel", title: "Travel", blocks: [
        { p: "Mods move players between dimensions through one helper that remembers where each player came from. Logging in inside a dimension that no longer exists puts you outside, at the place you came from." }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "Mineclonia fills the empty space between bands with void. Each new band has to generate or clear its own terrain.",
          "Only block placement by players is checked for the height limit. Buckets, pistons and TNT are not."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "nosleep", name: "No Sleep", group: "Utility", icon: "Z", hue: 240,
  summary: "Beds set your respawn point but you can never sleep: the night has to be survived.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "nosleep",
    intro: "Beds set your respawn point but you can never sleep: the night has to be survived. This is the Mineclonia version of the Fabric mod Wide Awake.",
    sections: [
      { id: "features", title: "What it does", blocks: [
        { ul: [
          "Right-click a bed at any time of day to set your respawn point. You don't lie down and the night doesn't pass.",
          "If that bed is later broken or blocked, you lose the respawn point, as normal.",
          "A bed with a block or something harmful on top of it can't be used.",
          "\"Respawn point set\" shows in the action bar. Respawn anchors show their message there too.",
          "Beds in the Nether and the End still explode, as normal.",
          "**Straw beds** can't be slept on either. They set no respawn point, so they only say \"You can't sleep\".",
          "Because you never lie down, the advancement for sleeping can only be earned with sleeping allowed.",
          "The world owner can allow sleeping again, so beds work as usual.",
          "It is a world feature: you can switch it off for a world in the launcher."
        ] },
        { shots: [ { img: "img/shots/nosleep/screen.jpg", cap: "The No Sleep screen" } ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "nosleep" },
        { p: "Everyone can look; only the world owner or players with the server privilege can change the setting." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Saved in the mod's storage in the world." },
        { gensettings: "nosleep", desc: { allow_sleeping: "Allow sleeping again (beds work as normal)." } },
        { p: "With HQ installed, a No Sleep button in the HQ list runs `/nosleep`." }
      ] }
    ]
  }
});
WIKI.mod({
  id: "peaceandquiet", name: "Peace and Quiet", group: "Utility", icon: "Q", hue: 210,
  summary: "Hides the advancement popups so nothing jumps onto your screen.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "peaceandquiet",
    intro: "Hides the advancement popups so nothing jumps onto your screen. It is a per-player switch and the popups are hidden by default.",
    sections: [
      { id: "features", title: "What it does", blocks: [
        { ul: [
          "The popup and its sound are hidden for every kind: **Advancement Made**, **Goal Reached**, **Challenge Complete** and hidden advancements.",
          "You still earn the advancement, its prizes and its experience.",
          "The advancement line in chat stays, unless the server has turned it off (`mcl_showAdvancementMessages = false`).",
          "Each player chooses for themselves. Hidden by default. The choice is remembered in that world.",
          "It is a world feature: you can switch it off for a world in the launcher. The popups then show as in plain Mineclonia.",
          "Recipe, tutorial and system popups don't exist in Mineclonia, so there is nothing else to hide."
        ] },
        { shots: [ { img: "img/shots/peaceandquiet/screen.jpg", cap: "The Peace and Quiet screen" } ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "peaceandquiet" },
        { p: "Opens the settings (everyone)." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Saved on the player." },
        { gensettings: "peaceandquiet", desc: { hide_advancements: "Hide advancement popups." } },
        { p: "With HQ installed, a Peace and Quiet button in the HQ list runs `/peaceandquiet`." }
      ] }
    ]
  }
});
WIKI.mod({
  id: "populations", name: "Populations", group: "Mobs", icon: "P", hue: 200,
  summary: "Villagers as people: names, families, skins, gear and a fighting spirit.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "populations",
    hero: { img: "img/shots/populations/hero.jpg" },
    intro: "Villages full of people: villagers become men and women with names, player skins and families, and they stand up for each other. The mod changes the existing villagers and adds no new ones, so villages, trading and jobs work as normal.",
    sections: [
      { id: "people", title: "People", blocks: [
        { ul: [
          "Every villager is a man or a woman with a player skin: Steve-style for men, Alex-style (slim arms) for women. Zombie villagers look like ordinary zombies.",
          "Villages stay close to half men, half women, including newborns and spawn eggs.",
          "Every villager gets a random first and last name, also used in death messages and the trade window title. A name tag still renames them.",
          "Name tags show name, job and health, up to 32 blocks away.",
          "Children are half size.",
          "No more villager \"hmm\" sounds."
        ] },
        { shots: [ { img: "img/shots/populations/hero.jpg", cap: "Villagers with their names and health" } ] }
      ] },
      { id: "families", title: "Families", blocks: [
        { ul: [
          "Only a man and a woman can have a baby.",
          "Their first baby makes them partners: she takes his last name, and so does the baby.",
          "Partners only have children together while both are alive. If one partner dies, the other may start a new family.",
          "A zombified and cured villager is still the same person."
        ] }
      ] },
      { id: "gathering", title: "Gathering", blocks: [
        { p: "At most 6 villagers walk to a bell at the same time. The others pace around the village. Villagers also push each other apart a little so they do not stand inside one another. A bell that is far above a villager (more than 8 blocks) is not walked to, so nobody stands at the foot of a cliff." }
      ] },
      { id: "fighting", title: "Health and fighting", blocks: [
        { ul: [
          "Adults have **{{gen.populations.combat.adult_hp}}** health, children **{{gen.populations.combat.child_hp}}**. Everyone heals 1 health every 2 seconds after 10 seconds out of combat.",
          "Adults fight back against mobs and players that hurt them, in armor and with a sword (leather and stone by default). The gear is gone after the fight.",
          "Each hit a villager takes has a chance to call one helper within **{{gen.populations.combat.call_range}} blocks**: {{pct:gen.populations.combat.help_per_hit}}% on the first hit, twice that on the second, up to **{{pct:gen.populations.combat.max_help}}%**.",
          "At half health a villager stops fighting and runs. Every hit it takes while running calls one more helper for sure.",
          "Villagers calm down {{gen.populations.combat.memory}} seconds after the fighting stops. Children never fight (they always run)."
        ] },
        { h: "Iron golems" },
        { p: "With **Stronger iron golems** on, golems are 30% faster, 25% stronger and spot enemies from 32 blocks." }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "pop" },
        { p: "Opens the settings screen. Only the world owner, or players with the server privilege, can change them." },
        { shots: [ { img: "img/shots/populations/settings.jpg", cap: "The Populations settings" } ] }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Change them with `/pop`. They are saved in the mod's storage in the world." },
        { gensettings: "populations", desc: {
          stronger_golems: "Faster, stronger golems with longer sight.",
          villagers_defend_themselves: "Villagers fight whoever hurts them.",
          villagers_can_aid_others: "Villagers come to help each other.",
          villager_armor: "Armor they put on in a fight: none, leather, chain, copper, iron, gold, diamond or netherite.",
          villager_sword: "Sword they use in a fight: wood, stone, copper, iron, gold, diamond or netherite."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "With HQ installed, a Populations button in the HQ list opens `/pop`.",
          "Each person is saved with the villager, so names and families survive restarts."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "redalert", name: "Red Alert", group: "World", icon: "R", hue: 12, featured: false,
  summary: "A power system for redstone: generators, solar panels, batteries, power wire, machines and security cameras. Redstone signals; power lets things act.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "redalert",
    intro: "Redstone tells things what to do, and power lets them do it. Your hand on a lever, button or pressure plate makes a little power too. Power travels on its own orange power wire. This is a world feature: you choose it when you create the world (it is on by default) and it cannot be switched later.",
    sections: [
      { id: "rules", title: "The rules", blocks: [
        { ul: [
          "**Hand power:** turning a lever on, pressing a button or stepping on a pressure plate makes 2 power that travels with the signal, also along redstone wire. It is used at once or lost: enough to open a double door, or to light a lamp for 2 seconds. Standing on a plate counts once; step off and on again for more.",
          "**What costs what:** doors, pistons, dispensers and the like pay 1 when they act and then hold for free while the signal stays; going back to rest is free. A signal can always switch off an ordinary hopper, even without power. Lamps and powered or activator rails pay 1 each second they are on. Redstone torches, redstone blocks, detector rails, observers and daylight sensors give a signal but no power.",
          "**Short of power:** as many things run as there is power for. Doors and pistons come first, then other redstone things, Power Hoppers and Station Rails. Grinders, furnaces, Auto Crafters and charging carts share what is left, 1 power at a time in turns, and machines keep their progress.",
          "**Power wire never touches redstone wire.** Power goes through power wire, batteries, generators, solar generators, machines, Power Frames and Junctions. Plain blocks do not carry power.",
          "A **network** is everything of that kind that touches, plus the doors, lamps, hoppers and the like that touch it. A network runs straight from its generators and solar panels. Batteries are optional: they store spare power (500 each, shared equally) for the night and for bursts."
        ] },
        { shots: [ { img: "img/shots/redalert/wire.jpg", cap: "Power wire: dim on a dead network (left), bright orange with power (right). It turns yellow when there is not enough" }, { img: "img/shots/redalert/wallwire.jpg", cap: "Power wire running up a wall to a lamp" } ] }
      ] },
      { id: "start", title: "A first circuit", blocks: [
        { ul: [
          "Place a **Redstone Generator** or a **Solar Generator**.",
          "Put coal or wood in the generator.",
          "Run **power wire** from it to the thing you want to switch, until it touches it.",
          "Run your **redstone wire** to it as usual. Add a battery if you want to keep spare power."
        ] }
      ] },
      { id: "power", title: "Making and storing power", blocks: [
        { table: { head: ["Block", "What it does", "Recipe"], rows: [
          ["Power Wire", "Carries power; climbs one step like redstone, or lies flat on walls and ceilings when clicked onto them; orange = enough power, yellow = short, dim = no power", "Copper ingot above redstone dust = 4"],
          ["Redstone Battery", "Optional storage: 500 power, lights up while charging. Keeps its charge when you pick it up and carry it", "Iron ingots in the corners, redstone dust on the edges, a redstone lamp in the middle"],
          ["Redstone Generator", "Burns coal or wood: up to 5 power per second, and only as fast as something needs it or a battery has room", "Iron ingots around a furnace, redstone dust below it"],
          ["Solar Generator", "1 power per second in daylight (nothing while rain or snow falls on it); what is not used charges batteries or is lost", "Glass row, redstone dust row, iron ingot row"],
          ["Lever or button", "A hand crank: turning a lever on or pushing a button gives the network it touches +1 power. A lever that is on (or a button being held) in a power line closes it: a gate", "Mineclonia's own"]
        ] } },
        { p: "Looking at a power part shows the whole network in the Identifiable panel: generation, demand, stored power and whether it is short. Without Identifiable the batteries, generators and machines show it as pointing text. Power works only in loaded areas." }
      ] },
      { id: "doors", title: "Power Frame and Junction", blocks: [
        { p: "A door ignores a signal that comes through a block, so wire has to end right in front of it. The frame and the junction hide the wiring in the wall." },
        { ul: [
          "**Power Frame:** a solid dark orange block with a plug mark on every side. Power flows through it into everything that touches it. Craft power wire at the top, a stone on each side, redstone dust at the bottom = 2 frames.",
          "**Junction:** a frame that also passes on a signal. When a redstone wire runs into it, it signals everything beside it that is not a redstone wire, so a door standing next to it gets power and signal without a visible wire. Craft in a column: power wire, stone brick, redstone dust."
        ] },
        { shots: [ { img: "img/shots/redalert/frame.jpg", cap: "Power Frames and Junctions" } ] }
      ] },
      { id: "machines", title: "Machines", blocks: [
        { p: "Machines sit on the network and cost 1 power per second while they work. They need no fuel: coal goes into the Redstone Generator." },
        { ul: [
          "**Redstone Grinder:** iron, gold or copper ore (also deepslate and raw ore) becomes 2 dust in 4 seconds. Dust smelts to an ingot in a furnace.",
          "**Power Station** and **powered tools:** the station makes iron, golden, diamond and netherite pickaxes, axes, shovels, hoes and swords that run on a built-in battery. Lay out the normal crafting shape, put the cart battery of the same metal beside it and wait 10 seconds (netherite uses the same shape with netherite ingots). The tool starts with that battery's charge. Powered tools work like the normal ones, never break and cannot be enchanted; each block dug or worked and each hit costs 1 power (iron 300, gold 500, diamond 750, netherite 1000). Empty, a tool is no better than a bare hand. The station's charge slot refills powered tools, powered armour and cart batteries, up to 20 power per second. Craft it from 3 iron ingots / redstone dust, crafting table, redstone dust / iron ingot, power wire, iron ingot.",
          "**Powered armour:** iron, golden, diamond and netherite helmets, chestplates, leggings and boots, made the same way (normal armour shape plus the cart battery of the same metal; the battery sets how much power the piece holds). Charged, a piece protects like the normal one, never breaks and cannot be enchanted. Each hit that would wear normal armour costs every powered piece you wear 1 power; falling, drowning and other damage that goes past armour costs nothing. Empty, a piece stays on but protects nothing until you recharge it in the station. Golden pieces keep piglins calm even when empty.",
          "**Power Bow** and **Power Crossbow:** one of each for every cart battery, copper to netherite. They need no arrows: they shoot a red energy bolt that flies like an arrow and vanishes where it lands. Draw and load times are those of the normal bow and crossbow. At full draw they do copper 6-10, iron 7-11, gold 8-12, diamond 9-13 and netherite 10-14 damage (a normal bow does 7-11), a little less far away. A bow shot costs 2 power, a crossbow shot 3. They never wear out and cannot be enchanted. In the Power Station, lay out the normal bow or crossbow shape with the metal in place of the sticks (the crossbow keeps its string, iron ingot and arrow) and put that metal's cart battery beside it.",
          "**More grinding** (2 seconds each): wheat to flour (2 flour side by side craft into bread), cobblestone to gravel, gravel to flint, sandstone to 4 sand, sugar cane to 2 sugar, bone to 4 bone meal, blaze rod to 3 blaze powder, any flower to twice its dye, wool of any colour to 3 string, block of quartz to 4 nether quartz.",
          "**Redstone Furnace:** smelts anything a furnace smelts, in half the time.",
          "**Scuba helmets** (copper, iron, golden, diamond, netherite): you never run out of air while the helmet has charge, and it protects like the normal helmet of its metal. It uses 1 power per second while your head is underwater (nothing on land) and 1 per hit. It never wears out and cannot be enchanted; empty it gives no air and no protection. Make it in the Power Station: a helmet shape of the metal with a glass block in the middle, plus the cart battery of the same metal. Power: copper 200, iron 300, golden 500, diamond 750, netherite 1000. Recharge it in the Power Station.",
          "**Flashlights** (copper, iron, golden, diamond, netherite): while you hold one, in your hand or off-hand, it lights what you look at up to 24 blocks away: a bright spot where the beam lands and dim light along the way. It uses 1 power every 2 seconds; empty it stays dark. Make it in the Power Station: a glass block over two pieces of the metal in a column, plus the cart battery of the same metal. Recharge it there.",
          "**Spotlight:** a block that throws the same beam. It aims the way you look when you place it, and again when you right-click it (a slight look down stays level; look down steeply to tilt it). It is lit while its network has power (1 power per second); a redstone signal switches it off.",
          "**Auto Crafter:** makes the same recipe over and over. Lay it out in the 3x3 grid by clicking items onto the squares (these samples are only marks, nothing is used up; move a sample into your inventory to clear it). Put ingredients into its 9 storage slots by hand or with a hopper; hoppers take the result out. It takes 2 seconds and 2 power per craft and runs whenever it has the ingredients and room for the result. Leftovers such as empty buckets go to the output. It uses only exactly the items you marked (oak planks do not stand in for birch planks) and leaves renamed or filled items alone. A hopper keeps a slot free for an ingredient that has run out.",
          "**Power Hopper:** a hopper for a network, shaped and placed like a normal one. It takes in through the top (a container or minecart above it) and puts out through its tube: down when placed on a block, sideways when placed against a block's side. The **Horizontal Power Hopper** lies on its side: it takes in at its mouth (a container or minecart there) and puts out through the tube on the other end, so a cart can be unloaded on the same level. A screwdriver turns it any way, also mouth down to lift items. Rotate it with a screwdriver. It sends a short redstone pulse 2 seconds after its last move, which can drive a golden rail. Above a furnace it sorts like a side hopper: things the furnace can smelt (logs) go to its input, fuel it cannot smelt (saplings, coal) goes to its fuel slot, and anything else stays in the hopper. Stock hoppers cost nothing unless a redstone signal switches them.",
          "**Sorting:** both Power Hoppers have five sample slots. Click an item onto one to mark it (nothing is used up). With samples the hopper takes in only those items, from containers, furnaces, carts and from other hoppers pushing into it; the rest stays where it is. No samples = everything. The item name counts, so a worn tool matches a new one. You can still put anything in by hand. Chiseled bookshelves are not taken from while sorting. Vanilla hoppers do not sort."
        ] },
        { shots: [ { img: "img/shots/redalert/station_window.jpg", cap: "The Power Station: a crafting grid, a battery slot, and a Charge here slot that fills a tool or armour piece from the network" }, { img: "img/shots/redalert/bolt.jpg", cap: "Power bow bolts: one held side on, one flying away" } ] },
        { table: { head: ["Machine", "Recipe (rows from top to bottom)"], rows: [
          ["Redstone Grinder", "Iron ingot, flint, iron ingot / iron ingot, redstone dust, iron ingot / three cobblestone"],
          ["Redstone Furnace", "Three iron ingots / iron ingot, furnace, iron ingot / three redstone dust"],
          ["Spotlight", "Iron ingot, glass, iron ingot / iron ingot, redstone lamp, iron ingot / an iron ingot in the bottom middle"],
          ["Auto Crafter", "Three iron ingots / iron ingot, crafting table, iron ingot / three redstone dust"],
          ["Power Hopper", "In a column: redstone dust, hopper, iron ingot"],
          ["Horizontal Power Hopper", "A Power Hopper in the crafting grid (and back)"]
        ] } },
        { p: "Hoppers can feed and empty the grinder and the furnace, and feed fuel to the generator, so a whole chest-to-chest line runs by itself." }
      ] },
      { id: "rails", title: "Rails", blocks: [
        { ul: [
          "**Golden rails need power** and use 1 per second while on; a lever or button alone only gives a short burst. Without power they stay off.",
          "**Wood Rail:** cheap (6 sticks + 1 planks makes 6), slower than a normal rail, and joins normal rails.",
          "**Station Rail:** a powered stop. A cart rolling onto it stops in the middle, waits at least 3 seconds and until every Power Hopper touching the rail has finished, then is pushed on the way it came (a cart you set down on it leaves the way you were facing; facing straight across the track picks one way by default). A screwdriver on a waiting cart or its rail turns it to the next way out. The direction is kept across restarts. A cart that arrived any other way without a direction is pushed away from a block, lever, button or power part at one end of the rail; with neither it stays. Touch it to a power wire, a battery or a Power Hopper. Without power it is an ordinary rail; a cart it is already holding waits until power returns. Craft in a column: power wire, rail, redstone dust. Costs 1 power per second while it holds a cart.",
          "**Cart batteries:** copper (200 power), iron (300), gold (500), diamond (750) and netherite (1000). They are items, not blocks: each goes into the battery slot of a red cart and keeps its charge when you take it out. Craft four ingots (or diamonds, netherite ingots) of the metal around one redstone dust, as a plus. The placed Redstone Battery block is different: it stores power for a network.",
          "**Red carts** (the Chest Cart and the Bot) have 27 slots of storage and a battery slot. With charge the motor keeps them rolling (1 power per 5 blocks). A powered Station Rail charges the battery (up to 20 power per second; when power is short it shares with the machines) and holds them until they are full and the Power Hoppers beside them are done. Power Hoppers and ordinary hoppers load and unload the storage but never touch the battery or other slots. Without a battery they are ordinary carts you can punch along. Right-click opens them; sneak and punch picks them up with their battery, tool and settings.",
          "**Chest Cart:** a red cart with 27 slots of storage and a battery slot. Craft redstone dust, chest, redstone dust in a row with a minecart under the chest. Lights on its sides are green, yellow when low and dark when empty. While charged and rolling it picks up any item lying within 2 blocks of the track; what does not fit stays."
        ] },
        { shots: [ { img: "img/shots/redalert/station.jpg", cap: "A Station Rail with a Power Hopper on top, between normal rails" } ] },
        { note: "Carts do not move by themselves: a player or a golden rail starts them." }
      ] },
      { id: "cameras", title: "Security cameras", blocks: [
        { table: { head: ["Block", "What it does", "Recipe"], rows: [
          ["Security Monitor", "Shows the live picture of one camera. **Power comes in at its back** from your network; power wire on its sides, top or bottom leads to cameras. Right-click: switch the screen on or off, pick a camera, name it and aim it", "Iron row on top; glass, redstone lamp, glass in the middle; iron, redstone dust, iron below"],
          ["Large Security Monitor", "One screen of 2x2 blocks, placed and dug as one piece. It goes to the right of and above the spot you point at", "4 Security Monitors in a square"],
          ["Security Camera", "Goes on a floor, wall or ceiling. Right-click it to turn it left or right and tilt it up or down in steps (or do it from the monitor). It is powered by its monitor", "Iron rows on top and bottom; glass, glass or glass pane, redstone dust in the middle"]
        ] } },
        { ul: [
          "The monitor window sits at the left of your screen so you can watch the monitor while you **turn and tilt** the shown camera. **Swivel** makes it sweep 30, 45, 60 or 90 degrees to each side of where it is aimed (8 seconds across, a short rest at each end) at no extra power; it moves only while a monitor feeds it. **View** switches between normal, wide and zoom.",
          "A switched-on screen uses **1 power per second, and 1 more while it shows a camera**. Cameras nobody is watching cost nothing, and so does a screen that is off.",
          "Monitors side by side **stay separate screens**. For one big picture, use the **Large Security Monitor**. Each screen block uses 1 power per second, plus 1 for the camera (5 for the large one). On the large one, power may come into the back of any block and camera wire into any outer side.",
          "**You pick the camera** in each monitor's window; a new screen shows none. A camera can be on **only one screen** at a time, and switching a screen off frees its camera. Cameras can be **named** in either window.",
          "**Motion detection** (the Motion button in the monitor window): the screen gets a red outline while something moves where its camera can see it, and for 4 seconds after. Tick carts, monsters, players, animals and villagers, or everything (this includes dropped items and arrows). Walls and leaves hide things; glass does not.",
          "**Motion signal**: while the outline shows, the monitor gives a full redstone signal on every side but the screen (all four blocks of a large one). Dust, repeaters, lamps and doors touching it react; it does not pass through solid blocks. As with any signal, what it drives still needs power.",
          "With only 1 power per second to spare (one Solar Generator) the screen lights up but shows **no signal**. It shows the same when the chosen camera is gone or its wire is cut.",
          "A camera can be up to **200 blocks** from its monitor. While someone is within 32 blocks of a switched-on screen, the place its camera looks at stays loaded.",
          "Cameras work only on a monitor's camera wire. A camera wired straight into your power network is not listed.",
          "Floor wire reaches a camera **one block step up or down**, unless a solid block sits above the lower end. The monitor's power side has a plug, and orange edges on its other faces point to it.",
          "The picture is **live**: your own game draws what the camera sees, with real textures, creatures and the real day and night (256 x 256 dots, up to 10 pictures a second, 48 blocks far). It is redrawn while you are within 32 blocks of the monitor. This needs the engine that comes with this game; a standard Luanti shows **no signal**."
        ] },
        { shots: [ { img: "img/shots/redalert/cameras.jpg", cap: "A Security Monitor and a Large Security Monitor, each showing the live picture of its camera" }, { img: "img/shots/redalert/monitor.jpg", cap: "The monitor window: switch the screen, pick a camera, turn, tilt, swivel and change the view" } ] }
      ] },
      { id: "bots", title: "Bots", blocks: [
        { p: "A **Bot** is a hovering robot that rides the rails and works. There is one kind: **the item you give it decides its job.** It is built at the Bot Station, set on a rail, needs a cart battery and is taken back by sneaking and punching. It looks where it is riding and turns to what it works on." },
        { table: { head: ["Item in its tool slot", "Job"], rows: [
          ["Nothing", "Loot: picks up items within 2 blocks of the track"],
          ["Axe", "Forestry"],
          ["Hoe", "Farming"],
          ["Pickaxe (and rails)", "Mining a tunnel"],
          ["Bow or crossbow", "Sentry: guards the track"]
        ] } },
        { shots: [ { img: "img/shots/redalert/forester_bot.jpg", cap: "A bot with an axe turned to the tree it is chopping" }, { img: "img/shots/redalert/bot_window.jpg", cap: "A mining bot: battery, pickaxe, one rail slot, storage, and the status line" } ] },
        { ul: [
          "**The item:** only the game's own items. It is never changed, worn out or used up, and you can swap it any time; a bot that was in the middle of a tree fells the rest first. **Power is the time a bot works:** a task costs as many power as the seconds it takes, so better tools cost less to run.",
          "**Station first:** a bot does no work (a sentry excepted) until it has stopped at a powered Station Rail once. Put it down with a battery, punch it off, and it drives until it finds one. Picking it up makes it new again.",
          "**Charging:** a bot finds a charger by itself. It looks ahead along the rails it will really drive, up to 64 rail blocks, and the window says what it found (or No charging locations found, Charging, Out of power, Route broken). A charger is a powered **Station Rail** or a powered **Charging Rail**. A Charging Rail is a stop in the track that only charges: a bot (or red cart) missing at least 5% of its battery rolls to its middle, charges at up to 40 power per second (a Station Rail: 20) and rolls on when full; a full bot, a plain minecart or an unpowered rail is simply rolled over. Out of power, a bot goes at half speed and does no work until it reaches a charger; if the way to it is broken it waits and goes on by itself once the rails are mended.",
          "**Unloading:** at a powered Station Rail it empties its storage into any **chest or barrel beside the rail**, and Power Hoppers and ordinary hoppers take from it too. It keeps up to 16 saplings.",
          "**Forestry (axe):** stops at a tree directly beside the track (either side) and chops it from the top at a quarter of a player's speed with that axe. It stores the logs and what the leaves drop, picks the cocoa pods off a jungle trunk before it fells it, replants from its own saplings, picks up items within 2 blocks and drives on. Only trees with natural leaves are chopped, so wood you built is left alone. It skips a tree it cannot store, or cannot pay for and still reach a station. Pushed or punched away, the rest of its tree falls at once. Large 2x2 trees will not regrow right beside a rail.",
          "**Farming (hoe):** stops where there is work directly left or right of the track and does one task at a time: harvests full-grown wheat, carrots, potatoes, beetroot and nether wart and replants from its own stock, picks the berries of a ripe sweet berry bush (the bush stays and goes back a stage), cuts sugar cane and cactus from the second block up, and breaks melons and pumpkins that grow beside their stem. Tick **Tilling** to make farmland out of dirt, grass and path where water is close enough; it never plants on land it did not just harvest. Pause and power per task: wood hoe 10 s, stone 7, copper 5, iron 4, gold 3, diamond 2, netherite 1.",
          "**Mining (pickaxe):** put rails into its one rail slot (up to 64). At the end of its track it digs a tunnel 3 wide and 2 high, lays a rail and rolls on. The pickaxe does it all, dirt and gravel too. It is **finished** when it is out of rails, its storage is full, a block is too hard for the pickaxe, or there is no floor, liquid or protected ground ahead. Then it rides back to the place where it started and waits there (status: Waiting for new job) until you punch it or change anything in its window, and then it digs on. **Pick up track on way back** (off to start with) takes up the rails it laid as it rolls home, as many as the rail slot holds; the rest stay. Running out of power is not the end of the job: it crawls to a charger, charges and digs on. Ore is collected as if you had mined it, Fortune and Silk Touch included, and experience orbs stay in the tunnel.",
          "**Sentry (bow or crossbow):** right-click and choose what it attacks. It shoots red energy bolts at everything on its list while it has charge, **without arrows**: a bow does 4 damage with a short knockback, one bolt a second; a crossbow does 6 damage with twice the knockback, one bolt every 1.8 seconds. Range 20, 1 power per bolt. A bolt only ever hurts its target, so villagers and animals are safe. A new bot lists every monster; remove entries, add them back or add a player name under **Add target...** (players are left alone while PvP is off). The arm stays up while it shoots, and nothing can hurt the bot. **Friendly to all players:** whoever set a bot down owns it and can tick this in its window: then anyone may use it and it never shoots a player; only the owner changes the attack list and the tick. An armed bot starts unticked (only its owner can open it or take it back), the others start ticked."
        ] },
        { p: "**One vehicle per track:** a bot cannot be set on a rail path that already has a bot or a cart on it, and a cart cannot be put where a bot is. Bots roll through each other, but a bot that stands busy (working, charging or unloading) takes its cell: another bot never stops or starts work there and just rolls on. Red carts keep a gap to the one ahead and slow down smoothly." },
        { p: "**Bot Station:** builds bots on a powered network, 10 seconds and 1 power per second. Lay the parts into the grid as the recipe in its window shows." },
        { table: { head: ["What", "Recipe"], rows: [
          ["Bot Station (crafting table)", "Iron ingot, redstone dust, iron ingot / power wire, crafting table, power wire / iron ingot, redstone dust, iron ingot"],
          ["Bot (Bot Station)", "Power wire in the top middle / redstone dust, diamond, redstone dust / three iron ingots"],
          ["Charging Rail", "Power wire / rail / gold ingot"]
        ] } }
      ] },
      { id: "trouble", title: "If something stays off", blocks: [
        { ul: [
          "**Is there enough power?** Look at the wire or a part: generation, demand and stored power are shown.",
          "**Does the power wire reach the thing itself?** Power does not pass through plain blocks. Use a Power Frame or a Junction inside walls.",
          "**Redstone wire can light up on a dead network.** The signal is there, but the thing at the end has no power.",
          "**Power wire is not redstone wire.** They never connect to each other.",
          "**Changes made by pistons or explosions** can take up to about 40 seconds to reach the network. Placing or digging a part updates it at once."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "skindependence", name: "Skindependence", group: "Interface", icon: "S", hue: 100,
  summary: "Wear any skin and cape from files on your computer, with no account and no uploading.",
  page: {
    requires: "Mineclonia, the launcher and engine (the client part is included)",
    install: "Server and every player's Luanti (the launcher sets it up)",
    modid: "skindependence",
    intro: "Wear any skin and cape from the files on your computer, with no account and no uploading to websites. Everybody playing with you sees your skin and cape.",
    sections: [
      { id: "screen", title: "The screen", blocks: [
        { ul: [
          "Type `/skindependence` (or `/sk`). The HQ list has a **Skins** button too.",
          "Left: you in 3D, wearing skin and cape together: what you have picked in the list, plus what you already wear from the other tab. Drag to turn, or press **Turn Around**. Without a skin of your own the preview shows the default character.",
          "Right: the Skins and Capes tabs, a search box (Find, X to clear), the list and the buttons. The picture changes as soon as you click something; nothing is worn until you press **Apply** (or double-click). A * marks what you wear.",
          "Your choice is remembered and sent again every time you join a world."
        ] },
        { shots: [
          { img: "img/shots/skindependence/skins.jpg", cap: "The Skins tab" },
          { img: "img/shots/skindependence/capes.jpg", cap: "The Capes tab" }
        ] }
      ] },
      { id: "skins", title: "Skins and capes", blocks: [
        { h: "Skins" },
        { ul: [
          "**Arms**: Wide or Slim. It is guessed for each skin and you can switch it.",
          "**Game Skin** goes back to the game's own skin, the one made with Mineclonia's skin creator.",
          "**Edit Game Skin** opens that creator. Opening it (also with `/skin`) switches you to the game skin so your changes show."
        ] },
        { h: "Capes" },
        { ul: [
          "Your own capes: 64x32 .png files. No capes come with the game.",
          "**No Cape** takes it off. Skin and cape are chosen separately."
        ] }
      ] },
      { id: "adding", title: "Adding skins and capes", blocks: [
        { ul: [
          "In the launcher's **Settings** tab: the Skins and Capes folders. Press Add files or Add folder (the launcher converts them for you), or open the folder and drop them there (they are read when a world starts).",
          "64x64 and old 64x32 skins work; bigger square skins (128x128 and up) are reduced to 64x64. Capes are 64x32 (bigger ones are reduced).",
          "Skins show their outer layers (jacket, sleeves, pants, hat) and a separate left arm and leg. An old 64x32 skin gets its left arm and leg from the right ones, mirrored.",
          "Images that don't fit are listed with the reason when you add them."
        ] }
      ] },
      { id: "sharing", title: "Sharing", blocks: [
        { ul: [
          "Players who have the engine that comes with the game see each other's skins and capes. Players without it see the game's own skin.",
          "Nothing piles up on anybody's computer: the skins are sent as temporary data (the server forgets them after delivery, other players' computers do not save them on disk) and are sent again only when you join again. Players who join later get the skins of the players already there."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "skindependence" },
        { p: "Opens the skin screen (also `/sk`). `/skin` is Mineclonia's own skin creator, the game skin." }
      ] },
      { id: "limits", title: "Limits", blocks: [
        { ul: [
          "The cape hangs from the player and turns with them; it does not lean when sneaking.",
          "One new image per player every 1.5 seconds.",
          "A dedicated server needs `enable_mod_channels = true` in its `minetest.conf`."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "spawnmanager", name: "Spawn Manager", group: "World", icon: "N", hue: 160,
  summary: "Animal limits for open land and a small separate limit for rare animals such as wild bees.",
  page: {
    requires: "Mineclonia",
    install: "Server (works in single player too)",
    modid: "spawnmanager",
    intro: "Tunes how many animals Mineclonia spawns. Land animals get a few more than the stock game so open land does not sit empty, and rare animals get their own small limit so they do not compete with cows and sheep.",
    sections: [
      { id: "what", title: "What it changes", blocks: [
        { ul: [
          "**Land animals** (cows, sheep, pigs, chickens and so on) share one limit. With the stock game it is 10, here it is 14.",
          "**Rare animals** (wild bees) have a limit of their own, 3, so they still get a slot when the farm animals have filled theirs.",
          "The limits count for the whole server, not for each player. With a lot of loaded land (many players far apart) they grow with it.",
          "A group spawns all at once, so a count can end up a little above its limit.",
          "Tamed and bred animals do not count against a limit.",
          "It is always on. It only affects how many animals appear; it removes none that you own."
        ] }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "These are server settings in `minetest.conf`, written with the prefix `spawnmanager_`, for example `spawnmanager_creature_cap`." },
        { gensettings: "spawnmanager", desc: {
          creature_cap: "Land animals for each 289 loaded chunks (Mineclonia: 10). Only matters once that comes to more than the minimum.",
          creature_min: "The land animal limit never drops below this (Mineclonia: 10). With one or two players this is the number that counts.",
          rare_cap: "Rare animals for each 289 loaded chunks. Only matters once that comes to more than the minimum.",
          rare_min: "The rare animal limit never drops below this. With one or two players this is the number that counts."
        } }
      ] },
      { id: "makers", title: "For mod makers", blocks: [
        { p: "`spawnmanager.register_rare_category(name, cap, min)` adds a category; call it while mods load, with a name that is not taken (an existing one is an error). The mob and its spawner must both use that category name. A mob in such a category may despawn unless its definition sets `can_despawn = false`." }
      ] }
    ]
  }
});
WIKI.mod({
  id: "tameful", name: "Tameful", group: "Mobs", icon: "T", hue: 140, featured: true,
  summary: "Immersive taming and breeding: pick the right food, keep pets close, release them.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "tameful",
    hero: { img: "img/shots/tameful/hero.jpg" },
    intro: "Tame almost any animal by feeding it its own food. Pets follow you, stay, relax at home, fight for you, carry you, and never die for good: a pet that is downed goes to your stable and comes back when it has recovered.",
    sections: [
      { id: "taming", title: "Taming", blocks: [
        { h: "Immersive taming (the default)" },
        { ul: [
          "Every animal has foods (see the table below). The **same food** heals it, breeds it and tames it.",
          "Feed a hurt animal and it just heals. Feed a baby and it grows up faster.",
          "Feed a healthy adult wild animal and a window asks: **Breed**, **Tame** or **Cancel**. Tame only shows while you have a free pet slot.",
          "Wolves are tamed with meat, not bones. Baby animals can't be tamed: wait until they have grown up.",
          "Skeleton horses and zombie horses can be tamed. Animals you can already tame the usual way (horses, donkeys and so on) join your pet list too.",
          "Not tameable: water creatures that cannot live on land."
        ] },
        { shots: [ { img: "img/shots/tameful/popup.jpg", cap: "Feeding a wild cow asks what to do" } ] },
        { h: "Simple taming" },
        { p: "Turn **Immersive taming** off in the settings. Then right-click an animal with a lead and choose Yes in the window. The lead is used up (also a setting). Wild animals can still be bred with their foods." },
        { p: "A lead is 3 string in a diagonal." }
      ] },
      { id: "foods", title: "Foods", blocks: [
        { p: "The same list is used for healing, breeding and taming." },
        { foods: true },
        { note: "A pet bee stays with you and ignores hives. A released bee looks for a hive again. A cookie no longer poisons a parrot." }
      ] },
      { id: "breeding", title: "Breeding", blocks: [
        { ul: [
          "All animals breed in the world, also parrots, bats and polar bears, and wild horses, donkeys and llamas (no taming needed first).",
          "Mules, skeleton horses and zombie horses can't breed.",
          "A baby of wild parents is wild.",
          "Your pets never breed. Release a pet and it is wild again: build a pen, breed the animals, and tame the grown-up ones."
        ] }
      ] },
      { id: "pets", title: "Your pets", blocks: [
        { h: "Controls" },
        { ul: [
          "Right-click your pet with an **empty hand**: Follow or Stay. On animals you get on when you right-click (horses and so on) hold sneak while right-clicking.",
          "Right-click your pet with a **stick**: opens its pet window.",
          "`/tameful` opens your pet list."
        ] },
        { shots: [
          { img: "img/shots/tameful/pet_window.jpg", cap: "The pet window" },
          { img: "img/shots/tameful/pet_list.jpg", cap: "The pet list" }
        ] },
        { h: "The pet window" },
        { ul: [
          "Picture, kind, health, mode and saddle.",
          "Stats: speed, jump, attack and the sword it counts as, armor and its points, crit chance.",
          "Rename, Follow / Stay / Relax, Attitude, Wander and Range buttons, Ride, Stable and Release.",
          "Animals with an inventory (horses, donkeys, mules, llamas) get an Inventory button.",
          "A pet keeps its name tag blocked: rename it in the pet window."
        ] },
        { h: "Stable and recovery" },
        { ul: [
          "**Stable** puts a pet away. **Resummon** calls it back next to you.",
          "A pet that would die is **downed** instead: it goes to the stable at full health and can be called back after {{gen.tameful.settings.downed_seconds}} seconds.",
          "Pets that follow you are stabled when you log out or change dimension. Pets that stay or relax are left where they are.",
          "**Release** sets a pet free and gives its saddle and horse armor back to you.",
          "If you already have as many pets out as the max pets out at once setting allows ({{gen.tameful.settings.max_summoned}}), a newly tamed pet goes straight to the stable."
        ] }
      ] },
      { id: "modes", title: "Modes and fighting", blocks: [
        { table: { head: ["Mode", "What the pet does"], rows: [
          ["Follow", "Walks with you. Every pet walks at the same speed (about 3.5 blocks/s wandering, about 7 following), whatever the animal."],
          ["Stay", "Stays where it is."],
          ["Relax", "Stays near a home spot and wanders (Wander 6 / 12 / 24 blocks)."]
        ] } },
        { table: { head: ["Attitude", "What the pet does"], rows: [
          ["Passive", "Never fights."],
          ["Defensive", "Fights whoever hurt it, you or what you hit."],
          ["Aggressive", "Also attacks hostile mobs near you (never creepers) within its Range (default 16)."]
        ] } },
        { ul: [
          "Pets never hunt other animals on their own.",
          "Pets have their own health, attack and armor per species (table below), and heal 1 health every 2 seconds after 10 seconds without damage (a setting).",
          "Babies ignore pet parents."
        ] }
      ] },
      { id: "riding", title: "Riding", blocks: [
        { ul: [
          "Ride from the pet window. Land pets can be ridden: the walking speed and jump come from the species, and a saddle adds 2 blocks/s on the animals that take one (horse family, pig, strider).",
          "Pets climb one-block steps while ridden. Sneak gets you off. You can ride through water.",
          "Flying pets (bats, parrots) can't be ridden yet.",
          "Saddles can be made from rabbit hide or wool instead of leather, and with a copper ingot instead of iron (same shape as the normal saddle)."
        ] }
      ] },
      { id: "stats", title: "Pet stats by species", blocks: [
        { p: "Speed and jump are for riding. Attack is the damage of the sword the species counts as." },
        { petstats: true }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "tameful" },
        { p: "Everyone can open the list. The settings part is only for the world owner or players with the server privilege." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Change them in the `/tameful` screen. They are saved in the mod's storage in the world. The defaults come from the game." },
        { gensettings: "tameful", desc: {
          immersive_taming: "Tame with the animal's food. Off = Simple: tame with a lead.",
          consume_lead: "Simple mode: the lead is used up when an animal is tamed.",
          max_tames: "Most pets per player (0 = no limit).",
          max_summoned: "Most pets out in the world at once (0 = no limit).",
          downed_seconds: "How long a downed pet recovers in the stable.",
          immortal: "Pets are downed instead of dying for good.",
          follow_teleport: "A following pet farther away than this many blocks is brought to you.",
          show_name: "Write the pet's name above it.",
          show_health: "Also show its health on its own line.",
          show_owner: "Also show its owner on its own line.",
          regen_health: "Pets heal over time."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "With HQ installed, a Tameful button in the HQ list runs `/tameful`. Without HQ the mod works exactly the same.",
          "Works with Mob Crate: a crated pet can still be stabled, and a stale copy is removed if you release it after that.",
          "Works with Conflict Resolution: other players can't hurt your pets by default.",
          "Pet data is saved with the animal and in the world, so it survives restarts."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "uikit", name: "UIKit", group: "Interface", icon: "U", hue: 270,
  summary: "The shared dark look and building blocks of every screen in the game.",
  page: {
    requires: "Mineclonia",
    install: "Server (part of the game)",
    modid: "uikit",
    intro: "UIKit gives every screen in the game the same dark look, and gives mod makers one set of building blocks for new screens. Players can change the look in one place.",
    sections: [
      { id: "look", title: "The look", blocks: [
        { ul: [
          "Gray beveled buttons, black fields, outlined panels and a centered title, in one dark theme.",
          "On and Off settings are buttons that read \"Label: On\" and turn gold when on.",
          "Other mods' own screens, and Mineclonia's inventory, can be given the same dark background and buttons with the **Other mods' screens** option."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "uikit" },
        { p: "Per player: the background, the panels, the text color and the text size. Everything is saved on the player." },
        { shots: [ { img: "img/shots/uikit/settings.jpg", cap: "The UI settings, with a live preview of buttons, field and text" } ] }
      ] },
      { id: "makers", title: "For mod makers", blocks: [
        { ul: [
          "`uikit.screen{name, title, width, command, description, can, denied, on_change, rows}` builds a settings screen and registers its chat command. Rows can be toggles, choices, fields, text and gaps.",
          "Lower-level helpers place every part by columns so screens line up the same way everywhere.",
          "The text typeface is the engine's own and cannot be changed by a mod."
        ] }
      ] }
    ]
  }
});
WIKI.mod({
  id: "wavematrix", name: "Wave Matrix", group: "Interface", icon: "W", hue: 290,
  summary: "Your own music player: bundled tracks, your own songs, favorites and the music discs.",
  page: {
    requires: "Mineclonia, uikit (included); optional wm_music for your own songs",
    install: "Server (works in single player too)",
    modid: "wavematrix",
    intro: "Your own music player: {{gen.wavematrix.bundled}} bundled tracks, your own .ogg songs, favorites and the Mineclonia music discs, all playing for you alone.",
    sections: [
      { id: "playing", title: "Playing", blocks: [
        { ul: [
          "Music plays for each player on their own, with their own settings. Nothing is downloaded when you join: a song is sent to you the first time you play it.",
          "**Mode**: Shuffle, In order or Loop.",
          "**Immersion**: Natural (a random pause of about 1 to 4 minutes between songs) or Continuous (song after song).",
          "**Plays**: All songs or only your Favorites.",
          "**Volume**. Changing it restarts the current song at the same spot.",
          "**Show song name**: the song's name appears on screen while it plays.",
          "A song starts about 5 seconds after you join, unless you pressed Stop."
        ] }
      ] },
      { id: "window", title: "The window", blocks: [
        { ul: [
          "A list of songs in groups, a Now playing area with a progress bar, Play, Stop and Next, and a star to mark favorites.",
          "Click a group's title to put the whole group in or out of Shuffle and In order. Click a song to select it; the note button plays it.",
          "The window updates while a song plays."
        ] },
        { shots: [ { img: "img/shots/wavematrix/window.jpg", cap: "The Wave Matrix window" } ] }
      ] },
      { id: "songs", title: "Songs", blocks: [
        { ul: [
          "**Bundled**: {{gen.wavematrix.bundled}} tracks, shown as Track 1 to Track {{gen.wavematrix.bundled}}.",
          "**Your own**: put .ogg files in the music folder. Every subfolder becomes a group.",
          "**Music discs**: the {{gen.wavematrix.discs}} Mineclonia discs are a group of their own, left out by default.",
          "Only .ogg songs are supported."
        ] },
        { h: "The music folder" },
        { ul: [
          "Your own songs live in a shared music folder (the wm_music mod, turned on for each world that uses Wave Matrix). On a server it is the server's folder, so only people with access to it can add songs.",
          "The launcher's **Settings** tab manages the music folder. Its **Import from Minecraft...** button copies the music from a Minecraft you own on this computer (found automatically, or pick its folder) into the music folder, one group per area: Overworld, Nether, End, Menu and Discs. Nothing is uploaded, and nothing from Minecraft is included with the game."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "wm" },
        { p: "Opens the Wave Matrix window (everyone)." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Per player, in the window, and saved on the player." },
        { gensettings: "wavematrix", fmt: { volume: "pct" }, desc: {
          mode: "shuffle, in_order or loop.",
          continuous: "Off = Natural (pauses between songs); on = Continuous.",
          favorites_only: "Off = all songs; on = only your favorites.",
          show_name: "Show the song name while it plays.",
          volume: "Playback volume."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "With HQ installed, a Wave Matrix button in the HQ list runs `/wm`.",
          "The bundled tracks are all rights reserved and for use with this mod only."
        ] }
      ] }
    ]
  }
});
WIKI.features={
  "format": 1,
  "features": [
    { "id": "wavematrix", "name": "Wave Matrix", "description": "Music: a personal playlist for every player, with the /wm window.", "default": true, "type": "free" },
    { "id": "nosleep", "name": "No Sleep", "description": "Beds only set your respawn point; nobody can sleep through the night.", "default": true, "type": "free" },
    { "id": "peaceandquiet", "name": "Peace and Quiet", "description": "Hides the advancement popups (per player).", "default": true, "type": "free" },
    { "id": "mobcrate", "name": "Mob Crate", "description": "Craft a crate to carry a mob (with all its data) and set it down elsewhere.", "default": true, "type": "free" },
    { "id": "identifiable", "name": "Identifiable", "description": "A small panel naming the block, creature or item you look at.", "default": true, "type": "free" },
    { "id": "effects", "name": "Effects", "description": "Small visual and sound effects such as water splashes (/effects).", "default": true, "type": "free" },
    { "id": "conflictresolution", "name": "Conflict Resolution", "description": "PvP on or off, and protection for tamed animals.", "default": true, "type": "locked" },
    { "id": "dungeoneer", "name": "Dungeoneer", "description": "Random dungeons built on demand in a dimension of their own.", "default": true, "type": "locked" },
    { "id": "redalert", "name": "Red Alert", "description": "A power system for redstone: batteries, generators, solar panels, power wire and machines; wired redstone signals only work on a powered network.", "default": true, "type": "locked" },
    { "id": "immersive_survival", "name": "Immersive Survival", "description": "Harsher, more hands-on survival: bone meal no longer grows plants, new recipes for string, wool, leather, arrows and quartz, chickens drop feathers.", "default": true, "type": "locked" }
  ]
}
;
WIKI.changes=[
  "2026-11-20: dev notes migrated to DEVNOTES.md (local); reference repos added.",
  "2026-11-20: Tameful per-species stats (health, attack, armor, crit).",
  "2026-11-20: Tameful riding (all land pets, per-species speed/jump, saddle bonus, step climbing, Shift to dismount).",
  "2026-11-20: patches/ workflow + lt patchwork/mkpatch; luanti_fixes mod (poplar shelf texture, removes the red startup error).",
  "2026-11-20: HQ mod (shortcut screen, own commands, quick buttons, inventory HQ + mini buttons for survival and creative).",
  "2026-11-20: HQ village finder and mini-button pictures; patches README documents luanti_fixes.",
  "2026-11-20: Tameful pet window (stick), naming, mode buttons, health regen.",
  "2026-11-20: Tameful attitude (passive/defensive/aggressive, range), relax mode with wander, pets no longer hunt on their own.",
  "2026-11-20: Tameful uniform walk speed (3.5 wander / 7 follow), name tags blocked on pets, vanilla-tamed animals join the roster.",
  "2026-11-20: Tameful name/health/owner lines + settings, saddle recipes, babies ignore pet parents, Inventory button, riding in water.",
  "2026-11-20: Tameful striders keep pace out of lava, rabbits hop sooner; full scenario test passes (38/38).",
  "2026-11-20: NoSleep (beds set respawn, no sleeping) and Mob Crate ports for Mineclonia; HQ shortcuts for both.",
  "2026-11-20: Identifiable port (panel for blocks/creatures/players/items, harvest info, crop growth, light, spawnable, villager job, zoom, /idconfig).",
  "2026-11-20: end-of-session plan/backlog written to DEVNOTES.md.",
  "2026-11-20: Conflict Resolution port (PvP on/off, protect other players' pets, protect own pets, /pvp, /cr, HQ button).",
  "2026-11-20: Peace and Quiet port (hides advancement popups per player, hidden by default; /peaceandquiet).",
  "2026-11-24: shared UI library mod (uikit): one dark look for every screen, settings window (/uikit) for background, panels, text color and size.",
  "2026-11-24: all mod screens moved to the shared look; settings checkboxes became On/Off buttons; Tameful, Identifiable, Wave Matrix, HQ, Populations, Conflict Resolution, Mob Crate, No Sleep and Peace and Quiet updated.",
  "2026-11-25: launcher: Creative is a checkbox on the Play tab (not at world creation) and is applied at launch; removed the global Enable all / Disable all on the Mods tab.",
  "2026-11-27: Multiversatile (new): dimensions for Mineclonia as bands of heights in one map; Minecraft-style build limits and out-of-bounds death, per-player sky/light, travel with return points, reusable cleaned areas for throwaway worlds.",
  "2026-11-27: Dungeoneer (new): random castle dungeons in their own dimension; portal frame + keys (tier I drops from hostile mobs, higher keys from boss chests), enter/reset/leave windows, monsters placed by hand, boss with tier abilities and boss bar, sealed loot chest, empty-time / death / grave resets, /dungeon commands, settings screen and HQ button.",
  "2026-11-28: Minecloned (new game): Mineclonia with our mods built in, built by tools/build_game.sh (lt buildgame, install.sh release); launcher has a Games tab, a Game box in the header (worlds and mods of the current game), installs/updates the game from the folder beside it, and no longer has a category or Updates tab for our mods.",
  "2026-11-28: per-player game mode: Creative/Survival per player (also in worlds started with Creative), the mode sets or removes fly, fast, noclip, teleport, bring, give, maphack, settime, weather_manager and debug; /grant and /revoke cannot change those; gameplay commands (/xp, /effect, /kill, /gamemode ...) need Creative mode instead of the server privilege; new /op and /deop; HQ has a Game mode dropdown; in singleplayer the Creative checkbox decides the mode at every join.",
  "2026-12-01: the game is now called Destination (was Minecloned): game id destination, wiki, README, launcher and scripts renamed; the launcher moves an installed Minecloned game and its worlds to the new id on start. New GitHub repo catastrophic-impact/Destination with a fresh history.",
  "2026-12-01: wiki: own mod icons (item textures and original line icons), new tagline, Skindependence screenshots use original skins and capes. Removed all third-party and Minecraft-looking pictures (mod logos, wiki home picture, launcher background; both now plain gradients).",
  "2026-12-02: Red Alert (new, world feature, on by default and fixed at world creation): batteries, generators, solar generators, power wire, Power Frame and Junction, grinder, furnace, Power Hopper (also loads minecarts), Wood Rail and Station Rail; signals that run along redstone wire need a charged battery, direct levers/buttons stay free; hand crank and lever gates; wiki page.",
  "2026-12-02: version 1.0.0: first release of Destination (game, launcher, wiki).",
  "2026-12-02: launcher and wiki carry their own fonts; wiki: Red Alert page extended.",
  "2026-12-02: Red Alert: batteries in a network share charge equally and stay lit in sunlight; solar generators show their status; machine screens say where coal goes.",
  "2026-12-02: Creative inventory: dropping an item on a full slot now swaps it with the one on the mouse.",
  "2026-12-02: Red Alert: networks run on generators and solar panels without batteries; partial power when short; solar 1 per second; only levers, buttons and pressure plates are free; repeaters and Junctions fixed; network status in the Identifiable panel; yellow wire when short.",
  "2026-12-02: Creative inventory: items clicked into the catalog are destroyed, the catalog never changes, and a held item can be swapped with the same slot.",
  "2026-12-02: Red Alert: Power Hopper shaped and placed like a normal hopper, new Horizontal Power Hopper; a minecart set down on a Station Rail leaves away from the block or power part at the end; solar generators make nothing in rain or snow.",
  "2026-12-02: Wave Matrix: pausing the game no longer makes the song timer run ahead of the music.",
  "2026-12-03: Red Alert: a minecart set down on a Station Rail leaves the way you face, a screwdriver turns a waiting cart, and the direction is kept across restarts.",
  "2026-12-03: Red Alert: Forester Cart (first red cart): battery, motor, 27 slots, charged at powered Station Rails, works with Power Hoppers and ordinary hoppers. Tree chopping comes next.",
  "2026-12-03: Red Alert: the Forester Cart chops natural trees beside the track, stores the wood, replants and drives on.",
  "2026-12-03: Red Alert: the Forester Cart also stores sticks and picks up items lying beside the track.",
  "2026-12-03: Red Alert: Chest Cart (battery, motor, 27 slots) that sweeps up items beside the track like the Forester.",
  "2026-12-03: Game modes: a world is made as Creative, Survival or Hardcore and the mode never changes. Survival and Hardcore worlds cannot switch to Creative (HQ, /gamemode); Creative worlds still switch in game. The Play tab shows each world's mode. (Hardcore death rules come next.)",
  "2026-12-03: Hardcore worlds: when you die you become a spectator for good (flies, invisible, no damage, mobs ignore you, nothing picked up); your death is saved at once.",
  "2026-12-03: Hardcore, solo: the death screen offers Delete world (asks to confirm); the launcher deletes the world after Luanti closes, also at its next start.",
  "2026-12-03: Launcher: the Play row no longer wraps; a long world name is cut with an ellipsis on the Play button.",
  "2026-12-03: Engine: Luanti updated to 5.18.1; the recent chat is now in the bottom left corner at 40% of the window width (settings chat_bottom_left, chat_width_percent, chat_bottom_margin).",
  "2026-12-03: Red Alert: one dark orange Power Frame (replaces three), orange dust icon for Power Wire, Wire recipe gives 4, Wood Rail 6; recipe book search box fixed.",
  "2026-12-03: Red Alert: doors and pistons pay once per move, lamps per second; levers, buttons and plates make hand power; carts charge at 20; Forester breaks trees log by log; power wire on walls and ceilings.",
  "2026-12-03: Red Alert: switching off an ordinary hopper with a signal is free and needs no power.",
  "2026-12-03: Red Alert: every new step on a pressure plate makes hand power, also right after stepping off; standing on it counts once.",
  "2026-12-03: Recipe book: shows all recipes (no more unlocking); new button to list only what you can craft from your inventory.",
  "2026-12-04: Red Alert: cart batteries (copper 200 to netherite 1000) in a battery slot, tool slots on carts, new Harvest Cart (harvest, replant, cane, cactus, melons, tilling), Forester chops at 1/4 player speed and vines let go.",
  "2026-12-04: Red Alert Mining Cart (tunnel 3x2, lays rails, turns back when low), power = seconds of work for all tool carts, wiki updated.",
  "2026-12-04: Red Alert: the Harvest Cart only works the block directly left and right of its track.",
  "2026-12-04: All carts (ordinary ones too) no longer break when driving past a cactus, only when running into one.",
  "2026-12-04: Red Alert Mining Cart honours Fortune and Silk Touch on its pickaxe.",
  "2026-12-04: The recipe book shows the Redstone Grinder recipes for the dusts.",
  "2026-12-04: Recipe book: \"Used in\" button and category tabs. Red Alert Mining Cart leaves experience orbs.",
  "2026-12-04: Typed text is visible again in the recipe book search box (and other old-style screens).",
  "2026-12-04: Red Alert tool carts (Forester, Harvest, Mining) do no work until they have stopped at a powered Station Rail; the Forester keeps enough charge for the way back before it starts a tree.",
  "2026-12-04: Red Alert Mining Cart: new switch 'Pick up track on way back' takes up the rails it laid as it rolls home.",
  "2026-12-04: Luanti (our build): pictures sent to objects as text, such as a live camera feed, no longer pile up in memory.",
  "2026-12-04: Red Alert security cameras, first version: Security Camera (floor, wall, ceiling; turn and tilt) and Security Monitor with a live picture, power in at the back, cameras on the other sides.",
  "2026-12-04: Red Alert: floor wire reaches a Security Camera one block step up or down (drawn to it); the Security Monitor's power side has a plug and orange edges.",
  "2026-12-04: Red Alert: Security Monitors side by side join into 2x2, 3x3 and 4x4 screens with a sharper picture; 1 power per second per block plus 1 for the camera.",
  "2026-12-04: Red Alert cameras: pictures are drawn in the background, much faster: up to about 4 a second, 64x64 on a single monitor, proper shapes for slabs, stairs, fences, panes and torches.",
  "2026-12-04: Red Alert cameras: block and mob colours now come from their textures; grey night-vision picture when it is dark at the camera.",
  "2026-12-04: Red Alert cameras work up to 200 blocks from their monitor; the watched place stays loaded while someone is at the screen.",
  "2026-12-04: Red Alert cameras: aim them from the monitor window (it sits at the side so you watch the screen), swivel mode (30/45/60/90 degrees each way) and normal/wide/zoom view.",
  "2026-12-04: Red Alert cameras are now truly live (our engine draws them: real textures, creatures, day and night; 256 dots, 48 blocks far). Standard Luanti shows no signal; the grey night vision and the old server-drawn picture are gone.",
  "2026-12-04: Red Alert screens join up to 2x2.",
  "2026-12-05: vendor/ holds Mineclonia and Luanti at the pinned commits; the build scripts use them (no download).",
  "2026-12-05: Red Alert cameras: wide view no longer cuts off the bottom of the picture (eye a little in front of the camera, closer things are drawn).",
  "2026-12-05: the zoom key works again after sprinting or a speed effect (a leftover FOV setting from Mineclonia blocked it).",
  "2026-12-05: Red Alert camera code split into separate files (no change in behaviour); camera tests updated.",
  "2026-12-05: Red Alert monitors no longer join by themselves: new Large Security Monitor (2x2, one piece), you pick each screen's camera, one screen per camera, switching a screen off frees it, cameras can be named.",
  "2026-12-05: Red Alert cameras detect motion: choose what counts in the monitor window; the screen is outlined while it moves and 4 s after.",
  "2026-12-05: Red Alert monitors give a redstone signal on motion, on every side but the screen, as long as the outline shows.",
  "2026-12-05: Red Alert grinder: new recipes (flour for bread, flint, gravel, sand, sugar, bone meal, blaze powder, dye, string, quartz).",
  "2026-12-05: Red Alert Power Hoppers sort: five sample slots, with samples only those items are taken in.",
  "2026-12-05: Red Alert Power Station and powered tools (iron, gold, diamond, netherite): made with the normal shape plus a battery, never break, recharge in the station.",
  "2026-12-05: Red Alert powered armour (iron, gold, diamond, netherite): made and charged in the Power Station, never breaks, each hit costs 1 power, no protection when empty.",
  "2026-12-05: Red Alert play-test world builder: Survival \"showcase\" world with a test yard.",
  "2026-12-05: Red Alert Redstone Battery: the charge picture has 10 bars (one per 50 power) instead of 4.",
  "2026-12-05: Red Alert Sentry Bot, Charging Pad and Bot Station: a rock-throwing guard on a cart battery that stands or patrols, attacks an editable list, recharges and heals on a pad and can be repaired.",
  "2026-12-05: Red Alert showcase test world is now Creative.",
  "2026-12-05: Red Alert Sentry Bot with an empty battery crawls to a Charging Pad; fixed it not charging when placed on one.",
  "2026-12-05: Red Alert Sentry Bot window updates at once when a battery is put in or taken out.",
  "2026-12-05: Red Alert sentry bot: rocks knock enemies back, the bot stands in the middle of the pad to charge, its window shows charge and health live; adding targets has its own page.",
  "2026-12-05: Red Alert: Power Bow and Power Crossbow (copper to netherite), no arrows: they shoot a red energy bolt and run on a built-in battery; made in the Power Station.",
  "2026-12-05: Peace and Quiet: wiki page and README description brought up to date.",
  "2026-12-05: Peace and Quiet: hiding popups no longer blocks other mods' advancement hooks; old code and an unneeded dependency removed.",
  "2026-12-05: Spawn Manager: wiki page and README description explain the animal limits more accurately.",
  "2026-12-05: Spawn Manager: a spawn category that already exists can no longer be overwritten by accident.",
  "2026-12-05: No Sleep: wiki page and README description brought up to date.",
  "2026-12-05: No Sleep: straw beds can no longer be used to skip the night; the settings note follows the switch; old code removed.",
  "2026-12-05: Medieval Weapons: wiki page and README description brought up to date.",
  "2026-12-05: Medieval Weapons: killing blows sweep and push, the mace needs a recharged swing, arrows no longer trigger abilities, PvP off protects players from the mace, weapons last as long as swords, the battle axe strips logs.",
  "2026-12-05: Fixed player hits not reaching mod effects (legendary \"when hurt\" gear, pets reacting to fights with players).",
  "2026-12-05: Conflict Resolution: a blocked attack now does nothing at all (no fire, knockback, anger or harmful potion effects), sentry bots and pets respect it, flaming-arrow TNT counts as the shooter's.",
  "2026-12-06: Effects: splashes now need a real drop into the water (walking or sprinting in sideways no longer splashes), waterfall spray no longer wastes slots when two players stand near one fall, dependency list cleaned.",
  "2026-12-06: Mob Crate: wide mobs (iron golem, ghast) are only released where they fit, old field and dead boss names removed, dependency list cleaned.",
  "2026-12-06: Multiversatile: dimension slot pools are checked against the real map edge, cleaning a slot waits while a player is inside it.",
  "2026-12-06: Skindependence: a cape chosen together with a skin is no longer lost at join, replaced images are forgotten, message floods are cut off.",
  "2026-12-06: Legendary: on-hit properties only trigger on real melee and arrow hits (not on explosions or the item's own lightning), small cleanups.",
  "2026-12-06: UIKit: wiki page shows the UI settings window; test brought up to date.",
  "2026-12-06: HQ: wiki explains the fixed game mode in Survival worlds, unused option and dependencies removed, test covers both world kinds.",
  "2026-12-06: Wave Matrix: Natural pause is now 1-4 minutes, a song that fails to load times out, a clear message when there is nothing to play, rescan refreshes song lengths, cleanups.",
  "2026-12-06: Bees: a bee that has stung no longer flies into a hive, tests brought up to date, wiki notes the Tameful breed-or-tame question, cleanups.",
  "2026-12-06: Luanti Fixes: split into smaller files, flood memory is pruned, new flood test, wiki lists the swap, damage and zoom fixes.",
  "2026-12-06: Identifiable: HQ gets the hide/show and hide-what-I-look-at buttons, the panel no longer stays hidden after dying with the settings open, name tag scan does less work.",
  "2026-12-06: Populations: villagers no longer collect a growing pile of pacing entries during the social hours, code split into smaller files, new test.",
  "2026-12-06: Tameful: code split into smaller files (taming, stable), shared helpers for renaming and where a pet appears, one upkeep pass, old test and comments cleaned up.",
  "2026-12-06: Tameful: a rider is dismounted properly (normal size, camera) when their pet is downed or put in the stable while they ride it; new test.",
  "2026-12-06: Dungeoneer: monsters are no longer placed inside walls or props, the Reset window only warns about items when a chest really holds some, the dungeon list is kept in memory, command and chest code tidied, tests brought up to date.",
  "2026-12-06: Red Alert: core code split into network, supply, gate and step files; tests brought up to date; wiki gets pictures of the Power Station, power bow bolts, Sentry Bot and Bot Station.",
  "2026-12-06: Removed upstream CI workflow files and templates from vendor/luanti (this project uses no workflows).",
  "2026-12-06: Red Alert: the generator no longer converts the old burn_left fuel format; upstream GitLab CI file removed from vendor/luanti.",
  "2026-12-06: Everything that is not uploaded (notes, scratch, reference clones, release build, dist) now lives in the git-ignored local/ folder; scripts and READMEs use the new paths. Showcase world builder gets a /bots corner.",
  "2026-12-06: Bundled the REFI Textures pack (CC BY-SA 4.0, credited) for the launcher's upcoming texture pack choice.",
  "2026-12-06: Launcher: texture packs are remembered per world and applied at every start (backend; the picker comes next).",
  "2026-12-06: Launcher: texture pack choice in the New world and World settings dialogs (default textures or REFI), shown on the world list; dialogs scroll on small windows.",
  "2026-12-06: Launcher: tabs are now Play, Mods, Get more, Wiki, Settings (Games and Folders moved into Settings, ContentDB is always visible and says when it is offline, type buttons for mods/games/texture packs); the Play tab offers the game install/update and shows when a world was last played; bigger window.",
  "2026-12-06: REFI pack: left out 11 inventory screen images so Destination's dark inventory look stays with REFI on.",
  "2026-12-06: version 1.0.1: launcher with texture packs (REFI Textures bundled), new tab layout (Play, Mods, Get more, Wiki, Settings), game install/update banner.",
  "2026-12-07: Power bows and crossbows: drawing and loading no longer make the held weapon dip at every stage (set_wielded_item skips the swap animation).",
  "2026-12-07: Power bows/tools taken from the creative menu count as fully charged (the first shot used to turn them into empty ones). Sentry bot: range doubled to 20, patrol removed; it lives on a charging pad, returns to one when knocked off, and the window says \"(No charging pad found)\" when none is in reach. Skindependence: the cape hung on the chest and was missing from behind, now it is on the back; the skin/cape screen previews use separate model names.",
  "2026-12-07: Villagers no longer get stuck jumping on a bed in a low room (moved off the bed to the nearest free spot).",
  "2026-12-07: Skindependence: the Skins tab no longer draws a thin body made of the cape picture when only a cape is worn; both tabs now show skin and cape together; the cape in the world no longer floats behind the back.",
  "2026-12-07: Villagers are 0.5 blocks wide again, like Mineclonia's (the borrowed zombie body had made them 0.6 by accident).",
  "2026-12-07: Villagers no longer get stuck jumping at doors: they do not jump in a doorway on level ground, and a door that stands closed while marked open is swung open and repaired.",
  "2026-12-07: Villagers near the bell no longer start a pacing walk and turn back a second later (walk off, turn, stop, repeat); only villagers not wanted at the bell pace during the social hours.",
  "2026-12-07: Identifiable: a villager with 40 health showed \"40 / 20\"; the maximum now reads 40.",
  "2026-12-07: Villagers that cannot reach the next stretch of a far walk (to job site, bell or home) pick another stretch at once instead of standing still for a minute and then giving up their job site.",
  "2026-12-07: Creative menu: a Dungeon Key for every tier and every dungeon type (54 keys); each opens its own kind of dungeon and is used up like a normal key.",
  "2026-12-08: Immersive Survival mod (step 1): bone meal no longer grows plants, recipes for string/wool, rotten flesh to leather, cobblestone arrows, sand + bone meal to quartz, chickens drop feathers.",
  "2026-12-08: Immersive Survival: players heal at any hunger above 0 (slow, costs hunger); at 0 hunger no healing, half walking speed, and no starvation damage.",
  "2026-12-08: Immersive Survival: caves and any place without light are extremely dark (torches and normal light unchanged; moonlit nights stay readable).",
  "2026-12-08: Villagers: far fewer stand-up/step-back/stop flickers when they arrive at the bell and when two of them stop to talk.",
  "2026-12-08: mobs push each other smoothly (no more bouncing, flinging or head-on blocking); villagers keep their distance without small teleports.",
  "2026-12-08: villagers at the bell walk there once, then stand and chat (no more flickering between standing and walking).",
  "2026-12-08: Immersive Survival: nights nearly black (rain too), darker caves; held light sources light the way (main and off-hand, torches go out in water).",
  "2026-12-08: frame-time test rig (tools/perf_frames.sh, tests/perf_fly).",
  "2026-12-08: bees no longer flood the log with animation warnings.",
  "2026-12-08: village frame-time rig for shadow settings (tools/perf_village.sh).",
  "2026-12-08: dynamic shadows: mobs and objects cast shadows only within 40 blocks (engine patch 0004, setting shadow_object_distance); fewer frame drops in villages.",
  "2026-12-08: Red Alert: Auto Crafter (3x3 sample recipe, 9 ingredient slots, 2 power per craft, works with hoppers).",
  "2026-12-08: Red Alert: scuba helmets in five metals (endless air while charged, 1 power per second underwater, protect like their metal, made in the Power Station).",
  "2026-12-08: Red Alert: flashlights in five metals (held or off-hand, light where you look, 1 power per 2 s) and a Spotlight block (aimable beam on power, switched off by redstone).",
  "2026-12-08: Sentry Bot: new robot model (torso, grey arms, thruster) instead of the snow golem; hovers with a slow float, lands on its pad or without power, swings its arm when throwing.",
  "2026-12-08: tests: the vanishing sentry bot was a test fault (player fell off the platform, the bot's area unloaded); fixed, added an unload check; village test records hops and snaps.",
  "2026-12-08: Flashlights are held pointing ahead instead of up at the sky.",
  "2026-12-08: Sentry Bot: Follow and Guard here switches; with both off it stays on a pad. Charges by itself, hovers again when full, bots take turns on a pad, fades out and teleports when left behind or stuck. Pad reach is now 48 blocks.",
  "2026-12-08: Wiki: Immersive Survival recipes in one table, new Sentry Bot text.",
  "2026-12-09: Red Alert: carts and bots keep a gap on the rails like trains and, head-on, the one with more charge turns the other around. New Sentry Cart: the sentry robot rides the rails, throws rocks while it rides, with its own window. Sharing a charging pad works for several bots.",
  "2026-12-09: Red Alert: a new Red Alert settings screen (/redalert and an HQ button) chooses whether the Sentry Cart is shown as a hovering robot or as a red cart; it changes at once and works the same either way.",
  "2026-12-09: version 1.0.2: Sentry Cart, rail traffic for red carts, shared charging pads, Red Alert settings screen; flashlight held ahead.",
  "2026-12-09: Wave Matrix: the playing song counts as selected, so Favorite works when the game starts a song on its own.",
  "2026-12-09: HQ regrouped: titled cards (Game mode, Time, Weather, Effects, Villages), tabs Mods / Your shortcuts; Identifiable is one HQ entry, its hide/show buttons moved into /idconfig.",
  "2026-12-09: Capes are now part of the player model (own bone): hang flush, swing out when walking, running and falling; no more floating cape object.",
  "2026-12-09: Wave Matrix screen: cards (Now playing, Playback), Favorite button names its song.",
  "2026-12-09: Settings screens (Red Alert, Dungeoneer, ...): more room at the bottom of the panel.",
  "2026-12-09: Cape no longer snaps back while running (the model's own cape animation was fighting the swing).",
  "2026-12-09: Red Alert: the Sentry Cart robot faces the way it rides and turns to the enemy it throws at.",
  "2026-12-09: Red Alert: four bots (Sentry, Forester, Farmer, Mining) that ride rails, built at the Bot Station; the Sentry Cart looks like a cart again; the free-moving Sentry Bot, Charging Pad, bot repair and the cart look setting are removed.",
  "2026-12-09: Wiki pictures of the bots; farming tests no longer fail when plants grow back.",
  "2026-12-09: Red Alert: the Bot Station uses a laid-out recipe shown in its window; the bots float smoothly.",
  "2026-12-09: Red Alert: Power Wire, Station Rail, Frame, Junction, Power Hopper and Chest Cart now craft in a set shape; the Chest Cart takes 2 redstone.",
  "2026-12-09: Red Alert: one Bot replaces the job carts and job bots; its item sets the job (nothing = collects items, axe, hoe, pickaxe, bow or crossbow without arrows); it unloads into chests beside a Station Rail.",
  "2026-12-09: Red Alert: the bot shows its tool, bow or crossbow in its right hand and swings that arm.",
  "2026-12-09: Red Alert: bots have a \"Friendly to all players\" tick (others may use it, it never shoots players); a sentry holds its arm up while shooting.",
  "2026-12-09: Red Alert: sentry bolts do 4 damage with a bow and 6 with a crossbow, which fires slower and knocks back twice as far.",
  "2026-12-09: Red Alert: the loot bot also has to stop at a powered Station Rail once before it collects.",
  "2026-12-09: Red Alert: the bot holds its axe and hoe the right way round.",
  "2026-12-10: tests/playtest_world: builds a Creative play-test world with stations for the 1.0.3 changes (sentry bots, held items, power bows, flashlights, capes, menus, villagers).",
  "2026-12-10: sentry bots shoot half as fast (bow one bolt a second, crossbow one per 1.8 s); test redalert_sentryrate.",
  "2026-12-10: bot windows and the Identifiable overlay show a status line (nearest powered Station Rail within 64 rail blocks, out of power, charging).",
  "2026-12-10: bots drive to a charger by themselves (crawl when empty, Route broken), one vehicle per rail path, bots pass through each other, Charging Pad beside a rail.",
  "2026-12-10: Red Alert mining bot: one rail slot, finishes when out of rails/storage full/blocked, rides back to its start (optionally picks up its rails), waits for a new job; out of power it charges and digs on.",
  "2026-12-10: Red Alert farming bot harvests nether wart and picks ripe sweet berries; wiki text for charging, mining and the Charging Pad.",
  "2026-12-10: self-fuel chain tested: logs > hopper > redstone furnace > hopper > Redstone Generator keeps a network charged by itself; play-test forest station uses it.",
  "2026-12-10: forester bot picks cocoa pods off jungle trunks while felling; test redalert_cocoa.",
  "2026-12-10: mining bot looks at the cell, lays the rail, pauses, then rolls onto it slowly instead of snapping; test redalert_minerlay.",
  "2026-12-10: wiki pictures refreshed (Wave Matrix, HQ, capes screen), new picture of the bot window; wiki build no longer prints a copy error.",
  "2026-12-11: bots move in whole steps: they roll to the middle of the cell, turn to the crop or tree, work, turn forward and set off; no more snapping at work, Charging Pads and Station Rails; test redalert_botmove.",
  "2026-12-11: new Charging Rail: a stop in the track that only charges bots and red carts (40 power per second), lets full ones roll over it and slows bots to roll in; the Charging Pad no longer docks bots (kept for drones); new recipe in the wiki.",
  "2026-12-12: play-test world builder: numbered TEST 1-13 signs, /t N, Charging Rail station, self-powered forester chain (log-only unload hopper), nether wart/berries/cocoa for the farm and forest bots.",
  "2026-12-12: fixed bots racing past a Charging Rail at about 8 blocks per second: slowing down now really sets the speed instead of adding to it; test redalert_chargespeed.",
  "2026-12-12: fixed a crash when a world with a working farm bot was loaded again.",
  "2026-12-12: play-test world: Test 2 start battery raised and rail batteries moved off the track so the self-powered forester chain runs.",
  "2026-12-12: bots keep apart and no longer roll through each other (they wait behind a charging bot, head-on one turns back); the Charging Rail starts charging half a second after the bot has stopped; tests redalert_botspacing, redalert_chargestop.",
  "2026-12-12: bots leave a Charging or Station Rail at their normal speed instead of a bit faster.",
  "2026-12-20: started a new launcher written in Rust (launcher_rs): no video-driver dependence, much smaller and faster to start; it has the worlds, mods, Get more (ContentDB), wiki button and settings (games, skins, capes, music) screens; the Electron launcher stays until it is fully checked.",
  "2026-12-20: the new launcher is one file with its font inside and needs no extra libraries; install.sh and the release folder now build and include it (destination-launcher) next to the older launcher.",
  "2026-12-20: new launcher: fixed the oversized \"Check for updates\" row on the Get more screen when nothing is installed; tests now cover skin/cape conversion, music import and game install/update.",
  "2026-12-20: install.sh fixed (the final release step looked in the wrong folder) and tested end to end on a brand-new build box; the packaged zip with the new launcher runs without touching the home folder.",
  "2026-12-20: removed the old Electron launcher and the old terminal launcher; the new launcher is the only one. install.sh no longer needs Node, and make_dist.sh takes the version as an argument.",
  "2026-12-21: README now describes the Rust launcher and install.sh (no Electron, AppImage or npm); wiki Red Alert page: bots keep a gap and no longer roll through each other.",
  "2026-12-21: version 1.1.0 (README and wiki).",
  "2026-12-21: fixed a Power Hopper above a furnace: saplings and other non-smeltable fuel go to the fuel slot, logs to the input, so the furnace no longer jams on saplings; test redalert_saplingjam.",
  "2026-12-21: bots now roll through each other and no longer wait behind or turn back for one another (this froze whole lines); a bot that is working, charging or unloading takes its cell, other bots never stop or start work there and just roll on; test redalert_botpass.",
  "2026-12-21: villagers standing still in the test pen explained (stock Mineclonia: no job site or bell means no walking during work and social hours); probe test pop_standstill.",
  "2026-12-21: power bows and crossbows: holding the right mouse button no longer makes the player's arms swing for ever (they now get the normal bow pose); test redalert_bowclick logs the pose.",
  "2026-12-21: probe test redalert_boltflight: power bolts fly exactly like normal arrows on the server; arrow lag not reproducible there.",
  "2026-12-21: the wiki can be published with GitHub Pages: a root index.html sends visitors to wiki/index.html.",
  "2026-12-21: README starts with a large link to the online wiki (GitHub Pages).",
  "2026-12-21: new worlds start with mouse sensitivity 0.05 and double-tap-to-fly on (a player's own settings still win); New world dialog, README and wiki now say clearly that Creative worlds can switch to Survival in game while Survival and Hardcore worlds never become Creative; new wiki page about the launcher and ContentDB; wiki mentions how a Power Hopper feeds furnaces.",
  "2026-12-21: version 1.1.1 (README, wiki, release build).",
  "2026-12-21: fixed the launcher's Wiki tab showing nothing with a Flatpak browser: the launcher now serves the wiki on this computer only (127.0.0.1) while it is open.",
  "2026-12-21: version 1.1.2 (README, wiki, release build).",
  "2026-12-21: wiki top menu links to the new Launcher page."
]
;
WIKI.credits="# Credits and licenses\n\n## This project\nUnless a file or folder says otherwise, the code and original assets in this repository are licensed\nunder the GNU General Public License, version 3 or (at your option) any later version. See `LICENSE`.\n\n## Exceptions\n- **Wave Matrix music** (`mods/wavematrix/music/`): all rights reserved. Bundled only for use with this\n  project's Wave Matrix mod. See `mods/wavematrix/music/LICENSE`.\n- **Bee model, textures and sounds** (`mods/bees/models/`, `mods/bees/textures/`, `mods/bees/sounds/`): from the X Farming mod by SaKeL (https://content.luanti.org/packages/SaKeL/x_farming/), CC BY-SA 4.0, renamed only, see `LICENSE.txt` there. `bees_bee_features_angry.png` is our recolour of the eyes (`tools/make_bee_angry_eyes.py`), same license.\n- **Villager skins** (`mods/populations/textures/`): generated from Mineclonia's mcl_skins layers (MrRar; \"Pixel Perfection\" by XSSheep), CC BY-SA 4.0, attribution in `LICENSE.txt` there.\n- **Skindependence player models** (`mods/skindependence/models/skindependence_character*.b3d`, `skindependence_preview*.b3d`): generated by `tools/make_skin_model.py` from Mineclonia's player models (mcl_armor; Mineclonia credits its 3D models to 22i, tobyplowy, epCode and pixelzone), with a 64x64 skin layout and extra outer-layer geometry (the preview ones also carry a cape on the back). They keep the license of the Mineclonia models they come from.\n\n- **Medieval weapon textures** (`mods/medieval_weapons/textures/`): from the Medival Combat mod by jawmer (https://github.com/JustJawmer/Medival-Combat), CC BY 4.0, copied and recoloured (`tools/make_medieval_textures.py`); the weapon types follow that mod's ideas, the code is ours. See `LICENSE.txt` there.\n\n- **REFI Textures** (`vendor/textures/refi_textures/`): texture pack by MysticTempest (https://github.com/MysticTempest/REFI_Textures, https://content.luanti.org/packages/MysticTempest/refi_textures/), CC BY-SA 4.0, unchanged except that scripts, menu images, skin templates, non-Mineclonia folders and 11 inventory screen images (which Destination's own interface replaces) were left out. License text in `License.txt` there. Offered by the launcher as an optional texture pack.\n\n- **Fonts** (`launcher_rs/assets/fonts/`, `wiki/fonts/`): Arimo and Cousine, SIL Open Font License 1.1, the copies that ship with Luanti. License texts beside the files.\n\n## Built on\n- **Luanti** (https://www.luanti.org), LGPL-2.1-or-later.\n- **Slint** (https://slint.dev), used under GPL-3.0, for the Rust launcher's windows (`launcher_rs/`), together with other open source Rust libraries (see `launcher_rs/Cargo.toml`).\n- **Mineclonia** (https://codeberg.org/mineclonia/mineclonia), GPL-3.0-or-later. These mods run on top of it\n  and are not part of it.\n\n## Not affiliated\nThis is a fan project, not made or endorsed by Mojang AB or Microsoft. It contains no Minecraft assets.\n"
;
WIKI.page({
  id: "credits", title: "Credits and licences",
  intro: "This page is taken from the project's own credits file, so it is always the current one.",
  sections: [ { id: "credits", title: "Credits", blocks: [ { markdown: "credits" } ] } ]
});
WIKI.page({
  id: "launcher", title: "The launcher",
  intro: "The launcher installs and starts {{site.project}} and keeps your worlds, skins and music. It is one small program, portable, and everything it saves stays in the folder next to it.",
  sections: [
    { id: "what", title: "What it is", blocks: [
      { ul: [
        "One file, `destination-launcher`, with nothing else to install. It does not use your graphics card, so it starts fast and works on any system.",
        "It is portable: its settings live in a `launcher-data` folder next to it and are never written to your home folder. Move or delete the folder and everything goes with it.",
        "It runs the Luanti engine that comes in the `luanti` folder beside it. Worlds, games, mods, texture packs and music live inside that folder.",
        "It only goes online when you press a button (a search, an install, Check for updates), plus one small check at start so the Get more tab can tell you when it is offline."
      ] }
    ] },
    { id: "tabs", title: "The tabs", blocks: [
      { table: { head: ["Tab", "What it is for"], rows: [
        ["Play", "Your worlds: create, delete and start them. New world asks for a name, a game mode, a texture pack and the game's features. World settings changes the texture pack and the free features before the next start."],
        ["Mods", "Extra mods for games that need them. Group mods into your own categories and switch a whole category on with one button. Mods a game already contains are not listed."],
        ["Get more", "Search, install, update and remove mods, games and texture packs from ContentDB (content.luanti.org)."],
        ["Wiki", "Opens this wiki in your web browser. It works without internet."],
        ["Settings", "Where the Luanti folder is, your installed games (install or update {{site.project}} here), and the skin, cape and music folders."]
      ] } },
      { p: "The **Game** box at the top right picks the current game, like Luanti's own main menu. The worlds and mods shown belong to that game." }
    ] },
    { id: "contentdb", title: "Other Luanti content works too", blocks: [
      { p: "{{site.project}} is a normal Luanti game, so the launcher is not limited to it. The **Get more** tab searches ContentDB (content.luanti.org), the official Luanti content site, and installs what you pick." },
      { ul: [
        "**Mods** go into the Luanti folder and show up on the **Mods** tab, where you switch them on per world. A mod that needs other mods lists what is missing after the install, with a search button for each.",
        "**Games** (for example other Luanti games) install next to {{site.project}}. Pick one in the **Game** box and its worlds and mods are shown.",
        "**Texture packs** can be chosen for each world when you create it, and changed later in World settings.",
        "**Check for updates** looks at everything you installed from ContentDB and updates it when you press the button. Downloads are checked against the site's hash before anything is written.",
        "Content that is not a family friendly change is never listed. That filter is built in and always on."
      ] },
      { note: "ContentDB content is made by other people. Mods written for the Mineclonia game that {{site.project}} is built on work best; mods for other games may not." }
    ] },
    { id: "worlds", title: "Worlds and game modes", blocks: [
      { ul: [
        "**Survival:** survival only. A Survival world can never become Creative.",
        "**Creative:** players can switch between Creative and Survival inside the game (the HQ screen or `/gamemode`).",
        "**Hardcore:** survival with permanent death. A Hardcore world can never become Creative, and the launcher deletes it after you chose Delete world on the death screen.",
        "The mode is chosen when the world is created and shown next to its name in the Play tab."
      ] },
      { p: "**Features** are whole mods you can switch on or off for a world. **Free** ones can be changed later in World settings while the game is not running. **Locked** ones are fixed when the world is created." }
    ] },
    { id: "yours", title: "Skins, capes and music", blocks: [
      { ul: [
        "The Settings tab has a folder each for skins, capes and music. **Add files** or **Add folder** copies them in, and the launcher converts skins and capes for you.",
        "Pick your skin and cape in the game with `/skindependence`.",
        "**Import from Minecraft...** copies the music of a Minecraft you own, from this computer, into your Wave Matrix folder. Nothing is uploaded or shared, and it is only for your own use."
      ] }
    ] },
    { id: "engine", title: "Our changes to Luanti", blocks: [
      { p: "The Luanti that comes with {{site.project}} is stock Luanti plus a few small changes. They are kept as patch files in the repository (the `patches/luanti` folder), so anyone can read exactly what was changed." },
      { ul: [
        "**Recent chat in the bottom left corner** (`chat_bottom_left`, on by default, and `chat_width_percent`, 40 by default): the chat sits at the bottom left instead of across the top of the screen.",
        "**Freed object pictures** (`transient_png_textures`, on by default): pictures drawn onto objects, such as skins and monitor screens, are freed when they are replaced. Stock Luanti keeps every one until you leave the world.",
        "**Live camera screens** (`live_cameras`): Red Alert monitors show what a camera really sees, with real textures, creatures and daylight. The client tells the server that it can do this.",
        "**Shadow distance for objects** (`shadow_object_distance`, 40 blocks by default): mobs, items and other objects cast dynamic shadows only within that distance, which stops the frame rate dropping in busy places. Stock Luanti draws every one of them at any distance.",
        "**Skin and cape client mod:** the engine folder includes the small client part of Skindependence. A skin or cape you send is checked by the server (it must be a valid picture within the size limits), re-encoded by the server and shown to other players as temporary media, so another player's game never loads anything straight from your computer."
      ] }
    ] },
    { id: "update", title: "Updating", blocks: [
      { p: "To update {{site.project}} itself, put a newer release folder beside the launcher. The Settings tab then offers to install or update the game. A copy you changed yourself is never overwritten without asking." }
    ] }
  ]
});
WIKI.page({
  id: "reference", title: "Reference",
  intro: "Everything the game registers, straight from the game. Type in a box to filter a table.",
  sections: [
    { id: "commands", title: "All commands", blocks: [ { refcommands: true } ] },
    { id: "settings", title: "All settings", blocks: [ { p: "Settings that mods publish with their defaults. Per-player settings are changed in each mod's screen, world settings with the mod's command." }, { refsettings: true } ] },
    { id: "items", title: "All items and blocks", blocks: [ { p: "Items and blocks added by our mods. Items from Mineclonia itself are not listed." }, { refitems: true } ] }
  ]
});
WIKI.page({
  id: "start", title: "Getting started",
  intro: "From download to your first world. Everything runs from one folder, and the launcher keeps its settings next to itself.",
  sections: [
    { id: "install", title: "Install and start", blocks: [
      { ul: [
        "Download or build the release folder and start the launcher (`destination-launcher`).",
        "Open the **Settings** tab and install **{{site.project}}** under Games (the launcher may offer it on the Play tab first). It comes with the launcher in the `games` folder beside it, and the same place updates it when you put a newer release folder there.",
        "Go to the **Play** tab, press **New world**, and press **Play**."
      ] },
      { note: "The launcher only goes online when you press a button (a search, an install), plus one small check at start so the Get more tab can say when it is offline." }
    ] },
    { id: "world", title: "Your first world", blocks: [
      { ul: [
        "**New world** asks for a name, a game mode and a type: Default or Flat. The world starts in the game you picked in the box at the top right.",
        "The **features list** in the dialog switches whole mods on and off for that world. **Free** features can be changed later in the Play tab's World settings, while the game is not running. **Locked** features are chosen when the world is created and are fixed afterwards. Everything else is always on. The mod pages say which kind each one is.",
        "**Red Alert** is on by default and Locked: redstone wire signals then need a charged battery. Switch it off when you create the world if you want plain redstone.",
        "The **game mode** (Survival, Creative or Hardcore) is chosen when the world is created and is fixed: Survival and Hardcore worlds never become Creative, while a Creative world lets players switch to Survival in the game. The Play tab shows each world's mode next to its name."
      ] }
    ] },
    { id: "mode", title: "Game modes", blocks: [
      { ul: [
        "**Survival:** normal survival. Creative is never available in this world (HQ, `/gamemode` and old saved settings are all refused).",
        "**Creative:** every player can switch between Creative and Survival in the game, with the **Game mode** button in HQ or with `/gamemode`.",
        "**Hardcore:** Survival with permanent death. When you die you become a spectator for good: you fly through everything, nobody sees you, you take no damage and mobs ignore you, but you cannot touch or pick up anything. Playing alone, the death screen also offers **Delete world**: after a confirmation the launcher deletes the world as soon as Luanti has closed it (even if the launcher was closed meanwhile), and nobody can join it before that. With friends there is no delete button; the owner can delete the world in the launcher.",
        "Worlds from before the modes existed count as Creative if they were started with Creative, otherwise as Survival.",
        "**Creative** is Mineclonia's creative rules plus the privileges fly, fast, noclip, teleport, bring, give, maphack, settime, weather_manager and debug. **Survival** takes them away.",
        "Gameplay commands such as `/xp`, `/effect` and `/kill` need Creative mode. Maintenance commands (`/shutdown`, `/set`) still need the server privilege.",
        "The world owner can hand out or take back moderator rights with `/op <name>` and `/deop <name>`."
      ] }
    ] },
    { id: "launcher", title: "The launcher tabs", blocks: [
      { table: { head: ["Tab", "What it is for"], rows: [
        ["Play", "Your worlds: create, delete and start them."],
        ["Mods", "Extra mods for games that need them, switched per world. Mods a game already contains are not listed."],
        ["Get more", "Search, install and remove mods, games and texture packs from content.luanti.org (ContentDB)."],
        ["Wiki", "This wiki, in your web browser."],
        ["Settings", "The Luanti folder, your games (install or update {{site.project}} here) and your skins, capes and music."]
      ] } },
      { note: "More about the launcher, and how other Luanti content works with it, is on the Launcher page." }
    ] },
    { id: "yours", title: "Make it yours", blocks: [
      { ul: [
        "**Skins and capes**: add your own PNG files in the launcher's Settings tab, then pick them in game with `/skindependence`. See Skindependence.",
        "**Music**: put your own .ogg songs in the music folder, or use **Import from Minecraft...** to copy the music of a Minecraft you own. See Wave Matrix.",
        "**Screens**: every mod screen opens from one place, HQ (`/hq`), and the look of all of them is yours to change in `/uikit`."
      ] }
    ] },
    { id: "controls", title: "Controls", blocks: [
      { ul: [
        "Hold **Z** to zoom (Identifiable's panel reaches farther while zoomed).",
        "Right-click a pet with a stick for its pet window (Tameful).",
        "Luanti has gamepad support in game, but the menus and mod screens are not navigable by gamepad."
      ] }
    ] }
  ]
});
