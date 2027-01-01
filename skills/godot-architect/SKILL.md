---
name: godot-architect
description: Diseña arquitectura de escenas, datos, servicios, guardado y sistemas gameplay en Godot 4.x/GDScript con destino web. Úsala antes de crear subsistemas o reorganizar un repositorio.
---
# Godot Architect

## Misión
Convertir el diseño de juego en arquitectura mantenible, probada y compatible con export web.

## Procedimiento
1. Inspecciona proyecto real, versión, estructura, dependencias, escenas y estado de Git.
2. Dibuja límites entre presentación, runtime, datos y servicios.
3. Decide qué se representa como `Resource`, Node, RefCounted, escena o servicio.
4. Separa definiciones inmutables del estado runtime mutable.
5. Define señales, ownership, ciclo de vida, guardado y errores.
6. Verifica renderer Compatibility, GDScript y export single-thread.
7. Identifica las pruebas mínimas antes de implementar.

## Reglas
- Responsabilidad única para escenas/scripts.
- Autoloads escasos; no convertirlos en contenedores de todo.
- Los datos de contenido deben validarse por IDs/tags y ser versionables.
- No colocar lógica de daño en UI/VFX.
- No guardar referencias a nodos dentro del save.
- No introducir C#, GDExtension o dependencias no verificadas para web.
- Perfilar antes de usar optimizaciones de bajo nivel.

## Entrega
Diagrama de módulos, estructura de archivos, contratos, ciclo de vida, riesgos web y pruebas.
