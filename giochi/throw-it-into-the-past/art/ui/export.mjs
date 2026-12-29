// Esporta i modelli del gioco in GLB per le immagini della UI (nome del nodo = "Materiale:RRGGBB").
// Uso, con `npm install` fatto in art/:  node art/ui/export.mjs <cartella>
import fs from 'fs';
import { pieces } from '../build.mjs';
import { glb } from '../glb.mjs';

const out = (process.argv[2] ?? '/tmp/ui-glb') + '/'; fs.mkdirSync(out, { recursive: true });
const rgb = t => { const h = parseInt(t.split(':')[1], 16); return [h >> 16, h >> 8 & 255, h & 255].map(v => (v / 255) ** 2.2); };
for (const f of ['friends', 'friends2', 'gate', 'crown', 'hourglass', 'voyage']) {
  const set = (await import(`../${f}.mjs`))[f];
  for (const [k, v] of Object.entries(set)) {
    const key = f === 'crown' || f === 'hourglass' ? (k === 'base' ? f : `${f}_${k}`) : k;
    const nodes = pieces(Array.isArray(v) ? v[1] : v, 1).map((p, i) => ({ name: `${p.tint}:${i}`, positions: Float32Array.from(p.geometry.attributes.position.array), normals: Float32Array.from(p.geometry.attributes.normal.array), index: Uint32Array.from(p.geometry.index.array), color: rgb(p.tint) }));
    fs.writeFileSync(out + key + '.glb', glb(nodes));
  }
}
