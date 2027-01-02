# NÁCAR — Guía de reconocimiento, etiquetado y uso correcto de recursos isométricos 2.5D

**Repositorio de referencia:** `NytsuProject/Project_MAVI_ARPG`  
**Carpeta de origen:** `Recursos Graficos - Assets/`  
**Kit procesado:** `assets/iso/`  
**Motor objetivo:** Godot 4.8, Compatibility, 2D con proyección isométrica 2:1.

> Esta guía no sustituye los archivos originales ni el manifiesto de procedencia. Es una capa semántica para que el diseñador procedural y el agente de programación sepan qué representa cada recurso, qué piezas se conectan y cuáles no deben mezclarse.

---

## 1. Diagnóstico: el problema principal no es la calidad de los paquetes

La inspección de las capturas de MAP-01 y de las hojas procesadas confirma que los paquetes contienen piezas útiles, pero la sala demo no las está interpretando correctamente como un kit de construcción.

### Errores concretos observados en la implementación

1. `scripts/maps/iso_room_builder.gd` define `FLOOR_VARIANTS = [0, 1, 13, 6, 11, 14]` y elige las celdas con una fórmula modular `(c * 5 + r * 11) % FLOOR_VARIANTS.size()`. Esto genera un patrón repetitivo y coloca juntas superficies que no son variantes neutrales de un mismo material. En la hoja real `floor_stone_02`, esos índices representan piedras de apariencia y valor tonal distintos: losa gris, grava, piedra arenisca y superficies claras. El resultado es el tablero ajedrezado visible en la captura.
2. Los muros se instancian repetidamente con la región `(0, 0)`. Las caras NE/NW derivadas también utilizan la primera variante de su atlas. El catálogo contiene más variantes, pero el constructor no tiene un concepto de `material_set` que obligue a emparejar las piezas.
3. `corner_stone_se/sw` se ha clasificado correctamente en el catálogo como `pillar`: visualmente son pilares delgados, no esquinas arquitectónicas. Sin embargo, el constructor usa solo el primer recorte y los coloca como remates aislados, no como parte de un módulo de esquina completo.
4. El kit de escaleras, los remates `Copings`, los bordes `Overworld Thick` y el `Temple Kit` existen en la carpeta original pero no participan en la sala demo actual.
5. La sala se compone manualmente mediante muchos `Sprite2D` y `AtlasTexture`; los seis `TileSet` generados no son el sistema que está construyendo la sala. Por tanto, MAP-01 aún no demuestra las reglas reales de un `TileMapLayer` ni el uso de autotiling.
6. El fondo negro hace que la arena parezca una plataforma flotante aislada. El paquete Overworld tiene superficies y bordes elevados que pueden ayudar a construir una base ambiental; no es correcto dejar el vacío negro como sustituto del entorno.

**Conclusión:** los recursos no son inútiles ni necesariamente malos. El uso actual aplica índices de atlas como si fueran variaciones intercambiables y no respeta las familias, materiales, uniones y capas para las que fueron diseñados.

---

## 2. Inventario y familias del repositorio

El inventario MAP-00 registra **486 archivos** en la carpeta fuente: 285 PNG, 188 TSX, 2 TMX y 11 TXT, distribuidos en 10 paquetes. La licencia indicada en los `License.txt` de los paquetes SBS es CC0 1.0; debe mantenerse el registro de procedencia, aunque la atribución no sea obligatoria.

