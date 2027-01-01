# 09 — Endgame, economía de juego y UX

## 1. Endgame: Cartografía del Eco

Tras completar los cuatro actos, el jugador desbloquea una mesa cartográfica en Nácar. Cada expedición es una ruta breve construida con módulos de zona, encuentros y un objetivo final. Se eligen modificadores antes de entrar para elevar riesgo y recompensa.

**Estructura de una expedición:**

1. Elegir región/recuerdo.
2. Escoger una de tres bifurcaciones de ruta.
3. Añadir 1–3 modificadores.
4. Completar dos encuentros de presión y un objetivo.
5. Derrotar guardián o jefe de ruta.
6. Cobrar experiencia, materiales y posibilidad de equipo.

## 2. Modificadores

Familias: ofensivos (enemigos atacan más rápido), defensivos (más vida/resistencia), ambientales (zonas peligrosas), tácticos (refuerzos, élites) y de recompensa (más materiales, más riesgo). Cada uno debe tener aviso previo y no anular por completo un arquetipo.

No combinar automáticamente modificadores que hacen una ruta injusta para una build sin posibilidad de respuesta. Mostrar sinergias y advertencias de incompatibilidad.

## 2.bis. Muerte en expediciones

Cada expedición otorga provisionalmente **3 oportunidades de vida** (D-07): al morir, se reaparece en el último punto seguro de la ruta ya construida conservando el botín recogido en mochila y perdiendo el no recogido; al agotarlas, la expedición termina y se vuelve al refugio conservando lo recogido. Estados, transiciones y casos de jefe de ruta: `15_MUERTE_REAPARICION.md` §3–§4. Estos valores son provisionales y se revisan en playtests de dificultad y progresión.

## 3. Progresión de endgame

- Diez rangos de amenaza como objetivo inicial.
- Jefes especiales que exigen fragmentos de ruta obtenidos en expediciones.
- Recompensas con afijos altos, reliquias y materiales de crafting.
- Desafíos de ejecución opcionales (tiempo, no recibir ciertos ataques, destruir objetos) con recompensas cosméticas/materiales, no poder exclusivo.
- Sin reinicio estacional obligatorio en la primera versión.

## 4. UI principal

- HUD: vida, recurso de clase, esquiva, cinco habilidades, estados relevantes y objetivo.
- Inventario: filtros por slot, rareza, familia de afijo y comparación.
- Personaje: atributos, defensas, daño, resistencias y origen de modificaciones.
- Habilidades: barra, nivel, árbol, conductos y compatibilidad.
- Mapa de pasivos: zoom, ruta, notables, keystones y resumen.
- Crafting: previsualización de operación, coste, resultado y riesgo.
- Botín: filtro y reglas simples/avanzadas.

## 5. Lectura de estadísticas

Al pasar sobre una estadística, mostrar qué fuentes contribuyen. En una build con conversión, desglosar el daño por tipo final. Las etiquetas `increased` y `more` se pueden mostrar en modo avanzado, pero el modo normal debe traducirlas a su efecto visible.

## 6. UX de objetos

- Comparación con equipo equipado y stats derivados afectados.
- Señalar afijos que impactan habilidades equipadas.
- Evitar pintar todos los cambios como mejora/empeora absoluta; mostrar contexto.
- Marcar reliquias nuevas y piezas guardadas/favoritas.
- Confirmación para reciclar objetos marcados.

## 7. Guardado

Guardar automáticamente después de puntos seguros: cambio de equipo, selección de build, avance de misión, retorno a refugio y recompensa de jefe. Añadir guardado manual. El navegador puede restringir persistencia en modo privado o dentro de ciertos iframes; informar al jugador y ofrecer exportar el archivo.

## 8. Accesibilidad y claridad

- Escala de UI y texto.
- Configuración de contraste y reducción de destellos.
- Colores acompañados por icono/silueta/patrón.
- Opción de reducir números flotantes/partículas.
- Tooltips con lenguaje directo y glosario contextual.
- Reasignación de teclas y aviso de conflictos.
- Evitar menús que bloqueen el cursor sin señal evidente.

## 9. Economía

No hay intercambio entre jugadores en la primera versión. Oro/materiales se obtienen jugando. Los gastos compiten entre sí: respec, crafting, refinar y servicios. Los precios se calibran con la tasa de obtención del jugador y no con un mercado inexistente.

## 10. Métricas UX a medir

- Tiempo hasta entender la primera habilidad.
- Porcentaje de jugadores que cambian su habilidad inicial.
- Tiempo necesario para comparar objetos.
- Errores al aplicar crafting o reciclar.
- Porcentaje de muertes cuyo motivo el jugador puede identificar.
- Uso del filtro de botín y falsos positivos/negativos.
- Tasa de expediciones abandonadas y motivo.
