"""L'ambiente: ambiente.py CARTELLA scrive i 18 letti (<zona>.ogg, 24 s senza stacco) e wild.ogg con wild.json.
Letto = tappeto d'accordo + aria o acqua + pochi suoni della zona. Campioni CC0, note FluidR3, aria sintetizzata."""
import json, sys, zlib
from pathlib import Path

from comune import *

LONG = 24.0


def wrap(x):
    """La coda oltre la fine rientra all'inizio: il giro non si sente."""
    out = np.zeros(n(LONG))
    for i in range(0, len(x), len(out)):
        part = x[i : i + len(out)]
        out[: len(part)] += part
    return out


def unit(x):
    return x / (np.sqrt(np.mean(x**2)) + 1e-9)


def wind(low, high, turns=3):
    """Aria periodica: rumore in banda (fatto in frequenza, quindi senza giuntura) che cresce e cala."""
    f = np.fft.rfftfreq(n(LONG), 1 / SR)
    shape = np.exp(-((np.log((f + 1) / np.sqrt(low * high)) / (np.log(high / low) / 2)) ** 2))
    x = np.fft.irfft(np.fft.rfft(comune.rng.normal(size=n(LONG))) * shape, n(LONG))
    t = np.arange(n(LONG)) / n(LONG)
    return x * (0.6 + 0.4 * np.sin(2 * np.pi * turns * t))


