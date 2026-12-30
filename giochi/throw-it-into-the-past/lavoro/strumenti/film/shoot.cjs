// ART=<art con out/ e node_modules> node shoot.cjs <log> <uscita> <largo> <alto> <gioco> <video 0|1>: scena 3D (s*.jpg) e interfaccia (u*.png).
const { chromium } = require('playwright'), http = require('http'), fs = require('fs'), path = require('path');
const [log, dir, W, H, game, video] = process.argv.slice(2), ART = process.env.ART, frames = [], uis = [], N = s => s.split(',').map(Number);
for (const l of fs.readFileSync(log, 'utf8').split('\n')) {
  if (l.startsWith('FRAME')) { const [n, e, t, f, u, g] = l.slice(5).trim().split(';'); frames.push({ n: +n, e: N(e), t: N(t), f: +f, u: N(u), g: N(g), parts: [], fx: [] }); }
  else if (l.startsWith('FX[')) frames.at(-1).fx.push(...JSON.parse(l.slice(2)));
  else if (l.startsWith('UI+')) uis.push([frames.length - 1, l.slice(3)]);
  else if (l.startsWith('UI ')) uis.at(-1)[1] += l.slice(3);
  else if (l.startsWith('PARTS')) for (const p of l.slice(5).trim().split('|')) {
    const k = p.indexOf('#'), b = p.slice(k + 1); if (!b) { frames.at(-1).parts.push([p.slice(0, k), null]); continue; }
    const f = b.split(';'); frames.at(-1).parts.push([p.slice(0, k), [f[0], N(f[1]), N(f[2]), f[3], +f[4], f[5], f[6], f[7] || '']]);
  }
}
(async () => {
  const s = http.createServer((q, r) => {
    const u = q.url.split('?')[0];
    if (u === '/dump.json') return r.end(JSON.stringify(frames));
    if (u === '/files.json') return r.end(JSON.stringify(fs.readdirSync(ART + '/out').filter(f => f.endsWith('.glb'))));
    const f = u.startsWith('/art/') ? path.join(ART, u.slice(5)) : path.join(__dirname, u);
    if (!fs.existsSync(f)) { r.writeHead(404); return r.end(); }
    r.writeHead(200, { 'content-type': /js$/.test(f) ? 'text/javascript' : /html$/.test(f) ? 'text/html' : 'application/octet-stream' }); fs.createReadStream(f).pipe(r);
  }).listen(0);
  const exe = '/opt/pw-browsers/chromium';
  const b = await chromium.launch(fs.existsSync(exe) && fs.statSync(exe).isFile() ? { executablePath: exe } : {}), p = await b.newPage({ viewport: { width: +W, height: +H } });
  p.on('pageerror', e => { console.log(e.message); process.exit(1); });
  await p.goto(`http://localhost:${s.address().port}/page.html?w=${W}&h=${H}`);
  await p.waitForFunction(() => document.title === 'ok', null, { timeout: 180000 });
  fs.mkdirSync(dir, { recursive: true });
  // senza video si disegnano solo i 20 fotogrammi del foglio (lo stato si aggiorna a ogni passo)
  const times = frames.map(f => f.n), end = times.at(-1) - times[0];
  const picks = [...new Set([...Array(20)].map((_, k) => { const t = times[0] + end * k / 19; return times.reduce((best, v, i) => Math.abs(v - t) < Math.abs(times[best] - t) ? i : best, 0); }))];
  for (let i = 0; i < frames.length; i++) { const url = await p.evaluate(([i, draw]) => shoot(i, draw), [i, video === '1' || picks.includes(i)]); if (url) fs.writeFileSync(`${dir}/s${String(i).padStart(4, '0')}.jpg`, Buffer.from(url.split(',')[1], 'base64')); }
  const missing = await p.evaluate(() => window.missing);
  if (missing.length) console.log('SENZA MODELLO (disegnati come scatole):', missing.join(' '));
  // l'interfaccia la disegna draw() di anteprima/vista.js, senza il suo cielo e prato
  const vista = fs.readFileSync(path.join(__dirname, '../anteprima/vista.js'), 'utf8');
  const draw = vista.slice(vista.indexOf('async function draw'), vista.lastIndexOf('(async () => {')).replace(/^.*fondo al posto[\s\S]*?fillRect\(0, tree\.h \* 0\.55.*$/m, '');
  const uri = (file, type) => `data:${type};base64,${fs.readFileSync(file).toString('base64')}`;
  const images = {};
  for (const [id, file] of Object.entries(require('../anteprima/immagini.json'))) { const f = path.resolve(game, file); if (fs.existsSync(f)) images[id] = uri(f, 'image/png'); }
  const chrome = `${game}/src/client/Chrome.luau`, sheet = `${game}/art/ui3d/chrome.png`;
  if (fs.existsSync(chrome) && fs.existsSync(sheet)) images[fs.readFileSync(chrome, 'utf8').match(/sheet = "rbxassetid:\/\/(\d+)"/)[1]] = uri(sheet, 'image/png');
  const fonts = [['Fredoka', 'FredokaOne-Regular.ttf'], ['Twemoji', 'TwemojiMozilla.ttf']].map(([f, n]) => [f, `/tmp/claude-0/s/345570782772/scratchpad/ui/rf/${n}`])
    .filter(([, file]) => fs.existsSync(file)).map(([f, file]) => `@font-face{font-family:${f};src:url(${uri(file, 'font/ttf')})}`).join('');
  const u = await b.newPage({ viewport: { width: +W, height: +H } });
  await u.setContent(`<style>${fonts}body{margin:0;background:transparent}canvas{display:block}</style><canvas></canvas>`);
  await u.addScriptTag({ content: draw });
  for (const [i, json] of uis) {
    await u.evaluate(([tree, images]) => window.draw({ tree, images }), [JSON.parse(json), images]);
    await u.screenshot({ path: `${dir}/u${String(Math.max(i, 0)).padStart(4, '0')}.png`, omitBackground: true });
  }
  fs.writeFileSync(`${dir}/frames.json`, JSON.stringify({ frames: frames.map(f => [f.n, ...f.g]), picks }));
  await b.close(); s.close(); console.log('fotogrammi', frames.length);
})();
