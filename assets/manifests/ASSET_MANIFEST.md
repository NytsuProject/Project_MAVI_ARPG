# Registro de assets generados — NÁCAR (docs/22)

Generación: herramienta de imágenes del entorno (IA), siempre durante
el desarrollo, nunca en runtime. Postproceso propio con
`tools/art_prep.py` (chroma-key magenta → transparencia, recorte,
lienzo normalizado, suelos 1024 px). "Prompt" es un resumen fiel del
prompt real usado en cada generación; todos comparten la referencia
`concept_arena.png` y la paleta/materiales de `docs/22`.

## Integrados

| ID | Archivo | Dimensiones finales | Transparencia | Uso | Estado |
|---|---|---|---|---|---|
| ART-REF-01 | `assets/art/reference/concept_arena.png` | 1536×1024 | No | Referencia de estilo (ART-01). **No** es fondo del juego | Generado, revisado (NO integrado como recurso) |
| ART-FLR-01 | `assets/art/environment/floors/floor_wet.png` | 768×768 | No | Suelo jugable (mosaico 3×2 con volteos) en `floor.gd` | Generado, revisado, integrado |
| ART-FLR-02 | `assets/art/environment/floors/floor_salt.png` | 1024×1024 | No | Velo translúcido de sal sobre la arena (`floor.gd`) | Generado, revisado, integrado |
| ART-BG-01 | `assets/art/environment/background/bg_far_ruins.png` | 2048×869 | No | Fondo lejano: ciudad hundida tras el perímetro (`floor.gd`) | Generado, revisado, integrado |
| ART-ARQ-01 | `assets/art/environment/architecture/arch_ruin.png` | 512×512 | Sí | Obstáculo `BlockNorth` (misma huella 130×64) | Generado, revisado, integrado |
| ART-ARQ-02 | `assets/art/environment/architecture/column_broken.png` | 512×512 | Sí | Obstáculo `BlockSouth` (misma huella 130×64) | Generado, revisado, integrado |
| ART-ARQ-03 | `assets/art/environment/architecture/wall_segment.png` | 512×512 | Sí | Muros perimetrales (textura repetida; mismas huellas VS-01) | Generado, revisado; **sustituido por REF-ARQ-02 en docs/23** (se conserva en el repo, ya no se usa en escena) |
| ART-ARQ-04 | `assets/art/environment/architecture/altar.png` | 512×512 | Sí | Decoración exterior norte (`DecorAltarN`, sin colisión) | Generado, revisado, integrado |
| ART-ARQ-05 | `assets/art/environment/architecture/monolith.png` | 512×512 | Sí | Decoración exterior este (`DecorMonolithE`, sin colisión) | Generado, revisado, integrado con otro rol* |
| ART-ARQ-06 | `assets/art/environment/architecture/column_tall.png` | 512×512 | Sí | Decoración exterior oeste (`DecorFallenColumnW`, sin colisión) | Generado, revisado, integrado con otro rol* |

\* ART-ARQ-05 salió como **pareja de losas** (no monolito único) y
ART-ARQ-06 como columna **tumbada** (no vertical): se descartan para el
rol previsto (obstáculo único/columna vertical) y se reutilizan como
decoración exterior, donde el resultado es coherente. Si se quiere un
monolito único o una columna vertical, se regeneran en la ronda
siguiente (ver Prompts).

