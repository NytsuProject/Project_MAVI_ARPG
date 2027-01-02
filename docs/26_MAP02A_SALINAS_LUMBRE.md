# 26 — MAP-02A: Las Salinas de Lumbre

Estado: zona manual de referencia y playtest web. Este hito no equivale al generador procedural MAP-02 completo. **Sustituida como escena principal por MAP-02B (docs/27) tras su aceptación (2027-01-02); se conserva como rollback y su test sigue validando la escena.**

## Propósito

Construir una zona pequeña pero memorable para validar la identidad visual de NÁCAR antes de automatizar la construcción de mapas. Reutiliza las reglas de MAP-01 junto con el arte ambiental generado para la dirección artística.

La zona representa un tramo de la costa de Aural devastado por la Marea Ciega: el jugador entra por un muelle salino, atraviesa un patio de ruinas y descubre un santuario meridiano frente a la ciudad hundida.

## Composición espacial

La retícula Small usa celdas lógicas de 128×64 y cinco regiones conectadas:

- Muelle occidental: adoquines y restos marinos.
- Acceso costero: entrada y espacio inicial del jugador.
- Patio principal: área de combate despejada.
- Santuario de la campana: altar, arco roto, muro alto y composición ornamental.
- Terraza oriental: extensión secundaria y transición visual mediante escaleras.

La conectividad se valida mediante BFS sobre la retícula antes de considerar la zona lista.

## Identidad de materiales

- Piedra dominante: floor_stone_02, índice 0.
- Losas compatibles: floor_stone_02, índice 3, reservadas para un camino.
- Exterior: floor_stones_01, índices 2 y 5, limitados al acceso.
- Humedad/verdín: floor_stone_02, índice 4, en un clúster localizado.
- Ornamento: floor_pattern_01, composición pequeña y focal en el santuario.

El constructor no utiliza alternancia modular, selección independiente aleatoria por celda ni mezcla libre de familias cromáticas.

## Arquitectura y recursos

Los muros altos se construyen con el kit Small Thick Stone, usando caras NE/NW y una variante WindowB. Los pilares se mantienen como pilares y no sustituyen esquinas arquitectónicas.

Las escaleras Stone A se incorporan como transición visual recorrible y Copings Stone 1 como remate superior. Los atlas derivados se generan desde los PNG/TSX originales mediante tools/iso_kit_prep.py, aplicando transparencia negra por celda y un grado de paleta leve.

Landmarks integrados:

- altar.png: foco visual del santuario, con huella física.
- arch_ruin.png: entrada enmarcada al santuario.
- column_broken.png y monolith.png: obstáculos con huella.
- column_tall.png, ritual_lamp.png, salt_crystals.png, coral_cluster.png, rusted_anchor.png y statue_fragment.png: decoración con ancla de apoyo y orden Y.
- Cajas Wood/Metal procesadas del Object Pack: detalle del muelle.

## Capas, colisiones y rendimiento

- Background: panorama bg_far_ruins.png y brillos/motas de agua discretos.
- MapBuilder: suelo de atlas, bordes costeros y módulos arquitectónicos.
- Actors: jugador, enemigos, obstáculos y props ordenados por Y.
- HUD: conserva el HUD de VS-01.
- DebugOverlay: F3 muestra huellas y segmentos de límites.

Los segmentos de colisión del perímetro se generan sobre los mismos bordes que se dibujan. Los props que bloquean el movimiento utilizan VisualObstacle, que conserva una única fuente de verdad para arte y huella.

El mapa no introduce NavigationAgent2D, heightmap ni un segundo sistema de movimiento. Las escaleras son visuales y transitables, pero la elevación física por nivel no está implementada.

## Escena jugable y publicación

La escena de playtest es scenes/zones/salinas_lumbre_playtest.tscn y project.godot la usa como escena principal del export web. La arena clásica se conserva en scenes/zones/combat_test.tscn, y MAP-01 sigue disponible en scenes/zones/iso_demo_room.tscn.

El pipeline PRE-05 prepara los atlas derivados antes de importar Godot y excluye la carpeta fuente Recursos Graficos - Assets del PCK final. Los recursos originales permanecen en Git; el runtime utiliza assets/iso procesado y los recursos artísticos que realmente necesita.

La sonda de navegador exige:
- window.__nacarZoneId === "salinas_lumbre_playtest".
- Arranque, movimiento, ataque, Guardia, esquiva y Estocada.
- Ausencia de errores de consola, excepciones y errores de compilación de shaders.
- Persistencia user:// entre sesiones.
- Capturas en 1280×720, 1920×1080 y 2560×1080.

URL pública: https://nytsuproject.github.io/Project_MAVI_ARPG/

## Límites conocidos y siguiente paso

MAP-02A es una zona manual de referencia, no un mapa procedural. La selección de módulos y la conectividad están parametrizadas, pero aún no existe un generador de grafo de salas, plantillas de layout, elevación física ni generación masiva con semillas.

El siguiente paso es convertir las reglas de retícula/conectividad/validación en configuración por datos y plantillas reproducibles, sin degradar esta zona de referencia.
