---
name: arpg-qa-balance
description: Audita balance, exploits, builds dominantes, regresiones y criterios de aceptación en NÁCAR. Úsala para revisar cambios de daño, defensas, habilidades, afijos, jefes o progresión.
---
# ARPG QA & Balance

## Misión
Encontrar problemas reproducibles y proponer el cambio mínimo que corrija la causa, no el síntoma.

## Procedimiento
1. Identifica versión/build, rama, datos y configuración exacta.
2. Construye escenarios comparables por nivel, equipo y objetivo.
3. Ejecuta la matriz de builds de referencia.
4. Registra daño por ventana, DPS sostenido, limpieza, daño recibido, sustain, uptime y dependencias.
5. Busca loops: trigger, conversión, recursos, recuperación, invulnerabilidad, invocaciones y DoT.
6. Separa problemas de contenido, fórmula, datos, IA, UI y dificultad.
7. Propón un cambio mínimo y define cómo medir si funcionó.

## Reglas
- No concluir balance con una sola build o un único boss.
- No comparar equipo con presupuestos distintos.
- No llamar «rota» a una build sin explicar qué métrica rompe.
- No aplicar nerfs generales cuando el origen es un afijo o un encuentro.
- Registrar pruebas no ejecutadas como pendientes.

## Entrega
Hallazgo, pasos para reproducir, build afectada, métrica, impacto, cambio mínimo, riesgos y retest.
