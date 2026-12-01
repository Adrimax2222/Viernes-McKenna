// ============================================================================
// ESCENA 3 (y epílogo): el centro de noche, camino de la panadería Valero.
// Calle estrecha de pueblo/ciudad catalana: fachadas con balcones de hierro,
// persianas, tiendas con la persiana bajada y grafitis, panot en la acera,
// asfalto mojado, farolas de sodio, coches aparcados, contenedores, plátanos,
// parada del bus (L9), farmacia con la cruz verde y, al final, la panadería.
// Todo con texturas pintadas en canvas y sombreado Gouraud estilo PS2.
// ============================================================================

const StreetTex = (() => {
  const mk = (w, h) => { const c = document.createElement("canvas"); c.width = w; c.height = h; return c; };
  const tex = (c, rep) => { const t = new THREE.CanvasTexture(c); t.encoding = THREE.sRGBEncoding; t.anisotropy = 4; if (rep) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(rep[0], rep[1]); } return t; };
  const grime = (g, w, h, R, n = 3000, a = 0.07) => { for (let i = 0; i < n; i++) { g.fillStyle = `rgba(${R() < 0.55 ? "0,0,0" : "255,255,255"},${a * R()})`; g.fillRect(R() * w, R() * h, 1 + R() * 2, 1 + R() * 2); } };
  const streaks = (g, x, y, w, len, R, a = 0.18) => { for (let i = 0; i < 8; i++) { const xx = x + R() * w; const gr = g.createLinearGradient(0, y, 0, y + len * (0.4 + R() * 0.6)); gr.addColorStop(0, `rgba(40,30,20,${a})`); gr.addColorStop(1, "rgba(40,30,20,0)"); g.fillStyle = gr; g.fillRect(xx, y, 2 + R() * 4, len); } };
  function tag(g, x, y, s, R) {
    const cols = ["#e8e8e8", "#ff4f7a", "#38d0ff", "#f5d33a", "#9cff5a", "#ff8a2a", "#c47bff"];
    g.save(); g.translate(x, y); g.rotate((R() - 0.5) * 0.3); g.lineCap = "round"; g.lineJoin = "round";
    const c = cols[Math.floor(R() * cols.length)];
    const pts = []; let px = 0; for (let i = 0; i < 5 + R() * 5; i++) { pts.push([px, (R() - 0.5) * s]); px += s * (0.25 + R() * 0.35); }
    g.strokeStyle = "#111"; g.lineWidth = s * 0.28; g.beginPath(); pts.forEach(([a, b], i) => i ? g.lineTo(a, b) : g.moveTo(a, b)); g.stroke();
    g.strokeStyle = c; g.lineWidth = s * 0.17; g.stroke();
    if (R() < 0.6) { g.strokeStyle = c; g.lineWidth = 2; g.beginPath(); g.moveTo(0, s * 0.7); g.lineTo(px, s * 0.6); g.stroke(); }
    g.restore();
  }
  // Fachada: color base, molduras, ventanas con persianas (algunas encendidas) y planta baja con tienda
  function facade(spec, R) {
    const ppm = 40, W = Math.round(spec.w * ppm), H = Math.round(spec.h * ppm);
    const cm = mk(W, H), ce = mk(W, H), g = cm.getContext("2d"), e = ce.getContext("2d");
    e.fillStyle = "#000"; e.fillRect(0, 0, W, H);
    const Y = y => H - y * ppm, X = x => (x + spec.w / 2) * ppm;
    g.fillStyle = spec.col; g.fillRect(0, 0, W, H);
    // estucado con manchas
    for (let i = 0; i < 60; i++) { g.fillStyle = `rgba(${R() < 0.5 ? "60,40,30" : "255,245,230"},${0.03 + R() * 0.05})`; g.beginPath(); g.ellipse(R() * W, R() * H, 20 + R() * 80, 10 + R() * 40, R() * 3, 0, Math.PI * 2); g.fill(); }
    grime(g, W, H, R, W * H / 40, 0.06);
    // planta baja de piedra
    const gh = 3.6;
    g.fillStyle = spec.base || "#7d746a"; g.fillRect(0, Y(gh), W, gh * ppm);
    for (let y = 0; y < gh; y += 0.45) { g.fillStyle = "rgba(0,0,0,0.25)"; g.fillRect(0, Y(y), W, 2); }
    for (let x = 0; x < spec.w; x += 0.9) for (let y = 0; y < gh; y += 0.9) { g.fillStyle = "rgba(0,0,0,0.18)"; g.fillRect(X(x - spec.w / 2 + ((y / 0.45) % 2 ? 0.45 : 0)), Y(y + 0.45), 2, 0.45 * ppm); }
    grime(g, W, gh * ppm, R, 1500, 0.08);
    // moldura entre plantas y cornisa
    for (let f = 0; f <= spec.floors; f++) { const y = gh + f * 3; g.fillStyle = "rgba(255,250,240,0.22)"; g.fillRect(0, Y(y + 0.12), W, 0.12 * ppm); g.fillStyle = "rgba(0,0,0,0.3)"; g.fillRect(0, Y(y), W, 3); }
    // ventanas
    spec.wins = [];
    const n = spec.cols, step = spec.w / n;
    for (let f = 1; f <= spec.floors; f++) {
      const base = gh + (f - 1) * 3;
      for (let i = 0; i < n; i++) {
        const cx = -spec.w / 2 + step * (i + 0.5), ww = 1.05, wh = 2.2, y0 = base + 0.35;
        const lit = R() < spec.lit, blind = R() < 0.35 ? 1 : R() < 0.5 ? 0.25 + R() * 0.5 : 0.08 + R() * 0.15;
        spec.wins.push({ cx, y0, ww, wh, f, lit, balcony: spec.balc && (f > 1 || spec.balc > 1) && R() < 0.85 });
        // marco de piedra
        g.fillStyle = "rgba(240,230,210,0.8)"; g.fillRect(X(cx - ww / 2 - 0.12), Y(y0 + wh + 0.18), (ww + 0.24) * ppm, (wh + 0.22) * ppm);
        g.fillStyle = "rgba(0,0,0,0.25)"; g.fillRect(X(cx - ww / 2 - 0.12), Y(y0 + wh + 0.18), (ww + 0.24) * ppm, 3);
        // interior
        const ix = X(cx - ww / 2), iy = Y(y0 + wh), iw = ww * ppm, ih = wh * ppm;
        if (lit) {
          const warm = R() < 0.8;
          const gr = g.createLinearGradient(0, iy, 0, iy + ih); gr.addColorStop(0, warm ? "#ffd89a" : "#a9c8ff"); gr.addColorStop(1, warm ? "#c27a3a" : "#4a5c9a");
          g.fillStyle = gr; g.fillRect(ix, iy, iw, ih);
          e.fillStyle = gr; e.fillRect(ix, iy, iw, ih);
          // cortina y silueta de lámpara o de alguien
          g.fillStyle = "rgba(120,60,30,0.35)"; g.fillRect(ix, iy, iw * 0.22, ih); g.fillRect(ix + iw * 0.78, iy, iw * 0.22, ih);
          e.fillStyle = "rgba(0,0,0,0.5)"; e.fillRect(ix, iy, iw * 0.22, ih); e.fillRect(ix + iw * 0.78, iy, iw * 0.22, ih);
          if (R() < 0.3) { g.fillStyle = "rgba(40,20,10,0.6)"; e.fillStyle = "rgba(0,0,0,0.7)"; for (const c of [g, e]) { c.beginPath(); c.ellipse(ix + iw * 0.5, iy + ih * 0.55, iw * 0.12, ih * 0.1, 0, 0, Math.PI * 2); c.fill(); c.fillRect(ix + iw * 0.4, iy + ih * 0.62, iw * 0.2, ih * 0.38); } }
        } else {
          g.fillStyle = "#14161c"; g.fillRect(ix, iy, iw, ih);
          g.fillStyle = "rgba(120,140,180,0.15)"; g.beginPath(); g.moveTo(ix, iy + ih); g.lineTo(ix + iw * 0.6, iy); g.lineTo(ix + iw, iy); g.lineTo(ix + iw * 0.4, iy + ih); g.fill();
        }
        // carpintería
        g.strokeStyle = spec.frame || "#e9e1cf"; g.lineWidth = 3; g.strokeRect(ix, iy, iw, ih); g.beginPath(); g.moveTo(ix + iw / 2, iy); g.lineTo(ix + iw / 2, iy + ih); g.stroke();
        // persiana enrollable de lamas
        const bh = ih * blind;
        g.fillStyle = spec.blind || "#3f5a3c"; g.fillRect(ix - 2, iy - 2, iw + 4, bh + 2);
        for (let y = 0; y < bh; y += 5) { g.fillStyle = "rgba(0,0,0,0.3)"; g.fillRect(ix - 2, iy + y, iw + 4, 1.5); g.fillStyle = "rgba(255,255,255,0.08)"; g.fillRect(ix - 2, iy + y + 2, iw + 4, 1); }
        e.fillStyle = "#000"; e.fillRect(ix - 2, iy - 2, iw + 4, bh + 2);
        if (lit && blind < 1) for (let y = 0; y < bh; y += 5) { e.fillStyle = "rgba(255,190,110,0.25)"; e.fillRect(ix, iy + y + 2.5, iw, 1); }
        // caja de persiana y manchas de óxido
        g.fillStyle = "rgba(0,0,0,0.22)"; g.fillRect(ix - 6, iy - 10, iw + 12, 8);
        streaks(g, ix, iy + ih + 8, iw, 60, R, 0.12);
      }
    }
    // planta baja: tienda
    const s = spec.shop;
    if (s) {
      const sx = X(-s.w / 2 + (s.dx || 0)), sw = s.w * ppm, top = Y(3.0), sh = 3.0 * ppm;
      if (s.kind === "shutter") {
        g.fillStyle = "#8c9096"; g.fillRect(sx, top, sw, sh);
        for (let y = 0; y < sh; y += 7) { g.fillStyle = "rgba(0,0,0,0.28)"; g.fillRect(sx, top + y, sw, 2); g.fillStyle = "rgba(255,255,255,0.12)"; g.fillRect(sx, top + y + 3, sw, 1); }
        for (let i = 0; i < 4 + R() * 5; i++) tag(g, sx + R() * sw * 0.7, top + sh * (0.25 + R() * 0.6), 18 + R() * 26, R);
        streaks(g, sx, top, sw, sh, R, 0.12);
      } else {
        // escaparate encendido
        const gr = g.createLinearGradient(0, top, 0, top + sh); gr.addColorStop(0, s.glow || "#fff1c8"); gr.addColorStop(1, s.glow2 || "#d08a40");
        g.fillStyle = gr; g.fillRect(sx, top, sw, sh); e.fillStyle = gr; e.globalAlpha = 0.5; e.fillRect(sx, top, sw, sh); e.globalAlpha = 1;
        // reflejo del cristal y la calle oscura reflejada
        const rf = g.createLinearGradient(sx, top, sx + sw, top + sh); rf.addColorStop(0, "rgba(20,24,40,0.35)"); rf.addColorStop(0.5, "rgba(20,24,40,0)"); rf.addColorStop(1, "rgba(20,24,40,0.3)");
        for (const c of [g, e]) { c.fillStyle = rf; c.fillRect(sx, top, sw, sh); }
        // estanterías/siluetas de producto
        for (let r = 0; r < 4; r++) { g.fillStyle = "rgba(40,30,25,0.8)"; g.fillRect(sx, top + sh * (0.3 + r * 0.2), sw, 3); e.fillStyle = "rgba(0,0,0,0.8)"; e.fillRect(sx, top + sh * (0.3 + r * 0.2), sw, 3);
          let xx = sx + 3; while (xx < sx + sw - 8) { const w = 5 + R() * 9, h = 7 + R() * 16; const col = `hsl(${R() * 360},${40 + R() * 40}%,${25 + R() * 40}%)`; g.fillStyle = col; g.fillRect(xx, top + sh * (0.3 + r * 0.2) - h, w, h); g.fillStyle = "rgba(255,255,255,0.25)"; g.fillRect(xx, top + sh * (0.3 + r * 0.2) - h, 1.5, h); e.fillStyle = "rgba(0,0,0,0.55)"; e.fillRect(xx, top + sh * (0.3 + r * 0.2) - h, w, h); xx += w + 1 + R() * 3; } }
        // cliente o dependiente a contraluz
        if (R() < 0.6) { const px = sx + sw * (0.2 + R() * 0.5); for (const c of [g, e]) { c.fillStyle = "rgba(20,14,10,0.85)"; c.beginPath(); c.ellipse(px, top + sh * 0.42, 9, 11, 0, 0, Math.PI * 2); c.fill(); c.fillRect(px - 14, top + sh * 0.5, 28, sh * 0.5); } }
        g.strokeStyle = "#2a2a2e"; g.lineWidth = 6; g.strokeRect(sx, top, sw, sh); g.beginPath(); g.moveTo(sx + sw * 0.7, top); g.lineTo(sx + sw * 0.7, top + sh); g.stroke();
        e.strokeStyle = "#000"; e.lineWidth = 6; e.strokeRect(sx, top, sw, sh); e.beginPath(); e.moveTo(sx + sw * 0.7, top); e.lineTo(sx + sw * 0.7, top + sh); e.stroke();
      }
    }
    // portal de vecinos
    if (spec.door !== undefined) {
      const dx = X(spec.door - 0.7), dw = 1.4 * ppm, dt = Y(2.9);
      g.fillStyle = "#3b2a1e"; g.fillRect(dx, dt, dw, 2.9 * ppm);
      g.strokeStyle = "rgba(0,0,0,0.5)"; g.lineWidth = 3; for (let i = 0; i < 2; i++) g.strokeRect(dx + 6 + i * dw / 2, dt + 8, dw / 2 - 12, 2.9 * ppm - 16);
      g.fillStyle = "#c9a44a"; g.fillRect(dx + dw * 0.46, dt + 1.3 * ppm, 4, 14);
      g.fillStyle = "#cfc8b8"; g.fillRect(dx + dw + 8, dt + 1.1 * ppm, 14, 22); // interfono
    }
    return { map: tex(cm), emi: tex(ce) };
  }
  function asphalt() {
    const c = mk(256, 1024), g = c.getContext("2d"), R = seeded(77);
    g.fillStyle = "#2a2a2e"; g.fillRect(0, 0, 256, 1024);
    for (let i = 0; i < 26000; i++) { const v = R(); g.fillStyle = v < 0.5 ? `rgba(0,0,0,${0.25 * R()})` : `rgba(200,200,210,${0.12 * R()})`; g.fillRect(R() * 256, R() * 1024, 1.5, 1.5); }
    for (let i = 0; i < 10; i++) { g.fillStyle = `rgba(${R() < 0.5 ? "15,15,18" : "60,60,66"},0.45)`; g.fillRect(R() * 200, R() * 1000, 30 + R() * 60, 20 + R() * 80); }
    g.strokeStyle = "rgba(10,10,10,0.6)"; g.lineWidth = 1.5; for (let i = 0; i < 14; i++) { g.beginPath(); let x = R() * 256, y = R() * 1024; g.moveTo(x, y); for (let k = 0; k < 6; k++) { x += (R() - 0.5) * 30; y += R() * 25; g.lineTo(x, y); } g.stroke(); }
    // línea discontinua central
    g.fillStyle = "rgba(235,232,220,0.85)"; for (let y = 0; y < 1024; y += 256) g.fillRect(124, y + 40, 8, 140);
    // bordes oscuros junto al bordillo (agua)
    for (const x of [0, 236]) { const gr = g.createLinearGradient(x, 0, x + 20, 0); gr.addColorStop(x ? 0 : 1, "rgba(0,0,0,0)"); gr.addColorStop(x ? 1 : 0, "rgba(0,0,0,0.5)"); g.fillStyle = gr; g.fillRect(x, 0, 20, 1024); }
    return tex(c, [1, 8]);
  }
  // Panot de Barcelona (la flor de cuatro pétalos)
  function panot() {
    const c = mk(256, 256), g = c.getContext("2d"), R = seeded(99), t = 64;
    g.fillStyle = "#8f8a84"; g.fillRect(0, 0, 256, 256);
    for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) {
      const x = i * t, y = j * t;
      g.fillStyle = `rgb(${140 + R() * 18},${135 + R() * 16},${128 + R() * 14})`; g.fillRect(x + 1, y + 1, t - 2, t - 2);
      g.fillStyle = "rgba(0,0,0,0.22)";
      for (const [cx, cy] of [[x + t / 2, y + t * 0.18], [x + t / 2, y + t * 0.82], [x + t * 0.18, y + t / 2], [x + t * 0.82, y + t / 2]]) { g.beginPath(); g.arc(cx, cy, t * 0.14, 0, Math.PI * 2); g.fill(); }
      g.beginPath(); g.arc(x + t / 2, y + t / 2, t * 0.08, 0, Math.PI * 2); g.fill();
      for (const [cx, cy] of [[x, y], [x + t, y], [x, y + t], [x + t, y + t]]) { g.beginPath(); g.arc(cx, cy, t * 0.2, 0, Math.PI * 2); g.fill(); }
      g.fillStyle = "rgba(30,25,20,0.6)"; g.fillRect(x, y, t, 1.5); g.fillRect(x, y, 1.5, t);
    }
    grime(g, 256, 256, R, 3000, 0.1);
    for (let i = 0; i < 6; i++) { g.fillStyle = "rgba(20,15,10,0.25)"; g.beginPath(); g.ellipse(R() * 256, R() * 256, 4 + R() * 10, 3 + R() * 6, 0, 0, Math.PI * 2); g.fill(); } // chicles
    return tex(c, [1, 1]);
  }
  function sky() {
    const c = mk(32, 512), g = c.getContext("2d");
    const gr = g.createLinearGradient(0, 0, 0, 512);
    gr.addColorStop(0, "#04040c"); gr.addColorStop(0.42, "#0d0f26"); gr.addColorStop(0.5, "#3a2a44"); gr.addColorStop(0.53, "#6a4038"); gr.addColorStop(0.6, "#120c14"); gr.addColorStop(1, "#050307");
    g.fillStyle = gr; g.fillRect(0, 0, 32, 512);
    return tex(c);
  }
  function moon(eye) {
    const c = mk(512, 512), g = c.getContext("2d");
    const halo = g.createRadialGradient(256, 256, 60, 256, 256, 256); halo.addColorStop(0, eye ? "rgba(220,170,255,0.55)" : "rgba(255,240,210,0.4)"); halo.addColorStop(1, "rgba(0,0,0,0)");
    g.fillStyle = halo; g.fillRect(0, 0, 512, 512);
    if (!eye) {
      const b = g.createRadialGradient(236, 236, 10, 256, 256, 100); b.addColorStop(0, "#fffbee"); b.addColorStop(1, "#e8dcc0");
      g.fillStyle = b; g.beginPath(); g.arc(256, 256, 100, 0, Math.PI * 2); g.fill();
      const R = seeded(5); for (let i = 0; i < 14; i++) { g.fillStyle = `rgba(150,140,120,${0.15 + R() * 0.2})`; g.beginPath(); g.arc(200 + R() * 110, 190 + R() * 130, 6 + R() * 22, 0, Math.PI * 2); g.fill(); }
    } else {
      // el ojo del Ente: esclerótica de luz, iris de anillos de colores, pupila
      g.save(); g.beginPath(); g.ellipse(256, 256, 170, 92, 0, 0, Math.PI * 2); g.clip();
      g.fillStyle = "#fff6ea"; g.fillRect(0, 0, 512, 512);
      for (let i = 10; i > 0; i--) { g.fillStyle = `hsl(${(i * 36 + 180) % 360},85%,${45 + (i % 2) * 15}%)`; g.beginPath(); g.arc(256, 256, i * 8.5, 0, Math.PI * 2); g.fill(); }
      g.fillStyle = "#06020c"; g.beginPath(); g.ellipse(256, 256, 14, 34, 0, 0, Math.PI * 2); g.fill();
      g.fillStyle = "#fff"; g.beginPath(); g.arc(230, 228, 9, 0, Math.PI * 2); g.fill();
      g.restore();
      g.strokeStyle = "#ffd36b"; g.lineWidth = 6; g.beginPath(); g.ellipse(256, 256, 172, 94, 0, 0, Math.PI * 2); g.stroke();
      for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; g.strokeStyle = `rgba(255,211,107,${0.3 + (i % 2) * 0.4})`; g.lineWidth = 3; g.beginPath(); g.moveTo(256 + Math.cos(a) * 190, 256 + Math.sin(a) * 110); g.lineTo(256 + Math.cos(a) * 240, 256 + Math.sin(a) * 150); g.stroke(); }
    }
    const t = tex(c); return t;
  }
  function glow(col = "255,190,110") {
    const c = mk(128, 128), g = c.getContext("2d"), r = g.createRadialGradient(64, 64, 2, 64, 64, 64);
    r.addColorStop(0, `rgba(${col},1)`); r.addColorStop(0.25, `rgba(${col},0.45)`); r.addColorStop(1, `rgba(${col},0)`);
    g.fillStyle = r; g.fillRect(0, 0, 128, 128); return tex(c);
  }
  function sign(text, opts = {}) {
    const c = mk(opts.w || 512, opts.h || 128), g = c.getContext("2d"), W = c.width, H = c.height;
    g.fillStyle = opts.bg || "#1a1a1a"; g.fillRect(0, 0, W, H);
    if (opts.border) { g.strokeStyle = opts.border; g.lineWidth = 8; g.strokeRect(6, 6, W - 12, H - 12); }
    g.fillStyle = opts.fg || "#fff"; g.font = `${opts.weight || "bold"} ${opts.size || 64}px ${opts.font || "Georgia, serif"}`; g.textAlign = "center"; g.textBaseline = "middle";
    if (opts.glow) { g.shadowColor = opts.glow; g.shadowBlur = 18; }
    g.fillText(text, W / 2, H / 2 + (opts.dy || 0));
    if (opts.sub) { g.shadowBlur = 0; g.font = `600 ${Math.round((opts.size || 64) * 0.32)}px Arial, sans-serif`; g.fillText(opts.sub, W / 2, H * 0.84); }
    return tex(c);
  }
  function railing() {
    const c = mk(256, 128), g = c.getContext("2d");
    g.clearRect(0, 0, 256, 128); g.strokeStyle = "#141516"; g.fillStyle = "#141516";
    g.lineWidth = 6; g.strokeRect(3, 3, 250, 122);
    g.lineWidth = 3; for (let x = 16; x < 256; x += 16) { g.beginPath(); g.moveTo(x, 4); g.lineTo(x, 124); g.stroke(); }
    g.lineWidth = 3; for (let x = 8; x < 256; x += 32) { g.beginPath(); g.arc(x + 8, 30, 8, 0, Math.PI * 2); g.stroke(); g.beginPath(); g.moveTo(x, 104); g.quadraticCurveTo(x + 8, 88, x + 16, 104); g.stroke(); }
    g.fillRect(0, 20, 256, 4); g.fillRect(0, 108, 256, 4);
    const t = tex(c); t.wrapS = THREE.RepeatWrapping; return t;
  }
  function laundry() {
    const c = mk(256, 128), g = c.getContext("2d"), R = seeded(31); g.clearRect(0, 0, 256, 128);
    g.strokeStyle = "#ddd"; g.lineWidth = 2; g.beginPath(); g.moveTo(0, 10); g.lineTo(256, 10); g.stroke();
    let x = 6; while (x < 240) { const w = 24 + R() * 40, h = 30 + R() * 70; g.fillStyle = `hsl(${R() * 360},${30 + R() * 40}%,${40 + R() * 40}%)`; if (R() < 0.5) g.fillRect(x, 10, w, h); else { g.beginPath(); g.moveTo(x, 10); g.lineTo(x + w, 10); g.lineTo(x + w * 0.85, 10 + h); g.lineTo(x + w * 0.15, 10 + h); g.fill(); } g.fillStyle = "#c9a"; g.fillRect(x + 3, 6, 4, 9); g.fillRect(x + w - 7, 6, 4, 9); x += w + 6; }
    return tex(c);
  }
  function leaves() {
    const c = mk(256, 256), g = c.getContext("2d"), R = seeded(12); g.clearRect(0, 0, 256, 256);
    for (let i = 0; i < 220; i++) {
      const a = R() * Math.PI * 2, r = R() * 110, x = 128 + Math.cos(a) * r, y = 128 + Math.sin(a) * r * 0.9;
      g.fillStyle = `hsl(${85 + R() * 30},${35 + R() * 25}%,${14 + R() * 20}%)`;
      g.save(); g.translate(x, y); g.rotate(R() * 6.3); g.beginPath(); g.moveTo(0, -12); g.lineTo(9, -3); g.lineTo(6, 8); g.lineTo(-6, 8); g.lineTo(-9, -3); g.closePath(); g.fill(); g.restore();
    }
    return tex(c);
  }
  function bark() {
    const c = mk(128, 256), g = c.getContext("2d"), R = seeded(8);
    g.fillStyle = "#8a8a6a"; g.fillRect(0, 0, 128, 256);
    for (let i = 0; i < 60; i++) { g.fillStyle = ["#a7a581", "#6e6c4c", "#c9c4a0", "#5d6046"][Math.floor(R() * 4)]; g.beginPath(); g.ellipse(R() * 128, R() * 256, 6 + R() * 16, 8 + R() * 22, R() * 3, 0, Math.PI * 2); g.fill(); }
    grime(g, 128, 256, R, 1000, 0.1);
    return tex(c, [1, 2]);
  }
  return { facade, asphalt, panot, sky, moon, glow, sign, railing, laundry, leaves, bark, mk, tex, tag, grime };
})();

