// La Sacca del Tempo nelle sue cinque vesti: tela, cuoio, oro, cristallo, cosmo. La bocca è sempre socchiusa e ne esce luce.
import * as K from './kit.mjs';
const { PI, sin, cos, add, node, move, around, ball, box, cyl, torus, octa, lathe, tube, horn, cut, star, moon, crystal, extrude, shape, paint, gem, GOLD, SILVER, BRASS, IVORY, SUN, CYAN, PINK, VIOLET, LIGHT, RUBY } = K;
const half = PI / 2;

// Una stoffa vera: la pancia ha le pieghe che salgono verso il laccio, la bocca si apre a balze.
function cloth(profile, folds, deep, n = 56) {
  const g = lathe(profile, n), a = g.attributes.position, top = profile[0][1], low = profile.at(-1)[1];
  for (let i = 0; i < a.count; i++) {
    const x = a.getX(i), y = a.getY(i), z = a.getZ(i), r = Math.hypot(x, z); if (r < 1e-4) continue;
    const u = (y - low) / (top - low), k = 1 + deep * cos(Math.atan2(z, x) * folds + u * .7) * Math.max(0, u - .12) ** 1.3; a.setXYZ(i, x * k, y, z * k);
  }
  g.computeVertexNormals(); return g;
}
const BELLY = [[.62, 3.62], [.86, 3.5], [.9, 3.36], [.66, 3.1], [.52, 2.92], [.56, 2.74], [.92, 2.44], [1.3, 1.98], [1.5, 1.42], [1.48, .86], [1.22, .36], [.8, .08], [0, 0]];
function sack(g, skin, inside, spark, folds = 10, deep = .11) {
  add(g, cloth(BELLY, folds, deep), skin);
  add(g, lathe([[0, 3.36], [.6, 3.4], [.7, 3.5], [.62, 3.61]], 28), inside);                    // la fodera
  const h = move(g, 'bob', 'y', .09, .5, 0, 3.5, 0);
  add(h, ball(.4, 14), spark, 0, .02, 0, 0, 0, 0, 1, .55, 1);                                     // la luce del tempo
  const s = move(g, 'spin', 'y', .16, 0, 0, 3.7, 0);
  around(6, (a, i) => add(s, octa(.075 + i % 2 * .035), spark, cos(a) * (.34 + i % 3 * .12), .12 + i % 3 * .2, sin(a) * (.34 + i % 3 * .12), 0, a, 0, 1, 1.5, 1));
}
function rope(g, color, tip, r = .085, y = 2.92) { // doppio giro di laccio e due capi annodati davanti
  for (const d of [-.075, .085]) add(g, torus(.6, r, 30, 8), color, 0, y + d, 0, half, 0, 0);
  add(g, ball(.17, 12), color, 0, y, .62, 0, 0, 0, 1.15, .9, .8);
  for (const d of [-1, 1]) {
    add(g, tube([[0, y, .64], [d * .3, y + .26, .82], [d * .5, y + .02, .92], [d * .14, y - .06, .76]], r * .72, 16, 7), color);
    add(g, tube([[0, y, .66], [d * .16, y - .34, 1.0], [d * .3, y - .74, 1.36]], r * .72, 12, 7), color);
    add(g, ball(.115, 10), tip, d * .31, y - .8, 1.4);
    add(g, lathe([[.05, 0], [.1, -.1], [.12, -.3], [0, -.3]], 8), tip, d * .31, y - .84, 1.4);
  }
}
const face = (g, y, z, tilt = -.1) => node(g, 0, y, z, tilt); // dove sta lo stemma
function clock(g, rim, dial, hands, r = .56) { // lo stemma: un orologio con le lancette
  add(g, cyl(r, r, .12, 28), rim, 0, 0, 0, half); add(g, torus(r, .075, 28, 7), rim, 0, 0, .05);
  add(g, cyl(r * .84, r * .84, .14, 28), dial, 0, 0, .03, half);
  around(12, (a, i) => add(g, box(i % 3 ? .035 : .06, i % 3 ? .07 : .13, .04), hands, sin(a) * r * .68, cos(a) * r * .68, .11, 0, 0, -a));
  add(g, box(.06, r * .62, .05), hands, r * .13, r * .2, .13, 0, 0, -.55); add(g, box(.05, r * .46, .05), hands, -r * .16, r * .1, .13, 0, 0, .95);
  add(g, ball(.075, 10), hands, 0, 0, .14);
}
const seam = (g, color, y, r, n, w = .1) => around(n, a => add(g, box(w, .035, .035), color, sin(a) * r, y, cos(a) * r, 0, a, 0));

