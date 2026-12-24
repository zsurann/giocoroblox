// LOTO e FARFALLA: { chiave: [nome, funzione che disegna in g] }. `base` è l'oggetto da lanciare.
import * as THREE from 'three';
import * as K from './kit.mjs';
const { PI, TAU, sin, cos, min, max, abs, V, add, node, move, around, ball, box, cyl, cone, torus, octa, lathe, tube, horn, crystal, cut, extrude, shape, star, gear, petals, petal, crystals, rocks, foot, rock, flat, bolt, paint, metal, glass, glow, gem } = K;
const { GOLD, SILVER, ROSE, IRON, BRASS, WOOD, OAK, IVORY, MARBLE, NIGHT, STONE, BASALT, SAND, LEAF, LIME, BONE, SNOW, RED, BLUE, LAPIS, TEAL, TURQ, ICE, DEEP, RUBY, EMERALD, SAPPHIRE, AMETHYST, AMBER, LAVA, SUN, LIGHT, CYAN, PINK, VIOLET, PANE } = K;
const ROSA = paint('FF5FA2'), BLUSH = paint('FFA9CB');

const water = (g, color, trim = GOLD, r = 1.75) => { add(g, lathe([[0, .1], [r - .12, .1], [r - .1, .2]], 32), color); add(g, lathe([[0, 0], [r, 0], [r + .14, .12], [r + .1, .28], [r - .08, .24], [r - .1, .14]], 32), trim); };
const lily = (g, color, x, z, r, a) => { add(g, new THREE.CylinderGeometry(r, r * .9, .06, 16, 1, false, a, TAU - .6), color, x, .22, z); };
const heartOf = (f, y, core, dot, n = 8, r = .2) => { add(f, lathe([[0, 0], [r, .1], [r * 1.5, .36], [r * 1.4, .46], [0, .5]], 16), core, 0, y); around(n, a => add(f, ball(.06, 8), dot, cos(a) * r, y + .5, sin(a) * r)); };

