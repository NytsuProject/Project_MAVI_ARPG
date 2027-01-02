# 27 — MAP-02B: Las Salinas de Lumbre Rebuilt (dirección artística)

Estado: reconstrucción artística independiente sobre MAP-02A. La
escena principal publicada sigue siendo MAP-02A
(`salinas_lumbre_playtest.tscn`); MAP-02B vive en
`salinas_lumbre_rebuilt.tscn` y solo pasará a principal tras
aceptación expresa del usuario con las capturas de CI revisadas.
MAP-02A se conserva intacta como rollback.

## 1. Auditoría de MAP-02A (Fase 1)

Evidencia tomada del constructor, la escena y la sonda reales:

| Problema | Evidencia en MAP-02A | Corrección MAP-02B |
|---|---|---|
| Geografía de rectángulos | `WALKABLE_REGIONS`: 5 `Rect2i` sobre retícula 27×20 | Silueta costera por cadenas de zona (muelle→avenida→explanada→precinto, ensenada y orilla); retícula 26×17 validada por BFS |
| Jugador perdido / mapa desproporcionado | Extensión pantalla ~3008×1184 px; spawn en un borde con el santuario a ~1800 px | Extensión ~1920×500 px útiles; recorrido este legible desde el spawn (pecio, avenida, arco, enemigos, explanada) |
| Fondo plano único | `bg_far_ruins` fijo en origen, 3440×1720, sin relación con la silueta del mapa | Horizonte nuevo (mar + ciudad hundida) alineado a la extensión real + niebla/motas + falda y espuma animadas del propio borde |
| Mezcla de materiales | Tramo `WindowB` como celda suelta dentro del muro del santuario; patrón ritual con índices dorado/morado (15, 6, 3, 0) | Un solo colorway de muro (índice 0); patrón solo en foco 2×2 con índice 13 (gris sereno) |
| Landmarks como miniaturas | Altar/arco con `display_height` arbitrario sobre celdas de 128 px; monolith/column de docs/23 reutilizados | Héroes generados a escala de composición (santuario 560 px ≈ 5× el Custodio, pecio 400 px) con ancla de apoyo medida |
| Vacío ambiental | ~540 celdas con props aislados sin agrupar por narrativa | Clusters funcionales: muelle (pecio+escombros+cajas), explanada (sal, ruina norte), santuario (braseros, desgaste), orilla/ensenada (sal, espuma) |
| Niveles fingidos | Escaleras/copings decorativos sin jerarquía espacial | Los escalones viven integrados en el héroe del santuario; sin piezas fingidas sueltas |

## 2. Dirección artística (Fase 2)

Paleta (costa fría devastada): piedra gris azulada erosionada,
blancos sucios de sal, verdes minerales tenues solo en la línea
de agua, mar oscuro frío, madera gris envejecida, metal oxidado.
Luz: nublado difuso desde arriba-izquierda; único acento cálido
localizado: los braseros del santuario. Acabado: los sprites
generados llevan un grade frío (0.94/0.95) para casar con las
fototexturas SBS Small del kit.

`material_set` único para la zona (Small, fototexturado):

- Suelo dominante: `floor_stone_02` índice 0 (explanada, precinto).
- Sendero/avenida: `floor_stone_02` índice 1 (losas claras).
- Muelle: `floor_stones_01` índice 10 (adoquín gris).
- Orilla húmeda: `floor_stone_02` índice 3; verdín índice 4 solo
  en celdas junto al vacío (línea de agua).
- Inundado somero: índice 3 junto a la explanada, índice 5 fuera
  (con espuma animada en los bordes frontales).
- Foco ritual: `floor_pattern_01` índice 13 en 2×2 (18–19, 3–4).
- Desgaste: `floor_stone_02` índice 13 en clusters junto a ruinas.
- Muros: `wall_thick_stone_se` + caras NE/NW derivadas, índice 0
  en todo el mapa (sin WindowB, sin mezclar materiales seguidos).
- Pilares: `corner_stone_se` índice 0, solo como terminales y
  braseros — nunca como esquinas.
