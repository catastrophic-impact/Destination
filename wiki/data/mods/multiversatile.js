WIKI.mod({
  id: "multiversatile", name: "Multiversatile", group: "World", icon: "V", hue: 230,
  summary: "Extra dimensions as bands of heights: building limits, area slots and per-player sky.",
  page: {
    requires: "Mineclonia",
    install: "Server (works in single player too)",
    modid: "multiversatile",
    intro: "Mineclonia stacks the Overworld, Nether and End as bands of heights in one map. Multiversatile adds more bands the same way. Dungeoneer's dungeon dimension is one. It is a maker's toolkit more than something you notice, but it enforces the building limits you meet in every dimension.",
    sections: [
      { id: "dimensions", title: "Dimensions", blocks: [
        { p: "Every dimension is a band of heights in the one map. The three Mineclonia dimensions are registered here too, so everything treats them the same." },
        { gentable: { path: "gen.multiversatile.dimensions", cols: [["name", "Dimension"], ["build_height", "Building height (blocks)"], ["slots", "Area slots"]] } },
        { p: "Area slots are separate areas inside a dimension that can be handed out and cleaned: Dungeoneer uses 10 of them for its dungeons." }
      ] },
      { id: "limits", title: "Height limits", blocks: [
        { ul: [
          "You can't place blocks above a dimension's building limit. The item stays in your hand and the action bar says \"Height limit for building is N blocks\".",
          "Digging and flying above the limit are not stopped.",
          "More than **{{gen.multiversatile.margin}}** blocks beyond a limit is lethal, even in creative mode. With damage switched off nobody can die, so the player is put back at the last position inside the limits."
        ] }
      ] },
      { id: "look", title: "Sky and light", blocks: [
        { p: "A dimension can carry its own sky, sun, moon, stars, clouds and light. They are applied when you change dimension, after you join and after you respawn, and your normal sky comes back when you leave." }
      ] },
      { id: "travel", title: "Travel", blocks: [
        { p: "Mods move players between dimensions through one helper that remembers where each player came from. Logging in inside a dimension that no longer exists puts you outside, at the place you came from." }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "Mineclonia fills the empty space between bands with void. Each new band has to generate or clear its own terrain.",
          "Only block placement by players is checked for the height limit. Buckets, pistons and TNT are not."
        ] }
      ] }
    ]
  }
});
