#!/usr/bin/env python3
"""Original 16x16 textures for Dungeoneer (dev-time; output committed in mods/dungeoneer/textures). Run: python3 -I tools/make_dungeoneer_textures.py"""
import os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'mods', 'dungeoneer', 'textures')

# per dungeon type: brick base/mortar, lantern frame/core/edge colour and fade per distance (castle = the original look, same numbers as before)
PALS = {
    'castle':    dict(fa=(74, 70, 86, 255), fb=(66, 62, 78, 255), seam=(34, 32, 44, 255), base=(62, 58, 72, 255),  mortar=(30, 28, 38, 255), lframe=(40, 36, 30, 255), lcore=(255, 236, 120), ledge=(214, 150, 60, 255), lfade=(0, 5, 6)),
    'catacombs': dict(base=(66, 60, 52, 255),  mortar=(26, 23, 20, 255), lframe=(30, 28, 26, 255), lcore=(200, 255, 230), ledge=(70, 150, 130, 255), lfade=(6, 3, 5)),
    'forge':     dict(base=(44, 40, 46, 255),  mortar=(150, 52, 20, 255), lframe=(30, 26, 26, 255), lcore=(255, 190, 60), ledge=(210, 70, 20, 255), lfade=(0, 8, 8)),
    'sunken':    dict(base=(52, 96, 94, 255),  mortar=(24, 52, 56, 255), lframe=(30, 52, 50, 255), lcore=(190, 255, 255), ledge=(50, 150, 170, 255), lfade=(8, 3, 2)),
    'overgrown': dict(base=(72, 92, 60, 255),  mortar=(30, 42, 26, 255), lframe=(46, 36, 24, 255), lcore=(230, 255, 130), ledge=(140, 170, 50, 255), lfade=(4, 2, 7)),
    'mine':      dict(base=(104, 82, 60, 255), mortar=(52, 38, 28, 255), lframe=(60, 40, 22, 255), lcore=(255, 214, 130), ledge=(200, 130, 50, 255), lfade=(0, 6, 9)),
    'sand':      dict(base=(206, 186, 130, 255), mortar=(150, 124, 78, 255), lframe=(130, 96, 40, 255), lcore=(255, 240, 170), ledge=(224, 170, 70, 255), lfade=(0, 3, 9)),
    'ice':       dict(base=(150, 196, 226, 255), mortar=(88, 130, 176, 255), lframe=(70, 112, 156, 255), lcore=(235, 252, 255), ledge=(120, 190, 240, 255), lfade=(6, 2, 0)),
    'storm':     dict(base=(88, 96, 116, 255), mortar=(40, 46, 62, 255), lframe=(36, 40, 52, 255), lcore=(240, 245, 255), ledge=(120, 150, 220, 255), lfade=(3, 3, 1)),
}

def shade(c, d): return tuple(max(0, min(255, v + d)) for v in c[:3]) + (255,)

def brick(pal=None):
    pal = pal or PALS['castle']; rnd = random.Random(11); base = pal['base']; mortar = pal['mortar']; px = []
    for y in range(16):
        row = []
        for x in range(16):
            course = y // 4                      # 4 rows of bricks, offset every other row
            xo = (x + (4 if course % 2 else 0)) % 8
            if y % 4 == 3 or xo == 7: row.append(mortar)
            else: row.append(shade(base, rnd.randint(-7, 7) + (course % 2) * 5))
        px.append(row)
    return px

