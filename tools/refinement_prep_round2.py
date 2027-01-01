#!/usr/bin/env python3
"""Postproceso ronda 2 del refinamiento visual (docs/23 §9).

Generaciones de esta ronda (contador del presupuesto de la sesion):
  4/10 wall_turret_atlas.png      -> architecture/wall_turret.png
  5/10 wall_straight_b_atlas.png  -> architecture/wall_straight_b.png
     (variante alterna del tileo de muros, aplanada por columnas)
  6/10 barrido_icon_v2_atlas.png  -> ui/icon_barrido.png (sustituye v1)
  7/10 guard_ring_atlas.png       -> vfx/guard_wave.png (sustituye)
  8/10 hit_spark_v2_atlas.png     -> vfx/hit_spark.png (sustituye)
  9/10 custodian_portrait_atlas.png -> ui/custodian_portrait.png
 10/10 RESERVA sin consumir.
Los atlases crudos viven en assets/art/reference/ (fuera del export).
Requiere pillow y numpy (solo desarrollo)."""
from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from art_prep import fit  # noqa: E402
from refinement_prep import (  # noqa: E402
    flatten_columns,
    hue_cleanup,
    key_crop,
    save,
    to_canvas,
)

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / "assets" / "art"
REF = ART / "reference"


def main() -> None:
    # 4/10 Torreon de esquina: fit por alto, aspecto natural.
    turret = hue_cleanup(fit(key_crop(Image.open(REF / "wall_turret_atlas.png")),
                             512, None))
    save(turret, "environment/architecture/wall_turret.png")

    # 5/10 Muro recto variante B: recorte de extremos danados +
    # aplanado por columnas (mismo criterio que la variante A).
    wall_b = key_crop(Image.open(REF / "wall_straight_b_atlas.png"))
    bw, bh = wall_b.size
    wall_b = wall_b.crop((int(bw * 0.05), 0, int(bw * 0.90), bh))
    wall_b = hue_cleanup(fit(flatten_columns(wall_b), None, 384))
    save(wall_b, "environment/architecture/wall_straight_b.png")

    # 6/10 Icono Barrido v2 (sustituye a la v1 de la ronda 1).
    icon = hue_cleanup(to_canvas(
        fit(key_crop(Image.open(REF / "barrido_icon_v2_atlas.png")), 224, None),
        (256, 256), base=False))
    save(icon, "ui/icon_barrido.png")

    # 7/10 Anillo de Guardia (sustituye al disco eliptico de ART-04).
    ring = hue_cleanup(to_canvas(
        fit(key_crop(Image.open(REF / "guard_ring_atlas.png")), None, 480),
        (512, 512), base=False))
    save(ring, "vfx/guard_wave.png")

    # 8/10 Chispa de impacto v2 (sustituye a la de ART-04).
    spark = hue_cleanup(to_canvas(
        fit(key_crop(Image.open(REF / "hit_spark_v2_atlas.png")), 430, None),
        (512, 512), base=False))
    save(spark, "vfx/hit_spark.png")

    # 9/10 Retrato del Custodio (pantalla de muerte del HUD).
    portrait = hue_cleanup(to_canvas(
        fit(key_crop(Image.open(REF / "custodian_portrait_atlas.png")),
            244, None),
        (256, 256), base=True))
    save(portrait, "ui/custodian_portrait.png")

    print("OK ronda 2 (9/10; reserva 10/10 sin consumir)")


if __name__ == "__main__":
    main()
