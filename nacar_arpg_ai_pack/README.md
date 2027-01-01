# NÁCAR: El Último Eco — Paquete de diseño y Agent Skills

**Versión del paquete:** 1.0 · **Idioma de trabajo:** español · **Motor objetivo:** Godot 4.x · **Plataforma prioritaria:** navegador de escritorio.

Este paquete prepara a una IA para diseñar, especificar, implementar y auditar un ARPG 2D original. No es el juego terminado ni un proyecto Godot ejecutable: es la biblia de diseño, el contrato técnico, los esquemas de datos, los criterios de aceptación y un conjunto de *Agent Skills* reutilizables.

## Qué contiene

- `AGENTS.md`: reglas globales que la IA debe respetar dentro del repositorio.
- `PROMPT_MAESTRO.md`: prompt inicial listo para entregar a tu agente.
- `docs/`: visión, GDD, historia, clases, habilidades, objetos, combate, endgame, arquitectura y plan de desarrollo.
- `skills/`: nueve skills especializadas en formato abierto `SKILL.md`.
- `schemas/`: contratos JSON iniciales para habilidades, objetos y builds.
- `templates/`: plantillas para proponer cambios y documentar pruebas de juego.
- `MANIFEST.md`: inventario del paquete y orden de lectura.

## Decisiones base adoptadas para poder avanzar

1. Juego para un jugador en su primera versión; online, economía entre jugadores, PvP y temporadas quedan fuera del lanzamiento inicial.
2. ARPG 2D con vista cenital oblicua (3/4), combate en tiempo real y arenas/zones instanciadas.
3. Godot 4.x, GDScript tipado y renderizador Compatibility para el objetivo web.
4. Cuatro clases iniciales, dos maestrías por clase y una campaña de cuatro actos.
5. El diseño es original. PoE, Diablo, Torchlight: Infinite y Last Epoch se estudian como referencias de patrones, no como fuentes para copiar nombres, textos, arte, mapas, personajes ni árboles exactos.
6. La profundidad se prioriza sobre la cantidad: cada capa de build debe cambiar decisiones reales y ser legible para el jugador.

Estas decisiones son una línea base de preproducción. La IA puede recomendar cambios, pero debe presentar el motivo, el coste, el impacto en los demás sistemas y una propuesta de migración antes de modificar una decisión estructural.

## Cómo instalarlo en tu repositorio

1. Descomprime el paquete fuera o dentro de tu repositorio de juego.
2. Copia `AGENTS.md` y `PROMPT_MAESTRO.md` a la raíz del repositorio.
3. Copia `skills/` a una ubicación que tu agente reconozca. La estructura sigue el estándar abierto Agent Skills; algunos agentes esperan `skills/`, otros `.agents/skills/` o una ruta de configuración propia. No dupliques skills si tu entorno ya tiene un directorio establecido.
4. Copia `docs/`, `schemas/` y `templates/` a una carpeta de diseño, por ejemplo `docs/game_design/`.
5. Entrega el contenido de `PROMPT_MAESTRO.md` a la IA. Pídele primero una auditoría de coherencia y un plan de vertical slice; no le pidas construir todo el juego en una única tarea.

## Qué hacen realmente las skills

Las skills **no reentrenan ni cambian el modelo**. Le proporcionan instrucciones especializadas, procedimientos repetibles, criterios de calidad y referencias que el agente puede consultar cuando el trabajo lo requiera. Son portables entre agentes que implementen el formato `SKILL.md`, aunque la ruta de descubrimiento depende de cada herramienta.

## Orden recomendado de trabajo

1. Leer `AGENTS.md`, `docs/01_VISION.md` y `docs/02_GDD.md`.
2. Revisar `docs/03_NARRATIVA.md`, `docs/04_CLASES_BUILDS.md` y `docs/05_SISTEMA_HABILIDADES.md`.
3. Revisar `docs/06_CATALOGO_HABILIDADES.md`, `docs/07_OBJETOS_CRAFTEO.md` y `docs/08_COMBATE_BALANCE.md`.
4. Revisar `docs/10_ARQUITECTURA_GODOT_WEB.md` y `docs/11_ROADMAP.md`.
5. Ejecutar el prompt maestro en modo análisis. La primera entrega de la IA debe ser un informe, no una reescritura masiva ni código sin validar.

## Nota de alcance

Un ARPG con cuatro clases, campaña, botín y endgame es un proyecto grande. Este paquete lo convierte en un sistema trazable, pero no sustituye las pruebas con jugadores, la producción de arte/audio ni el balance empírico. Los valores numéricos se marcan como **objetivos iniciales de prototipo**, no como verdades finales.
