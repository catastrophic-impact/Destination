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
          "Advancement popups and their sound are hidden. You still earn the advancement, its prizes and its experience.",
          "The advancement line in chat stays.",
          "Each player chooses for themselves. Hidden by default.",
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
