extends SceneTree
## Tests VS-01 de la Guardia: ICD por (fuente, objetivo), tope 100 y
## ninguna generacion por dano recibido (ese camino no existe aqui).
## Ejecutar: godot --headless --path . -s tests/test_guard_resource.gd

const GuardScript: GDScript = preload(
	"res://scripts/gameplay/combat/guard_resource.gd"
)

var _passes := 0
var _failures := 0


func _init() -> void:
	_run()
	print("GUARD_TESTS passes=%d failures=%d" % [_passes, _failures])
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
	var guard: GuardResource = GuardScript.new()
	_expect_true("empieza en 0", is_equal_approx(guard.value, 0.0))
	_expect("basico +2 primer impacto", guard.gain("ataque_basico", "h1", 2.0), 2.0)
	_expect("mismo objetivo y fuente dentro del ICD: 0",
		guard.gain("ataque_basico", "h1", 2.0), 0.0)
	_expect("otro objetivo si genera", guard.gain("ataque_basico", "h2", 2.0), 2.0)
	_expect("otra fuente si genera", guard.gain("estocada_de_ancla", "h1", 7.0), 7.0)
	_expect("total tras tres fuentes legitimas", guard.value, 11.0)

	guard.tick(0.99)
	_expect("ICD aun activo a 0,99 s", guard.gain("ataque_basico", "h1", 2.0), 0.0)
	guard.tick(0.01)
	_expect("ICD vencido a 1,0 s si genera",
		guard.gain("ataque_basico", "h1", 2.0), 2.0)

	# Tope: nunca supera el maximo aunque la fuente pida mucho.
	guard.reset_all()
	_expect("reset vuelve a 0", guard.value, 0.0)
	guard.gain("estocada_de_ancla", "h1", 500.0)
	_expect("tope en 100", guard.value, 100.0)
	_expect_true("lleno no puede gastar mas de lo que tiene",
		not guard.spend(101.0))
	_expect_true("gastar 20 funciona (Muro/Ancla VS-02)",
		guard.spend(20.0))
	_expect("quedan 80", guard.value, 80.0)
	_expect_true("can_afford coherente", guard.can_afford(80.0)
		and not guard.can_afford(81.0))
	guard.reset_all()
	_expect_true("reset tambien limpia el ICD",
		is_equal_approx(guard.gain("estocada_de_ancla", "h1", 7.0), 7.0))