function buildStreet(sc) {
  const T = StreetTex, st = { anim: [], lamps: [], trees: [], shop: {}, shopZ: {}, cars: [], col: { circles: [], boxes: [] } };
  const R = seeded(2024);
  const L = (c, o) => new THREE.MeshLambertMaterial(Object.assign({ color: lin(c) }, o || {}));
  const add = (geo, mat, x, y, z, parent = sc) => { const m = new THREE.Mesh(geo, mat); m.position.set(x, y, z); parent.add(m); return m; };
  const Z0 = 12, Z1 = -64, LEN = Z0 - Z1, ZC = (Z0 + Z1) / 2;

  // Cielo y estrellas
  const skyM = new THREE.MeshBasicMaterial({ map: T.sky(), side: THREE.BackSide, fog: false, depthWrite: false });
  const skyS = add(new THREE.SphereGeometry(140, 24, 16), skyM, 0, 0, ZC); st.sky = skyS;
  const starG = new THREE.BufferGeometry(), sp = [];
  for (let i = 0; i < 500; i++) { const a = R() * Math.PI * 2, e = 0.25 + R() * 1.2; sp.push(Math.cos(a) * Math.cos(e) * 130, Math.sin(e) * 130, ZC + Math.sin(a) * Math.cos(e) * 130); }
  starG.setAttribute("position", new THREE.Float32BufferAttribute(sp, 3));
  sc.add(new THREE.Points(starG, new THREE.PointsMaterial({ color: 0xcfd8ff, size: 0.35, fog: false, transparent: true, opacity: 0.8 })));
  // Luna (y luego, el ojo)
  const moonM = new THREE.SpriteMaterial({ map: T.moon(false), fog: false, depthWrite: false, transparent: true });
  const moon = new THREE.Sprite(moonM); moon.position.set(-8, 75, -115); moon.scale.set(30, 30, 1); sc.add(moon);
  st.moon = moon; st.moonTex = moonM.map; st.eyeTex = T.moon(true);

  // Calzada (asfalto mojado: Phong con brillo especular de las farolas)
  const road = add(new THREE.PlaneGeometry(7.2, LEN, 12, 120), new THREE.MeshPhongMaterial({ map: T.asphalt(), shininess: 70, specular: lin("#4a4a52") }), 0, 0, ZC);
  road.rotation.x = -Math.PI / 2; road.material.map.repeat.set(1, LEN / 10);
  // charcos
  for (let i = 0; i < 9; i++) { const p = add(new THREE.CircleGeometry(0.5 + R() * 0.9, 18), new THREE.MeshPhongMaterial({ color: lin("#0c0d12"), shininess: 140, specular: lin("#9aa0b8"), transparent: true, opacity: 0.85 }), (R() - 0.5) * 6, 0.006, Z0 - R() * LEN); p.rotation.x = -Math.PI / 2; p.scale.y = 0.5 + R() * 0.4; }
  // Paso de cebra
  for (let i = 0; i < 7; i++) { const z = add(new THREE.PlaneGeometry(0.5, 3), L("#d9d6cc"), -3 + i * 1.0, 0.008, -30); z.rotation.x = -Math.PI / 2; }
  // Aceras con panot y bordillo
  const panotT = T.panot();
  for (const s of [-1, 1]) {
    const tx = panotT.clone(); tx.needsUpdate = true; tx.wrapS = tx.wrapT = THREE.RepeatWrapping; tx.repeat.set(2.6 / 1.28, LEN / 1.28);
    const walk = add(new THREE.PlaneGeometry(2.6, LEN, 6, 120), L("#ffffff", { map: tx }), s * 4.9, 0.15, ZC); walk.rotation.x = -Math.PI / 2;
    add(new THREE.BoxGeometry(0.16, 0.16, LEN, 1, 1, 60), L("#a9a49a"), s * 3.62, 0.07, ZC);
    // sumideros
    for (let z = Z0 - 6; z > Z1; z -= 14) { const d = add(new THREE.PlaneGeometry(0.35, 0.8), L("#111"), s * 3.4, 0.01, z); d.rotation.x = -Math.PI / 2; }
  }

  // Edificios
  const palettes = [["#c9a77a", "#3f5a3c"], ["#d8c7a8", "#5a3b26"], ["#b9846a", "#2f4a5a"], ["#e2d6bf", "#3f5a3c"], ["#a99a8a", "#6a4a2a"], ["#cfb08a", "#2a4a3a"], ["#bfa99a", "#5a2e2a"], ["#d6b892", "#3a4a3a"]];
  const railTex = T.railing();
  const shopsR = [
    { kind: "lit", name: "PORTAL", door: 0 },                                  // casa de Aleix (inicio)
    { kind: "shutter", name: "ESCLAT", sign: { bg: "#e2261a", fg: "#fff", font: "Arial Black, Arial", size: 70 } },
    { kind: "lit", name: "PÍXEL", sign: { bg: "#111", fg: "#fff", font: "Arial Black, Arial", size: 78, border: "#ff2a2a", glow: "#ff2a2a" }, glow: "#d7e6ff", glow2: "#506aa8" },
    { kind: "lit", name: "BAR LLUÍS", sign: { bg: "#0e2a1c", fg: "#ffd36b", size: 56, glow: "#ffd36b" }, glow: "#ffe0a0", glow2: "#9a4a20", awning: "#2a6a3a" },
    { kind: "shutter", name: "MAGNÒLIES", sign: { bg: "#e9e2d0", fg: "#2a3a5a", size: 50, sub: "FLORISTERIA" } },
    { kind: "shutter" },
    { kind: "bakery" },
    { kind: "shutter" },
  ];
  const shopsL = [
    { kind: "shutter", name: "PERRUQUERIA", sign: { bg: "#2a1a3a", fg: "#f2c9ff", size: 46 } },
    { kind: "lit", name: "LOCUTORI", sign: { bg: "#ffd200", fg: "#111", font: "Arial Black, Arial", size: 56 }, glow: "#f4f7ff", glow2: "#8a9ab8" },
    { kind: "shutter" },
    { kind: "pharmacy" },
    { kind: "shutter", name: "BDP", sign: { bg: "#1a3a6a", fg: "#fff", font: "Arial Black, Arial", size: 70, sub: "PAPERERIA" } },
    { kind: "shutter" },
    { kind: "shutter", name: "CAL PEP", sign: { bg: "#5a1a1a", fg: "#f4e4c4", size: 56 } },
    { kind: "shutter" },
  ];
  function building(side, zStart, w, floors, spec) {
    const pal = palettes[Math.floor(R() * palettes.length)], h = 3.6 + floors * 3 + 0.6;
    const g = new THREE.Group(); g.position.set(side * 6.2, 0, zStart - w / 2); g.rotation.y = side > 0 ? -Math.PI / 2 : Math.PI / 2; sc.add(g);
    // en local: x a lo largo de la fachada, z hacia la calle
    const shop = spec.kind === "bakery" ? null : { kind: spec.kind === "lit" ? "lit" : spec.kind === "pharmacy" ? "lit" : "shutter", w: Math.min(w - 1.2, 4.6), dx: spec.door !== undefined ? 1.2 : 0, glow: spec.kind === "pharmacy" ? "#eaffef" : spec.glow, glow2: spec.kind === "pharmacy" ? "#4aa070" : spec.glow2 };
    const f = { w, h, floors, cols: Math.max(2, Math.round(w / 2.4)), col: pal[0], blind: pal[1], lit: 0.28, balc: R() < 0.8 ? 1 : 0, shop: spec.kind === "bakery" ? null : shop, door: spec.door !== undefined ? -w / 2 + 1.1 : (R() < 0.5 && shop && shop.w < w - 2 ? w / 2 - 0.9 : undefined) };
    const tx = T.facade(f, R);
    const fm = new THREE.MeshLambertMaterial({ map: tx.map, emissiveMap: tx.emi, emissive: new THREE.Color(1, 1, 1) });
    add(new THREE.PlaneGeometry(w, h, Math.ceil(w * 1.5), Math.ceil(h * 1.2)), fm, 0, h / 2, 0.01, g);
    // volumen detrás y medianeras
    add(new THREE.BoxGeometry(w, h, 12), L(pal[0]), 0, h / 2, -6.01, g).material.color.multiplyScalar(0.55);
    // cornisa y azotea con trastos (siluetas contra el cielo)
    add(new THREE.BoxGeometry(w + 0.1, 0.28, 0.5), L("#d9d0bf"), 0, h - 0.4, 0.2, g);
    add(new THREE.BoxGeometry(w, 0.9, 0.2), L(pal[0]), 0, h + 0.15, -0.1, g).material.color.multiplyScalar(0.8);
    if (R() < 0.6) add(new THREE.CylinderGeometry(0.5, 0.5, 1.2, 10), L("#7a7a74"), (R() - 0.5) * w * 0.6, h + 0.9, -3, g);
    if (R() < 0.7) { const ant = add(new THREE.CylinderGeometry(0.02, 0.02, 2.4, 4), L("#222"), (R() - 0.5) * w * 0.8, h + 1.4, -1.5, g); add(new THREE.BoxGeometry(1.2, 0.03, 0.03), L("#222"), 0, 0.7, 0, ant); add(new THREE.BoxGeometry(0.8, 0.03, 0.03), L("#222"), 0, 0.3, 0, ant); }
    // balcones de hierro forjado
    for (const win of f.wins) {
      if (!win.balcony) continue;
      const bw = 1.5, bz = 0.55;
      add(new THREE.BoxGeometry(bw, 0.12, bz), L("#cfc6b2"), win.cx, win.y0 - 0.32, bz / 2, g);
      const rt = railTex.clone(); rt.needsUpdate = true;
      const rm = new THREE.MeshLambertMaterial({ map: rt, alphaTest: 0.5, side: THREE.DoubleSide, transparent: false });
      add(new THREE.PlaneGeometry(bw, 1.0), rm, win.cx, win.y0 + 0.24, bz - 0.02, g);
      for (const s of [-1, 1]) add(new THREE.PlaneGeometry(bz, 1.0), rm, win.cx + s * bw / 2, win.y0 + 0.24, bz / 2, g).rotation.y = Math.PI / 2;
      add(new THREE.BoxGeometry(bw + 0.06, 0.05, 0.06), L("#141516"), win.cx, win.y0 + 0.76, bz - 0.02, g);
      // macetas, bicis, bombonas y ropa tendida
      const r = R();
      if (r < 0.3) for (let i = 0; i < 3; i++) { const pot = add(new THREE.CylinderGeometry(0.11, 0.08, 0.2, 8), L("#a0522d"), win.cx - 0.5 + i * 0.45, win.y0 - 0.16, 0.25, g); add(new THREE.IcosahedronGeometry(0.17, 0), L("#2f5a2a"), 0, 0.2, 0, pot); }
      else if (r < 0.45) { const ld = add(new THREE.PlaneGeometry(1.4, 0.7), new THREE.MeshLambertMaterial({ map: T.laundry(), alphaTest: 0.5, side: THREE.DoubleSide }), win.cx, win.y0 + 1.25, bz + 0.05, g); st.anim.push(t => ld.rotation.x = Math.sin(t * 1.3 + win.cx) * 0.06); }
      else if (r < 0.55) add(new THREE.CylinderGeometry(0.15, 0.15, 0.5, 10), L("#e07a1a"), win.cx + 0.5, win.y0 - 0.0, 0.25, g);
    }
    // aire acondicionado y bajantes
    if (R() < 0.7) { const ac = add(new THREE.BoxGeometry(0.8, 0.55, 0.3), L("#d8d8d2"), (R() - 0.5) * w * 0.7, 3.6 + Math.floor(R() * floors) * 3 + 2.7, 0.15, g); add(new THREE.CircleGeometry(0.2, 12), L("#555"), 0.1, 0, 0.16, ac); }
    add(new THREE.CylinderGeometry(0.06, 0.06, h, 6), L("#6a6a66"), w / 2 - 0.12, h / 2, 0.08, g);
    // letrero de la tienda (caja con texto encendido)
    if (spec.name && spec.name !== "PORTAL") {
      const sT = T.sign(spec.name, spec.sign || {});
      const sm = new THREE.MeshLambertMaterial({ map: sT, emissiveMap: sT, emissive: new THREE.Color(spec.kind === "lit" ? 0.95 : 0.35, spec.kind === "lit" ? 0.95 : 0.35, spec.kind === "lit" ? 0.95 : 0.35) });
      add(new THREE.BoxGeometry(Math.min(w - 1, 4), 0.6, 0.18), [L("#222"), L("#222"), L("#222"), L("#222"), sm, L("#222")], shop.dx || 0, 3.25, 0.12, g);
    }
    if (spec.awning) {
      const aw = T.tex((() => { const c = T.mk(128, 64), x = c.getContext("2d"); for (let i = 0; i < 8; i++) { x.fillStyle = i % 2 ? "#e9e2d0" : spec.awning; x.fillRect(i * 16, 0, 16, 64); } return c; })());
      const a = add(new THREE.PlaneGeometry(4.6, 1.3), L("#ffffff", { map: aw, side: THREE.DoubleSide }), 0, 3.05, 0.6, g); a.rotation.x = -0.9;
      // terraza recogida: sillas apiladas
      for (let i = 0; i < 2; i++) for (let k = 0; k < 4; k++) add(new THREE.BoxGeometry(0.45, 0.05, 0.45), L("#9a9a9e"), -1.4 + i * 0.6, 0.5 + k * 0.08, 0.6, g);
    }
    if (spec.kind === "pharmacy") {
      // cruz verde que late
      const cross = new THREE.Group(); cross.position.set(w / 2 - 0.8, 3.6, 0.7); g.add(cross);
      add(new THREE.BoxGeometry(0.08, 0.08, 0.7), L("#333"), 0, 0, -0.35, cross);
      const cm = new THREE.MeshBasicMaterial({ color: lin("#2dff6a") });
      add(new THREE.BoxGeometry(0.75, 0.25, 0.12), cm, 0, 0, 0, cross); add(new THREE.BoxGeometry(0.25, 0.75, 0.12), cm, 0, 0, 0, cross);
      const gs = new THREE.Sprite(new THREE.SpriteMaterial({ map: T.glow("80,255,140"), blending: THREE.AdditiveBlending, transparent: true, depthWrite: false })); gs.scale.set(3, 3, 1); cross.add(gs);
      const pl = new THREE.PointLight(lin("#40ff80"), 0.8, 7, 2); pl.position.set(0, 0, 0.6); cross.add(pl);
      st.anim.push(t => { const k = 0.55 + 0.45 * Math.max(0, Math.sin(t * 3.1)) ** 3; cm.color.setRGB(0.1 * k, k, 0.35 * k); gs.material.opacity = k; pl.intensity = 0.8 * k; });
      const ps = T.sign("FARMÀCIA", { bg: "#0c3a1c", fg: "#c8ffd8", size: 60, glow: "#40ff80" });
      add(new THREE.BoxGeometry(3.6, 0.55, 0.15), [L("#222"), L("#222"), L("#222"), L("#222"), new THREE.MeshLambertMaterial({ map: ps, emissiveMap: ps, emissive: new THREE.Color(1, 1, 1) }), L("#222")], -0.6, 3.25, 0.12, g);
    }
    if (spec.kind === "bakery") st.bakeryGroup = { g, w };
    return g;
  }
  let z = Z0;
  shopsR.forEach((s, i) => { const w = 7 + Math.floor(R() * 4); building(1, z, w, 3 + Math.floor(R() * 3), s); if (s.kind === "lit" && s.door === 0) st.portalZ = z - w + 1.1; if (s.kind === "bakery") { st.bakeryZ = z - w / 2; st.bakeryDoorZ = z - 1.4; st.col.circles.push({ x: 5.1, z: z - 3.6, r: 0.32 }); } st.shopZ[s.name || s.kind + i] = z - w / 2; z -= w; });
  z = Z0 + 3;
  shopsL.forEach((s, i) => { const w = 6 + Math.floor(R() * 5); building(-1, z, w, 3 + Math.floor(R() * 3), s); if (s.kind === "pharmacy") st.pharmacyZ = z - w / 2; st.shopZ[s.name || s.kind + "L" + i] = z - w / 2; z -= w; });
  // edificios que cierran la perspectiva
  for (const zz of [Z1 - 2, Z0 + 14]) { const g = new THREE.Group(); g.position.set(0, 0, zz); g.rotation.y = zz < 0 ? 0 : Math.PI; sc.add(g); const f = { w: 26, h: 19, floors: 5, cols: 9, col: "#9a8a78", blind: "#3f5a3c", lit: 0.3, balc: 1 }; const tx = T.facade(f, R); add(new THREE.PlaneGeometry(26, 19, 20, 12), new THREE.MeshLambertMaterial({ map: tx.map, emissiveMap: tx.emi, emissive: new THREE.Color(1, 1, 1) }), 0, 9.5, 0, g); }

  // ---- Panadería Valero (fachada especial) ----
  {
    const { g, w } = st.bakeryGroup;
    // escaparate con el interior pintado (pan en cestas, mostrador, luz cálida)
    const c = T.mk(512, 256), x = c.getContext("2d");
    const gr = x.createLinearGradient(0, 0, 0, 256); gr.addColorStop(0, "#fff0c8"); gr.addColorStop(1, "#e0a050"); x.fillStyle = gr; x.fillRect(0, 0, 512, 256);
    for (let r = 0; r < 3; r++) { x.fillStyle = "#6a3a1a"; x.fillRect(20, 40 + r * 60, 300, 8); for (let i = 0; i < 9; i++) { x.fillStyle = `hsl(${30 + Math.random() * 8},70%,${40 + Math.random() * 15}%)`; x.beginPath(); x.ellipse(40 + i * 32, 30 + r * 60, 14, 9, 0, 0, Math.PI * 2); x.fill(); } }
    x.fillStyle = "#7a4a2a"; x.fillRect(330, 140, 182, 116); x.fillStyle = "rgba(255,255,255,0.35)"; x.fillRect(330, 140, 182, 40);
    x.fillStyle = "#f7f2e8"; x.fillRect(340, 120, 60, 20);
    x.fillStyle = "rgba(255,255,255,0.4)"; x.font = "bold 30px Georgia"; x.fillText("HAY PAN", 360, 90);
    const it = T.tex(c);
    const winM = new THREE.MeshBasicMaterial({ map: it });
    add(new THREE.PlaneGeometry(w - 2.2, 2.6), winM, -0.6, 1.6, 0.03, g);
    // silueta (cuando llegas tarde)
    const silC = T.mk(128, 256), sx = silC.getContext("2d"); sx.fillStyle = "rgba(20,10,5,0.85)"; sx.beginPath(); sx.ellipse(64, 70, 30, 36, 0, 0, Math.PI * 2); sx.fill(); sx.beginPath(); sx.moveTo(4, 256); sx.quadraticCurveTo(10, 120, 64, 110); sx.quadraticCurveTo(118, 120, 124, 256); sx.fill(); sx.fillRect(34, 22, 60, 24);
    const sil = add(new THREE.PlaneGeometry(0.9, 1.8), new THREE.MeshBasicMaterial({ map: T.tex(silC), transparent: true }), 0.2, 1.4, 0.05, g); sil.visible = false; st.silhouette = sil;
    // marco de madera, puerta con cristal y campanilla
    const wood = L("#4a2a16");
    add(new THREE.BoxGeometry(w - 1.9, 0.12, 0.2), wood, -0.6, 2.95, 0.08, g); add(new THREE.BoxGeometry(w - 1.9, 0.3, 0.2), wood, -0.6, 0.2, 0.08, g);
    for (const xx of [-w / 2 + 0.9, w / 2 - 2.1]) add(new THREE.BoxGeometry(0.14, 2.9, 0.2), wood, xx, 1.5, 0.08, g);
    const door = add(new THREE.PlaneGeometry(1.0, 2.6), new THREE.MeshBasicMaterial({ map: it }), w / 2 - 1.4, 1.4, 0.02, g); door.material = winM;
    add(new THREE.BoxGeometry(0.08, 2.7, 0.15), wood, w / 2 - 0.85, 1.4, 0.06, g);
    // letrero de época
    const bs = T.sign("Panadería Valero", { w: 1024, h: 160, bg: "#2a1608", fg: "#f6d89a", size: 92, font: "Georgia, serif", weight: "italic bold", border: "#c9963a", glow: "#ffb85a", sub: "DESDE 1979 · PA DE PAGÈS · COQUES" });
    add(new THREE.BoxGeometry(w - 1, 0.75, 0.2), [wood, wood, wood, wood, new THREE.MeshLambertMaterial({ map: bs, emissiveMap: bs, emissive: new THREE.Color(1, 0.95, 0.85) }), wood], 0, 3.35, 0.14, g);
    // toldo granate
    const aw = T.tex((() => { const c2 = T.mk(128, 64), x2 = c2.getContext("2d"); for (let i = 0; i < 8; i++) { x2.fillStyle = i % 2 ? "#f0e6d0" : "#7a1e22"; x2.fillRect(i * 16, 0, 16, 64); } x2.fillStyle = "#7a1e22"; x2.fillRect(0, 52, 128, 12); return c2; })());
    const awn = add(new THREE.PlaneGeometry(w - 1, 1.3), L("#ffffff", { map: aw, side: THREE.DoubleSide }), 0, 3.05, 0.62, g); awn.rotation.x = -0.95;
    // luz cálida que sale a la acera
    const bl = new THREE.PointLight(lin("#ffc070"), 1.6, 8, 2); bl.position.set(0, 2.2, 1.5); g.add(bl); st.bakeryLight = bl;
    const pool = add(new THREE.PlaneGeometry(w - 1, 3), new THREE.MeshBasicMaterial({ map: T.glow("255,190,100"), transparent: true, opacity: 0.35, blending: THREE.AdditiveBlending, depthWrite: false }), -0.4, 0.17 - 0, 1.4, g); pool.rotation.x = -Math.PI / 2;
    // persiana metálica (baja si llegas tarde)
    const shut = T.tex((() => { const c3 = T.mk(256, 256), x3 = c3.getContext("2d"); x3.fillStyle = "#8c9096"; x3.fillRect(0, 0, 256, 256); for (let y = 0; y < 256; y += 8) { x3.fillStyle = "rgba(0,0,0,0.3)"; x3.fillRect(0, y, 256, 2); } return c3; })());
    const sh = add(new THREE.PlaneGeometry(w - 1.4, 2.9), L("#ffffff", { map: shut }), -0.1, 4.4, 0.18, g); st.shutter = sh;
    // pizarra en la acera
    const ch = T.tex((() => { const c4 = T.mk(128, 192), x4 = c4.getContext("2d"); x4.fillStyle = "#1d2420"; x4.fillRect(0, 0, 128, 192); x4.strokeStyle = "#7a4a2a"; x4.lineWidth = 10; x4.strokeRect(0, 0, 128, 192); x4.fillStyle = "#f2efe6"; x4.font = "bold 18px Georgia"; x4.textAlign = "center"; x4.fillText("BARRA 1,10€", 64, 46); x4.fillText("PAYÉS 2,20€", 64, 78); x4.fillText("ENSAÏMADA", 64, 112); x4.font = "italic 15px Georgia"; x4.fillText("¡Bon profit!", 64, 160); return c4; })());
    const board = add(new THREE.PlaneGeometry(0.6, 0.9), L("#ffffff", { map: ch }), w / 2 - 3.6, 0.6, 1.1, g); board.rotation.x = -0.18;
  }

  // ---- Farolas: poste, brazo, farol, cono de luz, charco de luz en el suelo ----
  const poleM = L("#22302a"), glowT = T.glow(), coneM = new THREE.MeshBasicMaterial({ color: lin("#ffb060"), transparent: true, opacity: 0.05, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide });
  const poolM = new THREE.MeshBasicMaterial({ map: glowT, transparent: true, opacity: 0.55, blending: THREE.AdditiveBlending, depthWrite: false });
  let lights = 0;
  for (let zz = Z0 - 3, i = 0; zz > Z1 + 2; zz -= 11, i++) {
    const s = i % 2 ? -1 : 1, x = s * 3.85;
    const lamp = new THREE.Group(); lamp.position.set(x, 0, zz); sc.add(lamp); st.col.circles.push({ x, z: zz, r: 0.2 });
    add(new THREE.CylinderGeometry(0.07, 0.1, 5.2, 8), poleM, 0, 2.6, 0, lamp);
    add(new THREE.CylinderGeometry(0.14, 0.16, 0.5, 8), poleM, 0, 0.25, 0, lamp);
    const arm = add(new THREE.BoxGeometry(1.1, 0.06, 0.06), poleM, -s * 0.5, 5.1, 0, lamp);
    const head = add(new THREE.CylinderGeometry(0.12, 0.3, 0.35, 6), poleM, -s * 1.0, 4.95, 0, lamp);
    const bulb = add(new THREE.SphereGeometry(0.12, 8, 6), new THREE.MeshBasicMaterial({ color: lin("#ffd9a0") }), -s * 1.0, 4.76, 0, lamp);
    const gs = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowT, blending: THREE.AdditiveBlending, transparent: true, depthWrite: false, opacity: 0.9 })); gs.position.set(-s * 1.0, 4.7, 0); gs.scale.set(2.4, 2.4, 1); lamp.add(gs);
    const cone = add(new THREE.ConeGeometry(2.2, 4.6, 20, 1, true), coneM, -s * 1.0, 2.4, 0, lamp);
    const pool = add(new THREE.PlaneGeometry(6, 6), poolM, -s * 1.0, 0.2, 0, lamp); pool.rotation.x = -Math.PI / 2;
    if (lights < 7) { const pl = new THREE.PointLight(lin("#ffb46a"), 1.25, 10, 1.6); pl.position.set(-s * 1.0, 4.4, 0); lamp.add(pl); lights++; }
    // papelera en el poste
    add(new THREE.CylinderGeometry(0.2, 0.17, 0.5, 10), L("#3a4a3a"), 0, 0.9, s * 0.25, lamp);
    st.lamps.push({ gs, bulb, phase: R() * 10, flick: R() < 0.15 });
  }
  // Polillas alrededor de las farolas
  const mothG = new THREE.BufferGeometry(), mp = new Float32Array(st.lamps.length * 6 * 3); mothG.setAttribute("position", new THREE.BufferAttribute(mp, 3));
  const moths = new THREE.Points(mothG, new THREE.PointsMaterial({ color: 0xffe2b0, size: 0.06 })); sc.add(moths);

  // ---- Árboles (plátanos con corteza de camuflaje) en alcorques ----
  const barkM = L("#ffffff", { map: T.bark() }), leafM = new THREE.MeshLambertMaterial({ map: T.leaves(), alphaTest: 0.5, side: THREE.DoubleSide });
  for (let zz = Z0 - 8, i = 0; zz > Z1 + 4; zz -= 9, i++) for (const s of [-1, 1]) {
    if ((s > 0 && Math.abs(zz - -10) < 3) || (s > 0 && Math.abs(zz - -20) < 3.5)) continue;
    const x = s * 4.15, tr = new THREE.Group(); tr.position.set(x, 0.15, zz + s * 2); sc.add(tr); st.col.circles.push({ x, z: zz + s * 2, r: 0.26 });
    const tb = barkM.clone(), tl = leafM.clone(); tb.transparent = true; tl.transparent = true; st.trees.push({ x, z: zz + s * 2, mats: [tb, tl], o: 1 });
    add(new THREE.BoxGeometry(1.0, 0.04, 1.0), L("#3a2a1e"), 0, 0.01, 0, tr);
    const tk = add(new THREE.CylinderGeometry(0.13, 0.2, 3.4, 8, 3), tb, 0, 1.7, 0, tr); tk.rotation.z = (R() - 0.5) * 0.1;
    for (let k = 0; k < 3; k++) { const br = add(new THREE.CylinderGeometry(0.05, 0.09, 1.5, 6), tb, 0, 3.2, 0, tr); br.rotation.set((R() - 0.5) * 1.2, R() * 6, (R() - 0.5) * 1.4); }
    for (let k = 0; k < 16; k++) { const lf = add(new THREE.PlaneGeometry(1.6, 1.6), tl, (R() - 0.5) * 2.4, 3.6 + R() * 1.8, (R() - 0.5) * 2.4, tr); lf.rotation.set(R() * 3, R() * 3, R() * 3); }
  }

  // ---- Coches aparcados ----
  function car(x, zz, col, ry) {
    const c = new THREE.Group(); c.position.set(x, 0, zz); c.rotation.y = ry; sc.add(c); st.col.boxes.push({ x0: x - 0.95, x1: x + 0.95, z0: zz - 2.15, z1: zz + 2.15 }); st.cars.push({ x, z: zz });
    const sh = new THREE.Shape(); sh.moveTo(-2.0, 0.35); sh.lineTo(-2.05, 0.75); sh.quadraticCurveTo(-2.0, 0.95, -1.6, 0.98); sh.lineTo(-0.9, 1.05); sh.lineTo(-0.35, 1.48); sh.lineTo(0.95, 1.5); sh.quadraticCurveTo(1.55, 1.45, 1.85, 1.05); sh.quadraticCurveTo(2.05, 0.95, 2.05, 0.7); sh.lineTo(2.0, 0.35); sh.lineTo(-2.0, 0.35);
    const body = new THREE.ExtrudeGeometry(sh, { depth: 1.62, bevelEnabled: true, bevelSize: 0.06, bevelThickness: 0.08, bevelSegments: 2, curveSegments: 6 }); body.translate(0, 0, -0.81);
    const bm = new THREE.MeshPhongMaterial({ color: lin(col), shininess: 90, specular: lin("#888888") });
    add(body, bm, 0, 0, 0, c);
    const gs = new THREE.Shape(); gs.moveTo(-0.82, 1.08); gs.lineTo(-0.33, 1.44); gs.lineTo(0.93, 1.46); gs.quadraticCurveTo(1.45, 1.41, 1.72, 1.08); gs.lineTo(-0.82, 1.08);
    const glass = new THREE.ExtrudeGeometry(gs, { depth: 1.66, bevelEnabled: false }); glass.translate(0, 0, -0.83);
    add(glass, new THREE.MeshPhongMaterial({ color: lin("#0c1018"), shininess: 150, specular: lin("#aab4d0") }), 0, 0, 0, c);
    const wg = new THREE.CylinderGeometry(0.33, 0.33, 0.24, 16), wm = L("#111"), hm = new THREE.MeshPhongMaterial({ color: lin("#9a9aa0"), shininess: 80 });
    for (const [wx, wz] of [[-1.3, 0.78], [1.3, 0.78], [-1.3, -0.78], [1.3, -0.78]]) { const wh = add(wg, wm, wx, 0.33, wz, c); wh.rotation.x = Math.PI / 2; add(new THREE.CylinderGeometry(0.2, 0.2, 0.26, 10), hm, 0, 0, 0, wh); }
    for (const s of [-1, 1]) { add(new THREE.BoxGeometry(0.06, 0.12, 0.3), new THREE.MeshBasicMaterial({ color: lin("#4a0808") }), -2.08, 0.82, s * 0.6, c); add(new THREE.BoxGeometry(0.06, 0.12, 0.34), new THREE.MeshPhongMaterial({ color: lin("#d8d8d0"), shininess: 120 }), 2.1, 0.8, s * 0.55, c); }
    const pt = T.sign("4721 KXZ", { w: 256, h: 56, bg: "#f4f4f0", fg: "#111", size: 40, font: "Arial, sans-serif", border: "#1a3a9a" });
    add(new THREE.PlaneGeometry(0.5, 0.11), L("#ffffff", { map: pt }), -2.13, 0.55, 0, c).rotation.y = -Math.PI / 2;
    add(new THREE.PlaneGeometry(4.4, 2.1), new THREE.MeshBasicMaterial({ map: blobShadowTex(), transparent: true, opacity: 0.7, depthWrite: false }), 0, 0.012, 0, c).rotation.x = -Math.PI / 2;
    return c;
  }
  // coche que circula (sin colisión fija): se crea igual y se le quitan los datos de aparcado
  st.makeCar = col => { const nb = st.col.boxes.length; const c = car(0, 0, col, -Math.PI / 2); st.col.boxes.length = nb; st.cars.pop(); return c; };
  car(-2.55, 4, "#c9c9c4", Math.PI / 2 + 0.02); car(-2.55, -9, "#8a1c1c", Math.PI / 2); car(-2.55, -17.5, "#1f2a44", Math.PI / 2 - 0.02);
  car(-2.55, -40, "#e8e4d8", Math.PI / 2); car(2.55, -24.5, "#3a3a3e", -Math.PI / 2); car(2.55, -55, "#5a6a4a", -Math.PI / 2);
  // moto aparcada en la acera
  st.col.circles.push({ x: -4.3, z: -27, r: 0.75 });
  { const m = new THREE.Group(); m.position.set(-4.3, 0.15, -27); m.rotation.y = 0.3; sc.add(m); add(new THREE.TorusGeometry(0.28, 0.08, 6, 14), L("#111"), 0, 0.3, 0.7, m).rotation.y = Math.PI / 2; add(new THREE.TorusGeometry(0.28, 0.08, 6, 14), L("#111"), 0, 0.3, -0.7, m).rotation.y = Math.PI / 2; add(roundedBox(0.4, 0.4, 1.3, 0.12), new THREE.MeshPhongMaterial({ color: lin("#c23a2a"), shininess: 80 }), 0, 0.65, 0, m); add(new THREE.BoxGeometry(0.7, 0.05, 0.05), L("#222"), 0, 1.05, 0.55, m); }

  // ---- Contenedores de reciclaje (verde, amarillo, azul, marrón) ----
  [["#2f6a3a", 1.6], ["#e2b21c", 1.3], ["#2a5aa0", 1.3], ["#6a4a2a", 1.0]].forEach(([col, w], i) => {
    const g = new THREE.Group(); g.position.set(-2.95, 0, -22.5 + i * -1.5); sc.add(g); st.col.boxes.push({ x0: -3.5, x1: -2.4, z0: -22.5 - i * 1.5 - w / 2, z1: -22.5 - i * 1.5 + w / 2 });
    const m = new THREE.MeshPhongMaterial({ color: lin(col), shininess: 30 });
    add(roundedBox(1.0, 1.25, w, 0.06), m, 0, 0.72, 0, g);
    const lid = add(new THREE.CylinderGeometry(0.55, 0.55, w, 12, 1, false, 0, Math.PI), m, 0, 1.34, 0, g); lid.rotation.set(0, 0, Math.PI / 2); lid.rotation.order = "ZYX"; lid.scale.set(0.3, 1, 1); lid.rotation.x = Math.PI / 2;
    add(new THREE.BoxGeometry(0.02, 0.4, w * 0.6), L("#e8e8e0"), 0.51, 0.8, 0, g);
    for (const s of [-1, 1]) add(new THREE.CylinderGeometry(0.08, 0.08, 0.06, 8), L("#111"), 0.3, 0.08, s * w * 0.35, g).rotation.x = Math.PI / 2;
    if (i === 0) { const bag = add(new THREE.IcosahedronGeometry(0.3, 1), new THREE.MeshPhongMaterial({ color: lin("#111"), shininess: 120 }), 0.7, 0.28, 0.2, g); bag.scale.y = 0.8; }
  });
  // un cartón de pizza en el suelo (homenaje al salón)
  add(new THREE.BoxGeometry(0.4, 0.04, 0.4), L("#c49a5a"), -3.1, 0.02, -26.4).rotation.y = 0.5;

  // ---- Banco (donde está Dalmau) ----
  st.col.boxes.push({ x0: 5.25, x1: 6.0, z0: -11.0, z1: -9.0 });
  { const b = new THREE.Group(); b.position.set(5.6, 0.15, -10); b.rotation.y = -Math.PI / 2; sc.add(b); st.bench = b;
    const wood = woodTex("#8a5a32"), wm = new THREE.MeshLambertMaterial({ map: wood }), iron = L("#1c2420");
    for (let i = 0; i < 4; i++) add(new THREE.BoxGeometry(1.9, 0.04, 0.1), wm, 0, 0.45, -0.18 + i * 0.12, b);
    for (let i = 0; i < 3; i++) { const s = add(new THREE.BoxGeometry(1.9, 0.1, 0.035), wm, 0, 0.62 + i * 0.14, -0.27 - i * 0.03, b); s.rotation.x = -0.25; }
    for (const s of [-0.85, 0.85]) { add(new THREE.BoxGeometry(0.06, 0.45, 0.5), iron, s, 0.22, 0, b); add(new THREE.BoxGeometry(0.06, 0.5, 0.06), iron, s, 0.7, -0.28, b).rotation.x = -0.25; }
  }
  // ---- Parada del bus (L9) ----
  st.col.boxes.push({ x0: 4.6, x1: 6.0, z0: -21.75, z1: -21.55 }, { x0: 4.6, x1: 6.0, z0: -18.45, z1: -18.25 }); st.col.circles.push({ x: 4.7, z: -22.2, r: 0.12 });
  { const b = new THREE.Group(); b.position.set(5.3, 0.15, -20); b.rotation.y = -Math.PI / 2; sc.add(b); st.busStop = b;
    const metal = L("#5a5f66"), gl = new THREE.MeshPhongMaterial({ color: lin("#a8c0d0"), transparent: true, opacity: 0.18, shininess: 120, specular: lin("#ffffff"), side: THREE.DoubleSide, depthWrite: false });
    add(new THREE.BoxGeometry(3.4, 0.08, 1.4), metal, 0, 2.5, 0, b);
    for (const s of [-1.65, 1.65]) { add(new THREE.BoxGeometry(0.08, 2.5, 0.08), metal, s, 1.25, -0.6, b); add(new THREE.PlaneGeometry(1.2, 2.2), gl, s, 1.3, 0, b).rotation.y = Math.PI / 2; }
    add(new THREE.PlaneGeometry(3.3, 2.2), gl, 0, 1.3, -0.62, b);
    const ad = T.tex((() => { const c = T.mk(256, 400), x = c.getContext("2d"); const gr = x.createLinearGradient(0, 0, 0, 400); gr.addColorStop(0, "#1a0a3a"); gr.addColorStop(1, "#e0603c"); x.fillStyle = gr; x.fillRect(0, 0, 256, 400); x.fillStyle = "#ffd36b"; x.beginPath(); x.arc(128, 160, 70, 0, Math.PI * 2); x.fill(); x.fillStyle = "#fff"; x.font = "bold 40px Arial Black, Arial"; x.textAlign = "center"; x.fillText("FESTA", 128, 300); x.fillText("MAJOR", 128, 345); x.font = "16px Arial"; x.fillText("concerts · fira · correfoc", 128, 380); return c; })());
    add(new THREE.PlaneGeometry(1.1, 1.8), new THREE.MeshBasicMaterial({ map: ad }), 1.65 - 0.06, 1.3, 0, b).rotation.y = -Math.PI / 2;
    add(new THREE.BoxGeometry(2.4, 0.05, 0.35), metal, 0, 0.5, -0.42, b);
    // panel de llegadas
    const pan = T.sign("L9  ▸ 12 min", { w: 512, h: 96, bg: "#060606", fg: "#ffa424", size: 54, font: "Courier New, monospace", glow: "#ff8a00" });
    add(new THREE.PlaneGeometry(1.3, 0.25), new THREE.MeshBasicMaterial({ map: pan }), -0.6, 2.25, 0.05, b);
    // poste con los números de las líneas
    const pole = add(new THREE.CylinderGeometry(0.04, 0.04, 3, 6), metal, -2.2, 1.5, 0.6, b);
    const ls = T.sign("L9  L2", { w: 256, h: 128, bg: "#c8102e", fg: "#fff", size: 60, font: "Arial Black, Arial", sub: "Bus urbà" });
    add(new THREE.BoxGeometry(0.6, 0.3, 0.04), [metal, metal, metal, metal, L("#ffffff", { map: ls }), L("#ffffff", { map: ls })], 0, 1.3, 0, pole);
  }
  // Semáforo en el paso de cebra
  st.col.circles.push({ x: 3.85, z: -31.6, r: 0.12 });
  { const s = new THREE.Group(); s.position.set(3.85, 0.15, -31.6); sc.add(s);
    add(new THREE.CylinderGeometry(0.05, 0.05, 3, 6), L("#2a2a2a"), 0, 1.5, 0, s);
    add(new THREE.BoxGeometry(0.3, 0.75, 0.25), L("#1a1a1a"), 0, 2.8, 0, s);
    const red = add(new THREE.CircleGeometry(0.09, 12), new THREE.MeshBasicMaterial({ color: lin("#ff2a1a") }), -0.16, 3.0, 0, s); red.rotation.y = -Math.PI / 2;
    const grn = add(new THREE.CircleGeometry(0.09, 12), new THREE.MeshBasicMaterial({ color: lin("#0a2a10") }), -0.16, 2.6, 0, s); grn.rotation.y = -Math.PI / 2;
    st.anim.push(t => { const on = Math.floor(t / 6) % 2; red.material.color.set(on ? lin("#3a0a06") : lin("#ff2a1a")); grn.material.color.set(on ? lin("#2aff6a") : lin("#0a2a10")); });
  }
  // Pilonas a lo largo del bordillo
  for (let zz = Z0 - 1; zz > Z1; zz -= 2.2) for (const s of [-1, 1]) { if (s > 0 && zz < -40 && zz > -50) continue; add(new THREE.CylinderGeometry(0.06, 0.07, 0.9, 8), L("#3a4038"), s * 3.82, 0.6, zz); st.col.circles.push({ x: s * 3.82, z: zz, r: 0.08 }); }
  // Placa con el nombre de la calle
  { const pl = T.sign("Carrer Major", { w: 512, h: 160, bg: "#f2eee4", fg: "#1a1a1a", size: 64, border: "#1a1a1a", sub: "Districte Centre" }); add(new THREE.PlaneGeometry(0.9, 0.28), L("#ffffff", { map: pl }), 6.18, 3.3, 6, sc).rotation.y = -Math.PI / 2; }
  // Cables entre fachadas
  for (let i = 0; i < 7; i++) {
    const zz = Z0 - 5 - i * 10 - R() * 4, y = 7 + R() * 4, pts = [];
    for (let k = 0; k <= 12; k++) { const t = k / 12; pts.push(V(-6.2 + 12.4 * t, y - Math.sin(t * Math.PI) * 0.8, zz + (R() - 0.5) * 0.4 * 0 + t * 1.5)); }
    add(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts), 24, 0.012, 4), L("#0a0a0a"), 0, 0, 0);
  }

  st.update = (t, dt) => {
    st.anim.forEach(f => f(t));
    for (const l of st.lamps) { let k = 1; if (l.flick) k = Math.sin(t * 23 + l.phase) > 0.85 ? 0.3 : 1; l.gs.material.opacity = 0.85 * k + Math.sin(t * 2 + l.phase) * 0.05; }
    let j = 0;
    st.lamps.forEach((l, i) => { const p = V(); l.gs.getWorldPosition(p); for (let k = 0; k < 6; k++) { const a = t * (1.5 + k * 0.3) + k * 2 + i; mp[j++] = p.x + Math.sin(a) * 0.4; mp[j++] = p.y - 0.2 + Math.sin(a * 1.7) * 0.25; mp[j++] = p.z + Math.cos(a * 1.3) * 0.4; } });
    mothG.attributes.position.needsUpdate = true;
  };
  return st;
}
function blobShadowTex() { return blobShadowTex.t || (blobShadowTex.t = canvasTex(128, 128, (g) => { const r = g.createRadialGradient(64, 64, 10, 64, 64, 64); r.addColorStop(0, "rgba(0,0,0,1)"); r.addColorStop(1, "rgba(0,0,0,0)"); g.fillStyle = r; g.fillRect(0, 0, 128, 128); })); }

