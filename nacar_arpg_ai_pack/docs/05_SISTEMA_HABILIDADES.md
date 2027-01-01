# 05 — Sistema de habilidades

## 1. Modelo

Cada personaje dispone de ataque básico, esquiva y cinco ranuras de habilidades activas. Las habilidades se desbloquean por clase y progresión; no son objetos de botín obligatorios. La personalización está en su especialización, conductos compatibles y sinergia con pasivos/equipo.

## 2. Progresión de habilidad

- Cada habilidad tiene rango de nivel 1–20.
- Mientras está equipada en una ranura de especialización, gana experiencia al combatir.
- Una habilidad especializada puede invertir hasta 15 puntos en su árbol.
- Las ranuras de especialización se desbloquean progresivamente en niveles objetivo 5, 10, 20, 30 y 40.
- Una habilidad no especializada puede usarse en barra, pero sin su árbol avanzado.
- Al cambiar una especialización, conserva el nivel de habilidad, pero los puntos se reinvierten después de confirmar. El jugador recibe una vista previa antes de confirmar.

Los umbrales son objetivos iniciales de diseño y pueden ajustarse mediante playtests.

## 3. Árbol de especialización

Cada habilidad presenta tres rutas de identidad. Cada ruta contiene nodos pequeños, nodos de interacción y una transformación final. Un jugador puede invertir puntos entre rutas, pero solo puede activar **una transformación mayor** por habilidad al mismo tiempo.

Tipos de nodo:

- **Potencia:** daño/curación/base de efecto; no más del necesario.
- **Comportamiento:** añade rebote, perforación, retorno, zona, carga, repetición, persistencia o nueva condición.
- **Economía:** modifica coste, cooldown, recurso o generación.
- **Defensa/utilidad:** movilidad, interrupción, escudo, marca o control.
- **Transformación:** altera el patrón o la función principal de la habilidad; incluye trade-off explícito.

Regla de calidad: al menos dos rutas de cada habilidad deben cambiar el modo de usarla; no todas pueden ser «más daño».

## 4. Conductos de Eco (soportes)

Los conductos se insertan en espacios de soporte asociados a cada habilidad. Una habilidad especializada comienza con un espacio y desbloquea un segundo espacio durante la progresión. Un conducto puede modificar solo habilidades cuyas tags sean compatibles.

Familias:

- **Proyección:** proyectiles, perforación, rebote, abanico o retorno.
- **Ritmo:** velocidad, repetición, canalización, cooldown y coste.
- **Forma:** área, cono, línea, duración o persistencia.
- **Estado:** probabilidad, duración, aplicación o propagación de estados.
- **Vínculo:** invocaciones, órdenes, tótems y auras.
- **Conversión:** transforma una parte o todo el tipo de daño.
- **Riesgo:** potencia alta con coste, autodaño limitado, defensa reducida o condición exigente.

Los conductos deben tener tags de compatibilidad y una lista de incompatibilidades explícita. No deben aplicarse a habilidades por simple coincidencia de nombre.

## 5. Restricciones anti-combo infinito

- Un efecto no puede dispararse a sí mismo.
- Los triggers se ejecutan como máximo una vez por fuente, objetivo y ventana definida.
- Los impactos secundarios no generan recursos o triggers en la misma escala que el impacto primario, salvo que se autorice por diseño.
- Repeticiones tienen `max_repeats` finito.
- Los efectos de daño en el tiempo no vuelven a aplicar el estado que los generó.
- Un trigger no puede crear otro trigger sin un presupuesto explícito de profundidad/eventos.
- El sistema registra la cadena de efectos para depuración y el tooltip expone las restricciones relevantes.

## 6. Tags obligatorias

**Tipo de uso:** `attack`, `spell`, `minion`, `trap`, `totem`, `mobility`, `guard`, `curse`, `channel`, `ultimate`.

**Entrega:** `melee`, `projectile`, `area`, `cone`, `line`, `chain`, `ground`, `self`, `targeted`.

**Daño:** `physical`, `fire`, `frost`, `storm`, `decay`, `dot`, `ailment`.

**Función:** `single_target`, `clear`, `control`, `defense`, `resource`, `mark`, `summon`, `support`.

Una habilidad puede tener varias tags; cada soporte define reglas positivas y negativas. Mantener tags pequeñas, normalizadas y documentadas.

## 7. Reglas de balance de habilidades

- Una habilidad debe declarar su rol principal y su rol secundario.
- Toda habilidad de daño debe compararse por daño efectivo contra un objetivo, daño por segundo y rendimiento de área, no solo por coeficiente.
- Las habilidades de movilidad se balancean por distancia, invulnerabilidad, frecuencia y daño incidental.
- Las habilidades defensivas se balancean por daño prevenido, uptime y coste de oportunidad.
- Las invocaciones se miden por DPS efectivo, control, vida, supervivencia y coste de atención; el daño de todas las mascotas no se suma como si el jugador no tuviera que gestionarlas.
- Una habilidad definitiva debe tener un momento claro de uso y no sustituir la rotación base.

## 8. UX de habilidades

Cada tooltip muestra: nombre, tags, función, alcance, coste, cooldown, daño base/coeficiente, estado aplicado, escalados válidos, soporte equipado, transformación y cualquier límite interno importante.

La pantalla de especialización incluye resumen de daño, gasto de recurso, cambios de patrón y efectos perdidos al reasignar.

## 9. Criterios de aceptación

- Un soporte incompatible no se puede equipar y explica por qué.
- La vista previa muestra el cambio completo antes de confirmar.
- Reiniciar escena no duplica estados ni conexiones.
- Una habilidad respecializada no pierde nivel ni referencias de itemización.
- Ningún trigger crea un bucle infinito; se prueban ciclos de dos y tres habilidades.
- El tooltip y el comportamiento real coinciden.
