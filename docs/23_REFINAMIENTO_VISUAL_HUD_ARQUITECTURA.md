# 23 — Refinamiento visual: legibilidad, arquitectura y HUD de ARPG

Estado: **implementado en esta sesión** (presupuesto de generación:
3/10, ver §5). Pendiente: confirmación visual del usuario en la URL
publicada tras el merge y decisión sobre una nueva sesión (ART-02). Parte de `docs/22` (primera generación de arte) y conserva su
arquitectura jugable: jerarquía Background/Actors, fuente única
`footprint`, FSM, balance y persistencia no cambian. La numeración
sigue en 23 porque el 22 ya lo ocupa la dirección artística.

## 1. Problemas identificados (auditoría sobre el repo)

| # | Problema | Causa localizada |
|---|---|---|
| A | El Custodio se pierde sobre el suelo húmedo; enemigos poco definidos a tamaño de juego | Sprites sin contorno ni sombra de contacto proyectada en mundo (sombra circular débil solo en el jugador); escala pequeña frente a un suelo con mucho detalle; sin rim de separación |
| B | Muros «pegados» al suelo, sin continuidad ni esquinas | La textura ancha `wall_segment` se repite en celdas cuadradas de 84 px (comprimida ~0,53×), sin zócalo ni sombra de apoyo diferenciada; las 4 esquinas se solapan sin módulo de esquina |
| C | Efectos con otro lenguaje (halo púrpura, escala desproporcionada) | Flecos residuales del chroma en `hit_spark`/`salt_burst`; partículas a escala 0,12–0,30 de lienzos de 512 px (60–150 px por partícula) y onda de Guardia de ~140 px |
| D | HUD descuadrado: paneles solapados | La línea de controles del panel inferior-izquierdo es una sola etiqueta larga: su ancho mínimo (~430 px) expande el panel sobre la barra central de habilidades. La etiqueta de mensajes (y=14, ±300 px) comparte franja con el panel superior-izquierdo |
| E | Barras de enemigo pobres (verdes, sin daño reciente) | Relleno verde (0.35, 0.8, 0.4) sin fantasma de daño, sin segmentación por tiers más allá del marco |

## 2. Plan por prioridades (orden del prompt)

1. **UI-01:** nueva composición inferior centrada (orbe de vida —
   habilidades — orbe de Guardia en un único `HBoxContainer`), ayuda
   corta en el panel superior, mensaje por debajo de la franja
   superior y barra de jefe reservada arriba-centro.
2. **VIS-01:** shader de contraste por actor (contorno oscuro fino +
   rim superior de nácar/bronce + ligera subida de contraste/
   saturación, con parámetros por rol), sombras de contacto
   elípticas en mundo (+13% escala del sprite del jugador; +10 %
   Hostigador, +7 % Bruto; colisiones intactas).
3. **ENV-01:** plano de arena (§4) con kit modular de muro generado
   (rectos, esquina, terminal, dañado) + zócalo/sombra de apoyo en el
   dibujo del obstáculo y pilares de esquina; huellas sin cambios.
4. **UI-02:** atlas de orbes (1 imagen → 2 marcos) con relleno
   dinámico y fantasma de daño; iconos futuros Barrido/Muro
   (1 imagen → 2 iconos) como slots bloqueados VS-02; barras de
   enemigo con relleno rojo apagado, fantasma, ticks por tier y
   marco de bronce (todo nativo, sin generar).
5. **VFX-01:** escala/duración de bursts y onda reducidas a lenguaje
   del mundo + limpieza extra de flecos magenta en los bursts.
6. **QA-01:** test headless de layout del HUD a 4 resoluciones +
   suite existente + sonda Chromium/Firefox con capturas.

## 3. Composición HUD definitiva

```
[Objetivo / Enemigos]              [=== JEFE ===]        (barra de jefe oculta sin jefe)
                 [mensaje temporal, y=80]
        [ ORBE VIDA ] [ Básico | Estocada | Barrido🔒 | Muro🔒 | Esquiva ] [ ORBE GUARDIA ]
```

Un único contenedor inferior centrado (`CenterContainer` →
`HBoxContainer`): orbes de 96 px y la barra en panel; separaciones
fijas de 12 px. Nada más ocupa la franja inferior: imposible el solape.
Panel superior-izquierdo estrecho (objetivo con wrap a 270 px,
enemigos, ayuda corta de una línea). Mensajes a y≈80. Todo con
`Control`/`Margin`/`HBox`/`VBox`/`PanelContainer`, anchors y size
flags; textos, cifras y cooldowns nativos.

## 4. Plano de la arena (distribución)

