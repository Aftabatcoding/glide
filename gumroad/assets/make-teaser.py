#!/usr/bin/env python3
"""Render the Glide 8-second product teaser (1920x1080, 30 fps, silent).

The teaser is an *illustration*, not app footage:

  0.0 - 4.6 s  Two cards receive identical wheel ticks. The left card scrolls in
               hard steps (plain macOS wheel behaviour); the right card glides
               with momentum (Glide). Caption: "same wheel. different feel."
  4.6 - 8.0 s  Crossfade to the brand cover: slow push-in, a soft light sweep,
               and the menu-bar status dot pulsing.

Outputs (next to this script):
    glide-teaser-16x9.mp4   H.264, yuv420p, faststart - social/YouTube/X
    glide-teaser-16x9.mov   same stream, MOV container - Gumroad video cover
    glide-teaser-poster.png 1920x1080 still from the end card

Usage:
    python gumroad/assets/make-teaser.py

Requires Pillow and imageio-ffmpeg (bundled ffmpeg with libx264).
"""

from __future__ import annotations

import importlib.util
import math
import random
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

import imageio_ffmpeg

HERE = Path(__file__).resolve().parent
W, H = 1920, 1080
FPS = 30
DURATION = 8.0
FRAMES = int(FPS * DURATION)
SCENE_A_END = 4.6

TEAL = (94, 234, 212)
BLUE = (110, 168, 255)


def load_make_images():
    spec = importlib.util.spec_from_file_location("make_images", HERE / "make-images.py")
    if spec is None or spec.loader is None:
        raise SystemExit("error: cannot load make-images.py next to this script")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


mi = load_make_images()

BG_TOP = mi.BG_TOP
BG_BOTTOM = mi.BG_BOTTOM
WHITE = mi.WHITE
MUTED = mi.MUTED
DIM = mi.DIM

# (time, delta points) - four wheel ticks and one quick flick
TICKS = [(0.90, 55.0), (1.25, 55.0), (1.60, 55.0), (1.95, 55.0), (2.75, 430.0)]


# ---------------------------------------------------------------- helpers

def clamp(value: float, low: float, high: float) -> float:
    return max(low, min(high, value))


def smoothstep(u: float) -> float:
    u = clamp(u, 0.0, 1.0)
    return u * u * (3.0 - 2.0 * u)


def ease_out_cubic(u: float) -> float:
    u = clamp(u, 0.0, 1.0)
    return 1.0 - (1.0 - u) ** 3


# ---------------------------------------------------------------- scene A

def build_background() -> Image.Image:
    return mi.gradient_background(W, H, [
        ((860, -380, 2060, 760), (52, 96, 255, 120), 200),
        ((1180, 520, 1900, 1180), (58, 190, 214, 60), 190),
        ((-260, 620, 560, 1240), (84, 78, 224, 64), 210),
    ])


def build_content(seed: int = 7):
    rng = random.Random(seed)
    rows = []
    y = 0
    while y < 1900:
        if rng.random() < 0.17:
            rows.append((y, 22, rng.randint(210, 430), 20, "head"))
            y += 46
        else:
            rows.append((y, 22, rng.randint(120, 520), 12, "body"))
            y += 27
    height = max(y + h for y, _, _, h, _ in rows) + 24
    return rows, height


CONTENT, CONTENT_HEIGHT = build_content()

CARD_W, CARD_H = 600, 660
GAP = 90
LEFT_X = (W - (2 * CARD_W + GAP)) // 2
RIGHT_X = LEFT_X + CARD_W + GAP
CARD_Y = 200
LEFT_BOX = (LEFT_X, CARD_Y, LEFT_X + CARD_W, CARD_Y + CARD_H)
RIGHT_BOX = (RIGHT_X, CARD_Y, RIGHT_X + CARD_W, CARD_Y + CARD_H)

