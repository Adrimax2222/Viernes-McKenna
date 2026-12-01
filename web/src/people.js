// ============================================================================
// Personajes 3D estilo PS2: cabeza esculpida con cara pintada a mano (canvas),
// pelo hecho con tarjetas de mechones con transparencia, ropa con texturas
// (costuras, bolsillos, bloques de color), manos con dedos y accesorios.
// Basados en "Referencias Protas" (fotos e ilustraciones del equipo).
// ============================================================================

const LOOKS = {
  adri: {
    skin: "#e2b08a", skinD: "#b88260", hair: "#1c1512", hairHi: "#4a3a30", eye: "#3a2414", brow: "#18110e", lip: "#b56d5c",
    width: 1.12, belly: 1.06, height: 1.0, hairStyle: "short", beard: "full", glasses: "black",
    pants: "#2b3446", shoes: "#e6e3dc", blip: 0.82,
  },
  victor: {
    skin: "#efc6a6", skinD: "#c99878", hair: "#a8834a", hairHi: "#e0c58a", eye: "#5a3d22", brow: "#7a5c34", lip: "#c47f6c",
    width: 1.02, belly: 0.95, height: 1.03, hairStyle: "long", beard: "stubble", glasses: "clear",
    pants: "#1f1f22", shoes: "#9a9a9a", blip: 1.0,
  },
  aleix: {
    skin: "#d9a47e", skinD: "#a9744f", hair: "#2a1b14", hairHi: "#6a4a34", eye: "#3a2414", brow: "#1e140e", lip: "#b06a58",
    width: 0.95, belly: 0.94, height: 1.0, hairStyle: "verylong", beard: "goatee", glasses: "black", bigNose: true,
    pants: "#2a2a2e", shoes: "#8d8d8d", blip: 1.12,
  },
  gabriel: {
    skin: "#f1ccb0", skinD: "#cfa084", hair: "#a8874f", hairHi: "#e6cf96", eye: "#4f8a4a", brow: "#8a6c3e", lip: "#c98070",
    width: 1.12, belly: 0.9, height: 1.0, hairStyle: "messy", beard: "none", glasses: "round",
    pants: "#161618", shoes: "#2a2a2a", blip: 1.28,
  },
  // ---- Secundarios de la primera misión ----
  // Dalmau: profe de informática. Alto, delgado, cara fina y pequeña, pelo negro
  // largo peinado hacia atrás (sin llegar a colgar) y ropa muy elegante.
  dalmau: {
    skin: "#e8bd99", skinD: "#bf8d6b", hair: "#0d0a09", hairHi: "#3b322d", eye: "#2e2016", brow: "#0f0b09", lip: "#b8705c",
    width: 0.88, belly: 0.84, height: 1.1, headS: 0.94, faceW: 0.88, hairStyle: "medium", beard: "none", glasses: null, leather: true,
    outfit: { kind: "coat", body: "#2a2c33", sleeve: "#2a2c33", trim: "#17181c", shirt: "#ece9e2", tie: "#5c1f2c", square: "#c9a24a" },
    pants: "#202126", shoes: "#121212", blip: 0.9,
  },
  // Joan Botella: profe de otro insti. Bajito, feo, casi calvo, gafitas pequeñas.
  joan: {
    skin: "#efc2a0", skinD: "#c4977a", hair: "#6e6254", hairHi: "#a39684", eye: "#3a2a1a", brow: "#4a3a2c", lip: "#b97563",
    width: 1.12, belly: 1.2, height: 0.9, headS: 1.04, hairStyle: "bald", beard: "stubble", glasses: "small", bigNose: true, age: true, leather: true,
    outfit: { kind: "cardigan", body: "#8b7a48", sleeve: "#8b7a48", trim: "#5c4c2a", shirt: "#a9b9cf" },
    pants: "#5a4632", shoes: "#3a2a1e", blip: 1.12,
  },
  valero: {
    skin: "#e9bd9c", skinD: "#bd8f70", hair: "#cfcac1", hairHi: "#ffffff", eye: "#3d3a36", brow: "#bdb7ad", lip: "#b87563",
    width: 1.16, belly: 1.2, height: 0.96, hairStyle: "short", beard: "moustache", beardCol: "#d8d3ca", glasses: null, age: true, hat: { kind: "baker", col: "#f4f2ec" },
    outfit: { kind: "baker", body: "#f1efe8", sleeve: "#f1efe8", trim: "#bfb9ad" },
    pants: "#3b3c42", shoes: "#2a2622", blip: 0.68,
  },
};

const HEAD_R = 0.112;
const lam = (c, o = {}) => new THREE.MeshLambertMaterial(Object.assign({ color: lin(c) }, o));
const texLam = (tex, o = {}) => new THREE.MeshLambertMaterial(Object.assign({ map: tex }, o));
function seeded(seed) { let h = seed | 0; return () => { h = Math.imul(h ^ (h >>> 15), 2246822507); h = Math.imul(h ^ (h >>> 13), 3266489909); h ^= h >>> 16; return (h >>> 0) / 4294967296; }; }

// ---- Cabeza esculpida --------------------------------------------------------------
// Parte de una esfera y le da forma de cráneo/cara: frente, arco de las cejas,
// cuencas, pómulos, nariz, labios, mandíbula y barbilla. Las UV no cambian,
// así que la cara pintada (centrada en u=0.25) queda en su sitio.
function sculptHead(geo, L, r = HEAD_R) {
  const p = geo.attributes.position, v = new THREE.Vector3();
  const g = (x, y, cx, cy, sx, sy) => Math.exp(-(((x - cx) / sx) ** 2) - (((y - cy) / sy) ** 2));
  const nose = L.bigNose ? 1.35 : 1;
  for (let i = 0; i < p.count; i++) {
    v.fromBufferAttribute(p, i).divideScalar(r);
    let { x, y, z } = v;
    const front = clamp(z * 1.4, 0, 1);
    // cráneo algo más largo por detrás y cara más plana
    if (z < 0) z *= 1.1; else z *= 0.9;
    y *= 1.14;
    // mandíbula y barbilla
    if (y < -0.1) { const k = Math.min(1, (-0.1 - y) / 0.9); x *= 1 - 0.4 * k * k * (L.width > 1.05 ? 0.8 : 1); if (z > 0) z *= 1 - 0.12 * k; }
    z += 0.07 * g(x, y, 0, -0.98, 0.22, 0.12) * front;                        // barbilla
    z += 0.07 * g(x, y, 0, 0.36, 0.5, 0.07) * front;                          // arco de las cejas
    for (const s of [-1, 1]) {
      z -= 0.045 * g(x, y, s * 0.36, 0.1, 0.17, 0.1) * front;                // cuencas de los ojos
      z += 0.06 * g(x, y, s * 0.5, -0.12, 0.16, 0.14) * front;               // pómulos
    }
    z += 0.3 * nose * g(x, y, 0, -0.24, 0.1 * nose, 0.2) * front;          // nariz
    z += 0.05 * nose * g(x, y, 0, -0.42, 0.18, 0.06) * front;                 // aletas
    z += 0.05 * g(x, y, 0, -0.6, 0.2, 0.05) * front;                          // labio superior
    z += 0.04 * g(x, y, 0, -0.72, 0.17, 0.05) * front;                        // labio inferior
    p.setXYZ(i, x * r * L.width * 0.96, y * r, z * r);
  }
  geo.computeVertexNormals(); return geo;
}

