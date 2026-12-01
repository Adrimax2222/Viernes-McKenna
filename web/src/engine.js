// ============================================================================
// Núcleo: estado, ajustes, render con postprocesado, tweens, diálogo e interfaz
// ============================================================================
"use strict";

// ---- Ajustes (se recuerdan en este navegador) ---------------------------------
const Settings = {
  textSpeed: 45, quality: "ps2", distort: true, auto: false, v: 3,
  load() {
    try { const s = JSON.parse(localStorage.getItem("vm_settings") || "{}"); const g = s.game || {}; if (g.v !== 3) { delete g.quality; g.v = 3; } Object.assign(this, g); Object.assign(Sound.vol, s.vol || {}); } catch (e) {}
  },
  save() {
    try { localStorage.setItem("vm_settings", JSON.stringify({ game: { v: 3, textSpeed: this.textSpeed, quality: this.quality, distort: this.distort, auto: this.auto }, vol: Sound.vol })); } catch (e) {}
  },
};
Settings.load();

// ---- Estado del juego (port de game_state.gd) -----------------------------------------
const GameState = {
  reset() {
    this.player = { chosen_name: "" };
    this.stats = { confianza: 50, conduccion: 0, cordura: 70, puestada: 0, salud: 80 };
    this.relaciones = { victor: 0, aleix: 0, gabriel: 0 };
    this.items = [];
    this.flags = {};
  },
  table(n) { return { player: this.player, stats: this.stats, relaciones: this.relaciones, flags: this.flags }[n]; },
  get(path, d) { const [t, k] = path.split("."); const tb = this.table(t); return tb && k in tb ? tb[k] : d; },
  set(path, v) {
    const [t, k] = path.split("."); const tb = this.table(t); if (!tb) return;
    const old = tb[k];
    if (t === "stats") v = Math.max(0, Math.min(100, Math.round(v)));
    if (t === "relaciones") v = Math.max(-100, Math.min(100, Math.round(v)));
    tb[k] = v;
    if ((t === "relaciones" || t === "stats") && typeof old === "number" && v !== old && k !== "puestada") Toast.stat(k, v - old);
  },
  // Condiciones sencillas: "flags.x", "!flags.x", "flags.min > 1259", "stats.cordura <= 40", "flags.pan == payes"
  test(cond) {
    if (!cond) return true;
    const m = String(cond).trim().match(/^(!?)([a-z_]+\.[a-z_0-9]+)\s*(>=|<=|==|!=|>|<)?\s*(.*)$/i);
    if (!m) return false;
    const v = this.get(m[2]);
    if (!m[3]) return m[1] ? !v : !!v;
    const r = isNaN(+m[4]) ? m[4] : +m[4];
    return { ">": v > r, "<": v < r, ">=": v >= r, "<=": v <= r, "==": v == r, "!=": v != r }[m[3]];
  },
  clock() { const m = this.flags.min; if (typeof m !== "number") return ""; return `${String(Math.floor(m / 60) % 24).padStart(2, "0")}:${String(m % 60).padStart(2, "0")}`; },
  apply(e) { if ("set" in e) this.set(e.set, e.value); else if ("add" in e) this.set(e.add, this.get(e.add, 0) + e.value); },
  applyAll(list) { (list || []).forEach(e => this.apply(e)); },
  format(text) { const n = this.player.chosen_name || "Viajero"; return text.replaceAll("{chosen_name}", n).replaceAll("{adri}", "Adri"); },
  distort(text, seed = 0) {
    if (!Settings.distort) return text;
    const amount = Math.max(0, this.stats.puestada - 60) / 400;
    if (amount <= 0) return text;
    let h = 2166136261 ^ seed; for (const c of text) h = Math.imul(h ^ c.charCodeAt(0), 16777619);
    const rnd = () => { h += 0x6D2B79F5; let t = h; t = Math.imul(t ^ t >>> 15, t | 1); t ^= t + Math.imul(t ^ t >>> 7, t | 61); return ((t ^ t >>> 14) >>> 0) / 4294967296; };
    const g = "aeiourstlnmxzkqwy"; let out = "";
    for (const c of text) out += (c !== " " && rnd() < amount) ? g[Math.floor(rnd() * g.length)] : c;
    return out;
  },
};
GameState.reset();

// ---- Utilidades ------------------------------------------------------------------
const V = (x, y, z) => new THREE.Vector3(x, y, z);
const rand = (a, b) => a + Math.random() * (b - a);
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const DEG = Math.PI / 180;

