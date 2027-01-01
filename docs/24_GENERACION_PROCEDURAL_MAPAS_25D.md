# 24 — Generación procedural de mapas 2.5D (MAP-00 auditoría)

Estado: **MAP-00 completado** (auditoría + catálogo + propuesta).
El generador procedural no está implementado todavía: este
documento es la puerta de entrada exigida por el pliego (Fase 0)
antes de MAP-01. La numeración es 24 porque el 23 lo ocupa el
refinamiento visual ya fusionado.

## 1. Estado del sistema actual de mapas

| Pieza | Estado real verificado |
|---|---|
| Escena de juego | `scenes/zones/combat_test.tscn` artesanal única: arena rectangular 1152×648 jugable (±576/±316) |
| Construcción | Nodos `VisualObstacle` con huella única visual+colisión, props decorativos y muros con el kit pintado de docs/22–23. Sin TileMaps |
| Suelo/fondo | `floor.gd`: mosaicos pintados + fondo lejano, sin retícula |
| Cámara | `Camera2D` hija del jugador con offset suavizado hacia el apuntado (`player_controller._update_camera`); sin desplazamiento por el mundo (la arena cabe en pantalla) |
| Y-Sort | Contenedor `Actors` con orden por Y de apoyo; muros con punto de orden en lo alto del arte (docs/23) |
| Colisiones | Rectángulos por huella (`CollisionShape2D` por obstáculo) + límites de zona por muros. Colisión = huella, nunca la imagen |
| Navegación | **No existe** (sin NavigationAgent): los enemigos se mueven por FSM directa |
| Encuentros | Spawns fijos desde datos (`data/enemies/*.json`), conteo en el HUD |
| Datos/tests | JSON+schemas v2 validados en CI; tests de obstáculos/HUD/FSM en verde |
| Export | Web Godot 4.8 Compatibility (<20 MB) con CI verde |

Conclusión: el núcleo jugable (combate, colisiones por huella,
y-sort por apoyo) es reutilizable tal cual; lo que no existe es
retícula de mapa, capas de terreno ni generación.

## 2. Inventario de la carpeta descargada

`Recursos Graficos - Assets` (raíz del repo, commit `8d59abf`):
486 archivos, ~80 MB — 285 PNG, 188 TSX (Tiled), 2 TMX, 11 TXT.
Detalle por paquete, familias, perspectivas, compatibilidad,
licencias y kit seleccionado: **`assets/ASSET_MANIFEST.md`**
(inspección visual real de los 285 PNG en hojas de contacto;
montaje resumen en `docs/assets/map00_overview.png`).

## 3. Perspectiva: decisión y coordenadas (propuesta MAP-01)

Todo el material descargado es **isométrico 2:1** con retícula
128×64 (clase Small) o 256×128 (Large). No se fuerza otra
proyección: el sistema procedural adopta la del material.

- **Retícula lógica** de celdas enteras `(cx, cy)` (independiente
  del arte): transitable/bloqueada, sala, conexión, coste.
- **Mundo (Godot 2D):** celda → mundo
  `((cx - cy) * 64, (cx + cy) * 32)` para tile 128×64
  (la `TileMapLayer` isométrica de Godot calcula esta misma
  transformación; el mundo físico sigue siendo el espacio 2D de
  siempre y el combate no cambia una coma).
- **Profundidad:** orden por Y de mundo (a mayor `(cx+cy)`,
  más al frente). Actores y objetos dinámicos viven en el
  contenedor `Actors` con y-sort como hoy; la capa de muros usa
  `TileMapLayer` con y-sort activado y `y_sort_origin` por tile
  en la base de la huella, para que un actor pase delante y
  detrás de cada muro según su posición real.
- **Cámara:** se reutiliza la `Camera2D` del jugador (offset de
  apuntado) con límites por mapa; el tamaño de zona deja de
  estar fijado a la ventana.

### Capas de representación (nodos, no z-index arbitrarios)

1. `Background` (Node2D): siluetas lejanas/props sin colisión.
2. `FloorLayer` (TileMapLayer iso): suelos y terreno plano.
3. `TerrainLayer` (TileMapLayer iso): bordes Thick/elevaciones.
4. `WallLayer` (TileMapLayer iso + y-sort + física): muros,
   esquinas, pilares; su polígono de física es el **rombo de
   huella**, nunca la imagen completa del tile.
