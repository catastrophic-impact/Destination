"""Builds preview-only meshes for Tameful's pet window (dev-time; results committed in mods/tameful/models).

  make_preview_models.py <local/reference/mineclonia/mods/ENTITIES/mobs_mc/models> <mods/tameful/models>

Why: in the world Mineclonia sets the chicken's head bone every step with set_bone_override (mcl_mobs/effects.lua check_head_swivel):
absolute position (0, bone_eye_height, horizontal_head_height) = (0, 4, -0.3) and absolute rotation 0 (nobody to look at). The engine applies an
absolute override by REPLACING the joint's local position and rotation each frame (src/client/content_cao.cpp, on-animate callback:
bone->setPosition / setRotation), i.e. it replaces what the animation keyframes (KEYS chunk) give. A formspec model[] cannot set bones, so it plays the
file's own keyframes, where head.control is turned 90 degrees (the child `head` bone carries another +90 about x, which the override cancels).
So the preview mesh is the same file with the KEYS of head.control rewritten to the override: position (0, 4, -0.3), rotation identity, in every frame.
The NODE header (rest pose / bind pose) is left alone. Only Python 3 standard library; reuses the b3d chunk reader of make_skin_model.py."""
import os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_skin_model as m

def main(src, dst, node='head.control', pos=(0.0, 4.0, -0.3)):
    data = open(src, 'rb').read()
    root = m.parse(data, 0, len(data))
    hit = []
    def fix(c):
        if c.tag == 'NODE' and m.node_name(c) == node:
            for k in c.children:
                if k.tag != 'KEYS': continue
                flags = struct.unpack('<I', k.raw[:4])[0]
                body = k.raw[4:]
                per = 4 + (12 if flags & 1 else 0) + (12 if flags & 2 else 0) + (16 if flags & 4 else 0)
                out = bytearray(k.raw[:4])
                for off in range(0, len(body) - per + 1, per):
                    frame = body[off:off + 4]
                    o = off + 4
                    rec = bytearray(frame)
                    if flags & 1: rec += struct.pack('<3f', *pos); o += 12
                    if flags & 2: rec += body[o:o + 12]; o += 12                     # scale untouched
                    if flags & 4: rec += struct.pack('<4f', 1, 0, 0, 0); o += 16      # quaternion w,x,y,z = identity
                    out += rec
                k.raw = bytes(out)
                hit.append(node)
    m.walk(root, fix)
    assert hit, 'KEYS of ' + node + ' not found'
    open(dst, 'wb').write(m.dump(root))

# mesh file -> (head bone, bone_eye_height, horizontal_head_height) from the mob definitions (mobs_mc/<mob>.lua); output name tameful_preview_<x>.b3d
MOBS = {
    'mobs_mc_chicken.b3d': ('head.control', 4, -0.3),
    'mobs_mc_llama.b3d': ('head.control', 11, 0),
}

if __name__ == '__main__':
    # make_preview_models.py <dir with the Mineclonia models> <dir to write>  -> every mesh in MOBS
    for mesh, (bone, eye, horiz) in MOBS.items():
        main(os.path.join(sys.argv[1], mesh), os.path.join(sys.argv[2], 'tameful_preview_' + mesh.replace('mobs_mc_', '')), node=bone, pos=(0.0, float(eye), float(horiz)))
