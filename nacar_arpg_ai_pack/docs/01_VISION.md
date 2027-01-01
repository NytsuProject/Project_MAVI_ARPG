# 01 — Visión del juego

## Identidad

**Nombre de trabajo:** NÁCAR: El Último Eco. El nombre es provisional; antes de publicar debe comprobarse disponibilidad de marca, dominios y posibles conflictos comerciales.

**Género:** ARPG de acción y botín, un jugador, fantasía oscura marítima.

**Formato:** 2D con cámara cenital oblicua (3/4), escenarios por zonas, combate en tiempo real, progresión de personaje y builds modulares.

**Plataforma primaria:** navegador de escritorio. Godot 4.x, GDScript, exportación HTML5/WebAssembly.

**Sesión ideal:** 15–30 minutos para completar una expedición, misión o tramo de campaña; posibilidad de sesiones largas para optimizar builds.

## High concept

En un mundo donde los recuerdos dejan huellas físicas, una marea imposible está borrando ciudades y personas de la historia. El jugador es un **Resonante**, alguien capaz de recuperar ecos de futuros que nunca ocurrieron y convertirlos en técnicas, pactos y armas. Para descubrir quién detuvo el corazón del mundo, deberá explorar regiones fracturadas, derrotar criaturas hechas de memoria y decidir qué merece sobrevivir: el pasado, el presente o las posibilidades futuras.

## Promesa al jugador

«Cada combate debe sentirse activo y legible; cada objeto interesante debe abrir una posibilidad de build; cada habilidad importante debe poder convertirse en una herramienta distinta; y cada expedición debe ofrecer una razón para volver más fuerte».

## Pilares de diseño

### 1. Combate legible y con decisiones

Movimiento y posicionamiento importan. Los enemigos anuncian ataques peligrosos. El jugador esquiva, interrumpe, administra recursos y decide cuándo comprometerse. El espectáculo visual nunca debe ocultar hitboxes o telegráficos.

### 2. Builds con identidad, no con una solución obligatoria

La identidad se construye a partir de clase + maestría + habilidades especializadas + conductos de soporte + pasivos + equipo. Las capas se complementan, pero ninguna debe ser la única fuente de viabilidad.

### 3. Botín que genera decisiones

Un objeto debe poder cambiar el plan: habilitar un patrón, transformar una habilidad, resolver una debilidad o abrir una sinergia. La lluvia de objetos sin lectura ni propósito no es profundidad.

### 4. Complejidad explicable

La interfaz debe mostrar tags, fuentes de daño, conversión, estados, cooldowns y efectos activos. Los tooltips explican el efecto final y la condición, no solo una lista de estadísticas internas.

### 5. Producción alcanzable

La primera meta es una vertical slice sólida, no cientos de habilidades y mapas incompletos. Datos reutilizables, escenas modulares y pruebas automáticas reducen el coste de expansión.

## Diferenciador propio: la memoria del mundo

La ficción y los sistemas comparten el concepto de **Eco**. Las habilidades dejan rastros, los enemigos conservan marcas breves, las reliquias contienen recuerdos de técnicas perdidas y el endgame permite reconstruir fragmentos de futuros alternativos. El Eco es una capa de identidad y progresión; no debe convertirse en un medidor obligatorio que penalice toda build que no alterne habilidades.

## Alcance de lanzamiento

- 4 clases base y 8 maestrías.
- 24 habilidades activas iniciales (6 por clase), ampliables mediante contenido posterior.
- 12–18 conductos de soporte iniciales, con compatibilidad por tags.
- 4 actos de campaña.
- 10 espacios de equipo.
- Afijos por tiers, crafting controlable, reliquias con efectos transformadores y filtro de botín.
- Endgame con expediciones modificables y jefes.
- Guardado local, exportación/importación de archivo de guardado y opciones gráficas básicas.

## Fuera de alcance en la primera versión

- PvP, clanes, guilds, chat y economía entre jugadores.
- Mercado global o intercambio de objetos.
- MMO, mundo persistente compartido o servidores autoritativos.
- Temporadas con reinicio obligatorio.
- Aplicación móvil como objetivo principal; la UI debe ser escalable, pero primero se valida escritorio.
- Monetización de poder, cajas de botín pagadas o energía limitada.

## Público objetivo

Jugadores que disfrutan el combate de un ARPG y quieren experimentar con builds sin necesitar una wiki para entender cada decisión. La complejidad avanzada puede ser alta, pero la primera hora debe explicar el juego por capas.

## Principios de calidad

- Un jugador nuevo entiende movimiento, ataque, esquiva y una habilidad en los primeros minutos.
- A mitad de campaña ya puede identificar su fantasía de build.
- Una mejora de equipo es comparada por impacto real, no por color o nivel de objeto solamente.
- La derrota debe enseñar algo: patrón, resistencia, posicionamiento, defensa o configuración.
- Ninguna clase necesita una única reliquia para poder completar la campaña.