5. `Actors` (y-sort): jugador, enemigos, props con profundidad.
6. `Foreground` (y-sort tardío): arcos/copings superiores cuando
   existan (hoy: copings de muro como parte del tile Thick).

## 4. Kit modular y datos (MAP-01)

El kit se construye **copiando** las hojas seleccionadas a
`assets/iso/` con postproceso reproducible (`tools/iso_kit_prep.py`):
chroma-key del fondo magenta/negro (`trans` de los TSX),
recorte por tile y grado de paleta hacia la identidad de
docs/22 (oscurecer/desaturar las fototexturas: son más claras
que los sprites pintados del Custodio; sin grado, el choque de
lenguaje sería el riesgo principal).

Cada módulo se describe en datos (JSON, siguiendo el patrón de
schemas v2 del proyecto): `id, familia, tile, celda_ocupada,
huella (rombo), conexiones N/E/S/O (en ejes de retícula),
orientación SE/SW, altura (bajo/alto/primer plano), decor: sí/no,
biomas`. Los TileSet (.tres) se generan desde las hojas con un
script de herramientas leyendo los TSX originales; si dos piezas
no comparten familia/escala/altura, el generador no las conecta.

Piezas disponibles hoy: suelos (12 familias Small), terreno
Thick/Flat (5), muros Thick/Flat Stone/Brick/Wood SE/SW +
esquinas + ventanas, copings, escaleras de piedra en 4
orientaciones, crates, pilares Temple Kit. Faltan: puertas como
pieza, arcos, columnas altas, vegetación-objeto, props de
mazmorra (ver catálogo §Faltantes).

## 5. Generador procedural (diseño cerrado, implementación MAP-02+)

Responsabilidades separadas (sin script monolítico), bajo
`scripts/maps/`:

- `map_config.gd` — configuración por datos (`data/maps/*.json`
  validados por schema): tipo de zona, tamaño en celdas, bioma/
  familias, nº de salas, densidad, encuentros, semilla.
- `map_generator.gd` — orquesta: layout → conectividad →
  terreno → arquitectura → colisiones → encuentros → decoración
  → validación, en ese orden (la decoración jamás decide lo
  jugable).
- `room_graph.gd` — grafo de salas (refugio, combate, corredor,
  cruce, jefe, cámara especial) con plantillas por rol:
  sala ritual (focal central + columnas), derruida (bordes
  rotos, centro libre), corredor estrecho, arena de jefe
  (espacio de lectura de telegráficos garantizado).
- `reticula_logica.gd` — rejilla de celdas transitables/
  bloqueadas con BFS de conectividad (toda sala y spawn
  alcanzables; entradas libres) antes de construir nada visual.
- `architecture_builder.gd` — autotiling por vecinos: cada
  celda de muro elige recto/esquina/terminación/ventana/
  hueco según sus conexiones; pilares en giros; copings en
  tramos Thick. Las esquinas nunca se improvisan con un recto.
- `decoration.gd` — clústeres con presupuesto de densidad por
  sala (Poisson-disc con distancia mínima, distancia a rutas y
  a spawns, exclusión de losas centrales de combate).
- `encounter_placer.gd` — spawns desde las definiciones
  existentes de enemigos, a distancia segura del jugador y
  siempre sobre celda transitable confirmada.
- `map_validator.gd` + debug F3 ampliado: semilla, grafo,
  huellas, celdas, spawns y áreas sobre el mapa generado;
  regeneración con semilla nueva sin reiniciar.

Semilla: `RandomNumberGenerator` propio inyectado en cada
generador (nunca `randf()` global); metadatos (semilla, config,
hash de layout) guardados junto a la zona para reproducir
cualquier bug. La generación ocurre al cargar la zona; en juego
no se recalcula nada.

## 6. Rendimiento web (criterios MAP-01+)

TileMapLayers para suelo/muros (1 nodo por capa, no un sprite por
tile); muros colisionan por polígono de tile (sin cuerpos por
celda); props como instancias agrupadas con presupuesto
configurado. Objetivo de partida: mapa 40×40 celdas < 300 nodos.

## 7. Hitos y siguiente paso

- **MAP-00 ✅** (este documento + catálogo + montaje).
- **MAP-01 ✅** (PR en curso) Kit iso Small construido (hojas
  procesadas, TileSets, catálogo, sala demo manual jugable):
  puerta de calidad visual antes de generar. Pendiente: revisión
  del usuario de las capturas de la sala.
