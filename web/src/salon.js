// ============================================================================
// ESCENA 2: el salón de casa de Aleix.
// Los personajes están en people.js. Aquí: poses, habitación con texturas
// propias, luces cálidas, tele, ventana nocturna, guirnalda y la escena.
// ============================================================================

// Poses -------------------------------------------------------------------------
function pose(rig, kind) {
  const [a, b] = rig.legs;
  const P = {
    stand: { hipsY: 0.92, thigh: 0, knee: 0, torso: 0 },
    sofa: { hipsY: 0.6, thigh: -1.25, knee: 1.25, torso: -0.08 },
    floorSit: { hipsY: 0.12, thigh: -1.45, knee: 0.15, torso: 0.05 },
    lying: { hipsY: 0.12, thigh: -1.55, knee: 0.02, torso: -1.5 },
    lean: { hipsY: 0.88, thigh: -0.3, knee: 0.35, torso: 0.62 },
    bench: { hipsY: 0.62, thigh: -1.45, knee: 1.4, torso: -0.06 },
  }[kind];
  return P;
}
function applyPose(rig, P, spread = 0.08) {
  rig.hips.position.y = P.hipsY > 0.8 && rig.L ? P.hipsY * rig.L.height : P.hipsY; rig.torso.rotation.x = P.torso;
  rig.legs.forEach((l, i) => { l.thigh.rotation.x = P.thigh; l.knee.rotation.x = P.knee; l.thigh.rotation.z = (i ? 1 : -1) * spread * (P.thigh < -1 ? 1.2 : 0.3); });
}
function lerpPose(A, B, k) { const o = {}; for (const key in A) o[key] = A[key] + (B[key] - A[key]) * k; return o; }

// ---- Habitación --------------------------------------------------------------------------
const RoomTex = {
  floor: () => canvasTex(512, 512, (g, w, h) => {
    const rows = 8;
    for (let r = 0; r < rows; r++) {
      let x = (r % 2) * -90;
      while (x < w) {
        const len = 180 + Math.random() * 120, hue = 26 + Math.random() * 6, l = 34 + Math.random() * 10;
        g.fillStyle = `hsl(${hue},45%,${l}%)`; g.fillRect(x, r * h / rows, len, h / rows);
        for (let i = 0; i < 14; i++) { g.strokeStyle = `hsla(${hue},40%,${l - 8}%,0.35)`; g.lineWidth = 1; g.beginPath(); const yy = r * h / rows + Math.random() * h / rows; g.moveTo(x, yy); g.bezierCurveTo(x + len * 0.3, yy + rand(-4, 4), x + len * 0.6, yy + rand(-4, 4), x + len, yy + rand(-3, 3)); g.stroke(); }
        g.fillStyle = "rgba(20,10,5,0.6)"; g.fillRect(x, r * h / rows, 2, h / rows);
        x += len;
      }
      g.fillStyle = "rgba(20,10,5,0.55)"; g.fillRect(0, r * h / rows, w, 2);
    }
  }, [3, 3]),
  wall: () => canvasTex(256, 256, (g, w, h) => {
    g.fillStyle = "#e9dcc5"; g.fillRect(0, 0, w, h);
    for (let x = 0; x < w; x += 32) { g.fillStyle = "rgba(190,150,110,0.18)"; g.fillRect(x, 0, 12, h); }
    g.fillStyle = "rgba(170,120,80,0.25)";
    for (let y = 16; y < h; y += 64) for (let x = 22; x < w; x += 32) { g.beginPath(); g.moveTo(x, y); g.lineTo(x + 5, y + 8); g.lineTo(x, y + 16); g.lineTo(x - 5, y + 8); g.fill(); }
  }, [6, 2]),
  rug: () => canvasTex(512, 512, (g, w, h) => {
    const c = w / 2; const cols = ["#7a2a4a", "#e8a33c", "#2f6f73", "#e9d8b4", "#b8463a", "#3a2a5a", "#e8a33c", "#7a2a4a"];
    cols.forEach((col, i) => { g.fillStyle = col; g.beginPath(); g.arc(c, c, c - i * 30, 0, Math.PI * 2); g.fill(); });
    g.save(); g.translate(c, c);
    for (let i = 0; i < 24; i++) { g.rotate(Math.PI / 12); g.fillStyle = i % 2 ? "#e9d8b4" : "#2f6f73"; g.beginPath(); g.ellipse(0, -c * 0.62, 10, 26, 0, 0, Math.PI * 2); g.fill(); }
    for (let i = 0; i < 12; i++) { g.rotate(Math.PI / 6); g.fillStyle = "#e8a33c"; g.beginPath(); g.moveTo(0, -20); g.lineTo(14, -c * 0.32); g.lineTo(-14, -c * 0.32); g.fill(); }
    g.restore();
    g.fillStyle = "#1e1430"; g.beginPath(); g.arc(c, c, 26, 0, Math.PI * 2); g.fill();
    g.fillStyle = "#e9d8b4"; g.beginPath(); g.arc(c, c, 10, 0, Math.PI * 2); g.fill();
    // fleco
    g.strokeStyle = "#e9d8b4"; g.lineWidth = 3; for (let i = 0; i < 120; i++) { const a = i / 120 * Math.PI * 2; g.beginPath(); g.moveTo(c + Math.cos(a) * (c - 6), c + Math.sin(a) * (c - 6)); g.lineTo(c + Math.cos(a) * c, c + Math.sin(a) * c); g.stroke(); }
  }),
  posterPlane: () => canvasTex(256, 360, (g, w, h) => {
    const sky = g.createLinearGradient(0, 0, 0, h); sky.addColorStop(0, "#f4b860"); sky.addColorStop(0.6, "#e0603c"); sky.addColorStop(1, "#3a1f4a");
    g.fillStyle = sky; g.fillRect(0, 0, w, h);
    g.fillStyle = "#ffe9b0"; g.beginPath(); g.arc(w * 0.5, h * 0.48, 70, 0, Math.PI * 2); g.fill();
    g.fillStyle = "#2a1630"; g.save(); g.translate(w * 0.5, h * 0.45); g.rotate(-0.25);
    g.beginPath(); g.ellipse(0, 0, 95, 10, 0, 0, Math.PI * 2); g.fill();
    g.beginPath(); g.moveTo(-15, 0); g.lineTo(25, 0); g.lineTo(-25, 62); g.lineTo(-40, 62); g.fill();
    g.beginPath(); g.moveTo(-15, 0); g.lineTo(25, 0); g.lineTo(-25, -62); g.lineTo(-40, -62); g.fill();
    g.beginPath(); g.moveTo(-80, 0); g.lineTo(-92, -32); g.lineTo(-100, -32); g.lineTo(-95, 0); g.fill();
    g.restore();
    g.fillStyle = "#2a1630"; g.font = "bold 44px Georgia, serif"; g.textAlign = "center"; g.fillText("VUELA", w / 2, h - 70);
    g.font = "16px Georgia, serif"; g.fillText("BARCELONA · NOCHE", w / 2, h - 40);
    g.strokeStyle = "#ffe9b0"; g.lineWidth = 6; g.strokeRect(8, 8, w - 16, h - 16);
  }),
  posterEye: () => canvasTex(256, 360, (g, w, h) => {
    g.fillStyle = "#14082a"; g.fillRect(0, 0, w, h);
    for (let i = 14; i > 0; i--) { g.fillStyle = `hsl(${i * 27 % 360},80%,${40 + (i % 2) * 18}%)`; g.beginPath(); g.arc(w / 2, h * 0.42, i * 9, 0, Math.PI * 2); g.fill(); }
    g.fillStyle = "#fff6e0"; g.beginPath(); g.ellipse(w / 2, h * 0.42, 50, 24, 0, 0, Math.PI * 2); g.fill();
    g.fillStyle = "#1a7a6a"; g.beginPath(); g.arc(w / 2, h * 0.42, 20, 0, Math.PI * 2); g.fill();
    g.fillStyle = "#000"; g.beginPath(); g.arc(w / 2, h * 0.42, 9, 0, Math.PI * 2); g.fill();
    g.fillStyle = "#ffd36b"; g.font = "bold 30px Georgia, serif"; g.textAlign = "center"; g.fillText("ÁBRETE", w / 2, h - 52);
    g.font = "14px Georgia, serif"; g.fillText("una noche cualquiera", w / 2, h - 28);
  }),
  posterBand: () => canvasTex(256, 360, (g, w, h) => {
    g.fillStyle = "#e9e2d0"; g.fillRect(0, 0, w, h);
    g.fillStyle = "#c2342b"; g.fillRect(0, 0, w, 120);
    g.fillStyle = "#e9e2d0"; g.font = "bold 40px Impact, sans-serif"; g.textAlign = "center"; g.fillText("LOS", w / 2, 52); g.fillText("PANADEROS", w / 2, 100);
    g.fillStyle = "#1a1a1a"; g.beginPath(); g.ellipse(w / 2, 210, 80, 42, 0, 0, Math.PI * 2); g.fill();
    g.strokeStyle = "#e9e2d0"; g.lineWidth = 5; for (let i = -2; i <= 2; i++) { g.beginPath(); g.moveTo(w / 2 + i * 26 - 10, 185); g.lineTo(w / 2 + i * 26 + 10, 235); g.stroke(); }
    g.fillStyle = "#1a1a1a"; g.font = "bold 22px Impact, sans-serif"; g.fillText("GIRA MIGA 2026", w / 2, 300); g.font = "15px sans-serif"; g.fillText("VIERNES · SALA APOLO", w / 2, 330);
  }),
  city: () => canvasTex(512, 384, (g, w, h) => {
    const sky = g.createLinearGradient(0, 0, 0, h); sky.addColorStop(0, "#0a0f2e"); sky.addColorStop(0.7, "#2a2560"); sky.addColorStop(1, "#7a3e6a");
    g.fillStyle = sky; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 80; i++) { g.fillStyle = `rgba(255,255,255,${Math.random() * 0.8})`; g.fillRect(Math.random() * w, Math.random() * h * 0.5, 1.5, 1.5); }
    g.fillStyle = "#fff4d8"; g.beginPath(); g.arc(w * 0.78, h * 0.2, 24, 0, Math.PI * 2); g.fill();
    g.fillStyle = "#0a0f2e"; g.beginPath(); g.arc(w * 0.78 + 9, h * 0.2 - 5, 21, 0, Math.PI * 2); g.fill();
    for (let layer = 0; layer < 2; layer++) {
      let x = 0;
      while (x < w) {
        const bw = 30 + Math.random() * 60, bh = (layer ? 120 : 60) + Math.random() * (layer ? 140 : 120);
        g.fillStyle = layer ? "#0b0a18" : "#1c1838"; g.fillRect(x, h - bh, bw, bh);
        for (let yy = h - bh + 8; yy < h - 6; yy += 12) for (let xx = x + 5; xx < x + bw - 6; xx += 10)
          if (Math.random() < (layer ? 0.32 : 0.18)) { g.fillStyle = Math.random() < 0.8 ? "#ffcf7a" : "#9ad7ff"; g.fillRect(xx, yy, 5, 6); }
        x += bw + 2;
      }
    }
  }),
  tv: () => canvasTex(256, 160, (g, w, h) => {
    const bg = g.createLinearGradient(0, 0, w, h); bg.addColorStop(0, "#1b3a8a"); bg.addColorStop(1, "#5a1d7a");
    g.fillStyle = bg; g.fillRect(0, 0, w, h);
    g.fillStyle = "#ffd36b"; g.font = "bold 28px sans-serif"; g.textAlign = "center"; g.fillText("PAUSA", w / 2, 60);
    g.font = "14px sans-serif"; g.fillStyle = "#fff"; ["Continuar", "Opciones", "Salir"].forEach((t, i) => g.fillText((i === 0 ? "▶ " : "") + t, w / 2, 92 + i * 20));
    for (let y = 0; y < h; y += 3) { g.fillStyle = "rgba(0,0,0,0.18)"; g.fillRect(0, y, w, 1); }
  }),
  pizza: () => canvasTex(256, 256, (g, w, h) => {
    g.fillStyle = "#c9a26a"; g.fillRect(0, 0, w, h);
    g.fillStyle = "#d98f3a"; g.beginPath(); g.arc(128, 128, 112, 0, Math.PI * 2); g.fill();
    g.fillStyle = "#e8c05a"; g.beginPath(); g.arc(128, 128, 96, 0, Math.PI * 2); g.fill();
    g.fillStyle = "#c9a26a"; g.beginPath(); g.moveTo(128, 128); g.arc(128, 128, 118, -0.3, 1.0); g.fill(); // faltan trozos
    for (let i = 0; i < 14; i++) { const a = Math.random() * 5 + 1.1, r = 20 + Math.random() * 70; g.fillStyle = "#a8322a"; g.beginPath(); g.arc(128 + Math.cos(a) * r, 128 + Math.sin(a) * r, 9, 0, Math.PI * 2); g.fill(); }
    for (let i = 0; i < 10; i++) { const a = Math.random() * 5 + 1.1, r = 20 + Math.random() * 70; g.fillStyle = "#3a6a2a"; g.fillRect(128 + Math.cos(a) * r, 128 + Math.sin(a) * r, 7, 4); }
  }),
};

