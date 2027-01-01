# 13 — Investigación y referencias

**Fecha de consulta:** 1 de enero de 2027. Los juegos de referencia reciben actualizaciones; esta lista explica patrones observados y enlaza fuentes oficiales o documentación primaria. Antes de congelar requisitos técnicos, la IA debe volver a consultar la documentación de la versión de Godot y de los navegadores que realmente se usarán.

## 1. Referencias de diseño ARPG

### Path of Exile

- Referencia: combinación entre habilidades activas, modificadores de soporte, árbol pasivo compartido e itemización con identidad. La descripción pública del juego destaca las combinaciones de gemas y la gran estructura pasiva.
- Aplicación en NÁCAR: separar el «qué hace» de una habilidad del «cómo se transforma» y del «cómo escala»; permitir rutas híbridas sin clonar un árbol gigantesco.
- Riesgo a evitar: demasiada complejidad implícita, dependencias de objetos y necesidad de herramientas externas para entender una build.
- Fuente: https://store.steampowered.com/app/238960/Path_of_Exile/

### Last Epoch

- Referencia: especialización individual de habilidades con su propio árbol y progresión; afijos legibles y crafting por materiales. La documentación oficial de Last Epoch explica la ranura de especialización, los puntos de habilidad y la posibilidad de cambiar la habilidad especializada. Su documentación de afijos explica tiers y prefijos/sufijos.
- Aplicación en NÁCAR: cada habilidad equipada puede desarrollar identidad propia; el jugador debe poder experimentar y sustituir una habilidad sin rehacer todo el personaje.
- Riesgo a evitar: que el árbol de cada habilidad multiplique el trabajo de contenido sin aportar decisiones reales.
- Fuentes: https://support.lastepoch.com/hc/en-us/articles/46363203944859-Skill-Specialization y https://support.lastepoch.com/hc/en-us/articles/46361996533147-Affixes

### Diablo IV

- Referencia: jerarquía de habilidades básica/core/ultimate y nodos de especialización con explicación explícita del rol de cada familia. Blizzard ha publicado también actualizaciones de estructura de árbol; por ello se usa como estudio de legibilidad y evolución, no como plantilla fija.
- Aplicación en NÁCAR: enseñar al jugador qué rol cumple cada habilidad, introducir capas por progresión y dejar que los nodos definan estilo.
- Riesgo a evitar: depender de una progresión de daño vertical o de demasiadas reglas dispersas en equipo.
- Fuentes: https://news.blizzard.com/en-us/article/23938756/make-sanctuary-yoursplay-your-way-in-diablo-iv y https://news.blizzard.com/en-us/article/24267729/prepare-for-the-reckoning-lord-of-hatred-draws-near

### Torchlight: Infinite

- Referencia: variedad de capas que alteran builds (rasgos de héroe, talentos, habilidades, pactos/compañeros y equipo), más un ciclo de expedición/loot rápido. Los anuncios oficiales de temporadas muestran iteración sobre talentos, pact spirits, drop filter y rendimiento de drops.
- Aplicación en NÁCAR: las capas secundarias tienen que modificar el plan de juego y el loot filter/rendimiento son parte esencial de la experiencia, no extras tardíos.
- Riesgo a evitar: sumar tantas capas independientes que la build se convierta en una hoja de cálculo sin lectura en combate.
- Fuentes: https://torchlight.xd.com/us/ep7 , https://torchlight.xd.com/ss14pn?lang=en y https://torchlight.xd.com/us/ep11

## 2. Referencias técnicas: Godot

### Exportación web

Godot documenta la exportación web mediante WebAssembly/WebGL 2 y el renderer Compatibility. Desde Godot 4.3 se dispone de export web single-thread, que evita la configuración de aislamiento de origen cruzado requerida por `SharedArrayBuffer` en el export multihilo; la documentación actual lo recomienda como opción predeterminada para web.

- https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_web.html
- https://docs.godotengine.org/en/4.6/tutorials/rendering/renderers.html

### Recursos como datos

Godot `Resource` es un contenedor serializable y reutilizable; los recursos se cachean por ruta y se pueden extender con clases de script. Esto encaja con definiciones estáticas de habilidad, afijos y enemigos, separadas del estado runtime.

- https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html
- https://docs.godotengine.org/en/stable/classes/class_resource.html

### Organización del proyecto y escenas

La documentación oficial recomienda organizar archivos de forma coherente, agrupar recursos cerca de las escenas y aplicar responsabilidad única a escenas/scripts. Los Autoloads deben reservarse para datos/servicios que realmente deban sobrevivir al cambio de escena.

- https://docs.godotengine.org/en/stable/tutorials/best_practices/project_organization.html
- https://docs.godotengine.org/en/stable/tutorials/best_practices/what_are_godot_classes.html
- https://docs.godotengine.org/en/stable/tutorials/best_practices/autoloads_versus_regular_nodes.html

### Persistencia en navegador

Godot documenta que `user://` en HTML5 se apoya en un sistema de archivos virtual en IndexedDB; la persistencia puede depender de permisos/configuración del navegador y del contexto de ejecución.

- https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html
- https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_web.html

## 3. Referencia del formato de Agent Skills

El paquete usa el formato abierto de directorios con un `SKILL.md`, frontmatter YAML `name`/`description` e instrucciones Markdown; puede incluir referencias o plantillas anexas. La carga progresiva permite que el agente active solo las skills pertinentes.

- https://agentskills.io/specification

## 4. Síntesis aplicada al proyecto

| Patrón observado | Decisión para NÁCAR | Límite deliberado |
|---|---|---|
| Skills + supports (PoE) | habilidades transformables mediante conductos | menos espacios y compatibilidad explícita |
| Árbol propio por habilidad (Last Epoch) | especialización individual con rutas | 15 puntos y una transformación mayor activa |
| Jerarquía/legibilidad de skills (Diablo IV) | roles claros, onboarding gradual | tooltips y árbol compacto |
| Varias capas de build (Torchlight: Infinite) | maestría, pasivos, soportes y reliquias | no más capas que el jugador pueda leer |
| Afijos y crafting legibles | prefijos/sufijos, tiers y control | materiales limitados y resultado previsible |
| Web export Godot | GDScript + Compatibility + single-thread | no depender de multihilo/GDExtension |

## 5. Límites de esta investigación

Esta investigación es una base estratégica, no un análisis estadístico de telemetría de esos juegos ni una auditoría de sus archivos internos. Los números de NÁCAR son propuestas de diseño propias y deben validarse mediante prototipos y playtests. No se ha copiado material protegido de los títulos estudiados.
