# 04 — Clases, maestrías y construcción de builds

## 1. Filosofía

La clase aporta una fantasía y un recurso distintivo; la maestría define una especialidad; las habilidades determinan el repertorio; los soportes alteran su comportamiento; los pasivos orientan la inversión; el equipo completa o transforma el plan. Ninguna capa debe resolver por sí sola toda la build.

**Nivel máximo objetivo:** 70. **Clases iniciales:** cuatro. **Maestrías:** dos por clase; se elige una.

## 2. Clases base

### A. Custodio — disciplina y contraataque

**Fantasía:** mantenerse cerca, leer la ofensiva enemiga, protegerse y convertir la defensa en castigo.

**Recurso: Guardia (0–100).** Se obtiene al bloquear, interrumpir, golpear con habilidades de impacto o ejecutar una defensa correcta. Se gasta en versiones potenciadas de técnicas. No debe generarse indefinidamente al recibir golpes; las fuentes tienen cooldown interno.

**Armas:** espada y escudo, mandoble, maza/arma pesada. La elección cambia alcance, bloqueo y velocidad; no debe ser requisito absoluto para una maestría.

**Maestrías:**

- **Juramentado:** bloqueo, contraataque, protección y control. Keystone: una defensa perfecta convierte parte del daño prevenido en Guardia; limita la acumulación de reducción de daño.
- **Desgarrador:** ataques pesados, sangrado, ruptura de armadura y ventanas de agresión. Keystone: consume Guardia para potenciar golpes lentos; reduce la eficacia del bloqueo.

**Stats de inicio:** mayor vida y armadura; menor velocidad de ataque base.

### B. Acechador — precisión, movilidad y preparación

**Fantasía:** atacar desde distancia, marcar objetivos, reposicionarse y preparar trampas.

**Recurso: Ímpetu (0–100).** Se genera al moverse entre ataques, acertar impactos de precisión, marcar objetivos y evitar daño por poco margen. Se consume para disparos cargados, movilidad o trampas potenciadas. Evitar premiar correr sin atacar.

**Armas:** arco, ballesta ligera y cuchillas de lanzamiento. La clase no debe quedar reducida a una sola categoría de proyectil.

**Maestrías:**

- **Ojo de Ceniza:** marcas, crítico, disparos de precisión y daño a objetivo prioritario. Keystone: las marcas mejoran el primer impacto fuerte, pero reducen daño de dispersión.
- **Sabueso de Trampa:** trampas, control de zonas y estados. Keystone: las trampas se encadenan al activarse, pero tienen límite de trampas simultáneas y menor daño directo.

**Stats de inicio:** mayor precisión y movilidad; menor armadura.

### C. Tejedor — control elemental y manipulación del espacio

**Fantasía:** crear zonas, proyectiles elementales, cadenas y combinaciones de elementos.

**Recurso: Flujo (0–100).** Se genera al lanzar habilidades y al explotar estados elementales; se gasta para potenciar, transformar o mantener técnicas. No castiga usar un solo elemento. Las builds mono-elementales pueden invertir para reducir coste y amplificar consistencia.

**Armas:** foco, vara y catalizador. Cada una altera velocidad, alcance o potencia de hechizos.

**Maestrías:**

- **Prismático:** alterna elementos y explota combinaciones de estados. Keystone: aplicar dos estados distintos en una ventana crea una resonancia; menor bonificación cuando se repite el mismo elemento.
- **Monolito:** se especializa en un elemento y lo lleva a extremos. Keystone: elegir un elemento dominante otorga penetración y control de ese elemento; el resto de elementos pierde eficacia.

**Stats de inicio:** mayor potencia de hechizo y reserva de recurso; menor vida.

### D. Vinculante — invocaciones, maldiciones y sacrificio

**Fantasía:** controlar criaturas y tótems, debilitar enemigos y pagar costes para cambiar el ritmo del combate.

**Recurso: Vínculo (0–100).** Se genera cuando las invocaciones golpean, una maldición se activa o el jugador ordena una acción sincronizada. Se gasta en órdenes, sacrificios y refuerzos. Las invocaciones no generan vínculo por daño a objetos ni por golpes repetidos contra un blanco inmune.

**Armas:** códice, reliquia ritual y vara de hueso. Invocaciones limitadas por coste y tipo, no por una cifra absurda de criaturas.

