# 22 — Dirección artística: reconstrucción mediante generación de imágenes

Estado: **completada (ART-01…ART-06) en esta rama; pendiente de PR/merge y de confirmacion visual del usuario (ver §7).**
Sustituye la decisión de presentación de `docs/21` (arte procedural por
geometría en GDScript), rechazada por el usuario. No sustituye la
arquitectura jugable de docs/21: jerarquía Background/Actors, fuente
única de huella en obstáculos, FSM y balance quedan intactos.

Referencia rectora: `assets/art/reference/concept_arena.png`
(ART-01, generada con IA; **solo referencia de estilo**, nunca fondo
directo del juego).

## 1. Mundo e identidad

Una civilización costera monumental desaparecida: templos, estatuas,
columnas y ciudades parcialmente sumergidos, cubiertos de sal durante
siglos. La zona de combate es una plaza ceremonial de esa ciudad, no
una arena cerrada: más allá de los muros se intuyen el mar, los arcos
de puentes rotos y las siluetas de la ciudad hundida entre niebla.

## 2. Paleta (derivada del concepto)

| Rol | Color aprox. |
|---|---|
| Azul petróleo profundo | `#12333A` |
| Verde abisal | `#1E4A44` |
| Turquesa mineral / agua | `#2E7F86` · `#3FA8A0` |
| Azul grisáceo | `#6E7F8A` |
| Bronce envejecido | `#8A6A3B` |
| Oro apagado | `#B08D4C` |
| Marfil salino | `#D8D2BE` |
| Nácar iridiscente | `#A8D8CE` (destellos `#7FE7D2`) |

## 3. Materiales y luz

- **Piedra húmeda oscura y erosionada**, con costras de sal marfil y
  grietas minerales; brillo especular suave de superficie mojada.
- **Bronce oxidado** con pátina turquesa; **nácar** como incrustación
  luminosa escasa (medallones, bosses, filo/energía): acento, no base.
- Luz ambiental difusa y marítima (cielo nublado), clave suave desde
  arriba-izquierda, sombras de contacto bajo cada objeto/personaje.
- Contraste deliberado: suelo oscuro y frío frente a siluetas de
  personaje/enemigo más cálidas o con acentos luminosos.

## 4. Perspectiva, escala y composición

- Vista cenital oblicua de ARPG 2D (~60°): los sprites se generan en
  tres cuartos con los pies como pivote; la arquitectura se ve de
  frente con su base en el suelo.
- Escala monumental: la arquitectura mide 4–10× el Custodio
  (~55 px en pantalla); columnas y estatuas de 220–320 px.
- Capas: (1) fondo lejano de siluetas/ciudad hundida más allá del
  perímetro, (2) arquitectura intermedia que enmarca la plaza,
  (3) suelo jugable con medallón central como vacío compositivo
  intencional, (4) obstáculos/propiedades con orden por Y,
  (5) efectos/atmósfera (partículas, destellos) sin tapar actores.
- El centro de la arena permanece legible y despejado: el vacío es
  composición, no ausencia de diseño.

## 5. Reglas de producción (ART-02…ART-04)

- Todos los assets se generan con la herramienta de imágenes del
  entorno, usando el concepto como referencia visual compartida
  (misma paleta, materiales y luz) y un prompt de objeto único cuando
  el recurso debe ser aislado.
- Sprites aislados: fondo magenta puro chroma-key en origen →
  postproceso a transparencia real (Pillow, `tools/art_prep.py`),
  recorte y lienzo normalizado con pivote en la base. Sin sombras de
  suelo en el sprite: la sombra de contacto se dibuja en Godot.
- **Sin texto en ninguna imagen**: textos, cifras y barras siguen
  siendo nativos de Godot.
- Registro completo en `assets/manifests/ASSET_MANIFEST.md`. Lo
  generado y descartado se anota con su motivo; nada se declara
  integrado sin estar en el proyecto y usado por una escena.
- Tamaños acotados (sprites ≤768 px, suelos 1024 px) para respetar el
  objetivo de export web de `docs/10` (<20 MB comprimido ideal).

## 6. Colisiones y profundidad (invariantes)

- Las huellas físicas no cambian: `footprint` sigue siendo la única
  fuente (docs/21 §4). El arte puede sobresalir por encima de la
  huella (parte alta decorativa), nunca afirmar bloqueo donde no lo
  hay ni ocultar al jugador más allá de la franja de altura prevista.
- Personajes siempre visibles: el fondo y el suelo nunca se dibujan
  sobre `Actors`.

## 7. Estado de producción

Generado e integrado hasta la fecha (registro completo en
`assets/manifests/ASSET_MANIFEST.md`):

- ART-01: concepto rector (`reference/concept_arena.png`).
- ART-02: suelos `floor_wet`/`floor_salt`, fondo `bg_far_ruins`, y
  arquitectura `arch_ruin`, `column_broken`, `wall_segment`, `altar`,
  `monolith` (pareja de losas; decoración) y `column_tall` (salió
  tumbada: se usa como columna caída decorativa, no vertical).
  Integrados en `floor.gd`, `visual_obstacle.gd` y props exteriores.

Descartado como uso previsto (reutilizado con otro rol): ver arriba.
Ronda 2: los 5 props de detalle y el Custodio (carrera/ataque/
estocada/esquiva) generados e integrados; la primera pose de reposo
se descartó (fondo de escena no recortable).
Ronda 3 (esta entrega): Custodio completo (reposo regenerado,
impacto y muerte) y Hostigador/Bruto con sprites por rol integrados
en `enemy_visual.gd` (telegráfico y barras se conservan; la muerte
sigue el fade del controlador). Los dibujos procedurales de enemigo
se retiraron. Pendiente: VFX e iconos/panel de UI (ronda 4) y la
optimización/QA de ART-06; el HUD conserva su visual de docs/21
hasta entonces.

### Cierre ART-04…ART-06 (ronda 4)

- **VFX generados e integrados:** `hit_spark` (partículas al dañar),
  `salt_burst` (estallido al morir), `guard_wave` (onda al ganar
  Guardia) y `ritual_circle` (recortado a su anillo central; sello
  del refugio en `floor.gd`). En los bursts se aplico un pase extra
  de limpieza de flecos magenta tras el chroma-key.
- **UI generada e integrada:** iconos `icon_basic/estocada/dodge` en
  `AbilityIcon` y marco `panel_frame` como `StyleBoxTexture`
  nine-slice (50/48) de todos los paneles del HUD. Sin texto en las
  imagenes: teclas, cifras, barras y cooldowns siguen nativos.
- **ART-05 composición:** suelo/fondo/arquitectura/props/personajes/
  VFX cumplen las capas de §4 con el centro de la arena despejado;
  las huellas de colision no cambian (docs/21 §4 sigue vigente).
- **ART-06 optimización:** lienzos de personaje reducidos a
  448×358 (Custodio/Hostigador) y 512×427 (Bruto) con pivotes y
  escalas corregidos en ambos visuales; `assets/art/reference/*`
  excluido del export (`exclude_filter`). Tamano del `web-export`
  verificado en CI (ver el informe de la PR).
- **QA:** tests headless + sonda de navegador (movimiento, combate,
  persistencia, capturas) en verde en CI; las capturas quedan como
  artefacto `browser-screenshots-*` de la corrida.