export const bags = {
  bag_1: ['Canvas Sack', g => {
    const canvas = paint('D9A866'), dark = paint('8A5A2B'), patch = paint('E2574C'), thread = IVORY;
    sack(g, canvas, dark, SUN); rope(g, paint('7A4A22'), paint('C98A45'));
    const f = face(g, 1.35, 1.44, -.02); clock(f, dark, IVORY, paint('5A3416'));
    const p = node(g, -1.12, 1.16, 1.02, 0, -.83, .16); add(p, box(.62, .56, .14), patch);
    for (const d of [-1, 1]) for (const e of [-1, 0, 1]) { add(p, box(.045, .16, .13), thread, e * .2, d * .27, 0); add(p, box(.16, .045, .13), thread, d * .3, e * .18, 0); }
    seam(g, dark, .34, 1.23, 26);
  }],
  bag_2: ['Leather Satchel', g => {
    const hide = paint('9C4A24'), deep = paint('5E2814'), trim = paint('D98B4A');
    sack(g, hide, deep, SUN, 8, .13); rope(g, trim, BRASS);
    add(g, torus(1.47, .13, 40, 8), deep, 0, 1.14, 0, half); add(g, torus(1.49, .05, 40, 6), BRASS, 0, 1.27, 0, half); add(g, torus(1.49, .05, 40, 6), BRASS, 0, 1.01, 0, half);
    around(14, a => cos(a) < .85 && add(g, ball(.085, 9), BRASS, sin(a) * 1.6, 1.14, cos(a) * 1.6), PI / 14);
    const f = face(g, 1.4, 1.52, -.03); add(f, cyl(.74, .74, .1, 28), deep, 0, 0, -.05, half); clock(f, BRASS, IVORY, deep, .6);
    for (const d of [-1, 1]) { const q = node(g, d * 1.36, 1.0, .35, 0, d * 1.2, 0); add(q, box(.66, .8, .32), deep); add(q, extrude(shape([[-.36, .42], [.36, .42], [.36, .02], [0, -.2], [-.36, .02]]), .12, .03), trim, 0, 0, .2); add(q, ball(.1, 10), BRASS, 0, -.04, .33); }
  }],
  bag_3: ['Golden Pouch', g => {
    const silk = paint('B3204D'), deep = paint('6E1030');
    sack(g, silk, deep, SUN, 12, .1); rope(g, GOLD, RUBY, .1);
    add(g, lathe([[1.52, 1.0], [1.36, .52], [1.06, .16], [.7, -.08], [0, -.12]], 40), GOLD);         // la coppa che la regge
    around(10, a => { const h = node(g, 0, 0, 0, 0, a); add(h, horn([[0, .3, 1.24], [0, .85, 1.52], [0, 1.3, 1.6], [0, 1.52, 1.5]], u => .11 * (1 - u * .7), 8, 7), GOLD); add(h, cut(.13, 8), RUBY, 0, .82, 1.6, half); });
    add(g, torus(.92, .075, 40, 8), GOLD, 0, 3.42, 0, half); around(12, a => add(g, ball(.085, 9), GOLD, sin(a) * .97, 3.5, cos(a) * .97));
    const f = face(g, 1.72, 1.5, -.16); add(f, star(.92, .1, 12, .74), GOLD, 0, 0, -.05); clock(f, GOLD, IVORY, deep, .58);
    around(4, a => add(f, cut(.12, 8), RUBY, sin(a) * .74, cos(a) * .74, .06, half), PI / 4);
  }],
  bag_4: ['Crystal Pouch', g => {
    const silk = gem('3FA9FF'), deep = paint('173B8C'), pale = gem('B9F0FF');
    sack(g, silk, deep, CYAN, 9, .13); rope(g, SILVER, pale, .095);
    add(g, torus(.93, .07, 40, 8), SILVER, 0, 3.42, 0, half);
    around(9, (a, i) => { const h = node(g, 0, .1, 0, 0, a); add(h, crystal(.24 + i % 3 * .05, 1.05 + i % 3 * .42, 6), i % 2 ? pale : silk, 0, -.12, 1.16, .52); add(h, crystal(.14, .56, 6), pale, .3, -.12, 1.22, .74, 0, -.3); });
    add(g, lathe([[1.22, .28], [1.24, .06], [1.02, -.12], [0, -.12]], 9), SILVER);
    const f = face(g, 1.74, 1.5, -.18); add(f, star(.94, .1, 6, .62), SILVER, 0, 0, -.05); clock(f, SILVER, deep, CYAN, .56);
    const m = move(g, 'spin', 'y', .1, 0, 0, 2.05, 0); around(5, (a, i) => add(m, octa(.17), i % 2 ? pale : CYAN, sin(a) * 1.95, sin(a * 2) * .3, cos(a) * 1.95, 0, a, 0, 1, 1.7, 1));
  }],
  bag_5: ['Cosmic Pouch', g => {
    const night = paint('2B1766'), deep = paint('110A33'), mist = gem('8C4DFF');
    sack(g, night, deep, PINK, 11, .12); rope(g, GOLD, PINK, .1);
    const rnd = K.seeded(11);
    for (let i = 0; i < 34; i++) { const a = i * 2.4, y = .5 + rnd() * 1.7, r = y < 1.42 ? 1.24 + (y - .5) * .3 : 1.52 - (y - 1.42) ** 2 * .42; add(g, octa(.035 + rnd() * .05), i % 3 ? LIGHT : PINK, sin(a) * r * 1.03, y, cos(a) * r * 1.03); }
    add(g, torus(.93, .08, 40, 8), GOLD, 0, 3.42, 0, half);
    const f = face(g, 1.42, 1.54, -.05); add(f, moon(.86, .14), GOLD, -.02, 0, .02, 0, 0, .5); clock(node(f, .12, .02, .06), GOLD, deep, PINK, .44);
    const o = node(g, 0, 1.35, 0, .3, 0, .2), m = move(o, 'spin', 'y', .07, 0); add(m, torus(2.12, .055, 56, 7), GOLD, 0, 0, 0, half); add(m, torus(2.3, .03, 56, 6), VIOLET, 0, 0, 0, half);
    add(m, ball(.27, 16), mist, 2.12, 0, 0); add(m, torus(.42, .04, 24, 6), GOLD, 2.12, 0, 0, half + .4); add(m, ball(.19, 14), CYAN, -2.12, 0, 0); add(m, ball(.14, 12), SUN, 0, 0, 2.12);
    add(g, lathe([[1.24, .3], [1.3, .1], [1.04, -.1], [0, -.1]], 40), GOLD);
  }],
};