VIEW_TOP_OFFSET = 86
VIEW_INSET = 26
VIEW_BOTTOM_INSET = 26
VIEW_H = CARD_H - VIEW_TOP_OFFSET - VIEW_BOTTOM_INSET
VIEW_W = CARD_W - 2 * VIEW_INSET
MAX_OFFSET = max(1.0, CONTENT_HEIGHT - VIEW_H)


def spring_offsets():
    """Simulate Glide-like momentum for the right card at 480 Hz."""
    dt = 1.0 / 480.0
    steps = int(DURATION / dt) + 2
    x = 0.0
    v = 0.0
    target = 0.0
    tick_index = 0
    samples = []
    stiffness = 140.0
    damping = 2.0 * 0.85 * math.sqrt(stiffness)
    for i in range(steps):
        t = i * dt
        while tick_index < len(TICKS) and TICKS[tick_index][0] <= t:
            target += TICKS[tick_index][1]
            tick_index += 1
        accel = stiffness * (target - x) - damping * v
        v += accel * dt
        x += v * dt
        if x < 0.0:
            x, v = 0.0, 0.0
        if x > MAX_OFFSET:
            x, v = MAX_OFFSET, 0.0
        samples.append((t, x))
    return samples


SPRING = spring_offsets()


def spring_at(t: float) -> float:
    index = int(t * 480.0)
    index = int(clamp(index, 0, len(SPRING) - 1))
    return SPRING[index][1]


def stepped_at(t: float) -> float:
    total = 0.0
    for when, delta in TICKS:
        if t >= when:
            total += delta
    return clamp(total, 0.0, MAX_OFFSET)


def draw_content(offset: float) -> Image.Image:
    layer = Image.new("RGBA", (VIEW_W, VIEW_H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    for y, x, w, h, kind in CONTENT:
        yy = y - offset
        if yy > VIEW_H or yy + h < 0:
            continue
        if kind == "head":
            draw.rounded_rectangle([x, yy, x + w, yy + h], radius=6, fill=(214, 226, 250, 190))
        else:
            draw.rounded_rectangle([x, yy, x + w, yy + h], radius=6, fill=(168, 188, 224, 88))
    return layer


def draw_card(canvas: Image.Image, box, offset: float, label: str, sub: str,
              accent, now: float) -> None:
    x0, y0, x1, y1 = box
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)

    draw.rounded_rectangle(box, radius=30, fill=(14, 24, 48, 205),
                           outline=(255, 255, 255, 34), width=2)

    label_font = mi.font("semibold", 20)
    sub_font = mi.font("regular", 16)
    mi.draw_tracked(draw, x0 + 30, y0 + 24, label, label_font, accent + (255,), tracking=2.0)
    draw.text((x0 + 30, y0 + 54), sub, font=sub_font, fill=DIM + (255,))

    # Input tick indicators: identical on both cards, the output differs.
    tick_w, gap = 3, 9
    total = len(TICKS) * tick_w + (len(TICKS) - 1) * gap
    tx = x1 - 30 - total
    for i, (when, _) in enumerate(TICKS):
        height = 26 if i == len(TICKS) - 1 else 16
        ty = y0 + 30 + (26 - height) // 2
        lit = 0.0 <= now - when < 0.20
        alpha = 235 if lit else 46
        draw.rounded_rectangle([tx, ty, tx + tick_w, ty + height], radius=1.5,
                               fill=(255, 255, 255, alpha))
        tx += tick_w + gap

    vx0, vy0 = x0 + VIEW_INSET, y0 + VIEW_TOP_OFFSET
    vx1, vy1 = x1 - VIEW_INSET, y0 + VIEW_TOP_OFFSET + VIEW_H
    content = draw_content(offset)
    mask = Image.new("L", (VIEW_W, VIEW_H), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, VIEW_W, VIEW_H], radius=18, fill=255)
    layer.paste(content, (vx0, vy0), mask)
    draw.rounded_rectangle([vx0, vy0, vx1, vy1], radius=18,
                           outline=(255, 255, 255, 26), width=1)

    # Scrollbar: stepped vs smooth is visible here too.
    track_x = vx1 - 10
    draw.rounded_rectangle([track_x - 2, vy0 + 8, track_x + 2, vy1 - 8], radius=2,
                           fill=(255, 255, 255, 22))
    thumb_h = max(36.0, (VIEW_H - 16) * (VIEW_H / CONTENT_HEIGHT))
    frac = offset / MAX_OFFSET
    thumb_y = vy0 + 8 + frac * ((VIEW_H - 16) - thumb_h)
    draw.rounded_rectangle([track_x - 3, thumb_y, track_x + 3, thumb_y + thumb_h],
                           radius=3, fill=accent + (200,))

    canvas.alpha_composite(layer)


