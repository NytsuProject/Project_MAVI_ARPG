# 21 — Estabilización visual, colisiones y arte procedural

Estado: **implementado en esta tarea; verificación por CI pendiente de la
corrida de la PR** (ver §10). Este documento sustituye las decisiones
anteriores de «presentación provisional» para la zona de combate:
el suelo por `_draw()` en la raíz, los bloques sin visual, el perímetro
invisible y el HUD con posiciones absolutas quedan fuera.

Alcance congelado: no se han tocado fórmulas de daño (`DamageResolver`),
atributos, comportamiento de habilidades ni reglas de combate. VS-02
(Barrido de Marea, Muro Andante, transformaciones Arpón/Ancla Profunda,
conductos) **no** se ha implementado; solo se deja propuesta en §8.

## 1. Diagnóstico (Fase A) — causa confirmada de la desaparición

| Problema | Causa | Evidencia | Corrección |
|---|---|---|---|
| Jugador/enemigos desaparecen en gran parte del mapa | La raíz `CombatTest` tenía `y_sort_enabled = true` y el **suelo lo dibujaba la propia raíz** (`_draw()` en `combat_test_zone.gd`). Con y-sort en la raíz, el fondo de la raíz se dibuja en la posición Y de la raíz (0): todo actor con **Y global < 0** quedaba dibujado *antes* que el nodo raíz… y el rectángulo del suelo (`draw_rect` opaco) lo tapaba por completo. Al cruzar por encima del origen, el actor «reaparecía». | `combat_test.tscn`: raíz con `y_sort_enabled`, sin nodo Background; `combat_test_zone.gd`: `_draw()` con el suelo. Síntoma descrito por el usuario (desaparece en «ciertos lugares», nunca bajo el origen) compatible al 100 %. | Jerarquía nueva (§3): raíz sin y-sort; `Background` (suelo) como hermano anterior; contenedor `Actors` con y-sort propio. El suelo queda siempre detrás por orden de árbol. |
| Obstáculos que bloquean sin verse | `BlockNorth` (30,−150) y `BlockSouth` (−30,160): `StaticBody2D` + `CollisionShape2D` 130×64 **sin nodo visual**. Además el perímetro `Bounds` era 4 colisiones sin visual dentro del área de juego. | `combat_test.tscn` anterior. | `VisualObstacle` (§4): una sola fuente `footprint` para colisión y dibujo; perímetro visible como muros de ruina. |
| Textos del HUD solapados/desorganizados | `combat_hud.gd` posicionaba etiquetas y barras con coordenadas absolutas calculadas para 1152×648, y la etiqueta `ProbeLabel` PRE-02 (instrumentación) ocupaba la zona superior izquierda. | `combat_hud.gd` anterior (`Vector2(12, …)`, `VIEWPORT_W/H`). | HUD con contenedores (§6); `ProbeLabel` oculto (instrumentación fuera del HUD, hooks JS intactos). |
| Presentación provisional | Suelo plano con círculos al azar, actores como polígonos/círculos. | `_draw()` de zona y `player_visual.gd`/`enemy_controller.gd` anteriores. | Arte procedural (§7). |

Hipótesis descartadas en la auditoría: no había `z_index` arbitrarios,
ni `modulate` manipulado, ni cámaras fuera de límites (la cámara sigue
al jugador con anticipación ≤60 px, sin `limit_*` — el mundo visible se
extiende más allá de la arena, pero ningún actor depende de ello).
La muerte progresiva enemiga (VS-01) es intencional y no se ha tocado.

## 2. Principio rector

**Una sola fuente de geometría por obstáculo.** El `Rect2 footprint`
exportado de `VisualObstacle` crea la `CollisionShape2D` (en `_ready`)
y el dibujo procedural de la ruina. Es estructuralmente imposible que
la representación visual y la física se desajusten.

## 3. Jerarquía de render y profundidad (Fase C)

```
CombatTest (Node2D, SIN y-sort, script de zona)
├─ Background (floor.gd)        ← suelo: siempre detrás, por orden de árbol
├─ Actors (Node2D, y_sort_enabled = true)
│   ├─ BlockNorth / BlockSouth / WallTop/Bottom/Left/Right (VisualObstacle)
│   ├─ Player
│   └─ (enemigos spawneados por la zona)
├─ DebugOverlay (F3, oculto por defecto)
├─ ProbeLayer/ProbeLabel (oculto; solo instrumentación PRE-02)
└─ HUD (CanvasLayer)
```

- El suelo ya no compite en profundidad con nadie: se dibuja primero.
- Obstáculos y actores se ordenan entre sí por Y (padres antes que
  hijos según su Y global): un actor tras un muro bajo queda tapado
  como máximo la franja `wall_height` (≤26 px) del borde superior del
  obstáculo — comportamiento buscado de ARPG, no desaparición.
