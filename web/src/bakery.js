// ============================================================================
// ESCENA 4: dentro de la panadería Valero.
// Panadería de barrio de toda la vida: suelo hidráulico, zócalo de azulejos con
// cenefa azul, mostrador de madera con vitrina de bollería, cestas de mimbre con
// barras y payeses, caja registradora antigua, báscula, fluorescentes que
// zumban, el obrador al fondo con el horno encendido y fotos viejas.
// ============================================================================

const BakeryTex = {
  floor: () => canvasTex(512, 512, (g, w, h) => {
    // baldosa hidráulica (20 cm) con flor geométrica
    const t = 128, R = seeded(41);
    for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) {
      g.save(); g.translate(i * t, j * t);
      g.fillStyle = "#e6dccb"; g.fillRect(0, 0, t, t);
      g.fillStyle = "#8a2e24"; g.beginPath(); g.moveTo(t / 2, 6); g.lineTo(t - 6, t / 2); g.lineTo(t / 2, t - 6); g.lineTo(6, t / 2); g.closePath(); g.fill();
      g.fillStyle = "#e6dccb"; g.beginPath(); g.moveTo(t / 2, 22); g.lineTo(t - 22, t / 2); g.lineTo(t / 2, t - 22); g.lineTo(22, t / 2); g.closePath(); g.fill();
      g.fillStyle = "#2a3a4a"; for (let k = 0; k < 4; k++) { g.save(); g.translate(t / 2, t / 2); g.rotate(k * Math.PI / 2); g.beginPath(); g.ellipse(0, -22, 9, 18, 0, 0, Math.PI * 2); g.fill(); g.restore(); }
      g.fillStyle = "#d4a23a"; g.beginPath(); g.arc(t / 2, t / 2, 9, 0, Math.PI * 2); g.fill();
      g.fillStyle = "#2a3a4a"; for (const [x, y] of [[0, 0], [t, 0], [0, t], [t, t]]) { g.beginPath(); g.arc(x, y, 16, 0, Math.PI * 2); g.fill(); }
      g.fillStyle = "rgba(0,0,0,0.35)"; g.fillRect(0, 0, t, 2); g.fillRect(0, 0, 2, t);
      for (let k = 0; k < 400; k++) { g.fillStyle = `rgba(${R() < 0.5 ? "0,0,0" : "255,255,255"},${0.08 * R()})`; g.fillRect(R() * t, R() * t, 2, 2); }
      g.restore();
    }
    // desgaste por donde pisa la gente
    const wear = g.createRadialGradient(w * 0.5, h * 0.6, 20, w * 0.5, h * 0.6, w * 0.6); wear.addColorStop(0, "rgba(255,250,235,0.18)"); wear.addColorStop(1, "rgba(0,0,0,0.12)"); g.fillStyle = wear; g.fillRect(0, 0, w, h);
  }, [3, 3]),
  wall: () => canvasTex(512, 512, (g, w, h) => {
    const R = seeded(52);
    g.fillStyle = "#efe4cc"; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 40; i++) { g.fillStyle = `rgba(${R() < 0.5 ? "120,90,50" : "255,250,240"},${0.04 + R() * 0.05})`; g.beginPath(); g.ellipse(R() * w, R() * h, 30 + R() * 80, 20 + R() * 40, 0, 0, Math.PI * 2); g.fill(); }
    // zócalo de azulejo blanco con cenefa azul (mitad inferior de la textura)
    const z0 = h * 0.52;
    for (let y = z0; y < h; y += 32) for (let x = 0; x < w; x += 32) { g.fillStyle = `rgb(${236 + R() * 10},${236 + R() * 10},${230 + R() * 8})`; g.fillRect(x + 1, y + 1, 30, 30); g.fillStyle = "rgba(255,255,255,0.5)"; g.fillRect(x + 4, y + 4, 8, 3); }
    g.fillStyle = "#c9c2b2"; for (let y = z0; y < h; y += 32) g.fillRect(0, y, w, 1.5); for (let x = 0; x < w; x += 32) g.fillRect(x, z0, 1.5, h - z0);
    g.fillStyle = "#1f4a8a"; g.fillRect(0, z0 - 18, w, 22);
    g.fillStyle = "#f2efe6"; for (let x = 8; x < w; x += 24) { g.beginPath(); g.moveTo(x, z0 - 7); g.lineTo(x + 6, z0 - 13); g.lineTo(x + 12, z0 - 7); g.lineTo(x + 6, z0 - 1); g.fill(); }
    g.fillStyle = "#d4a23a"; g.fillRect(0, z0 - 20, w, 3); g.fillRect(0, z0 + 4, w, 2);
  }, [3, 1]),
  basket: () => canvasTex(128, 64, (g, w, h) => {
    g.fillStyle = "#9a6a32"; g.fillRect(0, 0, w, h);
    for (let y = 0; y < h; y += 6) for (let x = 0; x < w; x += 10) { g.fillStyle = (x / 10 + y / 6) % 2 ? "#b98a48" : "#7a4e22"; g.fillRect(x, y, 10, 6); }
    g.strokeStyle = "rgba(0,0,0,0.3)"; for (let x = 0; x < w; x += 10) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, h); g.stroke(); }
  }, [2, 1]),
  crust: (base = "#c07a30") => canvasTex(128, 128, (g, w, h) => {
    const R = seeded(base.length * 9);
    g.fillStyle = base; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 900; i++) { g.fillStyle = `rgba(${R() < 0.4 ? "80,40,10" : "255,230,180"},${0.12 * R()})`; g.fillRect(R() * w, R() * h, 2, 2); }
    for (let i = 0; i < 60; i++) { g.fillStyle = `rgba(255,250,240,${0.25 * R()})`; g.beginPath(); g.ellipse(R() * w, R() * h, 3 + R() * 7, 2 + R() * 4, R() * 3, 0, Math.PI * 2); g.fill(); }
  }),
  photo: (kind) => canvasTex(128, 160, (g, w, h) => {
    g.fillStyle = "#3a2414"; g.fillRect(0, 0, w, h); g.fillStyle = "#e8dcc0"; g.fillRect(10, 10, w - 20, h - 20);
    const sep = g.createLinearGradient(0, 14, 0, h - 14); sep.addColorStop(0, "#a88a62"); sep.addColorStop(1, "#5a4230"); g.fillStyle = sep; g.fillRect(16, 16, w - 32, h - 52);
    g.fillStyle = "rgba(30,20,10,0.8)";
    if (kind === 0) { // el joven Valero delante de la tienda
      g.fillRect(20, 60, w - 40, 6); g.beginPath(); g.ellipse(64, 70, 12, 14, 0, 0, Math.PI * 2); g.fill(); g.fillRect(50, 82, 28, 34);
      g.fillStyle = "rgba(255,230,180,0.5)"; g.font = "bold 10px Georgia"; g.fillText("VALERO", 40, 50);
    } else if (kind === 1) { // ...con un ojo dibujado a boli
      g.beginPath(); g.ellipse(46, 74, 10, 12, 0, 0, Math.PI * 2); g.fill(); g.beginPath(); g.ellipse(82, 74, 10, 12, 0, 0, Math.PI * 2); g.fill(); g.fillRect(34, 86, 24, 28); g.fillRect(70, 86, 24, 28);
      g.strokeStyle = "#1a3aa0"; g.lineWidth = 2; g.beginPath(); g.ellipse(64, 40, 16, 8, 0, 0, Math.PI * 2); g.stroke(); g.beginPath(); g.arc(64, 40, 4, 0, Math.PI * 2); g.stroke();
    } else { g.fillRect(30, 50, 68, 50); g.fillStyle = "rgba(255,240,200,0.4)"; g.fillRect(40, 60, 48, 20); }
    g.fillStyle = "#3a2a1a"; g.font = "italic 11px Georgia"; g.fillText(["Juny 1979", "Divendres", "El forn, 1985"][kind], 22, h - 22);
  }),
  calendar: () => canvasTex(128, 192, (g, w, h) => {
    g.fillStyle = "#f6f2ea"; g.fillRect(0, 0, w, h);
    g.fillStyle = "#c8102e"; g.fillRect(0, 0, w, 46); g.fillStyle = "#fff"; g.font = "bold 16px Arial"; g.textAlign = "center"; g.fillText("FORN VALERO", w / 2, 20); g.font = "11px Arial"; g.fillText("Desembre", w / 2, 38);
    g.fillStyle = "#222"; g.font = "10px Arial";
    let d = 1; for (let r = 0; r < 5; r++) for (let c = 0; c < 7; c++) { if (d > 31) break; const x = 10 + c * 16, y = 64 + r * 22; g.fillText(d, x + 4, y); if (c === 4) { g.strokeStyle = "#c8102e"; g.lineWidth = 1.5; g.beginPath(); g.arc(x + 4, y - 4, 7, 0, Math.PI * 2); g.stroke(); } d++; }
    g.fillStyle = "#7a5a3a"; g.fillRect(0, h - 40, w, 40); g.fillStyle = "#f2d48a"; g.font = "bold 12px Georgia"; g.fillText("Pa de pagès", w / 2, h - 16);
  }),
  menu: () => canvasTex(256, 256, (g, w, h) => {
    g.fillStyle = "#1c2420"; g.fillRect(0, 0, w, h); g.strokeStyle = "#7a4a2a"; g.lineWidth = 14; g.strokeRect(0, 0, w, h);
    g.fillStyle = "#f2efe6"; g.textAlign = "left"; g.font = "bold 22px Georgia";
    [["Barra", "1,10"], ["Barra rústica", "1,40"], ["Pagès 1 kg", "2,20"], ["Xapata", "1,30"], ["Ensaïmada", "1,60"], ["Croissant", "1,20"], ["Coca de llardons", "3,50"]].forEach(([a, b], i) => { g.fillText(a, 18, 44 + i * 30); g.textAlign = "right"; g.fillText(b + "€", w - 18, 44 + i * 30); g.textAlign = "left"; });
    g.font = "italic 16px Georgia"; g.fillStyle = "#ffd36b"; g.fillText("Divendres: pa de la setmana", 18, h - 16);
  }),
};

