// La Tredicesima Ora: la lancetta gigante che spazza i recinti. È distesa: il perno in (0, 0, 0), la punta verso -Z, lunga 24.
import { PI, add, node, around, ball, box, cyl, torus, shape, extrude, star, cut, octa, paint, GOLD, SUN, AMBER, RUBY, SAPPHIRE } from './kit.mjs';
const NIGHT = paint('2A1A66'), CREAM = paint('FFF0C9'), TEAL = paint('17C9BC');

const blade = (L, w, k) => shape(null, s => { // gambo che si allarga, un cuore traforato, poi la punta
  s.moveTo(-.34 * k, 0); s.lineTo(-.24 * k, L * .46); s.bezierCurveTo(-w * 1.15, L * .47, -w * 1.35, L * .62, -w * .7, L * .69); s.bezierCurveTo(-w * .3, L * .73, -.3 * k, L * .74, -.34 * k, L * .8);
  s.lineTo(-.85 * k, L * .82); s.lineTo(0, L); s.lineTo(.85 * k, L * .82); s.lineTo(.34 * k, L * .8);
  s.bezierCurveTo(.3 * k, L * .74, w * .3, L * .73, w * .7, L * .69); s.bezierCurveTo(w * 1.35, L * .62, w * 1.15, L * .47, .24 * k, L * .46); s.lineTo(.34 * k, 0); s.lineTo(-.34 * k, 0);
});

export const thirteen = {
  time_hand: ['', g => {
    const h = node(g, 0, 0, 0, -PI / 2); // disegnata in piedi, poi distesa con la punta verso -Z
    add(h, extrude(blade(24, 1.9, 1), .5, .12, 14), GOLD); add(h, extrude(blade(22.4, 1.35, .5), .74, .05, 14), NIGHT, 0, .7);
    add(h, extrude(blade(20.2, .8, .22), .9, .04, 12), TEAL, 0, 1.6);
    for (const side of [0, PI]) { // il quadrante nel cuore, con la gemma: anche sotto, da dove la si guarda
    const eye = node(h, 0, 13.9, 0, 0, side); add(eye, torus(1.15, .2, 36, 10), GOLD, 0, 0, .3); add(eye, cyl(1.08, 1.08, .4, 36), CREAM, 0, 0, .2, PI / 2); add(eye, cut(.72, 10), RUBY, 0, 0, .62, PI / 2);
    around(12, (a, i) => { const t = node(eye, 0, 0, .44, 0, 0, a); add(t, box(i % 3 ? .06 : .11, i % 3 ? .14 : .24, .08), NIGHT, 0, .92); });
    const hub = node(h, 0, 0, 0, 0, side); add(hub, cyl(1.7, 1.7, .8, 40), GOLD, 0, 0, 0, PI / 2); add(hub, torus(1.62, .2, 40, 10), SUN, 0, 0, .4); add(hub, cyl(1.25, 1.25, .95, 40), NIGHT, 0, 0, 0, PI / 2); add(hub, star(.95, .42, 6, .4), SUN, 0, 0, .5); add(hub, ball(.36, 16), AMBER, 0, 0, .72);
    }
    for (const [y, s] of [[3.2, .26], [5.6, .3], [8.2, .34]]) { add(h, octa(s, 0), AMBER, 0, y, .5); add(h, torus(s + .1, .06, 24, 6), GOLD, 0, y, .42); }
    for (const x of [-1, 1]) for (const y of [11.6, 16.0]) { add(h, ball(.2, 12), SAPPHIRE, x * 1.75, y, .36); add(h, torus(.27, .06, 20, 6), GOLD, x * 1.75, y, .3); }
    add(h, octa(.36, 0), AMBER, 0, 21.2, .4); // la punta accesa
  }],
};
