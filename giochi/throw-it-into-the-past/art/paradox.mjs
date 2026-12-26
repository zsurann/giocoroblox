// Il Paradosso: i cieli che si aprono dietro al museo di chi ha rotto il tempo. Sono fondali di teatro: strati di cielo ritagliati,
// una cornice d'oro e un astro. Il centro dell'arco è in (0, 0, 0), il cielo sta a 110 verso +Z e guarda verso -Z.
import * as THREE from 'three';
import { PI, TAU, sin, cos, max, abs, V, add, node, around, seeded, ball, cyl, torus, tube, ring, octa, star, moon, extrude, shape, paint, GOLD, SUN, AMBER, RUBY, NIGHT } from './kit.mjs';

const WIDE = 58 * PI / 180, R = 110;
const at = (a, e, r = R) => V(r * cos(e) * sin(a), r * sin(e), r * cos(e) * cos(a));
const arch = a => .98 * Math.pow(max(cos(a / WIDE * PI / 2), 0), .5); // il profilo della volta, in radianti

function patch(r, low, high, thick = .9, n = 56, m = 8) { // un pezzo di cielo con due facce e i bordi chiusi
  const pos = [], index = [], side = [r - thick / 2, r + thick / 2], id = (s, i, j) => s * (n + 1) * (m + 1) + i * (m + 1) + j;
  for (const q of side) for (let i = 0; i <= n; i++) { const a = -WIDE + 2 * WIDE * i / n, l = low(a), h = max(high(a), l + .002); for (let j = 0; j <= m; j++) pos.push(...at(a, l + (h - l) * j / m, q)); }
  const quad = (a, b, c, d) => index.push(a, b, c, a, c, d);
  for (let i = 0; i < n; i++) for (let j = 0; j < m; j++) { quad(id(0, i, j), id(0, i, j + 1), id(0, i + 1, j + 1), id(0, i + 1, j)); quad(id(1, i, j), id(1, i + 1, j), id(1, i + 1, j + 1), id(1, i, j + 1)); }
  for (let i = 0; i < n; i++) { quad(id(0, i, m), id(1, i, m), id(1, i + 1, m), id(0, i + 1, m)); quad(id(0, i, 0), id(0, i + 1, 0), id(1, i + 1, 0), id(1, i, 0)); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setIndex(index); g.computeVertexNormals(); return g;
}

const BASE = .1; // quanto è alto da terra il bordo di sotto
function sky(g, colors, waves, seed) {
  const cuts = [1, .8, .6, .41, .24], rnd = seeded(seed), phase = cuts.map(() => rnd() * TAU);
  const top = k => a => BASE + (arch(a) - BASE) * cuts[k] + (k ? waves(a * 9 + phase[k], k) * .035 * cos(a / WIDE * PI / 2) : 0);
  const foot = a => BASE - .045 * abs(sin(a * 13)); // l'orlo di nuvole
  colors.forEach((c, k) => add(g, patch(R - k * 2.4, k === colors.length - 1 ? foot : a => max(foot(a) + .01, top(k + 1)(a) - .09), top(k)), paint(c)));
  const rim = []; for (let i = 0; i <= 40; i++) { const a = -WIDE + 2 * WIDE * i / 40; const p = at(a, max(arch(a), BASE), R - .2); rim.push([p.x, p.y, p.z]); }
  add(g, tube(rim, 1.25, 90, 8), GOLD);
  for (const i of [6, 13, 20, 27, 34]) { const p = V(...rim[i]); const h = node(g, p.x, p.y, p.z, 0, Math.atan2(p.x, p.z) + PI); add(h, ball(i === 20 ? 3.4 : 2.3, 18), GOLD); add(h, octa(i === 20 ? 2.6 : 1.6), i === 20 ? RUBY : AMBER, 0, 0, i === 20 ? 1.9 : 1.4); }
}
const facing = (g, a, e, r, s = 1, roll = 0) => { const p = at(a, e, r); const h = node(g, p.x, p.y, p.z, 0, a + PI, roll, s); return node(h, 0, 0, 0, e * .9); }; // +Z guarda il museo
function stars(g, n, color, seed) { const rnd = seeded(seed); for (let i = 0; i < n; i++) { const a = (rnd() * 1.6 - .8) * WIDE, t = .5 + rnd() * .42, e = BASE + (arch(a) - BASE) * t; if (abs(a) < .32 && e < .8) continue; add(facing(g, a, e, R - 5.5, .8 + rnd() * 1.1, rnd()), star(1.35, .5, i % 3 ? 4 : 5, .42), color); } }
function cloud(g, a, e, s, color) { const h = facing(g, a, e, R - 13, s); for (const [x, y, r] of [[-5.4, 0, 2.6], [-2.4, 1.5, 3.5], [1.6, 2.1, 4.1], [5.2, .4, 2.9]]) add(h, ball(r, 16), color, x, y, 0, 0, 0, 0, 1, .86, .6); add(h, ball(3.2, 14), color, 0, -.9, 0, 0, 0, 0, 2.5, .55, .7); }
const face = (g, dark, blush, s = 1) => { for (const x of [-1, 1]) { add(g, ball(.62 * s, 14), dark, x * 2.5 * s, .7 * s, 0, 0, 0, 0, 1, 1.45, .5); add(g, ball(.8 * s, 12), blush, x * 4.1 * s, -.8 * s, -.1, 0, 0, 0, 1.2, .7, .3); } add(g, torus(1.35 * s, .3 * s, 20, 6, PI), dark, 0, -.5 * s, 0, 0, 0, PI); };

const BLUSH = paint('FF7A8A'), CREAM = paint('FFF0C9');
export const paradox = {
  sky_1: ['', g => { // il tramonto che non finisce: il sole a metà nell'orizzonte
    sky(g, ['4A2BB0', '9A3BC4', 'F0457E', 'FF7D4D', 'FFB63D'], a => sin(a), 5);
    const s = facing(g, 0, .47, R - 14, 1.55); around(16, (a, i) => add(s, extrude(shape([[-1.5, 10.6], [1.5, 10.6], [0, i % 2 ? 14 : 16.4]]), .9, .15), i % 2 ? AMBER : GOLD, 0, 0, -.6, 0, 0, a)); add(s, ball(10, 34), SUN, 0, 0, 0, 0, 0, 0, 1, 1, .3); add(s, torus(10, .7, 48, 8), GOLD); face(node(s, 0, .6, 3), NIGHT, BLUSH, 1.15);
    stars(g, 16, paint('FFE9A8'), 9); for (const [a, e, k] of [[-.62, .34, 1.1], [.6, .42, .95], [-.3, .17, 1.35], [.36, .16, 1.2]]) cloud(g, a, e, k, paint('FFD3C2'));
  }],
  sky_2: ['', g => { // la notte delle aurore: la luna che dorme e tre nastri
    sky(g, ['151B5C', '1F2F8A', '2450B8', '1E86B0', '27B79B'], a => sin(a) * 1.1 + sin(a * 2.3) * .5, 11);
    for (const [k, c] of [[0, '4DF0A8'], [1, '6BE3FF'], [2, 'B58CFF']]) { const w = a => .52 + k * .11 + .055 * sin(a * 7 + k * 1.7); add(g, patch(R - 6.5 - k * .8, a => w(a), a => w(a) + (.018 + .062 * abs(sin(a * 11 + k))) * max(cos(a / WIDE * PI / 2 * 1.25), 0), .7, 60, 3), paint(c)); }
    const s = facing(g, 0, .46, R - 15, 1.6); add(s, moon(11, 2.6), paint('FFF0B8'), 0, 0, 0, 0, 0, .5); add(s, torus(1.5, .32, 20, 6, PI), NIGHT, -6.4, 1.2, 1.9, 0, 0, PI + .3); add(s, ball(.9, 12), BLUSH, -7.2, -1.6, 1.8, 0, 0, 0, 1.2, .7, .3); add(s, star(2.7, 1, 5), GOLD, 4.6, 1.8, .6, 0, 0, .2);
    stars(g, 30, paint('E9F4FF'), 21); for (const [a, e, k] of [[-.55, .19, 1.2], [.5, .2, 1.3]]) cloud(g, a, e, k, paint('A9C8F2'));
  }],
  sky_3: ['', g => { // la galassia di zucchero: un pianeta con gli anelli e le sue lune
    sky(g, ['2B1070', '5A22B8', 'A034D6', 'F0479E', 'FF86BE'], a => abs(sin(a * .8)) * 1.5 - .7, 17);
    const s = facing(g, 0, .47, R - 19, 1.45); add(s, ball(9, 34), paint('38D6E8')); for (const [y, c, r] of [[4.4, 'FFF3B0', 7.86], [.8, 'FF9ED2', 8.98], [-3.6, '7C5CFF', 8.26]]) add(s, cyl(r, r, 1.7, 40), paint(c), 0, y, 0, 0, 0, 0, 1.012, 1, 1.012);
    const h = node(s, 0, 0, 0, .42, 0, .34); add(h, torus(14, 1, 60, 8), GOLD, 0, 0, 0, PI / 2, 0, 0, 1, 1, .35); add(h, torus(16.8, .7, 60, 8), paint('FFD1EC'), 0, 0, 0, PI / 2, 0, 0, 1, 1, .35); face(node(s, 0, -.2, 8.7), NIGHT, BLUSH, .9);
    for (const [a, e, r, c] of [[-.56, .52, 3.6, 'FFB52E'], [.55, .5, 4.4, '7CFF9E'], [.42, .24, 2.4, 'FFF3B0']]) { const m = facing(g, a, e, R - 11); add(m, ball(r, 20), paint(c)); add(m, ball(r * .32, 10), paint('FFF6E0'), -r * .4, r * .35, r * .72, 0, 0, 0, 1, 1, .4); }
    stars(g, 26, paint('FFE27A'), 33);
  }],
  sky_4: ['', g => { // l'eternità d'oro: l'orologio che segna sempre le tredici
    sky(g, ['6E1C5E', 'B8323F', 'EE6A1F', 'FFA51F', 'FFD24A'], a => sin(a * 1.4) * .9, 29);
    const s = facing(g, 0, .47, R - 14, 1.5); around(12, (a, i) => add(s, extrude(shape([[-1.7, 10.8], [1.7, 10.8], [0, i % 2 ? 14.6 : 18]]), 1, .15), i % 2 ? AMBER : GOLD, 0, 0, -.9, 0, 0, a)); add(s, cyl(10.6, 10.6, 2, 56), GOLD, 0, 0, 0, PI / 2); add(s, torus(10.4, .9, 56, 10), SUN, 0, 0, 1); add(s, cyl(9.4, 9.4, .6, 56), CREAM, 0, 0, 1.1, PI / 2);
    around(13, (a, i) => add(node(s, 0, 0, 1.5, 0, 0, -a), i ? octa(.62) : star(1.5, .5, 5), i ? NIGHT : RUBY, 0, 7.7, 0)); add(s, extrude(shape([[-.7, -1.6], [.7, -1.6], [.35, 6.2], [0, 7], [-.35, 6.2]]), .5, .1), NIGHT, 0, 0, 1.7); add(s, extrude(shape([[-.9, -1.3], [.9, -1.3], [.4, 4], [0, 4.8], [-.4, 4]]), .5, .1), RUBY, 0, 0, 2.1, 0, 0, -TAU / 13); add(s, ball(1.2, 16), GOLD, 0, 0, 2.4);
    stars(g, 22, paint('FFF0B0'), 41); for (const [a, e, k] of [[-.58, .36, 1.1], [.6, .34, 1.15], [-.28, .17, 1.3], [.34, .17, 1.2]]) cloud(g, a, e, k, paint('FFE2B0'));
  }],
};