| Familia / carpeta fuente | Qué contiene | Uso correcto en NÁCAR | No hacer |
|---|---|---|---|
| `SBS - Isometric Floor Tiles - Small 128x64/` | Suelos interiores y exteriores, atlas de 18 rombos por hoja, 128×64 | Fuente principal de superficies de suelo para el kit Small | No alternar todos los índices del atlas como si fueran variaciones de color de la misma piedra |
| `SBS - Isometric Floor Tiles - Large 256x128/` | La misma familia a doble resolución | Reservar para una variante de cámara/zoom que use toda la escala Large | No mezclar con Small en una misma superficie ni escalar piezas a ojo |
| `SBS - Isometric Wall Pack - Small/` | Muros Flat y Thick, Stone/Brick/Wood, orientaciones SE/SW, variantes con ventanas y piezas llamadas `Corner_*` | Arquitectura de la familia Small. Thick para muro alto con cara superior; Flat para muro bajo | No usar `Corner_*` como esquina: las hojas observadas contienen pilares delgados |
| `SBS - Isometric Wall Pack - Large/` | Misma familia de muros a doble escala | Reservar para mapas/cámara Large completos | No mezclar con muros Small |
| `SBS - Isometric Object Pack/` | Cajas, copings, escaleras Stone/Brick/Wood, Temple Kit y demostración montada | Props, transiciones de altura y remates de arquitectura | No usar copings como suelo ni escaleras como decoración aleatoria |
| `SBS - Isometric Overworld Pack - Small/` | Forest, Terrain 1–3 y Water, variantes Flat y Thick | Terreno exterior; Thick para borde/cara lateral de una plataforma elevada, Flat para superficie sin falda | No usar una pieza Thick como pavimento plano sin su interpretación de borde |
| `SBS - Isometric Overworld Pack - Large/` | La misma familia a doble escala | Reservar para escala Large | No mezclar con Small |
| `SBS - Isometric Stone Soup/` | Suelo 64×32, bloques 64×64 y antorchas; estética pixel art | Tema/bioma alternativo completo si se decide adoptar pixel art | No mezclar sus tiles con las fototexturas SBS Small en una misma habitación |
| `SBS - Isometric Town Pack/` | Fachadas y tejados de ciudad | Ciudad, fachadas lejanas o zona urbana dedicada | No mezclar fachadas coloridas con una cripta de piedra sin una transición temática |
| `SBS - Isometric Town Examples/` | TMX y TSX de ejemplo | Referencia técnica para orden de capas, orientación y offsets | No usar sus fachadas como si fueran muros del Wall Pack |

### Subfamilias de suelo Small

Los nombres de archivo distinguen familias temáticas. Cada hoja suele tener 18 tiles (3 columnas × 6 filas):

- **Exterior:** `Dry`, `Elements`, `Flora`, `Grass`, `Ice`, `Rocky`, `Stones`.
- **Interior:** `Brick`, `Grill`, `Metal`, `Pattern`, `Stone`, `Tile`, `Wood`.

Los sufijos `_01` y `_02` son hojas diferentes de una familia; no implican que cada tile de ambas hojas sea un simple color alternativo.

### Qué escala elegir

El protagonista y la cámara actuales están proporcionados para el kit **Small 128×64**. Toda la sala debe emplear esa escala de manera consistente: suelo Small, muros Small, props Small y bordes Small. Large es una colección coherente por sí misma, no un conjunto de piezas para ampliar algunas celdas sueltas.

---

## 3. Convención de índice para leer cualquier atlas

Para los atlas de suelo de 128×64, el TSX confirma `tilewidth=128`, `tileheight=64`, `tilecount=18`, `columns=3`. El índice Tiled es row-major:

`index = row * columns + column`  
`column = index % 3`  
`row = floor(index / 3)`

Las filas se leen de arriba hacia abajo y las columnas de izquierda a derecha. No invertir filas por la orientación isométrica: el rombo ya viene dibujado en la imagen.

Para las hojas ya procesadas, el tamaño de celda y distribución quedan resumidos en `assets/iso/iso_catalog.json`. Las dimensiones del recorte de imagen no siempre son iguales al tamaño lógico del tile: un sprite de muro puede sobresalir vertical u horizontalmente de la celda. **No deducir el pivote a partir del centro del PNG.**

---

## 4. Etiquetado visual de las hojas procesadas

Las descripciones siguientes son etiquetas visuales aproximadas, revisadas sobre las hojas PNG procesadas. Son etiquetas de uso, no nombres comerciales oficiales de SBS.

### 4.1 `assets/iso/sheets/floor_stone_02.png`

**Rol:** pavimento interior de piedra.  
**Atlas:** 3×6; 18 rombos de 128×64.  
**Transparencia original:** magenta declarado en el TSX; ya procesada a alpha en `assets/iso/`.

