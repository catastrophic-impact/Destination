# Destination

Destination is a Luanti game: [Mineclonia](https://codeberg.org/mineclonia/mineclonia) with our own mods built in, plus a portable launcher to install and run it.
It starts from a Minecraft-like base and changes it over time with its own features: dungeons, dimensions, bees, pets, villagers as people, a per-player Creative/Survival mode and more.

Repository: <https://github.com/catastrophic-impact/Destination>

Fan project; not affiliated with Mojang AB or Microsoft, and it contains no Minecraft assets.

## What is in here

### The game (`mods/`, built by `tools/build_game.sh`)
Destination = Mineclonia (unchanged, at the commit in `patches/BASE.txt`) + `patches/mineclonia/*.patch` (none today) + the mods in `mods/` as the modpack `DESTINATION` + a `game.conf`. The mods are part of the game: nothing to switch on or off. Each folder in `mods/` has its own `mod.conf` and a `version` line; `uikit` is the shared UI library.

| Mod | What it does |
| --- | --- |
| `uikit` | Shared dark UI theme and helpers for our screens. Players pick background, panels, text colour and size in `/uikit`, and can also style other mods' screens (including Mineclonia's inventory) with the same look. |
| `hq` | One place for mod screens (`/hq`): a Game mode dropdown (Creative / Survival), quick time and weather buttons, your own command shortcuts, village finder, and mini buttons in the inventory. |
| `tameful` | Tame almost any animal with a lead. Pets follow, stay, can be ridden, and are kept in a roster. |
| `populations` | Villagers become named men and women with skins, families, health and the will to fight back. At most six villagers crowd a bell at once and villagers keep some personal space. Skins are generated from Mineclonia's skin layers. |
| `bees` | Hives (crafted and natural), bees that fly home, leash and backtrack, get angry and sting, and hive breaking and harvesting. |
| `identifiable` | A small panel naming the block, creature, player or item you look at, with health, harvest info, light level and more. Starts centred at the top of the screen. Hold Z to zoom. |
| `mobcrate` | Pack a mob into an item and let the same mob out somewhere else. |
| `nosleep` | Beds set your respawn point but you never sleep; the night has to be survived. |
| `conflictresolution` | PvP on/off and protection for tamed animals. |
| `peaceandquiet` | Hides advancement popups. |
| `wavematrix` | Your own music player: bundled tracks plus your own `.ogg` files, with a progress bar that also fills during the pause between songs. |
| `multiversatile` | Dimensions for Mineclonia: its Overworld, Nether and End plus new ones as bands of heights in the one map, with Minecraft-style height limits (no building past the top, death far out of bounds), per-player sky and light, travel with return points, and reusable areas for throwaway worlds. A library for other mods. |
| `dungeoneer` | Random castle dungeons built on demand in their own dimension: a portal and keys (tiers I-IV), monsters placed by hand, a boss with abilities, a sealed loot chest, and automatic clean-up. |
| `luanti_fixes` | Fixes for upstream Mineclonia problems (a missing texture, plants dropping items when water floods a fresh cave, new players start as the boy character) and the game mode rules below. |