- **MAP-02** Esqueleto procedural (grafo + retícula + validador)
  sin decoración; **MAP-03** arquitectura completa; **MAP-04**
  ambientación; **MAP-05** encuentros; **MAP-06** QA masiva de
  semillas (reproducibilidad, conectividad, métricas) + capturas.

Riesgo principal a vigilar en MAP-01: el choque entre las
fototexturas SBS (claras, fotográficas) y los sprites pintados
de docs/22. Mitigación prevista: grado de paleta en el kit y
playtest en la sala demo antes de generar en serie.


## 8. MAP-01 ejecutado: kit Small + sala demo

### 8.1 Procesamiento reproducible (`tools/iso_kit_prep.py`)

La carpeta fuente NO se modifica; las salidas viven en
`assets/iso/sheets/` y `assets/iso/props/`.

- **Transparencia guiada por metadatos TSX.** Suelos: el TSX
  declara `trans=ff00ff` → chroma-key magenta con desparramado
  (`art_prep.key_magenta`). Fondo negro (terreno, cajas):
  flood-fill desde los bordes (en el terreno, celda a celda para
  alcanzar el fondo atrapado entre tiles); los negros interiores
  NO conectados al fondo se conservan. En las 4 cajas se elimina
  además el negro residual casi puro (<8) atrapado en bolsillos
  del recorte (`bg_key` documentado en el catálogo).
- **Grado de paleta:** brillo ×0.86–0.88 y saturación ×0.92–0.94
  sobre las fototexturas SBS para acercarlas a la paleta pintada
  de docs/22 (mitigación del riesgo anotado en §7).
- **Hallazgo de QA:** las hojas de muro empaquetan las piezas
  SOLAPADAS (presentación iso): cada celda 144×100 arrastraba
  recortes de la pieza vecina (visible como un saliente sobre la
  esquina al componer la sala en PIL). Se enmascara cada celda con
  la silueta medida de la esquina cóncava (polígono por tipo de
  pared, en el script). Las hojas llamadas `Corner_*` resultan
  ser **pilares** verticales (pieza de 16 px en celda 80×100), no
  esquinas: el catálogo las clasifica `pillar`.
- **Hojas rectas derivadas:** el pack solo trae esquinas cóncavas;
  cada cara (NW/NE) de la esquina se extrae como tile recto
  anclado en la misma costura (71, 67) — `wall_thick_side_ne/nw`.
  Sin esto no existen tramos rectos de muro. Ambas caras salen de
  la hoja SE para igualar la esquina.

### 8.2 Catálogo y TileSets

- `assets/iso/iso_catalog.json`: 19 módulos con escala (celda
  128×64), origen/ancla en px por tile, orientación, conexiones,
  altura, huella física normalizada, fuente, `bg_key` usado y
  metadatos TSX leídos.
- `assets/iso/tilesets/*.tres` (`tools/iso_tilesets.py`):
  `iso_floor_stone`, `iso_floor_pattern`, `iso_wall_corner`,
  `iso_wall_side_ne`, `iso_wall_side_nw`, `iso_pillars`.
  Isométrico `diamond_down`; física desde la huella del catálogo.
  **Pendiente:** verificar en motor el anclaje de las texturas de
  muro (región 144×100 > celda 128×64). La sala demo no depende
  de TileMapLayer (abajo) para no bloquear MAP-01; MAP-02 debe
  cerrar este punto con QA en editor antes de generar con TileMap.

### 8.3 Sala demo (escena alternativa, no principal)

- `scenes/zones/iso_demo_room.tscn` +
  `scripts/zones/iso_demo_zone.gd` (hereda intacta la lógica de
  `combat_test_zone`: sonda PRE-02, HUD, FSM, reaparición) +
  `scripts/maps/iso_room_builder.gd`.
- Sala manual 11×6 celdas: suelos de piedra gris de la hoja
  `floor_stone_02` (variantes 0, 1, 6, 11, 13, 14; la hoja 01 se
  descarto para la sala por pastel en el QA), esquina trasera +
  tramos NE/NW,
  pilares en E/S/W, 3 cajas (2 madera, 1 metal). Colisiones:
  muros traseros abrazando la arista, cajas por su huella y
  retención invisible del borde frontal (plataforma abierta a
  cámara, sin muro sur visible).
