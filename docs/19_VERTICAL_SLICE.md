# 19 — Vertical Slice: primera experiencia jugable

> Especificación VS-00. Este documento es el contrato de implementación de VS-01…VS-04: si una implementación futura contradice este texto, se corrige la implementación o se registra el cambio con `templates/CHANGE_PROPOSAL.md`. Decisiones de marco: `14_DECISIONES.md`. Evidencia técnica previa: `18_ETAPA_PREPARATORIA.md` §PRE-05.

## 1. Objetivo de la experiencia

Demostrar, en una sesión de **12–20 minutos**, el bucle completo de NÁCAR con el Custodio como clase piloto, en una única zona instanciada («Salinas de Lumbre — tramo de slice»):

> Aparecer en el refugio/checkpoint → avanzar por la costa de sal → combatir grupos con habilidades activas → leer telegráficos y esquivar → derrotar a un élite y a un jefe (El Campanero Ciego) → recoger y equipar botín mejor → subir de nivel y especializar una habilidad → morir y reaparecer sin perder nada → guardar, recargar la página y comprobar que todo persiste.

La slice **no** demuestra cantidad de contenido; demuestra que los sistemas están conectados: entrada → combate → daño/defensas → recompensa → equipamiento → estadísticas efectivas → guardado → navegador.

## 2. Alcance

### Dentro (VS-01…VS-04)
Movimiento WASD + apuntado con ratón; ataque básico; esquiva; 3 habilidades del Custodio (Estocada, Barrido, Muro) con el sistema de ejecución reutilizable; especialización completa de Estocada (3 rutas, nodos concretos, 2 transformaciones excluyentes) y 2 conductos reales; Guardia como recurso; dos enemigos base con FSM y telegráficos, un élite y un jefe con fases/stagger; botín con inventario y comparación; XP/nivel 1–5; muerte/reaparición por checkpoint; `SaveService` versionado; HUD y paneles mínimos; formas provisionales (sin arte final).

### Fuera (explícitamente)
Las otras 21 habilidades, las otras clases y maestrías, el árbol pasivo completo, crafting, economía avanzada, campana completa de 4 actos, Eco, Ward, inventarios de más de 24 huecos, exportación/importación de guardado (se difiere tras VS-04), multijugador y gamepad (remapeo de teclado sí; mando no).

## 3. Ciclo de juego de la slice

1. **Refugio-checkpoint** (sur de la zona): punto de reaparición, guardado automático al estar aquí y al despejar cada encuentro.
2. **Tramo A:** 3 Hostigadores. Primer contacto con Estocada + Guardia.
3. **Tramo B:** 2 Hostigadores + 1 Bruto. Introduce Barrido (cono) y telegráficos lentos.
4. **Arena élite:** Heraldo Bruto (Bruto con modificador). Introduce Muro Andante ya disponible desde el inicio en la barra.
5. **Arena del jefe (norte):** El Campanero Ciego, 3 patrones y stagger. Puerta de arena activa el checkpoint de jefe.
6. **Recompensa:** botín del jefe + cofre de recompensa garantizada (materiales de la slice: fragmentos/usables solo como contador; sin crafting todavía). Victoria de la slice: cartel «Tramo completado» y retorno libre al refugio; el guardado conserva el jefe derrotado y el nivel/equipo.

Si el jugador muere: reaparece en el último checkpoint según `15_MUERTE_REAPARICION.md` §2 (sin pérdida), con los encuentros posteriores restaurados y el jefe desde su puerta.

## 4. Clase piloto: Custodio (slice)

Sin maestría todavía (fuera de alcance; no es una decisión de diseño nueva, es un recorte de slice — ver §16). Recursos y base:

| Estadística base (nivel 1) | Valor | Nota |
|---|---:|---|
| Vida máxima | 130 | +14 por nivel |
| Armadura base | 4 | +1 por nivel; el escudo equipado suma |
| Daño de arma (sin equipar) | 7 | «mandoble» inicial provisional; el arma equipada lo sustituye |
| Prob. crítico | 5 % | ×1,5 de daño (un roll por objetivo e impacto, en `SkillController`) |
| Velocidad de movimiento | 220 px/s | Techo de velocidad del stat; la esquiva es desplazamiento, no velocidad sostenida |
| Guardia máx. | 100 | Recurso de clase; empieza a 0 |

**Economía de Guardia (reglas anti-bucle):** Estocada genera 7 al impactar (ICD 1,0 s **por objetivo**); Barrido genera 3 por objetivo impactado (ICD 1,0 s por objetivo); una defensa frontal correcta con Muro genera 10 (una vez por activación); recibir daño **no** genera Guardia salvo la ventana de Muro Andante activada. Gastar: Muro potenciado 20 (onda final), Ancla Profunda 20. Ninguna fuente se auto-dispara: lo que nace de un impacto secundario no genera Guardia salvo Estocada/Barrido directos ya enumerados.

