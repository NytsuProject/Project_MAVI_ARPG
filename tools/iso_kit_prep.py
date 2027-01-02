#!/usr/bin/env python3
"""Construye el kit isometrico Small de Nacar (docs/24, MAP-01).

Lee las hojas ORIGINALES de `Recursos Graficos - Assets` (sin
modificar la carpeta fuente) y escribe en `assets/iso/`:
  - sheets/*.png   hojas con transparencia real y grado de paleta
  - props/*.png    props recortados (cajas) con ancla propia
  - iso_catalog.json  modulos: escala, origen, orientacion,
    conexiones, altura y huella (rombo normalizado por celda)
Transparencia segun metadatos de cada TSX (`trans`):
  - magenta (ff00ff): chroma-key con desparramado (art_prep).
  - negro: flood-fill desde los bordes sobre pixeles casi negros;
    los negros interiores NO conectados al fondo se conservan.
Grado: oscurecer/desaturar levemente las fototexturas para
acercarlas a la paleta pintada de docs/22.
Requiere pillow y numpy (solo desarrollo)."""
from __future__ import annotations

import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).parent))
from art_prep import key_magenta  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SRC_ROOT = ROOT / "Recursos Graficos - Assets"
OUT = ROOT / "assets" / "iso"
FLOORS_DIR = SRC_ROOT / "SBS - Isometric Floor Tiles - Small 128x64"
WALLS_DIR = SRC_ROOT / "SBS - Isometric Wall Pack - Small"
OBJECTS_DIR = SRC_ROOT / "SBS - Isometric Object Pack"
OVERWORLD_DIR = SRC_ROOT / "SBS - Isometric Overworld Pack - Small"

# (id, ruta hoja, region w,h, clave bg, grado (brillo, saturacion))
SHEETS = [
    ("floor_stone_01",
     FLOORS_DIR / "Small 128x64/Interior/Stone/Floor_Stone_01-128x64.png",
     (128, 64), "magenta", (0.86, 0.92)),
    ("floor_stone_02",
     FLOORS_DIR / "Small 128x64/Interior/Stone/Floor_Stone_02-128x64.png",
     (128, 64), "magenta", (0.86, 0.92)),
    ("floor_pattern_01",
     FLOORS_DIR / "Small 128x64/Interior/Pattern/Floor_Pattern_01-128x64.png",
     (128, 64), "magenta", (0.86, 0.92)),
    ("floor_stones_01",
     FLOORS_DIR / "Small 128x64/Exterior/Stones/Floor_Stones_01-128x64.png",
     (128, 64), "magenta", (0.88, 0.94)),
    ("wall_thick_stone_se",
     WALLS_DIR / "Small Wall Tiles/Thick 72x100/Thick_Stone_01-SE-72x100.png",
     (144, 100), "magenta", (0.86, 0.92)),
    ("wall_thick_stone_sw",
     WALLS_DIR / "Small Wall Tiles/Thick 72x100/Thick_Stone_01-SW-72x100.png",
     (144, 100), "magenta", (0.86, 0.92)),
    ("wall_thick_winb_se",
     WALLS_DIR / "Small Wall Tiles/Thick 72x100/Thick_Stone_01_WindowB-SE-72x100.png",
     (144, 100), "magenta", (0.86, 0.92)),
    ("wall_thick_winb_sw",
     WALLS_DIR / "Small Wall Tiles/Thick 72x100/Thick_Stone_01_WindowB-SW-72x100.png",
     (144, 100), "magenta", (0.86, 0.92)),
    ("corner_stone_se",
     WALLS_DIR / "Small Wall Tiles/Thick 72x100/Corner_Stone_01-SE-80x100.png",
     (80, 100), "magenta", (0.86, 0.92)),
    ("corner_stone_sw",
     WALLS_DIR / "Small Wall Tiles/Thick 72x100/Corner_Stone_01-SW-80x100.png",
     (80, 100), "magenta", (0.86, 0.92)),
    ("wall_flat_stone_se",
     WALLS_DIR / "Small Wall Tiles/Flat 64x96/Flat_Stone_01-SE-64x96.png",
     (128, 96), "magenta", (0.88, 0.94)),
    ("wall_flat_stone_sw",
     WALLS_DIR / "Small Wall Tiles/Flat 64x96/Flat_Stone_01-SW-64x96.png",
     (128, 96), "magenta", (0.88, 0.94)),
    ("terrain_thick_1",
     OVERWORLD_DIR / "Overworld - Small/Thick/Overworld - Terrain 1 - Thick 128x72.png",
     (128, 72), "black_cells", (0.88, 0.94)),
]

