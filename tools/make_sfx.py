#!/usr/bin/env python3
"""Membuat semua efek suara sementara dari nol (tanpa rekaman, tanpa musik).

Jalankan dari folder proyek: python3 tools/make_sfx.py
"""
import array, math, random, wave

SR = 32000
OUT = "assets/sfx/"
random.seed(7)


def silence(sec):
    return [0.0] * int(SR * sec)


def noise_band(sec, f0, f1, q=1.2):
    """Derau yang disaring band-pass; frekuensi tengah bergerak dari f0 ke f1."""
    n, low, band, out = int(SR * sec), 0.0, 0.0, []
    for i in range(n):
        f = f0 * (f1 / f0) ** (i / n)
        k = 2 * math.sin(math.pi * min(f, SR * 0.22) / SR)
        high = random.uniform(-1, 1) - low - band / q
        band += k * high
        low += k * band
        out.append(band)
    return out


def env(s, attack, decay_pow=2.0):
    n, a = len(s), max(1, int(attack * SR))
    return [v * (i / a if i < a else (1 - (i - a) / max(1, n - a)) ** decay_pow) for i, v in enumerate(s)]


def bell(s, peak, width):
    """Amplop lonceng: naik lalu turun di sekitar titik peak (0..1)."""
    n = len(s)
    return [v * math.exp(-(((i / n) - peak) / width) ** 2) for i, v in enumerate(s)]


def partials(sec, parts, bend=0.0):
    n, out = int(SR * sec), silence(sec)
    for f, amp, decay in parts:
        ph = random.uniform(0, 6.28)
        for i in range(n):
            t = i / SR
            out[i] += amp * math.exp(-t * decay) * math.sin(ph + 2 * math.pi * f * t * (1 + bend * t))
    return out


def mix(*tracks):
    out = [0.0] * max(len(t) for t, _, _ in tracks)
    out = [0.0] * max(int(at * SR) + len(t) for t, _, at in tracks)
    for t, g, at in tracks:
        o = int(at * SR)
        for i, v in enumerate(t):
            out[o + i] += v * g
    return out


