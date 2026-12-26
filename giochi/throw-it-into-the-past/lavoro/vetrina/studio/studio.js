import * as THREE from 'three'; import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js'; import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
export { THREE };
const gl = new THREE.WebGLRenderer({ antialias: true, alpha: true, preserveDrawingBuffer: true }); gl.toneMapping = THREE.NeutralToneMapping; gl.toneMappingExposure = 1.12; gl.shadowMap.enabled = true; gl.shadowMap.type = THREE.PCFShadowMap;
const env = new THREE.PMREMGenerator(gl).fromScene(new RoomEnvironment(), .04).texture;
const cache = {};
const mat = t => cache[t] ??= (([k, c]) => { const color = '#' + c; return k === 'Neon' ? new THREE.MeshBasicMaterial({ color }) : k === 'Glass' ? new THREE.MeshStandardMaterial({ color, transparent: true, opacity: .22, roughness: .05, depthWrite: false }) : new THREE.MeshPhysicalMaterial({ color, metalness: k === 'Metal' ? .5 : 0, roughness: { Metal: .24, Gem: .08, Paint: .42 }[k], clearcoat: k === 'Paint' ? .35 : 0, clearcoatRoughness: .3, emissive: k === 'Gem' ? color : 0, emissiveIntensity: .3 }); })(t.split(':'));
// un modello del gioco, centrato e alto `h`
export async function model(file, set, key, h = 1, o = {}) {
  const [, draw] = (await import(`/art/${file}.mjs`))[set][key], g = new THREE.Group(); draw(g);
  g.traverse(m => { if (m.isMesh) { m.material = mat(m.userData.tint); m.castShadow = m.receiveShadow = !/Neon|Glass/.test(m.userData.tint); } });
  const b = new THREE.Box3().setFromObject(g), c = b.getCenter(new THREE.Vector3()), z = b.getSize(new THREE.Vector3()), k = h / z.y, inner = new THREE.Group(); g.position.sub(c); inner.add(g); inner.scale.setScalar(k);
  if (o.foot) inner.position.y = h / 2; const out = new THREE.Group(); out.add(inner); out.size = z.multiplyScalar(k); return put(out, o);
}
export const put = (g, { p, r, s } = {}) => { if (p) g.position.set(...p); if (r) g.rotation.set(...r); if (s) g.scale.setScalar(s); return g; };
export function stage({ key = '#fff1d8', rim = '#58d8ff', rim2 = '#ff6ad0', power = 2.7, from = [3, 6, 6] } = {}) {
  const s = new THREE.Scene(); s.environment = env; s.environmentIntensity = .55; const sun = new THREE.DirectionalLight(key, power); sun.position.set(...from).multiplyScalar(4); sun.castShadow = true; sun.shadow.mapSize.set(2048, 2048); sun.shadow.radius = 5; sun.shadow.bias = -.0006; sun.shadow.normalBias = .03; const k = sun.shadow.camera; k.left = k.bottom = -14; k.right = k.top = 14; k.far = 90;
  const a = new THREE.DirectionalLight(rim, 3.4), b = new THREE.DirectionalLight(rim2, 2.6); a.position.set(-7, 3, -6); b.position.set(7, 2, -6); s.add(sun, a, b, new THREE.HemisphereLight('#dfe9ff', '#8a6f9a', .9)); return s;
}
export function shot(scene, W, H, eye, at, fov, roll = 0) {
  gl.setSize(W, H, false); gl.setClearColor(0, 0); const cam = new THREE.PerspectiveCamera(fov, W / H, .1, 4000); cam.position.set(...eye); cam.up.set(Math.sin(roll), Math.cos(roll), 0); cam.lookAt(...at); gl.render(scene, cam);
  const c = new OffscreenCanvas(W, H); c.getContext('2d').drawImage(gl.domElement, 0, 0); return c;
}
// ---- l'esploratore
const cloth = (c, r = .6) => new THREE.MeshPhysicalMaterial({ color: c, roughness: r, clearcoat: .2, clearcoatRoughness: .5 });
const block = (w, h, d, c, x = 0, y = 0, z = 0, r = .16) => { const m = new THREE.Mesh(new RoundedBoxGeometry(w, h, d, 5, r), c.isMaterial ? c : cloth(c)); m.position.set(x, y, z); m.castShadow = m.receiveShadow = true; return m; };
function face(kind) {
  const c = new OffscreenCanvas(1024, 768), x = c.getContext('2d'); x.lineCap = 'round';
  for (const s of [-1, 1]) {
    const cx = 512 + s * 185, cy = 300; x.fillStyle = '#20163c'; x.beginPath(); x.ellipse(cx, cy, 74, 108, 0, 0, 7); x.fill();
    x.fillStyle = '#3f7bff'; x.beginPath(); x.ellipse(cx, cy + 46, 52, 50, 0, 0, 7); x.fill(); x.fillStyle = '#20163c'; x.beginPath(); x.ellipse(cx, cy + 8, 50, 62, 0, 0, 7); x.fill();
    x.fillStyle = '#fff'; x.beginPath(); x.ellipse(cx - 22, cy - 42, 30, 36, 0, 0, 7); x.fill(); x.beginPath(); x.ellipse(cx + 26, cy + 42, 14, 16, 0, 0, 7); x.fill();
    x.strokeStyle = '#5a2f17'; x.lineWidth = 30; x.beginPath(); x.moveTo(cx - 62, cy - 158 - s * -8); x.quadraticCurveTo(cx, cy - 206, cx + 62, cy - 158 - s * 8); x.stroke();
    x.fillStyle = 'rgba(255,96,120,.38)'; x.beginPath(); x.ellipse(cx + s * 96, cy + 150, 62, 36, 0, 0, 7); x.fill();
  }
  x.fillStyle = '#6d1230'; x.beginPath(); x.moveTo(372, 452); x.quadraticCurveTo(512, 492, 652, 452); x.quadraticCurveTo(636, 668, 512, 668); x.quadraticCurveTo(388, 668, 372, 452); x.fill(); x.save(); x.clip();
  x.fillStyle = '#ff6d86'; x.beginPath(); x.ellipse(512, 672, 96, 72, 0, 0, 7); x.fill(); x.fillStyle = '#fff'; x.fillRect(372, 440, 280, 62); x.restore();
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8; return t;
}
export function explorer({ armL = [0, 0, 0], armR = [0, 0, 0], legL = [0, 0, 0], legR = [0, 0, 0], head = [0, 0, 0], body = [0, 0, 0] } = {}) {
  const g = new THREE.Group(), skin = cloth('#ffc79a', .5), coat = '#16a6b8', dark = '#7a3e1c', gold = mat('Metal:FFB52E'), hips = new THREE.Group(); g.add(hips); hips.rotation.set(...body);
  const torso = new THREE.Group(); hips.add(torso); torso.add(block(2, 2.1, 1.08, coat, 0, 1.05), block(.62, 2.02, .1, '#fff3dc', 0, 1.05, .52, .05), block(2.1, .32, 1.18, dark, 0, .22, 0, .1)); const buckle = block(.46, .36, .1, gold, 0, .22, .62, .05); torso.add(buckle);
  const strap = block(.3, 2.5, .08, dark, 0, 1.1, .6, .04); strap.rotation.z = .72; torso.add(strap);
  const scarf = new THREE.Mesh(new THREE.TorusGeometry(.62, .27, 14, 30), cloth('#ff3b5c')); scarf.rotation.x = Math.PI / 2; scarf.position.y = 2.18; scarf.scale.set(1.1, 1, 1); scarf.castShadow = true; const tail = block(.5, 1.25, .16, '#ff3b5c', -.95, 2.05, -.5, .07); tail.rotation.set(-.5, .2, -1.15); torso.add(scarf, tail);
  const limb = (x, y, rot, up, low, len) => { const j = new THREE.Group(); j.position.set(x, y, 0); j.rotation.set(...rot); j.add(block(.94, len * .74, .94, up, 0, -len * .22), block(.98, len * .42, .98, low, 0, -len * .74)); return j; };
  const L = limb(-1.4, 1.78, armL, coat, skin, 2), R = limb(1.4, 1.78, armR, coat, skin, 2); for (const a of [L, R]) { a.children[1].position.y = -1.3; const cuff = block(1.06, .26, 1.06, '#ffc629', 0, -.92, 0, .08); a.add(cuff); a.hand = new THREE.Group(); a.hand.position.y = -1.95; a.add(a.hand); }
  torso.add(L, R); hips.add(limb(-.52, .05, legL, '#3b2a78', dark, 2), limb(.52, .05, legR, '#3b2a78', dark, 2));
  const h = new THREE.Group(); h.position.y = 2.3; h.rotation.set(...head); h.scale.setScalar(1.42); torso.add(h);
  const skull = new THREE.Mesh(new RoundedBoxGeometry(1.32, 1.24, 1.24, 8, .42), skin); skull.position.y = .66; skull.castShadow = skull.receiveShadow = true;
  const mask = new THREE.Mesh(new THREE.PlaneGeometry(1.16, .87, 24, 18), new THREE.MeshBasicMaterial({ map: face(), transparent: true, toneMapped: false })); const q = mask.geometry.attributes.position; for (let i = 0; i < q.count; i++) { const x = q.getX(i), y = q.getY(i); q.setZ(i, .632 - Math.pow(Math.abs(x) / .66, 4) * .16 - Math.pow(Math.abs(y) / .62, 4) * .1); } mask.position.y = .6;
  h.add(skull, mask); const hair = cloth('#8a4a1e', .7); // ciuffi sotto il cappello
  for (const [x, y, z, sx, sy, sz, rz] of [[0, 1.0, -.02, .7, .32, .64, 0], [-.62, .72, -.1, .24, .5, .5, .1], [.62, .72, -.1, .24, .5, .5, -.1], [0, .6, -.52, .66, .6, .26, 0], [-.34, 1.12, .5, .34, .2, .2, .35], [.06, 1.14, .55, .32, .18, .2, -.1], [.4, 1.1, .48, .28, .2, .2, -.45]]) { const m = new THREE.Mesh(new THREE.SphereGeometry(1, 20, 14), hair); m.position.set(x, y, z); m.scale.set(sx, sy, sz); m.rotation.z = rz; m.castShadow = true; h.add(m); }
  const lathe = (p, c) => { const m = new THREE.Mesh(new THREE.LatheGeometry(p.map(v => new THREE.Vector2(...v)), 40), c); m.castShadow = m.receiveShadow = true; m.material.side = THREE.DoubleSide; return m; }, hat = new THREE.Group(); hat.position.set(0, 1.16, -.04); hat.rotation.x = -.16; hat.scale.set(1.08, 1, 1.08);
  hat.add(lathe([[.6, .02], [.9, -.03], [1.1, .04], [1.13, .1], [1.08, .12], [.9, .06], [.68, .1]], cloth('#d9913b', .75)), lathe([[.69, .04], [.7, .3], [.62, .62], [.42, .76], [0, .72]], cloth('#d9913b', .75)), lathe([[.7, .06], [.725, .08], [.715, .27], [.69, .28]], cloth('#5a2f17')));
  for (const s of [-1, 1]) { const rim = new THREE.Mesh(new THREE.TorusGeometry(.2, .06, 12, 28), gold), lens = new THREE.Mesh(new THREE.SphereGeometry(.19, 20, 14), mat('Gem:5FE8FF')); rim.position.set(s * .23, .26, .7); rim.rotation.y = s * .28; lens.position.copy(rim.position); lens.scale.z = .4; lens.rotation.y = s * .28; rim.castShadow = true; hat.add(rim, lens); }
  h.add(hat); g.handL = L.hand; g.handR = R.hand; g.head = h; return g;
}
// ---- il Portale del gioco
export async function portal(size = 10, turn = 0) { const g = new THREE.Group(); for (const k of ['portal_disc', 'portal_swirl', 'portal_a', 'portal_b', 'portal_c']) { const [, draw] = (await import('/art/gate.mjs')).gate[k] ?? []; if (!draw) { console.log('manca', k); continue; } const m = new THREE.Group(); draw(m); m.traverse(o => { if (o.isMesh) { o.material = mat(o.userData.tint); o.receiveShadow = !/Neon|Glass/.test(o.userData.tint); } }); if (k === 'portal_swirl') m.rotation.z = turn; g.add(m); } const z = new THREE.Box3().setFromObject(g), c = z.getCenter(new THREE.Vector3()), s = z.getSize(new THREE.Vector3()); g.position.sub(c); const o = new THREE.Group(); o.add(g); o.scale.setScalar(size / s.y); return o; }
// ---- montaggio
export function layers(W, H) {
  const c = document.createElement('canvas'); c.width = W; c.height = H; const x = c.getContext('2d'); document.body.append(c);
  const tmp = () => { const t = new OffscreenCanvas(W, H); return [t, t.getContext('2d')]; };
  const k = { c, x, W, H,
    sky(inner, outer, cx = .5, cy = .5, r = .75) { const g = x.createRadialGradient(cx * W, cy * H, 0, cx * W, cy * H, r * Math.max(W, H)); [].concat(inner, outer).forEach((v, i, a) => g.addColorStop(i / (a.length - 1), v)); x.fillStyle = g; x.fillRect(0, 0, W, H); },
    rays(cx, cy, n, color, a = .25, off = 0) { const [t, y] = tmp(), R = Math.hypot(W, H); for (let i = 0; i < n; i++) { const b = off + i / n * Math.PI * 2, w = Math.PI / n * (i % 2 ? .62 : 1); y.beginPath(); y.moveTo(cx * W, cy * H); y.lineTo(cx * W + Math.cos(b - w / 2) * R, cy * H + Math.sin(b - w / 2) * R); y.lineTo(cx * W + Math.cos(b + w / 2) * R, cy * H + Math.sin(b + w / 2) * R); const g = y.createRadialGradient(cx * W, cy * H, 0, cx * W, cy * H, R * .8); g.addColorStop(0, color); g.addColorStop(1, 'transparent'); y.fillStyle = g; y.fill(); } x.save(); x.globalAlpha = a; x.globalCompositeOperation = 'screen'; x.filter = `blur(${W / 500}px)`; x.drawImage(t, 0, 0); x.restore(); },
    draw(s, { blur = 0, alpha = 1, filter = '' } = {}) { x.save(); x.globalAlpha = alpha; x.filter = `${blur ? `blur(${blur * W}px)` : ''} ${filter}`.trim() || 'none'; x.drawImage(s, 0, 0); x.restore(); },
    outline(s, w, color) { const [t, y] = tmp(), d = w * W; for (let i = 0; i < 48; i++) y.drawImage(s, Math.cos(i / 48 * 6.2832) * d, Math.sin(i / 48 * 6.2832) * d); y.globalCompositeOperation = 'source-in'; y.fillStyle = color; y.fillRect(0, 0, W, H); x.drawImage(t, 0, 0); },
    shadow(s, dx, dy, blur, color = 'rgba(20,8,50,.55)') { const [t, y] = tmp(); y.drawImage(s, 0, 0); y.globalCompositeOperation = 'source-in'; y.fillStyle = color; y.fillRect(0, 0, W, H); x.save(); x.filter = `blur(${blur * W}px)`; x.drawImage(t, dx * W, dy * W); x.restore(); },
    bloom(s, blur, a, lift = 'brightness(.9) contrast(1.5)') { x.save(); x.globalCompositeOperation = 'screen'; x.globalAlpha = a; x.filter = `${lift} blur(${blur * W}px)`; x.drawImage(s, 0, 0); x.restore(); },
    glow(cx, cy, r, color, a = 1) { x.save(); x.globalCompositeOperation = 'screen'; x.globalAlpha = a; const g = x.createRadialGradient(cx * W, cy * H, 0, cx * W, cy * H, r * W); g.addColorStop(0, color); g.addColorStop(1, 'transparent'); x.fillStyle = g; x.fillRect(0, 0, W, H); x.restore(); },
    spark(cx, cy, r, color = '#fff', rot = 0) { x.save(); x.translate(cx * W, cy * H); x.rotate(rot); x.fillStyle = color; x.shadowColor = color; x.shadowBlur = r * W * .8; x.beginPath(); for (let i = 0; i < 4; i++) { const a = i * Math.PI / 2; x.lineTo(Math.cos(a) * r * W, Math.sin(a) * r * W); x.quadraticCurveTo(0, 0, Math.cos(a + Math.PI / 2) * r * W, Math.sin(a + Math.PI / 2) * r * W); } x.fill(); x.restore(); },
    vignette(a = .5, color = '20,6,50') { const g = x.createRadialGradient(W / 2, H / 2, Math.min(W, H) * .45, W / 2, H / 2, Math.hypot(W, H) * .56); g.addColorStop(0, `rgba(${color},0)`); g.addColorStop(1, `rgba(${color},${a})`); x.fillStyle = g; x.fillRect(0, 0, W, H); },
    text(t, cx, cy, size, { fill = ['#fff', '#ffe27a'], edge = '#231650', rot = 0, font = 'Titolo', align = 'center', wide = .2 } = {}) { x.save(); x.translate(cx * W, cy * H); x.rotate(rot); x.font = `${size * H}px ${font}`; x.textAlign = align; x.textBaseline = 'middle'; x.lineJoin = 'round'; const s = size * H; x.fillStyle = x.strokeStyle = 'rgba(12,4,36,.55)'; x.lineWidth = s * wide * 1.15; x.strokeText(t, 0, s * .1); x.strokeStyle = edge; x.lineWidth = s * wide; x.strokeText(t, 0, 0); x.fillText(t, 0, 0); x.strokeStyle = edge; x.strokeText(t, 0, s * .045); const g = x.createLinearGradient(0, -s * .42, 0, s * .42); fill.forEach((f, i) => g.addColorStop(i / (fill.length - 1), f)); x.fillStyle = g; x.fillText(t, 0, 0); x.restore(); },
  }; return k;
}

