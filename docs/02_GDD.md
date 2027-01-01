# 02 — Game Design Document (GDD)

## 1. Resumen de experiencia

NÁCAR es un ARPG 2D de perspectiva cenital oblicua. El jugador controla directamente un personaje, se desplaza por escenarios compactos, elimina grupos de criaturas, derrota élites y jefes, obtiene equipo y modifica la build entre encuentros. La experiencia combina respuesta inmediata del combate con decisiones de largo plazo.

## 2. Cámara, movimiento y controles

**Cámara:** seguimiento suave, ligera anticipación hacia la dirección del cursor y límites por zona. No debe marear ni retrasar la lectura de ataques.

**Movimiento:** WASD, movimiento en 8 direcciones con normalización diagonal. Colisión estable; el personaje no debe atascarse entre enemigos. La velocidad se expresa en unidades de mundo por segundo y se escala con un stat acotado.

**Esquiva:** Shift o Space configurable. Desplazamiento corto con breve ventana de evasión, cooldown base objetivo de 2,5 s. La invulnerabilidad inicial es una hipótesis de 0,12–0,18 s que debe probarse, no una regla definitiva. No debe permitir atravesar cualquier patrón sin coste.

**Ataque básico:** clic izquierdo o tecla configurable. Las habilidades equipadas se asignan a cinco ranuras configurables, con teclas predeterminadas Q, E, R, F y 1. Hay **como máximo** cinco espacios activos y no es obligatorio llenarlos (D-08). La definitiva, si se equipa, ocupa uno de esos cinco espacios; no existe una ranura de definitiva independiente. La interacción contextual usa G por defecto y se puede reasignar; no comparte tecla con una habilidad activa. La UI debe permitir remapear y mostrar el conflicto de teclas.

**Interacción:** clic o tecla contextual sobre NPC, portal, cofre y objeto; no se deben activar diálogos por un clic accidental durante combate.

**Objetivo:** el cursor orienta habilidades dirigidas. Las habilidades cuerpo a cuerpo usan una dirección/sector cercano; las de objetivo pueden seleccionar el enemigo válido más cercano al cursor. La prioridad debe ser consistente y visible.

**Pausa:** el juego de un jugador pausa en menús locales, pero el usuario puede escoger una opción de accesibilidad para no pausar automáticamente en ciertas pantallas.

## 3. Cámara y arte

- Sprites 2D originales con vista 3/4, sombras de contacto y animaciones claras.
- Personajes y criaturas se ordenan por eje Y; los elementos superiores del escenario no deben ocultar información crítica.
- El piso, peligros, hitboxes, proyectiles y zonas de daño deben tener capas visuales distinguibles.
- Efectos de estado identificables por forma, icono y color; no depender solo del color.
- Los telegráficos del enemigo deben contrastar con el suelo y mantenerse visibles bajo partículas.
- Estilo: sal, vidrio, bronce corroído, bioluminiscencia tenue, restos náuticos y arquitectura de campana. Evitar el cliché de copiar la estética concreta de un ARPG existente.

## 4. Bucle principal

1. Prepararse en el refugio de Nácar: revisar equipo, habilidades, pasivos y misiones.
2. Elegir región, ruta o contrato.
3. Explorar, combatir, recoger recursos y resolver encuentros opcionales.
4. Derrotar élite o jefe; obtener recompensa y fragmento de memoria.
5. Volver, comparar objetos, reciclar basura y fabricar o ajustar equipo.
6. Mejorar la build y desbloquear el siguiente reto.

## 5. Estructura de campaña

Cuatro actos con una región visual y mecánica distintiva cada uno. El contenido inicial debe ser compacto y reutilizar conjuntos de enemigos con combinaciones nuevas. Cada acto incluye misiones principales, misiones secundarias cortas, una mazmorra opcional y un jefe de acto.

## 6. Progresión del personaje

- Nivel máximo objetivo inicial: 70.
- Experiencia por enemigos, objetivos y jefes; las misiones principales entregan parte importante de la progresión.
- Cada nivel aumenta estadísticas base y concede puntos pasivos según el esquema definido en `04_CLASES_BUILDS.md`.
- La maestría se elige al desbloquear el nivel requerido; el cambio posterior es posible mediante un coste controlado.
- Las habilidades especializadas progresan por uso/experiencia mientras están en ranura de especialización.
- La campaña debe desbloquear sistemas progresivamente: inventario → habilidades → especialización → soportes → crafting → expediciones.

## 7. Estructura de encuentros

- Grupo normal: 4–10 enemigos con roles complementarios.
- Élite: enemigo base reforzado con 1 modificador principal y, más tarde, un modificador secundario.
- Campeón: combinación de patrón único y soporte de enemigos menores.
- Jefe: arena legible, 2–4 fases o cambios de patrón, telegráficos con tiempo para responder.
- No acumular tantas auras o proyectiles que el jugador no pueda identificar la causa del daño.

## 8. Recompensas

Cada encuentro debe dar progreso incluso cuando no suelta una mejora directa: experiencia, materiales, una oportunidad de crafting, memoria narrativa o avance de ruta. Los cofres no deben ser el único origen de recompensa útil.

## 9. Inventario y comparación

- 10 ranuras de equipo y una mochila por cuadrícula/lista con filtros.
- Comparación directa contra el objeto equipado.
- Mostrar DPS/defensa estimados sin prometer que un solo número define la build.
- Mostrar cambios a recursos, estados, cooldowns y habilidades afectadas.
- Vista previa de cambio de habilidad en los objetos que la transforman.

## 10. Dificultad

La dificultad escala por región y nivel, pero no elimina el significado de la build. En campaña, un jugador que entiende su kit y mantiene equipo razonable debe progresar sin farm obligatorio excesivo. En endgame, los modificadores se combinan con advertencias claras y posibilidad de descartar una ruta.

## 11. Modos y accesibilidad

- Campaña normal y dificultad posterior opcional.
- Ajuste de tamaño de texto, escala de UI y reducción de destellos/cámara.
- Intensidad de vibración solo si hay soporte en el dispositivo.
- Reasignación de teclado y compatibilidad futura con mando.
- Indicadores de daño y estados opcionales, no intrusivos.
- Opción de reducir partículas y números flotantes.

## 12. Qué hace que el jugador vuelva

La razón de volver debe ser probar una interacción nueva, fabricar una pieza, encontrar una reliquia que cambia un patrón, completar una ruta o vencer un jefe con otra build. Evitar recurrir a recompensas diarias artificiales, energía limitada o tareas de mantenimiento.
