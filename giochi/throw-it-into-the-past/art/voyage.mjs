// Le Spedizioni: la mongolfiera degli esploratori, il suo molo, il forziere che riportano e l'icona del tasto.
import { PI, TAU, sin, cos, add, node, move, around, ball, box, cyl, cone, torus, lathe, shape, extrude, star, tube, cut, heart, paint, GOLD, IVORY, SUN, RUBY, SAPPHIRE, EMERALD, OAK, WOOD } from './kit.mjs';
import * as THREE from 'three';

const VIOLET = paint('7A3BFF'), CREAM = paint('FFF1CF'), PINK = paint('FF4F9A'), TEAL = paint('16C7B7'), ROPE = paint('D9A65B'), WICKER = paint('C98438'), DARK = paint('8A5320'), SKY = paint('2F8BFF'), NAVY = paint('2A2370');
const half = u => 4.9 * (u < .43 ? Math.sqrt(1 - (1 - u / .43) ** 2) : 1 - ((u - .43) / .57) ** 1.8 * .75); // il profilo del pallone, dalla cima alla bocca

function envelope(g, y) {
  const n = 12, H = 10.6, by = [[], []];
  const at = (u, a, k) => { const r = half(u) * (1 + .035 * k); return [sin(a) * r, y + H * (1 - u), cos(a) * r]; };
  for (let i = 0; i < n; i++) for (let s = 0; s < 3; s++) for (let k = 0; k < 14; k++) { // ogni spicchio è un po' bombato
    const a = (i + s / 3) / n * TAU, A = (i + (s + 1) / 3) / n * TAU, b = sin(s / 3 * PI), B = sin((s + 1) / 3 * PI), u = (k / 14) ** 1.5, U = ((k + 1) / 14) ** 1.5;
    by[i % 2].push([at(u, a, b), at(U, a, b), at(U, A, B), at(u, A, B)]);
  }
  const mesh = list => { const q = new THREE.BufferGeometry(), t = []; for (const [a, b, c, d] of list) t.push(...a, ...b, ...c, ...a, ...c, ...d); q.setAttribute('position', new THREE.Float32BufferAttribute(t, 3)); q.computeVertexNormals(); return q; };
  add(g, mesh(by[0]), VIOLET); add(g, mesh(by[1]), CREAM);
  add(g, torus(half(.46) + .1, .3, 48, 8), PINK, 0, y + H * .54, 0, PI / 2); add(g, torus(half(.46) + .16, .1, 48, 6), GOLD, 0, y + H * .54 + .36, 0, PI / 2); add(g, torus(half(.5) + .16, .1, 48, 6), GOLD, 0, y + H * .54 - .36, 0, PI / 2);
  around(6, a => { const h = node(g, 0, y + H * .54, 0, 0, a); add(h, star(.72, .22, 5, .5), SUN, 0, 0, half(.46) + .42); });
  add(g, torus(half(1) + .02, .2, 28, 8), GOLD, 0, y + .06, 0, PI / 2);
  add(g, lathe([[0, 0], [1.0, 0], [.8, .35], [.35, .5], [.3, .9], [0, .9]], 16), GOLD, 0, y + H - .22); add(g, ball(.34, 12), RUBY, 0, y + H + .95);
}
function basket(g) {
  add(g, lathe([[0, .1], [1.55, .1], [1.95, .5], [2.05, 2.0], [1.75, 2.0], [1.7, .55], [0, .5]], 20), WICKER);
  for (const y of [.55, 1.0, 1.45]) add(g, torus(1.97 + (y - .55) * .07, .1, 28, 6), DARK, 0, y, 0, PI / 2);
  add(g, torus(1.93, .24, 28, 8), PINK, 0, 2.05, 0, PI / 2); around(8, a => add(g, ball(.17, 8), GOLD, cos(a) * 1.93, 2.24, sin(a) * 1.93));
  around(4, a => { add(g, cyl(.1, .1, 3.2, 6), GOLD, cos(a) * 1.72, 3.55, sin(a) * 1.72, sin(a) * -.13, 0, cos(a) * .13); const h = node(g, 0, 0, 0, 0, a); add(h, lathe([[0, -.55], [.36, -.42], [.42, .1], [.16, .42], [.2, .56], [0, .56]], 10), CREAM, 0, 1.05, 2.34); add(h, torus(.18, .06, 10, 5), PINK, 0, 1.47, 2.34, PI / 2); }, PI / 4);
  add(g, star(.62, .2, 5, .5), SUN, 0, 1.2, 2.18);
}
function chest(g) {
  add(g, box(5, 2.3, 3.2), VIOLET, 0, 1.45); add(g, box(5.3, .45, 3.5), GOLD, 0, .4); add(g, box(5.24, .34, 3.44), GOLD, 0, 2.5);
  for (const x of [-1.55, 1.55]) add(g, box(.5, 2.4, 3.46), GOLD, x, 1.45);
  for (const x of [-2.55, 2.55]) for (const z of [-1.62, 1.62]) { add(g, ball(.42, 12), GOLD, x, .36, z); add(g, box(.36, 2.3, .36), GOLD, x * .98, 1.45, z * .98); }
  for (const s of [-1, 1]) add(g, torus(.55, .13, 18, 6, PI), GOLD, s * 2.72, 1.5, 0, 0, PI / 2, PI);
  for (const x of [-.86, .86]) add(g, cut(.34, 8), x < 0 ? SAPPHIRE : EMERALD, x * 2.7, 1.45, 1.72, PI / 2);
  add(g, box(4.4, .2, 2.7), SUN, 0, 2.55); // il tesoro che brilla quando si apre
  [[-1.5, .4], [-.7, -.5], [.1, .5], [.9, -.3], [1.6, .5], [-1.1, .9], [.6, .95]].forEach(([x, z], i) => add(g, cyl(.46, .46, .16, 14), GOLD, x, 2.72 + (i % 3) * .1, z, .3 * (i % 2 ? 1 : -1), 0, .35 * (i % 3 - 1)));
}
function lidOf(g) { // il perno è la cerniera, dietro
  const arc = (r, w, t, x) => { const q = new THREE.CylinderGeometry(r, r, w, 18, 1, false, 0, PI); q.rotateZ(PI / 2); q.scale(1, .72, 1); add(g, q, t, x, 0, 1.72); };
  arc(1.62, 5, VIOLET, 0); for (const x of [-2.5, -1.55, 1.55, 2.5]) arc(1.78, .46, GOLD, x);
  add(g, box(5.3, .3, .3), GOLD, 0, .1, 3.36);
  add(g, lathe([[0, 0], [.72, 0], [.8, .14], [.62, .3], [0, .3]], 18), GOLD, 0, -.05, 3.44, PI / 2); add(g, star(.5, .16, 5, .5), SUN, 0, -.05, 3.8);
  add(g, star(.62, .2, 5, .5), SUN, 0, .95, 2.86, -.62);
}

