extends Node2D
## Bootstrap PRE-01/PRE-02: ejecuta la sonda de persistencia user://.
## En web, user:// vive en IndexedDB: esta sonda escribe un contador
## atomico (temporal + rename) y lo relee en cada arranque, mostrando
## el total en pantalla. Sirve para verificar recarga en navegador real
## (ver docs/18). En escritorio prueba el filesystem, NO la persistencia web.

const PROBE_PATH := "user://pre02_persistence_probe.json"
const PROBE_TMP := "user://pre02_persistence_probe.json.tmp"

var _last_probe_pos := Vector2(999999.0, 999999.0)

@onready var probe_label: Label = $ProbeLayer/ProbeLabel


func _ready() -> void:
	_run_persistence_probe()


func _physics_process(_delta: float) -> void:
	# Instrumentacion SOLO de la sonda PRE-02/PRE-05 en web: publica la
	# posicion del jugador para que la prueba de navegador pueda verificar
	# el movimiento real con teclado. En escritorio no hace nada.
	if not OS.has_feature("web"):
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	if player.position.distance_to(_last_probe_pos) < 2.0:
		return
	_last_probe_pos = player.position
	JavaScriptBridge.eval(
		"window.__nacarPlayerX = %f; window.__nacarPlayerY = %f;"
		% [player.position.x, player.position.y]
	)


func _run_persistence_probe() -> void:
	var expected_count := 0
	if FileAccess.file_exists(PROBE_PATH):
		var existing := FileAccess.open(PROBE_PATH, FileAccess.READ)
		if existing != null:
			var parsed: Variant = JSON.parse_string(existing.get_as_text())
			if parsed is Dictionary:
				expected_count = int((parsed as Dictionary).get("count", 0))
	expected_count += 1

	var payload := {
		"probe": "nacar-pre02",
		"count": expected_count,
		"written_at_unix": Time.get_unix_time_from_system(),
	}
	var file := FileAccess.open(PROBE_TMP, FileAccess.WRITE)
	if file == null:
		_report(0, expected_count, false)
		return
	file.store_string(JSON.stringify(payload))
	file.close()

	var dir := DirAccess.open("user://")
	var rename_error := ERR_CANT_OPEN
	if dir != null:
		rename_error = dir.rename(PROBE_TMP.get_file(), PROBE_PATH.get_file())
	if rename_error != OK:
		_report(0, expected_count, false)
		return

	# Releer para confirmar que lo persistido es lo esperado.
	var verified_count := 0
	var check := FileAccess.open(PROBE_PATH, FileAccess.READ)
	if check != null:
		var parsed2: Variant = JSON.parse_string(check.get_as_text())
		if parsed2 is Dictionary:
			verified_count = int((parsed2 as Dictionary).get("count", 0))
	_report(verified_count, expected_count, verified_count == expected_count)


func _report(verified_count: int, expected_count: int, ok: bool) -> void:
	var persistent := OS.is_userfs_persistent()
	var status := "OK" if ok else "FALLO"
	if probe_label != null:
		var line1 := "PRE-02 user:// %s - recargas guardadas: %d (esperado %d, persistente: %s)"
		var line1_done := line1 % [status, verified_count, expected_count, str(persistent)]
		probe_label.text = line1_done + "\nWASD/flechas para moverte. Arena gris PRE-03."
	print(
		"PRE02_PERSIST_STATUS=%s COUNT=%d EXPECTED=%d PERSISTENT=%s"
		% [status, verified_count, expected_count, str(persistent)]
	)
	if OS.has_feature("web"):
		var js := (
			"document.title = 'PRE02_COUNT=%d';"
			+ " window.__nacarProbeCount = %d;"
			+ " console.log('PRE02_PERSIST_STATUS=%s COUNT=%d');"
		) % [verified_count, verified_count, status, verified_count]
		JavaScriptBridge.eval(js)
