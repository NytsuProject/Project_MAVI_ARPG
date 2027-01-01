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
- **MAP-01** Kit iso Small construido (hojas copiadas, TileSets,
  catálogo de módulos, sala de demostración a mano con el kit y
  cámara con límites): puerta de calidad visual antes de generar.
- **MAP-02** Esqueleto procedural (grafo + retícula + validador)
  sin decoración; **MAP-03** arquitectura completa; **MAP-04**
  ambientación; **MAP-05** encuentros; **MAP-06** QA masiva de
  semillas (reproducibilidad, conectividad, métricas) + capturas.

Riesgo principal a vigilar en MAP-01: el choque entre las
fototexturas SBS (claras, fotográficas) y los sprites pintados
de docs/22. Mitigación prevista: grado de paleta en el kit y
playtest en la sala demo antes de generar en serie.