- **Perímetro jugable** (-588..588, -328..328): muro continuo de
  sillares con zócalo oscuro y sombra de apoyo. Arriba/abajo: rectos
  en horizontal. Laterales: rectos rotados (izq. sobresale al oeste,
  der. al este).
- **Esquinas:** pieza de esquina del kit en los 4 vértices (con
  volteos según cuadrante), apoyada sobre la huella de unión.
- **Terminaciones/dañado:** segmento dañado y terminal como ruinas
  exteriores junto a los muros (sin colisión, fuera del rectángulo
  jugable), continuando la lógica de ciudad derruida del fondo.
- **Obstáculos interiores:** arco (norte) y columna rota (sur),
  huellas 130×64 intactas.
- **Decoración:** props existentes junto a muros y estatuas exteriores.
- **Refugio:** círculo ritual en (-350, 0). Sin entradas: esta zona
  es una plaza cerrada de pruebas (las entradas serán de expediciones).

## 5. Presupuesto de generación (máx. 10, con contador)

| # | Recurso | Imágenes |
|---|---|---:|
| 1/10 | Atlas de orbes de vida/Guardia (2 marcos en 1 imagen) | 1 |
| 2/10 | Kit modular de muros (recto/esquina/terminal/dañado en 1 imagen) | 1 |
| 3/10 | Atlas de iconos futuros Barrido/Muro (en 1 imagen) | 1 |
| 4/10 | Torreon de esquina (ronda 2) | 1 |
| 5/10 | Variante B de muro recto (tileo alterno) | 1 |
| 6/10 | Icono Barrido v2 horizontal | 1 |
| 7/10 | Anillo de Guardia v2 | 1 |
| 8/10 | Chispa de impacto v2 | 1 |
| 9/10 | Retrato del Custodio (muerte) | 1 |
| 10/10 | **Reserva sin consumir** (correcciones) | 0 |
| | **Total sesión** | **9/10** |

Al cerrar la sesión se detiene la generación y se pide autorización
expresa para una nueva sesión si hiciera falta (ART-02).

## 6. Criterios de aceptación

Como en el prompt (§13): VIS-01…03, ENV-01…04, UI-01…08, VFX-01,
QA-01…03, ART-01…02. Estado por criterio al cierre (§8).

## 7. Cambios aplicados

- **Shaders/actores (VIS-01/02):** `actor_contrast.gdshader`
  (contorno oscuro fino por vecinos, rim superior y
  contraste/saturación leves) con parámetros por rol: Custodio
  (rim nácar cálido 0,35), Hostigador (rim frío 0,30, saturación
  1,18) y Bruto (rim bronce 0,22); sombras de contacto elípticas
  (la del jugador contra-rotada al apuntado); escalas
  representativas Custodio 0,164→0,185, Hostigador 0,150→0,165,
  Bruto 0,187→0,200. Radios, velocidades, hitboxes, FSM e i-frames
  intactos.
- **Arquitectura (ENV-01):** plano del §4 construido con el kit
  2/10: recto aplanado por columnas tileado por aspecto natural
  (último módulo recortado por región, sin deformar), esquina
  (con `flip_visual_h` nuevo) en los 4 vértices, terminal y
  dañado como ruinas exteriores. Zócalo oscuro de apoyo en
  `visual_obstacle.gd`. Punto de orden-Y de muros/bloques en lo
  alto del arte (huella global idéntica, verificado por script):
  un actor junto a un muro ya no queda tapado por él. Cero
  barreras invisibles: las huellas de esquina quedan dentro de
  las bandas de muro existentes.
- **HUD (UI-01…06):** `combat_hud.gd` reescrito: barra inferior
  única `[orbe vida][5 slots][orbe Guardia]` en un `HBox` (sin
  solape estructural), panel superior slim (grafito/bronce) con
  objetivo con wrap, ayuda corta y mensaje a y=190; orbes
  `HudOrb` con marco generado, relleno dinámico, fantasma de
  daño, pulso a vida baja y valor numérico nativo. Slots
  Barrido/Muro Andante con iconos 3/10 **bloqueados** (candado
  procedural, `AbilitySlot.set_locked`); VS-02 sigue sin
  implementar.
- **Barras de enemigo (UI-07):** relleno rojo apagado, fantasma
  de daño (0,5 s), ticks de cuarto y chevrones con nombre en el
  Bruto, marco de bronce; Hostigador compacta. Barra de jefe
  reservada arriba-centro (`show_boss/set_boss_frac/hide_boss`),
  oculta hasta que exista un jefe.
