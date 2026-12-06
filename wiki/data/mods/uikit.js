WIKI.mod({
  id: "uikit", name: "UIKit", group: "Interface", icon: "U", hue: 270,
  summary: "The shared dark look and building blocks of every screen in the game.",
  page: {
    requires: "Mineclonia",
    install: "Server (part of the game)",
    modid: "uikit",
    intro: "UIKit gives every screen in the game the same dark look, and gives mod makers one set of building blocks for new screens. Players can change the look in one place.",
    sections: [
      { id: "look", title: "The look", blocks: [
        { ul: [
          "Gray beveled buttons, black fields, outlined panels and a centered title, in one dark theme.",
          "On and Off settings are buttons that read \"Label: On\" and turn gold when on.",
          "Other mods' own screens, and Mineclonia's inventory, can be given the same dark background and buttons with the **Other mods' screens** option."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "uikit" },
        { p: "Per player: the background, the panels, the text color and the text size. Everything is saved on the player." },
        { shots: [ { img: "img/shots/uikit/settings.jpg", cap: "The UI settings, with a live preview of buttons, field and text" } ] }
      ] },
      { id: "makers", title: "For mod makers", blocks: [
        { ul: [
          "`uikit.screen{name, title, width, command, description, can, denied, on_change, rows}` builds a settings screen and registers its chat command. Rows can be toggles, choices, fields, text and gaps.",
          "Lower-level helpers place every part by columns so screens line up the same way everywhere.",
          "The text typeface is the engine's own and cannot be changed by a mod."
        ] }
      ] }
    ]
  }
});
