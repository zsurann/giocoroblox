// Officine e premi del museo. Tutte le quote sono in stud.
import * as K from './kit.mjs';
import * as THREE from 'three';
const {
  PI,
  TAU,
  sin,
  cos,
  add,
  node,
  move,
  around,
  box,
  cyl,
  cone,
  torus,
  ball,
  octa,
  rock,
  cut,
  flat,
  lathe,
  tube,
  horn,
  crystal,
  shape,
  extrude,
  paint,
  gem,
  GOLD,
  IVORY,
  NIGHT,
  BLUE,
  ICE,
  SUN,
  CYAN,
  PINK,
  LIGHT,
  RUBY,
  SILVER,
  PANE,
  LAVA,
  VIOLET,
} = K;
const H = PI / 2,
  D = [-1, 1],
  ERA = 'Era:FFFFFF',
  red = paint('FF2557'),
  aqua = paint('00D8C7'),
  purple = paint('802AFF');
const plate = (points, t = 0.1, b = 0) => extrude(shape(points), t, b);
const star = (r, t = 0.08, n = 5, k = 0.49) => extrude(K.starShape(n, r, r * k), t, 0);
const rim = (g, r, y, w, c = GOLD, n = 32, k = 5) => add(g, torus(r, w, n, k), c, 0, y, 0, H);
const band = (g, r, R, y, Y, c, n = 32, a = 0) =>
  add(
    g,
    lathe(
      [
        [r, y],
        [R, y],
        [R, Y],
        [r, Y],
        [r, y],
      ],
      n,
      a,
      TAU - 2 * a,
    ),
    c,
  );
