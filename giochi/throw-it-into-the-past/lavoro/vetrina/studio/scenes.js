import { THREE, model, put, stage, shot, explorer, portal, layers, world, outdoors } from '/ic/studio.js';
const P = Math.PI, group = (s, ...a) => (a.forEach(o => s.add(o)), s);
export const scenes = {
  // 1: l'esploratore che lancia la corona nel Portale
  async icona1(N = 1536) {
    const k = layers(N, N); k.sky(['#7be9ff', '#5a5cf0', '#3a1ea8'], '#1d0b5e', .5, .42, .8); k.rays(.5, .4, 18, '#bff6ff', .35);
    const back = stage({ power: 2.4 }); const gate = await portal(11.4, .3); group(back, put(gate, { r: [0, -.12, .04] })); const b = shot(back, N, N, [0, 0, 15], [0, -.55, 0], 45);
    k.draw(b); k.bloom(b, .02, .55); k.glow(.5, .43, .34, 'rgba(150,240,255,.75)');
    const front = stage({ from: [-3, 6, 7] }), kid = explorer({ armR: [.1, 0, 2.35], armL: [-.5, .1, -.95], legL: [-.5, 0, -.12], legR: [.35, 0, .1], head: [-.1, -.16, .1], body: [.04, .22, .1] }); put(kid, { p: [-1.05, -4.3, 0], s: 1.42 });
    const crown = await model('crown', 'crown', 'base', 2.75, { p: [2.35, 2.55, 1.2], r: [.34, -.3, -.26] }); group(front, kid, crown);
    const f = shot(front, N, N, [0, .2, 13], [0, -.1, 0], 43); k.shadow(f, .012, .022, .02); k.outline(f, .0085, '#fff'); k.draw(f); k.bloom(f, .012, .22, 'brightness(.8) contrast(1.9)');
    k.spark(.86, .13, .055); k.spark(.62, .1, .03, '#fff3b0', .3); k.spark(.9, .36, .026, '#aef6ff'); k.spark(.14, .3, .03, '#ffc9f4'); k.vignette(.42); return k.c;
  },
  // 2: nuovo → antichissimo: lo stesso draghetto, prima e dopo il viaggio
  async icona2(N = 1536) {
    const k = layers(N, N), x = k.x; const half = (side, a, b) => { x.save(); x.beginPath(); const t = .07 * N; if (side < 0) { x.moveTo(0, 0); x.lineTo(N / 2 + t, 0); x.lineTo(N / 2 - t, N); x.lineTo(0, N); } else { x.moveTo(N, 0); x.lineTo(N / 2 + t, 0); x.lineTo(N / 2 - t, N); x.lineTo(N, N); } x.clip(); };
    half(-1); k.sky(['#a8f7ff', '#29b7f2'], '#1467d8', .26, .5, .55); k.rays(.26, .52, 14, '#ffffff', .3); x.restore(); half(1); k.sky(['#ffd76a', '#ff6a2a', '#c2184f'], '#4a0c4c', .74, .5, .6); k.rays(.74, .52, 14, '#fff0a8', .4, .1); x.restore();
    const s1 = stage(), s2 = stage({ key: '#ffe0b0', rim: '#ffb02e', rim2: '#ff3b6a' }); group(s1, await model('dragon', 'dragon', 'base', 3.7, { p: [-2.25, -.75, 0], r: [0, .3, .04] })); group(s2, await model('dragon', 'dragon', 'lava', 5.7, { p: [1.42, .15, 0], r: [0, -.28, -.03] }));
    for (const [s, sd] of [[s1, -1], [s2, 1]]) { const f = shot(s, N, N, [0, .6, 13], [0, 0, 0], 32); x.save(); half(sd); x.restore(); k.shadow(f, .01, .02, .018); k.outline(f, .008, '#fff'); k.draw(f); k.bloom(f, .012, .25, 'brightness(.8) contrast(1.8)'); if (sd < 0) { } }
    x.save(); x.beginPath(); const t = .07 * N, w = .012 * N; x.moveTo(N / 2 + t - w, 0); x.lineTo(N / 2 + t + w, 0); x.lineTo(N / 2 - t + w, N); x.lineTo(N / 2 - t - w, N); x.closePath(); x.restore();
    arrow(k, .47, .87, .085); k.vignette(.35); return k.c;
  },
  // 3: il draghetto dello spazio che esce dal Portale verso chi guarda
  async icona3(N = 1536) {
    const k = layers(N, N); k.sky(['#ffe98a', '#ff9a3d', '#e8306f'], '#54107a', .5, .5, .78); k.rays(.5, .5, 20, '#fff6c0', .5);
    const back = stage({ rim: '#ffd04a' }); group(back, put(await portal(12.6, .9), { r: [0, .1, -.12] })); const b = shot(back, N, N, [0, 0, 15], [0, 0, 0], 45); k.draw(b); k.bloom(b, .02, .5); k.glow(.5, .52, .36, 'rgba(120,235,255,.85)');
    const front = stage({ from: [2, 5, 8], rim: '#6ff0ff' }), pet = await model('dragon', 'dragon', 'pharaoh', 8.6, { p: [0, -.55, 0], r: [.12, -.2, .05] }); group(front, pet); const f = shot(front, N, N, [0, .9, 13], [0, .1, 0], 38);
    k.shadow(f, 0, .025, .025); k.outline(f, .0085, '#fff'); k.draw(f); k.bloom(f, .012, .22, 'brightness(.8) contrast(1.9)'); k.spark(.13, .16, .05); k.spark(.88, .2, .038, '#fff3b0', .2); k.spark(.9, .74, .028); k.spark(.1, .66, .024, '#aef6ff'); k.vignette(.4, '70,8,60'); return k.c;
  },


  async lancio(W = 1920, H = W * 9 / 16) {
    const k = layers(W, H); k.sky(['#c9f4ff', '#5cc4ff'], '#1f7df0', .6, .6, .8); k.glow(.62, .36, .4, 'rgba(255,246,200,.55)');
    const w = await world('guard', ['mondo'], hide), s = outdoors(w, { at: [0, 0, 90] }); const b = shot(s, W, H, [0, 15, 134], [-9, 55, 0], 57); k.draw(b, { filter: 'saturate(1.12)' }); k.bloom(b, .012, .2, 'brightness(.75) contrast(1.9)');
    const c = [.565, .4]; k.glow(...c, .15, 'rgba(150,235,255,.7)');
    const front = stage({ from: [-3, 6, 7], rim: '#7fe6ff' }), kid = explorer({ armR: [.1, 0, 2.2], armL: [-.7, .1, -1.05], legL: [-.7, 0, -.16], legR: [.5, 0, .14], head: [-.08, .3, .1], body: [.02, .5, .13] }); put(kid, { p: [-3.7, -2.65, 0], s: 1.12 }); group(front, kid);
    const crown = await model('crown', 'crown', 'base', 1.75, { p: [1.05, 1.75, .6], r: [.34, -.35, -.34] }); group(front, crown);
    trail(k, [[.4, .46], [.44, .36], [.5, .29], [.56, .29]], .075);
    const f = shot(front, W, H, [0, .2, 13], [0, 0, 0], 40); k.shadow(f, .008, .02, .012); k.outline(f, .0036, '#fff'); k.draw(f); k.bloom(f, .008, .2, 'brightness(.8) contrast(1.9)');
    k.spark(.655, .2, .022); k.spark(.47, .2, .016, '#fff3b0', .3); k.spark(.68, .5, .013, '#aef6ff'); k.vignette(.3); k.text('THROW IT', .79, .66, .15, { rot: -.05 }); k.text('INTO THE PAST!', .765, .8, .115, { rot: -.05, fill: ['#fff6b0', '#ffb01f'] }); return k.c;
  },
  async epoche(W = 1920, H = W * 9 / 16) {
    const k = layers(W, H), x = k.x, set = [['base', ['#b8f8ff', '#2bb8f4'], '#1467d8', 3.3], ['pirate', ['#9effe0', '#16b8a8'], '#0b5a86', 3.9], ['pharaoh', ['#fff2a0', '#ffb01f'], '#c4501a', 4.5], ['lava', ['#ffb45a', '#f0432a'], '#5c0c3c', 5.1]], t = .035 * W; let i = 0;
    for (const [key, inner, outer, h] of set) { const a = [0, .22, .45, .7][i], z = [.22, .45, .7, 1][i], cx = (a + z) / 2; x.save(); x.beginPath(); x.moveTo(a * W + (i ? t : 0), 0); x.lineTo(z * W + (i < 3 ? t : 0), 0); x.lineTo(z * W - (i < 3 ? t : 0), H); x.lineTo(a * W - (i ? t : 0), H); x.clip(); k.sky(inner, outer, cx, .6, .3); k.rays(cx, .6, 16, '#ffffff', .28, i * .3); x.restore(); if (i) { x.save(); x.strokeStyle = '#ffffff'; x.lineWidth = .007 * W; x.beginPath(); x.moveTo(a * W + t, -9); x.lineTo(a * W - t, H + 9); x.stroke(); x.restore(); }
      const s = stage(), wide = 13 * Math.tan(20 * Math.PI / 180) * 2 * 16 / 9; group(s, await model('dragon', 'dragon', key, h, { p: [(cx - .5) * wide, -3.95 + h / 2, 0], r: [0, (.5 - cx) * .75, 0] })); const f = shot(s, W, H, [0, .9, 13], [0, 0, 0], 40); k.shadow(f, .006, .014, .012); k.outline(f, .0036, '#fff'); k.draw(f); k.bloom(f, .008, .2, 'brightness(.8) contrast(1.9)'); i++; }
    arrow(k, .215, .8, .042); k.vignette(.28); k.text('WHAT WILL IT BECOME?', .5, .13, .15, { rot: -.015 }); return k.c;
  },
  async compagni(W = 1920, H = W * 9 / 16) {
    const k = layers(W, H); k.sky(['#c9f4ff', '#5cc4ff'], '#1f7df0', .5, .7, .8); const w = await world('guard', ['mondo'], hide), s = outdoors(w, { at: [0, 0, 90] }); const b = shot(s, W, H, [0, 12, 232], [0, 40, 0], 52); k.draw(b, { blur: .0016, filter: 'saturate(1.1)' }); k.rays(.5, .52, 22, '#fff3b8', .3);
    const f1 = stage(), f2 = stage(), P = (key, h, x, y, r = 0) => model(/kitsune|seahorse|salamander|hologato|boltpup|martian|eternal/.test(key) ? 'friends2' : 'friends', /kitsune|seahorse|salamander|hologato|boltpup|martian|eternal/.test(key) ? 'friends2' : 'friends', 'pal_' + key, h, { p: [x, y, 0], r: [0, r, 0] });
    group(f1, await P('mammoth', 3.3, -5.6, -.7, .4), await P('raptor', 3.2, -2.75, -.35, .25), await P('eternal', 3.6, .1, .55, .1), await P('hologato', 3.3, 3.0, -.3, -.25), await P('martian', 3.1, 5.8, -.45, -.4)); group(f2, await P('parrot', 3.0, -4.35, -2.9, .35), await P('kitsune', 3.3, -1.4, -2.75, .15), await P('boltpup', 3.2, 1.75, -2.85, -.1), await P('salamander', 2.7, 4.95, -2.95, -.3));
    for (const s of [f1, f2]) { const f = shot(s, W, H, [0, .9, 13], [0, 0, 0], 40); k.shadow(f, .004, .014, .012); k.outline(f, .0036, '#fff'); k.draw(f); k.bloom(f, .008, .18, 'brightness(.8) contrast(1.9)'); }
    k.vignette(.28); k.text('HATCH CREATURES', .5, .115, .145); k.text('FROM EVERY AGE!', .5, .25, .1, { fill: ['#fff6b0', '#ffb01f'] }); return k.c;
  },
  async guardiano(W = 1920, H = W * 9 / 16) {
    const k = layers(W, H); k.sky(['#ffd0f4', '#a86bff'], '#3a1ea8', .5, .4, .8); const w = await world('guard', ['mondo', 'z13_6'], hide), s = outdoors(w, { at: [0, 0, 60], sky: '#b58bff' }); const c = [.5, .42]; k.rays(...c, 24, '#ffe9ff', .35);
    const b = shot(s, W, H, [0, 15, 134], [0, 58, 0], 54); k.draw(b, { filter: 'saturate(1.15) contrast(1.04)' }); k.bloom(b, .012, .2, 'brightness(.75) contrast(1.9)');
    const front = stage({ from: [-3, 6, 7], rim: '#b48bff' }), kid = explorer({ armR: [.2, 0, 2.3], armL: [-.6, .1, -1], legL: [-.5, 0, -.14], legR: [.4, 0, .12], head: [-.06, .35, .06], body: [.02, .55, .1] }); put(kid, { p: [-5.3, -3.9, 0], s: .95 }); group(front, kid, await model('sword', 'sword', 'base', 2.9, { p: [-2.0, .35, .6], r: [.2, .3, -.75] }), await model('hourglass', 'hourglass', 'base', 2.0, { p: [2.7, -1.75, .4], r: [.2, -.4, .4] }), await model('genie', 'genie', 'base', 1.7, { p: [4.2, .55, 0], r: [.2, .5, .2] }));
    trail(k, [[.27, .66], [.29, .57], [.32, .51], [.37, .46]], .06); trail(k, [[.86, 1.02], [.82, .88], [.76, .76], [.69, .7]], .05); trail(k, [[1.02, .72], [.96, .6], [.88, .5], [.8, .46]], .05);
    const f = shot(front, W, H, [0, .2, 13], [0, 0, 0], 40); k.shadow(f, .006, .016, .012); k.outline(f, .0036, '#fff'); k.draw(f); k.bloom(f, .008, .2, 'brightness(.8) contrast(1.9)'); k.vignette(.42); k.text('STOP THE TIME GUARDIAN!', .5, .1, .125); return k.c;
  },
};
const hide = p => /^(Head|Torso|UpperTorso|LowerTorso|HumanoidRootPart|(Left|Right).*)$/.test(p[0]) || p[5] === 'Plastic' || /^(Sign|Gate)/.test(p[0]);
function trail(k, pts, w) { // scia d'oro che si allarga verso l'oggetto
  const x = k.x, W = k.W, H = k.H, q = t => { const u = 1 - t; return [0, 1].map(i => u * u * u * pts[0][i] + 3 * u * u * t * pts[1][i] + 3 * u * t * t * pts[2][i] + t * t * t * pts[3][i]); };
  for (const [m, c, a] of [[1, '#ff9a1f', .55], [.62, '#ffd84a', .8], [.28, '#fffbe0', .95]]) { x.save(); x.globalAlpha = a; x.filter = `blur(${W * .0022}px)`; x.fillStyle = c; x.beginPath(); const L = [], R = []; for (let i = 0; i <= 40; i++) { const t = i / 40, [px, py] = q(t), [nx, ny] = q(Math.min(1, t + .01)), [ox, oy] = q(Math.max(0, t - .01)), dx = (nx - ox) * W, dy = (ny - oy) * H, d = Math.hypot(dx, dy) || 1, s = w * W * .5 * m * (.12 + .88 * t); L.push([px * W - dy / d * s, py * H + dx / d * s]); R.push([px * W + dy / d * s, py * H - dx / d * s]); } [...L, ...R.reverse()].forEach((p, i) => i ? x.lineTo(...p) : x.moveTo(...p)); x.fill(); x.restore(); }
}
function arrow(k, cx, cy, r) { const x = k.x; x.save(); x.translate(cx * k.W, cy * k.H); const s = r * k.W; x.beginPath(); for (const [a, b] of [[-1, -.34], [.1, -.34], [.1, -.82], [1, 0], [.1, .82], [.1, .34], [-1, .34]]) x.lineTo(a * s, b * s); x.closePath(); x.lineJoin = 'round'; x.strokeStyle = '#231650'; x.lineWidth = s * .42; x.stroke(); const g = x.createLinearGradient(0, -s, 0, s); g.addColorStop(0, '#fff6b0'); g.addColorStop(1, '#ffa51f'); x.fillStyle = g; x.fill(); x.restore(); }
