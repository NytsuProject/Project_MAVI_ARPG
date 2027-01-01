#!/usr/bin/env python3
"""Genera los TileSet .tres del kit iso Small (docs/24, MAP-01)
desde assets/iso/iso_catalog.json: isometrico 128x64
diamond_down, regiones segun cada hoja y poligonos de fisica
desde la huella normalizada del catalogo (origen en el centro
del rombo de la celda).
PENDIENTE: verificar en motor el anclaje de las texturas de muro
(region 144x100 mayor que la celda 128x64) en la primera sesion
con Godot; los suelos 128x64 calzan exactos por construccion."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets/iso/tilesets"
CAT = json.loads((ROOT / "assets/iso/iso_catalog.json").read_text())


def fp_px(footprint):
    pts = []
    for i in range(0, len(footprint), 2):
        pts.append((footprint[i] * 128 - 64, footprint[i + 1] * 64 - 32))
    return pts


def poly_line(x, y, pts):
    coords = ", ".join(f"{px:.1f}, {py:.1f}" for px, py in pts)
    return (f"{x}:{y}/0/physics_layer_0/polygon_0/points = "
            f"PackedVector2Array({coords})")


def make(module, fname):
    sheet = module["sheet"]
    rw, rh = module["region_px"]
    cols, rows = module["columns"], module["rows"]
    lines = [
        '[gd_resource type="TileSet" load_steps=3 format=3]',
        "",
        f'[ext_resource type="Texture2D" path="res://{sheet}" id="1_kit"]',
        "",
        '[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_kit"]',
        'texture = ExtResource("1_kit")',
        f'texture_region_size = Vector2i({rw}, {rh})',
    ]
    fp = module.get("footprint")
    has_physics = isinstance(fp, list) and module["kind"] != "floor"
    for r in range(rows):
        for c in range(cols):
            lines.append(f"{c}:{r}/0 = 0")
            if has_physics:
                lines.append(poly_line(c, r, fp_px(fp)))
    lines += [
        "",
        "[resource]",
        "tile_shape = 1",
        "tile_layout = 4",
        "tile_size = Vector2i(128, 64)",
        'sources/0 = SubResource("TileSetAtlasSource_kit")',
        "",
    ]
    (OUT / fname).write_text("\n".join(lines))
    print(fname, "->", sheet, f"{cols}x{rows}",
          "con fisica" if has_physics else "sin fisica")


OUT.mkdir(parents=True, exist_ok=True)
by_id = {m["id"]: m for m in CAT["modules"]}
make(by_id["floor_stone_01"], "iso_floor_stone.tres")
make(by_id["floor_pattern_01"], "iso_floor_pattern.tres")
make(by_id["wall_thick_stone_se"], "iso_wall_corner.tres")
make(by_id["wall_thick_side_ne"], "iso_wall_side_ne.tres")
make(by_id["wall_thick_side_nw"], "iso_wall_side_nw.tres")
make(by_id["corner_stone_se"], "iso_pillars.tres")
