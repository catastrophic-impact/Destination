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
