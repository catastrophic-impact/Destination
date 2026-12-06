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
