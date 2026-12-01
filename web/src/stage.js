// ============================================================================
// Utilidades comunes de las escenas con personajes (calle, panadería...):
// reparto (colocar, caras, miradas, gestos, andar), cámara suave e interfaz
// de misión (cartel, objetivo, móvil y objeto conseguido).
// ============================================================================

function Cast(sc) {
  const C = { people: {}, blink: {}, talker: "", t: 0 };
  C.place = (id, pos, ry, poseName = "stand") => {
    const rig = makePerson(id); rig.root.position.copy(pos); rig.root.rotation.y = ry; sc.add(rig.root);
    rig.pose = pose(rig, poseName); applyPose(rig, rig.pose); rig.expr = "neutral"; rig.walk = 0; rig.phase = 0;
    C.people[id] = rig; C.blink[id] = rand(1, 4); return rig;
  };
  C.headPos = id => { const p = new THREE.Vector3(); C.people[id].head.getWorldPosition(p); return p; };
  C.face = (id, dt) => {
    const rig = C.people[id];
    C.blink[id] -= dt; let blink = false;
    if (C.blink[id] < 0) { blink = true; if (C.blink[id] < -0.12) C.blink[id] = rand(2, 5); }
    const talking = C.talker === id && Dialogue.typing;
    const mouth = talking && Math.sin(C.t * 22 + id.length) > 0;
    const tex = FaceTex.get(id, rig.expr, mouth, blink);
    if (rig.face.map !== tex) { rig.face.map = tex; rig.face.needsUpdate = true; }
  };
  C.lookAt = (id, target, k) => {
    const rig = C.people[id], head = rig.head;
    head.parent.updateWorldMatrix(true, false);
    const local = head.parent.worldToLocal(target.clone()), hl = head.position;
    const dx = local.x - hl.x, dy = local.y - hl.y, dz = local.z - hl.z;
    const yaw = clamp(Math.atan2(dx, dz), -1.1, 1.1), pitch = clamp(-Math.atan2(dy, Math.hypot(dx, dz)), -0.6, 0.6);
    head.rotation.y += (yaw - head.rotation.y) * k; head.rotation.x += (pitch - head.rotation.x) * k;
  };
  // Ciclo de andar: piernas, rodillas, brazos opuestos y un pequeño rebote de cadera
  C.stride = (id, dt, speed) => {
    const rig = C.people[id];
    rig.walk += ((speed > 0.05 ? 1 : 0) - rig.walk) * Math.min(1, dt * 6);
    // al correr: zancada más larga, más rodilla, brazos doblados y el cuerpo inclinado
    const runK = clamp((speed - 1.9) / 1.6, 0, 1); rig.runK = (rig.runK || 0) + (runK - (rig.runK || 0)) * Math.min(1, dt * 5);
    const rk = rig.runK;
    rig.phase += dt * (speed * (5.2 - rk * 1.6));
    const w = rig.walk, ph = rig.phase;
    rig.legs.forEach((l, i) => {
      const s = Math.sin(ph + i * Math.PI);
      l.thigh.rotation.x = rig.pose.thigh * (1 - w) + (s * (0.5 + rk * 0.35) - rk * 0.15) * w;
      l.knee.rotation.x = rig.pose.knee * (1 - w) + Math.max(0, -Math.cos(ph + i * Math.PI)) * (0.85 + rk * 0.7) * w + rk * 0.15 * w;
    });
    if (!rig.holding) rig.arms.forEach((a, i) => { if (rig.busy) return; a.sh.rotation.x = -Math.sin(ph + i * Math.PI) * (0.4 + rk * 0.35) * w + (1 - w) * a.sh.rotation.x * 0.98; a.sh.rotation.z = a.s * (0.08 + rk * 0.06) * w + (1 - w) * a.sh.rotation.z; a.el.rotation.x = (-0.25 - rk * 0.9 - Math.max(0, Math.sin(ph + i * Math.PI)) * 0.3) * w + (1 - w) * a.el.rotation.x; });
    rig.hips.position.y = rig.pose.hipsY * (rig.L ? rig.L.height : 1) - Math.abs(Math.cos(ph)) * (0.025 + rk * 0.03) * w;
    rig.torso.rotation.y = Math.sin(ph) * (0.06 + rk * 0.04) * w;
    rig.torso.rotation.x = (rig.pose.torso || 0) * (1 - w) + (rk * 0.2 + 0.03) * w;
    rig.hips.rotation.y = -Math.sin(ph) * 0.07 * w;
  };
  C.gesture = id => {
    const rig = C.people[id]; if (!rig || rig.busy || rig.holding) return;
    const arm = rig.arms[Math.random() < 0.5 ? 0 : 1];
    rig.busy = true;
    const s0 = arm.sh.rotation.clone(), e0 = arm.el.rotation.clone();
    const s1 = new THREE.Euler(-0.6, 0, arm.s * 0.25), e1 = new THREE.Euler(-1.4, 0, 0);
    tween(0.35, k => { arm.sh.rotation.set(s0.x + (s1.x - s0.x) * k, 0, s0.z + (s1.z - s0.z) * k); arm.el.rotation.set(e0.x + (e1.x - e0.x) * k, 0, e0.z + (e1.z - e0.z) * k); }, ease.out)
      .then(() => wait(0.9))
      .then(() => tween(0.5, k => { arm.sh.rotation.set(s1.x + (s0.x - s1.x) * k, 0, s1.z + (s0.z - s1.z) * k); arm.el.rotation.set(e1.x + (e0.x - e1.x) * k, 0, e1.z + (e0.z - e1.z) * k); }, ease.inOut))
      .then(() => rig.busy = false);
  };
  C.update = (dt, lookTargets) => {
    C.t += dt;
    for (const id in C.people) {
      const r = C.people[id];
      if (!r.walk || r.walk < 0.01) r.torso.rotation.z = Math.sin(C.t * 0.9 + id.length) * 0.015;
      r.neck.scale.y = 1 + Math.sin(C.t * 2 + id.length) * 0.01;
      C.face(id, dt);
      const tgt = lookTargets && lookTargets(id);
      if (tgt) C.lookAt(id, tgt, Math.min(1, dt * 3.5));
    }
  };
  return C;
}

