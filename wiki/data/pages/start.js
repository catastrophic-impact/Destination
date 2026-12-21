WIKI.page({
  id: "start", title: "Getting started",
  intro: "From download to your first world. Everything runs from one folder, and the launcher keeps its settings next to itself.",
  sections: [
    { id: "install", title: "Install and start", blocks: [
      { ul: [
        "Download or build the release folder and start the launcher (`destination-launcher`).",
        "Open the **Settings** tab and install **{{site.project}}** under Games (the launcher may offer it on the Play tab first). It comes with the launcher in the `games` folder beside it, and the same place updates it when you put a newer release folder there.",
        "Go to the **Play** tab, press **New world**, and press **Play**."
      ] },
      { note: "The launcher only goes online when you press a button (a search, an install), plus one small check at start so the Get more tab can say when it is offline." }
    ] },
    { id: "world", title: "Your first world", blocks: [
      { ul: [
        "**New world** asks for a name, a game mode and a type: Default or Flat. The world starts in the game you picked in the box at the top right.",
        "The **features list** in the dialog switches whole mods on and off for that world. **Free** features can be changed later in the Play tab's World settings, while the game is not running. **Locked** features are chosen when the world is created and are fixed afterwards. Everything else is always on. The mod pages say which kind each one is.",
        "**Red Alert** is on by default and Locked: redstone wire signals then need a charged battery. Switch it off when you create the world if you want plain redstone.",
        "The **game mode** (Survival, Creative or Hardcore) is chosen when the world is created and is fixed: Survival and Hardcore worlds never become Creative, while a Creative world lets players switch to Survival in the game. The Play tab shows each world's mode next to its name."
      ] }
    ] },
    { id: "mode", title: "Game modes", blocks: [
      { ul: [
        "**Survival:** normal survival. Creative is never available in this world (HQ, `/gamemode` and old saved settings are all refused).",
        "**Creative:** every player can switch between Creative and Survival in the game, with the **Game mode** button in HQ or with `/gamemode`.",
        "**Hardcore:** Survival with permanent death. When you die you become a spectator for good: you fly through everything, nobody sees you, you take no damage and mobs ignore you, but you cannot touch or pick up anything. Playing alone, the death screen also offers **Delete world**: after a confirmation the launcher deletes the world as soon as Luanti has closed it (even if the launcher was closed meanwhile), and nobody can join it before that. With friends there is no delete button; the owner can delete the world in the launcher.",
        "Worlds from before the modes existed count as Creative if they were started with Creative, otherwise as Survival.",
        "**Creative** is Mineclonia's creative rules plus the privileges fly, fast, noclip, teleport, bring, give, maphack, settime, weather_manager and debug. **Survival** takes them away.",
        "Gameplay commands such as `/xp`, `/effect` and `/kill` need Creative mode. Maintenance commands (`/shutdown`, `/set`) still need the server privilege.",
        "The world owner can hand out or take back moderator rights with `/op <name>` and `/deop <name>`."
      ] }
    ] },
    { id: "launcher", title: "The launcher tabs", blocks: [
      { table: { head: ["Tab", "What it is for"], rows: [
        ["Play", "Your worlds: create, delete and start them."],
        ["Mods", "Extra mods for games that need them, switched per world. Mods a game already contains are not listed."],
        ["Get more", "Search, install and remove mods, games and texture packs from content.luanti.org (ContentDB)."],
        ["Wiki", "This wiki, in your web browser."],
        ["Settings", "The Luanti folder, your games (install or update {{site.project}} here) and your skins, capes and music."]
      ] } },
      { note: "More about the launcher, and how other Luanti content works with it, is on the Launcher page." }
    ] },
    { id: "yours", title: "Make it yours", blocks: [
      { ul: [
        "**Skins and capes**: add your own PNG files in the launcher's Settings tab, then pick them in game with `/skindependence`. See Skindependence.",
        "**Music**: put your own .ogg songs in the music folder, or use **Import from Minecraft...** to copy the music of a Minecraft you own. See Wave Matrix.",
        "**Screens**: every mod screen opens from one place, HQ (`/hq`), and the look of all of them is yours to change in `/uikit`."
      ] }
    ] },
    { id: "controls", title: "Controls", blocks: [
      { ul: [
        "Hold **Z** to zoom (Identifiable's panel reaches farther while zoomed).",
        "Right-click a pet with a stick for its pet window (Tameful).",
        "Luanti has gamepad support in game, but the menus and mod screens are not navigable by gamepad."
      ] }
    ] }
  ]
});
