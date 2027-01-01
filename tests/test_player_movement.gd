extends Node2D
## Test PRE-03 de movimiento/colision (escena de test, sin arte).
## Ejecutar: godot --headless --path . tests/movement_test.tscn
## Comprueba: (a) la diagonal no supera la velocidad cardinal,
## (b) un muro detiene al jugador. Sale 1 si algo falla.

const PlayerScene: PackedScene = preload("res://scenes/actors/player/player.tscn")

var _failures := 0


func _ready() -> void:
	_run()


func _run() -> void:
	var player: CharacterBody2D = PlayerScene.instantiate()
	player.position = Vector2(-320.0, 0.0)
	add_child(player)
	await get_tree().physics_frame
	await get_tree().physics_frame

	# (a) Velocidad diagonal normalizada.
	Input.action_press("move_right")
	Input.action_press("move_down")
	for i in 20:
		await get_tree().physics_frame
	var diagonal_speed := player.velocity.length()
	var expected_speed := float(player.get("speed_px_per_sec"))
	if absf(diagonal_speed - expected_speed) > 5.0:
		_failures += 1
		print("FALLO diagonal: velocidad=%s esperada=%s" % [str(diagonal_speed), str(expected_speed)])
	else:
		print("PASO diagonal normalizada velocidad=%s" % str(diagonal_speed))
	Input.action_release("move_right")
	Input.action_release("move_down")

	# (b) Muro: cuerpo estatico vertical en x=120 de 20x400.
	var wall := StaticBody2D.new()
	wall.position = Vector2(120.0, 0.0)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(20.0, 400.0)
	shape.shape = rect
	wall.add_child(shape)
	add_child(wall)

	player.position = Vector2(-320.0, 0.0)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	Input.action_press("move_right")
	for i in 120:
		await get_tree().physics_frame
	Input.action_release("move_right")
	var stopped_x := player.position.x
	if stopped_x > 115.0 or stopped_x < 50.0:
		_failures += 1
		print("FALLO muro: x=%s (debia detenerse antes de 115)" % str(stopped_x))
	else:
		print("PASO muro detiene al jugador x=%s" % str(stopped_x))

	print("MOVEMENT_TESTS failures=%d" % _failures)
	get_tree().quit(1 if _failures > 0 else 0)