const tweens = [];
function tween(dur, fn, ease = t => t) { return new Promise(res => tweens.push({ t: 0, dur, fn, ease, res })); }
const wait = s => tween(s, () => {});
const ease = {
  inOut: t => t < 0.5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2,
  out: t => 1 - Math.pow(1 - t, 3),
  back: t => 1 + 2.7 * Math.pow(t - 1, 3) + 1.7 * Math.pow(t - 1, 2),
  elastic: t => t === 0 || t === 1 ? t : Math.pow(2, -10 * t) * Math.sin((t * 10 - 0.75) * (2 * Math.PI / 3)) + 1,
};
function stepTweens(dt) {
  for (let i = tweens.length - 1; i >= 0; i--) {
    const tw = tweens[i]; tw.t += dt; const k = Math.min(1, tw.t / tw.dur);
    tw.fn(tw.ease(k)); if (k >= 1) { tweens.splice(i, 1); tw.res(); }
  }
}

// ---- Render con postprocesado: bloom, aberración cromática, viñeta y grano -------------
const Render = (() => {
  const canvas = document.getElementById("game");
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: false, powerPreference: "high-performance" });
  renderer.outputEncoding = THREE.sRGBEncoding;
  renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  let W = 1, H = 1, scale = 1;
  const rtParams = { minFilter: THREE.LinearFilter, magFilter: THREE.LinearFilter, format: THREE.RGBAFormat, type: THREE.HalfFloatType };
  let rtScene = new THREE.WebGLRenderTarget(4, 4, rtParams);
  let rtA = new THREE.WebGLRenderTarget(4, 4, rtParams), rtB = new THREE.WebGLRenderTarget(4, 4, rtParams);
  const quadCam = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1);
  const quad = new THREE.Mesh(new THREE.PlaneGeometry(2, 2));
  const quadScene = new THREE.Scene(); quadScene.add(quad);
  const VS = "varying vec2 vUv; void main(){ vUv = uv; gl_Position = vec4(position.xy, 0.0, 1.0); }";
  const bright = new THREE.ShaderMaterial({ vertexShader: VS, uniforms: { tDiffuse: { value: null }, uThreshold: { value: 0.72 } },
    fragmentShader: `uniform sampler2D tDiffuse; uniform float uThreshold; varying vec2 vUv;
      void main(){ vec3 c = texture2D(tDiffuse, vUv).rgb; float l = max(c.r, max(c.g, c.b)); gl_FragColor = vec4(c * smoothstep(uThreshold, uThreshold + 0.35, l), 1.0); }` });
  const blur = new THREE.ShaderMaterial({ vertexShader: VS, uniforms: { tDiffuse: { value: null }, uDir: { value: new THREE.Vector2() } },
    fragmentShader: `uniform sampler2D tDiffuse; uniform vec2 uDir; varying vec2 vUv;
      void main(){ vec3 s = texture2D(tDiffuse, vUv).rgb * 0.227;
        s += texture2D(tDiffuse, vUv + uDir * 1.38).rgb * 0.316; s += texture2D(tDiffuse, vUv - uDir * 1.38).rgb * 0.316;
        s += texture2D(tDiffuse, vUv + uDir * 3.23).rgb * 0.070; s += texture2D(tDiffuse, vUv - uDir * 3.23).rgb * 0.070;
        gl_FragColor = vec4(s, 1.0); }` });
  const comp = new THREE.ShaderMaterial({ vertexShader: VS,
    uniforms: { tScene: { value: null }, tBloom: { value: null }, uBloom: { value: 1.0 }, uAberr: { value: 0.0015 }, uVignette: { value: 0.35 },
      uTime: { value: 0 }, uGrain: { value: 0.04 }, uWarp: { value: 0 }, uTint: { value: new THREE.Vector3(1, 1, 1) }, uDither: { value: 0 } },
    fragmentShader: `uniform sampler2D tScene, tBloom; uniform float uBloom, uAberr, uVignette, uTime, uGrain, uWarp, uDither; uniform vec3 uTint; varying vec2 vUv;
      float bayer(vec2 p){ vec2 q = mod(floor(p), 4.0); float i = q.x + q.y * 4.0;
        return i < 1.0 ? 0.0 : i < 2.0 ? 8.0 : i < 3.0 ? 2.0 : i < 4.0 ? 10.0 : i < 5.0 ? 12.0 : i < 6.0 ? 4.0 : i < 7.0 ? 14.0 : i < 8.0 ? 6.0 : i < 9.0 ? 3.0 : i < 10.0 ? 11.0 : i < 11.0 ? 1.0 : i < 12.0 ? 9.0 : i < 13.0 ? 15.0 : i < 14.0 ? 7.0 : i < 15.0 ? 13.0 : 5.0; }
      float h(vec2 p){ return fract(sin(dot(p, vec2(12.9898, 78.233)) + uTime) * 43758.5453); }
      void main(){
        vec2 uv = vUv;
        uv += uWarp * 0.012 * vec2(sin(uv.y * 18.0 + uTime * 2.0), cos(uv.x * 14.0 + uTime * 1.6));
        vec2 d = uv - 0.5; float r2 = dot(d, d);
        vec3 c;
        c.r = texture2D(tScene, uv + d * uAberr * (1.0 + r2 * 8.0)).r;
        c.g = texture2D(tScene, uv).g;
        c.b = texture2D(tScene, uv - d * uAberr * (1.0 + r2 * 8.0)).b;
        c += texture2D(tBloom, uv).rgb * uBloom;
        c *= uTint;
        c *= 1.0 - uVignette * smoothstep(0.15, 0.75, r2 * 2.2);
        c += (h(uv * 731.0) - 0.5) * uGrain;
        c = c / (1.0 + c * 0.15); // tonemap suave
        vec3 o = pow(max(c, 0.0), vec3(1.0 / 2.2));
        // estilo PS2: tramado ordenado y 6 bits por canal
        if (uDither > 0.0) { o += (bayer(gl_FragCoord.xy) / 16.0 - 0.47) * uDither / 48.0; o = floor(o * 48.0 + 0.5) / 48.0; }
        gl_FragColor = vec4(o, 1.0);
      }` });
  const plain = new THREE.ShaderMaterial({ vertexShader: VS, uniforms: { tScene: { value: null } },
    fragmentShader: `uniform sampler2D tScene; varying vec2 vUv; void main(){ vec3 c = texture2D(tScene, vUv).rgb; gl_FragColor = vec4(pow(max(c,0.0), vec3(1.0/2.2)), 1.0); }` });

  function setQuality(q) {
    scale = q === "alta" ? Math.min(1.25, window.devicePixelRatio || 1) : q === "ps2" ? Math.min(1, 540 / Math.max(1, window.innerHeight)) : q === "media" ? 0.7 : 0.38;
    canvas.style.imageRendering = q === "retro" ? "pixelated" : "auto";
    comp.uniforms.uDither.value = q === "ps2" ? 1 : 0;
    resize();
  }
  function resize() {
    W = window.innerWidth; H = window.innerHeight;
    const w = Math.max(2, Math.floor(W * scale)), h = Math.max(2, Math.floor(H * scale));
    renderer.setPixelRatio(1); renderer.setSize(w, h, false);
    canvas.style.width = "100%"; canvas.style.height = "100%";
    rtScene.setSize(w, h); rtA.setSize(Math.max(2, w >> 2), Math.max(2, h >> 2)); rtB.setSize(Math.max(2, w >> 2), Math.max(2, h >> 2));
    if (Render.onResize) Render.onResize(w, h);
  }
  function pass(mat, target) { quad.material = mat; renderer.setRenderTarget(target); renderer.render(quadScene, quadCam); }

  function draw(layers, camera, time) {
    // layers: lista de [scene, camera] dibujadas en orden (fondo primero)
    renderer.setRenderTarget(rtScene); renderer.autoClear = false; renderer.clear();
    for (const [sc, cam] of layers) renderer.render(sc, cam || camera);
    renderer.autoClear = true;
    if (Settings.quality === "retro") { plain.uniforms.tScene.value = rtScene.texture; pass(plain, null); return; }
    bright.uniforms.tDiffuse.value = rtScene.texture; pass(bright, rtA);
    const w = rtA.width, h = rtA.height;
    for (let i = 0; i < 2; i++) {
      blur.uniforms.tDiffuse.value = rtA.texture; blur.uniforms.uDir.value.set(1 / w, 0); pass(blur, rtB);
      blur.uniforms.tDiffuse.value = rtB.texture; blur.uniforms.uDir.value.set(0, 1 / h); pass(blur, rtA);
    }
    comp.uniforms.tScene.value = rtScene.texture; comp.uniforms.tBloom.value = rtA.texture; comp.uniforms.uTime.value = time;
    pass(comp, null);
  }
  window.addEventListener("resize", () => setQuality(Settings.quality));
  return { renderer, draw, resize, setQuality, comp, get size() { return [W, H]; } };
})();

