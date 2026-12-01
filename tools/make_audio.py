"""Genera los efectos y las músicas del juego (WAV) por síntesis.

Es el mismo diseño de sonido que la versión web (WebAudio), pero renderizado
a archivos para Godot: python tools/make_audio.py -> game/assets/audio/*.wav
Todo es original y sintetizado aquí (sin muestras de terceros).
"""
import os
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, lfilter

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "audio")
rng = np.random.default_rng(7)


def t_(d):
    return np.arange(int(SR * d)) / SR


def env(n, a=0.01, d=None, curve=4.0):
    t = np.arange(n) / SR
    d = d or (n / SR - a)
    e = np.minimum(1, t / max(a, 1e-4)) * np.exp(-np.maximum(0, t - a) / max(d, 1e-4) * curve)
    return e


def osc(f, d, kind="sine", glide=None):
    t = t_(d)
    if glide:
        f = f * (glide / f) ** (t / d)
        ph = 2 * np.pi * np.cumsum(f) / SR
    else:
        ph = 2 * np.pi * f * t
    if kind == "sine":
        return np.sin(ph)
    if kind == "tri":
        return 2 / np.pi * np.arcsin(np.sin(ph))
    if kind == "saw":
        return 2 * ((ph / (2 * np.pi)) % 1) - 1
    if kind == "square":
        return np.sign(np.sin(ph))
    return np.sin(ph)


def noise(d):
    return rng.uniform(-1, 1, int(SR * d))


def filt(x, f, kind="low", q=1):
    if kind == "band":
        lo, hi = max(20, f / (1 + 0.5 / q)), min(SR / 2 - 100, f * (1 + 0.5 / q))
        b, a = butter(2, [lo / (SR / 2), hi / (SR / 2)], btype="band")
    else:
        b, a = butter(2, min(f, SR / 2 - 100) / (SR / 2), btype="low" if kind == "low" else "high")
    return lfilter(b, a, x)


def reverb(x, amount=0.3, length=1.6):
    n = int(SR * length)
    ir = rng.uniform(-1, 1, n) * np.exp(-np.arange(n) / SR * 4)
    wet = np.convolve(x, ir)[: len(x) + n] * 0.02
    out = np.zeros(len(wet))
    out[: len(x)] += x
    return out * (1 - amount) + wet * amount


def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[: len(p)] += p
    return out


def at(x, t):
    return np.concatenate([np.zeros(int(SR * t)), x])


def save(name, x, peak=0.8):
    x = np.asarray(x, dtype=np.float64)
    m = np.max(np.abs(x)) or 1
    x = x / m * peak
    os.makedirs(OUT, exist_ok=True)
    wavfile.write(os.path.join(OUT, name + ".wav"), SR, (x * 32767).astype(np.int16))


def tone(f, d, kind="sine", a=0.005, curve=4, glide=None):
    x = osc(f, d, kind, glide)
    return x * env(len(x), a, d, curve)