const round = (g, n, r, fn, start = 0) => around(n, (a, i) => fn(node(g, r * sin(a), 0, r * cos(a), 0, a), i, a), start);
const disc = (g, r, z, t, c, n = 24) => add(g, cyl(r, r, t, n), c, 0, 0, z, H);
const dot = (g, x, y, z, r, c) => add(g, rock(r, 0), c, x, y, z);
const jewel = (g, x, y, z, r, c, k = 1.45) => add(g, octa(r), c, x, y, z, 0, 0, 0, 1, k, 0.7);
const glint = (g, x, y, z, r, c) => add(g, star(r, 0.055, 4, 0.31), c, x, y, z);
const line = (g, p, w, c, n = 7, k = 5) => add(g, tube(p, w, n, k), c);
function dial(g, r, face, ink, edge = GOLD, hands = true) {
  const h = node(g, 0, 0, 0, 0, 0, 0, r);
  disc(h, 1, 0, 0.26, edge);
  disc(h, 0.88, 0.13, 0.11, face);
  add(h, torus(0.91, 0.065, 24, 5), edge, 0, 0, 0.155);
  around(12, (a, i) => {
    const m = node(h, 0, 0, 0, 0, 0, a);
    if (i % 3) add(m, box(0.063, 0.135, 0.07), ink, 0, 0.7, 0.21);
    else jewel(m, 0, 0.675, 0.22, 0.093, ink);
  });
  if (hands) pointers(h, ink, edge);
}
function pointers(h, c, t) {
  for (const [a, l, z] of [
    [0.94, 0.48, 0.27],
    [-0.57, 0.64, 0.31],
  ])
    add(
      h,
      plate(
        [
          [-0.048, -0.08],
          [0.048, -0.08],
          [0.072, l - 0.14],
          [0, l],
          [-0.072, l - 0.14],
        ],
        0.085,
      ),
      c,
      0,
      0,
      z,
      0,
      0,
      a,
    );
  dot(h, 0, 0, 0.37, 0.132, t);
}
function wings(g, w, c = IVORY) {
  for (const d of D)
    for (let i = 0; i < 3; i++) {
      const bend = w > 2 ? 0.018 : 0.235;
      const h = node(g, 0, 0, -i * 0.079, 0, d < 0 ? PI - bend : bend, 0, w);
      const L = 1.78 - i * 0.22,
        y = 0.39 - i * 0.265;
      const feather = ([a, b]) =>
        plate(
          [
            [0.52, y - 0.17 + a],
            [L - 0.2 - b, y + a],
            [L - b, y + 0.43 - b],
            [L - 0.483, y + 0.23 - a],
            [0.55, y + 0.18 - a],
          ],
          0.11,
        );
      add(h, feather([0, 0]), GOLD);
      add(h, feather([0.063, 0.117]), c, 0, 0, d * 0.05);
    }
}
function sand(g, r, c = CYAN) {
  const h = node(g, 0, 0, 0, 0, 0, 0, r);
  for (const d of D) {
    add(h, cyl(0.65, 0.65, 0.17, 12), GOLD, 0, d * 0.86);
    add(h, cone(0.49, 0.86, 10), d > 0 ? c : SUN, 0, d * 0.381, 0, d > 0 ? PI : 0);
    add(h, cyl(0.058, 0.058, 1.65, 5), GOLD, d * 0.56, 0);
  }
}
// Ventre a spicchi e bordo ripiegato con un'onda su ogni piega.
function purse(g, tier) {
  const [cloth, shade, cord, shine] = [
    [paint('FFA438'), paint('D95323'), aqua, SUN],
    [paint('DA4926'), paint('8F213B'), GOLD, SUN],
    [red, paint('A00E57'), GOLD, SUN],
    [BLUE, gem('12CFFF'), SILVER, CYAN],
    [purple, NIGHT, GOLD, PINK],
    [paint('7612DB'), paint('B440FF'), GOLD, SUN],
  ][tier - 1];
  const ruffle = [
    [0, 0],
    [0.86, 0.05],
    [1.25, 0.34],
    [1.45, 0.76],
    [1.49, 1.24],
    [1.43, 1.65],
    [1.22, 2.06],
    [0.89, 2.43],
    [0.52, 2.8],
    [0.55, 3.02],
    [0.87, 3.33],
    [0.84, 3.54],
    [0.68, 3.61],
    [0.55, 3.48],
    [0.48, 3.25],
    [0, 3.23],
  ];
  for (let j = 0; j < 10; j++) {
    const geo = lathe(ruffle, 5, ((j - 0.5) * TAU) / 10, TAU / 10),
      p = geo.attributes.position;
    for (let i = 0; i < p.count; i++) {
      const y = p.getY(i),
        q = cos((TAU * Math.floor(i / ruffle.length)) / 5),
        k = 1 - q * (y > 3.1 ? 0.125 : y > 2 ? 0.084 : 0.029);
      p.setXYZ(i, p.getX(i) * k, y - (y > 3.1 ? 0.095 * q : 0), p.getZ(i) * k);
    }
    geo.computeVertexNormals();
    add(g, geo, j % 2 ? shade : cloth);
  }
  const light = move(g, 'bob', 'y', 0.09, 0.5, 0, 3.5, 0);
  add(light, ball(0.5, 12), shine, 0, 0.005, 0, 0, 0, 0, 1, 0.54, 1);
  round(move(g, 'spin', 'y', 0.16, 0, 0, 3.7, 0), 7, 0.4, (h, i) =>
    jewel(h, 0, 0.12 + (i % 3) * 0.195, (i % 2) * 0.16, i % 3 === 2 ? 0.122 : 0.076, shine),
  );
  for (const y of [2.82, 3]) rim(g, 0.608, y, 0.105, cord, 24);
  for (const d of D) {
    line(
      g,
      [
        [0, 2.91, 0.68],
        [0.45 * d, 3.21, 0.89],
        [0.63 * d, 3, 0.92],
        [0.4 * d, 2.82, 0.89],
        [0, 2.91, 0.75],
      ],
      0.083,
      cord,
      12,
      6,
    );
    line(
      g,
      [
        [0, 2.91, 0.74],
        [0.55 * d, 2.63, 1],
        [0.79 * d, 2.11, 1.06],
      ],
      0.068,
      cord,
    );
    const h = node(g, d * 0.79, 2.11, 1.06, 0, d * 0.55, d * 0.24);
    add(
      h,
      lathe(
        [
          [0, -0.41],
          [0.16, -0.36],
          [0.09, -0.13],
          [0.14, 0],
          [0.08, 0.08],
          [0, 0.08],
        ],
        8,
      ),
      cord,
    );
    jewel(h, 0, -0.02, 0.1, 0.097, tier < 3 ? IVORY : shine);
  }
  dot(g, 0, 2.92, 0.88, 0.23, cord);
  jewel(g, 0, 2.92, 1.08, 0.132, tier < 3 ? IVORY : shine);
  const f = node(g, 0, tier < 3 ? 1.34 : 1.49, tier === 1 ? 1.487 : tier === 2 ? 1.521 : 1.47, -0.085);
  if (tier === 1) {
    rim(g, 1.265, 0.375, 0.048, shade);
    round(g, 28, 1.315, (h) => add(h, box(0.14, 0.05, 0.06), IVORY, 0, 0.45, 0, 0, 0, 0.22));
    for (const a of [-0.88, 1.05, 3.72]) {
      const h = node(node(g, 0, 0, 0, 0, a), 0, 1.26, 1.485, 0, 0, 0.25);
      add(
        h,
        plate(
          [
            [-0.33, -0.3],
            [0.25, -0.32],
            [0.34, 0.27],
            [-0.29, 0.3],
          ],
          0.095,
          0.035,
        ),
        red,
      );
      for (const d of D) for (let j = -1; j <= 1; j++) add(h, box(0.045, 0.15, 0.08), IVORY, 0.21 * j, d * 0.29, 0.08, 0, 0, -0.24);
      glint(h, 0, 0, 0.105, 0.195, IVORY);
    }
  } else if (tier === 2) {
    band(g, 1.38, 1.542, 0.84, 1.51, shade);
    for (const y of [0.88, 1.49]) rim(g, 1.54, y, 0.045);
    round(g, 20, 1.55, (h, i) => {
      if (i > 1 && i < 19) dot(h, 0, 1.2, 0, 0.091, GOLD);
    });
    for (const d of D) {
      const p = node(g, d * 1.285, 1.08, 0.31, 0, d * 1.32);
      add(p, box(0.94, 0.87, 0.4), shade);
      add(
        p,
        plate(
          [
            [-0.5, 0.49],
            [0.5, 0.49],
            [0.48, 0.1],
            [0, -0.18],
            [-0.48, 0.1],
          ],
          0.18,
          0.04,
        ),
        cloth,
        0,
        0,
        0.21,
      );
      add(p, box(0.17, 0.82, 0.08), GOLD, 0, 0.025, 0.327);
      jewel(p, 0, 0.06, 0.397, 0.135, aqua);
    }
    wings(f, 0.75);
  } else {
    const base = tier === 4 ? SILVER : GOLD;
    add(
      g,
      lathe(
        [
          [0, tier === 6 ? -0.14 : tier === 5 ? -0.1 : tier === 4 ? -0.16 : -0.12],
          [0.88, -0.065],
          [1.33, 0.26],
          [1.49, 0.65],
          [1.52, 0.85],
          [1.36, 0.84],
        ],
        30,
      ),
      base,
    );
    rim(g, 1.435, 0.54, 0.078, shade);
    round(g, 16, 1.488, (h, i) => {
      jewel(h, 0, 0.66, 0.028, 0.16, tier === 4 ? CYAN : tier === 5 ? PINK : RUBY);
      if (i % 2) jewel(h, 0, 1, 0.006, 0.15, base, 2);
    });
    if (tier !== 6) {
      rim(g, 0.883, 3.41, 0.085, cord);
      round(g, 10, 0.932, (h) => dot(h, 0, 3.41, 0, 0.104, shine));
    }
    if (tier === 3) {
      round(g, 10, 0, (h, i) => {
        if (i) {
          line(
            h,
            [
              [-0.388, 2.06, 1.15],
              [0, 1.68, 1.466],
              [0.388, 2.06, 1.15],
            ],
            0.047,
            GOLD,
          );
          glint(h, 0, 1.45, 1.508, 0.213, SUN);
        }
      });
      add(f, star(0.98, 0.145, 8, 0.69), GOLD, 0, 0, -0.046);
      around(8, (a) => jewel(node(f, 0, 0, 0, 0, 0, a), 0, 0.785, 0.05, 0.093, RUBY));
    } else if (tier === 4) {
      // Diadema di ghiaccio, con pendenti di lunghezze alternate.
      round(g, 10, 0.845, (h, i) => {
        add(h, crystal(0.127, i % 2 ? 0.359 : 0.526, 5), i % 2 ? ICE : shade, 0, 3.381, 0, 0.345);
      });
      round(g, 10, 0, (h, i) => {
        if (i < 2 || i > 8) return;
        line(
          h,
          [
            [-0.325, 2.131, 1.148],
            [0, 1.957, 1.325],
            [0.325, 2.131, 1.148],
          ],
          0.033,
          SILVER,
          6,
          4,
        );
        jewel(h, 0, 1.87, 1.373, 0.154, ICE, 1.881);
        glint(h, 0, 1.89, 1.466, 0.115, CYAN);
      });
      round(
        g,
        10,
        1.19,
        (h, i) => {
          add(h, crystal(0.275, i ? 1.35 + (i % 3) * 0.255 : 0.86), i % 2 ? ICE : shade, 0, 0.005, 0, 0.49);
          add(h, crystal(0.177, 0.84, 5), CYAN, 0.235, 0.01, 0.04, 0.69, 0, -0.27);
        },
        PI / 10,
      );
      add(f, star(0.97, 0.15, 6, 0.6), SILVER, 0, 0, -0.043);
      round(move(g, 'spin', 'y', 0.1, 0, 0, 2.05, 0), 5, 2.01, (h, i, a) => jewel(h, 0, 0.3 * sin(2 * a), 0, 0.187, i % 2 ? ICE : CYAN));
    } else if (tier === 5) {
      round(g, 30, 0, (h, i) => {
        const y = 1 + (i % 5) * 0.283,
          r = [1.51, 1.503, 1.47, 1.36, 1.18][i % 5];
        glint(h, 0, y, r, 0.065 + (i % 3) * 0.037, i % 3 ? LIGHT : PINK);
      });
      round(
        g,
        5,
        0,
        (h) => {
          const pts = [
            [-0.42, 1.224, 1.463],
            [-0.153, 1.761, 1.413],
            [0.222, 1.551, 1.44],
            [0.41, 1.983, 1.226],
          ];
          for (const p of pts) dot(h, ...p, 0.064, LIGHT);
          for (let i = 1; i < pts.length; i++) line(h, [pts[i - 1], pts[i]], 0.021, VIOLET, 3, 4);
        },
        PI / 5,
      );
      add(f, star(0.98, 0.13, 4, 0.51), GOLD, 0, 0, -0.042, 0, 0, 0.55);
      const crescent = Array.from({ length: 17 }, (_, i) => {
        const a = (i / 16 - 0.5) * 4.01;
        return [-0.928 * cos(a), 0.928 * sin(a)];
      });
      const inner = Array.from({ length: 15 }, (_, i) => {
        const a = ((i + 1) / 16 - 0.5) * 3.71;
        return [0.178 - 0.874 * cos(a), 0.858 * sin(a)];
      });
      add(f, plate([...crescent, ...inner.reverse()], 0.139, 0.024), GOLD, 0, 0, 0.015, 0, 0, 0.389);
      glint(f, 0.608, 0.57, 0.086, 0.235, PINK);
      const m = move(node(g, 0, 1.35, 0, 0.3, 0, 0.2), 'spin', 'y', 0.07, 0);
      rim(m, 2.12, 0, 0.055, GOLD, 44, 4);
      rim(m, 2.3, 0, 0.03, VIOLET, 44, 4);
      add(m, ball(0.3, 12), K.AMETHYST, 2.12);
      add(m, torus(0.423, 0.043, 18, 4), GOLD, 2.12, 0, 0, H + 0.5);
      add(m, ball(0.21, 10), CYAN, -2.12);
      dot(m, 0, 0, 2.12, 0.15, SUN);
      round(m, 12, 2.12, (h) => jewel(h, 0, 0, 0, 0.08, GOLD), PI / 12);
    } else {
      wings(f, 0.87);
      add(f, star(0.91, 0.11, 8, 0.68), GOLD, 0, 0, -0.087);
      for (const s of D) jewel(f, 0, s * 0.765, 0.013, 0.118, RUBY);
      round(g, 10, 0, (h, i) => {
        if (!i) return;
        line(
          h,
          [
            [-0.28, 2.66, 0.65],
            [-0.42, 2.08, 1.16],
            [-0.45, 1.49, 1.42],
            [0, 1.22, 1.55],
            [0.45, 1.49, 1.42],
          ],
          0.039,
          GOLD,
          10,
          4,
        );
        if (i === 1 || i === 9) return;
        jewel(h, 0, 1.62, 1.445, 0.167, IVORY);
        jewel(h, 0, 1.62, 1.517, 0.12, RUBY);
      });
      round(g, 16, 0.78, (h) => {
        dot(h, 0, 3.2, 0, 0.225, IVORY);
        dot(h, 0, 3.2, 0.193, 0.055, NIGHT);
      });
      rim(g, 1, 3.41, 0.117);
      rim(g, 1.02, 3.53, 0.046, RUBY);
      round(g, 8, 1, (h, i) => {
        let y = i % 2 ? 0.66 : 0.967;
        add(
          h,
          plate(
            [
              [-0.41, 0],
              [0.41, 0],
              [0.23, 0.3],
              [0.18, y * 0.69],
              [0, y],
              [-0.18, y * 0.69],
              [-0.23, 0.3],
            ],
            0.135,
            0.025,
          ),
          GOLD,
          0,
          3.4,
          0,
          0.14,
        );
        jewel(h, 0, 3.73, 0.128, 0.146, i % 2 ? RUBY : CYAN);
        dot(h, 0, 3.44 + y, 0.14, 0.129, i % 2 ? CYAN : RUBY);
      });
      round(move(g, 'spin', 'y', 0.09, 0, 0, 2.3, 0), 6, 2.05, (h, i, a) =>
        add(h, i % 2 ? octa(0.16) : star(0.207), i % 2 ? RUBY : SUN, 0, 0.35 * sin(2 * a)),
      );
      rim(g, 1.51, 0.89, 0.073, IVORY);
    }
  }
  const bezel = node(f);
  bezel.scale.z = tier === 1 ? 0.627 : tier === 2 ? 0.691 : tier === 3 ? 0.79 : 1;
  dial(
    bezel,
    tier === 1 ? 0.58 : tier === 2 ? 0.629 : 0.698,
    tier === 4 || tier === 5 ? NIGHT : IVORY,
    tier === 4 || tier === 5 ? shine : NIGHT,
    tier === 4 ? SILVER : GOLD,
  );
  if (tier > 2)
    round(g, 10, 1.03, (h, i) => {
      if (i) jewel(h, 0, 2.29, 0, 0.117, cord, 1.85);
    });
}
const bag = (name, n) => [name, (g) => purse(g, n)];
export const bags = {
  bag_1: bag('Canvas Sack', 1),
  bag_2: bag('Leather Satchel', 2),
  bag_3: bag('Golden Pouch', 3),
  bag_4: bag('Crystal Pouch', 4),
  bag_5: bag('Cosmic Pouch', 5),
};
export const regal = { bag_6: bag('Royal Pouch', 6) };

