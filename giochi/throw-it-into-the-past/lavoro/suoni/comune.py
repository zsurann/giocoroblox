"""Strumenti comuni delle banche: note di FluidR3 GM (MIT) via fluidsynth, campioni CC0 (scarica.py), sintesi nostra.
Serve: apt install fluidsynth fluid-soundfont-gm; pip install numpy scipy. Cartella dei campioni in $CAMPIONI."""
import os, struct, subprocess, tempfile, wave
from pathlib import Path

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt, sosfiltfilt

SR = 44100
SF2 = "/usr/share/sounds/sf2/FluidR3_GM.sf2"
DL = Path(os.environ.get("CAMPIONI", "campioni"))
rng = np.random.default_rng(7)
# Programmi General MIDI
CELESTA, GLOCK, MUSICBOX, MARIMBA, XYLO, TUBULAR = 8, 9, 10, 12, 13, 14
BASS, HARP, PIZZ, TIMPANI, STRINGS, CHOIR, BRASS = 32, 46, 45, 47, 48, 52, 61
HORN, CLARINET, PICCOLO, FLUTE, PAD, WOOD, TAIKO, TOM, REVCYM = 60, 71, 72, 73, 89, 115, 116, 117, 119
DRUM = -1  # canale 10: cassa 36, piatto 49, sonagli 54, legnetti 76/77, triangolo 81, piatto sospeso 55


def n(sec):
    return int(round(sec * SR))


def pad(x, length):
    return np.pad(x, (0, max(0, length - len(x))))


def mix(*layers):
    """Somma strati: ognuno è un array, o (array, secondi di ritardo, guadagno)."""
    parts = [(l, 0, 1) if isinstance(l, np.ndarray) else (l[0], l[1], l[2] if len(l) > 2 else 1) for l in layers]
    out = np.zeros(max(n(at) + len(x) for x, at, _ in parts))
    for x, at, gain in parts:
        out[n(at) : n(at) + len(x)] += x * gain
    return out


def vlq(value):
    out = [value & 127]
    while value > 127:
        value >>= 7
        out.append(value & 127 | 128)
    return bytes(reversed(out))


def midi(parts, seconds, reverb=0.35):
    """parts: [(programma, [(inizio, nota, durata, forza)])]. Rende un file mono con FluidR3."""
    events, channel = [], 0
    for program, notes in parts:
        if program == DRUM:
            ch = 9
        else:
            ch = channel + (1 if channel >= 9 else 0)
            channel += 1
            events.append((0, 0, bytes([0xC0 | ch, program])))
        events.append((0, 0, bytes([0xB0 | ch, 91, int(127 * reverb)])))
        for at, note, dur, vel in notes:
            events.append((int(at * 960), 2, bytes([0x90 | ch, note, vel])))
            events.append((int((at + dur) * 960), 1, bytes([0x80 | ch, note, 0])))
    events.append((int(seconds * 960), 3, bytes([0xB0, 7, 100])))
    track, now = bytearray(), 0
    for tick, _, data in sorted(events, key=lambda e: e[:2]):
        track += vlq(tick - now) + data
        now = tick
    track += b"\x00\xff\x2f\x00"
    with tempfile.TemporaryDirectory() as tmp:
        mid, wav = Path(tmp, "a.mid"), Path(tmp, "a.wav")
        mid.write_bytes(b"MThd" + struct.pack(">IHHH", 6, 0, 1, 480) + b"MTrk" + struct.pack(">I", len(track)) + track)
        # 480 tick a quarto e 120 bpm predefiniti: 960 tick al secondo
        subprocess.run(["fluidsynth", "-ni", "-q", "-g", "0.6", "-r", str(SR), "-F", wav, SF2, mid], check=True, capture_output=True)
        x = read(wav)
    return pad(x, n(seconds))[: n(seconds)]


def notes(program, items, seconds, reverb=0.35):
    return midi([(program, items)], seconds, reverb)


def chime(program, pitches, step=0.0, dur=0.6, vel=100, seconds=None, reverb=0.4):
    items = [(i * step, p, dur, vel) for i, p in enumerate(pitches)]
    return notes(program, items, seconds or len(pitches) * step + dur + 0.6, reverb)


def read(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(path), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], check=True, capture_output=True).stdout
    return np.frombuffer(raw, np.float32).astype(float)


def sample(name, rate=1.0, start=0.0, seconds=None):
    """Un campione CC0: `name` è il percorso in $CAMPIONI (anche solo il nome del file). Taglia il silenzio, picco 1."""
    found = sorted(p for p in DL.rglob(Path(name).name) if str(p).endswith(name) and not p.name.startswith("._"))
    assert found, name
    x = read(found[0])
    loud = np.flatnonzero(np.abs(x) > np.abs(x).max() * 0.02)
    x = x[loud[0] :]
    if rate != 1.0:
        x = np.interp(np.arange(0, len(x) - 1, rate), np.arange(len(x)), x)
    x = x[n(start) : n(start + seconds) if seconds else None]
    return fade(x / (np.abs(x).max() + 1e-9), 0.002, min(0.04, len(x) / SR / 3))


