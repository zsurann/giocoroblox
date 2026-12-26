// Il Guardiano del Tempo: il volto che esce dal Portale, i suoi occhi, il sopracciglio, la mandibola e le due mani che stringono l'anello.
import { PI, TAU, sin, cos, add, node, around, ball, box, cyl, cone, torus, lathe, shape, extrude, star, cut, tube, paint, GOLD, IVORY, SUN, AMBER, RUBY, SAPPHIRE, NIGHT } from './kit.mjs';
import { egg, limb, join, carve, twin, sculpt } from './beasts.mjs';

const STONE = paint('6A46E8'), PALE = paint('9A7BFF'), DEEP = paint('3A2596'), TEAL = paint('17C9BC'), DARK = paint('160F3C'), CREAM = paint('FFEFC8'), SAND = paint('FFC65A');

const hand = (long, wide) => shape(null, s => { // una lancetta d'orologio: gambo, cuore e punta
  s.moveTo(-.28, 0); s.lineTo(-.24, long * .42); s.bezierCurveTo(-wide * 1.5, long * .46, -wide * 1.2, long * .72, -.22, long * .74); s.lineTo(0, long); s.lineTo(.22, long * .74); s.bezierCurveTo(wide * 1.2, long * .72, wide * 1.5, long * .46, .24, long * .42); s.lineTo(.28, 0); s.lineTo(-.28, 0);
});

