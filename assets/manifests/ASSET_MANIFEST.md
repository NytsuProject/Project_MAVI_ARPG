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
| ART-ARQ-03 | `assets/art/environment/architecture/wall_segment.png` | 512×512 | Sí | Muros perimetrales (textura repetida; mismas huellas VS-01) | Generado, revisado, integrado |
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
| ART-CHA-00 | `assets/art/characters/custodian/custodian_idle.png` | 640×512 | Sí | Custodio: reposo (2ª generación, misma silueta) | Generado, revisado, integrado |
| ART-CHA-01 | `assets/art/characters/custodian/custodian_run.png` | 640×512 | Sí | Custodio: carrera | Generado, revisado, integrado |
| ART-CHA-02 | `assets/art/characters/custodian/custodian_attack.png` | 640×512 | Sí | Custodio: ataque básico | Generado, revisado, integrado |
| ART-CHA-03 | `assets/art/characters/custodian/custodian_lunge.png` | 640×512 | Sí | Custodio: Estocada | Generado, revisado, integrado |
| ART-CHA-04 | `assets/art/characters/custodian/custodian_dodge.png` | 640×512 | Sí | Custodio: esquiva (+ estelas) | Generado, revisado, integrado |
| ART-CHA-05 | `assets/art/characters/custodian/custodian_hurt.png` | 640×512 | Sí | Custodio: impacto | Generado, revisado, integrado |
| ART-CHA-06 | `assets/art/characters/custodian/custodian_dead.png` | 640×512 | Sí | Custodio: muerte (tendida) | Generado, revisado, integrado |
| ART-ENE-01 | `assets/art/characters/enemies/salt_stalker/salt_stalker_idle.png` | 640×512 | Sí | Hostigador de Sal: reposo | Generado, revisado, integrado |
| ART-ENE-02 | `assets/art/characters/enemies/salt_stalker/salt_stalker_attack.png` | 640×512 | Sí | Hostigador de Sal: ataque (doble hoja) | Generado, revisado, integrado |
| ART-ENE-03 | `assets/art/characters/enemies/salt_stalker/salt_stalker_dead.png` | 640×512 | Sí | Hostigador de Sal: cadáver (con fade del controlador) | Generado, revisado, integrado |
| ART-ENE-04 | `assets/art/characters/enemies/salt_brute/salt_brute_idle.png` | 768×640 | Sí | Bruto de Salitre: reposo (escudo-losa + mazo) | Generado, revisado, integrado |
| ART-ENE-05 | `assets/art/characters/enemies/salt_brute/salt_brute_attack.png` | 768×640 | Sí | Bruto de Salitre: ataque (mazo en alto) | Generado, revisado, integrado |
| ART-ENE-06 | `assets/art/characters/enemies/salt_brute/salt_brute_dead.png` | 768×640 | Sí | Bruto de Salitre: cadáver (con fade del controlador) | Generado, revisado, integrado |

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

## Descartados

| Candidato | Motivo |
|---|---|
| `column_tall` como columna vertical | La generación la entregó tumbada en diagonal y tocando el borde del encuadre; se reutiliza como columna caída decorativa |
| `monolith` como obstáculo único | La generación entregó dos losas separadas; se reutiliza como pareja decorativa exterior |
| `custodian_idle.png` (1ª generación; eliminada) | Fondo de escena púrpura no recortable (el chroma no lo separa): se regenera en la siguiente ronda; `run` cubre el reposo interinamente |
| `floor_base.png` (generado y descartado; no se conserva en el repo) | Su patrón de medallones/compases repetido se lee como mosaico decorativo demasiado regular para el suelo base |

## Pendiente de generar (siguiente ronda)

Personajes completados en la ronda 3: Custodio con su set completo
(reposo regenerado, carrera, básico, estocada, esquiva, impacto,
muerte) y Hostigador/Bruto con reposo/ataque/cadáver integrados en
`enemy_visual.gd` (los dibujos procedurales por rol se retiraron).

El límite de la herramienta es de 10 imágenes por turno; esta entrega
quedó en el lote de escenario. Pendiente, con el mismo prompt
compartido y la referencia ART-REF-01:

- Enemigos: Hostigador de Sal
  (reposo/ataque/muerte) en `characters/enemies/salt_stalker/`;
  Bruto de Salitre (reposo/ataque/muerte) en
  `characters/enemies/salt_brute/`.
- VFX: `vfx/hit_spark.png`, `vfx/guard_wave.png`, `vfx/salt_burst.png`,
  `vfx/ritual_circle.png`.
- UI: `ui/icon_basic.png`, `ui/icon_estocada.png`, `ui/icon_dodge.png`,
  `ui/panel_frame.png` (sin texto en las imágenes).

Hasta entonces, personajes/enemigos/HUD conservan el visual de
docs/21 (estado intermedio declarado en docs/22 §7).