| ART-DEC-01 | `assets/art/environment/props/salt_crystals.png` | 384×384 | Sí | Decoración perimetral interior (x2) | Generado, revisado, integrado |
| ART-DEC-02 | `assets/art/environment/props/rusted_anchor.png` | 384×384 | Sí | Decoración sureste interior | Generado, revisado, integrado |
| ART-DEC-03 | `assets/art/environment/props/coral_cluster.png` | 384×384 | Sí | Decoración noroeste interior | Generado, revisado, integrado |
| ART-DEC-04 | `assets/art/environment/props/statue_fragment.png` | 384×384 | Sí | Decoración exterior oeste (monumental) | Generado, revisado, integrado |
| ART-DEC-05 | `assets/art/environment/props/ritual_lamp.png` | 384×384 | Sí | Decoración oeste interior (luz turquesa) | Generado, revisado, integrado |
| ART-CHA-00 | `assets/art/characters/custodian/custodian_idle.png` | 448×358 | Sí | Custodio: reposo (2ª generación, misma silueta) | Generado, revisado, integrado |
| ART-CHA-01 | `assets/art/characters/custodian/custodian_run.png` | 448×358 | Sí | Custodio: carrera | Generado, revisado, integrado |
| ART-CHA-02 | `assets/art/characters/custodian/custodian_attack.png` | 448×358 | Sí | Custodio: ataque básico | Generado, revisado, integrado |
| ART-CHA-03 | `assets/art/characters/custodian/custodian_lunge.png` | 448×358 | Sí | Custodio: Estocada | Generado, revisado, integrado |
| ART-CHA-04 | `assets/art/characters/custodian/custodian_dodge.png` | 448×358 | Sí | Custodio: esquiva (+ estelas) | Generado, revisado, integrado |
| ART-CHA-05 | `assets/art/characters/custodian/custodian_hurt.png` | 448×358 | Sí | Custodio: impacto | Generado, revisado, integrado |
| ART-CHA-06 | `assets/art/characters/custodian/custodian_dead.png` | 448×358 | Sí | Custodio: muerte (tendida) | Generado, revisado, integrado |
| ART-ENE-01 | `assets/art/characters/enemies/salt_stalker/salt_stalker_idle.png` | 448×358 | Sí | Hostigador de Sal: reposo | Generado, revisado, integrado |
| ART-ENE-02 | `assets/art/characters/enemies/salt_stalker/salt_stalker_attack.png` | 448×358 | Sí | Hostigador de Sal: ataque (doble hoja) | Generado, revisado, integrado |
| ART-ENE-03 | `assets/art/characters/enemies/salt_stalker/salt_stalker_dead.png` | 448×358 | Sí | Hostigador de Sal: cadáver (con fade del controlador) | Generado, revisado, integrado |
| ART-ENE-04 | `assets/art/characters/enemies/salt_brute/salt_brute_idle.png` | 512×427 | Sí | Bruto de Salitre: reposo (escudo-losa + mazo) | Generado, revisado, integrado |
| ART-ENE-05 | `assets/art/characters/enemies/salt_brute/salt_brute_attack.png` | 512×427 | Sí | Bruto de Salitre: ataque (mazo en alto) | Generado, revisado, integrado |
| ART-ENE-06 | `assets/art/characters/enemies/salt_brute/salt_brute_dead.png` | 512×427 | Sí | Bruto de Salitre: cadáver (con fade del controlador) | Generado, revisado, integrado |

| ART-VFX-01 | `assets/art/vfx/hit_spark.png` | 512×512 | Sí | Partículas de impacto en enemigos (`enemy_visual.gd`) | Generado, revisado, integrado |
| ART-VFX-02 | `assets/art/vfx/guard_wave.png` | 512×512 | Sí | Onda/discco de energía al ganar Guardia (`player_visual.gd`) | Generado, revisado, integrado con otro rol* |
| ART-VFX-03 | `assets/art/vfx/salt_burst.png` | 512×512 | Sí | Estallido de sal al morir un enemigo | Generado, revisado, integrado |
| ART-VFX-04 | `assets/art/vfx/ritual_circle.png` | 512×512 | Sí | Círculo del refugio (`floor.gd`) | Generado, revisado, integrado** |
| ART-UI-01 | `assets/art/ui/icon_basic.png` | 512×512 | Sí | Icono del slot básico | Generado, revisado, integrado |
| ART-UI-02 | `assets/art/ui/icon_estocada.png` | 512×512 | Sí | Icono del slot Estocada | Generado, revisado, integrado |
| ART-UI-03 | `assets/art/ui/icon_dodge.png` | 512×512 | Sí | Icono del slot esquiva | Generado, revisado, integrado |
| ART-UI-04 | `assets/art/ui/panel_frame.png` | 1024×640 | Sí | Marco nine-slice de paneles del HUD (sin texto) | Generado, revisado, integrado |

\* `guard_wave` salió como disco elíptico luminoso en vez de anillo;
se usa como onda expansiva del HUD de Guardia (escala+fade), donde
funciona como disco de energía. \*\* `ritual_circle` traía dos arcos
laterales cortados por el borde: se recortó al anillo central.

## Prompts (resumen por familia)

- **ART-REF-01:** arena circular de ruinas marítimas inundadas vista
  cenital oblicua (~60°), arquitectura monumental, medallón central,
  ciudad hundida al fondo, paleta petróleo profundo/verde abisal/
  turquesa/bronce/marfil/nácar, luz cinematográfica, sin personajes
  ni texto.
