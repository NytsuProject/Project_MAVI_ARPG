# AUDITORÍA INTEGRAL — FASE 10
## NÁCAR: El Último Eco

**Tipo de documento:** Auditoría de preproducción (sin implementación de juego)
**Fecha:** 2027-01-01
**Rama:** `arena/eb894730-project-mavi-arpg`
**Commit base auditado:** `c7e4bcd734fb67bd573a3016227df235440c785a` («Información Base»)
**Alcance de esta ejecución:** lectura íntegra del repositorio, verificación de integridad, auditoría de diseño/técnica y hoja de ruta. No se ha creado ningún sistema de juego, escena, script ni asset.

**Veredicto ejecutivo:** el proyecto existe hoy como una biblia de diseño y un contrato técnico de preproducción notablemente coherentes, pero **no existe todavía un juego ni un proyecto Godot ejecutable**. La implementación real es del 0 %. El mayor riesgo ya no es «qué juego diseñar», sino producir las herramientas y el contenido que la propia arquitectura requiere (árboles, datos numéricos, arte 2D animado y validación web), con un equipo de tamaño aún no declarado. La siguiente etapa correcta no es «programar las 24 habilidades», sino congelar las decisiones críticas abiertas, fijar la versión de Godot y ejecutar las spikes técnicas PRE-01 a PRE-04 ya previstas en `docs/11_ROADMAP.md`.

---

## Método y pruebas ejecutadas en esta auditoría

Se ha leído íntegramente el contenido de los 32 archivos del repositorio (2.385 líneas), incluyendo las 9 Agent Skills y los 3 esquemas JSON.

| Prueba | Resultado real |
|---|---|
| Inventario completo de archivos, rama y estado de Git | **PASÓ** — 1 commit (`c7e4bcd`), rama `arena/eb894730-project-mavi-arpg`, árbol limpio al iniciar |
| Integridad: tamaño + SHA-256 (16 primeros caracteres) frente a `CHECKSUMS.md` | **PASÓ** — coinciden los 31 archivos listados (el propio `CHECKSUMS.md` no se lista a sí mismo; por eso el inventario declara 31 y el repo contiene 32) |
| Sintaxis JSON de los 3 esquemas (`json.tool`) | **PASÓ** — `ability`, `build` e `item` son JSON válido |
| Validación de los esquemas contra el metamodelo Draft 2020-12 e instancias de ejemplo | **NO EJECUTADA** — la librería `jsonschema` no está disponible en este entorno; no se ha simulado |
| Conteo automatizado del catálogo | **PASÓ** — 24 habilidades, 18 conductos, 24 transformaciones A y 24 B |
| Búsqueda de reglas de muerte/reaparición en GDD y endgame | **FALLÓ (ausencia)** — solo aparece una métrica UX de muertes; no hay regla de game over, reaparición ni penalización |
| Ejecución de Godot, export web o prototipo | **BLOQUEADA / NO EJECUTADA** — no hay `project.godot`, ni binario de Godot en este entorno, ni assets. Nada de esto se ha dado por probado |
| Balance numérico (DPS, TTK, economía) | **NO EJECUTADO** — no existen las tablas de XP, vida/daño enemigo, valores de afijo ni curva de niveles necesarias para simular |

Estados usados según `AGENTS.md`: `PASÓ`, `FALLÓ`, `NO EJECUTADA`, `BLOQUEADA`.

---

## A. Comprensión del proyecto

### Qué es NÁCAR

NÁCAR: El Último Eco (`docs/01_VISION.md`, `docs/02_GDD.md`) es un ARPG de acción y botín **2D con cámara cenital oblicua (3/4), en tiempo real, para un jugador, pensado primero para navegador de escritorio** con Godot 4.x, GDScript tipado, renderer Compatibility y exportación WebGL 2 de un solo hilo.

El jugador es un **Resonante** en el continente marino de Aural. Hace tres siglos, la civilización de los Meridianos construyó el Corazón de Marea, una máquina bajo la costa destinada a conservar recuerdos; su último pulso generó la **Marea Ciega**, que borra barrios enteros de los mapas y de la memoria de sus habitantes y los sustituye por criaturas de sal, vidrio y voces repetidas. El Resonante ancla «ecos» de futuros que nunca ocurrieron y los convierte en técnicas. Una voz, Iria, lo guía desde una campana rota sin que se sepa si es una persona, una grabación o una versión futura del protagonista.

### Experiencia buscada

- Sesiones de 15–30 minutos por expedición/misión, con sesiones largas dedicadas a optimizar builds.
- Bucle principal (`02_GDD.md` §4): prepararse en el refugio → elegir ruta → explorar y combatir → élite/jefe → volver, comparar botín, reciclar y craftear → desbloquear el siguiente reto.
- Combate activo y legible: WASD en 8 direcciones, esquiva con ventana de evasión breve, ataque básico y 5 ranuras de habilidades (Q, E, R, F, 1), telegráficos enemigos con ventana de respuesta y barra de stagger en jefes.
- Progresión a nivel 70 en 4 actos, con desbloqueo gradual: inventario → habilidades → especialización → conductos → crafting → expediciones.
- Endgame: «Cartografía del Eco», expediciones modificables en una mesa cartográfica, 10 rangos de amenaza iniciales, sin temporadas obligatorias, sin comercio entre jugadores y sin diarios/energía.

### Propuesta de valor y diferenciación real

Los pilares declarados son: (1) combate legible con decisiones, (2) builds con identidad sin solución obligatoria, (3) botín que abre decisiones, (4) complejidad explicable en la UI y (5) producción alcanzable mediante vertical slice.

