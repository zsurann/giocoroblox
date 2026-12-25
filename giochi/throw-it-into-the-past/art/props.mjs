// Il mondo (piedistalli, Portale del Tempo, museo) e i pezzi delle rivelazioni. Qui 1 unità = 1 stud.
import * as THREE from 'three';
import * as K from './kit.mjs';
const { PI, TAU, sin, cos, max, sqrt, add, node, move, around, ball, box, cyl, cone, torus, octa, lathe, tube, horn, crystal, cut, extrude, shape, starShape, star, gear, ring, rock, flat, bolt, seeded, paint, metal, glass, glow, gem } = K;
const { GOLD, SILVER, ROSE, WOOD, IVORY, MARBLE, NIGHT, STONE, LEAF, RED, BLUE, LAPIS, ICE, DEEP, RUBY, EMERALD, SAPPHIRE, AMETHYST, AMBER, SUN, LIGHT, CYAN, PINK, VIOLET, PANE } = K;
const ERA = 'Era:FFFFFF'; // prende il colore dato dal gioco
const PALE = paint('E6D9EA');

export const places = {
  portal_base: ['', g => {
    for (let i = 0; i < 5; i++) { const r = 30 - i * 3.6; add(g, cyl(r, r, 2, 48), i % 2 ? PALE : MARBLE, 0, 1 + i * 2); add(g, torus(r, .28, 48, 6), GOLD, 0, 2 + i * 2, 0, PI / 2); } add(g, lathe([[0, 10], [12, 10], [11, 12], [7.5, 14], [6, 18], [6.6, 22], [10, 25], [12.5, 27], [12.5, 29], [0, 29]], 36), MARBLE); for (const [r, y] of [[11, 12], [6.1, 18], [12.6, 28]]) add(g, torus(r, .5, 40, 8), GOLD, 0, y, 0, PI / 2); around(12, a => add(g, cut(1, 8), SAPPHIRE, cos(a) * 12.7, 28, sin(a) * 12.7, PI / 2, 0, PI / 2 - a));
    around(6, (a, i) => { const h = node(g, 0, 12.5, 0, 0, a + PI / 6), m = move(h, 'spin', 'z', i % 2 ? .05 : -.05, 0, 0, 0, 17.5); add(m, gear(8.6, 16, 1.6), i % 2 ? GOLD : ROSE); add(m, ball(1.9, 12), i % 2 ? ROSE : GOLD); });
    around(6, a => { const h = node(g, cos(a) * 36, 0, sin(a) * 36, 0, -a + PI / 4); add(h, box(6.5, 3, 6.5), MARBLE, 0, 1.5); add(h, box(6.8, .5, 6.8), GOLD, 0, 3.1); add(h, flat(cyl(1.1, 2.9, 21, 4)), NIGHT, 0, 13.8, 0, 0, PI / 4); for (const y of [7, 12, 17]) { const r = 3.3 - y * .0857; add(h, flat(cyl(r, r + .05, .6, 4)), GOLD, 0, y, 0, 0, PI / 4); add(h, octa(.55), glow('5FE8FF'), 0, y + 2.4, 0, 0, 0, 0, 1, 1.6, 1); for (const d of [1, -1]) { add(h, octa(.5), CYAN, d * (r * .707 - .1), y + 2.2, 0, 0, 0, 0, .6, 1.7, .9); add(h, octa(.5), CYAN, 0, y + 2.2, d * (r * .707 - .1), 0, 0, 0, .9, 1.7, .6); } } const b = move(h, 'bob', 'y', .8, .25, 0, 28, 0, a); add(b, octa(2.3), glow('FF5FB0')); });
    for (const [r, n, s, y] of [[52, 9, .012, 66], [58, 7, -.009, 82]]) { const m = move(g, 'spin', 'y', s, 0, 0, y, 0); around(n, (a, i) => { const k = 1.6 + (i * 5 % 4) * .8; add(m, flat(rock(k, 0)), STONE, cos(a) * r, sin(i * 2.3) * 9, sin(a) * r); if (i % 2) add(m, crystal(k * .4, k * 1.7), CYAN, cos(a) * r, sin(i * 2.3) * 9 + k * .5, sin(a) * r); }); }
  }],
  portal_a: ['', g => { add(g, ring(42, 35.6, 6, .5, 40), MARBLE); for (const z of [3.4, -3.4]) for (const r of [42, 35.8]) add(g, torus(r, .55, 72, 7), GOLD, 0, 0, z); around(12, (a, i) => { add(g, box(1.3, 4.2, 7.8), GOLD, cos(a) * 38.8, sin(a) * 38.8, 0, 0, 0, a + PI / 2); if (i % 3 === 0) for (const d of [1, -1]) add(g, cut(2.6, 8), SAPPHIRE, cos(a) * 38.8, sin(a) * 38.8, d * 3.9, d * PI / 2); }); }],
  portal_b: ['', g => { add(g, ring(34.4, 30.8, 4.4, .4, 40), NIGHT); around(48, (a, i) => add(g, box(i % 4 ? .35 : .8, i % 4 ? 1.1 : 2.6, 5.2), i % 4 ? SILVER : SUN, cos(a) * 32.6, sin(a) * 32.6, 0, 0, 0, a + PI / 2)); }],
  portal_c: ['', g => { add(g, ring(29.8, 27.4, 3, .4, 40), GOLD); around(8, (a, i) => { const h = node(g, 0, 0, 0, 0, 0, a); add(h, extrude(starShape(5, 2.5, 1.2), 3.6, .2), GOLD, 26, 0); add(h, cut(.9, 6), i % 2 ? RUBY : EMERALD, 26, 0, 2.1, PI / 2); }); }],
  portal_swirl: ['', g => { const arm = (n, c, w, z, tw, R) => around(n, a => add(g, horn(Array.from({ length: 9 }, (_, i) => { const r = 1.5 + i * (R - 1.5) / 8, b = a + tw * sqrt(i / 8) * 2.6; return [cos(b) * r, sin(b) * r, z - r * .03]; }), u => w * sin(PI * (.12 + u * .8)), 22, 6), c)); arm(4, CYAN, 1.5, .4, 1, 26); arm(4, glow('B45CFF'), 1.7, 0, .55, 26.5); arm(6, PINK, .5, .9, 1.25, 24.5); const r = seeded(9); for (let i = 0; i < 46; i++) { const a = r() * TAU, d = 5 + r() * 20.5, k = .3 + r() ** 2 * .6; add(g, octa(k), i % 4 ? LIGHT : glow('FFE45A'), cos(a) * d, sin(a) * d, .3, 0, 0, 0, 1, 1.5, .5); } }],
  portal_disc: ['', g => { [['0D1C6B', 27.5], ['1B2A94', 21.5], ['3340BE', 15.5], ['5C58E6', 9.5]].forEach(([c, r], i) => add(g, cyl(r, r, 1 + i * .12, 56), paint(c), 0, 0, 0, PI / 2)); }],
  lawn: ['', g => { for (let i = 0; i < 28; i++) for (let j = i % 2; j < 28; j += 2) add(g, new THREE.PlaneGeometry(10, 10), paint('8CF03A'), i * 10 - 135, 0, j * 10 - 135, -PI / 2); }], // le caselle chiare del prato, 280 x 280
  crater: ['', g => { // le crepe del pavimento quando un reperto atterra: buio, luce dentro (la tinge il gioco), lastre sollevate
    const r = seeded(23), N = 9; const vein = (p, w, y, c) => { const s = p.map((q, i) => { const a = p[max(0, i - 1)], b = p[Math.min(p.length - 1, i + 1)], l = Math.hypot(b[0] - a[0], b[1] - a[1]), k = w * (1 - i / (p.length - 1)) * (i % 2 ? 1 : .7) + .02; return [q, -(b[1] - a[1]) / l * k, (b[0] - a[0]) / l * k]; }); add(g, extrude(shape([...s.map(([q, u, v]) => [q[0] + u, q[1] + v]), ...[...s].reverse().map(([q, u, v]) => [q[0] - u, q[1] - v])]), .04, 0), c, 0, y, 0, -PI / 2); };
    for (let i = 0; i < N; i++) { let a = (i + r() * .5) / N * TAU, d = 4.6; const p = [[cos(a) * d, sin(a) * d]], n = 4 + i % 3; for (let j = 0; j < n; j++) { a += (j % 2 ? 1 : -1) * (.08 + r() * .13); d += 1.5 + r() * 1.3; p.push([cos(a) * d, sin(a) * d]); } vein(p, .62, .03, NIGHT); vein(p, .3, .07, LIGHT); const m = p[2], b = a + (i % 2 ? .7 : -.7), q = [m, [m[0] + cos(b) * 1.7, m[1] + sin(b) * 1.7], [m[0] + cos(b + .3) * 3.4, m[1] + sin(b + .3) * 3.4]]; vein(q, .36, .03, NIGHT); vein(q, .16, .07, LIGHT);
      const t = (i + .5) / N * TAU, h = node(g, cos(t) * 6.6, .2, sin(t) * 6.6, 0, -t); add(h, flat(cyl(1.0, 1.25, .5, 5)), i % 2 ? MARBLE : PALE, 0, .15, 0, 0, i, .32 + r() * .2, 1, 1, .8); }
  }],
  // Le parti che arrivano con le rinascite
  arch: ['', g => { // corona l'insegna: sole con raggi, ali e gemme
    add(g, tube(Array.from({ length: 15 }, (_, i) => { const a = i / 14 * PI; return [cos(a) * 24, sin(a) * 9, 0]; }), .9, 40, 8), GOLD); add(g, tube(Array.from({ length: 15 }, (_, i) => { const a = i / 14 * PI; return [cos(a) * 21.6, sin(a) * 7.2, 0]; }), .45, 40, 6), MARBLE); around(9, (a, i) => { const b = (i + .5) / 9 * PI; add(g, ball(1.1, 10), i % 2 ? RUBY : SAPPHIRE, cos(b) * 24, sin(b) * 9, 0); }); const s = move(g, 'spin', 'z', .04, 0, 0, 9.4, 0); add(s, ball(2.7, 18), SUN); around(12, (a, i) => add(node(s, 0, 0, 0, 0, 0, a), flat(cone(.7, i % 2 ? 2.2 : 3.4, 4)), GOLD, 0, i % 2 ? 3.7 : 4.3, 0)); for (const d of [1, -1]) for (let i = 0; i < 6; i++) add(g, ball(1, 8), i % 2 ? SILVER : GOLD, d * (5.4 + i * 1.9), 10.2 - i * .5, 0, 0, 0, d * (.75 - i * .13), 2.2 - i * .12, .55, .4);
  }],
};

