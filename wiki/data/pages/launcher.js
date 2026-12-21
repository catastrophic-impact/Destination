WIKI.page({
  id: "launcher", title: "The launcher",
  intro: "The launcher installs and starts {{site.project}} and keeps your worlds, skins and music. It is one small program, portable, and everything it saves stays in the folder next to it.",
  sections: [
    { id: "what", title: "What it is", blocks: [
      { ul: [
        "One file, `destination-launcher`, with nothing else to install. It does not use your graphics card, so it starts fast and works on any system.",
        "It is portable: its settings live in a `launcher-data` folder next to it and are never written to your home folder. Move or delete the folder and everything goes with it.",
        "It runs the Luanti engine that comes in the `luanti` folder beside it. Worlds, games, mods, texture packs and music live inside that folder.",
        "It only goes online when you press a button (a search, an install, Check for updates), plus one small check at start so the Get more tab can tell you when it is offline."
      ] }
    ] },
    { id: "tabs", title: "The tabs", blocks: [
      { table: { head: ["Tab", "What it is for"], rows: [
        ["Play", "Your worlds: create, delete and start them. New world asks for a name, a game mode, a texture pack and the game's features. World settings changes the texture pack and the free features before the next start."],
        ["Mods", "Extra mods for games that need them. Group mods into your own categories and switch a whole category on with one button. Mods a game already contains are not listed."],
        ["Get more", "Search, install, update and remove mods, games and texture packs from ContentDB (content.luanti.org)."],
        ["Wiki", "Opens this wiki in your web browser. It works without internet."],
        ["Settings", "Where the Luanti folder is, your installed games (install or update {{site.project}} here), and the skin, cape and music folders."]
      ] } },
      { p: "The **Game** box at the top right picks the current game, like Luanti's own main menu. The worlds and mods shown belong to that game." }
    ] },
    { id: "contentdb", title: "Other Luanti content works too", blocks: [
      { p: "{{site.project}} is a normal Luanti game, so the launcher is not limited to it. The **Get more** tab searches ContentDB (content.luanti.org), the official Luanti content site, and installs what you pick." },
      { ul: [
        "**Mods** go into the Luanti folder and show up on the **Mods** tab, where you switch them on per world. A mod that needs other mods lists what is missing after the install, with a search button for each.",
        "**Games** (for example other Luanti games) install next to {{site.project}}. Pick one in the **Game** box and its worlds and mods are shown.",
        "**Texture packs** can be chosen for each world when you create it, and changed later in World settings.",
        "**Check for updates** looks at everything you installed from ContentDB and updates it when you press the button. Downloads are checked against the site's hash before anything is written.",
        "Content that is not a family friendly change is never listed. That filter is built in and always on."
      ] },
      { note: "ContentDB content is made by other people. Mods written for the Mineclonia game that {{site.project}} is built on work best; mods for other games may not." }
    ] },
    { id: "worlds", title: "Worlds and game modes", blocks: [
      { ul: [
        "**Survival:** survival only. A Survival world can never become Creative.",
        "**Creative:** players can switch between Creative and Survival inside the game (the HQ screen or `/gamemode`).",
        "**Hardcore:** survival with permanent death. A Hardcore world can never become Creative, and the launcher deletes it after you chose Delete world on the death screen.",
        "The mode is chosen when the world is created and shown next to its name in the Play tab."
      ] },
      { p: "**Features** are whole mods you can switch on or off for a world. **Free** ones can be changed later in World settings while the game is not running. **Locked** ones are fixed when the world is created." }
    ] },
    { id: "yours", title: "Skins, capes and music", blocks: [
      { ul: [
        "The Settings tab has a folder each for skins, capes and music. **Add files** or **Add folder** copies them in, and the launcher converts skins and capes for you.",
        "Pick your skin and cape in the game with `/skindependence`.",
        "**Import from Minecraft...** copies the music of a Minecraft you own, from this computer, into your Wave Matrix folder. Nothing is uploaded or shared, and it is only for your own use."
      ] }
    ] },
    { id: "engine", title: "Our changes to Luanti", blocks: [
      { p: "The Luanti that comes with {{site.project}} is stock Luanti plus a few small changes. They are kept as patch files in the repository (the `patches/luanti` folder), so anyone can read exactly what was changed." },
      { ul: [
        "**Recent chat in the bottom left corner** (`chat_bottom_left`, on by default, and `chat_width_percent`, 40 by default): the chat sits at the bottom left instead of across the top of the screen.",
        "**Freed object pictures** (`transient_png_textures`, on by default): pictures drawn onto objects, such as skins and monitor screens, are freed when they are replaced. Stock Luanti keeps every one until you leave the world.",
        "**Live camera screens** (`live_cameras`): Red Alert monitors show what a camera really sees, with real textures, creatures and daylight. The client tells the server that it can do this.",
        "**Shadow distance for objects** (`shadow_object_distance`, 40 blocks by default): mobs, items and other objects cast dynamic shadows only within that distance, which stops the frame rate dropping in busy places. Stock Luanti draws every one of them at any distance.",
        "**Skin and cape client mod:** the engine folder includes the small client part of Skindependence. A skin or cape you send is checked by the server (it must be a valid picture within the size limits), re-encoded by the server and shown to other players as temporary media, so another player's game never loads anything straight from your computer."
      ] }
    ] },
    { id: "update", title: "Updating", blocks: [
      { p: "To update {{site.project}} itself, put a newer release folder beside the launcher. The Settings tab then offers to install or update the game. A copy you changed yourself is never overwritten without asking." }
    ] }
  ]
});
