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

# head: steel box with a red visor
side = img(METAL); border(side, METAL_D); rect(side, 0, 5, 15, 6, RED); rect(side, 6, 9, 9, 12, METAL_D); rect(side, 7, 10, 8, 11, BLACK)
save('redalert_sentry_side', side)
face = img(METAL); border(face, METAL_D); rect(face, 1, 4, 14, 8, BLACK); rect(face, 3, 5, 6, 7, BRIGHT); rect(face, 9, 5, 12, 7, BRIGHT)
rect(face, 4, 6, 5, 6, GLOW); rect(face, 10, 6, 11, 6, GLOW)
for x in (4, 7, 10): rect(face, x, 11, x + 1, 13, METAL_D)
save('redalert_sentry_face', face)
top = img(METAL_L); border(top, METAL_D); rect(top, 5, 5, 10, 10, METAL_D); rect(top, 7, 7, 8, 8, BRIGHT)
save('redalert_sentry_top', top)
# items
def bot(broken):
    im = img(CLEAR)
    rect(im, 5, 1, 10, 5, METAL); rect(im, 5, 3, 10, 3, BLACK); rect(im, 6, 3, 6, 3, METAL_D if broken else BRIGHT); rect(im, 9, 3, 9, 3, METAL_D if broken else BRIGHT)
    rect(im, 6, 6, 9, 9, METAL_L); rect(im, 6, 7, 9, 7, RED)
    rect(im, 4, 10, 11, 14, METAL_L); rect(im, 4, 14, 11, 14, METAL_D)
    rect(im, 2, 7, 5, 7, METAL_D); rect(im, 10, 7, 13, 7, METAL_D)
    if broken:
        for x, y in ((9, 1), (10, 1), (10, 2), (8, 6), (7, 7), (8, 8), (6, 10), (7, 11), (7, 12), (8, 13), (13, 7), (12, 7)): im[y][x] = CLEAR
        for x, y in ((12, 13), (13, 14), (2, 14)): im[y][x] = METAL_D
    return im
save('redalert_sentry_item', bot(False)); save('redalert_sentry_broken', bot(True))
# the rock
rock = img(CLEAR)
for y, (a, b) in {3: (6, 9), 4: (4, 11), 5: (3, 12), 6: (3, 12), 7: (2, 13), 8: (2, 13), 9: (3, 13), 10: (3, 12), 11: (4, 11), 12: (6, 9)}.items(): rect(rock, a, y, b, y, ROCK)
for x, y in ((6, 4), (7, 4), (5, 5), (4, 6), (5, 6)): rock[y][x] = ROCK_L
for x, y in ((11, 9), (12, 8), (10, 10), (9, 11), (8, 11), (8, 7), (11, 10)): rock[y][x] = ROCK_D
save('redalert_rock', rock)
# charging pad: two red rings around a contact
pad = img(METAL); border(pad, METAL_D); rect(pad, 2, 2, 13, 13, RED); rect(pad, 4, 4, 11, 11, METAL_D); rect(pad, 6, 6, 9, 9, BRIGHT); rect(pad, 7, 7, 8, 8, GLOW)
save('redalert_pad_top', pad)
s = img(METAL_D); rect(s, 0, 8, 15, 15, METAL_D); rect(s, 0, 14, 15, 14, RED); save('redalert_pad_side', s)
# bot station: iron with a bot head
t = img(METAL); border(t, METAL_D); rect(t, 3, 3, 12, 12, METAL_D); rect(t, 5, 5, 10, 10, METAL_L); rect(t, 5, 7, 10, 8, RED); save('redalert_botstation_top', t)
f = img(METAL_D); border(f, BLACK); rect(f, 3, 2, 12, 11, BLACK); rect(f, 4, 3, 11, 10, METAL); rect(f, 4, 5, 11, 7, BLACK); rect(f, 5, 6, 6, 6, BRIGHT); rect(f, 9, 6, 10, 6, BRIGHT)
rect(f, 0, 13, 15, 14, RED); save('redalert_botstation_front', f)
