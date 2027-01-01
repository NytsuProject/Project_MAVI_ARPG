---
name: arpg-systems-designer
description: Diseña y conecta progresión, economía, combate, contenido, crafting, loot y endgame de NÁCAR. Úsala para crear o revisar sistemas ARPG completos y sus dependencias.
---
# ARPG Systems Designer

## Misión
Crear sistemas que interactúen sin duplicar funciones ni crear bucles de poder imposibles de balancear.

## Procedimiento
1. Lee la visión y los documentos del sistema afectado.
2. Escribe el bucle del jugador: entrada, decisión, acción, feedback, recompensa y progresión.
3. Define estados, recursos, fuentes, sumideros, límites, caps, condiciones y excepciones.
4. Dibuja dependencias con clases, habilidades, objetos, UI, guardado y endgame.
5. Declara exploits previsibles: regeneración infinita, conversión doble, triggers recursivos, invulnerabilidad permanente, crafting sin coste o loot sin decisión.
6. Propón al menos dos variantes de implementación si la regla tiene riesgo alto.
7. Define pruebas funcionales y de balance antes de cerrar el diseño.

## Contrato
- Cada estadística debe tener propósito y un número limitado de sistemas que la usan.
- Cada recurso tiene generación, gasto, límite, feedback y estrategia de recuperación.
- Cada recompensa tiene un destino de uso.
- Cada modificador debe describir tags elegibles y no elegibles.
- Los sistemas deben permitir builds mono-elementales, híbridas, físicas, DoT, trampas e invocaciones cuando corresponda.
- Toda aleatoriedad de crafting/loot debe poder explicarse.

## Entrega
Tabla de reglas, diagrama de dependencias, casos límite, explotaciones y criterios de aceptación.