// ---- Texturas de materiales (tela, madera, metal) ---------------------------------------
function fabricTex(col, seams = true) {
  return canvasTex(256, 256, (g, w, h) => {
    const R = seeded(col.length * 17 + col.charCodeAt(1));
    g.fillStyle = col; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 6000; i++) { g.fillStyle = `rgba(${R() < 0.5 ? "0,0,0" : "255,255,255"},${0.05 * R()})`; g.fillRect(R() * w, R() * h, 1.5, 1.5); }
    for (let y = 0; y < h; y += 3) { g.fillStyle = "rgba(0,0,0,0.035)"; g.fillRect(0, y, w, 1); }
    if (seams) { g.strokeStyle = "rgba(0,0,0,0.3)"; g.lineWidth = 2; g.setLineDash([5, 4]); g.strokeRect(6, 6, w - 12, h - 12); g.setLineDash([]); }
    const v = g.createRadialGradient(w / 2, h / 2, w * 0.2, w / 2, h / 2, w * 0.75); v.addColorStop(0, "rgba(0,0,0,0)"); v.addColorStop(1, "rgba(0,0,0,0.25)"); g.fillStyle = v; g.fillRect(0, 0, w, h);
  });
}
function woodTex(col) {
  return canvasTex(256, 256, (g, w, h) => {
    const R = seeded(col.length * 23 + col.charCodeAt(2));
    g.fillStyle = col; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 70; i++) { const y = R() * h; g.strokeStyle = `rgba(${R() < 0.6 ? "40,20,8" : "255,220,170"},${0.08 + R() * 0.12})`; g.lineWidth = 1 + R() * 2; g.beginPath(); g.moveTo(0, y); g.bezierCurveTo(w * 0.3, y + (R() - 0.5) * 10, w * 0.7, y + (R() - 0.5) * 10, w, y + (R() - 0.5) * 6); g.stroke(); }
    for (let i = 0; i < 3; i++) { g.fillStyle = "rgba(40,20,8,0.25)"; g.beginPath(); g.ellipse(R() * w, R() * h, 8, 3, 0, 0, Math.PI * 2); g.fill(); }
  });
}
// Sombra de contacto falsa (AO) bajo los muebles, típica de los juegos de PS2
function blobShadow(sc, x, z, w, d, ry = 0, a = 0.55) {
  const t = blobShadow.tex || (blobShadow.tex = canvasTex(128, 128, (g) => { const r = g.createRadialGradient(64, 64, 10, 64, 64, 64); r.addColorStop(0, "rgba(0,0,0,1)"); r.addColorStop(1, "rgba(0,0,0,0)"); g.fillStyle = r; g.fillRect(0, 0, 128, 128); }));
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, d), new THREE.MeshBasicMaterial({ map: t, transparent: true, opacity: a, depthWrite: false }));
  m.rotation.set(-Math.PI / 2, 0, ry); m.position.set(x, 0.016, z); sc.add(m); return m;
}

