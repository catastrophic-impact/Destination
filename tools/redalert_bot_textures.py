#!/usr/bin/env python3
"""Draws the original Red Alert bot textures (16x16) into mods/redalert/textures. Run: python3 -I tools/redalert_bot_textures.py"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pnglib
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'mods', 'redalert', 'textures')
A = 255
CLEAR = (0, 0, 0, 0)
RED = (150, 24, 24, A); BRIGHT = (225, 50, 40, A); GLOW = (255, 170, 110, A)
METAL = (96, 96, 104, A); METAL_D = (60, 60, 68, A); METAL_L = (140, 140, 150, A); BLACK = (20, 20, 24, A)
ROCK = (128, 128, 130, A); ROCK_D = (86, 86, 90, A); ROCK_L = (168, 168, 170, A)
def img(fill): return [[fill for _ in range(16)] for _ in range(16)]
def rect(im, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1): im[y][x] = c
def border(im, c):
    rect(im, 0, 0, 15, 0, c); rect(im, 0, 15, 15, 15, c); rect(im, 0, 0, 0, 15, c); rect(im, 15, 0, 15, 15, c)
def save(name, im): pnglib.write(os.path.join(OUT, name + '.png'), 16, 16, im)

# items
def bot(broken):
    im = img(CLEAR)
    rect(im, 5, 1, 10, 6, METAL); rect(im, 5, 3, 10, 3, BLACK); rect(im, 6, 3, 6, 3, METAL_D if broken else BRIGHT); rect(im, 9, 3, 9, 3, METAL_D if broken else BRIGHT)
    rect(im, 5, 7, 10, 12, METAL_L); rect(im, 7, 8, 8, 9, METAL_D if broken else BRIGHT); rect(im, 5, 11, 10, 11, RED)
    rect(im, 3, 7, 4, 12, METAL); rect(im, 11, 7, 12, 12, METAL); rect(im, 3, 12, 4, 12, METAL_D); rect(im, 11, 12, 12, 12, METAL_D)
    rect(im, 6, 13, 9, 13, METAL_D)
    if not broken: rect(im, 7, 14, 8, 14, GLOW)
    if broken:
        for x, y in ((9, 1), (10, 1), (10, 2), (8, 6), (7, 7), (8, 8), (6, 10), (7, 11), (7, 12), (11, 11), (11, 12), (12, 12)): im[y][x] = CLEAR
        for x, y in ((12, 13), (13, 14), (2, 14)): im[y][x] = METAL_D
    return im
save('redalert_sentry_item', bot(False))
# the rock
rock = img(CLEAR)
for y, (a, b) in {3: (6, 9), 4: (4, 11), 5: (3, 12), 6: (3, 12), 7: (2, 13), 8: (2, 13), 9: (3, 13), 10: (3, 12), 11: (4, 11), 12: (6, 9)}.items(): rect(rock, a, y, b, y, ROCK)
for x, y in ((6, 4), (7, 4), (5, 5), (4, 6), (5, 6)): rock[y][x] = ROCK_L
for x, y in ((11, 9), (12, 8), (10, 10), (9, 11), (8, 11), (8, 7), (11, 10)): rock[y][x] = ROCK_D
save('redalert_rock', rock)
# bot station: iron with a bot head
t = img(METAL); border(t, METAL_D); rect(t, 3, 3, 12, 12, METAL_D); rect(t, 5, 5, 10, 10, METAL_L); rect(t, 5, 7, 10, 8, RED); save('redalert_botstation_top', t)
f = img(METAL_D); border(f, BLACK); rect(f, 3, 2, 12, 11, BLACK); rect(f, 4, 3, 11, 10, METAL); rect(f, 4, 5, 11, 7, BLACK); rect(f, 5, 6, 6, 6, BRIGHT); rect(f, 9, 6, 10, 6, BRIGHT)
rect(f, 0, 13, 15, 14, RED); save('redalert_botstation_front', f)

# Sentry Cart: the red cart (lower part of the Chest Cart icon) loaded with rocks
_, _, cart = pnglib.read(os.path.join(OUT, 'redalert_cart_chest_item.png'))
i = [list(map(tuple, row)) for row in cart]
for y in range(0, 7): i[y] = [CLEAR] * 16
for x0, y0 in ((3, 4), (8, 4), (6, 1)):
    rect(i, x0, y0, x0 + 4, y0 + 2, ROCK); rect(i, x0 + 1, y0, x0 + 2, y0, ROCK_L); rect(i, x0 + 1, y0 + 2, x0 + 4, y0 + 2, ROCK_D)
save('redalert_cart_sentry_item', i)
# job bots: the robot with its tool in the corner
HANDLE = (122, 84, 46, A)
for name, head in (('forester', ((9, 8), (10, 8), (9, 9), (10, 9), (11, 9), (10, 10))), ('farmer', ((9, 8), (10, 8), (11, 8), (12, 8))),
                   ('mining', ((9, 9), (10, 8), (11, 8), (12, 8), (13, 9), (14, 10)))):
    im = bot(False)
    for k in range(7): im[15 - k][8 + k if k < 4 else 12] = HANDLE
    for x, y in head: im[y][x] = (200, 200, 208, A)
    save('redalert_%s_bot_item' % name, im)