| Índice | Coordenada (col, fila) | Etiqueta visual | Recomendación |
|---:|---:|---|---|
| 0 | (0,0) | Piedra gris fría oscura, grano fino | Candidato a suelo base de ruina fría |
| 1 | (1,0) | Piedra gris clara con matiz verdoso | Variante clara, solo en zonas pequeñas o bajo iluminación distinta |
| 2 | (2,0) | Piedra pardo-gris con grietas | Mancha de desgaste o sector cálido separado |
| 3 | (0,1) | Losa gris medio-oscura y mate | Candidato a base/variante de la misma familia después de prueba de color |
| 4 | (1,1) | Piedra verdosa/amarillenta moteada | Zona húmeda o verdín; no mezclar aleatoriamente |
| 5 | (2,1) | Piedra casi negra, muy contrastada | Mancha deteriorada, grieta o acento oscuro muy escaso |
| 6 | (0,2) | Grava gris con motas anaranjadas | Parche de derrumbe/transición, no baldosa base repetida |
| 7 | (1,2) | Suelo terroso marrón | Zona de tierra/sedimento diferenciada |
| 8 | (2,2) | Piedra violácea | Reservar para área temática; desentona con paleta gris fría |
| 9 | (0,3) | Granulado arena/tostado | Borde erosionado o zona sedimentada |
| 10 | (1,3) | Arenisca ocre/dorada | Acento cálido de santuario, no variante general |
| 11 | (2,3) | Losa marfil/beige clara | Zona iluminada o inserto, no alternar celda a celda |
| 12 | (0,4) | Piedra marfil agrietada | Desgaste localizado y legible |
| 13 | (1,4) | Piedra gris clara moteada | Variante clara; usar en clusters y con moderación |
| 14 | (2,4) | Piedra gris verdosa clara | Sector húmedo, transición o patch de baja frecuencia |
| 15 | (0,5) | Piedra gris malva | Variante cromática separada; no usar en la paleta fría sin prueba |
| 16 | (1,5) | Piedra salvia pálida/agrietada | Zona húmeda/verdín, parche controlado |
| 17 | (2,5) | Piedra beige-gris moteada | Transición cálida/desgastada, no base universal |

**Error concreto de MAP-01:** los índices `[0,1,13,6,11,14]` se alternaron en un patrón modular por coordenadas. En la hoja son superficies visualmente distintas, no seis variantes neutrales. La regla actual produce un mosaico de gris, crema, grava y piedra clara con repetición geométrica demasiado evidente.

**Regla inicial recomendada para NÁCAR:** construir un `material_set` para cada habitación. Probar primero `floor_stone_02[0]` como dominante y `floor_stone_02[3]` como variante solo si la comparación lado a lado confirma compatibilidad. Mantener `6`, `10`, `11`, `12`, `13`, `14` y `16` como parches de desgaste/transición con distribución en clusters, nunca mediante alternancia regular. El valor exacto de los pesos debe afinarse con capturas de juego, no asumirse.

### 4.2 `assets/iso/sheets/floor_stone_01.png`

**Rol:** segundo atlas de piedra interior; incluye una gama cromática mucho más amplia.

| Índice | Etiqueta visual | Uso sugerido |
|---:|---|---|
| 0 | Oliva/ocre moteado | Ruina cubierta de sedimento o musgo |
| 1 | Mármol muy claro rosado/marfil | Sala iluminada, no cripta fría |
| 2 | Piedra taupe gris-beige | Material neutro cálido |
| 3 | Piedra gris-beige erosionada | Variante neutra cálida |
| 4 | Ladrillo naranja | Pavimento de ladrillo dedicado |
| 5 | Pizarra azul-negra | Suelo oscuro o zona de sombra |
| 6 | Piedra blanca muy moteada | Mármol/granito claro |
| 7 | Piedra amarilla marmoleada | Zona arenisca/santuario |
| 8 | Mosaico pálido turquesa | Inserto decorativo o sala especial |
| 9 | Piedra violeta granulada | Tema mineral alternativo |
| 10 | Arenisca beige clara | Zona seca y cálida |
| 11 | Patrón dorado ondulado | Inserto ornamental; no pavimento base |
| 12 | Grava crema/dorada | Sedimento, transición |
| 13 | Piedra ocre granular | Suelo seco cálido |
| 14 | Piedra verde-gris | Humedad/musgo |
| 15 | Piedra malva/lila | Paleta alternativa |
| 16 | Piedra salvia pálida agrietada | Desgaste localizado |
| 17 | Piedra azul-violeta agrietada | Acento mineral, no mezclar libremente |

No mezclar esta hoja completa con `floor_stone_02`. Primero seleccionar qué hoja y qué familia cromática define el bioma.

### 4.3 `assets/iso/sheets/floor_pattern_01.png`

**Rol:** tiles decorativos o de pavimento ornamental, no sustitutos automáticos del suelo base.

