# Destination

## [Read the Destination wiki](https://catastrophic-impact.github.io/Destination/wiki/)
Every mod, item, recipe, command and setting explained, with pictures: Red Alert, dungeons, pets, bees, villagers and more. The same wiki is built into the launcher's **Wiki** tab and works offline.

**Version 1.1.1** · Linux x86_64 (including Steam Deck)

Destination is a Luanti game: [Mineclonia](https://codeberg.org/mineclonia/mineclonia) with our own mods built in, plus a portable launcher to install and run it.
It starts from a Minecraft-like base and changes it over time with its own features: dungeons, dimensions, bees, pets, villagers as people, Creative, Survival and Hardcore worlds and more.

Repository: <https://github.com/catastrophic-impact/Destination>

Fan project; not affiliated with Mojang AB or Microsoft, and it contains no Minecraft assets.

## What is in here

### The game (`mods/`, built by `tools/build_game.sh`)
Destination = Mineclonia (unchanged, at the commit in `patches/BASE.txt`) + `patches/mineclonia/*.patch` (none today) + the mods in `mods/` as the modpack `DESTINATION` + a `game.conf`. The mods are part of the game: nothing to install separately; some are world features you can choose when creating a world. Each folder in `mods/` has its own `mod.conf` and a `version` line; `uikit` is the shared UI library.

| Mod | What it does |
| --- | --- |
| `redalert` | **Red Alert**: redstone signals, power lets things act. Doors and pistons pay when they move, lamps while lit; a lever, button or pressure plate worked by hand makes a little power of its own. Batteries, coal and solar generators, orange power wire for floors, walls and ceilings, Power Frames and Junctions, grinder, powered furnace, Power Hopper, Wood and Station Rails, cart batteries (copper to netherite) and a Chest Cart. A Bot Station builds a rail-riding robot whose job is the item you give it: nothing = picks up items, axe = forestry, hoe = farming, pickaxe = tunnels, bow or crossbow = guard (no arrows needed). Bots start working once they have stopped at a powered Station Rail, and unload there into hoppers or chests. A Power Station charges powered tools and armour, and power bows shoot bolts. Security Cameras and Monitors: a truly live picture (needs the bundled engine), monitors that join into 2x2 screens, aiming, swivel and zoom from the monitor, and cameras up to 200 blocks away. A world feature, on by default and fixed when the world is created. |
| `dungeoneer` | Linear dungeons in their own dimension: a portal and keys (tiers 1-6), nine dungeon types, monsters placed by hand, a boss with abilities, loot chests and automatic clean-up. |
| `legendary` | God-themed legendary gear with special effects, found in dungeons or struck by lightning. |
| `medieval_weapons` | **Medieval Weapons**: nine weapon types (saber, rapier, dagger, spear, pike, battle axe, mace, halberd, great sword) in six materials, found only as dungeon loot. The great sword sweeps and the mace knocks enemies back. |
| `multiversatile` | Extra dimensions as bands of heights in the one map, with height limits, per-player sky and light, travel with return points and reusable areas. A library for other mods. |
| `tameful` | Tame almost any animal with a lead. Pets follow, stay, can be ridden and are kept in a roster. |
| `populations` | Villagers become named men and women with skins, families, health and the will to fight back, and they keep some personal space. |
| `bees` | Natural and crafted hives, bees that fly home, get angry and sting, hive breaking and harvesting. |
| `spawnmanager` | **Spawn Manager**: a higher limit for land animals (14 instead of 10) and a separate small limit (3) for rare ones such as wild bees. Changeable in `minetest.conf`. |
| `mobcrate` | Pack a mob into an item and let the same mob out somewhere else. |
| `skindependence` | Any skin and cape from files on your computer, with no account and no uploading. |
| `identifiable` | A small panel naming what you look at, with health, harvest info, light level and more. Hold Z to zoom. |
| `wavematrix` | A music player: bundled tracks plus your own `.ogg` files. |
| `effects` | Small visual and sound effects such as water splashes, each with its own switch (off by default). |
| `conflictresolution` | PvP on or off, and protection for tamed animals. |
| `nosleep` | **No Sleep**: beds set your respawn point at any time of day but you never sleep (straw beds included), so the night has to be survived. The world owner can allow sleeping again (`/nosleep`). A world feature. |
| `immersive_survival` | **Immersive Survival**: nights and caves are nearly black, light sources you hold light your way, bone meal no longer grows plants, you heal at any hunger above zero but are slow at zero hunger, plus new recipes (string, wool, leather, arrows, quartz) and feathers from chickens. A world feature. |
| `peaceandquiet` | **Peace and Quiet**: hides the advancement popups and their sound; you still earn the advancement. Each player chooses (`/peaceandquiet`, hidden by default). A world feature. |
| `hq` | One screen for the mods (`/hq`): game mode, time and weather, your own command shortcuts, village finder and inventory buttons. |
| `uikit` | The shared dark UI theme; players style the screens in `/uikit`. |
| `luanti_fixes` | Fixes for upstream Mineclonia problems, the per-player game mode and the world feature switches. |

The wiki (open it from the launcher's Wiki tab) is in `wiki/`.

#### Game modes: Creative, Survival and Hardcore
- A world is created as Creative, Survival or Hardcore (`game_mode` in world.mt). The choice is fixed: a Survival or Hardcore world can never become Creative, while a Creative world lets every player switch to Survival and back in the game. Worlds from before count as Creative if their creative_mode was on, else Survival. In Survival and Hardcore worlds Creative is never available. In a Creative world the switch is in the HQ screen (Game mode button) or `/gamemode`.
- **Hardcore** = Survival with permanent death: a dead player becomes a spectator for good (flies, invisible, no damage, no interaction, mobs ignore them). In single player the death screen also offers **Delete world**; the game writes a marker file and the launcher deletes the world after Luanti has closed it (and at every launcher start).
- **Creative** = Mineclonia's creative rules (items, instant breaking, no hunger) plus these privileges: `fly`, `fast`, `noclip`, `teleport`, `bring`, `give`, `maphack`, `settime`, `weather_manager`, `debug`. **Survival** takes them away. `/grant` and `/revoke` cannot change those ten, so the mode always tells the truth.
- Gameplay commands such as `/xp`, `/effect`, `/kill` and `/gamemode` need Creative mode, not the `server` privilege. Maintenance commands (`/shutdown`, `/set`, `/clearobjects`, ...) still need `server`.
- `/op <name>` and `/deop <name>` hand out or take back the moderator privileges (`server`, `kick`, `ban`, `password`, `rollback`); they need the `privs` privilege (the world owner).
- In a Creative world in single player the world decides the mode every time you join. On a multiplayer server the stored mode is kept.

### Launcher (`launcher_rs/`)
The launcher is written in Rust (Slint, software rendering): one small file with its font inside, no GPU or video-driver dependence, nothing to install. It is portable: settings live in a `launcher-data` folder next to the program, never in your home folder.
- **Game box** (top right): pick the current game, like Luanti's main menu; the worlds and mods shown are that game's.
- **Play**: start Luanti or a world; create (Default or Flat, in Survival, Creative or Hardcore mode, with a texture pack and the game's features) and delete worlds. Worlds show when they were last played. The mode is chosen when the world is created and shown next to its name. A Survival or Hardcore world can never become Creative; a Creative world lets players switch between Creative and Survival in the game. The launcher also deletes Hardcore worlds whose player chose Delete world, once Luanti has closed them. It offers to install or update Destination when a newer release sits beside the launcher (a copy you changed yourself is never overwritten without asking).
- **Mods**: for games that need extra mods: what is switched on for the selected world, grouped into your own categories (everything else is in "Other") with Enable all / Disable all per category. Mods a game already contains are not listed. Switching a mod on also switches on what it needs.
- **Get more**: search, install, update and remove mods, games and texture packs from content.luanti.org. When ContentDB cannot be reached the tab says so. Family friendly changes are built in and always on.
- **Settings**: the Luanti folder, your games, and the skin, cape and Wave Matrix music folders (drag and drop).

Texture packs: Destination comes with the REFI Textures pack. Each world remembers its pack (default textures or REFI, or one you installed from ContentDB) and you can change it in World settings before the next start.

The launcher only goes online when you press a button (Check for updates, Search, Install), plus one small start-up check that lets the Get more tab say when it is offline. Updating Destination itself means putting a newer release folder beside the launcher. The **Wiki** tab opens the HTML wiki in your system browser.

### Developer tooling
- `tools/build_game.sh <dest>`: builds the game (needs only `sh`, `git` and `tar`; fetches Mineclonia when `local/reference/mineclonia` is missing).
- `tools/lt`: the dev tool: `lt buildgame`, `lt sync`, `lt test <mod>` (real server and client), `lt single <mod>` (starts like the launcher does), `lt shots` (screenshots). Set `LT_GAME=destination` to run against the built game.
- `tools/make_villager_skins.py`: generates the villager skins (`generate`, or `preview OUT.png [boy|girl]`).
- `tests/`: test and probe mods.
- `patches/`: patch sets for upstream games (Mineclonia: none today; Luanti: the recent chat in the bottom left corner, freeing of replaced object pictures, and live camera screens) and **`patches/MINECLONIA_CHANGES.md`**, the list of every place our mods wrap, override or depend on Mineclonia internals, with a checklist for after each upstream update. Keep it current.

## Playing
1. Download the release and unzip it anywhere you can write to.
2. Start `destination-launcher` (make it executable first if needed: `chmod +x destination-launcher`). It needs nothing else installed.
3. The launcher installs Destination the first time it starts (or offers it on the **Play** tab).
4. Create a world on the **Play** tab and press **Play** (choose Survival, Creative or Hardcore when you create it; Creative worlds can switch to Survival in the game, Survival and Hardcore worlds can never become Creative).

Luanti is included. Everything, including worlds and settings, stays inside the unzipped folder.

## Building: `install.sh`
`./install.sh` sets up the build environment and builds everything. It needs `distrobox` and `podman` (or docker) on the host.

```
./install.sh            # everything below
./install.sh setup      # only the box and the build libraries
./install.sh rust       # only the launcher (tests + build)
./install.sh engine     # only our Luanti engine -> local/release/luanti (first build takes a while)
./install.sh release    # only collect local/release/ from the last build
```

What it does:
1. **Box**: creates a distrobox called `luanti-box` (Ubuntu 22.04) with its **own home folder** `~/boxes/luanti-box`, so nothing is written to your real home. An existing box is reused. Override with `LUANTI_BOX=<name>` and `LUANTI_BOX_HOME=<dir>`.
2. **Tools**: installs the build libraries with apt inside the box and Rust (via rustup) into the box home.
3. **Launcher**: runs the launcher tests and builds `launcher_rs/`, producing `local/release/destination-launcher`.
4. **Engine**: `tools/build_luanti.sh` builds our own Luanti (the pinned upstream version plus `patches/luanti/`) as a portable, run-in-place Linux build into `local/release/luanti`. The launcher runs only this engine.
5. **Release**: builds the game and collects a portable `local/release/` folder with `destination-launcher`, `luanti/`, `games/destination`, `LICENSE`, `CREDITS.md` and a short `README.txt`. `local/release/` is not committed.

Then `sh tools/make_dist.sh <version>` collects the publishable folder `local/dist/Destination/` (and a zip) from `local/release/`, leaving out worlds, settings and other personal files. The version is an argument.

It is safe to run again. The launcher is x86_64 Linux.

Build the launcher by hand: `cd launcher_rs && cargo build --release`. Build only the game: `tools/build_game.sh <folder>/games/destination`.

## License
GPL-3.0-or-later, with exceptions: the music (all rights reserved, project-only), the villager skins and one texture (CC BY-SA, derived from Mineclonia's skin layers and textures), the bee model, textures and sounds (CC BY-SA 4.0, see `CREDITS.md`) and MIT-licensed code in four mods (see the `LICENSE` file in each). Mineclonia is GPL-3.0. See `CREDITS.md` and `LICENSE`.