- **VFX (VFX-01):** recoloreo del morado residual de
  `hit_spark`/`salt_burst` a la paleta (sin generación), bursts a
  escala del mundo (26–46 px impacto, 41–72 px muerte) y onda de
  Guardia de ~140 px a ~87 px. Telegráficos intactos (misma
  geometría).
- **Tests:** `tests/test_hud_layout.gd/.tscn` nuevo (5
  resoluciones: 1152×648, 1280×720, 1366×768, 1920×1080,
  ultrawide 2560×1080; disjunción de paneles, centrado, orbes y
  slots bloqueados) añadido a CI. `test_visual_obstacles`
  existente sigue cubriendo huellas/overlay F3.

## 8. Estado por criterio de aceptación

| Criterio | Estado |
|---|---|
| VIS-01 Custodio destaca | Integrado (shader+escala+sombra); confirmación visual del usuario pendiente |
| VIS-02 siluetas enemigas | Integrado (rim/escala/sombra por rol) |
| VIS-03 contornos sobrios | Integrado (6–7 tex px ≈ 1,2 px en pantalla) |
| ENV-01 muros construidos | Integrado (kit modular del §4) |
| ENV-02 continuidad | Integrado (tileo por aspecto natural + zócalo) |
| ENV-03 esquinas/terminaciones | Integrado (4 esquinas + terminales/dañado exteriores) |
| ENV-04 colisión = huella | Verificado (huellas globales idénticas; F3/`test_visual_obstacles`) |
| UI-01 sin solapamientos | Integrado; test de layout en CI |
| UI-02 composición ARPG | Integrado (orbe\|habilidades\|orbe, 1 contenedor) |
| UI-03 orbe vida dinámico | Integrado (relleno+fantasma+pulso+cifra nativa) |
| UI-04 orbe Guardia dinámico | Integrado (relleno turquesa+cifra nativa) |
| UI-05 barra central | Integrado (5 slots; 2 bloqueados VS-02) |
| UI-06 iconos | Integrado (3 actuales + Barrido/Muro generados) |
| UI-07 barras enemigo/jefe | Integrado (jerarquía por rol; jefe reservado) |
| UI-08 responsive | Test a 5 resoluciones en CI |
| VFX-01 coherencia | Integrado (paleta/escala/timing; telegráficos exactos) |
| QA-01 sin regresiones | Suite completa en CI (pendiente de esta corrida) |
| QA-02 capturas reales | Sonda Chromium/Firefox en CI (artefacto `browser-screenshots-*`) |
| QA-03 Chromium + Firefox | Job de navegador en CI |
| ART-01 máx. 10 imágenes | **9/10** (3 ronda 1 + 6 ronda 2, §9; reserva 1/10) |
| ART-02 pedir permiso | Al cierre de sesión se pregunta antes de generar más |

Limitaciones conocidas: el contorno del shader no sigue el fade
de muerte en texeles transparentes (anillo tenue durante 0,6 s).
Resueltas en la ronda 2 (§9): la esquina cóncava se sustituyó por
torreones y el icono Barrido v1 (leído como creciente) por la v2
horizontal.

## 9. Ronda 2 (misma sesion, con autorizacion expresa)

El usuario autorizo continuar la generacion hasta 10 imagenes
antes de volver a pedir permiso. Se consumieron 6 mas (4/10 a
9/10; la 10.a queda en reserva para correcciones tras la revision
visual del usuario):

- **4/10 Torreones de esquina:** sustituyen a la esquina concava
  de la ronda 1 en los 4 vertices (150x143 px dibujados, misma
  huella global 210x24 dentro de las bandas de muro). La pieza
  concava se conserva en el repo sin uso en escena.
- **5/10 Muro recto B:** segunda variante aplanada; el tileo de
  `VisualObstacle` alterna A/B (`visual_texture_alt_path`) para
  romper la repeticion periodica del perimetro.
- **6/10 Icono Barrido v2:** ola horizontal de barrido (la v1 en
  forma de creciente se sustituye); sigue bloqueado (VS-02).
- **7/10 Anillo de Guardia v2:** anillo eliptico hueco que
  sustituye al disco de ART-04 en la onda de Guardia.
- **8/10 Chispa de impacto v2:** estallido limpio marfil/
  turquesa sin morado; sustituye a la de ART-04.
- **9/10 Retrato del Custodio:** busto con capucha y gemas de
  nácar en la pantalla de muerte del HUD (84 px), identidad
  ARPG sin tocar el layout superior.

Postproceso: `tools/refinement_prep_round2.py`. Al llegar a 9/10
se detiene la generacion (reserva 10/10 intacta) y se pide nueva
autorizacion antes de consumir la ultima o de abrir otra sesion.