| Índice | Etiqueta visual | Uso correcto |
|---:|---|---|
| 0 | Ornamento dorado grabado | Centro de altar/sala ritual |
| 1 | Motivo violeta-azul | Cámara temática separada |
| 2 | Motivo turquesa repetido | Incrustación marina especial |
| 3 | Estrella/relieve gris claro | Medallón o punto focal |
| 4 | Geometría de grietas clara | Inserto de piedra antigua |
| 5 | Banda lineal violeta/dorada | Franja/borde, no tile disperso |
| 6 | Mosaico romboidal gris | Pavimento de zona noble |
| 7 | Mosaico turquesa cuadriculado | Sala ritual o reliquia |
| 8 | Filigrana marfil/negro | Punto focal pequeño |
| 9 | Patrón ladrillo marrón | Zona arquitectónica dedicada |
| 10 | Líneas paralelas sobre crema | Banda o transición |
| 11 | Motivo arena/turquesa | Inserto decorativo |
| 12 | Geometría pastel rosada | Tema no prioritario para NÁCAR |
| 13 | Micro-patrón claro | Pavimento secundario muy controlado |
| 14 | Mosaico geométrico verde/rosado | Sala temática, no mezclar al azar |
| 15 | Emblema/filigrana dorada | Tile focal único o pequeño conjunto |
| 16 | Ornamento rosa/cobre | Sala temática cálida |
| 17 | Ornamento rojo/púrpura | Zona especial separada |

Usar en un porcentaje bajo y con intención: centro de sala, altar, puerta, círculo ritual, franja de acceso o foco de jefe. No generar un damero de patrones.

### 4.4 `assets/iso/sheets/floor_stones_01.png`

**Rol:** suelos exteriores de piedra, adoquín, grava, vegetación o terreno agrietado. No es una segunda hoja de losas interiores.

| Índice | Etiqueta visual | Uso sugerido |
|---:|---|---|
| 0 | Piedra redondeada verde/musgo | Borde exterior húmedo |
| 1 | Adoquín verdoso | Camino exterior con musgo |
| 2 | Adoquín gris/taupe | Camino de ruinas |
| 3 | Tierra/arena clara | Transición seca |
| 4 | Escombro muy claro | Derrumbe puntual |
| 5 | Adoquín azul-gris | Camino frío/húmedo |
| 6 | Pavimento verde con juntas | Zona invadida por vegetación |
| 7 | Piedra clara quebrada | Terreno fracturado |
| 8 | Grava/adoquín multicolor | Zona de transición, no base universal |
| 9 | Grava rojiza/gris | Derrumbe o borde erosionado |
| 10 | Escombro gris oscuro | Ruina destruida |
| 11 | Terreno verdoso/amarillo | Musgo/sedimento |
| 12 | Tierra roja agrietada | Bioma seco distinto |
| 13 | Piedra gris agrietada | Terreno fracturado |
| 14 | Tierra naranja agrietada | Zona árida |
| 15 | Piedra gris clara | Camino de piedra expuesta |
| 16 | Terreno verde musgo | Exterior húmedo |
| 17 | Tierra parda pedregosa | Borde de suelo natural |

Agrupar por entorno y material. No mezclar adoquín verde, tierra roja, hielo azul y grava roja como ruido aleatorio de la misma habitación.

### 4.5 Hojas de muro procesadas

Las hojas `wall_thick_stone_se/sw` y `wall_thick_winb_se/sw` tienen 3 columnas × 4 filas según `iso_catalog.json`, con regiones de imagen 144×100. El índice visual se lee también row-major (0–11). La variante `WindowB` muestra muros con ventanas integradas; no es un sprite de ventana aislado.

Etiquetas aproximadas por índice de la hoja `wall_thick_stone_se`:

| Índice | Material visual | Etiqueta semántica |
|---:|---|---|
| 0 | Piedra gris fría, textura fina | `stone_cold_grey_a` — candidato principal |
| 1 | Piedra gris verdosa clara | `stone_mist_green` |
| 2 | Piedra pardo-gris agrietada | `stone_cracked_warm` |
| 3 | Piedra gris medio/taupe | `stone_mid_grey` |
| 4 | Piedra verdosa/ocre | `stone_moss_ochre` |
| 5 | Piedra muy oscura/negra | `stone_abyss_dark` |
| 6 | Piedra granulada gris con motas | `stone_gravel_grey` |
| 7 | Piedra parda/ocre moteada | `stone_sediment_brown` |
| 8 | Piedra malva/morada | `stone_muted_violet` |
| 9 | Arenisca clara | `stone_sand_light` |
| 10 | Piedra dorada/amarillenta | `stone_gold_warm` |
| 11 | Piedra marfil/beige clara | `stone_ivory` |

