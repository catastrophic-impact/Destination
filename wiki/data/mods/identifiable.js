WIKI.mod({
  id: "identifiable", name: "Identifiable", group: "Interface", icon: "I", hue: 170,
  summary: "A small panel names the block, creature, player or item you look at.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "identifiable",
    intro: "A small panel names the block, creature, player or item you look at, with health, harvest info, crop growth, light level and more. The panel is drawn by the server, so it needs no client mod.",
    sections: [
      { id: "panel", title: "The panel", blocks: [
        { ul: [
          "Name, picture and id of what you are looking at (through water too).",
          "**Creatures**: health and armor. **Players**: name, optionally health.",
          "**Blocks**: harvest line (which tool and level), crop growth, villager job and tier, the mob inside a spawner, light level (several modes) and whether mobs could spawn there.",
          "**Breaking bar**: a bar at the bottom of the panel shows how far the block you are digging has come (survival).",
          "Long lines wrap to half the window width, up to 8 lines.",
          "Five backgrounds (Dark, Button, Advancement, Tooltip, None), nine text colors and four text sizes."
        ] },
        { shots: [ { img: "img/shots/identifiable/config.jpg", cap: "The settings screen, with a live preview of the panel" } ] }
      ] },
      { id: "zoom", title: "Zoom and position", blocks: [
        { ul: [
          "Hold the zoom key (**Z**) to zoom. The panel reaches farther while zoomed.",
          "Place the panel anywhere: **Position** mode in the settings, then click where it should go, or align left, center or right."
        ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "idconfig" },
        { p: "Open your settings with a live preview (everyone)." },
        { gencmd: "idhide" },
        { p: "Hide or show the panel." },
        { gencmd: "idblacklist" },
        { p: "Hide (or show again) the thing you are looking at." },
        { gencmd: "idtags" }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Per player, in the settings screen, and saved on the player. **Reset** restores the defaults but keeps your hidden list." },
        { gensettings: "identifiable", desc: {
          enabled: "The panel is shown.",
          show_id: "Show the technical id of the thing.",
          show_mod_name: "Show the name of the mod it comes from.",
          show_icon: "Show a picture.",
          show_health: "Show creature health.",
          show_armor: "Show creature armor.",
          show_player_health: "Also show other players' health.",
          show_block_details: "Show details of blocks (crops, light, and so on).",
          show_harvest: "Show which tool and level harvests a block.",
          show_villager: "Show a villager's job and tier.",
          show_items: "Show dropped items and their count.",
          show_spawner: "Show the mob inside a spawner.",
          show_breaking: "Show the breaking bar.",
          show_spawnable: "Show whether mobs can spawn on the block.",
          light_mode: "Light level display: off, light, sky, both or combined.",
          range: "How far the panel reaches: 5, 10, 16 or 32 blocks.",
          text_align: "Alignment of the text inside the panel.",
          text_size: "small, normal, large or huge.",
          hud_color: "Text color (nine colors).",
          background_style: "dark, button, advancement, tooltip or none.",
          align: "Where the panel sits: manual, left, center or right.",
          hud_x: "Horizontal position when placed manually (0 to 1).",
          hud_y: "Vertical position when placed manually (0 to 1)."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "With HQ installed there is one Identifiable button, which opens the settings. In the settings, **Panel hidden for now** (same as `/idhide`) and **Hide / show the last thing I looked at** (same as `/idblacklist`) are buttons in the list.",
          "Text width is estimated, so very long names may wrap slightly early or late."
        ] }
      ] }
    ]
  }
});
