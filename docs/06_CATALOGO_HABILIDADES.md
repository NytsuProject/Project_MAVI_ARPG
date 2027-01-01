# 06 — Catálogo inicial de habilidades

Las cifras son rangos de prototipo. La IA debe convertirlas en datos y probarlas contra el modelo de combate; no asumir que son valores de lanzamiento. `coef.` indica proporción del daño base del arma o del perfil de habilidad, según corresponda.

## Custodio

### 1. Estocada de Ancla
- **Rol/tags:** ataque, melee, physical, line, single_target, guard.
- **Uso:** estocada rápida de alcance medio; coeficiente inicial 1,25–1,45 de arma; genera Guardia al acertar.
- **Recursos:** sin coste base; generación objetivo 6–8 Guardia, con ICD por objetivo.
- **Rutas:** `Muro` (gana reducción breve al avanzar), `Punta` (perfora y aplica ruptura), `Juramento` (genera más Guardia contra enemigos que atacan).
- **Transformación A:** **Arpón de Retorno** — atraviesa un objetivo y vuelve; menos daño en el primer impacto.
- **Transformación B:** **Ancla Profunda** — golpe lento que consume Guardia y aplica sangrado; no puede repetirse sin ventana de recuperación.

### 2. Barrido de Marea
- **Rol/tags:** attack, melee, physical, cone, clear.
- **Uso:** arco frontal de área; coeficiente 1,0–1,2; buen despeje, menor eficiencia en objetivo único.
- **Recursos:** 15 Guardia para ampliar radio y stagger.
- **Rutas:** `Oleaje` (cono mayor), `Corte` (menos área, más daño a un objetivo), `Postura` (reduce daño recibido durante el giro).
- **Transformación A:** **Media Luna** — dos arcos menores, menor daño por golpe.
- **Transformación B:** **Marea Quebrada** — un único arco lento que rompe defensa y empuja.

### 3. Muro Andante
- **Rol/tags:** mobility, guard, physical, defense, area.
- **Uso:** embestida corta con guardia frontal; 8–10 s cooldown; absorbe/interrumpe proyectiles menores durante una ventana.
- **Recursos:** 20 Guardia para dejar una onda al final.
- **Rutas:** `Baluarte` (más protección), `Arremetida` (más desplazamiento), `Rebote` (contraataque si bloquea un golpe anunciado).
- **Transformación A:** **Muralla Fija** — pierde movilidad y crea cobertura temporal.
- **Transformación B:** **Embate de Bronce** — atraviesa enemigos ligeros y finaliza con golpe de impacto.

### 4. Campana de Ruptura
- **Rol/tags:** spell/attack híbrido según implementación, area, physical, control, interrupt.
- **Uso:** pulso alrededor del personaje; 10–12 s cooldown; interrumpe enemigos vulnerables y llena barra de stagger de jefes.
- **Recursos:** 25 Guardia para aumentar radio o potencia de stagger.
- **Rutas:** `Silencio` (interrupción), `Resonancia` (daño y marca), `Retumbo` (onda retardada).
- **Transformación A:** **Campana Sorda** — menor daño, mayor control de área.
- **Transformación B:** **Doble Tañido** — segunda onda más débil con retardo; no activa triggers de manera recursiva.

### 5. Contraonda
- **Rol/tags:** guard, melee, physical, defense, counter.
- **Uso:** postura de ventana breve; si recibe un golpe anunciado durante la ventana, ejecuta riposte. 12–14 s cooldown.
- **Recursos:** genera Guardia según el daño prevenido, con tope por activación.
- **Rutas:** `Parada` (ventana amplia, menos riposte), `Represalia` (ventana precisa, daño alto), `Cobertura` (protege aliados futuros si se añade modo cooperativo; en lanzamiento crea escudo propio).
- **Transformación A:** **Reflejo** — devuelve parte de proyectiles, menos efectiva contra melee.
- **Transformación B:** **Juicio** — riposte único devastador, más cooldown y coste.

### 6. Juicio del Bastión
- **Rol/tags:** ultimate, melee, area, physical, control.
- **Uso:** golpe pesado en área con preparación visible; 40–50 s cooldown; consume Guardia acumulada para escalar parte del impacto.
- **Rutas:** `Sentencia` (daño concentrado), `Círculo` (área y stagger), `Estandarte` (bono defensivo posterior).
- **Transformación A:** **Último Muro** — crea una zona protectora, daño reducido.
- **Transformación B:** **Cisma** — concentra el golpe en línea y rompe armadura, área reducida.

## Acechador

