#!/usr/bin/env python3
"""
Generate 100% original AuroraOS boot visual assets procedurally (no third-party
or Apple trademarks, logos, fonts, or proprietary artwork).

Outputs (under --out-dir):
  grub/background.png        1920x1080 dark aurora backdrop for GRUB
  grub/select_c.png          Selected row highlight (center stretch)
  grub/select_w.png          Selected row left rounded cap
  grub/select_e.png          Selected row right rounded cap
  grub/menu_c.png            Translucent dark glass panel fill
  plymouth/logo.png          Minimal original AuroraOS wave emblem
  plymouth/wordmark.png      Clean "AuroraOS" wordmark rendered with open-source font
  plymouth/progress_box.png  Rounded translucent progress track
  plymouth/progress_bar.png  Soft teal-to-violet glowing progress fill
  plymouth/glow.png          Subtle ambient glow ring for breathing animation
  branding/aurora-logo.svg   Original geometric SVG emblem
"""

from __future__ import annotations

import argparse
import math
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont


def _load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = [
        "/usr/share/fonts/truetype/inter/Inter-SemiBold.ttf" if bold else "/usr/share/fonts/truetype/inter/Inter-Regular.ttf",
        "/usr/share/fonts/opentype/inter/Inter-SemiBold.otf" if bold else "/usr/share/fonts/opentype/inter/Inter-Regular.otf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
    ]
    for path in candidates:
        if os.path.exists(path):
            return ImageFont.truetype(path, size=size)
    return ImageFont.load_default()


