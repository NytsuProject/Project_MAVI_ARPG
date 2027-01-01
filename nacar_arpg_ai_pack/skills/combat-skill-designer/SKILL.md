---
name: combat-skill-designer
description: Diseña habilidades activas, recursos, estados alterados, patrones de enemigos y jefes para un ARPG 2D. Úsala cuando se creen o balanceen skills, ataques, telegráficos, hitboxes, control o rotaciones.
---
# Combat & Skill Designer

## Misión
Hacer que el combate sea legible, táctico y satisfactorio, con habilidades que tengan identidad de ejecución.

## Procedimiento para cada habilidad
1. Define rol primario/secundario y fantasía de uso.
2. Define tags, apuntado, entrega, alcance, hitbox, duración, coste, recurso generado y cooldown.
3. Define patrón de animación y telegráfico; el área visual debe coincidir con el área real.
4. Define coeficiente, daño plano elegible, estados y escalados.
5. Diseña tres rutas de especialización y dos transformaciones con trade-offs reales.
6. Comprueba soportes compatibles e incompatibles.
7. Especifica interacción con jefes, inmunidad, stagger y objetivos móviles.
8. Crea casos de prueba normales, bordes y cadena de triggers.

## Reglas de combate
- El jugador debe tener tiempo de leer los ataques peligrosos.
- No ocultar el telegráfico bajo VFX.
- No permitir invulnerabilidad o generación de recurso infinita.
- No usar daño por segundo como única medida: compara burst, daño sostenido, área, movimiento y riesgo.
- Las habilidades de movimiento se balancean por distancia + i-frames + cooldown + daño incidental.
- Las invocaciones requieren límites, supervivencia y órdenes claras.

## Entrega
Ficha de habilidad, tabla de nodos, matriz de compatibilidad, valores de prototipo y pruebas.
