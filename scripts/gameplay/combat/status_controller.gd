class_name StatusController
extends Node
## Estados temporales de un actor (VS-01): ruptura, reduccion frontal y,
## en VS-02, sangrado. Este componente solo lleva el RELOJ y las pilas;
## el efecto de cada estado lo interpreta quien lo consulta (el defensor
## lee su reduccion; el tick de dano de un DoT lo resuelve DamageResolver).
##
## Politica por estado (docs/19 §7/§10): aplicar de nuevo REFRESCA la
## duracion; las pilas crecen hasta el maximo declarado de esa aplicacion.
## Sin stacks infinitos ni refrescos que generen recursos: un estado
## nunca llama a gain() de Guardia por si mismo.

signal status_applied(status_id: String)
signal status_expired(status_id: String)

var _statuses: Dictionary = {}  # id -> {remaining: float, stacks: int}


func apply_status(
	status_id: String, duration_sec: float, stacks: int = 1, max_stacks: int = 1
) -> void:
	if duration_sec <= 0.0 or status_id == "":
		return
	var current: Dictionary = _statuses.get(status_id, {"remaining": 0.0, "stacks": 0})
	var cap := maxi(max_stacks, 1)
	var new_stacks := mini(int(current.get("stacks", 0)) + maxi(stacks, 0), cap)
	if new_stacks <= 0:
		new_stacks = 1
	_statuses[status_id] = {"remaining": duration_sec, "stacks": new_stacks}
	status_applied.emit(status_id)


func remove_status(status_id: String) -> void:
	if _statuses.has(status_id):
		_statuses.erase(status_id)
		status_expired.emit(status_id)


func has_status(status_id: String) -> bool:
	return _statuses.has(status_id)


func stacks_of(status_id: String) -> int:
	var entry: Dictionary = _statuses.get(status_id, {})
	return int(entry.get("stacks", 0))


func remaining_of(status_id: String) -> float:
	var entry: Dictionary = _statuses.get(status_id, {})
	return float(entry.get("remaining", 0.0))


func tick_statuses(delta: float) -> void:
	## Manual para tests; en juego lo llama _physics_process.
	if delta <= 0.0:
		return
	for status_id in _statuses.keys():
		var entry: Dictionary = _statuses[status_id]
		var remaining := float(entry.get("remaining", 0.0)) - delta
		if remaining <= 0.0:
			_statuses.erase(status_id)
			status_expired.emit(str(status_id))
		else:
			entry["remaining"] = remaining
			_statuses[status_id] = entry


func clear_all() -> void:
	_statuses.clear()


func _physics_process(delta: float) -> void:
	tick_statuses(delta)
