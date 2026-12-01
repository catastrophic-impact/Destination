WIKI.mod({
  id: "luanti_fixes", name: "Luanti Fixes", group: "Utility", icon: "F", hue: 120,
  summary: "Fixes for upstream Mineclonia problems, the per-player Creative and Survival mode, and the world feature switches.",
  page: {
    requires: "Mineclonia",
    install: "Server (part of the game)",
    modid: "luanti_fixes",
    intro: "A small mod that fixes things in upstream Mineclonia and holds the rules every other mod relies on: the per-player game mode and the list of features a world can switch.",
    sections: [
      { id: "fixes", title: "Fixes", blocks: [
        { ul: [
          "**No item rain from flooding.** When water floods plants in a freshly generated cave, they no longer all drop as items (that used to cause a flood of items and a duplicate-id error).",
          "**New players start as the boy character** instead of a random skin.",
          "**Creative catalog fix.** An \"Invalid list element\" error in the creative catalog is fixed.",
          "**Mending is inert**, so Unbreaking is how gear lasts (see Legendary)."
        ] }
      ] },
      { id: "mode", title: "Creative and Survival", blocks: [
        { ul: [
          "Every player has their own mode, in any world. Creative is Mineclonia's creative rules plus the privileges fly, fast, noclip, teleport, bring, give, maphack, settime, weather_manager and debug. Survival removes them.",
          "`/grant` and `/revoke` cannot change those ten privileges, so the mode always tells the truth.",
          "Gameplay commands such as `/xp`, `/effect` and `/kill` need Creative mode instead of the server privilege. Maintenance commands still need the server privilege.",
          "In single player the launcher's Creative checkbox decides your mode every time you join. On a multiplayer server your stored mode is kept."
        ] }
      ] },
      { id: "features", title: "World features", blocks: [
        { p: "The mods you can switch on or off for a world are listed in the game's feature list, which the launcher reads when you create a world. **Free** features can be changed later while the world is not running. **Locked** features are chosen when the world is created. Each mod page says which kind it is." }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "op" },
        { gencmd: "deop" },
        { p: "Hand out or take back the moderator privileges: server, kick, ban, password and rollback. They need the privs privilege, which the world owner has." }
      ] }
    ]
  }
});