La diferenciación **diseñada** es doble:

1. **Identidad ficcional propia:** memoria física, sal, vidrio, bronce corroído, campanas y restos náuticos; facciones sin villanos caricatura (Vigilia de Bronce, Cartógrafos de Sal, Coro del Fondo); tema «¿qué merece conservarse cuando preservar el pasado impide que exista el futuro?», con tres finales (Restituir, Liberar y el mixto/secreto Sintonizar).
2. **Buildcrafting por capas acotadas**, inspirado en patrones —no en contenido— de Path of Exile (soportes por tags), Last Epoch (especialización por habilidad), Diablo IV (roles legibles de habilidad) y Torchlight: Infinite (capas que alteran el plan de juego), con límites deliberados: 15 puntos por especialización con una sola transformación mayor activa, conductos por tags explícitas, conversión de daño una sola vez, triggers con presupuesto anti-recursión, reliquias que cambian una regla con trade-off, y prohibición explícita de que una clase requiera una reliquia concreta para funcionar.

**Debilidad de identidad detectada:** el documento de visión presenta el **Eco** como «diferenciador propio» y capa de identidad/progresión, pero ningún sistema lo define mecánicamente. En el resto de la biblia «Eco» significa cosas distintas (nombre del endgame, «Conductos de Eco», ecos-fecha narrativa, eco como marca en enemigos enunciada pero no especificada). Hoy el diferenciador mecánico más vendible no existe como regla; existe como tema. Ver CR-06 en la sección F.

---

## B. Inventario documental

Repositorio auditado: 32 archivos, ~392 KB, un único commit. Todo el contenido vive bajo `nacar_arpg_ai_pack/`. **No hay `AGENTS.md` ni `README.md` en la raíz**, aunque el propio `README.md` del paquete (§«Cómo instalarlo») instruye copiarlos a la raíz y situar las skills donde el agente las descubra. El paquete está entregado, pero no instalado según su propia instrucción (CR-01).

### Documentos leídos íntegramente

| Archivo | Responsabilidad / contenido | Estado |
|---|---|---|
| `AGENTS.md` | Reglas permanentes: orden de prioridad de fuentes, contrato técnico, reglas de combate/datos, web/persistencia, Definition of Done | Leído |
| `PROMPT_MAESTRO.md` | Encargo original de auditoría y criterios no negociables | Leído |
| `README.md` | Descripción del paquete, 6 decisiones base, instalación y orden de lectura | Leído |
| `MANIFEST.md` | Inventario y propósito de cada ruta | Leído |
| `CHECKSUMS.md` | Integridad SHA-256 de 31 archivos | Verificado por cálculo en esta auditoría: **PASÓ** |
| `docs/01_VISION.md` | Identidad, pilares, alcance de lanzamiento y exclusiones | Leído |
| `docs/02_GDD.md` | Cámara/controles, bucle, campaña, progresión, encuentros, inventario, dificultad, accesibilidad | Leído |
| `docs/03_NARRATIVA.md` | Premisa, tema, 3 facciones, elenco, 4 actos con jefes y revelaciones, 3 finales | Leído |
| `docs/04_CLASES_BUILDS.md` | 4 clases, 8 maestrías, recursos, 8 capas de build, atributos, árbol pasivo «Cartografía de Cicatrices», respec, 8 builds de referencia | Leído |
| `docs/05_SISTEMA_HABILIDADES.md` | Modelo de habilidades, progresión 1–20, especialización (3 rutas, 15 puntos, 1 transformación mayor), conductos, reglas anti-combo, tags, UX y criterios de aceptación | Leído |
| `docs/06_CATALOGO_HABILIDADES.md` | 24 habilidades (6/clase) con rol/tags/rutas/2 transformaciones, y 18 conductos | Leído y contado por script |
| `docs/07_OBJETOS_CRAFTEO.md` | 10 slots, rarezas, afijos por tiers, 8 reliquias semilla, crafting, loot y filtro | Leído |
| `docs/08_COMBATE_BALANCE.md` | Objetivos TTK, fórmula de daño, conversión, defensas, estados, stagger, recursos, roles enemigos, matriz de balance | Leído |
| `docs/09_ENDGAME_UX.md` | Expediciones, modificadores, 10 rangos de amenaza, UI, guardado, accesibilidad, economía y métricas UX | Leído |
| `docs/10_ARQUITECTURA_GODOT_WEB.md` | Plataforma web, capas, carpetas, Resources, Autoloads, flujo de habilidad, IA, rendimiento, guardado y pruebas de export | Leído |
| `docs/11_ROADMAP.md` | Fases 0–5, vertical slice y backlog PRE/SYS/CNT/END | Leído |
| `docs/12_QA_ACEPTACION.md` | Matriz funcional/de sistema/balance/web/rendimiento y Definition of Done | Leído |
| `docs/13_REFERENCIAS.md` | Patrones extraídos de PoE, Last Epoch, Diablo IV y Torchlight: Infinite; referencias oficiales Godot y Agent Skills (consulta: 2027-01-01) | Leído |
| `schemas/ability.schema.json` | Contrato de habilidad (166 líneas) | Leído; JSON válido **PASÓ** |
| `schemas/build.schema.json` | Contrato de build de 5 habilidades (87 líneas) | Leído; JSON válido **PASÓ** |
| `schemas/item.schema.json` | Contrato de objeto/afijos (95 líneas) | Leído; JSON válido **PASÓ** |
| `templates/CHANGE_PROPOSAL.md` | Plantilla de propuesta de cambio con impacto cruzado y migración | Leída |
| `templates/PLAYTEST_REPORT.md` | Plantilla de playtest con métricas medibles | Leída |

