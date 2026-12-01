// Draws original demo skins (64x64) and capes (64x32) for the wiki screenshots. No third-party art.
// usage: node tools/make_wiki_skins.js <outdir>   (writes <outdir>/skins/*.png and <outdir>/capes/*.png)
const fs = require('fs'), zlib = require('zlib'), path = require('path');
function png(w, h, px) {
  const raw = Buffer.alloc((w * 4 + 1) * h);
  for (let y = 0; y < h; y++) { raw[y * (w * 4 + 1)] = 0; px.copy(raw, y * (w * 4 + 1) + 1, y * w * 4, (y + 1) * w * 4); }
  const crcT = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; crcT[n] = c >>> 0; }
  const crc = (b) => { let c = 0xffffffff; for (const x of b) c = crcT[(c ^ x) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
  const chunk = (t, d) => { const l = Buffer.alloc(4); l.writeUInt32BE(d.length); const td = Buffer.concat([Buffer.from(t), d]); const c = Buffer.alloc(4); c.writeUInt32BE(crc(td)); return Buffer.concat([l, td, c]); };
  const ih = Buffer.alloc(13); ih.writeUInt32BE(w, 0); ih.writeUInt32BE(h, 4); ih[8] = 8; ih[9] = 6;
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ih), chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);
}
class Img {
  constructor(w, h) { this.w = w; this.h = h; this.p = Buffer.alloc(w * h * 4); }
  set(x, y, c) { if (x < 0 || y < 0 || x >= this.w || y >= this.h) return; const i = (y * this.w + x) * 4; this.p[i] = c[0]; this.p[i + 1] = c[1]; this.p[i + 2] = c[2]; this.p[i + 3] = c[3] === undefined ? 255 : c[3]; }
  rect(x, y, w, h, c, noise) { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const n = noise ? ((((x + i) * 7 + (y + j) * 13) % 5) - 2) * noise : 0; this.set(x + i, y + j, [c[0] + n, c[1] + n, c[2] + n]); } }
  save(f) { fs.writeFileSync(f, png(this.w, this.h, this.p)); }
}
const sh = (c, k) => c.map((v) => Math.max(0, Math.min(255, Math.round(v * k))));
// a cuboid's unfolded faces at (u,v) with size w,h,d; front colour c, sides darker, top lighter
function box(im, u, v, w, h, d, c, nz) {
  im.rect(u + d, v, w, d, sh(c, 1.12), nz); im.rect(u + d + w, v, w, d, sh(c, 0.7), nz);
  im.rect(u, v + d, d, h, sh(c, 0.85), nz); im.rect(u + d, v + d, w, h, c, nz);
  im.rect(u + d + w, v + d, d, h, sh(c, 0.85), nz); im.rect(u + 2 * d + w, v + d, w, h, sh(c, 0.8), nz);
}
function skin(o) {
  const im = new Img(64, 64);
  box(im, 0, 0, 8, 8, 8, o.skin, 3);                                   // head
  im.rect(8, 8, 8, 3, o.hair, 4); im.rect(8, 11, 1, 2, o.hair); im.rect(15, 11, 1, 2, o.hair); // fringe + sideburns
  im.rect(8, 0, 8, 8, o.hair, 4); im.rect(0, 8, 8, 3, o.hair, 4); im.rect(16, 8, 8, 8, o.hair, 4); im.rect(24, 8, 8, 8, o.hair, 4); // hair on top/back/sides
  im.rect(8, 8, 8, 3, o.hair, 4);
  im.rect(9, 12, 2, 1, [255, 255, 255]); im.rect(13, 12, 2, 1, [255, 255, 255]); im.rect(10, 12, 1, 1, o.eye); im.rect(13, 12, 1, 1, o.eye); im.rect(11, 14, 2, 1, sh(o.skin, 0.7)); // face
  box(im, 16, 16, 8, 12, 4, o.top, 3); box(im, 40, 16, 4, 12, 4, o.top, 3); box(im, 32, 48, 4, 12, 4, o.top, 3); // torso + arms
  im.rect(44, 16 + 4 + 9, 4, 3, o.skin); im.rect(36, 48 + 4 + 9, 4, 3, o.skin);                                  // hands
  box(im, 0, 16, 4, 12, 4, o.legs, 3); box(im, 16, 48, 4, 12, 4, o.legs, 3);                                      // legs
  im.rect(4, 16 + 4 + 9, 4, 3, o.boots, 3); im.rect(20, 48 + 4 + 9, 4, 3, o.boots, 3);                           // boots
  if (o.belt) im.rect(20, 16 + 4 + 9, 8, 1, o.belt);
  if (o.emblem) im.rect(22, 16 + 4 + 3, 4, 4, o.emblem);
  return im;
}
function cape(c1, c2, kind) {
  const im = new Img(64, 32);
  for (let y = 0; y < 17; y++) im.rect(0, y, 22, 1, sh(c1, 1.1 - y * 0.018), 2);          // cloth, darker toward the hem
  const px = (x, y) => { if (x >= 0 && x < 22 && y >= 0 && y < 17) im.set(x, y, c2); };
  const draw = (cx, cy) => {                                                                  // emblem centred at (cx,cy), drawn on both halves
    if (kind === 'moon') for (let y = -3; y <= 3; y++) for (let x = -3; x <= 3; x++) { const a = x * x + y * y <= 10, b = (x - 2) * (x - 2) + y * y <= 8; if (a && !b) px(cx + x, cy + y); }
    if (kind === 'star') for (let y = -3; y <= 3; y++) for (let x = -3; x <= 3; x++) if (Math.abs(x) + Math.abs(y) <= 3 && (x === 0 || y === 0 || Math.abs(x) + Math.abs(y) <= 2)) px(cx + x, cy + y);
    if (kind === 'crest') for (let y = -3; y <= 3; y++) for (let x = -2; x <= 2; x++) if (Math.abs(x) <= 2 - Math.max(0, y - 1)) px(cx + x, cy + y);
    if (kind === 'wave') for (let k = 0; k < 3; k++) for (let x = -3; x <= 3; x++) px(cx + x, cy - 2 + k * 2 + ((x + 9) % 2 === 0 ? 0 : 1));
  };
  draw(5, 8); draw(16, 8);                                                                    // (front half x 1..10, back half x 12..21)
  for (const [x0, w] of [[0, 11], [11, 11]]) { im.rect(x0, 0, w, 1, sh(c1, 0.6)); im.rect(x0, 16, w, 1, c2); im.rect(x0, 0, 1, 17, sh(c1, 0.7)); }
  return im;
}
const out = process.argv[2]; fs.mkdirSync(path.join(out, 'skins'), { recursive: true }); fs.mkdirSync(path.join(out, 'capes'), { recursive: true });
const S = {
  Ranger: { skin: [224, 172, 135], hair: [92, 58, 34], eye: [40, 90, 60], top: [60, 120, 70], legs: [96, 78, 56], boots: [60, 44, 30], belt: [140, 100, 50] },
  Miner: { skin: [198, 140, 104], hair: [40, 30, 28], eye: [60, 60, 60], top: [105, 45, 40], legs: [70, 80, 110], boots: [50, 50, 55], emblem: [230, 220, 90] },
  Mage: { skin: [240, 200, 170], hair: [210, 210, 225], eye: [90, 70, 200], top: [90, 60, 170], legs: [60, 40, 110], boots: [30, 25, 50], belt: [230, 190, 60], emblem: [120, 220, 240] },
  Knight: { skin: [230, 185, 150], hair: [150, 110, 60], eye: [50, 90, 150], top: [150, 155, 165], legs: [110, 115, 125], boots: [70, 70, 80], belt: [160, 40, 40], emblem: [170, 40, 40] },
  Scout: { skin: [150, 100, 70], hair: [20, 20, 20], eye: [60, 40, 20], top: [200, 90, 60], legs: [50, 90, 100], boots: [230, 230, 230], belt: [250, 220, 120] },
  Smith: { skin: [215, 160, 125], hair: [160, 60, 30], eye: [40, 40, 40], top: [90, 80, 75], legs: [55, 50, 50], boots: [35, 30, 30], emblem: [230, 130, 40] },
};
for (const k in S) skin(S[k]).save(path.join(out, 'skins', k + '.png'));
cape([40, 90, 160], [235, 240, 255], 'wave').save(path.join(out, 'capes', 'Harbor.png'));
cape([150, 40, 50], [240, 190, 60], 'crest').save(path.join(out, 'capes', 'Ember.png'));
cape([30, 110, 80], [200, 240, 210], 'star').save(path.join(out, 'capes', 'Meadow.png'));
cape([60, 40, 110], [240, 200, 80], 'moon').save(path.join(out, 'capes', 'Dusk.png'));
cape([200, 205, 215], [70, 80, 100], 'crest').save(path.join(out, 'capes', 'Slate.png'));
console.log('wrote', Object.keys(S).length, 'skins, 5 capes to', out);
