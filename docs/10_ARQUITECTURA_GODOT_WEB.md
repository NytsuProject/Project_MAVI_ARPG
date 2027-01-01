# 10 — Arquitectura Godot 4.x y navegador

## 1. Recomendación de plataforma

Usar **Godot 4.8 Stable (estándar)** —versión fijada en D-01 (`14_DECISIONES.md`)—, GDScript tipado, renderer **Compatibility** y exportación web de un solo hilo. Probar WebGL 2.0 y los navegadores objetivo desde el primer prototipo.

La documentación oficial indica que Godot 4 usa Compatibility para WebGL 2.0 y que el export web de un solo hilo evita la complejidad de `SharedArrayBuffer`/aislamiento de origen cruzado del multihilo. El modo de un solo hilo es el predeterminado recomendado para publicación web amplia; debe aceptarse su límite de no usar hilos nativos en ese export.

**No basar el juego web en C# ni GDExtension.** GDScript es la opción de menor riesgo para este objetivo. Si el equipo cambia de motor/objetivo, volver a validar.

## 2. Capas lógicas

### Presentación

HUD, menús, tooltips, inventario, árbol pasivo, pantallas de crafting, cámara y feedback.

### Gameplay runtime

Player controller, combate, habilidades ejecutadas, proyectiles, hitboxes, estados, enemigos, IA, loot, zonas y jefes.

### Dominio/datos

Definiciones de habilidad, objeto, afijo, estado, enemigo, clase, maestría, modificador de expedición y misión.

### Servicios

Guardado, configuración, catálogo de contenido, audio, transición entre escenas y telemetría local de depuración.

Separar las definiciones de contenido (`Resource`) del estado runtime mutable. No guardar HP actual, cooldown o acumulaciones en un `Resource` compartido entre instancias.

## 3. Estructura de carpetas propuesta

```text
res://
  project.godot
  scenes/
    bootstrap/
    hubs/
    zones/
    actors/player/
    actors/enemies/
    combat/projectiles/
    combat/effects/
    ui/hud/
    ui/menus/
  scripts/
    core/
    gameplay/combat/
    gameplay/skills/
    gameplay/items/
    gameplay/ai/
    services/
  data/
    classes/
    masteries/
    skills/
    conduits/
    items/bases/
    items/affixes/
    items/relics/
    enemies/
    statuses/
    encounters/
  art/
    characters/
    environments/
    vfx/
    ui/
  audio/
  localization/
  tests/
  docs/
```

Ajustar la estructura al proyecto real; no mover archivos existentes solo por cumplir el ejemplo.

## 4. Recursos de datos sugeridos

- `AbilityDefinition`: id, nombre, clase, tags, patrón de ejecución, coste, cooldown, perfil de daño, especialización y rutas.
- `ConduitDefinition`: id, tags requeridas/prohibidas, modificadores, trade-off y reglas de trigger.
- `ItemBaseDefinition`: slot, familia, implícito, armas compatibles, nivel y lista de grupos de afijos.
- `AffixDefinition`: familia, prefijo/sufijo, tags, tiers y peso.
- `RelicDefinition`: efecto único, condición, limitación y stats variables.
- `StatusDefinition`: duración, acumulación, fórmula de daño/mitigación, inmunidad y feedback.
- `EnemyDefinition`: stats, rol, ataques, telegráficos, resistencias, drops y comportamiento.
- `EncounterDefinition`: composición, oleadas, límites, recompensas y condición de fin.

Las definiciones se validan al cargar el juego y en editor/tests. Un id duplicado o tag inexistente debe producir un error comprensible.

## 5. Servicios globales (Autoload) sugeridos

Mantener el número bajo:

- `AppState`: estado de sesión y transición de pantallas, no gameplay detallado.
- `ContentRegistry`: referencias a definiciones y validación de IDs; cachea los datos.
- `SaveService`: carga, guardado, migraciones y exportación/importación.
- `AudioService`: mezcla y reproducción compartida.

