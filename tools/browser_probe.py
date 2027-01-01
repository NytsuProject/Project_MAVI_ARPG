#!/usr/bin/env python3
"""Prueba PRE-05 en navegador real (Chromium y Firefox via Playwright).

Sirve el export web ya construido (build/), abre la pagina en un contexto
persistente, espera la sonda PRE-02 (document.title = PRE02_COUNT=n),
verifica con teclado real que el jugador se mueve (window.__nacarPlayerX),
cierra el navegador y lo reabre con el MISMO perfil: el contador solo
puede incrementarse si user:// (IndexedDB) persistio entre sesiones.

Uso: python3 tools/browser_probe.py [base_url] [workdir]
Requiere: pip install playwright && python -m playwright install chromium firefox
Sale 1 si alguna comprobacion falla. Un export que carga NO basta: se
exige sonda, movimiento y persistencia entre reinicios del navegador.
"""
from __future__ import annotations

import re
import sys
import time
from pathlib import Path

BASE_URL = sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8765/"
WORKDIR = Path(sys.argv[2] if len(sys.argv) > 2 else "/tmp/nacar-browser-probe")

TITLE_RE = re.compile(r"PRE02_COUNT=(\d+)")


def wait_count(page, timeout_s: float = 90.0) -> int:
    deadline = time.time() + timeout_s
    last_title = ""
    while time.time() < deadline:
        last_title = page.title()
        m = TITLE_RE.search(last_title)
        if m:
            return int(m.group(1))
        page.wait_for_timeout(500)
    raise AssertionError(f"sonda PRE02 no aparecio; title final: {last_title!r}")


def player_x(page):
    value = page.evaluate("window.__nacarPlayerX")
    if value is None:
        raise AssertionError("__nacarPlayerX no publicado por la sonda")
    return float(value)


def run_browser(pw, kind: str) -> None:
    profile = WORKDIR / f"profile-{kind}"
    profile.mkdir(parents=True, exist_ok=True)
    launcher = pw.chromium if kind == "chromium" else pw.firefox

    counts: list[int] = []
    for attempt in (1, 2):
        context = launcher.launch_persistent_context(
            str(profile), headless=True,
            args=["--enable-unsafe-swiftshader"] if kind == "chromium" else [],
        )
        page = context.pages[0] if context.pages else context.new_page()
        console_errors: list[str] = []
        page.on("console", lambda msg: console_errors.append(msg.text) if msg.type == "error" else None)
        page.on("pageerror", lambda exc: console_errors.append(str(exc)))
        page.goto(BASE_URL, wait_until="load", timeout=60_000)
        count = wait_count(page)
        counts.append(count)
        x0 = player_x(page)
        page.keyboard.down("d")
        page.wait_for_timeout(1500)
        page.keyboard.up("d")
        x1 = player_x(page)
        page.screenshot(path=str(WORKDIR / f"shot-{kind}-{attempt}.png"))
        context.close()
        print(f"[{kind}] sesion {attempt}: PRE02_COUNT={count} jugadorX {x0:.1f} -> {x1:.1f}")
        if x1 - x0 < 40.0:
            raise AssertionError(f"[{kind}] el jugador no se movio con 'd': {x0} -> {x1}")
        real_errors = [e for e in console_errors if "PRE02" not in e]
        if real_errors:
            print(f"[{kind}] errores de consola (informativo): {real_errors[:5]}")

    if counts[1] != counts[0] + 1:
        raise AssertionError(
            f"[{kind}] persistencia user:// NO verificada: conteos {counts} "
            "(se esperaba incremento exacto entre cierres del navegador)"
        )
    print(f"PASO [{kind}] movimiento + persistencia entre sesiones: {counts[0]} -> {counts[1]}")


def main() -> int:
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        print("FALLO: falta playwright. pip install playwright && playwright install chromium firefox")
        return 1
    WORKDIR.mkdir(parents=True, exist_ok=True)
    failures = 0
    with sync_playwright() as pw:
        for kind in ("chromium", "firefox"):
            try:
                run_browser(pw, kind)
            except Exception as exc:  # noqa: BLE001 - reportar y seguir con el otro navegador
                failures += 1
                print(f"FALLO [{kind}]: {exc}")
    if failures:
        print(f"BROWSER_PROBE failures={failures}")
        return 1
    print("BROWSER_PROBE PASO (chromium + firefox)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
