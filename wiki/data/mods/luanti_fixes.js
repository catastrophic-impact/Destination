WIKI.mod({
  id: "luanti_fixes", name: "Luanti Fixes", group: "Utility", icon: "F", hue: 120,
  summary: "Fixes for upstream Mineclonia problems, the Creative, Survival and Hardcore world modes, and the world feature switches.",
  page: {
    requires: "Mineclonia",
    install: "Server (part of the game)",
    modid: "luanti_fixes",
    intro: "A small mod that fixes things in upstream Mineclonia and holds the rules every other mod relies on: the world's game mode and the list of features a world can switch.",
    sections: [
      { id: "fixes", title: "Fixes", blocks: [
        { ul: [
          "**No item rain from flooding.** When water floods plants in a freshly generated cave, they no longer all drop as items (that used to cause a flood of items and a duplicate-id error).",
          "**New players start as the boy character** instead of a random skin.",
          "**Creative inventory swap.** Dropping a catalog item onto a filled slot now swaps: the old item waits in the catalog until you place it. Anything else dropped on the catalog is destroyed, and the catalog never changes.",
          "**Damage reaches players.** Effects that react to being hurt (Legendary \"when hurt\" gear, pets defending their owner) now also work when the victim or owner is a player.",
          "**Zoom key works again** after sprinting or a speed effect (upstream left the game in control of the field of view).",
          "**Mending is inert**, so Unbreaking is how gear lasts (see Legendary)."
        ] }
      ] },
      { id: "recipes", title: "Recipe book", blocks: [
        { p: "The recipe book lists every recipe from the start, nothing has to be unlocked. The button in its lower left corner switches between **All recipes** and **Can craft**, which lists only what you can craft right now from the items in your inventory." },
        { p: "When you look at an item, **Used in** shows what it is an ingredient of and **Recipes** switches back (not while **Can craft** is on). The tabs along the bottom narrow the list to the categories of the Creative inventory, from Building Blocks to Miscellaneous; the compass shows everything. Redstone Grinder recipes are listed too." }
      ] },
      { id: "mode", title: "Game modes", blocks: [
        { ul: [
          "A world's mode (Creative, Survival or Hardcore) is chosen when it is created and is fixed (`game_mode` in the world's world.mt). A Survival or Hardcore world can never become Creative: HQ, `/gamemode` and old saved player data are refused. A Creative world is different: every player can still switch between Creative and Survival inside the game (HQ screen or `/gamemode`). A world without the setting counts as Creative if its creative_mode setting is on, otherwise as Survival.",
          "In a Creative world every player has their own mode and can switch. Creative is Mineclonia's creative rules plus the privileges fly, fast, noclip, teleport, bring, give, maphack, settime, weather_manager and debug. Survival removes them.",
          "`/grant` and `/revoke` cannot change those ten privileges, so the mode always tells the truth.",
          "Gameplay commands such as `/xp`, `/effect` and `/kill` need Creative mode instead of the server privilege. Maintenance commands still need the server privilege.",
          "In a Creative world in single player the world decides your mode every time you join. On a multiplayer server your stored mode is kept."
        ] }
      ] },
      { id: "hardcore", title: "Hardcore", blocks: [
        { ul: [
          "Hardcore is Survival with permanent death. The death is saved at once in `hardcore_dead.json` in the world folder. The death screen has one way on: **Become a spectator**. You come back where you died. A spectator flies and passes through blocks, is invisible, takes no damage, cannot dig, place, hit, use, pick up items or gain experience, and mobs never target them. It lasts across restarts.",
          "Single player only: the death screen also has **Delete world**, which asks to confirm. Confirming writes a marker file (`hardcore_delete`), closes the game and refuses any join. The launcher then deletes the world once Luanti has closed it, and checks at every start, so closing the launcher in between does not matter. The marker only counts in a Hardcore world."
        ] }
      ] },
      { id: "features", title: "World features", blocks: [
        { p: "The mods you can switch on or off for a world are listed in the game's feature list, which the launcher reads when you create a world. **Free** features can be changed later while the world is not running. **Locked** features are chosen when the world is created. Each mod page says which kind it is." }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "op" },
        { gencmd: "deop" },
        { p: "Hand out or take back the moderator privileges: server, kick, ban, password and rollback. They need the privs privilege, which the world owner has." },
        { gencmd: "fovstate" },
        { p: "For troubleshooting: it says why the zoom key (Z) works or not." }
      ] }
    ]
  }
});