### 7. Flecha de Sal
- **Rol/tags:** attack, projectile, physical, mark, single_target.
- **Uso:** disparo rápido; coeficiente 1,1–1,3; aplica marca breve con límite de una marca principal por jugador.
- **Recursos:** genera Ímpetu al acertar desde distancia óptima.
- **Rutas:** `Puntería` (precisión y crítico), `Salmuera` (marca más duradera), `Cadencia` (ataques consecutivos con pérdida moderada de daño).
- **Transformación A:** **Flecha Testigo** — marca un blanco y revela su postura; menos daño inicial.
- **Transformación B:** **Sal de Herida** — consume la marca para aplicar sangrado reforzado.

### 8. Doble Refracción
- **Rol/tags:** attack, projectile, physical, fork, clear.
- **Uso:** dos proyectiles convergentes; coeficiente combinado 1,5–1,7 si ambos impactan; cada proyectil individual es más débil.
- **Recursos:** consume 15 Ímpetu para abrir el ángulo o añadir rebote.
- **Rutas:** `Convergencia` (más daño a objetivo cercano), `Dispersión` (más ancho), `Retorno` (proyectil vuelve por la trayectoria).
- **Transformación A:** **Estrella Doble** — cinco proyectiles cortos, penalización por objetivo.
- **Transformación B:** **Línea Espectral** — dos impactos alineados atraviesan; pierde dispersión.

### 9. Disparo Atravesante
- **Rol/tags:** attack, projectile, line, physical, pierce, charge.
- **Uso:** carga corta; coeficiente 2,0–2,4; alto daño lineal, telegráfico propio y coste de Ímpetu.
- **Recursos:** 25 Ímpetu para carga instantánea parcial, nunca carga completa gratis.
- **Rutas:** `Perforación` (más objetivos), `Ejecución` (bono contra objetivo marcado), `Tensión` (disparo rápido con daño reducido).
- **Transformación A:** **Aguja de Marea** — conversión parcial a frost, menos daño físico.
- **Transformación B:** **Clavo de Sal** — se fija al suelo y estalla después; pierde velocidad.

### 10. Trampa de Hilo
- **Rol/tags:** trap, area, control, physical/decay según ruta, ground.
- **Uso:** coloca una trampa que se activa al entrar un enemigo; máximo inicial 3 trampas.
- **Recursos:** 20 Ímpetu para una trampa reforzada.
- **Rutas:** `Nudo` (ralentiza y agrupa), `Desgarro` (sangrado), `Eco` (segunda detonación débil).
- **Transformación A:** **Red de Sal** — trampa amplia de control, bajo daño.
- **Transformación B:** **Lazo Roto** — trampa pequeña de alto daño, menos duración.

### 11. Paso de Bruma
- **Rol/tags:** mobility, defense, area, self.
- **Uso:** dash corto que deja un señuelo por tiempo breve; 6–8 s cooldown.
- **Recursos:** consume 15 Ímpetu para que el señuelo atraiga un ataque menor.
- **Rutas:** `Desvío` (más distancia), `Finta` (señuelo más fuerte), `Repliegue` (bono defensivo al terminar).
- **Transformación A:** **Doble Paso** — dos desplazamientos cortos con menos invulnerabilidad total.
- **Transformación B:** **Marca de Humo** — no desplaza tanto, crea área que oculta al jugador de objetivos menores.

### 12. Lluvia de Astillas
- **Rol/tags:** ultimate, projectile, area, physical, clear.
- **Uso:** lluvia en zona elegida; 35–45 s cooldown; fuerte contra grupos, menos contra enemigos móviles.
- **Recursos:** consume hasta 30 Ímpetu para concentrar impactos.
- **Rutas:** `Tormenta` (área amplia), `Cazador` (zona pequeña y daño a objetivo marcado), `Trampa` (astillas persistentes).
- **Transformación A:** **Cielo Partido** — varios pulsos espaciados.
- **Transformación B:** **Lluvia Vertical** — área pequeña con gran stagger, menor cobertura.

## Tejedor

### 13. Brasa Errante
- **Rol/tags:** spell, projectile, fire, area, burn.
- **Uso:** proyectil de fuego con pequeña explosión; potencia base mágica, aplica burn con probabilidad controlada.
- **Recursos:** 12–16 Flujo para versión cargada.
- **Rutas:** `Incendio` (burn), `Cometa` (impacto), `Ascua` (rebotes cortos).
- **Transformación A:** **Núcleo Ardiente** — proyectil lento, gran impacto y área pequeña.
- **Transformación B:** **Ceniza Viva** — proyectil débil que deja zona persistente.

