WIKI.mod({
  id: "peaceandquiet", name: "Peace and Quiet", group: "Utility", icon: "Q", hue: 210,
  summary: "Hides the advancement popups so nothing jumps onto your screen.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "peaceandquiet",
    intro: "Hides the advancement popups so nothing jumps onto your screen. It is a per-player switch and the popups are hidden by default.",
    sections: [
      { id: "features", title: "What it does", blocks: [
        { ul: [
          "The popup and its sound are hidden for every kind: **Advancement Made**, **Goal Reached**, **Challenge Complete** and hidden advancements.",
          "You still earn the advancement, its prizes and its experience.",
          "The advancement line in chat stays, unless the server has turned it off (`mcl_showAdvancementMessages = false`).",
          "Each player chooses for themselves. Hidden by default. The choice is remembered in that world.",
          "It is a world feature: you can switch it off for a world in the launcher. The popups then show as in plain Mineclonia.",
          "Recipe, tutorial and system popups don't exist in Mineclonia, so there is nothing else to hide."
        ] },
        { shots: [ { img: "img/shots/peaceandquiet/screen.jpg", cap: "The Peace and Quiet screen" } ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "peaceandquiet" },
        { p: "Opens the settings (everyone)." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Saved on the player." },
        { gensettings: "peaceandquiet", desc: { hide_advancements: "Hide advancement popups." } },
        { p: "With HQ installed, a Peace and Quiet button in the HQ list runs `/peaceandquiet`." }
      ] }
    ]
  }
});
