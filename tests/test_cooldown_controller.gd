extends SceneTree
## Tests VS-01 del CooldownController (sin escena ni timers de nodo).
## Ejecutar: godot --headless --path . -s tests/test_cooldown_controller.gd

const CooldownScript: GDScript = preload(
	"res://scripts/gameplay/combat/cooldown_controller.gd"
)

var _passes := 0
var _failures := 0


func _init() -> void:
	_run()
	print("COOLDOWN_TESTS passes=%d failures=%d" % [_passes, _failures])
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


func _run() -> void:
	var cd: CooldownController = CooldownScript.new()
	_expect_true("clave nueva esta lista", cd.is_ready("estocada_de_ancla"))
	cd.start("estocada_de_ancla", 0.45)
	_expect_true("en cooldown tras start", not cd.is_ready("estocada_de_ancla"))
	_expect("restante inicial", cd.remaining("estocada_de_ancla"), 0.45)
	cd.tick(0.44)
	_expect_true("aun en cooldown a 0,44s", not cd.is_ready("estocada_de_ancla"))
	cd.tick(0.01)
	_expect_true("listo al cumplirse 0,45s", cd.is_ready("estocada_de_ancla"))

	# Independencia entre claves (habilidades y esquiva no se pisan).
	cd.start("ataque_basico", 0.38)
	cd.start("dodge", 2.5)
	cd.tick(0.38)
	_expect_true("basico listo y esquiva no", cd.is_ready("ataque_basico")
		and not cd.is_ready("dodge"))
	_expect("fraccion de esquiva", cd.fraction_ready("dodge", 2.5),
		1.0 - (2.5 - 0.38) / 2.5)

	# Reset puntual y total, y duracion cero = siempre listo.
	cd.reset("dodge")
	_expect_true("reset puntual deja listo", cd.is_ready("dodge"))
	cd.start("x", 0.0)
	_expect_true("duracion cero siempre listo", cd.is_ready("x"))
	cd.start("y", 5.0)
	cd.clear_all()
	_expect_true("clear_all deja todo listo", cd.is_ready("y"))