def scene_a(t: float, background: Image.Image) -> Image.Image:
    frame = background.copy()

    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([RIGHT_X - 80, CARD_Y + CARD_H - 160, RIGHT_X + CARD_W + 80, CARD_Y + CARD_H + 140],
               fill=(58, 190, 214, 55))
    frame.alpha_composite(glow.filter(ImageFilter.GaussianBlur(70)))

    draw_card(frame, LEFT_BOX, stepped_at(t), "WITHOUT GLIDE", "stepped wheel input", MUTED, t)
    draw_card(frame, RIGHT_BOX, spring_at(t), "WITH GLIDE", "smooth momentum", TEAL, t)

    if t > 3.65:
        alpha = smoothstep((t - 3.65) / 0.5)
        caption = "same wheel. different feel."
        font = mi.font("semibold", 30)
        width = mi.tracked_width(caption, font, 0.4)
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        mi.draw_tracked(ImageDraw.Draw(layer), (W - width) / 2, 928, caption, font,
                        (200, 214, 240, int(235 * alpha)), tracking=0.4)
        frame.alpha_composite(layer)

    return frame


# ---------------------------------------------------------------- scene B

def build_cover() -> Image.Image:
    cover = mi.draw_cover().resize((W, H), Image.Resampling.LANCZOS)
    return cover.convert("RGBA")


COVER = build_cover()