def _make_aurora_background(width: int = 1920, height: int = 1080) -> Image.Image:
    # Vertical midnight slate base gradient
    base = Image.new("RGBA", (width, height), (9, 12, 20, 255))
    draw = ImageDraw.Draw(base)
    for y in range(height):
        t = y / max(height - 1, 1)
        r = int(8 + 10 * t)
        g = int(11 + 14 * t)
        b = int(20 + 22 * t)
        draw.line([(0, y), (width, y)], fill=(r, g, b, 255))

    # Soft northern-lights ribbons (original abstract geometry)
    ribbons = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    rd = ImageDraw.Draw(ribbons)
    blobs = [
        (int(width * 0.28), int(height * 0.22), 540, 260, (45, 212, 191, 58)),   # teal
        (int(width * 0.52), int(height * 0.16), 620, 240, (56, 189, 248, 52)),   # sky
        (int(width * 0.74), int(height * 0.28), 520, 270, (129, 140, 248, 58)),  # indigo
        (int(width * 0.60), int(height * 0.78), 640, 240, (168, 85, 247, 30)),   # subtle violet
        (int(width * 0.20), int(height * 0.74), 480, 220, (20, 184, 166, 30)),   # soft seafoam
    ]
    for cx, cy, rx, ry, color in blobs:
        rd.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=color)
    ribbons = ribbons.filter(ImageFilter.GaussianBlur(radius=110))
    base = Image.alpha_composite(base, ribbons)

    # Subtle curved light horizon arc
    arc_layer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    ad = ImageDraw.Draw(arc_layer)
    points = []
    for i in range(0, width + 16, 16):
        nx = i / width
        y = int(height * 0.42 - math.sin(nx * math.pi) * 95 + math.sin(nx * 2 * math.pi) * 24)
        points.append((i, y))
    ad.line(points, fill=(148, 232, 245, 42), width=3)
    arc_layer = arc_layer.filter(ImageFilter.GaussianBlur(radius=8))
    base = Image.alpha_composite(base, arc_layer)

    # Minimal subtle emblem centered near top
    emblem = _make_logo_png(88).convert("RGBA")
    base.alpha_composite(emblem, ((width - emblem.width) // 2, int(height * 0.14)))

    # Crisp wordmark beneath emblem
    td = ImageDraw.Draw(base)
    title_font = _load_font(42, bold=True)
    sub_font = _load_font(20, bold=False)
    title = "AuroraOS"
    subtitle = "1.0 Nebula  ·  UEFI Boot"
    tb = td.textbbox((0, 0), title, font=title_font)
    sb = td.textbbox((0, 0), subtitle, font=sub_font)
    td.text(((width - (tb[2] - tb[0])) // 2, int(height * 0.14) + 104), title, font=title_font, fill=(241, 245, 249, 242))
    td.text(((width - (sb[2] - sb[0])) // 2, int(height * 0.14) + 158), subtitle, font=sub_font, fill=(148, 163, 184, 210))

    return base.convert("RGB")


def _make_logo_png(size: int = 128) -> Image.Image:
    # Supersample 4x for silky anti-aliased aurora-ribbon ring mark
    ss = size * 4
    img = Image.new("RGBA", (ss, ss), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    pad = int(ss * 0.08)
    # Soft outer translucent disc
    d.ellipse([pad, pad, ss - pad, ss - pad], fill=(255, 255, 255, 18), outline=(255, 255, 255, 58), width=max(2, ss // 64))

    # Three graceful diagonal aurora arcs (original mark — not a crescent/fruit/OS copy)
    ring_pad = int(ss * 0.22)
    stroke = max(6, ss // 18)
    d.arc([ring_pad, ring_pad, ss - ring_pad, ss - ring_pad], start=205, end=345, fill=(94, 234, 212, 245), width=stroke)
    inner_pad = int(ss * 0.30)
    d.arc([inner_pad, inner_pad, ss - inner_pad, ss - inner_pad], start=195, end=15, fill=(125, 211, 252, 225), width=max(5, ss // 22))
    core_pad = int(ss * 0.40)
    d.ellipse([core_pad, core_pad, ss - core_pad, ss - core_pad], fill=(196, 181, 253, 215))

    return img.resize((size, size), Image.Resampling.LANCZOS)


def _make_wordmark_png() -> Image.Image:
    font = _load_font(34, bold=True)
    text = "AuroraOS"
    probe = Image.new("RGBA", (400, 80), (0, 0, 0, 0))
    pd = ImageDraw.Draw(probe)
    bb = pd.textbbox((0, 0), text, font=font)
    w = (bb[2] - bb[0]) + 16
    h = (bb[3] - bb[1]) + 16
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.text((8 - bb[0], 8 - bb[1]), text, font=font, fill=(241, 245, 249, 235))
    return img


def _make_glow_png(size: int = 240) -> Image.Image:
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([size * 0.18, size * 0.18, size * 0.82, size * 0.82], fill=(56, 189, 248, 80))
    return img.filter(ImageFilter.GaussianBlur(radius=32))


def _make_progress_box(w: int = 260, h: int = 8) -> Image.Image:
    ss = 4
    img = Image.new("RGBA", (w * ss, h * ss), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, w * ss - 1, h * ss - 1], radius=(h * ss) // 2, fill=(255, 255, 255, 38), outline=(255, 255, 255, 52), width=2)
    return img.resize((w, h), Image.Resampling.LANCZOS)


def _make_progress_bar(w: int = 260, h: int = 8) -> Image.Image:
    ss = 4
    W, H = w * ss, h * ss
    grad = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    for x in range(W):
        t = x / max(W - 1, 1)
        r = int(94 + (167 - 94) * t)
        g = int(234 + (139 - 234) * t)
        b = int(212 + (250 - 212) * t)
        gd.line([(x, 0), (x, H)], fill=(r, g, b, 245))
    mask = Image.new("L", (W, H), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle([0, 0, W - 1, H - 1], radius=H // 2, fill=255)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out.paste(grad, (0, 0), mask)
    return out.resize((w, h), Image.Resampling.LANCZOS)


def _make_grub_select_sprites(h: int = 44) -> tuple[Image.Image, Image.Image, Image.Image]:
    r = 10
    color = (255, 255, 255, 36)
    border = (125, 211, 252, 90)
    full_w = 64
    ss = 4
    canvas = Image.new("RGBA", (full_w * ss, h * ss), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    d.rounded_rectangle([0, 0, full_w * ss - 1, h * ss - 1], radius=r * ss, fill=color, outline=border, width=ss)
    img = canvas.resize((full_w, h), Image.Resampling.LANCZOS)
    return (
        img.crop((0, 0, r, h)),
        img.crop((r, 0, full_w - r, h)),
        img.crop((full_w - r, 0, full_w, h)),
    )


def _make_grub_panel_fill(size: int = 16) -> Image.Image:
    return Image.new("RGBA", (size, size), (15, 23, 42, 165))


def _write_logo_svg(path: Path) -> None:
    svg = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <title>AuroraOS Emblem</title>
  <defs>
    <linearGradient id="auroraTeal" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#5EEAD4"/>
      <stop offset="100%" stop-color="#38BDF8"/>
    </linearGradient>
    <linearGradient id="auroraViolet" x1="0" y1="1" x2="1" y2="0">
      <stop offset="0%" stop-color="#818CF8"/>
      <stop offset="100%" stop-color="#C4B5FD"/>
    </linearGradient>
  </defs>
  <circle cx="64" cy="64" r="54" fill="rgba(255,255,255,0.07)" stroke="rgba(255,255,255,0.24)" stroke-width="2"/>
  <path d="M 28 52 A 38 38 0 0 1 98 46" fill="none" stroke="url(#auroraTeal)" stroke-width="8" stroke-linecap="round"/>
  <path d="M 38 72 A 28 28 0 0 1 92 70" fill="none" stroke="#7DD3FC" stroke-width="6.5" stroke-linecap="round" opacity="0.9"/>
  <circle cx="64" cy="64" r="11" fill="url(#auroraViolet)"/>
</svg>
"""
    path.write_text(svg, encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out-dir", required=True, help="Output directory for generated assets")
    args = parser.parse_args()

    out = Path(args.out_dir)
    grub_dir = out / "grub"
    ply_dir = out / "plymouth"
    brand_dir = out / "branding"
    for d in (grub_dir, ply_dir, brand_dir):
        d.mkdir(parents=True, exist_ok=True)

    _make_aurora_background().save(grub_dir / "background.png", optimize=True)
    sel_w, sel_c, sel_e = _make_grub_select_sprites()
    sel_w.save(grub_dir / "select_w.png")
    sel_c.save(grub_dir / "select_c.png")
    sel_e.save(grub_dir / "select_e.png")
    _make_grub_panel_fill().save(grub_dir / "menu_c.png")

    _make_logo_png(128).save(ply_dir / "logo.png")
    _make_wordmark_png().save(ply_dir / "wordmark.png")
    _make_glow_png(240).save(ply_dir / "glow.png")
    _make_progress_box(260, 8).save(ply_dir / "progress_box.png")
    _make_progress_bar(260, 8).save(ply_dir / "progress_bar.png")

    _write_logo_svg(brand_dir / "aurora-logo.svg")
    print(f"[AuroraOS assets] Generated boot & branding assets under {out}")


if __name__ == "__main__":
    main()
