// Le forme comuni a tutti i modelli. Un modello è un albero di gruppi: `add` ci mette un pezzo di un certo colore,
// `move` crea un gruppo che nel gioco si muove da solo. un reperto è alto circa 4 unità (build.mjs lo ingrandisce), y = 0 è terra, +z guarda chi osserva.
import * as THREE from 'three';
export const { PI, sin, cos, min, max, abs, floor, sqrt, hypot, atan2, sign } = Math;
export const TAU = PI * 2;
export const V = (x, y, z) => new THREE.Vector3(x, y, z);

// Una tinta: colore + materia. Pezzi della stessa tinta diventano una mesh sola.
const tint = kind => color => `${kind}:${color}`;
export const paint = tint('Paint'), metal = tint('Metal'), glass = tint('Glass'), glow = tint('Neon'), gem = tint('Gem');
export const GOLD = metal('FFB52E'), SILVER = metal('DCE4F2'), ROSE = metal('EE9670'), IRON = metal('59606F'), BRASS = metal('D8963A');
export const WOOD = paint('7A3E1C'), OAK = paint('B0713A'), IVORY = paint('FFF3DC'), MARBLE = paint('F6EFE6'), NIGHT = paint('231C52');
export const STONE = paint('8D8798'), BASALT = paint('33283A'), SAND = paint('F2CB82'), LEAF = paint('2F9A57'), LIME = paint('7CCB3F'), BONE = paint('F3E6CB'), SNOW = paint('F4FAFF');
export const RED = paint('E2355A'), BLUE = paint('2A62E8'), LAPIS = paint('1F3FB8'), TEAL = paint('15958E'), TURQ = paint('2CC8BE');
export const ICE = gem('86DEFF'), DEEP = gem('3E8BFF'), RUBY = gem('FF3158'), EMERALD = gem('23D67F'), SAPPHIRE = gem('2FB4FF'), AMETHYST = gem('B05CFF'), AMBER = gem('FF9A1E');
export const LAVA = glow('FF6A1A'), SUN = glow('FFD04A'), LIGHT = glow('FFFFFF'), CYAN = glow('5FE8FF'), PINK = glow('FF6AD0'), VIOLET = glow('A66BFF');
export const PANE = glass('D8F2FF');

export const node = (parent, x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0, s = 1) => {
  const g = new THREE.Group(); g.position.set(x, y, z); g.rotation.set(rx, ry, rz); g.scale.setScalar(s); parent?.add(g); return g;
};
export function add(parent, geometry, color, x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0, sx = 1, sy = sx, sz = sx) {
  const m = new THREE.Mesh(geometry); m.userData.tint = color;
  m.position.set(x, y, z); m.rotation.set(rx, ry, rz); m.scale.set(sx, sy, sz); parent.add(m); return m;
}
// Il gruppo si muove attorno alla propria origine. kind: spin (giri/s), swing e flap (ampiezza in radianti, oscillazioni/s), bob (stud, oscillazioni/s)
export const move = (parent, kind, axis, amount, speed, x = 0, y = 0, z = 0, phase = 0) => {
  const g = node(parent, x, y, z); g.userData.motion = { kind, axis, amount, speed, phase }; return g;
};

