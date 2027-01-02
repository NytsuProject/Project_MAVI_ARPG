extends "res://scripts/zones/combat_test_zone.gd"
## MAP-01 (docs/24): habitacion demo isometrica jugable.
## HEREDA intacta la logica de combat_test_zone (sonda PRE-02,
## HUD, FSM enemiga, reaparicion sin perdida) y solo cambia el
## escenario: la sala la construye iso_room_builder.gd y aqui se
## reubican jugador y enemigos sobre la reticula iso.
## La arena clasica sigue siendo la escena principal hasta
## verificar esta sala (capturas MAP-01 + revision del usuario).

const IsoRoomBuilder := preload(
	"res://scripts/maps/iso_room_builder.gd")
const HOSTIGADOR_DEMO: PackedScene = preload(
	"res://scenes/actors/enemies/hostigador_sal.tscn")
const BRUTO_DEMO: PackedScene = preload(
	"res://scenes/actors/enemies/bruto_salitre.tscn")

const PLAYER_CELL := Vector2i(2, 5)


func _ready() -> void:
	super._ready()
	if OS.has_feature("web"):
		JavaScriptBridge.eval(
			"window.__nacarZoneId = 'iso_demo_room';"
		)
	if player != null:
		player.position = IsoRoomBuilder.cell_center(
			PLAYER_CELL.x, PLAYER_CELL.y)
		_spawn_position = player.position
	if probe_label != null:
		probe_label.text += (
			"\nMAP-01: sala demo iso (docs/24). WASD mover, "
			+ "raton apuntar, LMB basico, Q Estocada, Shift esquiva."
		)


func _spawn_enemies() -> void:
	# Misma composicion que la arena (2 Hostigadores + 1 Bruto),
	# sobre la mitad este de la sala: deja el eje de combate este
	# despejado como en la arena clasica.
	var specs: Array = [
		{"scene": HOSTIGADOR_DEMO, "id": "hostigador_sal",
			"pos": IsoRoomBuilder.cell_center(8, 2)},
		{"scene": HOSTIGADOR_DEMO, "id": "hostigador_sal",
			"pos": IsoRoomBuilder.cell_center(9, 4)},
		{"scene": BRUTO_DEMO, "id": "bruto_salitre",
			"pos": IsoRoomBuilder.cell_center(10, 1)},
	]
	for spec in specs:
		var def := _load_enemy_def(str(spec["id"]))
		var enemy := (spec["scene"] as PackedScene).instantiate() as EnemyController
		if enemy == null:
			continue
		enemy.setup(def)
		enemy.position = spec["pos"]
		_actors.add_child(enemy)
		enemy.died.connect(_on_enemy_died)
		enemies.append(enemy)
	_update_hud_counts()