**Fórmula de armadura de la slice** (doc/08 deja K abierto; se fija provisional solo para la slice y se recalibra con playtests): `reducción = armadura / (armadura + K)`, cap 70 % (ya encapsulado en `DamageResolver` vía `armor_k`/`max_armor_reduction`).
**Quién aporta K (aclarado en VS-01):** `armor_k` es un campo de la **defensa del objetivo**, inyectado por impacto desde los `CombatStats` del objetivo concreto. El jugador usa `K = 60 + 15 × su nivel` (nivel 1 → 75); cada enemigo lleva su `armor_k` en su definición (`data/enemies/*.json`: Hostigador 60 con armadura 0 —sin efecto—, Bruto 60). Ningún cast guarda la defensa de un objetivo: `DamageContext.to_request(stats_del_objetivo, …)` la aporta en cada impacto.

## 5. Habilidades de la slice

Todas comparten el mismo pipeline (§10). Los números son **objetivos iniciales de slice** (rangos del catálogo, `docs/06`), marcados para ajuste con playtest, no valores de lanzamiento. Tags escritos en el registro v2 (`schemas/README.md`).

### 5.0 Ataque básico (LMB)
Sin coste ni cooldown de habilidad (cadencia de animación 0,38 s bloqueada por el propio patrón), melee sector 70 px / 80°, coeficiente de arma 1,0, físico puro, genera 2 de Guardia (ICD 1 s/objetivo). Es el suelo de daño: ninguna build de la slice debe necesitar una habilidad concreta para matar (criterio tipo `build-itemization-designer`).

### 5.1 Estocada de Ancla — `estocada_de_ancla` (Q)
- **Ficha:** tags `use:attack delivery:melee damage:physical function:single_target behavior:pierce`(solo con ruta Punta/`Punta`); sin marca en slice; apuntado `cursor_direction`; alcance 92 px, sector 46° (línea corta); coeficiente de arma **1,35**; daño físico 100 %; cooldown **0,45 s**; sin coste; genera 7 Guardia/objetivo (ICD 1 s).
- **Comportamiento:** impacto instantáneo en el sector al pulsar; al primer objetivo sólido detiene (salvo Perforación). Si el objetivo muere durante el impacto, el resto del sector se resuelve contra los demás objetivos válidos (el impacto no se pierde ni duplica: registro de golpeados por cast, §10).
- **Escalados válidos:** daño de arma equipada, plano físico elegible por tags de equipo, Filo Convertido (conversión), Cadencia no incluida en slice.
- **Especialización:** §7 (las 3 rutas y las 2 transformaciones se implementan aquí, no en Barrido/Muro).

### 5.2 Barrido de Marea — `barrido_de_marea` (E)
- **Ficha:** `use:attack delivery:melee delivery:cone damage:physical function:clear`; alcance 84 px, cono 110°; coeficiente **1,1** a objetivo único, con caída por número de objetivos: el 1.º recibe ×1,0 del coeficiente, el resto ×0,75 (la diferencia individual/área del catálogo, visible y testeable); cooldown 2,4 s; genera 3 Guardia/objetivo (ICD 1 s).
- **Empowered (20 Guardia, opt-in al pulsar con la habilidad lista):** radio +25 % y stagger ×1,5 a todos los impactados. Sin Guardia suficiente, el Barrido base se lanza igual (el coste potenciado nunca bloquea la habilidad base).
- **Stagger:** aplica `stagger_amount`; a enemigo normal que supera su umbral se le interrumpe la cadena actual y entra en `Stagger` (§6); al jefe le llena la barra.
- **Especialización en slice:** ninguna ruta todavía. Barrido/Muro/conductos demuestran el sistema; los árboles de las demás habilidades llegan con su contenido (la arquitectura no duplica lógica: §7.3).

### 5.3 Muro Andante — `muro_andante` (R)
- **Ficha:** `use:mobility use:guard delivery:dash damage:physical function:defense`; cooldown **9 s**; base sin coste.
- **Comportamiento:** embestida hacia el apuntado de **170 px en 0,22 s** a través de enemigos ligeros (Hostigador/Heraldo; el Bruto y el jefe cortan el desplazamiento); durante la embestida + 0,25 s hay **guardia frontal**: el daño entrante desde el cono frontal de 140° se reduce un **60 %** (antes de armadura/resistencias, vía flag de contexto de defensa del defensor, no como multiplicador de daño del atacante) y cualquier proyectil menor que toque el arco frontal se destruye sin daño (contrato listo; en la slice no hay proyectiles enemigos, sí el propio Arpón como patrón de proyectil futuro).
- **Empowered (20 Guardia):** al terminar, onda frontal (sector 84 px/110°, coef. 0,8 físico, puede interrumpir).
- **Presupuesto de invulnerabilidad:** la guardia de Muro y la esquiva comparten regla: nunca se suman; si coinciden, manda la esquiva (i-frames) y la guardia frontal no refresca su ventana. CD de esquiva 2,5 s e i-frames 0,18 s son hipótesis de `docs/08` a validar en playtest.

### 5.4 Esquiva (Shift o Space, configurable)
Desplazamiento rápido 120 px en 0,16 s hacia el input de movimiento (o hacia el apuntado si no hay input), i-frames 0,18 s, cooldown 2,5 s. Sin daño. No atraviesa muros (colisión del cuerpo manda).

## 6. Enemigos, FSM y telegráficos

Definiciones en `data/enemies/*.json` contra `schemas/enemy.schema.json` (creado en VS-00; ejemplos validados en CI). Números de slice (objetivos a ajustar con combate real):