**Maestrías:**

- **Pastor de Ecos:** invocaciones, órdenes y sinergias de grupo. Keystone: una invocación principal gana una forma avanzada; reduce el número máximo de invocaciones auxiliares.
- **Oráculo Marchito:** tótems, maldiciones, daño de ruina y manipulación de zonas. Keystone: las maldiciones se convierten en áreas persistentes; menor potencia de invocaciones directas.

**Stats de inicio:** mayor reserva de vínculo y potencia de estados; menor daño básico directo.

## 3. Capas de una build

1. **Clase:** define el recurso y el kit.
2. **Maestría:** una elección de identidad fuerte.
3. **Barra:** cinco habilidades activas, más ataque básico y esquiva.
4. **Especialización de habilidad:** árbol propio de cada habilidad equipada en ranura de especialización.
5. **Conductos:** modificadores compatibles por tags.
6. **Árbol pasivo:** recorrido de nodos pequeños, notables y keystones.
7. **Equipo:** base, implícitos, afijos y reliquias.
8. **Ejecución:** rotación, posicionamiento, ventanas de vulnerabilidad y conocimiento del jefe.

## 4. Estadísticas principales

- **Fuerza:** mejora daño físico/impacto y ciertas habilidades de arma.
- **Destreza:** mejora velocidad de ataque, precisión y movilidad de forma acotada.
- **Intelecto:** mejora daño de hechizo, potencia de estados y flujo.
- **Vigor:** mejora vida máxima y eficacia de recuperación.

Los atributos deben ser una capa de apoyo y no convertirse en una ecuación opaca. Los puntos de atributo se asignan mediante niveles, pasivos y equipo, con rendimientos decrecientes suaves en los extremos.

## 5. Árbol pasivo: Cartografía de Cicatrices

- Un árbol compartido con cuatro zonas de inicio, una por clase.
- Aproximadamente 120 nodos iniciales de diseño: pequeños (1 punto), notables (2 puntos) y keystones (1 punto con condición de acceso).
- Alrededor de 75–80 puntos disponibles al nivel máximo contando recompensas de campaña; no es posible completar el árbol entero.
- Los nodos deben ofrecer rutas reconocibles: defensa, armas, proyectiles, hechizos, estados, invocaciones, movilidad, recursos y especialización híbrida.
- Los keystones cambian reglas con coste explícito. Evitar keystones que sean solo un porcentaje enorme sin contrapartida.
- La interfaz muestra la ruta, coste total, nodos desconectados y resumen final de stats.

## 6. Respec y experimentación

- Los puntos pasivos se pueden reasignar con un coste suave que aumenta con el nivel, nunca con pérdida permanente.
- Las habilidades se pueden cambiar libremente fuera de combate; una habilidad recién especializada recibe experiencia de recuperación hasta alcanzar el nivel mínimo de especialización del personaje.
- La maestría puede cambiarse mediante un objeto/servicio de alto coste moderado; no se debe exigir borrar el personaje.
- El equipo no debe quedar bloqueado por una elección irreversible.

## 7. Builds de referencia para balance

| Clase | Arquetipo | Núcleo | Debilidad prevista |
|---|---|---|---|
| Custodio/Juramentado | Fortaleza reactiva | escudo, Guardia, contraataque | menos daño en movimiento |
| Custodio/Desgarrador | Mandoble de sangrado | impacto, bleed, ruptura | exige ventanas seguras |
| Acechador/Ojo | Francotirador de marcas | crítico, marca, perforación | vulnerable si lo rodean |
| Acechador/Sabueso | Trampas de ruina | preparación, zonas, DoT | menor daño instantáneo |
| Tejedor/Prismático | Cadena elemental | dos estados, cadenas | gestión de zona y recurso |
| Tejedor/Monolito | Fuego puro / hielo puro | penetración, consistencia | resistencias y menor versatilidad |
| Vinculante/Pastor | Legión compacta | invocación principal y órdenes | control de invocaciones |
| Vinculante/Oráculo | Tótems y maldición | ruina, zona, debilitación | montaje previo |

Cada arquetipo debe poder completar la campaña y un rango razonable de endgame con inversión equivalente. No todos deben tener el mismo tiempo de eliminación, pero sí una oportunidad real de éxito.
