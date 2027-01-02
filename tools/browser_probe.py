#!/usr/bin/env python3
"""Prueba PRE-05 en navegador real (Chromium y Firefox via Playwright).

Sirve el export web ya construido (build/), abre la pagina en un contexto
persistente, espera la sonda PRE-02 (document.title = PRE02_COUNT=n o
window.__nacarProbeCount), verifica con teclado real que el jugador se
mueve (window.__nacarPlayerX), cierra el navegador y lo reabre con el
MISMO perfil: el contador solo puede incrementarse si user:// (IndexedDB)
persistio entre sesiones. Escribe report.txt y capturas en el workdir
(artefacto de CI) para diagnostico aunque falle.

Uso: python3 tools/browser_probe.py [base_url] [workdir]
Requiere: pip install playwright && python -m playwright install chromium firefox
Sale 1 si alguna comprobacion falla.
"""
from __future__ import annotations

import os
import re
import sys
import time
from pathlib import Path

BASE_URL = sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8765/"
WORKDIR = Path(sys.argv[2] if len(sys.argv) > 2 else "/tmp/nacar-browser-probe")
TITLE_RE = re.compile(r"PRE02_COUNT=(\d+)")
REPORT_LINES: list[str] = []


def log(message: str) -> None:
    print(message, flush=True)
    REPORT_LINES.append(message)
    try:
        WORKDIR.mkdir(parents=True, exist_ok=True)
        (WORKDIR / "report.txt").write_text("\n".join(REPORT_LINES) + "\n", encoding="utf-8")
    except OSError:
        pass


def take_shot(page, name: str, kind: str) -> None:
    """Captura de evidencia QA (docs/21 §9): nunca falla la sonda."""
    try:
        WORKDIR.mkdir(parents=True, exist_ok=True)
        page.screenshot(path=str(WORKDIR / f"shot-{kind}-{name}.png"))
        log(f"[{kind}] captura {name} guardada")
    except Exception as exc:  # noqa: BLE001 - evidencia, no asercion
        log(f"[{kind}] captura {name} omitida: {exc}")


def wait_count(page, kind: str, timeout_s: float = 60.0) -> int:
    deadline = time.time() + timeout_s
    last_title = ""
    while time.time() < deadline:
        try:
            last_title = page.title()
        except Exception:  # noqa: BLE001 - la pagina aun bootando
            last_title = ""
        m = TITLE_RE.search(last_title or "")
        if m:
            return int(m.group(1))
        try:
            probe_var = page.evaluate("window.__nacarProbeCount")
            if probe_var is not None:
                return int(probe_var)
        except Exception:  # noqa: BLE001
            pass
        page.wait_for_timeout(500)
    try:
        page.screenshot(path=str(WORKDIR / f"timeout-{kind}.png"), timeout=10_000)
    except Exception:  # noqa: BLE001
        pass
    raise AssertionError(
        f"[{kind}] sonda PRE02 no aparecio en {timeout_s:.0f}s; title={last_title!r}"
    )


def player_x(page, kind: str) -> float:
    page.wait_for_function("window.__nacarPlayerX !== undefined", timeout=30_000)
    return float(page.evaluate("window.__nacarPlayerX"))


