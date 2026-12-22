#!/usr/bin/env python3
"""Generate Gumroad cover + thumbnail artwork for Glide.

Usage:
    python gumroad/assets/make-images.py

Requires Pillow (tested with Pillow 13). Uses Segoe UI fonts on Windows,
Helvetica/DejaVu fallbacks on macOS/Linux. Edit the constants below and re-run
to tweak the artwork; files are written next to this script:
    cover-2560x1440.png, cover-1280x720.png
    thumbnail-1024x1024.png, thumbnail-600x600.png
"""

from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent

FONT_CANDIDATES = {
    "black": [
        "C:/Windows/Fonts/seguibl.ttf",
        "/System/Library/Fonts/Supplemental/Arial Black.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ],
    "bold": [
        "C:/Windows/Fonts/segoeuib.ttf",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ],
    "semibold": [
        "C:/Windows/Fonts/seguisb.ttf",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ],
    "regular": [
        "C:/Windows/Fonts/segoeui.ttf",
        "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ],
}

# Palette
BG_TOP = (6, 10, 22)
BG_BOTTOM = (12, 20, 46)
WHITE = (255, 255, 255)
SOFT_WHITE = (226, 236, 255)
MUTED = (159, 178, 212)
DIM = (111, 134, 174)

ACCENT = [(94, 234, 212), (110, 168, 255), (167, 139, 250)]
PILL_FILL = (86, 124, 255, 44)
PILL_LINE = (140, 172, 255, 120)
CHIP_FILL = (255, 255, 255, 16)
CHIP_LINE = (255, 255, 255, 46)


def font(kind: str, size: int) -> ImageFont.FreeTypeFont:
    for path in FONT_CANDIDATES[kind]:
        if Path(path).exists():
            return ImageFont.truetype(path, size)
    return ImageFont.load_default(size)


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def ramp(colors, t):
    t = max(0.0, min(1.0, t))
    seg = t * (len(colors) - 1)
    i = min(int(seg), len(colors) - 2)
    return lerp(colors[i], colors[i + 1], seg - i)


def gradient_background(width: int, height: int, glows):
    img = Image.new("RGBA", (width, height), BG_TOP + (255,))
    draw = ImageDraw.Draw(img)
    for y in range(height):
        draw.line([(0, y), (width, y)], fill=lerp(BG_TOP, BG_BOTTOM, y / max(1, height - 1)) + (255,))
    for box, color, blur in glows:
        layer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        ImageDraw.Draw(layer).ellipse(box, fill=color)
        layer = layer.filter(ImageFilter.GaussianBlur(blur))
        img = Image.alpha_composite(img, layer)
    return img


def tracked_width(text: str, fnt: ImageFont.FreeTypeFont, tracking: float) -> float:
    return sum(fnt.getlength(ch) for ch in text) + tracking * max(0, len(text) - 1)


def draw_tracked(draw: ImageDraw.ImageDraw, x: float, y: float, text: str,
                 fnt: ImageFont.FreeTypeFont, fill, tracking: float = 0.0) -> float:
    cx = x
    for ch in text:
        draw.text((cx, y), ch, font=fnt, fill=fill)
        cx += fnt.getlength(ch) + tracking
    return cx - tracking


def draw_pill(img: Image.Image, x: int, y: int, text: str, fnt,
              tracking: float = 1.2, pad_x: int = 30, height: int = 64,
              fill=PILL_FILL, outline=PILL_LINE, text_fill=SOFT_WHITE) -> tuple[int, int, int, int]:
    tmp = ImageDraw.Draw(img)
    width = int(tracked_width(text, fnt, tracking)) + pad_x * 2
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    box = [x, y, x + width, y + height]
    d.rounded_rectangle(box, radius=height // 2, fill=fill, outline=outline, width=2)
    bbox = tmp.textbbox((0, 0), "Ag", font=fnt)
    text_h = bbox[3] - bbox[1]
    ty = y + (height - text_h) / 2 - bbox[1]
    draw_tracked(d, x + pad_x, ty, text, fnt, text_fill, tracking)
    img.alpha_composite(layer)
    return x, y, x + width, y + height


def draw_wheel(layer: Image.Image, box, radius: int):
    """Generic mouse scroll wheel (rounded capsule with a dark inset + highlight)."""
    x0, y0, x1, y1 = box
    d = ImageDraw.Draw(layer)
    d.rounded_rectangle(box, radius=radius, fill=(110, 168, 255, 235))
    inset = max(8, radius // 4)
    inner = [x0 + inset + 2, y0 + inset + 2, x1 - inset - 2, y1 - inset - 2]
    d.rounded_rectangle(inner, radius=max(10, radius - inset), fill=(20, 34, 78, 255))
    hx0 = x0 + (x1 - x0) * 0.38
    hx1 = x0 + (x1 - x0) * 0.62
    hy0 = y0 + (y1 - y0) * 0.18
    hy1 = y0 + (y1 - y0) * 0.48
    d.rounded_rectangle([hx0, hy0, hx1, hy1], radius=int((hx1 - hx0) / 2),
                        fill=(190, 218, 255, 200))


def draw_mouse(width: int, height: int, x0: int, y0: int, x1: int, y1: int) -> Image.Image:
    """Dark-glass mouse silhouette with a blue scroll wheel and two side buttons."""
    layer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)

    # soft shadow under the mouse
    shadow = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse([x0 - 70, y1 - 70, x1 + 70, y1 + 70], fill=(0, 0, 0, 150))
    shadow = shadow.filter(ImageFilter.GaussianBlur(46))
    layer = Image.alpha_composite(layer, shadow)
    d = ImageDraw.Draw(layer)

    radius = int((x1 - x0) * 0.44)
    # body
    d.rounded_rectangle([x0, y0, x1, y1], radius=radius,
                        fill=(28, 46, 92, 205), outline=(170, 200, 255, 120), width=4)
    # subtle top highlight
    d.arc([x0 + 26, y0 + 26, x1 - 26, y0 + (y1 - y0) * 0.62], start=200, end=340,
          fill=(200, 222, 255, 70), width=6)

    # side buttons (left side)
    bw = max(40, int((x1 - x0) * 0.11))
    bh = int((y1 - y0) * 0.155)
    bx1 = x0 + 4
    bx0 = bx1 - bw
    d.rounded_rectangle([bx0, y0 + int((y1 - y0) * 0.42), bx1, y0 + int((y1 - y0) * 0.42) + bh],
                        radius=bw // 2, fill=(94, 234, 212, 215))
    d.rounded_rectangle([bx0, y0 + int((y1 - y0) * 0.42) + bh + 22,
                         bx1, y0 + int((y1 - y0) * 0.42) + 2 * bh + 22],
                        radius=bw // 2, fill=(130, 178, 255, 205))

    # scroll wheel
    cx = (x0 + x1) / 2
    ww = int((x1 - x0) * 0.215)
    wh = int((y1 - y0) * 0.335)
    wy0 = y0 + int((y1 - y0) * 0.12)
    draw_wheel(layer, [cx - ww / 2, wy0, cx + ww / 2, wy0 + wh], radius=ww // 2)
    return layer


def smooth_wave(width: int, height: int, points, width_px: int = 8,
                glow: int = 34, glow_alpha: int = 1) -> Image.Image:
    """Glowing teal -> blue -> violet curve through `points`."""
    n = len(points) - 1
    crisp = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    d = ImageDraw.Draw(crisp)
    for i in range(n):
        t = (i + 0.5) / n
        col = ramp(ACCENT, t) + (255,)
        d.line([points[i], points[i + 1]], fill=col, width=width_px)
    for p, t in ((points[0], 0.0), (points[-1], 1.0)):
        r = width_px / 2
        d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=ramp(ACCENT, t) + (255,))

    blurred = crisp.filter(ImageFilter.GaussianBlur(glow))
    out = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    for _ in range(2):
        out = Image.alpha_composite(out, blurred)
    return Image.alpha_composite(out, crisp)


def wave_points(x0: float, x1: float, y0: float, rise: float,
                turns: float, amp: float, phase: float = 0.0, n: int = 360):
    pts = []
    for i in range(n + 1):
        t = i / n
        x = x0 + (x1 - x0) * t
        y = y0 - rise * t + amp * math.sin(2 * math.pi * turns * t + phase) * (1 - 0.25 * t)
        pts.append((x, y))
    return pts


def draw_cover() -> Image.Image:
    W, H = 2560, 1440
    img = gradient_background(W, H, [
        ((1160, -460, 2740, 960), (52, 96, 255, 125), 240),
        ((1540, 470, 2460, 1320), (58, 190, 214, 66), 220),
        ((-420, 760, 760, 1560), (84, 78, 224, 70), 260),
    ])

    # Smooth scrolling curve, right side, sweeping behind the mouse.
    pts = wave_points(1120, 2500, 1035, 150, 1.32, 54, phase=0.25)
    img = Image.alpha_composite(img, smooth_wave(W, H, pts, width_px=8, glow=36))

    # Faint wheel-detent ticks melting into the curve.
    ticks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    td = ImageDraw.Draw(ticks)
    for i in range(9):
        x = 944 + i * 22
        cy = 1032 + 3 * math.sin(i / 2)
        alpha = 26 + i * 13
        td.line([(x, cy - 16), (x, cy + 16)], fill=(126, 176, 255, alpha), width=5)
    img = Image.alpha_composite(img, ticks.filter(ImageFilter.GaussianBlur(0.6)))

    # Mouse silhouette.
    img = Image.alpha_composite(img, draw_mouse(W, H, 1856, 442, 2206, 1128))

    draw = ImageDraw.Draw(img)

    # Top pill.
    draw_pill(img, 168, 146, "EARLY ACCESS  ·  macOS 13+", font("semibold", 28),
              tracking=1.6, pad_x=32, height=66)
    draw = ImageDraw.Draw(img)

    # Wordmark with soft glow.
    word_font = font("black", 270)
    word = "Glide"
    wx, wy = 152, 238
    glow_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow_layer)
    gd.text((wx, wy), word, font=word_font, fill=(108, 156, 255, 150))
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(34))
    img = Image.alpha_composite(img, glow_layer)
    draw = ImageDraw.Draw(img)
    draw.text((wx, wy), word, font=word_font, fill=WHITE + (255,))

    # Tagline.
    draw.text((170, 632), "Make any mouse scroll", font=font("bold", 92), fill=WHITE + (255,))
    draw.text((170, 740), "like a trackpad.", font=font("bold", 92), fill=(150, 190, 255, 255))
    draw.text((172, 892),
              "Smooth momentum scrolling  ·  Per-app profiles  ·  Button remapping",
              font=font("regular", 37), fill=MUTED + (255,))

    # Footer.
    footer_font = font("semibold", 25)
    draw_tracked(draw, 172, 1316, "UNIVERSAL  ·  APPLE SILICON + INTEL",
                 footer_font, DIM + (255,), tracking=2.2)

    # Menu-bar chip bottom right: "Glide ●"
    chip_font = font("semibold", 34)
    chip_w = 318
    chip = [2078, 1272, 2078 + chip_w, 1360]
    cl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cl)
    cd.rounded_rectangle(chip, radius=44, fill=CHIP_FILL, outline=CHIP_LINE, width=2)
    bbox = draw.textbbox((0, 0), "Glide", font=chip_font)
    th = bbox[3] - bbox[1]
    tx = chip[0] + 48
    ty = chip[1] + (chip[3] - chip[1] - th) / 2 - bbox[1]
    cd.text((tx, ty), "Glide", font=chip_font, fill=WHITE + (255,))
    dot_x = tx + chip_font.getlength("Glide") + 26
    dot_y = chip[1] + (chip[3] - chip[1]) / 2
    cd.ellipse([dot_x - 9, dot_y - 9, dot_x + 9, dot_y + 9], fill=(94, 234, 212, 255))
    img = Image.alpha_composite(img, cl)
    return img.convert("RGB")


def draw_thumbnail() -> Image.Image:
    W = H = 1024
    img = gradient_background(W, H, [
        ((380, -360, 1260, 480), (54, 98, 255, 135), 160),
        ((-260, 520, 620, 1320), (56, 190, 214, 74), 170),
        ((300, 720, 1300, 1300), (118, 90, 230, 60), 190),
    ])

    # Wave behind the wheel.
    pts = wave_points(70, 954, 318, 108, 1.25, 30, phase=0.3, n=220)
    img = Image.alpha_composite(img, smooth_wave(W, H, pts, width_px=7, glow=24))

    # Faint ticks on the left.
    ticks = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    td = ImageDraw.Draw(ticks)
    for i in range(6):
        x = 96 + i * 22
        cy = 314
        td.line([(x, cy - 12), (x, cy + 12)], fill=(126, 176, 255, 35 + i * 22), width=4)
    img = Image.alpha_composite(img, ticks)

    # Wheel icon, centered above the wordmark.
    wheel = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw_wheel(wheel, [468, 146, 556, 300], radius=44)
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow).rounded_rectangle([468, 146, 556, 300], radius=44,
                                          fill=(110, 168, 255, 160))
    glow = glow.filter(ImageFilter.GaussianBlur(38))
    img = Image.alpha_composite(img, glow)
    img = Image.alpha_composite(img, wheel)

    draw = ImageDraw.Draw(img)

    # Wordmark, centered.
    wf = font("black", 248)
    word = "Glide"
    wl = draw.textlength(word, font=wf)
    wx = (W - wl) / 2
    wy = 322
    glow_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(glow_layer).text((wx, wy), word, font=wf, fill=(108, 156, 255, 150))
    img = Image.alpha_composite(img, glow_layer.filter(ImageFilter.GaussianBlur(30)))
    draw = ImageDraw.Draw(img)
    draw.text((wx, wy), word, font=wf, fill=WHITE + (255,))

    # Caption.
    cap = "SMOOTH SCROLLING FOR ANY MOUSE"
    cap_font = font("semibold", 30)
    cap_w = tracked_width(cap, cap_font, 2.6)
    draw_tracked(draw, (W - cap_w) / 2, 672, cap, cap_font, (190, 208, 242, 255), tracking=2.6)

    # Bottom pill.
    sub = "macOS 13+  ·  EARLY ACCESS"
    sub_font = font("regular", 27)
    sub_w = tracked_width(sub, sub_font, 1.4)
    pill_w = int(sub_w) + 72
    pill = [int((W - pill_w) / 2), 750, int((W - pill_w) / 2) + pill_w, 820]
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    ld.rounded_rectangle(pill, radius=35, fill=PILL_FILL, outline=PILL_LINE, width=2)
    bbox = draw.textbbox((0, 0), "Ag", font=sub_font)
    th = bbox[3] - bbox[1]
    ty = pill[1] + (pill[3] - pill[1] - th) / 2 - bbox[1]
    draw_tracked(ld, pill[0] + 36, ty, sub, sub_font, SOFT_WHITE + (255,), tracking=1.4)
    img = Image.alpha_composite(img, layer)
    return img.convert("RGB")


def main() -> None:
    cover = draw_cover()
    cover.save(HERE / "cover-2560x1440.png", optimize=True)
    cover.resize((1280, 720), Image.Resampling.LANCZOS).save(HERE / "cover-1280x720.png", optimize=True)

    thumb = draw_thumbnail()
    thumb.save(HERE / "thumbnail-1024x1024.png", optimize=True)
    thumb.resize((600, 600), Image.Resampling.LANCZOS).save(HERE / "thumbnail-600x600.png", optimize=True)

    for name in ("cover-2560x1440.png", "cover-1280x720.png",
                 "thumbnail-1024x1024.png", "thumbnail-600x600.png"):
        p = HERE / name
        print(f"wrote {p.name}  ({p.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