// Pannelli continui. Lo stesso bordo è condiviso dalle due tinte.
function faces(g, c, quads) {
  const geo = new THREE.BufferGeometry(),
    v = [];
  for (const [a, b, d, e] of quads) v.push(...a, ...b, ...d, ...a, ...d, ...e);
  geo.setAttribute('position', new THREE.Float32BufferAttribute(v, 3));
  geo.computeVertexNormals();
  add(g, geo, c);
}
function canvas(g, c, quads) {
  const below = (p) => [p[0], p[1] - 0.096, p[2]];
  faces(
    g,
    c,
    quads.flatMap((q) => [q, q.map(below).reverse()]),
  );
}
function fringe(g, w, l, c, ink) {
  const h = node(g);
  h.scale.set(w, l, 1);
  const edge = Array.from({ length: 9 }, (_, i) => [-0.494 * cos((PI * i) / 8), -0.3 - 0.7 * sin((PI * i) / 8)]);
  add(h, plate([[-0.494, 0.08], ...edge, [0.494, 0.08]], 0.15), c);
  for (const d of D) {
    const f = node(h, 0, 0, 0, 0, d < 0 ? PI : 0);
    add(
      f,
      plate([...edge.map(([x, y]) => [x * 1.009, y - 0.024]), ...edge.map(([x, y]) => [x * 0.95, y + 0.086]).reverse()], 0.066),
      GOLD,
      0,
      0,
      0.097,
    );
    add(f, star(0.255, 0.057, 4, 0.36), ink, 0, -0.48, 0.089, 0, 0, 0, 0.78, 1.37, 1);
  }
  dot(h, 0, -1.064, 0, 0.119, GOLD);
}
function pennants(g) {
  const sag = (x) => 1.7 * ((x / 7) ** 2 - 1);
  line(
    g,
    Array.from({ length: 9 }, (_, i) => {
      let x = (i - 4) * 1.75;
      return [x, sag(x), 0];
    }),
    0.053,
    GOLD,
    18,
    5,
  );
  for (let i = -4; i <= 4; i++) {
    const x = i * 1.55,
      h = node(g, x, sag(x), 0, 0, 0, Math.atan((x * 3.4) / 49));
    const c = [red, aqua, BLUE, purple, red][Math.abs(i)];
    add(
      h,
      plate(
        [
          [-0.657, 0],
          [0.657, 0],
          [0.51, -0.88],
          [0, -1.49],
          [-0.51, -0.88],
        ],
        0.056,
      ),
      c,
    );
    for (const d of D) {
      const s = new THREE.ShapeGeometry(K.starShape(4, 0.32, 0.103));
      add(h, s, i % 2 ? IVORY : SUN, 0, -0.58, 0.051 * d, 0, d > 0 ? 0 : PI, 0, 1, 1.27, 1);
    }
    add(h, octa(0.055), GOLD, 0, -1.465, 0.005);
  }
}
function pole(g) {
  add(
    g,
    lathe(
      [
        [0, 0],
        [1.71, 0],
        [1.68, 0.26],
        [1.3, 0.47],
        [1.05, 0.98],
        [0.7, 1.2],
        [0, 1.2],
      ],
      16,
    ),
    NIGHT,
  );
  for (const [y, r] of [
    [0.24, 1.62],
    [1, 1],
    [1.25, 0.67],
    [4.56, 0.63],
    [8.68, 0.66],
    [12.7, 0.62],
    [15.53, 0.88],
  ])
    rim(g, r, y, 0.115, GOLD, 16, 4);
  round(g, 10, 1.245, (h) => jewel(h, 0, 0.669, 0, 0.21, CYAN));
  // Spirale bicolore attorno al palo
  for (let j = 0; j < 18; j++) {
    const pt = (i, u) => [0.538 * sin(((j + u) * TAU) / 18 + i * 0.31), 1.13 + i * 0.305, 0.538 * cos(((j + u) * TAU) / 18 + i * 0.31)];
    faces(
      g,
      j % 9 < 5 ? IVORY : red,
      Array.from({ length: 48 }, (_, i) => [pt(i, 0), pt(i, 1), pt(i + 1, 1), pt(i + 1, 0)]),
    );
  }
  add(
    g,
    lathe(
      [
        [0, 15.28],
        [0.7, 15.32],
        [1.01, 15.62],
        [0.68, 15.89],
        [0.36, 16.36],
        [0, 16.37],
      ],
      14,
    ),
    GOLD,
  );
  const head = node(g, 0, 16.89, 0);
  disc(head, 0.817, 0, 0.55, GOLD);
  disc(head, 0.69, 0, 0.64, BLUE);
  for (const d of D) {
    add(head, star(0.587, 0.135), SUN, 0, 0, d * 0.373);
    const h = node(g, 0, 0, 0, 0, d > 0 ? 0 : PI);
    line(
      h,
      [
        [0, 8.68, 0.53],
        [0, 4.18, 1.99],
        [0, 0.54, 3.44],
      ],
      0.084,
      GOLD,
      6,
      5,
    ).name = 'rope';
    add(h, cyl(0.165, 0.25, 1.18, 7), NIGHT, 0, 0.48, 3.398, 0.31);
    dot(h, 0, 0.95, 3.554, 0.216, GOLD);
  }
}
function awning(g) {
  for (const d of D) {
    const f = node(g, 0, 0, 0, 0, d > 0 ? 0 : PI);
    for (let i = -3; i <= 3; i++) {
      const p = (j, k) => [i * 2 + j - 1, 0.5 + 2.9 * (1 - k / 6) ** 1.59 + (j === 1 ? 0.124 * sin((PI * k) / 6) : 0), (4.6 * k) / 6];
      const qs = [];
      for (let k = 0; k < 6; k++) for (let j = 0; j < 2; j++) qs.push([p(j, k), p(j, k + 1), p(j + 1, k + 1), p(j + 1, k)]);
      canvas(f, i % 2 ? ERA : IVORY, qs);
      fringe(node(f, i * 2, 0.511, 4.578), 2, 1.36, i % 2 ? IVORY : ERA, i % 2 ? red : GOLD);
      if (i % 2) {
        const hem = (u, v) => [i * 2 + u, 0.544 + 2.9 * (1 - v) ** 1.59 + 0.124 * (1 - Math.abs(u)) * sin(PI * v), 4.6 * v];
        for (const d of D)
          faces(
            f,
            red,
            [
              [hem(-1, 0.86), hem(-1, 0.94), hem(0, 0.94), hem(0, 0.86)],
              [hem(0, 0.86), hem(0, 0.94), hem(1, 0.94), hem(1, 0.86)],
            ].map((q) => (d > 0 ? q : q.map(([x, y, z]) => [x, y - 0.18, z]).reverse())),
          );
      }
      if (i !== -3)
        line(
          f,
          Array.from({ length: 7 }, (_, k) => p(0, k)),
          0.067,
          red,
          8,
          5,
        );
    }
    for (const x of [-7, 7])
      line(
        f,
        Array.from({ length: 7 }, (_, k) => [x * 0.992, 0.46 + 2.9 * (1 - k / 6) ** 1.59, (4.6 * k) / 6]),
        0.075,
        GOLD,
        7,
        5,
      );
    add(f, cyl(0.139, 0.139, 14, 8), GOLD, 0, 0.55, 4.6, 0, 0, H);
    for (let i = -6; i <= 6; i += 2) dot(f, i, 0.58, 4.65, 0.15, SUN);
  }
  add(g, cyl(0.21, 0.21, 14, 10), GOLD, 0, 3.412, 0, 0, 0, H);
  for (const x of [-4.6, 0, 4.6]) {
    add(g, cyl(0.057, 0.057, 1.13, 6), GOLD, x, 2.88);
    const h = move(g, 'swing', 'x', 0.16, 0.22, x, 2.4, 0, x);
    add(h, cyl(0.05, 0.05, 1.17, 6), GOLD, 0, -0.534);
    add(
      h,
      lathe(
        [
          [0, -2.35],
          [0.46, -2.12],
          [0.65, -1.56],
          [0.46, -1.08],
          [0, -0.96],
        ],
        12,
      ),
      x ? SUN : RUBY,
    );
    for (const y of [-2.19, -1.022]) add(h, cyl(0.44, 0.46, 0.168, 10), GOLD, 0, y);
    round(h, 6, 0.591, (f) => jewel(f, 0, -1.6, 0, 0.12, IVORY, 2.9));
    jewel(h, 0, -2.46, 0, 0.146, GOLD);
  }
}
function tent(g) {
  const n = 12,
    at = (i, j, k) => {
      const a = ((i + j / 3) * TAU) / n,
        u = k / 8,
        r = 0.43 + 7.15 * u ** 0.84;
      return [r * sin(a), 8.22 * (1 - u) ** 1.68 + (j % 3 ? 0.17 * sin(PI * u) : 0), r * cos(a)];
    };
  round(
    g,
    n,
    7.31,
    (h, i) => {
      const qs = [];
      for (let j = 0; j < 3; j++) for (let k = 0; k < 8; k++) qs.push([at(i, j, k), at(i, j, k + 1), at(i, j + 1, k + 1), at(i, j + 1, k)]);
      canvas(g, i % 2 ? red : IVORY, qs);
      line(
        g,
        Array.from({ length: 9 }, (_, k) => at(i, 0, k)),
        0.076,
        GOLD,
        9,
        4,
      );
      fringe(h, 3.88, 1.87, i % 2 ? IVORY : red, i % 2 ? BLUE : IVORY);
      add(h, cyl(0.17, 0.17, 3.86, 6), GOLD, 0, 0.01, 0, 0, 0, H);
      dot(h, 1.938, 0, 0, 0.189, SUN);
    },
    PI / n,
  );
  add(
    g,
    lathe(
      [
        [0, 7.59],
        [0.98, 7.59],
        [1, 7.86],
        [0.69, 8.07],
        [0.42, 8.68],
        [0.113, 8.91],
        [0.113, 12.61],
        [0, 12.62],
      ],
      14,
    ),
    GOLD,
  );
  rim(g, 0.84, 7.98, 0.099, BLUE, 16, 4);
  dot(g, 0, 12.54, 0, 0.41, GOLD);
  const h = move(g, 'swing', 'y', 0.28, 0.35, 0, 11.4, 0);
  add(
    h,
    plate(
      [
        [0, 0.96],
        [1, 0.93],
        [2.5, 0.64],
        [3.9, 0.93],
        [3.01, -0.19],
        [3.66, -1.23],
        [2, -1.31],
        [0.9, -1.02],
        [0, -0.98],
      ],
      0.14,
      0.032,
    ),
    BLUE,
  );
  for (const d of D) {
    add(h, star(0.74, 0.076), SUN, 1.17, -0.027, 0.133 * d);
    glint(h, 2.47, -0.51, 0.119 * d, 0.264, SUN);
  }
}
export const fair = { tent_pole: ['', pole], tent_awning: ['', awning], tent_top: ['', tent], tent_flags: ['', pennants] };

