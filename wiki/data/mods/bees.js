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
