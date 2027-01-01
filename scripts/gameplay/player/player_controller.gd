class_name PlayerController
extends CharacterBody2D
## Movimiento provisional PRE-03: WASD/flechas normalizado, sin combate.
## La direccion diagonal NO supera la velocidad cardinal (normalize).

@export var speed_px_per_sec: float = 220.0


static func compute_velocity(input_dir: Vector2, speed: float) -> Vector2:
	if input_dir.length() <= 0.0001:
		return Vector2.ZERO
	return input_dir.normalized() * speed


func _ready() -> void:
	_ensure_default_actions()


func _physics_process(_delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = compute_velocity(input_dir, speed_px_per_sec)
	move_and_slide()


static func _ensure_default_actions() -> void:
	## Red de seguridad: garantiza las acciones aunque el proyecto se abra
	## sin haber re-guardado el InputMap en el editor. No pisa remapeos.
	var bindings := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
	}
	for action in bindings.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			for keycode in bindings[action]:
				var event := InputEventKey.new()
				event.physical_keycode = keycode
				InputMap.action_add_event(action, event)
