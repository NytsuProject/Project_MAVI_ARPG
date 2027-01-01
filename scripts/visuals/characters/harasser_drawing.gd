class_name HarasserDrawing
extends RefCounted
## Dibujo del Hostigador (docs/21 §7.4): silueta estrecha y agil —
## cuerpo romboidal alargado, cabeza baja, dos hojas-armas curvadas y
## patas finas de andar rapido. Contraste deliberado con el Bruto
## (HarasserDrawing vs BruteDrawing): se distinguen sin leer nombres.
## Recibe el EnemyVisual dueño y lee su estado (sin logica de juego).


static func draw_body(visual: EnemyVisual) -> void:
	var enemy := visual._enemy
	var radius := float(enemy.def.get("radius", 14.0))
	var facing := enemy.facing_dir
	var side := facing.orthogonal()
	var phase := visual._walk_phase
	var speed := enemy.velocity.length()
	var telegraph := 0.0
	if enemy.state == EnemyController.State.TELEGRAPH:
		var attack := enemy.get_current_attack()
		telegraph = clampf(
			enemy.state_time / maxf(float(attack.get("telegraph_sec", 0.45)), 0.001),
			0.0, 1.0
		)
	elif enemy.state == EnemyController.State.ATTACK:
		telegraph = 1.0

	# Sombra eliptica aproximada (circulo suave; el enemigo no rota).
	visual.draw_circle(Vector2(1, radius * 0.55), radius * 0.85,
		Color(0.04, 0.04, 0.04, 0.3))

	var body := visual.body_color()
	var dark := body.darkened(0.35)
	var center := Vector2(0, sin(phase * 2.0) * 1.0) if speed > 5.0 else Vector2.ZERO
	# Patas finas (3 por lado en el dibujo, alternando con la fase).
	for s in [-1.0, 1.0]:
		for i in range(3):
			var along := (float(i) - 1.0) * radius * 0.5
			var hip := center + facing * along + side * s * radius * 0.55
			var stride := sin(phase * 3.0 + float(i) * 2.1 + (0.0 if s < 0.0 else PI)) * 4.0
			var foot := hip + side * s * radius * 0.55 + facing * stride \
				+ Vector2(0, 2.0)
			visual.draw_line(hip, foot, dark, 2.2)
	# Cuerpo romboidal alargado en la direccion de marcha.
	var nose := center + facing * radius * 1.25
	var tail := center - facing * radius * 1.05
	var mid_a := center + side * radius * 0.72
	var mid_b := center - side * radius * 0.72
	visual.draw_colored_polygon(
		PackedVector2Array([nose, mid_a, tail, mid_b]), body
	)
	# Lomo oscuro y pinzas de salitre.
	visual.draw_colored_polygon(
		PackedVector2Array([
			center + facing * radius * 0.5 - side * radius * 0.3,
			center - facing * radius * 0.7,
			center + facing * radius * 0.5 + side * radius * 0.3,
		]),
		dark
	)
	# Cabeza baja con ojos nacar.
	var head := center + facing * radius * 0.85
	visual.draw_circle(head, radius * 0.42, dark.lightened(0.15))
	for s in [-1.0, 1.0]:
		var eye := head + facing * radius * 0.22 + side * s * radius * 0.18
		visual.draw_circle(eye, 1.8, Color(0.55, 0.9, 0.84))
	# Hojas-armas laterales: se elevan al telegráfico y cortan al atacar.
	var lift := lerpf(0.0, 1.0, telegraph)
	for s in [-1.0, 1.0]:
		var shoulder := center + facing * radius * 0.45 + side * s * radius * 0.6
		var blade_dir := (facing * (0.9 - lift * 0.5) + side * s * (0.4 + lift * 0.55)
			+ Vector2(0, -lift * 0.7)).normalized()
		var elbow := shoulder + blade_dir * radius * 0.55
		var tip := elbow + blade_dir.rotated(s * 0.35) * radius * 0.95
		visual.draw_line(shoulder, elbow, dark, 3.2)
		visual.draw_line(elbow, tip, Color(0.78, 0.77, 0.7), 3.6)
		visual.draw_line(tip, tip + blade_dir * radius * 0.3,
			Color(0.85, 0.84, 0.78), 2.0)