// En pantallas estrechas (móvil en vertical) abre el FOV para mantener el encuadre horizontal de 16:9
function fitFov(fov, aspect, max = 100) {
  if (aspect >= 16 / 9) return fov;
  const v = 2 * Math.atan(Math.tan(fov * DEG / 2) * (16 / 9) / aspect) / DEG;
  return Math.min(max, v);
}

// ---- Materiales y piezas ---------------------------------------------------------
// Gradiente de 3 tonos para el cel-shading (look anime)
const TOON_GRAD = (() => {
  const d = new Uint8Array([90, 90, 90, 255, 175, 175, 175, 255, 255, 255, 255, 255]);
  const t = new THREE.DataTexture(d, 3, 1, THREE.RGBAFormat); t.minFilter = t.magFilter = THREE.NearestFilter; t.needsUpdate = true; return t;
})();
// Los colores se escriben en sRGB (como en cualquier editor) y se pasan a lineal
const lin = c => new THREE.Color(c).convertSRGBToLinear();
// v3: sombreado Gouraud (Lambert) estilo PS2 en lugar de cel-shading
const toon = (color, opts = {}) => new THREE.MeshLambertMaterial(Object.assign({ color: lin(color) }, opts));

// Contorno estilo anime: casco invertido
const OUTLINE_MAT = new THREE.ShaderMaterial({
  side: THREE.BackSide, uniforms: { uW: { value: 0.012 }, uC: { value: new THREE.Color(0x1a100c) } },
  vertexShader: `uniform float uW; void main(){ vec3 p = position + normal * uW; gl_Position = projectionMatrix * modelViewMatrix * vec4(p, 1.0); }`,
  fragmentShader: `uniform vec3 uC; void main(){ gl_FragColor = vec4(uC, 1.0); }`,
});
function withOutline(mesh, w) {
  const o = new THREE.Mesh(mesh.geometry, w ? OUTLINE_MAT.clone() : OUTLINE_MAT);
  if (w) o.material.uniforms.uW.value = w;
  o.raycast = () => {}; mesh.add(o); return mesh;
}