export const voyage = {
  voyage_ship: ['', g => {
    basket(g); envelope(g, 5.4);
    const f = node(g, 0, 4.3, 0); add(f, cyl(.42, .3, .5, 12), GOLD, 0, .1); add(f, lathe([[0, 0], [.32, .2], [.36, .5], [.16, .95], [0, 1.4]], 12), SUN, 0, .3);
    for (const s of [-1, 1]) { const w = move(g, 'swing', 'z', .16 * s, .7, s * 2.05, 1.6, 0); const e = shape([[0, .1], [1.1, .95], [2.5, 1.15], [2.1, .55], [2.6, .25], [1.8, -.05], [1.9, -.45], [.9, -.5], [0, -.3]].map(([x, y]) => [x * s, y])); add(w, extrude(e, .2, .05), CREAM); add(w, extrude(shape([[0, 0], [1.0, .7], [1.9, .85], [1.0, .15], [0, -.15]].map(([x, y]) => [x * s, y])), .3, .04), TEAL); } // le ali della cesta
    const p = move(g, 'swing', 'y', .3, .5, 0, 16.9, 0); add(p, cyl(.08, .08, 1.6, 6), GOLD, 0, .4); add(p, extrude(shape([[0, .5], [1.9, .25], [1.3, -.0], [1.9, -.3], [0, -.35]]), .1, .02), PINK, .06, .75);
  }],
  voyage_dock: ['', g => {
    add(g, cyl(5.2, 5.6, .7, 32), NAVY, 0, .35); add(g, torus(5.2, .22, 48, 8), GOLD, 0, .72, 0, PI / 2); add(g, cyl(4.8, 4.8, .16, 32), SKY, 0, .74);
    add(g, torus(3.4, .1, 40, 5), CREAM, 0, .84, 0, PI / 2); around(8, (a, i) => { const h = node(g, 0, .86, 0, 0, a); add(h, extrude(shape([[-.42, 1.2], [.42, 1.2], [0, i % 2 ? 2.7 : 3.9]]), .1, 0), i % 2 ? CREAM : SUN, 0, 0, 0, PI / 2); }); add(g, cyl(1.15, 1.15, .14, 20), GOLD, 0, .86); // la rosa dei venti
    around(4, a => { const h = node(g, 0, 0, 0, 0, a); add(h, lathe([[0, 0], [.5, 0], [.42, .3], [.3, .5], [.34, 1.5], [.55, 1.7], [.2, 1.95], [0, 1.95]], 12), OAK, 0, .7, 4.6); add(h, ball(.36, 12), GOLD, 0, 2.85, 4.6); add(h, tube([[0, 2.2, 4.6], [1.9, 1.55, 3.9], [3.25, 2.2, 3.25]].map(([x, y, z]) => [x, y, z]), .09, 10, 5), ROPE); }, PI / 4);
    const s = node(g, -4.9, .6, -1.6, 0, .55); add(s, cyl(.2, .26, 6.2, 8), WOOD, 0, 3.1); add(s, ball(.36, 12), GOLD, 0, 6.4); // il cartello delle epoche
    [[5.3, PINK, 1, .12], [4.2, TEAL, -1, -.1], [3.1, SUN, 1, .06]].forEach(([y, c, d, r]) => { add(s, extrude(shape([[-1.2, -.42], [1.1, -.42], [1.7, 0], [1.1, .42], [-1.2, .42]].map(([x, z]) => [x * d, z])), .26, .05), c, .25 * d, y, .25, 0, 0, r); add(s, star(.24, .08, 5, .5), CREAM, -.3 * d, y, .46); });
    const c = node(g, 4.2, .7, -2.6, 0, -.4); add(c, box(1.7, 1.3, 1.5), WICKER, 0, .65); add(c, box(1.8, .2, 1.6), DARK, 0, 1.35); add(c, box(1.78, .16, 1.58), DARK, 0, .2); add(c, cyl(.18, .18, 1.6, 8), CREAM, -.3, 1.62, 0, 0, .3, PI / 2); add(c, cyl(.24, .24, .3, 8), PINK, -.3, 1.62, 0, 0, .3, PI / 2); // mappe arrotolate
  }],
  voyage_chest: ['', chest],
  voyage_lid: ['', lidOf],
  icon_voyage: ['', g => {
    // Balloon 1st: pallone viola con cesto intrecciato e corde.
    add(g, lathe([[0,-1],[.7,-.9],[.95,-.45],[1,0],[.8,.55],[.45,.9],[0,1]], 18), VIOLET, 0, .35, 0);
    add(g, torus(1.02, .08, 24, 6), GOLD, 0, .35, 0, PI / 2);
    add(g, cyl(.35, .45, .6, 12), WICKER, 0, -.85, 0);
    add(g, torus(.45, .07, 18, 6), DARK, 0, -.55, 0, PI / 2);
    for (const a of [0, PI/2, PI, 3*PI/2]) add(g, cyl(.03, .03, .9, 5), ROPE, cos(a)*.55, -.2, sin(a)*.55);
    add(g, star(.22, .08, 5, .5), SUN, 0, 1.45, 0);
  }],
};