| Enemigo | Vida | Velocidad | Armadura (K) | Ataque | Telegráfico/Recuperación | XP | Al derrotarlo |
|---|---:|---:|---:|---|---|---:|---|
| Hostigador de Sal | 42 | 105 | 0 | 8 físico, sector 90° a 48 px | 0,45 s / 0,7 s, CD 1,3 s | 18 | 5 % mandoble ilvl 1–4 |
| Bruto de Salitre | 135 | 58 | 8 (K 60) | 20 físico, sector 100° a 66 px | 0,85 s / 1,1 s, CD 2,2 s | 45 | 18 % mandoble ilvl 2–6, 8 % anillo ilvl 3–7 |
| Heraldo Bruto (élite) | 240 | 66 | 14 (K 70) | 24 sector + salto 16 a 150 px | 0,80/0,60 s; CD 2,0/4,0 s | 110 | 45 % mandoble, 25 % anillo; mod. `enfurecido_bajo_50` (+25 % velocidad y daño bajo mitad de vida, una vez) |
| El Campanero Ciego (jefe) | 850 | 62 | 10 (K 80), res. tormenta 15 % | 3 patrones (abajo) | 0,8–1,15 s | 400 | 60 % anillo, 35 % mandoble ilvl 4–8 + cofre garantizado |

### 6.1 Máquina de estados (todos los enemigos)
`Idle → Approach → Telegraph → Attack → Recovery → (Approach | Telegraph)`, con `Stagger` transversal y `Dead` terminal.

- **Idle:** sin jugador en `aggro_range`; respira/patrulla mínimo (sin movimiento de patrulla en slice: se queda y gira hacia el jugador si entra en rango visual).
- **Approach:** se mueve hasta `attack_range`; reevalúa el ataque disponible más cercano (jefe: más abajo). Si se aleja más de `leash_range`, vuelve a su punto de spawn y se cura (**reset de leash**: evita matar desde lejos sin riesgo; en la arena del jefe no hay leash).
- **Telegraph:** dibuja el área **exacta** del ataque (misma geometría que la consulta de impacto: sector/círculo/anillo se calculan con la misma función pura en ambos sitios) y bloquea la dirección hacia el jugador al final del telegraph (el bruto puede seguir girando solo durante los primeros 0,3 s; después, compromiso). Al terminar, pasa a Attack.
- **Attack:** aplica el golpe en el frame de impacto con las porciones del ataque y el `DamageResolver` (defensa del jugador incluida). El área se consulta una sola vez en ese instante.
- **Recovery:** vulnerable, sin moverse; ventana de castigo (el Barrido/Empowered brilla aquí).
- **Stagger:** al llenar `stagger_threshold` (barra visible sobre la cabeza; en élite/jefe, también barra superior del jefe): interrumpe Telegraph/Attack en curso, 1,2 s (2,0 s en jefe) vulnerable con **−20 % de defensa efectiva**, luego gana inmunidad a stagger 3 s (2 s en normales) para no encadenar stunlock.
- **Dead:** emite recompensas una sola vez, suelta botín en el suelo, retira colisión/hurtbox y pasa a cadáver provisional que se desvanece (0,6 s) sin interactuar.

Si el objetivo muere durante un telegraph/ataque del jugador, el enemigo limpia estados/buffers y entra en `Dead` sin liberar efectos póstumos. Si el jugador muere, todos vuelven a `Idle` y a su spawn (coherente con checkpoint §3).

### 6.2 Patrones del Campanero Ciego (jefe de la slice)
- **Tañido cercano** (sector 130°, 86 px, 22 físico): el castigo de proximidad.
- **Onda expansiva** (anillo: exterior 190 px, interior seguro 70 px, 26 tormenta): castiga quedarse lejos… salvo pegado a él. Telegraph = anillo dibujado completo.
- **Campana lejana** (círculos de 150 px de radio de efecto en la posición del jugador al finalizar el telegraph, 30 tormenta): obliga a no quedarse quieto.
- **Fases por vida:** 100–66 % solo tañido + onda; 66–33 % añade campana y −20 % a sus cooldowns; < 33 % «eco final»: −35 % cooldowns y el tañido gana un segundo pulso débil (50 %, 0,35 s después, mismo presupuesto de triggers: no genera Guardia ni aplica estados dos veces).
- Al cambiar de fase: limpia telegraphs en curso, grito visual/sonoro provisional y 1 s de recuperación (ventana de castigo legible).

## 7. Especialización y conductos (VS-02)

### 7.1 Puntos y reglas
Cada habilidad equipada tiene su progreso: **puntos disponibles** (empiezan en 2 al equipar la habilidad en la slice; +1 por nivel de personaje hasta 15). Gastar en nodos de rutas; una transformación mayor exige **≥ 5 puntos invertidos en su ruta** y solo una transformation puede estar activa: cambiarla pide confirmación y reembolsa íntegro el coste de la ruta de la saliente (en la slice el respec es gratuito para experimentar; el coste económico real es decisión posterior con `CHANGE_PROPOSAL.md`). La deselección de la habilidad conserva nivel y puntos (docs/05).

### 7.2 Árbol concreto de Estocada de Ancla (reemplaza los placeholders de los ejemplos)

**Ruta Muro** — «avanzar es protegerse» (coste total 6):