function buildBakery(sc) {
  const T = BakeryTex, bk = { anim: [], tubes: [], lights: [] };
  const L = (c, o) => new THREE.MeshLambertMaterial(Object.assign({ color: lin(c) }, o || {}));
  const add = (geo, mat, x, y, z, parent = sc) => { const m = new THREE.Mesh(geo, mat); m.position.set(x, y, z); parent.add(m); return m; };
  const W = 7.2, D = 6.4, H = 3.2;
  // suelo, paredes, techo
  const floor = add(new THREE.PlaneGeometry(W, D, 24, 22), L("#ffffff", { map: T.floor() }), 0, 0, 0); floor.rotation.x = -Math.PI / 2;
  const wallM = L("#ffffff", { map: T.wall() });
  const wall = (w, pos, ry) => { const tx = wallM.map.clone(); tx.needsUpdate = true; tx.wrapS = THREE.RepeatWrapping; tx.repeat.set(w / 2.4, 1); const m = add(new THREE.PlaneGeometry(w, H, Math.ceil(w * 3), 10), L("#ffffff", { map: tx }), pos.x, H / 2, pos.z); m.rotation.y = ry; return m; };
  wall(W, V(0, 0, -D / 2), 0); wall(D, V(-W / 2, 0, 0), Math.PI / 2); wall(D, V(W / 2, 0, 0), -Math.PI / 2);
  // pared delantera con escaparate (vemos la calle de noche)
  const front = new THREE.Group(); front.position.z = D / 2; front.rotation.y = Math.PI; sc.add(front);
  add(new THREE.PlaneGeometry(W, 0.7, 10, 2), wallM, 0, 0.35, 0, front); add(new THREE.PlaneGeometry(W, 0.5, 10, 2), wallM, 0, H - 0.25, 0, front);
  const night = canvasTex(512, 256, (g, w, h) => { const gr = g.createLinearGradient(0, 0, 0, h); gr.addColorStop(0, "#0a0c1c"); gr.addColorStop(1, "#2a2030"); g.fillStyle = gr; g.fillRect(0, 0, w, h); for (let i = 0; i < 8; i++) { g.fillStyle = "#1a1a26"; g.fillRect(i * 64 + 4, 30, 56, h); for (let k = 0; k < 6; k++) if (Math.random() < 0.4) { g.fillStyle = "#ffcf8a"; g.fillRect(i * 64 + 12 + (k % 2) * 22, 50 + Math.floor(k / 2) * 40, 14, 20); } } g.fillStyle = "rgba(255,180,100,0.5)"; g.beginPath(); g.arc(380, 120, 14, 0, Math.PI * 2); g.fill(); g.fillStyle = "rgba(255,190,110,0.12)"; g.beginPath(); g.arc(380, 120, 60, 0, Math.PI * 2); g.fill(); });
  add(new THREE.PlaneGeometry(W - 0.2, 2.0), new THREE.MeshBasicMaterial({ map: night }), 0, 1.7, -0.3, front);
  const glassM = new THREE.MeshPhongMaterial({ color: lin("#8aa0b0"), transparent: true, opacity: 0.16, shininess: 140, specular: lin("#ffffff"), depthWrite: false });
  add(new THREE.PlaneGeometry(W - 0.2, 2.0), glassM, 0, 1.7, -0.05, front);
  const wood = new THREE.MeshLambertMaterial({ map: woodTex("#5a341a") });
  for (const x of [-3.5, -1.2, 1.6, 2.6, 3.5]) add(new THREE.BoxGeometry(0.12, 2.1, 0.14), wood, x, 1.7, -0.05, front);
  add(new THREE.BoxGeometry(W, 0.12, 0.16), wood, 0, 0.7, -0.05, front); add(new THREE.BoxGeometry(W, 0.12, 0.16), wood, 0, 2.72, -0.05, front);
  // letras del escaparate (vistas del revés desde dentro)
  const rev = canvasTex(512, 96, (g, w, h) => { g.translate(w, 0); g.scale(-1, 1); g.fillStyle = "rgba(246,216,154,0.9)"; g.font = "italic bold 54px Georgia"; g.textAlign = "center"; g.fillText("Panadería Valero", w / 2, 64); });
  add(new THREE.PlaneGeometry(3.2, 0.6), new THREE.MeshBasicMaterial({ map: rev, transparent: true, depthWrite: false }), -1.6, 2.3, -0.08, front);
  // campanilla sobre la puerta
  const bell = add(new THREE.ConeGeometry(0.06, 0.1, 10, 1, true), new THREE.MeshPhongMaterial({ color: lin("#c9a44a"), shininess: 100, side: THREE.DoubleSide }), 2.1, 2.6, -0.15, front); bk.bell = bell;
  const ceil = add(new THREE.PlaneGeometry(W, D, 12, 10), L("#ece4d2"), 0, H, 0); ceil.rotation.x = Math.PI / 2;
  // zócalo inferior de madera
  for (const [x, z, ry, w] of [[0, -D / 2 + 0.02, 0, W], [-W / 2 + 0.02, 0, Math.PI / 2, D], [W / 2 - 0.02, 0, -Math.PI / 2, D]]) add(new THREE.BoxGeometry(w, 0.12, 0.03), wood, x, 0.06, z).rotation.y = ry;

  // ---- Fluorescentes ----
  for (const [x, z] of [[-1.2, 0.2], [1.4, 0.2], [0, -2.0]]) {
    const f = new THREE.Group(); f.position.set(x, H - 0.08, z); sc.add(f);
    add(new THREE.BoxGeometry(1.4, 0.08, 0.28), L("#e8e8e2"), 0, 0, 0, f);
    const tm = new THREE.MeshBasicMaterial({ color: lin("#f2fbff") });
    for (const s of [-0.06, 0.06]) add(new THREE.CylinderGeometry(0.025, 0.025, 1.3, 8), tm, 0, -0.06, s, f).rotation.z = Math.PI / 2;
    const gs = new THREE.Sprite(new THREE.SpriteMaterial({ map: StreetTex.glow("220,240,255"), blending: THREE.AdditiveBlending, transparent: true, depthWrite: false, opacity: 0.5 })); gs.scale.set(2.4, 0.8, 1); gs.position.y = -0.1; f.add(gs);
    const pl = new THREE.PointLight(lin("#eaf3ff"), 0.75, 7, 1.5); pl.position.y = -0.3; f.add(pl);
    bk.tubes.push({ tm, gs, pl, base: 0.75, flick: z < -1 });
  }
  // luz cálida general y del horno
  const warm = new THREE.PointLight(lin("#ffcf90"), 0.7, 9, 1.5); warm.position.set(0, 2.4, 1.6); sc.add(warm); bk.warm = warm;

  // ---- Obrador al fondo: puerta abierta con el horno encendido ----
  {
    const g = new THREE.Group(); g.position.set(2.4, 0, -D / 2 + 0.01); sc.add(g);
    const oven = canvasTex(256, 384, (x, w, h) => {
      x.fillStyle = "#1a0e08"; x.fillRect(0, 0, w, h);
      x.fillStyle = "#3a2a20"; x.fillRect(20, 60, w - 40, h - 60);
      const gr = x.createRadialGradient(w / 2, h * 0.55, 10, w / 2, h * 0.55, w * 0.5); gr.addColorStop(0, "#fff0b0"); gr.addColorStop(0.4, "#ff9a30"); gr.addColorStop(1, "rgba(120,30,0,0)");
      x.fillStyle = "#2a1a12"; x.fillRect(40, h * 0.4, w - 80, h * 0.3); x.fillStyle = gr; x.fillRect(52, h * 0.43, w - 104, h * 0.24);
      x.fillStyle = "#8a8a8a"; x.fillRect(40, h * 0.38, w - 80, 10);
      x.fillStyle = "#c9c2b2"; x.fillRect(20, h - 70, 70, 70); x.fillStyle = "rgba(0,0,0,0.2)"; x.fillRect(20, h - 70, 70, 6);
      x.fillStyle = "#e8e2d4"; x.font = "bold 14px Arial"; x.fillText("FARINA", 26, h - 30);
    });
    add(new THREE.PlaneGeometry(1.4, 2.3), new THREE.MeshBasicMaterial({ map: oven }), 0, 1.15, 0, g);
    add(new THREE.BoxGeometry(0.12, 2.4, 0.12), wood, -0.75, 1.2, 0.04, g); add(new THREE.BoxGeometry(0.12, 2.4, 0.12), wood, 0.75, 1.2, 0.04, g); add(new THREE.BoxGeometry(1.62, 0.12, 0.12), wood, 0, 2.4, 0.04, g);
    // cortina de tiras
    for (let i = 0; i < 12; i++) { const s = add(new THREE.PlaneGeometry(0.11, 2.2), new THREE.MeshLambertMaterial({ color: lin(i % 3 === 0 ? "#8a3a2a" : i % 3 === 1 ? "#b89a4a" : "#3a5a3a"), transparent: true, opacity: 0.6, side: THREE.DoubleSide }), -0.62 + i * 0.113, 1.25, 0.08, g); bk.anim.push(t => s.rotation.x = Math.sin(t * 0.9 + i) * 0.02); }
    const ovenL = new THREE.PointLight(lin("#ff8a30"), 1.1, 5, 2); ovenL.position.set(0, 1.0, 0.6); g.add(ovenL); bk.oven = ovenL;
    bk.anim.push(t => ovenL.intensity = bk.ovenBase * (0.85 + Math.sin(t * 7) * 0.05 + Math.sin(t * 13.3) * 0.05));
    // sacos de harina
    for (let i = 0; i < 3; i++) { const sack = add(roundedBox(0.5, 0.32, 0.7, 0.1, 3), L("#e6ddc9", { map: BakeryTex.crust("#e6ddc9") }), -1.4 + (i % 2) * 0.15, 0.16 + Math.floor(i / 2) * 0.3, 0.5 + i * 0.05, g); sack.rotation.y = 0.3 * i; }
  }
  bk.ovenBase = 1.1;

  // ---- Estanterías del fondo con cestas de pan ----
  const crustM = L("#ffffff", { map: T.crust() }), darkCrust = L("#ffffff", { map: T.crust("#9a5a22") }), paleCrust = L("#ffffff", { map: T.crust("#d8a868") });
  const shelf = new THREE.Group(); shelf.position.set(-0.9, 0, -D / 2 + 0.3); sc.add(shelf);
  add(new THREE.BoxGeometry(3.6, 2.5, 0.06), wood, 0, 1.25, -0.25, shelf);
  for (const s of [-1.8, 1.8]) add(new THREE.BoxGeometry(0.08, 2.5, 0.55), wood, s, 1.25, 0, shelf);
  const basketM = L("#ffffff", { map: T.basket() });
  for (let r = 0; r < 3; r++) {
    const y = 0.55 + r * 0.7;
    add(new THREE.BoxGeometry(3.6, 0.05, 0.55), wood, 0, y, 0, shelf);
    for (let i = 0; i < 4; i++) {
      const bx = -1.32 + i * 0.88, b = add(new THREE.BoxGeometry(0.78, 0.22, 0.42), basketM, bx, y + 0.13, 0.02, shelf);
      const kind = (r + i) % 3;
      if (r === 2 && i < 3) { // barras de pie
        for (let k = 0; k < 6; k++) { const ba = add(capsuleGeo(0.035, 0.7, 10), k % 2 ? crustM : paleCrust, bx - 0.28 + k * 0.11, y + 0.42, -0.05 + (k % 2) * 0.08, shelf); ba.rotation.z = (k - 2.5) * 0.08; ba.rotation.x = -0.15; }
      } else if (kind === 0) { // payeses redondos con la cruz
        for (let k = 0; k < 3; k++) { const pa = add(new THREE.SphereGeometry(0.13, 16, 10), darkCrust, bx - 0.22 + k * 0.22, y + 0.28, 0.02, shelf); pa.scale.y = 0.6; add(new THREE.BoxGeometry(0.2, 0.01, 0.015), L("#e8d0a0"), 0, 0.12, 0, pa).rotation.y = 0.7; add(new THREE.BoxGeometry(0.2, 0.01, 0.015), L("#e8d0a0"), 0, 0.12, 0, pa).rotation.y = -0.7; }
      } else if (kind === 1) { // chapatas
        for (let k = 0; k < 3; k++) { const ch = add(roundedBox(0.24, 0.07, 0.13, 0.03, 2), paleCrust, bx - 0.24 + k * 0.24, y + 0.27, 0.02, shelf); ch.rotation.y = (k - 1) * 0.15; }
      } else { // panecillos
        for (let k = 0; k < 8; k++) { const pa = add(new THREE.SphereGeometry(0.055, 10, 8), crustM, bx - 0.27 + (k % 4) * 0.18, y + 0.27 + Math.floor(k / 4) * 0.05, -0.08 + Math.floor(k / 4) * 0.14, shelf); pa.scale.y = 0.75; }
      }
    }
  }
  // pizarra con precios
  add(new THREE.PlaneGeometry(1.1, 1.1), L("#ffffff", { map: T.menu() }), 1.6 - 0.9 + 0.0, 2.35, -D / 2 + 0.02 + 0.3 - 0.29).position.set(-3.0 + 0.2, 2.3, -D / 2 + 0.02);

  // ---- Pared izquierda: fotos, calendario y reloj ----
  const lw = new THREE.Group(); lw.position.set(-W / 2 + 0.02, 0, 0); lw.rotation.y = Math.PI / 2; sc.add(lw);
  [[-1.6, 2.15, 0], [-0.9, 2.25, 1], [-0.2, 2.1, 2]].forEach(([x, y, k]) => add(new THREE.PlaneGeometry(0.42, 0.52), L("#ffffff", { map: T.photo(k) }), x, y, 0.01, lw));
  add(new THREE.PlaneGeometry(0.42, 0.62), L("#ffffff", { map: T.calendar() }), 0.8, 1.95, 0.01, lw);
  // reloj de pared parado a las nueve
  const clock = canvasTex(128, 128, (g) => { g.fillStyle = "#f6f2e8"; g.beginPath(); g.arc(64, 64, 60, 0, Math.PI * 2); g.fill(); g.strokeStyle = "#2a1a0a"; g.lineWidth = 6; g.stroke(); g.fillStyle = "#2a1a0a"; for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; g.fillRect(64 + Math.cos(a) * 48 - 2, 64 + Math.sin(a) * 48 - 2, 4, 4); } g.lineWidth = 5; g.beginPath(); g.moveTo(64, 64); g.lineTo(30, 64); g.stroke(); g.lineWidth = 3; g.beginPath(); g.moveTo(64, 64); g.lineTo(64, 16); g.stroke(); });
  add(new THREE.CircleGeometry(0.22, 24), L("#ffffff", { map: clock }), 1.8, 2.45, 0.02, lw);
  // nevera de bebidas
  { const f = new THREE.Group(); f.position.set(-W / 2 + 0.45, 0, -1.6); f.rotation.y = Math.PI / 2; sc.add(f);
    add(new THREE.BoxGeometry(0.75, 1.9, 0.7), L("#d8d8d2"), 0, 0.95, 0, f);
    const inside = canvasTex(128, 256, (g, w, h) => { g.fillStyle = "#e8f4ff"; g.fillRect(0, 0, w, h); for (let r = 0; r < 4; r++) { g.fillStyle = "#b8c4cc"; g.fillRect(0, 50 + r * 56, w, 4); for (let i = 0; i < 6; i++) { g.fillStyle = ["#c8102e", "#f2a200", "#2a8a3a", "#e8e8e8", "#1a3a8a"][(r * 6 + i) % 5]; g.fillRect(8 + i * 19, 14 + r * 56, 13, 36); } } });
    add(new THREE.PlaneGeometry(0.62, 1.6), new THREE.MeshBasicMaterial({ map: inside }), 0, 1.0, 0.36, f);
    add(new THREE.PlaneGeometry(0.62, 1.6), glassM, 0, 1.0, 0.37, f);
    add(new THREE.PlaneGeometry(0.7, 0.18), new THREE.MeshBasicMaterial({ map: StreetTex.sign("REFRESCS", { w: 256, h: 64, bg: "#c8102e", fg: "#fff", size: 36, font: "Arial Black, Arial" }) }), 0, 1.82, 0.36, f);
  }

  // ---- Mostrador con vitrina ----
  const counter = new THREE.Group(); counter.position.set(-0.4, 0, -0.15); sc.add(counter); bk.counter = counter;
  const cw = 4.2;
  add(new THREE.BoxGeometry(cw, 0.95, 0.75), wood, 0, 0.475, 0, counter);
  // paneles del frontal
  for (let i = 0; i < 6; i++) add(new THREE.BoxGeometry(cw / 6 - 0.08, 0.6, 0.02), new THREE.MeshLambertMaterial({ map: woodTex("#6a3e1e") }), -cw / 2 + cw / 12 + i * cw / 6, 0.45, 0.38, counter);
  add(new THREE.BoxGeometry(cw + 0.1, 0.05, 0.85), L("#d8d0c0"), 0, 0.97, 0, counter);
  // vitrina
  const vit = new THREE.Group(); vit.position.set(-1.25, 1.0, 0.05); counter.add(vit);
  add(new THREE.BoxGeometry(2.4, 0.03, 0.6), L("#f2efe6"), 0, 0.02, 0, vit);
  add(new THREE.BoxGeometry(2.4, 0.03, 0.6), L("#f2efe6"), 0, 0.27, -0.02, vit);
  for (const [w, h, x, y, z, rx] of [[2.4, 0.55, 0, 0.3, 0.3, -0.35], [0.6, 0.55, -1.2, 0.28, 0, 0], [0.6, 0.55, 1.2, 0.28, 0, 0], [2.4, 0.06, 0, 0.56, 0, -Math.PI / 2]]) { const p = add(new THREE.PlaneGeometry(w, h), new THREE.MeshPhongMaterial({ color: lin("#bcd4dc"), transparent: true, opacity: 0.18, shininess: 150, specular: lin("#ffffff"), side: THREE.DoubleSide, depthWrite: false }), x, y, z, vit); p.rotation.x = rx; if (w === 0.6) p.rotation.y = Math.PI / 2; }
  // bollería: croissants, ensaimadas, magdalenas, coca
  const pastry = L("#ffffff", { map: T.crust("#d89a4a") }), sugar = L("#f4efe2");
  for (let i = 0; i < 4; i++) { const c = add(new THREE.TorusGeometry(0.06, 0.03, 8, 12, Math.PI * 1.1), pastry, -1.0 + i * 0.15, 0.06, 0.05, vit); c.rotation.set(-Math.PI / 2, 0, 0.8); }
  for (let i = 0; i < 3; i++) { const e = new THREE.Group(); e.position.set(-0.3 + i * 0.2, 0.06, 0.05); vit.add(e); for (let k = 0; k < 3; k++) { const ring = add(new THREE.TorusGeometry(0.03 + k * 0.025, 0.016, 6, 14), L("#ecc890"), 0, 0, 0, e); ring.rotation.x = -Math.PI / 2; } add(new THREE.CircleGeometry(0.1, 14), sugar, 0, 0.02, 0, e).rotation.x = -Math.PI / 2; }
  for (let i = 0; i < 4; i++) { const m = add(new THREE.CylinderGeometry(0.04, 0.032, 0.05, 10), L("#c8102e"), 0.35 + (i % 2) * 0.1, 0.05, 0.0 + Math.floor(i / 2) * 0.12, vit); add(new THREE.SphereGeometry(0.045, 10, 6, 0, Math.PI * 2, 0, Math.PI / 2), pastry, 0, 0.025, 0, m); }
  { const coca = add(roundedBox(0.5, 0.04, 0.18, 0.015, 2), pastry, 0.8, 0.06, 0.05, vit); for (let k = 0; k < 30; k++) add(new THREE.BoxGeometry(0.012, 0.012, 0.012), L("#f2e6c0"), (Math.random() - 0.5) * 0.45, 0.025, (Math.random() - 0.5) * 0.15, coca); }
  for (let i = 0; i < 3; i++) { const d = add(new THREE.TorusGeometry(0.045, 0.022, 8, 14), L("#7a3a1a"), -0.9 + i * 0.25, 0.3, 0.0, vit); d.rotation.x = -Math.PI / 2; }
  // etiquetas de precio
  for (let i = 0; i < 5; i++) add(new THREE.PlaneGeometry(0.08, 0.05), L("#fffef6"), -1.0 + i * 0.45, 0.07, 0.24, vit).rotation.x = -0.5;
  // caja registradora antigua
  { const reg = new THREE.Group(); reg.position.set(1.25, 1.0, 0.0); counter.add(reg);
    const brass = new THREE.MeshPhongMaterial({ color: lin("#b8923a"), shininess: 80, specular: lin("#ffe0a0") });
    add(new THREE.BoxGeometry(0.5, 0.12, 0.42), brass, 0, 0.06, 0, reg);
    const body = add(new THREE.BoxGeometry(0.46, 0.22, 0.32), brass, 0, 0.23, -0.02, reg); body.rotation.x = -0.25;
    for (let r = 0; r < 3; r++) for (let c = 0; c < 6; c++) add(new THREE.CylinderGeometry(0.014, 0.014, 0.03, 8), L("#f4efe2"), -0.18 + c * 0.07, 0.26 + r * 0.04, 0.12 - r * 0.05, reg);
    const scr = add(new THREE.BoxGeometry(0.3, 0.12, 0.04), brass, 0, 0.42, -0.12, reg);
    add(new THREE.PlaneGeometry(0.24, 0.06), new THREE.MeshBasicMaterial({ map: StreetTex.sign("2,20", { w: 128, h: 32, bg: "#0a0a0a", fg: "#ffd36b", size: 26, font: "Courier New" }) }), 0, 0, 0.021, scr);
    add(new THREE.CylinderGeometry(0.03, 0.03, 0.2, 8), L("#222"), 0.27, 0.2, 0, reg).rotation.z = 0.3;
  }
  // báscula y bolsas de papel
  { const sc2 = new THREE.Group(); sc2.position.set(0.75, 1.0, 0.1); counter.add(sc2);
    add(new THREE.BoxGeometry(0.3, 0.06, 0.25), L("#e8e8e0"), 0, 0.03, 0, sc2); add(new THREE.CylinderGeometry(0.13, 0.13, 0.015, 20), new THREE.MeshPhongMaterial({ color: lin("#c8c8c0"), shininess: 90 }), 0, 0.07, 0, sc2);
    const dial = add(new THREE.CylinderGeometry(0.09, 0.09, 0.04, 20), [L("#c8102e"), L("#ffffff", { map: canvasTex(64, 64, (g) => { g.fillStyle = "#efe6d0"; g.fillRect(0, 0, 64, 64); g.strokeStyle = "#222"; g.lineWidth = 2; for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; g.beginPath(); g.moveTo(32 + Math.cos(a) * 24, 32 + Math.sin(a) * 24); g.lineTo(32 + Math.cos(a) * 29, 32 + Math.sin(a) * 29); g.stroke(); } g.strokeStyle = "#c8102e"; g.beginPath(); g.moveTo(32, 32); g.lineTo(32, 8); g.stroke(); }) }), L("#c8102e")], 0, 0.2, -0.1, sc2); dial.rotation.x = Math.PI / 2 - 0.3;
    for (let i = 0; i < 5; i++) add(new THREE.BoxGeometry(0.22, 0.004, 0.3), L("#c9a774"), -0.4, 1.0 + i * 0.006, 0.12, counter);
  }
  // paquete de pan envuelto (aparece en "wrap")
  const pk = new THREE.Group(); pk.position.set(0.15, 1.04, 0.1); pk.visible = false; counter.add(pk); bk.package = pk;
  add(capsuleGeo(0.06, 0.6, 10), L("#ffffff", { map: canvasTex(64, 64, (g) => { g.fillStyle = "#c9a774"; g.fillRect(0, 0, 64, 64); g.strokeStyle = "rgba(0,0,0,0.2)"; for (let i = 0; i < 10; i++) { g.beginPath(); g.moveTo(0, i * 7); g.lineTo(64, i * 7 + 5); g.stroke(); } }) }), 0, 0, 0, pk).rotation.z = Math.PI / 2;
  // bolsita con el panecillo (aparece en "item")
  const bun = new THREE.Group(); bun.position.set(-0.05, 1.04, 0.3); bun.visible = false; counter.add(bun); bk.bun = bun;
  add(roundedBox(0.12, 0.14, 0.08, 0.02), L("#c9a774"), 0, 0.07, 0, bun);
  const bc = document.createElement("canvas"); bc.width = 256; bc.height = 200; MissionUI.drawBun(bc.getContext("2d"), 256, 200, 0);
  const bunTex = new THREE.CanvasTexture(bc); bunTex.encoding = THREE.sRGBEncoding;
  const bunMesh = add(new THREE.SphereGeometry(0.07, 16, 10), L("#ffffff", { map: T.crust("#c9822f") }), 0, 0.16, 0, bun); bunMesh.scale.y = 0.65;
  const eyeCut = add(new THREE.RingGeometry(0.02, 0.03, 16), new THREE.MeshBasicMaterial({ color: lin("#5a2e0c") }), 0, 0.2, 0.03, bun); eyeCut.rotation.x = -0.9; eyeCut.scale.x = 1.8; bk.eyeCut = eyeCut;

  // Reflejo del Ente en el cristal de la vitrina (solo en el momento raro)
  const eyeR = new THREE.Sprite(new THREE.SpriteMaterial({ map: StreetTex.moon(true), transparent: true, opacity: 0, blending: THREE.AdditiveBlending, depthWrite: false }));
  eyeR.position.set(-1.6, 1.3, 0.25); eyeR.scale.set(0.55, 0.55, 1); sc.add(eyeR); bk.eyeR = eyeR;

  bk.update = (t, dt) => {
    bk.anim.forEach(f => f(t));
    for (const tb of bk.tubes) {
      let k = bk.dark ? 0 : 1;
      if (tb.flick && !bk.dark) k = Math.sin(t * 31) > 0.93 || Math.sin(t * 2.3) > 0.97 ? 0.15 : 1;
      if (bk.dark && tb.flick) k = Math.sin(t * 17) > 0.6 ? 0.6 : 0.05;
      tb.pl.intensity = tb.base * k; tb.gs.material.opacity = 0.5 * k; tb.tm.color.setScalar(0.1 + 0.9 * k);
      if (tb.flick && k < 0.5 && !tb.wasOff && Sound.ready) { Sound.sfx("buzz", 0.12); }
      tb.wasOff = k < 0.5;
    }
  };
  return bk;
}

