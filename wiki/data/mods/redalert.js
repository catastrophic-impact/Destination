WIKI.mod({
  id: "redalert", name: "Red Alert", group: "World", icon: "R", hue: 12, featured: false,
  summary: "A power system for redstone: generators, solar panels, batteries, power wire, machines and security cameras. Redstone signals; power lets things act.",
  page: {
    requires: "Mineclonia, uikit (included)",
    install: "Server (works in single player too)",
    modid: "redalert",
    intro: "Redstone tells things what to do, and power lets them do it. Your hand on a lever, button or pressure plate makes a little power too. Power travels on its own orange power wire. This is a world feature: you choose it when you create the world (it is on by default) and it cannot be switched later.",
    sections: [
      { id: "rules", title: "The rules", blocks: [
        { ul: [
          "**Hand power:** turning a lever on, pressing a button or stepping on a pressure plate makes 2 power that travels with the signal, also along redstone wire. It is used at once or lost: enough to open a double door, or to light a lamp for 2 seconds. Standing on a plate counts once; step off and on again for more.",
          "**What costs what:** doors, pistons, dispensers and the like pay 1 when they act and then hold for free while the signal stays; going back to rest is free. A signal can always switch off an ordinary hopper, even without power. Lamps and powered or activator rails pay 1 each second they are on. Redstone torches, redstone blocks, detector rails, observers and daylight sensors give a signal but no power.",
          "**Short of power:** as many things run as there is power for. Doors and pistons come first, then other redstone things, Power Hoppers and Station Rails. Grinders, furnaces, Auto Crafters and charging carts share what is left, 1 power at a time in turns, and machines keep their progress.",
          "**Power wire never touches redstone wire.** Power goes through power wire, batteries, generators, solar generators, machines, Power Frames and Junctions. Plain blocks do not carry power.",
          "A **network** is everything of that kind that touches, plus the doors, lamps, hoppers and the like that touch it. A network runs straight from its generators and solar panels. Batteries are optional: they store spare power (500 each, shared equally) for the night and for bursts."
        ] },
        { shots: [ { img: "img/shots/redalert/wire.jpg", cap: "Power wire: dim on a dead network (left), bright orange with power (right). It turns yellow when there is not enough" }, { img: "img/shots/redalert/wallwire.jpg", cap: "Power wire running up a wall to a lamp" } ] }
      ] },
      { id: "start", title: "A first circuit", blocks: [
        { ul: [
          "Place a **Redstone Generator** or a **Solar Generator**.",
          "Put coal or wood in the generator.",
          "Run **power wire** from it to the thing you want to switch, until it touches it.",
          "Run your **redstone wire** to it as usual. Add a battery if you want to keep spare power."
        ] }
      ] },
      { id: "power", title: "Making and storing power", blocks: [
        { table: { head: ["Block", "What it does", "Recipe"], rows: [
          ["Power Wire", "Carries power; climbs one step like redstone, or lies flat on walls and ceilings when clicked onto them; orange = enough power, yellow = short, dim = no power", "Copper ingot above redstone dust = 4"],
          ["Redstone Battery", "Optional storage: 500 power, lights up while charging. Keeps its charge when you pick it up and carry it", "Iron ingots in the corners, redstone dust on the edges, a redstone lamp in the middle"],
          ["Redstone Generator", "Burns coal or wood: up to 5 power per second, and only as fast as something needs it or a battery has room", "Iron ingots around a furnace, redstone dust below it"],
          ["Solar Generator", "1 power per second in daylight (nothing while rain or snow falls on it); what is not used charges batteries or is lost", "Glass row, redstone dust row, iron ingot row"],
          ["Lever or button", "A hand crank: turning a lever on or pushing a button gives the network it touches +1 power. A lever that is on (or a button being held) in a power line closes it: a gate", "Mineclonia's own"]
        ] } },
        { p: "Looking at a power part shows the whole network in the Identifiable panel: generation, demand, stored power and whether it is short. Without Identifiable the batteries, generators and machines show it as pointing text. Power works only in loaded areas." }
      ] },
      { id: "doors", title: "Power Frame and Junction", blocks: [
        { p: "A door ignores a signal that comes through a block, so wire has to end right in front of it. The frame and the junction hide the wiring in the wall." },
        { ul: [
          "**Power Frame:** a solid dark orange block with a plug mark on every side. Power flows through it into everything that touches it. Craft power wire at the top, a stone on each side, redstone dust at the bottom = 2 frames.",
          "**Junction:** a frame that also passes on a signal. When a redstone wire runs into it, it signals everything beside it that is not a redstone wire, so a door standing next to it gets power and signal without a visible wire. Craft in a column: power wire, stone brick, redstone dust."
        ] },
        { shots: [ { img: "img/shots/redalert/frame.jpg", cap: "Power Frames and Junctions" } ] }
      ] },
      { id: "machines", title: "Machines", blocks: [
        { p: "Machines sit on the network and cost 1 power per second while they work. They need no fuel: coal goes into the Redstone Generator." },
        { ul: [
          "**Redstone Grinder:** iron, gold or copper ore (also deepslate and raw ore) becomes 2 dust in 4 seconds. Dust smelts to an ingot in a furnace.",
          "**Power Station** and **powered tools:** the station makes iron, golden, diamond and netherite pickaxes, axes, shovels, hoes and swords that run on a built-in battery. Lay out the normal crafting shape, put the cart battery of the same metal beside it and wait 10 seconds (netherite uses the same shape with netherite ingots). The tool starts with that battery's charge. Powered tools work like the normal ones, never break and cannot be enchanted; each block dug or worked and each hit costs 1 power (iron 300, gold 500, diamond 750, netherite 1000). Empty, a tool is no better than a bare hand. The station's charge slot refills powered tools, powered armour and cart batteries, up to 20 power per second. Craft it from 3 iron ingots / redstone dust, crafting table, redstone dust / iron ingot, power wire, iron ingot.",
          "**Powered armour:** iron, golden, diamond and netherite helmets, chestplates, leggings and boots, made the same way (normal armour shape plus the cart battery of the same metal; the battery sets how much power the piece holds). Charged, a piece protects like the normal one, never breaks and cannot be enchanted. Each hit that would wear normal armour costs every powered piece you wear 1 power; falling, drowning and other damage that goes past armour costs nothing. Empty, a piece stays on but protects nothing until you recharge it in the station. Golden pieces keep piglins calm even when empty.",
          "**Power Bow** and **Power Crossbow:** one of each for every cart battery, copper to netherite. They need no arrows: they shoot a red energy bolt that flies like an arrow and vanishes where it lands. Draw and load times are those of the normal bow and crossbow. At full draw they do copper 6-10, iron 7-11, gold 8-12, diamond 9-13 and netherite 10-14 damage (a normal bow does 7-11), a little less far away. A bow shot costs 2 power, a crossbow shot 3. They never wear out and cannot be enchanted. In the Power Station, lay out the normal bow or crossbow shape with the metal in place of the sticks (the crossbow keeps its string, iron ingot and arrow) and put that metal's cart battery beside it.",
          "**More grinding** (2 seconds each): wheat to flour (2 flour side by side craft into bread), cobblestone to gravel, gravel to flint, sandstone to 4 sand, sugar cane to 2 sugar, bone to 4 bone meal, blaze rod to 3 blaze powder, any flower to twice its dye, wool of any colour to 3 string, block of quartz to 4 nether quartz.",
          "**Redstone Furnace:** smelts anything a furnace smelts, in half the time.",
          "**Scuba helmets** (copper, iron, golden, diamond, netherite): you never run out of air while the helmet has charge, and it protects like the normal helmet of its metal. It uses 1 power per second while your head is underwater (nothing on land) and 1 per hit. It never wears out and cannot be enchanted; empty it gives no air and no protection. Make it in the Power Station: a helmet shape of the metal with a glass block in the middle, plus the cart battery of the same metal. Power: copper 200, iron 300, golden 500, diamond 750, netherite 1000. Recharge it in the Power Station.",
          "**Flashlights** (copper, iron, golden, diamond, netherite): while you hold one, in your hand or off-hand, it lights what you look at up to 24 blocks away: a bright spot where the beam lands and dim light along the way. It uses 1 power every 2 seconds; empty it stays dark. Make it in the Power Station: a glass block over two pieces of the metal in a column, plus the cart battery of the same metal. Recharge it there.",
          "**Spotlight:** a block that throws the same beam. It aims the way you look when you place it, and again when you right-click it (a slight look down stays level; look down steeply to tilt it). It is lit while its network has power (1 power per second); a redstone signal switches it off.",
          "**Auto Crafter:** makes the same recipe over and over. Lay it out in the 3x3 grid by clicking items onto the squares (these samples are only marks, nothing is used up; move a sample into your inventory to clear it). Put ingredients into its 9 storage slots by hand or with a hopper; hoppers take the result out. It takes 2 seconds and 2 power per craft and runs whenever it has the ingredients and room for the result. Leftovers such as empty buckets go to the output. It uses only exactly the items you marked (oak planks do not stand in for birch planks) and leaves renamed or filled items alone. A hopper keeps a slot free for an ingredient that has run out.",
          "**Power Hopper:** a hopper for a network, shaped and placed like a normal one. It takes in through the top (a container or minecart above it) and puts out through its tube: down when placed on a block, sideways when placed against a block's side. The **Horizontal Power Hopper** lies on its side: it takes in at its mouth (a container or minecart there) and puts out through the tube on the other end, so a cart can be unloaded on the same level. A screwdriver turns it any way, also mouth down to lift items. Rotate it with a screwdriver. It sends a short redstone pulse 2 seconds after its last move, which can drive a golden rail. Above a furnace it sorts like a side hopper: things the furnace can smelt (logs) go to its input, fuel it cannot smelt (saplings, coal) goes to its fuel slot, and anything else stays in the hopper. Stock hoppers cost nothing unless a redstone signal switches them.",
          "**Sorting:** both Power Hoppers have five sample slots. Click an item onto one to mark it (nothing is used up). With samples the hopper takes in only those items, from containers, furnaces, carts and from other hoppers pushing into it; the rest stays where it is. No samples = everything. The item name counts, so a worn tool matches a new one. You can still put anything in by hand. Chiseled bookshelves are not taken from while sorting. Vanilla hoppers do not sort."
        ] },
        { shots: [ { img: "img/shots/redalert/station_window.jpg", cap: "The Power Station: a crafting grid, a battery slot, and a Charge here slot that fills a tool or armour piece from the network" }, { img: "img/shots/redalert/bolt.jpg", cap: "Power bow bolts: one held side on, one flying away" } ] },
        { table: { head: ["Machine", "Recipe (rows from top to bottom)"], rows: [
          ["Redstone Grinder", "Iron ingot, flint, iron ingot / iron ingot, redstone dust, iron ingot / three cobblestone"],
          ["Redstone Furnace", "Three iron ingots / iron ingot, furnace, iron ingot / three redstone dust"],
          ["Spotlight", "Iron ingot, glass, iron ingot / iron ingot, redstone lamp, iron ingot / an iron ingot in the bottom middle"],
          ["Auto Crafter", "Three iron ingots / iron ingot, crafting table, iron ingot / three redstone dust"],
          ["Power Hopper", "In a column: redstone dust, hopper, iron ingot"],
          ["Horizontal Power Hopper", "A Power Hopper in the crafting grid (and back)"]
        ] } },
        { p: "Hoppers can feed and empty the grinder and the furnace, and feed fuel to the generator, so a whole chest-to-chest line runs by itself." }
      ] },
      { id: "rails", title: "Rails", blocks: [
        { ul: [
          "**Golden rails need power** and use 1 per second while on; a lever or button alone only gives a short burst. Without power they stay off.",
          "**Wood Rail:** cheap (6 sticks + 1 planks makes 6), slower than a normal rail, and joins normal rails.",
          "**Station Rail:** a powered stop. A cart rolling onto it stops in the middle, waits at least 3 seconds and until every Power Hopper touching the rail has finished, then is pushed on the way it came (a cart you set down on it leaves the way you were facing; facing straight across the track picks one way by default). A screwdriver on a waiting cart or its rail turns it to the next way out. The direction is kept across restarts. A cart that arrived any other way without a direction is pushed away from a block, lever, button or power part at one end of the rail; with neither it stays. Touch it to a power wire, a battery or a Power Hopper. Without power it is an ordinary rail; a cart it is already holding waits until power returns. Craft in a column: power wire, rail, redstone dust. Costs 1 power per second while it holds a cart.",
          "**Cart batteries:** copper (200 power), iron (300), gold (500), diamond (750) and netherite (1000). They are items, not blocks: each goes into the battery slot of a red cart and keeps its charge when you take it out. Craft four ingots (or diamonds, netherite ingots) of the metal around one redstone dust, as a plus. The placed Redstone Battery block is different: it stores power for a network.",
          "**Red carts** (the Chest Cart and the Bot) have 27 slots of storage and a battery slot. With charge the motor keeps them rolling (1 power per 5 blocks). A powered Station Rail charges the battery (up to 20 power per second; when power is short it shares with the machines) and holds them until they are full and the Power Hoppers beside them are done. Power Hoppers and ordinary hoppers load and unload the storage but never touch the battery or other slots. Without a battery they are ordinary carts you can punch along. Right-click opens them; sneak and punch picks them up with their battery, tool and settings.",
          "**Chest Cart:** a red cart with 27 slots of storage and a battery slot. Craft redstone dust, chest, redstone dust in a row with a minecart under the chest. Lights on its sides are green, yellow when low and dark when empty. While charged and rolling it picks up any item lying within 2 blocks of the track; what does not fit stays."
        ] },
        { shots: [ { img: "img/shots/redalert/station.jpg", cap: "A Station Rail with a Power Hopper on top, between normal rails" } ] },
        { note: "Carts do not move by themselves: a player or a golden rail starts them." }
      ] },
      { id: "cameras", title: "Security cameras", blocks: [
        { table: { head: ["Block", "What it does", "Recipe"], rows: [
          ["Security Monitor", "Shows the live picture of one camera. **Power comes in at its back** from your network; power wire on its sides, top or bottom leads to cameras. Right-click: switch the screen on or off, pick a camera, name it and aim it", "Iron row on top; glass, redstone lamp, glass in the middle; iron, redstone dust, iron below"],
          ["Large Security Monitor", "One screen of 2x2 blocks, placed and dug as one piece. It goes to the right of and above the spot you point at", "4 Security Monitors in a square"],
          ["Security Camera", "Goes on a floor, wall or ceiling. Right-click it to turn it left or right and tilt it up or down in steps (or do it from the monitor). It is powered by its monitor", "Iron rows on top and bottom; glass, glass or glass pane, redstone dust in the middle"]
        ] } },
        { ul: [
          "The monitor window sits at the left of your screen so you can watch the monitor while you **turn and tilt** the shown camera. **Swivel** makes it sweep 30, 45, 60 or 90 degrees to each side of where it is aimed (8 seconds across, a short rest at each end) at no extra power; it moves only while a monitor feeds it. **View** switches between normal, wide and zoom.",
          "A switched-on screen uses **1 power per second, and 1 more while it shows a camera**. Cameras nobody is watching cost nothing, and so does a screen that is off.",
          "Monitors side by side **stay separate screens**. For one big picture, use the **Large Security Monitor**. Each screen block uses 1 power per second, plus 1 for the camera (5 for the large one). On the large one, power may come into the back of any block and camera wire into any outer side.",
          "**You pick the camera** in each monitor's window; a new screen shows none. A camera can be on **only one screen** at a time, and switching a screen off frees its camera. Cameras can be **named** in either window.",
          "**Motion detection** (the Motion button in the monitor window): the screen gets a red outline while something moves where its camera can see it, and for 4 seconds after. Tick carts, monsters, players, animals and villagers, or everything (this includes dropped items and arrows). Walls and leaves hide things; glass does not.",
          "**Motion signal**: while the outline shows, the monitor gives a full redstone signal on every side but the screen (all four blocks of a large one). Dust, repeaters, lamps and doors touching it react; it does not pass through solid blocks. As with any signal, what it drives still needs power.",
          "With only 1 power per second to spare (one Solar Generator) the screen lights up but shows **no signal**. It shows the same when the chosen camera is gone or its wire is cut.",
          "A camera can be up to **200 blocks** from its monitor. While someone is within 32 blocks of a switched-on screen, the place its camera looks at stays loaded.",
          "Cameras work only on a monitor's camera wire. A camera wired straight into your power network is not listed.",
          "Floor wire reaches a camera **one block step up or down**, unless a solid block sits above the lower end. The monitor's power side has a plug, and orange edges on its other faces point to it.",
          "The picture is **live**: your own game draws what the camera sees, with real textures, creatures and the real day and night (256 x 256 dots, up to 10 pictures a second, 48 blocks far). It is redrawn while you are within 32 blocks of the monitor. This needs the engine that comes with this game; a standard Luanti shows **no signal**."
        ] },
        { shots: [ { img: "img/shots/redalert/cameras.jpg", cap: "A Security Monitor and a Large Security Monitor, each showing the live picture of its camera" }, { img: "img/shots/redalert/monitor.jpg", cap: "The monitor window: switch the screen, pick a camera, turn, tilt, swivel and change the view" } ] }
      ] },
      { id: "bots", title: "Bots", blocks: [
        { p: "A **Bot** is a hovering robot that rides the rails and works. There is one kind: **the item you give it decides its job.** It is built at the Bot Station, set on a rail, needs a cart battery and is taken back by sneaking and punching. It looks where it is riding and turns to what it works on." },
        { table: { head: ["Item in its tool slot", "Job"], rows: [
          ["Nothing", "Loot: picks up items within 2 blocks of the track"],
          ["Axe", "Forestry"],
          ["Hoe", "Farming"],
          ["Pickaxe (and rails)", "Mining a tunnel"],
          ["Bow or crossbow", "Sentry: guards the track"]
        ] } },
        { shots: [ { img: "img/shots/redalert/forester_bot.jpg", cap: "A bot with an axe turned to the tree it is chopping" }, { img: "img/shots/redalert/bot_window.jpg", cap: "A mining bot: battery, pickaxe, one rail slot, storage, and the status line" } ] },
        { ul: [
          "**The item:** only the game's own items. It is never changed, worn out or used up, and you can swap it any time; a bot that was in the middle of a tree fells the rest first. **Power is the time a bot works:** a task costs as many power as the seconds it takes, so better tools cost less to run.",
          "**Station first:** a bot does no work (a sentry excepted) until it has stopped at a powered Station Rail once. Put it down with a battery, punch it off, and it drives until it finds one. Picking it up makes it new again.",
          "**Charging:** a bot finds a charger by itself. It looks ahead along the rails it will really drive, up to 64 rail blocks, and the window says what it found (or No charging locations found, Charging, Out of power, Route broken). A charger is a powered **Station Rail** or a powered **Charging Rail**. A Charging Rail is a stop in the track that only charges: a bot (or red cart) missing at least 5% of its battery rolls to its middle, charges at up to 40 power per second (a Station Rail: 20) and rolls on when full; a full bot, a plain minecart or an unpowered rail is simply rolled over. Out of power, a bot goes at half speed and does no work until it reaches a charger; if the way to it is broken it waits and goes on by itself once the rails are mended.",
          "**Unloading:** at a powered Station Rail it empties its storage into any **chest or barrel beside the rail**, and Power Hoppers and ordinary hoppers take from it too. It keeps up to 16 saplings.",
          "**Forestry (axe):** stops at a tree directly beside the track (either side) and chops it from the top at a quarter of a player's speed with that axe. It stores the logs and what the leaves drop, picks the cocoa pods off a jungle trunk before it fells it, replants from its own saplings, picks up items within 2 blocks and drives on. Only trees with natural leaves are chopped, so wood you built is left alone. It skips a tree it cannot store, or cannot pay for and still reach a station. Pushed or punched away, the rest of its tree falls at once. Large 2x2 trees will not regrow right beside a rail.",
          "**Farming (hoe):** stops where there is work directly left or right of the track and does one task at a time: harvests full-grown wheat, carrots, potatoes, beetroot and nether wart and replants from its own stock, picks the berries of a ripe sweet berry bush (the bush stays and goes back a stage), cuts sugar cane and cactus from the second block up, and breaks melons and pumpkins that grow beside their stem. Tick **Tilling** to make farmland out of dirt, grass and path where water is close enough; it never plants on land it did not just harvest. Pause and power per task: wood hoe 10 s, stone 7, copper 5, iron 4, gold 3, diamond 2, netherite 1.",
          "**Mining (pickaxe):** put rails into its one rail slot (up to 64). At the end of its track it digs a tunnel 3 wide and 2 high, lays a rail and rolls on. The pickaxe does it all, dirt and gravel too. It is **finished** when it is out of rails, its storage is full, a block is too hard for the pickaxe, or there is no floor, liquid or protected ground ahead. Then it rides back to the place where it started and waits there (status: Waiting for new job) until you punch it or change anything in its window, and then it digs on. **Pick up track on way back** (off to start with) takes up the rails it laid as it rolls home, as many as the rail slot holds; the rest stay. Running out of power is not the end of the job: it crawls to a charger, charges and digs on. Ore is collected as if you had mined it, Fortune and Silk Touch included, and experience orbs stay in the tunnel.",
          "**Sentry (bow or crossbow):** right-click and choose what it attacks. It shoots red energy bolts at everything on its list while it has charge, **without arrows**: a bow does 4 damage with a short knockback, one bolt a second; a crossbow does 6 damage with twice the knockback, one bolt every 1.8 seconds. Range 20, 1 power per bolt. A bolt only ever hurts its target, so villagers and animals are safe. A new bot lists every monster; remove entries, add them back or add a player name under **Add target...** (players are left alone while PvP is off). The arm stays up while it shoots, and nothing can hurt the bot. **Friendly to all players:** whoever set a bot down owns it and can tick this in its window: then anyone may use it and it never shoots a player; only the owner changes the attack list and the tick. An armed bot starts unticked (only its owner can open it or take it back), the others start ticked."
        ] },
        { p: "**One vehicle per track:** a bot cannot be set on a rail path that already has a bot or a cart on it, and a cart cannot be put where a bot is. Bots roll through each other, but a bot that stands busy (working, charging or unloading) takes its cell: another bot never stops or starts work there and just rolls on. Red carts keep a gap to the one ahead and slow down smoothly." },
        { p: "**Bot Station:** builds bots on a powered network, 10 seconds and 1 power per second. Lay the parts into the grid as the recipe in its window shows." },
        { table: { head: ["What", "Recipe"], rows: [
          ["Bot Station (crafting table)", "Iron ingot, redstone dust, iron ingot / power wire, crafting table, power wire / iron ingot, redstone dust, iron ingot"],
          ["Bot (Bot Station)", "Power wire in the top middle / redstone dust, diamond, redstone dust / three iron ingots"],
          ["Charging Rail", "Power wire / rail / gold ingot"]
        ] } }
      ] },
      { id: "trouble", title: "If something stays off", blocks: [
        { ul: [
          "**Is there enough power?** Look at the wire or a part: generation, demand and stored power are shown.",
          "**Does the power wire reach the thing itself?** Power does not pass through plain blocks. Use a Power Frame or a Junction inside walls.",
          "**Redstone wire can light up on a dead network.** The signal is there, but the thing at the end has no power.",
          "**Power wire is not redstone wire.** They never connect to each other.",
          "**Changes made by pistons or explosions** can take up to about 40 seconds to reach the network. Placing or digging a part updates it at once."
        ] }
      ] }
    ]
  }
});