def floor(pal=None):
    pal = pal or PALS['castle']; rnd = random.Random(23); a = pal.get('fa') or shade(pal['base'], 12); b = pal.get('fb') or shade(pal['base'], 4); seam = pal.get('seam') or shade(pal['mortar'], 4); px = []
    for y in range(16):
        row = []
        for x in range(16):
            if x % 8 == 7 or y % 8 == 7: row.append(seam)
            else: row.append(shade(a if ((x // 8) + (y // 8)) % 2 == 0 else b, rnd.randint(-5, 5)))
        px.append(row)
    return px

def lantern(pal=None):
    pal = pal or PALS['castle']; rnd = random.Random(5); frame = pal['lframe']; core_c = pal['lcore']; edge_c = pal['ledge']; px = []
    for y in range(16):
        row = []
        for x in range(16):
            if x in (0, 15) or y in (0, 15) or x in (7, 8) and y % 5 == 0: row.append(frame)
            else:
                d = abs(x - 7.5) + abs(y - 7.5)
                row.append(tuple(max(0, int(core_c[i] - d * pal['lfade'][i])) for i in range(3)) + (255,) if d < 11 else edge_c)
        px.append(row)
    return px

def frame():
    px = brick(); rnd = random.Random(31)
    for y in range(16):
        for x in range(16):
            edge = min(x, y, 15 - x, 15 - y)
            if edge == 0: px[y][x] = (26, 70, 74, 255)
            elif edge == 1: px[y][x] = (44, 150, 150, 255)
            elif edge == 2: px[y][x] = (30, 92, 98, 255)
    return px

def portal():
    rnd = random.Random(7); px = []
    for y in range(16):
        row = []
        for x in range(16):
            v = (x * 3 + y * 5) % 16
            a = 150 + (v * 4) % 60
            row.append((40 + v * 3, 190 + (v * 2) % 50, 200 + (v * 3) % 50, a))
        px.append(row)
    return px

def key(tint, gem):
    px = [[(0, 0, 0, 0)] * 16 for _ in range(16)]
    def dot(x, y, c): px[y][x] = c
    dark = shade(tint, -60)
    for x in range(3, 13): dot(x, 8, tint); dot(x, 9, dark)           # shaft (horizontal)
    for (x, y) in ((3, 5), (4, 4), (5, 4), (6, 5), (6, 6), (5, 7), (4, 7), (3, 6)): dot(x, y, tint)  # bow
    dot(4, 5, gem); dot(5, 5, gem); dot(4, 6, gem); dot(5, 6, gem)     # gem in the bow
    for (x, y) in ((11, 10), (11, 11), (11, 12), (9, 10), (9, 11)): dot(x, y, tint)  # teeth
    for (x, y) in ((11, 12), (9, 11)): dot(x, y, dark)
    return px

def chest(kind):
    rnd = random.Random(41); wood = (92, 66, 52, 255); band = (40, 130, 134, 255); dark = (48, 34, 28, 255); px = []
    for y in range(16):
        row = []
        for x in range(16):
            if kind == 'top': c = shade(wood, rnd.randint(-6, 6)); edge = min(x, y, 15 - x, 15 - y) <= 1
            else: c = shade(wood, rnd.randint(-6, 6) + (y % 4 == 3) * -14); edge = x in (0, 15) or y in (0, 15)
            if edge: c = dark
            if kind != 'top' and y in (6, 7): c = band
            if kind == 'front' and 6 <= x <= 9 and 5 <= y <= 9: c = (214, 190, 120, 255) if (x in (7, 8) and y in (6, 7, 8)) else dark
            row.append(c)
        px.append(row)
    return px

def prismarine():
    rnd = random.Random(61); px = []
    for y in range(16):
        row = []
        for x in range(16):
            wave = (x + 2 * (y // 4 % 2) * 2 + y) % 8
            row.append(shade((70, 150, 140), rnd.randint(-8, 8) + (22 if wave < 2 else 0) - (14 if (x + y) % 8 == 7 else 0)))
        px.append(row)
    return px

def seaweed():
    rnd = random.Random(71); px = [[(0, 0, 0, 0)] * 16 for _ in range(16)]
    for x0 in (3, 7, 11):
        for y in range(16):
            x = x0 + (1 if (y // 3) % 2 else 0)
            if y > 2 + (x0 % 5):
                px[y][x] = shade((40, 130 + rnd.randint(-15, 15), 70), 0)
                if x + 1 < 16 and y % 4 == 0: px[y][x + 1] = shade((30, 110, 60), 0)
    return px

os.makedirs(out, exist_ok=True)
pnglib.write(os.path.join(out, 'dungeoneer_prismarine.png'), 16, 16, prismarine())
pnglib.write(os.path.join(out, 'dungeoneer_seaweed.png'), 16, 16, seaweed())
for kind in ('top', 'side', 'front'): pnglib.write(os.path.join(out, 'dungeoneer_chest_' + kind + '.png'), 16, 16, chest(kind))
KEYS = (('dungeoneer_key_1', (214, 190, 120, 255), (200, 200, 205, 255)), ('dungeoneer_key_2', (214, 190, 120, 255), (90, 230, 235, 255)),
        ('dungeoneer_key_3', (214, 190, 120, 255), (70, 220, 110, 255)), ('dungeoneer_key_4', (120, 100, 140, 255), (255, 120, 90, 255)),
        ('dungeoneer_key_5', (200, 200, 215, 255), (170, 90, 230, 255)), ('dungeoneer_key_6', (60, 50, 70, 255), (255, 200, 60, 255)))
for name, tint, gem in KEYS:
    pnglib.write(os.path.join(out, name + '.png'), 16, 16, key(tint, gem))
pnglib.write(os.path.join(out, 'dungeoneer_frame.png'), 16, 16, frame())
pnglib.write(os.path.join(out, 'dungeoneer_portal.png'), 16, 16, portal())
for name, fn in (('dungeoneer_brick', brick), ('dungeoneer_floor', floor), ('dungeoneer_lantern', lantern)):
    pnglib.write(os.path.join(out, name + '.png'), 16, 16, fn())
for t, pal in PALS.items():
    if t == 'castle': continue
    for name, fn in (('brick', brick), ('floor', floor), ('lantern', lantern)):
        pnglib.write(os.path.join(out, 'dungeoneer_%s_%s.png' % (name, t)), 16, 16, fn(pal))
pnglib.write(os.path.join(out, 'dungeoneer_flash.png'), 16, 16, [[(205, 222, 255, 120)] * 16 for _ in range(16)])  # the storm lightning screen flash
print('written', os.listdir(out))
