// node vista.js <uscita> <dispositivo> <cartella del gioco>: dal log della prova ai PNG, con il Chromium di Playwright.
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const [out, device, game] = process.argv.slice(2);
const SCRATCH = process.env.SCRATCH || '/tmp/claude-0/s/345570782772/scratchpad';
const uri = (file, type) => `data:${type};base64,${fs.readFileSync(file).toString('base64')}`;

const parts = {};
for (const [, name, i, , chunk] of fs.readFileSync(`${out}/${device}.log`, 'utf8').matchAll(/@@J (\S+) (\d+) (\d+) (.*)@@/g))
  (parts[name] ||= [])[i - 1] = chunk;
const images = {};
for (const [id, file] of Object.entries(require('./immagini.json'))) {
  const full = path.resolve(game, file);
  if (fs.existsSync(full)) images[id] = uri(full, 'image/png'); else console.log('manca', full);
}
// il foglio 3D: l'id sta in Chrome.luau, che lo genera
const chrome = `${game}/src/client/Chrome.luau`, sheet = `${game}/art/ui3d/chrome.png`;
if (fs.existsSync(chrome) && fs.existsSync(sheet)) images[fs.readFileSync(chrome, 'utf8').match(/sheet = "rbxassetid:\/\/(\d+)"/)[1]] = uri(sheet, 'image/png');
const fonts = [['Fredoka', 'FredokaOne-Regular.ttf'], ['Twemoji', 'TwemojiMozilla.ttf']]
  .map(([f, n]) => `@font-face{font-family:${f};src:url(${uri(`${SCRATCH}/ui/rf/${n}`, 'font/ttf')})}`).join('');

