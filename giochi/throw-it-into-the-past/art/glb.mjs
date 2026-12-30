import fs from 'fs';
// nodi: [{name, positions: Float32Array, normals: Float32Array, index: Uint32Array, color:[r,g,b]}]
export function glb(nodes) {
  const chunks = [], views = [], acc = [], meshes = [], out = [], mats = []; let off = 0;
  const push = (arr, target) => { const b = Buffer.from(arr.buffer, arr.byteOffset, arr.byteLength), pad = (4 - b.length % 4) % 4; views.push({ buffer: 0, byteOffset: off, byteLength: b.length, target }); chunks.push(b, Buffer.alloc(pad)); off += b.length + pad; return views.length - 1; };
  nodes.forEach((n, i) => {
    const lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity]; n.positions.forEach((v, k) => { lo[k % 3] = Math.min(lo[k % 3], v); hi[k % 3] = Math.max(hi[k % 3], v); });
    const p = acc.push({ bufferView: push(n.positions, 34962), componentType: 5126, count: n.positions.length / 3, type: 'VEC3', min: lo, max: hi }) - 1;
    const q = acc.push({ bufferView: push(n.normals, 34962), componentType: 5126, count: n.normals.length / 3, type: 'VEC3' }) - 1;
    const x = acc.push({ bufferView: push(n.index, 34963), componentType: 5125, count: n.index.length, type: 'SCALAR' }) - 1;
    mats.push({ name: n.name, pbrMetallicRoughness: { baseColorFactor: [...n.color, 1], metallicFactor: 0, roughnessFactor: .5 } });
    const attributes = { POSITION: p, NORMAL: q }; // COLOR_0: la sfumatura dipinta, che Roblox moltiplica per la tinta del pezzo
    if (n.shade) attributes.COLOR_0 = acc.push({ bufferView: push(n.shade, 34962), componentType: 5126, count: n.shade.length / 3, type: 'VEC3' }) - 1;
    meshes.push({ name: n.name, primitives: [{ attributes, indices: x, material: i }] }); out.push({ name: n.name, mesh: i });
  });
  let j = Buffer.from(JSON.stringify({ asset: { version: '2.0' }, scene: 0, scenes: [{ nodes: out.map((_, i) => i) }], nodes: out, meshes, materials: mats, accessors: acc, bufferViews: views, buffers: [{ byteLength: off }] })); j = Buffer.concat([j, Buffer.alloc((4 - j.length % 4) % 4, 32)]);
  const bin = Buffer.concat(chunks), h = Buffer.alloc(20); h.write('glTF', 0); h.writeUInt32LE(2, 4); h.writeUInt32LE(28 + j.length + bin.length, 8); h.writeUInt32LE(j.length, 12); h.write('JSON', 16); const k = Buffer.alloc(8); k.writeUInt32LE(bin.length, 0); k.write('BIN\0', 4);
  return Buffer.concat([h, j, k, bin]);
}