// ---- Cara pintada (semirrealista) ------------------------------------------------------
const FaceTex = (() => {
  const cache = {};
  const W = 1024, H = 512, CX = 256;            // frente de la cara en u = 0.25
  const EY = 254, BY = 214, NY = 300, MY = 340; // ojos, cejas, nariz, boca
  function paint(id, expr, mouthOpen, blink) {
    const L = LOOKS[id], R = seeded(id.length * 7919);
    return canvasTex(W, H, (g) => {
      g.fillStyle = L.skin; g.fillRect(0, 0, W, H);
      // sombreado suave: laterales, sienes, debajo de la mandíbula
      const side = g.createLinearGradient(CX - 256, 0, CX + 256, 0);
      side.addColorStop(0, "rgba(90,40,20,0.28)"); side.addColorStop(0.35, "rgba(90,40,20,0)"); side.addColorStop(0.65, "rgba(90,40,20,0)"); side.addColorStop(1, "rgba(90,40,20,0.28)");
      g.fillStyle = side; g.fillRect(0, 0, W / 2, H);
      const low = g.createLinearGradient(0, 360, 0, 470); low.addColorStop(0, "rgba(80,40,25,0)"); low.addColorStop(1, "rgba(80,40,25,0.35)");
      g.fillStyle = low; g.fillRect(0, 360, W, 152);
      // mejillas cálidas
      for (const s of [-1, 1]) { const rg = g.createRadialGradient(CX + s * 62, 300, 2, CX + s * 62, 300, 40); rg.addColorStop(0, "rgba(220,110,90,0.12)"); rg.addColorStop(1, "rgba(220,110,90,0)"); g.fillStyle = rg; g.fillRect(CX + s * 62 - 40, 260, 80, 80); }
      // poros / variación de piel
      for (let i = 0; i < 1400; i++) { g.fillStyle = `rgba(${R() < 0.5 ? "120,60,40" : "255,230,210"},${0.04 + R() * 0.04})`; g.fillRect(R() * W, R() * H, 2, 2); }
      g.lineCap = "round"; g.lineJoin = "round";
      // barba
      if (L.beard === "full" || L.beard === "stubble") {
        const full = L.beard === "full";
        for (let i = 0; i < (full ? 9000 : 3000); i++) {
          const dx = (R() * 2 - 1) * 175, ax = Math.abs(dx);
          const top = ax < 50 ? MY - 4 : ax < 110 ? MY - 4 - (ax - 50) * 0.9 : 262 - (ax - 110) * 0.1;
          const bot = 450 - ax * 0.4;
          const y = top + R() * (bot - top), x = CX + dx;
          if (Math.abs(dx) < 28 && Math.abs(y - MY) < 10) continue;
          g.strokeStyle = full ? `rgba(${30 + R() * 30},${20 + R() * 15},${15 + R() * 10},${0.55 + R() * 0.4})` : `rgba(120,90,55,${0.25 + R() * 0.3})`;
          g.lineWidth = full ? 1.6 : 1.2; g.beginPath(); g.moveTo(x, y); g.lineTo(x + (R() - 0.5) * 3, y + (full ? 5 : 2.5)); g.stroke();
        }
        // bigote
        for (let i = 0; i < (full ? 600 : 160); i++) { const x = CX - 30 + R() * 60, y = MY - 16 + R() * 9 + Math.abs(x - CX) * 0.15; g.strokeStyle = full ? "rgba(30,20,15,0.8)" : "rgba(120,90,55,0.35)"; g.lineWidth = 1.4; g.beginPath(); g.moveTo(x, y); g.lineTo(x + (x < CX ? -2 : 2), y + 4); g.stroke(); }
      }
      if (L.beard === "goatee") {
        g.fillStyle = L.hair;
        for (let i = 0; i < 900; i++) { const x = CX - 14 + R() * 28, y = MY + 16 + R() * 44; if (Math.abs(x - CX) > 14 - (y - MY - 16) * 0.15) continue; g.fillRect(x, y, 1.6, 4); }
        for (let i = 0; i < 300; i++) { const x = CX - 28 + R() * 56, y = MY - 13 + R() * 5 + Math.abs(x - CX) * 0.12; g.fillRect(x, y, 1.4, 3.5); }
      }
      // nariz: sombra lateral, fosas y brillo
      g.fillStyle = "rgba(110,55,35,0.32)"; g.beginPath(); g.ellipse(CX - 13, NY - 18, 7, 32, 0.05, 0, Math.PI * 2); g.fill();
      g.fillStyle = "rgba(110,55,35,0.25)"; g.beginPath(); g.ellipse(CX, NY + 2, 18, 7, 0, 0, Math.PI * 2); g.fill();
      
      g.fillStyle = "rgba(70,30,20,0.6)"; for (const s of [-1, 1]) { g.beginPath(); g.ellipse(CX + s * 9, NY + 6, 5, 2.6, s * 0.3, 0, Math.PI * 2); g.fill(); }
      g.fillStyle = "rgba(255,240,225,0.35)"; g.beginPath(); g.ellipse(CX + 3, NY - 18, 3, 16, 0, 0, Math.PI * 2); g.fill();
      // ojos
      const open = blink ? 0 : expr === "sorprendido" ? 14 : expr === "contento" ? 7 : 10.5;
      for (const s of [-1, 1]) {
        const x = CX + s * 47, w = 23;
        g.fillStyle = "rgba(110,55,35,0.22)"; g.beginPath(); g.ellipse(x, EY - 2, 26, 16, 0, 0, Math.PI * 2); g.fill(); // cuenca
        if (open > 0) {
          g.save(); g.beginPath(); g.moveTo(x - w, EY + 1); g.quadraticCurveTo(x - 2, EY - open * 1.5, x + w, EY - 1); g.quadraticCurveTo(x, EY + open * 1.1, x - w, EY + 1); g.closePath();
          g.fillStyle = "#f1e9df"; g.fill(); g.clip();
          const ir = expr === "sorprendido" ? 8.5 : 9.8;
          g.fillStyle = L.eye; g.beginPath(); g.arc(x + s * -1, EY, ir, 0, Math.PI * 2); g.fill();
          g.fillStyle = "#080404"; g.beginPath(); g.arc(x + s * -1, EY, ir * 0.48, 0, Math.PI * 2); g.fill();
          g.fillStyle = "rgba(0,0,0,0.35)"; g.fillRect(x - w, EY - 20, w * 2, 20 - open * 0.6);
          g.fillStyle = "#fff"; g.beginPath(); g.arc(x + 2.5, EY - 3, 2, 0, Math.PI * 2); g.fill();
          g.restore();
        }
        g.strokeStyle = "#140a06"; g.lineWidth = open > 0 ? 5.6 : 3.6; g.beginPath(); g.moveTo(x - w - 1, EY + 1); g.quadraticCurveTo(x - 2, EY - open * 1.5 - 1, x + w + 2, EY - 2); g.stroke();
        if (open > 0) { g.strokeStyle = "rgba(90,45,30,0.6)"; g.lineWidth = 1.4; g.beginPath(); g.moveTo(x - w * 0.7, EY + open * 0.8); g.quadraticCurveTo(x, EY + open * 1.2 + 1, x + w * 0.8, EY + open * 0.5); g.stroke(); }
        g.strokeStyle = "rgba(90,45,30,0.45)"; g.lineWidth = 1.6; g.beginPath(); g.moveTo(x - w * 0.8, EY - open - 7); g.quadraticCurveTo(x, EY - open - 12, x + w, EY - open - 5); g.stroke();
        if (expr === "contento") { g.strokeStyle = "rgba(90,45,30,0.45)"; g.beginPath(); g.moveTo(x - w * 0.6, EY + 11); g.quadraticCurveTo(x, EY + 15, x + w * 0.7, EY + 9); g.stroke(); }
      }
      // cejas (pelo a pelo)
      for (const s of [-1, 1]) {
        const x = CX + s * 46, inner = expr === "preocupado" ? -7 : expr === "sorprendido" ? -8 : 0, outer = expr === "preocupado" ? 4 : expr === "sorprendido" ? -8 : 0;
        const thick = id === "adri" ? 8 : id === "aleix" || id === "valero" ? 7 : 6;
        for (let i = 0; i < 260; i++) {
          const t = R(), bx = x - s * 20 + s * 44 * t, by = BY + (t < 0.5 ? inner * (1 - t * 2) : outer * (t - 0.5) * 2) - Math.sin(t * Math.PI) * 5 + (R() - 0.5) * thick;
          g.strokeStyle = L.brow; g.globalAlpha = 0.7 + R() * 0.3; g.lineWidth = 2.4; g.beginPath(); g.moveTo(bx, by); g.lineTo(bx + s * 5, by - 1.5); g.stroke();
        }
        g.globalAlpha = 1;
      }
      // boca
      g.strokeStyle = "rgba(80,30,25,0.85)"; g.lineWidth = 2.6; g.fillStyle = L.lip;
      if (expr === "sorprendido" || mouthOpen) {
        const h = expr === "sorprendido" ? 9 : 6, w = expr === "contento" ? 22 : expr === "sorprendido" ? 10 : 16;
        g.fillStyle = "#4a1712"; g.beginPath(); g.ellipse(CX, MY + 2, w, h, 0, 0, Math.PI * 2); g.fill();
        if (expr === "contento" || mouthOpen) { g.fillStyle = "#f3ece2"; g.fillRect(CX - w * 0.7, MY - h + 2, w * 1.4, 3); }
        g.strokeStyle = L.lip; g.lineWidth = 3; g.beginPath(); g.ellipse(CX, MY + 2, w + 1, h + 1, 0, 0, Math.PI * 2); g.stroke();
      } else {
        const curve = expr === "contento" ? 8 : expr === "preocupado" ? -5 : 2, w = expr === "contento" ? 24 : 20;
        g.fillStyle = L.lip; g.beginPath(); g.moveTo(CX - w, MY); g.quadraticCurveTo(CX, MY - 8, CX + w, MY); g.quadraticCurveTo(CX, MY + 10 + curve * 0.5, CX - w, MY); g.fill();
        g.beginPath(); g.moveTo(CX - w, MY - curve * 0.3); g.quadraticCurveTo(CX, MY + curve, CX + w, MY - curve * 0.3); g.stroke();
        g.fillStyle = "rgba(255,230,220,0.35)"; g.beginPath(); g.ellipse(CX + 3, MY + 5, 7, 2, 0, 0, Math.PI * 2); g.fill();
      }
      // bigote poblado (Valero) y arrugas de la edad
      if (L.beard === "moustache") {
        for (let i = 0; i < 1600; i++) {
          const t = R() * 2 - 1, x = CX + t * 46, y = MY - 22 + Math.abs(t) * 14 + R() * 16;
          g.strokeStyle = R() < 0.3 ? "#9a948a" : L.beardCol; g.globalAlpha = 0.75 + R() * 0.25; g.lineWidth = 2;
          g.beginPath(); g.moveTo(x, y); g.lineTo(x + t * 4, y + 6 + R() * 4); g.stroke();
        }
        g.globalAlpha = 1;
      }
      if (L.age) {
        g.strokeStyle = "rgba(110,60,40,0.35)"; g.lineWidth = 1.6;
        for (let i = 0; i < 3; i++) { g.beginPath(); g.moveTo(CX - 70, BY - 26 - i * 13); g.quadraticCurveTo(CX, BY - 32 - i * 13, CX + 70, BY - 26 - i * 13); g.stroke(); }
        for (const s of [-1, 1]) { for (let i = 0; i < 3; i++) { g.beginPath(); g.moveTo(CX + s * 72, EY - 6 + i * 7); g.lineTo(CX + s * 88, EY - 10 + i * 9); g.stroke(); }
          g.beginPath(); g.moveTo(CX + s * 22, NY + 4); g.quadraticCurveTo(CX + s * 40, MY, CX + s * 34, MY + 22); g.stroke(); }
      }
      // orejas: sombra de pabellón (en los laterales de la textura)
      for (const ux of [CX + 256, CX - 256 + W]) { g.fillStyle = "rgba(110,55,35,0.25)"; g.beginPath(); g.ellipse(ux % W, 270, 14, 30, 0, 0, Math.PI * 2); g.fill(); }
    });
  }
  return { get(id, expr, mouth, blink) { const k = `${id}|${expr}|${mouth ? 1 : 0}|${blink ? 1 : 0}`; return cache[k] || (cache[k] = paint(id, expr, mouth, blink)); } };
})();

