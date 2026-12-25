import * as THREE from 'three';
import * as K from './kit.mjs';
const { PI, TAU, floor, sin, cos, max, min, abs, sqrt, V, add, node, move, around, ball, box, cyl, cone, torus, octa, lathe, tube, horn, extrude, shape, petals, rock, flat, paint, glow, GOLD, SILVER, IRON, WOOD, IVORY, TURQ, CYAN } = K;
const PINE = paint('582733'), SCARLET = paint('D6243E'), INK = paint('192039'), SEA = paint('09607A'), MINT = glow('80FFDC');
const plate = (p, t, b = .015) => extrude(shape(p), t, b);
const hoop = (g, y, r, t, c = GOLD, n = 24) => add(g, torus(r, t, n, 5), c, 0, y, 0, PI / 2);
function shield(g, r, x, y, z, c = SCARLET, turn = 0) {
  const h = node(g, x, y, z, 0, turn, 0, r);
  add(h, cyl(1, 1, .32, 14), GOLD, 0, 0, 0, PI / 2); add(h, cyl(.86, .86, .36, 14), c, 0, 0, .04, PI / 2);
  around(2, a => add(h, lathe([[0, .25], [.85, .25], [.85, .2]], 4, a + .35, PI / 2), IVORY, 0, 0, 0, PI / 2));
  add(h, lathe([[.43, .2], [.38, .37], [.2, .52], [0, .55]], 8), GOLD, 0, 0, 0, PI / 2); return h;
}
function prow(g, c, trim, small = false, eye = CYAN) {
  add(g, plate([[-.56, 0], [-.06, .7], [-.16, 1.14], [-.35, 1.47], [.02, 1.35], [.27, 1.18], [.58, 1.24], [.63, 1.02], [.18, .95], [.46, .84], [.16, .79], [.24, .42], [.07, .07]], .29, .04), c);
  add(g, horn([[0, 1.29, 0], [-.29, 1.52, 0], [-.42, 1.81, 0]], u => .14*(1-u), 6, 6), trim);
  for (const d of [-1, 1]) {
    add(g, octa(eye === SCARLET ? .135 : .105), eye, .095, 1.16, d*.19, 0, 0, -.35, 1.2, .65, .45);
    if (small) continue;
    add(g, tube([[-.38, .08, .18*d], [-.02, .44, .19*d], [-.02, .83, .19*d], [-.14, 1.18, .19*d]], .041, 8, 5), trim);
    add(g, octa(.055), trim, .49, 1.13, .19*d);
  }
}
// ---- CRETA: solidi fusi l'uno nell'altro e poi coperti di triangoli. f(x, y, z) è la distanza dalla pelle (negativa dentro), f.b la scatola che lo contiene.
const clay = (b, f) => Object.assign(f, { b });
const egg = (x, y, z, a, b = a, c = a, rx = 0, ry = 0, rz = 0) => {
  const m = new THREE.Matrix4().makeRotationFromEuler(new THREE.Euler(rx, ry, rz)).elements, R = max(a, b, c), [A, B, C] = rx || ry || rz ? [R, R, R] : [a, b, c];
  return clay([x - A, y - B, z - C, x + A, y + B, z + C], (X, Y, Z) => { const u = X - x, v = Y - y, w = Z - z, p = (m[0] * u + m[1] * v + m[2] * w) / a, q = (m[4] * u + m[5] * v + m[6] * w) / b, s = (m[8] * u + m[9] * v + m[10] * w) / c, k = sqrt(p * p + q * q + s * s); return k < 1e-5 ? -min(a, b, c) : k * (k - 1) / sqrt((p / a) ** 2 + (q / b) ** 2 + (s / c) ** 2); });
};
const smooth = (p, n) => p.length < 3 ? p : new THREE.CatmullRomCurve3(p.map(q => V(...q))).getPoints(n * (p.length - 1)).map((v, i) => { const t = i / n, k = min(p.length - 2, floor(t)); return [v.x, v.y, v.z, (p[k][3] ?? 0) + ((p[k + 1][3] ?? 0) - (p[k][3] ?? 0)) * (t - k)]; });
const limb = (points, n = 3) => { // zampe, colli, code: [x, y, z, raggio]
  const p = smooth(points, n), b = [0, 1, 2].map(i => min(...p.map(q => q[i] - q[3]))).concat([0, 1, 2].map(i => max(...p.map(q => q[i] + q[3]))));
  return clay(b, (X, Y, Z) => { let d = 1e9; for (let i = 1; i < p.length; i++) { const [ax, ay, az, r] = p[i - 1], [bx, by, bz, s] = p[i], x = bx - ax, y = by - ay, z = bz - az, u = X - ax, v = Y - ay, w = Z - az, t = min(1, max(0, (u * x + v * y + w * z) / (x * x + y * y + z * z))); d = min(d, sqrt((u - x * t) ** 2 + (v - y * t) ** 2 + (w - z * t) ** 2) - r - (s - r) * t); } return d; });
};
const melt = (a, b, k) => { const h = max(k - abs(a - b), 0) / k; return min(a, b) - h * h * k / 4; };
const join = (k, ...f) => clay([0, 1, 2].map(i => min(...f.map(g => g.b[i]))).concat([3, 4, 5].map(i => max(...f.map(g => g.b[i])))), (x, y, z) => { let d = f[0](x, y, z); for (let i = 1; i < f.length; i++) d = melt(d, f[i](x, y, z), k); return d; });
const twin = f => clay([-max(abs(f.b[0]), abs(f.b[3])), f.b[1], f.b[2], max(abs(f.b[0]), abs(f.b[3])), f.b[4], f.b[5]], (x, y, z) => f(abs(x), y, z)); // specchiato
const slope = (f, x, y, z, e = .01) => { const a = f(x + e, y, z) - f(x - e, y, z), b = f(x, y + e, z) - f(x, y - e, z), c = f(x, y, z + e) - f(x, y, z - e), l = sqrt(a * a + b * b + c * c) || 1; return [a / l, b / l, c / l]; };
const stick = (f, x, y, z, lift = 0) => { for (let i = 0; i < 12; i++) { const d = f(x, y, z) - lift, n = slope(f, x, y, z); x -= n[0] * d * .8; y -= n[1] * d * .8; z -= n[2] * d * .8; } return [x, y, z]; }; // il punto della pelle più vicino
function sculpt(f, c = .1, faceted) { // c = lato dei triangoli
  const o = [0, 1, 2].map(i => f.b[i] - c * 1.6), n = [0, 1, 2].map(i => Math.ceil((f.b[i + 3] - f.b[i]) / c + 3.2) + 1), [nx, ny, nz] = n, at = (i, j, k) => i + nx * (j + ny * k), v = new Float32Array(nx * ny * nz), id = new Int32Array(v.length).fill(-1), P = [], N = [], X = [];
  for (let k = 0; k < nz; k++) for (let j = 0; j < ny; j++) for (let i = 0; i < nx; i++) v[at(i, j, k)] = f(o[0] + i * c, o[1] + j * c, o[2] + k * c);
  for (let k = 0; k < nz - 1; k++) for (let j = 0; j < ny - 1; j++) for (let i = 0; i < nx - 1; i++) {
    let m = 0, s = [0, 0, 0]; for (let e = 0; e < 3; e++) for (let q = 0; q < 4; q++) { const a = [q & 1, q >> 1], A = [0, 0, 0]; A[(e + 1) % 3] = a[0]; A[(e + 2) % 3] = a[1]; const B = [...A]; B[e] = 1; const p = v[at(i + A[0], j + A[1], k + A[2])], r = v[at(i + B[0], j + B[1], k + B[2])]; if (p < 0 !== r < 0) { const t = p / (p - r); A[e] = t; m++; s = s.map((w, d) => w + A[d]); } }
    if (!m) continue; let p = [i, j, k].map((w, d) => o[d] + (w + s[d] / m) * c); const p0 = p;
    for (let r = 0; r < 4; r++) { const d = max(-c / 2, min(c / 2, f(...p))), g = slope(f, ...p); p = p.map((w, e) => max(p0[e] - c * .5, min(p0[e] + c * .5, w - g[e] * d * .8))); }
    id[at(i, j, k)] = P.length / 3; P.push(...p); N.push(...slope(f, ...p, c * .3));
  }
  for (let k = 1; k < nz - 1; k++) for (let j = 1; j < ny - 1; j++) for (let i = 1; i < nx - 1; i++) for (let e = 0; e < 3; e++) {
    const A = [i, j, k], B = [i, j, k]; B[e]++; const a = v[at(...A)] < 0; if (a === v[at(...B)] < 0) continue; const u = (e + 1) % 3, w = (e + 2) % 3, q = (du, dw) => { const C = [i, j, k]; C[u] -= du; C[w] -= dw; return id[at(...C)]; }, [p, r, s, t] = [q(1, 1), q(0, 1), q(0, 0), q(1, 0)]; a ? X.push(p, r, s, p, s, t) : X.push(p, s, r, p, t, s);
  }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(N, 3)); g.setIndex(X); return faceted ? flat(g) : g;
}
const vein = (f, points, r, lift = 0, n = 5, k = 5) => { const p = smooth(points, n).map(q => stick(f, q[0], q[1], q[2], lift)); return horn(p, typeof r === 'function' ? r : () => r, p.length + 1, k); }; // un cordone posato sulla pelle
const dome = (r, h, s = 14) => { const g = lathe([[1, -.12], [1, .32], [.8, .7], [.4, .94], [0, 1]], s); g.rotateX(PI / 2); g.scale(r, r, h); return g; }; // una lente bombata che guarda +z

