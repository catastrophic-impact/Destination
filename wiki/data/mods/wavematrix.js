WIKI.mod({
  id: "wavematrix", name: "Wave Matrix", group: "Interface", icon: "W", hue: 290,
  summary: "Your own music player: bundled tracks, your own songs, favorites and the music discs.",
  page: {
    requires: "Mineclonia, uikit (included); optional wm_music for your own songs",
    install: "Server (works in single player too)",
    modid: "wavematrix",
    intro: "Your own music player: {{gen.wavematrix.bundled}} bundled tracks, your own .ogg songs, favorites and the Mineclonia music discs, all playing for you alone.",
    sections: [
      { id: "playing", title: "Playing", blocks: [
        { ul: [
          "Music plays for each player on their own, with their own settings. Nothing is downloaded when you join: a song is sent to you the first time you play it.",
          "**Mode**: Shuffle, In order or Loop.",
          "**Immersion**: Natural (a random pause of about 1 to 4 minutes between songs) or Continuous (song after song).",
          "**Plays**: All songs or only your Favorites.",
          "**Volume**. Changing it restarts the current song at the same spot.",
          "**Show song name**: the song's name appears on screen while it plays.",
          "A song starts about 5 seconds after you join, unless you pressed Stop."
        ] }
      ] },
      { id: "window", title: "The window", blocks: [
        { ul: [
          "A list of songs in groups, a Now playing area with a progress bar, Play, Stop and Next, and a star to mark favorites.",
          "Click a group's title to put the whole group in or out of Shuffle and In order. Click a song to select it; the note button plays it.",
          "The window updates while a song plays."
        ] },
        { shots: [ { img: "img/shots/wavematrix/window.jpg", cap: "The Wave Matrix window" } ] }
      ] },
      { id: "songs", title: "Songs", blocks: [
        { ul: [
          "**Bundled**: {{gen.wavematrix.bundled}} tracks, shown as Track 1 to Track {{gen.wavematrix.bundled}}.",
          "**Your own**: put .ogg files in the music folder. Every subfolder becomes a group.",
          "**Music discs**: the {{gen.wavematrix.discs}} Mineclonia discs are a group of their own, left out by default.",
          "Only .ogg songs are supported."
        ] },
        { h: "The music folder" },
        { ul: [
          "Your own songs live in a shared music folder (the wm_music mod, turned on for each world that uses Wave Matrix). On a server it is the server's folder, so only people with access to it can add songs.",
          "The launcher's **Settings** tab manages the music folder. Its **Import from Minecraft...** button copies the music from a Minecraft you own on this computer (found automatically, or pick its folder) into the music folder, one group per area: Overworld, Nether, End, Menu and Discs. Nothing is uploaded, and nothing from Minecraft is included with the game."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "wm" },
        { p: "Opens the Wave Matrix window (everyone)." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Per player, in the window, and saved on the player." },
        { gensettings: "wavematrix", fmt: { volume: "pct" }, desc: {
          mode: "shuffle, in_order or loop.",
          continuous: "Off = Natural (pauses between songs); on = Continuous.",
          favorites_only: "Off = all songs; on = only your favorites.",
          show_name: "Show the song name while it plays.",
          volume: "Playback volume."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "With HQ installed, a Wave Matrix button in the HQ list runs `/wm`.",
          "The bundled tracks are all rights reserved and for use with this mod only."
        ] }
      ] }
    ]
  }
});
