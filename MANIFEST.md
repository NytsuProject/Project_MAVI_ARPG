# Manifest del paquete

| Ruta | Propósito |
|---|---|
| `AGENTS.md` | Directrices globales del agente |
| `PROMPT_MAESTRO.md` | Primera tarea de auditoría y planificación |
| `docs/01_VISION.md` | Identidad, pilares y alcance |
| `docs/02_GDD.md` | Documento de diseño principal |
| `docs/03_NARRATIVA.md` | Mundo, personajes, actos y finales |
| `docs/04_CLASES_BUILDS.md` | Clases, recursos, maestrías y capas de build |
| `docs/05_SISTEMA_HABILIDADES.md` | Modelo de habilidades, especialización y soportes |
| `docs/06_CATALOGO_HABILIDADES.md` | Primer catálogo de 24 habilidades activas y soportes |
| `docs/07_OBJETOS_CRAFTEO.md` | Equipo, afijos, reliquias, loot y crafting |
| `docs/08_COMBATE_BALANCE.md` | Fórmulas, estados, control, enemigos y balance |
| `docs/09_ENDGAME_UX.md` | Endgame, economía de juego, UI/UX y accesibilidad |
| `docs/10_ARQUITECTURA_GODOT_WEB.md` | Arquitectura y restricciones de navegador |
| `docs/11_ROADMAP.md` | Fases y vertical slice |
| `docs/12_QA_ACEPTACION.md` | Criterios de aceptación y matriz de pruebas |
| `docs/13_REFERENCIAS.md` | Fuentes investigadas y principios extraídos |
| `schemas/*.schema.json` | Esquemas de datos iniciales |
| `skills/*/SKILL.md` | Skills portables para agentes |
| `templates/*` | Plantillas de cambio y playtest |
| `docs/14_DECISIONES.md` | Registro de decisiones D-01...D-11 |
| `docs/15_MUERTE_REAPARICION.md` | Reglas de muerte/reaparición campaña y expediciones (CR-12) |
| `docs/16_ECO_Y_WARD.md` | Propuesta Eco (CR-06) y análisis Ward (CR-05) |
| `docs/18_ETAPA_PREPARATORIA.md` | Estado/evidencia PRE-01...PRE-04 y checklist de cierre |
| `docs/20_PUBLICACION_WEB.md` | Publicación automática en GitHub Pages (pipeline, reglas y operación) |
| `docs/19_VERTICAL_SLICE.md` | Especificación de la Vertical Slice (VS-00): alcance, contratos runtime, enemigos, especialización, guardado y plan VS-01..VS-04 |
| `tools/validate_data.py` | Validador de esquemas v2 y ejemplos |
| `docs/21_ESTABILIZACION_Y_ARTE_PROCEDURAL.md` | Estabilización visual, colisiones y arte procedural (diagnóstico, jerarquía, HUD, QA) |
| `scripts/visuals/environment/floor.gd` | Suelo procedural cacheado de la zona (Background) |
| `scripts/visuals/environment/visual_obstacle.gd` | Obstáculo visible: fuente única huella→colisión y dibujo |
| `scripts/visuals/debug_overlay.gd` | Overlay de diagnóstico F3 (oculto por defecto) |
| `scripts/visuals/characters/enemy_visual.gd` | Visual del enemigo: telegráfico, cuerpo por rol y barras diferenciadas |
| `scripts/visuals/characters/harasser_drawing.gd` | Dibujo procedural del Hostigador |
| `scripts/visuals/characters/brute_drawing.gd` | Dibujo procedural del Bruto |
| `scripts/visuals/ui/stat_bar.gd` | Barra de recurso del HUD (vida/Guardia) |
| `scripts/visuals/ui/ability_slot.gd` | Slot de habilidad del HUD (icono, tecla, cooldown) |
| `scripts/visuals/ui/ability_icon.gd` | Iconos procedurales vectoriales de habilidades |
| `scenes/environment/obstacles/visual_obstacle.tscn` | Escena del obstáculo visible reutilizable |
| `tests/test_visual_obstacles.gd` | Test de correspondencia visual/física de obstáculos |
| `tests/test_visual_obstacles.tscn` | Escena del test de obstáculos |
| `docs/22_DIRECCION_ARTISTICA.md` | Dirección artística por generación de imágenes (paleta, materiales, capas, producción ART-01…06) |
| `assets/manifests/ASSET_MANIFEST.md` | Registro de assets generados (origen, prompt, dimensiones, estado) |
| `assets/art/` | Arte generado e integrado: referencia, suelos, fondo y arquitectura (ver ASSET_MANIFEST) |
| `tools/art_prep.py` | Postproceso de assets: chroma-key a transparencia y lienzos normalizados |
| `scripts/visuals/environment/prop_sprite.gd` | Prop decorativo con textura generada y origen en la base (orden por Y) |
| `scenes/environment/prop_sprite.tscn` | Escena reutilizable del prop decorativo |