| Nodo | Coste | Efecto |
|---|---:|---|
| `muro_vanguardia` | 2 | Tras impactar, reducción frontal del 12 % durante 1,5 s (flag de defensor, no apilable consigo misma: refresca) |
| `muro_pasofirme` | 2 | Si Estocada impacta ≥ 2 objetivos, +3 Guardia extra (sin superar el ICD por objetivo ya aplicado) |
| `muro_rebote` | 2 | Si recibe un golpe frontal en los 1,5 s tras una Estocada, la siguiente Estocada gana +15 % de daño (consume la ventana al usarla) |

**Ruta Punta** — «atravesar» (coste total 6; habilita Arpón):

| Nodo | Coste | Efecto |
|---|---:|---|
| `punta_borde` | 2 | +10 % de daño de Estocada (increased por tag, no more) |
| `punta_perforacion` | 2 | La línea de impacto se extiende 46 px más y puede golpear un 2.º objetivo al 60 % de daño |
| `punta_ruptura` | 3 | El primer impacto aplica **Ruptura**: +12 % de daño físico recibido del jugador durante 4 s (refresh, no stack) |

**Ruta Juramento** — «castigar la ofensiva» (coste total 6; habilita Ancla Profunda):

| Nodo | Coste | Efecto |
|---|---:|---|
| `juramento_guardia` | 2 | +2 Guardia por impacto de Estocada (mismo ICD/objetivo) |
| `juramento_castigo` | 2 | +4 Guardia extra si el objetivo está en Telegraph o Attack |
| `juramento_solido` | 3 | Al recibir daño frontal en los 1,5 s tras Estocada: +8 Guardia (ICD global 5 s, una vez por ventana) |

**Transformación A — Arpón de Retorno** (Punta ≥ 5): Estocada deja de ser instantánea y se convierte en un **proyectil devuelto**: sale 190 px en línea recta atravesando objetivos y regresa al jugador; primer impacto al 75 % de daño; cada objetivo puede ser golpeado una vez por trayecto (ida o vuelta, registro del cast); atraviesa al 2.º+ con el 60 %. Cambia el posicionamiento (busca líneas, no pegarse) y el riesgo (el arpón no vuelve si el jugador se teletransporta… en slice: vuelve siempre al punto de cast si el jugador se movió, para no perder la habilidad).
**Transformación B — Ancla Profunda** (Juramento ≥ 5): consume **20 de Guardia** (sin Guardia no se puede lanzar: el tooltip lo dice), golpe lento (0,25 s de preparación con telegraph propio), coeficiente **2,3** (vs 1,35), aplica **Sangrado** (5 cargas máx., 0,5 s/tick, cada carga 8 % del daño del golpe por tick durante 3 s; no refresca generando más: renueva duración) y cooldown propio de 3,0 s (ventana de recuperación del catálogo). Es la opción de burst/DoT frente a la velocidad del Arpón.

### 7.3 Conductos de la slice (2, reutilizando el compilador de modificadores)
- **Filo Convertido** (`use:attack`, `damage:physical` en la habilidad): convierte el **40 %** del daño físico a fuego vía `DamageResolver` (porciones), perdiendo el escalado físico de esa porción (sin doble dipping: lo prueba un test). Trade-off declarado en su ficha.
- **Pulso Amplio** (`delivery:cone`/`delivery:area`): Barrido +25 % de radio/alcance y −10 % de daño por objetivo (multiplicador de perfil, no `more`).
Ambos se insertan en el espacio de conducto estilo docs/05 (1 espacio al desbloquear la especialización en slice; el segundo espacio queda para progresión posterior). La UI impide equipar un conducto incompatible y explica la tag que falta.

### 7.4 Extensión de datos necesaria en VS-02
Los nodos de ejemplo actuales solo llevan `id/kind/cost`. Para que los efectos vivan en datos (no en `if` por habilidad), VS-02 amplía el esquema de nodos con `effects[]` (mismo vocabulario `stat/operation/value` de conductos) y `behavior_flags[]` de un registro cerrado: `pierce_extra_target`, `return_projectile`, `apply_status:<id>`, `consume_guardia:<n>`, `frontal_reduction_window`, `conditional_guardia`. El `SkillRuntime` compila flags+effects a su contexto; añadir un árbol nuevo = datos nuevos + handler de flag solo si es un comportamiento nuevo, nunca lógica copiada por habilidad.

## 8. Equipamiento, botín y progresión (VS-03)

### 8.1 Bases y afijos de la slice (datos provisionales de slice, no de lanzamiento)

| Base | Slot | Implícito | ilvl → valor |
|---|---|---|---|
| Mandoble (inicial y drops) | weapon | daño plano de arma | `8 + 2,2 × ilvl` (ilvl 1 ≈ 10, ilvl 8 ≈ 25) |
| Escudo de Sal | offhand | armadura | `4 + 1,5 × ilvl` |
| Pecho de Salitre | chest | armadura | `6 + 2 × ilvl` |
| Amuleto de Marea | amulet | vida máx. | `8 + 3 × ilvl` |
| Anillo de Sal | ring | (vía afijos) | — |