// Caja redondeada (para muebles y ropa con formas suaves)
function roundedBox(w, h, d, r, seg = 4) {
  const g = new THREE.BoxGeometry(w, h, d, seg, seg, seg), p = g.attributes.position, v = new THREE.Vector3(), inner = new THREE.Vector3(w / 2 - r, h / 2 - r, d / 2 - r);
  for (let i = 0; i < p.count; i++) {
    v.fromBufferAttribute(p, i);
    const c = V(clamp(v.x, -inner.x, inner.x), clamp(v.y, -inner.y, inner.y), clamp(v.z, -inner.z, inner.z));
    const n = v.clone().sub(c); if (n.lengthSq() > 0) n.normalize().multiplyScalar(r); v.copy(c).add(n);
    p.setXYZ(i, v.x, v.y, v.z);
  }
  g.computeVertexNormals(); return g;
}
function capsuleGeo(r, h, radial = 20) {
  const pts = [], half = Math.max(0, h / 2 - r), n = 8;
  for (let i = 0; i <= n; i++) { const a = -Math.PI / 2 + (i / n) * Math.PI / 2; pts.push(new THREE.Vector2(Math.cos(a) * r, -half + Math.sin(a) * r)); }
  for (let i = 0; i <= n; i++) { const a = (i / n) * Math.PI / 2; pts.push(new THREE.Vector2(Math.cos(a) * r, half + Math.sin(a) * r)); }
  pts[0].x = 0.0001; pts[pts.length - 1].x = 0.0001;
  return new THREE.LatheGeometry(pts, radial);
}
function mesh(geo, mat, pos, parent, opts = {}) {
  const m = new THREE.Mesh(geo, mat); if (pos) m.position.copy(pos);
  if (opts.shadow !== false) { m.castShadow = true; m.receiveShadow = true; }
  if (parent) parent.add(m); return m;
}
function canvasTex(w, h, draw, repeat) {
  const c = document.createElement("canvas"); c.width = w; c.height = h; draw(c.getContext("2d"), w, h);
  const t = new THREE.CanvasTexture(c); t.encoding = THREE.sRGBEncoding; t.anisotropy = 4;
  if (repeat) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(repeat[0], repeat[1]); }
  return t;
}