- Jugable con el combate intacto: Custodio en (2,5); dos
  Hostigadores en (8,2) y (9,4) y Bruto en (10,1) — misma
  composicion que la arena clasica. El spawn al suroeste es
  deliberado: la sonda de navegador combate hacia el este
  (alcance de Estocada 92 px) y la diagonal del muro NE deja
  ~700 px de eje este desde (2,5); con el spawn en (1,3) el
  jugador terminaba contra el muro NE y la Estocada no
  alcanzaba a nadie (verificado en CI, corridas de PR #10).
  Profundidad por y-sort
  dentro de `Actors` (suelos a z=-10); los sprites de muro se
  anclan por la costura de la esquina para que la fila de
  profundidad coincida con la celda lógica.
- La arena anterior se conserva como escena alternativa; MAP-02A usa una escena de playtest independiente.

### 8.4 Verificación

- QA de composición en PIL antes de tocar Godot (cadena de
  muros, máscara de esquina, anclas).
- `tests/test_iso_demo.tscn` headless en CI: matemática de
  retícula, construcción completa (48 suelos, 13 muros, 3
  pilares, 3 cajas), spawns y bloqueos donde se ve.
- CI: export temporal con la demo como escena principal solo
  para capturarla con `browser_probe.py` (artefacto
  `iso-demo-screenshots-<run>`); `project.godot` se restaura en
  el mismo paso y el export publicado no cambia.

### 8.5 Limitaciones y puerta MAP-01

- Sin TileMapLayer en la sala: el constructor coloca los sprites
  en tiempo de ejecución (misma matemática de retícula que usará
  el generador de MAP-02). Los `.tres` quedan entregados y
  pendientes de QA de anclaje en editor.
- Fachada frontal abierta; siguen faltando puertas, arcos y
  vegetación-objeto (faltantes de MAP-00).
- **Puerta de calidad:** la aprobación de MAP-02 requiere la
  revisión del usuario de estas capturas. MAP-02 no está
  autorizado todavía.


## 9. MAP-02A — zona de referencia Las Salinas de Lumbre

Estado: implementación manual de referencia en la rama MAP-02A; no equivale a un generador procedural completo.

- Escena de playtest: scenes/zones/salinas_lumbre_playtest.tscn.
- Constructor: scripts/maps/salinas_lumbre_builder.gd.
- Retícula Small 128×64 y cinco regiones conectadas: muelle occidental, acceso costero, patio principal, santuario y terraza oriental.
- Suelo dominante floor_stone_02 índice 0; losas compatibles índice 3; exterior floor_stones_01; desgaste agrupado y pocos motivos floor_pattern_01 focales. No hay selección modular por coordenadas.
- Arquitectura: módulos Thick Stone, caras NE/NW, variante WindowB, pilares y Copings; se añade una transición visual con escaleras Stone A.
- Ambientación: fondo panorámico de ruinas costeras, altar, arco roto, columna caída, monolito, lámpara, cristales de sal, coral, ancla oxidada y fragmento de estatua.
- El perímetro tiene representación visual y colisión generada a partir de los mismos segmentos. F3 puede dibujar los segmentos además de las huellas.
- La escena conserva combate, HUD, reaparición y persistencia heredados de VS-01.
- La transición de escalera es visual y recorrible; el movimiento y las colisiones siguen siendo planares. Todavía no existe elevación física independiente por nivel.
- El pipeline PRE-05 regenera las hojas derivadas de escaleras/remates antes de importar Godot y comprueba la nueva escena principal en navegador.

MAP-02A es una escena de referencia construida manualmente. MAP-02 debe seguir siendo el hito del generador de grafo/retícula/validador; MAP-03 cubrirá la arquitectura modular reutilizable. No marcar el sistema procedural como terminado por la existencia de esta zona.

### Estado documental actualizado

- MAP-00: auditoría e inventario.
- MAP-01: kit Small, atlas procesados y sala demo alternativa.
- MAP-02A: zona manual Las Salinas de Lumbre para validar materiales, arquitectura, profundidad, combate y publicación web.
- MAP-02: grafo y retícula procedural, pendiente.
- MAP-03: arquitectura modular/autotiling, pendiente.
- MAP-04: ambientación procedural, pendiente.
- MAP-05: encuentros por datos, pendiente.
- MAP-06: QA masiva con semillas, pendiente.