def run_browser(pw, kind: str) -> None:
    profile = WORKDIR / f"profile-{kind}"
    profile.mkdir(parents=True, exist_ok=True)
    launcher = pw.chromium if kind == "chromium" else pw.firefox
    counts: list[int] = []
    runtime_errors: list[str] = []

    for attempt in (1, 2):
        extra = {}
        if kind == "chromium":
            extra["args"] = ["--enable-unsafe-swiftshader"]
        else:
            extra["firefox_user_prefs"] = {
                "gfx.webrender.software": True,
                "webgl.force-enabled": True,
                "webgl.disabled": False,
                "gfx.canvas.accelerated": False,
                "layers.acceleration.force-enabled": False,
            }
            # Playwright env= REEMPLAZA el entorno: hay que fusionar con os.environ
            # o el navegador headed pierde DISPLAY (y HOME).
            extra["env"] = {**os.environ, "LIBGL_ALWAYS_SOFTWARE": "1"}
        # Firefox headless (juggler) no crea contexto WebGL2 ("FEATURE_FAILURE_
        # WEBGL_EXHAUSTED_DRIVERS"); bajo Xvfb se lanza headed sobre el display
        # virtual, donde llvmpipe/EGL si crea el contexto. Chromium headless
        # con SwiftShader ya funciona.
        use_headless = not (kind == "firefox" and os.environ.get("DISPLAY"))
        context = launcher.launch_persistent_context(str(profile), headless=use_headless, **extra)
        try:
            page = context.pages[0] if context.pages else context.new_page()

            def on_console(msg, kind=kind):
                log(f"[{kind}] consola {msg.type}: {msg.text[:300]}")
                text = msg.text
                if (msg.type == "error" or "SHADER ERROR" in text
                        or "Shader compilation failed" in text
                        or "SCRIPT ERROR:" in text or "ERROR:" in text):
                    runtime_errors.append(f"console.{msg.type}: {text[:500]}")

            def on_page_error(exc, kind=kind):
                message = str(exc)[:500]
                log(f"[{kind}] pageerror: {message}")
                runtime_errors.append(f"pageerror: {message}")

            page.on("console", on_console)
            page.on("pageerror", on_page_error)
            page.goto(BASE_URL, wait_until="load", timeout=60_000)
            count = wait_count(page, kind)
            expected_zone_id = os.environ.get(
                "NACAR_EXPECTED_ZONE_ID", "salinas_lumbre_playtest"
            ).strip()
            if expected_zone_id:
                page.wait_for_function(
                    "expected => window.__nacarZoneId === expected",
                    arg=expected_zone_id,
                    timeout=30_000
                )
            zone_id = page.evaluate(
                "window.__nacarZoneId || 'unmarked_scene'"
            )
            if expected_zone_id and zone_id != expected_zone_id:
                raise AssertionError(
                    f"[{kind}] escena incorrecta: {zone_id}; "
                    f"se esperaba {expected_zone_id}"
                )
            log(f"[{kind}] zona cargada: {zone_id}")
            counts.append(count)
            x0 = player_x(page, kind)
            page.bring_to_front()
            try:
                box = page.locator("canvas").bounding_box(timeout=5_000)
                if box:
                    page.mouse.click(box["x"] + box["width"] / 2, box["y"] + box["height"] / 2)
            except Exception:  # noqa: BLE001 - el teclado va a la pagina igualmente
                pass
            moved_with = ""
            x1 = x0
            for key in ("d", "ArrowRight"):
                page.keyboard.down(key)
                page.wait_for_timeout(1500)
                page.keyboard.up(key)
                page.wait_for_timeout(300)
                x1 = player_x(page, kind)
                if x1 - x0 >= 40.0:
                    moved_with = key
                    break
            log(f"[{kind}] movimiento con tecla={moved_with or 'NINGUNA'}")
            if attempt == 1:
                # VS-01: combate real en navegador (apuntado + basico +
                # Guardia). Se apunta al lado derecho del canvas (el
                # enemigo se acerca de frente) y se golpea hasta que la
                # zona publique Guardia > 0 en window.__nacarGuard.
                guard_value = 0.0
                try:
                    cbox = page.locator("canvas").bounding_box(timeout=5_000)
                    aim_x = cbox["x"] + cbox["width"] - 60
                    aim_y = cbox["y"] + cbox["height"] / 2
                    page.mouse.move(aim_x, aim_y)
                    for _i in range(12):
                        page.mouse.click(aim_x, aim_y)
                        page.wait_for_timeout(450)
                        gv = page.evaluate("window.__nacarGuard")
                        if isinstance(gv, (int, float)) and gv > 0:
                            guard_value = float(gv)
                            break
                except Exception as exc:  # noqa: BLE001 - se reporta abajo
                    log(f"[{kind}] combate VS-01: error en la sonda: {exc}")
                log(f"[{kind}] combate VS-01: __nacarGuard={guard_value}")
                if guard_value <= 0:
                    raise AssertionError(
                        f"[{kind}] VS-01 sin Guardia en navegador "
                        "(apuntado/basico/datos no verificados)"
                    )
                # Esquiva real en navegador: Shift debe ejecutar el dash
                # (la zona publica window.__nacarDodges por la senal
                # dodge_performed del PlayerController).
                dodges = 0
                try:
                    page.keyboard.press("Shift")
                    for _i in range(5):
                        page.wait_for_timeout(200)
                        dv = page.evaluate("window.__nacarDodges")
                        if isinstance(dv, (int, float)) and dv >= 1:
                            dodges = int(dv)
                            break
                except Exception as exc:  # noqa: BLE001 - se reporta abajo
                    log(f"[{kind}] esquiva VS-01: error en la sonda: {exc}")
                log(f"[{kind}] esquiva VS-01: __nacarDodges={dodges}")
                if dodges < 1:
                    raise AssertionError(
                        f"[{kind}] VS-01 sin esquiva en navegador (Shift)"
                    )
                # Estocada (Q) real en navegador: debe sumar Guardia como
                # fuente distinta del basico (ICD por fuente/objetivo).
                guard_before_estocada = guard_value
                estocada_guard = guard_value
                try:
                    # 6 intentos: la posicion enemiga tras la esquiva
                    # previa varia entre corridas (CI con llvmpipe);
                    # el enemigo aborda al jugador entre intentos.
                    for _i in range(6):
                        page.mouse.move(aim_x, aim_y)
                        page.keyboard.press("q")
                        page.wait_for_timeout(650)
                        gv = page.evaluate("window.__nacarGuard")
                        if isinstance(gv, (int, float)):
                            estocada_guard = float(gv)
                        if estocada_guard > guard_before_estocada:
                            break
                except Exception as exc:  # noqa: BLE001 - se reporta abajo
                    log(f"[{kind}] estocada VS-01: error en la sonda: {exc}")
                log(
                    f"[{kind}] estocada VS-01: Guardia "
                    f"{guard_before_estocada} -> {estocada_guard}"
                )
                if estocada_guard <= guard_before_estocada:
                    raise AssertionError(
                        f"[{kind}] VS-01 Estocada (Q) sin Guardia en navegador"
                    )
                # HP publicado por la zona: si hubo dano, debe ser > 0
                # (undefined = nunca recibio dano = vida llena).
                hp_value = page.evaluate("window.__nacarPlayerHp")
                log(f"[{kind}] VS-01: __nacarPlayerHp={hp_value}")
                if isinstance(hp_value, (int, float)) and hp_value <= 0:
                    raise AssertionError(
                        f"[{kind}] VS-01: HP<=0 publicado sin reaparicion"
                    )
                # Evidencia visual QA (docs/21 §9): cuadrante superior,
                # combate y overlay de diagnostico F3 (debe mostrar los
                # obstaculos; se apaga antes de seguir).
                try:
                    page.keyboard.down("w")
                    page.wait_for_timeout(850)
                    page.keyboard.up("w")
                    page.mouse.move(aim_x, aim_y)
                    page.keyboard.press("Shift")
                    page.wait_for_timeout(120)
                except Exception as exc:  # noqa: BLE001
                    log(f"[{kind}] posicionado para capturas: {exc}")
                take_shot(page, "cuadrante-arriba", kind)
                try:
                    page.keyboard.press("F3")
                    page.wait_for_timeout(350)
                except Exception:  # noqa: BLE001
                    pass
                take_shot(page, "overlay-f3", kind)
                try:
                    page.keyboard.press("F3")
                    page.wait_for_timeout(200)
                except Exception:  # noqa: BLE001
                    pass
            # HUD a otras resoluciones (anclas/contenedores, docs/21 §6):
            # la ventana se redimensiona y el HUD debe reacomodarse solo.
            if attempt == 1:
                for vw, vh, tag in ((1280, 720, "hud-1280x720"),
                                    (1920, 1080, "hud-1920x1080"),
                                    (2560, 1080, "hud-ultrawide")):
                    try:
                        page.set_viewport_size({"width": vw, "height": vh})
                        page.wait_for_timeout(600)
                    except Exception as exc:  # noqa: BLE001
                        log(f"[{kind}] resize {tag}: {exc}")
                    take_shot(page, tag, kind)
            if runtime_errors:
                raise AssertionError(
                    f"[{kind}] errores de runtime/shader detectados: "
                    + " | ".join(runtime_errors[:5])
                )
            page.screenshot(path=str(WORKDIR / f"shot-{kind}-{attempt}.png"))
            log(f"[{kind}] sesion {attempt}: PRE02_COUNT={count} jugadorX {x0:.1f} -> {x1:.1f}")
            if x1 - x0 < 40.0:
                fe = page.evaluate("typeof window.__nacarPlayerX")
                raise AssertionError(f"[{kind}] sin movimiento: {x0} -> {x1} (typeof X={fe})")
        finally:
            context.close()

    if counts[1] != counts[0] + 1:
        raise AssertionError(
            f"[{kind}] persistencia user:// NO verificada: conteos {counts} "
            "(se esperaba incremento exacto entre cierres del navegador)"
        )
    log(f"PASO [{kind}] movimiento + persistencia entre sesiones: {counts[0]} -> {counts[1]}")


def main() -> int:
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        print("FALLO: falta playwright. pip install playwright && playwright install chromium firefox")
        return 1
    WORKDIR.mkdir(parents=True, exist_ok=True)
    log(f"browser_probe base={BASE_URL} workdir={WORKDIR}")
    failures = 0
    with sync_playwright() as pw:
        for kind in ("chromium", "firefox"):
            try:
                run_browser(pw, kind)
            except Exception as exc:  # noqa: BLE001 - reportar y seguir con el otro navegador
                failures += 1
                log(f"FALLO [{kind}]: {exc}")
    if failures:
        log(f"BROWSER_PROBE failures={failures}")
        return 1
    log("BROWSER_PROBE PASO (chromium + firefox)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
