#!/usr/bin/env python3
"""I suoni dell'ambiente (src/client/Ambient.luau), sintetizzati da zero. ambiente.py CARTELLA scrive un .ogg mono per letto, la banca
wild.ogg con i suoni brevi e wild.json con le sue regioni. I letti sono fatti in frequenza, quindi periodici: il giro non si sente."""
import json, subprocess, sys, wave
from pathlib import Path

import numpy as np

SR = 32000
LONG = 14  # secondi di un letto
N = LONG * SR
T = np.arange(N) / SR
C = {"C2": 65.41, "G2": 98.0, "C3": 130.81, "E3": 164.81, "G3": 196.0, "C4": 261.63, "D4": 293.66, "E4": 329.63, "G4": 392.0,
     "A4": 440.0, "C5": 523.25, "D5": 587.33, "E5": 659.26, "G5": 783.99, "A5": 880.0, "C6": 1046.5, "E6": 1318.5, "G6": 1568.0}
rng = None


def unit(x):
    return x / (np.sqrt(np.mean(x**2)) + 1e-12)


def noise(center, width, tilt=0.0):
    """Rumore di banda che ricomincia da dove finisce."""
    f = np.fft.rfftfreq(N, 1 / SR)
    spec = np.exp(-(((f - center) / width) ** 2)) * np.exp(1j * rng.uniform(0, 2 * np.pi, len(f)))
    spec *= (np.maximum(f, 30) / 300) ** tilt
    spec[0] = 0
    return unit(np.fft.irfft(spec, N))


def swell(low=0.4, turns=(1, 2, 3, 5)):
    """Una lenta onda di volume tra `low` e 1, con un numero intero di giri."""
    x = sum(np.sin(2 * np.pi * k * T / LONG + rng.uniform(0, 6.28)) / k**0.5 for k in turns)
    x = (x - x.min()) / (x.max() - x.min())
    return low + (1 - low) * x


def tone(freq, wobble=0):
    """Una nota che chiude il giro: la frequenza si arrotonda a un numero intero di onde."""
    k = round(freq * LONG)
    return np.sin(2 * np.pi * k * T / LONG + wobble * np.sin(2 * np.pi * 2 * T / LONG) + rng.uniform(0, 6.28))


def chord(notes, low=0.25):
    return sum(tone(C[n]) * swell(low, (1, 2, 3)) for n in notes) / len(notes)


def scatter(count, make, gain=(0.3, 1.0)):
    """Suoni brevi sparsi a caso, anche a cavallo della giuntura."""
    out = np.zeros(N)
    for _ in range(count):
        x = make() * rng.uniform(*gain)
        at = rng.integers(N)
        np.add.at(out, (at + np.arange(len(x))) % N, x)
    return out


def ping(freq, seconds, decay, attack=0.004, bend=0.0):
    t = np.arange(int(seconds * SR)) / SR
    x = np.sin(2 * np.pi * np.cumsum(freq * (1 + bend * t / seconds)) / SR)
    return x * np.minimum(t / attack, 1) * np.exp(-t / decay) * np.minimum((seconds - t) / 0.02, 1)


def puff(center, width, seconds, decay, attack=0.004):
    n = int(seconds * SR)
    f = np.fft.rfftfreq(n, 1 / SR)
    spec = np.fft.rfft(rng.normal(size=n)) * np.exp(-(((f - center) / width) ** 2))
    t = np.arange(n) / SR
    x = np.fft.irfft(spec, n)
    return x / np.abs(x).max() * np.minimum(t / attack, 1) * np.exp(-t / decay) * np.minimum((seconds - t) / 0.02, 1)


def chirp(f0, f1, seconds, warble=0.0, rate=30):
    t = np.arange(int(seconds * SR)) / SR
    u = t / seconds
    f = f0 + (f1 - f0) * u + warble * np.sin(2 * np.pi * rate * t)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.sin(np.pi * u) ** 1.3


def line(*parts):
    """Suoni in fila: (inizio, suono, volume)."""
    out = np.zeros(max(int(at * SR) + len(x) for at, x, _ in parts))
    for at, x, gain in parts:
        out[int(at * SR) : int(at * SR) + len(x)] += x * gain
    return out


def wind(center=420, width=320, low=0.35):
    return noise(center, width) * swell(low)


def drop():
    f = rng.uniform(500, 1500)
    return ping(f, 0.16, 0.035, 0.002, 0.5)