function buildRoom(sc) {
  const T = RoomTex, room = { anim: [] };
  const OLR = 0.014;
  const floorMat = new THREE.MeshLambertMaterial({ map: T.floor() });
  const floor = mesh(new THREE.PlaneGeometry(9, 8), floorMat, V(0, 0, 0), sc, { shadow: false }); floor.rotation.x = -Math.PI / 2; floor.receiveShadow = true;
  const wallMat = new THREE.MeshLambertMaterial({ map: T.wall() });
  const wall = (w, h, pos, ry) => { const m = mesh(new THREE.PlaneGeometry(w, h), wallMat, pos, sc, { shadow: false }); m.rotation.y = ry; m.receiveShadow = true; return m; };
  wall(9, 3, V(0, 1.5, -3.6), 0); wall(8, 3, V(-4.5, 1.5, 0.4), Math.PI / 2); wall(8, 3, V(4.5, 1.5, 0.4), -Math.PI / 2); wall(9, 3, V(0, 1.5, 4.4), Math.PI);
  const ceil = mesh(new THREE.PlaneGeometry(9, 8), toon("#efe6d6"), V(0, 3, 0.4), sc, { shadow: false }); ceil.rotation.x = Math.PI / 2;
  mesh(new THREE.CylinderGeometry(0.3, 0.3, 0.06, 32), new THREE.MeshBasicMaterial({ color: lin("#fff2d0").multiplyScalar(1.05) }), V(0, 2.97, 0), sc, { shadow: false });
  // Zócalo y friso de madera verde
  const wain = toon("#3f5f4a");
  mesh(new THREE.BoxGeometry(9, 0.9, 0.05), wain, V(0, 0.45, -3.57), sc, { shadow: false }).receiveShadow = true;
  mesh(new THREE.BoxGeometry(0.05, 0.9, 8), wain, V(-4.47, 0.45, 0.4), sc, { shadow: false }).receiveShadow = true;
  const trim = toon("#d8c7a6");
  mesh(new THREE.BoxGeometry(9, 0.05, 0.08), trim, V(0, 0.92, -3.55), sc, { shadow: false });
  mesh(new THREE.BoxGeometry(0.08, 0.05, 8), trim, V(-4.45, 0.92, 0.4), sc, { shadow: false });

  // Alfombra
  const rug = mesh(new THREE.CircleGeometry(1.7, 64), new THREE.MeshLambertMaterial({ map: T.rug() }), V(0, 0.012, 0), sc, { shadow: false });
  rug.rotation.x = -Math.PI / 2; rug.receiveShadow = true;

  // Sofá
  const sofaMat = texLam(fabricTex("#7c4a3a", false)), cush = texLam(fabricTex("#9c5e48")), pillowA = toon("#e8a33c"), pillowB = toon("#2f6f73");
  const sofa = new THREE.Group(); sofa.position.set(-0.7, 0, -3.0); sc.add(sofa);
  mesh(roundedBox(2.6, 0.42, 0.95, 0.08), sofaMat, V(0, 0.25, 0), sofa, { outline: OLR });
  mesh(roundedBox(2.6, 0.7, 0.3, 0.1), sofaMat, V(0, 0.75, -0.36), sofa, { outline: OLR });
  for (const s of [-1, 1]) mesh(roundedBox(0.28, 0.62, 0.95, 0.1), sofaMat, V(s * 1.3, 0.42, 0), sofa, { outline: OLR });
  for (const x of [-0.6, 0.6]) mesh(roundedBox(1.15, 0.14, 0.8, 0.06), cush, V(x, 0.48, 0.06), sofa, { outline: OLR });
  for (const x of [-0.75, 0.6]) mesh(roundedBox(1.15, 0.5, 0.18, 0.08), cush, V(x, 0.88, -0.18), sofa, { outline: OLR }).rotation.x = -0.12;
  mesh(roundedBox(0.4, 0.38, 0.14, 0.07), pillowA, V(-1.0, 0.72, -0.05), sofa, { outline: OLR }).rotation.set(-0.2, 0.3, 0.2);
  mesh(roundedBox(0.36, 0.34, 0.14, 0.07), pillowB, V(1.0, 0.72, -0.05), sofa, { outline: OLR }).rotation.set(-0.2, -0.3, -0.25);
  const blanket = mesh(roundedBox(0.8, 0.04, 0.95, 0.02), toon("#d8c7a6"), V(1.05, 0.6, 0.05), sofa, { outline: OLR }); blanket.rotation.z = -0.1;

  // Mesa baja con cosas
  const wood = texLam(woodTex("#8a5a3a")), woodD = texLam(woodTex("#5e3c26"));
  const table = new THREE.Group(); table.position.set(1.65, 0, -1.25); table.rotation.y = -0.25; sc.add(table);
  mesh(roundedBox(1.3, 0.07, 0.75, 0.025), wood, V(0, 0.42, 0), table, { outline: OLR });
  mesh(roundedBox(1.2, 0.04, 0.65, 0.02), woodD, V(0, 0.12, 0), table, { outline: OLR });
  for (const [x, z] of [[-0.58, -0.3], [0.58, -0.3], [-0.58, 0.3], [0.58, 0.3]]) mesh(new THREE.CylinderGeometry(0.03, 0.025, 0.42, 10), woodD, V(x, 0.21, z), table, { outline: OLR });
  // Caja de pizza abierta
  const box = toon("#c9a26a");
  mesh(new THREE.BoxGeometry(0.42, 0.03, 0.42), new THREE.MeshLambertMaterial({ map: T.pizza() }), V(-0.25, 0.47, 0.05), table, { outline: OLR });
  const lid = mesh(new THREE.BoxGeometry(0.42, 0.42, 0.01), box, V(-0.25, 0.68, -0.16), table, { outline: OLR }); lid.rotation.x = -0.25;
  // Latas
  const canTex = (c1, c2) => canvasTex(128, 64, (g, w, h) => { g.fillStyle = c1; g.fillRect(0, 0, w, h); g.fillStyle = c2; g.fillRect(0, h * 0.35, w, h * 0.3); g.fillStyle = "#fff"; g.font = "bold 14px sans-serif"; g.fillText("FIZZ", 40, h * 0.58); });
  [["#c22a2a", "#f2e9d8", 0.25, 0.1], ["#2a6ac2", "#f2e9d8", 0.38, -0.12], ["#2aa36a", "#1a1a1a", 0.5, 0.15]].forEach(([a, b, x, z], i) => {
    const c = mesh(new THREE.CylinderGeometry(0.033, 0.033, 0.12, 20), new THREE.MeshLambertMaterial({ map: canTex(a, b) }), V(x, 0.52, z), table, { outline: OLR * 0.6 });
    if (i === 2) { c.rotation.z = Math.PI / 2; c.position.y = 0.49; }
  });
  // PSP
  const psp = new THREE.Group(); psp.position.set(0.3, 0.47, 0.25); psp.rotation.y = 0.4; table.add(psp);
  mesh(roundedBox(0.17, 0.02, 0.075, 0.02), toon("#18181a"), null, psp, { outline: OLR * 0.5 });
  mesh(new THREE.PlaneGeometry(0.09, 0.05), new THREE.MeshBasicMaterial({ color: lin("#6ab0ff").multiplyScalar(1.3) }), V(0, 0.0105, 0), psp, { shadow: false }).rotation.x = -Math.PI / 2;
  // Bolsa de patatas
  const chips = mesh(roundedBox(0.2, 0.26, 0.06, 0.03), toon("#e8c23a"), V(0.05, 0.47, -0.22), table, { outline: OLR * 0.6 }); chips.rotation.set(-1.35, 0, 0.3);

  // Lámpara de pie
  const lamp = new THREE.Group(); lamp.position.set(-2.55, 0, -3.0); sc.add(lamp);
  mesh(new THREE.CylinderGeometry(0.18, 0.2, 0.04, 24), toon("#2a2a2a"), V(0, 0.02, 0), lamp, { outline: OLR });
  mesh(new THREE.CylinderGeometry(0.018, 0.018, 1.6, 10), toon("#2a2a2a"), V(0, 0.82, 0), lamp, { outline: OLR });
  const shade = mesh(new THREE.CylinderGeometry(0.2, 0.32, 0.36, 28, 1, true), new THREE.MeshBasicMaterial({ color: lin("#ffd9a0").multiplyScalar(1.15), side: THREE.DoubleSide }), V(0, 1.68, 0), lamp, { shadow: false });
  mesh(new THREE.SphereGeometry(0.08, 16, 12), new THREE.MeshBasicMaterial({ color: lin("#fff1c8").multiplyScalar(3) }), V(0, 1.6, 0), lamp, { shadow: false });

  // Ventana con ciudad de noche + cortinas
  const win = new THREE.Group(); win.position.set(2.4, 1.55, -3.58); sc.add(win);
  mesh(new THREE.PlaneGeometry(1.5, 1.2), new THREE.MeshBasicMaterial({ map: T.city() }), V(0, 0, 0.01), win, { shadow: false });
  const frame = toon("#f1ece2");
  for (const [w, h, x, y] of [[1.6, 0.07, 0, 0.62], [1.6, 0.07, 0, -0.62], [0.07, 1.3, -0.78, 0], [0.07, 1.3, 0.78, 0], [0.04, 1.2, 0, 0], [1.5, 0.04, 0, 0.1]])
    mesh(new THREE.BoxGeometry(w, h, 0.06), frame, V(x, y, 0.04), win, { outline: OLR * 0.6 });
  mesh(new THREE.BoxGeometry(1.8, 0.05, 0.25), frame, V(0, -0.66, 0.12), win, { outline: OLR * 0.6 });
  const curtMat = texLam(fabricTex("#7a2a4a", false)); curtMat.side = THREE.DoubleSide;
  room.curtains = [];
  for (const s of [-1, 1]) {
    const g = new THREE.PlaneGeometry(0.55, 1.9, 16, 4); const p = g.attributes.position;
    for (let i = 0; i < p.count; i++) p.setZ(i, Math.sin(p.getX(i) * 28) * 0.04);
    g.computeVertexNormals();
    const c = mesh(g, curtMat, V(s * 0.98, -0.12, 0.12), win, { shadow: false }); room.curtains.push(c);
  }
  mesh(new THREE.CylinderGeometry(0.015, 0.015, 2.4, 8), toon("#2a2a2a"), V(0, 0.86, 0.14), win, { shadow: false }).rotation.z = Math.PI / 2;
  // Plantas
  const plant = (pos, s) => {
    const p = new THREE.Group(); p.position.copy(pos); p.scale.setScalar(s); sc.add(p);
    mesh(new THREE.CylinderGeometry(0.2, 0.15, 0.34, 20), toon("#c46a43"), V(0, 0.17, 0), p, { outline: OLR });
    const leaf = toon("#4f8f4a"), leaf2 = toon("#6fb05e");
    for (let i = 0; i < 9; i++) {
      const piv = new THREE.Group(); piv.position.y = 0.32; piv.rotation.set(rand(0.2, 0.9), i * 0.7, 0); p.add(piv);
      mesh(new THREE.SphereGeometry(0.16, 12, 8), i % 2 ? leaf : leaf2, V(0, 0.3, 0), piv, { outline: OLR }).scale.set(0.35, 1.25, 0.1);
    }
    return p;
  };
  room.plants = [plant(V(3.7, 0, -3.0), 1.3), plant(V(-3.9, 0, 2.2), 1.0)];

  // Mueble de la tele (pared izquierda)
  const tvG = new THREE.Group(); tvG.position.set(-4.1, 0, 0.0); tvG.rotation.y = Math.PI / 2; sc.add(tvG);
  mesh(roundedBox(1.8, 0.5, 0.45, 0.04), woodD, V(0, 0.25, 0), tvG, { outline: OLR });
  for (const x of [-0.45, 0.45]) mesh(new THREE.BoxGeometry(0.8, 0.36, 0.01), wood, V(x, 0.25, 0.226), tvG, { shadow: false });
  mesh(roundedBox(1.3, 0.78, 0.07, 0.025), toon("#111"), V(0, 0.98, 0), tvG, { outline: OLR });
  const tvScreen = mesh(new THREE.PlaneGeometry(1.2, 0.68), new THREE.MeshBasicMaterial({ map: T.tv() }), V(0, 0.98, 0.037), tvG, { shadow: false });
  mesh(new THREE.BoxGeometry(0.3, 0.05, 0.2), toon("#111"), V(0, 0.55, 0), tvG, { shadow: false });
  // Consola + mando
  mesh(roundedBox(0.35, 0.07, 0.25, 0.02), toon("#e9e9ee"), V(0.6, 0.535, 0.02), tvG, { outline: OLR * 0.6 });
  room.tvScreen = tvScreen;

  // Estantería con libros y vinilos (pared izquierda, al fondo)
  const shelf = new THREE.Group(); shelf.position.set(-4.25, 0, -2.4); shelf.rotation.y = Math.PI / 2; sc.add(shelf);
  for (let i = 0; i < 4; i++) mesh(new THREE.BoxGeometry(1.4, 0.04, 0.32), wood, V(0, 0.08 + i * 0.5, 0), shelf, { outline: OLR });
  for (const x of [-0.7, 0.7]) mesh(new THREE.BoxGeometry(0.04, 1.6, 0.32), wood, V(x, 0.8, 0), shelf, { outline: OLR });
  const bookGeo = new THREE.BoxGeometry(1, 1, 1), books = new THREE.InstancedMesh(bookGeo, toon("#ffffff"), 60); let bi = 0;
  const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), col = new THREE.Color();
  for (let row = 0; row < 3; row++) {
    let x = -0.64;
    while (x < 0.6 && bi < 60) {
      const vinyl = row === 0, bw = vinyl ? 0.02 : rand(0.035, 0.07), bh = vinyl ? 0.32 : rand(0.22, 0.38), tilt = Math.random() < 0.08 ? 0.25 : 0;
      q.setFromEuler(new THREE.Euler(0, 0, tilt));
      m4.compose(V(x + bw / 2, 0.1 + row * 0.5 + bh / 2, 0.02), q, V(bw, bh, vinyl ? 0.31 : 0.24));
      books.setMatrixAt(bi, m4); books.setColorAt(bi, col.set(lin(["#b8463a", "#2f6f73", "#e8a33c", "#3a2a5a", "#e9d8b4", "#4f8f4a", "#1e1e1e", "#d96a8a"][Math.floor(Math.random() * 8)])));
      bi++; x += bw + 0.006;
    }
  }
  books.count = bi; books.castShadow = true; shelf.add(books);
  // Tocadiscos encima
  mesh(roundedBox(0.45, 0.1, 0.36, 0.02), woodD, V(0, 1.65, 0), shelf, { outline: OLR });
  const disc = mesh(new THREE.CylinderGeometry(0.15, 0.15, 0.01, 32), toon("#111"), V(-0.03, 1.71, 0), shelf, { shadow: false });
  mesh(new THREE.CylinderGeometry(0.04, 0.04, 0.012, 16), toon("#c2342b"), V(0, 0.001, 0), disc, { shadow: false });
  room.disc = disc;

  // Pósters
  const poster = (tex, pos, ry, w = 0.62) => { const p = mesh(new THREE.PlaneGeometry(w, w * 1.4), new THREE.MeshLambertMaterial({ map: tex }), pos, sc, { shadow: false }); p.rotation.y = ry; p.receiveShadow = true; return p; };
  poster(T.posterEye(), V(-1.25, 1.85, -3.58), 0).rotation.z = 0.03;
  poster(T.posterBand(), V(-0.25, 1.9, -3.58), 0).rotation.z = -0.02;
  poster(T.posterPlane(), V(-4.47, 1.75, 1.3), Math.PI / 2, 0.7);

  // Guirnalda de luces (catenaria sobre la pared del fondo y la izquierda)
  const bulbs = []; const bulbGeo = new THREE.SphereGeometry(0.03, 8, 6);
  const colors = ["#ffcf7a", "#ff8fa3", "#9ad7ff", "#c9a2ff", "#ffe9a0"];
  const addString = (a, b, n, sag) => {
    for (let i = 0; i <= n; i++) {
      const t = i / n, p = a.clone().lerp(b, t); p.y -= Math.sin(t * Math.PI) * sag;
      const c = colors[i % colors.length], mat = new THREE.MeshBasicMaterial({ color: lin(c).multiplyScalar(2.6) });
      const m = mesh(bulbGeo, mat, p, sc, { shadow: false }); bulbs.push({ m, base: lin(c), ph: Math.random() * 6 });
    }
  };
  addString(V(-4.4, 2.65, -3.5), V(-1.6, 2.7, -3.5), 14, 0.25);
  addString(V(-1.6, 2.7, -3.5), V(1.4, 2.65, -3.5), 14, 0.28);
  addString(V(-4.4, 2.65, -3.5), V(-4.4, 2.6, 1.6), 22, 0.3);
  room.bulbs = bulbs;

  // Polvo flotando en la luz
  const N = 260, pg = new THREE.BufferGeometry(), pp = new Float32Array(N * 3);
  for (let i = 0; i < N; i++) { pp[i * 3] = rand(-3.5, 3.5); pp[i * 3 + 1] = rand(0.2, 2.8); pp[i * 3 + 2] = rand(-3.3, 2); }
  pg.setAttribute("position", new THREE.BufferAttribute(pp, 3));
  const dot = canvasTex(32, 32, (g) => { const r = g.createRadialGradient(16, 16, 0, 16, 16, 16); r.addColorStop(0, "#fff"); r.addColorStop(1, "rgba(255,255,255,0)"); g.fillStyle = r; g.fillRect(0, 0, 32, 32); });
  const dust = new THREE.Points(pg, new THREE.PointsMaterial({ map: dot, color: lin("#ffe2b0").multiplyScalar(1.2), size: 0.03, transparent: true, opacity: 0.55, depthWrite: false, blending: THREE.AdditiveBlending }));
  sc.add(dust); room.dust = dust;

  // Luces
  sc.add(new THREE.HemisphereLight(lin("#ffe7c7"), lin("#3a2a20"), 0.42));
  const key = new THREE.DirectionalLight(lin("#ffd9a8"), 0.55); key.position.set(-3, 6, 3); key.castShadow = true;
  key.shadow.mapSize.set(2048, 2048); Object.assign(key.shadow.camera, { left: -5, right: 5, top: 5, bottom: -5, near: 0.5, far: 20 }); key.shadow.bias = -0.0008; key.shadow.normalBias = 0.02;
  sc.add(key);
  const lampL = new THREE.PointLight(lin("#ffb56b"), 1.4, 7, 1.4); lampL.position.set(-2.55, 1.6, -2.85); sc.add(lampL);
  const tvL = new THREE.PointLight(lin("#6a8cff"), 0.8, 5, 1.6); tvL.position.set(-3.5, 1.0, 0.0); sc.add(tvL);
  const moon = new THREE.PointLight(lin("#8a9cff"), 0.5, 5, 1.6); moon.position.set(2.4, 1.6, -2.9); sc.add(moon);
  const fairy = new THREE.PointLight(lin("#ff9ac0"), 0.35, 5, 1.6); fairy.position.set(-1.5, 2.4, -3.0); sc.add(fairy);
  room.lights = { key, lampL, tvL, moon };


  // ---- Más detalle: guitarra, ampli, mochila, ropa, radiador, puerta, enchufes, cables
  blobShadow(sc, -0.7, -2.95, 3.2, 1.4); blobShadow(sc, 1.65, -1.25, 1.7, 1.1, 0.25); blobShadow(sc, -4.05, 0, 0.8, 2.2); blobShadow(sc, -4.15, -2.4, 0.6, 1.8);
  blobShadow(sc, 3.7, -3.0, 0.8, 0.8); blobShadow(sc, -2.55, -3.0, 0.6, 0.6);
  // Guitarra eléctrica en su soporte + amplificador
  const gtr = new THREE.Group(); gtr.position.set(-3.55, 0, -3.1); gtr.rotation.y = 0.6; sc.add(gtr);
  const bodyShape = new THREE.Shape(); bodyShape.moveTo(0, -0.22); bodyShape.bezierCurveTo(0.2, -0.24, 0.2, -0.04, 0.12, 0.0); bodyShape.bezierCurveTo(0.16, 0.08, 0.15, 0.16, 0.06, 0.15);
  bodyShape.bezierCurveTo(0.03, 0.2, -0.03, 0.2, -0.06, 0.15); bodyShape.bezierCurveTo(-0.15, 0.16, -0.16, 0.08, -0.12, 0.0); bodyShape.bezierCurveTo(-0.2, -0.04, -0.2, -0.24, 0, -0.22);
  const gb = mesh(new THREE.ExtrudeGeometry(bodyShape, { depth: 0.045, bevelEnabled: true, bevelSize: 0.008, bevelThickness: 0.008, bevelSegments: 2, curveSegments: 16 }), new THREE.MeshPhongMaterial({ color: lin("#b8262c"), shininess: 90, specular: lin("#555555") }), V(0, 0.42, 0), gtr);
  gb.rotation.x = -0.18;
  mesh(new THREE.BoxGeometry(0.11, 0.18, 0.006), lam("#f1ece2"), V(0.02, 0.0, 0.054), gb);
  const neckG = mesh(new THREE.BoxGeometry(0.05, 0.5, 0.025), texLam(woodTex("#c9955a")), V(0, 0.4, 0.03), gb);
  mesh(new THREE.BoxGeometry(0.07, 0.14, 0.02), lam("#1a1a1a"), V(0, 0.31, 0), neckG);
  for (let i = 0; i < 3; i++) mesh(new THREE.BoxGeometry(0.06, 0.008, 0.01), lam("#d9d9d9"), V(0, -0.02 - i * 0.04, 0.05), gb);
  for (const s of [-1, 1]) { const leg = mesh(new THREE.CylinderGeometry(0.008, 0.008, 0.5, 6), lam("#222"), V(s * 0.1, 0.22, -0.06), gtr); leg.rotation.z = s * 0.25; }
  const amp = new THREE.Group(); amp.position.set(-3.1, 0, -3.25); amp.rotation.y = 0.2; sc.add(amp);
  mesh(roundedBox(0.5, 0.42, 0.26, 0.02), texLam(fabricTex("#1c1c1e", false)), V(0, 0.21, 0), amp);
  mesh(new THREE.PlaneGeometry(0.42, 0.26), texLam(canvasTex(128, 80, (g, w, h) => { g.fillStyle = "#2a2a2a"; g.fillRect(0, 0, w, h); for (let y = 0; y < h; y += 3) for (let x = (y / 3) % 2 * 2; x < w; x += 4) { g.fillStyle = "#111"; g.fillRect(x, y, 2, 2); } })), V(0, 0.18, 0.131), amp);
  mesh(new THREE.BoxGeometry(0.46, 0.06, 0.005), lam("#c9b37a"), V(0, 0.36, 0.131), amp);
  for (let i = 0; i < 5; i++) mesh(new THREE.CylinderGeometry(0.012, 0.012, 0.015, 10), lam("#111"), V(-0.16 + i * 0.07, 0.36, 0.137), amp).rotation.x = Math.PI / 2;
  const cable = []; for (let i = 0; i <= 12; i++) { const t = i / 12; cable.push(V(-3.55 + 0.45 * t, 0.02 + Math.sin(t * Math.PI) * 0.02, -2.95 - 0.25 * t + Math.sin(t * 9) * 0.05)); }
  mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(cable), 40, 0.006, 5), lam("#151515"), null, sc);
  // Mochila en el suelo junto al sofá
  const bag = new THREE.Group(); bag.position.set(0.95, 0, -2.45); bag.rotation.y = -0.5; sc.add(bag);
  const bagM = texLam(fabricTex("#2c3e5a"));
  mesh(roundedBox(0.32, 0.42, 0.18, 0.08, 4), bagM, V(0, 0.2, 0), bag).rotation.x = -0.15;
  mesh(roundedBox(0.24, 0.18, 0.08, 0.04, 3), bagM, V(0, 0.12, 0.11), bag);
  mesh(new THREE.TorusGeometry(0.05, 0.012, 6, 16, Math.PI), lam("#1a1a1a"), V(0, 0.42, -0.02), bag);
  blobShadow(sc, 0.95, -2.45, 0.5, 0.4);
  // Zapatillas tiradas
  for (const [x, z, r] of [[2.6, 0.8, 0.5], [2.85, 0.65, -0.2]]) { const sh = mesh(roundedBox(0.11, 0.08, 0.27, 0.035, 3), lam("#e9e6df"), V(x, 0.04, z), sc); sh.rotation.y = r; mesh(roundedBox(0.115, 0.02, 0.275, 0.01), lam("#9c3a2a"), V(0, -0.03, 0), sh); }
  // Sudadera tirada en el reposabrazos del sofá
  const cloth = new THREE.PlaneGeometry(0.5, 0.6, 10, 10), cp = cloth.attributes.position;
  for (let i = 0; i < cp.count; i++) { const x = cp.getX(i), y = cp.getY(i); cp.setZ(i, Math.sin(x * 14) * 0.02 + Math.cos(y * 11) * 0.02 - Math.max(0, Math.abs(y) - 0.1) * 0.6); }
  cloth.computeVertexNormals();
  const cl = mesh(cloth, texLam(fabricTex("#3a5f8a")), V(-2.0, 0.72, -2.95), sc); cl.material.side = THREE.DoubleSide; cl.rotation.set(-Math.PI / 2, 0, 0.3);
  // Radiador bajo la ventana
  const rad = new THREE.Group(); rad.position.set(2.4, 0.15, -3.5); sc.add(rad);
  const radM = new THREE.MeshPhongMaterial({ color: lin("#e8e4dc"), shininess: 40 });
  for (let i = 0; i < 12; i++) mesh(roundedBox(0.07, 0.5, 0.08, 0.02, 2), radM, V(-0.42 + i * 0.077, 0.25, 0), rad);
  mesh(new THREE.CylinderGeometry(0.015, 0.015, 0.95, 8), radM, V(0, 0.04, 0), rad).rotation.z = Math.PI / 2;
  // Puerta en la pared izquierda
  const doorPivot = new THREE.Group(); doorPivot.position.set(-4.47, 0, 2.6 + 0.5); sc.add(doorPivot); room.door = doorPivot;
  const door = new THREE.Group(); door.position.set(0, 0, -0.5); door.rotation.y = Math.PI / 2; doorPivot.add(door);
  mesh(new THREE.BoxGeometry(0.95, 2.1, 0.04), texLam(woodTex("#a7774f")), V(0, 1.05, 0.02), door);
  for (const [x, y, w, h] of [[-0.2, 1.5, 0.3, 0.7], [0.2, 1.5, 0.3, 0.7], [-0.2, 0.55, 0.3, 0.7], [0.2, 0.55, 0.3, 0.7]]) mesh(new THREE.BoxGeometry(w, h, 0.01), texLam(woodTex("#94673f")), V(x, y, 0.045), door);
  for (const [x, w] of [[-0.5, 0.06], [0.5, 0.06]]) mesh(new THREE.BoxGeometry(w, 2.2, 0.06), lam("#efe9de"), V(x, 1.1, 0.02), door);
  mesh(new THREE.BoxGeometry(1.06, 0.06, 0.06), lam("#efe9de"), V(0, 2.16, 0.02), door);
  const knob = mesh(new THREE.SphereGeometry(0.03, 12, 8), new THREE.MeshPhongMaterial({ color: lin("#c9a94a"), shininess: 120 }), V(0.36, 1.0, 0.08), door);
  // Enchufes e interruptor
  for (const [x, y, z, ry] of [[-4.465, 0.3, -0.9, Math.PI / 2], [1.4, 0.3, -3.58, 0], [-4.465, 1.2, 1.95, Math.PI / 2]]) { const pl = mesh(roundedBox(0.08, 0.08, 0.01, 0.01), lam("#f2efe9"), V(x, y, z), sc); pl.rotation.y = ry; }
  // Cables de la tele
  const tvc = []; for (let i = 0; i <= 10; i++) { const t = i / 10; tvc.push(V(-4.3, 0.6 - t * 0.58, -0.3 - t * 0.6)); }
  mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(tvc), 24, 0.006, 5), lam("#111"), null, sc);

  room.update = (t, dt) => {
    tvL.intensity = 0.7 + 0.25 * Math.sin(t * 9) * Math.sin(t * 3.3) + 0.1 * Math.random();
    tvScreen.material.color.setScalar(0.85 + 0.15 * Math.sin(t * 7));
    lampL.intensity = 1.35 + 0.05 * Math.sin(t * 2.1);
    bulbs.forEach(b => b.m.material.color.copy(b.base).multiplyScalar(1.6 + 1.4 * (0.5 + 0.5 * Math.sin(t * 1.7 + b.ph))));
    room.curtains.forEach((c, i) => c.rotation.y = Math.sin(t * 0.6 + i) * 0.03);
    disc.rotation.y += dt * 3.5;
    const p = dust.geometry.attributes.position;
    for (let i = 0; i < p.count; i++) { let y = p.getY(i) + dt * 0.04; if (y > 2.9) y = 0.2; p.setY(i, y); p.setX(i, p.getX(i) + Math.sin(t * 0.3 + i) * dt * 0.02); }
    p.needsUpdate = true;
  };
  return room;
}

