#!/usr/bin/env python3
"""I suoni del gioco, sintetizzati da zero: nessun campione di altri. suoni.py CARTELLA [nome...] scrive un .ogg per suono.
Tutto è accordato in do maggiore pentatonico, così suoni che capitano insieme stanno bene."""
import subprocess, sys, wave
from pathlib import Path

import numpy as np
from scipy.signal import butter, fftconvolve, lfilter, sosfilt

SR = 44100
rng = np.random.default_rng(7)
NOTES = {n: i for i, n in enumerate("C C# D D# E F F# G G# A A# B".split())}


def hz(name):
    return 440 * 2 ** ((NOTES[name[:-1]] + 12 * int(name[-1]) - 57) / 12)


def time(seconds):
    return np.arange(int(seconds * SR)) / SR


def mix(*layers):
    """Ogni strato è (inizio in secondi, suono, volume, posizione da -1 a 1)."""
    length = max(int(at * SR) + len(sound) for at, sound, *_ in layers)
    out = np.zeros((length, 2))
    for at, sound, gain, *pan in layers:
        start, side = int(at * SR), (pan[0] if pan else 0)
        if sound.ndim == 1:
            angle = (side + 1) * np.pi / 4
            sound = np.stack([sound * np.cos(angle), sound * np.sin(angle)], 1) * 1.414
        out[start : start + len(sound)] += sound * gain
    return out


def struck(freq, partials, seconds, attack=0.002):
    """Un corpo colpito: ogni parziale (rapporto, forza, durata) suona e si spegne per conto suo."""
    t = time(seconds)
    out = sum(a * np.sin(2 * np.pi * freq * r * t + rng.uniform(0, 0.4)) * np.exp(-t / d) for r, a, d in partials if freq * r < 17000)
    return out * np.minimum(t / attack, 1) * np.minimum((seconds - t) / 0.03, 1)


def marimba(note, seconds=0.7):
    f = hz(note)
    body = struck(f, [(1, 1, 0.26), (3.93, 0.28, 0.08), (9.2, 0.07, 0.03)], seconds)
    t = time(seconds)
    return body + low(rng.normal(0, 1, len(t)), 2600) * np.exp(-t / 0.006) * 0.25


def glock(note, seconds=1.4, ring=1.0):
    return struck(hz(note), [(1, 1, 0.55 * ring), (2.756, 0.32, 0.26 * ring), (5.4, 0.1, 0.1 * ring), (2.003, 0.12, 0.4 * ring)], seconds)


def celesta(note, seconds=1.2):
    return struck(hz(note), [(1, 1, 0.42), (2, 0.35, 0.3), (4, 0.16, 0.16), (6.01, 0.05, 0.08)], seconds, 0.003)


def brass(notes, seconds, bright=2600, attack=0.05):
    """Ottoni morbidi: seghe appena scordate, il filtro si apre con il fiato."""
    t, out = time(seconds), 0
    for note in notes:
        for cents in (-7, 0, 7):
            f = hz(note) * 2 ** (cents / 1200) * (1 + 0.004 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(t / 0.4, 1))
            phase = np.cumsum(f) / SR + rng.uniform()
            out = out + sum(np.sin(2 * np.pi * k * phase) / k for k in range(1, 9))
    env = np.minimum(t / attack, 1) * np.clip((seconds - t) / (seconds * 0.45), 0, 1) ** 1.3
    dull, open_ = low(out, 700), low(out, bright)
    return (dull * (1 - env) + open_ * env) * env / len(notes) / 3


def low(x, f, order=2):
    return sosfilt(butter(order, min(f, SR * 0.45), fs=SR, output="sos"), x, axis=0)


def high(x, f, order=2):
    return sosfilt(butter(order, f, "high", fs=SR, output="sos"), x, axis=0)


def wind(seconds, curve, q=1.6, color=1.0):
    """Aria che passa: rumore in una banda che si sposta seguendo `curve` (frazione -> frequenza)."""
    n = int(seconds * SR)
    x, out, z, block = rng.normal(0, 1, n), np.zeros(n), np.zeros(2), 128
    for i in range(0, n, block):
        w = 2 * np.pi * curve(i / n) / SR
        alpha = np.sin(w) / (2 * q)
        a0 = 1 + alpha
        b, a = np.array([alpha, 0, -alpha]) / a0, np.array([1, -2 * np.cos(w) / a0, (1 - alpha) / a0])
        out[i : i + block], z = lfilter(b, a, x[i : i + block], zi=z)
    return out * color


