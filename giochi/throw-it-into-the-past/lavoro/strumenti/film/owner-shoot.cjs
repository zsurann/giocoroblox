// ART=<cartella con out/owner.glb e node_modules> node owner-shoot.cjs <log> <uscita>: una foto <uscita>/<nome>.jpg per ogni SHOT,
// con la targa e il titolo disegnati sopra (anteprima/vista.js). La scena 3D e' quella di owner-page.html.
const { chromium } = require('playwright'), http = require('http'), fs = require('fs'), path = require('path');
const [log, dir] = process.argv.slice(2), ART = process.env.ART, W = 1280, H = 720, frames = [], N = s => s.split(',').map(Number);
for (const l of fs.readFileSync(log, 'utf8').split('\n')) {
  if (l.startsWith('FRAME')) { const [n, e, t, f, u, g] = l.slice(5).trim().split(';'); frames.push({ n: +n, e: N(e), t: N(t), f: +f, u: N(u), g: N(g), parts: [], fx: [], ui: '' }); }
  else if (l.startsWith('SHOT ')) frames.at(-1).shot = l.slice(5).trim();
  else if (l.startsWith('FX[')) frames.at(-1).fx.push(...JSON.parse(l.slice(2)));
  else if (l.startsWith('UI ')) frames.at(-1).ui += l.slice(3);
  else if (l.startsWith('PARTS')) for (const p of l.slice(5).trim().split('|')) {
    const k = p.indexOf('#'), f = p.slice(k + 1).split(';'); frames.at(-1).parts.push([p.slice(0, k), [f[0], N(f[1]), N(f[2]), f[3], +f[4], f[5], f[6], f[7] || '']]);
  }
}
(async () => {
  const s = http.createServer((q, r) => {
    const u = q.url.split('?')[0];
    if (u === '/dump.json') return r.end(JSON.stringify(frames));
    if (u === '/files.json') return r.end(JSON.stringify(['owner.glb']));
    const f = u.startsWith('/art/') ? path.join(ART, u.slice(5)) : path.join(__dirname, u);
    if (!fs.existsSync(f)) { r.writeHead(404); return r.end(); }
    r.writeHead(200, { 'content-type': /js$/.test(f) ? 'text/javascript' : /html$/.test(f) ? 'text/html' : 'application/octet-stream' }); fs.createReadStream(f).pipe(r);
  }).listen(0);
  const exe = '/opt/pw-browsers/chromium';
  const b = await chromium.launch(fs.existsSync(exe) && fs.statSync(exe).isFile() ? { executablePath: exe } : {}), p = await b.newPage({ viewport: { width: W, height: H } });
  p.on('pageerror', e => { console.log(e.message); process.exit(1); });
  await p.goto(`http://localhost:${s.address().port}/owner-page.html?w=${W}&h=${H}`);
  await p.waitForFunction(() => document.title === 'ok', null, { timeout: 180000 });
  const vista = fs.readFileSync(path.join(__dirname, '../anteprima/vista.js'), 'utf8');
  const draw = vista.slice(vista.indexOf('async function draw'), vista.lastIndexOf('(async () => {')).replace(/^.*fondo al posto[\s\S]*?fillRect\(0, tree\.h \* 0\.55.*$/m, '');
  const font = process.env.FONT && fs.existsSync(process.env.FONT) ? `@font-face{font-family:Fredoka;src:url(data:font/ttf;base64,${fs.readFileSync(process.env.FONT).toString('base64')})}` : '';
  const u = await b.newPage({ viewport: { width: W, height: H } });
  await u.setContent(`<style>${font}body{margin:0;background:transparent}canvas{display:block}</style><canvas></canvas>`);
  await u.addScriptTag({ content: draw });
  fs.mkdirSync(dir, { recursive: true });
  for (let i = 0; i < frames.length; i++) {
    const shot = frames[i].shot, url = await p.evaluate(([i, draw]) => shoot(i, draw), [i, !!shot]);
    if (!shot) continue;
    let top = '';
    if (frames[i].ui) {
      await u.evaluate(tree => window.draw({ tree, images: {} }), JSON.parse(frames[i].ui));
      top = 'data:image/png;base64,' + (await u.screenshot({ omitBackground: true })).toString('base64');
    }
    const both = await u.evaluate(async ([back, top]) => {
      const c = document.createElement('canvas'); c.width = 1280; c.height = 720; const x = c.getContext('2d');
      for (const src of [back, top]) if (src) { const img = new Image(); img.src = src; await img.decode(); x.drawImage(img, 0, 0); }
      return c.toDataURL('image/jpeg', .93);
    }, [url, top]);
    fs.writeFileSync(`${dir}/${shot}.jpg`, Buffer.from(both.split(',')[1], 'base64'));
  }
  const missing = await p.evaluate(() => window.missing);
  if (missing.length) console.log('senza modello (scatole):', missing.join(' '));
  await b.close(); s.close(); console.log('fotogrammi', frames.length);
})();