Afijos (grupos con tiers T1–T5 no solapados, valores por tier en los datos de afijo de la slice): `vida_plana` (prefijo, vida), `dano_plano` (prefijo, `flat_damage` solo para habilidades con tags `use:attack|use:spell` según slot), `armadura` (prefijo), `resistencia_fuego` (sufijo), `critico` (sufijo, `crit_chance`), `guardia` (sufijo, `resource_max` capado: la Guardia máxima de slice no sube de 100 por afijos — el afijo da **generación** +1/impacto en su lugar; si el vocabulario de stats no lo cubre, VS-03 lo añade al registro de `roll_stat` con cambio de esquema documentado). Rarezas y conteos según `docs/07`: base 0, templado 1P+1S, raro ≤2P+2S, reliquia fuera de la slice (ninguna reliquia en VS-03: las transformaciones no dependen de objetos).

Generación: tirada de rareza por fuente (normal: 55/30/15/0; élite: 25/45/28/2→sin reliquia se redistribuye a raro; jefe: 10/40/50/0 + garantizado 1 objeto ilvl ≥ 4), afijos por grupos permitidos en la base, tier por ilvl con pesos decrecientes. RNG con semilla persistida en el guardado (semilla de run) para que la secuencia sea reproducible en tests.

### 8.2 Inventario y comparación
Mochila de 24 slots (lista con iconos de color por rareza + siglas de slot; sin grid drag&drop en slice). Recogida al caminar sobre el drop (anuncio en el HUD). Equipar/desequipar con clic; el panel muestra, contra lo equipado: **Δ daño de Estocada estimado** (calculado con el propio `DamageResolver` sobre un objetivo sin defensa y con el arma candidata vs actual), Δ vida, Δ armadura y Δ daño de Barrido por objetivo. Así el equipamiento toca el combate de verdad (el equipar recalcula `CombatStats` y se emite `stats_changed`).

### 8.3 XP y nivel (slice 1–5)
XP por enemigo: tabla de §6 (total del tramo ≈ 619). Umbrales acumulados: nivel 2 a 60, 3 a 160, 4 a 300, 5 a 480. Al subir: +14 vida máx., +1 armadura base, +1 punto de especialización a cada habilidad equipada. Sin árbol pasivo ni maestría en la slice (recorte declarado §16); la curva real 1–70 queda para cuando exista campaña.

## 9. Guardado (VS-04)

`SaveService` (Autoload único nuevo, justificado: persistencia global y versionada). Archivo `user://saves/slot_1.json`, `schema_version: 1`:

```jsonc
{
  "schema_version": 1, "seed": 12345,
  "player": {"level": 3, "xp": 212, "guard": 40},
  "checkpoint_id": "arena_elite",
  "boss_defeated": false, "encounters_cleared": ["tramo_a"],
  "skills": {"estocada_de_ancla": {"points_available": 2, "spent": {"muro_vanguardia": 2}, "transformation_id": null, "conduits": ["filo_convertido"]}},
  "equipped": {"weapon": "item_...", "offhand": null, "chest": null, "amulet": null, "ring_a": null, "ring_b": null},
  "inventory": ["item_..."] // instancias completas en "items" por id
}
```

Escritura atómica (temporal + rename, como la sonda PRE-02) conservando `slot_1.json.bak`; al cargar: si el principal está corrupto se usa la copia y se avisa; `schema_version` mayor que el soportado → error visible sin sobrescribir. Sin referencias a nodos: solo ids y valores serializables (las instancias de objeto se guardan enteras, no por referencia a definición). Guardar en: despejar encuentro, equipar, gastar puntos/conducto, subir nivel, tocar checkpoint, derrotar jefe. Exportar/importar JSON: **diferido** tras VS-04 (decisión registrada; la aceptación de la slice es recargar el navegador y encontrar todo igual).

## 10. Contratos runtime (núcleo reutilizable)

Decisión: **no** crear las 8 clases enumeradas como burocracia; se crean las responsabilidades con el mínimo de tipos que separa de verdad:

| Tipo | Rol | Cuándo |
|---|---|---|
| `HealthComponent` (Node) | Vida actual/máx., `apply_damage(result, context)`, curación, `died`, invulnerabilidad por ventana (esquiva/guardia no-resta: la reducción frontal la pasa el defensor vía contexto de defensa) | VS-01 |
| `CombatStats` (RefCounted) | Snapshot inmutable calculado: vida máx., armadura, resistencias por tipo, daño de arma, plano elegible por tags, crítico, velocidad; se reconstruye al equipar/subir nivel | VS-01 (base) / VS-03 (equipo) |
| `DamageContext` (RefCounted) | Porciones pre-conversión, conversiones, increased/more genéricos y por tipo final, crítico, presupuesto de triggers de este cast; lo construye el compilador (§10.1) | VS-01 |
| `SkillController` (Node en el actor) | Ranuras equipadas, validación (cooldown/coste/estado), consume recursos, crea `SkillRuntime`, orquesta el patrón | VS-01 |
| `SkillRuntime` (RefCounted por cast) | Caster, definición, snapshot, dirección/punto, registro de golpeados, `trigger_budget {max_events}`; se descarta al terminar el cast (sin fugas entre escenas) | VS-01 |
| `CooldownController` (RefCounted) | Tiempo restante por clave (habilidad/enemigo); `tick(dt)` único desde quien lo posee | VS-01 |
| `StatusController` (Node por actor) | Lista de instancias de estado (sangrado, ruptura, reducción frontal) con ticks por física; aplica/borra con reglas de stack de cada estado | VS-01 (ruptura/reducción), VS-02 (sangrado) |
| `Hurtbox` (Area2D marcador) | Registra al actor en el grupo `hurtboxes` con `team`, radio y referencia a su `HealthComponent`; **no** hace física de impacto: las consultas son geométricas puras (ver abajo) | VS-01 |
| `MeleePatternExecutor` / `DashExecutor` / `ProjectilePatternExecutor` (RefCounted por cast) | Ejecutan la entrega: sector instantáneo, desplazamiento con ventana defensiva, y (VS-02, solo Arpón) proyectil devuelto con registro por trayecto. Misma interfaz: `begin(runtime)`, `tick(dt)`, `finished` | VS-01 / VS-02 |

