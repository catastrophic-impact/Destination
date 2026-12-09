#!/usr/bin/env python3
"""Draws the original Red Alert textures (16x16) into mods/redalert/textures. Run: python3 -I tools/redalert_textures.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'mods', 'redalert', 'textures')
def img(fill): return [[fill for _ in range(16)] for _ in range(16)]
def rect(im, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1): im[y][x] = c
def border(im, c):
    rect(im, 0, 0, 15, 0, c); rect(im, 0, 15, 15, 15, c); rect(im, 0, 0, 0, 15, c); rect(im, 15, 0, 15, 15, c)
def save(name, im): pnglib.write(os.path.join(OUT, name + '.png'), 16, 16, im)
A = 255
DARK = (70, 12, 14, A); RED = (150, 24, 24, A); BRIGHT = (225, 50, 40, A); GLOW = (255, 150, 90, A); METAL = (96, 96, 104, A); METAL_D = (60, 60, 68, A); METAL_L = (140, 140, 150, A); BLACK = (20, 20, 24, A)
# battery
for lit in (0, 1):
    body = BRIGHT if lit else RED
    top = img(body); border(top, DARK); rect(top, 6, 6, 9, 9, METAL); rect(top, 7, 7, 8, 8, METAL_L)
    save('redalert_battery_top' + ('_c' if lit else ''), top)
    for lvl in range(11):
        s = img(body); border(s, DARK); rect(s, 4, 2, 11, 13, BLACK); rect(s, 5, 3, 10, 12, (40, 8, 10, A))
        rows = lvl  # the window has 10 rows (3..12), one per bar
        if rows: rect(s, 5, 13 - rows, 10, 12, GLOW if lit else BRIGHT)
        save('redalert_battery_side_%d%s' % (lvl, '_c' if lit else ''), s)
# generator (own look: grey iron box, red band, fire window)
top = img(METAL); border(top, METAL_D); rect(top, 4, 4, 11, 11, METAL_D); rect(top, 6, 6, 9, 9, RED); save('redalert_generator_top', top)
side = img(METAL); border(side, METAL_D); rect(side, 0, 6, 15, 8, RED); save('redalert_generator_side', side)
for on in (0, 1):
    f = img(METAL); border(f, METAL_D); rect(f, 0, 2, 15, 3, RED); rect(f, 3, 6, 12, 13, BLACK)
    if on: rect(f, 4, 9, 11, 13, (230, 120, 20, A)); rect(f, 6, 7, 9, 10, (255, 210, 80, A))
    save('redalert_generator_front_' + ('on' if on else 'off'), f)
# solar
top = img((40, 20, 30, A)); border(top, METAL)
for gx in (2, 9):
    for gy in (2, 9): rect(top, gx, gy, gx + 4, gy + 4, (170, 40, 50, A)); rect(top, gx + 1, gy + 1, gx + 2, gy + 2, (230, 90, 90, A))
save('redalert_solar_top', top)
side = img(METAL_D); rect(side, 0, 0, 15, 3, RED); save('redalert_solar_side', side)
# dusts (a pile on a transparent background)
def dust(name, base, light):
    im = [[(0, 0, 0, 0) for _ in range(16)] for _ in range(16)]
    rows = {7: (6, 9), 8: (5, 10), 9: (4, 11), 10: (3, 12), 11: (2, 13), 12: (2, 13), 13: (3, 12)}
    for y, (a, b) in rows.items():
        for x in range(a, b + 1): im[y][x] = base
    for (x, y) in ((6, 8), (9, 9), (5, 11), (10, 12), (7, 10), (8, 7)): im[y][x] = light
    save(name, im)
dust('redalert_dust_iron', (150, 130, 118, A), (205, 188, 176, A))
dust('redalert_dust_gold', (214, 170, 40, A), (255, 235, 130, A))
dust('redalert_dust_copper', (190, 100, 62, A), (120, 190, 150, A))
dust('redalert_flour', (222, 212, 188, A), (250, 246, 232, A))
# powered gear: a small bolt in the corner of the normal tool's picture
mark = img((0, 0, 0, 0))
for x, y in ((13, 9), (12, 10), (11, 11), (12, 11), (13, 11), (13, 12), (12, 13), (11, 14)): mark[y][x] = (255, 70, 50, A)
save('redalert_powered_mark', mark)
# the power bows' bolt: a bright streak along a red body
pnglib.write(os.path.join(OUT, 'redalert_bolt.png'), 8, 8, [[(255, 220, 195, A) if y in (3, 4) else (255, 105, 70, A) if y in (2, 5) else (230, 30, 25, A) for x in range(8)] for y in range(8)])
# power station: iron top with a socket, front with a red bolt
top = img(METAL); border(top, METAL_D); rect(top, 3, 3, 12, 12, METAL_D); rect(top, 6, 6, 9, 9, BRIGHT); rect(top, 7, 7, 8, 8, GLOW); save('redalert_station_top', top)
f = img(METAL_D); border(f, BLACK); rect(f, 3, 2, 12, 13, BLACK)
for x, y in ((9, 3), (8, 4), (8, 5), (7, 6), (6, 7), (7, 7), (8, 7), (9, 7), (8, 8), (7, 9), (7, 10), (6, 11)): rect(f, x, y, x + 1, y, BRIGHT)
rect(f, 0, 14, 15, 15, RED); save('redalert_station_front', f)
# grinder: grey box, toothed top, two gear marks on the front
top = img(METAL_D); border(top, BLACK)
for x in range(2, 14, 2): rect(top, x, 3, x, 12, METAL_L)
save('redalert_grinder_top', top)
side = img(METAL); border(side, METAL_D); rect(side, 0, 7, 15, 8, METAL_D); save('redalert_grinder_side', side)
for on in (0, 1):
    f = img(METAL); border(f, METAL_D); rect(f, 3, 3, 12, 12, BLACK)
    for x in range(4, 12, 2): rect(f, x, 5, x, 10, (200, 60, 50, A) if on else METAL_L)
    rect(f, 0, 14, 15, 15, RED); save('redalert_grinder_front_' + ('on' if on else 'off'), f)
# redstone furnace: dark box, red glowing window
top = img(METAL_D); border(top, BLACK); rect(top, 5, 5, 10, 10, RED); save('redalert_rsfurnace_top', top)
side = img(METAL_D); border(side, BLACK); rect(side, 0, 11, 15, 12, RED); save('redalert_rsfurnace_side', side)
for on in (0, 1):
    f = img(METAL_D); border(f, BLACK); rect(f, 2, 4, 13, 12, BLACK)
    rect(f, 3, 8, 12, 12, (255, 90, 50, A) if on else (90, 20, 20, A))
    if on: rect(f, 5, 6, 10, 9, (255, 200, 90, A))
    rect(f, 0, 14, 15, 15, RED); save('redalert_rsfurnace_front_' + ('on' if on else 'off'), f)
# auto crafter: iron box, 3x3 grid on top and front
def grid(f, cell):
    rect(f, 2, 2, 13, 13, BLACK)
    for gx in (3, 7, 11):
        for gy in (3, 7, 11): rect(f, gx, gy, gx + 1, gy + 1, cell)
top = img(METAL); border(top, METAL_D); grid(top, METAL_L); save('redalert_autocrafter_top', top)
side = img(METAL); border(side, METAL_D); rect(side, 0, 4, 15, 5, RED); rect(side, 0, 10, 15, 11, METAL_D); save('redalert_autocrafter_side', side)
for on in (0, 1):
    f = img(METAL); border(f, METAL_D); grid(f, BRIGHT if on else METAL_L); rect(f, 0, 15, 15, 15, RED)
    save('redalert_autocrafter_front_' + ('on' if on else 'off'), f)
# scuba helmet: a glass visor drawn over the metal helmet's icon (16x16) and over its worn picture (64x32, front of the head at 40..47 x 8..15)
FRAME = (35, 45, 55, A); GLASS = (120, 205, 235, A); SHINE = (225, 250, 255, A)
def visor(im, x0, y0, x1, y1):
    rect(im, x0, y0, x1, y1, FRAME); rect(im, x0 + 1, y0 + 1, x1 - 1, y1 - 1, GLASS)
    im[y0 + 1][x0 + 1] = SHINE
icon = img((0, 0, 0, 0)); visor(icon, 5, 7, 10, 10); save('redalert_scuba_icon', icon)
worn = [[(0, 0, 0, 0) for _ in range(64)] for _ in range(32)]
visor(worn, 41, 10, 46, 14); pnglib.write(os.path.join(OUT, 'redalert_scuba_worn.png'), 64, 32, worn)
# flashlights: a short tube pointing up and to the right, glass at its head, one colour per metal
for tier, base, light in (('copper', (180, 95, 60, A), (230, 140, 100, A)), ('iron', (150, 150, 158, A), (215, 215, 222, A)), ('gold', (200, 160, 35, A), (255, 225, 90, A)),
        ('diamond', (60, 170, 175, A), (140, 235, 235, A)), ('netherite', (62, 54, 58, A), (115, 100, 105, A))):
    im = img((0, 0, 0, 0))
    for i in range(7):  # the handle, bottom left to the middle
        x, y = 3 + i, 12 - i
        im[y][x] = light; im[y][x + 1] = base; im[y + 1][x] = base; im[y + 1][x + 1] = METAL_D
    rect(im, 9, 3, 12, 6, base); rect(im, 10, 2, 13, 5, light)  # the head
    rect(im, 11, 2, 13, 4, (200, 240, 255, A)); im[2][13] = (255, 255, 255, A)  # the lens
    im[9][7] = BRIGHT  # switch
    save('redalert_flashlight_' + tier, im)
# spotlight: a round lens on the front, vents at the back
def disc(f, r2, c):
    for y in range(16):
        for x in range(16):
            if (x - 7.5) ** 2 + (y - 7.5) ** 2 <= r2: f[y][x] = c
for on in (0, 1):
    f = img(METAL_D); border(f, BLACK); disc(f, 40, BLACK); disc(f, 28, (255, 235, 150, A) if on else (70, 90, 105, A)); disc(f, 8, (255, 255, 235, A) if on else (110, 140, 160, A))
    save('redalert_spotlight_front_' + ('on' if on else 'off'), f)
side = img(METAL); border(side, METAL_D); rect(side, 0, 7, 15, 8, RED); save('redalert_spotlight_side', side)
back = img(METAL); border(back, METAL_D)
for y in (4, 7, 10): rect(back, 4, y, 11, y + 1, BLACK)
save('redalert_spotlight_back', back)
# wood rails: same layout as a rail piece (grey pixels = the two rails, brown = sleepers), own colours: pale planks with a red-brown wooden rail
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'local', 'reference', 'mineclonia', 'mods', 'ENTITIES', 'mcl_minecarts', 'textures')
def woodrail(srcname, outname):
    w, h, px = pnglib.read(os.path.join(SRC, srcname + '.png'))
    out = []
    for y in range(16):
        row = []
        for x in range(16):
            p = px[y][x]
            if p[3] == 0: row.append((0, 0, 0, 0))
            elif p[0] == p[1] == p[2]:  # rail: dark red-brown wood, light edge on odd pixels
                v = (x * 3 + y * 5) % 3
                row.append([(120, 52, 40, A), (104, 44, 34, A), (138, 62, 46, A)][v])
            else:  # sleeper: pale plank
                v = (x * 7 + y * 3) % 3
                row.append([(196, 160, 104, A), (180, 146, 94, A), (208, 174, 118, A)][v])
        out.append(row)
    pnglib.write(os.path.join(OUT, outname + '.png'), 16, 16, out)
for a, b in (('default_rail', 'redalert_woodrail'), ('default_rail_curved', 'redalert_woodrail_curved'), ('default_rail_t_junction', 'redalert_woodrail_t_junction'), ('default_rail_crossing', 'redalert_woodrail_crossing')):
    woodrail(a, b)
# power hopper: Mineclonia hopper art (WTFPL) recoloured red
HOP = os.path.join(SRC, '..', '..', '..', 'ITEMS', 'mcl_hoppers', 'textures')
def red(p):
    if p[3] == 0: return p
    l = (p[0] + p[1] + p[2]) / 3.0
    return (min(255, int(l * 2.0)), int(l * 0.38), int(l * 0.38), p[3])
def load(n):
    return pnglib.read(os.path.join(HOP, n + '.png'))[2]
inside, top_, outside = load('mcl_hoppers_hopper_inside'), load('mcl_hoppers_hopper_top'), load('mcl_hoppers_hopper_outside')
funnel = [[red(top_[y][x] if top_[y][x][3] else inside[y][x]) for x in range(16)] for y in range(16)]
side = [[red(outside[y][x]) for x in range(16)] for y in range(16)]
pnglib.write(os.path.join(OUT, 'redalert_powerhopper_top.png'), 16, 16, funnel)
pnglib.write(os.path.join(OUT, 'redalert_powerhopper_side.png'), 16, 16, side)
item = load('mcl_hoppers_item')
pnglib.write(os.path.join(OUT, 'redalert_powerhopper_item.png'), 16, 16, [[red(item[y][x]) for x in range(16)] for y in range(16)])
# power wire: greyscale shapes (coloured by the palette: index 0 = dead dim orange, 1 = alive bright orange, 2 = alive highlight)
G1, G2, G3 = (255, 255, 255, A), (205, 205, 205, A), (150, 150, 150, A)
def blank(): return [[(0, 0, 0, 0) for _ in range(16)] for _ in range(16)]
dot = blank()
for (x0, y0, x1, y1) in ((5, 7, 10, 8), (6, 6, 9, 9)): rect(dot, x0, y0, x1, y1, G2)
rect(dot, 7, 7, 8, 8, G1)
pnglib.write(os.path.join(OUT, 'redalert_wire_dot.png'), 16, 16, dot)
line = blank()
for y in range(16):
    c = G1 if (y // 2) % 2 == 0 else G2  # braided look: light/dark pairs along the cable
    line[y][7] = c; line[y][8] = G3 if (y // 2) % 2 == 0 else c
pnglib.write(os.path.join(OUT, 'redalert_wire_line.png'), 16, 16, line)
pal = [[(255, 150, 20, A) for _ in range(16)] for _ in range(16)]
pal[0][0] = (92, 44, 12, A)    # dead
pal[0][1] = (255, 140, 10, A)  # alive
pal[0][2] = (255, 232, 40, A)  # alive but short of power (yellow)
pnglib.write(os.path.join(OUT, 'redalert_wire_palette.png'), 16, 16, pal)
# power frame / junction overlays (drawn over a base block texture with ^)
ORG, ORG_D = (255, 140, 10, A), (92, 44, 12, A)
plug = blank()
rect(plug, 5, 5, 10, 10, ORG_D); rect(plug, 6, 6, 9, 9, ORG); rect(plug, 7, 7, 8, 8, (255, 220, 120, A))
pnglib.write(os.path.join(OUT, 'redalert_plug.png'), 16, 16, plug)
for on in (0, 1):
    sig = blank()
    c = BRIGHT if on else RED
    for (x0, y0) in ((1, 1), (12, 1), (1, 12), (12, 12)): rect(sig, x0, y0, x0 + 2, y0 + 2, DARK); rect(sig, x0 + 1, y0 + 1, x0 + 1, y0 + 1, GLOW if on else c)
    pnglib.write(os.path.join(OUT, 'redalert_signal%s.png' % ('_on' if on else '')), 16, 16, sig)

# red carts: the load of the Forester Cart and the charge light. Only the top ~9 rows of a load side show above the cart rim.
BARK = (104, 74, 44, A); BARK_D = (70, 48, 28, A); WOOD = (188, 148, 92, A); RING = (140, 102, 60, A); GREEN = (60, 170, 70, A); GREEN_D = (30, 100, 42, A)
STEEL = (190, 195, 204, A); STEEL_D = (105, 110, 122, A); HANDLE = (222, 186, 120, A); WHITE = (240, 243, 248, A)
def axe(im, x, y):  # long vertical handle, short broad head to the left with a bright curved edge: 8 wide, 8 high
    rect(im, x + 5, y, x + 6, y + 7, HANDLE)
    rect(im, x + 2, y + 1, x + 4, y + 2, STEEL); rect(im, x + 1, y, x + 1, y + 3, STEEL); rect(im, x, y + 1, x, y + 3, WHITE); im[y][x + 1] = WHITE
    rect(im, x + 7, y + 1, x + 7, y + 2, STEEL_D)
s = img(BARK_D)
for ox, w in ((0, 5), (5, 6), (11, 5)):
    rect(s, ox, 11, ox + w - 1, 15, BARK); rect(s, ox + 1, 12, ox + w - 2, 14, WOOD); rect(s, ox + 2, 13, ox + w - 3, 13, RING)
rect(s, 0, 0, 15, 9, GREEN); rect(s, 0, 10, 15, 10, GREEN_D); rect(s, 3, 0, 12, 9, BLACK); axe(s, 4, 1)
save('redalert_cart_forester_side', s)
t = img(BARK)
for x in (0, 4, 8, 12, 15): rect(t, x, 0, x, 15, BARK_D)
for y in range(16):
    for x in range(16):
        r = ((x - 7.5) ** 2 + (y - 7.5) ** 2) ** 0.5
        if r <= 5.2 or (r <= 6.6 and (x + y) % 2 == 0): t[y][x] = STEEL
        if 3.2 < r <= 4.0: t[y][x] = STEEL_D
        if r <= 2.2: t[y][x] = GREEN
        if r <= 0.9: t[y][x] = BLACK
save('redalert_cart_forester_top', t)
CLEAR = (0, 0, 0, 0)
for name, c, hi in (('green', (60, 230, 80, A), (190, 255, 190, A)), ('yellow', (250, 205, 30, A), (255, 240, 160, A)), ('off', (45, 20, 20, A), (80, 45, 45, A))):
    l = [[CLEAR] * 64 for _ in range(32)]  # all four outer walls of the cart share pixels x 20..35, y 2..9
    rect(l, 26, 4, 29, 7, BLACK); rect(l, 27, 5, 28, 6, c); l[5][27] = hi
    pnglib.write(os.path.join(OUT, 'redalert_cart_light_%s.png' % name), 64, 32, l)
# item icon: red cart, green load with the axe
i = img(CLEAR)
rect(i, 3, 0, 12, 8, GREEN); rect(i, 4, 0, 11, 8, BLACK); axe(i, 4, 0)
rect(i, 1, 8, 14, 9, BRIGHT); rect(i, 2, 10, 13, 12, RED); rect(i, 2, 13, 13, 13, DARK); rect(i, 7, 10, 8, 11, (60, 230, 80, A))
rect(i, 3, 14, 4, 15, BLACK); rect(i, 11, 14, 12, 15, BLACK)
save('redalert_cart_forester_item', i)

# item icon of the Chest Cart: red cart carrying a chest
CHEST = (160, 110, 50, A); CHEST_D = (110, 70, 30, A); LATCH = (210, 210, 220, A)
i = img(CLEAR)
rect(i, 3, 1, 12, 8, CHEST_D); rect(i, 4, 2, 11, 8, CHEST); rect(i, 3, 4, 12, 4, CHEST_D); rect(i, 7, 4, 8, 6, LATCH)
rect(i, 1, 8, 14, 9, BRIGHT); rect(i, 2, 10, 13, 12, RED); rect(i, 2, 13, 13, 13, DARK); rect(i, 7, 10, 8, 11, (60, 230, 80, A))
rect(i, 3, 14, 4, 15, BLACK); rect(i, 11, 14, 12, 15, BLACK)
save('redalert_cart_chest_item', i)

# cart batteries: a small cell, the band and cap in the metal's colour, a red charge window
for tier, col, hi in (('copper', (190, 100, 62, A), (235, 150, 105, A)), ('iron', (200, 200, 208, A), (240, 240, 245, A)), ('gold', (240, 200, 50, A), (255, 240, 130, A)),
                      ('diamond', (70, 220, 215, A), (170, 255, 250, A)), ('netherite', (74, 62, 68, A), (120, 105, 112, A))):
    c = img(CLEAR)
    rect(c, 6, 1, 9, 2, col); rect(c, 4, 3, 11, 14, DARK); rect(c, 5, 4, 10, 13, BLACK)
    rect(c, 4, 3, 11, 4, col); rect(c, 4, 13, 11, 14, col); c[3][4] = hi; c[1][6] = hi
    rect(c, 6, 6, 9, 11, RED); rect(c, 7, 7, 8, 10, BRIGHT); c[7][7] = GLOW
    save('redalert_cell_' + tier, c)

# Harvest Cart: a load of wheat with a hoe, same cart as the Forester
WH = (214, 178, 62, A); WH_D = (150, 118, 34, A); WH_L = (240, 214, 110, A); SOIL = (96, 64, 40, A)
def hoe(im, x, y):  # vertical handle, a flat blade turned to the left at the top: 8 wide, 8 high
    rect(im, x + 5, y, x + 6, y + 7, HANDLE)
    rect(im, x + 1, y, x + 6, y + 1, STEEL); rect(im, x + 1, y + 2, x + 2, y + 3, STEEL); im[y][x + 1] = WHITE; rect(im, x + 3, y + 1, x + 6, y + 1, STEEL_D)
s = img(WH_D)
for ox, w in ((0, 5), (5, 6), (11, 5)):
    rect(s, ox, 11, ox + w - 1, 15, WH); rect(s, ox + 1, 12, ox + w - 2, 14, WH_L); rect(s, ox + 2, 13, ox + w - 3, 13, WH_D)
rect(s, 0, 0, 15, 9, SOIL); rect(s, 0, 10, 15, 10, (60, 40, 24, A)); rect(s, 3, 0, 12, 9, BLACK); hoe(s, 4, 1)
save('redalert_cart_harvest_side', s)
t = img(WH)
for x in (0, 4, 8, 12, 15): rect(t, x, 0, x, 15, WH_D)
for y in range(16):
    for x in range(16):
        r = ((x - 7.5) ** 2 + (y - 7.5) ** 2) ** 0.5
        if r <= 5.2 or (r <= 6.6 and (x + y) % 2 == 0): t[y][x] = STEEL
        if 3.2 < r <= 4.0: t[y][x] = STEEL_D
        if r <= 2.2: t[y][x] = (230, 190, 60, A)
        if r <= 0.9: t[y][x] = BLACK
save('redalert_cart_harvest_top', t)
i = img(CLEAR)
rect(i, 3, 0, 12, 8, SOIL); rect(i, 4, 0, 11, 8, BLACK); hoe(i, 4, 0)
rect(i, 1, 8, 14, 9, BRIGHT); rect(i, 2, 10, 13, 12, RED); rect(i, 2, 13, 13, 13, DARK); rect(i, 7, 10, 8, 11, (60, 230, 80, A))
rect(i, 3, 14, 4, 15, BLACK); rect(i, 11, 14, 12, 15, BLACK)
save('redalert_cart_harvest_item', i)

# Mining Cart: a load of stone with a pickaxe
STONE = (128, 128, 134, A); STONE_D = (84, 84, 92, A); STONE_L = (170, 170, 176, A)
def pick(im, x, y):  # vertical handle, an arched head across the top: 8 wide, 8 high
    rect(im, x + 3, y + 1, x + 4, y + 7, HANDLE)
    rect(im, x + 1, y, x + 6, y, STEEL); rect(im, x, y + 1, x + 1, y + 2, STEEL); rect(im, x + 6, y + 1, x + 7, y + 2, STEEL)
    im[y][x + 1] = WHITE; im[y + 1][x] = WHITE; rect(im, x + 2, y + 1, x + 5, y + 1, STEEL_D)
s = img(STONE_D)
for ox, w in ((0, 5), (5, 6), (11, 5)):
    rect(s, ox, 11, ox + w - 1, 15, STONE); rect(s, ox + 1, 12, ox + w - 2, 14, STONE_L); rect(s, ox + 2, 13, ox + w - 3, 13, STONE_D)
rect(s, 0, 0, 15, 9, (50, 70, 110, A)); rect(s, 0, 10, 15, 10, (30, 44, 70, A)); rect(s, 3, 0, 12, 9, BLACK); pick(s, 4, 1)
save('redalert_cart_miner_side', s)
t = img(STONE)
for x in (0, 4, 8, 12, 15): rect(t, x, 0, x, 15, STONE_D)
for y in range(16):
    for x in range(16):
        r = ((x - 7.5) ** 2 + (y - 7.5) ** 2) ** 0.5
        if r <= 5.2 or (r <= 6.6 and (x + y) % 2 == 0): t[y][x] = STEEL
        if 3.2 < r <= 4.0: t[y][x] = STEEL_D
        if r <= 2.2: t[y][x] = (60, 90, 150, A)
        if r <= 0.9: t[y][x] = BLACK
save('redalert_cart_miner_top', t)
i = img(CLEAR)
rect(i, 3, 0, 12, 8, (50, 70, 110, A)); rect(i, 4, 0, 11, 8, BLACK); pick(i, 4, 0)
rect(i, 1, 8, 14, 9, BRIGHT); rect(i, 2, 10, 13, 12, RED); rect(i, 2, 13, 13, 13, DARK); rect(i, 7, 10, 8, 11, (60, 230, 80, A))
rect(i, 3, 14, 4, 15, BLACK); rect(i, 11, 14, 12, 15, BLACK)
save('redalert_cart_miner_item', i)
# security camera: grey head with a lens on the front (+Z), and the item picture
side = img(METAL); border(side, METAL_D); rect(side, 0, 10, 15, 12, RED); save('redalert_camera_side', side)
lens = img(METAL_D); border(lens, METAL); rect(lens, 3, 3, 12, 12, BLACK); rect(lens, 5, 5, 10, 10, (40, 60, 110, A)); rect(lens, 6, 6, 7, 7, (180, 210, 255, A)); rect(lens, 12, 1, 14, 3, BRIGHT); save('redalert_camera_front', lens)
item = img((0, 0, 0, 0)); rect(item, 2, 4, 11, 10, METAL); rect(item, 2, 4, 11, 4, METAL_L); rect(item, 12, 5, 13, 9, BLACK); rect(item, 12, 6, 12, 7, (180, 210, 255, A)); rect(item, 3, 8, 11, 8, RED); rect(item, 5, 11, 6, 13, METAL_D); rect(item, 3, 14, 9, 14, METAL_D); rect(item, 3, 5, 3, 5, BRIGHT); save('redalert_camera_item', item)
# security monitor: dark screen in a grey frame; the back carries the power socket
front = img(METAL_D); border(front, METAL); rect(front, 1, 1, 14, 14, (14, 18, 24, A)); save('redalert_monitor_front', front)
side = img(METAL_D); border(side, BLACK); rect(side, 7, 7, 8, 8, METAL_L); save('redalert_monitor_side', side)
edge = img(METAL_D); border(edge, BLACK); rect(edge, 7, 7, 8, 8, METAL_L); rect(edge, 1, 1, 14, 2, (232, 121, 31, A)); rect(edge, 7, 3, 8, 4, (232, 121, 31, A)); save('redalert_monitor_edge', edge)
back = img(METAL_D); border(back, BLACK); rect(back, 4, 4, 11, 11, RED); rect(back, 6, 6, 9, 9, BLACK); rect(back, 7, 7, 8, 8, GLOW); save('redalert_monitor_back', back)
# "no signal": grey bars with a red stripe across the middle, 32x32 like the camera picture
nos = [[(0, 0, 0, A)] * 32 for _ in range(32)]
for y in range(32):
    for x in range(32):
        v = 30 + (x // 4) * 14 + ((x * 7 + y * 13) % 5) * 6
        nos[y][x] = (170, 24, 24, A) if 13 <= y <= 18 else (v, v, v, A)
for x in range(6, 26): nos[15][x] = (255, 235, 220, A); nos[16][x] = (255, 235, 220, A)
pnglib.write(os.path.join(OUT, 'redalert_nosignal.png'), 32, 32, nos)
