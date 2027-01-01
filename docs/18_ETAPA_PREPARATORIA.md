# 18 — Etapa preparatoria: estado y evidencia

> Etapa PRE-01…PRE-04 sobre `AUDITORIA_FASE_10.md`. Regla de esta etapa: nada se declara terminado sin evidencia ejecutada (`AGENTS.md`). Este documento distingue PASÓ / FALLÓ / NO EJECUTADA / BLOQUEADA.

## Resumen por tarea

| Tarea | Entregado | Estado de la evidencia |
|---|---|---|
| Decisiones de referencia | `docs/14_DECISIONES.md` (D-01…D-11): Godot 4.8, Compatibility, single-thread, equipo en solitario, muerte campaña/expedición, barra ≤5 con definitiva competitiva | Documentado, sin código que lo contradiga |
| CR-01 estructura en raíz | `git mv` del pack a raíz (`AGENTS.md`, `PROMPT_MAESTRO.md`, `docs/`, `schemas/`, `skills/`, `templates/`); skills canónicas en `skills/` y descubribles vía `.agents/skills/` (enlace simbólico a `../skills`) | **PASÓ** (verificable con `ls .agents/skills`) |
| CR-03/04/11 esquemas v2 | 6 contratos (`ability`, `conduit`, `build`, `affix-definition`, `item-definition`, `item` instancia), registro de tags namespaced, ejemplos, `schemas/README.md` con ruptura v1→v2, `tools/validate_data.py` | **PASÓ** (ver §2) |
| CR-12 muerte | `docs/15_MUERTE_REAPARICION.md`: campaña vs expedición, encuentros vs jefes, recogido vs no recogido, estados/transiciones, guardado/checkpoints. Resumen en `02_GDD.md` §6.bis y `09_ENDGAME_UX.md` §2.bis | Documentado; sin implementar (como se pidió) |
| CR-06 Eco / CR-05 Ward | `docs/16_ECO_Y_WARD.md`: 5 opciones de Eco evaluadas, recomendación híbrida «impresiones + fragmentos de ruta» sin medidor; Ward diferido fuera de v1 con justificación | Propuesta formal; sin implementar (como se pidió) |
| PRE-01 proyecto Godot | `project.godot` (4.8, GL Compatibility, acciones move_*), `export_presets.cfg` (Web, `thread_support=false`), `.gitignore`, `icon.svg`, estructura `scenes/ scripts/ tests/`, README con ejecución | Scaffold creado; apertura en editor **NO EJECUTADA** en este entorno (ver §3) |
| PRE-02 export web + persistencia | Preset preparado y sonda `user://` en bootstrap (contador atómico temporal+rename, visible en pantalla y consola) | **BLOQUEADA**: no se ha podido exportar ni abrir en navegador en este sandbox (§3). La persistencia web **no** queda validada por la sonda de escritorio |
| PRE-03 escena gris | `scenes/bootstrap/main.tscn` (arena con límites, obstáculo, jugador, cámara suavizada con límites), `player.tscn` + `player_controller.gd` (WASD normalizado), visual gris sin arte final | Escena creada; movimiento/cámara/colisión **NO EJECUTADOS** en motor aquí (§3); lógica de velocidad y rutas `ext_resource` verificadas fuera del motor |
| PRE-04 DamageResolver | `scripts/gameplay/combat/damage_resolver.gd` (puro, `RefCounted`, sin Ward): base/arma/plano, increased suma, more multiplica, conversión única anti-cadena, armadura con cap, resistencias/penetración con suelo, rechazo NaN/negativos/suma ≤ −100 %. Tests en `tests/test_damage_resolver.gd` | Sintaxis GDScript **PASÓ** (gdparse); aritmética verificada con espejo (§2); ejecución en Godot **NO EJECUTADA** aquí |

## 1. Bloqueo de entorno (PRE-01/02/03 en motor)

