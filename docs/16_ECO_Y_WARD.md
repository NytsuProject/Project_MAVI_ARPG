# 16 — Propuesta: Eco (CR-06) y Ward (CR-05)

> Estado: **propuesta formal, sin implementar** (D-11). Este documento investiga opciones y recomienda una ruta de prototipo. Ninguna regla aquí es decisión cerrada hasta que exista prototipo y playtest registrados con `templates/CHANGE_PROPOSAL.md`.

## 1. Eco — qué debe ser y qué no

La visión (`01_VISION.md`) promete el Eco como diferenciador: «las habilidades dejan rastros, los enemigos conservan marcas breves, las reliquias contienen recuerdos… el endgame permite reconstruir fragmentos de futuros alternativos». Hoy es tema narrativo sin sistema. Requisitos de cualquier solución (de `AGENTS.md` y la instrucción de etapa):

- No es una barra medidor que concede más daño al llenarla (eso duplicaría Guardia/Ímpetu/Flujo/Vínculo y repetiría el error de «un botón más»).
- Debe interactuar con habilidades, transformaciones, pasivas, objetos, jefes y estilos de combate sin crear una quinta capa obligatoria.
- Debe respetar las reglas anti-combo: un eco nunca se dispara a sí mismo, con presupuesto por evento/objetivo/ventana (`05_SISTEMA_HABILIDADES.md` §5).
- En web: coste de CPU por enemigo con eco acotado; prohibido asignar estado complejo a 60 enemigos por frame sin pooling/medición.

### 1.1 Opciones investigadas

| Opción | Mecanismo | Interacciones | Riesgos |
|---|---|---|---|
| **A. Rastros persistentes** | Cada habilidad deja una zona «eco» que repite una copia atenuada al reactivarla | Transformaciones y conductos duplican patrones | **Alto:** explosión de triggers, daño imposible de atribuir, coste web alto. Duplica sistemas de zonas vigentes |
| **B. Resonancia por estados distintos** | Aplicar dos estados/elementos distintos en una ventana crea resonancia consumible | Encaja con Prismático (`04`); solo Tejedor | Media: sistema de clase disfrazado de universal; presión a alternar obligada (la visión lo prohíbe como medidor obligatorio) |
| **C. Fragmentos de futuro (endgame)** | Las expediciones recogen «futuros descartados» que modifican rutas/recompensas futuras | Endgame y narrativa (`09`); cero combate | Bajo en combate, pero no es diferenciador de gameplay momento a momento |
| **D. Impresión de Eco en enemigos** | Ciertas acciones dejan una **impresión** en un enemigo (qué técnica/estado lo marcó, con caducidad); gastarla con otra acción produce un efecto acotado y legible (p. ej. detonar, propagar, consumir para stagger) | Las 4 clases: marca del Acechador, resonancia elemental, contraataque del Custodio que «devuelve» lo impreso, orden del Vinculante que consume impresiones de sus invocaciones; jefes limpian impresiones al cambiar de fase | Medio y controlable: 1 impresión activa maxima por enemigo por defecto, caducidad corta, presupuesto de detonaciones por ventana; estado runtime por enemigo (no en Resources) |
| **E. Sintonía de reliquias** | Las reliquias guardan un «recuerdo» de técnica que se despierta al cumplir una condición de combate | Objetos + transformaciones; cero recursos nuevos | Bajo-medio: riesgo de reliquia obligatoria si el efecto es fuerte; mitigable con la regla ya vigente («ninguna clase necesita una reliquia») |

### 1.2 Recomendación

**Híbrido D + C, con E como vía de objetos, y nada de barra de recurso:**

1. **Impresiones (D) como núcleo de combate.** No se genera ni se gasta un medidor: ciertos nodos de especialización, pasivas y reliquias (nunca el kit base completo) otorgan impresiones al cumplir su condición temática, y ciertas acciones las consumen. Una impresión por enemigo como máximo por fuente, caducidad breve, feedback visual propio (forma+icono, no solo color). Contra jefes: la barra de stagger absorbe la impresión (consume para llenar stagger) y las impresiones se limpian en cada cambio de fase, para que el control siga teniendo valor sin inmovilizar.
2. **Fragmentos de futuro (C) como capa de progresión/endgame**, reutilizando la construcción de rutas de expediciones ya diseñada: son elecciones de ruta con consecuencias (recompensa/riesgo), no moneda de combate.
3. **Sintonía de reliquias (E) como puerta de acceso:** las reliquias semilla de `07_OBJETOS_CRAFTEO.md` pueden referenciar impresiones (p. ej. Ancla de Nácar: la barrera de Guardia excedente deja impresión en quien golpeó), siempre con trade-off y nunca como requisito de viabilidad.
4. **Explícitamente descartado:** medidor global de Eco, copia de habilidades (A) y resonancia obligatoria por alternar elementos (B generalizada). Si B se queda, es como identidad interna de Prismático, no como sistema universal.

