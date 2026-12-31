"""La banca degli effetti: banca.py CARTELLA_USCITA [nome...] scrive un .wav per suono in CARTELLA/pezzi,
e senza nomi anche banca.ogg con regioni.json (da copiare in REGIONS di Sound.luau). Vedi PIANO.md e FONTI.md."""
import json, sys
from pathlib import Path

from comune import *

# volume percepito per categoria (dB, finestra di 200 ms)
TASTI, AZIONI, PREMI, EVENTI = -19, -16, -14, -12.5


def C(octave):
    return 12 * (octave + 1)  # nota MIDI del do


def tap(note, wood="click_002.ogg", rate=1.0, inst=MARIMBA, vel=80, length=0.16):
    """Tasto: legnetto CC0 + una nota tonda di marimba."""
    return mix((sample(wood, rate, 0, 0.08), 0, 0.35), (notes(inst, [(0, note, 0.07, vel)], length, 0.1), 0, 1.6))


def warm(note, gain=0.5, length=0.16):
    """Corpo caldo di legno, attacco morbido."""
    x = band(notes(MARIMBA, [(0, note, 0.08, 62)], length, 0.12), high=2500)
    return fade(x, 0.008, 0.03) * gain * 2


def two(a, b, inst=MARIMBA, step=0.06, wood="click_002.ogg", length=0.3):
    return mix((sample(wood, 1, 0, 0.07), 0, 0.3), (notes(inst, [(0, a, 0.08, 75), (step, b, 0.12, 88)], length, 0.15), 0, 1.6))


def pop(pitch=1.0):
    bubble = sine(280 * pitch, 900 * pitch, 0.09, 0.006, 0.05)
    return mix((bubble, 0, 0.9), (sample("plop_01.ogg", pitch, 0, 0.1), 0, 0.35), (notes(MARIMBA, [(0, C(5) + 7, 0.05, 55)], 0.14, 0), 0.01, 0.8))


def coin(a, b):
    """Moneta golosa: due campanellini + il tintinnio vero."""
    return mix(
        (notes(GLOCK, [(0, a, 0.08, 85), (0.065, b, 0.2, 100)], 0.42, 0.2), 0, 1.3),
        (notes(CELESTA, [(0.065, b - 12, 0.2, 80)], 0.42, 0.2), 0, 0.9),
        (sample("item_coins_01.ogg", 1.15, 0, 0.2), 0, 0.18),
    )


def whip(seconds, f0, f1, rate=1.0, swish="swish-4.wav"):
    f0, f1 = f0 * 0.8, f1 * 0.7  # aria più bassa e tonda, niente fischio
    return mix((whoosh(seconds, f0, f1, 0.65), 0, 0.8), (sample(swish, rate, 0, seconds), seconds * 0.3, 0.45))


def clockwork(seconds, count, curve=1.0, vel=80, low=3200):
    """Ingranaggio di legno: scatti che corrono (curve > 1 accelera, < 1 rallenta)."""
    items = [(seconds * (i / count) ** (1 / curve), 76 if i % 2 else 77, 0.03, vel) for i in range(count)]
    return band(notes(DRUM, items, seconds + 0.1, 0.05), 250, low)


def plop(pitch=1.0):
    return mix((sine(220 * pitch, 640 * pitch, 0.1, 0.008, 0.06), 0, 0.8), (sample("bubble_01.ogg", pitch, 0, 0.14), 0, 0.3))


def air(name, rate=1.0, seconds=None, high=4500):
    """Aria vera: un fruscio CC0, arrotondato."""
    return band(sample(name, rate, 0, seconds), 120, high)


