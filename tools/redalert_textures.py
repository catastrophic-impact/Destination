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
    for lvl in range(5):
        s = img(body); border(s, DARK); rect(s, 4, 2, 11, 13, BLACK); rect(s, 5, 3, 10, 12, (40, 8, 10, A))
        rows = lvl * 10 // 4  # the window has 10 rows (3..12)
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
# wood rails: same layout as a rail piece (grey pixels = the two rails, brown = sleepers), own colours: pale planks with a red-brown wooden rail
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'reference', 'mineclonia', 'mods', 'ENTITIES', 'mcl_minecarts', 'textures')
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
back = [row[:] for row in side]
rect(back, 4, 4, 11, 11, (30, 6, 8, A)); rect(back, 5, 5, 10, 10, (12, 2, 3, A))
pnglib.write(os.path.join(OUT, 'redalert_powerhopper_top.png'), 16, 16, funnel)
pnglib.write(os.path.join(OUT, 'redalert_powerhopper_front.png'), 16, 16, funnel)
pnglib.write(os.path.join(OUT, 'redalert_powerhopper_side.png'), 16, 16, side)
pnglib.write(os.path.join(OUT, 'redalert_powerhopper_back.png'), 16, 16, back)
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