function Bakery() {
  const S = { t: 0 };
  const sc = new THREE.Scene(); S.scene = sc;
  sc.background = lin("#120c08"); sc.fog = new THREE.Fog(lin("#120c08"), 9, 20);
  const camera = new THREE.PerspectiveCamera(46, 16 / 9, 0.03, 60); S.camera = camera; sc.add(camera);
  Render.onResize = (w, h) => { camera.aspect = w / h; camera.updateProjectionMatrix(); };
  const amb = new THREE.AmbientLight(lin("#5a4636"), 0.55); sc.add(amb);
  const hemi = new THREE.HemisphereLight(lin("#fff2dc"), lin("#4a3020"), 0.35); sc.add(hemi);
  const fill = new THREE.PointLight(lin("#ffe6cc"), 0.35, 5, 1.5); camera.add(fill);
  const bk = buildBakery(sc); S.bk = bk;
  const cast = Cast(sc);
  const shadow = id => { const m = new THREE.Mesh(new THREE.PlaneGeometry(0.9, 0.9), new THREE.MeshBasicMaterial({ map: blobShadowTex(), transparent: true, opacity: 0.5, depthWrite: false })); m.rotation.x = -Math.PI / 2; m.position.y = 0.01; cast.people[id].root.add(m); };
  const adri = cast.place("adri", V(0.6, 0, 3.0), Math.PI); shadow("adri");
  const valero = cast.place("valero", V(-0.35, 0, -0.85), 0.05); shadow("valero");
  for (const a of valero.arms) { a.sh.rotation.set(-0.45, 0, a.s * 0.2); a.el.rotation.set(-1.0, 0, 0); } // manos apoyadas en el mostrador
  S.walkTarget = 1.25; S.speed = 0;

  // Cámaras
  const K = SmoothCam(camera);
  const shots = {
    wide: { pos: V(2.75, 1.85, 2.75), look: V(-0.55, 1.15, -0.6), fov: 50, speed: 1.4 },
    valero: () => { const h = cast.headPos("valero"); return { pos: h.clone().add(V(0.6, 0.05, 1.45)), look: h.clone().add(V(0, -0.06, 0)), fov: 34, speed: 1.6 }; },
    valeroTight: () => { const h = cast.headPos("valero"); return { pos: h.clone().add(V(0.25, 0.02, 0.95)), look: h.clone().add(V(0, -0.02, 0)), fov: 30, speed: 0.9 }; },
    adri: () => { const h = cast.headPos("adri"); return { pos: h.clone().add(V(-0.7, -0.02, -1.25)), look: h.clone().add(V(0, -0.05, 0)), fov: 34, speed: 1.6 }; },
    over: () => { const h = cast.headPos("adri"); return { pos: h.clone().add(V(0.45, 0.12, 0.75)), look: cast.headPos("valero").add(V(0, -0.1, 0)), fov: 40, speed: 1.4 }; },
    door: { pos: V(-1.6, 1.6, 0.9), look: V(1.5, 1.4, 3.2), fov: 48, speed: 1.6 },
    counter: { pos: V(0.9, 1.6, 1.3), look: V(-0.2, 1.05, -0.05), fov: 40, speed: 1.4 },
  };
  K.cut({ pos: V(2.75, 1.85, 3.1), look: V(-0.55, 1.15, -0.6), fov: 52 });
  S.shot = shots.wide; S.weird = 0;

  Dialogue.load(DATA.dialogue.escena4_panaderia);
  Dialogue.onTime = clk => MissionUI.clock(clk);
  Dialogue.onChar = sp => { const L = LOOKS[sp]; Sound.sfx("blip", L ? L.blip : 0.7, !L); };
  Dialogue.onFinish = scene => { if (scene) { flashTo("#000", 1, 1.2); wait(1.3).then(() => goTo(scene)); } };
  const C = Render.comp.uniforms;
  Dialogue.onSpeaker = (sp, node) => {
    cast.talker = sp;
    if (cast.people[sp]) { cast.people[sp].expr = node.expression || "neutral"; if (sp === "valero" && !S.weird) cast.gesture("valero"); }
    const id = Dialogue.id;
    // planos según el momento
    if (S.weird) S.shot = sp === "adri" ? shots.adri() : sp === "valero" ? (["b17", "b19", "b25"].includes(id) ? shots.valeroTight() : shots.valero()) : S.shot;
    else S.shot = sp === "valero" ? (Math.random() < 0.5 ? shots.over() : shots.valero()) : sp === "adri" ? shots.wide : S.shot;
    switch (node.cue) {
      case "enter": Sound.sfx("bell"); tween(0.6, k => bk.bell.rotation.z = Math.sin(k * 20) * 0.4 * (1 - k)); S.shot = shots.wide; break;
      case "wrap": S.shot = shots.counter; { const [l, r] = valero.arms; valero.busy = true;
        tween(2.4, k => { const w = Math.sin(k * Math.PI * 6) * 0.25; l.sh.rotation.set(-0.8 + w, 0, -0.2); r.sh.rotation.set(-0.8 - w, 0, 0.2); l.el.rotation.set(-0.7, 0, 0); r.el.rotation.set(-0.7, 0, 0); }).then(() => { valero.busy = false; bk.package.visible = true; Sound.sfx("click"); }); } break;
      case "glitch": goWeird(); break;
      case "door": S.shot = shots.door; Sound.sfx("bell"); tween(1.2, k => bk.bell.rotation.z = Math.sin(k * 30) * 0.5 * (1 - k)); adri.root.rotation.y = 0; wait(1.4).then(() => adri.root.rotation.y = Math.PI); break;
      case "item": S.shot = shots.counter; bk.bun.visible = true; { const r = valero.arms[1]; tween(0.8, k => { r.sh.rotation.set(-0.45 - 0.6 * k, 0, 0.2); r.el.rotation.set(-1.0 + 0.4 * k, 0, 0); }, ease.out); } tween(1.5, k => { bk.eyeCut.material.color.setRGB(0.35 + 0.65 * k, 0.18 + 0.7 * k, 0.05 + 0.4 * k); }); break;
      case "got_item": MissionUI.item(); GameState.items.push("panecillo"); break;
      case "normal": goNormal(); break;
    }
  };
  function goWeird() {
    S.weird = 1; bk.dark = true;
    const m = Sound.music(); if (m && m.kill) m.kill();
    Sound.sfx("glitch"); wait(0.6).then(() => Sound.play("eerie"));
    S.shot = shots.valeroTight();
    flashSet("#000", 0.85); flashTo("#000", 0, 0.5);
    tween(2, k => { amb.color.copy(lin("#5a4636")).lerp(lin("#2a1840"), k); hemi.intensity = 0.35 * (1 - k * 0.7); bk.warm.intensity = 0.7 * (1 - k * 0.8); bk.ovenBase = 1.1 + 1.2 * k; C.uAberr.value = 0.0012 + 0.004 * k; C.uTint.value.set(1, 1 - 0.1 * k, 1 + 0.18 * k); C.uVignette.value = 0.45 + 0.3 * k; bk.eyeR.material.opacity = 0.3 * k; sc.fog.color.copy(lin("#120c08")).lerp(lin("#0a0612"), k); sc.background.copy(sc.fog.color); }, ease.inOut);
  }
  function goNormal() {
    S.weird = 0; bk.dark = false;
    Sound.sfx("buzz", 0.4); Sound.play("bakery");
    S.shot = shots.wide;
    tween(0.5, k => { amb.color.copy(lin("#2a1840")).lerp(lin("#5a4636"), k); hemi.intensity = 0.35 * (0.3 + 0.7 * k); bk.warm.intensity = 0.7 * (0.2 + 0.8 * k); bk.ovenBase = 2.3 - 1.2 * k; C.uAberr.value = 0.0052 - 0.004 * k; C.uTint.value.set(1, 0.9 + 0.1 * k, 1.18 - 0.18 * k); C.uVignette.value = 0.75 - 0.3 * k; bk.eyeR.material.opacity = 0.3 * (1 - k); sc.fog.color.copy(lin("#0a0612")).lerp(lin("#120c08"), k); sc.background.copy(sc.fog.color); });
    valero.expr = "contento";
  }

  // Ambiente y entrada
  UI.root.className = "bakery"; UI.skip.classList.remove("on");
  C.uBloom.value = 0.65; C.uAberr.value = 0.0012; C.uVignette.value = 0.45; C.uGrain.value = 0.04; C.uWarp.value = 0; C.uTint.value.set(1, 1, 1);
  flashSet("#000", 1); requestAnimationFrame(() => flashTo("#000", 0, 1.0));
  Sound.play("bakery");
  setHud("VIE", GameState.clock() || "20:58", "Panadería Valero");
  MissionUI.clock(GameState.clock() || "20:58");
  MissionUI.objective("Compra pan en la panadería Valero antes de las 21:00");
  wait(0.9).then(() => Dialogue.start());

  S.press = () => false;
  S.update = dt => {
    S.t += dt; const t = S.t;
    bk.update(t, dt);
    const p = adri.root.position, dz = S.walkTarget - p.z;
    const want = Math.abs(dz) > 0.03 ? Math.sign(dz) * 1.1 : 0;
    S.speed += (want - S.speed) * Math.min(1, dt * 4);
    if (Math.abs(dz) < Math.abs(S.speed * dt)) { p.z = S.walkTarget; S.speed *= 0.5; } else p.z += S.speed * dt;
    cast.stride("adri", dt, Math.abs(S.speed));
    cast.update(dt, id => id === "adri" ? cast.headPos("valero") : id === "valero" ? cast.headPos("adri") : null);
    // Valero mira fijamente (sin parpadear) en el momento raro
    if (S.weird) cast.blink.valero = 5;
    K.target = S.debug || S.shot;
    K.update(dt, cam => { cam.position.y += Math.sin(t * 0.6) * 0.01; cam.position.x += (Pointer.x - 0.5) * 0.12; if (S.weird) cam.position.x += Math.sin(t * 7) * 0.003; });
  };
  S.layers = () => [[sc, camera]];
  Render.resize();
  return S;
}
