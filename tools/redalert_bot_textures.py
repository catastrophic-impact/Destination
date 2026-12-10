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
save('redalert_bot_item', bot(False))
# bot station: iron with a bot head
t = img(METAL); border(t, METAL_D); rect(t, 3, 3, 12, 12, METAL_D); rect(t, 5, 5, 10, 10, METAL_L); rect(t, 5, 7, 10, 8, RED); save('redalert_botstation_top', t)
f = img(METAL_D); border(f, BLACK); rect(f, 3, 2, 12, 11, BLACK); rect(f, 4, 3, 11, 10, METAL); rect(f, 4, 5, 11, 7, BLACK); rect(f, 5, 6, 6, 6, BRIGHT); rect(f, 9, 6, 10, 6, BRIGHT)
rect(f, 0, 13, 15, 14, RED); save('redalert_botstation_front', f)

