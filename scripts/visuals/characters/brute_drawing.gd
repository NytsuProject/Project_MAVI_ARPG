class_name BruteDrawing
extends RefCounted
## Dibujo del Bruto (docs/21 §7.4): masa pesada y volumétrica — torso
## de placas, hombreras enormes, slab de escudo y mazo de ancla que se
## alza en el telegráfico y se estrella en el ataque. Contraste total
## con el Hostigador: ancho, lento, blindado a la vista.


static func draw_body(visual: EnemyVisual) -> void:
	var enemy := visual._enemy
	var radius := float(enemy.def.get("radius", 21.0))
	var facing := enemy.facing_dir
	var side := facing.orthogonal()
	var phase := visual._walk_phase
	var speed := enemy.velocity.length()
	var moving := speed > 5.0
	var bob := sin(phase * 1.4) * 2.0 if moving else sin(visual._elapsed * 1.6) * 0.8
	var telegraph := 0.0
	if enemy.state == EnemyController.State.TELEGRAPH:
		var attack := enemy.get_current_attack()
		telegraph = clampf(
			enemy.state_time / maxf(float(attack.get("telegraph_sec", 0.45)), 0.001),
			0.0, 1.0
		)
	elif enemy.state == EnemyController.State.ATTACK:
		telegraph = 1.0

	visual.draw_circle(Vector2(2, radius * 0.7), radius * 1.05,
		Color(0.04, 0.04, 0.04, 0.34))

	var body := visual.body_color()
	var dark := body.darkened(0.4)
	var center := facing * 0.0 + Vector2(0, bob * 0.4)
	# Piernas gruesas con paso pesado.
	for s in [-1.0, 1.0]:
		var hip := center + side * s * radius * 0.45 + Vector2(0, radius * 0.35)
		var step := sin(phase * 1.4 + (0.0 if s < 0.0 else PI)) * (5.0 if moving else 0.0)
		var foot := hip + facing * step + Vector2(0, radius * 0.55)
		visual.draw_line(hip, foot, dark, 7.0)
		visual.draw_line(foot, foot + facing * 6.0, dark.darkened(0.2), 5.0)
	# Torso macizo (trapecio orientado).
	var chest := center + facing * radius * 0.25
	visual.draw_colored_polygon(
		PackedVector2Array([
			chest - facing * radius * 0.7 - side * radius * 0.85 + Vector2(0, bob),
			chest + facing * radius * 0.75 - side * radius * 0.8 + Vector2(0, bob),
			chest + facing * radius * 0.6 + side * radius * 0.85 + Vector2(0, bob),
			chest - facing * radius * 0.6 + side * radius * 0.9 + Vector2(0, bob),
		]),
		body
	)
	# Placa de pecho y remaches.
	visual.draw_colored_polygon(
		PackedVector2Array([
			chest - facing * radius * 0.1 - side * radius * 0.5 + Vector2(0, bob),
			chest + facing * radius * 0.72 - side * radius * 0.42 + Vector2(0, bob),
			chest + facing * radius * 0.6 + side * radius * 0.5 + Vector2(0, bob),
			chest - facing * radius * 0.1 + side * radius * 0.55 + Vector2(0, bob),
		]),
		body.lightened(0.12)
	)
	for i in range(3):
		var rivet_t := -0.45 + float(i) * 0.45
		visual.draw_circle(
			chest + facing * radius * 0.55 + side * rivet_t * radius + Vector2(0, bob),
			1.8, Color(0.72, 0.55, 0.3)
		)
	# Hombreras enormes.
	for s in [-1.0, 1.0]:
		var pad := chest - facing * radius * 0.25 + side * s * radius * 0.95 \
			+ Vector2(0, bob - radius * 0.15)
		visual.draw_circle(pad, radius * 0.42, dark)
		visual.draw_arc(pad, radius * 0.42, PI, TAU, 10,
			Color(0.72, 0.55, 0.3, 0.8), 2.0)
	# Slab de escudo a la izquierda (anima la lectura de "muro andante").
	var shield_c := chest + facing * radius * 0.55 - side * radius * 0.95 \
		+ Vector2(0, bob * 0.5)
	var shield_dir := facing
	var shield_side := side
	visual.draw_colored_polygon(
		PackedVector2Array([
			shield_c - shield_dir * radius * 0.15 - shield_side * radius * 0.5,
			shield_c + shield_dir * radius * 0.55 - shield_side * radius * 0.5,
			shield_c + shield_dir * radius * 0.55 + shield_side * radius * 0.5,
			shield_c - shield_dir * radius * 0.15 + shield_side * radius * 0.5,
		]),
		Color(0.5, 0.47, 0.4)
	)
	visual.draw_circle(shield_c + shield_dir * radius * 0.2, radius * 0.16,
		Color(0.72, 0.55, 0.3))
	# Casco slab con rendija.
	var head := chest + facing * radius * 0.45 + Vector2(0, bob - radius * 0.35)
	visual.draw_circle(head, radius * 0.4, dark.lightened(0.1))
	visual.draw_line(
		head + facing * radius * 0.18 - side * radius * 0.16,
		head + facing * radius * 0.18 + side * radius * 0.16,
		Color(0.1, 0.1, 0.1), 3.0
	)
	# Mazo de ancla a la derecha: se alza en telegráfico, cae en ataque.
	var raise := lerpf(0.15, 1.9, telegraph)  # angulo sobre el hombro
	var shoulder := chest + side * radius * 0.85 + Vector2(0, bob)
	var mace_dir := (facing * cos(raise) + Vector2(0, -sin(raise))).normalized()
	var grip := shoulder + mace_dir * radius * 0.8
	var head_pos := grip + mace_dir * radius * 0.85
	visual.draw_line(shoulder, grip, dark, 6.0)
	visual.draw_line(grip, head_pos, Color(0.4, 0.32, 0.22), 5.0)
	visual.draw_circle(head_pos, radius * 0.34, Color(0.55, 0.5, 0.42))
	visual.draw_line(
		head_pos - mace_dir * radius * 0.4,
		head_pos + mace_dir * radius * 0.4, Color(0.72, 0.55, 0.3), 3.0
	)