// ---- Pelo: textura de mechones + casco + tarjetas -----------------------------------
const HairTex = {};
function hairTexture(L) {
  const k = L.hair + L.hairHi; if (HairTex[k]) return HairTex[k];
  const t = canvasTex(256, 512, (g, w, h) => {
    g.clearRect(0, 0, w, h);
    const R = seeded(k.length * 131);
    for (let i = 0; i < 520; i++) {
      const x = R() * w, len = h * (0.55 + R() * 0.45), hi = R() < 0.25;
      g.strokeStyle = hi ? L.hairHi : L.hair; g.globalAlpha = 0.55 + R() * 0.45; g.lineWidth = 1.5 + R() * 3.5;
      g.beginPath(); g.moveTo(x, 0); g.bezierCurveTo(x + (R() - 0.5) * 20, len * 0.4, x + (R() - 0.5) * 24, len * 0.7, x + (R() - 0.5) * 30, len); g.stroke();
    }
    g.globalAlpha = 1;
    // sombra en la raíz
    const gr = g.createLinearGradient(0, 0, 0, 60); gr.addColorStop(0, "rgba(0,0,0,0.35)"); gr.addColorStop(1, "rgba(0,0,0,0)");
    g.globalCompositeOperation = "source-atop"; g.fillStyle = gr; g.fillRect(0, 0, w, 60); g.globalCompositeOperation = "source-over";
  });
  t.wrapS = THREE.RepeatWrapping;
  return (HairTex[k] = t);
}
// Casco de pelo (cubre el cuero cabelludo; línea del pelo según el estilo)
function hairCapGeo(style) {
  const r = HEAD_R, g = new THREE.SphereGeometry(r, 64, 40), p = g.attributes.position, d = new THREE.Vector3();
  const out = { short: 1.1, messy: 1.11, long: 1.07, verylong: 1.08, medium: 1.13, bald: 1.018 }[style];
  function line(az) {
    const a = Math.abs(az);
    if (style === "short") return a < 1.2 ? 0.5 - 0.04 * Math.sin(az * 9) : a < 2.0 ? 0.18 - (a - 1.2) * 0.4 : -0.3;
    if (style === "medium") return a < 1.0 ? 0.7 - 0.05 * Math.cos(az * 3) * (a > 0.35 ? 1 : 0.2) : a < 1.7 ? 0.62 - (a - 1.0) * 1.0 : -0.3;
    if (style === "messy") return a < 1.2 ? 0.42 - 0.1 * Math.abs(Math.sin(az * 5)) : a < 2.0 ? 0.15 - (a - 1.2) * 0.3 : -0.3;
    if (a < 0.08) return 0.9;
    if (a < 0.7) return 0.8 - (a - 0.08) * 0.9;
    return a < 1.3 ? 0.24 - (a - 0.7) * 0.5 : -1.2;
  }
  for (let i = 0; i < p.count; i++) {
    d.fromBufferAttribute(p, i).normalize();
    const az = Math.atan2(d.x, d.z);
    // calvo: solo una corona de pelo en los lados y la nuca
    const k = style === "bald" ? clamp((Math.abs(az) - 1.05) / 0.15, 0, 1) * clamp((0.3 - d.y) / 0.06, 0, 1) * clamp((d.y + 0.42) / 0.06, 0, 1) : clamp((d.y - line(az)) / 0.05 + 0.5, 0, 1);
    let R = r * (0.92 + (out - 0.92) * k) * (d.y > 0.3 ? 1 + 0.05 * (d.y - 0.3) : 1);
    if (style === "short" || style === "messy") {
      // pelo corto esculpido (estilo PS2): mechones en relieve y volumen arriba/delante
      const el = Math.asin(clamp(d.y, -1, 1));
      const clump = Math.sin(az * 7 + Math.sin(el * 5) * 1.5) * Math.sin(el * 9 + az * 2) * (style === "messy" ? 0.05 : 0.03);
      const tuft = Math.max(0, d.y - 0.35) * Math.max(0, d.z + 0.2) * (style === "messy" ? 0.22 : 0.16);
      R *= 1 + k * (clump + tuft + 0.02);
    }
    const jk = Math.min(1, Math.max(0, (-0.1 - d.y * 1.12) / 0.9));   // la nuca sigue la mandíbula más fina
    p.setXYZ(i, d.x * R * (1 - 0.4 * jk * jk), d.y * R * 1.12, d.z * R * (d.z < 0 ? 1.08 : 0.94));
  }
  g.computeVertexNormals(); return g;
}
// Tarjetas de mechones: tiras que siguen el cráneo y luego caen
function hairCards(style, L) {
  const R = seeded(style.length * 4241 + L.hair.length);
  const pos = [], uv = [], idx = [];
  const r = HEAD_R * 1.12;
  function card(az, el, len, width, mode, wave = 0, dirX = 0) {
    const segs = 8, pts = [];
    let p = new THREE.Vector3(Math.cos(el) * Math.sin(az), Math.sin(el), Math.cos(el) * Math.cos(az)).multiplyScalar(r);
    p.y *= 1.12; if (p.z > 0) p.z *= 0.94; else p.z *= 1.08;
    for (let i = 0; i <= segs; i++) {
      const t = i / segs;
      let q;
      if (mode === "fall") {
        // sigue el cráneo hasta la altura de las orejas y luego cae
        const e = el - t * 2.4;
        if (e > -0.15) { q = new THREE.Vector3(Math.cos(e) * Math.sin(az), Math.sin(e), Math.cos(e) * Math.cos(az)).multiplyScalar(r * 1.02); q.y *= 1.12; if (q.z > 0) q.z *= 0.94; else q.z *= 1.08; }
        else { const prev = pts[pts.length - 1]; const out = new THREE.Vector3(Math.sin(az), 0, Math.cos(az)).multiplyScalar(0.004 + 0.002 * t); q = prev.clone().add(out); q.y -= len / segs * 1.6; q.x += Math.sin(t * 9 + az * 3) * wave; }
      } else if (mode === "sweep") {
        // peinado hacia atrás: el mechón gira alrededor del eje izquierda-derecha
        // pegado al cráneo, de la frente a la coronilla y baja hasta la nuca
        const a = (len * t) / r, ca = Math.cos(a), sa = Math.sin(a);
        const d0 = new THREE.Vector3(Math.cos(el) * Math.sin(az), Math.sin(el), Math.cos(el) * Math.cos(az));
        const d = new THREE.Vector3(d0.x * (1 - 0.25 * t), d0.y * ca + d0.z * sa, -d0.y * sa + d0.z * ca);
        q = d.multiplyScalar(r * (1.015 + 0.05 * Math.sin(t * Math.PI) * (1 - t * 0.5) + 0.012 * t)); q.y *= 1.12; if (q.z > 0) q.z *= 0.94; else q.z *= 1.08;
        if (t > 0.85) q.z -= 0.012 * (t - 0.85) / 0.15;
      } else {
        // pelo corto: sale hacia arriba/delante
        const n = p.clone().normalize();
        // tangente: hacia delante/arriba (tupé) o hacia abajo (flequillo), pegada al cráneo
        const dir = mode === "fringe" ? new THREE.Vector3(0, -1, 0.35) : mode === "back" ? new THREE.Vector3(Math.sin(az) * 0.25, -0.15, -1) : mode === "comb" ? new THREE.Vector3(1, -0.1, 0.1) : new THREE.Vector3(Math.sin(az) * 0.3 + dirX, 0.5, Math.cos(az) * 0.8 + 0.4);
        dir.addScaledVector(n, -dir.dot(n)).normalize();
        q = p.clone().addScaledVector(dir, len * t).addScaledVector(n, len * (mode === "fringe" ? 0.12 : mode === "back" ? 0.22 : mode === "comb" ? 0.0 : 0.35) * Math.sin(t * 2.2) + 0.003);
      }
      pts.push(q);
    }
    const side = new THREE.Vector3(Math.cos(az), 0, -Math.sin(az)).multiplyScalar(width / 2), base = pos.length / 3;
    const u0 = R() * 0.8;
    pts.forEach((q, i) => {
      const t = i / segs, w = 1 - t * 0.55;
      pos.push(q.x - side.x * w, q.y, q.z - side.z * w, q.x + side.x * w, q.y, q.z + side.z * w);
      uv.push(u0, 1 - t, u0 + 0.2, 1 - t);
    });
    for (let i = 0; i < segs; i++) { const a = base + i * 2; idx.push(a, a + 1, a + 2, a + 1, a + 3, a + 2); }
  }
  if (style === "long" || style === "verylong") {
    const len = style === "long" ? 0.34 : 0.42, wave = style === "verylong" ? 0.004 : 0.001;
    for (let i = 0; i < 70; i++) {
      const az = (i / 70) * Math.PI * 2;
      if (Math.abs(Math.atan2(Math.sin(az), Math.cos(az))) < 0.75) continue;
      card(az + (R() - 0.5) * 0.08, 1.2 + R() * 0.25, len * (0.85 + R() * 0.25), 0.05, "fall", wave);
    }
    // mechones delanteros con raya al medio (enmarcan la cara)
    for (const s of [-1, 1]) for (let i = 0; i < 9; i++) card(s * (0.78 + i * 0.07), 1.25 - i * 0.03, len * (0.7 + R() * 0.3), 0.045, "fall", wave);
  } else if (style === "medium") {
    // melena negra hacia atrás: mechones que siguen el cráneo y acaban en la nuca, sin colgar
    // mechones que salen de la frente y las sienes y van hacia la nuca
    for (let i = 0; i < 110; i++) {
      const az = (R() - 0.5) * 2.5, el = 0.63 - Math.abs(az) * 0.1 + R() * 0.08;
      card(az, el, 0.26 + R() * 0.07 - Math.abs(az) * 0.04, 0.042, "sweep");
    }
    // puntas en la nuca, un poco largas, por detrás de las orejas
    for (let i = 0; i < 26; i++) {
      const az = Math.PI + (R() - 0.5) * 2.0;
      card(az, 0.15 + R() * 0.25, 0.08 + R() * 0.04, 0.05, "fall", 0.001);
    }
  } else if (style === "bald") {
    for (let i = 0; i < 40; i++) { const sd = R() < 0.5 ? -1 : 1, az = sd * (1.15 + R() * 1.9), el = -0.15 + R() * 0.38; card(az, el, 0.025 + R() * 0.015, 0.035, "back"); }
    for (let i = 0; i < 5; i++) card(-0.9 + i * 0.05, 0.55 + i * 0.07, 0.06, 0.01, "comb");  // cuatro pelos peinados de lado
  } else if (style === "short") {
    // el volumen lo da el casco esculpido; solo unas puntas sueltas en el tupé
    for (let i = 0; i < 26; i++) { const az = (R() - 0.5) * 1.6, el = 0.75 + R() * 0.4; card(az, el, 0.035 + R() * 0.02, 0.03, "up", 0, 0.2); }
  } else {
    for (let i = 0; i < 30; i++) { const az = (R() - 0.5) * Math.PI * 1.2, el = 0.7 + R() * 0.6; card(az, el, 0.035 + R() * 0.02, 0.04, "up", 0, (R() - 0.5) * 0.6); }
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute("position", new THREE.Float32BufferAttribute(pos, 3)); geo.setAttribute("uv", new THREE.Float32BufferAttribute(uv, 2)); geo.setIndex(idx); geo.computeVertexNormals();
  return geo;
}

// ---- Gafas -------------------------------------------------------------------------
function glassesGroup(kind) {
  const grp = new THREE.Group();
  if (!kind) return grp;
  const black = kind === "black", small = kind === "small", round = kind === "round" || small;
  const frameMat = new THREE.MeshPhongMaterial({ color: lin(black ? "#141416" : small ? "#9a8a66" : round ? "#b89a62" : "#cfd7dc"), shininess: 80, specular: lin("#666666") });
  const lensMat = new THREE.MeshPhongMaterial({ color: lin("#dff0ff"), transparent: true, opacity: 0.07, shininess: 120, specular: lin("#ffffff"), depthWrite: false });
  const lw = small ? 0.027 : round ? 0.036 : 0.044, lh = round ? lw : 0.03, t = black ? 0.006 : small ? 0.0028 : 0.0035;
  const shape = (w, h, rr) => { const s = new THREE.Shape(); const x = -w / 2, y = -h / 2;
    s.moveTo(x + rr, y); s.lineTo(x + w - rr, y); s.quadraticCurveTo(x + w, y, x + w, y + rr); s.lineTo(x + w, y + h - rr); s.quadraticCurveTo(x + w, y + h, x + w - rr, y + h);
    s.lineTo(x + rr, y + h); s.quadraticCurveTo(x, y + h, x, y + h - rr); s.lineTo(x, y + rr); s.quadraticCurveTo(x, y, x + rr, y); return s; };
  for (const s of [-1, 1]) {
    let ring;
    if (round) ring = new THREE.TorusGeometry(lw / 2, t * 0.6, 8, 32);
    else { const o = shape(lw + t * 2, lh + t * 2, 0.008); o.holes.push(shape(lw, lh, 0.006)); ring = new THREE.ExtrudeGeometry(o, { depth: 0.005, bevelEnabled: false, curveSegments: 6 }); }
    const m = mesh(ring, frameMat, V(s * (small ? 0.033 : 0.04), small ? -0.006 : 0, 0), grp, { shadow: false }); m.rotation.y = s * -0.14;
    const lens = mesh(round ? new THREE.CircleGeometry(lw / 2, 24) : new THREE.PlaneGeometry(lw, lh), lensMat, V(s * (small ? 0.033 : 0.04), small ? -0.006 : 0, 0.002), grp, { shadow: false }); lens.rotation.y = s * -0.14;
    const arm = mesh(new THREE.BoxGeometry(0.004, 0.005, 0.115), frameMat, V(s * (small ? 0.056 : 0.067), small ? -0.004 : 0.006, -0.058), grp, { shadow: false }); arm.rotation.y = s * 0.1; arm.visible = !round;   // en las gafitas de Joan las patillas atravesaban la cara
  }
  mesh(new THREE.BoxGeometry(small ? 0.012 : 0.022, small ? 0.003 : 0.005, 0.005), frameMat, V(0, small ? -0.004 : 0.009, 0.002), grp, { shadow: false });
  return grp;
}

// ---- Ropa: texturas de torso (u=0 delante, 0.25 costado izq., 0.5 espalda) -----------
function torsoTexture(id, L) {
  return canvasTex(512, 512, (g, W, H) => {
    const R = seeded(id.length * 33);
    const front = fn => { g.save(); fn(0); g.restore(); g.save(); g.translate(W, 0); fn(0); g.restore(); }; // la parte delantera cruza el borde
    const fabric = (col, n = 2500, a = 0.06) => { g.fillStyle = col; g.fillRect(0, 0, W, H); for (let i = 0; i < n; i++) { g.fillStyle = `rgba(${R() < 0.5 ? "0,0,0" : "255,255,255"},${a * R()})`; g.fillRect(R() * W, R() * H, 2, 2); } };
    const seam = (x0, y0, x1, y1, col = "rgba(0,0,0,0.35)") => { g.strokeStyle = col; g.lineWidth = 2; g.setLineDash([4, 4]); g.beginPath(); g.moveTo(x0, y0); g.lineTo(x1, y1); g.stroke(); g.setLineDash([]); };
    if (id === "adri") {
      fabric("#202024", 4000, 0.07);
      // costuras laterales y pliegues
      seam(W * 0.25, 0, W * 0.25, H); seam(W * 0.75, 0, W * 0.75, H);
      for (let i = 0; i < 10; i++) { g.strokeStyle = "rgba(0,0,0,0.3)"; g.lineWidth = 3; g.beginPath(); const x = R() * W; g.moveTo(x, H * (0.5 + R() * 0.3)); g.quadraticCurveTo(x + 20, H * 0.7, x + 10 * (R() - 0.5), H); g.stroke(); }
      // bolsillo canguro
      front(() => { g.fillStyle = "#1a1a1d"; g.beginPath(); g.moveTo(-70, H - 40); g.lineTo(-56, H - 170); g.lineTo(56, H - 170); g.lineTo(70, H - 40); g.closePath(); g.fill(); seam(-56, H - 170, 56, H - 170, "rgba(255,255,255,0.12)"); seam(-70, H - 40, -56, H - 170, "rgba(255,255,255,0.12)"); seam(70, H - 40, 56, H - 170, "rgba(255,255,255,0.12)"); });
      // puño inferior acanalado
      g.fillStyle = "#18181b"; g.fillRect(0, H - 34, W, 34); for (let x = 0; x < W; x += 6) { g.fillStyle = "rgba(255,255,255,0.05)"; g.fillRect(x, H - 34, 2, 34); }
      // escote con camiseta blanca
      front(() => { g.fillStyle = "#efede8"; g.beginPath(); g.ellipse(0, 6, 34, 26, 0, 0, Math.PI); g.fill(); });
    } else if (id === "victor") {
      fabric("#5a3a26", 3000, 0.08);
      // bloques crema y negro en los costados (chaqueta de chándal retro)
      for (const cx of [W * 0.2, W * 0.8]) { g.fillStyle = "#e7d9bd"; g.fillRect(cx - 34, H * 0.28, 68, H * 0.18); g.fillStyle = "#141416"; g.fillRect(cx - 34, H * 0.46, 68, H * 0.12); }
      // abierta: camiseta blanca delante con cuello negro
      front(() => { g.fillStyle = "#f2f0eb"; g.fillRect(-42, 0, 84, H); g.fillStyle = "#1a1a1c"; g.beginPath(); g.ellipse(0, 4, 38, 22, 0, 0, Math.PI); g.fill(); g.fillStyle = "#f2f0eb"; g.beginPath(); g.ellipse(0, 2, 30, 15, 0, 0, Math.PI); g.fill();
        g.fillStyle = "#4a2e1d"; g.fillRect(-48, 0, 8, H); g.fillRect(40, 0, 8, H); g.fillStyle = "#b9b9b9"; g.fillRect(-46, 30, 3, H - 60); g.fillRect(43, 30, 3, H - 60); });
      g.fillStyle = "#3e2819"; g.fillRect(0, H - 30, W, 30);
    } else if (id === "aleix") {
      // sudadera de bloques: granate / franja blanca / verde
      fabric("#6b1f2b", 2500, 0.07);
      g.fillStyle = "#ede7dc"; g.fillRect(0, H * 0.5, W, H * 0.1);
      g.fillStyle = "#355a35"; g.fillRect(0, H * 0.6, W, H * 0.4);
      for (let i = 0; i < 1500; i++) { g.fillStyle = `rgba(0,0,0,${0.06 * R()})`; g.fillRect(R() * W, R() * H, 2, 2); }
      seam(0, H * 0.5, W, H * 0.5); seam(0, H * 0.6, W, H * 0.6);
      front(() => { g.fillStyle = "#151517"; g.beginPath(); g.ellipse(0, 6, 34, 24, 0, 0, Math.PI); g.fill(); g.strokeStyle = "#e9e5dc"; g.lineWidth = 3; g.beginPath(); g.moveTo(-14, 30); g.lineTo(-18, 110); g.moveTo(14, 30); g.lineTo(18, 110); g.stroke(); });
      g.fillStyle = "#2a4a2a"; g.fillRect(0, H - 30, W, 30);
    } else if (L.outfit) {
      const O = L.outfit;
      if (O.kind === "varsity") {
        // chaqueta universitaria: cuerpo azul, puños y cuello de canalé con franjas, botones de presión y parche con letra
        fabric(O.body, 3500, 0.08);
        seam(W * 0.25, 0, W * 0.25, H); seam(W * 0.75, 0, W * 0.75, H);
        const rib = (y, h) => { g.fillStyle = O.body; g.fillRect(0, y, W, h); for (let x = 0; x < W; x += 5) { g.fillStyle = "rgba(255,255,255,0.06)"; g.fillRect(x, y, 2, h); } g.fillStyle = O.trim; g.fillRect(0, y + h * 0.3, W, h * 0.14); g.fillStyle = O.sleeve; g.fillRect(0, y + h * 0.55, W, h * 0.14); };
        rib(H - 40, 40);
        front(() => {
          g.fillStyle = "#e9e6df"; g.beginPath(); g.ellipse(0, 4, 34, 26, 0, 0, Math.PI); g.fill();
          g.fillStyle = "rgba(0,0,0,0.35)"; g.fillRect(-2, 0, 4, H);
          for (let y = 60; y < H - 50; y += 58) { g.fillStyle = "#d6d0c2"; g.beginPath(); g.arc(9, y, 5, 0, Math.PI * 2); g.fill(); g.fillStyle = "rgba(0,0,0,0.4)"; g.beginPath(); g.arc(10, y + 1, 2, 0, Math.PI * 2); g.fill(); }
          g.fillStyle = O.sleeve; g.fillRect(-82, 120, 52, 60); g.strokeStyle = O.trim; g.lineWidth = 4; g.strokeRect(-80, 122, 48, 56);
          g.fillStyle = O.trim; g.font = "bold 46px Georgia, serif"; g.textAlign = "center"; g.fillText(O.letter || "", -56, 168);
        });
      } else if (O.kind === "puffer") {
        // plumífero: bandas acolchadas con sombra entre costuras
        g.fillStyle = O.body; g.fillRect(0, 0, W, H);
        for (let y = 0; y < H; y += 46) { const gr = g.createLinearGradient(0, y, 0, y + 46); gr.addColorStop(0, "rgba(0,0,0,0.38)"); gr.addColorStop(0.25, "rgba(255,255,255,0.14)"); gr.addColorStop(0.6, "rgba(255,255,255,0.05)"); gr.addColorStop(1, "rgba(0,0,0,0.42)"); g.fillStyle = gr; g.fillRect(0, y, W, 46); }
        for (let i = 0; i < 1800; i++) { g.fillStyle = `rgba(255,255,255,${0.04 * R()})`; g.fillRect(R() * W, R() * H, 2, 1); }
        front(() => { g.fillStyle = "#11161d"; g.fillRect(-4, 0, 8, H); g.fillStyle = "#9aa3ad"; for (let y = 4; y < H; y += 8) g.fillRect(-3, y, 6, 3); g.fillStyle = "#cfd4da"; g.fillRect(-6, 40, 12, 22); g.fillStyle = O.trim; g.beginPath(); g.ellipse(0, 4, 40, 30, 0, 0, Math.PI); g.fill(); });
      } else if (O.kind === "coat") {
        // abrigo de lana fino: solapas, camisa blanca, corbata, botones y pañuelo en el bolsillo
        fabric(O.body, 5000, 0.05);
        for (let i = 0; i < 260; i++) { g.strokeStyle = `rgba(255,255,255,${0.025 * R()})`; g.lineWidth = 1; const x = R() * W, y = R() * H; g.beginPath(); g.moveTo(x, y); g.lineTo(x + 6, y + 6); g.stroke(); }
        seam(W * 0.25, 0, W * 0.25, H, "rgba(0,0,0,0.25)"); seam(W * 0.75, 0, W * 0.75, H, "rgba(0,0,0,0.25)");
        front(() => {
          g.fillStyle = O.shirt; g.beginPath(); g.moveTo(-44, 0); g.lineTo(44, 0); g.lineTo(6, 230); g.lineTo(-6, 230); g.closePath(); g.fill();
          g.fillStyle = O.tie; g.beginPath(); g.moveTo(-9, 18); g.lineTo(9, 18); g.lineTo(14, 200); g.lineTo(0, 222); g.lineTo(-14, 200); g.closePath(); g.fill();
          g.fillStyle = "rgba(255,255,255,0.12)"; for (let y = 30; y < 200; y += 14) g.fillRect(-10, y, 20, 3);
          g.fillStyle = O.trim; for (const sd of [-1, 1]) { g.beginPath(); g.moveTo(sd * 44, 0); g.lineTo(sd * 76, 0); g.lineTo(sd * 30, 150); g.lineTo(sd * 8, 236); g.closePath(); g.fill(); }
          g.strokeStyle = "rgba(255,255,255,0.12)"; g.lineWidth = 2; for (const sd of [-1, 1]) { g.beginPath(); g.moveTo(sd * 76, 0); g.lineTo(sd * 30, 150); g.stroke(); }
          for (const y of [270, 340, 410]) for (const sd of [-1, 1]) { g.fillStyle = "#0b0b0d"; g.beginPath(); g.arc(sd * 26, y, 7, 0, Math.PI * 2); g.fill(); g.fillStyle = "rgba(255,255,255,0.18)"; g.beginPath(); g.arc(sd * 26 - 2, y - 2, 2, 0, Math.PI * 2); g.fill(); }
          g.fillStyle = "rgba(0,0,0,0.35)"; g.fillRect(52, 150, 56, 5); g.fillStyle = O.square; g.beginPath(); g.moveTo(60, 150); g.lineTo(70, 134); g.lineTo(80, 146); g.lineTo(92, 132); g.lineTo(100, 150); g.fill();
          g.fillStyle = "rgba(0,0,0,0.3)"; g.fillRect(-110, 380, 60, 5); g.fillRect(50, 380, 60, 5);
        });
      } else if (O.kind === "cardigan") {
        // rebeca de punto mostaza, abierta, sobre camisa de cuadros; botones de madera
        fabric(O.body, 1500, 0.05);
        for (let x = 0; x < W; x += 7) { g.fillStyle = "rgba(0,0,0,0.12)"; g.fillRect(x, 0, 2, H); g.fillStyle = "rgba(255,255,255,0.06)"; g.fillRect(x + 3, 0, 1, H); }
        for (let i = 0; i < 60; i++) { g.fillStyle = "rgba(255,255,255,0.18)"; g.beginPath(); g.arc(R() * W, R() * H, 1.5 + R() * 2, 0, Math.PI * 2); g.fill(); } // bolitas
        front(() => {
          const sx = 50; g.fillStyle = O.shirt; g.fillRect(-sx, 0, sx * 2, H);
          for (let x = -sx; x < sx; x += 14) { g.fillStyle = "rgba(40,60,100,0.35)"; g.fillRect(x, 0, 5, H); }
          for (let y = 0; y < H; y += 14) { g.fillStyle = "rgba(40,60,100,0.3)"; g.fillRect(-sx, y, sx * 2, 5); }
          g.fillStyle = O.shirt; g.beginPath(); g.moveTo(-30, 0); g.lineTo(0, 34); g.lineTo(30, 0); g.fill(); g.strokeStyle = "rgba(0,0,0,0.3)"; g.stroke();
          g.fillStyle = O.trim; g.fillRect(-sx - 14, 0, 14, H); g.fillRect(sx, 0, 14, H);
          for (let y = 70; y < H - 30; y += 70) { g.fillStyle = "#6a4a26"; g.beginPath(); g.arc(-sx - 7, y, 6, 0, Math.PI * 2); g.fill(); }
          g.fillStyle = "rgba(0,0,0,0.25)"; g.fillRect(-sx - 90, 330, 64, 60); g.fillRect(sx + 26, 330, 64, 60);
          g.fillStyle = "#1b3a7a"; g.fillRect(sx + 40, 318, 4, 30); g.fillStyle = "#c81e1e"; g.fillRect(sx + 50, 322, 4, 26);   // bolis
          g.fillStyle = "rgba(0,0,0,0.2)"; g.beginPath(); g.ellipse(-20, 360, 9, 6, 0.4, 0, Math.PI * 2); g.fill();           // mancha de café
        });
        g.fillStyle = O.trim; g.fillRect(0, H - 30, W, 30);
      } else if (O.kind === "baker") {
        // chaqueta de panadero cruzada + delantal con harina
        fabric(O.body, 2000, 0.05);
        front(() => {
          g.fillStyle = "rgba(0,0,0,0.12)"; g.beginPath(); g.moveTo(-70, 0); g.lineTo(30, H * 0.5); g.lineTo(30, H); g.lineTo(26, H); g.lineTo(26, H * 0.52); g.lineTo(-74, 4); g.fill();
          for (const x of [-40, 40]) for (let y = 70; y < 230; y += 52) { g.fillStyle = "#e8e4da"; g.beginPath(); g.arc(x, y, 7, 0, Math.PI * 2); g.fill(); g.strokeStyle = "rgba(0,0,0,0.3)"; g.lineWidth = 1.5; g.stroke(); }
          g.fillStyle = "#f4f2ec"; g.beginPath(); g.ellipse(0, 4, 36, 22, 0, 0, Math.PI); g.fill(); g.strokeStyle = "rgba(0,0,0,0.2)"; g.stroke();
          // delantal (más gris y con manchas de harina)
          g.fillStyle = "#dcd8ce"; g.fillRect(-110, H * 0.5, 220, H * 0.5);
          g.strokeStyle = "#c8c2b4"; g.lineWidth = 8; g.beginPath(); g.moveTo(-110, H * 0.5); g.lineTo(-60, 0); g.moveTo(110, H * 0.5); g.lineTo(60, 0); g.stroke();
          g.fillStyle = "#cfc9bb"; g.fillRect(-60, H * 0.68, 120, 48); g.strokeStyle = "rgba(0,0,0,0.2)"; g.lineWidth = 2; g.strokeRect(-60, H * 0.68, 120, 48);
        });
        for (let i = 0; i < 40; i++) { g.fillStyle = `rgba(255,255,255,${0.3 + R() * 0.4})`; g.beginPath(); g.ellipse(R() * W, H * (0.4 + R() * 0.6), 4 + R() * 14, 3 + R() * 8, R() * 3, 0, Math.PI * 2); g.fill(); }
        g.strokeStyle = "#bdb6a6"; g.lineWidth = 6; g.beginPath(); g.moveTo(0, H * 0.55); g.lineTo(W, H * 0.55); g.stroke();
      }
    } else {
      // camiseta de tirantes negra sobre piel
      g.fillStyle = L.skin; g.fillRect(0, 0, W, H);
      const sh = g.createLinearGradient(0, 0, 0, H * 0.3); sh.addColorStop(0, "rgba(120,60,40,0.15)"); sh.addColorStop(1, "rgba(120,60,40,0)"); g.fillStyle = sh; g.fillRect(0, 0, W, H * 0.3);
      g.fillStyle = "#141416";
      // cuerpo de la camiseta: delante y detrás, sisas abiertas en los costados
      g.beginPath(); g.moveTo(0, H); g.lineTo(0, H * 0.14); g.lineTo(W * 0.06, H * 0.05); g.lineTo(W * 0.1, H * 0.05); g.quadraticCurveTo(W * 0.16, H * 0.3, W * 0.25, H * 0.4); g.lineTo(W * 0.25, H);
      g.lineTo(W * 0.75, H); g.lineTo(W * 0.75, H * 0.4); g.quadraticCurveTo(W * 0.84, H * 0.3, W * 0.9, H * 0.05); g.lineTo(W * 0.94, H * 0.05); g.lineTo(W, H * 0.14); g.lineTo(W, H); g.closePath(); g.fill();
      g.beginPath(); g.moveTo(W * 0.25, H); g.lineTo(W * 0.25, H * 0.4); g.quadraticCurveTo(W * 0.34, H * 0.3, W * 0.4, H * 0.04); g.lineTo(W * 0.6, H * 0.04); g.quadraticCurveTo(W * 0.66, H * 0.3, W * 0.75, H * 0.4); g.lineTo(W * 0.75, H); g.fill();
      for (let i = 0; i < 2000; i++) { g.fillStyle = `rgba(255,255,255,${0.03 * R()})`; g.fillRect(R() * W, R() * H, 2, 2); }
      // escote y relieve del pecho
      front(() => { g.fillStyle = L.skin; g.beginPath(); g.ellipse(0, 0, 46, 60, 0, 0, Math.PI); g.fill(); g.strokeStyle = "rgba(255,255,255,0.08)"; g.lineWidth = 3; g.beginPath(); g.moveTo(-60, 160); g.quadraticCurveTo(0, 185, 60, 160); g.stroke(); });
    }
  });
}
function sleeveTexture(id, L) {
  return canvasTex(128, 256, (g, W, H) => {
    const R = seeded(id.length * 91);
    const base = { adri: "#202024", victor: "#5a3a26", aleix: "#6b1f2b", gabriel: L.skin }[id] || L.outfit.sleeve;
    g.fillStyle = base; g.fillRect(0, 0, W, H);
    for (let i = 0; i < 500; i++) { g.fillStyle = `rgba(0,0,0,${0.08 * R()})`; g.fillRect(R() * W, R() * H, 2, 2); }
    if (id === "victor") { g.fillStyle = "#e7d9bd"; g.fillRect(0, H * 0.35, W, 18); g.fillStyle = "#141416"; g.fillRect(0, H * 0.35 + 18, W, 10); }
    if (id === "aleix") { g.fillStyle = "#355a35"; g.fillRect(0, H * 0.45, W, H * 0.55); g.fillStyle = "#ede7dc"; g.fillRect(0, H * 0.42, W, 12); }
    if (L.outfit && L.outfit.kind === "puffer") for (let y = 0; y < H; y += 32) { const gr = g.createLinearGradient(0, y, 0, y + 32); gr.addColorStop(0, "rgba(0,0,0,0.35)"); gr.addColorStop(0.3, "rgba(255,255,255,0.12)"); gr.addColorStop(1, "rgba(0,0,0,0.4)"); g.fillStyle = gr; g.fillRect(0, y, W, 32); }
    if (L.outfit && L.outfit.kind === "varsity") { g.fillStyle = L.outfit.trim; g.fillRect(0, 10, W, 8); }
    if (L.outfit && L.outfit.kind === "baker") { g.fillStyle = "rgba(0,0,0,0.12)"; g.fillRect(0, H * 0.7, W, 3); }
    if (L.outfit && L.outfit.kind === "cardigan") { for (let x = 0; x < W; x += 7) { g.fillStyle = "rgba(0,0,0,0.12)"; g.fillRect(x, 0, 2, H); } g.fillStyle = "#6a5636"; g.beginPath(); g.ellipse(W * 0.5, H * 0.5, W * 0.3, H * 0.1, 0, 0, Math.PI * 2); g.fill(); }
    if (L.outfit && L.outfit.kind === "coat") { g.fillStyle = L.outfit.shirt; g.fillRect(0, H - 30, W, 8); }
    if (id !== "gabriel") { g.fillStyle = "rgba(0,0,0,0.3)"; g.fillRect(0, H - 22, W, 22); for (let x = 0; x < W; x += 5) { g.fillStyle = "rgba(255,255,255,0.05)"; g.fillRect(x, H - 22, 2, 22); } }
  });
}
function pantsTexture(L) {
  return canvasTex(128, 256, (g, W, H) => {
    const R = seeded(L.pants.length * 5);
    g.fillStyle = L.pants; g.fillRect(0, 0, W, H);
    for (let i = 0; i < 1200; i++) { g.fillStyle = `rgba(${R() < 0.5 ? "0,0,0" : "255,255,255"},${0.06 * R()})`; g.fillRect(R() * W, R() * H, 1.5, 3); }
    g.strokeStyle = "rgba(210,170,90,0.35)"; g.setLineDash([3, 3]); g.lineWidth = 1.5; for (const x of [W * 0.25, W * 0.75]) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, H); g.stroke(); }
    g.setLineDash([]); for (let i = 0; i < 6; i++) { g.strokeStyle = "rgba(0,0,0,0.25)"; g.lineWidth = 2; g.beginPath(); const y = H * (0.35 + R() * 0.3); g.moveTo(0, y); g.quadraticCurveTo(W / 2, y + 8, W, y); g.stroke(); }
  });
}
function shoeTexture(L) {
  return canvasTex(128, 64, (g, W, H) => {
    g.fillStyle = L.shoes; g.fillRect(0, 0, W, H);
    g.fillStyle = L.leather ? "#0a0806" : "#f4f2ee"; g.fillRect(0, H - 16, W, 16);
    if (L.leather) { g.fillStyle = "rgba(255,255,255,0.22)"; g.fillRect(W * 0.2, 8, W * 0.5, 5); }
    g.strokeStyle = "rgba(0,0,0,0.4)"; g.lineWidth = 2; for (let i = 0; i < 4; i++) { g.beginPath(); g.moveTo(W * 0.35, 10 + i * 8); g.lineTo(W * 0.65, 14 + i * 8); g.stroke(); }
    g.fillStyle = "rgba(0,0,0,0.25)"; g.fillRect(0, H - 18, W, 2);
  });
}

