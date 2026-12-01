// ============================================================================
// Flujo: título, escenas, final, opciones, historial, entrada y bucle.
// ============================================================================
const Pointer = { x: 0.5, y: 0.5 };
window.addEventListener("pointermove", e => { Pointer.x = e.clientX / window.innerWidth; Pointer.y = e.clientY / window.innerHeight; });

const $ = id => document.getElementById(id);
let current = null;

// ---- Pantalla de título (fondo fractal animado) --------------------------------
function TitleScene() {
  const bg = makeBackground();
  const U = bg.mat.uniforms; U.uMode.value = 1; U.uIntensity.value = 0.75; U.uSpeed.value = 0.25;
  Render.onResize = (w, h) => U.uRes.value.set(w, h);
  const C = Render.comp.uniforms; C.uBloom.value = 0.9; C.uAberr.value = 0.003; C.uVignette.value = 0.6; C.uGrain.value = 0.05; C.uWarp.value = 0;
  const S = { t: 0, camera: bg.cam, bgUniforms: U };
  S.update = dt => { S.t += dt; U.uTime.value = S.t; U.uHue.value = S.t * 0.015; U.uLook.value.set((Pointer.x - 0.5) * 0.15, (Pointer.y - 0.5) * -0.1); };
  S.layers = () => [[bg.scene, bg.cam]];
  S.press = () => true;
  Render.resize();
  return S;
}

function goTo(name) {
  tweens.length = 0; Dialogue.hide();
  if (current && current.explorer) current.explorer.dispose();
  UI.root.classList.remove("explore"); document.getElementById("marker").classList.remove("on"); document.getElementById("prompt").classList.remove("on");
  Dialogue.onFx = () => {}; Dialogue.onSpeaker = () => {}; Dialogue.onChar = () => {}; Dialogue.onFinish = () => {}; Dialogue.onTime = () => {};
  $("finale").classList.remove("on"); $("title").classList.remove("on");
  for (const id of ["mission", "item"]) $(id).classList.remove("on", "out");
  MissionUI.phoneOff(); if (name !== "panaderia" && name !== "epilogo") MissionUI.objective("");
  UI.hud.querySelector(".time").classList.remove("warn");
  if (name === "salon") current = Salon();
  else if (name === "calle") current = Street("calle");
  else if (name === "panaderia") current = Bakery();
  else if (name === "epilogo") current = Street("epilogo");
  else if (name === "mision" || name === "fin") current = MissionClear();
  else if (name === "title") { current = TitleScene(); $("title").classList.add("on"); UI.root.className = "menu"; UI.hud.classList.remove("on"); }
  else current = EnteTrip();
  Render.resize();
}

$("again").addEventListener("click", e => { e.stopPropagation(); Sound.sfx("select"); newGame(); });
$("toMenu").addEventListener("click", e => { e.stopPropagation(); Sound.sfx("select"); Sound.play("title"); goTo("title"); });

function newGame() {
  GameState.reset(); History.length = 0;
  flashSet("#000", 1); flashTo("#000", 0, 1.5);
  goTo("ente_trip");
}

// ---- Título -------------------------------------------------------------------------
let started = false;
function pressStart() {
  if (started) return; started = true;
  Sound.init(); Sound.play("title"); Sound.sfx("shimmer");
  $("title").classList.add("ready");
}
$("btnNew").addEventListener("click", e => { e.stopPropagation(); Sound.sfx("select"); $("title").classList.remove("on"); newGame(); });
$("btnOpts").addEventListener("click", e => { e.stopPropagation(); Sound.sfx("select"); openPanel("opts"); });
$("title").addEventListener("pointerdown", e => { if (!started) { e.stopPropagation(); pressStart(); } });
for (const b of document.querySelectorAll("#title .menu button")) b.addEventListener("pointerenter", () => Sound.sfx("click"));

// ---- Paneles: opciones e historial --------------------------------------------------
let panel = null;
function openPanel(name) {
  closePanel(true);
  panel = name; $(name).classList.add("on");
  if (name === "log") renderLog();
  if (name === "opts") syncOpts();
}
function closePanel(silent) { if (!panel) return; $(panel).classList.remove("on"); panel = null; if (!silent) Sound.sfx("click"); }
for (const b of document.querySelectorAll("[data-close]")) b.addEventListener("click", e => { e.stopPropagation(); closePanel(); });
for (const p of document.querySelectorAll(".panel")) p.addEventListener("pointerdown", e => e.stopPropagation());
$("btnMenu").addEventListener("click", e => { e.stopPropagation(); Sound.sfx("select"); panel === "opts" ? closePanel() : openPanel("opts"); });
$("btnLog").addEventListener("click", e => { e.stopPropagation(); Sound.sfx("select"); panel === "log" ? closePanel() : openPanel("log"); });
$("btnAuto").addEventListener("click", e => { e.stopPropagation(); Settings.auto = !Settings.auto; Settings.save(); syncOpts(); Sound.sfx("select"); });
for (const b of document.querySelectorAll(".hudbtns button")) b.addEventListener("pointerdown", e => e.stopPropagation());

