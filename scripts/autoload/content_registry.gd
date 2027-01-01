extends Node
## Autoload unico de carga de datos (VS-01, docs/19 §12).
##
## Carga una sola vez los JSON de res://data/enemies y res://data/skills.
## Si un archivo falta o no parsea, error legible en consola y la entrada
## simplemente no existe: el actor que la necesite no ejecuta nada raro.
## Sin logica de juego: solo distribucion de definiciones inmutables.

var enemies: Dictionary = {}
var skills: Dictionary = {}


func _ready() -> void:
	_load_directory("res://data/enemies", enemies)
	_load_directory("res://data/skills", skills)


func _load_directory(path: String, into: Dictionary) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		push_error("ContentRegistry: no se pudo abrir el directorio %s" % path)
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".json"):
			var parsed: Variant = _read_json(path + "/" + file_name)
			if parsed is Dictionary and (parsed as Dictionary).has("id"):
				into[str((parsed as Dictionary)["id"])] = parsed
		file_name = dir.get_next()
	dir.list_dir_end()


func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("ContentRegistry: no existe %s" % path)
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("ContentRegistry: no se pudo abrir %s" % path)
		return null
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed == null:
		push_error("ContentRegistry: JSON invalido en %s" % path)
	return parsed


func get_enemy(enemy_id: String) -> Dictionary:
	var entry: Dictionary = enemies.get(enemy_id, {})
	return entry.duplicate(true) if entry is Dictionary else {}


func get_skill(skill_id: String) -> Dictionary:
	var entry: Dictionary = skills.get(skill_id, {})
	return entry.duplicate(true) if entry is Dictionary else {}
