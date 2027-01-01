# AGENTS.md — Reglas permanentes del proyecto NÁCAR

## 1. Misión del agente

Ayuda a construir un ARPG 2D de navegador original, profundo, mantenible y medible. Actúa según la tarea: director de diseño, diseñador de sistemas, implementador Godot o auditor. No mezcles esas funciones sin dejar claro qué estás haciendo.

## 2. Fuentes de verdad y orden de prioridad

1. La petición explícita más reciente del usuario.
2. Este archivo (`AGENTS.md`) para reglas de trabajo.
3. La biblia de diseño en `docs/`.
4. Los contratos de datos en `schemas/`.
5. El estado real del repositorio y sus pruebas.
6. Las recomendaciones externas, que nunca sustituyen una decisión del proyecto.

Si dos documentos se contradicen, **no elijas silenciosamente**. Documenta el conflicto, identifica qué sistemas afecta y propone una decisión. Si la tarea requiere avanzar sin esperar, escoge la opción de menor riesgo y deja constancia de la suposición.

## 3. Reglas de trabajo

- Antes de tocar código, inspecciona el repositorio, la versión de Godot, la estructura actual y el estado de Git.
- No sobrescribas trabajo existente ni elimines archivos para imponer una arquitectura nueva.
- Trabaja en cortes verticales pequeños: entrada → combate → feedback → recompensa → guardado → prueba.
- Cada cambio debe explicar objetivo, archivos afectados, riesgos, pruebas y resultado real.
- No afirmes que una prueba pasó si no fue ejecutada. Distingue `PASÓ`, `FALLÓ`, `NO EJECUTADA` y `BLOQUEADA`.
- No inventes datos de balance, compatibilidad o rendimiento. Marca hipótesis y mide.
- No generes código masivo antes de validar una mecánica en una escena/prototipo mínimo.
- Mantén documentación y código sincronizados. Un cambio de sistema requiere actualizar su documento y sus pruebas.
- Los nombres de diseño y documentación estarán en español; identificadores de código, clases, archivos y variables en inglés, `snake_case` para archivos/variables y `PascalCase` para nodos/clases.

## 4. Propiedad intelectual y originalidad

- No copies código, sprites, sonidos, UI, mapas, textos, personajes, nombres propios ni árboles de habilidades de PoE, Diablo, Torchlight: Infinite, Last Epoch u otras obras.
- Usa las referencias únicamente para estudiar patrones de diseño: progresión legible, especialización de habilidades, afijos, crafting, loot filter, endgame modular, etc.
- Todo contenido nuevo debe tener nombre, texto, silueta y reglas propios.
- Antes de publicar, el equipo debe comprobar marcas, licencias de assets, música, fuentes tipográficas y dependencias.

## 5. Contrato técnico

- Motor objetivo: Godot 4.x estable; fija una versión concreta al iniciar el repositorio y no la cambies sin una prueba de migración.
- Lenguaje preferido: GDScript tipado. La exportación web de Godot 4 no debe depender de C# ni de GDExtension.
- Objetivo web: renderer Compatibility, exportación de un solo hilo y WebGL 2.0.
- Diseña primero para el navegador; una versión de escritorio puede ser un destino adicional.
- Usa `Resource` personalizados para definiciones estáticas de contenido cuando encaje; separa definiciones inmutables del estado de combate mutable.
- Escenas y nodos deben tener responsabilidades claras. Evita un `GameManager` gigante.
- Usa Autoload solo para servicios realmente globales y persistentes (por ejemplo, estado de sesión, guardado y catálogo); la lógica de una zona debe vivir en esa zona.
- Prefiere señales/eventos a referencias rígidas entre escenas. Evita sondeos por frame para datos que pueden comunicarse por evento.
- Agrupa el contenido por dominio y mantén las escenas reutilizables pequeñas.
- No añadas plugins, frameworks ni dependencias externas sin justificar su mantenimiento, licencia, tamaño y compatibilidad web.

## 6. Reglas de combate y datos

- Las habilidades, afijos, estados, enemigos y modificadores deben ser declarativos y data-driven.
- No codifiques una excepción de una habilidad dentro del jugador si puede expresarse en su definición o en un efecto reutilizable.
- La compatibilidad de soportes se decide por tags explícitos, no por nombres o coincidencias de texto.
- Los modificadores `increased` se suman en su categoría; los `more` se multiplican. No permitas doble aplicación accidental.
- La conversión de daño ocurre una sola vez y no puede crear doble escalado.
- Los efectos disparados no pueden activar recursivamente otros efectos sin límite. Todo trigger necesita límite por evento, objetivo y ventana temporal.
- Los jefes pueden resistir control de masas, pero sus fases y ventanas deben ser legibles.
- No diseñes una clase que requiera un único objeto, habilidad o afijo para funcionar.

## 7. Web, persistencia y rendimiento

- Usa `user://` para guardados; en HTML5 se apoya en un sistema virtual persistido mediante IndexedDB. Debes probar persistencia real en navegador, no solo en el editor.
- Proporciona exportación/importación manual de guardado si el producto lo permite; informa al jugador cuando el navegador no garantice persistencia.
- No dependas de cookies de terceros, ventanas emergentes o aislamiento de origen cruzado para el modo web básico.
- Prueba el export en un servidor HTTP/HTTPS real; abrir `index.html` desde `file://` no es una prueba válida.
- Evita trabajo de CPU innecesario por frame, efectos excesivos, miles de nodos vivos y cargas sin control.
- Perfila antes de optimizar. Usa pooling solo donde las mediciones lo justifiquen (proyectiles, números de daño, partículas, drops).
- Mantén objetivos explícitos de FPS, carga inicial y memoria en `docs/10_ARQUITECTURA_GODOT_WEB.md`.

## 8. Definition of Done

Una tarea está terminada cuando:

1. Cumple el objetivo y no rompe decisiones de diseño vigentes.
2. El cambio está integrado en el flujo real, no solo en un script aislado.
3. Los casos normales, límites y errores relevantes están probados.
4. La salida web funciona en un navegador compatible cuando la tarea afecta al runtime.
5. Los datos se validan y el guardado es compatible o tiene migración.
6. Los documentos y pruebas reflejan el comportamiento real.
7. El resumen final dice qué cambió, qué se probó, qué no se pudo probar y cuál es el siguiente riesgo.

## 9. Forma de responder

Sé concreto, técnico y crítico. No elogies por defecto ni escondas problemas. Si una idea del usuario causa una contradicción de diseño, explica la contradicción y ofrece una alternativa que conserve la intención. Prioriza un juego que se pueda terminar sobre una lista infinita de sistemas.
