WIKI.mod({
  id: "immersive_survival", name: "Immersive Survival", group: "World", icon: "I", hue: 20,
  summary: "Very dark nights and caves, held torches that light your way, no bone meal growth, healing that depends on hunger, and a few new recipes.",
  page: {
    requires: "Mineclonia",
    install: "Server (works in single player too)",
    modid: "immersive_survival",
    intro: "A set of survival rules that make the world feel harsher and more hands-on. It is a world feature that is chosen when the world is created.",
    sections: [
      { id: "dark", title: "Darkness", blocks: [
        { ul: [
          "Nights outdoors are nearly black, in rain too. Caves are almost completely dark, and daylight reaches only a short way into them.",
          "Placed torches and lamps are as bright as before. Only the faint outer edge of their light is darker.",
          "Lightning, night vision, the darkness effect, the Nether and the End keep their own light."
        ] }
      ] },
      { id: "held", title: "Held light", blocks: [
        { ul: [
          "Anything that gives light as a block lights your way while you hold it: torches, lanterns, glowstone, jack o'lanterns and so on. A bucket of lava does too.",
          "It works in your main hand and your off-hand.",
          "Torches and campfires go out under water. Other light sources keep shining there."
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