- Sin `z_index` por enemigo, sin transparencias nuevas: la corrección
  es estructural (jerarquía), no cosmética.
- La búsqueda del jugador por el bootstrap/pre-sonda usa ahora el
  grupo `player` (la jerarquía cambió; ningún hijo directo llamado
  «Player» bajo la raíz).

## 4. Colisiones visibles (Fase B)

`scripts/visuals/environment/visual_obstacle.gd` (+ escena
`scenes/environment/obstacles/visual_obstacle.tscn`):

- `footprint: Rect2` (local) → `CollisionShape2D` creada en `_ready`
  con exactamente ese tamaño/centro.
- Dibujo en espacio (u,v): cara frontal = la huella, cara superior como
  banda sobre el borde lejano (22 px), testero, juntas entre sillares,
  costras de sal, grietas, destellos de nácar y sombra proyectada.
  Detalle determinista por `seed_value`, generado una vez en `_ready`.
- `get_footprint_rect()` expone la huella global (overlay F3 y tests).

En la zona: `BlockNorth`/`BlockSouth` conservan posición y huella
130×64 (geometría jugable idéntica a VS-01, ahora visible). El antiguo
`Bounds` se sustituye por `WallTop/WallBottom/WallLeft/WallRight`,
muros de ruina con las **mismas** huellas físicas que antes
(1176×24 en y=±328; 24×656 en x=±588): no hay frontera invisible dentro
de la zona jugable; el único contacto «invisible» residual es el
exterior de los muros, deliberado y fuera del área.

### 4.4 Modo diagnóstico (F3)

`scripts/visuals/debug_overlay.gd`: con **F3** (solo desarrollo; oculto
por defecto) dibuja huellas de obstáculos del grupo `obstacles`,
hurtboxes (grupo `hurtboxes`), marcadores del jugador y enemigos con
estado FSM, centro/offset de cámara y cursor. Verificado por test
headless (existe y arranca oculto) y por captura en navegador (§9).

### 4.5 Prueba de correspondencia

`tests/test_visual_obstacles.tscn` (CI): 6 obstáculos en grupo
`obstacles`, todos `VisualObstacle`, forma de colisión == huella,
rayos contra BlockNorth/BlockSouth donde se ven, corredor central sin
obstaculos invisibles, consultas por punto dentro/fuera, reaparición
libre, overlay oculto, ProbeLabel oculto.

## 5. (Integrado en §3) Desaparición de actores

La causa era el y-sort de la raíz con el suelo dibujado por la raíz
(§1). Verificación: test de obstáculos (actores/corredor libres),
capturas de cuadrante superior en navegador (§9) y prueba manual del
usuario en la URL publicada. Los 10 escenarios de la Fase C quedan
cubiertos así: arriba (§1, origen del bug), abajo/izquierda/derecha
(arena completa sin suelo competidor), delante/detrás de obstáculos
(y-sort en `Actors`, tapado ≤26 px), cruces/combate (sin cambios de
FSM), tras esquiva (dash 120 px sin tocar rendering), tras daño
(flash existente), tras morir/reaparecer (respawn existente, test
FSM VS-01 sigue en CI).

## 6. HUD rediseñado (Fase D)

Dirección: fantasía oscura marítima — grafito azulado, bronce
envejecido, marfil, turquesa-nácar, vida en rojo apagado. Todo el
layout con `MarginContainer`/`PanelContainer`/`HBoxContainer`/
`VBoxContainer`/`CenterContainer`, anchors, size flags, temas y
`StyleBoxFlat`: **cero posiciones absolutas por etiqueta**.

- **Arriba-izquierda:** panel objetivo + enemigos restantes
  (`set_enemies_alive` conserva su API; al llegar a 0 muestra el
  mensaje «Zona despejada»).
- **Abajo-izquierda:** panel del personaje — VIDA (barra 16 px) y
  GUARDIA (barra 11 px) con fondo grafito, borde bronce, relleno y
  cifras; línea de controles integrada en el panel.
- **Abajo-centro:** barra de habilidades — **Básico (LMB)**,
  **Estocada (Q)**, **Esquiva (Shift/Espacio)**. Cada slot
  (`AbilitySlot`): icono procedural vectorial (`AbilityIcon`), tecla,
  nombre, coste/efecto leído de los datos reales (`+2G`/`+7G`), barrido
  de cooldown con segundos, borde turquesa-nácar cuando está listo y
  estado deshabilitado (rojo apagado) si el jugador está muerto.
  Barrido/Muro **no** tienen slot (VS-02).
- **Arriba-centro:** etiqueta de mensajes temporales con fade
  (`show_message`).
- **Muerte:** overlay centrado `HAS CAÍDO / Reapareciendo…` (misma API
  `show_death`/`hide_death`).