OBJECT_ATLASES = [
    # (id, hoja fuente, region px, brillo/saturacion, rol)
    ("stairs_stone_a",
     OBJECTS_DIR / "Stairs/Stone/Stone A - Stairs 128x128.png",
     (128, 128), (0.88, 0.94), "height_transition"),
    ("copings_stone_1",
     OBJECTS_DIR / "Copings/Copings - Stone 1 128x128.png",
     (128, 128), (0.88, 0.94), "wall_cap_trim"),
]

PROP_SLICES = [
    # (id destino, hoja, celda (col,row), celda px)
    ("crate_wood_a", OBJECTS_DIR / "Boxes/Crates - Wood 64x64.png", (0, 0), 64),
    ("crate_wood_b", OBJECTS_DIR / "Boxes/Crates - Wood 64x64.png", (1, 0), 64),
    ("crate_wood_c", OBJECTS_DIR / "Boxes/Crates - Wood 64x64.png", (2, 0), 64),
    ("crate_metal_a", OBJECTS_DIR / "Boxes/Crates - Metal 64x64.png", (0, 0), 64),
]


def flood_key_black(img: Image.Image, thresh: int = 12) -> Image.Image:
    """Transparencia por inundacion desde los bordes: solo el negro
    casi puro CONECTADO al exterior se vuelve transparente; los
    negros interiores (sombras, juntas) se conservan."""
    rgb = np.asarray(img.convert("RGB")).astype(np.int16)
    near_black = rgb.max(axis=2) < thresh
    mask = np.zeros(near_black.shape, dtype=bool)
    mask[0, :] = near_black[0, :]
    mask[-1, :] = near_black[-1, :]
    mask[:, 0] = near_black[:, 0]
    mask[:, -1] = near_black[:, -1]
    while True:
        dil = mask.copy()
        dil[1:, :] |= mask[:-1, :]
        dil[:-1, :] |= mask[1:, :]
        dil[:, 1:] |= mask[:, :-1]
        dil[:, :-1] |= mask[:, 1:]
        new = dil & near_black
        if bool((new == mask).all()):
            break
        mask = new
    alpha = np.where(mask, 0, 255).astype(np.uint8)
    out = np.dstack([rgb.astype(np.uint8), alpha])
    return Image.fromarray(out, "RGBA")


def flood_key_black_cells(img: Image.Image, rw: int, rh: int) -> Image.Image:
    """Flood de fondo negro aplicado celda a celda: circulo el
    fondo atrapado entre tiles vecinos sin tocar negros interiores."""
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    for yy in range(0, img.height, rh):
        for xx in range(0, img.width, rw):
            cell = img.crop((xx, yy, xx + rw, yy + rh))
            out.paste(flood_key_black(cell), (xx, yy))
    return out


# Poligonos de silueta medidos en las hojas (costura, muesca, extremos).
# La hoja empaqueta las piezas solapadas: sin mascara, cada celda
# arrastra recortes de la pieza vecina (visto en QA de sala).
WALL_POLYS = {
    (144, 100): [(71, 2), (143, 22), (143, 99), (71, 67), (0, 99), (0, 22)],
    (128, 96): [(63, 2), (127, 20), (127, 95), (63, 63), (0, 95), (0, 20)],
}
WALL_ANCHORS = {(144, 100): (71, 67), (128, 96): (63, 63)}


