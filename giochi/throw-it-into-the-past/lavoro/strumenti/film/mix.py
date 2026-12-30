# mix.py <cartella di shoot.cjs> <uscita senza estensione> <video 0|1> <titolo>: colore e scritte sopra il 3D, foglio JPG e mp4
import json, os, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont

d, out, video, title = sys.argv[1:5]
J = json.load(open(d + "/frames.json"))
G, picks = J["frames"], J["picks"]
def load(path):
    return np.asarray(Image.open(path).convert("RGB")).astype(np.float32) / 255
keys, k = [], None
for i in range(len(G)):  # le scritte valgono finché non cambiano
    k = i if os.path.exists(f"{d}/u{i:04d}.png") else k
    keys.append(k)
def frame(i):
    _, sat, con, bri, r, g, b = G[i]
    s = load(f"{d}/s{i:04d}.jpg") * np.array([r, g, b], np.float32)
    l = (s * [0.299, 0.587, 0.114]).sum(2, keepdims=True)
    s = np.clip((l + (s - l) * (1 + sat) - 0.5) * (1 + con) + 0.5 + bri, 0, 1)
    img = Image.fromarray((s * 255).astype(np.uint8)).convert("RGBA")
    if keys[i] is not None:
        img.alpha_composite(Image.open(f"{d}/u{keys[i]:04d}.png").convert("RGBA"))
    return img.convert("RGB")

times = np.array([g[0] for g in G])
w, h = frame(picks[0]).size
tw, th = 450, round(450 * h / w)
sheet = Image.new("RGB", (tw * 4, th * ((len(picks) + 3) // 4)), "white")
font = ImageFont.load_default(size=22)
for at, i in enumerate(picks):
    tile = frame(i).resize((tw, th), Image.LANCZOS)
    ImageDraw.Draw(tile).text((6, th - 28), f"{times[i]:.1f}s" + (f"  {title}" if at == 0 else ""), font=font, fill="white", stroke_width=3, stroke_fill="black")
    sheet.paste(tile, (at % 4 * tw, at // 4 * th))
sheet.save(out + ".jpg", quality=88)
print(out + ".jpg")

if video == "1":
    with open(d + "/list.txt", "w") as f:
        for i in range(len(G)):
            frame(i).save(f"{d}/f{i:04d}.jpg", quality=93)
            f.write(f"file 'f{i:04d}.jpg'\nduration {(times[i + 1] - times[i]) if i + 1 < len(G) else 1 / 30:.4f}\n")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-i", d + "/list.txt", "-vf", "fps=30", "-c:v", "libx264", "-crf", "20", "-pix_fmt", "yuv420p", "-movflags", "+faststart", out + ".mp4"], check=True)
    print(out + ".mp4")
