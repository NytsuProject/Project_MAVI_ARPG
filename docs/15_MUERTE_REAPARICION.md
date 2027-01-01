# 15 — Muerte y reaparición (CR-12)

> Reglas completas del ciclo de muerte. Resumen de decisión en `14_DECISIONES.md` (D-06, D-07). Esta etapa documenta; la implementación llega con los sistemas de campaña/expediciones. Los valores marcados *provisional* se revisan en playtests.

## 1. Principios

1. La muerte nunca borra progreso de personaje (XP, niveles, equipamiento equipado) en ningún modo v1.
2. La muerte siempre enseña la causa: pantalla de caída con último daño recibido, fuente y defensas relevantes (métrica UX de `09_ENDGAME_UX.md` §10).
3. El botín **recogido** (mochila) se conserva siempre. El botín **en el suelo no recogido** se pierde al reaparecer en campaña solo si pertenece al encuentro que te mató y queda atrás del checkpoint ya superado; en expedición se rige por §4.

## 2. Campaña

### 2.1 Regla
Al morir en campaña: reaparición en el **último checkpoint** (refugio de Nácar o puesto de campana activado de la zona actual), con vida y recurso de clase al máximo, **sin pérdida de experiencia ni de equipamiento**, y con los enemigos de la zona en su estado de checkpoint (los ya derrotados antes del checkpoint permanecen derrotados; los posteriores reaparecen).

### 2.2 Qué se conserva y qué no

| Recurso | Al morir en campaña |
|---|---|
| XP y nivel | Se conservan íntegros (sin penalización) |
| Equipamiento equipado y mochila (recogido) | Se conserva íntegro |
| Oro y materiales | Se conservan |
| Progreso de misión principal/secundaria | Vuelve al último estado guardado en checkpoint; la misión activa se reinicia desde su inicio de tramo, no desde cero el acto |
| Drops en el suelo sin recoger | Se pierden (solo existen hasta la reaparición) |
| Enemigos | Reaparecen los posteriores al checkpoint; élites/jefes de ese tramo se reinician con vida plena |
| Temporizadores de expedición | No aplica en campaña |

### 2.3 Jefes de campaña
Morir ante un jefe de acto reinicia el encuentro completo (arena, fases, barra de stagger) desde la puerta del jefe, que actúa como checkpoint automático. No hay coste adicional: la penalización es repetir el aprendizaje del patrón, coherente con «la derrota enseña algo» (`01_VISION.md`). Sin límite de intentos en campaña.

## 3. Estados y transiciones (ambos modos)

```text
VIVO ──(HP<=0)──> MUERTE_CONFIRMADA ──> PANTALLA_CAUSA_CAIDA ──> REAPARICION
 ▲                        │                                          │
 └────────────────────────┴── checkpoint / expedición continúa ─────┘
EXPEDICION: VIVO ─(HP<=0, vidas>0)─> REAPARICION_EN_CURSO_PUNTO_SEGURO
            VIVO ─(HP<=0, vidas=0)─> EXPEDICION_TERMINADA ─> REFUGIO
```

| Estado | Entrada | Salida | Efectos |
|---|---|---|---|
| `VIVO` | Inicio de zona / reaparición | HP llega a 0 | Combate normal |
| `MUERTE_CONFIRMADA` | HP ≤ 0 | Inmediata (input bloqueado) | Se congela el runtime de combate del jugador; se registra causa (fuente, tipo de daño, defensas aplicadas) para la pantalla de caída y el log de depuración de daño |
| `PANTALLA_CAUSA_CAIDA` | Confirmación | Acción del jugador (continuar) | Muestra causa, última fuente de daño y cambio defensivo sugerido; ningún temporizador corre |
| `REAPARICION` (campaña) | Continuar | Checkpoint cargado | Vida/recurso plenos; enemigos según §2.2 |
| `REAPARICION_EN_CURSO` (expedición) | Continuar con vidas restantes | Punto seguro de la ruta | Vida/recurso plenos en el último punto seguro alcanzado de la expedición ya construida |
| `EXPEDICION_TERMINADA` | Continuar sin vidas | Refugio de Nácar | Se cobra lo recogido (§4); se pierde lo no recogido y el progreso de ruta no completada |

Transiciones prohibidas: reaparecer con HP < máximo; conservar estado de jefe parcial tras morir; perder ítems de mochila por muerte en cualquier modo v1.

## 4. Expediciones (Cartografía del Eco)

### 4.1 Regla (provisional, D-07)
Cada expedición otorga **3 oportunidades de vida** (la inicial + 2 reapariciones; el conteo exacto se ajusta en playtests). Al morir con vidas restantes: reaparición en el último punto seguro de la ruta *ya construida* (sala/bifurcación superada), con vida/recurso plenos; los encuentros posteriores a ese punto se reinician; el jefe de ruta o guardián se reinicia completo si la muerte ocurre en él. Al agotar las vidas, la expedición termina y el jugador vuelve al refugio.

### 4.2 Recompensas

| Recurso | Abandonar/morir con vidas restantes | Terminar expedición |
|---|---|---|
| Botín recogido (mochila) | Se conserva | Se conserva |
| Botín en el suelo sin recoger | Se pierde al reaparecer (persiste solo entre muertes si está antes del punto seguro: *provisional*) | Se pierde al salir |
| Materiales de ruta ya entregados (fragmentos cobrados) | Se conservan | Se conservan |
| Progreso de ruta (nodos superados) | Hasta el último punto seguro | Hasta el último punto seguro; la recompensa final del guardián exige derrotarlo |
| XP de la expedición | La ganada hasta morir se conserva | Se conserva |

### 4.3 Encuentros normales vs jefe de ruta
Los encuentros normales se reinician aislados desde el punto seguro. El guardián/jefe de ruta concentra la exigencia: morir en él consume una vida y reinicia el encuentro; no se puede «farmear» su recompensa reintentando porque solo se cobra al derrotarlo o al terminar la expedición (sin su recompensa final).

## 5. Guardado e interacción con checkpoints

- El checkpoint de campaña y el punto seguro de expedición se escriben en el guardado inmediatamente al activarse (con escritura segura de `10_ARQUITECTURA_GODOT_WEB.md` §9), no al morir.
- Morir nunca escribe un guardado «peor»: reaparecer restaura checkpoint/punto seguro ya persistido.
- Quitarse la vida con habilidades de coste de vida (`Deuda de Sangre`) nunca puede ejecutar la muerte: el coste tiene suelo seguro ya documentado en `06_CATALOGO_HABILIDADES.md`; si HP quedara en el suelo, la habilidad no se activa.

## 6. Criterios de aceptación (cuando se implemente)

1. Morir en campaña reaparece en checkpoint con XP/equipo intactos y enemigos del tramo restaurados (test de sistema).
2. Consumir las 3 vidas en expedición devuelve al refugio conservando solo lo recogido (test de sistema).
3. La pantalla de causa identifica fuente y tipo del golpe letal en el 100 % de muertes de playtest (métrica UX).
4. Ninguna muerte puede dejar el juego sin estado de reaparición válido (guardado corrupto de checkpoint ⇒ refugio por defecto).