def bird():
    f = rng.uniform(2300, 3600)
    one = chirp(f, f * rng.uniform(0.8, 1.25), rng.uniform(0.07, 0.14), 90)
    return line(*[(i * 0.17, one, 0.9**i) for i in range(rng.integers(1, 4))])


def bell(note, decay=1.1):
    return ping(C[note], 3.0, decay) + 0.25 * ping(C[note] * 2.76, 3.0, decay * 0.4)


def some(*notes):
    return lambda: bell(rng.choice(notes))


BEDS = {
    "plaza": lambda: wind() + 0.35 * noise(2600, 1500) * swell(0.2) + 0.5 * scatter(9, bird),
    "water": lambda: 0.8 * noise(1500, 1300) * swell(0.75) + 0.5 * noise(480, 260) * swell(0.6) + 0.55 * scatter(90, drop),
    "portal": lambda: 2.2 * chord(["C2", "G2", "C3", "G3"], 0.5) + 0.3 * noise(700, 300) * swell(0.2, (4, 6, 9)),
    "space": lambda: 1.8 * chord(["C3", "G3", "D4", "E4"]) + 0.25 * noise(250, 150) + 0.35 * scatter(6, some("C5", "G5", "E5")),
    "lava": lambda: 1.0 * noise(90, 70) * swell(0.5) + 0.5 * scatter(26, lambda: ping(rng.uniform(70, 160), 0.35, 0.09, 0.01, 0.9), (0.6, 2)) + 0.2 * scatter(60, lambda: puff(2800, 1500, 0.05, 0.01)),
    "dino": lambda: 0.6 * wind(500, 350) + 0.35 * noise(4300, 500) * swell(0.3, (3, 5, 8)) + 0.45 * scatter(5, lambda: chirp(900, 520, 0.4, 60, 18)) + 0.35 * scatter(12, drop),
    "ice": lambda: wind(700, 260, 0.2) + 0.5 * noise(1500, 220) * swell(0.0) + 0.25 * scatter(7, some("E6", "G6", "C6")),
    "atlantis": lambda: noise(200, 170) * swell(0.6) + 0.9 * scatter(45, lambda: ping(rng.uniform(260, 620), 0.22, 0.06, 0.01, 1.1)) + 0.9 * chord(["C3", "G3", "E4"]),
    "pharaoh": lambda: 0.9 * wind(900, 600, 0.15) + 0.3 * noise(3800, 1200) * swell(0.05) + 0.7 * chord(["C3", "G3"]),
    "viking": lambda: noise(420, 380) * swell(0.15, (2, 3)) + 0.4 * noise(1700, 900) * swell(0.05, (2, 3)) + 0.3 * scatter(3, lambda: puff(300, 60, 0.5, 0.2, 0.1)),
    "castle": lambda: 0.8 * wind(380, 260) + 0.4 * scatter(6, bird) + 0.5 * scatter(4, some("C5", "G4", "E5")),
    "samurai": lambda: 0.5 * wind(600, 400) + 0.5 * scatter(60, drop) + 0.5 * scatter(4, some("C5", "D5", "G5", "A5")) + 0.2 * scatter(4, bird),
    "pirate": lambda: 1.1 * noise(520, 480) * swell(0.12, (2, 3)) + 0.4 * noise(2400, 1500) * swell(0.05, (2, 3)) + 0.4 * scatter(4, lambda: chirp(1500, 1050, 0.35, 120, 14)),
    "grandpa": lambda: 0.7 * wind(450, 350) + 0.55 * scatter(12, bird) + 0.15 * noise(4600, 350) * swell(0.2, (5, 7, 9)),
    "neon": lambda: 1.5 * chord(["C2", "G2", "C3", "E3"], 0.5) + 0.35 * noise(350, 260) * swell(0.5) + 0.3 * scatter(9, lambda: ping(C[rng.choice(["C5", "E5", "G5"])], 0.3, 0.07)),
    "robot": lambda: 1.2 * chord(["C2", "C3", "G3"], 0.6) + 0.5 * scatter(14, lambda: puff(900, 300, 0.12, 0.025), (0.4, 1)) + 0.25 * scatter(8, lambda: chirp(C["C5"], C["G5"], 0.12)),
    "mars": lambda: wind(230, 150, 0.25) + 0.3 * noise(2100, 900) * swell(0.05) + 0.4 * chord(["C2", "G2"]),
    "end": lambda: 2.0 * chord(["C2", "G2", "G3", "D4"], 0.15) + 0.35 * scatter(5, some("C5", "D5", "G5")) + 0.2 * noise(160, 90),
}


