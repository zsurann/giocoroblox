// Il primo museo: una fiera di tela a strisce. Le parti "Era" prendono il colore dell'epoca della campata.
// Il tendone va dove, dopo la prima rinascita, sta l'architrave: lungo X, a cavallo della fila di pali.
import { PI, sin, cos, V, add, node, move, around, ball, box, cyl, cone, torus, lathe, shape, extrude, star, flat, octa, paint, GOLD, IVORY, SUN, RUBY } from './kit.mjs';
import * as THREE from 'three';

const ERA = 'Era:FFFFFF', RED = paint('F0364F'), CREAM = paint('FFF4DC'), ROPE = paint('C98F4A'), PEG = paint('7A4524'), BLUE = paint('2F7BFF'), TEAL = paint('17C3B2');
const quads = list => { const g = new THREE.BufferGeometry(), t = []; for (const [a, b, c, d] of list) t.push(...a, ...b, ...c, ...a, ...c, ...d); g.setAttribute('position', new THREE.Float32BufferAttribute(t, 3)); g.computeVertexNormals(); return g; };
const both = list => quads([...list, ...list.map(([a, b, c, d]) => [d, c, b, a].map(([x, y, z]) => [x, y - .07, z]))]); // la tela ha due facce

export const fair = {
  tent_pole: ['', g => {
    add(g, cyl(1.5, 1.75, .5, 14), PEG, 0, .25); add(g, torus(1.5, .16, 20, 6), GOLD, 0, .52, 0, PI / 2);
    for (let i = 0; i < 12; i++) add(g, cyl(.52, .52, 1.26, 12), i % 2 ? CREAM : RED, 0, 1.1 + i * 1.22, 0, i % 2 ? .0 : 0);
    for (const y of [4.6, 9.6]) add(g, torus(.56, .13, 16, 6), GOLD, 0, y, 0, PI / 2);
    add(g, lathe([[0, 0], [.95, 0], [1.05, .22], [.7, .45], [.5, .8], [0, .8]], 14), GOLD, 0, 15.5); add(g, ball(.78, 16), GOLD, 0, 16.95); add(g, star(.62, .16, 5, .5), SUN, 0, 17.0, .78); add(g, star(.62, .16, 5, .5), SUN, 0, 17.0, -.94);
    for (const s of [-1, 1]) { const h = node(g, 0, 0, 0, 0, s > 0 ? 0 : PI); const r = add(h, cyl(.07, .07, 9.4, 6), ROPE, 0, 4.3, 1.75, -.38); r.name = 'rope'; add(h, cone(.26, 1.1, 6), PEG, 0, .45, 3.5, .5); }
  }],
  tent_awning: ['', g => {
    const L = 14, N = 7, w = L / N, top = 3.4, low = .5, half = 4.6, by = [[], []], fringe = [[], []];
    for (let i = 0; i < N; i++) {
      const x = -L / 2 + i * w, X = x + w, c = i % 2;
      for (const s of [-1, 1]) { // ogni spicchio scende curvo: quattro falde
        for (let k = 0; k < 4; k++) { const p = u => [half * u * s, low + (top - low) * (1 - u) ** 1.35]; const [z, y] = p(k / 4), [Z, Y] = p((k + 1) / 4); const q = [[x, y, z], [x, Y, Z], [X, Y, Z], [X, y, z]]; by[c].push(s > 0 ? q : q.reverse()); }
      }
    }
    add(g, both(by[0]), ERA); add(g, both(by[1]), CREAM);
    for (const s of [-1, 1]) for (let i = 0; i < N; i++) { // la frangia a festoni, a colori scambiati
      const e = shape(null, h => { h.moveTo(-w / 2, .12); h.lineTo(w / 2, .12); h.lineTo(w / 2, -.35); h.absarc(0, -.35, w / 2, 0, -PI, true); h.lineTo(-w / 2, .12); });
      add(g, extrude(e, .14, 0, 8), i % 2 ? ERA : CREAM, -L / 2 + (i + .5) * w, low, half * s - .07); add(g, ball(.2, 10), GOLD, -L / 2 + (i + .5) * w, low - 1.42, half * s);
    }
    add(g, cyl(.2, .2, L, 8), GOLD, 0, top + .02, 0, 0, 0, PI / 2);
    for (const s of [-1, 1]) add(g, cyl(.13, .13, L, 6), GOLD, 0, low + .12, half * s, 0, 0, PI / 2);
    for (const x of [-4.6, 0, 4.6]) { const m = move(g, 'swing', 'x', .16, .22, x, low + 1.9, 0, x); add(m, cyl(.04, .04, 1.4, 5), ROPE, 0, -.5); add(m, ball(.62, 14), x ? SUN : RUBY, 0, -1.6, 0, 0, 0, 0, 1, 1.15, 1); add(m, torus(.4, .09, 14, 6), GOLD, 0, -.95, 0, PI / 2); add(m, torus(.34, .08, 14, 6), GOLD, 0, -2.25, 0, PI / 2); } // lanterne
  }],
  tent_top: ['', g => {
    const n = 12, by = [[], []];
    const at = (u, a) => { const r = 7.6 * u ** .72, y = 8.2 * (1 - u) ** 1.5; return [sin(a) * r, y, cos(a) * r]; };
    for (let i = 0; i < n; i++) for (let k = 0; k < 6; k++) { const a = i / n * PI * 2, A = (i + 1) / n * PI * 2, u = k / 6, U = (k + 1) / 6; by[i % 2].push([at(u, a), at(U, a), at(U, A), at(u, A)]); }
    add(g, both(by[0]), RED); add(g, both(by[1]), CREAM);
    around(n, (a, i) => { const h = node(g, sin(a) * 7.35, 0, cos(a) * 7.35, 0, a), w = 1.95; const e = shape(null, q => { q.moveTo(-w, .1); q.lineTo(w, .1); q.lineTo(w, -.6); q.absarc(0, -.6, w, 0, -PI, true); q.lineTo(-w, .1); }); add(h, extrude(e, .16, 0, 8), i % 2 ? RED : CREAM, 0, 0, 0, .06, 0, 0, 1, .72, 1); add(h, ball(.26, 10), GOLD, 0, -1.95, .1); }, PI / n);
    add(g, torus(7.45, .22, 36, 6), GOLD, 0, .1, 0, PI / 2); add(g, cyl(.6, .9, .7, 12), GOLD, 0, 8.3); add(g, cyl(.12, .12, 4, 8), GOLD, 0, 10.4); add(g, ball(.42, 12), GOLD, 0, 12.5);
    const f = move(g, 'swing', 'y', .28, .35, 0, 11.4, 0); add(f, extrude(shape([[0, .95], [2.2, .75], [3.5, 1.0], [2.7, .1], [3.5, -.75], [2.2, -.85], [0, -.75]]), .1, 0), BLUE, .1); add(f, star(.45, .1, 5, .5), SUN, 1.2, .05, .06); add(f, star(.45, .1, 5, .5), SUN, 1.2, .05, -.06);
  }],
  tent_flags: ['', g => { // un filo di bandierine lungo 14, appeso alle estremità
    const n = 9, y = x => (x / 7) ** 2 * 1.7 - 1.7; const cs = [RED, SUN, TEAL, CREAM, BLUE];
    add(g, new THREE.TubeGeometry(new THREE.CatmullRomCurve3(Array.from({ length: 9 }, (_, i) => V(-7 + i * 1.75, y(-7 + i * 1.75), 0))), 20, .06, 5), ROPE);
    for (let i = 0; i < n; i++) { const x = -6.2 + i * 1.55; add(g, extrude(shape([[-.62, 0], [.62, 0], [0, -1.5]]), .08, 0), cs[i % 5], x, y(x), 0, 0, 0, x * .06); }
  }],
};