### 1.3 Matriz de riesgos de la recomendación

| Riesgo | Mitigación | Criterio de aceptación del prototipo |
|---|---|---|
| Loops impresión→detonación→impresión | La detonación no puede crear impresiones; presupuesto `max_events_per_window` por enemigo; secundarios no generan impresiones salvo regla explícita de nodo | Tests de cadena 2 y 3 habilidades sin bucle (matriz de `12_QA`) |
| Doble escalado del daño detonado | La detonación usa el perfil escalar declarado, sin recalcular conversión sobre daño ya convertido | Caso de test con conversión en el resolver |
| Coste web (estado por enemigo) | 1 impresión/enemigo, expiración por tiempo, sin nodos nuevos; se mide en escena de estrés PRE | FPS/memoria registrados antes/después |
| Ilegibilidad («¿por qué explotó?») | Icono+forma por técnica impresora; tooltip de detonación nombra la fuente | Playtest: el jugador identifica la causa de la detonación y de su muerte |
| Build obligatoria en torno a impresiones | El kit base funciona sin impresiones; son capa de especialización/pasivo/reliquia | Build de referencia sin Eco completa campaña (matriz `12_QA` §4) |

### 1.4 Orden de validación propuesto

1. Tras la vertical slice: prototipo D con **una sola habilidad** (p. ej. Flecha de Sal marca → Sal de Herida, transformación ya catalogada que consume marca: es D sin sistema nuevo, solo leyendo la impresión) y un único enemigo de prueba.
2. Solo si ese prototipo se lee bien en playtest, generalizar la impresión como primitiva de datos (`StatusDefinition`-like, runtime mutable) y abrir 1 nodo por clase como experimento.
3. C nunca antes de que existan expediciones; E llega con las reliquias de la vertical slice (1 reliquia).

## 2. Ward — ¿existe una razón real?

### 2.1 Estado actual en los documentos
`07` lo lista entre defensas de equipo y `08` lo define en una línea («defensa temporal que decae o se recupera bajo reglas explícitas; no debe superar vida sin coste»). Ninguna clase lo genera, ninguna habilidad lo otorga de forma definida (`Contraonda` otorga «escudo propio», la reliquia Ancla de Nácar una «barrera breve» de Guardia) y no aparece en `04_CLASES_BUILDS.md`.

### 2.2 Análisis de solape

| Defensa vigente | Qué cubre ya |
|---|---|
| Vida | Margen universal |
| Armadura | Mitigación física con rendimiento decreciente |
| Resistencias/penetración | Mitigación elemental/ruina por tipo |
| Bloqueo (Custodio) | Niega/reduce golpes con frecuencia limitada; alimenta Guardia |
| Guardia + barreras de habilidad/reliquia | Defensa temporal ligada a la identidad del Custodio |
| Esquiva con i-frames | Negación temporal universal |

Ward como pool de HP temporal **antes** de la vida duplicaría la barrera del Custodio y crearía una segunda pregunta de balance («¿cuánto pool gratis por ítem?») sin una fantasía de clase que lo reclame hoy. Su única razón de ser independiente sería dar al Tejedor (menor vida) una defensa acumulable por Flujo distinta del bloqueo — pero eso es una hipótesis de clase no documentada, no un hueco probado.

### 2.3 Recomendación

**Diferir Ward fuera de v1 y del `DamageResolver` (D-10).** No se borra el término de `07`/`08`: se marca «capa diferida» y cualquier barrera concreta se modela hoy como mitigación/escudo de habilidad con reglas propias (como ya hacen Contraonda y Ancla de Nácar). Si un prototipo de Tejedor demuestra que necesita pool temporal para ser viable frente a burst, se reabre con `CHANGE_PROPOSAL.md` y entonces se fijan, como mínimo: orden de absorción (tras armadura/resistencia, antes de vida), decaimiento o recuperación, cap respecto a vida máxima, incompatibilidad de fuentes simultáneas y cómo lo ve la UI. Hasta entonces, el resolver expone la salida de defensa sin término Ward y ningún afijo de equipo lo otorga.

## 3. Conclusión

- **Eco:** pasa de eslogan a primitiva de diseño testeable (impresiones acotadas + fragmentos de ruta), sin medidor. Pendiente de prototipo con una habilidad.
- **Ward:** sin justificación suficiente; diferido sin coste. Retirarlo del modelo de daño v1 simplifica defensa y UI desde el primer día.