The wiki (open it from the launcher's Wiki tab) is in `wiki/`.

#### Game mode: Creative and Survival per player
- Every player has their own mode, switched in the HQ screen (Game mode dropdown) or with `/gamemode`. It works in any world, whether or not the world was started with Creative.
- **Creative** = Mineclonia's creative rules (items, instant breaking, no hunger) plus these privileges: `fly`, `fast`, `noclip`, `teleport`, `bring`, `give`, `maphack`, `settime`, `weather_manager`, `debug`. **Survival** takes them away. `/grant` and `/revoke` cannot change those ten, so the mode always tells the truth.
- Gameplay commands such as `/xp`, `/effect`, `/kill` and `/gamemode` need Creative mode, not the `server` privilege. Maintenance commands (`/shutdown`, `/set`, `/clearobjects`, ...) still need `server`.
- `/op <name>` and `/deop <name>` hand out or take back the moderator privileges (`server`, `kick`, `ban`, `password`, `rollback`); they need the `privs` privilege (the world owner).
- In singleplayer the launcher's Creative checkbox decides the mode every time you join. On a multiplayer server the stored mode is kept and the world's Creative setting only decides the mode of new players.

### Launcher (`launcher/`)
The Luanti Launcher (Electron), portable: settings live in a `launcher-data` folder next to the program, never in your home folder.
- **Game box** (top right): pick the current game, like Luanti's main menu; the worlds and mods shown are that game's.
- **Play**: start Luanti or a world; create (Default or Flat) and delete worlds. New worlds start in the current game. A Creative mode checkbox next to Play is chosen at every start (saved in the world, and copied into Luanti's settings the way its own menu does, so it really takes effect).
- **Games**: the installed games. Destination comes with the launcher in the `games/destination` folder beside it and is installed or updated here; a copy you changed yourself is never overwritten without asking.
- **Mods**: for games that need extra mods: what is switched on for the selected world, grouped into your own categories (everything else is in "Other") with Enable all / Disable all per category. Mods a game already contains are not listed. Switching a mod on also switches on what it needs.
- **ContentDB**: search, install, update and remove mods, games and texture packs from content.luanti.org. The tab only appears if ContentDB answers a single small request at start. Family friendly changes are built in and always on.
- **Folders**: music for Wave Matrix (drag and drop) and per-world skin and cape folders.
- **Settings**: Luanti data folder and launch command.

The launcher only goes online when you press a button (Check for updates, Search, Install), plus the one start-up check that decides whether the ContentDB tab is shown. Updating Destination itself means putting a newer release folder beside the launcher.

### Developer tooling
- `tools/build_game.sh <dest>`: builds the game (needs only `sh`, `git` and `tar`; fetches Mineclonia when `reference/mineclonia` is missing).
- `tools/lt`: the dev tool: `lt buildgame`, `lt sync`, `lt test <mod>` (real server and client), `lt single <mod>` (starts like the launcher does), `lt shots` (screenshots). Set `LT_GAME=destination` to run against the built game.
- `tools/make_villager_skins.py`: generates the villager skins (`generate`, or `preview OUT.png [boy|girl]`).
- `tests/`: test and probe mods.
- `patches/`: patch sets for upstream games (none today) and **`patches/MINECLONIA_CHANGES.md`**, the list of every place our mods wrap, override or depend on Mineclonia internals, with a checklist for after each upstream update. Keep it current.
- `tui_launcher/`: an older terminal launcher, not maintained.

## Playing
Download or build the release folder, start the AppImage, open the **Games** tab and install Destination, then create a world on the **Play** tab (tick Creative if you want to start in creative). The game targets Luanti 5.10 or newer.

## Building: `install.sh`
`./install.sh` sets up the build environment and builds everything. It needs `distrobox` and `podman` (or docker) on the host.

```
./install.sh            # everything below
./install.sh setup      # only the box, tools and npm install
./install.sh build      # only tests + AppImage
./install.sh engine     # only our Luanti engine -> release/luanti (first build takes a while)
./install.sh release    # only collect release/ from the last build
```

What it does:
1. **Box**: creates a distrobox called `luanti-box` (Ubuntu 22.04) with its **own home folder** `~/boxes/luanti-box`, so nothing is written to your real home. An existing box is reused. Override with `LUANTI_BOX=<name>` and `LUANTI_BOX_HOME=<dir>`.
2. **Tools**: installs the build libraries with apt inside the box and Node 20.18.1 into the box home (checked against the published sha256), then runs `npm install` in `launcher/`.
3. **Build**: runs the launcher tests and `npm run dist`, producing `release/LuantiLauncher-<version>-x86_64.AppImage`.
4. **Engine**: `tools/build_luanti.sh` builds our own Luanti (the pinned upstream version plus `patches/luanti/`) as a portable, run-in-place Linux build into `release/luanti`. The launcher runs only this engine.
5. **Release**: builds the game and collects a portable `release/` folder with the AppImage, `luanti/`, `games/destination`, `LICENSE`, `CREDITS.md` and a short `README.txt`. `release/` is not committed.

It is safe to run again. The AppImage is x86_64 Linux and needs libfuse2 on systems other than SteamOS.

Run the launcher from source instead: `cd launcher && npm install && npm start`. Build only the game: `tools/build_game.sh <folder>/games/destination`.

## License
GPL-3.0-or-later, with exceptions: the music (all rights reserved, project-only), the villager skins and one texture (CC BY-SA, derived from Mineclonia's skin layers and textures), the bee model, textures and sounds (CC BY-SA 4.0, see `CREDITS.md`) and MIT-licensed code in four mods (see the `LICENSE` file in each). Mineclonia is GPL-3.0. See `CREDITS.md` and `LICENSE`.
