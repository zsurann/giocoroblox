"""Banca dei tre suoni CC0 di SFXMint. Legge sfxmint/*.wav, scrive sfxmint/banca.ogg e stampa i ritagli per Sound.luau."""
import pathlib, subprocess, wave, numpy as np

HERE = pathlib.Path(__file__).parent / "sfxmint"
PEAK = 10 ** (-3.17 / 20)  # lo stesso picco degli effetti di effects.py
# nome nel gioco, file, volume in Roblox (sonorità pari all'effetto sostituito), spinta della saturazione (0 = nessuna), secondi tolti in testa
CLIPS = [("throw", "throw-whoosh-02", 0.65, 0, 0.1), ("catch", "rope-tension-08", 0.93, 1.2, 0), ("burst", "impact-explosion-49", 0.6, 0, 0)]  # il lancio: il colmo cade con lo scatto del braccio

bank, sr = [], 44100
gap = np.zeros(int(0.14 * sr))
at = 0
for name, file, volume, drive, skip in CLIPS:
    with wave.open(str(HERE / f"{file}.wav")) as w:
        assert (w.getframerate(), w.getsampwidth()) == (sr, 2), file
        s = np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, w.getnchannels()).mean(1) / 32768
    n = sr // 100
    env = np.array([np.sqrt(np.mean(s[i : i + n] ** 2)) for i in range(0, len(s), n)])
    db = 20 * np.log10(env / env.max() + 1e-9)
    first = max(np.where(db > -30)[0][0] - 1, 0) * n
    last = (np.where(db > -40)[0][-1] + 7) * n
    s = s[first + int(skip * sr) : last].copy()
    fade = int((0.03 if skip else 0.005) * sr)
    s[:fade] *= np.linspace(0, 1, fade)
    tail = min(int(0.12 * sr), len(s))
    s[-tail:] *= np.cos(np.linspace(0, np.pi / 2, tail)) ** 2
    s /= abs(s).max()
    if drive:
        s = np.tanh(drive * s) / np.tanh(drive)
    s *= PEAK
    bank += [gap, s]
    start = at + len(gap)
    at = start + len(s)
    loud = max(np.sqrt(np.mean(s[i : i + sr // 10] ** 2)) for i in range(0, len(s), n))
    print(f"\t{name} = {{ {start / sr:.3f}, {at / sr:.3f}, {volume} }}, -- sonorità {20 * np.log10(loud * volume):.1f} dB")

raw = HERE / "banca.wav"
with wave.open(str(raw), "wb") as w:
    w.setparams((1, 2, sr, 0, "NONE", "NONE"))
    w.writeframes((np.concatenate(bank + [gap]) * 32767).astype("<i2").tobytes())
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-c:a", "libvorbis", "-q:a", "6", HERE / "banca.ogg"], check=True)
raw.unlink()
