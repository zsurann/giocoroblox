#!/usr/bin/env python3
"""Le due musiche del gioco, scritte e suonate qui: musica.py CARTELLA. Girano in tondo senza stacco (la coda rientra all'inizio)."""
import subprocess, sys, wave
from pathlib import Path

import numpy as np

import suoni as s
from suoni import SR

DEGREES = {"C": "C E G", "G": "G B D", "Am": "A C E", "F": "F A C", "Em": "E G B", "Dm": "D F A"}


def pluck(note, seconds=0.45):
    """Archi pizzicati: tante armoniche che si spengono presto."""
    return s.struck(s.hz(note), [(k, 1 / k**1.15, 0.24 / k**0.55) for k in range(1, 11)], seconds, 0.003)


def bass(note, seconds=0.5):
    return s.low(s.struck(s.hz(note), [(1, 1, 0.34), (2, 0.5, 0.2), (3, 0.2, 0.1)], seconds, 0.004), 900)


def shaker(seconds=0.07, loud=1.0):
    n = int(seconds * SR)
    return s.fade(s.high(s.rng.normal(0, 1, n), 6500), 0.012, seconds * 0.7) * loud


def snap():
    return s.high(s.rng.normal(0, 1, SR // 8), 1500) * np.exp(-s.time(0.125) / 0.022) * 0.5 + s.struck(720, [(1, 1, 0.02), (1.5, 0.5, 0.015)], 0.125) * 0.4


def pad(chord, seconds):
    x = s.brass([f"{n}{3 if i else 3}" for i, n in enumerate(DEGREES[chord].split())] + [DEGREES[chord].split()[0] + "4"], seconds, 1100, 0.5)
    return s.fade(x, 0.4, 0.8)


def tune(line, voice, beat, gain, wide=0.2):
    """`line`: note e durate in ottavi, "E5:2 -:1 G5:1" (il trattino è una pausa)."""
    at, out = 0.0, []
    for i, word in enumerate(line.split()):
        note, length = word.split(":")
        if note != "-":
            out.append((at * beat / 2, voice(note), gain * (1.0 if at % 4 == 0 else 0.86), wide * np.sin(i)))
        at += float(length)
    return out, at


def loop(layers, seconds, wet, tail=1.6):
    x = s.room(s.mix(*layers), tail, wet, 6000)
    n = int(seconds * SR)
    out = np.zeros((n, 2))
    for start in range(0, len(x), n):
        piece = x[start : start + n]
        out[: len(piece)] += piece
    return out


def day():
    beat = 60 / 116
    chords = "C G Am F C G F G  Am Em F C Dm Am F G".split()
    layers, bar = [], beat * 4
    for index, chord in enumerate(chords):
        at, notes = index * bar, DEGREES[chord].split()
        root, third, fifth = notes
        for step, note in ((0, f"{root}2"), (3, f"{root}2"), (4, f"{fifth}2"), (6, f"{root}2")):
            layers.append((at + step * beat / 2, bass(note), 0.42))
        for step in (1, 3, 5, 7): # le corde in levare
            for note, side in ((f"{third}4", -0.35), (f"{fifth}4", 0.35)):
                layers.append((at + step * beat / 2, pluck(note, 0.3), 0.2, side))
        for step in range(8):
            layers.append((at + step * beat / 2, shaker(), 0.055 if step % 2 else 0.03, 0.4))
        for step in (2, 6):
            layers.append((at + step * beat / 2, snap(), 0.16, -0.1))
        layers.append((at, s.thud(120, 52, 0.3, 0.05), 0.24))
        layers.append((at + beat * 2, s.thud(120, 52, 0.3, 0.05), 0.2))
        if index >= 8:
            layers.append((at, pad(chord, bar + 0.6), 0.3))
    a = "E5:1 G5:1 C6:2 G5:1 E5:1 G5:2  D5:1 G5:1 B5:2 G5:1 D5:1 G5:2  C5:1 E5:1 A5:2 E5:1 C5:1 E5:2  A5:1 G5:1 F5:1 E5:1 D5:2 C5:2 "
    b = "E5:1 G5:1 C6:2 G5:1 E5:1 G5:2  D5:1 G5:1 B5:2 D6:1 B5:1 G5:2  A5:2 C6:1 A5:1 F5:2 A5:2  B5:1 A5:1 G5:1 A5:1 B5:2 -:2 "
    c = "C6:3 B5:1 A5:2 E5:2  G5:3 F5:1 E5:2 B4:2  F5:2 A5:2 C6:2 A5:2  G5:4 E5:2 -:2  F5:2 A5:1 F5:1 D5:2 F5:2  E5:2 A5:1 E5:1 C5:2 E5:2  F5:1 G5:1 A5:1 B5:1 C6:2 A5:2  B5:2 D6:2 G5:2 -:2"
    lead, length = tune(a + b + c, s.marimba, beat, 0.62)
    assert length == 128, length
    layers += lead
    up = c.replace("6:", "7:").replace("5:", "6:").replace("4:", "5:")
    high, _ = tune(up, lambda n: s.glock(n, 0.9, 0.7), beat, 0.16, 0.6)
    layers += [(at + 8 * bar, *rest) for at, *rest in high]
    return loop(layers, 16 * bar, 0.2)


def night():
    beat = 60 / 76
    chords, bar = "Am F C G Am F Dm G".split(), beat * 4
    layers = []
    for index, chord in enumerate(chords):
        at, (root, third, fifth) = index * bar, DEGREES[chord].split()
        layers.append((at, pad(chord, bar + 1.2), 0.62))
        layers.append((at, bass(f"{root}2", 1.4), 0.55))
        for step, note in enumerate([f"{root}4", f"{fifth}4", f"{third}5", f"{fifth}4", f"{root}5", f"{fifth}4", f"{third}5", f"{fifth}5"]):
            layers.append((at + step * beat / 2, s.celesta(note, 1.0), 0.2, 0.6 * np.sin(step * 2.1 + index)))
    line = "E5:4 A5:2 G5:2  F5:4 C5:4  E5:3 F5:1 G5:4  D5:6 -:2  E5:2 A5:2 C6:4  A5:3 G5:1 F5:4  D5:2 F5:2 A5:4  G5:4 B4:4"
    lead, length = tune(line, lambda n: s.glock(n, 1.8, 1.3), beat, 0.36)
    assert length == 64, length
    return loop(layers + lead, 8 * bar, 0.42, 2.6)


if __name__ == "__main__":
    folder = Path(sys.argv[1])
    for name, piece in {"giorno": day, "notte": night}.items():
        x = s.high(piece(), 30)
        x = np.tanh(x / np.abs(x).max() * 1.3)
        x *= 0.84 / np.abs(x).max()
        with wave.open(str(folder / f"{name}.wav"), "wb") as out:
            out.setnchannels(2), out.setsampwidth(2), out.setframerate(SR)
            out.writeframes((x * 32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", folder / f"{name}.wav", "-c:a", "libvorbis", "-q:a", "5", folder / f"{name}.ogg"], check=True)
        print(name, f"{len(x) / SR:.1f}s", f"forza {np.sqrt((x ** 2).mean()):.3f}")
