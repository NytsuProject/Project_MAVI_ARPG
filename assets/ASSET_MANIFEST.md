# Catálogo de paquetes descargados — `Recursos Graficos - Assets`

Origen: packs **Screaming Brain Studios (SBS)** incorporados al repo
en la carpeta raíz `Recursos Graficos - Assets` (commit `8d59abf`
«Recursos de escenarios»). Carpeta fuente: **no se modifica**; los
recursos integrados se copiarán a `assets/iso/` en MAP-01 con su
postproceso (fondo magenta/negro → transparencia, grado de paleta).
Este catálogo surge de la auditoría MAP-00
(`docs/24_GENERACION_PROCEDURAL_MAPAS_25D.md`), con inspección
visual real (hojas de contacto de los 285 PNG; montaje resumen en
`docs/assets/map00_overview.png`).

**Licencia de los 10 paquetes: CC0 1.0 Universal (dominio público)**,
verificada en cada `License.txt` (uso comercial permitido, sin
restricciones, atribución opcional). Screaming Brain Studios.
Stone Soup deriva de Dungeon Crawl Stone Soup (CC0, vía
OpenGameArt); su `Readme.txt` lo declara expresamente.

## Inventario (486 archivos, ~80 MB)

| Paquete | Archivos | Formatos | Contenido verificado |
|---|---:|---|---|
| Floor Tiles Large 256×128 | 57 | 28 PNG 768×768 + TSX + License | Hojas de suelos iso 256×128 (18 tiles por hoja, 3 cols) en Exterior/Interior: Dry, Elements, Flora, Grass, Ice, Rocky, Stones, Brick, Grill, Metal, Pattern, Stone. Fondo magenta (`trans=ff00ff` en TSX) |
| Floor Tiles Small 128×64 | 57 | 28 PNG 384×384 + TSX + License | Las mismas hojas a mitad de escala (tile 128×64) |
| Wall Pack Large | 43 | 42 PNG + License | Flat 128×192 y Thick 144×200 (hojas 768×768 / 864×800 / esquinas 960×400): rectos SE/SW, esquinas SE/SW, variantes WindowA/B en Brick/Stone/Wood. Sin TSX |
| Wall Pack Small | 43 | 42 PNG + License | Ídem a mitad: Flat 64×96, Thick 72×100, esquinas 72×100 |
| Object Pack | 51 | 26 PNG + TSX + License | Crates Metal/Wood (128 y 64), Copings (remates de muro), Stairs Brick/Stone/Wood ×6 variantes ×4 orientaciones, Temple Kit (muros bajos, esquinas, pilares) + demo montada. Fondo negro |
| Overworld Pack Large | 21 | 10 PNG + License | Terrenos Flat (256×128) y Thick con falda lateral (256×~144): Forest, Terrain 1–3, Water |
| Overworld Pack Small | 21 | 10 PNG + License | Ídem a mitad (128×64 / 128×72) |
| Stone Soup | 183 | 95 PNG + ~85 TSX + License/Readme | Hojas pixel-art iso 64×32 (suelos, ~45 temas) y bloques-cubo 64×64 (muros, ~35 temas: Full/Half + overlay «top face» bajo cada bloque) + antorchas 32×48. Fondo magenta |
| Town Pack | 5 | 4 PNG + License | Building Tiles 64×96 (3 hojas 1152×768 de fachadas) + Roof Tiles 143×92 |
| Town Examples | 5 | 1 TMX + 3 TSX + License | Mapa Tiled ejemplo 50×50 iso 128×64 («Walls and Offsets») con capas Ground y edificios |

Totales por extensión: 285 PNG · 188 TSX · 2 TMX · 11 TXT.

## Familias visuales y perspectiva

Todo el material es **isométrico 2:1** (rombos 2:1), en dos
escalas hermanas (Large = 2× Small en píxeles, mismo diseño):

- **Suelos/terrenos:** rombos 256×128 (Large) / 128×64 (Small);
  Overworld Thick añade falda lateral (borde de terreno elevado).
- **Muros:** piezas por orientación (SE/SW) con altura aparente:
  Flat (sin grosor superior visible) y Thick (con cara superior);
  esquinas SE/SW dedicadas; variantes con ventana. Pivote en la
  esquina inferior del rombo de huella.
- **Objetos:** cajas iso, remates (copings), escaleras en 4
  orientaciones, kit de templo (muros bajos + pilares) con demo.
- **Stone Soup:** bloques-cubo 64×64 con suelo 64×32; sistema
  Full/Half + top-face overlay (equivalente a Thick/Flat).

Iluminación foto-texturizada coherente dentro de SBS (luz desde
arriba-izquierda en las hojas); Stone Soup es pixel-art
procedente de un roguelike (luz distinta, grano de píxel visible);
Town es plano/colorido «de ciudad».

## Compatibilidad

| Combinación | Veredicto |
|---|---|
| SBS **Small** completo (suelos 128×64 + muros 72×100 + objetos 64 + overworld small) | ✅ Diseñado para componer; grid único 128×64; proporciones vs actor actual (66 px): muro ≈1,5× el Custodio |
| SBS **Large** (256×128 / 144×200 / 128) | ✅ Internamente coherente, pero es la misma identidad al doble de escala: el actor actual quedaría diminuto; reservado para arenas de jefe a otra distancia de cámara |
| SBS Small + Town Pack | ⚠️ Misma retícula, pero tema/estilo de ciudad colorida frente a ruinas foto-texturizadas: no mezclar en la identidad principal |
| SBS (foto) + Stone Soup (píxel) | ❌ Perspectivas compatibles (2:1) pero lenguaje incompatible (fototextura vs pixel-art): separar; Stone Soup solo como tema alternativo completo |
| Overworld Thick + suelos SBS | ✅ Los Thick comparten retícula y están pensados como bordes/elevaciones del mismo sistema |

