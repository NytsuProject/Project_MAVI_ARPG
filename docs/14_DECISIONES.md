# 14 — Registro de decisiones

> Fuente de verdad de decisiones. Cuando un documento de sistema contradiga este registro, este registro manda sobre valores de producción (motor, plataforma, reglas básicas) y el documento de sistema manda sobre su detalle; la contradicción debe anotarse aquí con ID CR-xx de `AUDITORIA_FASE_10.md` y resolverse con el procedimiento de `templates/CHANGE_PROPOSAL.md`.

## Decisiones adoptadas 2027-01-01 (etapa preparatoria)

| ID | Decisión | Origen |
|---|---|---|
| D-01 | Motor: **Godot 4.8 Stable**, edición estándar (sin .NET), GDScript tipado | Instrucción de etapa preparatoria |
| D-02 | Renderizador: **Compatibility** (WebGL 2.0) | Instrucción + `AGENTS.md` §5 |
| D-03 | Plataforma prioritaria: **navegador de escritorio** | Instrucción + `01_VISION.md` |
| D-04 | Exportación web inicialmente **single-thread** (`variant/thread_support=false`); sin requisito COOP/COEP | Instrucción + `10_ARQUITECTURA_GODOT_WEB.md` §1 |
| D-05 | Equipo de referencia: **desarrollo en solitario asistido por IA**. Ninguna solución puede depender de un equipo de arte amplio: placeholder art y reutilización modular son la ruta por defecto | Instrucción de etapa preparatoria |
| D-06 | Muerte en campaña: reaparición en el **último checkpoint**, sin pérdida de XP ni de equipamiento. Detalle y estados: `15_MUERTE_REAPARICION.md` | Instrucción (resuelve CR-12 campaña) |
| D-07 | Expediciones: **3 oportunidades de vida** por expedición; al agotarlas la expedición termina. Se conserva el botín recogido en mochila; se pierde el no recogido. Valores provisionales, a revisar en playtests de dificultad | Instrucción (resuelve CR-12 expedición) |
| D-08 | Barra de habilidades: **máximo 5 espacios activos, no obligatorios**. La definitiva ocupa uno de esos espacios si se equipa; no hay ranura de definitiva independiente | Instrucción (resuelve CR-04) |
| D-09 | Estructura documental en raíz: `AGENTS.md`, `PROMPT_MAESTRO.md`, `docs/`, `schemas/`, `skills/`, `templates/`. Skills canónicas en `skills/` y descubribles también vía `.agents/skills/` (enlace simbólico) | Instrucción CR-01 |
| D-10 | El `DamageResolver` (PRE-04) **no incluye Ward**. Ward queda en propuesta (`16_ECO_Y_WARD.md`), no en el modelo de daño v1 | Instrucción PRE-04 |
| D-12 | Separación VS-01/VS-02 de la Vertical Slice: VS-01 = básico + Estocada + núcleo reutilizable; VS-02 = Barrido, Muro Andante, especialización y conductos. Las interfaces cono/dash quedan preparadas en VS-01 sin implementar esas habilidades | Aclaración de implementación VS-01 (docs/19 §12) |
| D-11 | Ninguno de Eco ni Ward se implementa en esta etapa; Eco se propone en `16_ECO_Y_WARD.md` | Instrucción §5 |

## Decisiones base previas confirmadas (se mantienen)

Las enumeradas en `README.md` §«Decisiones base» y `AUDITORIA_FASE_10.md` §C: un jugador sin online/PvP/comercio/temporadas en v1; 2D cenital oblicuo; 4 clases y 8 maestrías como objetivo de contenido (no de esta etapa); nivel máximo 70; conversión de daño única y triggers no recursivos con presupuesto; ninguna clase requiere una reliquia concreta; guardado `user://` versionado con escritura segura y export/import JSON.

## Decisiones diferidas (no adoptadas todavía)

| Tema | Estado | Dónde se estudia |
|---|---|---|
| Eco como sistema mecánico | Propuesta formal, pendiente de prototipo tras vertical slice | `16_ECO_Y_WARD.md` |
| Ward como defensa independiente | Sin justificación suficiente hoy; diferido, fuera del DamageResolver v1 | `16_ECO_Y_WARD.md` |
| Nivel de desbloqueo de maestría y ritmo de barra | Pendiente de diseño de progresión con curva XP | CR-09 |
| Modo base de acumulación DoT (cargas vs intensidad) | Pendiente; el resolver acepta el estado ya aplicado, no lo genera | CR-08 |
| Habilidades cerradas por clase vs neutras | Pendiente de decisión de producto | Auditoría D.3 |
| Soporte Safari declarado | Solo tras prueba real en el export | `docs/12_QA_ACEPTACION.md` §5 |
| Versión exacta tras 4.8 | Se congela 4.8 hasta prueba de migración | `AGENTS.md` §5 |

## Registro de cambios de este documento

| Fecha | Cambio |
|---|---|
| 2027-01-01 | Creación en la etapa preparatoria (D-01…D-11); resuelve documentalmente CR-01, CR-04 y CR-12 a nivel de decisión |