Godot **4.8-stable** existe en GitHub (editor Linux x86_64, 63 MB; plantillas de export, 1.288 MB), pero este sandbox solo puede salir a `github.com`/`api.github.com`; la descarga redirige al CDN de assets (`objects.githubusercontent.com` / `release-assets.githubusercontent.com`), que el proxy de salida corta (error SSL/EOF confirmado con `curl` y con `gh release download`). Sin binario ni plantillas no es posible ejecutar el editor, los tests GDScript en motor, el export web ni ningún navegador (tampoco hay Chromium/Firefox instalados). Por tanto:

- Ninguna afirmación de esta etapa sobre FPS, memoria, carga web, input en navegador o persistencia IndexedDB es una medida real.
- El primer paso en un entorno con Godot 4.8 es ejecutar la checklist de §4 y sustituir los estados NO EJECUTADA/BLOQUEADA por resultados.

## 2. Pruebas ejecutadas fuera del motor (reales)

| Prueba | Comando | Resultado |
|---|---|---|
| Esquemas: metamodelo Draft 2020-12 de los 6 contratos v2 | `python3 tools/validate_data.py` | **PASÓ** (6/6) |
| Ejemplos contra su esquema (8 habilidades incl. trampa/tótem/maldición/teletransporte/definitiva, 2 conductos, 2 afijos, 2×definición+instancia, 1 build) | idem | **PASÓ** (17/17) |
| Reglas cruzadas (fracciones ≤1, slots únicos, clase↔build, conducto↔tags, 2P/2S y grupos únicos, tiers T1–T5 y rangos, slot↔definición) | idem | **PASÓ** |
| Casos negativos puntuales: build con 6 habilidades y tag fuera de registro rechazados por esquema; build con 0 habilidades aceptada (D-08) | script Python efímero con jsonschema | **PASÓ** |
| Sintaxis de los 6 scripts GDScript | `gdparse` (gdtoolkit) por archivo | **PASÓ** 6/6 |
| Lint de estilo en `scripts/` y `tests/` | `gdlint scripts/ tests/` | **PASÓ** (0 problemas tras envolver líneas) |
| Aritmética del DamageResolver (casos de `tests/test_damage_resolver.gd`: base 45, increased 150, more 144, crítico 300, conversión 65 con reparto 25/40, caps de armadura/resistencia, suelo de penetración, cadena de conversión inválida, increased ≤ −100 % inválido) | espejo Python independiente de la especificación de `docs/08` | **PASÓ** — verifica los valores esperados; **no** sustituye la ejecución GDScript en motor |
| Rutas `ext_resource` de las escenas y existencia de archivos | script Python | **PASÓ** 5/5 |
| Tests GDScript en motor (`test_damage_resolver.gd`, `test_player_movement.gd`) | `godot --headless …` | **NO EJECUTADA** (sin binario) |
| Export web + navegador + persistencia tras recarga | preset Web + sonda PRE-02 | **BLOQUEADA** (sin binario/plantillas/navegador) |

## 3. Cómo ejecutar en un entorno con Godot 4.8 (checklist de cierre)

```bash
# 0) Datos (sin Godot)
python3 tools/validate_data.py

# 1) Abrir el proyecto y dejar que el editor genere .godot/ y .uid
godot --path . --editor --quit   # o abrir project.godot en el editor

# 2) Tests en motor (headless)
godot --headless --path . -s tests/test_damage_resolver.gd
godot --headless --path . tests/movement_test.tscn

# 3) Export web (preset "Web", single-thread ya configurado)
godot --headless --path . --export-release "Web" build/index.html
python3 -m http.server 8765 --directory build --bind 0.0.0.0   # + abrir en navegador
```

En el navegador: comprobar consola sin errores críticos, movimiento WASD, cámara y límites, y que la sonda PRE-02 muestra «recargas guardadas» incrementándose tras recargar la página y tras cerrar/reabrir el navegador (solo eso valida persistencia IndexedDB; el modo privado y los iframes deben probarse y reportarse aparte). Registrar FPS/memoria de la arena y cualquier error literal en este documento sustituyendo los estados de la tabla resumen.

## 4. Limitaciones y siguiente paso

