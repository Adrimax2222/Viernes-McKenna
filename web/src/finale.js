// ============================================================================
// Cierre de la demo: "Misión cumplida" (recompensas, stats y relaciones) y
// el avance de la semana hasta el próximo viernes, con la misión 2 tachada.
// ============================================================================

function MissionClear() {
  const S = TitleScene();
  const U = S.bgUniforms;
  if (U) { U.uIntensity.value = 0.55; U.uSpeed.value = 0.18; }
  UI.root.className = "menu"; UI.hud.classList.remove("on");
  MissionUI.objective(""); MissionUI.phoneOff();
  Sound.play("finale"); Sound.sfx("mission");
  flashSet("#000", 1); requestAnimationFrame(() => flashTo("#000", 0, 1.2));
  const fin = document.getElementById("finale"), clear = document.getElementById("clear"), teaser = document.getElementById("teaser");
  fin.classList.add("on"); teaser.classList.remove("on"); clear.classList.add("on");
  const F = GameState.flags;
  const pan = { barras: "Dos barras de pan", payes: "Una hogaza de payés", ensaimadas: "Ensaimadas para Gabriel" }[F.pan] || "Pan";
  document.getElementById("clearLine").textContent = F.tarde ? `Llegaste tarde (${GameState.clock()}), pero Valero te estaba esperando.` : `Llegaste a las ${GameState.clock() || "20:58"}. Justo a tiempo.`;
  // Botín
  const loot = document.getElementById("clearLoot"); loot.innerHTML = "";
  const row = (txt, draw) => { const d = document.createElement("div"); d.className = "loot"; const c = document.createElement("canvas"); c.width = 128; c.height = 128; draw(c.getContext("2d")); const s = document.createElement("span"); s.textContent = txt; d.append(c, s); loot.appendChild(d); };
  row(pan, g => { g.fillStyle = "#c9a774"; g.fillRect(34, 40, 60, 80); g.fillStyle = "#c07a30"; if (F.pan === "payes") { g.beginPath(); g.ellipse(64, 46, 40, 24, 0, 0, Math.PI * 2); g.fill(); } else { g.save(); g.translate(56, 40); g.rotate(-0.15); g.fillRect(-10, -36, 20, 80); g.restore(); g.save(); g.translate(76, 40); g.rotate(0.15); g.fillRect(-10, -36, 20, 80); g.restore(); } });
  if (F.panecillo) row("Panecillo marcado (no te lo comas)", g => { const c = document.createElement("canvas"); c.width = 256; c.height = 200; MissionUI.drawBun(c.getContext("2d"), 256, 200, 1); g.drawImage(c, 0, 14, 128, 100); });
  // Stats y relaciones
  const box = document.getElementById("clearStats"); box.innerHTML = "";
  const h = t => { const e = document.createElement("h3"); e.textContent = t; box.appendChild(e); };
  const bar = (k, v, min, max) => {
    const r = document.createElement("div"); r.className = "stat";
    const n = document.createElement("span"); n.className = "k"; n.textContent = NAMES[k] || k;
    const b = document.createElement("span"); b.className = "bar"; const f = document.createElement("i");
    if (min < 0) { f.classList.add("rel"); const w = Math.min(50, Math.abs(v) * 5); f.style.width = w + "%"; f.style.left = v >= 0 ? "50%" : (50 - w) + "%"; } else f.style.width = ((v - min) / (max - min) * 100) + "%";
    b.appendChild(f);
    const val = document.createElement("span"); val.className = "v"; val.textContent = min < 0 ? (v > 0 ? "+" : "") + v : v;
    r.append(n, b, val); box.appendChild(r);
  };
  h("Stats"); for (const k of ["confianza", "cordura", "salud", "puestada"]) bar(k, GameState.stats[k], 0, 100);
  h("Relaciones"); for (const k in GameState.relaciones) bar(k, GameState.relaciones[k], -100, 100);
  const nm = document.createElement("p"); nm.style.cssText = "margin:.9rem 0 0;font-style:italic;opacity:.75"; nm.textContent = `El Ente te llama «${GameState.format("{chosen_name}")}». Valero también.`; box.appendChild(nm);
  wait(0.1).then(() => document.getElementById("clearNext").focus({ preventScroll: true }));
  S.next = () => showTeaser();
  return S;
}

function showTeaser() {
  const clear = document.getElementById("clear"), teaser = document.getElementById("teaser");
  if (teaser.classList.contains("on")) return;
  clear.classList.remove("on"); teaser.classList.add("on");
  Sound.sfx("whoosh", 1, false);
  const cal = document.getElementById("cal"); cal.innerHTML = "";
  const days = [["SÁB", 2], ["DOM", 3], ["LUN", 4], ["MAR", 5], ["MIÉ", 6], ["JUE", 7], ["VIE", 8]];
  const els = days.map(([d, n], i) => { const e = document.createElement("div"); e.className = "d" + (i === 6 ? " fri" : ""); e.innerHTML = `<small>${d}</small><b>${n}</b>`; cal.appendChild(e); return e; });
  const lines = document.getElementById("teaseLines"); lines.innerHTML = "";
  const acts = document.getElementById("teaseActions"); acts.classList.remove("on");
  const L = (html, cls = "") => { const p = document.createElement("p"); p.className = "l " + cls; p.innerHTML = html; lines.appendChild(p); requestAnimationFrame(() => requestAnimationFrame(() => p.classList.add("on"))); return p; };
  let chain = wait(0.6);
  els.forEach((e, i) => { chain = chain.then(() => { els.forEach(x => x.classList.remove("now")); e.classList.add("now"); Sound.sfx(i === 6 ? "impact" : "click"); return wait(i === 6 ? 1.0 : 0.32); }); });
  chain.then(() => { L("Siete días para entender qué quiere el Cliente."); return wait(1.8); })
    .then(() => { L("Si no lo cumples, el viernes vuelve. Y tú con él."); return wait(2.0); })
    .then(() => { L("Viernes <span>Mckenna</span>", "big"); Sound.sfx("boom"); return wait(1.6); })
    .then(() => { L("MISIÓN 2 · <i>████████</i> <i>███</i> <i>█████████</i>", "redact"); Sound.sfx("glitch"); return wait(1.8); })
    .then(() => { L("Próximamente: el insti, el bus L9, Les Arenes... y lo que el Cliente pida."); return wait(1.6); })
    .then(() => { L("Continuará...", "big"); return wait(0.8); })
    .then(() => { acts.classList.add("on"); document.getElementById("again").focus({ preventScroll: true }); });
}
document.getElementById("clearNext").addEventListener("click", e => { e.stopPropagation(); Sound.sfx("select"); showTeaser(); });
