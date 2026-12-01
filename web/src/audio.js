// ============================================================================
// Audio generado (Web Audio): música por escena + efectos de sonido.
// Provisional hasta tener la música del equipo, pero con varias capas.
// ============================================================================
const Sound = (() => {
  let ctx = null, master, musicBus, sfxBus, reverb, delay;
  const vol = { master: 0.8, music: 0.7, sfx: 0.8 };
  let music = null;

  function impulse(seconds, decay) {
    const len = Math.floor(ctx.sampleRate * seconds), buf = ctx.createBuffer(2, len, ctx.sampleRate);
    for (let ch = 0; ch < 2; ch++) { const d = buf.getChannelData(ch); for (let i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / len, decay); }
    return buf;
  }
  function noiseBuffer(sec = 2) {
    const len = Math.floor(ctx.sampleRate * sec), buf = ctx.createBuffer(1, len, ctx.sampleRate), d = buf.getChannelData(0);
    for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
    return buf;
  }

  function init() {
    if (ctx) return;
    try { ctx = new (window.AudioContext || window.webkitAudioContext)(); } catch (e) { ctx = null; return; }
    master = ctx.createGain(); master.connect(ctx.destination);
    const comp = ctx.createDynamicsCompressor(); comp.threshold.value = -16; comp.ratio.value = 4;
    comp.connect(master);
    musicBus = ctx.createGain(); sfxBus = ctx.createGain(); musicBus.connect(comp); sfxBus.connect(comp);
    reverb = ctx.createConvolver(); reverb.buffer = impulse(4, 2.5);
    const revGain = ctx.createGain(); revGain.gain.value = 0.55; reverb.connect(revGain); revGain.connect(comp);
    delay = ctx.createDelay(1.5); delay.delayTime.value = 0.42;
    const fb = ctx.createGain(); fb.gain.value = 0.38; delay.connect(fb); fb.connect(delay);
    const dl = ctx.createGain(); dl.gain.value = 0.35; delay.connect(dl); dl.connect(comp); delay.connect(reverb);
    Sound.noise = noiseBuffer(2);
    applyVolumes();
  }
  function applyVolumes() {
    if (!ctx) return;
    master.gain.value = vol.master; musicBus.gain.value = vol.music; sfxBus.gain.value = vol.sfx;
  }
  const now = () => ctx.currentTime;

  // ---- Bloques de síntesis --------------------------------------------------
  function env(g, t, a, peak, d, sustain = 0) {
    g.gain.cancelScheduledValues(t); g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(Math.max(0.0002, peak), t + a);
    g.gain.exponentialRampToValueAtTime(Math.max(0.0001, sustain || 0.0001), t + a + d);
  }
  function tone({ freq = 440, type = "sine", t = now(), a = 0.01, d = 0.5, peak = 0.3, dest = sfxBus, send = 0, echo = 0, detune = 0, glideTo = 0 }) {
    const o = ctx.createOscillator(), g = ctx.createGain();
    o.type = type; o.frequency.setValueAtTime(freq, t); o.detune.value = detune;
    if (glideTo) o.frequency.exponentialRampToValueAtTime(glideTo, t + a + d);
    o.connect(g); g.connect(dest);
    if (send) { const s = ctx.createGain(); s.gain.value = send; g.connect(s); s.connect(reverb); }
    if (echo) { const s = ctx.createGain(); s.gain.value = echo; g.connect(s); s.connect(delay); }
    env(g, t, a, peak, d); o.start(t); o.stop(t + a + d + 0.05);
    return o;
  }
  function noise({ t = now(), a = 0.01, d = 0.4, peak = 0.3, filter = "bandpass", f0 = 1000, f1 = 0, q = 1, dest = sfxBus, send = 0 }) {
    const s = ctx.createBufferSource(); s.buffer = Sound.noise; s.loop = true;
    const f = ctx.createBiquadFilter(); f.type = filter; f.frequency.setValueAtTime(f0, t); f.Q.value = q;
    if (f1) f.frequency.exponentialRampToValueAtTime(f1, t + a + d);
    const g = ctx.createGain(); s.connect(f); f.connect(g); g.connect(dest);
    if (send) { const r = ctx.createGain(); r.gain.value = send; g.connect(r); r.connect(reverb); }
    env(g, t, a, peak, d); s.start(t); s.stop(t + a + d + 0.05);
  }

  // ---- Efectos ------------------------------------------------------------------
  const SFX = {
    click() { tone({ freq: 880, type: "triangle", d: 0.06, peak: 0.12 }); tone({ freq: 1320, type: "sine", t: now() + 0.03, d: 0.08, peak: 0.08 }); },
    select() { tone({ freq: 660, type: "triangle", d: 0.12, peak: 0.15, echo: 0.3 }); tone({ freq: 990, type: "triangle", t: now() + 0.06, d: 0.2, peak: 0.12, echo: 0.3 }); },
    blip(pitch = 1, soft = false) { tone({ freq: 520 * pitch, type: soft ? "sine" : "square", d: 0.035, peak: soft ? 0.05 : 0.025 }); },
    enteVoice() {
      const t = now(), f = 70 + Math.random() * 30;
      tone({ freq: f, type: "sawtooth", t, a: 0.02, d: 0.18, peak: 0.08, send: 0.8 });
      noise({ t, a: 0.02, d: 0.16, peak: 0.05, f0: 600 + Math.random() * 900, q: 8, send: 0.9 });
    },
    whoosh(dur = 1.2, up = true) { noise({ a: dur * 0.6, d: dur * 0.4, peak: 0.35, f0: up ? 200 : 4000, f1: up ? 5000 : 150, q: 1.2, send: 0.4 }); },
    boom() {
      const t = now();
      tone({ freq: 90, type: "sine", t, a: 0.005, d: 2.5, peak: 0.9, glideTo: 28, send: 0.6 });
      noise({ t, a: 0.005, d: 1.2, peak: 0.5, filter: "lowpass", f0: 900, f1: 60, send: 0.7 });
    },
    impact() {
      const t = now();
      tone({ freq: 140, type: "sine", t, a: 0.002, d: 0.5, peak: 0.8, glideTo: 40 });
      noise({ t, a: 0.002, d: 0.25, peak: 0.6, filter: "lowpass", f0: 3000, f1: 200 });
      tone({ freq: 2400, type: "sine", t: t + 0.05, a: 0.4, d: 3.5, peak: 0.05 }); // pitido de oídos
    },
    shimmer() {
      const scale = [0, 3, 5, 7, 10, 12, 15, 17];
      for (let i = 0; i < 8; i++) tone({ freq: 440 * Math.pow(2, scale[i] / 12), type: "sine", t: now() + i * 0.07, d: 1.2, peak: 0.06, send: 0.7, echo: 0.3 });
    },
    // Cartel de misión: golpe + acorde de metales sintéticos
    mission() {
      const t = now();
      tone({ freq: 70, type: "sine", t, a: 0.003, d: 0.7, peak: 0.8, glideTo: 35 });
      noise({ t, a: 0.002, d: 0.3, peak: 0.5, filter: "lowpass", f0: 4000, f1: 300 });
      [0, 7, 12, 16].forEach((st, i) => tone({ freq: 220 * Math.pow(2, st / 12), type: "sawtooth", t: t + 0.12 + i * 0.015, a: 0.01, d: 1.1, peak: 0.06, send: 0.4 }));
      tone({ freq: 880, type: "square", t: t + 0.5, a: 0.005, d: 0.12, peak: 0.05 }); tone({ freq: 1318, type: "square", t: t + 0.62, a: 0.005, d: 0.25, peak: 0.05, echo: 0.3 });
    },
    // Notificación del móvil
    msg(mine = false) { const f = mine ? 1046 : 1318; tone({ freq: f, type: "sine", d: 0.09, peak: 0.12 }); tone({ freq: f * 1.5, type: "sine", t: now() + 0.07, d: 0.16, peak: 0.1 }); },
    // Objeto conseguido: arpegio brillante
    item() { [0, 4, 7, 12, 16, 19, 24].forEach((st, i) => tone({ freq: 523 * Math.pow(2, st / 12), type: "triangle", t: now() + i * 0.06, d: 0.6, peak: 0.08, send: 0.5, echo: 0.3 })); },
    // Campanilla de la puerta
    bell() { const t = now(); [2093, 2637, 3136].forEach((f, i) => tone({ freq: f, type: "sine", t: t + i * 0.002, a: 0.002, d: 1.6, peak: 0.09 / (i + 1), send: 0.3 })); tone({ freq: 2093 * 1.02, type: "sine", t: t + 0.16, a: 0.002, d: 1.2, peak: 0.05, send: 0.3 }); },
    // Zumbido del fluorescente al parpadear
    buzz(d = 0.25) { tone({ freq: 100, type: "sawtooth", d, peak: 0.05 }); tone({ freq: 200, type: "square", d: d * 0.7, peak: 0.02 }); },
    horn() { const t = now(); for (const f of [392, 494]) { tone({ freq: f, type: "sawtooth", t, a: 0.01, d: 0.32, peak: 0.05 }); tone({ freq: f, type: "sawtooth", t: t + 0.42, a: 0.01, d: 0.5, peak: 0.05 }); } },
    carPass(d = 3) { noise({ a: d * 0.45, d: d * 0.55, peak: 0.12, filter: "lowpass", f0: 300, f1: 900, q: 0.7 }); tone({ freq: 70, type: "sawtooth", a: d * 0.45, d: d * 0.55, peak: 0.03, glideTo: 55 }); },
    door() { noise({ a: 0.01, d: 0.25, peak: 0.12, filter: "lowpass", f0: 400, q: 0.8 }); tone({ freq: 90, type: "triangle", d: 0.25, peak: 0.12 }); },
    page() { noise({ a: 0.02, d: 0.18, peak: 0.04, filter: "highpass", f0: 2500, q: 0.6 }); },
    step(soft = 0.5) { noise({ a: 0.002, d: 0.07, peak: 0.07 * soft, filter: "bandpass", f0: 260 + Math.random() * 120, q: 1.4 }); },
    // Golpe grave y distorsionado (momentos "raros")
    glitch() {
      const t = now();
      tone({ freq: 45, type: "sawtooth", t, a: 0.01, d: 1.8, peak: 0.35, glideTo: 30, send: 0.6 });
      for (let i = 0; i < 6; i++) tone({ freq: 200 + Math.random() * 2400, type: "square", t: t + i * 0.05, a: 0.002, d: 0.04, peak: 0.05 });
      noise({ t, a: 0.01, d: 1.2, peak: 0.25, f0: 120, f1: 3000, q: 6, send: 0.7 });
    },
    riser(dur = 6) {
      const t = now();
      tone({ freq: 80, type: "sawtooth", t, a: dur, d: 0.3, peak: 0.12, glideTo: 640, send: 0.5 });
      noise({ t, a: dur, d: 0.3, peak: 0.2, f0: 300, f1: 8000, q: 2, send: 0.5 });
    },
  };

  // ---- Música --------------------------------------------------------------------
  function stopMusic(fade = 2) {
    if (!music) return;
    const m = music; music = null;
    m.gain.gain.setTargetAtTime(0.0001, now(), fade / 3);
    clearInterval(m.timer);
    setTimeout(() => m.nodes.forEach(n => { try { n.stop(); } catch (e) {} }), fade * 1000 + 200);
  }

  // Viaje: dron + pad que respira + arpegio de campanas en escala exótica
  function tripMusic() {
    const g = ctx.createGain(); g.gain.value = 0.0001; g.connect(musicBus);
    g.gain.setTargetAtTime(1, now(), 2);
    const nodes = [];
    const lp = ctx.createBiquadFilter(); lp.type = "lowpass"; lp.frequency.value = 900; lp.Q.value = 6; lp.connect(g);
    const lfo = ctx.createOscillator(); lfo.frequency.value = 0.07; const lfoG = ctx.createGain(); lfoG.gain.value = 600; lfo.connect(lfoG); lfoG.connect(lp.frequency); lfo.start(); nodes.push(lfo);
    const padSend = ctx.createGain(); padSend.gain.value = 0.6; lp.connect(padSend); padSend.connect(reverb);
    const base = 55, chord = [0, 7, 12, 15, 19, 26];
    const pads = chord.map((st, i) => {
      const o = ctx.createOscillator(); o.type = i < 2 ? "sine" : "sawtooth"; o.frequency.value = base * Math.pow(2, st / 12); o.detune.value = (i % 2 ? 7 : -7);
      const og = ctx.createGain(); og.gain.value = i < 2 ? 0.28 : 0.045; o.connect(og); og.connect(lp); o.start(); nodes.push(o); return o;
    });
    const sub = ctx.createOscillator(); sub.frequency.value = base / 2; const sg = ctx.createGain(); sg.gain.value = 0.25; sub.connect(sg); sg.connect(g); sub.start(); nodes.push(sub);
    // Escala frigia dominante: suena "mística"
    const scale = [0, 1, 4, 5, 7, 8, 10, 12, 13, 16];
    let step = 0;
    const m = { gain: g, nodes, pads, lp, sub, base, intensity: 0.4 };
    m.timer = setInterval(() => {
      if (!ctx) return;
      const t = now();
      if (Math.random() < 0.35 + m.intensity * 0.5) {
        const n = scale[(step * 3 + Math.floor(Math.random() * 3)) % scale.length];
        tone({ freq: base * 8 * Math.pow(2, n / 12), type: "sine", t, a: 0.005, d: 1.6, peak: 0.05 + m.intensity * 0.04, dest: g, send: 0.8, echo: 0.5 });
        if (Math.random() < 0.3) tone({ freq: base * 16 * Math.pow(2, n / 12), type: "triangle", t: t + 0.12, a: 0.005, d: 0.9, peak: 0.025, dest: g, send: 0.8, echo: 0.6 });
      }
      if (step % 16 === 0) tone({ freq: base, type: "sine", t, a: 0.01, d: 2.4, peak: 0.25 * m.intensity, dest: g, glideTo: base * 0.5 });
      step++;
    }, 240);
    m.setPitch = mul => { pads.forEach((o, i) => o.frequency.setTargetAtTime(base * mul * Math.pow(2, chord[i] / 12), now(), 0.5)); sub.frequency.setTargetAtTime(base * mul / 2, now(), 0.5); };
    m.setIntensity = k => { m.intensity = k; lp.frequency.setTargetAtTime(500 + k * 2600, now(), 0.6); };
    return m;
  }

  // Salón: lo-fi tranquilo (acordes de piano eléctrico, bajo, batería suave y vinilo)
  function salonMusic() {
    const g = ctx.createGain(); g.gain.value = 0.0001; g.connect(musicBus); g.gain.setTargetAtTime(0.55, now(), 3);
    const nodes = [];
    const crackle = ctx.createBufferSource(); crackle.buffer = Sound.noise; crackle.loop = true;
    const cf = ctx.createBiquadFilter(); cf.type = "highpass"; cf.frequency.value = 3000; const cg = ctx.createGain(); cg.gain.value = 0.012;
    crackle.connect(cf); cf.connect(cg); cg.connect(g); crackle.start(); nodes.push(crackle);
    const lp = ctx.createBiquadFilter(); lp.type = "lowpass"; lp.frequency.value = 2200; lp.connect(g);
    // Dmaj9 - Bm9 - Gmaj7 - A7sus
    const chords = [[50, 54, 57, 61, 64], [47, 50, 54, 57, 61], [43, 47, 50, 54, 57], [45, 50, 52, 55, 59]];
    const midi = n => 440 * Math.pow(2, (n - 69) / 12);
    const bpm = 78, beat = 60 / bpm;
    let bar = 0, next = now() + 0.2;
    const m = { gain: g, nodes };
    function schedule() {
      while (next < now() + 1.2) {
        const ch = chords[bar % 4], t = next;
        ch.forEach((n, i) => {
          tone({ freq: midi(n + 12), type: "sine", t: t + i * 0.012, a: 0.01, d: beat * 3.6, peak: 0.05, dest: lp, send: 0.25 });
          tone({ freq: midi(n + 24), type: "triangle", t: t + i * 0.012, a: 0.01, d: beat * 1.2, peak: 0.012, dest: lp });
        });
        tone({ freq: midi(ch[0] - 12), type: "sine", t, a: 0.01, d: beat * 1.8, peak: 0.16, dest: g });
        tone({ freq: midi(ch[0] - 12 + 7), type: "sine", t: t + beat * 2.5, a: 0.01, d: beat * 1.2, peak: 0.1, dest: g });
        for (let b = 0; b < 4; b++) {
          const tb = t + b * beat;
          if (b === 0 || b === 2.5) tone({ freq: 110, type: "sine", t: tb, a: 0.002, d: 0.25, peak: 0.22, glideTo: 40, dest: g });
          if (b === 2) tone({ freq: 110, type: "sine", t: tb + beat * 0.5, a: 0.002, d: 0.22, peak: 0.16, glideTo: 40, dest: g });
          if (b === 1 || b === 3) noise({ t: tb, a: 0.002, d: 0.16, peak: 0.07, f0: 1800, q: 0.8, dest: g });
          for (let h = 0; h < 2; h++) noise({ t: tb + h * beat / 2, a: 0.001, d: 0.04, peak: 0.025, filter: "highpass", f0: 7000, dest: g });
        }
        next += beat * 4; bar++;
      }
    }
    schedule(); m.timer = setInterval(schedule, 400);
    return m;
  }

  // Pantalla de título: pad tranquilo
  function titleMusic() {
    const g = ctx.createGain(); g.gain.value = 0.0001; g.connect(musicBus); g.gain.setTargetAtTime(0.6, now(), 2);
    const nodes = [];
    const lp = ctx.createBiquadFilter(); lp.type = "lowpass"; lp.frequency.value = 1200; lp.connect(g);
    const s = ctx.createGain(); s.gain.value = 0.7; lp.connect(s); s.connect(reverb);
    [0, 7, 10, 14, 17].forEach((st, i) => { const o = ctx.createOscillator(); o.type = i ? "triangle" : "sine"; o.frequency.value = 73.4 * Math.pow(2, st / 12); o.detune.value = i * 3; const og = ctx.createGain(); og.gain.value = i ? 0.04 : 0.15; o.connect(og); og.connect(lp); o.start(); nodes.push(o); });
    const m = { gain: g, nodes };
    m.timer = setInterval(() => { if (Math.random() < 0.4) tone({ freq: 587 * Math.pow(2, [0, 3, 7, 10, 12][Math.floor(Math.random() * 5)] / 12), d: 2, peak: 0.03, dest: g, send: 0.9, echo: 0.5 }); }, 700);
    return m;
  }

  // Calle de noche: ambiente de ciudad (tráfico lejano, zumbido) + guitarra limpia con eco y bajo
  function streetMusic() {
    const g = ctx.createGain(); g.gain.value = 0.0001; g.connect(musicBus); g.gain.setTargetAtTime(0.6, now(), 3);
    const nodes = [];
    const amb = ctx.createBufferSource(); amb.buffer = Sound.noise; amb.loop = true;
    const af = ctx.createBiquadFilter(); af.type = "lowpass"; af.frequency.value = 380; const ag = ctx.createGain(); ag.gain.value = 0.11;
    amb.connect(af); af.connect(ag); ag.connect(g); amb.start(); nodes.push(amb);
    const lfo = ctx.createOscillator(); lfo.frequency.value = 0.05; const lg = ctx.createGain(); lg.gain.value = 0.06; lfo.connect(lg); lg.connect(ag.gain); lfo.start(); nodes.push(lfo);
    const hum = ctx.createOscillator(); hum.type = "sine"; hum.frequency.value = 50; const hg = ctx.createGain(); hg.gain.value = 0.015; hum.connect(hg); hg.connect(g); hum.start(); nodes.push(hum);
    const midi = n => 440 * Math.pow(2, (n - 69) / 12);
    // Am9 - Fmaj7 - Cmaj7 - Em7 en arpegios
    const chords = [[57, 64, 67, 71, 72], [53, 60, 64, 67, 69], [48, 55, 59, 64, 67], [52, 59, 62, 67, 71]];
    const bpm = 72, beat = 60 / bpm; let bar = 0, next = now() + 0.5;
    const m = { gain: g, nodes };
    function schedule() {
      while (next < now() + 1.2) {
        const ch = chords[bar % 4], t = next;
        const order = [0, 2, 3, 4, 3, 2, 1, 2];
        order.forEach((k, i) => tone({ freq: midi(ch[k]), type: "triangle", t: t + i * beat / 2, a: 0.004, d: beat * 1.6, peak: 0.045, dest: g, send: 0.45, echo: 0.35 }));
        tone({ freq: midi(ch[0] - 24), type: "sine", t, a: 0.02, d: beat * 3.5, peak: 0.13, dest: g });
        if (bar % 2 === 1) noise({ t: t + beat * 2, a: 0.4, d: 1.2, peak: 0.03, f0: 900, f1: 300, q: 2, dest: g, send: 0.6 }); // coche que pasa
        next += beat * 4; bar++;
      }
    }
    schedule(); m.timer = setInterval(schedule, 400);
    return m;
  }
  // Panadería: radio vieja (filtro de banda) con un vals tranquilo
  function bakeryMusic() {
    const g = ctx.createGain(); g.gain.value = 0.0001; g.connect(musicBus); g.gain.setTargetAtTime(0.5, now(), 2);
    const nodes = [];
    const radio = ctx.createBiquadFilter(); radio.type = "bandpass"; radio.frequency.value = 1400; radio.Q.value = 0.9; radio.connect(g);
    const hiss = ctx.createBufferSource(); hiss.buffer = Sound.noise; hiss.loop = true; const hf = ctx.createBiquadFilter(); hf.type = "highpass"; hf.frequency.value = 4000; const hgain = ctx.createGain(); hgain.gain.value = 0.01; hiss.connect(hf); hf.connect(hgain); hgain.connect(g); hiss.start(); nodes.push(hiss);
    const hum = ctx.createOscillator(); hum.type = "sawtooth"; hum.frequency.value = 100; const hu = ctx.createGain(); hu.gain.value = 0.006; const huf = ctx.createBiquadFilter(); huf.type = "lowpass"; huf.frequency.value = 300; hum.connect(huf); huf.connect(hu); hu.connect(g); hum.start(); nodes.push(hum);
    const midi = n => 440 * Math.pow(2, (n - 69) / 12);
    const mel = [76, 74, 72, 74, 76, 76, 76, 0, 74, 74, 74, 0, 76, 79, 79, 0, 76, 74, 72, 74, 76, 76, 76, 76, 74, 74, 76, 74, 72, 0, 0, 0];
    const bass = [48, 43, 48, 43, 41, 43, 48, 48];
    const beat = 60 / 132; let i = 0, next = now() + 0.3;
    const m = { gain: g, nodes, radio };
    function schedule() {
      while (next < now() + 1) {
        const t = next, n = mel[i % mel.length];
        if (n) { tone({ freq: midi(n), type: "triangle", t, a: 0.02, d: beat * 0.9, peak: 0.07, dest: radio, detune: 6 }); tone({ freq: midi(n), type: "square", t, a: 0.02, d: beat * 0.8, peak: 0.015, dest: radio, detune: -8 }); }
        const b = i % 3;
        if (b === 0) tone({ freq: midi(bass[Math.floor(i / 3) % bass.length] - 12), type: "sine", t, a: 0.01, d: beat, peak: 0.16, dest: radio });
        else tone({ freq: midi(bass[Math.floor(i / 3) % bass.length] + 7), type: "triangle", t, a: 0.01, d: beat * 0.5, peak: 0.04, dest: radio });
        next += beat; i++;
      }
    }
    schedule(); m.timer = setInterval(schedule, 300);
    m.kill = () => { g.gain.setTargetAtTime(0.0001, now(), 0.05); };
    m.revive = () => { g.gain.setTargetAtTime(0.5, now(), 0.4); };
    return m;
  }
  // Tensión: dron grave disonante (para lo sobrenatural fuera del viaje)
  function eerieMusic() {
    const g = ctx.createGain(); g.gain.value = 0.0001; g.connect(musicBus); g.gain.setTargetAtTime(0.7, now(), 1.5);
    const nodes = [];
    const lp = ctx.createBiquadFilter(); lp.type = "lowpass"; lp.frequency.value = 700; lp.Q.value = 8; lp.connect(g);
    const rs = ctx.createGain(); rs.gain.value = 0.8; lp.connect(rs); rs.connect(reverb);
    [36.7, 38.9, 55, 73.4 * 1.06].forEach((f, i) => { const o = ctx.createOscillator(); o.type = i < 2 ? "sawtooth" : "sine"; o.frequency.value = f; const og = ctx.createGain(); og.gain.value = i < 2 ? 0.09 : 0.12; o.connect(og); og.connect(lp); o.start(); nodes.push(o); });
    const lfo = ctx.createOscillator(); lfo.frequency.value = 0.11; const lg = ctx.createGain(); lg.gain.value = 400; lfo.connect(lg); lg.connect(lp.frequency); lfo.start(); nodes.push(lfo);
    const m = { gain: g, nodes };
    m.timer = setInterval(() => { if (Math.random() < 0.3) tone({ freq: 1760 * Math.pow(2, [0, 1, 6, 7][Math.floor(Math.random() * 4)] / 12), type: "sine", d: 3, peak: 0.02, dest: g, send: 1, echo: 0.6 }); }, 900);
    return m;
  }
  // Final: el tema del título, más luminoso
  function finaleMusic() {
    const g = ctx.createGain(); g.gain.value = 0.0001; g.connect(musicBus); g.gain.setTargetAtTime(0.65, now(), 1.5);
    const nodes = [];
    const lp = ctx.createBiquadFilter(); lp.type = "lowpass"; lp.frequency.value = 2600; lp.connect(g);
    const midi = n => 440 * Math.pow(2, (n - 69) / 12);
    const chords = [[50, 57, 62, 66, 69], [47, 54, 59, 62, 66], [43, 50, 55, 59, 62], [45, 52, 57, 61, 64]];
    const beat = 60 / 84; let bar = 0, next = now() + 0.2;
    const m = { gain: g, nodes };
    function schedule() {
      while (next < now() + 1.4) {
        const ch = chords[bar % 4], t = next;
        ch.forEach((n, i) => tone({ freq: midi(n + 12), type: "sine", t: t + i * 0.03, a: 0.04, d: beat * 3.8, peak: 0.045, dest: lp, send: 0.5 }));
        for (let k = 0; k < 8; k++) tone({ freq: midi(ch[(k * 3) % 5] + 24), type: "triangle", t: t + k * beat / 2, a: 0.003, d: 0.5, peak: 0.03, dest: lp, send: 0.4, echo: 0.3 });
        tone({ freq: midi(ch[0] - 12), type: "sine", t, a: 0.01, d: beat * 3.8, peak: 0.16, dest: g });
        for (let b = 0; b < 4; b++) { if (b % 2 === 0) tone({ freq: 100, type: "sine", t: t + b * beat, a: 0.002, d: 0.25, peak: 0.2, glideTo: 40, dest: g }); else noise({ t: t + b * beat, a: 0.002, d: 0.14, peak: 0.06, f0: 2000, q: 0.8, dest: g }); }
        next += beat * 4; bar++;
      }
    }
    schedule(); m.timer = setInterval(schedule, 400);
    return m;
  }

  function play(name) {
    if (!ctx) return;
    stopMusic(2);
    const F = { trip: tripMusic, salon: salonMusic, title: titleMusic, street: streetMusic, bakery: bakeryMusic, eerie: eerieMusic, finale: finaleMusic }[name];
    music = F ? F() : null;
  }

  return {
    init, play, stop: stopMusic, vol, applyVolumes,
    sfx: (name, ...a) => { if (ctx && SFX[name]) { if (ctx.state === "suspended") ctx.resume(); SFX[name](...a); } },
    music: () => music,
    get ready() { return !!ctx; },
  };
})();
