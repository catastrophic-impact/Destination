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