// ---- Escena -------------------------------------------------------------------------------
// "calle": el jugador lleva a Adri desde el portal de Aleix hasta la panadería.
// "epilogo": cinemática al salir de la panadería (móvil, la luna-ojo, el Ente).
function Street(mode = "calle") {
  const epilogue = mode === "epilogo";
  const S = { t: 0, clk: 0 };
  const sc = new THREE.Scene(); S.scene = sc;
  const fogCol = lin("#0b0c18");
  sc.background = fogCol.clone(); sc.fog = new THREE.Fog(fogCol, 14, 70);
  const camera = new THREE.PerspectiveCamera(48, 16 / 9, 0.05, 300); S.camera = camera; sc.add(camera);
  Render.onResize = (w, h) => { camera.aspect = w / h; camera.updateProjectionMatrix(); };
  sc.add(new THREE.HemisphereLight(lin("#2a3460"), lin("#3a2a1a"), 0.55));
  sc.add(new THREE.AmbientLight(lin("#1a1c30"), 0.5));
  const moonL = new THREE.DirectionalLight(lin("#8a9ad0"), 0.35); moonL.position.set(-10, 30, -40); sc.add(moonL);
  const fill = new THREE.PointLight(lin("#ffe0c0"), 1.1, 9, 1.4); camera.add(fill);
  const st = buildStreet(sc); S.st = st;
  const cast = Cast(sc); S.cast = cast;
  const shadow = id => { const m = new THREE.Mesh(new THREE.PlaneGeometry(0.9, 0.9), new THREE.MeshBasicMaterial({ map: blobShadowTex(), transparent: true, opacity: 0.55, depthWrite: false })); m.rotation.x = -Math.PI / 2; m.position.y = 0.012; cast.people[id].root.add(m); };
  const setArm = (a, sx, sz, ex) => { a.sh.rotation.set(sx, 0, sz); a.el.rotation.set(ex, 0, 0); };
  const lerpArm = (a, to, d = 0.5) => { const s0 = a.sh.rotation.clone(), e0 = a.el.rotation.x; return tween(d, k => { a.sh.rotation.set(s0.x + (to[0] - s0.x) * k, 0, s0.z + (to[1] - s0.z) * k); a.el.rotation.x = e0 + (to[2] - e0) * k; }, ease.inOut); };

  // ---- Reparto ----
  const portalZ = st.portalZ || 8, doorZ = st.bakeryDoorZ || (st.bakeryZ + 2);
  const adri = cast.place("adri", epilogue ? V(4.75, 0.15, st.bakeryZ + 2.2) : V(5.75, 0.15, portalZ), epilogue ? -Math.PI / 2 : -Math.PI / 2);
  shadow("adri");
  let dalmau, joan, book, folder;
  if (!epilogue) {
    // Dalmau lee en el banco, con el abrigo bien puesto
    dalmau = cast.place("dalmau", V(5.6, 0.15, -10), -Math.PI / 2, "bench"); shadow("dalmau");
    setArm(dalmau.arms[0], -0.95, -0.12, -0.75); setArm(dalmau.arms[1], -0.95, 0.12, -0.75); dalmau.holding = true;
    const pages = new THREE.MeshLambertMaterial({ color: lin("#efe8d8") }), cover = new THREE.MeshLambertMaterial({ color: lin("#5a1e22") });
    book = new THREE.Group(); { const c = new THREE.Mesh(new THREE.BoxGeometry(0.17, 0.012, 0.23), cover); book.add(c); const p = new THREE.Mesh(new THREE.BoxGeometry(0.16, 0.02, 0.22), pages); p.position.y = 0.012; book.add(p); }
    book.position.set(-0.05, -0.1, 0.06); book.rotation.set(1.2, 0, 0.2); dalmau.arms[1].hand.add(book);
    dalmau.head.rotation.x = 0.35;
    // Joan espera el L9 abrazado a una carpeta de exámenes
    joan = cast.place("joan", V(5.05, 0.15, -20.6), -Math.PI / 2 - 0.35); shadow("joan");
    setArm(joan.arms[0], -0.55, -0.45, -1.75); setArm(joan.arms[1], -0.5, 0.42, -1.8); joan.holding = true;
    folder = new THREE.Mesh(new THREE.BoxGeometry(0.25, 0.32, 0.035), new THREE.MeshLambertMaterial({ map: canvasTex(64, 80, g => { g.fillStyle = "#2a6ab0"; g.fillRect(0, 0, 64, 80); g.fillStyle = "#f4f1e8"; g.fillRect(4, 2, 56, 6); g.fillStyle = "#fff"; g.fillRect(14, 30, 36, 12); }) }));
    folder.position.set(0.02, 0.34, 0.16); folder.rotation.set(-0.12, 0, 0.18); joan.torso.add(folder);
  }
  // Bolsa del pan: colgando de la mano derecha, al costado (nunca delante de la cara)
  const bag = new THREE.Group();
  { const paper = new THREE.MeshLambertMaterial({ map: canvasTex(128, 128, (g) => { g.fillStyle = "#c9a774"; g.fillRect(0, 0, 128, 128); for (let i = 0; i < 400; i++) { g.fillStyle = `rgba(0,0,0,${Math.random() * 0.08})`; g.fillRect(Math.random() * 128, Math.random() * 128, 2, 6); } g.fillStyle = "#7a1e22"; g.font = "bold 18px Georgia"; g.textAlign = "center"; g.fillText("VALERO", 64, 70); }) });
    const b = new THREE.Mesh(roundedBox(0.2, 0.26, 0.11, 0.02), paper); b.position.y = -0.17; bag.add(b);
    const fold = new THREE.Mesh(new THREE.BoxGeometry(0.2, 0.03, 0.11), paper); fold.position.y = -0.03; fold.rotation.x = 0.25; bag.add(fold);
    const crust = new THREE.MeshLambertMaterial({ color: lin("#c07a30") });
    const p = GameState.flags.pan;
    if (p === "payes") { const l = new THREE.Mesh(new THREE.SphereGeometry(0.085, 14, 10), crust); l.scale.y = 0.6; l.position.y = -0.03; bag.add(l); }
    else if (p === "ensaimadas") { const l = new THREE.Mesh(new THREE.TorusGeometry(0.05, 0.03, 8, 16), new THREE.MeshLambertMaterial({ color: lin("#e8c48a") })); l.rotation.x = 1.4; l.position.y = -0.02; bag.add(l); }
    else for (const s of [-1, 1]) { const l = new THREE.Mesh(capsuleGeo(0.028, 0.42, 10), crust); l.position.set(s * 0.035, -0.02, 0.06 * s); l.rotation.set(0.15 * s, 0, s * 0.08); bag.add(l); }
    bag.position.set(0, -0.07, 0.02); bag.rotation.set(0, Math.PI / 2, 0); bag.visible = epilogue; adri.arms[1].hand.add(bag);
  }
  // Móvil en la mano izquierda (a la altura del pecho cuando lo mira)
  const phone = new THREE.Mesh(new THREE.BoxGeometry(0.075, 0.15, 0.01), new THREE.MeshPhongMaterial({ color: lin("#111"), emissive: lin("#5a7ad0"), shininess: 100 }));
  phone.position.set(0.0, -0.1, 0.035); phone.rotation.set(-0.5, 0, 0); phone.visible = false; adri.arms[0].hand.add(phone);
  const phoneGlow = new THREE.PointLight(lin("#7a9aff"), 0, 1.2, 2); phone.add(phoneGlow); phoneGlow.position.z = 0.1;
  if (epilogue) { setArm(adri.arms[1], 0.06, 0.12, -0.12); adri.holding = true; }

  // ---- Un gato callejero que huye cuando te acercas ----
  const cat = { g: new THREE.Group(), state: "sit", t: 0 };
  if (!epilogue) {
    const fur = new THREE.MeshLambertMaterial({ color: lin("#2a2420") }), eyeM = new THREE.MeshBasicMaterial({ color: lin("#d8ff6a") });
    const body = new THREE.Mesh(capsuleGeo(0.09, 0.26, 10), fur); body.rotation.x = Math.PI / 2; body.position.y = 0.2; cat.g.add(body);
    const head = new THREE.Group(); head.position.set(0, 0.3, 0.2); cat.g.add(head); cat.head = head;
    head.add(new THREE.Mesh(new THREE.SphereGeometry(0.075, 12, 10), fur));
    for (const s of [-1, 1]) { const e = new THREE.Mesh(new THREE.ConeGeometry(0.03, 0.06, 4), fur); e.position.set(s * 0.045, 0.07, -0.01); head.add(e); const ey = new THREE.Mesh(new THREE.SphereGeometry(0.012, 6, 4), eyeM); ey.position.set(s * 0.03, 0.01, 0.065); head.add(ey); }
    const tail = new THREE.Mesh(capsuleGeo(0.02, 0.28, 6), fur); tail.position.set(0, 0.3, -0.22); tail.rotation.x = -0.6; cat.g.add(tail); cat.tail = tail;
    cat.legs = []; for (const [x, z] of [[-0.05, 0.12], [0.05, 0.12], [-0.05, -0.12], [0.05, -0.12]]) { const l = new THREE.Mesh(new THREE.CylinderGeometry(0.018, 0.016, 0.16, 5), fur); l.position.set(x, 0.08, z); cat.g.add(l); cat.legs.push(l); }
    const sh = new THREE.Mesh(new THREE.PlaneGeometry(0.5, 0.5), new THREE.MeshBasicMaterial({ map: blobShadowTex(), transparent: true, opacity: 0.5, depthWrite: false })); sh.rotation.x = -Math.PI / 2; sh.position.y = 0.01; cat.g.add(sh);
    cat.g.position.set(4.5, 0.15, -27.5); cat.g.rotation.y = 2.4; sc.add(cat.g);
    cat.update = (dt, p) => {
      cat.t += dt; const g = cat.g;
      if (cat.state === "sit") { cat.tail.rotation.z = Math.sin(cat.t * 2) * 0.4; cat.head.rotation.y = Math.sin(cat.t * 0.7) * 0.5; if (Math.hypot(p.x - g.position.x, p.z - g.position.z) < 3.2) { cat.state = "run"; cat.t = 0; Sound.sfx("blip", 1.9, true); } }
      else if (cat.state === "run") {
        const dir = Math.atan2(-6 - g.position.x, -1.5); g.rotation.y += (dir - g.rotation.y) * Math.min(1, dt * 8);
        g.position.x += Math.sin(g.rotation.y) * 6.5 * dt; g.position.z += Math.cos(g.rotation.y) * 6.5 * dt;
        cat.legs.forEach((l, i) => l.rotation.x = Math.sin(cat.t * 26 + (i < 2 ? 0 : Math.PI)) * 0.9); cat.tail.rotation.x = -1.2;
        if (g.position.x < -6.5) { cat.state = "gone"; g.visible = false; }
      }
    };
  }

  // ---- Movimiento automático (cinemáticas) ----
  S.auto = null; // {x, z, speed}
  const autoTo = (x, z, speed = 1.4) => new Promise(res => { S.auto = { x, z, speed, res }; });

  // ---- Coche que pasa (con faros); frena si te pones delante ----
  const traffic = { car: null, z: -90, v: 0, wait: 6, honked: false, box: { x0: 0, x1: 0, z0: 999, z1: 999 } };
  if (!epilogue) {
    const c = st.makeCar("#d8d2c0"); traffic.car = c; c.position.set(1.7, 0, -90); sc.add(c);
    const glow = canvasTex(64, 64, g => { const r = g.createRadialGradient(32, 32, 2, 32, 32, 32); r.addColorStop(0, "rgba(255,250,230,1)"); r.addColorStop(1, "rgba(255,240,200,0)"); g.fillStyle = r; g.fillRect(0, 0, 64, 64); });
    for (const s of [-1, 1]) { const h = new THREE.Sprite(new THREE.SpriteMaterial({ map: glow, blending: THREE.AdditiveBlending, transparent: true, depthWrite: false })); h.position.set(2.1, 0.75, s * 0.6); h.scale.set(0.9, 0.9, 1); c.add(h); }
    const beam = new THREE.Mesh(new THREE.PlaneGeometry(9, 3.2), new THREE.MeshBasicMaterial({ map: glow, transparent: true, opacity: 0.45, blending: THREE.AdditiveBlending, depthWrite: false }));
    beam.rotation.x = -Math.PI / 2; beam.position.set(6.4, 0.03, 0); c.add(beam);
    const hl = new THREE.PointLight(lin("#fff2d8"), 1.4, 12, 1.5); hl.position.set(4, 1.2, 0); c.add(hl);
    traffic.update = (dt, p) => {
      if (traffic.wait > 0) { traffic.wait -= dt; c.visible = false; traffic.box.z0 = traffic.box.z1 = 999; return; }
      c.visible = true;
      const ahead = p.z - traffic.z, inLane = Math.abs(p.x - 1.7) < 1.35;
      const block = inLane && ahead > 2.2 && ahead < 10;
      const want = block ? 0 : 8.5;
      traffic.v += (want - traffic.v) * Math.min(1, dt * (block ? 3.5 : 1.2));
      if (block && traffic.v < 1 && !traffic.honked) { traffic.honked = true; Sound.sfx("horn"); }
      if (!block) traffic.honked = false;
      const was = traffic.z; traffic.z += traffic.v * dt;
      if (was < p.z - 14 && traffic.z >= p.z - 14 && traffic.v > 4) Sound.sfx("carPass", 3);
      c.position.set(1.7, 0, traffic.z);
      Object.assign(traffic.box, { x0: 0.75, x1: 2.65, z0: traffic.z - 2.15, z1: traffic.z + 2.15 });
      if (traffic.z > 30) { traffic.z = -95; traffic.v = 8.5; traffic.wait = rand(14, 26); }
    };
  }

  // ---- Cámaras ----
  const K = SmoothCam(camera);
  const A = () => adri.root.position;
  const follow = () => { const a = A(), run = (adri.runK || 0); return { pos: V(clamp(a.x - 1.35, -4.4, 4.4), 2.15 + run * 0.1, a.z + 3.9 + run * 0.7), look: V(a.x - 0.2, 1.2, a.z - 3.6), fov: 52 + run * 5, speed: 3.4 }; };
  // Plano/contraplano por encima del hombro del que escucha
  const twoShot = (other, speaker) => {
    const npcTalks = speaker !== "adri", sp = npcTalks ? other.root.name : "adri", ls = npcTalks ? "adri" : other.root.name;
    const hs = cast.headPos(sp), hl = cast.headPos(ls), d = hs.clone().sub(hl).setY(0).normalize();
    let side = V(-d.z, 0, d.x); if (hl.x + side.x < hl.x) {} else side.negate();
    const pos = hl.clone().addScaledVector(d, -0.95).addScaledVector(side, 0.5).add(V(0, 0.14, 0));
    if (pos.x > 5.75) { const mid = hs.clone().add(hl).multiplyScalar(0.5); return { pos: V(mid.x - 2.6, 1.45, mid.z + 0.9), look: mid.add(V(0, -0.1, 0)), fov: 36, speed: 1.6 }; }
    return { pos, look: hs.clone().add(V(0, -0.06, 0)), fov: 34, speed: 1.8 };
  };
  S.shot = null;
  if (epilogue) { const bz = st.bakeryZ; K.cut({ pos: V(2.0, 1.45, bz + 4.2), look: V(4.9, 1.3, bz + 1.6), fov: 42 }); S.shot = K.target; }
  else { S.shot = { pos: V(2.0, 1.55, portalZ + 3.2), look: V(5.4, 1.25, portalZ - 0.4), fov: 44, speed: 1.2 }; K.cut(S.shot); }

  // ---- Exploración (solo "calle") ----
  const scene = epilogue ? DATA.dialogue.escena5_epilogo : DATA.dialogue.escena3_calle;
  const entry = k => (scene.entries && scene.entries[k]) || k;
  const F = GameState.flags; S.seen = {};
  let explorer = null;
  const talk = (key, other) => { S.meet = other || null; Dialogue.enter(entry(key)); };
  if (!epilogue) {
    const examine = (key, label, pos, r = 1.8) => ({ label, pos, r, cond: () => !S.seen[key], use: () => { S.seen[key] = true; talk(key); } });
    const items = [
      { label: "Hablar con Dalmau", pos: V(5.6, 0, -10), r: 2.0, use: () => talk(F.dalmau ? "dalmau_again" : "dalmau", dalmau) },
      { label: "Hablar con Joan Botella", pos: V(5.05, 0, -20.6), r: 1.9, use: () => talk(F.joan ? "joan_again" : "joan", joan) },
      { label: "Entrar en la panadería Valero", pos: V(5.75, 0, doorZ), r: 1.7, use: () => { S.leaving = true; talk("puerta"); } },
      examine("x_portal", "Mirar el portal de Aleix", V(5.95, 0, portalZ), 1.4),
      examine("x_farmacia", "Mirar la cruz de la farmacia", V(-5.6, 0, st.pharmacyZ || -30), 2.4),
      examine("x_bar", "Mirar dentro del Bar Lluís", V(5.8, 0, st.shopZ["BAR LLUÍS"] || 0), 2.2),
      examine("x_pixel", "Mirar el escaparate", V(5.8, 0, st.shopZ["PÍXEL"] || 0), 2.2),
      examine("x_parada", "Mirar el panel del L9", V(4.7, 0, -22.2), 1.3),
      examine("x_contenedor", "Leer el contenedor", V(-2.4, 0, -24), 1.5),
      examine("x_coche", "Mirar el coche aparcado", V(-1.45, 0, -9), 1.5),
      examine("x_luna", "Mirar la luna", V(0.2, 0, -31.5), 2.2),
      examine("x_pizarra", "Leer la pizarra", V(5.1, 0, doorZ - 2.2), 1.3),
    ];
    explorer = Explorer({
      rig: adri, items, walk: 1.75, run: 3.9,
      circles: st.col.circles.concat([{ x: 5.6, z: -10, r: 0.45 }, { x: 5.05, z: -20.6, r: 0.35 }]),
      boxes: st.col.boxes.concat([traffic.box]),
      bounds: { x0: -5.75, x1: 5.85, z0: -60, z1: portalZ + 1.5 },
      marker: () => ({ pos: V(5.9, 3.0, doorZ), label: "Panadería" }),
    });
    S.explorer = explorer;
  }
  S.exploring = () => !!(explorer && explorer.on);
  const resume = () => { S.meet = null; S.shot = null; if (dalmau) { lerpArm(dalmau.arms[0], [-0.95, -0.12, -0.75]); lerpArm(dalmau.arms[1], [-0.95, 0.12, -0.75]); } if (!S.leaving && explorer) explorer.start(); };

  // ---- Diálogo ----
  Dialogue.load(scene);
  Dialogue.onTime = clk => MissionUI.clock(clk);
  Dialogue.onChar = sp => { if (sp === "ente") { if (Math.random() < 0.5) Sound.sfx("enteVoice"); return; } const L = LOOKS[sp]; Sound.sfx("blip", L ? L.blip : 0.7, !L); };
  Dialogue.onFinish = sceneName => { if (sceneName) { flashTo("#000", 1, 1.2); wait(1.3).then(() => goTo(sceneName)); } else if (!epilogue) resume(); };
  S.eye = 0;
  Dialogue.onSpeaker = (sp, node) => {
    cast.talker = sp;
    if (cast.people[sp]) { cast.people[sp].expr = node.expression || "neutral"; if (sp !== "adri" && sp !== "dalmau" && sp !== "joan") cast.gesture(sp); }
    UI.root.className = sp === "ente" ? "trip" : "street";
    switch (node.cue) {
      case "intro": Sound.sfx("door"); autoTo(4.85, portalZ - 0.7, 1.1); break;
      case "mission": MissionUI.banner().then(() => MissionUI.clock(GameState.clock())); break;
      case "talk_dalmau": autoTo(4.95, -8.75, 1.4); lerpArm(dalmau.arms[0], [-0.55, 0.05, -1.0], 0.8); lerpArm(dalmau.arms[1], [-0.55, -0.05, -1.0], 0.8); break;
      case "talk_joan": autoTo(4.3, -19.2, 1.4); break;
      case "nine": Sound.sfx("glitch"); MissionUI.objective("Llega a la panadería Valero (¿seguirá abierta?)"); break;
      case "bakery": autoTo(5.0, doorZ + 0.6, 1.2).then(() => { adri.root.rotation.y = Math.PI / 2; }); S.shot = { pos: V(1.0, 1.4, doorZ + 5.5), look: V(5.8, 2.0, doorZ - 0.5), fov: 44, speed: 1.0 }; break;
      case "late": st.silhouette.visible = true; st.shutter.position.y = 2.1; tween(4, k => st.shutter.position.y = 2.1 + 2.3 * k, ease.inOut); Sound.sfx("glitch"); break;
      case "enter_door": Sound.sfx("bell"); autoTo(5.75, doorZ, 1.0); S.shot = { pos: V(3.2, 1.5, doorZ + 2.6), look: V(6.2, 1.4, doorZ), fov: 40, speed: 1.4 }; break;
      case "phone":
        if (!phone.visible) {
          phone.visible = true; const l = adri.arms[0];
          tween(0.7, k => { phoneGlow.intensity = 0.8 * k; l.sh.rotation.set(-0.5 * k, 0, -l.s * 0.55 * k); l.el.rotation.set(-1.55 * k, 0, 0); adri.head.rotation.x = 0.6 * k; }, ease.out);
          S.shot = { pos: A().clone().add(V(-1.55, 1.4, 0.95)), look: A().clone().add(V(0, 1.3, 0.05)), fov: 34, speed: 1.0 };
          S.lookDown = true;
        }
        MissionUI.phone(node.phone || [], GameState.clock() || "21:04"); break;
      case "phone_off": MissionUI.phoneOff(); S.lookDown = false;
        { const l = adri.arms[0]; tween(0.5, k => { l.sh.rotation.set(-0.5 * (1 - k), 0, -l.s * 0.55 * (1 - k)); l.el.rotation.set(-1.55 * (1 - k), 0, 0); phoneGlow.intensity = 0.8 * (1 - k); }, ease.inOut).then(() => phone.visible = false); }
        S.shot = { pos: V(A().x - 1.4, 0.55, A().z + 2.4), look: V(-8, 75, -115), fov: 58, speed: 0.6 }; tween(1.2, k => adri.head.rotation.x = 0.5 - 0.9 * k, ease.inOut); break;
      case "eye": eyeOpen(); break;
      case "eye_close": eyeClose(); break;
    }
    if (S.meet && sp !== "narrador") S.shot = twoShot(S.meet, sp);
    else if (S.meet && sp === "narrador") S.shot = { pos: V(2.4, 1.7, S.meet.root.position.z + 4.2), look: S.meet.root.position.clone().add(V(0, 1.0, 0)), fov: 40, speed: 1.4 };
  };

  // La luna se convierte en el ojo del Ente
  function eyeOpen() {
    Sound.play("eerie"); Sound.sfx("glitch");
    const C = Render.comp.uniforms;
    flashSet("#ffffff", 0.7); flashTo("#ffffff", 0, 0.8);
    st.moon.material.map = st.eyeTex; st.moon.material.needsUpdate = true;
    tween(2.5, k => { st.moon.scale.set(30 + 26 * k, (30 + 26 * k) * (0.15 + 0.85 * ease.out(k)), 1); C.uAberr.value = 0.0012 + 0.006 * k; C.uWarp.value = 0.6 * k; C.uTint.value.set(1 + 0.15 * k, 1 - 0.12 * k, 1 + 0.25 * k); sc.fog.color.copy(fogCol).lerp(lin("#2a0f3a"), k); sc.background.copy(sc.fog.color); }, ease.inOut);
    S.eye = 1;
  }
  function eyeClose() {
    const C = Render.comp.uniforms;
    wait(1.4).then(() => tween(1.5, k => { st.moon.scale.y = 56 * (1 - k) + 1; C.uWarp.value = 0.6 * (1 - k); C.uAberr.value = 0.0072 - 0.006 * k; C.uTint.value.set(1.15 - 0.15 * k, 0.88 + 0.12 * k, 1.25 - 0.25 * k); sc.fog.color.lerpColors(lin("#2a0f3a"), fogCol, k); sc.background.copy(sc.fog.color); }, ease.inOut))
      .then(() => { st.moon.material.map = st.moonTex; st.moon.material.needsUpdate = true; tween(1.2, k => st.moon.scale.set(30, 30 * k, 1), ease.out); S.eye = 0; });
  }

  // ---- Ambiente y entrada ----
  UI.root.className = "street"; UI.skip.classList.remove("on");
  const C = Render.comp.uniforms;
  C.uBloom.value = 0.75; C.uAberr.value = 0.0012; C.uVignette.value = 0.5; C.uGrain.value = 0.045; C.uWarp.value = 0; C.uTint.value.set(1, 1, 1);
  if (!epilogue) { C.uWarp.value = 0.35; tween(14, k => { C.uWarp.value = 0.35 * (1 - k); }, ease.inOut); }
  flashSet("#000", 1); requestAnimationFrame(() => flashTo("#000", 0, 1.4));
  Sound.play("street");
  if (!GameState.flags.min) GameState.flags.min = 1241;
  setHud("VIE", epilogue ? GameState.clock() : "20:41", epilogue ? "Carrer Major" : "Carrer Major");
  if (epilogue) MissionUI.objective("Compra pan en la panadería Valero", true); else MissionUI.objective("");
  if (epilogue) { adri.root.position.set(5.75, 0.15, doorZ); Sound.sfx("bell"); wait(0.3).then(() => autoTo(4.75, st.bakeryZ + 2.2, 1.0)).then(() => { adri.root.rotation.y = -Math.PI / 2; }); }
  wait(1.4).then(() => Dialogue.start());

  S.press = () => false;
  let idleT = 0, pageT = 4;
  S.update = dt => {
    S.t += dt; const t = S.t;
    st.update(t, dt);
    const p = adri.root.position;
    let speed = 0;
    if (S.auto) {
      // andar solo hacia un punto (cinemáticas)
      const a = S.auto, dx = a.x - p.x, dz = a.z - p.z, d = Math.hypot(dx, dz);
      if (d < 0.05) { const r = a.res; S.auto = null; r && r(); }
      else { const v = Math.min(a.speed, d * 2.5); const yaw = Math.atan2(dx, dz); let dy = yaw - adri.root.rotation.y; dy = Math.atan2(Math.sin(dy), Math.cos(dy)); adri.root.rotation.y += dy * Math.min(1, dt * 7); p.x += dx / d * v * dt; p.z += dz / d * v * dt; speed = v; idleT += v * dt; if (idleT > 0.68) { idleT = 0; Sound.sfx("step", 0.55); } }
    } else if (explorer) speed = explorer.update(dt, camera);
    if (!S.auto && !(explorer && explorer.on) && S.meet && speed < 0.05) { const o = S.meet.root.position; const yaw = Math.atan2(o.x - p.x, o.z - p.z); let dy = yaw - adri.root.rotation.y; dy = Math.atan2(Math.sin(dy), Math.cos(dy)); adri.root.rotation.y += dy * Math.min(1, dt * 4); }
    cast.stride("adri", dt, speed);
    // Reloj en tiempo real mientras juegas: 1 minuto cada 4 segundos
    if (explorer && explorer.on) {
      S.clk += dt;
      if (S.clk > 4) { S.clk = 0; F.min = (F.min || 1241) + 1; MissionUI.clock(GameState.clock()); }
      if (F.min >= 1260 && !S.nine) { S.nine = true; explorer.stop(); talk("nueve"); }
    }
    if (traffic.update) traffic.update(dt, p);
    if (cat.update) cat.update(dt, p);
    // Idle de los secundarios
    if (dalmau && !S.meet) { pageT -= dt; if (pageT < 0) { pageT = rand(5, 9); const a = dalmau.arms[0]; lerpArm(a, [-1.15, 0.06, -1.05], 0.35).then(() => { if (Math.hypot(p.x - 5.6, p.z + 10) < 8) Sound.sfx("page"); return lerpArm(a, [-0.95, -0.12, -0.75], 0.45); }); } }
    // miradas
    cast.update(dt, id => {
      if (id === "adri") return S.eye && speed < 0.1 ? V(-8, 75, -115) : S.meet && speed < 0.1 ? cast.headPos(S.meet.root.name) : null;
      if (S.meet && S.meet.root.name === id) return cast.headPos("adri");
      if (id === "dalmau") { const near = Math.hypot(p.x - 5.6, p.z + 10) < 3.2; return near ? cast.headPos("adri") : dalmau.arms[1].hand.getWorldPosition(V()).add(V(0, -0.1, 0)); }
      if (id === "joan") { const near = Math.hypot(p.x - 5.05, p.z + 20.6) < 3.0; return near ? cast.headPos("adri") : (Math.sin(t * 0.35) > 0.2 ? V(0, 1.4, -60) : V(4.6, 2.4, -20.6)); }
      return null;
    });
    if (S.lookDown) adri.head.rotation.x += (0.6 - adri.head.rotation.x) * Math.min(1, dt * 4);
    if (joan) { joan.hips.position.y = joan.pose.hipsY * joan.L.height + Math.max(0, Math.sin(t * 4.2)) * 0.004 * (Math.sin(t * 0.5) > 0.5 ? 1 : 0); joan.root.rotation.y = -Math.PI / 2 - 0.35 + Math.sin(t * 0.3) * 0.12; }
    // Árboles que tapan a Adri: se vuelven translúcidos
    { const cx = camera.position.x, cz = camera.position.z, ax = p.x - cx, az = p.z - cz, L2 = ax * ax + az * az || 1;
      for (const tr of st.trees) { const u = clamp(((tr.x - cx) * ax + (tr.z - cz) * az) / L2, 0, 1), d = Math.hypot(cx + ax * u - tr.x, cz + az * u - tr.z);
        const want = d < 0.9 && u > 0.05 && u < 0.97 ? 0.22 : 1; tr.o += (want - tr.o) * Math.min(1, dt * 6); tr.mats[0].opacity = tr.o; tr.mats[1].opacity = tr.o; tr.mats[0].depthWrite = tr.mats[1].depthWrite = tr.o > 0.95; } }
    // cámara
    K.target = S.debug || S.shot || follow();
    K.update(dt, cam => { cam.position.y += Math.sin(t * 0.5) * 0.02; cam.position.x += (Pointer.x - 0.5) * 0.25; });
  };
  S.layers = () => [[sc, camera]];
  Render.resize();
  return S;
}