def glide(seconds, f0, f1, bend=1.0):
    t = time(seconds)
    return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t * 6 * bend / seconds)) / SR)


def fade(x, attack, release, power=1.0):
    t = np.arange(len(x)) / SR
    total = len(x) / SR
    return x * np.minimum(t / attack, 1) ** power * np.clip((total - t) / release, 0, 1) ** power


def thud(f0, f1, seconds, decay):
    t = time(seconds)
    # saturato: le armoniche si sentono anche dall'altoparlante di un telefono, che sotto i 200 Hz è muto
    return np.tanh(3 * glide(seconds, f0, f1, 3) * np.exp(-t / decay)) * np.exp(-t / (decay * 2)) * np.minimum(t / 0.002, 1)


def room(x, seconds, wet, dark=5200):
    """Una sala: coda di rumore che si spegne e si scurisce, diversa a destra e a sinistra."""
    if x.ndim == 1:
        x = mix((0, x, 1))
    n = int(seconds * SR)
    t = np.arange(n) / SR
    tail = high(low(rng.normal(0, 1, (n, 2)), dark), 220) * np.exp(-t * 6.2 / seconds)[:, None]
    tail[: int(0.012 * SR)] = 0
    tail /= np.sqrt((tail**2).sum(0))
    out = np.concatenate([x, np.zeros((n, 2))])
    wetted = np.stack([fftconvolve(x[:, c], tail[:, c])[: len(out)] for c in (0, 1)], 1)
    out[: len(wetted)] += wetted * wet
    return out


def run(notes, voice, step, gain=0.8, rise=0.0, wide=0.5):
    count = len(notes)
    return [(i * step, voice(note), gain * (1 + rise * i / count), wide * np.sin(i * 1.9)) for i, note in enumerate(notes)]


def shimmer(seconds, count, notes="C7 D7 E7 G7 A7 C8 E8".split(), gain=0.3):
    return [(rng.uniform(0, 1) ** 1.4 * seconds, glock(rng.choice(notes), 0.7, 0.5), gain * rng.uniform(0.4, 1), rng.uniform(-0.8, 0.8)) for _ in range(count)]


def up(a, b):
    return lambda x: a * (b / a) ** x


def arc(a, b, c, top=0.45):
    return lambda x: a * (b / a) ** (x / top) if x < top else b * (c / b) ** ((x - top) / (1 - top))