def apply_cell_mask(img: Image.Image, rw: int, rh: int) -> Image.Image:
    """Recorta cada celda de muro a la silueta de SU pieza (poligono
    de la esquina concava, erosionado ~2 px)."""
    poly = WALL_POLYS[(rw, rh)]
    cx, cy = rw / 2.0, rh / 2.0
    shrunk = [(x + (cx - x) * 0.03, y + (cy - y) * 0.03) for x, y in poly]
    mask_cell = Image.new("L", (rw, rh), 0)
    ImageDraw.Draw(mask_cell).polygon(shrunk, fill=255)
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    for yy in range(0, img.height, rh):
        for xx in range(0, img.width, rw):
            cell = img.crop((xx, yy, xx + rw, yy + rh))
            m = mask_cell
            a = Image.composite(cell.getchannel("A"), Image.new("L", (rw, rh), 0), m)
            cell.putalpha(a)
            out.paste(cell, (xx, yy))
    return out


def grade(img: Image.Image, brightness: float, saturation: float) -> Image.Image:
    arr = np.asarray(img).astype(np.float32)
    rgb = arr[..., :3]
    lum = (rgb * np.array([0.299, 0.587, 0.114], np.float32)).sum(axis=2, keepdims=True)
    rgb = lum + (rgb - lum) * saturation
    rgb *= brightness
    arr[..., :3] = np.clip(rgb, 0, 255)
    return Image.fromarray(arr.astype(np.uint8), "RGBA")


def wall_anchor(alpha_cell: np.ndarray) -> list[int]:
    """Costura vertical de la esquina concava: x central donde el
    perfil inferior forma la muesca (apice), y de esa muesca."""
    h, w = alpha_cell.shape
    col_has = (alpha_cell > 12).any(axis=0)
    ymax = np.where(col_has, np.argmax(np.flipud(alpha_cell > 12), axis=0), -1)
    ymax = h - 1 - ymax
    lo, hi = w // 3, 2 * w // 3
    cx = lo + int(np.argmin(ymax[lo:hi]))
    return [cx, int(ymax[cx])]