### Agent Skills (9, todas leídas íntegramente)

Formato `SKILL.md` con frontmatter `name`/`description`, 26–30 líneas cada una. Son checklists procedimentales portables; no contienen referencias anexas, ejemplos de datos ni scripts.

| Skill | Cuándo usarla | Restricción clave que impone |
|---|---|---|
| `game-director` | Decisiones globales, alcance, contradicciones, roadmap | MVP primero; clasificar cambio, estimar coste/riesgo, versión mínima; registrar cambios estructurales en `CHANGE_PROPOSAL.md` |
| `arpg-systems-designer` | Sistemas completos y dependencias | Declarar bucle, recursos/fuentes/sumideros, exploits previsibles y al menos 2 variantes si hay riesgo alto |
| `combat-skill-designer` | Habilidades, enemigos, jefes, estados | Ficha completa por habilidad: rol, tags, hitbox coincidente con telegraph, 3 rutas, 2 transformaciones, matriz de soportes |
| `build-itemization-designer` | Builds, maestrías, pasivos, afijos, reliquias, crafting | Si una build necesita una reliquia para funcionar, rediseñar la base; comparar con presupuesto equivalente |
| `narrative-world-designer` | Historia, facciones, misiones, jefes | Hilo principal comprensible sin textos opcionales; decisiones sin bloquear builds; jefes con razón narrativa y patrón |
| `godot-architect` | Arquitectura antes de crear subsistemas | Separar definiciones inmutables de estado runtime; Autoloads escasos; sin C#/GDExtension para web |
| `godot-gameplay-implementer` | Implementar cuando el usuario autorice código | Inspeccionar Git/versión/estructura antes de tocar archivos; cortes verticales; no simular pruebas no ejecutadas |
| `arpg-qa-balance` | Balance, exploits, builds dominantes | Matriz de builds de referencia; cambio mínimo sobre la causa; registrar lo no ejecutado como pendiente |
| `browser-performance-qa` | Cada hito que toque el runtime web | Export real servido por HTTP/HTTPS (nunca `file://`); probar persistencia, input, audio, foco y FPS en navegador |

**Aplicación en esta auditoría:** se han usado `game-director` (alcance), `arpg-systems-designer` (acoples), `combat-skill-designer` (fichas del catálogo), `build-itemization-designer` (capas de build), `narrative-world-designer` (actos/finales), `godot-architect` y `browser-performance-qa` (viabilidad) y `arpg-qa-balance` (matriz y veredictos PASÓ/FALLÓ/NO EJECUTADA). `godot-gameplay-implementer` no aplica aún porque no se ha autorizado ni ejecutado código.

**Evaluación de las skills:** correctas como procedimiento mínimo y coherentes con `AGENTS.md`, pero superficiales: hay solape entre `arpg-systems-designer`, `combat-skill-designer` y `arpg-qa-balance`, y ninguna define datos de ejemplo, presupuestos numéricos ni enlaces a qué secciones de `docs/` consultar en cada caso (solo `game-director` cita rutas). No bloquean el trabajo; tampoco sustituyen a la biblia. Mejora recomendada a medio plazo: añadir a cada skill una sección «Referencias obligatorias» con rutas concretas.

---

## C. Estado real del repositorio

- **Git:** un solo commit (`c7e4bcd`, «Información Base», 2027-01-01), 32 archivos, 2.388 inserciones. Rama de trabajo: `arena/eb894730-project-mavi-arpg`. Sin cambios pendientes al iniciar esta auditoría.
- **Implementado en juego: nada.** No existe `project.godot`, `export_presets.cfg`, ningún `.gd`, `.tscn`, `.tres`, textura, audio, escena, test automatizado, CI ni `.gitignore`. No hay binario de Godot disponible en este entorno.
- **Diseñado (documentado, no validado en ejecución):** 4 clases/8 maestrías, árbol pasivo propuesto, 24 habilidades con rutas y transformaciones descritas, 18 conductos en tabla, sistema de afijos/reliquias/crafting, fórmula de daño, estados, endgame y arquitectura Godot/web completas sobre el papel.
- **Incompleto incluso como diseño:** nodos concretos del árbol pasivo y de especialización (0 definidos), tablas numéricas (XP, vida/daño, valores de afijo), catálogo de modificadores de élite y de expedición, misiones/díálogos, esquema de guardado, reglas de muerte, pipeline de arte/audio y herramientas de edición de árboles.
- **Estructural:** el contenido está anidado en `nacar_arpg_ai_pack/` y no instalado en raíz según el propio `README.md` (sin `AGENTS.md` raíz, sin `skills/` descubrible por convención, sin `docs/` en raíz).

### Decisiones confirmadas / propuestas / pendientes

**Confirmadas** (repetidas en varios documentos o marcadas como decisión base en `README.md`):
1. Un jugador; sin online, PvP, comercio, temporadas ni monetización de poder en el lanzamiento.
2. 2D cenital oblicuo 3/4, tiempo real, zonas instanciadas; sesiones 15–30 min.
3. Godot 4.x, GDScript tipado, Compatibility, export web de un solo hilo, sin C#/GDExtension en web.
4. 4 clases, 2 maestrías por clase (se elige una), nivel máximo 70, 4 actos.
5. 5 ranuras de habilidades + básico + esquiva; especialización de 15 puntos con 3 rutas y 1 transformación mayor activa; conductos por tags; conversión única; triggers no recursivos con presupuesto.
6. 10 slots de equipo; rarezas base/templado/raro/reliquia; afijos T1–T5 con crafting hasta T4; ninguna build obligada a una reliquia.
7. Guardado en `user://` versionado con escritura segura y export/import JSON.
8. Originalidad: referencias solo como patrones; comprobación de marca antes de publicar (el nombre es provisional).

