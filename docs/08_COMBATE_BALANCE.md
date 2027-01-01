# 08 — Modelo de combate y balance

## 1. Objetivos iniciales

- Combate activo, comprensible y con desplazamiento frecuente.
- Enemigos comunes: se eliminan en 1–3 s por objetivo cuando el personaje está al nivel y la build funciona.
- Grupo pequeño: 3–6 s de combate típico, con variación por composición.
- Élite: 8–15 s; debe exigir lectura de una mecánica.
- Jefe de acto: 45–90 s para una build competente, con 2–4 cambios de patrón.
- El tiempo no es una regla fija: las pruebas deben registrar DPS, supervivencia, daño perdido por movimiento y tiempo efectivo de exposición.

## 2. Fórmula de daño

Modelo inicial por impacto:

`Daño = (Base_habilidad + Daño_arma * Coeficiente + Daño_plano_elegible) × (1 + Σ Increased) × Π(1 + More) × Multiplicador_crítico × Multiplicador_defensa`

- `Base_habilidad`: valor propio de una habilidad o perfil de hechizo.
- `Daño_arma`: daño base efectivo del arma, solo si la habilidad escala con arma.
- `Coeficiente`: factor declarado por habilidad.
- `Daño_plano_elegible`: solo modificadores compatibles por tags.
- `Increased`: bonificaciones aditivas dentro de categorías definidas.
- `More`: multiplicadores independientes; deben ser escasos y controlados.
- `Multiplicador_crítico`: 1 si no hay crítico; si hay crítico, usa multiplicador crítico final.
- `Multiplicador_defensa`: armadura/resistencia/mitigación del objetivo.


**Contrato multitipo (PRE-05, §2.bis de implementación):** una habilidad puede tener varios tipos (`damage_types[]` del esquema v2). El resolver trabaja con **porciones por tipo original**, aplica las conversiones una sola vez desde esas cantidades originales (sin ciclos, pares únicos y suma por origen ≤ 1), y después escala cada pool por su **tipo final** — mods genéricos e `increased`/`more` por tipo final, un crítico por pool y la defensa de ese tipo (armadura si es físico; resistencia/penetración del tipo si es elemental). Así, daño físico+elemental combinado y conversiones parciales son representables sin doble dipping ni llamadas duplicadas. Contrato exacto de entrada/salida: cabecera de `scripts/gameplay/combat/damage_resolver.gd`.

No mezclar «daño aumentado» con «más daño». No permitir que una estadística se aplique dos veces por pertenecer a dos tags sin una regla explícita.

## 3. Conversión de daño

Orden inicial: daño base y plano elegible → conversión declarada → escalados por tipo final y tags. La conversión se resuelve una sola vez. Una porción convertida deja de escalar como el tipo original, salvo que una regla específica indique lo contrario. Prohibido el doble-dipping implícito.

## 4. Defensa

- **Armadura:** mitiga daño físico con fórmula de rendimiento decreciente. Prototipo: `reducción = armadura / (armadura + K)` donde `K` depende del nivel del atacante y del tamaño del impacto; cap inicial 70% para golpes físicos normales.
- **Resistencias:** una por tipo elemental/ruina; cap inicial 75%, suelo de -50%. La penetración reduce resistencia antes de aplicar el multiplicador.
- **Bloqueo:** posibilidad de reducir un golpe; requiere límites de frecuencia y no bloquea todo daño ambiental por defecto.
- **Vida:** margen de error principal.
- **Ward:** *capa diferida* (D-10, `16_ECO_Y_WARD.md` §2). No forma parte del modelo de daño v1 ni del `DamageResolver`; las barreras concretas de habilidades/reliquias se modelan como mitigación propia de cada efecto hasta que un prototipo justifique una capa independiente con reglas de absorción, decaimiento y cap.
- **Recuperación:** vida por golpe, regeneración y curación tienen presupuestos separados para evitar sustain infinito.

