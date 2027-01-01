#!/usr/bin/env python3
"""Postproceso de los atlases del refinamiento visual (docs/23).

Generaciones de esta sesión (presupuesto 10 max, contador en docs/23):
  1/10 reference/orb_frames_atlas.png -> ui/orb_life_frame.png + orb_guard_frame.png
  2/10 reference/wall_kit_atlas.png   -> architecture/wall_straight/corner/terminal/damaged.png
  3/10 reference/future_icons_atlas.png -> ui/icon_barrido.png + ui/icon_muro.png
Los atlases crudos quedan en assets/art/reference/ (excluidos del
export web, como concept_arena.png).
Los atlases se generan sobre magenta puro; aqui se recortan por
mitades/cuadrantes, se aplica chroma-key con desparramado (art_prep)
y se normaliza cada pieza con pivote conocido (base o centro).
Extra: limpieza de flecos magenta residuales en bursts ya integrados.
Requiere pillow y numpy (solo desarrollo).
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from art_prep import fit, key_magenta, trim  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "assets" / "art"


def key_crop(img: Image.Image) -> Image.Image:
    return trim(key_magenta(img))


def to_canvas(img: Image.Image, canvas_size: tuple[int, int],
              base: bool = True) -> Image.Image:
    """Coloca la pieza centrada en X; base abajo (o centrado vertical)."""
    canvas = Image.new("RGBA", canvas_size, (0, 0, 0, 0))
    x = (canvas_size[0] - img.width) // 2
    if base:
        y = canvas_size[1] - img.height
    else:
        y = (canvas_size[1] - img.height) // 2
    canvas.paste(img, (x, y))
    return canvas


def save(img: Image.Image, rel: str) -> None:
    out = ART / rel
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out)
    print(f"{rel}: {img.width}x{img.height} aspect={img.width / img.height:.3f}")


def split_orbs() -> None:
    src = Image.open(ART / "reference" / "orb_frames_atlas.png")
    w, h = src.size
    left = key_crop(src.crop((0, 0, w // 2, h)))
    right = key_crop(src.crop((w // 2, 0, w, h)))
    save(to_canvas(fit(left, 248, None), (256, 256), base=False),
         "ui/orb_life_frame.png")
    save(to_canvas(fit(right, 248, None), (256, 256), base=False),
         "ui/orb_guard_frame.png")


def flatten_columns(img: Image.Image) -> Image.Image:
    """Aplana la perspectiva de un muro recto por columnas: cada columna
    se reescala entre su primer y ultimo pixel opaco a una altura
    comun, asi el borde superior y la base quedan rectos y la pieza
    se puede tilear sin dientes de sierra (docs/23 ENV-01)."""
    arr = np.asarray(img).astype(np.float32)
    alpha = arr[..., 3]
    w = arr.shape[1]
    tops = np.zeros(w, dtype=np.float64)
    bots = np.zeros(w, dtype=np.float64)
    for x in range(w):
        ys = np.where(alpha[:, x] > 40)[0]
        if len(ys) == 0:
            tops[x], bots[x] = 0.0, arr.shape[0] - 1.0
        else:
            tops[x], bots[x] = float(ys.min()), float(ys.max())
    heights = bots - tops
    target_h = int(round(float(np.median(heights))))
    out = np.zeros((target_h, w, 4), dtype=np.float32)
    rows = np.arange(target_h, dtype=np.float64)
    for x in range(w):
        src_y = tops[x] + rows * (heights[x] / max(target_h - 1, 1))
        for c in range(4):
            out[:, x, c] = np.interp(src_y, np.arange(arr.shape[0]), arr[:, x, c])
    return Image.fromarray(out.clip(0, 255).astype(np.uint8), "RGBA")


def hue_cleanup(img: Image.Image, max_alpha: int = 201) -> Image.Image:
    """Desatura flecos magenta/morados de borde y erosiona el alpha
    casi transparente (halo post-chroma) de una pieza ya recortada."""
    arr = np.asarray(img).astype(np.float32)
    rgb, a = arr[..., :3], arr[..., 3]
    fringe = (rgb[..., 0] > 90) & (rgb[..., 2] > 90) \
        & (rgb[..., 1] < 0.62 * np.minimum(rgb[..., 0], rgb[..., 2])) \
        & (a > 10) & (a < max_alpha)
    if fringe.any():
        gray = rgb.mean(axis=2, keepdims=True)
        rgb[fringe] = gray[fringe] * np.array([0.8, 1.02, 0.98], np.float32)
    a[a < 90] = 0.0
    out = np.dstack([rgb, a]).clip(0, 255).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def split_walls() -> None:
    src = Image.open(ART / "reference" / "wall_kit_atlas.png")
    w, h = src.size
    quads = {
        "wall_corner.png": src.crop((w // 2, 0, w, h // 2)),
        "wall_terminal.png": src.crop((0, h // 2, w // 2, h)),
        "wall_damaged.png": src.crop((w // 2, h // 2, w, h)),
    }
    for name, quad in quads.items():
        piece = hue_cleanup(fit(key_crop(quad), None, 384))
        save(piece, f"environment/architecture/{name}")
    # Recto: recorte lateral (fuera caras laterales) + aplanado por
    # columnas para que tilee en horizontal/vertical sin escalones.
    straight = key_crop(src.crop((0, 0, w // 2, h // 2)))
    sw, sh = straight.size
    straight = straight.crop((int(sw * 0.05), 0, int(sw * 0.95), sh))
    straight = hue_cleanup(fit(flatten_columns(straight), None, 384))
    save(straight, "environment/architecture/wall_straight.png")
    # Sin archivos espejo: el volteo este/oeste lo hace el export
    # `flip_visual_h` de VisualObstacle (ahorra bytes de export).


def split_icons() -> None:
    src = Image.open(ART / "reference" / "future_icons_atlas.png")
    w, h = src.size
    left = key_crop(src.crop((0, 0, w // 2, h)))
    right = key_crop(src.crop((w // 2, 0, w, h)))
    save(to_canvas(fit(left, 224, None), (256, 256), base=False),
         "ui/icon_barrido.png")
    save(to_canvas(fit(right, 224, None), (256, 256), base=False),
         "ui/icon_muro.png")


def clean_burst_fringes(rel: str) -> None:
    path = ART / rel
    im = Image.open(path)
    arr = np.asarray(im).astype(np.float32)
    rgb, a = arr[..., :3], arr[..., 3]
    # Morado ajeno a la paleta (docs/23 VFX-01): se recolorea a
    # gris-turquesa por luminancia, no solo el fleco de borde.
    magenta = (rgb[..., 0] > 90) & (rgb[..., 2] > 90) \
        & (rgb[..., 1] < 0.62 * np.minimum(rgb[..., 0], rgb[..., 2])) \
        & (a > 10)
    n = int(magenta.sum())
    print(f"{rel}: pixeles morado/magenta = {n}")
    if n == 0:
        return
    gray = rgb.mean(axis=2, keepdims=True)
    tint = np.array([0.8, 1.02, 0.98], dtype=np.float32)
    rgb[magenta] = gray[magenta] * tint
    out = np.dstack([rgb, a]).clip(0, 255).astype(np.uint8)
    Image.fromarray(out, "RGBA").save(path)
    print(f"{rel}: limpiado")


def main() -> None:
    split_orbs()
    split_walls()
    split_icons()
    clean_burst_fringes("vfx/hit_spark.png")
    clean_burst_fringes("vfx/salt_burst.png")
    print("OK")


if __name__ == "__main__":
    main()