### 14. Lanza Glacial
- **Rol/tags:** spell, projectile, line, frost, chill, pierce.
- **Uso:** lanza penetrante; daño directo medio y acumulación de chill.
- **Recursos:** 12 Flujo; coste aumenta si se mantiene canalizada.
- **Rutas:** `Punta` (perforación), `Escarcha` (chill/freeze), `Esquirla` (fragmentos al impactar).
- **Transformación A:** **Aguja Permafrost** — un único objetivo, alta acumulación de control.
- **Transformación B:** **Lluvia de Vidrio** — se fragmenta en cono, menor daño por proyectil.

### 15. Arco Tempestuoso
- **Rol/tags:** spell, chain, storm, shock, area.
- **Uso:** rayo que encadena entre objetivos; límite inicial de 4 saltos.
- **Recursos:** 15 Flujo; cada salto pierde daño.
- **Rutas:** `Cadena` (más rebotes), `Conductor` (más shock), `Bifurcación` (dos ramas cortas).
- **Transformación A:** **Pararrayos** — marca una zona y cae un rayo después; menos daño inmediato.
- **Transformación B:** **Látigo de Tormenta** — canalización en línea, requiere apuntado sostenido.

### 16. Prisma Roto
- **Rol/tags:** spell, projectile, elemental, conversion, hybrid.
- **Uso:** lanza un fragmento que adopta un elemento seleccionado o alterna entre dos configurados. El jugador puede especializarlo en un solo elemento.
- **Recursos:** genera Flujo al impactar; no premia alternancia de forma obligatoria.
- **Rutas:** `Monocromo` (un elemento, penetración), `Espectro` (dos elementos, interacción), `Espejo` (rebote y retorno).
- **Transformación A:** **Prisma Fijo** — un elemento durante toda la expedición, mayor consistencia.
- **Transformación B:** **Prisma Alterno** — alterna dos elementos y genera una resonancia menor al aplicar estados diferentes.

### 17. Pliegue Nulo
- **Rol/tags:** mobility, spell, area, self, control.
- **Uso:** desplazamiento instantáneo corto que deja una distorsión dañina; 9–11 s cooldown.
- **Recursos:** 20 Flujo para aumentar radio o añadir slow.
- **Rutas:** `Salto` (movilidad), `Vacío` (zona), `Retorno` (vuelve una fracción del daño recibido como energía).
- **Transformación A:** **Pliegue Largo** — mayor distancia, sin zona de daño.
- **Transformación B:** **Nudo Espacial** — no teleporta tanto, crea una zona que agrupa enemigos ligeros.

### 18. Colapso Astral
- **Rol/tags:** ultimate, spell, area, elemental, burst.
- **Uso:** concentra Flujo y detona una zona marcada; 45–55 s cooldown. Tipo de daño según elemento dominante configurado.
- **Recursos:** consume hasta 50 Flujo.
- **Rutas:** `Masa` (radio y daño), `Singularidad` (zona menor y control), `Convergencia` (bonus a enemigos afectados por estados).
- **Transformación A:** **Estrella Caída** — impacto rápido y único.
- **Transformación B:** **Eclipse Lento** — pulsos sucesivos y mayor ventana de daño.

## Vinculante

### 19. Familiar de Ceniza
- **Rol/tags:** minion, summon, fire/decay selectable, single_target.
- **Uso:** invoca un familiar principal que ataca a distancia corta; máximo inicial 1 familiar principal por habilidad.
- **Recursos:** coste inicial de Vínculo y límite de mantenimiento; no consume vida por defecto.
- **Rutas:** `Cazador` (daño), `Guardián` (vida y provocación limitada), `Oráculo` (aplica ruina).
- **Transformación A:** **Familiar Ígneo** — ataque rápido de fuego, frágil.
- **Transformación B:** **Familiar Sepulcral** — ataque lento de ruina y reducción de curación, menos daño directo.

### 20. Lazo de Espinas
- **Rol/tags:** curse, decay, control, targeted, dot.
- **Uso:** enlaza un objetivo y lo debilita; duración limitada y una maldición principal por objetivo en la base.
- **Recursos:** 15 Vínculo; se recupera parte al consumir el efecto o al morir el objetivo.
- **Rutas:** `Atadura` (control), `Drenaje` (daño en el tiempo), `Propagación` (salta al morir el objetivo).
- **Transformación A:** **Nudo Mortal** — una maldición poderosa en un único blanco.
- **Transformación B:** **Red Marchita** — varios blancos con potencia reducida.

