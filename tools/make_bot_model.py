#!/usr/bin/env python3
"""Builds the Red Alert bot model and its texture (original work). Run: python3 -I tools/make_bot_model.py

mods/redalert/models/redalert_bot.b3d + textures/redalert_bot.png: a hovering robot (thruster, torso, head, two arms).
Units: 10 = 1 node (visual_size 1). Rest pose = landed. Bones: body (the mod lifts it when hovering) > bob (the slow float, keyframes)
> arm_right / arm_left (pivot at the shoulder, swung by the mod)."""
import math, os, struct, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pnglib
import make_skin_model as m

MOD = os.path.join(HERE, '..', 'mods', 'redalert')
TW, TH = 128, 64
A = 255
RED = (150, 24, 24, A); BRIGHT = (225, 50, 40, A); GLOW = (255, 170, 110, A)
METAL = (96, 96, 104, A); METAL_D = (60, 60, 68, A); METAL_L = (140, 140, 150, A); BLACK = (20, 20, 24, A)

# ---------------------------------------------------------------- painting: every face is drawn at 16 pixels per node
tex = [[(0, 0, 0, 0) for _ in range(TW)] for _ in range(TH)]
shelf = [0, 0, 0]  # x, y, row height


class Face:
    def __init__(self, w, h, fill):
        if shelf[0] + w > TW: shelf[0], shelf[1], shelf[2] = 0, shelf[1] + shelf[2], 0
        self.x, self.y, self.w, self.h = shelf[0], shelf[1], w, h
        assert self.y + h <= TH, 'texture full'
        shelf[0] += w; shelf[2] = max(shelf[2], h)
        self.rect(0, 0, w - 1, h - 1, fill)

    def rect(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1): tex[self.y + y][self.x + x] = c

    def border(self, c):
        w, h = self.w, self.h
        self.rect(0, 0, w - 1, 0, c); self.rect(0, h - 1, w - 1, h - 1, c); self.rect(0, 0, 0, h - 1, c); self.rect(w - 1, 0, w - 1, h - 1, c)


def plate(w, h, fill=METAL):
    f = Face(w, h, fill); f.border(METAL_D); return f


def head(side):
    f = plate(16, 16, METAL_L if side == 'top' else METAL)
    if side == 'front':
        f.rect(1, 4, 14, 8, BLACK); f.rect(3, 5, 6, 7, BRIGHT); f.rect(9, 5, 12, 7, BRIGHT); f.rect(4, 6, 5, 6, GLOW); f.rect(10, 6, 11, 6, GLOW)
        for x in (4, 7, 10): f.rect(x, 11, x + 1, 13, METAL_D)
    elif side == 'top':
        f.rect(5, 5, 10, 10, METAL_D); f.rect(7, 7, 8, 8, BRIGHT)
    elif side != 'bottom':
        f.rect(0, 5, 15, 6, RED); f.rect(6, 9, 9, 12, METAL_D); f.rect(7, 10, 8, 11, BLACK)
    return f


def torso(side):
    if side in ('top', 'bottom'): return plate(11, 8, METAL_D)
    w = 11 if side in ('front', 'back') else 8
    f = plate(w, 14)
    f.rect(1, 12, w - 2, 12, RED)
    if side == 'front':  # chest panel with a light
        f.rect(2, 2, 8, 8, METAL_D); f.rect(3, 3, 7, 7, BLACK); f.rect(4, 4, 6, 6, BRIGHT); f.rect(5, 5, 5, 5, GLOW)
        for x in (3, 5, 7): f.rect(x, 10, x, 10, METAL_L)
    elif side == 'back':  # vents
        for y in (3, 5, 7): f.rect(2, y, 8, y, BLACK)
    else:
        f.rect(2, 2, 5, 3, METAL_L)
    return f


def arm(side):
    if side in ('top', 'bottom'): return plate(3, 4, METAL_L if side == 'top' else METAL_D)
    w = 3 if side in ('front', 'back') else 4
    f = Face(w, 13, METAL)
    f.rect(0, 0, w - 1, 2, METAL_L)       # shoulder
    f.rect(0, 6, w - 1, 6, BLACK)         # elbow joint
    f.rect(0, 9, w - 1, 9, RED)           # wrist band
    f.rect(0, 10, w - 1, 12, METAL_D)     # hand
    return f


def thruster(side):
    if side == 'bottom':
        f = plate(6, 6, METAL_D); f.rect(1, 1, 4, 4, RED); f.rect(2, 2, 3, 3, GLOW); return f
    f = Face(6, 2, METAL_D)
    if side != 'top': f.rect(0, 1, 5, 1, BRIGHT)
    return f


# ---------------------------------------------------------------- geometry
verts, tris, weights = [], [], {}


