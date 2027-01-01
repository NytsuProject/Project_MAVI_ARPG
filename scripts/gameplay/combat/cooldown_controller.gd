class_name CooldownController
extends RefCounted
## Cooldowns por clave (habilidad, esquiva, ataques enemigos) — VS-01.
##
## Sin nodos ni Timer por cooldown: quien posee el controller llama a
## tick(delta) una vez por frame de fisica. Testeable sin escena.

const EPSILON := 0.000001

var _remaining: Dictionary = {}


func start(cooldown_id: String, duration_sec: float) -> void:
	if duration_sec <= 0.0:
		_remaining.erase(cooldown_id)
	else:
		_remaining[cooldown_id] = duration_sec


func is_ready(cooldown_id: String) -> bool:
	return float(_remaining.get(cooldown_id, 0.0)) <= EPSILON


func remaining(cooldown_id: String) -> float:
	return float(_remaining.get(cooldown_id, 0.0))


func fraction_ready(cooldown_id: String, duration_sec: float) -> float:
	if duration_sec <= 0.0:
		return 1.0
	return clampf(1.0 - remaining(cooldown_id) / duration_sec, 0.0, 1.0)


func tick(delta: float) -> void:
	if delta <= 0.0:
		return
	for key in _remaining.keys():
		var value := float(_remaining[key]) - delta
		if value <= EPSILON:
			_remaining.erase(key)
		else:
			_remaining[key] = value


func reset(cooldown_id: String) -> void:
	_remaining.erase(cooldown_id)


func clear_all() -> void:
	_remaining.clear()