### 21. Tótem de Vigilia
- **Rol/tags:** totem, summon, projectile, support, area.
- **Uso:** coloca un tótem temporal que ataca o aplica un efecto elegido; máximo inicial 2.
- **Recursos:** 20 Vínculo para colocación reforzada.
- **Rutas:** `Centinela` (ataque), `Ancla` (aura defensiva), `Campana` (pulso de stagger).
- **Transformación A:** **Tótem Gemelo** — dos tótems débiles, límite global compartido.
- **Transformación B:** **Monolito** — un tótem persistente y fuerte, sin movilidad.

### 22. Deuda de Sangre
- **Rol/tags:** empower, self, risk, support, resource.
- **Uso:** sacrifica un porcentaje pequeño y limitado de vida actual para potenciar la siguiente habilidad o invocación. No puede reducir al jugador por debajo de un umbral seguro en la versión base.
- **Recursos:** consume 20 Vínculo; cooldown 10–12 s.
- **Rutas:** `Pacto` (más potencia), `Ahorro` (menor coste de vida), `Herencia` (comparte un bono con invocaciones).
- **Transformación A:** **Deuda Abierta** — coste de vida mayor, efecto largo.
- **Transformación B:** **Interés Compuesto** — efecto corto y más intenso, cooldown alto.

### 23. Marcha de Ecos
- **Rol/tags:** minion, command, area, support, control.
- **Uso:** ordena a invocaciones y tótems que enfoquen un objetivo o se reubiquen; 6–8 s cooldown.
- **Recursos:** 15 Vínculo; puede mejorar la siguiente acción sincronizada.
- **Rutas:** `Asalto` (daño al objetivo), `Repliegue` (retirada defensiva), `Convergencia` (golpe coordinado).
- **Transformación A:** **Caza Unida** — una orden ofensiva de un solo objetivo.
- **Transformación B:** **Círculo de Guardia** — reagrupa defensivamente alrededor del jugador.

### 24. Sepulcro Abierto
- **Rol/tags:** ultimate, summon, area, decay, control.
- **Uso:** abre una zona de eco que convoca apariciones temporales; 45–55 s cooldown.
- **Recursos:** consume hasta 45 Vínculo.
- **Rutas:** `Legión` (más apariciones pequeñas), `Luto` (una aparición fuerte), `Profanación` (zona de ruina y debuff).
- **Transformación A:** **Procesión** — invocaciones móviles que persiguen objetivos.
- **Transformación B:** **Cripta** — zona fija que debilita y daña enemigos que permanecen dentro.

## Conductos de Eco iniciales

Los nombres son originales y los valores deben calibrarse. Todos tienen condición explícita, compatibilidad por tags y trade-off cuando la mejora es grande.

| Conducto | Compatibilidad | Efecto propuesto | Coste/limitación |
|---|---|---|---|
| Aguja Gemela | projectile | añade un proyectil | daño por proyectil reducido |
| Hilo Perforante | projectile/line | +1–2 perforaciones | menor daño final |
| Refrán | attack/spell no canalizada | repite una vez parte del efecto | cooldown/coste mayor; no vuelve a dispararse |
| Pulso Amplio | area/cone | aumenta radio | menor daño por objetivo |
| Lente Focal | area | concentra daño en el centro | borde más débil |
| Cadencia Rápida | attack/spell | velocidad mayor | coste de recurso mayor |
| Brasa Persistente | fire | aumenta duración de burn | menor impacto inicial |
| Escarcha Extendida | frost | más duración de chill | menos daño directo |
| Conductor | storm | mejora cadenas | cada salto pierde más daño |
| Ruina Compartida | decay/curse | propaga ruina/maldición | potencia dividida entre objetivos |
| Trampa Repetida | trap | activa una segunda onda débil | cooldown interno y menos duración |
| Guardia de Canal | channel | gana mitigación mientras canaliza | movimiento más lento |
| Pacto Eficiente | minion/totem | coste de invocación menor | vida o daño menor |
| Eco de Retorno | projectile | parte del proyectil vuelve | daño de retorno reducido |
| Carga Pesada | charge | más daño al completar carga | carga más lenta |
| Filo Convertido | physical attack | convierte parte a fire o frost | pierde escalado físico de esa porción |
| Marca Prolongada | mark | extiende la marca | menor efecto de activación |
| Coda Defensiva | defense/guard | activa un escudo menor al terminar | no funciona con triggers encadenados |

## Reglas para expandir el catálogo

Cada nueva habilidad debe documentar rol, tags, coste, cooldown, patrón de apuntado, coeficientes, tres rutas, dos transformaciones, sinergias deseadas, contadores, telegráfico, feedback, compatibilidad de soportes, casos límite y prueba de balance. No añadir habilidades únicamente para aumentar el número total.
