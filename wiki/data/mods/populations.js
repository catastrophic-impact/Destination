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