**Regla de emparejamiento:** elegir un `wall_material_id` para toda una habitación. La esquina y los tramos NE/NW deben usar el mismo índice material, la misma altura y la misma orientación de luz. No sortear un índice distinto por segmento. `wall_thick_side_ne/nw` son derivados de `wall_thick_stone_se`, por lo que su índice debe permanecer sincronizado con la fuente de la que fueron extraídos. No emparejar por número sin revisar el color de la variante equivalente de pilares.

`wall_thick_stone_sw` es una familia de orientación opuesta; probarla como tal, no asumir que un flip horizontal genérico resuelve la orientación. Las hojas `wall_flat_stone_se/sw` son módulos bajos (3×4; región 128×96) y deben tratarse como muro bajo, no como muro alto.

### 4.6 `assets/iso/sheets/corner_stone_se.png` y `_sw.png`

**Rol observado:** pilares verticales pequeños y delgados en atlas 6×2; la palabra `Corner` del nombre original es engañosa para el uso. No son esquinas de habitación. El catálogo MAP-01 ya los etiqueta como `kind: pillar`.

Colocarlos en un vértice o junto a un cambio de muro solo cuando la silueta, base y ancla realmente cierren la composición. No sustituir una esquina cóncava/convexa con uno de estos pilares. Emparejar visualmente la tonalidad con la pared. No asumir automáticamente que `pillar index N` tiene el mismo material que `wall index N` sin comprobarlo.

### 4.7 `assets/iso/sheets/terrain_thick_1.png`

**Rol:** terreno elevado/borde con falda lateral; atlas 3×6, región 128×72. El rombo superior corresponde a la celda, y la franja adicional aporta espesor lateral. No es un tile de suelo interior normal.

Usar junto a su equivalente `Overworld - Terrain 1 - Flat 128x64` y mantener el índice/variante del material emparejado. `Thick` representa una cara expuesta/espesor de plataforma; `Flat` representa la superficie sin esa falda. El collision footprint debe corresponder al top/huella lógica, no a los 72 px de alto completos.

---

## 5. Piezas originales que todavía no están bien aprovechadas

### 5.1 Stairs — escaleras de piedra, ladrillo y madera

Rutas fuente:

- `Recursos Graficos - Assets/SBS - Isometric Object Pack/Stairs/Stone/`
- `.../Stairs/Brick/`
- `.../Stairs/Wood/`

Cada variante A–F tiene su PNG y un TSX. Ejemplo comprobado: `Stone A - Stairs 128x128.tsx` declara tile 128×128, 12 tiles, 6 columnas y transparencia negra (`trans=000000`). La hoja visible contiene piezas de escalera y caras/laterales de transición en orientaciones distintas.

**Uso:** transición entre dos cotas o plataformas, con landing, orientación correcta y colisión/navegación asociada. No usar cada pieza como prop decorativo, no rotar sin comprobar perspectiva y no colocar una escalera si el mapa no tiene diferencia de altura real.

### 5.2 Copings — remates de muro

Ruta fuente: `Recursos Graficos - Assets/SBS - Isometric Object Pack/Copings/`.

El TSX `Copings - Stone 1 128x128.tsx` declara 36 tiles, 6 columnas, 128×128 y transparencia negra. Visualmente son piezas de coronación/remate: tramos, esquinas y topes de muro/estructura.

**Uso:** cerrar la parte superior de un muro con un remate de la misma piedra. No usar como cara frontal ni como suelo. La versión 64×64 es otra escala; no mezclar las dos.

### 5.3 Temple Kit

Rutas fuente:

- `Recursos Graficos - Assets/SBS - Isometric Object Pack/Temple Kit/104x80 Temple Kit.png`
- `.../Temple Kit/Temple Kit Demo.png`

La imagen `Temple Kit Demo.png` es una referencia visual importante: enseña un conjunto ensamblado con suelos/plataformas, muros bajos, esquinas y pilares. El kit tiene una tonalidad arenisca/dorada claramente cálida. Puede servir para construir un patio o santuario completo como familia propia, pero no debe mezclarse pieza por pieza con el Wall Pack Stone gris sin un trabajo de paleta y escala.

**Uso recomendado:** consultar la demo para entender cómo se resuelven las uniones y alturas; usar el conjunto como una familia arquitectónica completa o como referencia de montaje. No tratar el atlas 104×80 como un conjunto de sprites 128×64 sin calcular regiones y anclas.

### 5.4 Overworld Small Flat/Thick

Familias disponibles: Forest, Terrain 1, Terrain 2, Terrain 3 y Water.

- `Flat 128x64`: top de terreno sin falda lateral.
- `Thick 128x72`: variante con espesor/cara lateral.