// Tutto ciò che segue gira dentro la pagina.
async function draw({ tree, images }) {
  const pics = {};
  for (const [id, src] of Object.entries(images)) { const im = new Image(); im.src = src; await im.decode(); pics[id] = im; }
  await document.fonts.load('20px Fredoka'); await document.fonts.load('20px Twemoji');
  const cv = document.querySelector('canvas'); cv.width = tree.w; cv.height = tree.h;
  const main = cv.getContext('2d');
  // fondo al posto del mondo 3D: cielo e prato
  main.fillStyle = '#7ec8f2'; main.fillRect(0, 0, tree.w, tree.h * 0.55);
  main.fillStyle = '#6dbf4b'; main.fillRect(0, tree.h * 0.55, tree.w, tree.h * 0.45);
  const layer = () => { const c = document.createElement('canvas'); c.width = tree.w; c.height = tree.h; return c; };
  const off = layer(), mask = layer(), o = off.getContext('2d'), m = mask.getContext('2d');
  const css = (c, a = 1) => `rgba(${c[0]},${c[1]},${c[2]},${a})`;
  const turn = (ctx, n) => { if (!n.r) return; const x = n.x + n.w / 2, y = n.y + n.h / 2; ctx.translate(x, y); ctx.rotate(n.r * Math.PI / 180); ctx.translate(-x, -y); };
  const box = (ctx, x, y, w, h, r) => { ctx.beginPath(); ctx.roundRect(x, y, Math.max(w, 0), Math.max(h, 0), Math.max(0, Math.min(r, w / 2, h / 2))); };
  const radius = n => n.cr ? n.cr[0] * Math.min(n.w, n.h) + n.cr[1] : 0;

  // Un disegno (fondo, immagine, bordo, testo) con sfumatura, trasparenza, rotazione e ritagli.
  function layered(n, grad, alpha, paint) {
    if (alpha <= 0) return;
    o.setTransform(1, 0, 0, 1, 0, 0); o.globalCompositeOperation = 'source-over'; o.clearRect(0, 0, tree.w, tree.h);
    o.save(); turn(o, n); paint(o); o.restore();
    if (grad) {
      m.clearRect(0, 0, tree.w, tree.h); m.drawImage(off, 0, 0);
      const a = grad.r * Math.PI / 180, dx = Math.cos(a), dy = Math.sin(a);
      const half = (Math.abs(dx) * n.w + Math.abs(dy) * n.h) / 2;
      const cx = n.x + n.w / 2 + grad.o[0] * n.w, cy = n.y + n.h / 2 + grad.o[1] * n.h;
      const make = stops => { const g = o.createLinearGradient(cx - dx * half, cy - dy * half, cx + dx * half, cy + dy * half); for (const [t, c] of stops) g.addColorStop(t, c); return g; };
      o.save(); turn(o, n);
      o.globalCompositeOperation = 'multiply'; o.fillStyle = make(grad.c.map(([t, c]) => [t, css(c)])); o.fillRect(-tree.w, -tree.h, tree.w * 3, tree.h * 3);
      o.restore(); o.save();
      o.globalCompositeOperation = 'destination-in'; o.drawImage(mask, 0, 0); turn(o, n);
      o.fillStyle = make(grad.t.map(([t, v]) => [t, `rgba(0,0,0,${1 - v})`])); o.fillRect(n.x - tree.w, n.y - tree.h, tree.w * 3, tree.h * 3);
      o.restore();
    }
    main.save();
    for (const [x, y, w, h, r, cr] of n.clip) {
      const t = new Path2D(); t.roundRect(x, y, Math.max(w, 0), Math.max(h, 0), cr);
      const mat = new DOMMatrix().translate(x + w / 2, y + h / 2).rotate(r).translate(-x - w / 2, -y - h / 2);
      const turned = new Path2D(); turned.addPath(t, mat); main.clip(turned);
    }
    main.globalAlpha = Math.min(1, alpha * n.fade); main.drawImage(off, 0, 0); main.restore();
  }

  function tinted(pic, c) { // ImageColor3 moltiplica i pixel
    if (c[0] === 255 && c[1] === 255 && c[2] === 255) return pic;
    const t = document.createElement('canvas'); t.width = pic.width; t.height = pic.height; const x = t.getContext('2d');
    x.drawImage(pic, 0, 0); x.globalCompositeOperation = 'multiply'; x.fillStyle = css(c); x.fillRect(0, 0, t.width, t.height);
    x.globalCompositeOperation = 'destination-in'; x.drawImage(pic, 0, 0); return t;
  }
  function checker(ctx, n) {
    const s = Math.max(4, Math.min(n.w, n.h) / 4);
    ctx.save(); box(ctx, n.x, n.y, n.w, n.h, radius(n)); ctx.clip();
    for (let i = 0; i * s < n.w; i++) for (let j = 0; j * s < n.h; j++) { ctx.fillStyle = (i + j) % 2 ? '#ff4fd8' : '#222'; ctx.fillRect(n.x + i * s, n.y + j * s, s, s); }
    ctx.restore();
  }
  function image(ctx, n) {
    const im = n.im, pic = pics[(im.id.match(/^rbxassetid:\/\/(\d+)/) || [])[1]];
    if (!pic) return checker(ctx, n);
    const src = tinted(pic, im.c);
    const [sx, sy] = im.ro, sw = im.rs[0] || pic.width, sh = im.rs[1] || pic.height;
    ctx.save(); box(ctx, n.x, n.y, n.w, n.h, radius(n)); ctx.clip();
    if (im.type === 'Fit' || im.type === 'Crop') {
      const k = (im.type === 'Fit' ? Math.min : Math.max)(n.w / sw, n.h / sh);
      ctx.drawImage(src, sx, sy, sw, sh, n.x + (n.w - sw * k) / 2, n.y + (n.h - sh * k) / 2, sw * k, sh * k);
    } else if (im.type === 'Tile') {
      const [tw, th] = im.tile;
      if (tw >= 1 && th >= 1) for (let x = 0; x < n.w; x += tw) for (let y = 0; y < n.h; y += th) ctx.drawImage(src, sx, sy, sw, sh, n.x + x, n.y + y, tw, th);
    } else if (im.type === 'Slice') { // nove pezzi: angoli scalati di SliceScale, centro tirato
      const [l, t, r, b] = im.slice, k = im.ss;
      const xs = [0, l, r, sw], ys = [0, t, b, sh];
      const fx = Math.min(1, n.w / Math.max(1, (l + sw - r) * k)), fy = Math.min(1, n.h / Math.max(1, (t + sh - b) * k));
      const dx = [0, l * k * fx, n.w - (sw - r) * k * fx, n.w], dy = [0, t * k * fy, n.h - (sh - b) * k * fy, n.h];
      for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) {
        const a = xs[i + 1] - xs[i], c = ys[j + 1] - ys[j], w = dx[i + 1] - dx[i], h = dy[j + 1] - dy[j];
        if (a > 0 && c > 0 && w > 0 && h > 0) ctx.drawImage(src, sx + xs[i], sy + ys[j], a, c, n.x + dx[i], n.y + dy[j], w + 0.5, h + 0.5);
      }
    } else ctx.drawImage(src, sx, sy, sw, sh, n.x, n.y, n.w, n.h);
    ctx.restore();
  }

  // Testo: a capo, TextScaled (la misura più grande che sta nel riquadro), RichText solo per il colore.
  function words(t) {
    if (!t.rich) return [{ s: t.s, c: t.c }];
    const runs = [], colors = [t.c];
    for (const bit of t.s.split(/(<[^>]*>)/)) {
      const tag = bit.match(/^<font[^>]*color=["'](#[0-9a-fA-F]{6}|rgb\([^)]*\))/);
      if (tag) colors.push(tag[1][0] === '#' ? [1, 3, 5].map(i => parseInt(tag[1].slice(i, i + 2), 16)) : tag[1].match(/\d+/g).map(Number));
      else if (bit === '</font>') colors.pop();
      else if (/^<br/.test(bit)) runs.push({ s: '\n', c: t.c });
      else if (bit && bit[0] !== '<') runs.push({ s: bit.replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&'), c: colors.at(-1) });
    }
    return runs;
  }
  function layout(ctx, t, runs, size, width, wrap) {
    ctx.font = `${size}px ${/FredokaOne/.test(t.font) ? 'Fredoka' : 'Arial'}, Twemoji, sans-serif`;
    const lines = [[]]; let used = 0, widest = 0, broken = false;
    const push = (s, c) => { const w = ctx.measureText(s).width; lines.at(-1).push({ s, c, w }); used += w; widest = Math.max(widest, used - (/\s$/.test(s) ? ctx.measureText(' ').width : 0)); };
    const feed = () => { lines.push([]); used = 0; };
    for (const run of runs) for (const bit of run.s.split(/(\n|[^\s]+\s*)/).filter(Boolean)) {
      if (bit === '\n') { feed(); continue; }
      const w = ctx.measureText(bit.trimEnd()).width;
      if (wrap && used > 0 && used + w > width) feed();
      if (wrap && w > width) { broken = true; for (const ch of bit) { if (used + ctx.measureText(ch).width > width && used > 0) feed(); push(ch, run.c); } }
      else push(bit, run.c);
    }
    return { lines, widest, broken, height: lines.length * size * t.line };
  }
  function text(n) {
    const t = n.tx, p = t.pad || [0, 0, 0, 0];
    const x = n.x + p[0], y = n.y + p[1], w = n.w - p[0] - p[2], h = n.h - p[1] - p[3];
    const runs = words(t), wrap = t.wrap || t.scaled;
    let size = t.size, set;
    if (t.scaled) {
      let low = t.min, high = Math.floor(Math.min(t.max, h));
      while (low < high) {
        const mid = Math.ceil((low + high) / 2), l = layout(o, t, runs, mid, w, true);
        if (l.height <= h + 0.5 && l.widest <= w + 0.5 && !l.broken) low = mid; else high = mid - 1;
      }
      size = low;
    }
    set = layout(o, t, runs, size, w, wrap);
    const strokes = (n.st || []).filter(s => s.text);
    if (!strokes.length && t.st < 1) strokes.push({ th: 1, c: t.sc, t: t.st });
    const each = (ctx, fn) => {
      layout(ctx, t, [], size, w, false); ctx.textBaseline = 'middle';
      let top = y + (t.ay === 'Top' ? 0 : t.ay === 'Bottom' ? h - set.height : (h - set.height) / 2);
      for (const line of set.lines) {
        const total = line.reduce((a, b) => a + b.w, 0);
        let at = x + (t.ax === 'Left' ? 0 : t.ax === 'Right' ? w - total : (w - total) / 2);
        for (const bit of line) { fn(bit, at, top + size * t.line / 2); at += bit.w; }
        top += size * t.line;
      }
    };
    for (const s of strokes) layered(n, s.g, 1 - s.t, ctx => { ctx.strokeStyle = css(s.c); ctx.lineWidth = s.th * 2; ctx.lineJoin = 'round'; each(ctx, (b, at, mid) => ctx.strokeText(b.s, at, mid)); });
    layered(n, n.g, 1 - t.t, ctx => each(ctx, (b, at, mid) => { ctx.fillStyle = css(b.c); ctx.fillText(b.s, at, mid); }));
  }

  for (const n of tree.nodes) {
    layered(n, n.g, 1 - n.bt, ctx => { ctx.fillStyle = css(n.bg); box(ctx, n.x, n.y, n.w, n.h, radius(n)); ctx.fill(); });
    if (n.border && !n.cr && n.bt < 1) layered(n, null, 1 - n.bt, ctx => { const b = n.border[0]; ctx.strokeStyle = css(n.border[1]); ctx.lineWidth = b; ctx.strokeRect(n.x - b / 2, n.y - b / 2, n.w + b, n.h + b); });
    if (n.im) layered(n, n.g, 1 - n.im.t, ctx => image(ctx, n));
    if (n.vp) layered(n, null, 0.5, ctx => { ctx.fillStyle = '#334'; ctx.beginPath(); ctx.ellipse(n.x + n.w / 2, n.y + n.h / 2, n.w * 0.35, n.h * 0.35, 0, 0, 7); ctx.fill(); ctx.fillStyle = '#fff'; ctx.font = `${Math.max(8, n.h / 8)}px Arial`; ctx.textAlign = 'center'; ctx.fillText('3D', n.x + n.w / 2, n.y + n.h / 2); ctx.textAlign = 'start'; });
    if (n.tx) text(n);
    for (const s of (n.st || []).filter(s => !s.text)) layered(n, s.g, 1 - s.t, ctx => {
      const grow = s.pos === 'Inner' ? -s.th / 2 : s.pos === 'Center' ? 0 : s.th / 2, r = radius(n);
      ctx.strokeStyle = css(s.c); ctx.lineWidth = s.th; ctx.lineJoin = 'round';
      box(ctx, n.x - grow, n.y - grow, n.w + grow * 2, n.h + grow * 2, r ? r + grow : 0); ctx.stroke();
    });
    if (n.bar) { const [th, at, part, c] = n.bar; layered(n, null, 1, ctx => { ctx.fillStyle = css(c); ctx.fillRect(n.x + n.w - th, n.y + at * n.h, th, part * n.h); }); }
  }
}

(async () => {
  const browser = await chromium.launch(), page = await browser.newPage();
  await page.setContent(`<style>${fonts}body{margin:0}canvas{display:block}</style><canvas></canvas>`);
  for (const [name, chunks] of Object.entries(parts)) {
    const tree = JSON.parse(chunks.join(''));
    await page.setViewportSize({ width: tree.w, height: tree.h });
    await page.evaluate(draw, { tree, images });
    await page.screenshot({ path: `${out}/${device}-${name}.png` });
    console.log(`${out}/${device}-${name}.png`);
  }
  await browser.close();
  if (!Object.keys(parts).length) { console.log('nessuna schermata, vedi il log'); process.exit(1); }
})();
