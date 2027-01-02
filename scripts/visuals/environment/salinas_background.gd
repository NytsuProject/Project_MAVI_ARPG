extends Node2D
## Fondo panorámico con niebla de costa y brillos de agua muy discretos.

const FAR_RUINS: Texture2D = preload(
	"res://assets/art/environment/background/bg_far_ruins.png")

var _motes: Array[Dictionary] = []
var _time := 0.0
var _redraw_clock := 0.0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20270101
	for i in range(26):
		_motes.append({
			"position": Vector2(rng.randf_range(-1660.0, 1660.0),
				rng.randf_range(-780.0, 780.0)),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(3.0, 12.0),
			"radius": rng.randf_range(1.0, 2.8)
		})
	queue_redraw()

func _process(delta: float) -> void:
	_time += delta
	_redraw_clock += delta
	for i in range(_motes.size()):
		var mote: Dictionary = _motes[i]
		var pos: Vector2 = mote["position"]
		pos.x += float(mote["speed"]) * delta
		pos.y += sin(_time * 0.35 + float(mote["phase"])) * 0.12
		if pos.x > 1680.0:
			pos.x = -1680.0
		mote["position"] = pos
		_motes[i] = mote
	if _redraw_clock >= 0.12:
		_redraw_clock = 0.0
		queue_redraw()

func _draw() -> void:
	draw_texture_rect(FAR_RUINS, Rect2(-1720.0, -860.0, 3440.0, 1720.0),
		false, Color(0.84, 0.91, 0.93, 0.96))
	for i in range(9):
		var phase := float(i) * 0.73
		var x := -1460.0 + fposmod(float(i) * 367.0 + _time * 10.0, 2920.0)
		var y := 420.0 + sin(_time * 0.22 + phase) * 118.0
		draw_line(Vector2(x, y), Vector2(x + 92.0, y - 2.0),
			Color(0.48, 0.82, 0.78, 0.12), 2.0, true)
	for mote in _motes:
		var pos: Vector2 = mote["position"]
		var phase := float(mote["phase"])
		var alpha := 0.08 + 0.08 * (0.5 + 0.5 * sin(_time * 0.8 + phase))
		draw_circle(pos, float(mote["radius"]),
			Color(0.72, 0.9, 0.84, alpha))