**Hitbox sin nodos:** los impactos melee/área se resuelven consultando las hurtboxes por geometría pura (funciones `sector_contains`, `circle_contains`, `ring_contains` compartidas por el dibujo del telegráfico y por la consulta: imposibles de divergir). Se descarta `Area2D` de hitbox temporal porque duplica el registro de golpeados, es sensible al orden de física y no se puede testear sin escena. Los proyectiles futuros (Arpón y, más adelante, proyectiles de habilidad) avanzan por física con consulta radial por tick contra el registro: mismo patrón, sin cuerpos físicos por proyectil (relevante para el límite web de entidades).

**Contratos futuros (diseñados, no implementados):** trampas = `GroundPatternExecutor` persistente con dueño y presupuesto; tótems/invocaciones = actores con su propio `SkillController` limitado y facción aliada; zonas persistentes = executor con área y duración consultando hurtboxes por tick con ICD por objetivo. Todos consumen `DamageContext`, así que ninguno necesitará tocar el resolver.

### 10.1 Compilador de modificadores (único punto de unión)
`DamageContextFactory.build(caster_stats, ability_def, loadout_spec, conduits, target_defense_hint)` produce el contexto: porciones desde `damage_types[]` × (base+arma×coef+plano elegible filtrado por tags de la habilidad), conversiones de la habilidad + conductos compatibles, increased/more de nodos/equipo filtrados por tags, crítico desde stats. Ninguna habilidad calcula daño por su cuenta: si no está en el contexto, no escala.

### 10.2 Flujo de un impacto (jugador o enemigo)
1. Input → `SkillController` valida (cooldown, coste de Guardia, estado no bloqueante, no pausado).
2. Crea `SkillRuntime` con snapshot y presupuesto; el executor consulta hurtboxes enemigas en el área.
3. Por cada objetivo nuevo del cast: roll de crítico → `DamageResolver.resolve_hit(context)` → `HealthComponent.apply_damage` → `StatusController` (sangrado/ruptura/stagger) → eventos (feedback, números, Guardia).
4. Muerte del objetivo a mitad de cast: se limpia su registro del cast, no genera más efectos y el resto de objetivos resuelve normal.

### 10.3 Máquina de estados enemiga
La de §6.1, implementada como `EnemyController` con estados como funciones tipadas y temporizadores explícitos (sin framework genérico de FSM: 7 estados no justifican una librería interna nueva).

## 11. Interfaz mínima y presentación provisional

- **HUD:** barra de vida, barra de Guardia (con marca del coste potenciado), 3 ranuras de habilidad + básico/esquiva con tecla y enfriamiento visible (número + atenuación), barra de XP y nivel, objetivo actual («Despeja el tramo B»), indicadores de inventario/especialización.
- **Enemigos:** barra de vida sobre la cabeza al estar dañado/iniciado el combate; barra de stagger (solo élite/jefe y cuando se llena > 0); nombre del jefe + barra superior en su arena.
- **Feedback provisional:** destello del objetivo golpeado, números de daño flotantes agrupados por pools (físico blanco, fuego naranja si Filo), shake mínimo al recibir daño, flash de Guardia al generarla, sonido si existe asset libre provisional (no bloqueante).
- **Telegráficos:** forma dibujada con patrón (borde + relleno tramado) en color distinto del suelo; nunca solo color: sector = cuña con líneas radiales, círculo = anillo + retícula, anillo = doble borde. El área pintada es la consultada (§10).
- **Paneles:** Inventario (I) con comparación (§8.2); Habilidades (K): barra de Estocada/Barrido/Muro, árbol de la seleccionada (3 rutas, transformaciones con candado y requisito visible), ranura de conducto con lista de compatibles/incompatibles y motivo; Pausa (Esc) con reasignación de teclas de las acciones de la slice y botón «Volver al refugio».
- **Muerte:** pantalla con la causa (fuente y tipo del golpe letal, vía `DamageContext` del último daño) y botón de reaparición.
- **Arte:** polígonos con la paleta de la arena PRE-03 (sal/bronce), cámara cenital oblicua con seguimiento suavizado y **anticipación al cursor acotada a 60 px** (apuntar nunca arrastra la cámara a marear); el personaje rota hacia el cursor de forma continua (sin snap de 8 direcciones: el apuntado cómodo es requisito de diseño).