# ---- Efectos ---------------------------------------------------------------------
def sfx():
    save("click", mix(tone(880, 0.08, "tri"), at(tone(1320, 0.1) * 0.6, 0.03)), 0.35)
    save("select", reverb(mix(tone(660, 0.18, "tri"), at(tone(990, 0.25, "tri") * 0.8, 0.06)), 0.25), 0.45)
    for i, p in enumerate([0.7, 0.9, 1.0, 1.12, 1.28]):
        save("blip_%d" % i, tone(440 * p * 1.5, 0.05, "square", curve=3) * 0.5, 0.25)
    for i in range(4):
        save("step_%d" % i, filt(noise(0.09), 260 + i * 40, "band", 1.4) * env(int(SR * 0.09), 0.002, 0.07), 0.35)
    save("bell", reverb(mix(*[tone(f, 1.8, a=0.002, curve=3) / (i + 1) for i, f in enumerate([2093, 2637, 3136])], at(tone(2135, 1.3, a=0.002) * 0.5, 0.16)), 0.35), 0.4)
    save("buzz", mix(osc(100, 0.3, "saw") * 0.6, osc(200, 0.25, "square") * 0.25) * env(int(SR * 0.3), 0.01, 0.3, 2), 0.3)
    g = mix(osc(55, 0.7, "saw", 30) * env(int(SR * 0.7), 0.005, 0.7, 3), filt(noise(0.5), 1800, "band", 2) * env(int(SR * 0.5), 0.005, 0.5, 6) * 0.6)
    save("glitch", np.tanh(g * 3), 0.6)
    save("boom", reverb(mix(tone(70, 2.2, glide=28) * 1.0, filt(noise(1.5), 300) * env(int(SR * 1.5), 0.005, 1.5, 5) * 0.8), 0.4), 0.9)
    save("impact", reverb(mix(tone(90, 1.0, glide=40), filt(noise(0.4), 900) * env(int(SR * 0.4), 0.002, 0.4, 7)), 0.3), 0.8)
    sh = mix(*[at(tone(f, 1.6, a=0.02, curve=3) * 0.4, i * 0.07) for i, f in enumerate([1046, 1318, 1568, 2093, 2637, 3136])])
    save("shimmer", reverb(sh, 0.5, 2.5), 0.45)
    n = noise(1.4)
    save("whoosh", filt(n, 900, "band", 0.8) * np.sin(np.linspace(0, np.pi, len(n))) ** 2, 0.5)
    r = noise(8.0)
    rs = mix(filt(r, 1200, "band", 0.7) * np.linspace(0, 1, len(r)) ** 2, osc(80, 8, "saw", 320) * np.linspace(0, 1, int(SR * 8)) ** 3 * 0.25)
    save("riser", rs, 0.5)
    for i, f in enumerate([110, 131, 147]):
        v = mix(osc(f, 0.35, "saw") * 0.5, osc(f * 1.5, 0.35, "sine") * 0.4, osc(f * 0.5, 0.35) * 0.6)
        save("ente_%d" % i, reverb(filt(v, 900) * env(len(v), 0.04, 0.35, 3), 0.5, 2.0), 0.45)
    save("mission", reverb(mix(tone(523, 0.4, "square"), at(tone(659, 0.4, "square"), 0.12), at(tone(784, 0.8, "square"), 0.24), at(tone(1046, 1.0, "tri"), 0.36)) * 0.6, 0.3), 0.5)
    save("msg", mix(tone(1568, 0.09), at(tone(2093, 0.14), 0.08)), 0.35)
    save("msg_me", mix(tone(1046, 0.08), at(tone(784, 0.12), 0.07)), 0.3)
    save("item", reverb(mix(*[at(tone(f, 0.5, "tri"), i * 0.09) for i, f in enumerate([784, 988, 1175, 1568])]), 0.35), 0.5)
    hn = mix(osc(392, 0.34, "saw"), osc(494, 0.34, "saw"), at(mix(osc(392, 0.5, "saw"), osc(494, 0.5, "saw")), 0.42)) * 0.5
    save("horn", filt(hn, 2500), 0.4)
    cp = noise(3.0)
    save("car_pass", filt(cp, 600) * np.sin(np.linspace(0, np.pi, len(cp))) ** 3, 0.45)
    save("door", mix(filt(noise(0.3), 400) * env(int(SR * 0.3), 0.01, 0.3), tone(90, 0.3, "tri")), 0.5)
    save("page", filt(noise(0.2), 2500, "high") * env(int(SR * 0.2), 0.02, 0.2), 0.25)
    save("cat", tone(900, 0.35, "tri", glide=600) * 0.5, 0.3)


# ---- Músicas (bucles) ------------------------------------------------------------
def pad(freqs, d, bright=1200, lfo=0.15):
    t = t_(d)
    x = sum(osc(f, d, "saw") + osc(f * 1.005, d, "saw") for f in freqs) / (2 * len(freqs))
    x = filt(x, bright)
    return x * (0.75 + 0.25 * np.sin(2 * np.pi * lfo * t))


def loopify(x, fade=0.5):
    n = int(SR * fade)
    head, tail = x[:n].copy(), x[-n:].copy()
    k = np.linspace(0, 1, n)
    x = x[:-n].copy()
    x[:n] = head * k + tail * (1 - k)
    return x


