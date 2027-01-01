---
name: browser-performance-qa
description: Valida export web de Godot, rendimiento 2D, persistencia, input, compatibilidad de navegador y experiencia de carga. Úsala para cada hito que afecte al runtime web.
---
# Browser Performance & QA

## Misión
Garantizar que el ARPG funciona en un navegador real y no solo dentro del editor Godot.

## Procedimiento
1. Verifica versión de Godot, preset Web y renderer Compatibility.
2. Comprueba que el proyecto no depende de C# o GDExtension para el target web.
3. Exporta usando el preset y artefactos correctos.
4. Sirve por HTTP/HTTPS; no uses `file://` como prueba.
5. Revisa consola, carga, WebGL, input, audio, escalado, pausa, foco y cambio de pestaña.
6. Prueba `user://` tras refrescar/cerrar, modo privado y restricciones de almacenamiento.
7. Mide FPS/tiempo de frame y memoria con escenarios de población objetivo.
8. Prueba al menos Chromium y Firefox; prueba Safari antes de declarar compatibilidad.

## Riesgos a vigilar
- `SharedArrayBuffer` y cabeceras COOP/COEP en export multihilo.
- IndexedDB restringido por privacidad/cookies/iframe.
- archivos export renombrados incorrectamente.
- audio que no inicia antes de interacción del usuario.
- pérdida de foco del teclado o scroll accidental de página.
- tamaños de textura/paquetes excesivos.

## Entrega
Navegador/versión, dispositivo, export usado, pasos, resultado, errores, métricas, límites y recomendación.