- Héroes generados: santuario, arco, pecio, escombros, clusters
  de sal (ver §5). Sin Stone Soup, sin Town, sin Large.

Escala de referencia: celda 128×64; Custodio ≈110 px de alto
(~0,86 celdas). El santuario (560 px) es un monumento; el pecio
(400 px de mástil) enmarca la entrada sin tapar al jugador.

## 3. Geografía (silueta y recorrido)

Retícula 26×17, origen (−448,−640); extensión útil en pantalla
≈1920×500 px (panorámica: encaja en 16:9 y ultrawide). Lectura:

- **Oeste (izquierda=pantalla baja-izquierda): muelle.** Adoquines,
  escombros de puerto con huella, cajas del kit. El pecio emerge
  tras la orilla como resto del puerto sepultado.
- **Avenida este** (diagonal c+r=19, sendero claro): guía la
  mirada y el avance; el arco derruido la enmarca a mitad de
  camino. Es también el eje de combate de la sonda (ver §4).
- **Explanada central:** combate despejado; ruina norte con
  pilares terminales y cluster de sal al este como límites
  jugables legibles.
- **Este: ensenada inundada** (suelo oscuro transitable con
  espuma) y, tras ella, el horizonte con la ciudad hundida.
- **Noreste: santuario de la campana** — héroe monumental con
  escalinata, retornos de muro del kit, braseros de luz cálida y
  el anillo ritual sobre el foco de patrón.

La silueta tiene entrantes (ensenada, orilla oeste) y salientes
(terraza del santuario); el vacío es mar/acantilado dibujado por
la falda del borde — no hay colisión invisible: el perímetro
físico sigue la misma arista que la falda visible, y las huellas
de héroes son lazos de segmentos en `MapBoundsCollider`
(visibles con F3).

## 4. Cámara y encuadre

- Sin zoom nuevo: `Camera2D` del jugador a zoom 1.0 con suavizado
  y look-ahead hacia el ratón (compartido con arena/MAP-02A;
  cambiarlo por escena rompería la paridad que exige la sonda).
  A 1152×648 el Custodio ocupa ~17% del alto: suficiente para
  leer combate y entorno, como en la arena aceptada.
- Primera vista (spawn 6,13, mirando este): jugador en el muelle
  con el pecio tras la orilla a la izquierda, escombros y cajas
  en primer plano, avenida que lleva al arco (12,7) con los
  enemigos más allá, muralla derruida al norte de la explanada y
  el mar con la ciudad hundida cerrando el fondo. Dirección de
  avance inequívoca: este.
- Ultrawide (2560×1080, `aspect=expand`): se revela más avenida,
  arco y explanada este; la composición panorámica del mapa está
  diseñada para ese eje. En 1920×1080 el encuadre es intermedio.

## 5. Recursos originales generados (Fase 3)

Generados con el generador de imágenes del entorno (6/10 del
presupuesto de esta sesión; RAW conservados en
`assets/art/map02b/raw/`, excluidos del PCK) y procesados con
`tools/map02b_prep.py` (chroma magenta según el método de
`art_prep`, limpieza de fleco, recorte a silueta, grade frío,
ancla medida). Registro completo en
`assets/art/map02b/map02b_catalog.json`:

| Recurso | Procesado | Uso |
|---|---|---|
| `bg_salinas_horizon.png` | 2560×1080 | Horizonte: mar frío, ciudad hundida a la derecha, acantilados a la izquierda; degradado inferior a mar profundo |
| `sanctuary_bell.png` | 880×1088, ancla (412,1084) | Héroe del santuario (campana en arco roto), 560 px en escena |
| `shipwreck.png` | 780×613, ancla (131,609) | Pecio tras la orilla oeste, 400 px |
| `pier_debris.png` | 540×443, ancla (322,441) | Escombros del muelle (ancla, cadenas, maderas), 210 px |
| `salt_cluster.png` | 480×392, ancla (201,390) | Clusters de sal/roca/cristales en 3 variantes de escala/flip |
| `arch_gate.png` | 540×581, ancla (360,579) | Arco derruido sobre la avenida, 300 px |
| `glow_warm.png` | 256×256 procedural | Destello radial de braseros (pulso animado) |