def box(bone, x0, y0, z0, x1, y1, z1, paint):
    """One box in model units; front is +z. Corners per face: top-left, top-right, bottom-right, bottom-left as seen from outside."""
    faces = {
        'front': ((0, 0, 1), [(x1, y1, z1), (x0, y1, z1), (x0, y0, z1), (x1, y0, z1)]),
        'back': ((0, 0, -1), [(x0, y1, z0), (x1, y1, z0), (x1, y0, z0), (x0, y0, z0)]),
        'right': ((1, 0, 0), [(x1, y1, z0), (x1, y1, z1), (x1, y0, z1), (x1, y0, z0)]),
        'left': ((-1, 0, 0), [(x0, y1, z1), (x0, y1, z0), (x0, y0, z0), (x0, y0, z1)]),
        'top': ((0, 1, 0), [(x1, y1, z0), (x0, y1, z0), (x0, y1, z1), (x1, y1, z1)]),
        'bottom': ((0, -1, 0), [(x1, y0, z1), (x0, y0, z1), (x0, y0, z0), (x1, y0, z0)]),
    }
    for side, (n, corners) in faces.items():
        f = paint(side)
        uv = [(f.x, f.y), (f.x + f.w, f.y), (f.x + f.w, f.y + f.h), (f.x, f.y + f.h)]
        base = len(verts)
        for p, (u, v) in zip(corners, uv):
            verts.append((p, n, (u / TW, v / TH)))
            weights.setdefault(bone, []).append(len(verts) - 1)
        for a, b, c in ((0, 1, 2), (0, 2, 3)):
            pa, pb, pc = corners[a], corners[b], corners[c]
            u = [pb[i] - pa[i] for i in range(3)]; w = [pc[i] - pa[i] for i in range(3)]
            cross = (u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0])
            if sum(cross[i] * n[i] for i in range(3)) < 0: b, c = c, b  # counter to the outward normal: turn it round
            tris.append((base + a, base + b, base + c))


SHOULDER_X, SHOULDER_Y = 4.3, 9.0
box('bob', -1.8, 0.0, -1.8, 1.8, 1.2, 1.8, thruster)
box('bob', -3.3, 1.2, -2.5, 3.3, 10.2, 2.5, torso)
box('bob', -3.1, 10.2, -3.1, 3.1, 16.4, 3.1, head)
box('arm_right', -5.2, 2.0, -1.2, -3.4, 10.0, 1.2, arm)  # the bot's own right is -x (it faces +z)
box('arm_left', 3.4, 2.0, -1.2, 5.2, 10.0, 1.2, arm)

# ---------------------------------------------------------------- the file
FPS, PERIOD, BOB = 20.0, 60, 0.4  # 3 s up and down, 0.04 node each way


def keys(positions):
    out = bytearray(struct.pack('<I', 1))  # positions only
    for frame, p in positions:
        out += struct.pack('<i3f', frame, *p)
    return m.Chunk('KEYS', raw=bytes(out))


def node(name, pos, children):
    head_ = name.encode('latin1') + b'\0' + struct.pack('<3f3f4f', *pos, 1, 1, 1, 1, 0, 0, 0)
    return m.Chunk('NODE', head_, children)


def bone(name):
    return m.Chunk('BONE', raw=b''.join(struct.pack('<if', i, 1.0) for i in weights.get(name, [])))


bob_keys = [(f, (0, BOB * math.sin(2 * math.pi * (f - 1) / PERIOD), 0)) for f in range(1, PERIOD + 2)]
bob_keys += [(f, (0, 0, 0)) for f in range(PERIOD + 2, PERIOD + 12)]  # still frames for "landed"
arms = [node(n, (x, SHOULDER_Y, 0), [bone(n), keys([(1, (x, SHOULDER_Y, 0))])]) for n, x in (('arm_right', -SHOULDER_X), ('arm_left', SHOULDER_X))]
tree = node('body', (0, 0, 0), [bone('body'), keys([(1, (0, 0, 0))]), node('bob', (0, 0, 0), [bone('bob'), keys(bob_keys)] + arms)])
vrts = struct.pack('<III', 1, 1, 2) + b''.join(struct.pack('<8f', *p, *n, *uv) for p, n, uv in verts)
mesh = m.Chunk('MESH', struct.pack('<i', -1), [m.Chunk('VRTS', raw=vrts), m.Chunk('TRIS', raw=struct.pack('<i', -1) + b''.join(struct.pack('<3I', *t) for t in tris))])
anim = m.Chunk('ANIM', raw=struct.pack('<iif', 0, PERIOD + 11, FPS))
root = m.Chunk('BB3D', struct.pack('<i', 1), [node('root', (0, 0, 0), [mesh, anim, tree])])

os.makedirs(os.path.join(MOD, 'models'), exist_ok=True)
open(os.path.join(MOD, 'models', 'redalert_bot.b3d'), 'wb').write(m.dump([root]))
pnglib.write(os.path.join(MOD, 'textures', 'redalert_bot.png'), TW, TH, tex)