// Cámara con suavizado (posición, punto de mira y FOV)
function SmoothCam(camera) {
  const K = { pos: V(0, 1.6, 4), look: V(0, 1, 0), fov: 45, target: null, speed: 2 };
  K.cut = t => { K.pos.copy(t.pos); K.look.copy(t.look); K.fov = t.fov; K.target = t; };
  K.update = (dt, extra) => {
    const t = K.target; if (!t) return;
    const k = Math.min(1, dt * (t.speed || K.speed));
    K.pos.lerp(t.pos, k); K.look.lerp(t.look, k); K.fov += (t.fov - K.fov) * k;
    camera.position.copy(K.pos); if (extra) extra(camera);
    camera.lookAt(K.look);
    const fov = fitFov(K.fov, camera.aspect, 95);
    if (Math.abs(camera.fov - fov) > 0.01) { camera.fov = fov; camera.updateProjectionMatrix(); }
  };
  return K;
}

// ---- Interfaz de misión ----------------------------------------------------------
const MissionUI = {
  banner() {
    const m = document.getElementById("mission");
    m.classList.remove("out"); m.classList.add("on");
    Sound.sfx("mission");
    return wait(2.8).then(() => { m.classList.add("out"); return wait(0.6); }).then(() => { m.classList.remove("on", "out"); this.objective("Compra pan en la panadería Valero antes de las 21:00"); });
  },
  objective(text, done = false) {
    const o = document.getElementById("objective");
    if (!text) { o.classList.remove("on"); return; }
    o.querySelector("span").textContent = text; o.classList.toggle("done", done); o.classList.add("on");
  },
  clock(str) {
    const t = UI.hud.querySelector(".time"); t.textContent = str;
    const m = GameState.flags.min || 0; t.classList.toggle("warn", m >= 1254 && m < 1260 && !GameState.flags.tarde);
  },
  phone(msgs, clockStr) {
    const p = document.getElementById("phone"), box = p.querySelector(".msgs");
    p.querySelector(".clk").textContent = clockStr || "21:04";
    p.classList.add("on");
    msgs.forEach((m, i) => wait(0.35 + i * 0.75).then(() => {
      if (!p.classList.contains("on")) return;
      const info = DATA.characters[m.who] || {};
      const d = document.createElement("div"); d.className = "m" + (m.who === "adri" ? " me" : "");
      if (m.who !== "adri") { const b = document.createElement("b"); b.textContent = info.name || m.who; b.style.color = info.color; d.appendChild(b); }
      d.appendChild(document.createTextNode(m.text)); box.appendChild(d);
      while (box.children.length > 6) box.firstChild.remove();
      Sound.sfx("msg", m.who === "adri");
    }));
  },
  phoneOff() { const p = document.getElementById("phone"); p.classList.remove("on"); wait(0.4).then(() => p.querySelector(".msgs").innerHTML = ""); },
  drawBun(g, w, h, glow = 0) {
    g.clearRect(0, 0, w, h);
    const cx = w / 2, cy = h * 0.55, rx = w * 0.36, ry = h * 0.3;
    // bolsa de papel detrás
    g.fillStyle = "#c9a774"; g.beginPath(); g.moveTo(cx - rx * 1.15, cy + ry * 0.9); g.lineTo(cx - rx * 1.05, cy - ry * 1.3); g.lineTo(cx + rx * 1.05, cy - ry * 1.3); g.lineTo(cx + rx * 1.15, cy + ry * 0.9); g.fill();
    g.fillStyle = "rgba(0,0,0,0.15)"; for (let i = 0; i < 5; i++) g.fillRect(cx - rx * 1.05 + i * rx * 0.5, cy - ry * 1.3, 2, ry * 2.2);
    const gr = g.createRadialGradient(cx - rx * 0.3, cy - ry * 0.5, 4, cx, cy, rx * 1.1);
    gr.addColorStop(0, "#f1c27a"); gr.addColorStop(0.55, "#c9822f"); gr.addColorStop(1, "#7a4516");
    g.fillStyle = gr; g.beginPath(); g.ellipse(cx, cy, rx, ry, 0, 0, Math.PI * 2); g.fill();
    // harina
    for (let i = 0; i < 90; i++) { g.fillStyle = `rgba(255,250,240,${Math.random() * 0.35})`; g.fillRect(cx + (Math.random() - 0.5) * rx * 1.4, cy + (Math.random() - 0.7) * ry, 2, 2); }
    // el corte con forma de ojo
    g.strokeStyle = glow ? `rgba(255,220,140,${0.6 + glow * 0.4})` : "#5a2e0c"; g.lineWidth = 6; g.lineCap = "round";
    g.beginPath(); g.moveTo(cx - rx * 0.62, cy - ry * 0.1); g.quadraticCurveTo(cx, cy - ry * 0.85, cx + rx * 0.62, cy - ry * 0.1); g.quadraticCurveTo(cx, cy + ry * 0.55, cx - rx * 0.62, cy - ry * 0.1); g.stroke();
    g.fillStyle = glow ? "#fff3c8" : "#5a2e0c"; g.beginPath(); g.arc(cx, cy - ry * 0.18, ry * 0.2, 0, Math.PI * 2); g.fill();
    if (glow) { g.fillStyle = `rgba(255,220,140,${glow * 0.35})`; g.beginPath(); g.arc(cx, cy - ry * 0.18, ry * 0.6, 0, Math.PI * 2); g.fill(); }
  },
  item() {
    const el = document.getElementById("item"), c = el.querySelector("canvas");
    this.drawBun(c.getContext("2d"), c.width, c.height, 1);
    el.classList.add("on"); Sound.sfx("item");
    return wait(2.6).then(() => el.classList.remove("on"));
  },
};