No crear autoload para cada subsistema. Player, zona, inventario temporal, IA y combate tienen dueño local.

## 6. Flujo de ejecución de habilidad

1. Input entrega intención (`skill_slot_pressed`).
2. `SkillController` valida cooldown, coste, estado del jugador y objetivo.
3. Instancia un `SkillRuntime`/contexto con fuente, target, tags, snapshots y presupuesto de triggers.
4. Ejecuta patrón (melee, projectile, area, summon, dash, etc.).
5. `DamageResolver` resuelve conversiones, escalados, crítico y defensa.
6. `StatusController` aplica estados dentro de reglas de acumulación/inmunidad.
7. Emite eventos (`damage_dealt`, `status_applied`, `enemy_killed`, `skill_finished`).
8. HUD, audio, VFX, loot y progreso escuchan los eventos que les competen.

Evitar que UI, VFX o lógica de enemigo calculen daño por su cuenta.

## 7. IA de enemigos

- Máquina de estados o comportamiento por componentes pequeños.
- Roles con sensores/rangos, tiempo de decisión y telegráficos.
- No recalcular navegación completa para todos los enemigos cada frame.
- Escalonar decisiones de IA y reutilizar consultas donde la medición lo justifique.
- Jefes usan fases explícitas y ataques definidos por datos cuando sea posible.

## 8. Rendimiento y límites web

Objetivos iniciales a validar, no garantías:

- 60 FPS en escritorio de referencia; 30 FPS estables como mínimo en hardware de entrada seleccionado.
- 40–60 enemigos visibles durante encuentros densos sin degradación crítica.
- 100–150 proyectiles/efectos simples en pantalla con pooling y culling.
- Primer paquete descargado idealmente por debajo de 20 MB comprimidos, sujeto a arte/audio.
- Evitar texturas gigantes y audio sin compresión adecuada.
- Cargar zonas por transición y descargar lo que ya no se usa.
- Reducir partículas, sombras costosas y CanvasItems innecesarios.
- Perfil de CPU, memoria y draw calls en export web, no solo en editor.

## 9. Guardado web

Usar `user://` para archivos de guardado. En HTML5, la documentación de Godot describe `user://` sobre un sistema virtual persistido en IndexedDB. La persistencia puede fallar o no mantenerse en navegación privada, si el usuario bloquea almacenamiento/cookies, o en ciertos escenarios de iframe/terceros.

Diseño requerido:

- Guardado versionado (`schema_version`).
- Escritura segura: archivo temporal, validación y reemplazo; conservar una copia previa.
- Guardar inventario por IDs y valores serializables, no referencias a nodos.
- Migraciones explícitas entre versiones.
- Botón de exportar/importar guardado JSON cuando sea viable.
- Comprobar `OS.is_userfs_persistent()` como señal orientativa, pero no prometer certeza absoluta.
- Probar cerrar/abrir navegador, refrescar, limpiar caché y modo privado.

## 10. Pruebas de exportación

- Exportar con preset Web y el nombre de entrada recomendado `index.html`.
- Probar servidor local HTTP y despliegue HTTPS real.
- Abrir consola del navegador y revisar errores de WebAssembly/WebGL.
- Probar Chrome/Chromium y Firefox; revisar Safari por separado si se promete soporte.
- Verificar input, escalado, foco de teclado, audio, guardado, carga, menú, pausa y recuperación de errores.
- No cambiar nombres de artefactos exportados manualmente sin entender el preset.

## 11. Networking futuro

La primera versión es single-player y no requiere backend. Si luego se desea cuentas/cloud saves, diseñar una API separada con autenticación y validación del lado servidor. No convertir el cliente en autoridad para economía competitiva o PvP. No añadir networking preventivamente.

## 12. Referencias oficiales de implementación

Consultar `docs/13_REFERENCIAS.md` para enlaces a documentación actual de Godot sobre exportación web, Resources, organización de proyecto, escenas, Autoloads y persistencia.
