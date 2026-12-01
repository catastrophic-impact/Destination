#!/usr/bin/env python3
"""Weapon textures for mods/medieval_weapons, derived from the Medival Combat textures by jawmer (CC BY 4.0, see CREDITS.md).
stone <- Stone_*, copper <- Bronze_*, iron <- Steel_*, diamond <- Diamond_*; gold and netherite are recolors (grey blade pixels get gold / dark tones).
Run: python3 -I tools/make_medieval_textures.py <path to the Medival-Combat textures folder>"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib
src = sys.argv[1]
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'mods', 'medieval_weapons', 'textures')
os.makedirs(out, exist_ok=True)
TYPES = ('Saber', 'Rapier', 'Dagger', 'Spear', 'Pike', 'Battle_Axe', 'Mace', 'Halberd', 'Great_Sword')
FILES = {'stone': 'Stone', 'copper': 'Bronze', 'iron': 'Steel', 'diamond': 'Diamond'}

def recolor(px, mode):
    res = []
    for row in px:
        r2 = []
        for (r, g, b, a) in row:
            if a == 0: r2.append((r, g, b, a)); continue
            lum = (r * 3 + g * 6 + b) / 10.0
            sat = max(r, g, b) - min(r, g, b)
            if mode == 'gold' and sat < 40:   # grey metal pixels become gold
                f = lum / 200.0
                r2.append((min(255, int(255 * f)), min(255, int(200 * f)), min(255, int(60 * f)), a))
            elif mode == 'netherite' and (sat < 40 or b > r + 25):  # grey and cyan (diamond) blade pixels become dark netherite
                f = lum / 170.0
                r2.append((int(72 * f + 10), int(62 * f + 8), int(70 * f + 10), a))
            else: r2.append((r, g, b, a))
        res.append(r2)
    return res

for t in TYPES:
    for s, f in FILES.items():
        w, h, px = pnglib.read(os.path.join(src, '%s_%s.png' % (f, t)))
        pnglib.write(os.path.join(out, 'medieval_%s_%s.png' % (t.lower(), s)), w, h, px)
    w, h, px = pnglib.read(os.path.join(src, 'Steel_%s.png' % t))
    pnglib.write(os.path.join(out, 'medieval_%s_gold.png' % t.lower()), w, h, recolor(px, 'gold'))
    w, h, px = pnglib.read(os.path.join(src, 'Diamond_%s.png' % t))
    pnglib.write(os.path.join(out, 'medieval_%s_netherite.png' % t.lower()), w, h, recolor(px, 'netherite'))
print(len(os.listdir(out)), 'textures')