def tile_anchor(alpha_cell: np.ndarray) -> list[int]:
    """Vertice inferior del contenido opaco: (x media de la banda
    inferior, y maxima) dentro de la celda. Es el punto de apoyo
    para anclar el sprite a la celda isometrica."""
    ys, xs = np.where(alpha_cell > 12)
    if len(xs) == 0:
        h, w = alpha_cell.shape
        return [w // 2, h - 1]
    ymax = int(ys.max())
    band = xs[ys >= ymax - 2]
    return [int(round(float(band.mean()))), ymax]


def read_tsx_meta(png_path: Path) -> dict:
    """Metadatos del TSX hermano (tilewidth/columns/trans), si existe."""
    slug = png_path.stem
    hits = list(FLOORS_DIR.rglob(slug + ".tsx")) + \
        list(OBJECTS_DIR.rglob(slug + ".tsx"))
    if not hits:
        return {}
    root = ET.parse(hits[0]).getroot()
    img = root.find("image")
    return {
        "tsx": hits[0].name,
        "tilewidth": int(root.get("tilewidth", 0)),
        "tileheight": int(root.get("tileheight", 0)),
        "columns": int(root.get("columns", 0)),
        "trans": (img.get("trans") if img is not None else None),
    }


def main() -> None:
    sheets_out = OUT / "sheets"
    props_out = OUT / "props"
    sheets_out.mkdir(parents=True, exist_ok=True)
    props_out.mkdir(parents=True, exist_ok=True)
    catalog: dict = {
        "grid": {"cell_px": [128, 64], "projection": "isometric_2_1"},
        "license": "CC0 1.0 (Screaming Brain Studios)",
        "modules": [],
    }

    for mod_id, src, (rw, rh), bg, (bright, sat) in SHEETS:
        assert src.exists(), src
        raw = Image.open(src)
        if bg == "magenta":
            keyed = key_magenta(raw)
        elif bg == "black_cells":
            keyed = flood_key_black_cells(raw, rw, rh)
        else:
            keyed = flood_key_black(raw)
        keyed = grade(keyed, bright, sat)
        if mod_id.startswith(("wall_", "corner_stone")) and (rw, rh) in WALL_POLYS:
            if not mod_id.startswith("corner"):
                keyed = apply_cell_mask(keyed, rw, rh)
        dest = sheets_out / (mod_id + ".png")
        keyed.save(dest)
        cols, rows = keyed.width // rw, keyed.height // rh
        alpha = np.asarray(keyed.getchannel("A"))
        transparent_pct = 100.0 * float((alpha < 12).sum()) / alpha.size
        entry = {
            "id": mod_id,
            "sheet": f"assets/iso/sheets/{mod_id}.png",
            "source": str(src.relative_to(ROOT)),
            "region_px": [rw, rh],
            "columns": cols,
            "rows": rows,
            "tiles": cols * rows,
            "bg_key": bg,
            "grade": [bright, sat],
            "transparent_pct": round(transparent_pct, 1),
            "tsx": read_tsx_meta(src),
        }
        if mod_id.startswith("floor_"):
            entry.update({"kind": "floor", "height_class": "floor",
                          "orientation": "any", "connections": [],
                          "footprint": "cell"})
        elif mod_id.startswith("terrain"):
            entry.update({"kind": "terrain", "height_class": "low_edge",
                          "orientation": "any", "connections": [],
                          "footprint": "cell"})
        elif mod_id.startswith("corner"):
            # hoj corruptas de esquina: en realidad son pilares
            anchors = []
            for r in range(rows):
                row_anchors = []
                for c in range(cols):
                    cell = alpha[r * rh:(r + 1) * rh, c * rw:(c + 1) * rw]
                    row_anchors.append(tile_anchor(cell))
                anchors.append(row_anchors)
            entry.update({
                "kind": "pillar", "height_class": "wall_high",
                "orientation": "any", "connections": [],
                "footprint": [0.5, 0.32, 0.62, 0.5, 0.5, 0.68, 0.38, 0.5],
                "anchors_px": anchors,
            })
        else:
            # esquinas concavas de habitacion (caras NW y NE)
            height = "wall_low" if "_flat_" in mod_id else "wall_high"
            anchors = []
            for r in range(rows):
                row_anchors = []
                for c in range(cols):
                    cell = alpha[r * rh:(r + 1) * rh, c * rw:(c + 1) * rw]
                    row_anchors.append(wall_anchor(cell))
                anchors.append(row_anchors)
            entry.update({
                "kind": "wall_corner", "height_class": height,
                "orientation": "concave_back",
                "variant_sheet": "SE" if mod_id.endswith("_se") else "SW",
                "connections": ["NW", "NE"],
                "footprint": [0.5, 0.0, 1.0, 0.5, 0.75, 0.5,
                              0.5, 0.25, 0.25, 0.5, 0.0, 0.5],
                "anchors_px": anchors,
            })
        catalog["modules"].append(entry)
        print(f"{mod_id}: {keyed.width}x{keyed.height} tiles={cols}x{rows} "
              f"transparente={transparent_pct:.1f}% tsx={entry['tsx'].get('trans')}")

    # Hojas rectas derivadas: cada cara de la esquina como tile recto
    # anclado en la misma costura (encadenables por celda).
    for src_id, side in [("wall_thick_stone_se", "NE"), ("wall_thick_stone_se", "NW")]:
        src_sheet = Image.open(sheets_out / (src_id + ".png"))
        rw, rh = 144, 100
        seam_x = WALL_ANCHORS[(rw, rh)][0]
        derived = Image.new("RGBA", src_sheet.size, (0, 0, 0, 0))
        cols, rows = src_sheet.width // rw, src_sheet.height // rh
        for r in range(rows):
            for c in range(cols):
                tile = src_sheet.crop((c * rw, r * rh, (c + 1) * rw, (r + 1) * rh))
                arr = np.array(tile)
                if side == "NE":
                    arr[:, :seam_x] = 0
                else:
                    arr[:, seam_x + 1:] = 0
                derived.paste(Image.fromarray(arr, "RGBA"), (c * rw, r * rh))
        did = f"wall_thick_side_{side.lower()}"
        derived.save(sheets_out / (did + ".png"))
        catalog["modules"].append({
            "id": did, "sheet": f"assets/iso/sheets/{did}.png",
            "source": f"derivado de {src_id} (cara {side}, mascara poligonal; NW desde SE para igualar la esquina)",
            "kind": "wall_straight", "height_class": "wall_high",
            "orientation": side, "connections": [side],
            "region_px": [rw, rh], "columns": cols, "rows": rows,
            "tiles": cols * rows, "bg_key": "magenta",
            "anchors_px": [[list(WALL_ANCHORS[(rw, rh)])] * cols for _ in range(rows)],
            "footprint": {"NE": [0.5, 0.0, 1.0, 0.5, 0.75, 0.5, 0.5, 0.25],
                          "NW": [0.5, 0.0, 0.0, 0.5, 0.25, 0.5, 0.5, 0.25]}[side],
        })
        print(f"{did}: hoja recta derivada (cara {side})")

    # Object Pack: estos dos atlas se procesan por celdas para eliminar
    # la clave negra declarada en TSX sin borrar sombras oscuras internas.
    for mod_id, src, (rw, rh), (bright, sat), role in OBJECT_ATLASES:
        assert src.exists(), src
        keyed = flood_key_black_cells(Image.open(src), rw, rh)
        keyed = grade(keyed, bright, sat)
        dest = sheets_out / (mod_id + ".png")
        keyed.save(dest)
        cols, rows = keyed.width // rw, keyed.height // rh
        entry = {
            "id": mod_id,
            "sheet": f"assets/iso/sheets/{mod_id}.png",
            "source": str(src.relative_to(ROOT)),
            "region_px": [rw, rh],
            "columns": cols,
            "rows": rows,
            "tiles": cols * rows,
            "bg_key": "black_cells",
            "grade": [bright, sat],
            "tsx": read_tsx_meta(src),
            "kind": "object_atlas",
            "height_class": role,
            "orientation": "any",
            "connections": [],
            "footprint": None,
        }
        catalog["modules"].append(entry)
        print(f"{mod_id}: {keyed.width}x{keyed.height} tiles={cols}x{rows} role={role}")

    for prop_id, src, (cc, cr), cell in PROP_SLICES:
        assert src.exists(), src
        sheet = grade(flood_key_black(Image.open(src)), 0.92, 0.95)
        _arr = np.array(sheet)
        _arr[(_arr[..., :3].max(axis=2) < 8) & (_arr[..., 3] > 0), 3] = 0
        sheet = Image.fromarray(_arr, "RGBA")
        tile = sheet.crop((cc * cell, cr * cell, (cc + 1) * cell, (cr + 1) * cell))
        dest = props_out / (prop_id + ".png")
        tile.save(dest)
        catalog["modules"].append({
            "id": prop_id, "kind": "prop", "height_class": "prop",
            "orientation": "any", "connections": [],
            "texture": f"assets/iso/props/{prop_id}.png",
            "source": str(src.relative_to(ROOT)),
            "cell_px": [cell, cell],
            "anchor_px": tile_anchor(np.asarray(tile.getchannel("A"))),
            "footprint": [0.18, 0.55, 0.82, 0.55, 0.65, 0.85, 0.35, 0.85],
            "bg_key": "black_flood",
        })
        print(f"{prop_id}: recorte de {src.name} celda {(cc, cr)}")

    (OUT / "iso_catalog.json").write_text(
        json.dumps(catalog, indent=1, ensure_ascii=False))
    print(f"Catalogo: {OUT / 'iso_catalog.json'} "
          f"({len(catalog['modules'])} modulos)")


if __name__ == "__main__":
    main()