// Sole eclissato. I raggi curvano nei due sensi, il brillamento bianco segue il bordo.
function eclipse(g) {
  const ink = paint('100A38'),
    hot = K.glow('FFF1C4'),
    fire = K.glow('FF901F');
  add(
    g,
    lathe(
      [
        [0, 0],
        [3.62, 0],
        [3.87, 0.18],
        [3.71, 0.38],
        [3.33, 0.54],
        [1.58, 0.54],
        [1, 0.97],
        [0.88, 2.39],
        [1.5, 2.68],
        [3.57, 3.1],
        [0, 3.1],
      ],
      40,
    ),
    ink,
  );
  for (const [y, r, w, c] of [
    [0.19, 3.82, 0.1, GOLD],
    [0.52, 3.38, 0.063, hot],
    [0.58, 1.62, 0.12, GOLD],
    [1.7, 0.9, 0.095, fire],
    [2.63, 1.48, 0.11, GOLD],
    [2.96, 2.98, 0.105, fire],
  ])
    rim(g, r, y, w, c);
  round(g, 20, 2.99, (h, i) => {
    jewel(h, 0, 0.62, 0, i % 2 ? 0.131 : 0.22, i % 2 ? GOLD : fire);
    add(h, octa(0.12), GOLD, 0, 0.55, -0.662, 0, 0, 0, 1, 0.54, 4);
  });
  const spin = (v, y) => move(g, 'spin', 'y', v, 0, 0, y, 0);
  round(spin(0.12, 1.72), 6, 0, (h, i) => {
    const d = i % 2 ? 1 : -1;
    add(
      h,
      horn(
        [
          [0, -0.72 * d, 0.9],
          [0.15, -0.5 * d, 1.71],
          [0.37, 0.37 * d, 2.1],
          [0.2, 0.7 * d, 1.68],
          [0, 0.43 * d, 1.3],
        ],
        (u) => 0.19 * (1 - u) + 0.044,
        11,
        6,
      ),
      fire,
    );
  });
  for (const [v, r, a] of [
    [0.09, 2.46, 0.2],
    [-0.07, 2.82, -0.26],
  ]) {
    const h = spin(v, 1.75);
    h.rotation.z = a;
    rim(h, r, 0, 0.046, hot, 38, 4);
    round(h, 5, r, (q) => jewel(q, 0, 0, 0, 0.174, hot));
  }
  for (const [v, y, r, c, d] of [
    [0.035, 3.24, 5, hot, 1],
    [-0.05, 3.16, 4.75, fire, -1],
  ]) {
    round(
      spin(v, y),
      18,
      0,
      (h, i) => {
        const l = i % 3 ? 4.18 : r;
        add(
          h,
          plate(
            [
              [-0.41, 3],
              [0.39, 3],
              [0.31, 3.73],
              [0.34 * d, l],
              [-0.21, 3.82],
            ],
            0.125,
            0.029,
          ),
          c,
          0,
          0,
          0,
          H,
        );
      },
      d < 0 ? PI / 6 : 0,
    );
  }
  add(
    g,
    lathe(
      [
        [0, 3],
        [3.49, 3],
        [3.69, 3.25],
        [3.58, 3.48],
        [0, 3.48],
      ],
      40,
    ),
    hot,
  );
  add(
    g,
    lathe(
      [
        [0, 3.409],
        [3.52, 3.409],
        [3.56, 3.56],
        [3.39, 3.647],
        [0, 3.647],
      ],
      48,
    ),
    ink,
  );
  for (const r of [3.24, 2.32]) rim(g, r, 3.651, 0.045, GOLD, 48, 4);
  round(g, 24, 2.8, (h, i) => {
    if (i % 3 === 0) add(h, star(0.368, 0.062, 4, 0.34), hot, 0, 3.66, 0, H);
    else add(h, octa(0.108), GOLD, 0, 3.665, 0, 0, 0, 0, 1, 0.44, 2.5);
  });
  add(g, star(2.15, 0.065, 8, 0.39), purple, 0, 3.663, 0, H);
  rim(g, 1.2, 3.68, 0.038, GOLD);
  const f = spin(0.06, 3.3);
  add(f, octa(0.409), LIGHT, 0, 0, 3.67, 0, 0, 0, 1.36, 0.92, 1);
  add(f, star(0.36, 0.105, 4, 0.225), LIGHT, 0, 0, 3.86, 0, 0, 0, 4, 1, 1);
  for (const d of D)
    line(
      f,
      Array.from({ length: 7 }, (_, i) => [3.65 * sin(d * i * 0.13), 0, 3.65 * cos(i * 0.13)]),
      0.077,
      LIGHT,
      8,
      4,
    );
}
function cab(g) {
  add(
    g,
    lathe(
      [
        [0, 0],
        [4.7, 0],
        [5, 0.15],
        [5, 0.39],
        [4.77, 0.56],
        [0, 0.56],
      ],
      40,
    ),
    NIGHT,
  );
  rim(g, 4.986, 0.24, 0.082);
  band(g, 3.16, 4.72, 0.5, 0.606, IVORY, 40);
  for (const r of [3.15, 4.69]) rim(g, r, 0.58, 0.077);
  round(g, 24, 3.94, (h, i) => add(h, octa(0.16), i % 6 ? NIGHT : red, 0, 0.616, 0, 0, 0, 0, 1, 0.24, i % 3 ? 1.46 : 3.25));
  for (let i = 0; i < 8; i++) {
    const h = node(g, 0, 0.565, 0, 0, (i * PI) / 4);
    for (const d of D)
      add(
        h,
        plate(
          [
            [d * 0.022, 0.38],
            [d * 0.349, 0.971],
            [d * 0.022, i % 2 ? 2 : 2.93],
          ],
          0.076,
        ),
        d > 0 ? GOLD : IVORY,
        0,
        0,
        0,
        H,
      );
  }
  add(g, cut(0.61), RUBY, 0, 0.49, 0, 0, 0, 0, 1, 0.54, 1);
  // Vetri interrotti ai montanti della porta.
  for (const [r, R, y, Y, c] of [
    [4.61, 4.75, 1.73, 9, PANE],
    [4.52, 4.82, 0.52, 1.78, BLUE],
    [4.48, 4.89, 1.68, 1.91, GOLD],
    [4.49, 4.85, 4.45, 4.579, GOLD],
  ])
    band(g, r, R, y, Y, c, 16, 0.87);
  for (let i = 0; i < 9; i++) {
    const a = 0.87 + (i * (TAU - 1.74)) / 8,
      h = node(g, 0, 0, 0, 0, a);
    add(h, cyl(0.145, 0.177, 8.52, 8), GOLD, 0, 4.798, 4.685);
    for (const y of [1.87, 8.47]) {
      add(h, cyl(0.257, 0.239, 0.47, 8), GOLD, 0, y, 4.682);
      jewel(h, 0, y, 4.915, 0.143, CYAN);
    }
    if (i < 8) {
      const m = node(h, 0, 0, 0, 0, (TAU - 1.74) / 16);
      for (const r of [4.5, 4.816]) {
        add(m, octa(0.418), GOLD, 0, 1.13, r, 0, 0, 0, 2, 0.95, 0.21);
        jewel(m, 0, 1.13, r + (r < 4.6 ? -0.061 : 0.061), 0.19, CYAN);
      }
    }
  }
  band(g, 4.43, 5, 8.88, 9.586, NIGHT);
  for (const y of [8.91, 9.56]) rim(g, 4.958, y, 0.131, GOLD, 40);
  round(g, 24, 4.98, (h, i) => (i % 2 ? dot(h, 0, 9.235, 0, 0.139, SUN) : glint(h, 0, 9.235, 0.032, 0.264, GOLD)));
  const dome = [
    [4.7, 9.5],
    [4, 10.074],
    [2.73, 10.54],
    [0.816, 10.79],
  ];
  add(g, lathe([...dome, [0.815, 10.68], [2.67, 10.43], [3.93, 9.95], [4.58, 9.44]], 32), PANE);
  round(g, 8, 0, (h) =>
    line(
      h,
      dome.map(([r, y]) => [0, y, r]),
      0.109,
      GOLD,
      5,
      4,
    ),
  );
  add(
    g,
    lathe(
      [
        [0, 10.33],
        [0.4, 10.48],
        [1.31, 10.61],
        [1.08, 10.91],
        [0, 11],
      ],
      16,
    ),
    GOLD,
  );
  const lamp = move(g, 'swing', 'z', 0.05, 0.3, 0, 10.4, 0);
  add(lamp, cyl(0.085, 0.08, 0.65, 6), GOLD, 0, -0.245);
  add(lamp, cyl(0.307, 1, 0.55, 16), GOLD, 0, -0.769);
  add(lamp, ball(0.53, 10), SUN, 0, -1.03);
  round(lamp, 8, 0.825, (h) => jewel(h, 0, -1.129, 0, 0.127, RUBY));
  for (const d of [-1, 0, 1]) {
    const r = d ? 0.924 : 1.46,
      x = d * 2.28,
      y = d ? 6.3 : 7.05,
      z = d ? -3.72 : -4.32;
    const f = node(g, x, y, z - 0.18);
    const rear = node(f, 0, 0, d ? -0.148 : -0.219, 0, PI);
    disc(rear, 0.84 * r, 0, 0.083, BLUE, 14);
    glint(rear, 0, 0, 0.068, 0.682 * r, SUN);
    if (!d) dial(f, r, IVORY, NIGHT, GOLD, false);
    else {
      disc(f, r, -0.02, 0.2, GOLD);
      disc(f, r * 0.878, 0.04, 0.17, BLUE);
    }
    const m = move(g, 'spin', 'z', d ? 0.147 : -0.09, 0, x, y, z);
    if (d) add(m, star(0.765, 0.129, 4, 0.35), SUN, 0, 0, 0.08);
    else pointers(node(m, 0, 0, -0.145, 0, 0, 0, r), red, red);
  }
  const p = node(g, -3.28, 0.53, 2.184, 0, 2.47);
  add(
    p,
    lathe(
      [
        [0, 0],
        [0.59, 0],
        [0.42, 0.29],
        [0.148, 0.52],
        [0.148, 2.07],
        [0.35, 2.31],
        [0, 2.37],
      ],
      12,
    ),
    GOLD,
  );
  dial(node(p, 0, 2.64, 0, -0.44), 0.522, IVORY, NIGHT);
  line(
    p,
    [
      [0.11, 2.29, 0],
      [0.69, 2.69, 0],
      [0.735, 3.21, 0.2],
    ],
    0.085,
    GOLD,
  );
  dot(p, 0.735, 3.21, 0.2, 0.195, red);
}
function gate(g) {
  band(g, 6.16, 9.39, 0, 0.36, BLUE, 40);
  band(g, 6.21, 8.8, 0.3, 0.61, IVORY, 40);
  for (const [r, y] of [
    [9.39, 0.27],
    [8.78, 0.58],
    [6.24, 0.56],
  ])
    rim(g, r, y, 0.105, GOLD, 40, 4);
  round(g, 32, 7.55, (h, i) => add(h, octa(0.31), i % 4 ? GOLD : BLUE, 0, 0.62, 0, 0, 0, 0, 1, 0.15, i % 4 ? 1.35 : 2.91));
  for (let i = 0; i < 7; i++) {
    const a = 0.82 + (i * (TAU - 1.64)) / 6,
      h = node(g, 7.45 * sin(a), 0, 7.45 * cos(a), 0, a);
    add(
      h,
      lathe(
        [
          [0, 0.52],
          [1.18, 0.52],
          [1.14, 1.22],
          [0.73, 1.79],
          [0.524, 10.72],
          [1.18, 11.88],
          [1.183, 12.66],
          [0, 12.66],
        ],
        10,
      ),
      IVORY,
    );
    for (const [y, r, R, t] of [
      [1.26, 1, 1.166, 0.42],
      [3.49, 0.758, 0.769, 0.346],
      [10.71, 0.736, 0.693, 0.45],
      [12, 1.23, 1.09, 0.386],
    ])
      add(h, cyl(r, R, t, 10), GOLD, 0, y);
    for (const d of D) {
      add(h, octa(0.33), BLUE, 0, 7, d * 0.589, 0, 0, 0, 1, 9, 0.43);
      jewel(h, 0, 7, d * 0.728, 0.327, CYAN);
      jewel(h, 0, 11.46, d * 0.97, 0.296, GOLD);
    }
  }
  for (const [y, Y, r, c] of [
    [12.5, 13, 8.41, GOLD],
    [12.94, 14.33, 8.13, NIGHT],
    [14.28, 14.7, 8.55, GOLD],
    [14.63, 15.12, 7.94, IVORY],
  ])
    band(g, c === GOLD ? 6.18 : 6.313, r, y, Y, c, 28);
  round(g, 24, 8.13, (h, i) => {
    if (i % 2) glint(h, 0, 13.67, 0.026, 0.52, SUN);
    else {
      jewel(h, 0, 13.67, 0, 0.515, GOLD, 1.12);
      jewel(h, 0, 13.67, 0.211, 0.338, CYAN, 1.12);
    }
  });
  for (const d of D) {
    const h = node(g, d * 5.5, 0, 5.66);
    for (let i = -1; i <= 1; i++)
      add(
        h,
        horn(
          [
            [i * 0.585, 12.7, 0],
            [i * 0.474, 10.55, 0.553],
            [i * 0.166, 8.36, 0.66],
            [i * 0.34, 6.6, 0.26],
            [i * 0.3, 5.75, 0.18],
          ],
          (u) => 0.58 - 0.36 * u + 0.114 * cos(3 * PI * u),
          7,
          6,
        ),
        i ? red : RUBY,
      );
    rim(node(h, 0, 0, 0.66), 0.55, 8.36, 0.166, GOLD, 12);
    jewel(h, 0, 8.24, 1.266, 0.324, SUN);
  }
  round(g, 10, 0, (h) =>
    line(
      h,
      [
        [0, 14.88, 7.5],
        [0, 16.72, 6.73],
        [0, 18.22, 4.8],
        [0, 19.24, 0.79],
      ],
      0.154,
      GOLD,
      6,
      4,
    ),
  );
  rim(g, 5.24, 18, 0.144);
  add(
    g,
    lathe(
      [
        [0, 18.78],
        [1.35, 18.98],
        [1.25, 19.44],
        [0.57, 19.66],
        [0.34, 20],
        [0, 20],
      ],
      16,
    ),
    GOLD,
  );
  add(move(g, 'spin', 'y', 0.12, 0, 0, 20.5, 0), star(1.08, 0.39), SUN);
  const q = node(g, 0, 15.6, 7.7);
  const arc = (r, y = 0) => Array.from({ length: 21 }, (_, i) => [r * cos((i * PI) / 20), r * sin((i * PI) / 20) + y]);
  add(q, plate([[-3.63, -0.94], [3.63, -0.94], ...arc(3.63)], 0.7, 0.08), BLUE);
  line(
    q,
    arc(3.63).map((p) => [...p, 0.27]),
    0.23,
    GOLD,
    21,
    6,
  );
  add(q, plate([...arc(3.144), ...arc(1.67).reverse()], 0.155), IVORY, 0, 0, 0.45);
  add(q, box(7.77, 0.41, 1.11), GOLD, 0, -0.829);
  for (let i = -7; i <= 7; i++) {
    const h = node(q, 0, 0, 0, 0, 0, i * 0.194);
    if (i % 2) jewel(h, 0, 2.39, 0.554, 0.333, i % 3 ? NIGHT : red);
    else add(h, box(0.079, 0.42, 0.1), GOLD, 0, 2.82, 0.542);
  }
  const m = move(q, 'swing', 'z', 1.1, 0.07, 0, 0, 0.6);
  add(
    m,
    plate(
      [
        [-0.16, -0.52],
        [0.16, -0.52],
        [0.11, 1.62],
        [0.38, 1.62],
        [0, 2.48],
        [-0.38, 1.62],
        [-0.11, 1.62],
      ],
      0.146,
      0.038,
    ),
    red,
  );
  dot(m, 0, 0, 0.13, 0.415, GOLD);
  for (const d of D) {
    const f = move(g, 'bob', 'y', 0.22, 0.5, d * 5, 16.2, 6.5, d > 0 ? 0 : PI);
    add(
      f,
      plate(
        [
          [-0.255, -0.79],
          [0.255, -0.79],
          [0.255, -0.113],
          [0.729, -0.113],
          [0, 0.85],
          [-0.729, -0.113],
          [-0.255, -0.113],
        ],
        0.29,
        0.055,
      ),
      SUN,
      0,
      0,
      0,
      0,
      0,
      d > 0 ? PI : 0,
    );
  }
}
function rail(g) {
  round(
    g,
    4,
    5.68,
    (h) => {
      add(h, box(0.438, 12, 0.426), GOLD, 0, 6);
      add(h, box(0.24, 11.924, 0.124), CYAN, 0, 6, -0.217);
      for (const y of [2, 6, 10]) {
        add(h, box(0.739, 0.46, 0.572), BLUE, 0, y, 0.022);
        jewel(h, 0, y, 0.323, 0.203, SUN);
      }
    },
    PI / 4,
  );
  const xyz = (a, y, r = 5.87) => [sin(a) * r, y, cos(a) * r];
  for (const y of [2, 10])
    line(
      g,
      Array.from({ length: 13 }, (_, i) => xyz(PI / 4 + (i * PI) / 8, y)),
      0.12,
      GOLD,
      12,
      4,
    );
  for (const a of [H, PI, 3 * H]) {
    const h = node(g, 0, 0, 0, 0, a);
    for (const d of D)
      line(
        h,
        [-2, -1, 0, 1, 2].map((i) => xyz((i * PI) / 8, 6 + i * 2 * d)),
        0.108,
        BLUE,
        5,
        4,
      );
    add(h, star(0.91, 0.181, 4, 0.53), GOLD, 0, 6, 5.84);
    jewel(h, 0, 6, 5.7, 0.344, CYAN);
  }
}
export const works = {
  pedestal_eclipse: ['', eclipse],
  lift_cab: ['', cab],
  lift_gate: ['', gate],
  lift_rail: ['', rail],
  forge: ['', forge],
  capsule_pit: ['', pit],
  capsule_pod: ['', pod],
  capsule_lid: ['', lid],
  stratum: ['', stratum],
  cave_lamp: ['', lamp],
  rope_stand: ['', stand],
  gift_shop: ['', shop],
};

