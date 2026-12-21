WIKI.mod({
  id: "skindependence", name: "Skindependence", group: "Interface", icon: "S", hue: 100,
  summary: "Wear any skin and cape from files on your computer, with no account and no uploading.",
  page: {
    requires: "Mineclonia, the launcher and engine (the client part is included)",
    install: "Server and every player's Luanti (the launcher sets it up)",
    modid: "skindependence",
    intro: "Wear any skin and cape from the files on your computer, with no account and no uploading to websites. Everybody playing with you sees your skin and cape.",
    sections: [
      { id: "screen", title: "The screen", blocks: [
        { ul: [
          "Type `/skindependence` (or `/sk`). The HQ list has a **Skins** button too.",
          "Left: you in 3D, wearing skin and cape together: what you have picked in the list, plus what you already wear from the other tab. Drag to turn, or press **Turn Around**. Without a skin of your own the preview shows the default character.",
          "Right: the Skins and Capes tabs, a search box (Find, X to clear), the list and the buttons. The picture changes as soon as you click something; nothing is worn until you press **Apply** (or double-click). A * marks what you wear.",
          "Your choice is remembered and sent again every time you join a world."
        ] },
        { shots: [
          { img: "img/shots/skindependence/skins.jpg", cap: "The Skins tab" },
          { img: "img/shots/skindependence/capes.jpg", cap: "The Capes tab" }
        ] }
      ] },
      { id: "skins", title: "Skins and capes", blocks: [
        { h: "Skins" },
        { ul: [
          "**Arms**: Wide or Slim. It is guessed for each skin and you can switch it.",
          "**Game Skin** goes back to the game's own skin, the one made with Mineclonia's skin creator.",
          "**Edit Game Skin** opens that creator. Opening it (also with `/skin`) switches you to the game skin so your changes show."
        ] },
        { h: "Capes" },
        { ul: [
          "Your own capes: 64x32 .png files. No capes come with the game.",
          "**No Cape** takes it off. Skin and cape are chosen separately."
        ] }
      ] },
      { id: "adding", title: "Adding skins and capes", blocks: [
        { ul: [
          "In the launcher's **Settings** tab: the Skins and Capes folders. Press Add files or Add folder (the launcher converts them for you), or open the folder and drop them there (they are read when a world starts).",
          "64x64 and old 64x32 skins work; bigger square skins (128x128 and up) are reduced to 64x64. Capes are 64x32 (bigger ones are reduced).",
          "Skins show their outer layers (jacket, sleeves, pants, hat) and a separate left arm and leg. An old 64x32 skin gets its left arm and leg from the right ones, mirrored.",
          "Images that don't fit are listed with the reason when you add them."
        ] }
      ] },
      { id: "sharing", title: "Sharing", blocks: [
        { ul: [
          "Players who have the engine that comes with the game see each other's skins and capes. Players without it see the game's own skin.",
          "Nothing piles up on anybody's computer: the skins are sent as temporary data (the server forgets them after delivery, other players' computers do not save them on disk) and are sent again only when you join again. Players who join later get the skins of the players already there."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "skindependence" },
        { p: "Opens the skin screen (also `/sk`). `/skin` is Mineclonia's own skin creator, the game skin." }
      ] },
      { id: "limits", title: "Limits", blocks: [
        { ul: [
          "The cape hangs from the player and turns with them; it does not lean when sneaking.",
          "One new image per player every 1.5 seconds.",
          "A dedicated server needs `enable_mod_channels = true` in its `minetest.conf`."
        ] }
      ] }
    ]
  }
});
