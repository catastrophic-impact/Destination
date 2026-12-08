WIKI.mod({
  id: "immersive_survival", name: "Immersive Survival", group: "World", icon: "I", hue: 20,
  summary: "Darker caves, no bone meal growth, healing that depends on hunger, and a few new recipes.",
  page: {
    requires: "Mineclonia",
    install: "Server (works in single player too)",
    modid: "immersive_survival",
    intro: "A set of survival rules that make the world feel harsher and more hands-on. It is a world feature that is chosen when the world is created.",
    sections: [
      { id: "dark", title: "Darkness", blocks: [
        { ul: [
          "Caves and any place that no light reaches are extremely dark. Torches and other light sources are not dimmed.",
          "Moonlit open ground at night stays as easy to see as before.",
          "Weather, night vision and the darkness effect work as they always did."
        ] }
      ] },
      { id: "health", title: "Health and hunger", blocks: [
        { ul: [
          "You heal slowly (1 health every 4 seconds) at any hunger above zero. Each heal costs hunger as usual.",
          "At hunger zero you do not heal and you walk at half speed. You cannot sprint or swim fast.",
          "Starvation no longer damages you.",
          "Peaceful difficulty and creative mode are not changed."
        ] }
      ] },
      { id: "bonemeal", title: "Bone meal", blocks: [
        { ul: [
          "Bone meal no longer makes plants, crops or grass grow. It is still a white dye and still turns a sheep's wool white.",
          "Sand and bone meal together make **1 quartz**.",
          "Farmer villagers no longer use bone meal on crops."
        ] }
      ] },
      { id: "recipes", title: "Recipes and drops", blocks: [
        { ul: [
          "Any wool makes **3 string**. 3 string make 1 white wool.",
          "Rotten flesh makes 1 leather.",
          "Cobblestone, a stick and paper in a column (cobblestone on top) make **4 arrows**. The flint recipe still works.",
          "Adult chickens also drop a feather every 5 to 10 minutes, as often as they lay an egg."
        ] }
      ] }
    ]
  }
});