**Controles por defecto** (acciones del InputMap, remapeables, D-08): WASD/flechas mover · LMB ataque básico · Q Estocada · E Barrido · R Muro · Shift/Space esquiva · I inventario · K habilidades · Esc pausa. El menú de pausa muestra conflictos al remapear (docs/02).

## 12. Plan de entrega por fases (dependencias y archivos)

```text
VS-01 combate ──> VS-02 especialización/conductos ──> VS-03 botín/progresión ──> VS-04 zona/jefe/guardado
   (VS-03 usa el daño de VS-01; VS-04 compone todo VS-01..03 — ningún sistema se reescribe por fase)
```

### VS-01 — Primer combate funcional (implementado)

**Aclaración de alcance (decisión de implementación VS-01, 2027-01-01):** la secuencia original mezclaba las tres habilidades entre VS-01 y VS-02. Se adopta esta separación: **VS-01** = ataque básico + Estocada de Ancla + núcleo de ejecución reutilizable (geometría, FSM, Guardia con ICD, esquiva); **VS-02** = Barrido de Marea, Muro Andante completo, especialización de Estocada (Arpón/Ancla), conductos. Las interfaces del cono y del dash ya existen en VS-01 (`MeleePatternExecutor` con arco configurable y `DashPatternExecutor` usado por la esquiva); ningún sistema se reescribe en VS-02.

Implementado (PR de VS-01): `scripts/gameplay/combat/{health_component,combat_stats,damage_context,cooldown_controller,guard_resource,status_controller,hurtbox,skill_runtime,skill_controller,melee_pattern_executor,dash_pattern_executor,combat_geometry}.gd`, `scripts/gameplay/enemies/enemy_controller.gd`, `scripts/autoload/content_registry.gd` (único autoload), datos `data/enemies/{hostigador_sal,bruto_salitre}.json` y `data/skills/{ataque_basico,estocada_de_ancla}.json`, escenas `scenes/actors/enemies/*.tscn` y `scenes/zones/combat_test.tscn` (zona de pruebas con refugio; el bootstrap PRE pasa a ser clase base de la zona conservando intacta la sonda PRE-02). El esquema `ability` ganó dos campos opcionales aditivos: `arc_degrees` y `stagger_amount` (la geometría/stagger viven en datos, no en código por habilidad).

Tests VS-01: unitarios de salud/cooldowns/geometría/contexto/Guardia, integración del controlador contra objetivos falsos (básico mata al Hostigador en 6 golpes, multi-objetivo, ICD sin duplicar, defensa y crítico individuales, muerte a mitad de cast) y escena FSM con la zona real (telegráfico→daño, i-frames, stagger, bloqueo de orientación del Bruto, muerte y reaparición). **Puerta:** cumplida en CI (ver el PR de VS-01).

### VS-02 — Habilidades restantes, especialización y conductos
Crear/modificar: datos de Barrido y Muro (patrones existentes), árbol de Estocada (§7.2) en `data/skills/estocada_de_ancla.json` sustituyendo el ejemplo placeholder, `ProjectilePatternExecutor` mínimo para Arpón, `data/conduits/{filo_convertido,pulso_amplio}.json`, panel de especialización, extensión del esquema de nodos (`effects[]`/`behavior_flags[]`, §7.4) con casos negativos en el validador. **Puerta:** cambiar de transformación cambia el patrón de uso (test de comportamiento: Arpón golpea a la vuelta; Ancla exige Guardia y aplica sangrado; Filo convierte sin doble escalado), respec gratuito restaura, conducto incompatible rechazado con motivo.

### VS-03 — Botín, equipo y progresión
Crear: `scripts/gameplay/items/{item_generator,inventory}.gd`, datos `data/items/{bases,affixes}/*.json` de §8.1, drops en el mundo (`LootPickup` visual provisional), panel de inventario con comparación, XP/nivel. **Puerta:** matar al Bruto 20 veces en test genera solo bases/afijos válidos por esquema; equipar un mandoble mayor sube el daño real de Estocada en el dummy de pruebas; nivel 2..5 con sus bonuses; CI verde.

### VS-04 — Zona completa, jefe y persistencia
Crear: composición de la zona (§3) con barreras/checkpoints, élite y jefe (§6.2), `SaveService` completo (§9) + Autoload registrado, extensión del probe de navegador (`tools/browser_probe.py`: además de movimiento/persistencia PRE-02, equipar vía teclado desde el panel si es viable o validar la persistencia de guardado recargando y leyendo `__nacarSaveCount`, y derrotar… no: matar al Hostigador con `Q` verificando `__nacarEnemyHp` publicado por la sonda de la slice). **Puerta:** bucle de §1 completo en Chromium y Firefox; recargar el navegador conserva nivel, equipo, especialización, checkpoint y jefe derrotado; guardado corrupto simulado no destruye la partida (cae a `.bak`).

## 13. Criterios de aceptación globales

