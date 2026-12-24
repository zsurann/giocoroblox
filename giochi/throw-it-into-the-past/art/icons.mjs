// Le icone 3D dei pulsanti: paffute, lucide, dentro un cubo di lato 2, girate appena di lato. Al massimo cinque tinte.
import * as THREE from 'three';
import * as K from './kit.mjs';
const { PI, TAU, sin, cos, add, node, around, ball, box, cyl, cone, torus, lathe, tube, horn, extrude, shape, star, ring, paint, GOLD, SUN, NIGHT, WOOD, LIGHT } = K;
const WHITE = paint('FFF8EA'), RED = paint('FF3B5C'), BLUE = paint('2F7BFF'), SKY = paint('4FD0FF'), GREEN = paint('38D45A'), LEAF = paint('1FA843'), PURPLE = paint('8A4DFF'), ORANGE = paint('FF8A1F'), YELLOW = paint('FFC928'), INK = NIGHT;

const slab = (w, h, d, r = .15, b = .05) => { const x = w / 2 - b, y = h / 2 - b; r = Math.min(r, x, y); return extrude(shape(null, s => { s.moveTo(-x + r, -y); s.lineTo(x - r, -y); s.absarc(x - r, -y + r, r, -PI / 2, 0, false); s.lineTo(x, y - r); s.absarc(x - r, y - r, r, 0, PI / 2, false); s.lineTo(-x + r, y); s.absarc(-x + r, y - r, r, PI / 2, PI, false); s.lineTo(-x, -y + r); s.absarc(-x + r, -y + r, r, PI, PI * 1.5, false); }), d - 2 * b, b, 4); };
// Una freccia che gira: arco spesso con la punta grande
const swirl = (R, w, from, arc, d) => { const o = R + w / 2, i = R - w / 2, e = from + arc, tip = (r, a) => [cos(a) * r, sin(a) * r]; return extrude(shape(null, s => { s.absarc(0, 0, o, from, e, false); s.lineTo(...tip(R + w * 1.15, e)); s.lineTo(...tip(R * 1.03, e + w * 1.45 / R)); s.lineTo(...tip(R - w * 1.15, e)); s.lineTo(...tip(i, e)); s.absarc(0, 0, i, e, from, true); }), d, .05, 14); };
const hourglass = (g, s, trim, sand) => { const n = node(g, 0, 0, 0, 0, 0, 0, s); for (const d of [1, -1]) { add(n, cyl(.62, .62, .2, 16), trim, 0, d * .8); for (const x of [.48, -.48]) if (d > 0) add(n, cyl(.07, .07, 1.5, 6), trim, x, 0, .1); add(n, lathe([[.07, 0], [.2, .16], [.42, .42], [.44, .7], [0, .7]], 14), sand, 0, 0, 0, d > 0 ? 0 : PI); } return n; };
const icon = (draw, rx = .16, ry = -.38, rz = 0) => ['', g => { // al centro, grande quanto il cubo
  const fit = node(g), n = node(fit, 0, 0, 0, rx, ry, rz); draw(n); const b = new THREE.Box3().setFromObject(n), z = b.getSize(new THREE.Vector3()); fit.scale.setScalar(2 / Math.max(z.x, z.y, z.z)); n.position.copy(b.getCenter(new THREE.Vector3())).negate();
}];

