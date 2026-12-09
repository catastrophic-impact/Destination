"""Builds the Skindependence player models from Mineclonia's (dev-time tool; the results are committed in mods/skindependence/models).

  make_skin_model.py <mcl_armor_character.b3d> <out.b3d>
  make_skin_model.py --cape <in.b3d> <preview.b3d>     (preview with a cape; run on our two models and on Mineclonia's)
  make_skin_model.py --live-cape <in.b3d> <out.b3d>    (in-game model: cape = group 3 on the live Cape bone, swung by the server)

What changes compared with Mineclonia's model (same bones, same animations, same armor mesh = material 1):
  * the skin material (material 0) is a 64x64 texture instead of 64x32: every skin UV keeps its pixel position (v is halved);
  * the left arm and left leg get their own UV area (Java 64x64 layout: left arm 32,48 / left leg 16,48) instead of sharing the right one;
  * new outer layers (jacket, right/left sleeve, right/left pants) = copies of the body/arm/leg boxes, slightly bigger, UV in the Java overlay area.
Only Python 3 standard library. Works on the slim (female) model too: boxes are copied from whatever the model has."""
import struct, sys

# ---------------------------------------------------------------- B3D chunk tree
CONTAINERS = {'BB3D': 4, 'MESH': 4}   # tag -> bytes of header before the children (NODE is special: name + 40 bytes)


class Chunk:
    def __init__(self, tag, head=b'', children=None, raw=b''):
        self.tag, self.head, self.children, self.raw = tag, head, children, raw


def parse(data, pos, end):
    out = []
    while pos + 8 <= end:
        tag = data[pos:pos + 4].decode('latin1'); size = struct.unpack('<I', data[pos + 4:pos + 8])[0]
        s, e = pos + 8, pos + 8 + size
        if tag == 'NODE':
            z = data.index(b'\0', s) + 1; h = z + 40
            out.append(Chunk(tag, data[s:h], parse(data, h, e)))
        elif tag in CONTAINERS:
            h = s + CONTAINERS[tag]
            out.append(Chunk(tag, data[s:h], parse(data, h, e)))
        else:
            out.append(Chunk(tag, raw=data[s:e]))
        pos = e
    return out


def dump(chunks):
    out = bytearray()
    for c in chunks:
        body = c.head + dump(c.children) if c.children is not None else c.raw
        out += c.tag.encode('latin1') + struct.pack('<I', len(body)) + body
    return bytes(out)


def walk(chunks, fn):
    for c in chunks:
        fn(c)
        if c.children is not None: walk(c.children, fn)


def node_name(c):
    return c.head[:c.head.index(b'\0')].decode('latin1')


