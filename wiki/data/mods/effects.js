WIKI.mod({
  id: "effects", name: "Effects", group: "World", icon: "E", hue: 310,
  summary: "Small visual and sound effects, each with its own switch, such as water splashes.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "effects",
    intro: "Small visual and sound effects. Each effect has its own switch, and every one is off until you turn it on. The switches are per world, and the screen is for the world owner or players with the server privilege.",
    sections: [
      { id: "list", title: "The effects", blocks: [
        { gentable: { path: "gen.effects.list", cols: [["label", "Effect"], ["tooltip", "What it does"]] } },
        { p: "The list comes from the game. A new effect adds its own switch to the screen." },
        { shots: [ { img: "img/shots/effects/screen.jpg", cap: "The Effects switches" } ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "effects" },
        { p: "Opens the switches. With HQ installed there is an Effects button in the HQ list." }
      ] }
    ]
  }
});