- **ART-FLR-01:** textura cuadrada tileable, superficie plana cenital
  a cuadro completo: losas oscuras agrietadas y mojadas, vetas de
  bronce y fragmentos de nácar escasos, sin horizonte ni objetos.
- **ART-FLR-02:** ídem con costras de sal marfil dominantes y
  cristales turquesa en las grietas.
- **ART-BG-01:** panorámica muy ancha de ciudad antigua hundida:
  siluetas de arcos, estatuas colosales y torres en mar turquesa
  oscuro entre niebla, sin primer plano.
- **ART-ARQ-01…06:** pieza arquitectónica única, centrada, vista tres
  cuartos para cámara cenital oblicua, materiales de la referencia
  (piedra húmeda petróleo, sal marfil, bronce con pátina, nácar),
  aislada sobre fondo magenta puro `#FF00FF`, sin suelo/sombra/texto.


## Refinamiento visual (docs/23, sesión 2027-01-01)

Presupuesto de la sesión: 3/10 imágenes generadas (contador
explícito). Los 3 atlases crudos quedan en
`assets/art/reference/` (excluidos del export web). Postproceso con
`tools/refinement_prep.py` (chrom-key con desparramado, recorte por
mitades/cuadrantes, aplanado por columnas del recto y limpieza de
flecos; piezas de muro a 384 px). Sin generación nueva en
personajes/VFX: contraste por shader y recoloreo de bursts.

| ID | Archivo | Dimensiones finales | Transparencia | Uso | Estado |
|---|---|---|---|---|---|
| REF-UI-01 | `assets/art/reference/orb_frames_atlas.png` | 1280×720 | No | Atlas fuente (imagen 1/10): 2 marcos de orbe huecos | Generado, revisado (fuente; no integrado directo) |
| REF-UI-02 | `assets/art/ui/orb_life_frame.png` | 256×256 | Sí | Marco del orbe de VIDA (`HudOrb`, bronce/rojo) | Generado, revisado, integrado |
| REF-UI-03 | `assets/art/ui/orb_guard_frame.png` | 256×256 | Sí | Marco del orbe de GUARDIA (`HudOrb`, turquesa/nácar) | Generado, revisado, integrado |
| REF-ARQ-01 | `assets/art/reference/wall_kit_atlas.png` | 1280×720 | No | Atlas fuente (imagen 2/10): kit 2×2 de muros | Generado, revisado (fuente; no integrado directo) |
| REF-ARQ-02 | `assets/art/environment/architecture/wall_straight.png` | 384×213 | Sí | Muros perimetrales tileados (aplanado por columnas; `VisualObstacle.tile_visual`) | Generado, revisado, integrado |
| REF-ARQ-03 | `assets/art/environment/architecture/wall_corner.png` | 384×236 | Sí | 4 vértices del perímetro (este con `flip_visual_h`) | Generado, revisado; **sustituido por REF2-ARQ-01 (torreones)** en la ronda 2 de docs/23; se conserva en el repo |
| REF-ARQ-04 | `assets/art/environment/architecture/wall_terminal.png` | 384×266 | Sí | Ruinas terminales exteriores O/E (este con `flip_visual_h`) | Generado, revisado, integrado |
| REF-ARQ-05 | `assets/art/environment/architecture/wall_damaged.png` | 384×270 | Sí | Ruina dañada exterior NE | Generado, revisado, integrado |
| REF-UI-04 | `assets/art/reference/future_icons_atlas.png` | 1280×720 | No | Atlas fuente (imagen 3/10): iconos futuros VS-02 | Generado, revisado (fuente; no integrado directo) |
| REF-UI-05 | `assets/art/ui/icon_barrido.png` | 256×256 | Sí | Icono Barrido (ola creciente); slot BLOQUEADO (VS-02) | Generado, revisado; **sustituido por REF2-UI-01 (v2)** en la ronda 2 de docs/23 |
| REF-UI-06 | `assets/art/ui/icon_muro.png` | 256×256 | Sí | Icono Muro Andante (losa con núcleo); slot BLOQUEADO (VS-02) | Generado, revisado, integrado |

Notas: `hit_spark.png`/`salt_burst.png` (ART-04) se recolorearon por
código (morado ajeno a la paleta → gris-turquesa) sin consumir
imágenes; las variantes espejo de muro no se generaron como
archivos (`flip_visual_h` en `VisualObstacle`). `stat_bar.gd` deja
de usarse (sustituido por `HudOrb`); el archivo se conserva.


