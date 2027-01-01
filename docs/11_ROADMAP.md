# 11 — Roadmap de desarrollo

## Principio

Construir una vertical slice que demuestre el ciclo completo antes de multiplicar contenido. Cada fase termina con una compilación reproducible y pruebas registradas.

**Estado 2027-01-01 (etapa preparatoria):** decisiones D-01...D-11 cerradas (`14_DECISIONES.md`), estructura en raíz (CR-01), esquemas v2 validados y scaffold técnico PRE-01/PRE-03/PRE-04 creado. PRE-02 (export y persistencia en navegador) está BLOQUEADA en el entorno de IA por descarga del binario de Godot 4.8; evidencia y checklist de cierre en `18_ETAPA_PREPARATORIA.md`. No se avanza a Fase 1 hasta cerrar PRE-02 con un navegador real.

## Fase 0 — Preproducción validada

**Objetivo:** reducir contradicciones de diseño y riesgo técnico.

Entregables:
- Visión, GDD, historia, clases y fórmula de combate aprobadas.
- Mapa de dependencias y backlog priorizado.
- Prototipo técnico mínimo de export web y lectura de input.
- Prueba de guardado `user://` en navegador.
- Test de rendimiento con una escena vacía y sprites básicos.

No empezar el catálogo masivo antes de validar esta fase.

## Fase 1 — Vertical slice

**Contenido recomendado:** Custodio/Juramentado, una zona de Salinas, tres enemigos normales, una élite, un jefe, 6 habilidades, una parte del árbol pasivo, 15–20 bases/afijos, 1 reliquia y crafting mínimo.

El jugador debe poder:
1. Iniciar partida y crear personaje.
2. Moverse, atacar, esquivar y usar habilidades.
3. Matar enemigos con telegráficos y estados.
4. Recoger botín, comparar/equipar y reciclar.
5. Guardar, cerrar y recuperar progreso en el navegador.
6. Derrotar al jefe y volver al refugio.
7. Exportar y jugar la build desde un navegador real.

**Criterio de salida:** el bucle completo funciona; no importa que solo haya una zona.

## Fase 2 — Sistemas completos

- Inventario, equipo y afijos.
- Especialización de habilidad y conductos.
- Árbol pasivo y maestrías.
- Estados alterados, bosses y elites.
- Loot filter, crafting y migración de guardado.
- Herramienta de depuración de daño y procedencia de stats.

## Fase 3 — Contenido alfa

- Completar las cuatro clases y ocho maestrías.
- Catálogo de habilidades y conductos iniciales.
- Campaña de cuatro actos con jefes.
- Reliquias, familias de afijos y misiones.
- Primer endgame de expediciones.

## Fase 4 — Beta cerrada

- Pruebas con jugadores de estilos distintos.
- Balance de builds de referencia.
- Accesibilidad, UI, tutorial y onboarding.
- Compatibilidad de navegadores, guardado y rendimiento.
- Corrección de exploits, triggers y casos extremos.

## Fase 5 — Lanzamiento

- Congelación de contenido y balance.
- Export final con versión de motor fija.
- Pruebas de smoke en navegadores objetivo.
- Backup/migración/export de guardados.
- Créditos, licencias, privacidad y distribución.

## Backlog inicial de tickets

| ID | Tarea | Prioridad | Dependencia | Aceptación |
|---|---|---|---|---|
| PRE-01 | Crear export web mínimo | P0 | ninguna | abre desde servidor y recibe input |
| PRE-02 | Probar guardado IndexedDB | P0 | PRE-01 | recupera datos tras refresco/cierre |
| PRE-03 | Crear escena de combate gris | P0 | PRE-01 | movimiento, colisión, cámara |
| PRE-04 | Resolver daño físico simple | P0 | PRE-03 | fórmula testeada con casos conocidos |
| PRE-05 | Proyectil y área | P0 | PRE-04 | daño y colisión coherentes |
| PRE-06 | Una habilidad Custodio | P0 | PRE-05 | cooldown/coste/telegráfico/feedback |
| PRE-07 | Enemigo con ataque anunciado | P0 | PRE-03 | jugador puede leer y esquivar |
| PRE-08 | Loot + equipar + guardar | P0 | PRE-04 | el drop persiste |
| SYS-01 | Recurso AbilityDefinition | P1 | PRE-06 | valida schema y carga datos |
| SYS-02 | Aplicador de estados | P1 | PRE-04 | acumulación y duración probadas |
| SYS-03 | Inventario completo | P1 | PRE-08 | 10 slots y comparación |
| SYS-04 | Conductos compatibles | P1 | SYS-01 | validación por tags |
| SYS-05 | Árbol de habilidad | P1 | SYS-01 | punto, respec, transformación |
| SYS-06 | Árbol pasivo | P1 | SYS-01 | rutas conectadas y presupuesto |
| CNT-01 | Segunda región | P2 | vertical slice | mezcla de enemigos distinta |
| CNT-02 | Segunda clase | P2 | sistemas | builds de referencia funcionales |
| END-01 | Expedición modificable | P2 | campaña | riesgo/recompensa medible |

## Regla para cada PR/commit

Debe tener un objetivo de jugador, una prueba demostrable, una lista de archivos y una nota de riesgo. Evitar PR gigantes que combinen arquitectura, contenido y balance sin separación.


## Vertical slice (2027-01-01)

La etapa activa es la Vertical Slice especificada en `docs/19_VERTICAL_SLICE.md`: VS-00 (especificación y contratos) → VS-01 (primer combate) → VS-02 (especialización/conductos) → VS-03 (botín/progresión) → VS-04 (zona/jefe/guardado). Hasta cerrarla no se amplía el catálogo completo ni se añaden clases.