**Propuestas / hipótesis de prototipo** (los propios documentos las marcan como a calibrar): cooldown de esquiva 2,5 s e i-frames 0,12–0,18 s; fórmula de armadura con K y cap 70 %; resistencias 75 %/−50 %; todos los coeficientes, costes y cooldowns del catálogo; objetivos TTK (normal 1–3 s, pack 3–6 s, élite 8–15 s, jefe 45–90 s); objetivos web (60 FPS referencia, 40–60 enemigos, 100–150 proyectiles, <20 MB); ejemplos de reliquias y efectos de conductos; niveles 5/10/20/30/40 de desbloqueo de ranuras de especialización.

**Pendientes críticos:** versión exacta de Godot; tamaño del equipo y capacidad de arte; reglas de muerte; nivel de maestría y ritmo de desbloqueo de la barra; si la definitiva ocupa una de las 5 ranuras; si las habilidades son de clase cerrada; definición mecánica del Eco y del Ward; modo base de acumulación de DoT; mapeo arma→habilidad; curvas XP/stats/enemigos/afijos; catálogos de modificadores; esquema de guardado; soporte Safari; alcance real de los tres finales.

---

## D. Auditoría de diseño

### D.1 Dirección e identidad
Identidad ficcional fuerte y coherente (memoria física, Marea Ciega, facciones con punto ciego, jefes que son abusos del Corazón, no monstruos genéricos). Riesgo principal: la promesa diferenciadora «Eco» no tiene sistema (CR-06) y la plantilla de las 24 habilidades es simétrica por clase (básico de objetivo único, despeje, movilidad/utilidad, control, fantasía propia, definitiva), lo que da legibilidad pero también previsibilidad; el Vinculante rompe el molde al no tener movilidad propia.

### D.2 Narrativa
Premisa, tema y revelaciones por acto están bien construidos (`03_NARRATIVA.md`): cada acto tiene fantasía visual, jefe temático y revelación causal. Faltan: beats de misión jugables, diálogos, matriz de flags de facción en guardado y coste de producción de 3 finales con consecuencias en zonas. La regla «ninguna decisión bloquea una clase o build esencial» es correcta y debe mantenerse como criterio de aceptación del sistema de finales.

### D.3 Clases, maestrías y builds
Las 4 clases tienen fantasía, recurso único y dos maestrías con keystone y trade-off (Custodio/Juramentado y Desgarrador; Acechador/Ojo de Ceniza y Sabueso de Trampa; Tejedor/Prismático y Monolito; Vinculante/Pastor de Ecos y Oráculo Marchito). Las 8 capas de build de `04_CLASES_BUILDS.md` (clase, maestría, barra, especialización, conductos, pasivos, equipo, ejecución) están bien repartidas: ninguna capa resuelve sola la build, el respec es barato y se prohíbe depender de una reliquia.

Problemas:
- **Las habilidades parecen cerradas por clase** (`class_id` obligatorio, cada una gasta el recurso de su clase). No hay híbridos entre clases; la experimentación híbrida queda delegada a pasivos, elementos y equipo. Esto es defendible, pero debe confirmarse como decisión consciente: limita el techo de experimentación típico del género.
- **Maestría sin nivel de desbloqueo ni árbol:** solo hay keystone + una línea de identidad por maestría; el nivel requerido se cita sin cifra (`02_GDD.md` §6).
- **Arma→habilidad sin mapear:** cada clase lista familias de armas, pero no qué cambia al pasar de espada y escudo a mandoble, o de arco a cuchillas; los coeficientes «de arma» del catálogo presuponen un arma por defecto.

### D.4 Habilidades y especialización
El catálogo es lo más sólido del paquete: las 24 habilidades tienen rol, tags, patrón, coste/recurso orientativo, 3 rutas con nombre y 2 transformaciones con trade-off real (p. ej. Arpón de Retorno vs Ancla Profunda; conversión parcial a frost en Aguja de Marea). Eso cumple la regla de calidad de `05_SISTEMA_HABILIDADES.md` («al menos dos rutas cambian el modo de uso») sobre el papel.

Lagunas: no hay nodos concretos (cuántos por ruta, costes, prerrequisitos, condición para desbloquear la transformación mayor), ni ninguna distancia/área/hitbox numérica; el coste de recurso es a menudo condicional («15 Guardia para ampliar», «consume hasta 30») y el esquema solo admite un coste único; la definitiva no aclara si ocupa una de las 5 ranuras. Producir 24 árboles de especialización × 15 puntos es, por sí solo, un subsistema de contenido y de UI/editorial mayor (ver E.4).

### D.5 Conductos de soporte
Los 18 conductos tienen compatibilidad por tags, efecto y coste. Riesgos: su potencia no está acotada numéricamente («repite una vez parte del efecto» sin presupuesto de triggers por conducto), no existe esquema de datos para conductos, y el momento de desbloqueo del segundo espacio no está fijado. En implementación deben compilarse a modificadores del perfil de habilidad con `max_repeats` y límites por evento explícitos, como ya exigen las reglas anti-combo.

### D.6 Combate
Objetivos TTK razonables y fórmula con separación `increased`/`more`, conversión única y sin doble dipping: decisiones maduras que eliminan la clase de exploits más común en ARPG. Faltan, en cambio, todas las cifras espaciales y de feel (velocidad de movimiento en unidades/s, rangos, áreas, tiempos de telegraph, velocidad de proyectil), la definición de crítico (probabilidad/multiplicador base, interacción con DoT), y la resolución del modo base de quemadura (cargas vs intensidad, CR-08). La esquiva universal más una habilidad de movilidad por clase (teletransporte incluido en Tejedor) puede apilar invulnerabilidades si no se define un presupuesto global de i-frames.