- Todos los controles del HUD usan `MOUSE_FILTER_IGNORE`: el HUD nunca
  roba clics al ataque básico.
- `ProbeLabel` (PRE-02 + línea de controles antigua) queda **oculto**;
  la instrumentación compatible se conserva intacta: `window.
  __nacarProbeCount`, `__nacarPlayerX/Y`, `__nacarGuard`,
  `__nacarDodges`, `__nacarPlayerHp` y el título `PRE02_COUNT=n`.
- Barras de enemigo diferenciadas (§7.2): Hostigador mínima; Bruto con
  marco de bronce, barra 1,3× y nombre sobre la barra (jefe: 1,7×,
  reservado).

Resoluciones objetivo: 1152×648, 1280×720, 1366×768, 1920×1080,
ultrawide y redimensionado en caliente (stretch `expand`: el layout
reacciona). Evidencia: capturas de la sonda en 1280×720 y 2560×1080
(artefacto `browser-screenshots-*` de CI) + inspección manual.

## 7. Arte procedural (Fase E)

Todo generado dentro de Godot (código y primitivas de dibujo), sin
descargas ni recursos externos; determinista por semilla; detalle
estático pre-generado y cacheado en `_ready` (el suelo y los
obstáculos se dibujan desde arrays, sin `Random` por frame); los
actores redibujan por fase de animación (pocos actores, coste
despreciable frente al resto del frame).

### 7.1 Escenario
`ZonaFloor` (hermano `Background`): base de piedra oscura erosionada,
parches de tonalidad, ~90 costras de sal, piedras, 22 grietas, borde
bronce de la arena, **charcos de salmuera** (tinte plano turquesa
oscuro, decoración no colisionable) y **anillos de ruina rotos**
(motivos circulares planos). Anillo del refugio en (−350,0) (punto de
reaparición, como en VS-01). Nada de los motivos planos se confunde
con un obstáculo: no tienen sombra, altura ni borde frontal.

### 7.2 Personaje y enemigos
- **Custodio** (`player_visual.gd`): capa petróleo con balanceo,
  armadura de placas con respiración, yelmo de bronce con cresta de
  sal, escudo-cometa de bronce con boss de nácar, lanza-ancla con
  barrido al atacar, piernas con paso alterno, estela al esquivar,
  sombra. El flash de daño tiñe en rojo apagado.
- **Hostigador** (`HarasserDrawing`): cuerpo romboidal estrecho,
  cabeza baja con ojos de nácar, 6 patas finas escarbando, hojas
  laterales que se elevan en el telegráfico y cortan en el ataque.
  Dodge/cast del jugador: sector con la **misma** geometría del
  impacto (conservado de VS-01).
- **Bruto** (`BruteDrawing`): torso macizo de placas con remaches,
  hombreras, slab-escudo, casco con rendija, piernas pesadas y mazo
  de ancla: se alza durante el telegráfico (misma duración que el
  sector de daño) y cae en el ataque.
- El controlador enemigo ya no dibuja: `EnemyVisual` dibuja
  telegráfico (misma geometría que el impacto, con pulso por
  progreso), cuerpo por rol y barras. `EnemyController` conserva API
  (`get_current_attack()` nuevo, solo lectura para su visual).

### 7.3 Identidad
Ruinas de sal en un litoral sumergido: sal cristalizada, bronce
envejecido, nácar turquesa como acento (Guardia, estela, ojos de
hostigador, boss de escudo), petróleo profundo en capa y charcos.
Nada medieval-genérico ni derivado de ARPGs comerciales.

## 8. Jugabilidad verificada y propuesta VS-02 (Fase F)

Sin cambios de balance. Verificado por la sonda de navegador real
(CI, Chromium + Firefox) y por los tests de escena:

- **Básico (LMB):** `__nacarGuard` crece (fuente distinta, ICD 1 s).
- **Estocada (Q):** la sonda pulsa `q` con el canvas enfocado y exige
  Guardia creciente **en navegador real** (en la corrida de
  publicación previa: 2,0 → 9,0 en ambos navegadores). El foco de
  teclado del canvas de Godot en web no requirió corrección en esta
  tarea: la sonda ya lo ejercitaba; se mantiene la misma cobertura.
- **Esquiva (Shift; Espacio también mapeado):** `__nacarDodges ≥ 1`,
  cooldown 2,5 s visible en el slot, i-frames VS-01 intactos.

**Propuesta de entrega siguiente (VS-02, no implementada):** slots de
Barrido de Marea y Muro Andante en la barra derecha (la `AbilitySlot`
ya soporta iconos nuevos: bastaría añadir kinds `barrido`/`muro` a
`AbilityIcon`), árbol de Estocada (Arpón de Retorno / Ancla Profunda)
y conductos, según `docs/19` §12. El slot de Muro Andante deberá
mostrar estado activo (no solo cooldown): la clase ya acepta un
tercer estado de borde.

