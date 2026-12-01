"""Generates the uikit textures (original art, drawn here with a seeded noise; no third-party or Minecraft assets).
Run:  python3 -I tools/make_ui_textures.py     -> mods/uikit/textures/uikit_*.png (16x16, 9-slice with a 4 px middle border)
All colours are in one table so a theme change = edit the table and rerun."""
import os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'mods', 'uikit', 'textures')
S = 16

def bevel(fill, light, dark, outer, noise=7, seed=1, glow=None):
    rnd = random.Random(seed)
    px = []
    for y in range(S):
        row = []
        for x in range(S):
            edge = min(x, y, S - 1 - x, S - 1 - y)
            if edge == 0:
                c = outer
            elif edge <= 2:
                # top/left light, bottom/right dark; corners go to the dark side so the frame reads as raised
                if (y <= 2 and y <= x and y < S - 1 - x) or (x <= 2 and x < y and x < S - 1 - y):
                    c = light
                else:
                    c = dark
                if y > S - 4 and x < 3: c = dark
            else:
                n = rnd.randint(-noise, noise)
                c = tuple(max(0, min(255, fill[i] + n)) for i in range(3))
            row.append(tuple(c) + (255,))
        px.append(row)
    return px

def panel(fill, border):
    px = []
    for y in range(S):
        row = []
        for x in range(S):
            edge = min(x, y, S - 1 - x, S - 1 - y)
            row.append(border if edge == 0 else fill)
        px.append(row)
    return px

def field(fill, border):
    px = []
    for y in range(S):
        row = []
        for x in range(S):
            edge = min(x, y, S - 1 - x, S - 1 - y)
            row.append(border if edge == 0 else fill)
        px.append(row)
    return px

THEME = {
    'button':          dict(fill=(118, 118, 118), light=(176, 176, 176), dark=(72, 72, 72), outer=(18, 18, 18), seed=1),
    'button_hover':    dict(fill=(134, 138, 156), light=(196, 200, 222), dark=(84, 86, 102), outer=(18, 18, 18), seed=2),
    'button_pressed':  dict(fill=(98, 98, 98), light=(66, 66, 66), dark=(150, 150, 150), outer=(18, 18, 18), seed=3),
    'button_disabled': dict(fill=(58, 58, 58), light=(84, 84, 84), dark=(40, 40, 40), outer=(18, 18, 18), seed=4, noise=3),
}

os.makedirs(OUT, exist_ok=True)
for name, kw in THEME.items():
    pnglib.write(os.path.join(OUT, 'uikit_%s.png' % name), S, S, bevel(**kw))
pnglib.write(os.path.join(OUT, 'uikit_panel.png'), S, S, panel((0, 0, 0, 70), (150, 150, 150, 200)))
pnglib.write(os.path.join(OUT, 'uikit_panel_solid.png'), S, S, panel((24, 24, 28, 238), (150, 150, 150, 255)))
pnglib.write(os.path.join(OUT, 'uikit_field.png'), S, S, field((0, 0, 0, 255), (160, 160, 160, 255)))

def slot(n, fill, dark, light, outer, seed=9, noise=3):
    """Inventory slot (our own art for Mineclonia's mcl_formspec_itemslot.png, 74x74): dark inset, shadow top/left, highlight bottom/right."""
    rnd = random.Random(seed)
    px = []
    for y in range(n):
        row = []
        for x in range(n):
            edge = min(x, y, n - 1 - x, n - 1 - y)
            if edge == 0: c = outer
            elif edge <= 2: c = dark if (x < n / 2 and y < n / 2) or (x <= y and x < n - 1 - y) and (y < n / 2 or x < n / 2) and x < n / 2 or (y < n / 2 and y < x and y < n - 1 - x) else light
            else:
                k = rnd.randint(-noise, noise); c = tuple(max(0, min(255, fill[i] + k)) for i in range(3))
            row.append(tuple(c) + (255,))
        px.append(row)
    return px

pnglib.write(os.path.join(OUT, 'mcl_formspec_itemslot.png'), 74, 74, slot(74, (30, 30, 34), (6, 6, 8), (78, 78, 86), (12, 12, 14)))
# player preview frame in Mineclonia's inventory (42x42, drawn as 9-slice): same dark inset
pnglib.write(os.path.join(OUT, 'mcl_inventory_background9.png'), 42, 42, slot(42, (14, 14, 18), (6, 6, 8), (78, 78, 86), (12, 12, 14), seed=10))
# empty armor-slot icons: Mineclonia draws them as black outlines (invisible on dark slots); recolour the alpha shape to light gray
MCL = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'reference', 'mineclonia', 'mods', 'HUD', 'mcl_inventory', 'textures')
if os.path.isdir(MCL):
    for part in ('helmet', 'chestplate', 'leggings', 'boots', 'shield'):
        n = 'mcl_inventory_empty_armor_slot_%s.png' % part
        w, h, px = pnglib.read(os.path.join(MCL, n))
        key = all(p[3] == 255 for row in px for p in row)  # leggings is a colour-key PNG (no alpha): black = transparent
        pnglib.write(os.path.join(OUT, n), w, h, [[(120, 120, 130, 0 if key and (r, g, b) == (0, 0, 0) else a) for (r, g, b, a) in row] for row in px])
# Mineclonia's light creative-inventory panel and tabs: same shapes, grays mapped to our dark scale (panel/active tab = 24, inactive tab darker)
HUD = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'reference', 'mineclonia', 'mods', 'HUD')
for sub, n in (('mcl_base_textures', 'mcl_base_textures_background9.png'), ('mcl_inventory', 'crafting_creative_active.png'), ('mcl_inventory', 'crafting_creative_inactive.png'),
               ('mcl_inventory', 'crafting_creative_active_down.png'), ('mcl_inventory', 'crafting_creative_inactive_down.png')):
    f = os.path.join(HUD, sub, 'textures', n)
    if os.path.exists(f):
        w, h, px = pnglib.read(f)
        def dk(v): return int(4 + (v / 255.0) ** 2 * 30)
        pnglib.write(os.path.join(OUT, n), w, h, [[(dk(r), dk(g), dk(b) + 4, a) for (r, g, b, a) in row] for row in px])
# creative trash slot: the pink/white slot becomes dimmer (same shape, colours x0.5)
f = os.path.join(HUD, 'mcl_inventory', 'textures', 'crafting_creative_trash.png')
if os.path.exists(f):
    w, h, px = pnglib.read(f)
    pnglib.write(os.path.join(OUT, 'crafting_creative_trash.png'), w, h, [[(r // 2, g // 2, b // 2, a) for (r, g, b, a) in row] for row in px])
print('wrote', sorted(os.listdir(OUT)))
