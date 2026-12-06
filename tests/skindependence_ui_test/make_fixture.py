# Writes the client's skin_data.lua fixture this test expects (3 skins, 2 capes), like the launcher would.
# usage: python3 -I make_fixture.py <path of skin_data.lua>
import sys, zlib, struct, base64
def png(w, h, rgb):
    raw = b"".join(b"\0" + bytes(rgb + (255,)) * w for _ in range(h))
    def chunk(k, d): return struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d) & 0xffffffff)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
def b64(w, h, rgb): return base64.b64encode(png(w, h, rgb)).decode()
skins = [("Blue Slim", "slim", (40, 80, 200)), ("Green HD", "wide", (40, 160, 70)), ("Red Checker", "wide", (200, 40, 40))]
capes = [("Orange", (230, 140, 30)), ("Purple", (130, 50, 170))]
out = ["return {", "  skins = {"]
for n, m, c in skins: out.append('    { name = "%s", model = "%s", h = 64, png = "%s" },' % (n, m, b64(64, 64, c)))
out += ["  },", "  capes = {"]
for n, c in capes: out.append('    { name = "%s", png = "%s" },' % (n, b64(64, 32, c)))
out += ["  },", "}"]
open(sys.argv[1], "w").write("\n".join(out) + "\n")