const egg = (R, H, s) => Array.from({ length: s + 1 }, (_, i) => { const a = i / s * PI; return [sin(a) * R * (1 + .12 * cos(a)), H - cos(a) * H]; });
// Lo schermo in frantumi: anelli di schegge attorno al punto del colpo, metà altezza dello schermo = 1.
const HIT = [.08, .05], RING = [0, .17, .42, .8, 1.4, 2.5], SIDES = 10, crackAt = (() => { const r = seeded(77), a = Array.from({ length: SIDES }, (_, i) => (i + (r() - .5) * .6) / SIDES * TAU), w = Array.from({ length: 6 * SIDES }, () => .84 + r() * .32); return (k, i) => { i %= SIDES; return [HIT[0] + cos(a[i] + k % 2 * .12) * RING[k] * w[k * SIDES + i], HIT[1] + sin(a[i] + k % 2 * .12) * RING[k] * w[k * SIDES + i]]; }; })();
const shards = f => { for (let k = 0; k < 5; k++) for (let i = 0; i < SIDES; i++) f(k ? [crackAt(k, i), crackAt(k, i + 1), crackAt(k + 1, i + 1), crackAt(k + 1, i)] : [HIT, crackAt(1, i), crackAt(1, i + 1)], k); };
const crackLines = (from, to) => ['', g => shards((q, k) => { if (k >= from && k < to) q.forEach(([x, y], i) => { const [u, v] = q[(i + 1) % q.length], w = .008 + k * .002; add(g, box(Math.hypot(u - x, v - y), w, w), LIGHT, (x + u) / 2, (y + v) / 2, 0, 0, 0, Math.atan2(v - y, u - x)); }); })];
const dial = r => a => [cos(a) * r, sin(a) * r];
export const stage = {
  plinth: ['', g => { add(g, lathe([[0, -9], [6.5, -9], [7, -8], [6.2, -7], [6, -3.4], [8.4, -2.2], [9.6, -1.8], [9.6, -.5], [9, 0], [0, 0]], 40), NIGHT); for (const [r, y] of [[9.62, -.6], [9.62, -1.7], [6.1, -3.4]]) add(g, torus(r, .2, 48, 7), GOLD, 0, y, 0, PI / 2); around(16, (a, i) => add(g, cut(.55, 8), i % 2 ? SAPPHIRE : AMETHYST, cos(a) * 9.75, -1.15, sin(a) * 9.75, PI / 2, 0, PI / 2 - a)); add(g, torus(7.6, .1, 48, 5), CYAN, 0, .02, 0, PI / 2); }],
  egg: ['', g => add(g, flat(lathe(egg(4.1, 5, 12), 16)), paint('D9A050'))],
  egg_cracks: ['', g => { const r = seeded(41); for (let k = 0; k < 8; k++) { let a = k * .8, y = 5 + (r() - .5) * 4; const p = []; for (let j = 0; j < 7; j++) { const w = sqrt(max(.05, 1 - ((y - 5) / 5) ** 2)) * 4.16; p.push([cos(a) * w, y, sin(a) * w]); a += (r() - .3) * .42; y += (r() - .45) * 1.4; } add(g, bolt(p, .1), glow('FFE08A')); } }],
  drop: ['', g => add(g, lathe(Array.from({ length: 22 }, (_, i) => { const u = i / 21, a = u * PI; return [sin(a) * 4.9 * (u < .5 ? 1 : 1 - .35 * (u - .5)), -cos(a) * 5.6]; }), 28), glass('FF9A1E'))],
  thread: ['', g => add(g, cyl(.25, .45, 24, 10), glass('FFB040'), 0, 12)],
  crystal: ['', g => add(g, crystal(1.2, 4), ICE)],
  crystal_deep: ['', g => add(g, crystal(1.2, 4), DEEP)],
  shard: ['', g => add(g, flat(new THREE.TetrahedronGeometry(1)), ERA)],
  chunk: ['', g => add(g, flat(rock(1, 0)), ERA)],
  kite: ['', g => { add(g, extrude(shape([[0, 0], [1, 1.9], [0, 3.4], [-1, 1.9]]), .16, .1), ERA); add(g, extrude(shape([[0, .8], [.45, 1.9], [0, 2.7], [-.45, 1.9]]), .4, .05), LIGHT); }],
  star: ['', g => add(g, star(1, .3), ERA)],
  spark: ['', g => add(g, octa(1), ERA)],
  accretion: ['', g => { around(4, (a, i) => add(g, horn(Array.from({ length: 12 }, (_, j) => { const b = a + j * .5, r = 2.6 + j * .5; return [cos(b) * r, 0, sin(b) * r]; }), u => .75 * sin(PI * (.1 + u * .85)), 30, 6), i % 2 ? glow('FF7AD8') : glow('FFC27A'), 0, 0, 0, 0, 0, 0, 1, .28, 1)); for (const [r, w, c] of [[2.75, .28, glow('FFE9C8')], [3.7, .16, glow('FFB26A')], [4.8, .14, glow('FF7AD8')], [6.2, .12, VIOLET], [7.5, .08, VIOLET]]) add(g, torus(r, w, 56, 6), c, 0, 0, 0, PI / 2, 0, 0, 1, 1, .4); }],
  dial: ['', g => { add(g, cyl(9.2, 9.2, .5, 56), paint('2A0B4A'), 0, 0, -.3, PI / 2); add(g, torus(9.3, .42, 64, 8), GOLD); add(g, torus(7.0, .09, 56, 5), GOLD, 0, 0, .05); add(g, torus(3.8, .08, 40, 5), ROSE, 0, 0, .05); around(60, (a, i) => { if (i % 5) add(g, box(.1, .42, .12), GOLD, cos(a) * 8.6, sin(a) * 8.6, .05, 0, 0, a + PI / 2); }); around(12, a => { const [x, y] = dial(7.85)(a); add(g, torus(1.02, .11, 22, 6), GOLD, x, y, .15); add(g, cyl(.95, .95, .1, 18), NIGHT, x, y, 0, PI / 2); }); around(12, a => add(node(g, 0, 0, .02, 0, 0, a), flat(cone(.35, 2.6, 4)), ROSE, 0, 5.3, 0, 0, 0, 0, 1, 1, .15)); }],
  hand_long: ['', g => { add(g, extrude(shape([[-.24, -1], [.24, -1], [.14, 4.4], [.5, 5.3], [0, 7], [-.5, 5.3], [-.14, 4.4]]), .16, .06), GOLD); add(g, cyl(.5, .5, .4, 16), GOLD, 0, 0, 0, PI / 2); }],
  hand_short: ['', g => { add(g, extrude(shape([[-.3, -1], [.3, -1], [.18, 2.9], [.6, 3.6], [0, 4.9], [-.6, 3.6], [-.18, 2.9]]), .16, .06), ROSE); }],
  pane: ['', g => shards(q => add(move(g, 'still', 'y', 0, 0), extrude(shape(q), .02, 0), ERA))],
  cracks_1: crackLines(0, 1),
  cracks_2: crackLines(1, 3),
  cracks_3: crackLines(3, 5),
  house: ['', g => { add(g, box(1.5, 1.9, 1.5), IVORY, 0, .95); add(g, flat(cone(1.45, 1.3, 4)), ERA, 0, 2.5, 0, 0, PI / 4); add(g, box(.4, .75, .1), WOOD, 0, .38, .76); for (const d of [1, -1]) add(g, box(.32, .36, .1), SUN, d * .45, 1.3, .76); }],
  tower: ['', g => { add(g, cyl(.75, .85, 3, 10), IVORY, 0, 1.5); add(g, cone(1.1, 1.6, 10), ERA, 0, 3.8); add(g, box(.34, .5, .1), SUN, 0, 2.2, .8); }],
  pine: ['', g => K.tree(g, 0, 0, 0, 2.6)],
  town: ['', g => { add(g, cyl(46, 46, 1, 56), paint('7ED65A'), 0, -.52); add(g, cyl(10.5, 10.5, .1, 36), paint('F2CB82'), 0, .02); around(6, a => add(g, box(4, .08, 30), paint('F2CB82'), sin(a) * 24, .02, cos(a) * 24, 0, a)); }],
  fissures: ['', g => around(11, (a, i) => { const L = 11 + i * 7 % 5 * 2; add(node(g, 0, .1, 0, 0, a), extrude(shape([[4, -.4], [4 + L * .4, .5], [4 + L, 0], [4 + L * .45, -.15]]), .08, 0), glow('FFB03A'), 0, 0, 0, -PI / 2); })],
};
