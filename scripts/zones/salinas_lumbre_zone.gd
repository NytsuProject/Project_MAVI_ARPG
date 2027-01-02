extends "res://scripts/zones/combat_test_zone.gd"
## Zona jugable MAP-02A. Hereda combate, HUD, persistencia PRE-02
## y reaparición VS-01; solo cambia escenario y ubicaciones.

const Builder = preload("res://scripts/maps/salinas_lumbre_builder.gd")
const SALINAS_HOSTIGADOR_SCENE: PackedScene = preload(
	"res://scenes/actors/enemies/hostigador_sal.tscn")
const SALINAS_BRUTO_SCENE: PackedScene = preload(
	"res://scenes/actors/enemies/bruto_salitre.tscn")

const PLAYER_CELL := Vector2i(5, 16)

func _ready() -> void:
	super._ready()
	if player != null:
		player.position = Builder.cell_center(PLAYER_CELL.x, PLAYER_CELL.y)
		_spawn_position = player.position
	if probe_label != null:
		probe_label.text += (
			"\nMAP-02A: Las Salinas de Lumbre. WASD mover, ratón apuntar, "
			+ "LMB básico, Q Estocada, Shift/Espacio esquiva."
		)
	if OS.has_feature("web"):
		JavaScriptBridge.eval(
			"window.__nacarZoneId = 'salinas_lumbre_playtest';"
		)

func _spawn_enemies() -> void:
	var specs: Array[Dictionary] = [
		{"scene": SALINAS_HOSTIGADOR_SCENE, "id": "hostigador_sal",
			"cell": Vector2i(9, 12)},
		{"scene": SALINAS_HOSTIGADOR_SCENE, "id": "hostigador_sal",
			"cell": Vector2i(10, 14)},
		{"scene": SALINAS_BRUTO_SCENE, "id": "bruto_salitre",
			"cell": Vector2i(14, 12)}
	]
	for spec in specs:
		var definition := _load_enemy_def(str(spec["id"]))
		var enemy := (spec["scene"] as PackedScene).instantiate() as EnemyController
		if enemy == null:
			continue
		enemy.setup(definition)
		var cell: Vector2i = spec["cell"]
		enemy.position = Builder.cell_center(cell.x, cell.y)
		_actors.add_child(enemy)
		enemy.died.connect(_on_enemy_died)
		enemies.append(enemy)
	_update_hud_counts()
