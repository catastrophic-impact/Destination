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
          "**Land animals** (cows, sheep, pigs, chickens and so on) share one limit. It is a little above Mineclonia's stock value of 10.",
          "**Rare animals** (wild bees) have a limit of their own, so a rare animal still gets a slot. About 3 can exist near players at once.",
          "A limit scales with the number of loaded chunks, and never goes below its minimum."
        ] }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "These are server settings in `minetest.conf`, written with the prefix `spawnmanager_`, for example `spawnmanager_creature_cap`." },
        { gensettings: "spawnmanager", desc: {
          creature_cap: "Land animal limit per chunk-area (Mineclonia's own is 10).",
          creature_min: "The least land animals allowed near players.",
          rare_cap: "Rare animal limit per chunk-area.",
          rare_min: "The least rare animals allowed near players (about 3 at once)."
        } }
      ] },
      { id: "makers", title: "For mod makers", blocks: [
        { p: "`spawnmanager.register_rare_category(name, cap, min)` adds a category. The mob and its spawner must both use that category name." }
      ] }
    ]
  }
});