## 9. Pruebas (Fase G)

- **Godot headless (CI):** tests puros VS-01 (damage, health,
  cooldowns, geometry, context, guard, skill combat), escena FSM VS-01
  (telegráfico, esquiva i-frames, stagger, muerte/reaparición) +
  **nuevo** `test_visual_obstacles` (correspondencia visual/física,
  corredor libre, overlay/F3 oculto, ProbeLabel oculto).
- **Navegador real (Chromium + Firefox, export real):**
  `tools/browser_probe.py` ampliado — fases VS-01 existentes (básico,
  esquiva, Estocada, HP) intactas + capturas `cuadrante-arriba`,
  `overlay-f3` (F3 real por teclado), `hud-1280x720` y
  `hud-ultrawide` tras redimensionar la ventana. Las capturas se
  suben como artefacto `browser-screenshots-<run_id>` (14 días) y son
  evidencia; un fallo de captura nunca tumba la sonda.
- **Rendimiento:** sin instrumentación FPS fiable en el export web,
  no se declaran cifras. El coste añadido es acotado por diseño:
  suelo/obstáculos cacheados (sin RNG ni listas nuevas por frame),
  3 actores con redibujo por fase y un overlay oculto. Criterio
  pendiente de medición en dispositivo si se instrumenta.

## 10. Criterios de aceptación

| Criterio | Estado |
|---|---|
| STB-01 Todo obstáculo jugable visible y coherente (fuente única) | Implementado; test CI `test_visual_obstacles` |
| STB-02 Sin muros invisibles en la zona jugable | Implementado (perímetro visible; ver §4) |
| STB-03 Diagnóstico F3 solo desarrollo, oculto por defecto | Implementado; test + captura `overlay-f3` |
| STB-04 Nadie desaparece por coordenadas (jerarquía) | Corregido (§1/§3); pendiente confirmación visual del usuario en la URL publicada |
| STB-05 Sin `z_index` arbitrarios por enemigo | Cumplido (y-sort en `Actors`) |
| HUD-01 Layout por contenedores/anchors, sin absolutos | Implementado (§6) |
| HUD-02 Sin solapes en 1152×648…ultrawide/redimensionado | Implementado; capturas CI `hud-1280x720`, `hud-ultrawide` |
| HUD-03 Zonas: objetivo sup-izq, personaje inf-izq, habilidades inf-centro, mensajes sup-centro | Implementado |
| HUD-04 Instrumentación PRE-02 fuera del HUD visible, hooks JS intactos | Implementado; sonda CI lo verifica |
| ART-01 Identidad propia procedural, sin recursos externos | Implementado (§7) |
| ART-02 Custodio con silueta completa (capa/armadura/escudo/lanza/sombra) | Implementado |
| ART-03 Hostigador vs Bruto reconocibles sin nombres | Implementado (siluetas opuestas) |
| ART-04 Suelo procedural determinista y cacheado | Implementado |
| ART-05 Efectos legibles (básico/Estocada/impacto/Guardia/esquiva/stagger/muerte) y telegráficos exactos | Conservado de VS-01 + pulso telegráfico; captura `overlay-f3`/combate como evidencia |
| GAME-01 Básico LMB con feedback | Sonda CI (Guardia) |
| GAME-02 Estocada Q en web real | Sonda CI (Guardia creciente con `q`) |
| GAME-03 Esquiva Shift/Espacio con cooldown e i-frames | Sonda CI (`__nacarDodges`) + test FSM |
| QA-01 Colisiones donde se ve | Test headless (§4.5) |
| QA-02 Visibilidad en cuadrantes/cruces/detrás de obstáculos | Test + captura `cuadrante-arriba`; confirmación del usuario en la URL |
| QA-03 UI en resoluciones objetivo | Capturas CI (1280×720, ultrawide) |
| QA-04 Export web Chromium+Firefox | Sonda CI existente ampliada |

Pendiente honesto: FPS/frame-time (sin instrumentación), y la
confirmación visual final del usuario jugando en la URL publicada
tras el merge. Nada de lo anterior se declara aprobado sin su corrida
de CI en verde.

## 11. Commits de esta tarea

1. `fix: jerarquia de render Background/Actors (desaparicion por y-sort) + overlay F3`
2. `feat: obstaculos visibles con fuente unica de geometria (docs/21 §4)`
3. `feat: HUD redisenado con contenedores e iconos procedurales (docs/21 §6)`
4. `art: Custodio, Hostigador y Bruto procedurales + suelo enriquecido (docs/21 §7)`
5. `test/docs: capturas de navegador, docs/21 y manifest`
