# 20 — Publicación web automática (GitHub Pages)

> Sistema de publicación del export web de NÁCAR en GitHub Pages mediante GitHub Actions. La URL pública sirve **siempre la última versión de `main` que superó todas las validaciones** — nunca una rama, nunca una PR, nunca un build sin probar. Decisiones de marco: `14_DECISIONES.md` (D-01…D-04).

## 1. URL del juego

**https://nytsuproject.github.io/Project_MAVI_ARPG/**

Al abrirla carga directamente el juego (la pantalla de carga es la que genera Godot). No hay página informativa, ni Jekyll, ni descarga obligatoria.

## 2. Arquitectura del pipeline

Un único workflow (`.github/workflows/pre05.yml`, nombre visible «PRE-05 validation») con cinco jobs encadenados. Se reutiliza la infraestructura existente; no hay un segundo pipeline.

```text
push a main ──► 1) validate-data ──► 2) godot ──► 3) browser ──► 5) deploy-pages
                  (esquemas v2)      (tests 4.8     (probe          (Pages, SOLO main)
                                      + export web    Chromium/     artifact web-export
                                      + artefacto     Firefox)      → upload → deploy
                                      web-export)
PR a main ──► 1 ──► 2 ──► 3 ──► 5) SKIP (condición if: ref == main)
```

| Job | Qué hace | Falla ⇒ |
|---|---|---|
| `validate-data` | `tools/validate_data.py`: 7 esquemas v2, ejemplos positivos/negativos y reglas cruzadas | No se compila nada |
| `godot` | Configura Python 3.12, prepara los atlas derivados con `tools/iso_kit_prep.py` y `tools/iso_tilesets.py`, descarga **Godot 4.8 Stable**, importa el proyecto, ejecuta tests de VS-01, MAP-01 y MAP-02A, exporta Web single-thread y publica el artefacto `web-export` (14 días) | Sin artefacto, sin navegador, sin despliegue |
| `browser` | Descarga `web-export`, lo sirve por HTTP y ejecuta `tools/browser_probe.py` (Chromium + Firefox): exige la escena MAP-02A (`window.__nacarZoneId`), arranque WebGL2, movimiento, Guardia, esquiva, Estocada, ausencia de errores de runtime/shader y persistencia `user://` entre sesiones; captura 1280×720, 1920×1080 y ultrawide | No se despliega |
| `deploy-pages` | Descarga el **mismo** artefacto `web-export` ya validado, comprueba `index.html/.js/.wasm/.pck` en la raíz del sitio, lo publica con las acciones oficiales (`actions/configure-pages@v5` → `actions/upload-pages-artifact@v4` → `actions/deploy-pages@v4`) | — |

Publicar lo probado es literal: el job de despliegue consume el artefacto `web-export` generado y verificado en la misma corrida, no recompila. Lo que pasó el probe en local es lo que llega a Pages.

### Reglas de publicación (garantizadas en el YAML)

- `needs: [validate-data, godot, browser]`: cualquier fallo previo deja el despliegue en *skipped*; jamás se publica un build rojo.
- `if: github.ref == 'refs/heads/main' && (event == push || workflow_dispatch)`: una PR ejecuta todo el pipeline (validaciones y artefactos incluidos) pero **nunca despliega**; ninguna rama distinta de `main` despliega, ni con dispatch manual.
- Concurrencia: el job usa `group: pages, cancel-in-progress: false` para que dos despliegues no se pisen y el orden publicado sea el de llegada; el workflow además cancela corridas CI obsoletas por rama (`cancel-in-progress: true` a nivel workflow), de modo que lo publicado siempre corresponde a la corrida más reciente de `main`.
- Permisos mínimos por job: el despliegue declara solo `contents: read`, `pages: write`, `id-token: write` (requerido por `deploy-pages` para OIDC) y el entorno `github-pages` con la URL devuelta por el despliegue (`steps.deployment.outputs.page_url`).
- Sin rama `gh-pages` improvisada: se usa el despliegue nativo de Pages desde Actions.

### Configuración de Pages en el repositorio (una sola vez)

El origen de Pages debe ser **GitHub Actions** (no una rama). Verificación por API:

```bash
gh api repos/NytsuProject/Project_MAVI_ARPG/pages
# Esperado: "build_type": "workflow"
```

Si está en `legacy` (rama `main`, Jekyll), se cambia una vez con un token administrador — el `GITHUB_TOKEN` por defecto **no** basta (`actions/configure-pages` declara que `enablement` exige un token distinto)—:

```bash
gh api -X PUT repos/NytsuProject/Project_MAVI_ARPG/pages -f build_type=workflow
```

o manualmente en **Settings → Pages → Build and deployment → Source: GitHub Actions**.

⚠️ Al cambiar el origen desde rama a Actions, la web anterior (README/Jekyll) deja de servirse hasta que el primer despliegue desde `main` termine. **Orden recomendado al integrar este pipeline:** (1) cambiar el origen a *GitHub Actions*, (2) mergear la PR — el push a `main` resultante despliega en verde a la primera. Si se mergea antes de cambiar el origen, el job de despliegue fallará de forma visible sin publicar nada (la web de rama sigue sirviendo el README); basta cambiar el origen y re-ejecutar el workflow (`workflow_dispatch` desde `main` está permitido). El token de integración de esta sesión no tiene permiso de administración sobre Pages (403 verificado), por eso este paso queda como acción manual del administrador.

## 3. Generación del build web

