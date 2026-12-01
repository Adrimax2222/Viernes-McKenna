// Exporta los personajes 3D de web/src/people.js a Godot:
//   game/assets/models/characters/<id>.glb   (modelo con articulaciones con nombre)
//   game/assets/faces/<id>_<expr>_<boca><parpadeo>.jpg   (caras pintadas)
//
// Uso:  node tools/personajes/exportar.mjs [adri dalmau ...]
// Necesita Chrome o Edge instalado (se abre en modo headless) e internet para
// descargar three.js r128 del CDN, la misma versión que usa la web.
import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import { spawn } from "node:child_process";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..", "..");
const OUT_MODELS = path.join(ROOT, "game", "assets", "models", "characters");
const OUT_FACES = path.join(ROOT, "game", "assets", "faces");
const ALL = ["adri", "victor", "aleix", "gabriel", "dalmau", "joan", "valero"];
const ids = process.argv.slice(2).length ? process.argv.slice(2) : ALL;

const engine = fs.readFileSync(path.join(ROOT, "web", "src", "engine.js"), "utf8").replace(/\r\n/g, "\n");
// Solo las utilidades que usa people.js (V, clamp, lin, roundedBox, capsuleGeo, mesh, canvasTex)
const pick = (re) => { const m = engine.match(re); if (!m) throw new Error("No encuentro " + re); return m[0]; };
const helpers = [
  pick(/const V = [^\n]+/), pick(/const clamp = [^\n]+/), pick(/const lin = [^\n]+/),
  pick(/function roundedBox[\s\S]+?\n}\n/), pick(/function capsuleGeo[\s\S]+?\n}\n/),
  pick(/function mesh\([\s\S]+?\n}\n/), pick(/function canvasTex[\s\S]+?\n}\n/),
].join("\n");
const people = fs.readFileSync(path.join(ROOT, "web", "src", "people.js"), "utf8");

const page = `<!doctype html><meta charset="utf-8"><body>
<script src="https://cdn.jsdelivr.net/npm/three@0.128.0/build/three.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/three@0.128.0/examples/js/exporters/GLTFExporter.js"></script>
<script>
${helpers}
${people}
const IDS = ${JSON.stringify(ids)};
const post = (name, body) => fetch("/save?name=" + encodeURIComponent(name), { method: "POST", body });
// Lambert/Phong -> PBR sin metal (si no, Godot los pinta como plástico metalizado)
function toPBR(root) {
  const cache = new Map();
  root.traverse(o => {
    if (!o.isMesh) return;
    const m = o.material;
    if (cache.has(m)) { o.material = cache.get(m); return; }
    const phong = m.isMeshPhongMaterial;
    const n = new THREE.MeshStandardMaterial({
      color: m.color, map: m.map, transparent: m.transparent, opacity: m.opacity, alphaTest: m.alphaTest,
      side: m.side, depthWrite: m.depthWrite, metalness: 0,
      roughness: m.userData.roughness ?? (phong ? Math.max(0.12, 0.6 - (m.shininess || 30) / 250) : 0.82),
    });
    n.name = m.name || "";
    cache.set(m, n); o.material = n;
  });
}
function nameRig(id, rig) {
  rig.root.name = id; rig.hips.name = "hips"; rig.torso.name = "torso"; rig.neck.name = "neck"; rig.head.name = "head";
  const S = ["R", "L"];
  rig.legs.forEach((l, i) => { l.thigh.name = "thigh_" + S[i]; l.knee.name = "knee_" + S[i]; });
  rig.arms.forEach((a, i) => { a.sh.name = "shoulder_" + S[i]; a.el.name = "elbow_" + S[i]; a.hand.name = "hand_" + S[i]; });
  rig.root.traverse(o => { if (o.isMesh && o.material === rig.face) o.name = "face_mesh"; });
}
function flippedJpg(tex) {
  // El exportador de glTF voltea las texturas (flipY); las caras sueltas igual
  const src = tex.image, c = document.createElement("canvas"); c.width = src.width; c.height = src.height;
  const g = c.getContext("2d"); g.translate(0, c.height); g.scale(1, -1); g.drawImage(src, 0, 0);
  return new Promise(r => c.toBlob(r, "image/jpeg", 0.9));
}
(async () => {
  try {
    for (const id of IDS) {
      const rig = makePerson(id);
      nameRig(id, rig);
      toPBR(rig.root);
      rig.root.updateMatrixWorld(true);
      const glb = await new Promise(r => new THREE.GLTFExporter().parse(rig.root, r, { binary: true, maxTextureSize: 2048 }));
      await post("models/" + id + ".glb", glb);
      for (const e of ["neutral", "contento", "preocupado", "sorprendido"])
        for (const mo of [0, 1]) for (const bl of [0, 1])
          await post("faces/" + id + "_" + e + "_" + mo + bl + ".jpg", await flippedJpg(FaceTex.get(id, e, !!mo, !!bl)));
      await post("log", id + " ok");
    }
    await post("done", "1");
  } catch (err) { await post("error", String(err && err.stack || err)); }
})();
</script>`;

let browser;
const server = http.createServer((req, res) => {
  const url = new URL(req.url, "http://x");
  if (req.method === "GET") { res.writeHead(200, { "content-type": "text/html; charset=utf-8" }); res.end(page); return; }
  const chunks = [];
  req.on("data", c => chunks.push(c));
  req.on("end", () => {
    const name = url.searchParams.get("name"), body = Buffer.concat(chunks);
    res.end("ok");
    if (name === "log") console.log(body.toString());
    else if (name === "error") { console.error("ERROR en el navegador:\n" + body.toString()); finish(1); }
    else if (name === "done") finish(0);
    else {
      const [kind, file] = name.split("/");
      fs.writeFileSync(path.join(kind === "models" ? OUT_MODELS : OUT_FACES, file), body);
    }
  });
});
function finish(code) { if (browser) browser.kill(); server.close(); setTimeout(() => process.exit(code), 300); }

server.listen(0, "127.0.0.1", () => {
  const port = server.address().port;
  const candidates = [
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
    "/usr/bin/google-chrome", "/usr/bin/chromium", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
  ];
  const exe = process.env.CHROME || candidates.find(p => fs.existsSync(p));
  if (!exe) { console.error("No encuentro Chrome/Edge. Pon su ruta en la variable CHROME."); process.exit(1); }
  const tmp = fs.mkdtempSync(path.join(process.env.TEMP || "/tmp", "vm-export-"));
  browser = spawn(exe, ["--headless=new", "--disable-gpu", "--user-data-dir=" + tmp, `http://127.0.0.1:${port}/`], { stdio: "ignore" });
  setTimeout(() => { console.error("Tiempo agotado"); finish(1); }, 240000);
});