def flow(name, rate=1.0, high=3500):
    """Un campione lungo, ripetuto a dissolvenze incrociate fino a coprire il giro."""
    x = band(sample(name, rate), 90, high)
    half = len(x) // 2
    ramp = np.sin(np.linspace(0, np.pi / 2, half))
    piece = x[: 2 * half].copy()
    piece[:half] *= ramp
    piece[half:] *= ramp[::-1]
    out = np.zeros(n(LONG))
    count = max(1, round(len(out) / half))
    for i in range(count):
        np.add.at(out, (i * len(out) // count + np.arange(len(piece))) % len(out), piece)
    return out


def scatter(make, count, low=0.4):
    """Suoni brevi sparsi sul giro, anche a cavallo della giuntura."""
    out = np.zeros(n(LONG))
    for i in range(count):
        x = make(i)
        at = n((i + comune.rng.uniform(0, 0.7)) / count * LONG)
        np.add.at(out, (at + np.arange(len(x))) % len(out), x * comune.rng.uniform(low, 1))
    return out


def pads(chords, program=PAD, vel=58):
    step = LONG / len(chords)
    return wrap(midi([(program, [(i * step, p, step + 0.4, vel) for i, chord in enumerate(chords) for p in chord])], LONG + 4, 0.6))


def motif(program, pitches, seconds=2.0, gap=0.22, vel=62, high=3500):
    return lambda i: band(notes(program, [(k * gap, p, 0.4, vel) for k, p in enumerate(pitches[i % len(pitches)])], seconds, 0.6), high=high)


def hit(*names, rate=1.0, high=3500, seconds=1.2):
    return lambda i: band(sample(names[i % len(names)], rate * comune.rng.uniform(0.9, 1.1), 0, seconds), 80, high)


C3, F3, G3, A2, D3, E3 = [48, 55, 64], [53, 60, 69], [55, 62, 71], [45, 52, 60], [50, 57, 65], [52, 59, 67]
BIRD = "birds-isaiah658_0.ogg"


def bird(i):
    return band(sample(BIRD, 1.0, (i * 2.3) % 8, 1.4), 1200, 6000)


def bubble(i):
    return band(sample(f"bubble_0{i % 3 + 1}.ogg", 0.8 + 0.1 * (i % 4), 0, 0.6), 120, 3000)


# zona: [(strato, livello)] - il primo è il tappeto, gli altri la stanza e i dettagli
BEDS = {
    "plaza": lambda: [(wind(180, 700, 2), 0.7), (scatter(bird, 9), 0.6), (scatter(chirp, 5), 0.35), (pads([C3, F3], STRINGS, 26), 0.2)],
    "water": lambda: [(flow("loop_water_01.ogg", 1.0, 5000), 1.0), (flow("loop_bubbles_02.ogg", 1.0, 3000), 0.3), (wind(200, 800, 3), 0.15)],
    "portal": lambda: [(pads([C3, A2, F3, G3], STRINGS, 40), 0.9), (scatter(motif(HARP, [[60, 67, 72, 79], [65, 72, 76, 81]], 2.4, 0.18), 4), 0.45), (scatter(lambda i: clock(i), 12), 0.18)],
    "space": lambda: [(pads([C3, G3], STRINGS, 36), 1.0), (wind(90, 260, 2), 0.35), (scatter(motif(CELESTA, [[96], [91], [88]], 2.4, 0.4, 36, 2500), 6), 0.12)],
    "lava": lambda: [(wind(45, 200, 5), 1.0), (flow("water_boiling.ogg", 0.45, 800), 0.55), (scatter(hit("bfh1_rock_falling_01.ogg", "bfh1_rock_falling_03.ogg", rate=0.6, high=900), 4), 0.35)],
    "dino": lambda: [(wind(200, 900, 3), 0.55), (scatter(bird, 6), 0.45), (scatter(rustle_at, 7), 0.3), (scatter(lambda i: band(notes(TAIKO, [(0, 36, 0.3, 60)], 1.2), high=600), 3), 0.25)],
    "ice": lambda: [(pads([C3, E3, F3, C3], STRINGS, 40), 0.8), (wind(300, 1400, 4), 0.7), (scatter(motif(GLOCK, [[96, 91], [100], [93, 88]], 1.6, high=5000), 8), 0.35)],
    "atlantis": lambda: [(pads([C3, F3, A2, G3], CHOIR, 54), 1), (flow("loop_water_02.ogg", 0.6, 900), 0.8), (scatter(bubble, 12), 0.45), (scatter(motif(HARP, [[60, 67, 72, 76], [65, 69, 72, 77]]), 3), 0.5)],
    "pharaoh": lambda: [(pads([E3, F3, E3, D3], STRINGS, 40), 0.9), (wind(250, 1100), 0.45), (scatter(motif(CLARINET, [[64, 65, 68, 65], [68, 71, 68]], 2.2, 0.35, 50), 3), 0.5), (scatter(motif(HARP, [[52, 56, 59]]), 4), 0.45)],
    "viking": lambda: [(pads([D3, C3], STRINGS, 46), 0.9), (wind(120, 600, 4), 0.6), (scatter(motif(HORN, [[50, 57], [48, 55]], 2.4, 0.6, 55, 2000), 3), 0.55), (scatter(hit("wood_squeak_01.ogg", "wood_squeak_02.ogg", rate=0.7), 5), 0.2)],
    "castle": lambda: [(pads([C3, G3, A2, F3], STRINGS, 44), 0.9), (wind(150, 700), 0.35), (scatter(motif(TUBULAR, [[67], [72]], 2.4), 3), 0.35), (scatter(motif(HARP, [[60, 64, 67, 72], [57, 60, 64]]), 4), 0.5), (scatter(bird, 3), 0.3)],
    "samurai": lambda: [(pads([A2, E3], STRINGS, 36), 0.8), (wind(200, 900, 2), 0.45), (scatter(motif(HARP, [[69, 71, 72, 76], [77, 76, 72]], 2.4, 0.3), 5), 0.55),
                        (scatter(motif(FLUTE, [[81, 83], [76]], 2.4, 0.7, 48), 3), 0.4), (scatter(hit("wood_hit_03.ogg", rate=1.3, seconds=0.3), 4), 0.25)],
    "pirate": lambda: [(pads([C3, F3], STRINGS, 40), 0.6), (flow("loop_water_03.ogg", 0.8, 2500), 1.0), (wind(150, 600), 0.4), (scatter(hit("wood_squeak_01.ogg", "wood_squeak_02.ogg", rate=0.8), 7), 0.35),
                       (scatter(motif(CLARINET, [[67, 72, 76, 72], [65, 69, 67]], 2.0, 0.28, 52), 2), 0.4)],
    "grandpa": lambda: [(pads([C3, F3, G3, C3], STRINGS, 34), 0.6), (scatter(lambda i: clock(i), 32, 0.8), 0.5), (scatter(motif(MUSICBOX, [[76, 79, 84, 79], [77, 81, 84], [74, 79, 83]], 2.4, 0.4), 5), 0.6)],
    "neon": lambda: [(pads([C3, A2, F3, G3]), 1), (scatter(motif(MARIMBA, [[72, 76, 79, 84], [69, 72, 76, 81]], 1.2, 0.15), 8), 0.4), (wind(400, 1800, 6), 0.2), (scatter(motif(CELESTA, [[96, 91]]), 4), 0.25)],
    "robot": lambda: [(flow("machine_02.ogg", 0.5, 600), 0.7), (scatter(lambda i: clock(i), 14, 0.7), 0.25), (scatter(hit("wood_hit_02.ogg", "switch_002.ogg", high=2000, seconds=0.2), 9), 0.3), (wind(120, 400, 2), 0.3)],
    "mars": lambda: [(pads([A2, F3, D3, E3]), 0.9), (wind(100, 500, 3), 0.9), (scatter(motif(CELESTA, [[81, 88], [76]], 2.4, 0.5), 4), 0.35)],
    "end": lambda: [(pads([C3, A2, F3, G3], CHOIR, 46), 1), (wind(100, 400, 2), 0.4), (scatter(motif(TUBULAR, [[60], [67], [72]], 3.0), 4), 0.35), (scatter(lambda i: clock(i), 12, 1.0), 0.3)],
}


def clock(i):
    return band(sample(f"ticking clock - tick{i % 2 + 1}.wav", 0.8, 0, 0.15), 200, 3000)


def rustle(i):
    return room(band(sample(f"paper_0{i + 1}.ogg", 0.85, 0, 0.45), 250, 4500), 0.4, 0.15)


def rustle_at(i):
    return band(sample(f"paper_0{1 + i % 3}.ogg", 0.7, 0, 0.5), 300, 2500)


def chirp(i):
    return room(bird(i)[: n(0.3 + 0.1 * i)], 0.5, 0.2)


# nome: (volume in Roblox, ricetta)
WILD = {
    **{f"chirp{i + 1}": (0.4 if i < 2 else 0.36, (lambda i: lambda: chirp(i))(i)) for i in range(4)},
    **{f"rustle{i + 1}": (0.4, (lambda i: lambda: rustle(i))(i)) for i in range(3)},
    "creak1": (0.32, lambda: band(sample("wood_squeak_01.ogg", 0.8, 0, 0.6), 120, 3500)),
    "creak2": (0.32, lambda: band(sample("wood_squeak_02.ogg", 0.7, 0, 0.8), 120, 3500)),
    "flap": (0.45, lambda: mix(*[(band(sample(f"paper_0{1 + i % 3}.ogg", 0.6, 0, 0.09), 150, 2500), i * 0.11, 1 - i * 0.17) for i in range(5)])),
    "splash": (0.4, lambda: band(sample("splash_03.ogg", 1.0, 0, 0.45), 120, 4000)),
    "gust": (0.45, lambda: whoosh(1.3, 200, 900, 0.5)),
    "knock": (0.45, lambda: room(mix(sample("wood_hit_03.ogg", 0.9, 0, 0.12), (sample("wood_hit_03.ogg", 0.95, 0, 0.12), 0.16, 0.7)), 0.4, 0.15)),
}

import comune


def seed(name):
    comune.rng.bit_generator.state = np.random.default_rng(zlib.crc32(name.encode())).bit_generator.state


if __name__ == "__main__":
    folder = Path(sys.argv[1])
    (folder / "pezzi").mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or BEDS:
        seed(name)
        x = sum(unit(layer) * level for layer, level in BEDS[name]())
        x = unit(x) * 10 ** (-18 / 20)  # piano, sotto musica ed effetti
        x = np.tanh(x / 0.8) * 0.8
        save(x, folder / f"{name}.ogg", 1)
    gap = np.zeros(n(0.14))
    bank, regions, at = [gap], {}, n(0.14)
    for name, (volume, make) in WILD.items():
        seed(name)
        x = master(make(), -18)
        save(x, folder / "pezzi" / f"{name}.ogg", 5)
        regions[name] = [round(at / SR, 3), round((at + len(x)) / SR, 3), volume]
        bank += [x, gap]
        at += len(x) + len(gap)
    save(np.concatenate(bank), folder / "wild.ogg", 4)
    (folder / "wild.json").write_text(json.dumps(regions))