def gliss(program, low, count, step, vel=80, seconds=None, down=False):
    items = [(i * step, low + PENTA[i % 5] + 12 * (i // 5), 0.25, vel) for i in range(count)]
    if down:
        items = [(i * step, items[-1 - i][1], 0.25, vel) for i in range(count)]
    return notes(program, items, seconds or count * step + 0.5, 0.3)


def boing(f=150, seconds=0.35, wobble=22):
    """Elastico di gomma."""
    t = np.arange(n(seconds)) / SR
    x = sine(f, f * 1.7, seconds, 0.006, seconds * 0.3) * (1 + 0.6 * np.sin(2 * np.pi * wobble * t))
    return band(np.tanh(x * 1.8) * 0.7, high=1600)


def fanfare(chord, top, seconds, step=0.09, big=1.0):
    """Arpeggio di campanelle che sale, poi l'accordo tenuto con ottoni e archi."""
    at = step * len(chord)
    return mix(
        (notes(CELESTA, [(i * step, p + 12, 0.3, 92) for i, p in enumerate(chord)] + [(at, top + 12, 1.0, 110)], seconds), 0, 1.0),
        (notes(GLOCK, [(at, top + 12, 0.8, 90)], seconds), 0, 0.5),
        (notes(TUBULAR, [(at, chord[0] + 12, 0.8, 72), (at + 0.22, chord[0] + 7, 0.6, 60)], seconds), 0, 0.45),
        (midi([(HARP, [(i * step, p, 0.5, 80) for i, p in enumerate(chord)]),
               (HORN, [(at, p, seconds - at - 0.6, int(70 * big)) for p in chord]),
               (STRINGS, [(at, p - 12, seconds - at - 0.6, 66) for p in chord])], seconds), 0, 0.9),
    )


def boom(seconds=1.2, depth=1.0):
    return mix(
        (sub(120, 38, seconds, 0.28), 0, 0.75 * depth),
        (notes(TIMPANI, [(0, C(2), 0.8, 112)], seconds), 0, 0.9 * depth),
        (notes(DRUM, [(0, 36, 0.3, 110), (0, 49, 1.0, 50)], seconds), 0, 0.5),
        (band(sample("bang_03.ogg", 0.8, 0, seconds), 90, 2000), 0, 0.3),
    )


CMAJ = [C(4), C(4) + 4, C(4) + 7, C(5)]


def birth(rank):
    """La nascita, per rarità 1..6: ogni gradino aggiunge uno strato, sale e dura di più."""
    seconds = [1.1, 1.4, 1.9, 2.5, 3.0, 3.8][rank - 1]
    root = C(4) + [0, 2, 4, 5, 7, 12][rank - 1]
    chord = [root - (root % 12) + p for p in ([0, 4, 7], [2, 7, 11], [4, 7, 12], [5, 9, 12, 17], [7, 11, 14, 19], [12, 16, 19, 24])[rank - 1]]
    layers = [(fanfare(chord, chord[-1] + 4 if rank in (3, 6) else chord[-1], seconds, 0.075, 0.7 + rank * 0.08), 0, 1)]
    layers.append((sub(130, 45, 0.5, 0.15), 0, 0.2 + rank * 0.07))
    if rank >= 2:
        layers.append((glitter(seconds, 6 + rank * 4, rise=True), 0.1, 0.22))
    if rank >= 3:
        layers.append((notes(DRUM, [(0, 55, 1.5, 55 + rank * 8)], seconds), len(chord) * 0.075, 0.6))
        layers.append((notes(TIMPANI, [(0, C(2) + (root % 12), 0.8, 100)], seconds), len(chord) * 0.075, 0.6))
    if rank == 4:
        layers.append((riser(0.5), 0, 0.3))
        layers.append((bell(), len(chord) * 0.075, 0.5))
    if rank >= 4:
        layers.append((notes(TUBULAR, [(0, root + 12, 1.5, 85)], seconds), len(chord) * 0.075, 0.45))
        layers.append((notes(BRASS, [(i * 0.12, p, 0.16, 84) for i, p in enumerate([root - 5, root, root + 4])], seconds), 0, 0.5))
    if rank >= 5:
        layers.append((notes(CHOIR, [(0.3, p, seconds - 1.0, 74) for p in chord], seconds), 0, 0.8))
        layers.append((sample("fw_03.ogg", 1.0, 0, 1.4), seconds * 0.45, 0.14))
    if rank == 6:
        layers.append((whoosh(0.9, 300, 5000, 0.95), 0, 0.2))
        layers.append((boom(2.0), len(chord) * 0.075, 0.5))
        layers.append((glitter(seconds - 1.4, 24, 88, 108), 1.3, 0.2))
    if rank >= 3:
        layers.append((clockwork(min(1.0, seconds * 0.4), 4 + rank * 2, 1.4, 75), 0, 0.45))
    return band(room(mix(*layers), 1.0, 0.2), high=7500)


def riser(seconds=1.08):
    """La carica a molla: ingranaggi di legno che accelerano, carillon, arpa e archi che salgono."""
    swell = notes(STRINGS, [(0, p, seconds, 80) for p in (C(3), C(3) + 7, C(4) + 4)], seconds, 0.3)[: n(seconds)]
    return room(mix(
        (clockwork(seconds * 0.93, 18, 1.8, 90, 2600), 0, 0.8),
        (gliss(HARP, C(3), 14, seconds / 14.5, 75, seconds), 0, 1.2),
        (gliss(MUSICBOX, C(4), 14, seconds / 14.5, 52, seconds), 0, 0.8),
        (swell * np.linspace(0.1, 1, len(swell)) ** 2, 0, 1.4),
        (air("swish-11.wav", 0.6, seconds * 0.6)[::-1], seconds * 0.45, 0.25),
    ), 0.6, 0.15, tail=False)


def heart():
    """Cuore a molla: "tu-tum" di gomma con lo scatto dell'orologio."""
    beat = mix((sub(110, 50, 0.32, 0.1), 0, 0.8), (boing(98, 0.2, 14), 0, 0.5), (warm(C(3), 1.0, 0.25), 0, 1), (clockwork(0.03, 2, 1, 75, 2500), 0, 0.7))
    return room(mix((beat, 0, 1), (beat, 0.23, 0.6)), 0.6, 0.2)


def bell():
    """Il rintocco caldo dell'orologio, in do."""
    return mix(
        (notes(TUBULAR, [(0, C(5), 0.9, 92)], 1.2, 0.35), 0, 1),
        (notes(CELESTA, [(0, C(5), 0.8, 70)], 1.2, 0.35), 0, 0.7),
        (notes(MUSICBOX, [(0.01, C(6) + 7, 0.6, 50)], 1.2, 0.35), 0, 0.4),
    )


def throw():
    """Il lancio: l'elastico che si tende, scatta (boing), il colpo basso, l'aria e le scintille in coda."""
    t = np.arange(n(0.5)) / SR
    boing = sine(130, 260, 0.5, 0.004, 0.14) * (1 + 0.8 * np.sin(2 * np.pi * np.cumsum(18 + 20 * t) / SR))
    boing = np.tanh(boing * 2) * 0.7
    stretch = sample("wood_squeak_02.ogg", 1.5, 0, 0.14)
    return room(mix(
        (stretch * np.linspace(0.2, 1, len(stretch)), 0, 0.4),
        (boing, 0.13, 0.75),
        (sample("spring_02.ogg", 0.8, 0, 0.35), 0.13, 0.22),
        (sub(150, 45, 0.55, 0.18), 0.13, 1.0),
        (notes(TOM, [(0, C(2), 0.3, 112)], 0.5, 0.1), 0.13, 0.9),
        (whoosh(0.8, 2200, 250, 0.2), 0.15, 0.6),
        (notes(HARP, [(i * 0.025, C(4) + PENTA[i % 5] + 12 * (i // 5), 0.3, 75) for i in range(10)], 0.7), 0.15, 0.8),
        (glitter(0.7, 8, 88, 103, rise=True), 0.3, 0.18),
    ), 0.6, 0.15)


def catch():
    """La presa: la corda che si stringe (cigolio veloce), lo schiocco morbido e un dlin di conferma."""
    rope = sample("rope-tension-08.wav", 1.0, 0, 0.35)
    return room(mix(
        (band(rope, high=3000), 0, 0.4),
        (clockwork(0.12, 4, 1.5, 65), 0, 0.5),
        (sample("wood_hit_07.ogg", 0.9, 0, 0.2), 0.14, 0.35),
        (sub(100, 50, 0.3, 0.12), 0.14, 0.4),
        (whoosh(0.16, 700, 2000, 0.85), 0, 0.3),
        (sample("impactwood08.mp3.flac", 0.8, 0, 0.25), 0.14, 0.4),
        (sub(140, 55, 0.3, 0.1), 0.14, 0.8),
        (notes(MARIMBA, [(0, C(4), 0.2, 105), (0.07, C(4) + 7, 0.3, 100), (0.14, C(5), 0.3, 90)], 0.7, 0.25), 0.15, 1.3),
        (notes(CELESTA, [(0.14, C(6), 0.4, 70)], 0.7, 0.3), 0.15, 0.6),
    ), 0.4, 0.12)


def burst():
    return mix(
        (pop(0.55), 0, 1.2),
        (sub(150, 50, 0.45, 0.13), 0, 0.8),
        (band(sample("bang_07.ogg", 1.3, 0, 0.35), 200, 4000), 0, 0.3),
        (glitter(0.7, 14, 84, 103), 0.04, 0.35),
        (notes(HARP, [(i * 0.025, p, 0.3, 80) for i, p in enumerate([C(5), C(5) + 4, C(5) + 7, C(6)])], 0.7), 0, 0.7),
    )


def slam():
    """Legno pieno che atterra: tondo, con un piccolo rimbalzo."""
    thud = band(sample("impactwood10.mp3.flac", 0.55, 0, 0.3), 60, 2200)
    return mix(
        (sub(140, 45, 0.55, 0.16), 0, 0.85),
        (thud, 0, 0.6),
        (thud[: n(0.12)], 0.17, 0.15),
        (notes(TOM, [(0, C(2) + 7, 0.3, 110)], 0.55, 0.2), 0, 0.9),
        (notes(MARIMBA, [(0, C(3), 0.3, 100)], 0.55, 0.2), 0, 0.8),
    )


def rumble(seconds):
    x = band(rng.normal(size=n(seconds)), 40, 140, 4)
    return x / np.abs(x).max() * env(seconds, 0.12, seconds * 0.45)


def rubble():
    """Crollo di legno e massi di cartone: botto basso, schiocchi caldi che rotolano."""
    hits = [(0, C(2), 1.0), (0.16, C(2) + 7, 0.6), (0.27, C(2) + 2, 0.8), (0.5, C(2) - 3, 0.7), (0.62, C(2) + 4, 0.4), (0.85, C(2), 0.45), (1.02, C(2) + 7, 0.25)]
    toms = notes(TOM, [(at, p, 0.25, int(60 + 55 * g)) for at, p, g in hits], 1.4, 0.3)
    cracks = [(band(sample(f"impactwood1{i}.mp3.flac", 0.8, 0, 0.18), 150, 3500), at + 0.03, g * 0.45) for i, (at, _, g) in enumerate(hits[:6])]
    return room(mix((sub(120, 45, 0.5, 0.16), 0, 0.9), (rumble(1.3), 0, 0.2), (toms, 0, 1.0), (clockwork(1.1, 9, 0.6, 70, 2800), 0.08, 0.5), *cracks), 0.5, 0.12)


def tunnel():
    """Il tunnel del tempo: folate che passano, arpa in su e in giu, ticchettio morbido, bolle."""
    pads = midi([(PAD, [(0, p, 1.5, 75) for p in (C(3), C(3) + 7, C(4) + 4)]), (STRINGS, [(0, C(2), 1.5, 80)])], 1.9)
    wind = [(air(f"swish-{i}.wav", 0.45, 0.8), at, g) for i, at, g in ((3, 0, 0.45), (7, 0.4, 0.55), (11, 0.85, 0.55), (13, 1.25, 0.4))]
    bubbles = [(plop(1.0 + 0.1 * i), 0.2 + 0.25 * i, 0.25) for i in range(6)]
    return room(mix((pads, 0, 0.9), (gliss(HARP, C(3), 16, 0.055, 75, 1.4), 0, 0.9), (gliss(CELESTA, C(5), 11, 0.07, 60, 1.3, down=True), 0.7, 0.7),
                    (clockwork(1.6, 16, 1.3, 65, 1800), 0, 0.45), *wind, *bubbles), 1.0, 0.2)


def shatter():
    return mix(
        (sample("bfh1_glass_breaking_02.ogg", 0.9, 0, 0.7), 0, 0.38),
        (sub(120, 48, 0.4, 0.12), 0, 0.6),
        (glitter(1.0, 24, 86, 108), 0, 0.45),
        (notes(CELESTA, [(i * 0.03, C(7) - d, 0.2, 80) for i, d in enumerate([0, 3, 5, 8, 12, 15])], 1.0), 0, 0.8),
    )


def arrive():
    """La capsula del tempo atterra: sibilo, tonfo di ottone e legno, un ingranaggio."""
    return room(mix(
        (whoosh(0.3, 1800, 300, 0.9), 0, 0.4),
        (slam(), 0.24, 1),
        (band(sample("metal_slam_01.ogg", 0.6, 0, 0.5), high=1800), 0.24, 0.12),
        (notes(TUBULAR, [(0, C(3) + 7, 0.6, 70)], 0.9, 0.3), 0.25, 0.5),
        (sample("ticking clock - tick1.wav", 1, 0, 0.1), 0.55, 0.4),
    ), 0.6, 0.15)


def grade():
    """Il grado che sale: il gioco lo suona sempre più alto (rintocco + colpo + scintille)."""
    return room(mix(
        (band(bell(), high=3500), 0, 0.6),
        (band(sample("impactwood08.mp3.flac", 0.8, 0, 0.2), high=2500), 0, 0.3),
        (warm(C(3), 0.9, 0.3), 0, 1),
        (notes(MARIMBA, [(i * 0.04, p, 0.3, 100) for i, p in enumerate([C(4), C(4) + 4, C(4) + 7, C(5)])], 0.8), 0, 1.2),
        (notes(HORN, [(0, p, 0.25, 75) for p in (C(4), C(4) + 4, C(4) + 7)], 0.8, 0.3), 0, 0.7),
        (sub(130, 55, 0.35, 0.1), 0, 0.7),
        (notes(TOM, [(0, C(2) + 7, 0.2, 100)], 0.5, 0.2), 0, 0.5),
        (glitter(0.7, 6, 84, 96, rise=True), 0.05, 0.18),
    ), 0.7, 0.15)


def hatch():
    return room(mix(
        (sample("wood_cracking_04.ogg", 1.0, 0, 0.3), 0, 0.5),
        (whoosh(0.55, 300, 3500, 0.35), 0.05, 0.45),
        (pop(0.7), 0.06, 0.6),
        (notes(HARP, [(i * 0.035, C(4) + PENTA[i % 5] + 12 * (i // 5), 0.4, 80) for i in range(11)], 1.1), 0.05, 1.0),
        (glitter(0.9, 16, 86, 105, rise=True), 0.15, 0.3),
    ), 0.7, 0.2)


def stop():
    """"Il tempo ha cambiato idea": marimba che scende rallentando, la molla si scarica, un toc nel silenzio."""
    walk = notes(MARIMBA, [(at, C(4) + d, 0.12, 95) for at, d in ((0, 12), (0.09, 9), (0.2, 7), (0.34, 4), (0.52, 0))], 0.8, 0.25)
    bass = notes(BASS, [(0.52, C(2), 0.2, 90)], 0.8, 0.2)
    return room(mix((walk, 0, 1.2), (clockwork(0.6, 11, 0.5, 85, 2400), 0, 0.7), (boing(90, 0.4, 11)[::-1], 0.1, 0.25), (bass, 0, 0.8),
                    (warm(C(3), 1.0, 0.25), 0.76, 1), (clockwork(0.02, 1, 1, 100, 2000), 0.76, 0.9)), 0.4, 0.12)


def rewind():
    """Il riavvolgimento, breve: lo stesso nastro al contrario, con ticchettio che corre."""
    seconds = 0.65
    tape = gliss(MARIMBA, C(4), 12, 0.048, 90, seconds, down=True)[: n(seconds)][::-1]
    harp = gliss(HARP, C(3), 12, 0.048, 70, seconds, down=True)[: n(seconds)][::-1]
    return mix((tape, 0, 1.1), (harp, 0, 0.9), (air("swish-7.wav", 0.7, seconds)[::-1], 0, 0.35), (clockwork(seconds * 0.9, 14, 1.7, 75, 2000), 0, 0.7))


def digit():
    return mix(pop(1.0), (notes(XYLO, [(0, C(5), 0.06, 80)], 0.18, 0.05), 0, 0.9), (sub(160, 90, 0.12, 0.04), 0, 0.4))


def digitlast():
    return room(band(mix(
        (slam(), 0, 1),
        (bell(), 0.01, 0.8),
        (notes(MARIMBA, [(0, p, 0.5, 100) for p in (C(3), C(4), C(4) + 4, C(4) + 7)], 1.1, 0.3), 0, 1.1),
        (clockwork(0.12, 3, 1, 90), 0, 0.5),
    ), high=4500), 0.8, 0.15)


def peg():
    """La tacca della ruota: un "toc" di legno tondo."""
    return band(mix((warm(C(4) + 7, 1.0, 0.09), 0, 1), (clockwork(0.02, 1, 1, 45, 2000), 0, 0.6)), high=2500)


def prize():
    return room(mix(
        (plop(1.0), 0, 1.0),
        (plop(1.5), 0.09, 0.6),
        (bell(), 0.26, 0.35),
        (clockwork(0.2, 5, 1.5, 80), 0, 0.6),
        (notes(CELESTA, [(i * 0.07, p, 0.25, 90) for i, p in enumerate([C(5), C(5) + 4, C(5) + 7, C(6)])], 0.9), 0.05, 1.1),
        (notes(MARIMBA, [(i * 0.07, p - 12, 0.2, 80) for i, p in enumerate([C(5), C(5) + 4, C(5) + 7, C(6)])], 0.9), 0.05, 1.1),
        (notes(TUBULAR, [(0, C(5), 0.7, 70)], 0.9, 0.3), 0.26, 0.5),
        (sample("item_coins_02.ogg", 1.1, 0, 0.5), 0.2, 0.18),
    ), 0.6, 0.15)


def halo():
    """Il rintocco dell'aureola dell'Owner: piccolo, caldo, di carillon."""
    return band(room(mix(
        (notes(MUSICBOX, [(0, C(5), 0.5, 55), (0.16, C(5) + 7, 0.8, 45)], 1.3), 0, 1.0),
        (notes(CELESTA, [(0, C(4) + 4, 1.0, 50), (0.16, C(5), 0.9, 42)], 1.3), 0, 1.0),
    ), 1.2, 0.3), high=2800)


def crown():
    """L'arrivo dell'Owner: l'aureola che scende e le ali che si aprono."""
    return room(mix(
        (notes(HARP, [(i * 0.05, C(4) + PENTA[i % 5] + 12 * (i // 5), 0.5, 70) for i in range(12)], 1.8), 0, 1),
        (notes(CHOIR, [(0.2, p, 0.9, 70) for p in (C(4), C(4) + 7, C(5) + 4)], 1.8), 0, 0.9),
        (halo(), 0.55, 0.7),
        (whoosh(0.8, 500, 1600, 0.5), 0.6, 0.2),
    ), 1.0, 0.25)


def chaos():
    """TIME CHAOS: il gran botto, campane in festa, orologi impazziti e molle."""
    bells = notes(TUBULAR, [(i * 0.15, p, 0.5, 100) for i, p in enumerate([C(5), C(4) + 7, C(5), C(5) + 4, C(5) + 7])], 2.0, 0.35)
    horns = notes(BRASS, [(at, p, d, 92) for at, d, p in ((0, 0.14, C(4)), (0.18, 0.14, C(4)), (0.36, 0.14, C(4)))] + [(0.6, C(4) + i, 1.0, 92) for i in (0, 4, 7, 12)], 2.0, 0.3)
    springs = [(boing(130 + 40 * i, 0.3, 20 + 4 * i), 0.25 + 0.28 * i, 0.3) for i in range(4)]
    return room(mix((boom(1.6), 0, 0.8), (bells, 0, 0.8), (horns, 0, 1.0), (clockwork(1.7, 30, 1.0, 85, 2800), 0, 0.6),
                    (gliss(XYLO, C(4), 12, 0.04, 70), 0.6, 0.6), *springs), 0.8, 0.18)


def jackpot():
    return room(mix(
        (fanfare([C(4), C(4) + 4, C(4) + 7, C(5), C(5) + 4], C(5) + 7, 1.8, 0.07), 0, 1),
        (sub(130, 50, 0.4, 0.12), 0.35, 0.4),
        (sample("item_coins_04.ogg", 1.0, 0, 0.8), 0.35, 0.18),
        (gliss(XYLO, C(4), 10, 0.05, 70), 0.3, 0.6),
        (gliss(MARIMBA, C(3), 10, 0.05, 80), 0.3, 0.6),
        (sample("item_coins_01.ogg", 1.2, 0, 0.6), 0.8, 0.14),
        (glitter(1.3, 16, rise=True), 0.3, 0.22),
        (boom(0.9), 0.35, 0.3),
        (clockwork(0.33, 8, 1.6, 90), 0, 0.7),
    ), 0.8, 0.18)


def event():
    """Un annuncio: tre campane da campanile allegro."""
    return room(mix(
        (notes(TUBULAR, [(0, C(4) + 7, 0.3, 90), (0.18, C(5), 0.3, 95), (0.36, C(5) + 4, 0.8, 105)], 1.3), 0, 1),
        (notes(HORN, [(0.36, p, 0.6, 72) for p in (C(4), C(4) + 4, C(4) + 7)], 1.3), 0, 0.8),
        (notes(GLOCK, [(0.36, C(6) + 4, 0.6, 80)], 1.3), 0, 0.5),
    ), 0.8, 0.2)


# nome: (categoria, volume in Roblox, ricetta)
BANK = {
    "click": (TASTI, 0.4, lambda: mix((tap(C(5) + 7), 0, 0.8), (warm(C(4) + 7), 0, 0.6))),
    "click2": (TASTI, 0.4, lambda: mix((tap(C(5) + 9, "click_003.ogg"), 0, 1), (notes(DRUM, [(0, 76, 0.03, 60)], 0.1, 0), 0, 0.45))),
    "click3": (TASTI, 0.4, lambda: tap(C(5) + 4)),
    "open": (TASTI, 0.4, lambda: two(C(5), C(5) + 7, step=0.055)),
    "close": (TASTI, 0.4, lambda: two(C(5) + 7, C(5), step=0.055)),
    "page": (TASTI, 0.4, lambda: mix((sample("paper_02.ogg", 1.3, 0, 0.14), 0, 0.25), (tap(C(5) + 2), 0.02, 1))),
    "switch": (TASTI - 1, 0.4, lambda: room(band(mix((warm(C(4) + 4, 0.9, 0.12), 0, 1), (warm(C(5) + 4, 0.7, 0.14), 0.07, 1), (clockwork(0.07, 2, 1, 45, 2500), 0, 0.5)), high=3500), 0.2, 0.15)),
    "action": (TASTI, 0.45, lambda: band(mix((two(C(4) + 7, C(5) + 4, step=0.04), 0, 1), (sub(170, 80, 0.14, 0.05), 0, 0.5), (plop(1.0), 0, 0.3)), high=4500)),
    "trade": (TASTI, 0.4, lambda: two(C(5) + 2, C(5) + 9, CELESTA, 0.08)),
    "gear": (TASTI, 0.4, lambda: mix((sample("switch_001.ogg", 0.8, 0, 0.12), 0, 0.45), (tap(C(4) + 7, "click_004.ogg"), 0.04, 1))),
    "bag": (TASTI, 0.4, lambda: band(mix((sample("impactwood12.mp3.flac", 0.8, 0, 0.12), 0, 0.25), (two(C(4) + 7, C(5), step=0.05), 0.02, 1), (plop(0.7), 0, 0.3)), high=4000)),
    "pet": (TASTI, 0.4, lambda: mix((sine(500, 800, 0.1, 0.01, 0.06), 0, 0.5), (tap(C(5) + 9), 0.07, 0.8))),
    "owner": (TASTI, 0.4, lambda: two(C(5) + 7, C(6), MUSICBOX, 0.07)),
    "focus": (TASTI - 4, 0.36, lambda: mix((warm(C(5), 0.5, 0.1), 0, 1), (clockwork(0.02, 1, 1, 40), 0, 0.5))),
    "nope": (AZIONI - 2, 0.45, lambda: mix((warm(C(4) + 4, 0.8, 0.14), 0, 1), (warm(C(4), 0.8, 0.2), 0.12, 1), (notes(BASS, [(0, C(2) + 4, 0.09, 80), (0.12, C(2), 0.15, 75)], 0.38, 0.1), 0, 0.6), (clockwork(0.02, 1, 1, 45), 0.12, 0.3))),
    "buy": (PREMI, 0.6, lambda: room(mix((coin(C(6), C(6) + 7), 0.08, 1), (sample("item_coins_03.ogg", 1.1, 0, 0.35), 0, 0.3),
                                         (notes(MARIMBA, [(0, C(4), 0.1, 90), (0.08, C(4) + 7, 0.2, 90)], 0.5), 0, 1.2)), 0.5, 0.12)),
    "swing": (AZIONI - 3, 0.6, lambda: room(mix((air("swish-4.wav", 1.0, 0.45, 7500), 0, 1.0), (band(whoosh(0.34, 660, 2310, 0.55, 0.35), 500, 6000), 0.02, 0.4), (boing(330, 0.16, 30), 0.02, 0.12), (clockwork(0.12, 4, 1.4, 40, 3000), 0, 0.3)), 0.3, 0.12)),
    "swing2": (AZIONI - 3, 0.6, lambda: room(mix((air("swish-6.wav", 1.15, 0.45, 7500), 0, 1.0), (band(whoosh(0.34, 784, 2744, 0.55, 0.35), 500, 6000), 0.02, 0.4), (boing(392, 0.16, 30), 0.02, 0.12), (clockwork(0.12, 4, 1.4, 40, 3000), 0, 0.3)), 0.3, 0.12)),
    "swing3": (AZIONI - 3, 0.6, lambda: room(mix((air("swish-9.wav", 0.9, 0.45, 7500), 0, 1.0), (band(whoosh(0.34, 524, 1834, 0.55, 0.35), 500, 6000), 0.02, 0.4), (boing(262, 0.16, 30), 0.02, 0.12), (clockwork(0.12, 4, 1.4, 40, 3000), 0, 0.3)), 0.3, 0.12)),
    "zoom": (AZIONI - 1, 0.65, lambda: room(mix((air("swish-11.wav", 0.55, 0.7)[::-1], 0, 0.5), (air("swish-7.wav", 0.6, 0.7), 0.3, 0.8), (sub(70, 130, 0.8, 0.5), 0.1, 0.35),
                                      (gliss(HARP, C(4), 11, 0.035, 75, 0.9), 0.05, 1.0), (notes(TUBULAR, [(0, C(5), 0.6, 65)], 0.8, 0.3), 0.38, 0.45), (clockwork(0.6, 13, 1.8, 80, 2600), 0, 0.7), (plop(0.8), 0.25, 0.3), (plop(1.1), 0.4, 0.25)), 0.8, 0.22)),
    "boom": (EVENTI, 0.85, lambda: room(boom(), 0.8, 0.2)),
    "tunnel": (EVENTI - 2, 0.6, tunnel),
    "era": (PREMI - 1, 0.45, lambda: room(mix((whoosh(0.4, 500, 2500, 0.7), 0, 0.25),
                                               (notes(CELESTA, [(i * 0.06, p, 0.25, 85) for i, p in enumerate([C(5), C(5) + 7, C(5) + 14, C(6) + 4])], 0.75), 0, 1.2),
                                               (notes(HARP, [(0, C(3), 0.5, 80), (0.06, C(4) + 7, 0.4, 70)], 0.75), 0, 0.9)), 0.7, 0.2)),
    "riser": (AZIONI, 0.55, riser),
    "copy": (AZIONI, 0.45, lambda: notes(MARIMBA, [(0, C(5) + 4, 0.1, 80), (0.09, C(5), 0.15, 70)], 0.36, 0.2)),
    "found": (PREMI, 0.65, lambda: room(mix((fanfare([C(4), C(4) + 7, C(5)], C(5) + 4, 1.2, 0.08), 0, 1), (notes(MARIMBA, [(i * 0.08, p, 0.2, 100) for i, p in enumerate([C(4), C(4) + 7, C(5), C(5) + 4])], 0.8), 0, 1.0), (warm(C(3), 0.8, 0.3), 0.24, 1)), 0.6, 0.15)),
    "jackpot": (EVENTI - 0.5, 0.7, jackpot),
    "sparkle": (PREMI - 3, 0.45, lambda: room(band(mix((plop(0.8), 0, 0.9), (plop(1.2), 0.09, 0.6), (plop(1.6), 0.17, 0.4), (warm(C(4), 0.8, 0.3), 0, 1),
                                                   (notes(CELESTA, [(i * 0.07, C(4) + p, 0.3, 80) for i, p in enumerate([0, 4, 7, 12, 16])], 0.8), 0.02, 1.2)), high=4500), 0.8, 0.22)),
    "slam": (EVENTI, 0.75, slam),
    "crack": (AZIONI, 0.8, lambda: room(band(mix((sample("wood_cracking_04.ogg", 0.7, 0, 0.3), 0.01, 0.3), (plop(0.7), 0.03, 0.9), (sub(150, 60, 0.3, 0.08), 0, 0.7),
                                        (warm(C(3) + 7, 1.0, 0.3), 0, 1), (warm(C(4) + 7, 0.8, 0.3), 0.05, 1), (clockwork(0.1, 3, 1, 70), 0, 0.5)), high=5000), 0.7, 0.25)),
    "shatter": (PREMI, 0.65, shatter),
    "heart": (AZIONI, 0.9, heart),
    "tick": (TASTI - 4, 0.45, lambda: room(mix((warm(C(4) + 7 + 0, 1.0, 0.09), 0, 1), (clockwork(0.02, 1, 1, 55, 3200), 0, 0.8), (clockwork(0.02, 1, 1, 35, 1800), 0.035, 0.5)), 0.2, 0.12)),
    "tick2": (TASTI - 4, 0.45, lambda: room(mix((warm(C(4) + 7 + -5, 1.0, 0.09), 0, 1), (clockwork(0.02, 1, 1, 55, 3200), 0, 0.8), (clockwork(0.02, 1, 1, 35, 1800), 0.035, 0.5)), 0.2, 0.12)),
    "tick3": (TASTI - 4, 0.45, lambda: room(mix((warm(C(4) + 7 + 2, 1.0, 0.09), 0, 1), (clockwork(0.02, 1, 1, 55, 3200), 0, 0.8), (clockwork(0.02, 1, 1, 35, 1800), 0.035, 0.5)), 0.2, 0.12)),
    "bell": (PREMI - 1, 0.5, lambda: room(bell(), 0.9, 0.2)),
    "rubble": (AZIONI, 0.8, rubble),
    "event": (PREMI, 0.7, lambda: room(mix((clockwork(0.34, 8, 1.6, 85), 0, 0.8), (event(), 0.3, 1)), 0.5, 0.1)),
    "coin": (PREMI - 4, 0.4, lambda: room(mix((notes(CELESTA, [(0, C(5) + 4, 0.08, 75), (0.07, C(5) + 9, 0.25, 90)], 0.45, 0.2), 0, 1.0), (warm(C(5) + 4, 0.6, 0.2), 0, 1), (warm(C(5) + 9, 0.6, 0.25), 0.07, 1)), 0.3, 0.1)),
    "coin2": (PREMI - 4, 0.4, lambda: room(mix((notes(CELESTA, [(0, C(5) + 2, 0.08, 75), (0.07, C(5) + 7, 0.25, 90)], 0.45, 0.2), 0, 1.0), (warm(C(5) + 2, 0.6, 0.2), 0, 1), (warm(C(5) + 7, 0.6, 0.25), 0.07, 1)), 0.3, 0.1)),
    "coin3": (PREMI - 4, 0.4, lambda: room(mix((notes(CELESTA, [(0, C(5) + 7, 0.08, 75), (0.07, C(6), 0.25, 90)], 0.45, 0.2), 0, 1.0), (warm(C(5) + 7, 0.6, 0.2), 0, 1), (warm(C(6), 0.6, 0.25), 0.07, 1)), 0.3, 0.1)),
    "pop": (TASTI, 0.55, lambda: pop(1.0)),
    "pop2": (TASTI, 0.55, lambda: mix((pop(1.12), 0, 0.7), (plop(1.0), 0, 0.9), (warm(C(5) + 2, 0.5, 0.14), 0, 1))),
    "pop3": (TASTI, 0.55, lambda: mix((pop(0.9), 0, 1), (plop(0.75), 0, 0.7))),
    "throw": (EVENTI - 1, 0.7, throw),
    "catch": (PREMI, 0.85, catch),
    "burst": (PREMI, 0.65, burst),
    "arrive": (EVENTI, 0.8, arrive),
    "grade": (EVENTI - 1, 0.7, grade),
    "hatch": (PREMI, 0.75, hatch),
    "stop": (AZIONI, 0.8, stop),
    "rewind": (AZIONI, 0.7, rewind),
    "digit": (AZIONI - 1, 0.6, digit),
    "digitlast": (EVENTI, 0.8, digitlast),
    **{f"birth{r}": (EVENTI - 3 + r * 0.6, 0.6 + r * 0.05, (lambda r: lambda: birth(r))(r)) for r in range(1, 7)},
    "peg": (TASTI, 0.5, peg),
    "prize": (PREMI, 0.65, prize),
    "halo": (AZIONI - 3, 0.4, halo),
    "crown": (AZIONI - 1, 0.5, crown),
    "chaos": (EVENTI, 0.85, chaos),
}


# troppo presenti alla ripetizione: attacco più morbido, meno acuti, un filo più piano
GENTLE = {"throw": 4500, "jackpot": 5000, "tunnel": 3500, "found": 4500, "halo": 2200, "stop": 3000}


def build(name):
    global rng
    import comune, zlib

    comune.rng.bit_generator.state = np.random.default_rng(zlib.crc32(name.encode())).bit_generator.state
    target, _, make = BANK[name]
    x = make()
    if name in GENTLE:
        x, target = fade(band(x, high=GENTLE[name]), 0.012, 0.02), target - 1.5
    return master(x, target)


if __name__ == "__main__":
    out = Path(sys.argv[1])
    (out / "pezzi").mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or BANK:
        x = build(name)
        save(x, out / "pezzi" / f"{name}.ogg", 6)
    if not sys.argv[2:]:
        gap = np.zeros(n(0.14))
        bank, regions, at = [gap], {}, n(0.14)
        for name, (_, volume, _) in BANK.items():
            x = build(name)
            regions[name] = [round(at / SR, 3), round((at + len(x)) / SR, 3), round(volume, 2)]
            bank += [x, gap]
            at += len(x) + len(gap)
        save(np.concatenate(bank), out / "banca.ogg", 4)
        (out / "regioni.json").write_text(json.dumps(regions))
