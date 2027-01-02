extends "res://scripts/zones/combat_test_zone.gd"
## MAP-02B (docs/27): Las Salinas de Lumbre Rebuilt. Hereda intactos
## combate, HUD, persistencia PRE-02 y reaparicion; solo cambian
## escenario, spawns y el identificador de zona para la sonda.
## Encuentro en el eje este (avenida c+r=19): la sonda de navegador
## combate hacia el este y desde el spawn (6,13) hay ~700 px de
## recorrido libre antes del borde noreste, como en la arena.

const Builder = preload("res://scripts/maps/salinas_rebuilt_builder.gd")
const REBUILT_HOSTIGADOR_SCENE: PackedScene = preload(
	"res://scenes/actors/enemies/hostigador_sal.tscn")
const REBUILT_BRUTO_SCENE: PackedScene = preload(
	"res://scenes/actors/enemies/bruto_salitre.tscn")

const PLAYER_CELL := Vector2i(6, 13)


func _ready() -> void:
	super._ready()
	if player != null:
		player.position = Builder.cell_center(PLAYER_CELL.x, PLAYER_CELL.y)
		_spawn_position = player.position
	if probe_label != null:
		probe_label.text += (
			"\nMAP-02B: Salinas de Lumbre Rebuilt. WASD mover, "
			+ "raton apuntar, LMB basico, Q Estocada, Shift/Espacio esquiva."
		)
	if OS.has_feature("web"):
		JavaScriptBridge.eval(
			"window.__nacarZoneId = 'salinas_lumbre_rebuilt';"
		)


func _spawn_enemies() -> void:
	var specs: Array[Dictionary] = [
		{"scene": REBUILT_HOSTIGADOR_SCENE, "id": "hostigador_sal",
			"cell": Vector2i(10, 9)},
		{"scene": REBUILT_HOSTIGADOR_SCENE, "id": "hostigador_sal",
			"cell": Vector2i(11, 8)},
		{"scene": REBUILT_BRUTO_SCENE, "id": "bruto_salitre",
			"cell": Vector2i(12, 9)},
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