function face(g) {
  const skull = join(.9, egg(0, 1.2, -.4, 4.7, 4.3, 3.3), egg(0, -1.4, .1, 3.7, 2.9, 2.9), twin(egg(3.0, -1.2, 1.3, 1.5, 1.3, 1.3)), egg(0, 3.3, .6, 3.2, 1.9, 2.4));
  add(g, sculpt(carve(.35, skull, twin(egg(1.85, .55, 3.0, 1.45, 1.2, 1.35, 0, 0, -.18)), egg(0, -3.4, 2.4, 2.5, 1.25, 1.9)), .2), STONE);
  add(g, sculpt(twin(egg(1.85, .55, 1.95, 1.5, 1.25, .75)), .2), DARK); add(g, sculpt(egg(0, -3.3, 1.2, 2.5, 1.2, .8), .22), DARK); // orbite e gola
  add(g, sculpt(limb([[0, 1.4, 2.7, .3], [0, .3, 3.25, .5], [0, -.75, 3.75, .9]]), .16), PALE); add(g, sculpt(twin(egg(.78, -.95, 3.3, .55, .45, .55)), .14), PALE);
  for (const s of [-1, 1]) {
    add(g, sculpt(egg(s * 3.05, -1.25, 1.75, 1.1, .85, .95), .16), PALE); // zigomi
    for (let i = 0; i < 3; i++) add(g, ball(.2, 10), GOLD, s * (2.5 + i * .55), -2.3 + i * .22, 2.35 - i * .42);
    const h = node(g, s * 2.9, 3.6, .2, -.16, 0, -s * .5); add(h, lathe([[0, 0], [.95, 0], [1.05, .3], [.8, .7], [.6, .9], [0, .9]], 16), GOLD, 0, -.35); // le corna sono due lancette
    add(h, extrude(s < 0 ? hand(5.2, 1.0) : hand(7.0, .8), .55, .1, 10), GOLD, 0, .2); add(h, extrude(s < 0 ? hand(4.1, .62) : hand(5.7, .5), .75, .04, 10), TEAL, 0, .75); add(h, cut(.42, 8), RUBY, 0, (s < 0 ? 5.2 : 7.0) * .6 + .2, .48, PI / 2);
    const e = node(g, s * 4.55, .2, -.2, 0, s * PI / 2); add(e, torus(1.05, .28, 28, 8), GOLD); add(e, cyl(1.0, 1.0, .3, 24), DEEP, 0, 0, 0, PI / 2); add(e, star(.62, .2, 5, .5), SUN, 0, 0, .2); // orecchie: due borchie
  }
  const c = node(g, 0, 3.55, 2.85, -.42); add(c, cyl(1.5, 1.5, .5, 32), GOLD, 0, 0, 0, PI / 2); add(c, cyl(1.22, 1.22, .56, 32), CREAM, 0, 0, .04, PI / 2); add(c, torus(1.45, .16, 32, 8), GOLD, 0, 0, .28); // l'orologio in fronte
  around(12, (a, i) => { const t = node(c, 0, 0, .34, 0, 0, a); add(t, box(i % 3 ? .1 : .18, i % 3 ? .2 : .34, .08), DARK, 0, 1.0); }); add(c, box(.16, .8, .1), RUBY, 0, .36, .4); add(c, box(.16, .58, .1), RUBY, .24, .1, .4, 0, 0, -1.3); add(c, ball(.2, 10), GOLD, 0, 0, .42);
  add(g, sculpt(limb([[-3.6, 4.1, 1.3, .3], [-1.9, 4.95, 2.0, .36], [0, 5.3, 2.2, .42], [1.9, 4.95, 2.0, .36], [3.6, 4.1, 1.3, .3]]), .16), GOLD); // il diadema
  for (const x of [-2.4, -1.25, 1.25, 2.4]) add(g, cut(.34, 8), x < 0 ? SAPPHIRE : RUBY, x, 5.0 - (Math.abs(x) - 1.2) * .28, 2.35 - Math.abs(x) * .16, PI / 2.4);
  for (let i = -2; i < 3; i++) add(g, box(.72, .8, .5), CREAM, i * .8, -2.65 + Math.abs(i) * .07, 2.75 - Math.abs(i) * .22, .1, 0, 0); // i denti di sopra
}
function eyes(g) { for (const s of [-1, 1]) { const e = node(g, s * 1.85, .5, 2.75, 0, s * .1); add(e, ball(1.26, 24), AMBER, 0, 0, 0, 0, 0, 0, 1, .96, .55); add(e, torus(1.0, .09, 30, 6), SUN, 0, 0, .4); add(e, extrude(shape([[-.5, .7], [.5, .7], [.09, 0], [.5, -.7], [-.5, -.7], [-.09, 0]]), .2, .04), DARK, 0, 0, .64); add(e, ball(.17, 10), CREAM, -.42, .5, .72); } } // la pupilla è una clessidra
function brow(g) { add(g, sculpt(twin(join(.25, limb([[.55, 1.25, 3.55, .4], [1.7, 1.75, 3.35, .52], [3.0, 2.45, 2.5, .46], [3.75, 3.1, 1.6, .22]]), egg(.35, 1.15, 3.45, .42, .4, .42))), .15), GOLD); }
function jaw(g) { // il perno è dietro, all'altezza delle guance
  add(g, sculpt(join(.7, egg(0, -2.0, 1.9, 2.75, 1.05, 1.9), twin(egg(2.6, -1.0, .6, .8, 1.2, 1.1)), egg(0, -2.5, 2.7, 1.5, .85, .95)), .19), STONE);
  for (let i = -2; i < 3; i++) add(g, box(.66, .72, .46), CREAM, i * .78, -.98 + Math.abs(i) * .06, 3.1 - Math.abs(i) * .24);
  for (let i = -3; i < 4; i++) { const a = Math.abs(i), L = 2.9 - a * .42; add(g, sculpt(limb([[i * .72, -2.3 + a * .1, 2.9 - a * .3, .46], [i * .82 + sin(i) * .15, -2.8 - L * .45, 3.1 - a * .3, .42], [i * .7, -2.9 - L, 2.8 - a * .28, .1]]), .16), i % 2 ? SAND : GOLD); } // la barba di sabbia
}
const grip = s => g => { // s = 1 stringe l'anello a destra: le dita escono dal vortice e si piegano oltre il bordo
  const m = q => q.map(([x, ...r]) => [x * s, ...r]);
  add(g, sculpt(join(.5, limb(m([[-3.0, -.1, -2.2, 1.15], [-2.3, 0, -.4, 1.35], [-1.5, 0, 1.0, 1.35]])), limb(m([[-1.4, 1.5, 1.1, .95], [-1.4, -1.5, 1.1, .95]]))), .19), STONE);
  [2.35, .82, -.75, -2.25].forEach((y, i) => { const k = i === 3 ? .88 : 1; add(g, sculpt(limb(m([[-1.5, y * .92, 1.6, .72 * k], [-.2, y, 2.35, .74 * k], [1.15, y * 1.04, 1.95, .68 * k], [1.75, y * 1.06, .75, .6 * k], [1.65, y * 1.06, -.1, .5 * k]])), .16), PALE); const r = node(g, .15 * s, y * 1.01, 2.28, 0, s * (PI / 2 + .16)); add(r, torus(.8 * k, .16, 22, 7), GOLD); if (i % 2 === 0) add(r, cut(.3, 8), i ? SAPPHIRE : RUBY, -.86 * k * s, 0, 0, 0, 0, s * PI / 2); add(g, sculpt(egg(1.98 * s, y * 1.07, .55, .32, .44, .5), .12), GOLD); });
  add(g, sculpt(limb(m([[-2.2, 1.6, .8, .8], [-1.9, 2.9, 1.7, .74], [-1.0, 3.7, 2.1, .56]])), .16), PALE);
  const b = node(g, -2.75 * s, -.1, -1.5, .1, s * -.3); add(b, torus(1.42, .3, 28, 8), GOLD); around(6, a => add(b, ball(.22, 10), TEAL, cos(a) * 1.5, sin(a) * 1.5, .26));
};

export const guardian = {
  guardian_face: ['', face], guardian_eyes: ['', eyes], guardian_brow: ['', brow],
  guardian_jaw: ['', g => jaw(node(g, 0, 0, 0))], guardian_left: ['', grip(-1)], guardian_right: ['', grip(1)],
};