function panel(g, x, y, z, w, h, t, c, b = 0.1, rx = 0) {
  const a = w / 2 - b / 2,
    l = h / 2 - b / 2;
  add(
    g,
    plate(
      [
        [-a + b, -l],
        [a - b, -l],
        [a, -l + b],
        [a, l - b],
        [a - b, l],
        [-a + b, l],
        [-a, l - b],
        [-a, -l + b],
      ],
      t - b,
      b / 2,
    ),
    c,
    x,
    y,
    z,
    rx,
  );
}
function forge(g) {
  panel(g, 0, 0.26, 0, 14, 9, 0.52, NIGHT, 0.41, H);
  panel(g, 0, 0.516, 0, 13.49, 8.47, 0.32, GOLD, 0.185, H);
  panel(g, 0, 0.676, 0, 13.21, 8.18, 0.21, BLUE, 0.14, H);
  const p = node(g, 0, 0, 0.37);
  add(
    p,
    lathe(
      [
        [0, 0.717],
        [2.31, 0.717],
        [2.33, 1.144],
        [1.24, 1.55],
        [0.9, 2.26],
        [1.56, 2.75],
        [0, 2.75],
      ],
      22,
    ),
    NIGHT,
  );
  rim(p, 2.29, 1.07, 0.109);
  rim(p, 1.08, 1.956, 0.14, CYAN);
  add(
    p,
    plate(
      [
        [-1.1, 2.41],
        [1.1, 2.41],
        [1.83, 2.9],
        [3.2, 3.61],
        [2, 3.56],
        [1.77, 3.81],
        [-1.77, 3.81],
        [-2, 3.56],
        [-3.2, 3.61],
        [-1.85, 2.9],
      ],
      2.49,
      0.086,
    ),
    NIGHT,
  );
  panel(p, 0, 3.87, 0, 3.84, 2.84, 0.26, GOLD, 0.13, H);
  dial(node(p, 0, 2.94, 1.43), 1.017, IVORY, NIGHT);
  round(p, 12, 1.788, (h) => jewel(h, 0, 1.31, 0, 0.198, SUN));
  for (const d of D) panel(g, d * 4.035, 7.1, -2.95, 2.294, 0.52, 0.63, GOLD, 0.146);
  const rear = node(g, 0, 7.1, -3.413, 0, PI);
  disc(rear, 2.99, 0, 0.123, BLUE);
  add(rear, star(2.53, 0.13, 8, 0.451), GOLD, 0, 0, 0.092);
  glint(rear, 0, 0, 0.181, 1.469, CYAN);
  const face = node(g, 0, 7.1, -2.942);
  dial(face, 3.417, NIGHT, IVORY, GOLD, false);
  const m = move(g, 'spin', 'z', 0.06, 0, 0, 7.1, -2.5);
  pointers(node(m, 0, 0, 0, 0, 0, 0, 3.3), CYAN, CYAN);
  add(m, star(0.689, 0.202, 4, 0.33), CYAN, 0, 0, 0.972);
  for (const d of D) {
    const h = node(g, 5.3 * d, 0, -2.6);
    add(
      h,
      lathe(
        [
          [0, 0.72],
          [1.306, 0.72],
          [1.18, 1.41],
          [0.916, 1.91],
          [0.905, 8.78],
          [1.09, 9.1],
          [0.81, 9.45],
          [0.7, 10.32],
          [0.98, 10.9],
          [0.984, 11.27],
          [0, 11.27],
        ],
        10,
      ),
      NIGHT,
    );
    for (const y of [1.36, 4.52, 7.1, 9.23, 11.19]) rim(h, y < 2 ? 1.21 : 1, y, 0.139, GOLD, 12, 4);
    round(h, 8, 0.92, (q) => {
      add(q, box(0.168, 4.895, 0.113), LAVA, 0, 4.38);
      jewel(q, 0, 10.12, -0.126, 0.16, CYAN, 3);
    });
    add(h, ball(0.691, 10), LAVA, 0, 11.17);
    line(
      h,
      [
        [d * 0.654, 6.54, 0],
        [d * 1.38, 6, 0],
        [d * 1.497, 3.22, 0.68],
        [d * 0.57, 2.456, 1.86],
        [0, 1.626, 2.25],
      ],
      0.206,
      CYAN,
      12,
      5,
    );
    add(h, cyl(0.399, 0.677, 0.936, 9), GOLD, 0, 1.235, 2.25);
    add(h, cyl(0.537, 0.532, 2.939, 10), GOLD, 0, 8, 1.37, H);
    const s = move(g, 'swing', 'z', 0.2, 0.55, d * 5.3, 8, 0.3, d > 0 ? 0 : PI);
    add(s, cyl(0.716, 0.716, 1.01, 14), SILVER, 0, 0, 0, H);
    add(s, star(0.523, 0.132), RUBY, 0, 0, 0.54);
    add(s, box(2.8, 0.54, 0.51), SILVER, -d * 1.317, 0.468, 0, 0, 0, -d * 0.36);
    const mallet = node(s, -d * 2.55, 0.98, 0, 0, 0, -d * 0.62);
    add(
      mallet,
      lathe(
        [
          [0, -1],
          [0.86, -1],
          [0.92, -0.71],
          [0.611, -0.344],
          [0.611, 0.41],
          [0.874, 0.617],
          [0.823, 0.973],
          [0, 0.973],
        ],
        12,
      ),
      SILVER,
    );
    rim(mallet, 0.642, 0, 0.154, RUBY, 12, 4);
    for (const y of [-0.752, 0.726]) rim(mallet, 0.87, y, 0.07, RUBY, 10, 4);
  }
  for (const c of [PANE, CYAN])
    line(
      g,
      [
        [-5.3, 8.85, -2.6],
        [-3.48, 10.35, -2.66],
        [0, 11.51, -2.63],
        [3.48, 10.35, -2.66],
        [5.3, 8.85, -2.6],
      ],
      c === PANE ? 0.366 : 0.176,
      c,
      18,
      6,
    );
  for (const x of [-3.7, 0, 3.7]) add(g, torus(0.389, 0.124, 10, 4), GOLD, x, x ? 10.163 : 11.5, -2.63, 0, H, Math.sign(x) * 0.754);
  const pot = node(g, -4.9, 0, 1.9);
  add(
    pot,
    lathe(
      [
        [0, 0.7],
        [1.18, 0.71],
        [1.042, 1.01],
        [0.7, 1.28],
        [1.32, 1.89],
        [1.492, 2.69],
        [1.25, 3.16],
        [1.53, 3.38],
        [1.54, 3.61],
        [1.24, 3.61],
        [1.1, 3.19],
        [0, 3.19],
      ],
      20,
    ),
    NIGHT,
  );
  for (const [r, y] of [
    [1.491, 3.48],
    [1.39, 2.18],
    [1, 0.926],
  ])
    rim(pot, r, y, 0.122, GOLD, 20);
  add(pot, cyl(1.23, 1.23, 0.216, 20), LAVA, 0, 3.349);
  const b = move(pot, 'bob', 'y', 0.16, 0.7, 0, 3.32, 0);
  round(b, 5, 0.662, (h, i) => dot(h, 0, 0.151 + (i % 2) * 0.18, 0, 0.206 + 0.083 * (i % 3), SUN));
  round(pot, 10, 1.468, (h) => jewel(h, 0, 2.751, 0, 0.216, LAVA, 1.88));
  const q = node(g, 4.9, 0.7, 2, 0, -0.35);
  for (const x of [-1, 1]) for (const z of [-0.78, 0.78]) add(q, cyl(0.133, 0.23, 0.85, 6), GOLD, x, 0.414, z);
  panel(q, 0, 0.851, 0, 3.11, 2.22, 0.35, NIGHT, 0.15, H);
  for (let i = 0; i < 5; i++)
    add(
      q,
      plate(
        [
          [-1.25, 0],
          [1.36, 0],
          [1.36, 0.485],
          [-1.25, 0.101],
        ],
        (i % 2 ? 1.6 : 2) - i * 0.039,
        0.045,
      ),
      i % 2 ? NIGHT : red,
      0,
      1 + i * 0.112,
      0,
      0,
      0,
      i * 0.075,
    );
  add(q, cyl(0.138, 0.341, 1.07, 10), GOLD, -1.58, 1.257, 0, 0, 0, H);
  const u = move(q, 'swing', 'z', 0.1, 0.55, -1.3, 1.25, 0);
  u.rotation.z = 0.42;
  panel(u, 1.417, 0.08, 0, 3.015, 2.226, 0.236, GOLD, 0.144, H);
  add(u, box(0.98, 0.21, 0.461), GOLD, 3.21, 0.05);
  add(u, star(0.76, 0.126), GOLD, 1.462, 0.247, 0, -H);
}
function pit(g) {
  for (const [r, R, y, Y, c] of [
    [4.51, 5.07, 0, 0.83, IVORY],
    [4.46, 5.143, 0.738, 0.964, BLUE],
    [3.26, 4.57, 0.062, 0.65, NIGHT],
    [2.56, 3.46, 0, 0.933, BLUE],
    [2.518, 2.71, 0.07, 1.074, GOLD],
  ])
    band(g, r, R, y, Y, c, 36);
  for (const [r, y] of [
    [5.048, 0.178],
    [5.075, 0.813],
    [3.45, 0.922],
  ])
    rim(g, r, y, 0.089, GOLD, 36, 4);
  round(g, 24, 3.06, (h, i) => {
    add(h, octa(0.124), i % 6 ? IVORY : SUN, 0, 0.962, 0, 0, 0, 0, 1, 0.521, i % 2 ? 1.178 : 2.51);
    jewel(h, 0, 0.517, 2.005, 0.222, GOLD);
    jewel(h, 0, 0.517, 2.125, 0.14, i % 3 ? CYAN : RUBY);
  });
  round(g, 24, 3.977, (h, i) => {
    const f = node(h, 0, 0.985, 0, 0.53, 0, i);
    add(h, rock(0.467, 0), K.EMERALD, 0, 0.766, 0, 0, 0, 0, 1.28, 0.831, 1);
    round(f, 5, 0.232, (q) => add(q, rock(0.191, 0), [red, PINK, IVORY, VIOLET][i % 4], 0, 0.06, 0, -0.26, 0, 0, 1, 0.637, 1.484));
    dot(f, 0, 0.16, 0, 0.177, SUN);
  });
  round(
    g,
    4,
    4.799,
    (h) => {
      add(
        h,
        lathe(
          [
            [0.41, 0.888],
            [0.42, 1.09],
            [0.23, 1.24],
            [0, 1.28],
          ],
          10,
        ),
        GOLD,
      );
      add(h, cut(0.377), CYAN, 0, 1.402);
    },
    PI / 4,
  );
  const q = node(g, 0, 0.978, -3.39, 0, -H);
  add(
    q,
    plate(
      [
        [-1.01, -0.084],
        [0.824, -0.084],
        [-0.879, 0.971],
      ],
      0.211,
      0.028,
    ),
    GOLD,
  );
  add(
    q,
    plate(
      [
        [-0.719, 0.095],
        [0.184, 0.095],
        [-0.678, 0.611],
      ],
      0.29,
    ),
    BLUE,
  );
}
function pod(g) {
  add(
    g,
    lathe(
      [
        [0, 0],
        [0.609, 0.081],
        [1.49, 0.708],
        [1.939, 1.314],
        [2.074, 2.42],
        [2.046, 3.074],
        [1.824, 3.947],
        [1.5, 3.947],
        [1.73, 2.68],
        [1.59, 1.39],
        [0, 1.12],
      ],
      32,
    ),
    aqua,
  );
  add(
    g,
    lathe(
      [
        [0, 1.154],
        [1.57, 1.396],
        [1.695, 2.68],
        [1.471, 3.956],
        [1.359, 3.956],
        [1.57, 2.727],
        [1.435, 1.48],
        [0, 1.28],
      ],
      24,
    ),
    purple,
  );
  add(g, cyl(1.319, 1.354, 0.22, 20), SUN, 0, 1.366);
  band(g, 1.446, 1.92, 3.73, 4, GOLD);
  for (const [r, y] of [
    [1.695, 1.036],
    [1.954, 1.449],
    [1.947, 3.739],
  ])
    rim(g, r, y, 0.103);
  round(g, 12, 0, (h, i) => {
    jewel(h, 0, 3.866, 1.932, 0.093, SUN);
    if (i > 1 && i < 11) {
      line(
        h,
        [
          [0, 1.44, 1.923],
          [0, 2.61, 2.074],
          [0, 3.714, 1.9],
        ],
        0.068,
        GOLD,
        6,
      );
      jewel(h, 0, 2.6, 2.041, 0.212, GOLD, 2.33);
      jewel(h, 0, 2.6, 2.137, 0.124, CYAN);
    }
  });
  round(
    g,
    4,
    0,
    (h) => {
      add(
        h,
        plate(
          [
            [1.23, 0.572],
            [1.831, 1.44],
            [2.281, 0.606],
            [2.251, 0.055],
            [1.881, 0.055],
          ],
          0.286,
          0.052,
        ),
        GOLD,
        0,
        0,
        0,
        0,
        -H,
      );
      jewel(h, 0, 0.44, 2.21, 0.157, RUBY);
    },
    PI / 4,
  );
  for (const d of D) {
    add(g, torus(0.456, 0.104, 16, 5, PI), GOLD, d * 2.001, 2.958, 0, 0, 0, -d * H);
    for (const y of [2.502, 3.414]) dot(g, d * 2.007, y, 0, 0.18, GOLD);
  }
  const q = node(g, 0, 2.563, 2.012, -0.079);
  disc(q, 1.131, 0, 0.4, GOLD);
  disc(q, 0.978, 0.166, 0.182, NIGHT);
  add(q, torus(1.021, 0.14, 28, 6), GOLD, 0, 0, 0.191);
  around(12, (a) => dot(q, sin(a) * 1.032, cos(a) * 1.032, 0.311, 0.076, SUN));
  const insert = node(q, 0, 0, 0.334, 0, 0, 0, 0.836);
  insert.scale.z = 0.289;
  sand(insert, 0.896);
  add(q, ball(0.93, 16), PANE, 0, 0, 0.204, 0, 0, 0, 1, 1, 0.403);
}
function lid(g) {
  add(
    g,
    lathe(
      [
        [1.854, 4.17],
        [1.743, 4.59],
        [1.414, 5.076],
        [0.919, 5.458],
        [0.331, 5.676],
        [0, 5.686],
        [0, 5.414],
        [0.79, 5.185],
        [1.299, 4.817],
        [1.48, 4.127],
        [1.854, 4.17],
      ],
      32,
    ),
    aqua,
  );
  add(
    g,
    lathe(
      [
        [1.419, 4.152],
        [1.28, 4.782],
        [0.821, 5.119],
        [0, 5.397],
        [0, 5.145],
        [1.162, 4.63],
        [1.31, 4.131],
        [1.419, 4.152],
      ],
      24,
    ),
    purple,
  );
  band(g, 1.392, 1.918, 4.02, 4.277, GOLD);
  rim(g, 1.807, 4.343, 0.094);
  round(g, 12, 0, (h, i) => {
    jewel(h, 0, 4.147, 1.914, 0.091, SUN);
    line(
      h,
      [
        [0, 4.32, 1.799],
        [0, 4.89, 1.572],
        [0, 5.31, 1.142],
        [0, 5.64, 0.429],
      ],
      0.075,
      GOLD,
      7,
    );
    const q = node(h, 0, 4.806, 1.623, -0.602);
    if (!(i % 3)) {
      disc(q, 0.332, 0, 0.157, BLUE, 12);
      add(q, star(0.252, 0.077), SUN, 0, 0, 0.105);
    } else jewel(q, 0, 0, 0, 0.182, ICE);
  });
  add(
    g,
    lathe(
      [
        [0, 5.424],
        [0.76, 5.573],
        [0.686, 5.722],
        [0.383, 5.76],
        [0, 5.752],
      ],
      16,
    ),
    GOLD,
  );
  add(g, cut(0.44, 10), RUBY, 0, 5.755);
}