// ============================================================================
// Control del jugador: teclado (WASD/flechas, Shift para correr, E/Espacio
// para interactuar) y, en móvil, joystick virtual + botones de acción y correr.
// ============================================================================
const Input = (() => {
  const I = { keys: {}, jx: 0, jy: 0, runToggle: false, act: false };
  const map = { KeyW: "f", ArrowUp: "f", KeyS: "b", ArrowDown: "b", KeyA: "l", ArrowLeft: "l", KeyD: "r", ArrowRight: "r", ShiftLeft: "run", ShiftRight: "run" };
  window.addEventListener("keydown", e => { const k = map[e.code]; if (k) I.keys[k] = true; if (e.code === "KeyE" && !e.repeat) I.act = true; });
  window.addEventListener("keyup", e => { const k = map[e.code]; if (k) I.keys[k] = false; });
  window.addEventListener("blur", () => { I.keys = {}; });
  window.addEventListener("touchstart", () => document.documentElement.classList.add("touch"), { once: true, passive: true });
  if (window.matchMedia && matchMedia("(pointer: coarse)").matches) document.documentElement.classList.add("touch");
  const joy = document.getElementById("joy"), knob = joy.querySelector("i");
  let pid = null, cx = 0, cy = 0;
  const mv = e => {
    if (e.pointerId !== pid) return;
    let dx = e.clientX - cx, dy = e.clientY - cy; const R = joy.clientWidth * 0.4, d = Math.hypot(dx, dy);
    if (d > R) { dx *= R / d; dy *= R / d; }
    I.jx = dx / R; I.jy = dy / R; knob.style.transform = `translate(${dx}px, ${dy}px)`;
  };
  joy.addEventListener("pointerdown", e => { e.stopPropagation(); e.preventDefault(); pid = e.pointerId; try { joy.setPointerCapture(pid); } catch (_) {} const r = joy.getBoundingClientRect(); cx = r.left + r.width / 2; cy = r.top + r.height / 2; mv(e); });
  joy.addEventListener("pointermove", mv);
  const up = e => { if (e.pointerId !== pid) return; pid = null; I.jx = I.jy = 0; knob.style.transform = ""; };
  joy.addEventListener("pointerup", up); joy.addEventListener("pointercancel", up);
  const act = document.getElementById("act"), run = document.getElementById("run");
  act.addEventListener("pointerdown", e => { e.stopPropagation(); e.preventDefault(); I.act = true; });
  run.addEventListener("pointerdown", e => { e.stopPropagation(); e.preventDefault(); I.runToggle = !I.runToggle; run.classList.toggle("sel", I.runToggle); });
  I.axis = () => {
    let x = (I.keys.r ? 1 : 0) - (I.keys.l ? 1 : 0) + I.jx, y = (I.keys.f ? 1 : 0) - (I.keys.b ? 1 : 0) - I.jy;
    const m = Math.hypot(x, y); if (m > 1) { x /= m; y /= m; }
    return { x, y, m: Math.min(1, m), run: !!(I.keys.run || I.runToggle) };
  };
  I.take = () => { const a = I.act; I.act = false; return a; };
  I.reset = () => { I.keys = {}; I.act = false; I.jx = I.jy = 0; knob.style.transform = ""; };
  return I;
})();