### D.7 Progresión
Nivel 70 con ~75–80 puntos pasivos implica 69 de nivel + 6–11 de campaña, pero las recompensas por acto no están cifradas; los ~120 nodos incluyen notables de 2 puntos, así que el número alcanzable de nodos es menor del que sugiere la cifra. No hay curva de XP, crecimiento de stats base por clase ni escalado enemigo: sin esto, campaña y TTK no son verificables.

### D.8 Objetos, afijos, reliquias y crafting
Marco correcto: 10 slots, 4 rarezas, tiers T1–T5 con crafting hasta T4, familias de afijos con grupos/pesos para evitar objetos absurdos, 4 materiales (fragmentos, esencias, sellos, memorias) y 5 operaciones con vista previa y sin destrucción opaca. Las 8 reliquias de ejemplo cambian reglas con coste, como se exige.

Lagunas: cero valores por tier, cero bases de objeto (daños de arma, implícitos), cero pesos por familia; el esquema de item no distingue prefijo/sufijo ni ranura de anillo A/B, y mezcla definición con instancia. El Ward aparece como defensa en `07`/`08` sin ninguna fuente que lo genere (ninguna clase, habilidad o reliquia lo otorga de forma definida): capa fantasma (CR-05).

### D.9 Campaña, enemigos y endgame
Campaña de 4 actos compacta con paletas de enemigos reutilizables y jefes temáticos; endgame de expediciones modulares con modificadores por familias y advertencias de incompatibilidad. Faltan: datos por enemigo (vida, daño, telegraphs, IA), catálogo de modificadores de élite y de expedición, niveles por acto, y el sistema de fragmentos para jefes de ruta. La economía (oro/materiales) no tiene tasas de obtención/gasto: sin ellas no se puede calibrar respec ni crafting. **No hay reglas de muerte** en campaña ni en expedición (reaparición, pérdida, penalización): es un hueco de bucle central, no un detalle.

### D.10 UX y accesibilidad
La lista de `09_ENDGAME_UX.md` (comparación con contexto, no solo DPS; origen de stats por fuente; desglose por tipo de daño; color + icono/patrón; remapeo con aviso de conflictos; reducción de partículas/números) es mejor que la media del género. Lo templado en color sin icono es un error clásico evitado. Falta priorizar qué entra en la vertical slice: tooltips con procedencia de stats y preview de transformación son imprescindibles desde el primer objeto; el modo avanzado `increased`/`more` puede esperar.

---

## E. Auditoría técnica

### E.1 Arquitectura propuesta (`10_ARQUITECTURA_GODOT_WEB.md`)
Correcta en lo esencial: separación presentación/runtime/dominio/servicios; definiciones `Resource` inmutables separadas del estado runtime mutable (HP, cooldowns nunca en el recurso compartido); 4 Autoloads acotados (AppState, ContentRegistry, SaveService, AudioService); flujo de habilidad en 8 pasos con un único `DamageResolver` y `StatusController`; IA escalonada sin recalcularlo todo por frame; guardado versionado con escritura temporal + copia previa, por IDs serializables, nunca referencias a nodos. Este esqueleto, si se respeta, evita el «GameManager gigante» y los loops de triggers.

### E.2 Riesgos técnicos principales
1. **Versión de Godot sin fijar.** «4.x» no es una versión: cambia exports, plantillas web y APIs. Hay que fijar una 4.x estable concreta, con plantilla de export coincidente, antes del primer commit de proyecto.
2. **Web/single-thread:** a cambio de no exigir COOP/COEP (`SharedArrayBuffer`), se pierde el paralelismo nativo. Para un 2D con pooling debería bastar, pero es una hipótesis a medir con la escena de máxima población objetivo, no una certeza.
3. **Persistencia `user://` en navegador:** IndexedDB puede fallar en modo privado, con bloqueo de almacenamiento o en iframes de terceros. El sandbox de previsualización y cualquier embed externo reproducen parte de ese riesgo: el juego debe detectar no-persistencia (`OS.is_userfs_persistent()` como señal orientativa), avisar y ofrecer export/import JSON desde la primera versión jugable, no como parche.
4. **Safari/WebGL2/audio/foco:** solo se declarará compatible tras prueba real (Chrome/Chromium y Firefox primero). Audio que no arranca hasta interacción del usuario y pérdida de foco de teclado con scroll de página son fallos típicos a cubrir en la matriz de `12_QA_ACEPTACION.md`.
5. **Rendimiento:** los objetivos (40–60 enemigos, 100–150 proyectiles/efectos, <20 MB) son razonables para 2D simple, pero con cuerpos físicos por entidad pueden degradar en el export single-thread. La regla del proyecto —perfilar antes de optimizar, pooling solo donde la medición lo justifique— es la correcta; hay que crear la escena de estrés en la fase PRE, no tras el contenido.
6. **Sin pipeline de assets ni de datos:** no hay tamaños de sprite, presupuesto de animación (frames vs esqueleto), compresión de textura/audio, ni herramienta para autorar/editar pasivos y árboles de especialización. La UI+datos de dos sistemas de árboles es probablemente el coste oculto mayor del proyecto.