// ---- Flash de pantalla y temblor ---------------------------------------------------------
const flash = document.getElementById("flash");
function flashTo(color, opacity, secs) { flash.style.background = color; flash.style.transition = `opacity ${secs}s ease`; flash.style.opacity = opacity; }
function flashSet(color, opacity) { flash.style.transition = "none"; flash.style.background = color; flash.style.opacity = opacity; void flash.offsetWidth; }

// ---- Avisos de stats ("Confianza +2") --------------------------------------------------
const NAMES = { confianza: "Confianza", conduccion: "Conducción", cordura: "Cordura", puestada: "Puestada", salud: "Salud", victor: "Víctor", aleix: "Aleix", gabriel: "Gabriel", dalmau: "Dalmau", joan: "Joan Botella" };
const Toast = {
  el: document.getElementById("toasts"),
  stat(k, delta) {
    const d = document.createElement("div"); d.className = "toast " + (delta > 0 ? "up" : "down");
    d.textContent = `${NAMES[k] || k} ${delta > 0 ? "▲" : "▼"} ${delta > 0 ? "+" : ""}${delta}`;
    this.el.appendChild(d); setTimeout(() => d.classList.add("out"), 2200); setTimeout(() => d.remove(), 2800);
  },
};

// ---- Diálogo ------------------------------------------------------------------------------
const UI = {
  root: document.getElementById("ui"), box: document.getElementById("box"), speaker: document.getElementById("speaker"),
  text: document.getElementById("text"), hint: document.getElementById("hint"), choices: document.getElementById("choices"),
  nameRow: document.getElementById("nameRow"), nameInput: document.getElementById("nameInput"),
  portrait: document.getElementById("portrait"), skip: document.getElementById("skip"), hud: document.getElementById("hud"),
  log: document.getElementById("log"), logList: document.getElementById("logList"),
};
const History = [];
const Dialogue = {
  data: null, node: null, id: "", full: "", shown: 0, typing: false, waiting: "none", autoT: 0, lastSpeaker: "",
  onFx: () => {}, onSpeaker: () => {}, onFinish: () => {}, onChar: () => {}, onTime: () => {},
  load(script) { this.data = script; GameState.applyAll(script.on_enter); this.id = script.start; },
  start() { this.enter(this.id); },
  enter(id) {
    const node = this.data.nodes[id];
    if (!node) { this.finish(""); return; }
    this.id = id; this.node = node;
    GameState.applyAll(node.effects);
    if (node.time) { GameState.flags.min = (GameState.flags.min || 0) + node.time; this.onTime(GameState.clock()); }
    if (node.branch) { const b = node.branch.find(x => GameState.test(x.if)); this.enter(b ? b.next : ""); return; }
    if (node.fx) this.onFx(node.fx);
    this.show(node);
  },
  show(node) {
    const sp = node.speaker || "narrador";
    const info = DATA.characters[sp] || { name: sp, color: "#ffffff" };
    UI.box.classList.add("on");
    UI.speaker.textContent = info.name || ""; UI.root.style.setProperty("--who", info.color);
    UI.speaker.parentElement.classList.toggle("noname", !info.name);
    this.showPortrait(sp, node.expression || "neutral", info);
    this.onSpeaker(sp, node);
    this.full = GameState.distort(GameState.format(node.text || ""));
    this.shown = 0; this.typing = true; UI.text.textContent = ""; this.autoT = 0;
    UI.choices.innerHTML = ""; UI.choices.classList.remove("on"); UI.nameRow.classList.remove("on"); UI.hint.classList.remove("on");
    this.waiting = node.choices ? "choice" : node.input ? "input" : "advance";
    this.lastSpeaker = sp;
    if (node.text && node.text !== "...") History.push({ who: info.name || "", color: info.color, text: this.full });
    if (Settings.textSpeed >= 999) this.finishTyping();
  },
  showPortrait(sp, expr, info) {
    const el = UI.portrait, img = el.querySelector("img");
    if (!info.portrait) { el.classList.remove("on"); return; }
    const custom = DATA.portraits && (DATA.portraits[`${sp}_${expr}`] || DATA.portraits[`${sp}_neutral`]);
    const src = custom || Portraits.url(sp, expr);
    const changed = el.dataset.who !== sp;
    el.dataset.who = sp;
    if (src) img.src = src;
    if (changed) { el.classList.remove("on"); void el.offsetWidth; }
    el.classList.add("on");
    // Las ilustraciones tienen una sola pose: la emoción se expresa con movimiento
    if (changed || el.dataset.expr !== expr) { el.dataset.expr = ""; void el.offsetWidth; el.dataset.expr = expr; }
    el.classList.toggle("talk", true);
  },
  update(dt) {
    if (this.typing) {
      const before = Math.floor(this.shown);
      this.shown += Settings.textSpeed * dt;
      const now = Math.floor(this.shown);
      if (now > before) { UI.text.textContent = this.full.slice(0, now); for (let i = before; i < now; i++) if (i % 2 === 0 && this.full[i] !== " ") this.onChar(this.lastSpeaker, i); }
      if (this.shown >= this.full.length) this.finishTyping();
    } else if (Settings.auto && this.waiting === "advance") {
      this.autoT += dt; if (this.autoT > 1.2 + this.full.length * 0.035) this.press();
    }
  },
  finishTyping() {
    this.typing = false; UI.portrait.classList.remove("talk"); UI.text.textContent = this.full;
    if (this.waiting === "choice") this.showChoices();
    else if (this.waiting === "input") { UI.nameRow.classList.add("on"); UI.nameInput.value = ""; setTimeout(() => UI.nameInput.focus(), 30); }
    else if (this.waiting === "advance") UI.hint.classList.add("on");
  },
  showChoices() {
    UI.choices.innerHTML = "";
    this.choiceList = this.node.choices.filter(c => GameState.test(c.if));
    this.choiceList.forEach((c, i) => {
      const b = document.createElement("button"); b.type = "button"; b.style.setProperty("--i", i);
      const n = document.createElement("span"); n.className = "n"; n.textContent = i + 1;
      const t = document.createElement("span"); t.textContent = GameState.distort(GameState.format(c.text), i);
      b.append(n, t);
      b.addEventListener("click", ev => { ev.stopPropagation(); this.choose(i); });
      b.addEventListener("pointerenter", () => Sound.sfx("click"));
      UI.choices.appendChild(b);
    });
    UI.choices.classList.add("on"); UI.root.classList.add("choosing");
  },
  choose(i) {
    if (this.waiting !== "choice") return;
    const c = (this.choiceList || this.node.choices)[i]; if (!c) return;
    Sound.sfx("select");
    History.push({ who: "→", color: "#ffd36b", text: GameState.format(c.text) });
    this.waiting = "none"; UI.choices.innerHTML = ""; UI.choices.classList.remove("on"); UI.root.classList.remove("choosing");
    GameState.applyAll(c.effects);
    if (c.next) this.enter(c.next); else this.advance();
  },
  submitName() {
    if (this.waiting !== "input") return;
    const spec = this.node.input; const v = UI.nameInput.value.trim() || spec.default || "";
    this.waiting = "none"; UI.nameRow.classList.remove("on"); UI.nameInput.blur();
    Sound.sfx("select");
    GameState.set(spec.store || "player.chosen_name", v);
    History.push({ who: "→", color: "#ffd36b", text: v });
    this.advance();
  },
  advance() {
    const n = this.node;
    if (n.goto_scene) this.finish(n.goto_scene);
    else if (n.end || !n.next) this.finish("");
    else this.enter(n.next);
  },
  press() {
    if (!UI.box.classList.contains("on")) return;
    if (this.typing) { this.finishTyping(); return; }
    if (this.waiting === "advance") { this.waiting = "none"; Sound.sfx("click"); this.advance(); }
  },
  finish(scene) { this.hide(); this.onFinish(scene); },
  hide() { UI.root.classList.remove("choosing"); UI.box.classList.remove("on"); UI.portrait.classList.remove("on"); UI.portrait.dataset.who = ""; UI.choices.innerHTML = ""; UI.choices.classList.remove("on"); UI.nameRow.classList.remove("on"); this.waiting = "none"; },
};
document.getElementById("nameOk").addEventListener("click", e => { e.stopPropagation(); Dialogue.submitName(); });
UI.nameInput.addEventListener("keydown", e => { e.stopPropagation(); if (e.key === "Enter") Dialogue.submitName(); });
UI.nameInput.addEventListener("pointerdown", e => e.stopPropagation());

function setHud(day, time, place) {
  UI.hud.querySelector(".day").textContent = day; UI.hud.querySelector(".time").textContent = time; UI.hud.querySelector(".place").textContent = place;
  UI.hud.classList.add("on");
}
