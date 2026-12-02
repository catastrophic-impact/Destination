WIKI.mod({
  id: "redalert", name: "Red Alert", group: "World", icon: "R", hue: 12, featured: false,
  summary: "A power system for redstone: batteries, generators, power wire and machines. A signal that travels along redstone wire only works where there is power.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "redalert",
    intro: "Redstone gets a price. Levers, buttons, pressure plates and torches that touch a door, lamp or hopper directly still work for free, because you are the power. As soon as a redstone wire carries the signal, the thing at the end needs power from a charged battery. Power travels on its own orange power wire. This is a world feature: you choose it when you create the world (it is on by default) and it cannot be switched later.",
    sections: [
      { id: "rules", title: "The rules", blocks: [
        { ul: [
          "**Free:** a lever, button, pressure plate, torch or redstone block touching the thing it switches (no wire between) costs nothing.",
          "**Paid:** a signal that arrives through redstone wire needs a network with a charged battery at the thing it switches. Each such consumer costs 1 power per second while it is on (at least 1 second each time it switches on).",
          "**Power wire never touches redstone wire.** Power goes through power wire, batteries, generators, solar generators, machines, Power Frames and Junctions. Plain blocks do not carry power.",
          "A **network** is everything of that kind that touches, plus the doors, lamps, hoppers and the like that touch it. A battery holds 500 power. Batteries that touch share their charge."
        ] },
        { shots: [ { img: "img/shots/redalert/wire.jpg", cap: "Power wire: dim on a dead network (left), bright orange with a charged battery (right)" } ] }
      ] },
      { id: "start", title: "A first circuit", blocks: [
        { ul: [
          "Place a **Redstone Generator** and a **Redstone Battery** so that they touch, or join them with power wire.",
          "Put coal or wood in the generator. It burns while the battery has room.",
          "Run **power wire** from the battery to the thing you want to switch, until it touches it.",
          "Run your **redstone wire** to it as usual. With charge in the battery it works; with an empty battery it stays off."
        ] }
      ] },
      { id: "power", title: "Making and storing power", blocks: [
        { table: { head: ["Block", "What it does", "Recipe"], rows: [
          ["Power Wire", "Carries power; climbs one step like redstone; bright orange when the network has power, dim when it has none", "Copper ingot + redstone dust (shapeless) = 6"],
          ["Redstone Battery", "Stores 500 power, lights up while charging. Keeps its charge when you pick it up and carry it", "Iron ingots in the corners, redstone dust on the edges, a redstone lamp in the middle"],
          ["Redstone Generator", "Burns coal or wood from one fuel slot: 5 power per second, only while a battery has room", "Iron ingots around a furnace, redstone dust below it"],
          ["Solar Generator", "1 power per 5 seconds in daylight", "Glass row, redstone dust row, iron ingot row"],
          ["Lever or button", "A hand crank: turning a lever on or pushing a button gives the network it touches +1 power. A lever that is on (or a button being held) in a power line closes it: a gate", "Mineclonia's own"]
        ] } },
        { p: "Power works only in loaded areas. A generator far from every player does not run." }
      ] },
      { id: "doors", title: "Power Frame and Junction", blocks: [
        { p: "A door ignores a signal that comes through a block, so wire has to end right in front of it. The frame and the junction hide the wiring in the wall." },
        { ul: [
          "**Power Frame** (cobblestone, stone bricks, oak planks): a solid block with an orange plug mark on every side. Power flows through it into everything that touches it. Craft two base blocks + 1 power wire = 2 frames.",
          "**Junction:** a frame that also relays a signal. When a redstone wire runs into it, it signals everything beside it, so a door standing next to it gets power and signal without a visible wire. Craft a stone brick + power wire + redstone dust."
        ] },
        { shots: [ { img: "img/shots/redalert/frame.jpg", cap: "Power Frames (three kinds), a Junction, a lit Junction and a plain stone brick" } ] }
      ] },
      { id: "machines", title: "Machines", blocks: [
        { p: "Machines sit on the network and cost 1 power per second while they work. They need no fuel." },
        { ul: [
          "**Redstone Grinder:** iron, gold or copper ore (also deepslate and raw ore) becomes 2 dust in 4 seconds. Dust smelts to an ingot in a furnace.",
          "**Redstone Furnace:** smelts anything a furnace smelts, in half the time.",
          "**Power Hopper:** a hopper for a network. The big end pulls (and the block above it); the back pushes. It also loads and unloads chest and hopper minecarts above, below, in front and behind it. Rotate it with a screwdriver. It sends a short redstone pulse 2 seconds after its last move, which can drive a golden rail. Stock hoppers keep working and cost nothing."
        ] },
        { table: { head: ["Machine", "Recipe (rows from top to bottom)"], rows: [
          ["Redstone Grinder", "Iron ingot, flint, iron ingot / iron ingot, redstone dust, iron ingot / three cobblestone"],
          ["Redstone Furnace", "Three iron ingots / iron ingot, furnace, iron ingot / three redstone dust"],
          ["Power Hopper", "Hopper + redstone dust + iron ingot (shapeless)"]
        ] } },
        { p: "Hoppers can feed and empty the grinder and the furnace, and feed fuel to the generator, so a whole chest-to-chest line runs by itself." }
      ] },
      { id: "rails", title: "Rails", blocks: [
        { ul: [
          "**Golden rails need power** (a lever or button right beside one is free). Without a charged battery behind the signal they stay off.",
          "**Wood Rail:** cheap (6 sticks + 1 planks makes 8), slower than a normal rail, and joins normal rails.",
          "**Station Rail:** a powered stop. A cart rolling onto it stops in the middle, waits at least 3 seconds and until every Power Hopper touching the rail has finished, then is pushed on the way it came. Touch it to a power wire, a battery or a Power Hopper. Without power it is an ordinary rail. Craft an iron rail + power wire + redstone dust. Costs 1 power per second while it holds a cart."
        ] },
        { shots: [ { img: "img/shots/redalert/station.jpg", cap: "A Station Rail with a Power Hopper on top, between normal rails" } ] },
        { note: "Carts do not move by themselves: a player or a golden rail starts them." }
      ] },
      { id: "trouble", title: "If something stays off", blocks: [
        { ul: [
          "**Is the battery charged?** Point at it to see the charge. Power wire turns bright orange only on a network with power.",
          "**Does the power wire reach the thing itself?** Power does not pass through plain blocks. Use a Power Frame or a Junction inside walls.",
          "**Redstone wire can light up on a dead network.** The signal is there, but the thing at the end has no power.",
          "**Power wire is not redstone wire.** They never connect to each other.",
          "**Changes made by pistons or explosions** can take up to about 40 seconds to reach the network. Placing or digging a part updates it at once."
        ] }
      ] }
    ]
  }
});
