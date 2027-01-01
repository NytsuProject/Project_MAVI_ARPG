# NÁCAR: El Último Eco

ARPG de acción 2D para navegador, en desarrollo con **Godot 4.8 Stable** (edición estándar), GDScript tipado y renderer **Compatibility**. Plataforma prioritaria: navegador de escritorio, exportación web **single-thread**.

**Estado (2027-01-01):** etapa preparatoria PRE-01…PRE-04 en curso sobre la auditoría de `AUDITORIA_FASE_10.md`. Hay bíblia de diseño completa, esquemas de datos v2 validados y la base técnica Godot descrita en `docs/18_ETAPA_PREPARATORIA.md` (incluye qué está ejecutado de verdad y qué está bloqueado). Todavía no hay contenido de campaña, ni las 24 habilidades, ni las 8 maestrías implementadas: eso llega después de la vertical slice.

## Estructura del repositorio

```text
AGENTS.md              Reglas permanentes del agente (raíz: descubrimiento directo)
PROMPT_MAESTRO.md      Prompt maestro original del proyecto
AUDITORIA_FASE_10.md   Auditoría integral inicial y hallazgos CR-01…CR-16
docs/                  Biblia de diseño (01–18), decisiones y reglas de muerte/Eco
schemas/               Contratos JSON Schema v2 + ejemplos + registro de tags
skills/                9 Agent Skills (también en .agents/skills/ vía enlace)
templates/             Plantillas de cambio y de playtest
tools/                 Validador de datos (python3 tools/validate_data.py)
project.godot          Proyecto Godot 4.8 (Compatibility)
scenes/ scripts/ tests/  Runtime y pruebas PRE (ver docs/18)
```

Las Agent Skills viven en `skills/<nombre>/SKILL.md` y se enlazan desde `.agents/skills/` para los agentes que siguen la convención `.agents/skills`. Para trabajar en una especialidad, consulta antes su skill (`skills/game-director/SKILL.md`, `skills/godot-architect/SKILL.md`, etc.).

## Decisiones base vigentes

Ver el registro completo en `docs/14_DECISIONES.md`. Resumen: un jugador (sin online/PvP/comercio/temporadas en v1); 2D cenital oblicuo con sesiones de 15–30 minutos; objetivo de contenido de 4 clases/8 maestrías y campaña de 4 actos tras la vertical slice; build por capas (clase, maestría, máximo 5 habilidades —la definitiva compite por una ranura—, especialización, conductos por tags, pasivos, equipo); muerte en campaña sin pérdida al checkpoint y expediciones con 3 vidas provisionales (`docs/15_MUERTE_REAPARICION.md`); guardado en `user://` versionado.

El diseño es original: Path of Exile, Diablo IV, Torchlight: Infinite y Last Epoch se estudian solo como patrones (ver `docs/13_REFERENCIAS.md`); no se copia de ellos nombres, textos, arte ni sistemas protegidos.

## Cómo ejecutar

Requiere **Godot 4.8 Stable estándar** con sus plantillas de exportación web instaladas desde el propio editor (Editor → Manage Export Templates).

1. En un clon limpio, genera las hojas derivadas con `python3 tools/iso_kit_prep.py` y `python3 tools/iso_tilesets.py`. Después abre el proyecto con `godot --path .` o desde el editor.
2. Escena principal de playtest: `scenes/zones/salinas_lumbre_playtest.tscn` (MAP-02A: Las Salinas de Lumbre). La arena clásica permanece en `scenes/zones/combat_test.tscn` como escenario alternativo.
3. Controles PRE: WASD/flechas. Las acciones `move_left/right/up/down` están definidas en `project.godot`.
4. Tests sin abrir el juego:
   - Datos: `python3 tools/validate_data.py`
   - DamageResolver y movimiento: ver comandos en `docs/18_ETAPA_PREPARATORIA.md`.
5. Export web: preset **Web** (single-thread) del proyecto; sirve la carpeta exportada por HTTP/HTTPS (nunca abras `index.html` con `file://`).

## Orden de lectura para agentes e implementadores

1. `AGENTS.md` y `docs/14_DECISIONES.md`
2. `docs/01_VISION.md`, `docs/02_GDD.md`
3. `docs/03_NARRATIVA.md`, `docs/04_CLASES_BUILDS.md`, `docs/05_SISTEMA_HABILIDADES.md`, `docs/06_CATALOGO_HABILIDADES.md`
4. `docs/07_OBJETOS_CRAFTEO.md`, `docs/08_COMBATE_BALANCE.md`, `docs/09_ENDGAME_UX.md`
5. `docs/10_ARQUITECTURA_GODOT_WEB.md`, `docs/11_ROADMAP.md`, `docs/12_QA_ACEPTACION.md`
6. `docs/15_MUERTE_REAPARICION.md`, `docs/16_ECO_Y_WARD.md`, `docs/18_ETAPA_PREPARATORIA.md`
7. `schemas/README.md` y la skill de la especialidad sobre la que trabajes.

Los valores numéricos de estos documentos son objetivos de prototipo hasta que existan simulaciones y playtests registrados; no son verdades de balance.
