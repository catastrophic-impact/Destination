# Patches (Mineclonia and Luanti)

Two patch sets use the same workflow: `patches/mineclonia/` and `patches/luanti/`, each against its pristine clone in `local/reference/<project>` (a local, git-ignored dev clone).
**vendor/mineclonia and vendor/luanti are committed snapshots of the pinned commits** (git archive, without upstream's dev files). `tools/build_game.sh` and `tools/build_luanti.sh` build from vendor/ only (no network except LuaJIT). After moving a BASE: refresh the vendor folder with `git -C local/reference/<project> archive <commit> | tar -x -C vendor/<project>` (delete the old folder first) in the same commit. Then delete upstream CI files (`vendor/luanti/.github/`, `vendor/luanti/.gitlab-ci.yml`; this project uses no workflows).
Add the project name to the commands below (default mineclonia): `lt patchwork luanti`, `lt mkpatch <name> luanti`, `lt upstream luanti`.
BASE: `patches/BASE.txt` (mineclonia), `patches/luanti/BASE.txt` (luanti). After pulling upstream run `lt upstream <project>`: it lists changed upstream files and the ones our patches touch (conflict candidates).
Luanti rules: new code in NEW files, hooks in existing files stay tiny, every feature behind a setting that defaults to off. Reference clone: Luanti 5.18.1 (d4692a5, pin in patches/luanti/BASE.txt).

## Mineclonia

Rule of thumb, in order of preference:
1. **Wrap it from our own mod** (as Tameful/Populations do). Survives upstream updates.
2. **Ship a missing asset in `mods/luanti_fixes`** (textures are global; no patch needed).
3. **Patch Mineclonia** only when 1 and 2 cannot work. Patches live here as plain `-p1` diffs.

`local/reference/mineclonia` is a pristine git clone: never edit it. `lt sync` copies it and applies `patches/mineclonia/*.patch` in name order.
`patches/BASE.txt` = the upstream commit the patches were last checked against; `lt sync` warns when `local/reference/mineclonia` moved.

## Make a patch
    lt patchwork            # local/tmp/mc_work = pristine + existing patches (local/tmp/mc_base = untouched copy)
    ...edit files under local/tmp/mc_work...
    lt mkpatch short-name   # writes patches/mineclonia/NNNN-short-name.patch
Each patch file starts with a comment-free diff; describe WHY in the list below.

## Update Mineclonia upstream
    git -C local/reference/mineclonia pull
    lt sync                 # a failing patch is named; fix it with lt patchwork (apply the others, redo the failed change), delete the old one, lt mkpatch again
When all patches apply and tests pass, `BASE.txt` is refreshed by the next `lt mkpatch` (or write the new HEAD by hand).

The complete list of everything our mods wrap, override or depend on in Mineclonia (and what to re-check after an upstream update) is **MINECLONIA_CHANGES.md** in this folder: keep it current.

## Patch list (why each exists)
- luanti/0001-chat-bottom-left: the recent chat is drawn in the bottom left corner (like Minecraft) at a fraction of the window width instead of across the top. Settings chat_bottom_left (default true in our build), chat_width_percent (40), chat_bottom_margin (100 px). Touches client/gameui.cpp/.h, defaultsettings.cpp, builtin/settingtypes.txt.
- luanti/0003-live-cameras: live camera screens (Red Alert). An object texture "[livecam:x,y,z:yaw:pitch:fov:size:rate:range" is a second view of the world drawn by the client into a texture (one camera per frame, only while a screen is within 32 nodes; a new angle updates the same render target). Server: player:set_camera_views() sends the map blocks and objects of those views (standard packets). A client that can draw it adds " livecam" to its version string. Setting live_cameras (default true in our build). New files client/livecam.cpp/.h; hooks in client.cpp, clientmap.cpp/.h, content_cao.cpp/.h, game.cpp, l_object.cpp/.h, activeobjectmgr.cpp/.h, clientiface.cpp, player_sao.cpp/.h, serverenvironment.cpp, defaultsettings.cpp, settingtypes.txt, doc/lua_api.md.
- luanti/0002-camera-transient-textures: images given to objects as text ("[png:", e.g. a live camera picture) get textures owned by the object and freed when replaced; stock Luanti keeps every one until the player leaves the world. Setting transient_png_textures (default true in our build). Not used for mesh visuals. Touches client/content_cao.cpp/.h, client/texturesource.cpp/.h, defaultsettings.cpp, builtin/settingtypes.txt.
- luanti/0004-shadow-object-distance: mobs, items and other objects cast dynamic shadows only within shadow_object_distance (new setting, default 40 nodes); stock Luanti redraws every visible one each frame at any distance, which causes frame drops in busy places. The wielded item always casts. Touches client/shadows/dynamicshadowsrender.cpp/.h, defaultsettings.cpp, builtin/settingtypes.txt.

## Fixes that are NOT patches (live in our own mods, so a Mineclonia update does not undo them)
- `mods/luanti_fixes/textures/mcl_poplar_poplar_shelf.png`: upstream (checked at BASE 238f5bc) references this texture but does not ship it, which prints a red
  "Could not load image" error at the top of the client. After every upstream update: `grep -rn poplar_shelf local/reference/mineclonia/mods` and look for the file; if upstream ships it,
  delete ours. If upstream ever ships the same file name, nothing breaks (same global name); just remove ours to avoid the duplicate.
  Any new red "Could not load image" line after an update = a new missing texture: add it to luanti_fixes the same way (tools/pnglib.py can recolor a similar texture).