- Sin ejecución en motor no se puede confirmar que `project.godot`, el InputMap serializado, las escenas `.tscn` ni el preset de export se cargan sin errores en 4.8: es la primera comprobación al abrir el editor (si el preset difiere por versión menor, se regenera desde el editor y se commitea el resultado).
- La sonda PRE-02 es verificación técnica, no el `SaveService` de partida: el guardado real (versionado, migración, export/import) sigue pendiente de diseño de Esquema v1 de guardado.
- Siguiente paso lógico tras cerrar PRE-02 en navegador: vertical slice mínima (un enemigo con telegraph + `DamageResolver` ya cableado + loot equipable + guardado de partida), sin expandir a habilidades/clases completas.

---

## PRE-05 — Validación técnica y hardening (2027-01-01, sobre `main` tras PR #1)

Esta sección **sustituye el estado BLOQUEADA de PRE-01…PRE-04** de la tabla inicial: la evidencia ya no procede del sandbox de IA (sin Godot ni navegador, CDN de GitHub bloqueado), sino de la pipeline de GitHub Actions ejecutando Godot 4.8 real y navegadores reales. Ninguna fila se ha dado por buena sin ejecución.

### Entorno y versiones de la evidencia

| Elemento | Valor |
|---|---|
| Motor | Godot **4.8.stable.official.6b1d9928d** (editor estándar Linux x86_64, plantilla `4.8.stable` coincidente, verificada con `--version` + `grep '^4.8.stable'` en CI o el job falla) |
| Ejecución local de referencia | GitHub Actions `ubuntu-latest`, workflow `.github/workflows/pre05.yml` (push a `main`, PRs a `main`, manual) |
| Corrida final verde | Run **53169388732** (PR #2): los 3 jobs en éxito — `1) JSON Schema v2`, `2-3) Godot 4.8: tests + export web` (1m01s), `4) Navegador real` (1m01s) |
| Artefactos | `web-export` (build completo: `index.html/.js/.wasm/.pck` y auxiliares; ~31 MB descomprimido, 9,8 MB en zip de artefacto) y `browser-screenshots` (capturas + `report.txt` del probe) |

### Resultados por prueba (entorno · comando · resultado · evidencia · limitaciones)

| Prueba | Entorno y comando | Resultado | Evidencia | Limitaciones |
|---|---|---|---|---|
| Esquemas v2 + ejemplos + negativos | `ubuntu-latest` · `python tools/validate_data.py` | **PASÓ** | Salida: 6 metamodelos Draft 2020-12, 17 ejemplos positivos, 15 negativos rechazados por su regla, reglas cruzadas OK | El corpus de ejemplos no es el catálogo completo (24 habilidades); las referencias se verifican dentro del corpus |
| Import headless del proyecto | Godot 4.8 · `--headless --path . --import` | **PASÓ** | CI: `Importacion headless OK`, se genera `.godot/` | Primera importación en máquina local puede generar/actualizar `.godot/` y `.uid`: commitear el resultado del editor si difiere |
| DamageResolver (incl. multitipo PRE-05) | Godot 4.8 headless · `-s tests/test_damage_resolver.gd` | **PASÓ** | CI verde; casos: legacy, increased/more, crítico, conversión y reparto por tipo, multitipo físico+elemental, conversión dividida, escalado por tipo final, sin reconversión, caps, extremos acotados y ~20 inválidos con `valid=false` + errores (NaN, Inf, tipos incorrectos, desbordamiento, ciclos, sumas > 1) | No cubre aún generación de estados/DoT (fuera de alcance PRE-05) |
| Movimiento y colisión | Godot 4.8 headless · `tests/movement_test.tscn` | **PASÓ** | CI verde: diagonal normalizada a velocidad cardinal y muro que detiene al jugador | Cámara no asertada numéricamente en este test (límites configurados en escena) |
| Export web | Godot 4.8 · `--export-release "Web" build/index.html` (single-thread) | **PASÓ** | CI: artefactos `index.html/.js/.wasm/.pck` no vacíos; log `Emscripten 6.0.12, single-threaded, no GDExtension support` | Un export correcto no es validación en navegador (separado abajo) |
| Carga HTTP + arranque en navegador | Chromium y Firefox reales (Playwright) sobre `python3 -m http.server` | **PASO** | Consolas: `Godot Engine v4.8.stable.official…`, `OpenGL ES 3.0 (WebGL 2.0 …) - Compatibility` (Chromium/SwiftShader y Firefox/llvmpipe), sin errores críticos | Serve local HTTP de CI; HTTPS queda para el despliegue real |
| Movimiento con teclado en navegador | Tecla `d` real vía Playwright (Chromium + Firefox) | **PASO** | `jugadorX -350.0 -> -16.3` (Chromium) y `-350.0 -> -16.3` (Firefox) en la sonda; capturas en artefacto `browser-screenshots` | Se verifica desplazamiento; la cámara se observa en capturas, sin aserción numérica de su posición |
| Colisiones en navegador | Muro/obstáculo de la escena + tecla sostenida | **PASO parcial** | El jugador se desplaza y topa con los límites del test headless (misma escena/física); en navegador la sonda confirma posición | No hay aserción específica de «detenido en x≤límite» en el probe de navegador |
| Persistencia `user://` tras cerrar/reabrir | Dos lanzamientos del mismo perfil persistente por navegador; sonda PRE-02 con escritura atómica | **PASO** | Chromium: `PRE02_COUNT=1 -> 2` (sesiones 1 y 2, `PERSISTENT=true`); Firefox: `PRE02_COUNT=1 -> 2`. Entre ambos cierres solo persiste si IndexedDB guardó el archivo | Es la sonda técnica PRE-02, no el guardado de partida; modo privado/iframes de terceros no probados |
| Consola del navegador | Playwright `console`/`pageerror` | **PASO** | Sin errores críticos; solo warnings benignos de SwiftShader (`GPU stall due to ReadPixels`) | Los warnings de driver pueden variar por hardware real |

### Iteraciones de CI que llevaron aquí (problemas encontrados)

1. **Firefox headless sin WebGL2:** el modo headless de Playwright/Firefox no crea contexto (`FEATURE_FAILURE_WEBGL_EXHAUSTED_DRIVERS`). Solución: Firefox *headed* bajo Xvfb (llvmpipe/EGL) solo cuando hay `DISPLAY`; Chromium sigue headless con SwiftShader.
2. **Playwright `env` reemplaza el entorno:** pasar `env={LIBGL_ALWAYS_SOFTWARE=1}` borraba `DISPLAY` y Firefox no arrancaba. Solución: fusionar con `os.environ`.
3. **Sonda JS con `%` tras `+`:** el formato con `%` se aplicaba solo al último literal y el título no se formateaba; corregido formateando la cadena completa.
4. **Logs/artefactos de CI inaccesibles desde el sandbox de IA** (proxy corta los hosts de resultados de Actions): el job de navegador publica el diagnóstico como comentario en el PR (los 4 intentos quedaron en PR #2) y el `report.txt` viaja en el artefacto `browser-screenshots`.

### Decisiones técnicas nuevas de PRE-05

- **Contrato de daño multitipo** (`docs/08` §2.bis y cabecera del resolver): porciones por tipo original, conversión única anti-ciclos desde cantidades originales, escalado/crítico/defensa por tipo final; ruta legacy conservada solo si no hay `portions`.
- **Transformaciones independientes de los nodos** de especialización (determinación de diseño en `tools/validate_data.py` y `schemas/README.md`); sus ids no pueden colisionar con nodos.
- **CI como puerta de calidad:** ningún cambio a `main` sin pasar validación de esquemas, tests de motor, export y navegador; el PR #2 es la materialización de esta regla.

### Estado tras PRE-05

PRE-01 (proyecto 4.8), PRE-02 (export + HTTP + persistencia en Chromium/Firefox), PRE-03 (movimiento/colisión/cámara configurada) y PRE-04 (resolver probado en motor) quedan **cerrados con evidencia ejecutada**. Pendiente deliberado: cámara y colisión con aserciones numéricas en navegador, HTTPS real, modo privado, y todo el contenido de la vertical slice (siguiente etapa, fuera de alcance aquí).
