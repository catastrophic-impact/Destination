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