Los valores K, caps y coeficientes deben calibrarse con una hoja de simulación o pruebas automáticas.

## 5. Estados alterados

- **Sangrado (físico):** daño en el tiempo; puede acumular hasta 5 cargas. Las cargas nuevas renuevan duración con límite, no multiplican duración infinitamente.
- **Quemadura (fuego):** daño en el tiempo; hasta 5 cargas o una carga de mayor intensidad según build, pero no ambas sin una regla explícita.
- **Escalofrío (frío):** reduce velocidad de movimiento/ataque dentro de un límite; acumulación controlada.
- **Congelación (frío):** control breve condicionado a umbral; jefes reciben barra de stagger en lugar de inmovilización completa.
- **Choque (tormenta):** vulnerabilidad moderada a daño posterior por tiempo breve; no apilar vulnerabilidad sin límite.
- **Ruina (decay):** daño en el tiempo y reducción limitada de recuperación recibida.

Cada estado especifica: fuente, aplicación, duración, acumulación, inmunidades, interacción con jefe, escalado y feedback visual/sonoro.

## 6. Stagger y control de jefes

Los jefes tienen barra de stagger. Interrupciones, impactos pesados y ciertos estados la llenan. Al alcanzar el umbral, el jefe entra en una ventana breve de vulnerabilidad o derribo. Después gana resistencia temporal al stagger. La barra y el tiempo de recuperación deben ser visibles.

## 7. Recursos de clase

- Guardia: se genera con defensa/impacto correcto; gasto en técnicas potenciadas.
- Ímpetu: se genera con precisión/movimiento inteligente; gasto en disparos/trampas/movilidad.
- Flujo: se genera con hechizos e interacciones de estado; gasto en potencias/zonas.
- Vínculo: se genera mediante invocaciones y órdenes; gasto en pactos/órdenes.

Ningún recurso debe ser infinito por una interacción circular. Las ganancias por tick y por enemigo tienen topes e ICD.

## 8. Enemigos

Roles base:

- **Hostigador:** acosa y obliga a moverse.
- **Tirador:** zona de amenaza a distancia con telegráfico.
- **Bruto:** ataque lento de gran impacto, fácil de leer.
- **Disruptor:** niega una zona, invoca o interrumpe habilidades.
- **Vínculo:** apoya a otros enemigos o crea escudos.
- **Acechador:** flanquea o castiga habilidades canalizadas.

Élites usan uno o dos modificadores; no apilar combinaciones incompatibles. Los modificadores deben anunciar su amenaza y tener respuesta.

## 9. Encuentros y patrones

Cada encuentro importante debe tener:

1. Señal previa (animación/sonido/forma).
2. Ventana de respuesta.
3. Ataque o cambio de estado.
4. Recuperación del enemigo.
5. Oportunidad para castigar o reposicionarse.

Evitar daño inevitable fuera de un error acumulado, una mecánica conocida o una decisión de riesgo del jugador.

## 10. Matriz de balance

Probar mínimo ocho builds de referencia descritas en `04_CLASES_BUILDS.md`, incluyendo variantes físicas, elementales mono/híbridas, daño en el tiempo, trampas, invocaciones y defensa reactiva.

Registrar en jefes de entrenamiento:

- daño efectivo por segundo y daño por ventana;
- tiempo para limpiar un pack;
- daño recibido por minuto;
- tiempo sin recurso;
- tiempo en movimiento y tiempo golpeando;
- supervivencia sin curación externa;
- dependencia de una reliquia concreta;
- rendimiento con equipo equivalente de mismo nivel.

## 11. Política de cambios

Un cambio de balance debe explicar el problema, el arquetipo afectado, el dato observado, el cambio mínimo y las posibles regresiones. No subir o bajar un 20% sin aislar primero si el problema está en habilidad, soporte, afijo, defensa, IA enemiga o encuentro.