// ---- DRAGO: i pezzi che tutti i cuccioli hanno in comune
const muzzle = ({ len = .3, w = .42, h = .27, cheek = .34 } = {}) => join(.2, egg(0, .12, 0, .8, .7, .7), twin(egg(.38, -.18, .28, cheek, .3, .34)), egg(0, -.17, .42 + len / 2, w, h, .34 + len / 2), twin(egg(.17, -.02, .68 + len, .12, .1, .1)));
function eye(h, d, { x = .41, y = .14, z = .55, s = 1, turn = .5, tip = -.06, iris = GOLD, dark = INK, shine = IVORY, lid, mood = 0, shut = .2, slit = .72, n = 12, look = 0 } = {}) { // mood > 0 dolce, < 0 fiero
  const e = node(h, d * x, y, z, tip, d * turn, 0, s); add(e, dome(1, 1, n), dark, 0, 0, 0, 0, 0, 0, .305, .365, .13); add(e, dome(1, 1, n), iris, 0, -.01, .055, 0, 0, 0, .28, .34, .12); add(e, dome(1, 1, n), dark, look - d * .02, .01, .125, 0, 0, 0, .25 * slit, .245, .085);
  add(e, dome(1, 1, 8), shine, look + .075, .125, .19, 0, 0, 0, .085, .1, .04); add(e, dome(1, 1, 6), shine, look - .075, -.12, .185, 0, 0, 0, .045, .05, .035);
  if (lid) add(e, new THREE.SphereGeometry(1, 12, 4, 0, TAU, 0, PI * shut), lid, 0, -.02, .02, .5, 0, -d * mood, .345, .41, .235);
}
// Ala di pipistrello: ogni dito è [polso, metà, punta]; tra un dito e l'altro la pelle si gonfia e si smerla
const W = [.75, 1.0, 0], FINGERS = [[W, [1.35, 1.55, .02], [2.2, 1.6, -.15]], [W, [1.4, .95, .08], [2.15, .55, -.1]], [W, [1.15, .5, .08], [1.5, -.15, 0]], [W, [.45, .45, .04], [.05, -.35, 0]]];
function bat(w, skin, bone, { fingers = FINGERS, arm = [[0, 0, 0], [.3, .62, .02], W], r = .085, claw = bone, puff = .16, scallop = .22, n = 4, k = 5 } = {}) {
  const c = fingers.map(p => new THREE.QuadraticBezierCurve3(...p.map(q => V(...q))));
  for (let i = 1; i < c.length; i++) for (const side of [1, -1]) {
    const g = new THREE.PlaneGeometry(1, 1, n, n), a = g.attributes.position; for (let j = 0; j < a.count; j++) { const u = a.getX(j) + .5, v = (a.getY(j) + .5) * (1 - scallop * sin(PI * u)), p = c[i - 1].getPoint(v), q = c[i].getPoint(v), k = sin(PI * u) * sin(PI * min(1, v * .9 + .08)); a.setXYZ(j, p.x + (q.x - p.x) * u, p.y + (q.y - p.y) * u, p.z + (q.z - p.z) * u + puff * k + side * .02 * k); }
    if (side > 0) { const x = g.index.array; for (let j = 0; j < x.length; j += 3) [x[j], x[j + 1]] = [x[j + 1], x[j]]; } g.computeVertexNormals(); add(w, g, skin);
  }
  add(w, horn(arm, u => r * (1.15 - .35 * u), n, k), bone); c.slice(0, -1).forEach(q => add(w, horn(q.getPoints(4).map(v => v.toArray()), u => r * .72 * (1 - u * .8), n, k), bone)); if (claw) add(w, horn([W, [W[0] - .05, W[1] + .2, .05], [W[0] + .1, W[1] + .36, .1]], u => r * .7 * (1 - u) + .01, 3, k), claw);
}
const wings = (parent, x, y, z, make, { open = .5, lean = 0, amount = .3, speed = .5, s = 1 } = {}) => { for (const d of [1, -1]) { const w = move(parent, 'flap', 'y', -d * amount, speed, d * x, y, z); w.rotation.set(lean, d * open, 0); const m = node(w); m.scale.set(d * s, s, s); make(m, d); } };
const pin = (parent, f, x, y, z, lift = 0, s = 1) => { const q = stick(f, x, y, z, lift), n = node(parent, ...q, 0, 0, 0, s); n.quaternion.setFromUnitVectors(V(0, 0, 1), V(...slope(f, ...q))); return n; }; // un appiglio sulla pelle: +z guarda fuori
const smile = (h, f, color, { w = .56, y = -.14, dip = .1, r = .024, fang = IVORY, n = 4, z = .6 } = {}) => { // bocca, narici e due dentini
  const p = [-1, -.55, 0, .55, 1].map(t => [t * w, y - dip * (1 - t * t) - (t ? 0 : -.02), z + .6 * (1 - t * t)]); add(h, vein(f, p, r, .005, n, 4), color);
  if (fang) for (const d of [1, -1]) { const q = stick(f, d * w * .5, y - dip * .8, z + .4); add(h, cone(.065, .17, 5), fang, q[0], q[1] - .07, q[2] - .005, PI); }
};
const nostrils = (h, f, color, len = .3, lift = 0) => { for (const d of [1, -1]) add(pin(h, f, d * .16, .04, 1.0 + len, lift), ball(1, 6), color, 0, 0, 0, 0, 0, 0, .04, .03, .02); };

const { SUN, PANE, OAK, BRASS, BONE, TEAL, LEAF, star, cut, tree, foot } = K;
const PLUM = paint('502663'), FIR = paint('11544D'), SKY = paint('2683BE'), AURORA = glow('55FFAD');
const pair = [-1, 1];
const radial = (g, a, r = 0, y = 0, k = 1) => node(g, r*sin(a), y, r*cos(a), 0, a, 0, k);
function braid(g, r, y, c, b, n = 7, w = .1) {
  for (const d of pair) {
    const p = []; around(n*8, a => {const R = r+d*w*.47*cos(n*a); p.push([R*sin(a), y+d*w*sin(n*a), R*cos(a)]); });
    add(g, tube(p, w*.39, n*8, 5, true), d>0?c:b);
  }
}
function rune(g, x, y, z, k, c = CYAN) {
  const t = node(g, x, y, z, 0, 0, 0, k);
  add(t, box(.065, .69, .05), c);
  for (const d of pair) add(t, box(.062, .32, .06), c, .102, d*.135, .006, 0, 0, d*.74);
}
function raven(g, k, x, y, z, a) {
  const t = node(g, x, y, z, 0, a, 0, k);
  add(t, ball(.35, 10), INK, 0, .44, 0, .55, 0, 0, 1, 1.42, 1); add(t, ball(.29, 10), INK, 0, .87, .21);
  add(t, cone(.129, .42, 6), GOLD, 0, .85, .59, 1.68);
  add(t, octa(.3), INK, 0, .31, -.42, .93, 0, 0, .86, 1.34, .35);
  for (const d of pair) {
    add(t, ball(.062, 6), CYAN, d*.216, .925, .385);
    add(t, ball(.28, 7), SEA, d*.269, .49, -.1, .97, 0, 0, .49, 1.52, .91);
    add(t, box(.09, .18, .23), GOLD, d*.14, .084, .04);
  }
  return t;
}
function tusk(g, d, c = IVORY) {
  add(g, horn([[d*.91, .1, 0], [d*1.16, .23, 0], [d*1.54, .68, 0], [d*1.5, 1.17, 0], [d*1.28, 1.48, 0]], u => .26*(1-u**1.38), 12, 8), c);
  add(g, cyl(.258, .276, .18, 12), GOLD, d*1.12, .21, 0, 0, 0, -d*1.25);
}

