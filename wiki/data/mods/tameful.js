WIKI.mod({
  id: "tameful", name: "Tameful", group: "Mobs", icon: "T", hue: 140, featured: true,
  summary: "Immersive taming and breeding: pick the right food, keep pets close, release them.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "tameful",
    hero: { img: "img/shots/tameful/hero.jpg" },
    intro: "Tame almost any animal by feeding it its own food. Pets follow you, stay, relax at home, fight for you, carry you, and never die for good: a pet that is downed goes to your stable and comes back when it has recovered.",
    sections: [
      { id: "taming", title: "Taming", blocks: [
        { h: "Immersive taming (the default)" },
        { ul: [
          "Every animal has foods (see the table below). The **same food** heals it, breeds it and tames it.",
          "Feed a hurt animal and it just heals. Feed a baby and it grows up faster.",
          "Feed a healthy adult wild animal and a window asks: **Breed**, **Tame** or **Cancel**. Tame only shows while you have a free pet slot.",
          "Wolves are tamed with meat, not bones. Baby animals can't be tamed: wait until they have grown up.",
          "Skeleton horses and zombie horses can be tamed. Animals you can already tame the usual way (horses, donkeys and so on) join your pet list too.",
          "Not tameable: water creatures that cannot live on land."
        ] },
        { shots: [ { img: "img/shots/tameful/popup.jpg", cap: "Feeding a wild cow asks what to do" } ] },
        { h: "Simple taming" },
        { p: "Turn **Immersive taming** off in the settings. Then right-click an animal with a lead and choose Yes in the window. The lead is used up (also a setting). Wild animals can still be bred with their foods." },
        { p: "A lead is 3 string in a diagonal." }
      ] },
      { id: "foods", title: "Foods", blocks: [
        { p: "The same list is used for healing, breeding and taming." },
        { foods: true },
        { note: "A pet bee stays with you and ignores hives. A released bee looks for a hive again. A cookie no longer poisons a parrot." }
      ] },
      { id: "breeding", title: "Breeding", blocks: [
        { ul: [
          "All animals breed in the world, also parrots, bats and polar bears, and wild horses, donkeys and llamas (no taming needed first).",
          "Mules, skeleton horses and zombie horses can't breed.",
          "A baby of wild parents is wild.",
          "Your pets never breed. Release a pet and it is wild again: build a pen, breed the animals, and tame the grown-up ones."
        ] }
      ] },
      { id: "pets", title: "Your pets", blocks: [
        { h: "Controls" },
        { ul: [
          "Right-click your pet with an **empty hand**: Follow or Stay. On animals you get on when you right-click (horses and so on) hold sneak while right-clicking.",
          "Right-click your pet with a **stick**: opens its pet window.",
          "`/tameful` opens your pet list."
        ] },
        { shots: [
          { img: "img/shots/tameful/pet_window.jpg", cap: "The pet window" },
          { img: "img/shots/tameful/pet_list.jpg", cap: "The pet list" }
        ] },
        { h: "The pet window" },
        { ul: [
          "Picture, kind, health, mode and saddle.",
          "Stats: speed, jump, attack and the sword it counts as, armor and its points, crit chance.",
          "Rename, Follow / Stay / Relax, Attitude, Wander and Range buttons, Ride, Stable and Release.",
          "Animals with an inventory (horses, donkeys, mules, llamas) get an Inventory button.",
          "A pet keeps its name tag blocked: rename it in the pet window."
        ] },
        { h: "Stable and recovery" },
        { ul: [
          "**Stable** puts a pet away. **Resummon** calls it back next to you.",
          "A pet that would die is **downed** instead: it goes to the stable at full health and can be called back after {{gen.tameful.settings.downed_seconds}} seconds.",
          "Pets that follow you are stabled when you log out or change dimension. Pets that stay or relax are left where they are.",
          "**Release** sets a pet free and gives its saddle and horse armor back to you.",
          "If you already have as many pets out as the max pets out at once setting allows ({{gen.tameful.settings.max_summoned}}), a newly tamed pet goes straight to the stable."
        ] }
      ] },
      { id: "modes", title: "Modes and fighting", blocks: [
        { table: { head: ["Mode", "What the pet does"], rows: [
          ["Follow", "Walks with you. Every pet walks at the same speed (about 3.5 blocks/s wandering, about 7 following), whatever the animal."],
          ["Stay", "Stays where it is."],
          ["Relax", "Stays near a home spot and wanders (Wander 6 / 12 / 24 blocks)."]
        ] } },
        { table: { head: ["Attitude", "What the pet does"], rows: [
          ["Passive", "Never fights."],
          ["Defensive", "Fights whoever hurt it, you or what you hit."],
          ["Aggressive", "Also attacks hostile mobs near you (never creepers) within its Range (default 16)."]
        ] } },
        { ul: [
          "Pets never hunt other animals on their own.",
          "Pets have their own health, attack and armor per species (table below), and heal 1 health every 2 seconds after 10 seconds without damage (a setting).",
          "Babies ignore pet parents."
        ] }
      ] },
      { id: "riding", title: "Riding", blocks: [
        { ul: [
          "Ride from the pet window. Land pets can be ridden: the walking speed and jump come from the species, and a saddle adds 2 blocks/s on the animals that take one (horse family, pig, strider).",
          "Pets climb one-block steps while ridden. Sneak gets you off. You can ride through water.",
          "Flying pets (bats, parrots) can't be ridden yet.",
          "Saddles can be made from rabbit hide or wool instead of leather, and with a copper ingot instead of iron (same shape as the normal saddle)."
        ] }
      ] },
      { id: "stats", title: "Pet stats by species", blocks: [
        { p: "Speed and jump are for riding. Attack is the damage of the sword the species counts as." },
        { petstats: true }
      ] },
      { id: "commands", title: "Commands", blocks: [
        { gencmd: "tameful" },
        { p: "Everyone can open the list. The settings part is only for the world owner or players with the server privilege." }
      ] },
      { id: "settings", title: "Settings", blocks: [
        { p: "Change them in the `/tameful` screen. They are saved in the mod's storage in the world. The defaults come from the game." },
        { gensettings: "tameful", desc: {
          immersive_taming: "Tame with the animal's food. Off = Simple: tame with a lead.",
          consume_lead: "Simple mode: the lead is used up when an animal is tamed.",
          max_tames: "Most pets per player (0 = no limit).",
          max_summoned: "Most pets out in the world at once (0 = no limit).",
          downed_seconds: "How long a downed pet recovers in the stable.",
          immortal: "Pets are downed instead of dying for good.",
          follow_teleport: "A following pet farther away than this many blocks is brought to you.",
          show_name: "Write the pet's name above it.",
          show_health: "Also show its health on its own line.",
          show_owner: "Also show its owner on its own line.",
          regen_health: "Pets heal over time."
        } }
      ] },
      { id: "notes", title: "Notes", blocks: [
        { ul: [
          "With HQ installed, a Tameful button in the HQ list runs `/tameful`. Without HQ the mod works exactly the same.",
          "Works with Mob Crate: a crated pet can still be stabled, and a stale copy is removed if you release it after that.",
          "Works with Conflict Resolution: other players can't hurt your pets by default.",
          "Pet data is saved with the animal and in the world, so it survives restarts."
        ] }
      ] }
    ]
  }
});