// ---- Mano con dedos --------------------------------------------------------------------
function makeHand(skin, s) {
  const hand = new THREE.Group();
  const palm = mesh(roundedBox(0.075, 0.085, 0.028, 0.012, 3), skin, V(0, -0.045, 0), hand); palm.scale.x = 0.95;
  const fg = capsuleGeo(0.0085, 0.07, 8);
  [-0.026, -0.009, 0.009, 0.026].forEach((x, i) => {
    const f = new THREE.Group(); f.position.set(x, -0.088, 0); hand.add(f);
    const len = [0.85, 1, 0.97, 0.8][i];
    mesh(fg, skin, V(0, -0.03 * len, 0), f).scale.y = len;
    f.rotation.x = -0.8 - i * 0.12; f.rotation.z = (i - 1.5) * 0.025;   // mano relajada, dedos algo cerrados
  });
  const th = mesh(capsuleGeo(0.01, 0.06, 8), skin, V(s * -0.038, -0.045, 0.012), hand); th.rotation.set(0.7, 0, s * 0.45);
  return hand;
}

// ---- Extremidad continua -----------------------------------------------------------
// Tubo de revolución con extremos redondeados y perfil (radio por tramos), para que
// muslo/pierna y brazo/antebrazo encajen sin las bolas de articulación de maniquí.
function limbGeo(len, radii, seg = 16) {
  const pts = [], r0 = radii[0], r1 = radii[radii.length - 1], n = 5;
  for (let i = 0; i <= n; i++) { const a = (i / n) * Math.PI / 2; pts.push(new THREE.Vector2(Math.max(0.0001, Math.sin(a) * r1), -len - Math.cos(a) * r1 * 0.6)); }
  for (let i = radii.length - 2; i >= 1; i--) pts.push(new THREE.Vector2(radii[i], -len * i / (radii.length - 1)));
  for (let i = 0; i <= n; i++) { const a = (i / n) * Math.PI / 2; pts.push(new THREE.Vector2(Math.max(0.0001, Math.cos(a) * r0), Math.sin(a) * r0 * 0.6)); }
  return new THREE.LatheGeometry(pts, seg);
}
// Faldón (abrigo, rebeca, delantal...): cono abierto colgado de la cadera
// (phi = 0 es la parte de delante del personaje)
function skirtGeo(y0, y1, r0, r1, phiStart = 0, phiLen = Math.PI * 2) {
  const pts = [];
  for (let i = 0; i <= 6; i++) { const t = i / 6, e = t * t * (3 - 2 * t); pts.push(new THREE.Vector2(r0 + (r1 - r0) * e, y0 + (y1 - y0) * t)); }
  return new THREE.LatheGeometry(pts.reverse(), 36, phiStart, phiLen);
}