function cog(g, x, y, z, r, c) {
  const t = node(g, x, y, z, 0, 0, 0, r);
  add(t, torus(.72, .13, 18, 5), c);
  around(10, a => add(t, box(.24, .29, .19), c, .85*sin(a), .85*cos(a), 0, 0, 0, -a));
  around(3, a => add(t, box(.14, .74, .12), c, .34*sin(a), .34*cos(a), 0, 0, 0, -a));
  add(t, cyl(.23, .23, .31, 8), c, 0, 0, 0, PI/2);
}
function hall(t) {
  add(t, plate([[-.64, 0], [-.64, .67], [0, 1.29], [.64, .67], [.64, 0]], 1.43, .04), WOOD);
  for (const d of pair) {
    add(t, box(1.31, .19, 1.91), OAK, d*.433, .966, 0, 0, 0, -d*.78);
    for (let i = 0; i<4; i++) add(t, box(.21, .18, 1.94), i%2?OAK:GOLD, d*(.24+i*.196), 1.33-i*.194, 0, 0, 0, -d*.78);
    for (const s of pair) {
      add(t, box(1.7, .117, .13), PINE, d*.276, 1.13, s*.98, 0, 0, -d*.78);
      add(t, box(.11, .72, .12), PINE, d*.605, .33, s*.74);
      add(t, box(.24, .29, .09), SUN, d*.426, .38, s*.756);
      add(t, box(.095, .26, .3), SUN, d*.683, .36, s*.35);
    }
    add(t, box(.38, .612, .11), PINE, 0, .286, .76*d);
    add(t, octa(.144), SUN, 0, .87, .762*d);
  }
  add(t, box(.16, .16, 2.06), PINE, 0, 1.446, 0);
}
function mushroom(t, x, y, z, k) {
  const h = node(t, x, y, z, 0, x, -x*.22, k);
  add(h, cyl(.1, .139, .39, 8), BONE, 0, .18);
  add(h, lathe([[0, .31], [.33, .33], [.29, .49], [.16, .63], [0, .66]], 10), SCARLET);
  around(5, a => add(radial(h, a, .25, .53), rock(.069, 0), BONE));
}

const T = [1.72, 1.5, 0];
function oil(g, { body = GOLD, trim = GOLD, jewel, foot = trim, lid = trim, q = 22, squash = .82 }) {
  const b = node(g); b.scale.z = squash; add(b, lathe([[0, 0], [.74, 0], [.78, .1], [.52, .2], [.2, .34], [.26, .5]], q), foot); add(b, lathe([[.2, .42], [.72, .54], [1.04, .8], [1.02, 1.0], [.74, 1.2], [.42, 1.3], [0, 1.32]], q), body); add(b, torus(1.05, .05, q + 6, 5), trim, 0, .9, 0, PI / 2);
  add(g, horn([[.7, .8, 0], [1.2, .74, 0], [1.52, 1.0, 0], [T[0], T[1] - .02, 0]], u => .32 - .19 * u ** .7, 11, q > 12 ? 9 : 7), body); add(g, torus(.15, .05, 14, 5), trim, T[0], T[1], 0, PI / 2, .25);
  add(g, horn([[-.88, .98, 0], [-1.3, 1.36, 0], [-1.68, 1.16, 0], [-1.58, .74, 0], [-1.2, .62, 0], [-.96, .88, 0]], u => .1 - .045 * u, 14, 6), trim); if (jewel) around(8, a => add(g, cut(.12, 6), jewel, cos(a) * 1.06, .9, sin(a) * 1.06 * squash, PI / 2, 0, PI / 2 - a));
  if (lid) { add(b, lathe([[.48, 1.27], [.46, 1.36], [.22, 1.52], [.08, 1.6], [.13, 1.7], [.1, 1.78], [0, 1.88]], min(q, 16)), lid); add(b, torus(.47, .045, q, 5), trim, 0, 1.3, 0, PI / 2); }
}