**Uso:** base ambiental exterior, plataformas elevadas, acantilados, bordes de costa, agua y terreno. Mantener pareadas las variantes y usar una misma familia por región. Son recursos importantes para eliminar el fondo negro y evitar que las habitaciones parezcan plataformas flotantes, pero no basta con ponerlos al azar fuera de la sala: hay que diseñar el suelo de transición y el borde del mapa.

### 5.5 Stone Soup

Suelo 64×32, bloques 64×64 y antorchas 32×48; muchas familias temáticas (cripta, mármol, hielo, pantano, cristal, roca, orco, etc.). Es un kit pixel-art, con otra densidad de píxel, luz y textura. Etiquetarlo como `style_family: stone_soup_pixel` y mantenerlo aislado. Puede servir para una zona completa de estilo pixel-art, no para mezclar una antorcha pixelada con muros SBS fototexturados.

### 5.6 Town Pack

Fachadas en dos orientaciones (Left/Right) y cubiertas/tejados independientes. El TMX de ejemplo separa `Ground Layer`, el grupo `Wall Layer` con `Left Walls` y `Right Walls`, y `Roofing`. Esta estructura ilustra que las dos orientaciones de fachada y la cubierta se dibujan por capas distintas; no son un único sprite de edificio.

**Uso:** skyline/fondo de ciudad o una zona urbana completa. No usarlo como sustituto de muros de mazmorra.

---

## 6. Paletas y compatibilidad visual recomendadas para NÁCAR

No elegir recursos por simple pertenencia al pack SBS. SBS comparte proyección, pero los paquetes incluyen varios materiales y temas muy diferentes.

### Familia primaria de ruinas frías (propuesta para validar)

- **Suelo dominante:** probar `floor_stone_02` índice 0 o 3 (piedra gris fría/neutral). Elegir uno como base principal según captura de escena.
- **Variación de suelo:** utilizar solo 1–2 variantes cercanas después de comparar su color/valor; no usar todos los índices del atlas.
- **Muros:** `wall_thick_stone_se` y su cara NE/NW derivada con el mismo índice de material. Empezar por índice 0 o 3.
- **Ventanas:** variante `wall_thick_winb` del mismo material e índice, solo cuando el diseño tenga una ventana real.
- **Pilares:** seleccionar variante visualmente compatible; no asumir índice correspondiente sin revisar la muestra.
- **Remates:** copings Stone de la misma familia/escala, cuando el muro necesite coronación.
- **Terreno exterior:** Overworld Terrain 1/Forest solo para el contorno exterior de la plataforma, con top y cara Thick correctamente emparejados.

Esto es una hipótesis de paleta para una cripta marítima; la aceptación debe hacerse con una captura del conjunto, no mediante una regla automática que imponga colores sin revisión.

### Familias que deben permanecer separadas

- SBS Small vs. SBS Large.
- SBS fototexturado vs. Stone Soup pixel-art.
- Ruinas/piedra vs. Town Pack de fachadas coloridas.
- Suelo de interior vs. exterior rocoso/vegetal, salvo transición visual clara.
- Piedra fría vs. madera/ladrillo/metal, salvo que el diseño de la habitación justifique ese cambio de material.

---

## 7. Reglas obligatorias para el generador procedural

### 7.1 Elegir la identidad visual antes de colocar tiles

Cada mapa/sala debe tener `style_family`, `biome`, `floor_material_set`, `wall_material_set`, `terrain_material_set` y `prop_palette`. Esas elecciones se hacen al nivel del mapa o de la sala, no de cada celda.

### 7.2 Suelo: composición, no ruido

- No utilizar un patrón modular de columnas/filas ni `index = (x*a + y*b) % N` para elegir materiales visualmente distintos.
- Definir un tile dominante por habitación y, como máximo, un grupo pequeño de variantes compatibles.
- Las variaciones deben formar manchas/zonas orgánicas con ruido coherente, clusters o reglas de distancia, nunca un damero.
- Usar los tiles de patrón como foco, borde, insignia, altar o pavimento especial.
- Los parches de grava, grietas o tierra deben aparecer cerca de derrumbes, bordes, entradas o puntos de desgaste.
- Mantener áreas despejadas y legibles para combate.
- No rotar o espejar las texturas automáticamente: la dirección de luz y los patrones pueden quedar invertidos.

Como punto de partida visual, probar una mayoría muy alta del material base y pocos acentos (por ejemplo 80–90% base, 8–15% variante compatible, resto como detalles focales), pero ajustar esos porcentajes por capturas, no convertirlos en una ley del generador.

