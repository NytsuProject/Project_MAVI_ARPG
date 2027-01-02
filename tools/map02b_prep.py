#!/usr/bin/env python3
"""MAP-02B (docs/27): postproceso reproducible de los recursos
generados para Las Salinas de Lumbre Rebuilt.

Lee los RAW de assets/art/map02b/raw/ (generate_image) y escribe
assets/art/map02b/*.png:
  - Chroma-key magenta (metodo de art_prep) en los sprites.
  - Recorte a la silueta opaca y ancla de apoyo medida (centro-x
    de la banda inferior, y maxima opaca).
  - Grado frio sutil (0.94 brillo, 0.95 saturacion) para casar con
    la paleta SBS Small del kit.
  - Fondo: lienzo 2560x1080 con degradado inferior hacia mar
    profundo (el borde sur de la plataforma se funde con el mar).
  - glow_warm.png: destello radial procedural para brasas rituales.
Salida: assets/art/map02b/map02b_catalog.json + hoja de contacto
impresa para QA. Requiere pillow y numpy (solo desarrollo)."""
from __future__ import annotations

import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from art_prep import key_magenta  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "assets/art/map02b/raw"
OUT = ROOT / "assets/art/map02b"
BRIGHT, SAT = 0.94, 0.95

# (id destino, raw, ancho destino px)  -- alturas se derivan del aspecto
SPRITES = [
    ("sanctuary_bell", "sanctuary_bell_raw.png", 880),
    ("shipwreck", "shipwreck_raw.png", 780),
    ("pier_debris", "pier_debris_raw.png", 540),
    ("salt_cluster", "salt_cluster_raw.png", 480),
    ("arch_gate", "arch_gate_raw.png", 540),
]


def grade(img: Image.Image) -> Image.Image:
    arr = np.array(img).astype(np.float32)
    rgb = arr[..., :3]
    lum = (rgb * np.array([0.299, 0.587, 0.114], np.float32)).sum(axis=2, keepdims=True)
    rgb = lum + (rgb - lum) * SAT
    arr[..., :3] = np.clip(rgb * BRIGHT, 0, 255)
    return Image.fromarray(arr.astype(np.uint8), "RGBA")


def measure_anchor(img: Image.Image) -> dict:
    """Ancla de apoyo: (x media de la banda inferior opaca, y maxima)."""
    alpha = np.asarray(img.getchannel("A"))
    ys, xs = np.where(alpha > 12)
    x0, x1, y0, y1 = int(xs.min()), int(xs.max()), int(ys.min()), int(ys.max())
    band = xs[ys >= y1 - 3]
    return {
        "bbox": [x0, y0, x1, y1],
        "anchor_px": [int(round(float(band.mean()))), y1],
        "size": [img.width, img.height],
    }


def magenta_cleanup(img: Image.Image) -> Image.Image:
    """Restos de fleco magenta en pixeles semitransparentes de borde:
    los pixeles aun rojizos-azulados se llevan a gris frio."""
    arr = np.array(img).astype(np.float32)
    r, g, b = arr[..., 0], arr[..., 1], arr[..., 2]
    fringe = (arr[..., 3] > 10) & (r > g + 35) & (b > g + 35) & (r > 90)
    lum = 0.299 * r + 0.587 * g + 0.114 * b
    arr[fringe, 0] = lum[fringe] * 1.04
    arr[fringe, 1] = lum[fringe]
    arr[fringe, 2] = lum[fringe] * 1.10
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")


def process_sprite(mod_id: str, raw_name: str, target_w: int) -> dict:
    raw = Image.open(RAW / raw_name).convert("RGB")
    keyed = grade(magenta_cleanup(key_magenta(raw)))
    alpha = np.asarray(keyed.getchannel("A"))
    ys, xs = np.where(alpha > 12)
    pad = 6
    box = (max(0, int(xs.min()) - pad), max(0, int(ys.min()) - pad),
           min(keyed.width, int(xs.max()) + pad + 1),
           min(keyed.height, int(ys.max()) + pad + 1))
    trimmed = keyed.crop(box)
    scale = target_w / trimmed.width
    resized = trimmed.resize((target_w, round(trimmed.height * scale)),
                             Image.LANCZOS)
    dest = OUT / f"{mod_id}.png"
    resized.save(dest)
    info = measure_anchor(resized)
    info.update({
        "id": mod_id,
        "path": f"assets/art/map02b/{mod_id}.png",
        "source_raw": f"assets/art/map02b/raw/{raw_name}",
        "bg_key": "magenta",
        "license": "generado MAP-02B (docs/27)",
    })
    print(f"{mod_id}: {resized.width}x{resized.height} "
          f"ancla={info['anchor_px']} bbox={info['bbox']}")
    return info


def process_background() -> dict:
    raw = Image.open(RAW / "bg_horizon_raw.png").convert("RGB")
    TW, TH = 2560, 1080
    scale = max(TW / raw.width, TH / raw.height)
    resized = raw.resize((round(raw.width * scale), round(raw.height * scale)),
                         Image.LANCZOS)
    left = (resized.width - TW) // 2
    top = (resized.height - TH) // 2
    canvas = resized.crop((left, top, left + TW, top + TH)).convert("RGBA")
    arr = np.array(canvas).astype(np.float32)
    # Degradado inferior: de neutro (55% alto) a mar profundo oscuro.
    grad = np.linspace(1.0, 0.32, TH, dtype=np.float32)
    ramp = np.clip((np.arange(TH) - TH * 0.55) / (TH * 0.45), 0.0, 1.0)
    factor = 1.0 - ramp * (1.0 - grad)
    arr[..., 0] *= factor[:, None]
    arr[..., 1] *= factor[:, None] * 0.98
    arr[..., 2] *= factor[:, None] * 0.96
    out = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    dest = OUT / "bg_salinas_horizon.png"
    out.save(dest)
    print(f"bg_salinas_horizon: {out.width}x{out.height}")
    return {"id": "bg_salinas_horizon",
            "path": "assets/art/map02b/bg_salinas_horizon.png",
            "source_raw": "assets/art/map02b/raw/bg_horizon_raw.png",
            "size": [out.width, out.height],
            "license": "generado MAP-02B (docs/27)"}


def make_glow() -> dict:
    size = 256
    yy, xx = np.mgrid[0:size, 0:size]
    d = np.sqrt((xx - size / 2) ** 2 + (yy - size / 2) ** 2) / (size / 2)
    a = np.clip(1.0 - d, 0.0, 1.0) ** 2
    arr = np.zeros((size, size, 4), dtype=np.uint8)
    arr[..., 0] = 255
    arr[..., 1] = 178
    arr[..., 2] = 96
    arr[..., 3] = (a * 255).astype(np.uint8)
    img = Image.fromarray(arr, "RGBA")
    img.save(OUT / "glow_warm.png")
    print("glow_warm: 256x256 radial procedural")
    return {"id": "glow_warm", "path": "assets/art/map02b/glow_warm.png",
            "size": [size, size], "license": "procedural MAP-02B (numpy)"}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    entries = [process_sprite(*spec) for spec in SPRITES]
    entries.append(process_background())
    entries.append(make_glow())
    catalog = {
        "version": "map02b-1",
        "note": "Sprites generados (generate_image) + postproceso "
                "reproducible tools/map02b_prep.py. Ver docs/27.",
        "assets": entries,
    }
    (OUT / "map02b_catalog.json").write_text(
        json.dumps(catalog, indent=1, ensure_ascii=False))
    print(f"Catalogo: {OUT / 'map02b_catalog.json'} ({len(entries)} recursos)")


if __name__ == "__main__":
    main()