export const viking = {
  lotus: ['Fjordlight Lotus', g => {
    add(g, lathe([[0, 0], [1.3, 0], [1.53, .12], [1.4, .24], [0, .26]], 24), SEA, 0, 0, 0, 0, 0, 0, 1.16, 1, .72);
    add(g, horn([[-1.79, 1, 0], [-1.16, .66, 0], [0, .52, 0], [1.16, .66, 0], [1.79, 1, 0]], u => .15+.38*sin(PI*u), 16, 10), PINE, 0, .16, 0, 0, 0, 0, 1, .83, 1.6);
    for (const d of [-1, 1]) {
      prow(node(g, 1.63*d, .89, 0, 0, d<0?PI:0), WOOD, GOLD);
      add(g, tube([[-1.66, 1, .16*d], [-1, .86, .47*d], [0, .89, .62*d], [1, .86, .47*d], [1.66, 1, .16*d]], .075, 14, 5), GOLD);
      const h = node(g, 0, 0, 0, 0, d<0?PI:0);
      for (let i = -2; i<=2; i++) shield(h, .271, i*.56, .63+.05*i*i, .825-.07*i*i, i%2?SEA:SCARLET, i*.24);
    }
    const f = move(g, 'spin', 'y', .043, 0, 0, .82);
    petals(f, 8, 1.45, .98, .91, SEA, 0, 0, .14); petals(f, 8, 1.53, .94, .63, TURQ, .39, .04, .16); petals(f, 5, 1.38, .75, .3, MINT, .16, .11, .13);
    const p = move(g, 'bob', 'y', .11, .41, 0, 2.96);
    add(p, lathe([[0, -.4], [.27, -.26], [.32, -.07], [.23, .16], [0, .46]], 10), SEA);
    add(p, torus(.51, .045, 20, 5), GOLD);
    for (const d of [-1, 1]) {
      add(p, octa(.22), CYAN, 0, -.05, d*.29, 0, 0, 0, .66, 1.32, .35);
      add(p, octa(.12), GOLD, 0, .51*d, 0);
      const w = node(g, 0, 0, 0, 0, d<0?PI:0);
      for (const x of [-1, 1]) add(w, horn([[x*.27, .21, 1], [x*.88, .32, .85], [x*1.34, .38, .5], [x*1.58, .18, .37]], u => .104*sin(PI*u), 8, 5), CYAN);
    }
    around(6, (a, i) => add(p, octa(.078), CYAN, cos(a)*.86, sin(i*4)*.32, sin(a)*.86, 0, 0, 0, .7, 1.6, .7));
  }],
  sword: ['Ravenfall', g => {
    const stone = paint('51506B'), moss = paint('208477');
    add(g, lathe([[0, 0], [1.57, 0], [1.72, .14], [1.63, .24], [0, .26]], 24), SEA);
    for (const [x, z, r, y] of [[0, 0, .94, 1.29], [-.91, .16, .58, .95], [.87, -.18, .59, .95], [.64, .83, .37, .56], [-.67, .85, .43, .47], [-.68, -.94, .38, .59]]) {
      const h = node(g, x, 0, z, 0, x);
      add(h, flat(lathe([[r, .19], [r*.91, y*.83], [r*.72, y], [0, y]], 7)), stone);
      add(h, flat(cyl(r*.71, r*.8, .09, 7)), moss, 0, y);
    }
    for (const d of [-1, 1]) {
      const p = node(g, 0, 0, 0, 0, d<0?PI:0);
      for (let i = -1; i<=1; i++) add(p, horn([[i*.16, 1.32, .16], [i*.18, 1.28, .68], [i*.2, 1, .86], [i*.22, .37, .99], [i*.32, .26, 1.42]], u => .12+.045*u, 10, 6), i?TURQ:CYAN);
      for (let i = -2; i<=2; i++) add(p, rock(.16), IVORY, i*.21, .31, 1.28-.04*i*i, 0, i, 0, 1, .8, 1.3);
      for (const [x, y, z, k] of [[1, .91, -.36, 1.16], [1.15, .74, -.025, .78], [.94, .89, .14, .53]]) K.tree(p, x, y, z, k, moss, PINE);
    }
    for (const d of [-1, 1]) {
      const w = node(g, 0, 0, 0, 0, d<0?PI:0);
      add(w, tube([[-.48, .27, 1.41], [0, .28, 1.54], [.48, .27, 1.41]], .028, 8, 4), TURQ);
      for (const x of [-1, 1]) for (let i = 0; i<3; i++) add(w, rock(.086, 0), IVORY, x*(.27+i*.018), .41+i*.087, 1.22-i*.112);
      add(w, rock(.2), stone, 1.26, .28, .63, 0, .5, 0, 1.25, .75, 1);
    }
    const h = node(g, 0, 3.18, 0, 0, .22, -.095);
    add(h, plate([[-.31, 0], [-.23, -1.97], [0, -2.26], [.23, -1.97], [.31, 0]], .11, .06), SILVER);
    for (const d of [-1, 1]) {
      const t = node(h, 0, 0, 0, 0, d<0?PI:0);
      add(t, plate([[-.16, 0], [-.11, -2], [.11, -2], [.16, 0]], .045), INK, 0, 0, .121);
      for (let i = 0; i<3; i++) {
        const q = node(t, 0, -.58-i*.44, .175);
        if (i===1) {
          for (const s of [-1, 1]) for (const b of [-1, 1]) add(q, box(.036, .21, .04), CYAN, s*.052, b*.079, b*.004, 0, 0, s*b*.6);
          continue;
        }
        add(q, box(.035, .35, .043), CYAN);
        for (const s of [-1, 1]) add(q, box(.033, .17, .04), CYAN, s*.05, .04+s*.058, .005, 0, 0, -s*.72);
      }
      add(t, plate([[0, -.2], [.48, -.12], [.93, .09], [1.29, .59], [.68, .31], [.35, .29], [0, .18]], .24, .045), GOLD);
      for (let i = 0; i<3; i++) add(t, plate([[0, 0], [.42, .04], [.8, .36], [.46, .27], [.14, .23]], .19-i*.045, .02), INK, .19-i*.02, -.12-i*.123, 0, 0, 0, -i*.16);
      for (const s of [-1, 1]) for (let i = 0; i<2; i++) add(t, box(.23, .027, .045), GOLD, .54, -.105-i*.144, s*(.115-i*.022), 0, 0, .17-i*.16);
      add(t, plate([[.44, .09], [.61, .43], [.82, .51], [1.04, .39], [1.12, .22], [.88, .28], [.78, .11]], .38, .025), INK);
      for (const s of [-1, 1]) add(t, octa(.09), CYAN, .807, .38, s*.216, 0, 0, .2, 1, .6, .5);
      shield(t, .36, 0, 0, .205);
    }
    add(h, cyl(.136, .145, .94, 10), SCARLET, 0, .58);
    for (let i = 0; i<5; i++) hoop(h, .36+.14*i, .146, .026, GOLD, 12).rotateX(.23);
    add(h, lathe([[.14, .93], [.33, 1.02], [.32, 1.13], [.23, 1.25], [0, 1.32]], 12), GOLD);
    for (const d of [-1, 1]) add(h, octa(.125), CYAN, 0, 1.13, .295*d, 0, 0, 0, 1, 1, .55);
    const r = move(h, 'swing', 'z', .12, .48, 0, .99, -.12);
    add(r, octa(.146), GOLD, -.54, .024, 0, 0, 0, .05, 1, .78, .48);
    add(r, plate([[0, 0], [-.42, .2], [-.84, .11], [-1.26, .32], [-1.08, .08], [-1.33, -.04], [-.87, -.16], [-.4, -.05], [0, -.18]], .055), SCARLET);
    const a = move(g, 'spin', 'y', .13, 0, 0, 1.96);
    around(9, (v, i) => add(a, octa(.05+i%3*.015), CYAN, .62*cos(v), .32*sin(v*2), .62*sin(v), 0, 0, 0, .75, 1.55, .75));
  }],
  carousel: ['Drakkar Fair', g => {
    g = node(g, 0, 0, 0, 0, .3); g.scale.x = g.scale.z = .93;
    const s = move(g, 'spin', 'y', .084, 0);
    add(s, lathe([[0, 0], [1.78, 0], [1.95, .15], [1.95, .32], [1.82, .44], [0, .44]], 32), PINE);
    hoop(s, .14, 1.94, .055); hoop(s, .38, 1.88, .045);
    add(s, cyl(1.77, 1.77, .055, 32), SEA, 0, .45); hoop(s, .48, 1.68, .021, CYAN, 28);
    add(s, lathe([[.52, .47], [.54, .6], [.34, .77], [.28, 2.27], [.59, 2.56]], 16), PINE);
    for (const [y, r] of [[.6, .52], [.8, .35], [2.24, .31]]) hoop(s, y, r, .06);
    around(16, (a, i) => {
      add(s, lathe([[0, 3.72], [.52, 3.3], [1.24, 2.94], [1.96, 2.68], [2, 2.51]], 2, a, TAU/16), i%2?SCARLET:IVORY);
      const t = node(s, 0, 0, 0, 0, a);
      add(t, octa(.095), CYAN, 0, .26, 1.956, 0, 0, 0, 1, .72, .5);
      if (i%2) add(t, octa(.115), CYAN, 0, 2.51, 2);
      else shield(t, .245, 0, 2.52, 2, i%4?SEA:SCARLET);
    });
    add(s, cyl(2, 2, .09, 32), PINE, 0, 2.51); hoop(s, 2.59, 1.995, .06, GOLD, 32);
    const cap = node(s, 0, 3.57);
    add(cap, tube([[0, .09, -.49], [0, .43, -.34], [0, .54, 0], [0, .43, .34], [0, .09, .49]], .047, 12, 5), GOLD);
    add(cap, lathe([[.49, 0], [.5, .19], [.4, .38], [.21, .49], [0, .54]], 16), SEA);
    hoop(cap, .06, .51, .07); add(cap, octa(.13), CYAN, 0, .18, .49);
    for (const d of [-1, 1]) add(cap, horn([[d*.38, .21, 0], [d*.74, .32, 0], [d*.92, .57, 0], [d*.86, .88, 0]], u => .173*(1-u*u), 8, 6), IVORY);
    const hulls = [paint('FFD456'), paint('FF91B5'), paint('62FFDA'), paint('BCA0FF')];
    for (let j = 0; j < 2; j++) {
      const b = move(s, 'bob', 'y', .13, .44, 0, 1.086, 0, j*PI);
      for (const d of pair) {
        const a = j*PI/2 + (d<0 ? PI : 0) + .34, color = hulls[j+(d<0 ? 2 : 0)];
        add(radial(s, a, 1.53), cyl(.035, .035, 2.08, 7), GOLD, 0, 1.47);
        const q = radial(b, a, 1.53, 0, .686);
        add(q, horn([[-.52,.33,0],[-.73,.31,0],[-.72,.01,0],[0,-.19,0],[.55,-.06,0],[.69,.23,0]], u => .068+.174*sin(PI*u), 12, 7), color, 0,0,0,0,0,0,1,1,1.32);
        prow(node(q,.676,.055,0,0,0,0,.58), color, IVORY, true, SCARLET);
        add(q, box( .902,.061,.09), IVORY,-.105,.989,.063);
        for(let i=-2;i<=2;i++) add(q, plate([[.06,.17],[.181,.61],[.052, .99],[.12,.99],[.251,.61],[.13,.17]],.151,0), i%2 ? SCARLET : IVORY, i*.152-.105,0,0,0,-PI/2);
        for(const x of [-.33,0,.33]) add(q, octa(.093), IVORY,x,-.149+x*x*.47,.313-abs(x)*.174);
      }
    }
  }],
  dragon: ['Pip the Bold', g => {
    add(g, lathe([[0, 0], [1.27, 0], [1.43, .12], [1.42, .28], [1.29, .36], [0, .36]], 20), PINE);
    hoop(g, .13, 1.42, .04); hoop(g, .355, 1.22, .028, GOLD, 20); around(12, a => add(g, octa(.08), GOLD, 1.41*sin(a), .24, 1.41*cos(a), 0, a, 0, 1, .8, .75));
    const body = join(.17, egg(0, 1.13, 0, .67, .83, .59), egg(0, 1.75, .06, .46),
      twin(egg(.61, .68, .46, .32, .34, .42)), twin(egg(.48, .82, .01, .36, .45, .4)),
      twin(limb([[.47, 1.52, .18, .21], [.72, 1.31, .62, .17], [.55, 1.25, 1.035, .21]])),
      limb([[0, .77, -.24, .4], [.37, .59, -.88, .25], [1.11, .61, -.72, .19], [1.44, .81, -.34, .13], [1.48, 1.11, .22, .07]]));
    add(g, sculpt(body, .158), TURQ);
    for (const d of [-1, 1]) for (let i = -1; i<=1; i++) add(g, cone(.062, .16, 5), IVORY, d*.62+i*.14, .6, .86-.033*i*i, 1.86);
    for (const [x, y, z, r] of [[0, 1.44, -.52, .27], [0, 1.2, -.61, .25], [.1, .96, -.76, .23], [.36, .84, -.94, .21], [.72, .79, -.96, .18], [1.04, .79, -.8, .14]]) add(g, cone(r*.52, r, 5), SCARLET, x, y, z, -.56);
    add(g, octa(.22), CYAN, 1.48, 1.11, .22, 0, 0, .19, .71, 1.44, .65);
    const sh = shield(g, .6, 0, 1.04, .856); add(sh, octa(.28), CYAN, 0, 0, .56, 0, 0, 0, .84, 1.2, .65);
    around(8, a => add(sh, octa(.085), GOLD, .72*sin(a), .72*cos(a), .259, 0, 0, -a, 1, 1.45, .74), .35);
    hoop(g, 1.64, .466, .117, SCARLET, 18);
    for (const d of [-1, 1]) {
      for (let i = -1; i<=1; i++) add(g, cone(.042, .11, 5), IVORY, d*.414, 1.26+i*.082, 1.169, 0, 0, d*1.28);
    }
    const h = node(g, 0, 2.27, .19, -.085, .23, -.066, 1.1), f = muzzle({len:.23, w:.44});
    add(h, sculpt(f, .14), TURQ); smile(h, f, INK); nostrils(h, f, INK, .23, .01);
    for (const d of [-1, 1]) eye(h, d, {iris:CYAN, n:10});
    for (const d of [-1, 1]) {
      for (let i = 0; i<2; i++) add(h, horn([[d*.63, .03-i*.21, .06], [d*.88, .08-i*.23, 0], [d*(1.05-i*.08), .25-i*.28, -.18]], u => .137*(1-u*u), 6, 6), TURQ);
      for (let i = 0; i<3; i++) add(pin(h, f, d*(.51+i*.077), -.215+i*.035, .62-i*.045, .009), octa(.034), IVORY, 0, 0, 0, 0, 0, 0, 1, 1, .63);
    }
    const c = node(h, 0, .49, -.05, -.09, 0, -.05);
    add(c, lathe([[0, -.05], [.81, -.05], [.82, .1], [.73, .34], [.5, .55], [.21, .66], [0, .69]], 20), IRON);
    hoop(c, .014, .814, .075);
    add(c, tube([[0, .04, -.81], [0, .45, -.64], [0, .7, 0], [0, .45, .64], [0, .04, .81]], .067, 14, 6), GOLD);
    around(10, a => add(c, octa(.068), GOLD, .8*sin(a), .17, .8*cos(a)));
    add(c, octa(.21), GOLD, 0, .08, .87, 0, 0, 0, .86, 1.24, .53); add(c, octa(.14), CYAN, 0, .08, .945, 0, 0, 0, .82, 1.27, .5);
    for (const d of [-1, 1]) {
      add(c, horn([[d*.62, .24, 0], [d*1.01, .35, 0], [d*1.24, .68, 0], [d*1.13, 1.09, 0]], u => .216*(1-u**1.6), 10, 8), IVORY);
      add(c, cyl(.222, .243, .16, 10), GOLD, .819*d, .28, 0, 0, 0, -d*1.28);
    }
    wings(g, .35, 1.43, -.32, w => bat(w, SCARLET, INK, {n:4}), {s:.91, amount:.17, open:.235, speed:.54});
  }],
  hourglass: ['Sands of Dawn', g => {
    for (const d of pair) {
      const h = node(g, 0, 2, 0, d>0?0:PI);
      add(h, lathe([[0, 1.59], [.92, 1.59], [1.23, 1.7], [1.26, 1.92], [1.14, 2], [0, 2]], 24), PINE);
      braid(h, 1.25, 1.81, GOLD, BRASS, 8, .089); hoop(h, 1.63, 1, .065);
      hoop(h, 1.36, .917, .027, GOLD);
      for (const s of pair) add(h, tube([[s*.072, .035, .112], [s*.166, .28, .217], [s*.49, .89, .66], [s*.55, 1.36, .735], [s*.47, 1.6, .65]], .019, 12, 4), GOLD);
      add(h, lathe([[.119, 0], [.19, .19], [.71, .72], [.89, 1.1], [.92, 1.43], [.8, 1.63]], 24), PANE);
      for (const s of pair) {
        add(h, horn([[s*1.04, 1.77, 0], [s*1.45, 1.12, .17], [s*1.32, .42, .28], [s*1.04, .08, .09], [s*.99, -.03, 0]], u => .195-.124*u, 14, 8), BONE);
        add(h, cyl(.207, .22, .16, 10), GOLD, s*1.27, 1.49, .07, 0, 0, s*.53);
      }
    }
    for (const d of pair) {add(g, ball(.217, 10), GOLD, d, 2); add(g, octa(.151), CYAN, d, 2, .2); }
    hoop(g, 2, .163, .058);
    add(g, lathe([[0, .36], [.78, .38], [.85, .65], [.79, .86], [.41, 1.04], [0, 1.48]], 24), CYAN);
    add(g, lathe([[.034, 2], [.136, 2.19], [.64, 2.75], [.78, 3], [0, 2.97]], 24), AURORA);
    add(g, cyl(.045, .018, .77, 7), AURORA, 0, 1.71);
    around(12, (v, i) => add(radial(g, v, .5, .94+.09*sin(v*3)), octa(.065), IVORY));
    const a = move(g, 'spin', 'y', .087, 0, 0, 2);
    around(9, (v, i) => {const t = radial(a, v, .62, .24*sin(3*v)); rune(t, 0, 0, 0, .52, IVORY); });
  }],
  musicbox: ['Midnight Minuet', g => {
    g = node(g, 0, 0, 0, 0, 0, 0, 1); g.scale.x = .9; g.scale.y = 1.13;
    add(g, box(3, 1, 2.08), PINE, 0, .64);
    for (const y of [.21, 1.09]) add(g, box(3.14, .14, 2.19), GOLD, 0, y);
    for (const d of pair) for (const s of pair) {
      add(g, ball(.18, 8), BRASS, d*1.29, .18, s*.87);
      add(g, box(.16, .82, .16), BRASS, d*1.43, .65, s*.99);
      for (let i = 0; i<3; i++) add(g, octa(.165), i===1?CYAN:GOLD, d*(.57+i*.29), .65, 1.05*s, 0, 0, 0, .8, 1.39, .37);
    }
    const l = node(g, 0, 1.12, -.95, -.31);
    add(l, plate([[-1.48, 0], [-1.48, 1.72], [0, 2.32], [1.48, 1.72], [1.48, 0]], .22, .06), PINE);
    for (const d of pair) {
      add(l, plate([[-1.29, .12], [-1.29, 1.59], [0, 2.09], [1.29, 1.59], [1.29, .12]], .05), PLUM, 0, 0, .18*d);
      add(l, torus(.75, .055, 24, 5), GOLD, 0, 1.08, d*.234);
      add(l, box(1.81, .13, .42), GOLD, d*.78, 2.01, 0, 0, 0, -d*.39);
      add(l, box(.117, 1.73, .35), GOLD, d*1.45, .85, 0);
      for (const s of pair) for (let i = 0; i<3; i++) add(l, star(.14, .046, 4), CYAN, s*1.056, .45+i*.456, d*.235);
      add(l, star(.57, .07, 8, .48), GOLD, 0, 1.07, d*.23);
    }
    add(g, cyl(.91, .96, .14, 24), BRASS, 0, 1.21); hoop(g, 1.28, .82, .045, CYAN);
    const b = move(g, 'spin', 'y', .167, 0, 0, 1.27);
    add(b, cyl(.72, .74, .1, 20), SEA, 0, .05);
    const t = raven(b, 1.24, 0, .095, .04, .9);
    around(3, a => add(radial(t, a, .143, 1.202), cone(.087, .31, 5), GOLD));
    hoop(t, 1.123, .167, .04, GOLD, 12);
    hoop(t, .683, .342, .046, GOLD, 14); add(t, octa(.097), CYAN, 0, .671, .44);
    for (const d of pair) {
      const q = radial(g, d*PI/2, 1.5, .65);
      add(q, torus(.325, .041, 16, 5), GOLD); add(q, star(.26, .07, 4, .47), CYAN);
      add(l, octa(.128), CYAN, d*.79, 1.94, .238);
    }
    const key = move(g, 'spin', 'z', .14, 0, 0, .65, 1.21);
    add(key, cyl(.08, .08, .44, 8), GOLD, 0, 0, 0, PI/2);
    for (const d of pair) add(key, torus(.17, .052, 14, 5), GOLD, d*.19, 0, .21);
  }],
  crown: ['Jarl of the Pines', g => {
    add(g, lathe([[1.19, .1], [1.41, .1], [1.49, .72], [1.39, 1.24], [1.27, 1.23], [1.19, .1]], 32), FIR);
    around(24, (a, i) => add(radial(g, a, 1.33, .26), rock(.26), i%3?BONE:IVORY, 0, 0, 0, .12, i, 0, 1.07, 1, 1.1));
    for (const y of [.54, 1.17]) hoop(g, y, 1.45, .09);
    braid(g, 1.49, .84, GOLD, BRASS, 10, .19);
    around(8, (a, i) => {
      const t = radial(g, a, 1.37, 1.17, i%2 ? .77:1);
      add(t, plate([[-.51, 0], [-.24, .43], [0, 1.29], [.24, .43], [.51, 0]], .15, .06), GOLD);
      for (const s of pair) add(t, octa(.34), TEAL, 0, .51, s*.126, 0, 0, 0, .7, 1.64, .42);
      rune(t, -.05, .51, .262, .67);
      add(t, ball(.117, 8), CYAN, 0, 1.33, 0);
      add(t, octa(.214), i%2?TEAL:CYAN, 0, -.31, .23, 0, 0, 0, .92, 1.28, .6);
    }, .23);
    for (const d of pair)tusk(node(g, 0, 1, 0, 0, 0, 0, 1.36), d);
    const p = move(g, 'spin', 'y', .095, 0, 0, 2.38);
    around(8, (a, i) => add(radial(p, a, .7, .31*sin(a*3)), octa(.095), CYAN, 0, 0, 0, 0, 0, 0, .65, 1.8, .65));
  }],
  lighthouse: ['Fjordfire Beacon', g => {
    add(g, lathe([[0, 0], [1.51, 0], [1.69, .15], [1.63, .28], [0, .3]], 24), SKY);
    add(g, flat(cyl(.85, 1.19, .54, 9)), IRON, 0, .49);
    around(8, (a, i) => {
      const t = radial(g, a, 1.09);
      add(t, flat(rock(.39)), IRON, 0, .45, 0, 0, i, 0, 1, 1.1, 1);
      if (i%4)tree(t, 0, .68, 0, i%2 ? .76:1.14, FIR, PINE);
      add(t, rock(.17), IVORY, 0, .32, .36, 0, i, 0, 1.62, .51, .8);
    });
    for (let i = 0; i<3; i++) add(g, cyl(.63-.07*i, .7-.07*i, .67, 16), i===1?IVORY:SCARLET, 0, 1.085+.67*i);
    for (const d of pair) {
      const t = radial(g, d<0?PI:0, .674, 1.074);
      add(t, plate([[-.21, -.32], [-.21, .13], [0, .31], [.21, .13], [.21, -.32]], .11), PINE);
      rune(t, -.04, 0, .08, .57, SUN);
      add(t, box(.255, .39, .145), PINE, 0, 1.27, -.136); add(t, box(.158, .29, .14), SUN, 0, 1.27, -.094);
    }
    for (const y of [1.42, 2.09]) hoop(g, y, .79-y*.103, .043, PINE);
    around(10, a => rune(radial(g, a, .598, 1.755), -.04, 0, 0, .48, FIR));
    add(g, lathe([[.48, 2.63], [.81, 2.8], [.81, 2.92], [0, 2.92]], 20), PINE); hoop(g, 2.89, .82, .05);
    around(8, a => add(radial(g, a, .62), cyl(.041, .05, .81, 6), PINE, 0, 3.3));
    hoop(g, 3.12, .63, .032); hoop(g, 2.71, .629, .032, GOLD);
    const b = move(g, 'spin', 'y', .22, 0, 0, 3.32);
    add(b, ball(.34), SUN); add(b, lathe([[.15, -.32], [.44, -.16], [.47, .06]], 16), GOLD, 0, 0, -.19, PI/2);
    add(b, star(.21, .06, 4), IVORY, 0, 0, .351);
    add(g, flat(lathe([[0, 3.68], [.88, 3.68], [.69, 3.84], [.38, 4.22], [0, 4.39]], 12)), FIR);
    hoop(g, 3.73, .84, .056);
    for (const d of pair)prow(node(g, d*.45, 3.89, 0, 0, d<0?PI:0, 0, .41), PINE, GOLD, true);
    add(g, cyl(.035, .046, .76, 7), GOLD, 0, 4.58); add(g, octa(.11), GOLD, 0, 4.97);
    const flag = move(g, 'swing', 'y', .28, .55, 0, 4.74);
    add(flag, plate([[0, .16], [.34, .21], [.85, .08], [.52, -.035], [.69, -.19], [.31, -.105], [0, -.19]], .034), SCARLET);
    add(flag, octa(.123), GOLD, .29, .026, 0);
  }],
  butterfly: ['Aurora Clockwing', g => {
    add(g, lathe([[0, 0], [1, 0], [1.14, .14], [.93, .46], [0, .49]], 20), FIR); hoop(g, .14, 1.112, .056); hoop(g, .45, .94, .05);
    around(10, a => add(radial(g, a, 1.049, .31), octa(.089), CYAN));
    for (const d of pair) add(g, horn([[0, .46, 0], [d*.32, .88, -.14], [0, 1.38, 0]], u => .105-.043*u, 10, 6), GOLD);
    add(g, ball(.139, 9), CYAN, 0, 1.29, .076);
    const b = node(g, 0, 2.12, 0, -.14, .2);
    add(b, lathe([[0, -.95], [.13, -.67], [.105, -.26], [.21, .05], [.17, .39], [.11, .46], [.2, .56], [.19, .74], [0, .84]], 12), INK);
    for (const y of [-.61, -.4, .39]) hoop(b, y, .143, .031, GOLD, 12);
    cog(move(b, 'spin', 'z', .18, 0), 0, 0, .24, .32, GOLD);
    for (const d of pair) {
      add(b, tube([[d*.09, .73, 0], [d*.21, 1.13, 0], [d*.54, 1.24, 0], [d*.62, 1.11, 0]], .029, 9, 5), GOLD);
      add(b, ball(.071, 7), CYAN, d*.62, 1.11);
      const m = move(b, 'flap', 'y', d*.35, .63, d*.11, .05, 0), w = node(m, 0, 0, 0, 0, d*.27); w.scale.x = d;
      const pane = (p, x, y, c) => {
        add(w, plate(p, .09, .04), GOLD);
        add(w, plate(p.map(([u, v]) => [x+(u-x)*.88, y+(v-y)*.83]), .17, .022), c);
      };
      pane([[0, 0], [.25, .84], [.92, 1.49], [1.94, 1.79], [1.86, 1.04], [1.54, .41], [.85, .12]], 1, .86, SEA);
      pane([[.05, -.03], [1.29, .17], [1.64, -.27], [1.45, -.82], [1.19, -.93], [1.14, -1.57], [.72, -1.01], [.39, -.94]], .91, -.52, TEAL);
      for (const s of pair) {
        cog(w, .92, .732, s*.146, .461, GOLD);
        for (const [x, y, l, a] of [[1.49, 1.26, .4, -.77], [1.44, .681, .216, -.54], [.49, .409, .21, -.26], [.99, -.399, .363, .51], [1.316, -.35, .219, .21]]) add(w, octa(.145), CYAN, x, y, s*.11, 0, 0, a, .83, l/.145, .5);
        add(w, tube([[.21, -.139, s*.119], [.656, -.34, s*.119], [1.006, -.884, s*.119], [1.108, -1.271, s*.119]], .031, 8, 4), GOLD);
        add(w, octa(.137), CYAN, .92, .732, s*.233);
      }
    }
  }],
  balloon: ['Cloud Ram', g => {
    add(g, lathe([[0, 0], [.47, 0], [.6, .59], [.51, .59], [.42, .13], [0, .12]], 16), WOOD);
    braid(g, .55, .31, GOLD, OAK, 6, .125); hoop(g, .59, .59, .057); hoop(g, .07, .488, .047);
    around(6, a => {
      const t = radial(g, a); add(t, tube([[0, .49, .55], [0, 1.25, .68], [0, 2.38, 1.19]], .033, 7, 5), PINE);
      add(t, octa(.093), GOLD, 0, 1.24, .679);
    }, PI/6);
    const b = node(g, 0, 1.23);
    const sparks = move(g, 'bob', 'y', .07, .85, 0, 1.02);
    around(6, (a, i) => add(radial(sparks, a, .298, .115*cos(i*2)), octa(.052), CYAN));
    around(12, (a, i) => {
      add(b, lathe([[.4, 0], [.55, .3], [1.11, .82], [1.32, 1.45], [1.24, 1.96], [.91, 2.39], [.49, 2.63], [0, 2.72]], 3, a, TAU/12), i%2?TEAL:FIR);
      const h = radial(b, a, 1.31, 1.45);
      add(h, octa(.23), i%2?GOLD:IVORY, 0, 0, 0, 0, 0, 0, 1, 1.93, .29);
    });
    hoop(b, 0, .4, .072);
    for (const d of pair) {
      const t = radial(b, d<0?PI:0, 1.363, 1.45);
      add(t, octa(.201), FIR, 0, 0, 0, 0, 0, 0, .82, 1.48, .26);
      rune(t, -.053, 0, .06, .51, CYAN);
    }
    around(12, a => add(radial(b, a, 1.312, 1.45), tube([[-.341, 0, -.046], [0, -.208, -.019], [.341, 0, -.046]], .03, 7, 4), GOLD), PI/12);
    add(b, lathe([[.52, 2.6], [.41, 2.75], [0, 2.79]], 16), GOLD);
    add(b, octa(.167), CYAN, 0, 2.84);
    for (const d of pair) {
      add(b, horn([[d*.94, 1.86, .32], [d*1.47, 2.06, .4], [d*1.72, 1.66, .48], [d*1.49, 1.17, .56], [d*1.16, 1.29, .65], [d*1.36, 1.59, .72]], u => .262*(1-u)+.035, 18, 8), BONE);
      add(b, cyl(.251, .274, .17, 12), GOLD, d*1.272, 2.046, .383, 0, 0, -d*1.39);
    }
    const f = move(g, 'swing', 'z', .11, 1.3, 0, .46);
    K.flame(f, .68, 0, 0, 0, SUN, CYAN);
  }],
  mask: ['Raven Revel', g => {
    foot(g, 1.09, INK, CYAN);
    add(g, cyl(.076, .14, 1.78, 10), BRASS, 0, 1.324);
    const b = move(g, 'swing', 'y', .26, .28, 0, 2.25);
    for (const d of pair) {
      const t = node(b, 0, 0, 0, 0, d*.29); t.scale.x = d;
      const p = shape([[0, -.41], [.54, -.65], [1.13, -.43], [1.36, .15], [1.14, .69], [.56, .82], [0, .58]]);
      const hole = new THREE.Path(); hole.absellipse(.64, .016, .426, .238, .0, TAU, true, .24); p.holes.push(hole);
      add(t, extrude(p, .17, .041, 10), INK);
      const rim = []; around(20, a => rim.push([.64+.488*cos(a), .016+.295*sin(a)+.118*cos(a), .141]));
      add(t, tube(rim, .058, 20, 5, true), GOLD);
      add(t, tube(rim.map(([x, y]) => [x, y, -.143]), .046, 20, 5, true), GOLD);
      add(t, tube([[.12, .44, .147], [.61, .611, .15], [1.04, .51, .15], [1.37, .68, .15]], .052, 9, 5), GOLD);
      rune(t, .58, .531, .201, .391);
      for (let i = 0; i<4; i++) add(t, octa(.052), CYAN, .82+i*.112, .518+i*.023, .206);
      for (let i = 0; i<4; i++) {
        const q = node(t, .72+i*.16, .59-i*.153, -.045-i*.027, 0, 0, -.37-i*.276);
        add(q, plate([[-.19, 0], [-.24, .67], [0, 1.56-i*.174], [.23, .51], [.14, 0]], .119), i%2?SEA:TEAL);
        add(q, octa(.146), i%2?CYAN:GOLD, 0, .613, .08, 0, 0, 0, .73, 3.24, .36);
        add(q, octa(.12), GOLD, 0, .556, -.081, 0, 0, 0, .77, 3.45, .37);
      }
      for (let i = 0; i<3; i++) add(t, octa(.096), CYAN, .47+i*.232, -.446+i*.048, .14);
      const drop = move(t, 'swing', 'z', d*.17, .5, 1.084, -.354);
      add(drop, cyl(.021, .021, .454, 6), GOLD, 0, -.214);
      add(drop, octa(.147), CYAN, 0, -.547, 0, 0, 0, 0, .84, 1.73, .84);
    }
    add(b, horn([[0, .27, .03], [0, -.16, .25], [0, -.51, .56], [0, -.97, .63]], u => .24*(1-u**1.6), 10, 6), GOLD);
    add(b, octa(.34), GOLD, 0, .57, .09, 0, 0, 0, 1, 1.55, .59);
    add(b, octa(.238), CYAN, 0, .57, .231, 0, 0, 0, 1, 1.46, .53);
  }],
  world: ['Firefly Fjord', g => {
    add(g, lathe([[0, 0], [1.4, 0], [1.51, .14], [1.36, .56], [1.17, .71], [0, .71]], 24), FIR);
    hoop(g, .12, 1.49, .061); braid(g, 1.431, .35, GOLD, GOLD, 9, .14); hoop(g, .66, 1.252, .069);
    add(g, ball(1.826, 25), PANE, 0, 2.04);
    add(g, lathe([[0, .689], [1.206, .69], [1.37, .901], [1.27, 1.015], [0, 1.015]], 24), LEAF);
    hall(node(g, 0, 1.028, -.07, 0, .05, 0, .94));
    for (const d of pair) {
      tree(g, d*.883, .99, -.36, 1.62, FIR, WOOD); tree(g, d*1.11, .99, .21, .87, FIR, WOOD);
      mushroom(g, d*.72, 1, .816, .82); mushroom(g, d*.98, 1, .66, .49);
      for (let i = 0; i<3; i++) add(g, rock(.141), BONE, d*(.46-i*.16), 1.03, 1.03+i*.078, 0, i, 0, 1, .39, 1);
    }
    const p = move(g, 'spin', 'y', .073, 0, 0, 2.1);
    around(18, (a, i) => add(radial(p, a, 1.39, .78*sin(3*a)), octa(.054+i%3*.017), i%2?SUN:AURORA));
    const smoke = move(g, 'bob', 'y', .105, .43, .18, 2.63, -.35);
    for (let i = 0; i<3; i++) add(smoke, rock(.124+.041*i), BONE, i*.133, i*.242, 0);
    add(g, cyl(.136, .157, .54, 7), WOOD, .18, 2.225, -.35);
    for (const d of pair) {
      const h = radial(g, d<0?PI:0, .73, 1.32);
      add(h, box(.093, .126, .06), SUN, 0, 0, .04);
      mushroom(g, .64*d, 1, -.859, .62);
    }
  }],
  train: ['Thunder Express', g => {
    g = node(g, 0, 0, 0, 0, -.142); g.scale.x = .85; g.scale.y = 1.165;
    for (let i = -4; i<=4; i++) add(g, box(.29, .109, 1.83), PINE, i*.54, .055);
    for (const d of pair) add(g, box(4.78, .13, .133), INK, 0, .17, d*.65);
    add(g, box(4.18, .28, 1.26), PINE, 0, .985);
    add(g, cyl(.618, .618, 2.61, 20), SEA, .707, 1.676, 0, 0, 0, PI/2);
    for (const x of [-.45, .21, 1.282, 1.87]) add(g, torus(.62, .057, 20, 5), GOLD, x, 1.676, 0, 0, PI/2);
    const face = node(g, 2.05, 1.676, 0, 0, PI/2);
    shield(face, .634, 0, 0, 0); add(face, ball(.15, 10), CYAN, 0, 0, .337);
    for (const d of pair) {
      add(face, horn([[d*.48, .09, 0], [d*.842, .25, 0], [d*.92, .65, 0]], u => .128*(1-u), 7, 6), IVORY);
      add(g, box(.48, .25, .18), SCARLET, 2.1, .84, d*.432, 0, 0, -.54);
    }
    add(g, lathe([[.31, 0], [.218, .201], [.205, .56], [.413, .85], [.437, .977], [.315, .97], [.197, .49], [0, .49]], 14), INK, 1.496, 2.211);
    for (const [y, r] of [[2.435, .23], [3.13, .432]]) hoop(node(g, 1.496), y, r, .049);
    add(g, lathe([[.285, 0], [.28, .31], [.18, .43], [0, .48]], 12), GOLD, .587, 2.21);
    const steam = move(g, 'bob', 'y', .112, .54, 1.49, 3.273);
    for (let i = 0; i<5; i++) add(steam, rock(.135+.054*i), IVORY, -(i**2)*.093, .233*i, 0, .4, i, 0, 1.36, 1, 1);
    add(g, box(1.43, 1.509, 1.38), SCARLET, -1.317, 1.884);
    for (const d of pair) {
      const h = node(g, -1.31, 1.994, d*.69, 0, d>0?0:PI);
      for (const s of pair) {
        add(h, box(.444, .639, .086), PINE, s*.32, 0, 0);
        add(h, box(.314, .507, .073), SUN, s*.32, 0, .045);
        add(h, box(.088, 1.53, .133), GOLD, s*.653, -.11, 0);
      }
      for (let i = 0; i<3; i++)rune(h, -.45+i*.39, -.579, .027, .364, IVORY);
      add(g, box(1.748, .144, 1.175), INK, -1.317, 2.826, d*.486, d*.522);
      add(g, box(1.82, .108, .137), GOLD, -1.317, 2.568, d*.974);
      for (let i = 0; i<3; i++)rune(node(g, .414+i*.289, 1.654, d*.618, 0, d<0?PI:0), 0, 0, 0, .543);
    }
    for (const x of [-.48, -2.147]) for (const d of pair) add(g, box(.106, 1.501, .102), GOLD, x, 2.866, d*.348, -d*1.053);
    add(g, box(1.87, .149, .146), GOLD, -1.319, 3.139);
    add(g, plate([[-.723, 0], [.723, 0], [0, .431]], 1.474), PINE, -1.317, 2.637, 0, 0, PI/2);
    add(g, box(1.23, .671, .11), PINE, -2.054, 2, 0, 0, PI/2);
    for (const d of pair) add(g, box(.428, .48, .1), SUN, -2.094, 2, d*.28, 0, PI/2);
    for (const x of [-1.525, -.394, .712, 1.59]) {
      const r = x<0 ? .536:.401, w = move(g, 'spin', 'z', x<0?-.35:-.47, 0, x, .235+r);
      for (const d of pair) {
        add(node(w.parent, x, .235+r), cyl(r, r, .182, 14), INK, 0, 0, d*.652, PI/2);
        add(node(w.parent, x, .235+r), cyl(r*.815, r*.815, .075, 14), SCARLET, 0, 0, d*.758, PI/2);
        around(4, a => add(w, box(.062, r*1.57, .054), GOLD, 0, 0, d*.809, 0, 0, a/2));
        add(node(w.parent, x, .235+r), cyl(r*.304, r*.304, .137, 9), GOLD, 0, 0, d*.85, PI/2);
      }
    }
  }],
  ship: ['Bottled Saga', g => {
    add(g, plate([[-1.91, 0], [1.91, 0], [1.72, .236], [-1.72, .236]], 1.39, .04), PINE, 0, .025);
    for (const d of pair) {
      const t = node(g, d*1.371, .243+(d>0 ? .115:0), 0, 0, PI/2);
      add(t, plate([[-.64, 0], [-.93, .728], [-.619, .58], [0, .295], [.619, .58], [.93, .728], [.64, 0]], .26), WOOD);
      add(t, box(1.484, d>0 ? .224:.09, .342), GOLD, 0, d>0 ? .021:.094);
    }
    const b = node(g, -2.28, 1.71, 0, 0, 0, -PI/2);
    add(b, lathe([[0, 0], [.99, 0], [1.22, .136], [1.281, .36], [1.281, 3.107], [1.201, 3.409], [.936, 3.794], [.48, 4.12], [.456, 4.612], [.53, 4.666], [.53, 4.8], [.38, 4.81]], 26), PANE);
    add(b, cyl(.429, .381, .51, 14), WOOD, 0, 4.891); hoop(b, 4.719, .537, .056); hoop(b, 4.217, .465, .055);
    for (const y of [.23, 3.335]) hoop(b, y, 1.246, .055, GOLD, 28);
    add(b, cyl(.206, .206, .115, 12), GOLD, 0, 4.453, .481, PI/2);
    add(b, octa(.144), CYAN, 0, 4.453, .562);
    for (const d of pair) add(b, tube([[0, 3.29, d*1.255], [0, 3.75, d*.991], [0, 4.133, d*.49], [0, 4.271, d*.454]], .032, 9, 5), GOLD);
    const sea = node(g, -.492, .84, 0);
    add(sea, lathe([[0, -.32], [.52, -.235], [.862, -.066], [.862, .054], [0, .054]], 24), SKY, 0, 0, 0, 0, 0, 0, 1.845, 1, .96);
    around(12, (a, i) => add(sea, rock(.136), IVORY, 1.43*sin(a), .069, .699*cos(a), 0, i, 0, 1.451, .611, .72));
    const t = move(g, 'swing', 'z', .066, .413, -.495, 1.098);
    add(t, horn([[-1.49, .595, 0], [-1.161, .074, 0], [0, 0, 0], [1.063, .114, 0], [1.294, .44, 0]], u => .057+.221*sin(PI*u), 14, 8), WOOD, 0, 0, 0, 0, 0, 0, 1, 1, 1.54);
    prow(node(t, 1.22, .249, 0, 0, 0, 0, .527), PINE, GOLD);
    add(t, cyl(.045, .06, 1.793, 8), PINE, -.096, .952);
    add(t, box(1.998, .071, .088), PINE, -.109, 1.511);
    for (let i = -3; i<=3; i++) {
      const q = new THREE.PlaneGeometry(.246, 1.088, 1, 6), v = q.attributes.position;
      for (let j = 0; j<v.count; j++)v.setZ(j, .079+.234*cos(v.getY(j)*2.89));
      q.computeVertexNormals(); add(t, q, i%2?SCARLET:IVORY, i*.246-.105, .98);
      const back = q.clone(), idx = back.index.array;
      for (let j = 0; j<idx.length; j+=3)[idx[j], idx[j+1]] = [idx[j+1], idx[j]];
      back.computeVertexNormals(); add(t, back, i%2?SCARLET:IVORY, i*.246-.105, .98, -.008);
    }
    add(t, plate([[-.094, 1.854], [-.783, 1.775], [-.094, 1.608]], .032), SCARLET);
    for (const d of pair) {
      const h = radial(t, d>0?0:PI);
      add(h, tube([[-1.3, .346, .14], [0, .208, .343], [1.211, .32, .14]], .046, 12, 5), GOLD);
      for (let i = -2; i<=2; i++)shield(h, .184, .401*i, .123+.022*i*i, .417-.033*i*i, i%2?SEA:SCARLET, i*.113);
    }
    for (let i = -3; i<=3; i++)rune(g, i*.418, .16, .739, .295);
  }],
  orrery: ['Nine Skies', g => {
    add(g, lathe([[0, 0], [1.12, 0], [1.326, .158], [1.137, .413], [0, .466]], 20), PLUM);
    braid(g, 1.272, .241, GOLD, GOLD, 7, .107);
    add(g, horn([[0, .419, 0], [-.148, 1.08, 0], [.158, 1.657, 0], [0, 2.209, 0]], u => .383-.25*u, 13, 9), WOOD);
    around(5, (a, i) => {
      const h = radial(g, a);
      add(h, horn([[0, .877, 0], [0, .512, .533], [0, .392, 1.101]], u => .191*(1-u), 7, 6), WOOD);
      add(h, horn([[0, 1.121, 0], [0, 1.535, .528], [0, 2.021, .552], [0, 2.317, .234]], u => .142*(1-u), 9, 6), WOOD);
      for (const s of pair) add(h, octa(.216), i%2?TEAL:AURORA, s*.157, 1.94, .566, 0, 0, -s*.651, .54, 1.5, .46);
    });
    for (const d of pair) {
      const t = radial(g, d<0?PI:0, .32, 1.083);
      add(t, octa(.32), GOLD, -.09, 0, 0, 0, 0, 0, .761, 1.57, .401);
      add(t, octa(.231), PLUM, -.09, 0, .073, 0, 0, 0, .77, 1.61, .421);
      rune(t, -.145, 0, .174, .637);
    }
    add(g, ball(.492, 16), SUN, 0, 2.39);
    for (const [r, tilt, z, v, c, col] of [[1.184, .21, .46, .139, CYAN, TEAL], [1.721, -.41, -.411, -.084, GOLD, PLUM], [2.341, .593, .364, .056, GOLD, SKY]]) {
      const t = node(g, 0, 2.39, 0, tilt, 0, z); hoop(t, 0, r, .029, c, 40);
      const p = move(t, 'spin', 'y', v, 0);
      around(3, (a, i) => {
        const h = radial(p, a, r, 0, [.75, .54, .43][i]);
        add(h, ball(.317, 10), i===1?c:col);
        if (!i) hoop(h, 0, .397, .049, c, 16).rotateX(.49);
      }, r*3.59);
    }
    const stars = move(g, 'spin', 'y', .107, 0, 0, 2.39);
    around(10, (a, i) => add(radial(stars, a, .818, .568*cos(3*a)), octa(.084), CYAN));
  }],
  genie: ['The Wish Smith', g => {
    oil(g, {body:PLUM, trim:GOLD, lid:GOLD});
    const b = node(g); b.scale.z = .82;
    braid(b, 1.047, .891, GOLD, GOLD, 8, .172);
    around(8, a => add(radial(b, a, 1.113, .89), octa(.149), CYAN));
    for (const d of pair)tusk(node(g, 0, 1.312, 0, 0, 0, 0, .418), d);
    const p = move(g, 'bob', 'y', .063, .44, 0, 0);
    add(p, horn([[1.72, 1.355, 0], [1.84, 1.88, 0], [1.27, 2.041, .08], [.384, 2.342, 0], [0, 2.88, 0]], u => .068+.458*u*u, 25, 9), CYAN);
    const h = node(p, -.071, 3.24, 0, 0, .212);
    add(h, ball(.579, 14), TURQ);
    for (let i = -2; i<=2; i++) add(h, horn([[i*.183, -.153, .363-abs(i)*.06], [i*.193, -.43, .49-abs(i)*.089], [i*.138, -.962+abs(i)*.182, .541]], u => .207*(1-u*u), 8, 6), IVORY);
    for (const d of pair) {
      add(h, ball(.075, 8), INK, d*.234, .04, .539);
      add(h, ball(.026, 6), IVORY, d*.234+.012, .063, .602);
      add(h, ball(.234, 8), IVORY, d*.191, -.189, .599, 0, 0, -d*.38, 1.266, .482, .52);
      add(h, horn([[d*.202, -.491, 0], [d*.676, -.601, .04], [d*.992, -.222, .159]], u => .149+.057*u, 8, 7), TURQ);
      add(h, ball(.206, 9), TURQ, d*.992, -.189, .159);
    }
    add(h, ball(.151, 9), TURQ, 0, -.092, .626);
    add(h, lathe([[.632, .183], [.595, .433], [.386, .678], [0, .788]], 16), IRON);
    hoop(h, .191, .607, .075); add(h, octa(.142), CYAN, 0, .26, .643);
    for (const d of pair)tusk(node(h, 0, .262, 0, 0, 0, 0, .596), d);
    const m = move(h, 'swing', 'z', .105, .593, -.992, -.189, .16);
    m.rotation.z = .51;
    add(m, cyl(.069, .081, 1.157, 8), GOLD, 0, .214);
    add(m, plate([[-.447, -.194], [-.447, .193], [.447, .193], [.447, -.194]], .36, .055), IRON, 0, .714);
    for (const d of pair) add(m, box(.096, .525, .496), GOLD, d*.326, .714);
    rune(m, -.052, .714, .252, .472);
    around(6, (a, i) => add(radial(p, a, .526, 2.02+.212*sin(3*a)), octa(.072), IVORY, .612, 0, 0));
  }],
};