### E.3 Datos y esquemas
Los 3 JSON son sintácticamente válidos, pero insuficientes como contrato de implementación: no hay esquema de conducto, afijo (definición), estado, enemigo, clase/maestría, nodo pasivo ni guardado; `ability` no tiene `resource_id` ni distingue daño de arma vs hechizo por tipo, y los nodos de especialización son strings vacíos admisibles; `item` no separa prefijo/sufijo ni anillo A/B; `build` exige siempre 5 habilidades activas, incompatible con el early game. Recomendación: v2 de esquemas antes de autorar contenido (detalle en J.2).

### E.4 Herramientas y pruebas
No hay framework de tests elegido (GUT, pruebas propias en GDScript, simulador headless). La matriz de QA es excelente como lista, pero no ejecutable sin proyecto. Recomendación de arquitectura testeable: `DamageResolver` y reglas de estados y triggers como funciones puras sobre datos (clase `RefCounted` sin nodos), de modo que la fórmula, la conversión y los límites anti-trigger se prueben en headless sin abrir el juego; la escena solo orquesta.

---

## F. Contradicciones y problemas

| ID | Tipo / severidad | Evidencia | Consecuencia si no se resuelve | Resolución recomendada |
|---|---|---|---|---|
| CR-01 | Estructural / **alta** | El paquete vive en `nacar_arpg_ai_pack/`; `README.md` §instalación pide `AGENTS.md` en raíz y skills descubribles. No existen en raíz. | Agentes y herramientas que buscan raíz/importan convenciones no aplican las reglas; rutas internas `docs/...` no coinciden con el repo real | Instalar la estructura en raíz (AGENTS.md, PROMPT_MAESTRO.md, docs/, schemas/, skills/, templates/) preservando histórico con `git mv`; decisión de usuario en J.1 |
| CR-02 | Taxonomía / media | `05` define tags canónicas, pero el catálogo usa muchas más (`fork`, `pierce`, `charge`, `counter`, `interrupt`, `burn`, `chill`…) y alterna «hielo» (`04`) con «frío» (`08`) | Compatibilidad de conductos ambigua; implementaciones divergentes por habilidad | Registro cerrado de tags con namespaces (uso/entrega/daño/función/estado) y glosario ES↔ID |
| CR-03 | Esquema vs diseño / **alta** | `ability.schema.json`: `delivery` omite `trap`, `totem`, `curse`, `channel`; `mobility` es a la vez tag de uso y rol; tags libres sin enum | Habilidades del catálogo no son representables; validación débil por diseño | Esquema v2 con ejes separados y enums cerrados; validar las 24 fichas contra él |
| CR-04 | Regla de barra / media | 5 ranuras y 6 habilidades por clase incl. definitiva; `build.schema.json` exige exactamente 5 activas | ¿La definitiva ocupa ranura? ¿Qué representa una build en nivel 1–4? | Decidir: definitiva como 6.º slot fijo o dentro de los 5; relajar build a 0–5 en progresión |
| CR-05 | Capa fantasma / media | Ward definido en `07` y `08`; ninguna clase/habilidad/reliquia lo genera ni lo consume de forma definida; convive con bloqueo, barrera de reliquia y escudo de Contraonda con nombres casi iguales | Defensa temporal implementable de 4 maneras distintas; UI de estados confusa | Decidir: retirar Ward de v1 o definir fuente, decaimiento y cap; glosario de defensas |
| CR-06 | Identidad / **alta** | `01_VISION.md` presenta el Eco como diferenciador; ningún documento lo define como sistema (recurso, marca, rastro…) | La promesa central del juego es solo tema narrativo; riesgo de marketing sin mecánica | Definir un Eco mecánico barato y opcional (no medidor obligatorio) o rebajar la afirmación en visión |
| CR-07 | Terminología / media | «Especialización» = slot desbloqueable (niveles 5/10/20/30/40) + árbol de habilidad + respec; `02` usa «especialización» para la ranura y `05` para el árbol | UI y tutorial confunden dos sistemas; respec mal especificado | Renombrar (p. ej. «ranura de maestría de habilidad» vs «árbol de habilidad») en glosario y docs |
| CR-08 | Sistema / media | Quemadura: «hasta 5 cargas **o** una carga de mayor intensidad… pero no ambas» sin decidir el modo base; igual para sangrado | DoT builds inbalanceables y dos implementaciones posibles | Decidir modo base por estado y qué transformations lo alteran |
| CR-09 | Progresión / media | Maestría «al desbloquear el nivel requerido» sin cifra; puntos pasivos 75–80 sin reparto por nivel/campaña | No se puede diseñar onboarding ni la curva XP | Fijar nivel de maestría y tabla puntos=nivel+acto |
| CR-10 | Modelo de coste / media | Catálogo con costes condicionales y «gasta hasta X»; esquema con único `resource_cost` numérico y sin `resource_id` | Habilidades no expresables; consumo de recurso por clase implícito | Esquema v2: recurso, coste base, coste potenciado opcional, generación con ICD |
| CR-11 | Items / media | `item.schema.json`: slot único `ring`, sin distinción prefijo/sufijo, `implicit` libre, `relic_power` string; 2 anillos equipables | No se puede enforced 2+2 ni unicidad por grupo; anillo B irrepresentable | Separar definición de afijo e instancia; `slot_instance` y tipo de afijo |
| CR-12 | Bucle central / **alta** | Sin reglas de muerte/reaparición/penalización en campaña ni expedición (búsqueda en `02`/`09`: solo una métrica UX) | El bucle principal está incompleto; guardado y dificultad no cerrados | Decidir reglas campaña (reaparición en refugio/checkpoint) y expedición (fallo/abandono) |
| CR-13 | Movilidad / media | Esquiva universal con i-frames + habilidad de movilidad/teletransporte por clase sin presupuesto conjunto | Invulnerabilidad casi permanente en builds de movilidad | Presupuesto global: i-frames no apilables, cooldown compartido o coste de recurso |
| CR-14 | Armas / media | Familias de armas por clase sin efecto sobre habilidades; coeficientes «de arma» en skills de hechizo a medias | Cambiar de arma no cambia el juego de forma legible | Tabla arma→modifica (alcance/velocidad/proyectil) por clase |
| CR-15 | Economía / media | Respec «suave», maestría «alto coste moderado», crafting sin costes ni tasas | Sin números no hay balance de economía posible | Tablas de coste y fuentes/sumideros antes de implementar UI |
| CR-16 | Alcance / **alta** | 24 árboles de habilidad × 15 nodos + ~120 nodos pasivos + 4 actos + 3 finales; sin herramienta de autoría ni equipo declarado | El cuello de botella es producción de contenido/UI, no el combate; riesgo de proyecto infinito | Vertical slice con 1 clase y herramienta mínima de árboles desde la Fase 1; estimación con equipo real |

