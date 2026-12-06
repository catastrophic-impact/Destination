WIKI.mod({
  id: "conflictresolution", name: "Conflict Resolution", group: "Utility", icon: "R", hue: 330,
  summary: "Turn player-versus-player damage on or off and protect tamed animals.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "conflictresolution",
    intro: "Keep the peace on a shared world: turn player-versus-player damage on or off, and protect tamed animals from other players.",
    sections: [
      { id: "rules", title: "The rules", blocks: [
        { table: { head: ["Rule", "What it does"], rows: [
          ["PvP", "When off, players can't hurt each other. Off by default."],
          ["Protect pets", "Other players can't hurt your tamed animals. On by default."],
          ["Protect own pets", "You can't hurt your own tamed animals either. On by default."]
        ] } },
        { shots: [ { img: "img/shots/conflictresolution/screen.jpg", cap: "The Conflict Resolution screen" } ] }
      ] },
      { id: "attacks", title: "What counts as a player's attack", blocks: [
        { ul: [
          "Punches and weapons, arrows, tridents, snowballs and thrown potions of the player.",
          "Hits by the player's tamed animals and Red Alert sentry bots (counted as their owner).",
          "TNT the player lit with flint and steel, a fire charge or a flaming arrow.",
          "Chain-reaction TNT, and TNT set off by redstone or fire, is not attributed to anyone.",
          "Harm with no player behind it (lava, fire, wild mobs) is never blocked."
        ] }
      ] },
      { id: "blocked", title: "What a blocked attack does", blocks: [
        { ul: [
          "Nothing happens to the target: no damage, knockback or fire, and the animal doesn't turn on you or run away.",
          "Arrows and tridents fly through a protected target.",
          "Harmful potion effects (poison, withering, slowness and so on) and instant harming don't take hold, from splash potions, lingering clouds or tipped arrows.",
          "Tamed animals and sentry bots don't go after a target they may not hurt.",
          "A blocked attacker sees a short message in the action bar.",
          "Exception: a protected target caught in a TNT blast takes no damage but is still pushed."
        ] },
        { p: "Changes to the rules are announced in chat." }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "pvp" },
        { cmds: [
          ["/pvp", "Show the current settings (everyone)."],
          ["/pvp on | off", "Turn PvP on or off (world owner or server privilege)."],
          ["/pvp pets on | off", "Protect other players' pets on or off (same)."],
          ["/pvp ownpets on | off", "Protect your own pets from you on or off (same)."]
        ] },
        { gencmd: "cr" },
        { p: "Opens the settings screen. Everyone can look; only the owner or a player with the server privilege can change them." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Saved in the mod's storage in the world." },
        { gensettings: "conflictresolution", desc: {
          pvp: "Players can hurt each other.",
          protect_pets: "Other players' pets are protected.",
          protect_own: "Owners can't hurt their own pets."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "Works with Tameful pets and any tamed animal that has an owner.",
          "With HQ installed, a Conflict Resolution button in the HQ list runs `/cr`."
        ] }
      ] }
    ]
  }
});