## 6. Construcción (Fase 4)

Archivos nuevos e independientes (MAP-02A intacta):

- `scripts/maps/salinas_rebuilt_builder.gd` — geografía por
  cadenas, suelos por reglas de zona/vecindad, falda de borde,
  espuma animada, arquitectura del kit, héroes con huella (la
  técnica de merge de segmentos se hereda de MAP-02A).
- `scripts/zones/salinas_rebuilt_zone.gd` — hereda el combate;
  spawns en el eje este; publica `__nacarZoneId =
  'salinas_lumbre_rebuilt'` para la sonda.
- `scripts/visuals/environment/salinas_rebuilt_background.gd` —
  horizonte nuevo + niebla lenta + motas de sal.
- `scenes/zones/salinas_lumbre_rebuilt.tscn`.
- `tests/test_salinas_rebuilt.gd/.tscn` — conectividad BFS (212
  transitables lógicas), spawns, héroes presentes, huellas y
  perímetro (misma comprobación geométrica que MAP-02A).

Capas: fondo lejano → niebla → suelo/falda/espuma → héroes,
muros y props en `Actors` con y-sort por ancla de apoyo →
actores → HUD. Sin shaders nuevos (Compatibility Renderer): la
animación es `_draw` a ~8 fps en falda/espuma/fondo y pulso de
destellos por `modulate`.

## 7. Verificación (Fases 5–6)

- QA de composición en PIL antes de Godot (dos iteraciones: el
  pecio tapaba el spawn y se reubicó tras la orilla; la orilla
  verde se oscureció a piedra húmeda; el patrón ritual pasó de
  dorado/morado a gris sereno).
- `gdparse` + BFS de conectividad en Python sobre las cadenas.
- CI: tests headless MAP-02B y sonda de navegador real sobre el
  export temporal de la escena (Chromium + Firefox, con
  `NACAR_EXPECTED_ZONE_ID=salinas_lumbre_rebuilt`), capturas en
  el artefacto `salinas-rebuilt-screenshots-<run>` y diagnóstico
  comentado en la PR. La sonda principal de MAP-02A no cambia.

Criterios §13 del encargo, con estado honesto: identidad ✓,
composición ✓, encuadre ✓, coherencia de recursos ✓,
arquitectura ✓ (héroe con masa y escalinata), densidad ✓
(clusters por sector), combate ✓ (eje este despejado), profundidad
✓, ambientación ✓, animación ✓ (espuma/niebla/braseros discretos),
legibilidad ✓, rendimiento ✓ (sin efectos nuevos pesados),
colisiones ✓ (falda visible = perímetro físico; huellas F3).
Pendiente de juicio visual del usuario sobre las capturas: el
ajuste fino de escalas y texturas se confirma ahí.

## 8. Limitaciones conocidas

- El movimiento sigue siendo planar: los escalones del santuario
  son visuales (el héroe los integra en su sprite).
- El fondo lejano es una panorámica única; la profundidad se
  construye con falda, espuma, niebla y héroes — no hay
  parallax por capas múltiples todavía.
- La sala no usa TileMapLayer (el constructor dibuja el suelo
  por retícula, como MAP-02A); el anclaje de texturas de muro de
  los TileSets sigue pendiente de QA en editor (docs/24 §8.2).
- La espuma es procedural por geometría (elipses suaves), no una
  textura de agua animada.
- Rama de trabajo: la plataforma de sesión fija la rama actual;
  el trabajo se entrega en PR nueva desde ella tras sincronizar
  con `main` (MAP-02A queda en `main` como rollback). Conflicto
  documentado según AGENTS.md §2: se ejecuta la petición de
  reconstrucción con la opción de menor riesgo disponible.
- La consola del navegador arrastra un error de compilación del
  shader `actor_contrast` preexistente (visto también en
  MAP-01); no es de esta PR y la sonda no lo trata como fallo.
