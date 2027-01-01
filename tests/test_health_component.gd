extends SceneTree
## Tests VS-01 del HealthComponent (sin escena visual).
## Ejecutar: godot --headless --path . -s tests/test_health_component.gd
## Sale con codigo 1 si algun caso falla.

const HealthScript: GDScript = preload(
	"res://scripts/gameplay/combat/health_component.gd"
)

var _passes := 0
var _failures := 0
var _died_count := 0
var _changed_count := 0


func _init() -> void:
	_run()
	print("HEALTH_TESTS passes=%d failures=%d" % [_passes, _failures])
	quit(1 if _failures > 0 else 0)


func _expect(name: String, actual: float, expected: float,
		eps: float = 0.001) -> void:
	if absf(actual - expected) <= eps:
		_passes += 1
		print("PASO  %s = %s" % [name, str(actual)])
	else:
		_failures += 1
		print("FALLO %s: esperado %s, obtenido %s"
			% [name, str(expected), str(actual)])


func _expect_true(name: String, condition: bool) -> void:
	if condition:
		_passes += 1
		print("PASO  " + name)
	else:
		_failures += 1
		print("FALLO " + name)


func _new_health(max_hp: float) -> HealthComponent:
	var health: HealthComponent = HealthScript.new()
	health.setup(max_hp)
	health.died.connect(func() -> void: _died_count += 1)
	health.health_changed.connect(
		func(_c: float, _m: float) -> void: _changed_count += 1
	)
	return health


func _run() -> void:
	_died_count = 0
	_changed_count = 0
	var h := _new_health(100.0)
	_expect("dano basico aplicado", h.apply_damage(30.0), 30.0)
	_expect("vida tras 30 de dano", h.current_hp, 70.0)
	_expect("taken_multiplier del defensor x1.25", h.apply_damage(10.0, 1.25), 12.5)
	_expect("vida tras golpe x1.25", h.current_hp, 57.5)

	# Invulnerabilidad (esquiva): no entra dano y no gasta tiempo global.
	h.set_invulnerable(0.18)
	_expect_true("invulnerable durante ventana", h.is_invulnerable())
	_expect("sin dano en invulnerabilidad", h.apply_damage(50.0), 0.0)
	_expect("vida intacta en invulnerabilidad", h.current_hp, 57.5)
	h.tick(0.18)
	_expect("dano tras expirar invulnerabilidad", h.apply_damage(7.5), 7.5)

	# Curacion con tope y muerte unica.
	_expect("curacion aplicada", h.heal(10.0), 10.0)
	_expect("curacion con tope de vida maxima", h.heal(999.0), 40.0)
	_expect("vida en el maximo tras curar", h.current_hp, 100.0)
	var before_lethal := _died_count
	h.apply_damage(9999.0)
	_expect_true("muerte emitida una vez", _died_count == before_lethal + 1)
	_expect_true("ya no esta vivo", not h.is_alive())
	_expect("sin dano post-mortem", h.apply_damage(10.0), 0.0)
	_expect_true("died no se repite", _died_count == before_lethal + 1)
	_expect("curar a un muerto no revive", h.heal(50.0), 0.0)

	# full_restore revive (reaparicion).
	h.full_restore()
	_expect_true("full_restore revive", h.is_alive())
	_expect("vida llena tras restore", h.current_hp, 100.0)

	# Entradas invalidas no hacen dano valido.
	_expect("dano negativo ignorado", h.apply_damage(-5.0), 0.0)
	_expect("dano cero ignorado", h.apply_damage(0.0), 0.0)
	_expect_true("hubo cambios de vida senalizados", _changed_count > 0)