export const icons = {
  icon_book: icon(g => { // il libro del museo, con l'orologio in copertina
    add(g, slab(1.42, 1.78, .16, .14), PURPLE, .04, 0, .26); add(g, slab(1.42, 1.78, .16, .14), PURPLE, .04, 0, -.26); add(g, new THREE.CylinderGeometry(.34, .34, 1.78, 12, 1, false, PI, PI), PURPLE, -.62); add(g, slab(1.3, 1.6, .42, .05, .02), WHITE, .04); for (const y of [.62, -.62]) add(g, cyl(.365, .365, .12, 12), GOLD, -.6, y); for (const [x, y, r] of [[.63, .77, 0], [.63, -.77, -PI / 2]]) add(g, extrude(shape([[0, 0], [-.42, 0], [0, -.42]]), .06, .03), GOLD, x + .04, y, .36, 0, 0, r);
    add(g, ring(.46, .33, .1, .03, 10), GOLD, .08, 0, .4); add(g, cyl(.36, .36, .08, 20), WHITE, .08, 0, .37, PI / 2); add(g, box(.08, .28, .06), INK, .08, .1, .43); add(g, box(.22, .08, .06), INK, .16, 0, .43); add(g, extrude(shape([[-.12, .1], [.12, .1], [.12, -.42], [0, -.3], [-.12, -.42]]), .06, .02), RED, .4, -.82, 0);
  }),
  icon_trade: icon(g => { // due frecce che si scambiano
    const arrow = shape([[-.92, -.2], [.12, -.2], [.12, -.5], [.92, .02], [.12, .54], [.12, .24], [-.92, .24]]); for (const [c, d, y, z] of [[GREEN, 1, .44, .14], [ORANGE, -1, -.44, -.14]]) { const n = node(g, 0, y, z, 0, 0, d > 0 ? 0 : PI); add(n, extrude(arrow, .34, .07), c); }
  }, .1, -.34, .16),
  icon_codes: icon(g => { // biglietto con la stella
    const s = shape(null, q => { q.moveTo(-.92, .56); q.lineTo(-.92, .2); q.absarc(-.92, 0, .2, PI / 2, -PI / 2, true); q.lineTo(-.92, -.56); q.lineTo(.92, -.56); q.lineTo(.92, -.2); q.absarc(.92, 0, .2, -PI / 2, PI / 2, true); q.lineTo(.92, .56); }); add(g, extrude(s, .2, .05, 8), ORANGE); add(g, extrude(shape([[-.68, -.42], [.68, -.42], [.68, .42], [-.68, .42]]), .26, .03), YELLOW); for (const d of [1, -1]) add(g, star(.36, .1), WHITE, -.2, 0, d * .19); for (let i = 0; i < 4; i++) add(g, box(.07, .13, .34), RED, .28, .31 - i * .205); for (const [y, w] of [[.14, .22], [-.12, .22]]) add(g, box(w, .1, .34), RED, .5, y);
  }, .12, -.32, .24),
  icon_missions: icon(g => { // pergamena con il bersaglio centrato
    add(g, slab(1.4, 1.5, .12, .04, .02), WHITE); for (const y of [.78, -.78]) { add(g, cyl(.16, .16, 1.5, 14), WHITE, 0, y, .06, 0, 0, PI / 2); for (const x of [.8, -.8]) add(g, ball(.17, 10), GOLD, x, y, .06); }
    add(g, cyl(.54, .54, .1, 26), RED, 0, 0, .1, PI / 2); add(g, cyl(.38, .38, .1, 24), WHITE, 0, 0, .13, PI / 2); add(g, cyl(.22, .22, .1, 18), RED, 0, 0, .16, PI / 2); const a = node(g, .02, .02, .2, -.62, .62); add(a, cyl(.045, .045, .8, 7), WOOD, 0, 0, .4, PI / 2); for (const r of [0, PI / 2]) add(a, box(.3, .04, .26), SKY, 0, 0, .76, 0, 0, r + .78);
  }, .14, -.34),
  icon_top: icon(g => { // trofeo
    add(g, lathe([[0, -.92], [.62, -.92], [.62, -.74], [.5, -.68], [0, -.68]], 18), PURPLE); add(g, lathe([[0, -.7], [.42, -.7], [.4, -.56], [.14, -.46], [.11, -.22], [.3, -.1], [.58, .2], [.68, .84], [.74, .92], [.6, .92], [.52, .3], [0, .3]], 22), GOLD); for (const d of [1, -1]) add(g, torus(.32, .085, 14, 7, PI * 1.25), GOLD, d * .62, .42, 0, 0, 0, d > 0 ? -PI * .62 : PI * .37); add(g, star(.33, .12), WHITE, 0, .44, .6, .2); add(g, slab(.5, .14, .06, .04, .02), GOLD, 0, -.8, .6);
  }),
  icon_rebirth: icon(g => { hourglass(g, .66, GOLD, SUN); for (const a of [.35, .35 + PI]) add(g, swirl(.79, .2, a, PI * .66, .2), PURPLE); }, .1, -.3),
  icon_golden: icon(g => { // la stella d'oro con la scia del lancio
    const n = node(g, .2, .2, 0, 0, 0, -.18); add(n, star(.8, .34, 5, .52), GOLD); for (const d of [1, -1]) add(n, star(.46, .1, 5, .52), YELLOW, 0, 0, d * .25); [[-.5, .02, .74, .13], [-.42, -.42, .92, .16], [.02, -.52, .74, .13]].forEach(([x, y, l, r], i) => add(g, horn([[x - l * .66, y - l * .66, 0], [x - l * .3, y - l * .3, 0], [x, y, 0]], u => r * (.12 + u * .88), 6, 8), i === 1 ? ORANGE : RED)); add(g, K.octa(.14), LIGHT, .82, -.5, .1, 0, 0, 0, 1, 1.5, .6); add(g, K.octa(.12), LIGHT, -.6, .74, .1, 0, 0, 0, 1, 1.5, .6);
  }, .08, -.3),
  icon_reach: icon(g => { // cannocchiale
    const n = node(g, .02, .04, 0, 0, 0, .62); for (const [x, l, r] of [[-.62, .56, .22], [-.1, .62, .3], [.5, .7, .4]]) { add(n, cyl(r, r, l, 18), x < -.5 ? BLUE : x < 0 ? SKY : BLUE, x, 0, 0, 0, 0, -PI / 2); } for (const [x, r] of [[-.92, .26], [-.36, .32], [.18, .42], [.84, .47]]) add(n, cyl(r, r, .13, 18), GOLD, x, 0, 0, 0, 0, PI / 2); add(n, ball(.38, 14), LIGHT, .84, 0, 0, 0, 0, 0, .34, 1, 1); add(n, star(.17, .06), WHITE, .48, 0, .41);
  }, .12, .42),
  icon_luck: icon(g => { // quadrifoglio
    const p = shape(null, s => { s.moveTo(0, 0); s.bezierCurveTo(-.2, .22, -.62, .34, -.5, .72); s.bezierCurveTo(-.4, 1.0, -.08, .98, 0, .76); s.bezierCurveTo(.08, .98, .4, 1.0, .5, .72); s.bezierCurveTo(.62, .34, .2, .22, 0, 0); }), n = node(g, 0, .14, 0, 0, 0, .1, .82); around(4, a => { const h = node(n, 0, 0, 0, 0, 0, a + PI / 4); add(h, extrude(p, .24, .08, 4), GREEN, 0, .04, 0); add(h, horn([[0, .12, .2], [0, .45, .23], [0, .7, .2]], u => .055 * (1 - u * .7), 5, 5), LEAF); add(h, extrude(p, .12, 0, 4), LEAF, 0, .02, -.17, 0, 0, 0, 1.05, 1.03, 1); }); add(n, ball(.15, 10), YELLOW, 0, 0, .17); add(n, horn([[0, -.1, 0], [.1, -.7, 0], [.42, -1.22, 0]], u => .085 + u * .03, 8, 7), LEAF);
  }, .1, -.3),
  icon_cash: icon(g => { // monete con la clessidra incisa
    const coin = (n, r = .56) => { add(n, cyl(r, r, .2, 22), GOLD); add(n, cyl(r * .8, r * .8, .24, 20), YELLOW); }; for (const [x, z, k] of [[-.4, -.12, 4], [.46, -.22, 2]]) for (let i = 0; i < k; i++) coin(node(g, x + (i % 2 ? .04 : -.03), -.84 + i * .23, z, 0, i));
    const n = node(g, .3, -.24, .42, PI / 2 - .12, 0, 0); coin(n, .68); for (const d of [1, -1]) { add(n, extrude(shape([[0, 0], [.27, .32], [-.27, .32]]), .1, .02), ORANGE, 0, .13, 0, -PI / 2, 0, d > 0 ? 0 : PI); add(n, box(.66, .1, .1), ORANGE, 0, .13, d * .36); }
  }, .22, -.3),
  icon_auto: icon(g => { for (const [a, c] of [[.3, SKY], [.3 + PI, BLUE]]) add(g, swirl(.72, .3, a, PI * .66, .34), c); add(g, extrude(shape([[-.2, -.3], [.34, 0], [-.2, .3]]), .3, .06), YELLOW); }, .12, -.36),
  icon_gift: icon(g => { // pacco con il fiocco
    add(g, slab(1.36, 1.0, 1.36, .1), RED, 0, -.42); add(g, slab(1.56, .36, 1.56, .1), RED, 0, .2); for (const [w, h, y] of [[1.4, 1.02, -.42], [1.6, .4, .2]]) { add(g, box(.32, h, w), YELLOW, 0, y); add(g, box(w, h, .32), YELLOW, 0, y); } for (const d of [1, -1]) { add(g, torus(.25, .115, 14, 7), YELLOW, d * .29, .56, 0, 0, d * .3, d * .5, 1.15, .85, 1); add(g, horn([[0, .42, .1], [d * .3, .46, .3], [d * .5, .42, .52]], u => .1 + u * .03, 4, 6), YELLOW); } add(g, ball(.17, 10), ORANGE, 0, .52, .03);
  }, .3, -.5),
  icon_friends: icon(g => { // due facce che sorridono
    for (const [x, y, z, r, c, hair] of [[-.4, .02, -.2, .56, YELLOW, BLUE], [.36, -.14, .24, .62, YELLOW, RED]]) { const n = node(g, x, y, z); add(n, ball(r, 16), c); add(n, lathe([[r * 1.05, r * .28], [r * 1.02, r * .5], [r * .72, r * .92], [0, r * 1.12]], 13), hair); add(n, cyl(r * .72, r * .8, .09, 16), hair, 0, r * .3, r * .52, .12); for (const d of [1, -1]) add(n, ball(r * .13, 8), INK, d * r * .34, r * .06, r * .92, 0, 0, 0, 1, 1.5, .6); add(n, tube([[-r * .38, -r * .22, r * .9], [0, -r * .46, r * .94], [r * .38, -r * .22, r * .9]], r * .075, 8, 5), INK); add(n, ball(r * .14, 8), WHITE, 0, r * 1.14, 0); }
  }, .1, -.16),
  icon_museum: icon(g => { // tempietto con l'orologio nel timpano
    for (const [w, y] of [[1.92, -.84], [1.7, -.68]]) add(g, slab(w, .18, 1.1 - (1.92 - w), .04, .02), WHITE, 0, y); for (let i = 0; i < 4; i++) { const x = -.63 + i * .42; add(g, cyl(.12, .14, .84, 10), WHITE, x, -.18, .3); for (const y of [-.55, .2]) add(g, cyl(.18, .18, .1, 10), GOLD, x, y, .3); } add(g, box(1.4, .84, .5), PURPLE, 0, -.18, -.15); add(g, slab(1.76, .2, 1.0, .04, .02), GOLD, 0, .34); add(g, extrude(shape([[-.92, 0], [.92, 0], [0, .52]]), .84, .04), WHITE, 0, .46); add(g, cyl(.19, .19, .1, 18), GOLD, 0, .65, .47, PI / 2); add(g, box(.05, .15, .06), INK, 0, .7, .53); add(g, box(.12, .05, .06), INK, .04, .65, .53);
  }),
};
