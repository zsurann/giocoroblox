// Disegna i modelli, unisce i pezzi della stessa tinta e scrive i .glb da caricare e src/shared/Meshes.luau.
import fs from 'fs';
import * as THREE from 'three';
import { mergeGeometries, mergeVertices } from 'three/addons/utils/BufferGeometryUtils.js';
import { glb } from './glb.mjs';


function motionOf(m, scale) { // asse e perno nello spazio del modello
  const p = new THREE.Vector3(), q = new THREE.Quaternion(), { kind, axis, amount, speed, phase } = m.userData.motion; m.matrixWorld.decompose(p, q, new THREE.Vector3());
  return { kind, axis: new THREE.Vector3(+(axis === 'x'), +(axis === 'y'), +(axis === 'z')).applyQuaternion(q), pivot: p.multiplyScalar(scale), amount: kind === 'bob' ? amount * scale : amount, speed, phase };
}
export function pieces(draw, scale, height) { // [{ tint, geometry, motion }] nello spazio del modello
  const root = new THREE.Group(); draw(root); root.updateMatrixWorld(true); const groups = new Map();
  if (height) { const b = new THREE.Box3().setFromObject(root); scale = height / (b.max.y - b.min.y); }
  root.traverse(o => {
    if (!o.isMesh) return; let g = o.geometry.index ? o.geometry.toNonIndexed() : o.geometry.clone(); for (const k of Object.keys(g.attributes)) if (k !== 'position' && k !== 'normal') g.deleteAttribute(k);
    g.morphAttributes = {}; g.applyMatrix4(o.matrixWorld); g.scale(scale, scale, scale); g.normalizeNormals();
    if (o.matrixWorld.determinant() < 0) for (const a of Object.values(g.attributes)) for (let i = 0; i < a.count; i += 3) { const t = [a.getX(i), a.getY(i), a.getZ(i)]; a.setXYZ(i, a.getX(i + 1), a.getY(i + 1), a.getZ(i + 1)); a.setXYZ(i + 1, ...t); }
    const movers = []; for (let m = o; m; m = m.parent) if (m.userData.motion) movers.unshift(m); // dal più esterno
    const key = [o.userData.tint, ...movers.map(m => m.id)].join('|'); let e = groups.get(key);
    if (!e) groups.set(key, e = { tint: o.userData.tint, list: [], motions: movers.map(m => motionOf(m, scale)) });
    e.list.push(g);
  });
  return [...groups.values()].map(({ tint, list, motions }) => { const g = mergeVertices(mergeGeometries(list), 1e-3); g.computeBoundingBox(); return { tint, geometry: g, motions, triangles: g.index.count / 3 }; });
}

const OBJECTS = { lotus: 'lotus', hourglass: 'hourglass', crown: 'crown', butterfly: 'butterfly', sword: 'sword', world: 'world', carousel: 'carousel', orrery: 'orrery',
  musicbox: 'musicbox', genie: 'genie', dragon: 'dragon', mask: 'mask', balloon: 'balloon', train: 'train', lighthouse: 'lighthouse', ship: 'ship' };
const ERAS = ['viking', 'samurai', 'atlantis', 'neon', 'robot', 'mars', 'end'];
const F2 = (await import('./friends2.mjs')).friends2, pals = names => Object.fromEntries(names.map(k => ['pal_' + k, F2['pal_' + k]])); // caricati in due volte
const HERE = new URL('.', import.meta.url).pathname, GAME = HERE + '../', MARK = 10; // le tacche dicono scala e rotazione scelte da Roblox
// La luce dei pet, cotta nei vertici: chiara in alto, ombra viola-blu in basso e sotto le sporgenze. In lineare, come vuole glTF.
const UNDER = [.52, .40, .80];
export const shade = (p, n, lo, hi) => Float32Array.from(p, (_, i) => {
  const v = i - i % 3, t = (p[v + 1] - lo) / Math.max(hi - lo, 1e-6), lit = Math.min(1, Math.max(0, .15 + .95 * t + .35 * n[v + 1]));
  return (UNDER[i % 3] + (1 - UNDER[i % 3]) * lit) ** 2.2;
});
const num = v => String(+v.toFixed(3)).replace(/^-0$/, '0'), rgb = tint => { const h = parseInt(tint.split(':')[1], 16); return [h >> 16, h >> 8 & 255, h & 255].map(v => (v / 255) ** 2.2); };