### 7.3 Muros: material y orientación emparejados

- Los módulos conectados deben compartir `wall_material_id`, altura y familia.
- `NE` y `NW` son orientaciones funcionales distintas, no dos sprites intercambiables.
- Una esquina cóncava, un tramo recto, una terminación, una abertura y un pilar son módulos distintos.
- No generar una esquina con un tramo recto duplicado ni utilizar un pilar como esquina.
- No usar `WindowB` como ventana suelta: es una variante de pared con huecos integrados.
- Los remates `Copings` coronan el muro y requieren la misma dirección/espesor.
- Para segmentos largos, evitar que el mismo patrón de textura muestre costuras obvias; variar solo dentro de la misma familia de material y con continuidad de borde.

### 7.4 Bordes de plataforma y fondo

- No dejar un polígono de suelo flotando sobre negro.
- Utilizar Overworld Flat/Thick o una base ambiental coherente para construir la transición exterior.
- Cada lado expuesto debe tener una cara/espesor visible si el diseño representa una plataforma elevada.
- Si el borde es abierto por razones de cámara, debe leerse como corte de terreno/acantilado y su colisión debe tener una correspondencia visual clara.

### 7.5 Pivotes, colisiones y Y-sort

Cada asset debe tener por separado:

- `logical_cell_size` (por ejemplo 128×64).
- `source_region_size` (puede ser mayor que la celda).
- `draw_offset_px` o `texture_origin`.
- `support_anchor_px` (punto de apoyo/base).
- `footprint_polygon` (huella física).
- `depth_anchor`/`y_sort_origin`.
- `collision_policy` (none, footprint, solid_edge, etc.).

El orden de dibujo debe basarse en el punto de apoyo, no en el centro del PNG ni en el punto superior del muro. La colisión debe basarse en la huella física, no en la imagen completa.

### 7.6 Capas

El TMX de Town muestra una estructura útil: `Ground Layer`, grupo `Wall Layer` con `Left Walls` y `Right Walls`, y `Roofing`. La arquitectura de NÁCAR debe conservar la separación semántica entre suelo, orientación de muro, tejado/copings/primer plano y actores. No poner todo en un único `Actors` y compensar con z-index arbitrarios.

---

## 8. Campos que debe tener el catálogo semántico real

El `iso_catalog.json` actual ya guarda parte de los datos, pero no es suficiente para que un algoritmo interprete el significado de cada tile. Ampliarlo sin romper el schema v2 con campos equivalentes a:

```json
{
  "id": "floor_stone_02_000",
  "source_sheet": "assets/iso/sheets/floor_stone_02.png",
  "source_package": "SBS - Isometric Floor Tiles - Small 128x64",
  "style_family": "sbs_phototextured_small",
  "projection": "isometric_2_1",
  "role": "floor_base_candidate",
  "material_id": "stone_cold_grey_a",
  "atlas": { "columns": 3, "rows": 6, "index": 0, "column": 0, "row": 0 },
  "logical_cell_px": [128, 64],
  "source_region_px": [128, 64],
  "visual_tags": ["stone", "cool_gray", "fine_grain", "interior"],
  "allowed_biomes": ["abyssal_ruin", "salt_temple"],
  "recommended_frequency": "dominant",
  "rotation_policy": "none",
  "collision_policy": "floor_cell",
  "review_confidence": "visual_review"
}
```

Para muros/props añadir obligatoriamente orientación, altura, conexión, ancla, huella, offset, pairing/material set y layer recomendada. Para los elementos aún no procesados, registrar `review_confidence: "filename_and_tsx"` hasta que exista validación visual en motor.

No inventar un `wall_corner` si la imagen realmente es un pilar. No inferir `tilewidth` de la resolución visual del PNG: leer TSX cuando exista y registrar explícitamente la diferencia entre celda lógica y región de imagen.

---

## 9. Cambios que debería hacer el agente antes de MAP-02