def find_status_dot(cover: Image.Image):
    """Locate the teal status dot in the 'Glide ●' chip, in 1920x1080 coords."""
    pixels = cover.load()
    hits = []
    for y in range(930, 1030, 2):
        for x in range(1480, 1820, 2):
            r, g, b = pixels[x, y][:3]
            if abs(r - TEAL[0]) < 40 and abs(g - TEAL[1]) < 40 and abs(b - TEAL[2]) < 40:
                hits.append((x, y))
    if not hits:
        return (1690, 987)
    return (sum(x for x, _ in hits) // len(hits), sum(y for _, y in hits) // len(hits))


DOT = find_status_dot(COVER)

BAND_W = 460


def build_sweep_band() -> Image.Image:
    band = Image.new("RGBA", (BAND_W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(band)
    for x in range(BAND_W):
        alpha = int(9 * math.sin(math.pi * x / BAND_W) ** 2)
        draw.line([(x, 0), (x, H)], fill=(255, 255, 255, alpha), width=1)
    return band.filter(ImageFilter.GaussianBlur(30))


SWEEP = build_sweep_band()


def dot_glow(radius: float, alpha: int) -> Image.Image:
    size = int(radius * 4)
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    center = size / 2
    d.ellipse([center - radius, center - radius, center + radius, center + radius],
              fill=TEAL + (alpha,))
    return layer.filter(ImageFilter.GaussianBlur(radius * 0.7))


def cover_frame(t: float) -> Image.Image:
    u = clamp((t - SCENE_A_END) / (DURATION - SCENE_A_END), 0.0, 1.0)
    scale = 1.0 + 0.035 * ease_out_cubic(u * 1.5)
    cw, ch = int(W * scale), int(H * scale)
    img = COVER.resize((cw, ch), Image.Resampling.LANCZOS)
    left, top = (cw - W) // 2, (ch - H) // 2
    img = img.crop((left, top, left + W, top + H))

    # Soft light sweep across the end card.
    progress = smoothstep((t - 5.0) / 2.1)
    if 0.0 < progress < 1.0:
        sweep = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        x = int(-BAND_W + progress * (W + BAND_W))
        sweep.paste(SWEEP, (x, 0), SWEEP)
        img.alpha_composite(sweep)

    # Status dot breathing.
    phase = (t - SCENE_A_END) * 2.0 * math.pi / 1.6
    radius = 16.0 + 5.0 * math.sin(phase)
    alpha = int(70 + 35 * (0.5 + 0.5 * math.sin(phase)))
    glow = dot_glow(radius, alpha)
    img.alpha_composite(glow, (DOT[0] - glow.width // 2, DOT[1] - glow.height // 2))

    return img


# ---------------------------------------------------------------- frames

def compose_frame(t: float, background: Image.Image) -> Image.Image:
    if t < SCENE_A_END:
        frame = scene_a(t, background)
    else:
        # Dip through the background so text never crossfades over text:
        # scene A fades out first, then the cover fades in.
        fade_out = smoothstep((t - SCENE_A_END) / 0.35)
        fade_in = smoothstep((t - (SCENE_A_END + 0.30)) / 0.35)
        if fade_in < 1.0:
            base = background.copy()
            if fade_out < 1.0:
                lifted = scene_a(SCENE_A_END, background)
                base.paste(lifted, (0, -int(26 * fade_out)))
                base = Image.blend(background.convert("RGBA"), base, 1.0 - fade_out)
            frame = Image.blend(base, cover_frame(t), fade_in)
        else:
            frame = cover_frame(t)

    # Fade in from the background and out to it, so the clip loops cleanly.
    if t < 0.35:
        frame = Image.blend(background.convert("RGBA"), frame, smoothstep(t / 0.35))
    elif t > DURATION - 0.5:
        frame = Image.blend(frame, background.convert("RGBA"),
                            smoothstep((t - (DURATION - 0.5)) / 0.5))
    return frame


def main() -> None:
    background = build_background()

    mp4 = HERE / "glide-teaser-16x9.mp4"
    mov = HERE / "glide-teaser-16x9.mov"
    poster = HERE / "glide-teaser-poster.png"

    cover_frame(6.5).convert("RGB").save(poster, optimize=True)

    ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
    cmd = [
        ffmpeg, "-y", "-hide_banner", "-loglevel", "error",
        "-f", "rawvideo", "-vcodec", "rawvideo",
        "-s", f"{W}x{H}", "-pix_fmt", "rgb24", "-r", str(FPS),
        "-i", "-", "-an",
        "-c:v", "libx264", "-preset", "slow", "-crf", "18",
        "-pix_fmt", "yuv420p", "-movflags", "+faststart",
        str(mp4),
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stderr=subprocess.PIPE)
    assert proc.stdin is not None

    for index in range(FRAMES):
        t = index / FPS
        frame = compose_frame(t, background)
        proc.stdin.write(frame.convert("RGB").tobytes())
        if index % 30 == 0:
            print(f"frame {index:3d}/{FRAMES}  t={t:4.1f}s", flush=True)

    proc.stdin.close()
    stderr = proc.stderr.read().decode("utf-8", "replace") if proc.stderr else ""
    code = proc.wait()
    if code != 0:
        print(stderr, file=sys.stderr)
        raise SystemExit(f"error: ffmpeg exited with {code}")

    remux = [ffmpeg, "-y", "-hide_banner", "-loglevel", "error",
             "-i", str(mp4), "-c", "copy", "-f", "mov", str(mov)]
    result = subprocess.run(remux, capture_output=True, text=True)
    if result.returncode != 0:
        print(result.stderr, file=sys.stderr)
        raise SystemExit("error: could not remux MOV")

    for path in (mp4, mov, poster):
        print(f"wrote {path.name}  ({path.stat().st_size / 1024:.0f} KB)")


if __name__ == "__main__":
    main()