- Motor: **Godot 4.8 Stable** y plantillas `4.8.stable` (las mismas que usa el pipeline desde PRE-05; la versión se aserta con `grep '^4\.8\.stable'` sobre `--version`).
- Preset `Web` de `export_presets.cfg`: renderer **Compatibility** (WebGL2), `variant/thread_support=false` (single-thread). Por eso **no** se necesitan cabeceras COOP/COEP ni `SharedArrayBuffer`, y GitHub Pages (sin cabeceras configurables) sirve el juego tal cual.
- Salida: `build/index.html` + `index.js`, `index.wasm`, `index.pck` y auxiliares intactos (la CI verifica que existen y no están vacíos, y el job de despliegue lo re-verifica sobre el artefacto descargado). El contenido de `build/` se publica tal cual en la raíz de Pages.

## 4. Cómo jugar la versión publicada

1. Abre **https://nytsuproject.github.io/Project_MAVI_ARPG/** en un navegador de escritorio (Chromium/Firefox probados en CI; Safari no declarado compatible hasta probarse, ver `docs/12`).
2. Haz clic en el canvas para dar foco al teclado.
3. Controles: **WASD** mover · **ratón** apuntar · **clic izquierdo** ataque básico · **Q** Estocada de Ancla · **Shift/Espacio** esquiva. La persistencia `user://` (IndexedDB) mantiene la sonda PRE-02 entre visitas en el mismo navegador/origen.

Esa URL es siempre la última `main` verde: al mergear una PR cuyo pipeline pase, la nueva versión se publica sola unos minutos después.

## 5. Descargar el artefacto y jugar en local

Dos vías equivalentes (el artefacto de Actions y el publicado salen del mismo `build/`):

- **Artefacto `web-export`** (14 días de retención): en la pestaña *Actions*, abre la corrida → *Artifacts* → `web-export.zip`.
- **Release de playtest**: cada corrida exitosa publica además un prerelease `vs01-playtest-<run_id>` con `nacar-vs01-playtest.zip`,`permanente` mientras exista el repo.

Para ejecutarlo localmente: descomprime y sirve la carpeta por HTTP — **nunca `file://`** (los módulos WASM/JS no cargan desde disco):

```bash
python3 -m http.server 8000   # dentro de la carpeta descomprimida
# abre http://localhost:8000
```

## 6. Fallos habituales y diagnóstico

| Síntoma | Causa probable | Qué mirar |
|---|---|---|
| La URL de Pages devuelve 404 tras mergear | Origen de Pages aún en rama (`legacy`) o primer despliegue aún en curso | `gh api repos/.../pages` → `build_type` debe ser `workflow`; la corrida de `main` debe mostrar el job 5) en verde |
| El job de despliegue está *skipped* en `main` | La corrida no era `push` a `main` (p. ej. dispatch desde otra rama) o falló un `needs` | Condición `if` del job y resultado de los jobs 1–3 en esa corrida |
| `deploy-pages` falla con error de permisos/OIDC | Falta `id-token: write` o el entorno `github-pages` sin permiso | Bloque `permissions` y `environment` del job en `pre05.yml` |
| `configure-pages` dice que Pages no está habilitado | Pages desactivado en Settings | Habilitar Pages con origen *GitHub Actions* (arriba); el token por defecto no puede habilitarlo |
| Pantalla en blanco al abrir el juego | Sirviéndolo por `file://`, o WebGL2 no disponible en ese navegador | Servir por HTTP; probar Chromium/Firefox recientes; consola del navegador (el probe de CI la registra) |
| El juego no guarda entre visitas | Navegador en modo privado / IndexedDB bloqueado | Mismo navegador y origen, sin incógnito; es la limitación ya documentada en `docs/10`/`docs/18` |
| Dos pushes seguidos a `main`: ¿qué queda publicado? | La corrida vieja se cancela a nivel workflow; el job de despliegue se serializa con `cancel-in-progress: false` | Lo publicado corresponde a la corrida más reciente que llegó a término |

## 7. Mantenimiento

- **No** se añaden jobs de despliegue a ningún otro workflow: esta es la única vía de publicación (grep por `deploy-pages` debe dar un solo sitio).
- Al subir Godot de versión (con evidencia, `docs/14`), hay que actualizar a la vez la descarga del editor, el tag de plantillas y la aserción de versión en el job `godot`.
- Las protecciones de entorno (revisión manual previa en `github-pages`) son opcionales: hoy el despliegue es automático tras las validaciones; si se desea aprobación humana, se configura en *Settings → Environments → github-pages* sin tocar el workflow.
- Este pipeline no toca gameplay: si una corrida de `main` falla, Pages conserva la última versión verde anterior (no se despliega nada nuevo).


## 8. Estado de publicación MAP-02A

La zona Las Salinas de Lumbre se incorpora como escena principal de playtest en project.godot. La arena clásica permanece disponible como escena alternativa.

El workflow genera las hojas procesadas de escaleras y remates antes del import de Godot. La carpeta fuente Recursos Graficos - Assets permanece versionada, pero se excluye del paquete web; el runtime consume los recursos procesados en assets/iso y los sprites artísticos realmente usados.

La nueva sonda exige que la página anuncie window.__nacarZoneId = salinas_lumbre_playtest y trata los errores de shader/runtime como fallos. También toma evidencia en 1280×720, 1920×1080 y 2560×1080. El despliegue sigue restringido a main y a una corrida con validación, Godot y navegador en verde.

La URL de Pages no cambia: https://nytsuproject.github.io/Project_MAVI_ARPG/. Durante una Pull Request, la página sigue mostrando la última versión verde de main; solo cambia después del merge y de un job deploy-pages exitoso.
