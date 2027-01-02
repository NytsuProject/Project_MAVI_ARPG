extends Node2D
## MAP-02B (docs/27): horizonte costero con la ciudad hundida,
## bandas de niebla marina y motas de sal discretas. El fondo se
## dibuja en coordenadas de mundo cubriendo la zona completa;
## la profundidad real la dan la falda del borde, la espuma
## animada del builder y los heroes en primer plano.

const HORIZON: Texture2D = preload(
	"res://assets/art/map02b/bg_salinas_horizon.png")

var _motes: Array[Dictionary] = []
var _time := 0.0
var _redraw_clock := 0.0


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20270102
	for i in range(18):
		_motes.append({
			"position": Vector2(rng.randf_range(-1500.0, 1500.0),
				rng.randf_range(-700.0, 700.0)),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(2.0, 7.0),
			"radius": rng.randf_range(1.0, 2.4),
		})
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_redraw_clock += delta
	for i in range(_motes.size()):
		var mote: Dictionary = _motes[i]
		var pos: Vector2 = mote["position"]
		pos.x += float(mote["speed"]) * delta
		pos.y += sin(_time * 0.3 + float(mote["phase"])) * 0.1
		if pos.x > 1520.0:
			pos.x = -1520.0
		mote["position"] = pos
		_motes[i] = mote
	if _redraw_clock >= 0.12:
		_redraw_clock = 0.0
		queue_redraw()


func _draw() -> void:
	draw_texture_rect(HORIZON, Rect2(-1600.0, -900.0, 3200.0, 1400.0),
		false, Color(0.92, 0.97, 1.0, 1.0))
	# Niebla marina lenta sobre el horizonte (banda norte).
	for i in range(7):
		var phase := float(i) * 0.91
		var x := -1300.0 + fposmod(float(i) * 389.0 + _time * 6.0, 2600.0)
		var y := -330.0 + sin(_time * 0.16 + phase) * 60.0
		draw_line(Vector2(x, y), Vector2(x + 150.0, y - 3.0),
			Color(0.80, 0.88, 0.90, 0.10), 3.0, true)
	for mote in _motes:
		var pos: Vector2 = mote["position"]
		var phase := float(mote["phase"])
		var alpha := 0.06 + 0.06 * (0.5 + 0.5 * sin(_time * 0.7 + phase))
		draw_circle(pos, float(mote["radius"]),
			Color(0.78, 0.88, 0.88, alpha))
