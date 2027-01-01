# 12 — QA y criterios de aceptación

## 1. Calidad funcional

- El jugador puede moverse en ocho direcciones y no obtiene velocidad diagonal extra.
- El cursor y la selección de objetivo se comportan igual en todas las escenas.
- Una habilidad no se activa si está en cooldown, no tiene recurso o el jugador está en un estado que la bloquea.
- La esquiva respeta cooldown, desplazamiento y ventana de evasión.
- Los telegráficos coinciden con el área real del ataque.
- La muerte de un enemigo limpia sus estados, proyectiles ligados y referencias runtime.

## 2. Pruebas de sistema

### Daño
- Caso base sin modificadores.
- Suma de varios `increased`.
- Multiplicación de dos `more`.
- Crítico y no crítico.
- Conversión parcial y completa.
- Resistencia, penetración, armadura y caps.
- Daño en el tiempo y límites de acumulación.

### Habilidades/conductos
- Compatibilidad válida e inválida.
- Transformación mayor mutuamente excluyente.
- Coste/recurso y cooldown.
- Repetición con límite de triggers.
- Muerte del objetivo durante un proyectil o DoT.
- Cambio de habilidad equipada durante transición de zona.

### Equipo/crafting
- Equipar y desequipar en todos los slots.
- Requisito de nivel/arma.
- Afijo válido para la base.
- No duplicar prefijos/sufijos únicos.
- Crafting con espacio disponible y sin espacio.
- Fallos/errores no destruyen el objeto por corrupción.
- Respec y comparación de stats.

### Guardado
- Guardar partida nueva.
- Cargar.
- Guardar después de equipar/craft/reasignar.
- Migrar desde versión anterior.
- Archivo corrupto: recuperar copia previa o avisar sin borrar silenciosamente.
- Exportar/importar guardado y validar formato.

## 3. Balance

Crear muñecos de entrenamiento y escenarios controlados. Comparar builds de nivel, presupuesto y calidad de equipo equivalentes. Probar campaña y endgame por separado.

Señales de problema:
- Una habilidad supera al resto en despeje y jefe sin coste real.
- Una estadística domina todas las decisiones de equipo.
- Una build no puede completar contenido sin reliquia específica.
- Una estrategia defensiva hace imposible morir pero no sacrifica progresión.
- El daño en el tiempo escala exponencialmente por duplicación de multiplicadores.
- La build de invocación hace todo el contenido sin decisión, posicionamiento ni coste de atención.
- Los jefes castigan una clase por su rango/movilidad sin alternativa de ejecución.

## 4. Matriz de builds mínimas

Probar al menos:
- Custodio bloqueo/contra.
- Custodio mandoble/sangrado.
- Acechador crítico/perforación.
- Acechador trampa/DoT.
- Tejedor fuego mono-elemento.
- Tejedor híbrido frío/tormenta.
- Vinculante invocación principal.
- Vinculante tótems/ruina.

El objetivo no es que todos los DPS sean idénticos. El objetivo es que todas las builds tengan una compensación clara, una curva de progreso y capacidad real de superar los retos definidos.

## 5. Pruebas web

- Export web en servidor local y HTTPS.
- Inicio y refresco sin error.
- Audio, input, foco, pausa, resize y cambio de pestaña.
- Guardado en navegación normal y prueba de limitación de persistencia.
- Chrome/Chromium y Firefox como mínimo.
- Safari se declara compatible solo tras prueba real.
- Consola de navegador limpia de errores críticos.

## 6. Pruebas de rendimiento

Registrar FPS, tiempo de frame, memoria, draw calls aproximadas, número de enemigos, proyectiles, efectos y tamaño de descarga. Probar escena de población máxima objetivo. La optimización no se acepta por sensación subjetiva; debe tener antes/después medido.

## 7. Informe de playtest

Usar `templates/PLAYTEST_REPORT.md`. No resumir solo «se sintió bien». Recoger qué entendió el jugador, cuándo murió, qué habilidad usó, qué mejora eligió y dónde dudó.

## 8. Definition of Done

No cerrar una tarea crítica si hay errores de consola, guardado sin probar, incompatibilidad de build o documentación contradictoria. Si una prueba no se puede ejecutar, etiquetarla como pendiente con el motivo.
