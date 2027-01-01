class_name GuardResource
extends RefCounted
## Recurso de clase del Custodio: Guardia 0–100 (VS-01, docs/19 §4).
##
## Generacion SOLO por fuentes autorizadas y con ICD por (fuente, objetivo):
## el mismo golpe repetido contra el mismo objetivo no genera dos veces
## dentro de la ventana. Recibir dano NUNCA genera Guardia aqui (la unica
## excepcion documentada es la ventana de Muro Andante en VS-02, que
## llamara a gain() como fuente propia, tambien con ICD).

signal changed(value: float, maximum: float)

var value: float = 0.0
var max_value: float = 100.0
var icd_sec: float = 1.0

var _elapsed: float = 0.0
var _last_gain_at: Dictionary = {}


func gain(source_id: String, target_id: String, amount: float) -> float:
	## Devuelve lo ganado de verdad (0 si ICD activo o sin hueco).
	if amount <= 0.0 or not is_finite(amount):
		return 0.0
	var key := "%s|%s" % [source_id, target_id]
	var last := float(_last_gain_at.get(key, -1.0e9))
	# Tolerancia de 1e-6 s: la suma de ticks en float no es exacta en el borde.
	if _elapsed - last < icd_sec - 0.000001:
		return 0.0
	var gained := minf(amount, max_value - value)
	if gained <= 0.0:
		return 0.0
	_last_gain_at[key] = _elapsed
	value += gained
	changed.emit(value, max_value)
	return gained


func can_afford(amount: float) -> bool:
	return value >= amount


func spend(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if value < amount:
		return false
	value -= amount
	changed.emit(value, max_value)
	return true


func tick(delta: float) -> void:
	if delta <= 0.0:
		return
	_elapsed += delta
	# Poda limpia: claves cuyo ICD ya vencio dos veces no aportan nada.
	for key in _last_gain_at.keys():
		if _elapsed - float(_last_gain_at[key]) >= icd_sec * 2.0:
			_last_gain_at.erase(key)


func reset_all() -> void:
	value = 0.0
	_elapsed = 0.0
	_last_gain_at.clear()
	changed.emit(value, max_value)
