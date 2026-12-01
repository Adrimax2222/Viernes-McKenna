// Corrige los materiales de los .glb exportados desde la web (three.js r128).
// El exportador ponía metallic 0.5 / roughness 0.5 a todo lo que era Lambert o
// Phong, y en Godot eso se ve como plástico metalizado y oscuro. Aquí se pasan
// a PBR sin metal: mate en general y brillante en lo transparente (cristales).
//
// Uso: node tools/glb_sin_metal.mjs game/assets/models/street.glb [...]
import fs from "node:fs";

for (const file of process.argv.slice(2)) {
  const b = fs.readFileSync(file);
  if (b.readUInt32LE(0) !== 0x46546c67) throw new Error(file + " no es un .glb");
  const jsonLen = b.readUInt32LE(12);
  const j = JSON.parse(b.slice(20, 20 + jsonLen).toString("utf8"));
  const rest = b.slice(20 + jsonLen);                     // chunk binario tal cual
  let n = 0;
  for (const m of j.materials || []) {
    const p = (m.pbrMetallicRoughness ||= {});
    if ((p.metallicFactor ?? 1) === 0.5 && (p.roughnessFactor ?? 1) === 0.5) {
      const alpha = (p.baseColorFactor || [1, 1, 1, 1])[3];
      p.metallicFactor = 0;
      p.roughnessFactor = m.alphaMode === "BLEND" && alpha < 0.9 ? 0.12 : 0.82;
      n++;
    }
  }
  let txt = JSON.stringify(j);
  while (Buffer.byteLength(txt) % 4) txt += " ";
  const jb = Buffer.from(txt, "utf8");
  const head = Buffer.alloc(20);
  head.writeUInt32LE(0x46546c67, 0); head.writeUInt32LE(2, 4);
  head.writeUInt32LE(20 + jb.length + rest.length, 8);
  head.writeUInt32LE(jb.length, 12); head.writeUInt32LE(0x4e4f534a, 16);
  fs.writeFileSync(file, Buffer.concat([head, jb, rest]));
  console.log(`${file}: ${n} materiales corregidos`);
}