// Exploración: mueve a un personaje con colisiones, detecta objetos con los que
// se puede interactuar, muestra el aviso y el marcador del objetivo en pantalla.
function Explorer(o) {
  const E = { on: false, speed: 0, dir: null, near: null, stepT: 0, moved: 0, items: o.items || [], circles: o.circles || [], boxes: o.boxes || [] };
  const prompt = document.getElementById("prompt"), marker = document.getElementById("marker"), actBtn = document.getElementById("act");
  const PR = 0.26; // radio del jugador
  E.start = () => {
    E.on = true; Input.reset(); UI.root.classList.add("explore");
    if (!Explorer.helped) { Explorer.helped = true; const h = document.getElementById("help"); h.classList.add("on"); setTimeout(() => h.classList.remove("on"), 8000); }
  };
  E.stop = () => { E.on = false; UI.root.classList.remove("explore"); prompt.classList.remove("on"); actBtn.classList.remove("ready"); E.near = null; };
  E.collide = p => {
    for (const c of E.circles) {
      const dx = p.x - c.x, dz = p.z - c.z, d = Math.hypot(dx, dz), m = c.r + PR;
      if (d < m && d > 1e-4) { p.x = c.x + dx / d * m; p.z = c.z + dz / d * m; }
    }
    for (const b of E.boxes) {
      const x0 = b.x0 - PR, x1 = b.x1 + PR, z0 = b.z0 - PR, z1 = b.z1 + PR;
      if (p.x > x0 && p.x < x1 && p.z > z0 && p.z < z1) {
        const pen = [p.x - x0, x1 - p.x, p.z - z0, z1 - p.z], i = pen.indexOf(Math.min(...pen));
        if (i === 0) p.x = x0; else if (i === 1) p.x = x1; else if (i === 2) p.z = z0; else p.z = z1;
      }
    }
    const B = o.bounds; p.x = clamp(p.x, B.x0, B.x1); p.z = clamp(p.z, B.z0, B.z1);
  };
  E.update = (dt, camera) => {
    const rig = o.rig, p = rig.root.position;
    let ax = 0, ay = 0, run = false;
    if (E.on) { const a = Input.axis(); ax = a.x; ay = a.y; run = a.run; }
    const yaw = o.camYaw ? o.camYaw() : 0;
    const dx = -Math.sin(yaw) * ay + Math.cos(yaw) * ax, dz = -Math.cos(yaw) * ay - Math.sin(yaw) * ax, m = Math.min(1, Math.hypot(dx, dz));
    const target = m > 0.1 ? (run ? o.run || 3.6 : o.walk || 1.6) * Math.max(0.45, m) : 0;
    E.speed += (target - E.speed) * Math.min(1, dt * (target > E.speed ? 5 : 9));
    if (m > 0.1) E.dir = Math.atan2(dx, dz);
    const x0 = p.x, z0 = p.z;
    if (E.dir !== null && E.speed > 0.02) {
      let d = E.dir - rig.root.rotation.y; d = Math.atan2(Math.sin(d), Math.cos(d));
      rig.root.rotation.y += d * Math.min(1, dt * 11);
      p.x += Math.sin(E.dir) * E.speed * dt; p.z += Math.cos(E.dir) * E.speed * dt;
      E.collide(p);
    }
    const real = Math.hypot(p.x - x0, p.z - z0) / Math.max(dt, 1e-4);
    E.real = real; E.moved += real * dt;
    E.stepT += real * dt; if (E.stepT > (real > 2.5 ? 0.95 : 0.7)) { E.stepT = 0; Sound.sfx("step", real > 2.5 ? 0.8 : 0.55); }
    // Objetos cercanos
    let best = null, bd = 1e9;
    if (E.on) for (const it of E.items) {
      if (it.cond && !it.cond()) continue;
      const d = Math.hypot(it.pos.x - p.x, it.pos.z - p.z); if (d > (it.r || 1.6)) continue;
      const face = Math.cos(Math.atan2(it.pos.x - p.x, it.pos.z - p.z) - rig.root.rotation.y);
      const score = d - face * 0.6; if (score < bd) { bd = score; best = it; }
    }
    if (best !== E.near) {
      E.near = best;
      if (best) { prompt.querySelector("span").textContent = best.label; prompt.classList.remove("on"); void prompt.offsetWidth; prompt.classList.add("on"); actBtn.classList.add("ready"); Sound.sfx("click"); }
      else { prompt.classList.remove("on"); actBtn.classList.remove("ready"); }
    }
    const act = Input.take();
    if (E.on && act && E.near) { const it = E.near; E.stop(); E.speed = 0; it.use(it); }
    // Marcador del objetivo
    let mk = E.on && o.marker && o.marker();
    if (mk && Math.hypot(mk.pos.x - p.x, mk.pos.z - p.z) < 3.2) mk = null;
    if (mk && camera) {
      const v = mk.pos.clone().project(camera), w = window.innerWidth, h = window.innerHeight;
      const behind = v.z > 1;
      let sx = (v.x * 0.5 + 0.5) * w, sy = (-v.y * 0.5 + 0.5) * h;
      if (behind) { sx = w - sx; sy = h - 40; }
      sx = clamp(sx, 80, w - 80); sy = clamp(sy, 90, h - 60);
      marker.style.transform = `translate(${sx}px, ${sy}px) translate(-50%, -100%)`;
      const dist = Math.round(Math.hypot(mk.pos.x - p.x, mk.pos.z - p.z));
      marker.querySelector("span").textContent = dist > 2 ? `${mk.label} · ${dist} m` : mk.label;
      marker.classList.add("on");
    } else marker.classList.remove("on");
    return real;
  };
  E.dispose = () => { E.stop(); marker.classList.remove("on"); };
  return E;
}