// ---- il mondo vero del gioco, dalla fotografia dei suoi pezzi
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
export async function world(file, snaps = ['mondo'], skip = () => false) {
  const parts = []; for (const l of (await (await fetch('/viv/' + file + '.txt')).text()).split('\n')) { if (!l.startsWith('PARTS')) continue; const at = l.indexOf('@'); if (!snaps.includes(l.slice(5, at))) continue; for (const p of l.slice(at + 1).trim().split('|')) if (p) { const f = p.split(';'); parts.push([f[0], f[1].split(',').map(Number), f[2].split(',').map(Number), f[3], +f[4], f[5], f[6]]); } }
  const need = new Set(parts.map(p => p[0])), geo = {}; await Promise.all((await (await fetch('/files.json')).json()).map(async f => { const g = await new GLTFLoader().loadAsync('/art/out/' + f); g.scene.traverse(o => { if (!o.isMesh) return; const n = need.has(o.name) ? o.name : o.parent && need.has(o.parent.name) ? o.parent.name : null; if (!n) return; const m = o.geometry.clone(); m.computeBoundingBox(); const s = new THREE.Vector3(), k = new THREE.Vector3(); m.boundingBox.getSize(s); m.boundingBox.getCenter(k); m.translate(-k.x, -k.y, -k.z); geo[n] = { m, s }; }); }));
  const cube = new THREE.BoxGeometry(), ball = new THREE.SphereGeometry(.5, 24, 16), cyl = new THREE.CylinderGeometry(.5, .5, 1, 40).rotateZ(Math.PI / 2), wedge = new THREE.BufferGeometry(); { const v = [[-.5, -.5, -.5], [.5, -.5, -.5], [-.5, -.5, .5], [.5, -.5, .5], [-.5, .5, .5], [.5, .5, .5]], t = [0, 1, 2, 1, 3, 2, 2, 3, 4, 3, 5, 4, 0, 4, 1, 1, 4, 5, 0, 2, 4, 1, 5, 3]; wedge.setAttribute('position', new THREE.Float32BufferAttribute(t.flatMap(i => v[i]), 3)); wedge.computeVertexNormals(); }
  const g = new THREE.Group(), mats = {}; for (const p of parts) { const [name, m, s, col, tr, kind, form] = p; if (tr >= .98 || skip(p)) continue; const e = geo[name], neon = kind === 'Neon', key = col + tr + kind; const mt = mats[key] ??= neon ? new THREE.MeshBasicMaterial({ color: '#' + col, side: 2, transparent: tr > 0, opacity: 1 - tr }) : new THREE.MeshStandardMaterial({ color: '#' + col, roughness: kind === 'Metal' ? .35 : .6, metalness: kind === 'Metal' ? .3 : 0, side: 2, transparent: tr > 0, opacity: 1 - tr, depthWrite: tr === 0 });
    const o = new THREE.Mesh(e ? e.m : form === 'Ball' ? ball : form === 'Cylinder' ? cyl : form === 'Wedge' ? wedge : cube, mt), k = e ? [0, 1, 2].map(i => { const v = e.s.getComponent(i); return v < 1e-3 ? 1 : s[i] / v; }) : s; o.matrixAutoUpdate = false; o.matrix.set(m[3], m[4], m[5], m[0], m[6], m[7], m[8], m[1], m[9], m[10], m[11], m[2], 0, 0, 0, 1).scale(new THREE.Vector3(...k)); o.castShadow = o.receiveShadow = !neon && tr < .3; o.name = name; g.add(o); }
  return g;
}
export function outdoors(w, { at = [0, 0, 60], reach = 170, from = [.55, 1, .75], sky = '#8fdcff', far = 900 } = {}) { // sole vero, ombre vere, foschia azzurra
  const s = new THREE.Scene(); s.environment = env; s.environmentIntensity = .5; s.fog = new THREE.Fog(sky, far * .3, far * 2.2); const sun = new THREE.DirectionalLight('#fff0d2', 3); sun.position.set(at[0] + from[0] * 400, at[1] + from[1] * 400, at[2] + from[2] * 400); sun.target.position.set(...at); sun.castShadow = true; sun.shadow.mapSize.set(4096, 4096); const k = sun.shadow.camera; k.left = k.bottom = -reach; k.right = k.top = reach; k.far = 1100; sun.shadow.bias = -.0008; sun.shadow.normalBias = .35; sun.shadow.radius = 2.5; s.add(sun, sun.target, new THREE.HemisphereLight('#d6f0ff', '#a890c8', 1.35)); if (w) s.add(w); return s;
}