// I due estremi di ciascuna vena coincidono con il pannello successivo.
function stratum(g) {
  const colors = [paint('47279B'), ERA, paint('7350CC'), paint('FF9453'), ERA, paint('963883'), paint('E75C44')];
  const rnd = K.seeded(31);
  const height = (k, u) =>
    k === 0 || k === 7 ? (k * 30) / 7 : (k * 30) / 7 + 0.77 * sin(TAU * (u + 0.23 * k)) + 0.51 * cos(TAU * (2 * u + k * 0.138));
  faces(g, colors[0], [
    [
      [-14, 0, 0],
      [-14, 30, 0],
      [14, 30, 0],
      [14, 0, 0],
    ],
  ]);
  for (let k = 0; k < 7; k++) {
    const q = [],
      cols = [];
    for (let j = 0; j <= 14; j++) {
      const x = 2 * j - 14,
        u = j / 14,
        y = height(k, u),
        top = height(k + 1, u),
        z = [2.51, 1.957, 2.41, 2.12, 2.33, 2.12, 2.62][k];
      const noise = () => (j === 0 || j === 14 ? 0 : rnd() - 0.5);
      cols.push([
        [x, y, 0],
        [x, y, 1.6],
        [x, y + 0.56 + noise() * 0.8, z + noise()],
        [x, (top + y) * 0.5 + noise(), z + 0.276 + noise()],
        [x, top - 0.461 + noise() * 0.56, z + noise()],
        [x, top, 1.6],
        [x, top, 0],
      ]);
    }
    for (let i = 0; i < 14; i++)
      for (let j = 0; j < 6; j++)
        if ((j !== 0 && j !== 5) || (j === 0 && !k) || (j === 5 && k === 6))
          q.push([cols[i][j], cols[i + 1][j], cols[i + 1][j + 1], cols[i][j + 1]]);
    for (const i of [0, 14])
      for (let j = 1; j < 5; j++) {
        const a = cols[i][j],
          b = cols[i][j + 1],
          side = [[a[0], a[1], 0], a, b, [b[0], b[1], 0]];
        q.push(i ? side.reverse() : side);
      }
    faces(g, colors[k], q);
  }
  // Ammonite, impronte e scheletro di un pesce vela.
  const shell = node(g, -7.65, 15.4, 2.56, 0, 0, -0.362);
  const spiral = (u) => [cos(10 * u) * (2.756 - 2.605 * u), sin(10 * u) * (2.756 - 2.605 * u), 0.17];
  add(
    shell,
    horn(
      Array.from({ length: 26 }, (_, i) => spiral(i / 25)),
      (u) => 0.748 - 0.619 * u,
      30,
      6,
    ),
    IVORY,
  );
  for (let i = 0; i < 13; i++) {
    const u = i / 19;
    add(shell, rock(0.8 - 0.62 * u, 0), GOLD, ...spiral(u), 0, 0, 10 * u, 1.01, 0.22, 1.023);
  }
  const f = node(g, 4.66, 10.51, 2.83, 0, 0, 0.158);
  add(
    f,
    plate(
      [
        [-5, 0],
        [-4.12, 1.15],
        [-2.63, 1.35],
        [-1.97, 0.33],
        [-2.24, -0.93],
        [-3.86, -0.908],
      ],
      1.12,
      0.102,
    ),
    IVORY,
  );
  dot(f, -3.48, 0.519, 0.612, 0.45, NIGHT);
  dot(f, -3.55, 0.63, 0.968, 0.127, IVORY);
  line(
    f,
    [
      [-4.858, -0.183, 0.648],
      [-4.153, -0.349, 0.648],
      [-3.59, -0.22, 0.648],
    ],
    0.083,
    NIGHT,
    4,
  );
  line(
    f,
    [
      [-2.56, 0, 0],
      [0.32, 0.218, 0],
      [4.58, 0, 0],
    ],
    0.254,
    IVORY,
    8,
  );
  for (const d of D) {
    add(
      f,
      plate(
        [
          [3.791, 0],
          [5.894, -1.716],
          [5.528, -0.262],
          [4.81, 0.183],
        ],
        0.77,
      ),
      IVORY,
      0,
      0,
      d * 0.061,
      d < 0 ? PI : 0,
    );
    for (let i = 0; i < 6; i++) {
      const x = -1.61 + i * 0.908,
        l = 1.595 - 0.064 * (i - 1) ** 2;
      line(
        f,
        [
          [x, 0.132, 0],
          [x + 0.189, d * l * 0.7 + 0.13, 0.195],
          [x + 0.629, d * l + 0.158, 0.11],
        ],
        0.154,
        IVORY,
        3,
        4,
      );
    }
  }
  for (const [x, y, a] of [
    [-10, 24, -0.31],
    [-5.37, 26, 0.23],
    [0.21, 24.64, -0.46],
  ]) {
    const h = node(g, x, y, 2.865, 0, 0, a);
    add(h, rock(1.01, 1), NIGHT, 0, 0, 0, 0, 0, 0, 1.32, 0.896, 1.02);
    for (let j = -1; j <= 1; j++) add(h, rock(0.6, 0), NIGHT, j * 1.026, 1.141 + 0.46 * cos(j * 1.43), 0, 0, 0, -j * 0.4, 0.86, 1.57, 1.704);
  }
  for (const [x, y, a] of [
    [-10.37, 5.42, 0.39],
    [10.06, 19.17, -0.354],
    [1.03, 15.645, 0.231],
    [-1.634, 3.36, -0.452],
  ]) {
    const q = node(g, x, y, 1.791, 0.617, 0, a);
    for (let i = -1; i <= 1; i++) add(q, crystal(i ? 0.583 : 0.821, i ? 2.079 : 3.252, 5), i ? ICE : CYAN, 0.576 * i, 0, 0, 0, 0.41, -i * 0.631);
  }
  const watch = node(g, 6.375, 24.484, 2.381, 0, 0, -0.34);
  dial(watch, 2.56, NIGHT, IVORY);
  add(watch, torus(0.632, 0.199, 12, 4), GOLD, 0, 3);
  for (const [x, y] of [
    [-2.3, 19.221],
    [10.238, 4.56],
  ]) {
    const h = node(g, x, y, 2.43, 0, 0, x * 0.164);
    add(
      h,
      lathe(
        [
          [0, -1.77],
          [0.736, -1.721],
          [1.28, -0.19],
          [1.174, 0.534],
          [0.583, 1.066],
          [0.588, 1.52],
          [0.846, 1.641],
          [0.846, 1.868],
          [0, 1.868],
        ],
        10,
      ),
      red,
    );
    for (const d of D) add(h, torus(0.531, 0.129, 8, 4), GOLD, d * 1.012, 0.915, 0);
    rim(h, 1.254, 0, 0.133, GOLD, 10, 4);
    rim(h, 0.82, 1.796, 0.126, GOLD, 10, 4);
    jewel(h, 0, 0, 1.242, 0.354, ICE);
  }
}
function lamp(g) {
  add(
    g,
    lathe(
      [
        [0, -0.54],
        [0.44, -0.533],
        [0.612, -0.32],
        [1.29, -0.283],
        [1.413, 0],
        [0, 0],
      ],
      20,
    ),
    GOLD,
  );
  round(g, 10, 1.096, (h) => jewel(h, 0, -0.293, 0, 0.151, SUN));
  for (let i = 0; i < 4; i++) add(g, torus(0.209, 0.063, 9, 4), GOLD, 0, -0.622 - i * 0.314, 0, 0, H * (i % 2));
  add(
    g,
    lathe(
      [
        [0, -2.48],
        [1.074, -2.48],
        [0.943, -2.204],
        [0.466, -1.95],
        [0.269, -1.607],
        [0, -1.607],
      ],
      16,
    ),
    BLUE,
  );
  rim(g, 1.014, -2.406, 0.119);
  rim(g, 0.317, -1.78, 0.085, GOLD, 16);
  add(
    g,
    flat(
      lathe(
        [
          [0, -5.56],
          [0.865, -4.27],
          [1.068, -3.042],
          [0.777, -2.415],
          [0, -2.3],
        ],
        10,
      ),
    ),
    ERA,
  );
  round(g, 5, 0, (h) => {
    line(
      h,
      [
        [0, -2.404, 0.921],
        [0, -3.167, 1.214],
        [0, -4.3, 0.946],
        [0, -5.43, 0.145],
      ],
      0.071,
      GOLD,
      7,
    );
    glint(h, 0, -3.388, 1.143, 0.294, SUN);
  });
  jewel(g, 0, -5.582, 0, 0.2, LIGHT, 1.581);
  const m = move(g, 'spin', 'y', 0.05, 0, 0, -3.1, 0);
  rim(m, 2.15, 0, 0.09, GOLD, 36);
  round(
    m,
    6,
    2.15,
    (h, i) => {
      add(
        h,
        lathe(
          [
            [0, -0.175],
            [0.286, -0.175],
            [0.265, 0.142],
            [0, 0.518],
          ],
          8,
        ),
        GOLD,
      );
      add(h, crystal(0.264, i % 2 ? 1.032 : 1.444, 6), i % 2 ? LIGHT : ERA, 0, -0.11, 0, PI);
      add(h, star(0.213, 0.099), GOLD, 0, 0.533);
    },
    H,
  );
  const n = move(g, 'spin', 'y', -0.08, 0, 0, -4.2, 0);
  n.rotation.x = 0.2;
  rim(n, 1.57, 0, 0.054, LIGHT, 30, 4);
  round(n, 6, 1.57, (h) => jewel(h, 0, 0, 0, 0.161, LIGHT));
}
function stand(g) {
  for (const d of D) {
    const h = node(g, d * 2.82);
    add(
      h,
      lathe(
        [
          [0, 0],
          [0.68, 0],
          [0.657, 0.157],
          [0.278, 0.318],
          [0.148, 0.68],
          [0.144, 2.64],
          [0.304, 2.77],
          [0.268, 3.052],
          [0, 3.167],
        ],
        8,
      ),
      GOLD,
    );

    add(h, cyl(0.158, 0.168, 1.648, 8), BLUE, 0, 1.756);
    add(h, cut(0.36, 8), CYAN, 0, 3.414);
    for (const y of [0.911, 2.47]) add(h, cyl(0.19, 0.183, 0.121, 8), GOLD, 0, y);
    add(h, cyl(0.22, 0.182, 0.47, 7), GOLD, -d * 0.333, 2.68, 0, 0, 0, -d * 1.025);
  }
  line(
    g,
    [
      [-2.598, 2.816, 0],
      [-1.522, 2.121, 0],
      [0, 1.783, 0],
      [1.522, 2.121, 0],
      [2.598, 2.816, 0],
    ],
    0.202,
    red,
    12,
    7,
  );
  for (const d of D) glint(node(g, 0, 1.735, d * 0.193, 0, d > 0 ? 0 : PI), 0, 0, 0, 0.261, GOLD);
}