export const lotus = {
  base: ['Lotus', g => { petals(g, 6, 1.7, 1.0, .5, ROSA, 0, .1); petals(g, 5, 1.5, .9, .15, BLUSH, .5, .1); add(g, ball(.28), SUN, 0, .8); add(g, lathe([[0, 0], [.7, .02], [.5, .2], [0, .3]], 16), LEAF); }],
  grandpa: ["Grandma's Tea Garden", g => {
    add(g, lathe([[0, .06], [.7, .06], [1.75, .3], [1.8, .4], [1.65, .38], [.7, .2], [0, .2]], 32), IVORY); add(g, torus(1.76, .05), GOLD, 0, .37, 0, PI / 2);
    add(g, lathe([[.55, .2], [.62, .34], [.5, .42], [1.05, .8], [1.28, 1.4], [1.3, 1.9], [1.2, 1.9], [1.1, 1.3], [0, 1.2]], 32), IVORY); add(g, torus(1.27, .06), GOLD, 0, 1.9, 0, PI / 2); add(g, torus(.55, .05), GOLD, 0, .42, 0, PI / 2);
    add(g, tube([[1.2, 1.7, 0], [1.75, 1.75, 0], [1.85, 1.25, 0], [1.4, .95, 0], [1.1, .95, 0]], .1, 18), GOLD);
    around(6, a => { add(g, ball(.17, 10), ROSA, cos(a) * 1.2, 1.3, sin(a) * 1.2, 0, 0, 0, 1, 1, 1); for (const d of [.2, -.2]) add(g, ball(.12, 8), LEAF, cos(a + d) * 1.2, 1.2, sin(a + d) * 1.2, 0, 0, 0, 1, .6, 1); });
    const f = node(g, 0, 1.75); petals(f, 8, 1.5, .85, 1.0, ROSA); petals(f, 7, 1.3, .75, .6, BLUSH, .4, .05); petals(f, 5, 1.0, .6, .22, IVORY, .2, .1); add(f, ball(.24), SUN, 0, .55);
    around(5, a => { const p = K.petal(1.1, .6, -.3); for (const q of p) add(node(f, 0, -.05, 0, 0, a + .3), q, LEAF, 0, 0, .7, 1.45); });
  }],
  pirate: ["The Siren's Pearl", g => {
    add(g, lathe([[0, 0], [1.7, 0], [1.5, .22], [.9, .36], [0, .4]], 24), SAND);
    const shell = (parent, tilt, y) => { const s = node(parent, 0, y, -.75, tilt); around(9, (a, i) => { const t = (i - 4) * .3; add(node(s, 0, 0, 0, 0, t), K.horn([[0, 0, 0], [0, .42, 1.0], [0, .3, 2.0 - abs(t) * .35]], u => .07 + .3 * u * Math.sqrt(max(0, 1 - u ** 7)), 12, 8), i % 2 ? ROSA : BLUSH); }); return s; };
    shell(g, 0, .45).scale.y = -.5; shell(g, -1.05, .62); around(7, (a, i) => { const t = (i - 3) * .38; add(g, ball(.18, 8), IVORY, sin(t) * 1.2, .62, -.75 + cos(t) * 1.2, 0, 0, 0, 1, .5, 1); });
    const p = move(g, 'bob', 'y', .1, .35, 0, 1.15, .35); add(p, ball(.5, 20), paint('FFF6FA')); add(p, ball(.53, 12), PANE);
    for (const [x, z, s, r] of [[1.45, -.5, 1, .4], [-1.4, -.6, 1.2, 2], [-1.3, .7, .6, 3]]) { const c = node(g, x, .1, z, 0, r, 0, s); for (const [a, h] of [[0, 1.3], [.55, .95], [-.5, 1.05], [.2, .7]]) add(c, K.horn([[0, 0, 0], [a * .5, h * .5, .1], [a, h, .15]], u => .12 - .05 * u, 6, 6), RED); }
    for (const [x, z] of [[.9, 1.0], [.6, 1.25], [1.15, .75], [-.75, 1.2]]) add(g, cyl(.17, .17, .06, 14), GOLD, x, .33, z, .5, x);
    add(g, star(.36, .1), AMBER, -1.0, .35, 1.0, -PI / 2 + .25);
  }],
  castle: ["The Queen's Rose", g => {
    foot(g, 1.45, paint('6A3DB8'), RUBY); add(g, lathe([[1.15, .6], [1.24, 1.4], [1.22, 2.6], [.95, 3.45], [.45, 3.95], [0, 4.05]], 28), PANE); add(g, torus(1.17, .06), GOLD, 0, .64, 0, PI / 2);
    add(g, lathe([[0, 4.0], [.18, 4.02], [.1, 4.15], [.16, 4.3], [0, 4.45]], 14), GOLD);
    add(g, tube([[0, .6, 0], [.1, 1.2, 0], [-.05, 1.8, 0], [0, 2.2, 0]], .055, 12), LEAF); for (const [y, a] of [[1.15, .5], [1.55, 3.4]]) for (const q of petal(.8, .42, .2)) add(node(g, 0, y, 0, 0, a), q, LEAF, 0, 0, .04, 1.0);
    const r = node(g, 0, 2.1); petals(r, 5, .85, .85, 1.0, RUBY, 0, 0, -.25, .55); petals(r, 5, .82, .75, .6, RUBY, .6, 0, -.1, .6); petals(r, 4, .78, .6, .28, RUBY, .3, .02, .1, .7); add(r, ball(.2, 10), RUBY, 0, .42);
    for (const [x, z, a] of [[.6, .35, 0], [-.45, .55, 2], [.15, -.7, 4]]) add(g, ball(.2, 8), RUBY, x, .66, z, .2, a, 0, 1, .22, .7);
    const s = move(g, 'spin', 'y', .12, 0, 0, 2.3, 0); around(7, (a, i) => add(s, octa(.07), SUN, cos(a) * (.7 + i % 3 * .1), (i % 4) * .45 - .7, sin(a) * .75));
  }],
  pharaoh: ['Lotus of the Nile', g => {
    for (let i = 0; i < 3; i++) add(g, box(3.2 - i * .55, .28, 3.2 - i * .55), i % 2 ? LAPIS : SAND, 0, .14 + i * .28);
    const c = node(g, 0, .84); add(c, lathe([[0, 0], [.42, 0], [.36, .15], [.32, .9], [.4, 1.0]], 16), GOLD); for (const y of [.3, .5, .7]) add(c, torus(.35, .045, 20, 6), y === .5 ? RED : LAPIS, 0, y, 0, PI / 2);
    petals(c, 8, 1.75, .8, .95, LAPIS, 0, .85); petals(c, 8, 1.6, .7, .62, TURQ, .39, .85); petals(c, 6, 1.45, .6, .3, GOLD, .1, .85);
    const d = move(c, 'bob', 'y', .1, .3, 0, 2.55, 0); add(d, ball(.42, 20), SUN); add(d, torus(.58, .05), GOLD);
    for (const s of [1, -1]) { add(d, horn([[s * .15, -.5, 0], [s * .85, -.15, 0], [s * .8, .8, 0]], u => .12 * (1 - u) + .02, 10, 6), GOLD); for (let i = 0; i < 4; i++) add(d, box(.62 - i * .1, .1, .06), i % 2 ? RED : TURQ, s * (1.2 - i * .05), .32 - i * .15, 0, 0, 0, s * .25); }
  }],
  ice: ['Frost Bloom', g => {
    rocks(g, [[1.2, 0, .2, 0, .4], [.7, 1, .15, .5, .5], [.7, -.9, .15, .6, .5]], SNOW); crystals(g, 9, .16, 1.0, [DEEP], 1.5, 9, .2, .5);
    const f = node(g, 0, .6); const blade = (n, len, open, c, t) => around(n, a => add(node(f, 0, 0, 0, 0, a + t), flat(new THREE.OctahedronGeometry(1)), c, 0, cos(open) * len * .5, sin(open) * len * .5, open, 0, 0, .3, len * .5, .13));
    blade(9, 2.0, 1.15, DEEP, 0); blade(8, 2.1, .78, ICE, .3); blade(6, 2.0, .4, ICE, .1); add(f, ball(.3), LIGHT, 0, .9);
    const s = move(g, 'spin', 'y', .15, 0, 0, 2.9, 0); around(6, a => { const h = node(s, 0, 0, 0, 0, a); add(h, box(.05, .05, .9), LIGHT, 0, 0, .45); for (const d of [1, -1]) add(h, box(.04, .04, .32), LIGHT, d * .1, 0, .62, 0, d * .8); });
  }],
  dino: ['Jungle Titan', g => {
    rocks(g, [[1.1, 0, .15, 0, .45], [.6, 1.1, .2, .3, .7], [.5, -1.1, .2, -.3, .7]], paint('6B4A2B')); around(9, (a, i) => { const q = petal(1.8, .5, -.35); for (const p of q) add(node(g, 0, .3, 0, 0, a), p, i % 2 ? LEAF : LIME, 0, 0, .3, 1.05); });
    const f = node(g, 0, .7); petals(f, 5, 2.0, 1.5, 1.05, RED, 0, 0, -.1, .2); around(5, a => { for (const [d, w, r] of [[.75, .1, .14], [1.15, -.25, .1], [1.25, .28, .12]]) add(node(f, 0, 0, 0, 0, a), ball(r, 7), IVORY, w, d * .62 + .12, d * .88, 1.05, 0, 0, 1, .4, 1); });
    add(f, lathe([[.3, 0], [.85, .3], [.95, .75], [.75, .95], [.7, .8], [.6, .4], [0, .2]], 20), paint('B01E48')); add(f, torus(.82, .13, 24, 8), AMBER, 0, .9, 0, PI / 2); add(f, ball(.45, 12), SUN, 0, .5); around(9, a => add(f, cone(.09, .34, 6), BONE, cos(a) * .72, .82, sin(a) * .72, 0, 0, 0).rotateY(-a).rotateZ(1.0));
    const d = move(g, 'spin', 'y', .2, 0, 0, 2.7, 0), b = node(d, 1.0, 0, 0, 0, 0, 0, .9); add(b, horn([[0, 0, .3], [0, 0, 0], [0, .02, -.9]], u => .1 - .06 * u, 8, 6), TURQ); add(b, ball(.13, 8), RED, 0, 0, .36); for (const s of [1, -1]) for (const z of [.12, -.1]) add(b, ball(.42, 8), PANE, s * .45, .06, z, 0, 0, 0, 1, .06, .28);
  }],
  lava: ['Ember Lily', g => {
    rocks(g, [[1.3, 0, .1, 0, .45], [.7, 1.1, .2, .4, .6], [.7, -1, .2, .5, .7], [.6, .1, .2, -1.2, .7]], BASALT); add(g, lathe([[0, .5], [.8, .55], [1.05, .45], [1.15, .3]], 20), LAVA);
    around(6, a => add(g, bolt([[cos(a) * .8, .56, sin(a) * .8], [cos(a + .25) * 1.2, .5, sin(a + .25) * 1.2], [cos(a + .05) * 1.55, .25, sin(a + .05) * 1.55]], .06), LAVA));
    const f = node(g, 0, .55); petals(f, 7, 2.2, .85, .92, BASALT); petals(f, 7, 1.95, .62, .84, LAVA, 0, .06); petals(f, 6, 1.7, .7, .45, BASALT, .4); petals(f, 6, 1.5, .5, .36, SUN, .4, .05);
    const h = move(g, 'bob', 'y', .08, .8, 0, 1.3, 0); K.flame(h, 1.05, 0, 0, 0); crystals(g, 6, .1, .5, [RUBY], 1.6, 5, .3, .6);
  }],
  space: ['Supernova Flower', g => {
    add(g, lathe([[0, 0], [1.2, 0], [1.3, .1], [.6, .3], [.25, .7], [.16, 1.1], [.3, 1.3]], 24), NIGHT); add(g, torus(1.25, .05), CYAN, 0, .1, 0, PI / 2); add(g, torus(.24, .05, 20, 6), CYAN, 0, .95, 0, PI / 2);
    const f = node(g, 0, 1.25); petals(f, 8, 2.0, .8, 1.05, paint('4B1FA8')); petals(f, 8, 1.75, .6, .72, VIOLET, .39); petals(f, 6, 1.45, .55, .36, PINK, .1); add(f, ball(.34, 18), LIGHT, 0, .85);
    around(8, a => add(node(f, 0, 0, 0, 0, a), octa(.09), CYAN, 0, 1.0, 1.75));
    const r = move(g, 'spin', 'y', .25, 0, 0, 2.2, 0); r.rotation.z = .3; add(r, torus(1.75, .025, 40, 5), CYAN, 0, 0, 0, PI / 2); add(r, ball(.2), AMBER, 1.75, 0, 0); add(r, ball(.13), PINK, -1.75, 0, 0); add(r, star(.2, .08), SUN, 0, 0, 1.75);
  }],
};