// ---- Escena --------------------------------------------------------------------------
function Salon() {
  const S = { scene: new THREE.Scene(), people: {}, t: 0, shake: 0.8, satUp: false, pov: true, focus: null, talk: 0, talker: "", blink: {} };
  const sc = S.scene;
  sc.background = new THREE.Color(lin("#1a1210"));
  sc.fog = new THREE.Fog(lin("#1a1210"), 9, 18);
  const camera = new THREE.PerspectiveCamera(42, 16 / 9, 0.03, 60); S.camera = camera;
  // luz de relleno que sigue a la cámara (para leer bien las caras, como en los juegos de PS2)
  const fill = new THREE.PointLight(lin("#ffe6cc"), 0.45, 6, 1.5); camera.add(fill); sc.add(camera);
  Render.onResize = (w, h) => { camera.aspect = w / h; camera.updateProjectionMatrix(); };
  const room = buildRoom(sc); S.room = room;

  // Personajes y posiciones
  const place = (id, pos, ry, poseName) => {
    const rig = makePerson(id); rig.root.position.copy(pos); rig.root.rotation.y = ry; sc.add(rig.root);
    rig.pose = pose(rig, poseName); applyPose(rig, rig.pose); rig.expr = "neutral";
    rig.root.traverse(o => { if (o.isMesh) o.castShadow = true; });
    S.people[id] = rig; S.blink[id] = rand(1, 4); return rig;
  };
  const adri = place("adri", V(0.05, 0, 0.15), Math.PI * 0.25, "lying");
  const victor = place("victor", V(-1.2, 0, -2.75), 0.35, "sofa");
  const gabriel = place("gabriel", V(0.62, 0, -0.28), -1.74, "lean");
  const aleix = place("aleix", V(-0.38, 0, 0.68), -3.1, "lean");
  // Aleix sujeta la cámara a la altura de la cara
  const aa = aleix.arms[1]; aa.sh.rotation.set(-1.25, 0, 0.25); aa.el.rotation.set(-1.0, 0, 0);
  const ab = aleix.arms[0]; ab.sh.rotation.set(-1.1, 0, -0.35); ab.el.rotation.set(-1.0, 0, 0);
  // Víctor con el brazo en el respaldo
  victor.arms[1].sh.rotation.set(0.35, 0, 1.05); victor.arms[1].el.rotation.set(0, 0, 0.35);
  victor.arms[0].sh.rotation.set(-0.5, 0, -0.15); victor.arms[0].el.rotation.set(-1.2, 0, 0);
  // Gabriel con las manos en las rodillas
  for (const a of gabriel.arms) { a.sh.rotation.set(-0.7, 0, a.s * -0.05); a.el.rotation.set(-0.5, 0, 0); }
  // Adri tumbado, brazos abiertos
  for (const a of adri.arms) { a.sh.rotation.set(0, 0, a.s * 1.1); a.el.rotation.set(0, 0, a.s * 0.3); }
  S.adriHeadVisible = v => adri.head.visible = v;

  const headPos = id => { const p = new THREE.Vector3(); S.people[id].head.getWorldPosition(p); return p; };

  // Cámaras: plano subjetivo (Adri mira al techo) y plano general en 3/4
  S.wide = { pos: V(2.5, 2.15, 3.2), look: V(-0.45, 0.78, -0.85), fov: 42 };
  S.camPos = V(); S.camLook = V(); S.camFov = 70;
  function povCam() {
    const hp = headPos("adri");
    const look = headPos("gabriel").add(headPos("aleix")).multiplyScalar(0.5);
    return { pos: hp.add(V(0.02, 0.06, 0.02)), look, fov: 72, up: V(-0.7, 0, -0.7) };
  }
  const initial = povCam(); S.camPos.copy(initial.pos); S.camLook.copy(initial.look); S.camFov = initial.fov;
  S.adriHeadVisible(false);
  S.camTarget = initial;

  function sitUp() {
    if (S.satUp) return; S.satUp = true; S.pov = false;
    const A = adri.pose, B = pose(adri, "floorSit");
    S.camTarget = S.wide;
    Sound.sfx("whoosh", 0.8, true);
    wait(0.25).then(() => S.adriHeadVisible(true));
    tween(1.4, k => { applyPose(adri, lerpPose(A, B, k)); for (const a of adri.arms) { a.sh.rotation.set(-0.35 * k, 0, a.s * (1.1 - 0.95 * k)); a.el.rotation.set(-0.4 * k, 0, a.s * 0.3 * (1 - k)); } }, ease.inOut)
      .then(() => { adri.pose = B; });
    const G0 = gabriel.pose, G1 = pose(gabriel, "stand");
    tween(1.6, k => applyPose(gabriel, lerpPose(G0, G1, k)), ease.inOut).then(() => gabriel.pose = G1);
    tween(1.6, k => { gabriel.root.position.set(0.62 + 0.43 * k, 0, -0.28 - 0.47 * k); gabriel.root.rotation.y = -1.74 + 0.9 * k;
      for (const a of gabriel.arms) { a.sh.rotation.set(-0.7 + 0.6 * k, 0, a.s * -0.05 + a.s * 0.12 * k); a.el.rotation.set(-0.5 + 0.2 * k, 0, 0); } }, ease.inOut);
    const A0 = aleix.pose, A1 = pose(aleix, "stand");
    tween(1.8, k => { applyPose(aleix, lerpPose(A0, A1, k)); aleix.root.position.set(-0.38 - 0.87 * k, 0, 0.68 + 0.12 * k); aleix.root.rotation.y = -3.1 + (2.2 + 3.1 - 6.283) * k; }, ease.inOut).then(() => aleix.pose = A1);
  }
  S.sitUp = sitUp;

  // Cara: expresión, boca al hablar y parpadeo
  function updateFace(id, dt) {
    const rig = S.people[id];
    S.blink[id] -= dt; let blink = false;
    if (S.blink[id] < 0) { blink = true; if (S.blink[id] < -0.12) S.blink[id] = rand(2, 5); }
    const talking = S.talker === id && Dialogue.typing;
    const mouth = talking && Math.sin(S.t * 22 + id.length) > 0;
    const tex = FaceTex.get(id, rig.expr, mouth, blink);
    if (rig.face.map !== tex) { rig.face.map = tex; rig.face.needsUpdate = true; }
  }

  // Mirar hacia un punto (solo la cabeza; limitado)
  const tmpM = new THREE.Matrix4(), tmpQ = new THREE.Quaternion(), tmpV = new THREE.Vector3();
  function lookAt(id, target, k) {
    const rig = S.people[id], head = rig.head;
    head.parent.updateWorldMatrix(true, false);
    const hp = new THREE.Vector3(); head.getWorldPosition(hp);
    const local = head.parent.worldToLocal(target.clone());
    const hl = head.position;
    const dx = local.x - hl.x, dy = local.y - hl.y, dz = local.z - hl.z;
    const yaw = clamp(Math.atan2(dx, dz), -1.1, 1.1), pitch = clamp(-Math.atan2(dy, Math.hypot(dx, dz)), -0.6, 0.6);
    head.rotation.y += (yaw - head.rotation.y) * k; head.rotation.x += (pitch - head.rotation.x) * k;
  }

  Dialogue.load(DATA.dialogue.escena2_salon);
  Dialogue.onFx = () => {};
  Dialogue.onSpeaker = (sp, node) => {
    S.talker = sp;
    if (S.people[sp]) S.people[sp].expr = node.expression || "neutral";
    if (Dialogue.id === "s04") { // Aleix hace una foto
      wait(0.3).then(() => { flashSet("#ffffff", 0.85); flashTo("#ffffff", 0, 0.5); Sound.sfx("click"); Sound.sfx("shimmer"); });
    }
    if (Dialogue.id === "s05") sitUp();
    if (sp !== "narrador" && sp !== "adri" && S.people[sp]) gesture(sp);
    S.focus = sp;
    if (node.cue === "exit") { Sound.sfx("door"); tween(1.2, k => room.door.rotation.y = -1.3 * k, ease.out); S.auto = V(-4.3, 0, 2.6); }
  };
  Dialogue.onChar = sp => { const L = LOOKS[sp]; Sound.sfx("blip", L ? L.blip : 0.7, !L); };
  Dialogue.onFinish = scene => { if (scene) { flashTo("#000", 1, 1.4); wait(1.5).then(() => goTo(scene)); } else if (!S.freeOn) startFree(); else resumeFree(); };

  // ---- Parte jugable: levantarse y salir de casa de Aleix ----
  const castS = Cast(sc); castS.people.adri = adri; adri.walk = 0; adri.phase = 0;
  const entry = k => DATA.dialogue.escena2_salon.entries[k];
  S.seen = {};
  const talkTo = (key, who) => { S.focus = who || null; S.talkWith = who || null; Dialogue.enter(entry(key)); };
  const ex = (key, label, pos, r) => ({ label, pos, r, cond: () => !S.seen[key], use: () => { S.seen[key] = true; talkTo(key); } });
  const explorer = Explorer({
    rig: adri, walk: 1.5, run: 3.0,
    items: [
      { label: "Hablar con Víctor", pos: V(-1.2, 0, -2.75), r: 1.7, use: () => talkTo("victor", "victor") },
      { label: "Hablar con Gabriel", pos: V(1.05, 0, -0.75), r: 1.3, use: () => talkTo("gabriel", "gabriel") },
      { label: "Hablar con Aleix", pos: V(-1.25, 0, 0.8), r: 1.3, use: () => talkTo("aleix", "aleix") },
      ex("tele", "Mirar la tele", V(-3.6, 0, 0), 1.3),
      ex("ventana", "Mirar por la ventana", V(2.4, 0, -3.0), 1.4),
      ex("pizza", "Mirar la pizza", V(1.65, 0, -1.25), 1.3),
      ex("guitarra", "Mirar la guitarra", V(-3.4, 0, -2.9), 1.3),
      { label: "Salir a la calle", pos: V(-4.25, 0, 2.6), r: 1.3, use: () => { S.leaving = true; talkTo("puerta"); } },
    ],
    circles: [{ x: 1.65, z: -1.25, r: 0.78 }, { x: -2.55, z: -3.0, r: 0.3 }, { x: -3.3, z: -3.15, r: 0.55 }, { x: 0.95, z: -2.45, r: 0.25 }, { x: 1.05, z: -0.75, r: 0.28 }, { x: -1.25, z: 0.8, r: 0.28 }],
    boxes: [{ x0: -2.05, x1: 0.65, z0: -3.7, z1: -2.3 }, { x0: -4.6, x1: -3.7, z0: -1.05, z1: 1.05 }, { x0: -4.6, x1: -3.9, z0: -3.5, z1: -1.4 }, { x0: 1.8, x1: 3.0, z0: -3.7, z1: -3.25 }],
    bounds: { x0: -4.2, x1: 4.15, z0: -3.3, z1: 4.05 },
    marker: () => ({ pos: V(-4.4, 2.3, 2.6), label: "Salida" }),
  });
  S.explorer = explorer; S.exploring = () => explorer.on;
  function startFree() {
    if (!S.satUp) sitUp();
    S.freeOn = true;
    const A0 = adri.pose, B = pose(adri, "stand");
    Sound.sfx("whoosh", 0.6, true);
    tween(1.1, k => { applyPose(adri, lerpPose(A0, B, k)); adri.root.rotation.y = Math.PI * 0.25 + (Math.PI * 0.75 - Math.PI * 0.25) * k * 0; }, ease.inOut)
      .then(() => { adri.pose = B; MissionUI.objective("Sal de casa de Aleix y ve a la panadería Valero"); explorer.start(); });
  }
  function resumeFree() { S.focus = null; S.talkWith = null; if (!S.leaving) explorer.start(); }
  S.freeCam = () => { const a = adri.root.position; return { pos: V(a.x * 0.6 + 1.3, 2.25, Math.min(a.z + 3.1, 4.3)), look: V(a.x * 0.9, 0.85, a.z - 0.9), fov: 52 }; };

  function gesture(id) {
    const rig = S.people[id]; if (id === "aleix" || rig.busy) return;
    const arm = rig.arms[Math.random() < 0.5 ? 0 : 1];
    if (id === "victor" && arm === rig.arms[1]) return;
    rig.busy = true;
    const s0 = arm.sh.rotation.clone(), e0 = arm.el.rotation.clone();
    const s1 = new THREE.Euler(-0.6, 0, arm.s * 0.25), e1 = new THREE.Euler(-1.4, 0, 0);
    tween(0.35, k => { arm.sh.rotation.set(s0.x + (s1.x - s0.x) * k, 0, s0.z + (s1.z - s0.z) * k); arm.el.rotation.set(e0.x + (e1.x - e0.x) * k, 0, e0.z + (e1.z - e0.z) * k); }, ease.out)
      .then(() => wait(0.9))
      .then(() => tween(0.5, k => { arm.sh.rotation.set(s1.x + (s0.x - s1.x) * k, 0, s1.z + (s0.z - s1.z) * k); arm.el.rotation.set(e1.x + (e0.x - e1.x) * k, 0, e1.z + (e0.z - e1.z) * k); }, ease.inOut))
      .then(() => rig.busy = false);
  }

  // Ambiente y entrada
  UI.root.className = "salon"; UI.skip.classList.remove("on");
  Object.assign(Render.comp.uniforms, {});
  const C = Render.comp.uniforms;
  C.uBloom.value = 0.5; C.uAberr.value = 0.02; C.uVignette.value = 0.55; C.uGrain.value = 0.035; C.uWarp.value = 1.2; C.uTint.value.set(1, 1, 1);
  tween(4, k => { C.uAberr.value = 0.02 * (1 - k) + 0.0012 * k; C.uWarp.value = 1.2 * (1 - k); C.uVignette.value = 0.55 - 0.15 * k; }, ease.out);
  flashSet("#ffffff", 1); requestAnimationFrame(() => flashTo("#ffffff", 0, 1.2));
  Sound.play("salon"); Sound.sfx("impact");
  setHud("VIE", "NOCHE", "Casa de Aleix");
  wait(1.6).then(() => Dialogue.start());

  S.press = () => false;
  S.update = dt => {
    S.t += dt; const t = S.t;
    room.update(t, dt);
    // Respiración e idle
    for (const id in S.people) {
      const r = S.people[id];
      if (!(id === "adri" && !S.satUp)) r.torso.rotation.z = Math.sin(t * 0.9 + id.length) * 0.015;
      r.neck.scale.y = 1 + Math.sin(t * 2 + id.length) * 0.01;
      updateFace(id, dt);
    }
    // Miradas
    const adriHead = headPos("adri"); adriHead.y += S.satUp ? 0 : 0.05;
    for (const id of ["victor", "aleix", "gabriel"]) {
      const tgt = S.talker && S.talker !== id && S.talker !== "adri" && S.talker !== "narrador" && S.satUp && Math.sin(t * 0.7 + id.length) > 0.3 ? headPos(S.talker) : adriHead;
      lookAt(id, tgt, Math.min(1, dt * 4));
    }
    if (S.satUp && !S.freeOn) {
      const tgt = S.talker && S.people[S.talker] && S.talker !== "adri" ? headPos(S.talker) : V(2, 1, 2);
      lookAt("adri", tgt, Math.min(1, dt * 3));
    }
    let spd = 0;
    if (S.freeOn) {
      if (S.auto) { const p = adri.root.position, dx = S.auto.x - p.x, dz = S.auto.z - p.z, d = Math.hypot(dx, dz); if (d > 0.05) { spd = 1.2; adri.root.rotation.y = Math.atan2(dx, dz); p.x += dx / d * Math.min(spd * dt, d); p.z += dz / d * Math.min(spd * dt, d); } }
      else spd = explorer.update(dt, camera);
      castS.stride("adri", dt, spd);
      const near = explorer.near && explorer.near.pos;
      if (S.talkWith) lookAt("adri", headPos(S.talkWith), Math.min(1, dt * 4));
      else if (near) lookAt("adri", near.clone().setY(1.0), Math.min(1, dt * 3));
      else lookAt("adri", adri.root.localToWorld(V(0, 1.5, 2)), Math.min(1, dt * 3));
      if (S.talkWith) { const o = S.people[S.talkWith].root.position, p = adri.root.position; let dy = Math.atan2(o.x - p.x, o.z - p.z) - adri.root.rotation.y; dy = Math.atan2(Math.sin(dy), Math.cos(dy)); adri.root.rotation.y += dy * Math.min(1, dt * 4); }
    }
    // Cámara
    let target = S.debug || (S.pov ? povCam() : S.freeOn ? S.freeCam() : S.camTarget);
    const look = target.look.clone(), pos = target.pos.clone();
    if (!S.pov && !S.debug && S.focus && S.people[S.focus] && S.focus !== "adri" && (!S.freeOn || S.talkWith)) {
      const hp = headPos(S.focus); look.lerp(hp, 0.25); pos.lerp(hp, 0.08);
    }
    if (!S.pov && !S.freeOn) { pos.x += (Pointer.x - 0.5) * 0.35; pos.y += (Pointer.y - 0.5) * -0.2; pos.y += Math.sin(t * 0.4) * 0.03; }
    const k = Math.min(1, dt * (S.pov ? 6 : S.freeOn ? 3 : 1.6));
    S.camPos.lerp(pos, k); S.camLook.lerp(look, k); S.camFov += (target.fov - S.camFov) * k;
    S.shake = Math.max(0, S.shake - dt * 0.6);
    camera.position.copy(S.camPos).add(V(Math.sin(t * 13), Math.cos(t * 11), 0).multiplyScalar(S.shake * 0.02));
    // Mareo post-viaje en plano subjetivo
    if (S.pov) { camera.position.x += Math.sin(t * 0.8) * 0.02; camera.position.y += Math.sin(t * 0.6) * 0.015; }
    const upT = target.up || V(0, 1, 0); camera.up.lerp(upT, k).normalize(); camera.lookAt(S.camLook);
    const fov = fitFov(S.camFov, camera.aspect, S.pov ? 110 : 95);
    if (Math.abs(camera.fov - fov) > 0.01) { camera.fov = fov; camera.updateProjectionMatrix(); }
  };
  S.layers = () => [[sc, camera]];
  Render.resize();
  return S;
}
