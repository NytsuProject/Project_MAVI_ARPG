#!/usr/bin/env python3
"""Postproceso de assets generados con IA (docs/22 §5).

Los sprites se generan aislados sobre fondo magenta puro (#FF00FF);
esta herramienta los convierte a transparencia real (chroma-key con
desparramado), los recorta y los coloca en un lienzo normalizado con
pivote conocido, para que el arte sea intercambiable sin tocar escenas.

Uso:
  python3 tools/art_prep.py sprite in.png out.png --canvas 768x768 \
      --height 690 --baseline 742        # pivote en la base
  python3 tools/art_prep.py sprite in.png out.png --canvas 512x512 \
      --height 430 --center              # centrado (VFX/iconos)
  python3 tools/art_prep.py texture in.png out.png --size 1024
  python3 tools/art_prep.py wide in.png out.png --width 2048

Requiere pillow y numpy (solo desarrollo; nunca en runtime del juego).
"""
from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np
from PIL import Image

MAGENTA = np.array([255.0, 0.0, 255.0])


def key_magenta(im: Image.Image) -> Image.Image:
    """RGBA con alpha desde la distancia al magenta + desparramado.

    Si la imagen ya trae transparencia real (min alpha < 250), se
    respeta tal cual: reprocesar un sprite ya listo lo arruinaría.
    """
    if im.mode == "RGBA" and im.getchannel("A").getextrema()[0] < 250:
        return im.convert("RGBA")
    rgb = np.asarray(im.convert("RGB")).astype(np.float32)
    dist = np.sqrt(((rgb - MAGENTA) ** 2).sum(axis=2))
    # Fondo casi puro: dist ~0-55; bordes mezclados: 55-160; objeto: >160.
    alpha = np.clip((dist - 55.0) / 105.0, 0.0, 1.0)
    # Desparramar: deshacer la mezcla fg*a + magenta*(1-a) en el borde.
    safe = np.maximum(alpha, 1e-4)
    fg = (rgb - MAGENTA * (1.0 - alpha)[..., None]) / safe[..., None]
    fg = np.clip(fg, 0, 255)
    out = np.dstack([fg, alpha * 255.0]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def trim(im: Image.Image, threshold: int = 12) -> Image.Image:
    alpha = np.asarray(im.getchannel("A"))
    ys, xs = np.where(alpha > threshold)
    if len(xs) == 0:
        return im
    return im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))


def fit(img: Image.Image, fit_h: int | None, fit_w: int | None) -> Image.Image:
    w, h = img.size
    if fit_h:
        scale = fit_h / h
    elif fit_w:
        scale = fit_w / w
    else:
        return img
    nw, nh = max(1, round(w * scale)), max(1, round(h * scale))
    return img.resize((nw, nh), Image.LANCZOS)


def cmd_sprite(args: argparse.Namespace) -> None:
    src = Image.open(args.input)
    keyed = trim(key_magenta(src))
    cw, ch = (int(v) for v in args.canvas.split("x"))
    # Encajar por alto Y por ancho util del lienzo (nunca desbordar).
    limit_w = cw - 48
    fitted = fit(keyed, args.height, args.width)
    if fitted.width > limit_w:
        fitted = fit(keyed, None, limit_w)
    canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    x = (cw - fitted.width) // 2
    if args.center:
        y = (ch - fitted.height) // 2
    else:
        y = args.baseline - fitted.height
    canvas.alpha_composite(fitted, (x, y))
    args.output.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(args.output, optimize=True)
    cov = float((np.asarray(canvas.getchannel("A")) > 12).mean())
    print(f"{args.output}: {canvas.size} objeto={fitted.size} "
          f"recorte_origen={keyed.size} cobertura={cov:.3f}")


def cmd_texture(args: argparse.Namespace) -> None:
    src = Image.open(args.input).convert("RGB")
    side = min(src.size)
    left = (src.width - side) // 2
    top = (src.height - side) // 2
    src = src.crop((left, top, left + side, top + side))
    src = src.resize((args.size, args.size), Image.LANCZOS)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    if args.jpg:
        src.save(args.output, quality=args.jpg, optimize=True)
    else:
        src.save(args.output, optimize=True)
    print(f"{args.output}: {src.size}")


def cmd_wide(args: argparse.Namespace) -> None:
    src = Image.open(args.input).convert("RGB")
    h = round(src.height * args.width / src.width)
    src = src.resize((args.width, h), Image.LANCZOS)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    src.save(args.output, optimize=True)
    print(f"{args.output}: {src.size}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("sprite")
    p.add_argument("input", type=Path)
    p.add_argument("output", type=Path)
    p.add_argument("--canvas", default="768x768")
    p.add_argument("--height", type=int, default=None)
    p.add_argument("--width", type=int, default=None)
    p.add_argument("--baseline", type=int, default=742)
    p.add_argument("--center", action="store_true")
    p.set_defaults(fn=cmd_sprite)

    p = sub.add_parser("texture")
    p.add_argument("input", type=Path)
    p.add_argument("output", type=Path)
    p.add_argument("--size", type=int, default=1024)
    p.add_argument("--jpg", type=int, default=0, help="calidad JPEG si >0")
    p.set_defaults(fn=cmd_texture)

    p = sub.add_parser("wide")
    p.add_argument("input", type=Path)
    p.add_argument("output", type=Path)
    p.add_argument("--width", type=int, default=2048)
    p.set_defaults(fn=cmd_wide)

    args = parser.parse_args()
    args.fn(args)


if __name__ == "__main__":
    main()