function size(draw) { const g = new THREE.Group(); draw(g); g.updateMatrixWorld(true); const b = new THREE.Box3().setFromObject(g); return [b.getSize(new THREE.Vector3()), b.getCenter(new THREE.Vector3())]; }
// Le stelle della costellazione: punti della superficie il più lontani possibile tra loro, dal basso in alto.
function starsOf(list, count = 38) {
  const all = []; list.forEach(p => { if (p.tint.startsWith('Glass')) return; const a = p.geometry.attributes.position; for (let i = 0; i < a.count; i += 3) all.push([a.getX(i), a.getY(i), a.getZ(i)]); });
  const far = all.map(() => 1e9), out = []; let at = 0;
  while (out.length < count) { const s = all[at]; out.push(s); let best = -1; all.forEach((p, i) => { far[i] = Math.min(far[i], (p[0] - s[0]) ** 2 + (p[1] - s[1]) ** 2 + (p[2] - s[2]) ** 2); if (far[i] > best) { best = far[i]; at = i; } }); }
  return out.sort((a, b) => a[1] - b[1]).flat().map(v => +v.toFixed(1));
}
async function main() {
  const ids = JSON.parse(fs.readFileSync(HERE + 'assets.json', 'utf8')), files = {}, names = {}, models = {}, stars = {};
  for (const [id, file] of Object.entries(OBJECTS)) {
    const set = (await import(`./${file}.mjs`))[id]; files[id] = [];
    for (const [era, [name, draw]] of Object.entries(set)) {
      const key = era === 'base' ? id : `${id}_${era}`, [s, c] = size(draw); if (era !== 'base') names[key] = name;
      files[id].push(era === 'base' ? [key, g => { const n = new THREE.Group(); n.position.copy(c).negate(); g.add(n); draw(n); }, 3 / Math.max(s.x, s.y, s.z)] : [key, draw, Math.min(8.4 / s.y, 7.6 / s.x, 7.6 / s.z)]);
    }
  }
  const props = Object.assign({}, ...await Promise.all(['props', 'scenery', 'marks', 'folk', 'crafts', 'wonders', 'owner', 'marks2'].map(f => import(`./${f}.mjs`))));
  for (const era of ERAS) { // le epoche arrivate dopo stanno in un file loro, con i 16 oggetti
    files[era] = [];
    for (const [id, [name, draw]] of Object.entries((await import(`./era_${era}.mjs`))[era])) { const key = `${id}_${era}`, [s] = size(draw); names[key] = name; files[era].push([key, draw, Math.min(8.4 / s.y, 7.6 / s.x, 7.6 / s.z)]); }
  }
  const { places, stage } = await import('./stagecraft.mjs');
  Object.assign(props, { places, stage, worlds: (await import('./worlds.mjs')).worlds, lands: (await import('./lands.mjs')).lands, friends: (await import('./friends.mjs')).friends, friends2: pals(['kitsune', 'seahorse', 'salamander']), friends3: pals(['hologato', 'boltpup', 'martian', 'eternal']), ahead: (await import('./ahead.mjs')).ahead, plaza: (await import('./plaza.mjs')).plaza, hall: (await import('./hall.mjs')).hall, gate: (await import('./gate.mjs')).gate, voyage: (await import('./voyage.mjs')).voyage, guardian: (await import('./guardian.mjs')).guardian, thirteen: (await import('./thirteen.mjs')).thirteen, paradox: (await import('./paradox.mjs')).paradox }); // le icone nuove stanno in un file loro: quelle vecchie sono già caricate
  // Le icone della UI non sono piu' modelli 3D: sono i PNG esatti del pack in src/shared/IconPack.luau (art/gen-icons.py).
  for (const k of ['places', 'stage', 'scenery', 'wonders', 'people', 'works', 'worlds', 'lands', 'friends', 'friends2', 'friends3', 'ahead', 'plaza', 'hall', 'gate', 'bags', 'regal', 'fair', 'voyage', 'guardian', 'thirteen', 'paradox', 'owner']) files[k] = Object.entries(props[k]).map(([key, [, draw]]) => [key, draw, 1]);
  fs.mkdirSync(HERE + 'out', { recursive: true }); fs.mkdirSync(GAME + 'tests/assets', { recursive: true }); let total = 0;
  for (const [file, list] of Object.entries(files)) {
    const nodes = [], cube = new THREE.BoxGeometry(.4, .4, .4), cells = Math.ceil(Math.sqrt(list.length)), step = Math.max(...list.map(([, draw, k]) => { const [s] = size(draw); return Math.max(s.x, s.z) * k; })) + 2;
    const push = (name, g, tint, at, span) => { const p = Float32Array.from(g.attributes.position.array); for (let i = 0; i < p.length; i += 3) { p[i] += at[0]; p[i + 1] += at[1]; p[i + 2] += at[2]; } const normals = Float32Array.from(g.attributes.normal.array); nodes.push({ name, positions: p, normals, shade: span && shade(p, normals, span[0] + at[1], span[1] + at[1]), index: Uint32Array.from(g.index.array), color: rgb(tint) }); };
    [['mark_o', 0, 0, 0], ['mark_x', MARK, 0, 0], ['mark_y', 0, MARK, 0], ['mark_z', 0, 0, MARK]].forEach(([n, ...at]) => push(n, cube, 'Paint:FFFFFF', at));
    list.forEach(([key, draw, k], m) => {
      const at = [m % cells * step, 0, -Math.floor(m / cells) * step];
      const list = pieces(draw, k); if (names[key]) stars[key] = starsOf(list);
      const boxes = list.map(q => (q.geometry.computeBoundingBox(), q.geometry.boundingBox)), span = [Math.min(...boxes.map(q => q.min.y)), Math.max(...boxes.map(q => q.max.y))]; // una sfumatura sola per tutto il modello
      if (models[key]) throw new Error(`${key}: nome già usato`);
      models[key] = list.map((p, i) => {
        if (p.triangles > 19000) throw new Error(`${key} ${i}: troppi triangoli`); total += p.triangles; push(`${key}_${i + 1}`, p.geometry, p.tint, at, p.tint.startsWith('Neon') || p.tint.startsWith('Glass') ? undefined : span);
        const c = p.geometry.boundingBox.getCenter(new THREE.Vector3()), s = p.geometry.boundingBox.getSize(new THREE.Vector3());
        return `{"${p.tint}",${[c.x, c.y, c.z, ...[s.x, s.y, s.z].map(v => Math.max(v, .05))].map(num)}${p.motions.length ? `,{${p.motions.map(o => `{"${o.kind}",${[...o.axis, ...o.pivot, o.amount, o.speed, o.phase].map(num)}}`)}}` : ''}}`;
      });
    });
    fs.writeFileSync(`${HERE}out/${file}.glb`, glb(nodes));
    // La copia finta per il simulatore: girata e ingrandita apposta, così si prova anche il raddrizzamento.
    const K = 3.57; if (ids[file]) fs.writeFileSync(`${GAME}tests/assets/${ids[file]}.rbxmx`, `<roblox version="4"><Item class="Model" referent="M"><Properties><string name="Name">${file}</string></Properties>\n${nodes.map(n => { const lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9]; n.positions.forEach((v, i) => { lo[i % 3] = Math.min(lo[i % 3], v); hi[i % 3] = Math.max(hi[i % 3], v); }); const c = lo.map((v, i) => (v + hi[i]) / 2 * K), s = lo.map((v, i) => Math.max(hi[i] - v, .05) * K); return `<Item class="MeshPart" referent="${n.name}"><Properties><string name="Name">${n.name}</string><Vector3 name="size"><X>${num(s[0])}</X><Y>${num(s[1])}</Y><Z>${num(s[2])}</Z></Vector3><CoordinateFrame name="CFrame"><X>${num(-c[0] + 7)}</X><Y>${num(c[1] + 3)}</Y><Z>${num(-c[2])}</Z><R00>-1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>-1</R22></CoordinateFrame></Properties></Item>`; }).join('\n')}\n</Item></roblox>\n`);
    console.log(file, nodes.length - 4, 'mesh', (fs.statSync(`${HERE}out/${file}.glb`).size / 1e6).toFixed(1), 'MB');
  }
  fs.writeFileSync(GAME + 'src/shared/Meshes.luau', `--!strict
-- Generato da art/build.mjs: non modificarlo a mano. Ogni pezzo è { tinta, centro xyz, taglia xyz, movimenti? }.

export type Piece = { any }
local Meshes = {
	mark = ${MARK},
	assets = { ${Object.keys(files).map(f => `{ id = ${ids[f] ?? 0}, models = { ${files[f].map(([key]) => `"${key}"`).join(', ')} } }`).join(', ')} } :: { { id: number, models: { string } } },
	names = {
${Object.entries(names).map(([k, v]) => `		${k} = ${JSON.stringify(v)},`).join('\n')}
	} :: { [string]: string },
	stars = {} :: { [string]: { number } }, -- xyz in fila, dal basso in alto
	models = {} :: { [string]: { Piece } },
}
local S, M: any = Meshes.stars, Meshes.models
${Object.entries(stars).map(([k, v]) => `S.${k} = {${v}}`).join('\n')}
${Object.entries(models).map(([k, v]) => `M.${k} = {\n${v.join(',\n')},\n}`).join('\n')}

return Meshes
`);
  console.log('triangoli', total);
}
if (process.argv[1] === new URL(import.meta.url).pathname) await main();
