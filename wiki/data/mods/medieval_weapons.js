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
          "**Mace** throws the target back hard and pushes everything within **{{gen.medieval.mace.radius}} blocks** of it away.",
          "**Battle Axe** counts as an axe, so it cuts wood.",
          "**Spear, Pike, Halberd and Great Sword** reach farther than a sword. The **Dagger** reaches less, and is the fastest weapon.",
          "Both area abilities spare you and your pets, and any tamed animal."
        ] }
      ] },
      { id: "using", title: "Using them", blocks: [
        { ul: [
          "They are swords for every rule that matters: they can be enchanted, repaired and used as the melee weapon of a **legendary** (see Legendary).",
          "There are no critical hit rules and no armor bonuses on them.",
          "Dungeons are the only source. Weapons from the dungeon's own material come from the boss chest; weaker ones can drop from monsters. See Dungeoneer."
        ] }
      ] },
      { id: "credits", title: "Credits", blocks: [
        { p: "The idea and the textures come from Medival Combat by jawmer (code MIT, textures CC BY 4.0). The textures are recoloured for each material, and the game code is our own." }
      ] }
    ]
  }
});
