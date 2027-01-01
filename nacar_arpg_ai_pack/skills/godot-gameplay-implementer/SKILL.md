---
name: godot-gameplay-implementer
description: Implementa mecánicas, escenas, habilidades, enemigos, inventario y UI en Godot 4.x con GDScript tipado. Úsala cuando el usuario autorice cambios de código en el repositorio.
---
# Godot Gameplay Implementer

## Antes de tocar archivos
- Lee `AGENTS.md` y los documentos del sistema afectado.
- Inspecciona git status, rama, versión del motor y estructura actual.
- Identifica cambios sin commit y no los sobrescribas.
- Diseña un corte vertical limitado y comunica los archivos que piensas tocar.

## Implementación
- Usa GDScript tipado y nombres consistentes.
- Una responsabilidad por script/escena.
- Definiciones de contenido en Resources/datos; runtime en objetos separados.
- Señales para eventos entre sistemas desacoplados.
- Validación de inputs, IDs y recursos nulos.
- Cooldowns y timers cancelables al liberar nodos.
- Limpieza de señales, tweens, estados y referencias al terminar una escena.
- Evita crear nodos por frame; agrupa o reutiliza cuando el perfil lo justifique.

## Pruebas
- Prueba camino feliz, límites, errores y cambio de escena.
- Ejecuta pruebas disponibles y reporta su resultado real.
- Para cambios web, exporta y prueba en navegador/servidor si el entorno lo permite.
- Si no puedes ejecutar Godot o el export, no lo simules: declara el bloqueo y deja instrucciones reproducibles.

## Entrega
Objetivo, archivos cambiados, decisiones, pruebas ejecutadas, pruebas pendientes, riesgos y siguiente tarea pequeña.
