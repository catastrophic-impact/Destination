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