def fade(x, head=0.003, tail=0.02):
    x = x.copy()
    a, b = max(1, min(n(head), len(x) // 2)), max(1, min(n(tail), len(x) // 2))
    x[:a] *= np.linspace(0, 1, a)
    x[-b:] *= np.linspace(1, 0, b)
    return x


def band(x, low=None, high=None, order=2):
    if low and high:
        return sosfilt(butter(order, [low, high], "band", fs=SR, output="sos"), x)
    if low:
        return sosfilt(butter(order, low, "high", fs=SR, output="sos"), x)
    return sosfilt(butter(order, high, "low", fs=SR, output="sos"), x)


def env(seconds, attack, decay):
    t = np.arange(n(seconds)) / SR
    return np.minimum(t / attack, 1) * np.exp(-t / decay) * np.minimum((seconds - t) / 0.02, 1)


def sine(f0, f1, seconds, attack=0.004, decay=0.2):
    f = f0 * (f1 / f0) ** np.linspace(0, 1, n(seconds))
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * env(seconds, attack, decay)


def sub(f0=110, f1=45, seconds=0.6, decay=0.22):
    """Il corpo basso, con le armoniche che si sentono anche dal telefono."""
    x = sine(f0, f1, seconds, 0.004, decay)
    return np.tanh(x * 2.2) * 0.75


def whoosh(seconds, f0, f1, peak=0.6, q=0.6):
    """Aria che passa: rumore dentro un filtro che si sposta."""
    size = n(seconds)
    noise = rng.normal(size=size)
    out = np.zeros(size)
    step, hop = 1024, 256
    window = np.hanning(step)
    freqs = np.fft.rfftfreq(step, 1 / SR)
    for at in range(0, size - step, hop):
        center = f0 * (f1 / f0) ** (at / size)
        shape = np.exp(-((np.log((freqs + 1) / center) / q) ** 2))
        out[at : at + step] += np.fft.irfft(np.fft.rfft(noise[at : at + step] * window) * shape) * window
    t = np.linspace(0, 1, size)
    shape = np.where(t < peak, (t / peak) ** 2, ((1 - t) / (1 - peak)) ** 1.5)
    out *= shape
    return out / np.abs(out).max()


PENTA = [0, 2, 4, 7, 9]


def glitter(seconds, count, low=84, high=103, gain=0.5, rise=False):
    """Scintille: campanelline sparse, intonate in do pentatonico."""
    pool = [p for p in range(low, high + 1) if p % 12 in PENTA]
    out = np.zeros(n(seconds))
    for i in range(count):
        at = (i + rng.uniform(0, 0.8)) / count * (seconds - 0.25)
        note = pool[int(i / count * (len(pool) - 1))] if rise else pool[rng.integers(len(pool))]
        f = 440 * 2 ** ((note - 69) / 12)
        x = sine(f, f, 0.22, 0.002, 0.05) + 0.25 * sine(f * 2.76, f * 2.76, 0.22, 0.002, 0.02)
        a = n(max(at, 0))
        end = min(len(out), a + len(x))
        out[a:end] += x[: end - a] * rng.uniform(0.4, 1) * gain
    return out


def room(x, seconds=0.9, wet=0.25, tail=True):
    """Coda di una stanza calda."""
    ir = rng.normal(size=n(seconds)) * np.exp(-np.arange(n(seconds)) / n(seconds) * 6)
    ir = band(ir, 200, 6000)
    ir /= np.sqrt(np.sum(ir**2))
    y = fftconvolve(x, ir) * wet * 0.5
    y[: len(x)] += x
    return y if tail else y[: len(x)]


def soften(x, dip=0.35):
    """Toglie asprezza fra 2 e 5 kHz."""
    return x - dip * sosfiltfilt(butter(2, [2200, 5000], "band", fs=SR, output="sos"), x)


def loudness(x):
    """Volume percepito (RMS della finestra di 200 ms più forte, pesata come l'orecchio), in dB."""
    y = band(band(x, 90), 1500) * 0.6 + band(x, 90)
    size = min(n(0.2), len(y))
    power = np.convolve(y**2, np.ones(size) / size, "valid")
    return 10 * np.log10(power.max() + 1e-12)


def master(x, target, ceiling=-1.6):
    """Porta al volume della categoria con un limitatore dolce: picco mai sopra `ceiling` dBFS."""
    x = fade(soften(band(x, 35)), 0.002, 0.012)
    x = x / (np.abs(x).max() + 1e-9)
    top = 10 ** (ceiling / 20)
    gain = 1.0
    for _ in range(12):
        y = np.tanh(x * gain / top) * top
        gain *= 10 ** ((target - loudness(y)) / 20)
        gain = min(gain, 1.7)  # oltre, il limitatore distorce i suoni brevi
    y = np.tanh(x * gain / top) * top
    keep = np.flatnonzero(np.abs(y) > 0.002)
    return fade(y[: keep[-1] + n(0.02)], 0.002, 0.02)


def save(x, path, quality=4):
    path = Path(path)
    with tempfile.TemporaryDirectory() as tmp:
        raw = Path(tmp, "a.wav")
        with wave.open(str(raw), "wb") as out:
            out.setparams((1 if x.ndim == 1 else 2, 2, SR, 0, "NONE", "NONE"))
            out.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-c:a", "libvorbis", "-q:a", str(quality), path], check=True)
    print(f"{path.name:14} {len(x) / SR:6.2f}s {path.stat().st_size // 1024:5} KB")