1. Sesión completa de §1 jugable de principio a fin sin contenido de otras clases y sin depender de una reliquia ni de una sola habilidad (el básico mata a un Hostigador en ≤ 6 golpes con equipo inicial).
2. Ningún multiplicador duplicado: con Filo Convertido, la porción de fuego no recibe `increased` físico (test) y la conversión no se repite.
3. Telegráfico = área real: tests de geometría en los bordes (justo dentro/fuera de sector y anillo) verdes, y mismos dibujos en jefe y enemigos.
4. Muerte del jugador en cada arena reaparece en el checkpoint correcto sin perder XP/equipo (test de flujo) y el jefe se reinicia entero.
5. Guardado: tras matar al élite, equipar un objeto y gastar 3 puntos, recargar el navegador (mismo perfil) conserva los tres; corrupción simulada recupera `.bak`.
6. CI verde en cada fase: `validate_data.py`, tests GDScript (resolver, stats, patrones, FSM, loot, guardado), export web y probe de navegador. Nada marcado PASÓ sin corrida.
7. Rendimiento web objetivo de la slice: 60 FPS en el equipo de referencia con la zona completa y ≤ 40 enemigos (`docs/10`); se mide en el probe (`Performance` del motor publicado por la sonda) y se anota, no se presupone.

## 14. Riesgos principales

| Riesgo | Impacto | Mitigación en el plan |
|---|---|---|
| Alcance: 4 fases × sistemas = proyecto dentro del proyecto | Retrasos, PRs gigantes | Esta especificación + puertas por fase; cada fase es un PR revisable |
| Geometría manual de impactos diverge del dibujo | Telegráficos mentirosos (rompe el pilar 1) | Una sola función pura por forma, usada por dibujo y consulta; tests de borde |
| El árbol de Estocada se hardcodea en vez de datos | VS-02 inutilizable para las otras 21 | §7.4: efectos/flags en datos desde el primer nodo |
| Guardia se genera en bucle (impactos múltiples) | Muro/Ancla permanentes | ICD por objetivo y por fuente ya en §4; test de cadena |
| SaveService corrompe partida en web | Pérdida de progreso (peor bug posible en slice) | Atómico + `.bak` + nunca sobrescribir ante error de versión; test de corrupción |
| Navegador headless oculta fallos de input/foco | «Funciona en editor» | El probe de navegador existente se extiende en VS-04 (teclado real, foco de canvas) |
| Números de slice mal calibrados (TTK) | Combate soso o imposible | Objetivos TTK de `docs/08` como referencia medida en playtest de VS-01, ajustes solo de datos |

## 15. Dependencias con documentos existentes

`04` (Custodio y Guardia) · `05` (especialización/conductos/triggers) · `06` (las 3 fichas y rangos) · `07` (slots/afijos/crafting mínimo) · `08` (fórmula, defensas, TTK) · `02` (controles/cámara) · `10` (arquitectura web) · `12` (matriz QA) · `14` D-01…D-11 · `15` (muerte) · esquemas v2 + `schemas/enemy.schema.json` (VS-00).

## 16. Contradicciones y huecos detectados (resolución en esta spec)

| # | Hallazgo | Resolución adoptada aquí |
|---|---|---|
| VS-C01 | `docs/08`: el factor K de armadura queda «dependiente del nivel» sin fórmula | Fórmula provisional de slice en §4; recalibrar con playtests |
| VS-C02 | El ejemplo JSON de Estocada trae nodos placeholder genéricos, no los de diseño | §7.2 define los nodos reales; VS-02 sustituye el ejemplo por el dato de contenido |
| VS-C03 | Sin esquema de enemigo ni de guardado en `schemas/` | Enemigo: esquema nuevo en este PR (VS-00). Guardado: formato v1 especificado en §9, esquema JSON en VS-04 si aparece un segundo consumidor |
| VS-C04 | `docs/05` habla de «transformación final» por ruta y de transformaciones como concepto aparte | Determinado en PRE-05: transformación mayor independiente del nodo; la ruta solo impone el requisito de puntos (§7.1) |
| VS-C05 | Barrido/Muro del catálogo con costes «para ampliar» ambiguos frente al coste base | Semántica *empowered* del esquema v2: la habilidad base nunca se bloquea por falta de Guardia (§5.2/5.3) |
| VS-C06 | Muro Andante «interrumpe proyectiles menores» sin proyectiles enemigos en la slice | Se implementa la guardia frontal ya (§5.3); el contrato de destrucción de proyectil queda en el executor para cuando existan |
| VS-C07 | El bootstrap actual mezcla sonda PRE-02 con la escena principal | VS-01 lo sustituye por la zona de la slice conservando la instrumentación JS que usa el probe de CI |
| VS-C09 | Con arma base 6, el básico (coef. 1,0) tardaba 7 golpes en matar al Hostigador (42 PV), contra el criterio §13.1 (≤ 6) | Resuelto en VS-01: daño de arma base del Custodio = 7 (valor provisional de slice en §4); el básico mata en exactamente 6. Verificado por test. |
| VS-C08 | Sin maestría, pasivos ni reliquias en la slice pese a ser capas de build en `docs/04` | Recorte de alcance declarado (§2), no cambio de diseño; el `SkillController` ya admite fuentes de modificadores futuras |

## 17. Fuera de esta especificación (siguiente paso tras VS-00)

Implementar VS-01 tal cual: esta especificación debe bastar sin reinventar contratos. Cualquier desviación durante VS-01…VS-04 se anota en el PR de su fase con `templates/CHANGE_PROPOSAL.md` y se refleja aquí.
