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