def music():
    note = lambda m: 440 * 2 ** ((m - 69) / 12)
    # Título: pad mágico + arpegio lento
    d = 24.0
    chords = [[57, 60, 64, 67], [53, 57, 60, 64], [55, 59, 62, 66], [52, 55, 59, 62]]
    x = np.zeros(int(SR * d))
    for i, c in enumerate(chords):
        seg = pad([note(m) for m in c], 6.0, 1400) * env(int(SR * 6), 1.5, 6, 1.2)
        x[int(i * 6 * SR): int(i * 6 * SR) + len(seg)] += seg[: len(x) - int(i * 6 * SR)]
        for k in range(12):
            m = c[k % 4] + 12
            b = tone(note(m), 0.6, "tri", curve=5) * 0.25
            s = int((i * 6 + k * 0.5) * SR)
            x[s: s + len(b)] += b[: len(x) - s]
    save("music_title", loopify(reverb(x, 0.4, 3.0)), 0.6)
    # Viaje: dron hipnótico con pulso
    d = 16.0
    t = t_(d)
    x = pad([note(45), note(52), note(57)], d, 900, 0.25) + 0.3 * osc(note(33), d) * (0.5 + 0.5 * np.sin(2 * np.pi * 2 * t))
    x += 0.15 * filt(noise(d), 3000, "band", 3) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.125 * t))
    save("music_trip", loopify(reverb(x, 0.5, 3.0)), 0.6)
    # Salón: lo-fi cálido (acordes de séptima y bombo suave)
    d = 16.0
    x = np.zeros(int(SR * d))
    for i, c in enumerate([[50, 53, 57, 60], [55, 59, 62, 65], [48, 52, 55, 59], [53, 57, 60, 64]]):
        seg = pad([note(m) for m in c], 4.0, 1000) * env(int(SR * 4), 0.3, 4, 1.0) * 0.8
        s = int(i * 4 * SR); x[s: s + len(seg)] += seg[: len(x) - s]
    for k in range(int(d * 2)):
        s = int(k * 0.5 * SR)
        if k % 2 == 0:
            b = tone(55, 0.3, glide=40) * 0.6
        else:
            b = filt(noise(0.12), 3000, "high") * env(int(SR * 0.12), 0.002, 0.12) * 0.15
        x[s: s + len(b)] += b[: len(x) - s]
    save("music_salon", loopify(x), 0.5)
    # Calle: noche, bajo lento y campanitas lejanas
    d = 20.0
    t = t_(d)
    x = pad([note(41), note(48), note(56)], d, 700, 0.05) * 0.8 + 0.3 * osc(note(29), d) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.1 * t))
    for k, m in enumerate([72, 75, 79, 77, 72, 70]):
        b = tone(note(m), 2.0, "sine", curve=3) * 0.18
        s = int((1 + k * 3.1) * SR); x[s: s + len(b)] += b[: len(x) - s]
    x += 0.04 * filt(noise(d), 500)
    save("music_street", loopify(reverb(x, 0.45, 3.0)), 0.55)
    # Panadería: vals de caja de música
    d = 18.0
    x = np.zeros(int(SR * d))
    mel = [76, 79, 84, 83, 79, 76, 74, 77, 81, 79, 77, 74, 72, 76, 79, 77, 74, 71]
    for k, m in enumerate(mel):
        b = mix(tone(note(m), 1.2, "sine", a=0.002, curve=5) * 0.4, tone(note(m + 12), 0.6, "sine", a=0.002, curve=7) * 0.12)
        s = int(k * 1.0 * SR); x[s: s + len(b)] += b[: len(x) - s]
        if k % 3 == 0:
            bb = tone(note(m - 24), 1.0, "tri", curve=3) * 0.25
            x[s: s + len(bb)] += bb[: len(x) - s]
    save("music_bakery", loopify(reverb(x, 0.35, 2.0)), 0.5)
    # Inquietante (la luna-ojo)
    d = 16.0
    t = t_(d)
    x = pad([note(40), note(46), note(51)], d, 600, 0.07) + 0.4 * osc(note(28), d) + 0.2 * osc(note(63), d) * np.sin(2 * np.pi * 0.2 * t) ** 8
    save("music_eerie", loopify(reverb(x, 0.6, 4.0)), 0.6)
    # Final: épico y esperanzador
    d = 24.0
    x = np.zeros(int(SR * d))
    for i, c in enumerate([[48, 55, 60, 64], [45, 52, 57, 60], [41, 48, 53, 57], [43, 50, 55, 59]]):
        seg = pad([note(m) for m in c], 6.0, 2000) * env(int(SR * 6), 0.8, 6, 0.8)
        s = int(i * 6 * SR); x[s: s + len(seg)] += seg[: len(x) - s]
        b = tone(note(c[0] - 12), 6.0, "tri", curve=1.5) * 0.5
        x[s: s + len(b)] += b[: len(x) - s]
        for k in range(6):
            bb = tone(note(c[(k % 3) + 1] + 12), 0.9, "tri", curve=4) * 0.2
            ss = s + int(k * SR); x[ss: ss + len(bb)] += bb[: len(x) - ss]
    save("music_finale", loopify(reverb(x, 0.4, 3.0)), 0.6)


if __name__ == "__main__":
    sfx()
    music()
    print("audio listo en", os.path.abspath(OUT))