**Fuente de verdad (Fase 2):** existen visión, GDD, narrativa, sistemas, arquitectura, roadmap y QA; faltan glosario, registro de decisiones, registro de riesgos, esquema de guardado, registro de balance y registro de pruebas como documentos vivos. Esta auditoría cubre el registro de riesgos inicial; se recomienda crear `docs/14_GLOSARIO_Y_DECISIONES.md` al resolver CR-01…CR-16 y no duplicar el resto: balance y QA viven en plantillas ya existentes hasta que haya datos reales.

---

## G. Fortalezas y oportunidades

1. **Anti-exploits de diseño maduros:** separación `increased`/`more`, conversión única sin doble dipping, triggers con presupuesto por fuente/objetivo/ventana, `max_repeats`, DoT que no realimenta su estado, secundarios con generación reducida. Es la base correcta para que la profundidad no se rompa en la primera semana.
2. **Buildcrafting con trade-offs en cada capa:** transformaciones excluyentes con coste, conductos con limitación, reliquias que cambian una regla, keystones con contrapartida, respec barato y prohibición de reliquia obligatoria.
3. **Catálogo de habilidades por encima de lo habitual en preproducción:** 24 fichas con rol/rutas/transformaciones, no una lista de nombres.
4. **Identidad original coherente** entre ficción, nombres de habilidad, enemigos y endgame; referencias estudiadas como patrones, con riesgos de copia explícitamente evitados.
5. **Arquitectura web bien investigada:** single-thread sin COOP/COEP, Compatibility/WebGL2, persistencia IndexedDB con sus límites conocidos, guardado atómico versionado.
6. **QA orientada a métricas:** 8 builds de referencia, matriz por sistemas, playtests con campos medibles. Rara y valiosa en esta fase.
7. **Oportunidades:** el Eco mecánico (si se define con coste cero de complejidad: p. ej. «residuos» de expedición que abaratan reintentos sin ser medidor de combate) podría ser el diferenciador real; el sistema de stagger da valor a control frente a inmunidades; trampas/tótems/invocaciones con caps estrictos son viables en web y poco comunes en ARPG de navegador; las sesiones cortas encajan con expediciones reutilizables.

---

## H. Hoja de ruta recomendada

Mantiene el orden de `docs/11_ROADMAP.md` con dos correcciones: resolver primero lo estructural (CR-01, versión de motor, decisiones J.1) y prototipar la **herramienta de árboles** dentro de la vertical slice, no después.

| Etapa | Objetivo y entregable | Criterio de aceptación (evidencia ejecutada) |
|---|---|---|
| **0-A. Congelar base** | Instalar pack en raíz; fijar versión exacta de Godot 4.x; resolver CR-01/02/06/12 y J.1; glosario; esquema v2 | `project.godot` con versión fijada; export preset web creado; decisiones registradas con fecha |
| **0-B. Spikes técnicas PRE-01…04** | Export web mínimo; persistencia `user://` en navegador; escena gris con movimiento/cámara/colisión; `DamageResolver` puro con tests | `index.html` servido por HTTP abre sin errores críticos de consola, recibe input WASD/ratón; guardado sobrevive a recargar en Chromium; tests de fórmula (base, 2×`increased`, 2×`more`, crítico, conversión, armadura/resistencia) en verde |
| **1. Vertical slice** | Custodio en Salinas: movimiento, esquiva, básico, 2–3 habilidades con 1 conducto y 1 rama de especialización, 3 enemigos con telegraph, 1 élite, 1 jefe con stagger, loot equipable, guardado | Bucle completo jugable en navegador: crear → luchar → lootear → equipar → guardar → recargar → jefe → refugio; FPS/memoria registrados en escena de estrés |
| **2. Sistemas** | Inventario 10 slots + comparación, árbol pasivo con editor mínimo, estados completos, crafting mínimo, loot filter básico, migración de guardado | Matriz de `12_QA` ejecutada por sistema y etiquetada PASÓ/FALLÓ/pendiente |
| **3. Contenido alfa** | 4 clases/24 habilidades, 4 actos, reliquias, endgame de expediciones | 8 builds de referencia completan campaña y un rango de endgame con presupuesto equivalente |
| **4. Beta** | Playtests, balance con simulador, accesibilidad, Safari, rendimiento | Informes de playtest y registro de balance con datos, no intuición |
| **5. Lanzamiento** | Congelación, export final, smoke tests, licencias/marca | Checklist de `11_ROADMAP.md` Fase 5 con evidencia por navegador |

Regla práctica: ningún contenido nuevo entra si no pasa por la vertical slice o por un cambio registrado (plantilla `CHANGE_PROPOSAL.md`).