SOUNDS = {
    # interfaccia
    "click": lambda: room(mix((0, marimba("E6", 0.18), 0.6), (0, thud(1150, 620, 0.09, 0.022), 0.5)), 0.18, 0.12),
    "nope": lambda: room(mix((0, marimba("E4", 0.3), 0.9), (0.11, marimba("C4", 0.45), 1.0), (0, thud(190, 120, 0.3, 0.06), 0.4)), 0.3, 0.15),
    "buy": lambda: room(mix((0, marimba("G5"), 0.5), (0.0, high(rng.normal(0, 1, 2600), 5200) * np.exp(-time(2600 / SR) / 0.012), 0.12), (0.07, glock("E7", 1.0, 0.8), 0.6, -0.2), (0.14, glock("C8", 1.2, 0.9), 0.65, 0.2), (0.07, marimba("C6"), 0.5)), 0.6, 0.22),
    "coin": lambda: room(mix((0, glock("B6", 0.12, 0.6), 0.55), (0.06, glock("E7", 0.8, 0.8), 0.7)), 0.4, 0.16),
    "pop": lambda: room(mix((0, fade(glide(0.13, 330, 980, -0.35 + 1), 0.004, 0.06), 0.8), (0.0, thud(420, 240, 0.12, 0.03), 0.4), (0.05, celesta("G6", 0.4), 0.22)), 0.25, 0.14),
    "tick": lambda: room(mix((0, struck(1650, [(1, 1, 0.018), (1.62, 0.6, 0.012), (2.9, 0.3, 0.007)], 0.12, 0.0008), 1), (0, thud(420, 330, 0.08, 0.015), 0.5)), 0.22, 0.14),
    # aria
    "swing": lambda: mix((0, fade(wind(0.42, arc(420, 2300, 700), 1.3), 0.13, 0.24, 1.5), 1, -0.25), (0.02, fade(wind(0.4, arc(700, 3600, 1100), 2.2), 0.14, 0.22, 1.6), 0.5, 0.35)),
    "zoom": lambda: room(mix((0, fade(wind(0.95, arc(260, 2600, 380, 0.4), 1.5), 0.3, 0.55, 1.6), 1, -0.4), (0.05, fade(wind(0.9, arc(420, 4200, 600, 0.38), 2.4), 0.28, 0.5, 1.7), 0.45, 0.5), (0.05, fade(glide(0.85, 190, 80), 0.2, 0.5), 0.13)), 0.7, 0.2),
    "tunnel": lambda: room(mix((0, fade(wind(4.2, arc(240, 1500, 420, 0.6), 1.1), 0.9, 1.4), 0.8, -0.4), (0, fade(wind(4.2, arc(500, 2900, 800, 0.6), 1.8), 1.1, 1.4), 0.35, 0.5), (0, fade(brass(["C3", "G3", "D4"], 4.2, 900, 1.2), 0.8, 1.6), 0.5), *[(0.35 + i * 0.16, celesta(n, 0.8), 0.1 + 0.006 * i, 0.7 * np.sin(i * 1.3)) for i, n in enumerate("C5 G5 D6 E6 C6 G6 E6 A6 D6 G6 C7 A6 E7 D7 G7 E7 C7 A6 G6 E6".split())]), 1.4, 0.3),
    "riser": lambda: room(mix((0, fade(wind(1.5, up(350, 5200), 1.5), 1.35, 0.07, 1.8), 0.75, -0.3), (0, fade(wind(1.5, up(600, 7800), 2.6), 1.35, 0.07, 2.2), 0.35, 0.4), *[(1.44 * (1 - (1 - i / 15) ** 1.7), celesta(n, 0.35), 0.1 + 0.022 * i, 0.5 * (-1) ** i) for i, n in enumerate("C5 D5 E5 G5 A5 C6 D6 E6 G6 A6 C7 D7 E7 G7 A7".split())]), 0.5, 0.2),
    # colpi
    "boom": lambda: room(mix((0, thud(210, 52, 1.5, 0.36), 0.9), (0, low(rng.normal(0, 1, SR // 2), 900) * np.exp(-time(0.5) / 0.08), 1.6), (0, thud(340, 90, 0.25, 0.04), 0.5)), 1.7, 0.5, 2600),
    "slam": lambda: room(mix((0, thud(260, 72, 0.6, 0.11), 0.8), (0, low(rng.normal(0, 1, SR // 4), 1500) * np.exp(-time(0.25) / 0.03), 0.7), (0, struck(310, [(1, 1, 0.07), (1.7, 0.5, 0.05), (2.6, 0.3, 0.03)], 0.4), 0.35)), 0.7, 0.26, 3000),
    "heart": lambda: room(mix((0, thud(190, 82, 0.35, 0.07), 1.1), (0.24, thud(160, 70, 0.4, 0.08), 0.85)), 0.6, 0.22, 1600),
    "crack": lambda: room(mix(*[(at, struck(rng.uniform(1300, 2700), [(1, 1, 0.012), (1.83, 0.7, 0.008), (3.1, 0.5, 0.005)], 0.08, 0.0005) + high(rng.normal(0, 1, int(0.08 * SR)), 1800) * np.exp(-time(0.08) / 0.005) * 0.8, g, p) for at, g, p in [(0, 1, 0), (0.035, 0.5, -0.4), (0.075, 0.75, 0.3), (0.13, 0.35, -0.2), (0.15, 0.5, 0.5)]], (0, thud(260, 130, 0.15, 0.03), 0.6)), 0.35, 0.16),
    "shatter": lambda: room(mix((0, high(rng.normal(0, 1, SR // 5), 3000) * np.exp(-time(0.2) / 0.03), 0.4), (0, thud(240, 80, 0.3, 0.06), 0.6), *[(rng.uniform(0, 1) ** 2.2 * 0.75, struck(rng.uniform(2100, 7600), [(1, 1, 0.12), (1.47, 0.6, 0.07), (2.31, 0.35, 0.04)], 0.5, 0.0006), rng.uniform(0.08, 0.3), rng.uniform(-0.9, 0.9)) for _ in range(46)]), 0.9, 0.24, 9000),
    "rubble": lambda: room(mix((0, thud(170, 60, 0.8, 0.12), 0.35), *[(rng.uniform(0, 1) ** 1.5 * 1.0, low(rng.normal(0, 1, int(0.12 * SR)), rng.uniform(500, 2400)) * np.exp(-time(int(0.12 * SR) / SR) / rng.uniform(0.012, 0.035)), rng.uniform(0.3, 1.0), rng.uniform(-0.8, 0.8)) for _ in range(34)]), 0.8, 0.22, 2200),
    # magia
    "era": lambda: room(mix((0, fade(wind(0.5, up(500, 3000), 1.6), 0.25, 0.25), 0.25), *run("C6 E6 G6".split(), celesta, 0.075, 0.6)), 0.9, 0.3),
    "sparkle": lambda: room(mix(*shimmer(0.7, 16), *run("E6 G6 C7".split(), glock, 0.06, 0.4)), 1.0, 0.34, 9000),
    "copy": lambda: room(mix((0, marimba("G5", 0.3), 0.8), (0.09, marimba("C6", 0.5), 0.9), (0.09, glock("G6", 0.7, 0.6), 0.35)), 0.4, 0.18),
    "found": lambda: room(mix(*run("G4 C5 E5 G5".split(), marimba, 0.09, 0.9, 0.3), *run("G5 C6 E6 G6".split(), glock, 0.09, 0.4, 0.4), (0.27, brass(["C4", "G4", "E5"], 1.0, 3000, 0.03), 0.8), (0.27, thud(130, 55, 0.4, 0.1), 0.6), *[(0.3 + at, *rest) for at, *rest in shimmer(0.5, 8, gain=0.2)]), 1.1, 0.28),
    "jackpot": lambda: room(mix(*run("C5 E5 G5 C6 E6 G6 C7".split(), marimba, 0.07, 0.7, 0.4), *run("C6 E6 G6 C7 E7 G7 C8".split(), glock, 0.07, 0.35, 0.4), (0.0, brass(["C4", "E4", "G4"], 0.4, 2600, 0.02), 0.7), (0.5, brass(["C3", "C4", "G4", "C5", "E5"], 1.9, 3600, 0.03), 1.3), (0.5, thud(150, 44, 0.9, 0.22), 1.0), (0.5, high(rng.normal(0, 1, int(1.6 * SR)), 5500) * np.exp(-time(1.6) / 0.42), 0.12), *[(0.55 + at, *rest) for at, *rest in shimmer(1.3, 26, gain=0.26)]), 1.7, 0.32),
    "bell": lambda: room(struck(hz("C5"), [(0.5, 0.7, 1.5), (1, 1, 1.1), (1.2, 0.45, 0.8), (1.5, 0.35, 0.7), (2, 0.6, 0.6), (2.67, 0.25, 0.35), (4.1, 0.12, 0.18)], 3.0, 0.003), 1.8, 0.3),
    "event": lambda: room(mix((0, brass(["C4", "G4"], 0.32, 2600, 0.03), 1.0), (0.3, brass(["C4", "G4"], 0.18, 2600, 0.02), 0.9), (0.46, brass(["C4", "G4", "C5", "E5"], 1.5, 3300, 0.04), 1.4), (0, thud(130, 65, 0.5, 0.14), 0.8), (0.46, thud(150, 48, 0.9, 0.24), 1.1), *run("C6 E6 G6 C7".split(), glock, 0.08, 0.25)), 1.6, 0.34),
}


def save(name, folder):
    x = SOUNDS[name]()
    x = high(x, 28)
    x = np.tanh(x / np.abs(x).max() * 1.25)
    loud = np.abs(x).max(1) > 0.0016
    x = x[: np.nonzero(loud)[0][-1] + 1]
    x = fade(x.T, 0.0005, 0.02).T if False else x * np.minimum((len(x) - np.arange(len(x))) / (0.02 * SR), 1)[:, None]
    x *= 0.84 / np.abs(x).max()
    raw = folder / f"{name}.wav"
    with wave.open(str(raw), "wb") as out:
        out.setnchannels(2), out.setsampwidth(2), out.setframerate(SR)
        out.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-c:a", "libvorbis", "-q:a", "6", folder / f"{name}.ogg"], check=True)
    print(f"{name:9} {len(x) / SR:.2f}s  forza {np.sqrt((x ** 2).mean()):.3f}")


if __name__ == "__main__":
    folder = Path(sys.argv[1])
    folder.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or SOUNDS:
        save(name, folder)