export const ball = (r, d = 14) => new THREE.SphereGeometry(r, d, max(6, d * .7 | 0));
export const box = (x, y, z) => new THREE.BoxGeometry(x, y, z);
export const cyl = (top, bottom, h, s = 16) => new THREE.CylinderGeometry(top, bottom, h, s);
export const cone = (r, h, s = 14) => new THREE.ConeGeometry(r, h, s);
export const torus = (r, t, s = 32, k = 8, arc = TAU) => new THREE.TorusGeometry(r, t, k, s, arc);
export const rock = (r, d = 1) => new THREE.IcosahedronGeometry(r, d);
export const octa = r => new THREE.OctahedronGeometry(r);
// Il profilo gira attorno a y; se è scritto dall'alto in basso si rovescia da solo, così le facce guardano fuori
export function lathe(p, s = 24, from = 0, arc = TAU) {
  const loop = [...p, [0, p.at(-1)[1]], [0, p[0][1]]]; let area = 0; loop.forEach(([x, y], i) => { const [u, v] = loop[(i + 1) % loop.length]; area += x * v - u * y; });
  return new THREE.LatheGeometry((area < 0 ? [...p].reverse() : p).map(q => new THREE.Vector2(...q)), s, from, arc);
}
export const tube = (p, r, s = 24, k = 7, closed = false) => closed ? new THREE.TubeGeometry(new THREE.CatmullRomCurve3(p.map(q => V(...q)), true), s, r, k, true) : horn(p, () => r, s, k);
// Un tubo che cambia spessore, chiuso alle punte: r(u) con u da 0 a 1
export function horn(p, r, s = 14, k = 8) {
  const c = new THREE.CatmullRomCurve3(p.map(q => V(...q))), n = s + 2, g = new THREE.TubeGeometry(c, n, 1, k), a = g.attributes.position, f = c.computeFrenetFrames(n);
  for (let i = 0; i <= n; i++) { const u = min(1, max(0, (i - 1) / s)), o = c.getPointAt(u), w = i && i < n ? max(.004, r(u)) : .001; for (let j = 0; j <= k; j++) { const v = j / k * TAU, x = -cos(v) * w, y = sin(v) * w, N = f.normals[i], B = f.binormals[i]; a.setXYZ(i * (k + 1) + j, o.x + x * N.x + y * B.x, o.y + x * N.y + y * B.y, o.z + x * N.z + y * B.z); } }
  g.computeVertexNormals(); return g;
}
export const flat = g => { g = g.index ? g.toNonIndexed() : g; g.computeVertexNormals(); return g; }; // facce nette
export const crystal = (r, h, s = 6) => flat(lathe([[0, 0], [r * .8, 0], [r, h * .7], [0, h]], s));
export const cut = (r, s = 8) => flat(lathe([[0, -r], [r, r * .15], [r * .62, r * .55], [0, r * .55]], s));
export const shape = (p, curve) => { const s = new THREE.Shape(); if (curve) curve(s); else p.forEach((q, i) => s[i ? 'lineTo' : 'moveTo'](...q)); return s; };
export function extrude(s, depth, bevel = .03, curve = 8) {
  const g = new THREE.ExtrudeGeometry(s, { depth, bevelEnabled: bevel > 0, bevelSize: bevel, bevelThickness: bevel, bevelSegments: 1, curveSegments: curve });
  g.translate(0, 0, -depth / 2); return g;
}
export const starShape = (n, R, r) => shape(Array.from({ length: n * 2 }, (_, i) => { const a = i * PI / n + PI / 2, k = i % 2 ? r : R; return [cos(a) * k, sin(a) * k]; }));
export const star = (r, d = .1, n = 5, inner = .48) => extrude(starShape(n, r, r * inner), d, r * .1);
export const moon = (r, d = .1) => extrude(shape(null, s => { s.absarc(0, 0, r, .6, TAU - .6, false); s.absarc(r * .62, 0, r * .6, TAU - 1.25, 1.25, true); }), d, r * .08, 14);
export const heart = (r, d = .1) => extrude(shape(null, s => { s.moveTo(0, -r); s.bezierCurveTo(-r * 1.6, r * .1, -r * .8, r * 1.2, 0, r * .45); s.bezierCurveTo(r * .8, r * 1.2, r * 1.6, r * .1, 0, -r); }), d, r * .12);
export function gear(r, teeth, d = .12) {
  const s = shape(Array.from({ length: teeth * 4 }, (_, i) => { const a = (floor(i / 4) + [0, .22, .5, .72][i % 4]) / teeth * TAU, k = [.82, 1, 1, .82][i % 4] * r; return [cos(a) * k, sin(a) * k]; }));
  for (let i = 0; i < 5; i++) { const h = new THREE.Path(), a = i / 5 * TAU; h.absarc(cos(a) * r * .48, sin(a) * r * .48, r * .17, 0, TAU, true); s.holes.push(h); }
  return extrude(s, d, 0, 6);
}
export const ring = (R, r, d, bevel = .03, seg = 20) => { const s = new THREE.Shape(); s.absarc(0, 0, R, 0, TAU); const h = new THREE.Path(); h.absarc(0, 0, r, 0, TAU, true); s.holes.push(h); return extrude(s, d, bevel, seg); };
export function petal(len, wide, curl = .34, cup = .28, thick = .05) { // un petalo pieno, con due facce
  const side = (o, flip) => {
    const p = new THREE.PlaneGeometry(1, 1, 5, 7), a = p.attributes.position;
    for (let i = 0; i < a.count; i++) { const u = a.getX(i) * 2, v = a.getY(i) + .5, k = wide * max(.02, sin(PI * v ** .75)) ** .8; a.setXYZ(i, u * k * .5, v * len, u * u * cup * k + curl * len * v * v - .1 * v + o * (1 - u * u) * sin(PI * v)); }
    if (flip) { const x = p.index.array; for (let i = 0; i < x.length; i += 3) [x[i], x[i + 1]] = [x[i + 1], x[i]]; } p.computeVertexNormals(); return p;
  };
  return [side(thick, false), side(-thick, true)];
}
export const around = (n, fn, from = 0) => { for (let i = 0; i < n; i++) fn(i / n * TAU + from, i); };
export const seeded = s => () => (s = (s * 16807) % 2147483647) / 2147483647;