# ---------------------------------------------------------------- the edit
def main(src, dst):
    root = parse(open(src, 'rb').read(), 0, len(open(src, 'rb').read()))
    nodes, mesh = [], []
    walk(root, lambda c: (nodes.append(c) if c.tag == 'NODE' else None, mesh.append(c) if c.tag == 'MESH' else None))
    mesh = mesh[0]
    vrts = next(c for c in mesh.children if c.tag == 'VRTS')
    flags, nsets, sz = struct.unpack('<III', vrts.raw[:12])
    assert (flags, nsets, sz) == (0, 1, 2), 'unexpected vertex format'
    n = (len(vrts.raw) - 12) // 20
    verts = [list(struct.unpack('<5f', vrts.raw[12 + 20 * i:32 + 20 * i])) for i in range(n)]   # x y z u v
    tris = [c for c in mesh.children if c.tag == 'TRIS']
    skin = next(c for c in tris if struct.unpack('<i', c.raw[:4])[0] == 0)
    ids = list(struct.unpack('<%dI' % ((len(skin.raw) - 4) // 4), skin.raw[4:]))
    triangles = [ids[i:i + 3] for i in range(0, len(ids), 3)]
    # bone of every vertex
    bone_of, bones = {}, {}
    for nd in nodes:
        for c in nd.children:
            if c.tag == 'BONE':
                bones[node_name(nd)] = c
                for i in range(0, len(c.raw), 8):
                    v, w = struct.unpack('<If', c.raw[i:i + 8])
                    if w > 0: bone_of[v] = node_name(nd)
    skin_verts = sorted({v for t in triangles for v in t})
    # quads of the skin material = vertex groups of 4 (each quad owns its vertices)
    quads = {}
    for t in triangles:
        quads.setdefault(min(t) // 4, []).append(t)
    quad_list = [(q, ts) for q, ts in sorted(quads.items())]
    assert all(len(ts) == 2 for _, ts in quad_list), 'skin material is not made of quads'

    # A. UV: the texture is twice as tall now (pixel positions stay)
    for v in skin_verts: verts[v][4] /= 2
    px = lambda u: u * 64
    # B. left arm / left leg: own area. pixel shift (du, dv)
    shift = {'Arm_Left': (-8, 32), 'Leg_Left': (16, 32)}
    def move_uv(v, du, dv):
        verts[v][3] += du / 64.0; verts[v][4] += dv / 64.0
    for q, ts in quad_list:
        b = bone_of.get(q * 4)
        if b in shift:
            for k in range(4): move_uv(q * 4 + k, *shift[b])

    # C. outer layers: copies of the boxes with other UV, slightly bigger
    def group(bone, pred=None):
        return [q for q, ts in quad_list if bone_of.get(q * 4) == bone and (pred is None or pred(q))]
    body_quads = group('Body', lambda q: q < 24 and verts[q * 4][4] * 64 >= 16)   # the six body faces (not the cape pieces)
    layers = [   # name, bone, quads, uv shift (px), inflate (model units)
        ('jacket', 'Body', body_quads, (0, 16), 0.10),
        ('sleeve_r', 'Arm_Right', group('Arm_Right'), (0, 16), 0.15),
        ('sleeve_l', 'Arm_Left', group('Arm_Left'), (16, 0), 0.15),
        ('pants_r', 'Leg_Right', group('Leg_Right'), (0, 16), 0.10),
        ('pants_l', 'Leg_Left', group('Leg_Left'), (-16, 0), 0.10),
    ]
    new_weights = {}   # new vertex -> bone
    for name, bone, qs, (du, dv), inf in layers:
        assert len(qs) == 6, (name, len(qs))
        vs = [q * 4 + k for q in qs for k in range(4)]
        lo = [min(verts[v][a] for v in vs) for a in range(3)]; hi = [max(verts[v][a] for v in vs) for a in range(3)]
        mid = [(lo[a] + hi[a]) / 2 for a in range(3)]
        scale = [(hi[a] - lo[a] + 2 * inf) / (hi[a] - lo[a]) if hi[a] > lo[a] else 1 for a in range(3)]
        for q in qs:
            base = len(verts)
            for k in range(4):
                x, y, z, u, v = verts[q * 4 + k]
                p = [mid[a] + (c - mid[a]) * scale[a] for a, c in enumerate((x, y, z))]
                verts.append([p[0], p[1], p[2], u + du / 64.0, v + dv / 64.0]); new_weights[base + k] = bone
            for t in dict(quad_list)[q]:
                triangles.append([base + (i - q * 4) for i in t])

    # write back
    vrts.raw = struct.pack('<III', 0, 1, 2) + b''.join(struct.pack('<5f', *v) for v in verts)
    flat = [i for t in triangles for i in t]
    skin.raw = struct.pack('<i', 0) + struct.pack('<%dI' % len(flat), *flat)
    for bname, c in bones.items():
        if len(c.raw) == 0: continue
        add = b''.join(struct.pack('<If', v, 1.0 if b == bname else 0.0) for v, b in sorted(new_weights.items()))
        c.raw += add
    open(dst, 'wb').write(dump(root))
    print('wrote', dst, len(verts), 'vertices,', len(triangles), 'skin triangles')


# ---------------------------------------------------------------- preview models (skin screen): the same model with a cape on its back
def add_cape(src, dst, live=False):
    """Mineclonia's own cape box (bone Cape) becomes triangle group 3 (= third texture of model[]) with the 64x32 cape layout,
    sized and placed like the in-world cape obj (10x16 px, 1 px thick; 1 px = 0.5625 units, top at the shoulders, behind = -z)."""
    data = open(src, 'rb').read()
    root = parse(data, 0, len(data))
    nodes, meshes = [], []
    walk(root, lambda c: (nodes.append(c) if c.tag == 'NODE' else None, meshes.append(c) if c.tag == 'MESH' else None))
    mesh = meshes[0]
    vrts = next(c for c in mesh.children if c.tag == 'VRTS')
    verts = [list(struct.unpack('<5f', vrts.raw[i:i + 20])) for i in range(12, len(vrts.raw), 20)]
    bones = {node_name(nd): c for nd in nodes for c in nd.children if c.tag == 'BONE'}
    cape = {v for v, w in struct.iter_unpack('<If', bones['Cape'].raw) if w > 0}
    assert len(cape) == 24, ('cape vertices', len(cape))
    tris = [c for c in mesh.children if c.tag == 'TRIS']
    assert len(tris) == 2, 'expected skin + armor'
    ids = struct.unpack('<%dI' % ((len(tris[0].raw) - 4) // 4), tris[0].raw[4:])
    body, moved = [], []
    for i in range(0, len(ids), 3):
        (moved if ids[i] in cape else body).extend(ids[i:i + 3])
    lo = [min(verts[v][a] for v in cape) for a in range(3)]
    hi = [max(verts[v][a] for v in cape) for a in range(3)]
    new_lo, new_hi = [-2.8125, 4.5, -1.6825], [2.8125, 13.5, -1.12]
    if live:   # in-game cape: clear of chest (1.2) and leggings (1.5) armor, still hinged on the Cape bone at the shoulders
        new_lo[2], new_hi[2] = -2.2, -1.6375
    quads = {}
    for v in sorted(cape):
        quads.setdefault(v // 4, []).append(v)
    for vs in quads.values():
        # position of every corner inside the box: 0 = low end, 1 = high end
        f = {v: [round((verts[v][a] - lo[a]) / (hi[a] - lo[a])) for a in range(3)] for v in vs}
        axis = next(a for a in range(3) if len({f[v][a] for v in vs}) == 1)
        side = f[vs[0]][axis]
        for v in vs:
            x, y, z = f[v]
            if axis == 2:   # back (outer, seen from behind) and front (inner)
                px, py = (1 + 10 * x if side == 0 else 12 + 10 * (1 - x)), 1 + 16 * (1 - y)
            elif axis == 1:  # top and bottom edge
                px, py = (1 if side == 1 else 11) + 10 * x, 1 - z
            else:           # left and right edge
                px, py = (0 + z if side == 0 else 11 + (1 - z)), 1 + 16 * (1 - y)
            verts[v] = [new_lo[a] + f[v][a] * (new_hi[a] - new_lo[a]) for a in range(3)] + [px / 64.0, py / 32.0]
    vrts.raw = vrts.raw[:12] + b''.join(struct.pack('<5f', *v) for v in verts)
    tris[0].raw = tris[0].raw[:4] + struct.pack('<%dI' % len(body), *body)
    mesh.children.insert(mesh.children.index(tris[1]) + 1,
        Chunk('TRIS', raw=tris[0].raw[:4] + struct.pack('<%dI' % len(moved), *moved)))
    if live:   # Mineclonia's own walk/run keyframes swing the Cape bone and snap back at every loop end: freeze them at rest, the server swings the bone
        capenode = next(nd for nd in nodes if node_name(nd) == 'Cape')
        for k in (c for c in capenode.children if c.tag == 'KEYS'):
            flags = struct.unpack('<I', k.raw[:4])[0]
            sz = 4 + 4 * (3 * bool(flags & 1) + 3 * bool(flags & 2) + 4 * bool(flags & 4))
            first = k.raw[8:4 + sz]
            k.raw = k.raw[:4] + b''.join(k.raw[4 + i * sz:8 + i * sz] + first for i in range((len(k.raw) - 4) // sz))
    if not live:   # the preview cape stands still with the body; the live one stays on its bone and swings
        bones['Cape'].raw = b''
        bones['Body'].raw = b''.join(struct.pack('<If', v, w) for v, w in struct.iter_unpack('<If', bones['Body'].raw) if v not in cape)
        bones['Body'].raw += b''.join(struct.pack('<If', v, 1.0) for v in sorted(cape))
    open(dst, 'wb').write(dump(root))
    print('wrote', dst, len(moved) // 3, 'cape triangles')


if __name__ == '__main__':
    if sys.argv[1] == '--cape':
        add_cape(sys.argv[2], sys.argv[3])
    elif sys.argv[1] == '--live-cape':
        add_cape(sys.argv[2], sys.argv[3], live=True)
    else:
        main(sys.argv[1], sys.argv[2])