## Refinamiento visual — ronda 2 (docs/23 §9, misma sesión)

Autorización del usuario para continuar la generación hasta 10
imágenes antes de volver a pedir permiso. Consumidas en esta
ronda: **6** (total de sesión **9/10**; la 10.ª queda en reserva).

| ID | Archivo | Dimensiones finales | Transparencia | Uso | Estado |
|---|---|---|---|---|---|
| REF2-ARQ-01 | `assets/art/environment/architecture/wall_turret.png` | 539×512 | Sí | Torreones de las 4 esquinas (imagen 4/10) | Generado, revisado, integrado |
| REF2-ARQ-01f | `assets/art/reference/wall_turret_atlas.png` | 1280×720 | No | Atlas fuente (imagen 4/10) | Generado (fuente; no integrado directo) |
| REF2-ARQ-02 | `assets/art/environment/architecture/wall_straight_b.png` | 384×233 | Sí | Variante B alterna del tileo de muros A/B (imagen 5/10) | Generado, revisado, integrado |
| REF2-ARQ-02f | `assets/art/reference/wall_straight_b_atlas.png` | 1280×720 | No | Atlas fuente (imagen 5/10) | Generado (fuente) |
| REF2-UI-01 | `assets/art/ui/icon_barrido.png` (v2) | 256×256 | Sí | Icono Barrido horizontal; slot bloqueado VS-02 (imagen 6/10; sustituye REF-UI-05 v1) | Generado, revisado, integrado |
| REF2-UI-01f | `assets/art/reference/barrido_icon_v2_atlas.png` | 1280×720 | No | Atlas fuente (imagen 6/10) | Generado (fuente) |
| REF2-VFX-01 | `assets/art/vfx/guard_wave.png` (v2) | 512×512 | Sí | Anillo elíptico de Guardia del Custodio (imagen 7/10; sustituye al disco de ART-04) | Generado, revisado, integrado |
| REF2-VFX-01f | `assets/art/reference/guard_ring_atlas.png` | 1280×720 | No | Atlas fuente (imagen 7/10) | Generado (fuente) |
| REF2-VFX-02 | `assets/art/vfx/hit_spark.png` (v2) | 512×512 | Sí | Chispa de impacto al dañar enemigos (imagen 8/10; sustituye a ART-04) | Generado, revisado, integrado |
| REF2-VFX-02f | `assets/art/reference/hit_spark_v2_atlas.png` | 1280×720 | No | Atlas fuente (imagen 8/10) | Generado (fuente) |
| REF2-UI-02 | `assets/art/ui/custodian_portrait.png` | 256×256 | Sí | Retrato del Custodio en la pantalla de muerte (imagen 9/10) | Generado, revisado, integrado |
| REF2-UI-02f | `assets/art/reference/custodian_portrait_atlas.png` | 1280×720 | No | Atlas fuente (imagen 9/10) | Generado (fuente) |

Postproceso reproducible: `tools/refinement_prep_round2.py`.

## Descartados

| Candidato | Motivo |
|---|---|
| `column_tall` como columna vertical | La generación la entregó tumbada en diagonal y tocando el borde del encuadre; se reutiliza como columna caída decorativa |
| `monolith` como obstáculo único | La generación entregó dos losas separadas; se reutiliza como pareja decorativa exterior |
| `custodian_idle.png` (1ª generación; eliminada) | Fondo de escena púrpura no recortable (el chroma no lo separa): se regenera en la siguiente ronda; `run` cubre el reposo interinamente |
| `floor_base.png` (generado y descartado; no se conserva en el repo) | Su patrón de medallones/compases repetido se lee como mosaico decorativo demasiado regular para el suelo base |

## Estado final de producción

Generación completa (4 rondas, límite de 10 imágenes/turno de la
herramienta): referencia, suelos, fondo, arquitectura, props,
personajes (Custodio 7 poses; Hostigador y Bruto 3 cada uno), VFX e
UI. Integración ART-05 y optimización ART-06 aplicadas en esta
entrega: lienzos de personaje reducidos a su tamaño de pantalla
(Custodio/Hostigador 448×358, Bruto 512×427, pivotes corregidos) y
`assets/art/reference/*` excluido del paquete de export web
(`export_presets.cfg`), con el tamaño resultante verificado en CI.

Pendiente fuera de esta entrega: confirmación visual del usuario en
la URL publicada tras el merge, y VS-02 (nuevos iconos de Barrido/
Muro, arboles y conductos) segun `docs/19` §12.