function renderLog() {
  const l = UI.logList; l.innerHTML = "";
  if (!History.length) { const p = document.createElement("p"); p.className = "empty"; p.textContent = "Aún no hay nada que recordar."; l.appendChild(p); }
  for (const h of History) {
    const row = document.createElement("div"); row.className = "entry" + (h.who === "→" ? " pick" : "");
    const w = document.createElement("b"); w.textContent = h.who === "→" ? "Tú elegiste" : h.who || "—"; w.style.color = h.color;
    const t = document.createElement("p"); t.textContent = h.text;
    row.append(w, t); l.appendChild(row);
  }
  requestAnimationFrame(() => l.scrollTop = l.scrollHeight);
}

function seg(id, values, get, set) {
  const el = $(id);
  for (const b of el.querySelectorAll("button")) b.addEventListener("click", e => { e.stopPropagation(); set(values[b.dataset.v] ?? b.dataset.v); Settings.save(); syncOpts(); Sound.sfx("click"); });
  return () => { for (const b of el.querySelectorAll("button")) b.classList.toggle("sel", String(values[b.dataset.v] ?? b.dataset.v) === String(get())); };
}
const syncers = [
  seg("optSpeed", { lenta: 22, normal: 45, rapida: 90, instant: 999 }, () => Settings.textSpeed, v => Settings.textSpeed = v),
  seg("optQuality", {}, () => Settings.quality, v => { Settings.quality = v; Render.setQuality(v); }),
  seg("optDistort", { si: true, no: false }, () => Settings.distort, v => Settings.distort = v),
  seg("optAuto", { si: true, no: false }, () => Settings.auto, v => Settings.auto = v),
];
for (const k of ["master", "music", "sfx"]) {
  const r = $("vol_" + k);
  r.addEventListener("input", () => { Sound.vol[k] = r.value / 100; Sound.applyVolumes && Sound.applyVolumes(); Settings.save(); });
  r.addEventListener("change", () => Sound.sfx("blip", 1.2));
}
function syncOpts() {
  syncers.forEach(f => f());
  for (const k of ["master", "music", "sfx"]) $("vol_" + k).value = Math.round(Sound.vol[k] * 100);
  $("btnAuto").classList.toggle("sel", Settings.auto);
}
$("optRestart").addEventListener("click", e => { e.stopPropagation(); closePanel(true); Sound.sfx("select"); newGame(); });
$("optTitle").addEventListener("click", e => { e.stopPropagation(); closePanel(true); Sound.sfx("select"); Sound.play("title"); goTo("title"); });

// ---- Entrada ------------------------------------------------------------------------------
function press() {
  if (panel || !current) return;
  if (current.press && current.press()) return;
  Dialogue.press();
}
document.addEventListener("pointerdown", e => {
  if (e.button > 0) return;
  if (e.target.closest("button, input, .panel, #finale")) return;
  if ($("title").classList.contains("on")) { pressStart(); return; }
  press();
});
document.addEventListener("keydown", e => {
  if (e.target === UI.nameInput) return;
  if (e.key === "Escape") { panel ? closePanel() : (!$("title").classList.contains("on") && openPanel("opts")); return; }
  if (panel) return;
  if ($("finale").classList.contains("on")) { if ((e.key === " " || e.key === "Enter") && $("clear").classList.contains("on")) { e.preventDefault(); $("clearNext").click(); } return; }
  if ($("title").classList.contains("on")) { if (e.key === " " || e.key === "Enter") { e.preventDefault(); if (!started) pressStart(); else $("btnNew").click(); } return; }
  // Explorando: Espacio/Intro interactúan y las letras son para moverse
  if (current && current.exploring && current.exploring()) { if (e.key === " " || e.key === "Enter") { e.preventDefault(); Input.act = true; } return; }
  if (e.key === " " || e.key === "Enter") { e.preventDefault(); press(); }
  if (e.repeat) return;
  if (e.key === "h" || e.key === "H") openPanel("log");
  if (e.key === "a" || e.key === "A") { if (Input.keys.l) return; $("btnAuto").click(); }
  const n = parseInt(e.key, 10); if (n >= 1 && n <= 4) Dialogue.choose(n - 1);
});
document.addEventListener("wheel", e => { if (!panel && e.deltaY < 0 && !$("title").classList.contains("on") && History.length) openPanel("log"); }, { passive: true });

// ---- Bucle ----------------------------------------------------------------------------
let last = performance.now(), T = 0;
function loop(now) {
  const dt = Math.min(0.1, (now - last) / 1000); last = now; T += dt;
  stepTweens(dt);
  if (current) {
    current.update(dt);
    if (!panel) Dialogue.update(dt);
    Render.draw(current.layers(), current.camera, T);
  }
  requestAnimationFrame(loop);
}
Render.setQuality(Settings.quality);
syncOpts();
goTo("title");
flashSet("#000", 1); flashTo("#000", 0, 1.2);
requestAnimationFrame(loop);
window.__game = { Input, GameState, Dialogue, Settings, History, goTo, newGame, pressStart, MissionUI, get current() { return current; } };