def rustle(center, seconds, grains):
    return line(*[(rng.uniform(0, seconds * 0.7), puff(center * rng.uniform(0.7, 1.4), 1400, 0.09, 0.02), rng.uniform(0.3, 1)) for _ in range(grains)])


def creak(f, seconds):
    t = np.arange(int(seconds * SR)) / SR
    pulses = np.sin(2 * np.pi * np.cumsum(f * (1 + 0.35 * np.sin(np.pi * t / seconds))) / SR) ** 9
    body = np.sin(2 * np.pi * 620 * t) + 0.6 * np.sin(2 * np.pi * 1130 * t)
    return pulses * body * np.sin(np.pi * t / seconds)


WILD = {
    "chirp1": (0.4, lambda: line((0, chirp(2700, 3400, 0.11, 60), 1), (0.16, chirp(2700, 3500, 0.12, 60), 0.9))),
    "chirp2": (0.4, lambda: line((0, chirp(3300, 2400, 0.2, 140, 26), 1), (0.27, chirp(3000, 2300, 0.16, 120, 26), 0.6))),
    "chirp3": (0.36, lambda: line(*[(i * 0.085, chirp(3600 - i * 130, 3100 - i * 130, 0.06), 0.95**i) for i in range(6)])),
    "chirp4": (0.36, lambda: line((0, chirp(2100, 2150, 0.22, 20), 1), (0.3, chirp(2620, 2660, 0.26, 20), 0.8))),
    "rustle1": (0.4, lambda: rustle(3200, 0.45, 26)),
    "rustle2": (0.4, lambda: rustle(2400, 0.6, 30)),
    "rustle3": (0.4, lambda: rustle(4000, 0.35, 18)),
    "creak1": (0.32, lambda: creak(34, 0.55)),
    "creak2": (0.32, lambda: creak(26, 0.7)),
    "flap": (0.45, lambda: line(*[(i * 0.085, puff(700, 500, 0.08, 0.025, 0.012), 0.92**i) for i in range(7)])),
    "splash": (0.4, lambda: line((0, puff(1700, 1500, 0.3, 0.07), 1), *[(0.05 + i * 0.05, drop(), 0.5) for i in range(4)])),
    "gust": (0.45, lambda: np.pad(puff(520, 380, 1.3, 9, 0.5), (0, 1)) * np.sin(np.pi * np.linspace(0, 1, int(1.3 * SR) + 1))),
    "knock": (0.45, lambda: line((0, ping(196, 0.2, 0.04), 1), (0.11, ping(247, 0.2, 0.035), 0.7), (0, puff(1200, 700, 0.05, 0.01), 0.5))),
}


def save(x, path, quality):
    raw = path.with_suffix(".wav")
    with wave.open(str(raw), "wb") as out:
        out.setparams((1, 2, SR, 0, "NONE", "NONE"))
        out.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-c:a", "libvorbis", "-q:a", str(quality), path], check=True)
    raw.unlink()
    print(f"{path.name:14} {len(x) / SR:5.2f}s {path.stat().st_size // 1024:4} KB")


if __name__ == "__main__":
    folder = Path(sys.argv[1])
    folder.mkdir(parents=True, exist_ok=True)
    for index, (name, make) in enumerate(BEDS.items()):
        rng = np.random.default_rng(100 + index)
        x = make()
        x = np.tanh(unit(x) * 0.16 * 1.4) / 1.4  # piano e senza picchi
        jump, usual = abs(x[0] - x[-1]), np.abs(np.diff(x)).max()
        assert jump <= usual, f"{name}: il giro si sente"
        save(x, folder / f"{name}.ogg", 1)
    rng = np.random.default_rng(411)
    bank, regions, gap = [np.zeros(int(0.14 * SR))], {}, np.zeros(int(0.14 * SR))
    for name, (loud, make) in WILD.items():
        x = make()
        x = x / np.abs(x).max() * 0.8
        start = sum(map(len, bank)) / SR
        bank += [x, gap]
        regions[name] = [round(start, 3), round(start + len(x) / SR, 3), loud]
    save(np.concatenate(bank), folder / "wild.ogg", 4)
    (folder / "wild.json").write_text(json.dumps(regions))