def save(name, s, peak=0.85):
    m = max(abs(v) for v in s) or 1.0
    fade = min(200, len(s) // 4)
    s = [math.tanh(1.3 * v / m) / math.tanh(1.3) * peak for v in s]
    if not name.endswith("_loop"):
        for i in range(fade):
            s[-1 - i] *= i / fade
    with wave.open(OUT + name + ".wav", "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(SR)
        w.writeframes(array.array("h", [int(v * 32767) for v in s]).tobytes())


def clang(base, sec, bright):
    # Rasio tak-harmonis supaya terdengar seperti baja, bukan nada musik.
    ratios = [1, 1.47, 2.09, 2.56, 3.39, 4.17, 5.43, 6.79, 8.21]
    parts = [(base * r * random.uniform(0.97, 1.03), bright ** k, 7 + 3.2 * k) for k, r in enumerate(ratios)]
    return mix((partials(sec, parts), 1.0, 0), (env(noise_band(0.05, 6000, 3000), 0.0005, 3), 2.2, 0))


for i in range(8):
    save(f"baja_{i + 1}", clang(random.uniform(900, 1650), 0.55, 0.8))
for i in range(3):
    save(f"sempurna_{i + 1}", mix(
        (clang(random.uniform(1500, 1900), 1.1, 0.92), 1.0, 0),
        (env(noise_band(0.16, 160, 60, 2.0), 0.001, 2), 2.6, 0),
        (env(noise_band(0.5, 7000, 4200, 4), 0.002, 3), 0.7, 0)))
for i in range(3):
    save(f"ayun_ringan_{i + 1}", bell(noise_band(0.26, 700 + 120 * i, 2600 + 300 * i, 1.6), 0.45, 0.22), 0.5)
    save(f"tebas_{i + 1}", mix(
        (env(noise_band(0.20, 2600 + 300 * i, 700, 1.0), 0.002, 2.5), 1.0, 0),
        (env(noise_band(0.16, 220, 90, 2.0), 0.001, 2), 2.4, 0.005)))
    save(f"langkah_{i + 1}", mix(
        (env(noise_band(0.09, 900 + 150 * i, 380, 0.9), 0.002, 3), 1.0, 0),
        (env(noise_band(0.12, 140, 80, 2.0), 0.002, 2), 1.4, 0)), 0.45)
for i in range(2):
    save(f"ayun_berat_{i + 1}", bell(noise_band(0.42, 260 + 60 * i, 1500, 1.8), 0.5, 0.2), 0.75)
save("kain", bell(noise_band(0.34, 1500, 700, 0.7), 0.35, 0.25), 0.4)
save("terkena", mix((env(noise_band(0.28, 180, 60, 2.5), 0.001, 2), 3, 0), (env(noise_band(0.14, 1800, 500), 0.001, 3), 0.8, 0)))
save("jantung", mix((env(partials(0.16, [(58, 1, 12), (84, .4, 18)]), 0.008, 2), 1, 0),
                    (env(partials(0.16, [(50, 1, 14), (72, .3, 18)]), 0.008, 2), 0.7, 0.24)), 0.8)
save("napas", mix((bell(noise_band(0.42, 700, 1500, 1.4), 0.6, 0.25), 1, 0),
                  (bell(noise_band(0.42, 420, 900, 3), 0.6, 0.25), 0.8, 0)), 0.8)
save("kilau", mix((partials(0.5, [(5200, .5, 9), (7430, .4, 11), (3870, .3, 10)]), 0.7, 0),
                  (bell(noise_band(0.3, 3000, 7500, 3), 0.5, 0.25), 0.8, 0)), 0.55)
save("maut", mix((bell(partials(0.85, [(2150, 1, 0), (2267, .9, 0), (3391, .6, 0), (4810, .4, 0)], 0.35), 0.62, 0.3), 1.0, 0),
                 (bell(noise_band(0.85, 1800, 7000, 6), 0.7, 0.25), 1.3, 0)), 0.9)
save("cabut", mix((bell(noise_band(0.7, 2400, 6500, 5), 0.5, 0.28), 1.0, 0),
                  (partials(0.9, [(3100, .5, 5), (4480, .35, 6), (5950, .25, 7)]), 0.6, 0.42)), 0.7)
save("goyah", mix((clang(620, 1.0, 0.75), 1.0, 0), (env(noise_band(0.5, 200, 60, 2.5), 0.001, 2), 3, 0)))
save("jatuh", mix((env(noise_band(0.5, 150, 50, 2.5), 0.002, 2), 3, 0), (clang(1250, 0.7, 0.8), 0.35, 0.18)))


def wind(sec):
    """Angin gunung; ujungnya disilangkan supaya berulang tanpa jeda."""
    x = 1.5
    n, xn = int(sec * SR), int(x * SR)
    lo, mid, out, phase = 0.0, 0.0, [], [random.uniform(0, 6.28) for _ in range(5)]
    for i in range(n + xn):
        t = i / SR
        g = 0.55 + 0.22 * math.sin(0.39 * t + phase[0]) + 0.15 * math.sin(1.07 * t + phase[1]) + 0.08 * math.sin(2.3 * t + phase[2])
        w = random.uniform(-1, 1)
        lo += 0.018 * (w - lo)
        mid += (0.05 + 0.09 * g) * (w - mid)
        rustle = (w - mid) * max(0.0, g - 0.6) * 0.10
        out.append(lo * 2.2 * g + (mid - lo) * 0.55 * g * g + rustle)
    for i in range(xn):
        k = i / xn
        out[i] = out[i] * math.sqrt(k) + out[n + i] * math.sqrt(1 - k)
    return out[:n]


save("angin_loop", wind(14), 0.6)
print("selesai")