// ---- pezzi ricorrenti
export function petals(parent, n, len, wide, open, color, twist = 0, y = 0, curl, cup) {
  const g = petal(len, wide, curl, cup); around(n, a => { const h = node(parent, 0, y, 0, 0, a + twist); for (const p of g) add(h, p, color, 0, 0, .1, open); });
}
export function crystals(parent, n, r, h, colors, spread = .6, seed = 3, y = 0, tilt = .6) {
  const rnd = seeded(seed); for (let i = 0; i < n; i++) { const a = i * 2.4, d = spread * sqrt((i + .5) / n), k = h * (.45 + rnd() * .55) * (1.35 - d / spread * .6); add(parent, crystal(r * (.7 + rnd() * .6), k), colors[i % colors.length], cos(a) * d, y, sin(a) * d, sin(a) * d * tilt, rnd() * 3, -cos(a) * d * tilt); }
}
export function rocks(parent, list, color) { const rnd = seeded(list.length + 5); for (const [r, x, y, z, s = .8] of list) add(parent, rock(r), color, x, y, z, rnd() * 3, rnd() * 3, 0, 1, s, 1); }
export function foot(parent, r, color, jewel = RUBY, trim = GOLD) { // piede tornito
  add(parent, lathe([[0, 0], [r, 0], [r, .14], [r * .92, .24], [r * .9, .3]], 28), trim);
  add(parent, lathe([[r * .9, .28], [r * .86, .48], [r * .68, .6], [0, .6]], 28), color);
  add(parent, torus(r * .69, .06, 28, 6), trim, 0, .6, 0, PI / 2);
  if (jewel) around(8, a => add(parent, cut(.1, 6), jewel, cos(a) * r * .88, .4, sin(a) * r * .88, PI / 2, 0, -a + PI / 2));
}
export function tree(parent, x, y, z, s = 1, leaf = LEAF, trunk = WOOD) { add(parent, cyl(.05 * s, .07 * s, .3 * s, 5), trunk, x, y + .15 * s, z); for (let k = 0; k < 3; k++) add(parent, cone((.3 - k * .07) * s, .36 * s, 7), leaf, x, y + (.4 + k * .2) * s, z); }
export function palm(parent, x, y, z, s = 1, leaf = LEAF, trunk = OAK) {
  const g = node(parent, x, y, z, 0, 0, 0, s); add(g, horn([[0, 0, 0], [.12, .6, 0], [.35, 1.25, 0]], u => .1 - .04 * u, 6, 6), trunk);
  around(7, a => add(g, horn([[.35, 1.25, 0], [.35 + cos(a) * .4, 1.45, sin(a) * .4], [.35 + cos(a) * .8, 1.05, sin(a) * .8]], u => .11 * sin(PI * min(1, u * .9 + .1)) + .01, 5, 4), leaf)); return g;
}
export function skull(parent, s, x, y, z, color = BONE, dark = NIGHT) { const g = node(parent, x, y, z, 0, 0, 0, s); add(g, ball(.5, 12), color, 0, .15, 0, 0, 0, 0, 1, .92, .95); add(g, box(.5, .3, .4), color, 0, -.3, .12); for (const d of [1, -1]) add(g, ball(.15, 8), dark, d * .19, .1, .38); add(g, cone(.07, .12, 4), dark, 0, -.08, .46); for (let i = -1; i < 2; i++) add(g, box(.03, .16, .03), dark, i * .13, -.36, .33); return g; }
export function bolt(points, r) { return tube(points, r, points.length * 2, 4); } // crepe, vene
export function flame(parent, s, x, y, z, a = LAVA, b = SUN) { const f = (k, c, o) => add(parent, lathe([[0, 0], [.32 * k, .18 * k], [.36 * k, .42 * k], [.2 * k, .85 * k], [0, 1.4 * k]], 9), c, x, y + o, z); f(s, a, 0); f(s * .62, b, .02 * s); }
export function snow(parent, r, n, y) { around(n, (a, i) => add(parent, ball(.22 + (i % 3) * .06, 8), SNOW, cos(a) * r, y, sin(a) * r, 0, 0, 0, 1.3, .6, 1.3)); }
export function icicles(parent, r, n, y, color = ICE) { around(n, (a, i) => add(parent, cone(.09, .35 + (i * 7 % 5) * .13, 5), color, cos(a) * r, y - .18 - (i * 7 % 5) * .06, sin(a) * r, PI)); }
export function lid(parent, w, r, wood, trim, bands) { const c = (R, W, t, x) => { const g = new THREE.CylinderGeometry(R, R, W, 14, 1, false, 0, PI); g.rotateZ(PI / 2); add(parent, g, t, x, 0, r); }; c(r, w, wood, 0); add(parent, box(w, .03, r * 2), wood, 0, 0, r); for (const x of bands) c(r * 1.05, w * .09, trim, x); } // coperchio bombato, cerniera in z = 0