1. Leer esta guía y `assets/ASSET_MANIFEST.md` antes de cambiar el mapeado.
2. Añadir una capa semántica al catálogo, con tags por tile y `material_set`.
3. Eliminar la selección modular de suelo de `iso_room_builder.gd`; crear un selector por sala con seed y ruido coherente, pero condicionado a la paleta.
4. Añadir pruebas que impidan que una habitación combine más de un número pequeño de materiales incompatibles o que coloque tiles de `floor_pattern` como suelo base.
5. Emparejar cada tramo NE/NW, esquina, ventana, pilar y coping por `material_id` y orientación.
6. Construir un borde de terreno real con Overworld Flat/Thick; eliminar el límite de colisión invisible o representarlo con una cara de acantilado coherente.
7. Integrar en una escena de laboratorio los recursos que faltan: escaleras, copings, Temple Kit y bordes, antes de decidir qué entra en el primer bioma.
8. Verificar los offsets y anchors de los muros en Godot con una escena de pruebas. El catálogo no puede darse por verificado porque el PNG se vea bien en PIL.
9. Mantener Stone Soup y Town como familias/biomas separados.
10. Solo después de aprobar una sala compuesta con reglas y assets correctamente emparejados, iniciar MAP-02.

### Pruebas de aceptación del reconocimiento

- Cada tile tiene nombre estable, índice, fila/columna y etiquetas.
- El agente puede responder por qué un tile está permitido en una habitación.
- Las variantes de un muro comparten material/orientación compatible.
- Los suelos no generan dameros ni cambios de material sin motivo.
- Las esquinas, pilares, copings y escaleras no se confunden entre sí.
- Los módulos altos no se colocan como suelos.
- Los bordes de terreno no se confunden con losas planas.
- Las familias visuales incompatibles no se mezclan.
- La habitación renderizada en Godot conserva los pivotes, la profundidad y las colisiones.

---

## 10. Fuentes internas revisadas

- `assets/ASSET_MANIFEST.md` — inventario de 486 archivos, paquetes, escalas y compatibilidad.
- `assets/iso/iso_catalog.json` — 19 módulos procesados en MAP-01 con región, filas/columnas, ancla y huella.
- `tools/iso_kit_prep.py` — postproceso actual de transparencia, máscara y grado de paleta.
- `tools/iso_tilesets.py` — generación de seis TileSets.
- `scripts/maps/iso_room_builder.gd` — colocación manual de suelo, muros, pilares, cajas y colisiones.
- `docs/assets/map00_overview.png` — overview visual del material fuente.
- TSX comprobados: `Floor_Stone_02-128x64.tsx` (18 tiles, 3 columnas, 128×64, key magenta), `Floor_Pattern_01-128x64.tsx` (mismo layout), `Stone A - Stairs 128x128.tsx` (12 tiles, 6 columnas, 128×128, key negro), `Copings - Stone 1 128x128.tsx` (36 tiles, 6 columnas, 128×128, key negro), `Overworld - Terrain 1 - Thick 128x72.tsx` (18 tiles, 3 columnas, 128×72, key negro).
- TMX comprobado: `SBS - Isometric Town Examples/Example Map 1 - Walls and Offsets.tmx` — mapa isométrico 128×64 con `Ground Layer`, grupo `Wall Layer` separado en `Left Walls` y `Right Walls`, y capa `Roofing`.

**Alcance de la revisión:** inspección visual del overview MAP-00 y de las hojas procesadas principales (suelos Stone 01/02, Pattern, Stones, muros Thick/Flat/WindowB, caras NE/NW, pilares, terreno Thick, cajas, Temple Kit, demo, escaleras y copings), más lectura de catálogo y metadatos TSX/TMX indicados. Las etiquetas visuales de cada índice son descripciones de trabajo; los materiales de hojas no integradas aún requieren un pase de catálogo visual individual antes de emplearse automáticamente.


## 11. Extensión MAP-02A: escaleras y remates

El catálogo semántico 1.1.0 añade dos atlas inspeccionados visualmente:

- stairs_stone_a: hoja Stone A de 128×128, 6 columnas × 2 filas (12 celdas). Rol height_transition; se usa únicamente como pieza de transición.
- copings_stone_1: hoja Copings Stone 1 de 128×128, 6 columnas × 6 filas (36 celdas). Rol wall_cap_trim; se usa para coronar muros compatibles.

El pipeline tools/iso_kit_prep.py aplica flood-fill de transparencia negra por celda para conservar los negros internos y escribe las hojas en assets/iso/sheets. La preparación se ejecuta en CI antes del import de Godot y también debe ejecutarse en un clon limpio.

Estos dos módulos se incorporan como atlas semánticos y no como tiles de pavimento. Aunque las hojas completas han sido inspeccionadas, la orientación de cada pieza concreta y sus uniones deben validarse en motor antes de permitir su colocación procedural.

El catálogo semántico queda en 9 atlas y 156 entradas tile-level. La extensión no modifica la colección original ni afirma que los 285 PNG fuente estén etiquetados individualmente.