---

## I. Primera etapa de implementación (siguiente paso, no ejecutada en esta auditoría)

**Etapa 1 — «Fundación ejecutable»** (tickets PRE-01 a PRE-04 de `11_ROADMAP.md`, alcance exacto):

1. **Instalar estructura:** mover el pack a raíz con `git mv` (AGENTS.md y PROMPT_MAESTRO.md en raíz; `docs/`, `schemas/`, `skills/`, `templates/` en raíz); crear `.gitignore` de Godot; crear proyecto con versión fijada de Godot 4.x, renderer Compatibility y preset de export Web single-thread. Archivos: `project.godot`, `export_presets.cfg`, carpeta `scenes/bootstrap/`, `scripts/core/`, `tests/`.
2. **Escena gris (`PRE-03`):** un `Node2D` de arena con límites; personaje con WASD 8 direcciones normalizadas (velocidad diagonal = cardinal), colisión simple, cámara con seguimiento suave y anticipación al cursor acotada, gizmo de dirección de apuntado. Sin arte final: formas geométricas.
3. **Resolver de daño (`PRE-04`):** `DamageResolver` como `RefCounted` puro (sin nodos) que implemente la fórmula de `08`: base + arma×coeficiente + plano elegible, conversión única, suma `increased`, producto `more`, crítico parametrizado, defensa con armadura (K provisional documentado) y resistencias con caps. Tests headless con casos calculados a mano. Servidor dummy con HP que recibe impactos del básico.
4. **Export y persistencia (`PRE-01`, `PRE-02`):** exportar a `index.html`, servir por HTTP local, abrir en Chromium: comprobar input, foco, consola limpia y que un archivo en `user://` (p. ej. contador y timestamp) persiste tras recargar y reabrir; registrar comportamiento si la persistencia se deniega.
5. **Evidencia de cierre:** log de tests, métricas de FPS básicas de la escena gris, capturas o grabación del movimiento, y nota en el registro de decisiones con la versión de Godot fijada y riesgos observados.

Esta etapa se considera completa solo si los 5 puntos se han **ejecutado** (export abierto en navegador real), no si el código compila en el editor. No incluye todavía habilidades con i-frames, enemigos con IA, inventario ni arte.

---

## J. Decisiones pendientes

### J.1 Necesitan consulta/decisión del usuario (producto)
1. **Equipo y capacidad:** ¿cuántas personas, hay artista 2D, y qué plazo realista? Determina si 4 clases/4 actos es alcance de lanzamiento o de roadmap extendido.
2. **Versión exacta de Godot 4.x** a fijar y si se dispone de esa plantilla de export en el entorno de desarrollo.
3. **Muerte y reaparición** en campaña y en expedición (CR-12): penalización, checkpoint, pérdida de progreso de ruta.
4. **Definitiva:** ¿6.º slot fijo o dentro de los 5? (CR-04)
5. **Habilidades cerradas por clase** ¿decisión consciente o se estudian habilidades neutras/compartidas? (D.3)
6. **Eco y Ward:** definirlos mecánicamente o retirarlos de visión/defensas (CR-05, CR-06).
7. **Nivel de maestría** y ritmo de desbloqueo de barra (CR-09).
8. **Modo base de DoT** (cargas vs intensidad) y valores de crítico (CR-08, D.6).
9. **Alcance de finales:** ¿tres finales completos con consecuencias en zonas o variantes de epílogo reutilizando zonas?
10. **Safari como objetivo** ¿se promete o se declara tras prueba?; **marca NÁCAR:** responsable y plazo de comprobación legal.

### J.2 Resolubles desde la documentación con propuesta de bajo riesgo (no bloquean la Etapa 1)
1. Instalar el pack en raíz (CR-01): aplicar tal cual el procedimiento del propio `README.md`.
2. Registro cerrado de tags + glosario ES↔ID y renombrado de «especialización»/defensas (CR-02, CR-05, CR-07) como `docs/14_GLOSARIO_Y_DECISIONES.md`.
3. Esquema v2: conductos, estados, enemigos, afijos (definición), guardado v1; correcciones de `ability`/`item`/`build` (CR-03, CR-10, CR-11).
4. `DamageResolver` puro y tests antes que cualquier escena de combate (E.4).
5. Presupuesto global de i-frames y tabla arma→efectos como documentos de diseño a validar en la vertical slice (CR-13, CR-14).
6. Herramienta mínima de árboles (datos `.tres`/JSON + visor) como spike dentro de la Fase 1, antes de autorar los 120 nodos (CR-16).

### J.3 Supuestos provisionales adoptados en esta auditoría
- Se asume que el alcance de lanzamiento de `01_VISION.md` es aspiracional y que la vertical slice de `11_ROADMAP.md` manda sobre él.
- Se asume navegador de escritorio como objetivo único v1 (móvil fuera), coherente con `README.md` y `01_VISION.md`.
- No se ha aplicado ninguna copia de contenido de los juegos de referencia; los patrones citados son los que el propio paquete documenta en `13_REFERENCIAS.md`.

---

**Limitaciones de esta auditoría:** no se ha ejecutado Godot ni ningún export (no hay proyecto ni binario en este entorno), los esquemas se han verificado sintácticamente pero no contra instancias (librería no disponible), y todo el balance numérico queda como NO EJECUTADO hasta disponer de tablas base. Ninguna conclusión de rendimiento o compatibilidad de esta auditoría debe leerse como medida real.

**Siguiente paso lógico:** decisión sobre J.1 (1–3 en especial) y ejecución de la Etapa 1 (sección I), con evidencia en navegador antes de escribir la primera habilidad de contenido.