// ---- FARFALLA. Le ali sono contorni con finestre; `flap` le fa battere attorno al corpo.
const outline = (p, k = 1) => shape(null, s => { s.moveTo(p[0][0] * k, p[0][1] * k); for (let i = 1; i < p.length; i += 3) s.bezierCurveTo(p[i][0] * k, p[i][1] * k, p[i + 1][0] * k, p[i + 1][1] * k, p[i + 2][0] * k, p[i + 2][1] * k); });
const UP = [[.05, .05], [.3, .9], [1.0, 1.7], [1.85, 1.6], [2.2, 1.5], [1.9, .75], [1.6, .4], [1.2, 0], [.5, -.1], [.05, .05]], LOW = [[.05, 0], [.6, .05], [1.5, -.2], [1.35, -.8], [1.25, -1.25], [.95, -1.1], [.9, -1.6], [.7, -1.2], [.15, -.7], [.05, 0]];
const EYES = [[.62, .55, .3, .15, .75], [1.12, 1.05, .36, .19, .75], [1.62, 1.3, .17, .13, .5], [1.2, .5, .3, .13, .35], [1.68, .88, .15, .11, .9]], TAIL = [[.55, -.38, .28, .15, -.7], [1.02, -.62, .2, .15, -.4], [.82, -1.02, .1, .16, .1]];
function wing(parent, points, eyes, frame, colors, z = 0) {
  const s = outline(points); for (const [x, y, a, b, r] of eyes) { const h = new THREE.Path(); h.absellipse(x, y, a, b, 0, TAU, true, r); s.holes.push(h); }
  add(parent, extrude(s, .07, .02, 7), frame, 0, 0, z); eyes.forEach(([x, y, a, b, r], i) => add(parent, ball(1, 10), colors[i % colors.length], x, y, z, 0, 0, r, a * .97, b * .97, .05));
}
const bug = (b, body, eye, tip = eye, dark = NIGHT) => {
  add(b, lathe([[0, -1.0], [.07, -.85], [.11, -.6], [.09, -.42], [.14, -.3], [.11, -.12], [.19, .05], [.18, .22], [.09, .36], [.17, .46], [.15, .6], [0, .7]], 12), body); for (let i = 0; i < 3; i++) add(b, torus(.115 - i * .012, .025, 14, 5), dark, 0, -.4 - i * .16, 0, PI / 2);
  for (const d of [1, -1]) { add(b, ball(.075, 8), eye, d * .11, .54, .1); add(b, tube([[d * .05, .62, 0], [d * .2, .95, .05], [d * .45, 1.15, .1], [d * .55, 1.08, .1]], .02, 10, 5), body); add(b, ball(.07, 8), tip, d * .55, 1.08, .1); }
};
function flutter(g, y, make, o = {}) { // corpo inclinato e due ali speculari
  const b = node(g, 0, y, 0, o.tilt ?? -.3); for (const d of [1, -1]) { const w = move(b, 'flap', 'y', o.amount ?? .42, o.speed ?? .55, d * .06, 0, 0); w.userData.motion.amount *= -d; w.rotation.y = -d * .22; const m = node(w); m.scale.x = d; make(m, d); } return b;
}
export const butterfly = {
  base: ['Clockwork Butterfly', g => { const b = flutter(g, 1.65, w => { wing(w, UP, EYES.slice(0, 3), GOLD, [SAPPHIRE]); wing(w, LOW, TAIL.slice(0, 2), GOLD, [RUBY], -.05); }, { tilt: 0 }); bug(b, GOLD, RUBY); }],
  grandpa: ['Music Box Butterfly', g => {
    add(g, box(2.6, .14, 1.9), GOLD, 0, .1); add(g, box(2.4, .8, 1.7), WOOD, 0, .52); add(g, box(2.6, .14, 1.9), GOLD, 0, .95); add(g, star(.28, .08), IVORY, 0, .52, .88); for (const x of [.8, -.8]) add(g, K.heart(.2, .08), RED, x, .5, .88);
    const k = move(g, 'spin', 'x', .5, 0, 1.3, .52, 0); add(k, cyl(.06, .06, .4, 8), GOLD, .15, 0, 0, 0, 0, PI / 2); for (const d of [1, -1]) add(k, torus(.16, .05, 14, 6), GOLD, .4, d * .16, 0, 0, PI / 2);
    add(g, cyl(.045, .07, 1.0, 8), GOLD, 0, 1.45); const b = flutter(g, 2.7, w => { wing(w, UP, EYES, GOLD, [paint('F28BB1'), IVORY]); wing(w, LOW, TAIL, GOLD, [TURQ], -.05); }); bug(b, GOLD, RUBY);
    add(b, gear(.22, 10, .06), ROSE, 0, .13, .2);
  }],
  pirate: ['Captain Sailwing', g => {
    add(g, lathe([[0, 0], [1.5, 0], [1.3, .2], [.7, .32], [0, .36]], 20), SAND); add(g, box(.9, .5, .6), WOOD, .75, .5, .3, 0, -.4); K.lid(node(g, .63, .74, .02, 0, -.4), .92, .3, WOOD, GOLD, [-.36, .36]); add(g, box(.16, .34, .66), GOLD, .75, .68, .3, 0, -.4); for (let i = 0; i < 7; i++) add(g, cyl(.13, .13, .05, 10), GOLD, -.3 - (i % 3) * .3, .36 + (i % 2) * .05, .5 - i * .12, i * .3);
    add(g, cyl(.05, .08, 1.7, 8), WOOD, -.1, 1.1); const sail = (w, p, col, z) => { const s = outline(p); add(w, extrude(s, .06, .02, 7), col, 0, 0, z); };
    const b = flutter(g, 2.6, w => { sail(w, UP, IVORY, 0); sail(w, LOW, RED, -.05); for (const [x, y] of [[1.8, 1.6], [1.9, 1.0], [1.55, .42]]) add(w, tube([[.08, .05, .06], [x * .5, y * .62, .1], [x, y, .06]], .045, 8, 5), WOOD); for (const [x, y] of [[1.3, -.7], [.9, -1.5]]) add(w, tube([[.08, 0, .02], [x * .6, y * .4, .06], [x, y, .02]], .04, 8, 5), WOOD); K.skull(w, .55, 1.12, 1.0, .12, NIGHT, RED); }); bug(b, WOOD, SUN, GOLD, GOLD);
    add(b, cone(.3, .1, 3), NIGHT, 0, .74, 0); add(b, box(.5, .1, .3), NIGHT, 0, .7, .05); add(b, tube([[.1, .74, 0], [.3, 1.0, -.1], [.6, 1.0, -.25]], .05, 8, 5), RED);
  }],
  castle: ['Stained Glass Monarch', g => {
    foot(g, 1.2, paint('6A3DB8'), SAPPHIRE); for (const d of [1, -1]) add(g, tube([[d * .5, .6, 0], [d * .75, 1.1, 0], [d * .35, 1.5, 0], [0, 1.75, 0]], .06, 12, 6), GOLD);
    const cell = (w, p, k, col, z) => add(w, extrude(outline(p, k), .05, .01, 6), col, 0, 0, z);
    const b = flutter(g, 2.7, w => { cell(w, UP, 1, NIGHT, 0); cell(w, LOW, 1, NIGHT, -.03); for (const [x, y, r, a, c] of [[.6, .6, .34, .8, SAPPHIRE], [1.15, 1.2, .36, .8, RUBY], [1.7, 1.35, .24, .5, AMBER], [1.2, .55, .3, .4, AMETHYST], [1.72, .9, .2, .9, SAPPHIRE], [.55, -.35, .28, -.7, AMBER], [1.02, -.6, .25, -.4, EMERALD], [.85, -1.1, .2, .1, RUBY]]) add(w, flat(new THREE.OctahedronGeometry(1)), c, x, y, 0, 0, 0, a, r, r * .62, .11); }); bug(b, GOLD, RUBY); const c = node(b, 0, .74); add(c, cyl(.16, .12, .1, 10), GOLD); around(5, a => add(c, cone(.045, .16, 5), GOLD, cos(a) * .13, .12, sin(a) * .13));
  }],
  pharaoh: ['Winged Scarab', g => {
    add(g, box(2.4, .3, 1.5), SAND, 0, .15); add(g, box(2.0, .24, 1.2), LAPIS, 0, .42); add(g, box(1.6, .24, .9), GOLD, 0, .64); add(g, cyl(.12, .2, .7, 10), GOLD, 0, 1.0);
    const b = flutter(g, 2.3, w => { for (let k = 0; k < 3; k++) for (let i = 0; i < 6 + k; i++) { const a = .95 - i * (.24 - k * .02), r = .55 + k * .5; add(w, ball(1, 7), [GOLD, TURQ, LAPIS][k], cos(a) * r + .3, sin(a) * r + .1, -k * .03, 0, 0, a, .42, .13, .07); } }, { tilt: 0, amount: .25, speed: .35 });
    add(b, ball(.52, 16), LAPIS, 0, -.1, .08, 0, 0, 0, .9, 1.15, .6); add(b, box(.04, 1.0, .06), GOLD, 0, -.15, .4); add(b, ball(.4, 12), LAPIS, 0, .5, .1, 0, 0, 0, 1, .55, .6); add(b, ball(.24, 10), GOLD, 0, .74, .15, 0, 0, 0, 1.1, .7, .8); for (const d of [1, -1]) { add(b, horn([[d * .3, .55, .1], [d * .6, .95, .15], [d * .32, 1.25, .15]], u => .08 - .03 * u, 8, 6), GOLD); add(b, horn([[d * .35, -.4, .1], [d * .75, -.75, .1], [d * .4, -1.05, .1]], u => .07 - .03 * u, 8, 6), GOLD); }
    const s = move(b, 'spin', 'y', .2, 0, 0, 1.55, .1); add(s, ball(.36, 16), SUN); add(s, torus(.42, .05, 24, 6), RED, 0, 0, 0, PI / 2);
  }],
  ice: ['Snowflake Fairy', g => {
    rocks(g, [[1.1, 0, .15, 0, .45], [.6, .9, .15, .4, .6]], SNOW); crystals(g, 12, .15, 1.3, [ICE, DEEP], .95, 4, .2, .7);
    const b = flutter(g, 2.7, w => { const fern = (a, len, c) => { const h = node(w, .05, 0, 0, 0, 0, a); add(h, box(len, .09, .07), c, len / 2); for (let i = 1; i < 6; i++) for (const s of [1, -1]) { const l = len * .42 * sin(PI * min(1, i / 6 + .12)); add(h, box(l, .07, .06), c, len * i / 6 + l * .32, s * l * .36, 0, 0, 0, s * .85); } add(h, octa(.16), LIGHT, len, 0, 0); }; fern(.95, 2.1, ICE); fern(.42, 2.2, DEEP); fern(-.15, 1.5, ICE); fern(-.75, 1.5, DEEP); }); bug(b, SILVER, SAPPHIRE, LIGHT, DEEP);
  }],
  dino: ['Amber Dragonfly', g => {
    rocks(g, [[1.0, 0, .2, 0, .5], [.6, .9, .2, .3, .7], [.5, -.8, .2, .5, .7]], AMBER); around(7, (a, i) => { for (const q of petal(1.3, .4, -.3)) add(node(g, 0, .3, 0, 0, a), q, i % 2 ? LEAF : LIME, 0, 0, .3, 1.0); });
    add(g, horn([[0, .3, 0], [.35, 1.0, 0], [-.05, 1.7, 0], [.1, 2.2, -.1]], u => .16 - .08 * u, 10, 6), WOOD); const b = flutter(g, 2.8, w => { for (const [a, len, z] of [[.28, 2.35, 0], [-.22, 2.0, -.12]]) { const h = node(w, .1, .1, z, 0, 0, a); add(h, ball(1, 14), glass('BFFFE6'), len / 2, 0, 0, 0, 0, 0, len / 2, .3, .04); add(h, horn([[0, .1, 0], [len * .5, .26, 0], [len, .05, 0]], u => .05 - .025 * u, 8, 5), TURQ); for (let i = 1; i < 5; i++) add(h, box(.03, .5 * sin(PI * i / 5), .06), TURQ, len * i / 5, 0, 0, 0, 0, .2); add(h, ball(.09, 6), RED, len * .85, .12, 0, 0, 0, 0, 1.6, .7, .7); } }, { speed: 1.6, amount: .22, tilt: -.5 });
    add(b, horn([[0, .5, 0], [0, 0, .05], [0, -.9, 0], [0, -2.0, -.15]], u => [.18, .24, .12, .09, .05][Math.round(u * 4)], 14, 8), TURQ); for (let i = 0; i < 6; i++) add(b, torus(.13 - i * .01, .03, 10, 5), RED, 0, -.55 - i * .22, -i * .015, PI / 2); add(b, ball(.24, 12), TURQ, 0, .65); for (const d of [1, -1]) add(b, ball(.19, 10), RED, d * .17, .72, .1);
  }],
  lava: ['Phoenix Wing', g => {
    rocks(g, [[1.15, 0, .15, 0, .5], [.6, .9, .25, .3, .7], [.6, -.9, .2, .4, .7]], BASALT); around(5, a => add(g, bolt([[cos(a) * .3, .7, sin(a) * .3], [cos(a + .4) * .8, .55, sin(a + .4) * .8], [cos(a + .2) * 1.2, .2, sin(a + .2) * 1.2]], .06), LAVA)); K.flame(g, .8, 0, .55, 0);
    const b = flutter(g, 2.7, w => { for (let i = 0; i < 7; i++) { const a = 1.15 - i * .36, len = [1.9, 2.25, 2.3, 2.0, 1.6, 1.5, 1.4][i]; const h = node(w, .05, .05, -i * .02, 0, 0, a); add(h, horn([[0, 0, 0], [len * .5, .1, 0], [len, -.05, 0]], u => .06 + .2 * sin(PI * min(1, u * .8 + .1)), 8, 5), i % 2 ? RUBY : LAVA, 0, 0, 0, 0, 0, 0, 1, 1, .35); add(h, ball(.13, 7), SUN, len * .82, 0, .06, 0, 0, 0, 1.4, .9, .5); } }, { amount: .5 });
    bug(b, BASALT, SUN, SUN, LAVA); for (const d of [-.3, 0, .3]) add(b, horn([[0, -.8, 0], [d, -1.4, 0], [d * 2.4, -1.9 + abs(d), 0]], u => .1 - .07 * u, 8, 5), LAVA); 
  }],
  space: ['Nebula Monarch', g => {
    add(g, lathe([[0, 0], [1.1, 0], [1.2, .1], [.5, .3], [.12, .7], [.06, 1.5]], 24), NIGHT); add(g, torus(1.15, .05), CYAN, 0, .1, 0, PI / 2);
    const b = flutter(g, 2.6, w => { for (const [p, c] of [[UP, NIGHT], [LOW, NIGHT]]) add(w, extrude(outline(p), .05, .02, 7), c, 0, 0, p === UP ? 0 : -.05); for (const [p, k, c, z] of [[UP, .84, VIOLET, .03], [UP, .56, PINK, .06], [LOW, .8, CYAN, -.02], [LOW, .48, VIOLET, .02]]) { const o = p === UP ? .1 : .08; add(w, extrude(outline(p, k), .05, .005, 6), c, o, p === UP ? .09 : -.06, z); } for (const [x, y, r] of [[1.7, 1.35, .17], [1.3, .55, .12], [1.0, 1.25, .12], [.7, .45, .1], [1.05, -.75, .13], [.6, -.35, .09]]) add(w, star(r, .05, 4, .35), LIGHT, x, y, .1); }); bug(b, SILVER, CYAN, SUN, VIOLET);
    const r = move(g, 'spin', 'y', .2, 0, 0, 2.5, 0); r.rotation.x = .25; around(9, (a, i) => add(r, i % 3 ? octa(.07) : ball(.12, 8), i % 3 ? CYAN : AMBER, cos(a) * 2.0, 0, sin(a) * 2.0));
  }],
};
