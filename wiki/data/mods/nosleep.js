WIKI.mod({
  id: "nosleep", name: "No Sleep", group: "Utility", icon: "Z", hue: 240,
  summary: "Beds set your respawn point but you can never sleep: the night has to be survived.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "nosleep",
    intro: "Beds set your respawn point but you can never sleep: the night has to be survived. This is the Mineclonia version of the Fabric mod Wide Awake.",
    sections: [
      { id: "features", title: "What it does", blocks: [
        { ul: [
          "Right-click a bed at any time of day to set your respawn point. You don't lie down and the night doesn't pass.",
          "If that bed is later broken or blocked, you lose the respawn point, as normal.",
          "A bed with a block or something harmful on top of it can't be used.",
          "\"Respawn point set\" shows in the action bar. Respawn anchors show their message there too.",
          "Beds in the Nether and the End still explode, as normal.",
          "**Straw beds** can't be slept on either. They set no respawn point, so they only say \"You can't sleep\".",
          "Because you never lie down, the advancement for sleeping can only be earned with sleeping allowed.",
          "The world owner can allow sleeping again, so beds work as usual.",
          "It is a world feature: you can switch it off for a world in the launcher."
        ] },
        { shots: [ { img: "img/shots/nosleep/screen.jpg", cap: "The No Sleep screen" } ] }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "nosleep" },
        { p: "Everyone can look; only the world owner or players with the server privilege can change the setting." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Saved in the mod's storage in the world." },
        { gensettings: "nosleep", desc: { allow_sleeping: "Allow sleeping again (beds work as normal)." } },
        { p: "With HQ installed, a No Sleep button in the HQ list runs `/nosleep`." }
      ] }
    ]
  }
});
