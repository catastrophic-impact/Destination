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
          ["Power Wire", "Carries power; climbs one step like redstone, or lies flat on walls and ceilings when clicked onto them; orange = enough power, yellow = short, dim = no power", "Copper ingot + redstone dust (shapeless) = 4"],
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
          "**Power Frame:** a solid dark orange block with a plug mark on every side. Power flows through it into everything that touches it. Craft 2 stone + 1 power wire + 1 redstone dust = 2 frames.",
          "**Junction:** a frame that also passes on a signal. When a redstone wire runs into it, it signals everything beside it that is not a redstone wire, so a door standing next to it gets power and signal without a visible wire. Craft a stone brick + power wire + redstone dust."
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
          "**Power Hopper:** a hopper for a network, shaped and placed like a normal one. It takes in through the top (a container or minecart above it) and puts out through its tube: down when placed on a block, sideways when placed against a block's side. The **Horizontal Power Hopper** lies on its side: it takes in at its mouth (a container or minecart there) and puts out through the tube on the other end, so a cart can be unloaded on the same level. A screwdriver turns it any way, also mouth down to lift items. Rotate it with a screwdriver. It sends a short redstone pulse 2 seconds after its last move, which can drive a golden rail. Stock hoppers cost nothing unless a redstone signal switches them.",
          "**Sorting:** both Power Hoppers have five sample slots. Click an item onto one to mark it (nothing is used up). With samples the hopper takes in only those items, from containers, furnaces, carts and from other hoppers pushing into it; the rest stays where it is. No samples = everything. The item name counts, so a worn tool matches a new one. You can still put anything in by hand. Chiseled bookshelves are not taken from while sorting. Vanilla hoppers do not sort."
        ] },
        { shots: [ { img: "img/shots/redalert/station_window.jpg", cap: "The Power Station: a crafting grid, a battery slot, and a Charge here slot that fills a tool or armour piece from the network" }, { img: "img/shots/redalert/bolt.jpg", cap: "Power bow bolts: one held side on, one flying away" } ] },
        { table: { head: ["Machine", "Recipe (rows from top to bottom)"], rows: [
          ["Redstone Grinder", "Iron ingot, flint, iron ingot / iron ingot, redstone dust, iron ingot / three cobblestone"],
          ["Redstone Furnace", "Three iron ingots / iron ingot, furnace, iron ingot / three redstone dust"],
          ["Spotlight", "Iron ingot, glass, iron ingot / iron ingot, redstone lamp, iron ingot / an iron ingot in the bottom middle"],
          ["Auto Crafter", "Three iron ingots / iron ingot, crafting table, iron ingot / three redstone dust"],
          ["Power Hopper", "Hopper + redstone dust + iron ingot (shapeless)"],
          ["Horizontal Power Hopper", "A Power Hopper in the crafting grid (and back)"]
        ] } },
        { p: "Hoppers can feed and empty the grinder and the furnace, and feed fuel to the generator, so a whole chest-to-chest line runs by itself." }
      ] },
      { id: "rails", title: "Rails", blocks: [
        { ul: [
          "**Golden rails need power** and use 1 per second while on; a lever or button alone only gives a short burst. Without power they stay off.",
          "**Wood Rail:** cheap (6 sticks + 1 planks makes 6), slower than a normal rail, and joins normal rails.",
          "**Station Rail:** a powered stop. A cart rolling onto it stops in the middle, waits at least 3 seconds and until every Power Hopper touching the rail has finished, then is pushed on the way it came (a cart you set down on it leaves the way you were facing; facing straight across the track picks one way by default). A screwdriver on a waiting cart or its rail turns it to the next way out. The direction is kept across restarts. A cart that arrived any other way without a direction is pushed away from a block, lever, button or power part at one end of the rail; with neither it stays. Touch it to a power wire, a battery or a Power Hopper. Without power it is an ordinary rail; a cart it is already holding waits until power returns. Craft an iron rail + power wire + redstone dust. Costs 1 power per second while it holds a cart.",
          "**Cart batteries:** copper (200 power), iron (300), gold (500), diamond (750) and netherite (1000). They are items, not blocks: each goes into the battery slot of a red cart and keeps its charge when you take it out. Craft four ingots (or diamonds, netherite ingots) of the metal around one redstone dust, as a plus. The placed Redstone Battery block is different: it stores power for a network.",
          "**Red carts** (Forester, Harvest, Mining and Chest Cart) have 27 slots of storage, a battery slot and, for the tool carts, slots for their tools. Craft a minecart + chest + redstone dust + the wooden tool of the cart (axe, hoe, or pickaxe and shovel); the cart starts with that wooden tool in its slot and you swap in a better one. Without a battery, or without its tool, a cart does nothing and is an ordinary cart you can punch along. **A new tool cart (Forester, Harvest, Mining) does no work until it has stopped at a powered Station Rail once:** put it down with a battery, punch it off, and it drives until it finds one. Picking it up makes it new again. With charge the motor keeps it rolling (1 power per 5 blocks). A powered Station Rail charges the battery (up to 20 power per second; when power is short it shares with the machines) and holds the cart until it is full and the Power Hoppers beside it are done. Power Hoppers and ordinary hoppers load and unload the storage but never touch battery and tools. Lights on its sides are green, yellow when low and dark when empty. Right-click opens the cart; sneak and punch picks it up with its battery, tools and settings. **Power is the time a cart works:** a task costs as many power as the seconds it takes, so better tools cost less to run.",
          "**Forester Cart:** needs an axe. While charged and rolling it stops at a tree directly beside the track (either side) and chops it at a quarter of the speed a player would have with that axe, a log after another from the top; each log costs as many power as the seconds it takes. It stores the logs and what the leaves drop (saplings, sticks, apples), lets vines on the trunk go, replants from its own saplings and drives on. While charged and working it also picks up any item lying within 2 blocks of the track. Only trees with natural leaves are chopped, so wood you built is left alone. It skips a tree it cannot store, or cannot pay for in full and still keep enough charge for the way to a station (1 power per 5 blocks driven since the last Station Rail, plus 1). Hoppers leave it up to 16 saplings; you can load saplings in by hand. Large 2x2 trees will not regrow right beside a rail.",
          "The Forester breaks a tree log by log from the top. A log you take yourself costs it nothing; pushed or punched away, the rest of the tree falls at once, and it remembers its tree through a restart.",
          "**Harvest Cart:** needs a hoe. It stops where there is work in the block directly to the left or right of the track (all carts, ordinary ones too, roll past cactus beside the track; only running head-on into one breaks them) and does it one task at a time. It harvests full-grown wheat, carrots, potatoes and beetroot and replants that spot from its own stock (every crop gives back at least one seed), cuts sugar cane and cactus from the second block up (the bottom block stays and regrows), and breaks melons and pumpkins that grow beside their stem. A tick box in its window turns **Tilling** on: it then makes farmland out of dirt, grass and path, but only where water is close enough to keep it wet, and never plants on land it did not just harvest. After every task it pauses and pays power for the pause: wood hoe 10 s, stone 7, copper 5, iron 4, gold 3, diamond 2, netherite 1.",
          "**Mining Cart:** needs a pickaxe and a shovel (the pickaxe for stone and ore, the shovel for dirt, sand and gravel) and rails in its three track slots. When it rolls to the end of its track it digs a tunnel 3 wide and 2 high, one block at a time at a quarter of a player's speed, lays a rail and rolls on. Each block costs as many power as the seconds it takes, so obsidian costs far more than dirt. It keeps enough charge to roll back to the Station Rail it came from and turns back when its charge runs low, when a block is too hard for its tools, when there is no floor or liquid ahead, when its storage is full or when it is out of rails. Without rails it does not dig. Ore inside the tunnel is collected as if you had mined it, Fortune and Silk Touch on its pickaxe included. Ores that give experience leave their orbs in the tunnel. A tick box in its window, **Pick up track on way back** (off to start with), makes it take up the rails it laid as it rolls home and put them back in its track slots; your own track stays. With it ticked each trip starts from your track again, so the tunnel can get no longer than the rails it carries.",
          "**Chest Cart:** a red cart with 27 slots of storage and a battery slot. Craft a minecart + chest + redstone dust. Charging, hoppers, lights, right-click and sneak-punch work like the other red carts. While charged and rolling it picks up any item lying within 2 blocks of the track; what does not fit stays."
        ] },
        { shots: [ { img: "img/shots/redalert/station.jpg", cap: "A Station Rail with a Power Hopper on top, between normal rails" }, { img: "img/shots/redalert/forester.jpg", cap: "A charged Forester Cart" }, { img: "img/shots/redalert/miner.jpg", cap: "The Mining Cart window: battery, pickaxe, shovel, three track slots, storage and the pick-up-track switch" } ] },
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
        { p: "**Sentry Bot:** a hovering robot that follows you or guards a spot and throws grey rocks at what is on its attack list: 2 damage and a short knockback, two rocks a second, range 20. A rock only ever hurts its target, so villagers and animals are safe. Right-click the ground with the bot item to set it up, then right-click the bot and put a cart battery into it. A new bot attacks every monster, endermen and zombified piglins too; remove entries from the list, add them back or add a player name under **Add target...** (players are left alone while PvP is off). Only the owner can open the window or pick the bot up; it keeps its battery, list and health." },
        { h: "Orders" },
        { ul: [
          "**Follow**: it comes with you and fights on the way. It follows only while you are within 48 blocks of a powered Charging Pad. Farther out, or if that pad is removed or loses power and no other is in reach, Follow switches off and you get a chat message.",
          "**Guard here**: it holds the spot where you switched it on and walks back after being pushed away.",
          "Switching one on switches the other off. With **both off** (also a newly placed bot) it goes to a Charging Pad and stays there."
        ] },
        { h: "Teleport" },
        { ul: [
          "Left more than 12 blocks behind while following, or stuck for a few seconds on any trip, it fades out and reappears where it was heading. Nothing can hurt it while it fades.",
          "Stuck 3 times within a minute, it drops its order, returns to a pad and tells you."
        ] },
        { h: "Power and health" },
        { ul: [
          "Each rock costs 1 power, walking costs 1 power per 5 blocks, standing is free. Empty, it cannot throw but crawls slowly to a pad if one is in reach; without a pad or a battery it stands still.",
          "Below a quarter of its battery it goes to the nearest free, powered **Charging Pad** within 48 blocks by itself, charges at up to 20 power per second and returns to its order. It lands while charging and hovers again when full. The window says \"(No charging pad found)\" when there is none.",
          "A hurt bot goes there too whenever it sees nothing to fight, and heals 1 health per second. The pad costs 1 more power per second while a bot uses it.",
          "One pad serves one bot at a time. The others wait beside it, and a finished bot makes way for one that needs it.",
          "40 health. At 0 it drops as a **Broken Sentry Bot** with its battery and list; the Bot Station repairs it."
        ] },
        { shots: [ { img: "img/shots/redalert/sentry.jpg", cap: "A Sentry Bot with a Charging Pad (left) and a Bot Station (right)" } ] },
        { p: "**Bot Station:** builds and repairs bots on a powered network, 10 seconds and 1 power per second. The parts may lie anywhere in its grid." },
        { shots: [ { img: "img/shots/redalert/botstation.jpg", cap: "The Bot Station window: pick a bot, put the parts anywhere in the grid" } ] },
        { table: { head: ["What", "Recipe"], rows: [
          ["Bot Station (crafting table)", "Iron ingot, redstone dust, iron ingot / power wire, crafting table, power wire / iron ingot, redstone dust, iron ingot"],
          ["Charging Pad (crafting table)", "Three iron ingots / three power wire / three stone"],
          ["Sentry Bot (Bot Station)", "2 snow blocks, 1 carved pumpkin, 2 iron ingots, 2 redstone dust, 4 cobblestone"],
          ["Repair (Bot Station)", "Broken Sentry Bot and 2 iron ingots"],
          ["Sentry Cart (crafting table, shapeless)", "Minecart, carved pumpkin, iron ingot, redstone dust"]
        ] } },
        { h: "Sentry Cart" },
        { p: "The sentry robot riding the rails like a red cart. Place it on a rail, right-click it, put a cart battery into it and choose what it attacks (the same list as the Sentry Bot). It rides like any red cart and throws rocks at everything on its list while it has charge, 1 power per rock; a powered Station Rail charges it. Only its owner can open it or take it back (sneak and punch), and nothing can hurt it." },
        { p: "**Traffic:** red carts and the Sentry Cart keep a gap to the cart ahead and slow down smoothly, and wait behind one that has stopped. When two meet head-on, the one with more charge turns the other around." },
        { p: "**Look:** the **Red Alert** screen (HQ button or /redalert, operators only) switches the Sentry Cart between the hovering robot and a plain red cart. It works the same either way, and the choice is per world." }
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