function shop(g) {
  const rose = paint('FF66AE');
  panel(g, 0, 0.192, 0, 12, 6, 0.384, NIGHT, 0.226, H);
  panel(g, 0, 1.537, 1.592, 10.72, 2.484, 1.817, BLUE, 0.175);
  panel(g, 0, 2.994, 1.61, 11.691, 2.648, 0.44, GOLD, 0.231, H);
  panel(g, 0, 3.174, 1.61, 11.47, 2.483, 0.229, IVORY, 0.128, H);
  for (let i = -2; i <= 2; i++) {
    const h = node(g, i * 2.04, 1.55, 2.5);
    panel(h, 0, 0, 0, 1.905, 2, 0.186, GOLD, 0.136);
    panel(h, 0, 0, 0.114, 1.682, 1.787, 0.156, i % 2 ? IVORY : NIGHT, 0.115);
    add(h, star(0.688, 0.14, 4, 0.4), i % 2 ? red : CYAN, 0, 0, 0.205);
  }
  panel(g, 0, 3.617, -2.31, 10.901, 6.681, 0.462, NIGHT, 0.17);
  for (const d of D) {
    for (const z of [-2.414, 2.45]) {
      const top = z < 0 ? 8.794 : 7.728;
      add(g, cyl(0.169, 0.228, top - 0.35, 10), GOLD, d * 5.454, (top + 0.35) / 2, z);
      for (const y of [3.454, top - 0.436]) dot(g, d * 5.454, y, z, 0.318, GOLD);
    }
    add(g, cyl(0.158, 0.158, 6.036, 8), GOLD, d * 5.454, 8.103, 0.26, H + 0.212);
  }
  for (const y of [3.4, 5.149]) {
    panel(g, 0, y, -1.517, 10.704, 1.434, 0.196, GOLD, 0.091, H);
  }
  for (let i = -5; i <= 5; i++) {
    const x = i * 1.09,
      c = i % 2 ? red : IVORY;
    const at = (u, j) => [x + u * 0.545, 8.853 - 1.305 * sin((j * H) / 6), -2.741 + (5.884 * j) / 6];
    canvas(
      g,
      c,
      Array.from({ length: 6 }, (_, j) => [at(-1, j), at(-1, j + 1), at(1, j + 1), at(1, j)]),
    );
    const h = node(g, x, 7.57, 3.16);
    add(
      h,
      plate(
        [
          [-0.536, 0.035],
          [-0.532, -0.532],
          [-0.31, -0.867],
          [0, -1.019],
          [0.309, -0.867],
          [0.534, -0.532],
          [0.535, 0.035],
        ],
        0.158,
      ),
      c,
    );
    glint(h, 0, -0.521, 0.092, 0.254, i % 2 ? IVORY : red);
    dot(h, 0, -1.042, 0, 0.115, GOLD);
  }
  for (const [y, z] of [
    [7.579, 3.121],
    [8.81, -2.739],
  ]) {
    add(g, cyl(0.134, 0.134, 12.076, 8), GOLD, 0, y, z, 0, 0, H);
    for (const d of D) dot(g, d * 6, y, z, 0.279, GOLD);
  }
  const gift = (h, c) => {
    add(h, box(1.244, 0.91, 0.946), c, 0, 0.47);
    add(h, box(1.34, 0.216, 1.033), c, 0, 0.928);
    add(h, box(0.216, 1.058, 1.107), GOLD, 0, 0.534);
    for (const d of D) add(h, torus(0.206, 0.074, 7, 3), GOLD, d * 0.239, 1.174, 0, 0, 0, d * 0.44, 1.261, 0.761, 1);
  };
  const sign = node(g, 0, 8.282, 2.659);
  panel(sign, 0, 0, 0, 5.26, 1.874, 0.478, GOLD, 0.306);
  panel(sign, 0, 0, 0.214, 4.934, 1.605, 0.286, NIGHT, 0.186);
  for (const d of D) {
    add(sign, star(0.555, 0.146), SUN, d * 1.609, 0, 0.371);
    for (let i = -4; i <= 4; i++) dot(sign, 0.517 * i, d * 0.82, 0.181, 0.088, SUN);
  }
  gift(node(sign, 0, -0.692, 0.37, 0, 0, 0, 0.819), rose);
  const back = node(g, 0, 4.298, -2.56, 0, PI);
  back.scale.z = 0.48;
  wings(node(back, 0, 0, 0.229), 2.106);
  dial(back, 1.809, IVORY, NIGHT);
  for (const d of D) for (const y of [1.223, 4.42, 6.03]) glint(back, d * 4.462, y - 4.298, 0, 0.451, SUN);
  const toy = (x, y, z, c, s = 1) => {
    const h = node(g, x, y, z, 0, -x * 0.067, 0, s);
    add(h, ball(0.376, 7), c, 0, 0.367);
    add(h, ball(0.466, 9), c, 0, 0.982, 0, 0, 0, 0, 1, 0.92, 0.86);
    for (const d of D) {
      dot(h, d * 0.313, 1.297, 0, 0.207, c);
      dot(h, d * 0.184, 1.036, 0.36, 0.079, NIGHT);
      dot(h, d * 0.293, 0.154, 0.17, 0.181, c);
      dot(h, d * 0.401, 0.534, 0.138, 0.158, c);
    }
    dot(h, 0, 0.908, 0.37, 0.15, IVORY);
    dot(h, 0, 0.942, 0.505, 0.06, NIGHT);
    glint(h, 0, 0.411, 0.379, 0.186, IVORY);
  };
  const t = 3.28;
  toy(-4.29, t, 1.924, rose, 1.316);
  toy(-2.754, t, 1.906, aqua, 1.112);
  for (let i = -3; i <= 3; i++) {
    gift(node(g, i * 1.418, 3.48, -1.414, 0, i * 0.067, 0, 0.88), [aqua, rose, BLUE, red][(i + 3) % 4]);
    if (i % 2) toy(i * 1.398, 5.242, -1.52, i < 0 ? BLUE : rose, 0.895);
    else sand(node(g, i * 1.398, 5.824, -1.524), 0.634);
  }
  sand(node(g, 4.268, t + 0.913, 1.941), 0.975);
  gift(node(g, 2.577, t, 1.816, 0, -0.168), red);
  const h = node(g, 0, t, 1.723);
  panel(h, 0, 0.435, 0, 2.042, 0.862, 1.416, red, 0.15);
  panel(h, 0, 1.243, -0.348, 1.785, 1.081, 0.669, GOLD, 0.162);
  panel(h, 0, 1.294, -0.011, 1.427, 0.698, 0.157, NIGHT, 0.116);
  for (let i = -1; i <= 1; i++) jewel(h, 0.386 * i, 1.298, 0.108, 0.146, CYAN);
  for (let i = -2; i <= 2; i++) for (const z of [0.206, 0.489]) add(h, box(0.227, 0.143, 0.187), i === 2 ? SUN : IVORY, i * 0.323, 0.918, z);
  add(h, box(1.62, 0.393, 0.156), GOLD, 0, 0.44, 0.677);
  dot(h, 0, 0.44, 0.792, 0.131, NIGHT);
}