// La sacca dei VIP: velluto viola, un collare d'ermellino e una corona intera attorno alla bocca.
export const regal = {
  bag_6: ['Royal Pouch', g => {
    const velvet = paint('6A1FC9'), deep = paint('35107A'), fur = paint('FFF6E3'), dot = paint('241042'), rose = gem('FF4D8D');
    sack(g, velvet, deep, SUN, 12, .12); rope(g, GOLD, rose, .1);
    around(14, a => { add(g, ball(.2, 12), fur, sin(a) * .74, 3.16, cos(a) * .74); add(g, ball(.045, 8), dot, sin(a) * .93, 3.18, cos(a) * .93); }); // l'ermellino
    add(g, torus(.98, .12, 44, 9), GOLD, 0, 3.42, 0, half); add(g, torus(.98, .05, 44, 7), rose, 0, 3.56, 0, half);
    around(8, (a, i) => {
      const h = node(g, sin(a) * .98, 3.44, cos(a) * .98, 0, a), tall = i % 2 ? .58 : .92;
      add(h, extrude(shape([[-.3, 0], [.3, 0], [.12, tall * .55], [0, tall], [-.12, tall * .55]]), .1, .03), GOLD, 0, 0, -.05, .16);
      add(h, ball(i % 2 ? .085 : .12, 12), i % 2 ? CYAN : rose, 0, tall + .05, tall * .16); add(h, cut(.1, 8), i % 2 ? rose : CYAN, 0, .22, .1, half);
    });
    add(g, lathe([[1.5, .98], [1.36, .5], [1.06, .14], [.7, -.1], [0, -.14]], 44), GOLD); add(g, torus(1.5, .07, 48, 8), fur, 0, 1.0, 0, half);
    around(12, a => add(g, cut(.12, 8), rose, sin(a) * 1.4, .62, cos(a) * 1.4, half - .35, 0, 0), PI / 12);
    const f = face(g, 1.76, 1.5, -.17); add(f, star(1.0, .1, 16, .8), GOLD, 0, 0, -.05); clock(f, GOLD, IVORY, deep, .6);
    around(4, a => add(f, cut(.12, 8), rose, sin(a) * .8, cos(a) * .8, .07, half), PI / 4);
    const m = move(g, 'spin', 'y', .09, 0, 0, 2.3, 0); around(6, (a, i) => add(m, i % 2 ? octa(.15) : star(.2, .06, 5, .5), i % 2 ? rose : SUN, sin(a) * 2.05, sin(a * 2) * .35, cos(a) * 2.05, 0, a, 0));
  }],
};