// ---- Persona completa -------------------------------------------------------------------
function makePerson(id) {
  const L = LOOKS[id], W = L.width, Hs = L.height;
  const skin = lam(L.skin), pantsM = texLam(pantsTexture(L)), shoesM = texLam(shoeTexture(L));
  const root = new THREE.Group(); root.name = id;
  const hips = new THREE.Group(); hips.position.y = 0.92 * Hs; root.add(hips);
  const rig = { root, hips, legs: [], arms: [], L };
  // pelvis redondeada que continúa la forma del torso (antes era una caja)
  const pelv = [[0.001, -0.115], [0.07, -0.11], [0.118, -0.085], [0.14, -0.04], [0.142 * Math.max(1, L.belly * 0.95), 0.02], [0.135 * L.belly, 0.07], [0.001, 0.075]].map(([x, y]) => new THREE.Vector2(x, y));
  mesh(new THREE.LatheGeometry(pelv, 32), pantsM, null, hips).scale.set(W, 1, 0.74 * Math.sqrt(W));
  // cinturón
  const kind = L.outfit ? L.outfit.kind : "";
  if (id !== "gabriel" && id !== "adri" && kind !== "coat" && kind !== "baker" && kind !== "cardigan") mesh(roundedBox(0.31 * W, 0.035, 0.205, 0.015), lam("#2a1d14"), V(0, 0.07, 0), hips);
  const legR = id === "gabriel" ? 0.068 : 0.06;
  for (const s of [-1, 1]) {
    const thigh = new THREE.Group(); thigh.position.set(s * 0.085 * W, -0.04, 0); hips.add(thigh);
    const lw = legR * Math.sqrt(L.belly);   // pantalón más ancho en los barrigudos
    mesh(limbGeo(0.44 * Hs, [lw * 1.22, lw * 1.2, lw * 1.08, lw * 0.95, lw * 0.86]), pantsM, null, thigh);
    const knee = new THREE.Group(); knee.position.y = -0.44 * Hs; thigh.add(knee);
    mesh(limbGeo(0.43 * Hs, [lw * 0.86, lw * 0.9, lw * 0.84, lw * 0.76, lw * 0.74, lw * 0.78]), pantsM, null, knee);
    const foot = mesh(roundedBox(0.1, 0.075, 0.25, 0.03, 3), shoesM, V(0, -0.47 * Hs, 0.05), knee);
    rig.legs.push({ thigh, knee });
  }
  // Torso: perfil anatómico con sección elíptica
  const torso = new THREE.Group(); hips.add(torso); rig.torso = torso;
  const b = L.belly;
  const prof = [[0.001, 0], [0.135 * b, 0.0], [0.13 * b, 0.08], [0.128 * b, 0.16], [0.14, 0.26], [0.158, 0.36], [0.168, 0.44], [0.16, 0.5], [0.12, 0.545], [0.06, 0.565], [0.001, 0.57]].map(([x, y]) => new THREE.Vector2(x, y));
  const torsoMat = texLam(torsoTexture(id, L));
  const tm = mesh(new THREE.LatheGeometry(prof, 36), torsoMat, V(0, 0.03, 0), torso); tm.scale.set(W, 1, 0.64 * Math.sqrt(W));
  // Cuello y cabeza
  mesh(new THREE.CylinderGeometry(0.036, 0.045, 0.11, 14), skin, V(0, 0.6, 0.0), torso);
  const neck = new THREE.Group(); neck.position.y = 0.64; torso.add(neck);
  const head = new THREE.Group(); head.position.set(0, 0.085, 0.015); neck.add(head); rig.head = head; rig.neck = neck; head.scale.setScalar(L.headS || 1); head.scale.x *= L.faceW || 1;
  const faceMat = new THREE.MeshLambertMaterial({ map: FaceTex.get(id, "neutral", false, false) });
  mesh(sculptHead(new THREE.SphereGeometry(HEAD_R, 64, 48), L), faceMat, null, head);
  rig.face = faceMat;
  // Orejas con forma
  for (const s of [-1, 1]) {
    const e = mesh(new THREE.SphereGeometry(0.026, 12, 10), skin, V(s * HEAD_R * 0.9 * W, -0.008, -0.012), head); e.scale.set(0.42, 1, 0.75); e.rotation.y = s * 0.4;
  }
  // Pelo
  const hTex = hairTexture(L);
  const capTex = hTex.clone(); capTex.needsUpdate = true; capTex.repeat.set(4, 1.4); capTex.wrapT = THREE.RepeatWrapping;
  const cap = mesh(hairCapGeo(L.hairStyle), lam(L.hair, { map: capTex }), null, head); cap.scale.x = W * 0.97;
  const cardsM = new THREE.MeshLambertMaterial({ map: hTex, alphaTest: 0.45, side: THREE.DoubleSide });
  const cards = mesh(hairCards(L.hairStyle, L), cardsM, null, head, { shadow: false }); cards.scale.x = W * 0.97; cards.castShadow = true;
  if (L.hat) {
    cards.visible = false;
    const hm = lam(L.hat.col), r = HEAD_R;
    if (L.hat.kind === "cap") {
      const crown = mesh(new THREE.SphereGeometry(r * 1.1, 28, 14, 0, Math.PI * 2, 0, Math.PI * 0.52), hm, V(0, 0.02, -0.005), head); crown.scale.set(W * 0.98, 1.05, 1.08);
      for (let i = 0; i < 6; i++) { const sm = mesh(new THREE.BoxGeometry(0.003, 0.002, r * 1.2), lam("#000000"), V(0, 0.02 + r * 1.05, 0), head); sm.rotation.y = i * Math.PI / 6; sm.visible = false; }
      const brim = mesh(new THREE.CylinderGeometry(r * 0.95, r * 0.95, 0.012, 24, 1, false, -Math.PI / 2, Math.PI), hm, V(0, 0.035, r * 0.75), head); brim.rotation.x = 0.18; brim.scale.set(W, 1, 0.9);
      mesh(new THREE.SphereGeometry(0.012, 8, 6), hm, V(0, 0.02 + r * 1.15, 0), head);
      const logo = mesh(new THREE.PlaneGeometry(0.05, 0.035), lam(L.hat.logo), V(0, 0.1, r * 1.02), head, { shadow: false }); logo.rotation.x = -0.35;
    } else if (L.hat.kind === "beanie") {
      const tex = canvasTex(64, 64, (g, w, h) => { g.fillStyle = L.hat.col; g.fillRect(0, 0, w, h); for (let x = 0; x < w; x += 4) { g.fillStyle = "rgba(0,0,0,0.18)"; g.fillRect(x, 0, 2, h); } }, [8, 2]);
      const bm = texLam(tex);
      const crown = mesh(new THREE.SphereGeometry(r * 1.13, 28, 14, 0, Math.PI * 2, 0, Math.PI * 0.55), bm, V(0, 0.015, -0.008), head); crown.scale.set(W * 0.98, 1.12, 1.08);
      const fold = mesh(new THREE.TorusGeometry(r * 1.1, 0.02, 8, 28), bm, V(0, 0.03, -0.006), head); fold.rotation.x = Math.PI / 2 - 0.12; fold.scale.set(W * 0.98, 1.08, 1);
    } else if (L.hat.kind === "baker") {
      const tex = canvasTex(128, 64, (g, w, h) => { g.fillStyle = L.hat.col; g.fillRect(0, 0, w, h); for (let x = 0; x < w; x += 10) { const gr = g.createLinearGradient(x, 0, x + 10, 0); gr.addColorStop(0, "rgba(0,0,0,0.12)"); gr.addColorStop(0.5, "rgba(255,255,255,0.1)"); gr.addColorStop(1, "rgba(0,0,0,0.12)"); g.fillStyle = gr; g.fillRect(x, 0, 10, h); } }, [3, 1]);
      const bm = texLam(tex);
      const band = mesh(new THREE.CylinderGeometry(r * 1.06, r * 1.08, 0.07, 28, 1, true), bm, V(0, 0.07, -0.004), head); band.scale.set(W * 0.98, 1, 1.06);
      const top = mesh(new THREE.SphereGeometry(r * 1.16, 28, 10, 0, Math.PI * 2, 0, Math.PI * 0.5), bm, V(0, 0.1, -0.004), head); top.scale.set(W * 0.98, 0.55, 1.08);
    }
  }
  // Gafas
  const gl = glassesGroup(L.glasses); gl.position.set(0, 0.012, HEAD_R * 0.96); head.add(gl); gl.scale.x = W * 0.98;
  // Brazos
  const sleeveM = texLam(sleeveTexture(id, L));
  const armR = id === "gabriel" ? 0.05 : 0.046;
  for (const s of [-1, 1]) {
    const sh = new THREE.Group(); sh.position.set(s * 0.185 * W, 0.47, 0); torso.add(sh);
    const del = mesh(new THREE.SphereGeometry(armR * 1.04, 16, 12), id === "gabriel" ? skin : sleeveM, V(-s * 0.016, -0.016, 0), sh); del.scale.set(1.0, 0.85, 1);
    mesh(limbGeo(0.3, [armR * 1.05, armR * 1.08, armR * 0.98, armR * 0.88]), id === "gabriel" ? skin : sleeveM, null, sh);
    if (id === "gabriel") { const bi = mesh(new THREE.SphereGeometry(armR * 0.95, 12, 10), skin, V(0, -0.12, 0.018), sh); bi.scale.set(0.9, 1.6, 0.9); }
    const el = new THREE.Group(); el.position.y = -0.3; sh.add(el);
    mesh(limbGeo(0.26, [armR * 0.88, armR * 0.9, armR * 0.78, armR * 0.64]), id === "gabriel" ? skin : sleeveM, null, el);
    if (id !== "gabriel") mesh(new THREE.CylinderGeometry(armR * 0.66, armR * 0.66, 0.035, 12), lam(id === "victor" ? "#3e2819" : id === "aleix" ? "#2a4a2a" : L.outfit ? (L.outfit.kind === "varsity" ? L.outfit.body : L.outfit.trim) : "#18181b"), V(0, -0.255, 0), el);
    const hand = makeHand(skin, s); hand.position.y = -0.27; el.add(hand);
    sh.rotation.z = s * 0.1;
    rig.arms.push({ sh, el, hand, s });
  }
  // Faldones: la ropa cae por debajo de la cintura en vez de acabar en seco
  const hem = (geo, mat) => { const m = mesh(geo, mat, null, hips); m.scale.set(W, 1, 0.78 * Math.sqrt(W)); return m; };
  const cloth = (c, n = 1800) => new THREE.MeshLambertMaterial({ side: THREE.DoubleSide, map: canvasTex(128, 128, (g, w, h) => {
    g.fillStyle = c; g.fillRect(0, 0, w, h); const R = seeded(c.length * 17);
    for (let i = 0; i < n; i++) { g.fillStyle = `rgba(${R() < 0.5 ? "0,0,0" : "255,255,255"},${0.06 * R()})`; g.fillRect(R() * w, R() * h, 2, 2); }
  }) });
  if (kind === "coat") {
    // abrigo largo hasta medio muslo, abierto por delante, con bajo más oscuro
    const cm = cloth(L.outfit.body, 2500);
    hem(skirtGeo(0.08, -0.47, 0.145 * L.belly, 0.2, 0.42, Math.PI * 2 - 0.84), cm);
    hem(skirtGeo(-0.44, -0.475, 0.198, 0.201, 0.42, Math.PI * 2 - 0.84), lam(L.outfit.trim));
  } else if (kind === "cardigan") {
    hem(skirtGeo(0.06, -0.13, 0.15 * L.belly, 0.17 * L.belly, 0.35, Math.PI * 2 - 0.7), cloth(L.outfit.body));
    hem(skirtGeo(-0.1, -0.14, 0.168 * L.belly, 0.171 * L.belly, 0.35, Math.PI * 2 - 0.7), lam(L.outfit.trim));
  } else if (kind === "baker") {
    hem(skirtGeo(0.06, -0.12, 0.15 * L.belly, 0.165 * L.belly), cloth(L.outfit.body, 1200));
    const ap = hem(skirtGeo(0.05, -0.5, 0.158 * L.belly, 0.2, -1.05, 2.1), cloth("#dcd8ce", 2500)); ap.position.z = 0.006;
  } else if (id === "adri") {
    hem(skirtGeo(0.06, -0.09, 0.15 * L.belly, 0.16 * L.belly), cloth("#1e1e22", 2500));
  }
  // Extras por personaje
  if (id === "adri") {
    // capucha (volumen detrás del cuello) y cordones
    const hood = new THREE.TorusGeometry(0.085, 0.04, 10, 24, Math.PI * 1.3); const hm = mesh(hood, sleeveM, V(0, 0.55, -0.035), torso); hm.rotation.set(Math.PI / 2 + 0.35, 0, -Math.PI * 0.15 - Math.PI / 2); hm.scale.set(1.25, 1, 1);
    mesh(roundedBox(0.2, 0.16, 0.05, 0.03), sleeveM, V(0, 0.58, -0.1), torso).rotation.x = 0.4;
    for (const s of [-1, 1]) { mesh(new THREE.CylinderGeometry(0.004, 0.004, 0.17, 6), lam("#e9e6df"), V(s * 0.03, 0.44, 0.105), torso); mesh(new THREE.CylinderGeometry(0.006, 0.006, 0.02, 6), lam("#b9b9bf"), V(s * 0.03, 0.35, 0.106), torso); }
  }
  if (id === "victor") {
    // cuello de la chaqueta (solapas)
    for (const s of [-1, 1]) { const c = mesh(roundedBox(0.05, 0.1, 0.015, 0.006), sleeveM, V(s * 0.06, 0.51, 0.08), torso); c.rotation.set(-0.35, s * 0.2, s * 0.45); }
    mesh(new THREE.TorusGeometry(0.06, 0.016, 8, 20, Math.PI), sleeveM, V(0, 0.54, -0.01), torso).rotation.x = Math.PI / 2 + 0.3;
  }
  if (id === "aleix") {
    // auriculares al cuello
    const hpM = new THREE.MeshPhongMaterial({ color: lin("#f2f2f0"), shininess: 60 });
    const band = mesh(new THREE.TorusGeometry(0.085, 0.01, 8, 32, Math.PI * 1.3), hpM, V(0, 0.56, 0.02), torso); band.rotation.set(1.25, 0, Math.PI * 1.15);
    for (const s of [-1, 1]) { const cup = mesh(new THREE.CylinderGeometry(0.032, 0.032, 0.026, 20), hpM, V(s * 0.085, 0.545, 0.07), torso); cup.rotation.z = Math.PI / 2; cup.rotation.y = s * 0.6; mesh(new THREE.CylinderGeometry(0.025, 0.025, 0.03, 16), lam("#d9d9d6"), V(0, s * 0.004, 0), cup); }
    // correa marrón cruzada con riñonera
    const strapPts = []; for (let i = 0; i <= 20; i++) { const t = i / 20, a = -0.6 + t * Math.PI * 2; strapPts.push(V(Math.sin(a) * 0.17 * W, 0.12 + 0.34 * (0.5 + 0.5 * Math.cos(a + 0.6)), Math.cos(a) * 0.115)); }
    mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(strapPts, true), 60, 0.008, 6, true), lam("#6b4423"), null, torso);
    const bag = mesh(roundedBox(0.2, 0.09, 0.06, 0.03), lam("#8a5d36"), V(0.05, 0.22, 0.125), torso); bag.rotation.z = 0.35;
    mesh(new THREE.BoxGeometry(0.16, 0.006, 0.004), lam("#c9c2b0"), V(0, 0.015, 0.031), bag);
    // cámara en la mano derecha
    const cam = new THREE.Group(); rig.arms[1].el.add(cam); cam.position.set(-0.03, -0.33, 0.06);
    mesh(roundedBox(0.12, 0.072, 0.05, 0.01), new THREE.MeshPhongMaterial({ color: lin("#26262a"), shininess: 40 }), null, cam);
    mesh(new THREE.BoxGeometry(0.03, 0.02, 0.03), lam("#3a3a3e"), V(-0.03, 0.045, 0), cam);
    const lens = mesh(new THREE.CylinderGeometry(0.024, 0.028, 0.045, 20), lam("#111"), V(0.02, 0, 0.045), cam); lens.rotation.x = Math.PI / 2;
    mesh(new THREE.CircleGeometry(0.017, 16), new THREE.MeshPhongMaterial({ color: lin("#33508a"), shininess: 150, specular: lin("#ffffff") }), V(0.02, 0, 0.068), cam, { shadow: false });
    rig.camera = cam;
  }
  if (L.backpack) {
    const bp = mesh(roundedBox(0.28, 0.36, 0.13, 0.05, 3), lam(L.backpack), V(0, 0.32, -0.15), torso);
    mesh(roundedBox(0.2, 0.12, 0.05, 0.02), lam("#3a3a42"), V(0, -0.08, -0.07), bp);
    for (const s of [-1, 1]) { const st = mesh(new THREE.TorusGeometry(0.12, 0.012, 6, 16, Math.PI * 0.9), lam("#1d1d22"), V(s * 0.09, 0.35, -0.01), torso); st.rotation.set(0, Math.PI / 2, Math.PI * 0.55); }
  }
  root.traverse(o => { if (o.isMesh) { o.castShadow = true; o.receiveShadow = true; } });
  root.userData.rig = rig;
  return rig;
}