## Kit principal seleccionado para NÁCAR (MAP-01)

- **Suelos:** Floor Small — Interior Stone / Pattern + Exterior
  Stones/Rocky (familias oscuras; grado de paleta en el kit).
- **Muros:** Wall Small **Thick Stone** (72×100) SE/SW + esquinas
  y WindowB donde encaje; Flat Stone como muro bajo.
- **Objetos:** Object Pack Small (crates 64, copings 64, escaleras
  Stone 64) + Temple Kit (pilares/muros bajos) con cautela de escala.
- **Terreno:** Overworld Small Thick para bordes elevados.

## Faltantes del kit modular (a generar o resolver en MAP-01+)

- Puertas/aberturas como pieza (hueco = omitir muro; sin sprite de puerta).
- Arcos (superior de paso) y piezas de primer plano.
- Columnas altas exentas (solo pilares bajos del Temple Kit y esquinas).
- Vegetación como objeto (solo tiles Flora de suelo), agua animada
  (tiles estáticos), props de mazmorra (cofres/barriles/altares: no hay).
- Tramos de escalera dúplex/ descansillos (las escaleras son tramos rectos).
- Variantes deterioradas con nombre propio (el desgaste viene de la
  elección de familia de suelo y de los Thick dañados de Overworld).

## Notas de integración

- Las hojas traen fondo **magenta** (`trans=ff00ff`) o **negro**
  (Object Pack/Overworld Flat): el kit debe pasar chroma-key a
  transparencia antes de construir los TileSet (pipeline en MAP-01).
- Los TSX de Tiled no los lee Godot directamente: se reconstruyen
  como `TileSet` .tres desde las mismas hojas (script de kit en
  MAP-01) leyendo `tilewidth/columns/trans` de cada TSX.
- La carpeta vive dentro de `res://`: Godot la importará entera en
  CI (285 PNG). MAP-01 recomienda excluirla del export
  (`exclude_filter`) y/o `.gdignore` cuando el kit ya esté copiado
  a `assets/iso/`; la carpeta original no se toca en MAP-00.


## Kit procesado MAP-01 (`assets/iso/`)

Salidas reproducibles de `tools/iso_kit_prep.py` (fuente intacta
en `Recursos Graficos - Assets/`). Procedencia, anclas, huella y
metodo de transparencia por modulo: `assets/iso/iso_catalog.json`.
Regenerar: `python3 tools/iso_kit_prep.py` y despues
`python3 tools/iso_tilesets.py`. Licencia: CC0 1.0 (SBS).

| Ruta | Que es |
|---|---|
| `assets/iso/sheets/*.png` (13) | Hojas Small con transparencia real y grado de paleta: 4 suelos, 4 muros/esquinas gruesos, 2 planos, 2 pilares (`corner_*`), 1 terreno |
| `assets/iso/sheets/wall_thick_side_ne.png`, `wall_thick_side_nw.png` | Derivadas MAP-01: caras rectas de la esquina concava (el pack solo trae esquinas) |
| `assets/iso/props/*.png` (4) | Cajas recortadas con ancla propia |
| `assets/iso/iso_catalog.json` | Catalogo estructurado (19 modulos): escala, origen, orientacion, conexiones, altura, huella, fuente, bg_key, TSX |
| `assets/iso/tilesets/*.tres` (6) | TileSets isometricos 128x64 con fisica desde la huella; anclaje de muros pendiente de QA en motor (docs/24 §8.2) |


## Recursos generados MAP-02B (`assets/art/map02b/`)

Dirección artística en `docs/27_MAP02B_DIRECCION_ARTISTICA.md`.
Generados con `generate_image` y procesados con
`tools/map02b_prep.py` (chroma magenta, limpieza de fleco, grade
frío, ancla medida). RAW en `assets/art/map02b/raw/` (fuente,
excluidos del PCK). Detalle por recurso en
`assets/art/map02b/map02b_catalog.json`. Presupuesto de sesión:
6/10 imágenes.

| Ruta | Que es |
|---|---|
| `assets/art/map02b/bg_salinas_horizon.png` | Horizonte costero 2560x1080: mar frio, ciudad hundida, acantilados |
| `assets/art/map02b/sanctuary_bell.png` | Heroe: santuario de la campana (880x1088, ancla (412,1084)) |
| `assets/art/map02b/shipwreck.png` | Pecio tras la orilla oeste (780x613, ancla (131,609)) |
| `assets/art/map02b/pier_debris.png` | Escombros del muelle: ancla, cadenas, maderas (540x443) |
| `assets/art/map02b/salt_cluster.png` | Rocas con sal y cristales (480x392), 3 colocaciones |
| `assets/art/map02b/arch_gate.png` | Arco derruido de la avenida (540x581) |
| `assets/art/map02b/glow_warm.png` | Destello radial procedural para braseros (256x256) |
