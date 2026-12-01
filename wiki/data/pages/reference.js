WIKI.page({
  id: "reference", title: "Reference",
  intro: "Everything the game registers, straight from the game. Type in a box to filter a table.",
  sections: [
    { id: "commands", title: "All commands", blocks: [ { refcommands: true } ] },
    { id: "settings", title: "All settings", blocks: [ { p: "Settings that mods publish with their defaults. Per-player settings are changed in each mod's screen, world settings with the mod's command." }, { refsettings: true } ] },
    { id: "items", title: "All items and blocks", blocks: [ { p: "Items and blocks added by our mods. Items from Mineclonia itself are not listed." }, { refitems: true } ] }
  ]
});
